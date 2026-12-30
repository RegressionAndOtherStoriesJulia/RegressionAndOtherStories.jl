# Time the models of the ROS notebooks with one sampler (see timings/README.md). Run it for
# one notebook, with a thread for each chain. The sampler is stan, dhmc or turing:
#
#   julia -t 4 --project=$HOME/.julia/dev/RegressionAndOtherStoriesDHMCPluto timing.jl stan 10.01
#   julia -t 4 --project=$HOME/.julia/dev/RegressionAndOtherStoriesDHMCPluto timing.jl dhmc 10.01
#   julia -t 4 --project=$HOME/.julia/dev/RegressionAndOtherStoriesTuringPluto timing.jl turing 10.01
#
# `timings.sh` runs all notebooks. The script runs the notebook of the active project with its
# Stan comparison on (ROS_STAN=true) and with its own `dhmc_sample` or `turing_sample` and
# `compare_with_stan`. `compare_with_stan` names every model and is given its Stan program,
# data and draws, so a model has the same name with the three samplers. Stan is timed in the
# notebooks of the DHMC project.
#
# The notebooks fit many more models than they compare, some in loops. Those run once, as in
# the notebook. A model is timed when the notebook compares it: it then runs with the seeds
# 1, 2, ..., four chains at the same time, and the files are written, so a later failure does
# not lose it. A seed that fails is reported in <notebook>_failures.csv. The Stan programs are
# built and run only for the sampler stan. The notebook file itself is only read.
#
# The global random numbers are seeded, and are left alone by the samplers, so that the
# notebooks of both projects simulate the same data; `data_crc` in the files checks that.
#
# The files go to timings/<sampler>/, or to the folder in the environment variable ROS_TIMINGS.

ENV["ROS_STAN"] = "true"
ENV["GKSwstype"] = "nul"

# In a module, so that the names do not clash with those of the notebook
module Timing

using CRC32c, Dates, Printf, Random, Statistics

const SAMPLER = ARGS[1]
const NB = ARGS[2]
SAMPLER in ("stan", "dhmc", "turing") || error("the sampler is stan, dhmc or turing, not $SAMPLER")
Threads.nthreads() >= 4 || error("start Julia with -t 4")

@static if ARGS[1] == "turing"
    using RegressionAndOtherStoriesTuringPlutoSupport
    import RegressionAndOtherStoriesTuringPlutoSupport as Support
else
    using RegressionAndOtherStoriesDHMCPlutoSupport
    import RegressionAndOtherStoriesDHMCPlutoSupport as Support
end
using CSV, DataFrames
import CmdStan

const FOLDER = joinpath(dirname(Base.active_project()), "notebooks", "ROS")
const NOTEBOOK = joinpath(FOLDER,
    only(filter(f -> startswith(f, NB * "-") && endswith(f, ".jl"), readdir(FOLDER))))
const OUT = joinpath(get(ENV, "ROS_TIMINGS", joinpath(@__DIR__, "timings")), SAMPLER)
const SHORT_RUN = 2.0             # seconds; shorter runs are repeated more often
const REPEATS = haskey(ENV, "ROS_REPEATS") ?      # for a quick test: the same number for all
    (n = parse(Int, ENV["ROS_REPEATS"]); (short = n, long = n)) : (short = 5, long = 3)

const RUNS = NamedTuple[]
const BUILDS = NamedTuple[]
const FAILURES = NamedTuple[]
const COMPILED = Dict{Any,Float64}()       # types of the model and the sampler => seconds
const FITS = Dict{Float64,Any}()           # elapsed time of a fit in the notebook => how to repeat it

function failed(name, seed, err)
    @error "$name failed" seed exception = (err, catch_backtrace())
    push!(FAILURES, (; notebook = NB, model = name, seed,
        error = first(replace(sprint(showerror, err), r"\s+" => " "), 300)))
end

# A checksum of the data of a model, to see that the samplers were given the same
data_crc(data) = string(crc32c(join((string(k, round.(Float64.(vec(collect(v))); sigdigits = 8))
    for (k, v) in sort(collect(pairs(data)); by = first)), " ")); base = 16)

# Repeat `run(seed)` and measure each; returns the last fit, or nothing if all failed
function repeat_runs(run, measure, name, data; extra...)
    last_fit = nothing
    crc = data_crc(data)
    k, n = 0, REPEATS.short
    while k < n
        k += 1
        load = Sys.loadavg()[1]
        GC.gc()
        try
            wall = @elapsed fit = run(k)
            wall > SHORT_RUN && (n = REPEATS.long)
            r = (; notebook = NB, model = name, seed = k, extra..., wall_s = round(wall; digits = 3),
                measure(fit)..., load_before = round(load; digits = 2), data_crc = crc)
            push!(RUNS, r)
            @printf("%-22s seed %d  wall %8.2f s  chains %8.2f s  min ESS %6.0f  R_hat %.3f  divergent %d\n",
                name, k, wall, r.total_max_s, r.ess_bulk_min, r.rhat_max, r.divergent)
            last_fit = fit
        catch err
            err isa InterruptException && rethrow()
            failed(name, k, err)
        end
        flush(stdout)
    end
    last_fit
