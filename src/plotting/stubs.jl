# Stubs for the plotting functions; the MakieExt extension (`using Makie` or
# `using CairoMakie`) adds the methods.

"""
    trankplot(df::DataFrame, param::AbstractString; bins = 40, n_draws = 1000, n_chains = 4, n_eff = 0)

A trank plot of `param`: the histograms of the ranks of its draws, one line per
chain. Chains that mix well give overlapping, flat lines.

`df` holds the draws with the chains stacked (as `posterior_df` returns them);
`n_draws` is the number of draws per chain, `n_chains` the number of chains, and
`n_eff`, when positive, is shown in the title. The plot shows 4 chains, with 40
bins (`bins` is not used yet). Returns a Makie `Figure`.

Needs `using Makie` or `using CairoMakie`: the MakieExt extension adds the method.
"""
function trankplot() end

"""
    plot_chains(df::DataFrame, pars::Vector{Symbol}; no_of_chains = 4, no_of_draws = 1000, kwargs...)

The trace and the density of each chain, for each parameter in `pars`.

`df` holds the draws with the chains stacked (as `posterior_df` returns them),
`no_of_draws` per chain. Other keyword arguments go to KernelDensity.jl's `kde`.
Returns a Makie `Figure`.

Needs `using Makie` or `using CairoMakie`: the MakieExt extension adds the method.
"""
function plot_chains() end

export
    trankplot,
    plot_chains
