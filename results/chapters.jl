using CSV, DataFrames, Printf
S = @__DIR__
files = [replace(f, ".jl" => "") for f in readdir(expanduser("~/.julia/dev/RegressionAndOtherStoriesDHMCPluto/notebooks/ROS")) if endswith(f, ".jl")]
key(nb) = startswith(nb, "Appendix") ? "A" : String(split(nb, '-')[1])
ch(k) = k == "A" ? 99 : parse(Int, split(k, '.')[1])
titles = Dict(0=>"Getting started",1=>"Overview",2=>"Data and measurement",
  3=>"Some basic methods in mathematics and probability",4=>"Statistical inference",5=>"Simulation",
  6=>"Background on regression modeling",7=>"Linear regression with a single predictor",
  8=>"Fitting regression models",9=>"Prediction and Bayesian inference",
  10=>"Linear regression with multiple predictors",11=>"Assumptions, diagnostics, and model evaluation",
  12=>"Transformations and regression",13=>"Logistic regression",14=>"Working with logistic regression",
  15=>"Other generalized linear models",16=>"Design and sample size decisions",
  17=>"Poststratification and missing-data imputation",18=>"Causal inference and randomized experiments",
  19=>"Causal inference using regression on the treatment variable",
  20=>"Observational studies with all confounders assumed to be measured",
  21=>"Additional topics in causal inference",22=>"Advanced regression and multilevel models",99=>"Computing in R")
# Open items per chapter, from the CmdStan project's Todo.md: "- [ ] 11.02: ..." or "- [ ] 13, 14: ..."
open_items = Dict{Int,Int}()
for l in eachline(expanduser("~/.julia/dev/RegressionAndOtherStoriesCmdStanPluto/docs/Todo.md"))
    m = match(r"^- \[ \] ([\d., ]+):", l); m === nothing && continue
    for c in unique(parse(Int, split(strip(x), '.')[1]) for x in split(m[1], ','))
        open_items[c] = get(open_items, c, 0) + 1
    end
end
function agg(p, col)
    d = Dict{Int,Any}()
    for k in key.(files)
        c = ch(k); nm, mz, ts, st = get(d, c, (0, 0.0, 0.0, 0.0))
        f = joinpath(S, p, k * "_cmp.csv")
        if isfile(f)
            df = CSV.read(f, DataFrame); nm += length(unique(df.model))
            z = filter(isfinite, collect(skipmissing(abs.(df.z)))); isempty(z) || (mz = max(mz, maximum(z)))
        end
        t = joinpath(S, p, k * "_time.csv")
        if isfile(t); tdf = CSV.read(t, DataFrame); ts += sum(tdf[!, col]); st += sum(tdf.stan_chains_s); end
        d[c] = (nm, mz, ts, st)
    end
    d
end
D = agg("dhmc", :dhmc_s); T = agg("turing", :turing_s)
fz(n, z) = n == 0 ? "–" : @sprintf("%.2f", z)
ft(n, x) = n == 0 ? "–" : x >= 100 ? @sprintf("%.0f", x) : @sprintf("%.1f", x)
println("| Chapter | Book vs CmdStan: open | DHMC vs Stan: models, max \\|z\\| | Turing vs Stan: models, max \\|z\\| | DHMC (s) | Turing (s) | Stan chains (s) |")
println("|:--|:-:|:-:|:-:|--:|--:|--:|")
tot = zeros(6)
for c in sort(collect(keys(D)))
    d = D[c]; t = T[c]; o = get(open_items, c, 0)
    println("| $(c == 99 ? "A" : c). $(titles[c]) | $(c == 0 ? "–" : o) | $(d[1]), $(fz(d[1], d[2])) | $(t[1]), $(fz(t[1], t[2])) | $(ft(d[1], d[3])) | $(ft(t[1], t[3])) | $(ft(d[1], d[4])) |")
    tot .+= [o, d[1], t[1], d[3], t[3], d[4]]
end
@printf("| **Total** | | %d | %d | %.0f | %.0f | %.0f |\n", tot[2:end]...)
# For the text below the table: the models at or above 0.1, the slowest ones, and appendix A
for p in ("dhmc", "turing")
    all_m = DataFrame(nb = String[], model = String[], z = Float64[]); all_t = DataFrame(nb = String[], model = String[], s = Float64[], stan = Float64[])
    for k in key.(files)
        f = joinpath(S, p, k * "_cmp.csv")
        isfile(f) && for g in groupby(CSV.read(f, DataFrame), :model)
            push!(all_m, (k, string(g.model[1]), maximum(filter(isfinite, abs.(collect(skipmissing(g.z)))); init = 0.0)))
        end
        f = joinpath(S, p, k * "_time.csv")
        isfile(f) && for r in eachrow(CSV.read(f, DataFrame)); push!(all_t, (k, string(r.model), r[p * "_s"], r.stan_chains_s)); end
    end
    println(stderr, "\n== $p: ", count(<(0.1), all_m.z), " of ", nrow(all_m), " models below 0.1")
    println(stderr, filter(r -> r.z >= 0.1, all_m)); println(stderr, first(sort(all_t, :s; rev = true), 5))
    f = joinpath(S, p, "A_mode.csv"); isfile(f) && println(stderr, CSV.read(f, DataFrame))
end