end

# The columns that all samplers have; `s` has the columns name, ess and rhat
function ess_columns(s)
    # Constants, such as the first element of a Cholesky factor, have no ESS
    s = filter(row -> isfinite(row.ess), s)
    (; n_parameters = nrow(s),
        ess_bulk_min = round(minimum(s.ess); digits = 1),
        ess_bulk_median = round(median(s.ess); digits = 1),
        slowest_parameter = s.name[argmin(s.ess)],
        rhat_max = round(maximum(filter(isfinite, s.rhat)); digits = 5))
end
time_columns(seconds) = (; total_max_s = round(maximum(seconds); digits = 3),
    total_sum_s = round(sum(seconds); digits = 3))

# --- DynamicHMC and Turing

@static if ARGS[1] == "turing"
    # The chains run at the same time. Turing.jl gives each its own copy of the model
    sample(model, seed; kwargs...) =
        Support.turing_sample(model; kwargs..., rng = Xoshiro(100seed), ensemble = MCMCThreads())

    # The same sampler with a short warmup, for the runs that only compile the code
    short_warmup(s::NUTS{AD,M}) where {AD,M} =
        NUTS(min(s.n_adapts, 20), s.δ, s.max_depth, s.Δ_max, s.ϵ, M; adtype = s.adtype)

    function turing_sample(model; sampler = NUTS(1000, 0.8), nchains = 4, rng = nothing, ensemble = nothing, kwargs...)
        quick = (; kwargs..., sampler = short_warmup(sampler), ndraws = 10)
        remember((typeof(model), typeof(sampler)),
            () -> Support.turing_sample(model; kwargs..., sampler, nchains,
                (rng === nothing ? (;) : (; rng))..., (ensemble === nothing ? (;) : (; ensemble))...),
            () -> sample(model, 0; quick..., nchains),
            seed -> sample(model, seed; kwargs..., sampler, nchains))
    end

    function measure(chn)
        s = turing_summary(chn)
        s = DataFrame(name = s.parameters, ess = ifelse.(s.std .> 1e-12, s.ess, NaN), rhat = s.rhat)
        seconds = vec(collect(Float64, chn.info.stop_time .- chn.info.start_time))
        length(seconds) == size(chn, 3) || error("no time for each chain")
        internal(name) = skipmissing(vec(chn[name].data))
        (; chains = size(chn, 3), num_samples = size(chn, 1), time_columns(seconds)..., ess_columns(s)...,
            divergent = Int(sum(internal(:numerical_error))),
            max_treedepth = count(>=(10), internal(:tree_depth)),
            leapfrog_steps = Int(sum(internal(:n_steps))))
    end
    elapsed(x) = Support.turing_elapsed(x)
    const LABEL = "turing"
else
    # Four chains at the same time, joined into one result
    function sample(model, t, seed; nchains, kwargs...)
        tasks = map(1:nchains) do c
            Threads.@spawn Support.dhmc_sample(model, t; kwargs..., nchains = 1, rng = Xoshiro(100seed + c))
        end
        rs = fetch.(tasks)
        DHMCResult(t, first(rs).names, reduce(vcat, [r.chains for r in rs]), reduce(vcat, [r.elapsed for r in rs]))
    end

    function dhmc_sample(model, t; nchains = 4, rng = nothing, kwargs...)
        remember((typeof(model), typeof(t), get(kwargs, :ad, :ForwardDiff)),
            () -> Support.dhmc_sample(model, t; kwargs..., nchains, (rng === nothing ? (;) : (; rng))...),
            () -> sample(model, t, 0; kwargs..., nchains, ndraws = 10),
            seed -> sample(model, t, seed; kwargs..., nchains))
    end

    function measure(r)
        s = dhmc_summary(r)
        s = DataFrame(name = s.parameters, ess = s.ess, rhat = s.rhat)
        trees = tree_summary(r)
        (; chains = length(r.chains), num_samples = size(first(r.chains).posterior_matrix, 2),
            time_columns(r.elapsed)..., ess_columns(s)...,
            divergent = trees.termination_counts.divergence,
            max_treedepth = trees.termination_counts.max_depth,
            leapfrog_steps = sum(x -> x.steps, reduce(vcat, [ch.tree_statistics for ch in r.chains])))
    end
    elapsed(x) = Support.dhmc_elapsed(x)
    const LABEL = "dhmc"
end

# Run the fit of the notebook, and keep what is needed to time it later. `quick` compiles what
# is left for the four chains at the same time
function remember(types, fit_notebook, quick, run)
    state = copy(Random.default_rng())
    r = @timed fit_notebook()
    copy!(Random.default_rng(), state)
    compile_s = get!(COMPILED, types, r.compile_time)
    FITS[elapsed(r.value)] = (; quick, run, compile_s)
    r.value
