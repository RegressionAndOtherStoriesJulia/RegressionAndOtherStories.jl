# Turing.jl results in the layout the notebooks use for CmdStan.jl fits.

# Stan-style column names: "b[1]" -> "b.1", "S[1, 2]" -> "S.1.2"; the factor
# of a Cholesky parameter (LKJCholesky), "L.L[2, 1]", -> "L.2.1".
stan_name(s) = replace(replace(string(s), r"\.[LU]\[" => "["),
    r"[\[\]]" => (m -> m == "[" ? "." : ""), ", " => ".", "," => ".")

"""
    posterior_df(chn::Chains) -> DataFrame

The draws of the parameters as a `DataFrame`, one column per parameter element,
chains stacked: the layout of `posterior_df` of a CmdStan.jl fit, with Stan-style
names (`"b.1"` for Turing's `b[1]`, `"S.1.2"` for `S[1, 2]`), so `model_summary`,
the plotting functions and `compare_posteriors` work unchanged. The elapsed time
of the run is kept as the metadata `"turing_elapsed"` (see [`turing_elapsed`](@ref)).
"""
function posterior_df(chn::Chains)
    ps = names(chn, :parameters)
    v = chn[ps].value.data                   # draws × parameters × chains
    X = reduce(vcat, [v[:, :, c] for c in axes(v, 3)])
    df = DataFrame(Matrix{Float64}(X), stan_name.(ps))
    metadata!(df, "turing_elapsed", turing_elapsed(chn); style = :note)
end

function draws_array(chn::Chains)
    ps = names(chn, :parameters)
    permutedims(Array{Float64}(chn[ps].value.data), (1, 3, 2))
end

turing_summary(chn::Chains, pars = nothing) =
    summary_df(draws_array(chn), stan_name.(names(chn, :parameters)), pars)

function sampler_summary(chn::Chains)
    has(s) = s in names(chn, :internals)
    col(s, c) = vec(chn[s].data[:, c])
    nc = size(chn, 3)
    DataFrame(chain = 1:nc,
        acceptance_rate = [has(:acceptance_rate) ? mean(col(:acceptance_rate, c)) : missing for c in 1:nc],
        tree_depth = [has(:tree_depth) ? mean(col(:tree_depth, c)) : missing for c in 1:nc],
        divergences = [has(:numerical_error) ? Int(sum(col(:numerical_error, c))) : missing for c in 1:nc],
        step_size = [has(:step_size) ? last(col(:step_size, c)) : missing for c in 1:nc])
end

function turing_elapsed(chn::Chains)
    info = chn.info
    (haskey(info, :start_time) && haskey(info, :stop_time)) || return missing
    sum(info.stop_time .- info.start_time)
end
