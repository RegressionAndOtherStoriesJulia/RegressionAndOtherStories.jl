# DynamicHMC results in the layout the notebooks use for CmdStan.jl fits.

"""
    posterior_df(r::DHMCResult) -> DataFrame

The draws as a `DataFrame` with one column per parameter element, chains
stacked; the same layout as `posterior_df` of a CmdStan.jl fit, so
`model_summary` and the plotting code work unchanged. The elapsed time of the
run is kept as the metadata `"dhmc_elapsed"` (see [`dhmc_elapsed`](@ref)).
"""
function posterior_df(r::DHMCResult)
    A = draws_array(r)
    nd, nc, np = size(A)
    df = DataFrame(reshape(A, nd * nc, np), r.names)
    metadata!(df, "dhmc_elapsed", dhmc_elapsed(r); style = :note)
end