end

# --- Stan

function measure_stan(fit)
    t = CmdStan.stan_metadata(fit).timing
    warmup = [x["Warm-up"] for x in t]
    sampling = [x["Sampling"] for x in t]
    s = DataFrame(CmdStan.stan_summary(fit))
    # Only the variables of the `parameters` block, which every sampler has
    pars = CmdStan.parameter_names(fit.model)
    s = s[[any(p -> n == p || startswith(n, p * "["), pars) for n in s.name], :]
    hmc = CmdStan.method_variables(fit)
    depth = something(fit.method.max_depth, 10)
    (; chains = length(t), num_samples = something(fit.method.num_samples, 1000),
        time_columns(warmup .+ sampling)...,
        warmup_max_s = maximum(warmup), sampling_max_s = maximum(sampling),
        ess_columns(DataFrame(name = s.name, ess = s.ESS_bulk, rhat = s.R_hat))...,
        divergent = Int(sum(hmc.divergent__)),
        max_treedepth = count(>=(depth), hmc.treedepth__),
        leapfrog_steps = Int(sum(hmc.n_leapfrog__)))
end

time_stan(name, prog, data, method; kwargs...) = begin
    stan_name = replace(name, r"[^A-Za-z0-9_]" => "_") * "s"
    build_s = @elapsed sm = CmdStan.StanModel(stan_name, prog; cache = false)
    push!(BUILDS, (; notebook = NB, model = name, build_s = round(build_s; digits = 2)))
    fit = repeat_runs(k -> CmdStan.stan(sm, method; data, kwargs..., seed = k), measure_stan, name, data)
    (; fit, build_s, model = sm)
end

function time_julia(name, data, post)
    haskey(FITS, elapsed(post)) || error("the draws of $name are not of a fit in the notebook")
    (; quick, run, compile_s) = FITS[elapsed(post)]
    quick()
    repeat_runs(run, measure, name, data; compile_s = round(compile_s; digits = 2))
end

# Called by the notebook for every model that is compared: time it here
function compare_with_stan(name, prog, data, post; method = CmdStan.Sample(),
        params = Symbol.(names(post)), seed = nothing, kwargs...)
    state = copy(Random.default_rng())
    r = (; fit = nothing, build_s = missing, model = nothing)
    try
        if SAMPLER == "stan"
            r = time_stan(name, prog, data, method; kwargs...)
        else
            time_julia(name, data, post)
        end
    catch err
        err isa InterruptException && rethrow()
        failed(name, 0, err)
    end
    copy!(Random.default_rng(), state)
    save()
    # What the notebook shows. Without a Stan run its draws are compared with themselves
    stan_post = r.fit === nothing ? post : posterior_df(r.fit)
    comparison = insertcols!(compare_posteriors(post, stan_post, params;
        labels = (LABEL, "stan")), 1, :model => name)
    timing = (model = String(name), julia_s = elapsed(post), stan_compile_s = r.build_s)
    (; comparison, timing, r.fit, r.model)
end

# --- the notebook

# The notebooks activate their project in ~/.julia/dev; keep the one given by --project
is_activate(ex) = ex isa Expr && ex.head === :call && ex.args[1] == :(Pkg.activate)
strip_activate(ex) = is_activate(ex) ? nothing :
    ex isa Expr ? Expr(ex.head, map(strip_activate, ex.args)...) : ex

function save()
    mkpath(OUT)
    for (what, rows) in ("runs" => RUNS, "builds" => BUILDS, "failures" => FAILURES)
        isempty(rows) || CSV.write(joinpath(OUT, "$(NB)_$what.csv"), DataFrame(rows))
    end
end

end # module

using REPL

# The notebook finds these before the ones exported by the support package
const compare_with_stan = Timing.compare_with_stan
@static if ARGS[1] == "turing"
    const turing_sample = Timing.turing_sample
else
    const dhmc_sample = Timing.dhmc_sample
end

# Build and run a small model first, so that the first one of the notebook is like the others
if Timing.SAMPLER == "stan"
    let m = Timing.CmdStan.StanModel("first_build", "parameters { real x; } model { x ~ std_normal(); }"; cache = false)
        Timing.measure_stan(Timing.CmdStan.stan(m, Timing.CmdStan.Sample(); data = (N = 1,), seed = 1))
    end
end

println("===== ", Timing.SAMPLER, "  ", basename(Timing.NOTEBOOK), "  ", Timing.now())
Timing.Random.seed!(1)
include(ex -> REPL.softscope(Timing.strip_activate(ex)), Timing.NOTEBOOK)
let models = length(unique(r.model for r in Timing.RUNS)), n = length(Timing.RUNS)
    if isempty(Timing.FAILURES)
        println("===== done: $models models, $n runs  ", Timing.now())
    else
        println("===== FAILED: $(length(Timing.FAILURES)) failures; $models models, $n runs  ", Timing.now())
        exit(1)
    end
end
