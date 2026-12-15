# Plotting functions, loaded with `using Makie` or `using CairoMakie`.

module MakieExt

using RegressionAndOtherStories
import RegressionAndOtherStories: trankplot, plot_chains
using RegressionAndOtherStories.CategoricalArrays: categorical, cut, levelcode
using Makie

function trankplot(df::DataFrame, param::AbstractString;
        bins=40, n_draws=1000, n_chains=4, n_eff=0, kwargs...)

    nt_args = (n_draws=n_draws, n_chains=n_chains)
    ranks = RegressionAndOtherStories.rank_vector(df[:, param], nt_args)
    
    f = Figure(;size =  default_figure_resolution)
    if n_eff > 0
        ax = Axis(f[1, 1]; 
            title="Trankplot of parameter $(param) (n_eff = $(n_eff))")
    else
        ax = Axis(f[1, 1])
    end
    
    Makie.xlims!(ax, 1, 41)
    colors = [:black, :green, :blue, :red]

    for j in 1:4
        bv = RegressionAndOtherStories.bin_vector(ranks[:, j], 40)
        # Quantile bin index of the first 40 values (was parsed from the "Qn: ..." label,
        # which CategoricalArrays 1 no longer produces)
        s = levelcode.(cut(bv, 40))[1:40]
        for i in 1:40
            lines!([Float64(i), Float64(i+1)], [s[i], s[i]]; color=colors[j])
            if i == 1
                lines!([Float64(i), Float64(i)], [20, s[i]]; color=colors[j])
                lines!([Float64(i+1), Float64(i+1)], [s[i], s[i+1]]; color=colors[j])
            elseif i < 40
                lines!([Float64(i+1), Float64(i+1)], [s[i], s[i+1]]; color=colors[j])
            elseif i == 40
                lines!([Float64(i+1), Float64(i+1)], [s[i], 20]; color=colors[j])
            end
        end
    end
    f
end

function plot_chains(df::DataFrame, pars::Vector{Symbol};
    no_of_chains=4, no_of_draws=1000, kwargs...)

    dft = deepcopy(df)

    dft[!, :chain] = repeat(collect(1:no_of_chains); inner=no_of_draws)
    dft[!, :chain] = categorical(dft.chain)

    fig = Figure(;size =  default_figure_resolution)
    for i in 1:length(pars)
        ax = Axis(fig[i, 1]; ylabel="$(pars[i])", xlabel="Iteration", title="Traces")
        for j in 1:no_of_chains
            plt = lines!(dft[dft.chain .== j, pars[i]])
        end
        ax = Axis(fig[i, 2]; ylabel="pdf", xlabel="$(pars[i])", title="Density $(pars[i])")
        for j in 1:no_of_chains
            U = kde(dft[dft.chain .== j, pars[i]]; kwargs...)
            den = lines!(U.x, U.density)
            xs = LinRange(minimum(U.x), maximum(U.x), length(U.density))
            ys_low = zeros(length(U.density))
            ys_high = U.density
            band!(xs, ys_low, ys_high; color=:lightgrey)
        end
    end
    return fig
end

end # module
