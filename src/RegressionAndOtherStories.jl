"""
    RegressionAndOtherStories

The datasets and the functions shared by the three Regression and Other Stories
notebook projects: RegressionAndOtherStoriesCmdStanPluto,
RegressionAndOtherStoriesDHMCPluto and RegressionAndOtherStoriesTuringPluto.

It holds the ROS datasets (`ros_datadir`) and the functions the notebooks share
(`model_summary`, `link`, `lppd`, `psisloo`, …). The code for each sampler and the plotting
functions live in package extensions, which load with these packages:

* `using CmdStan`: `posterior_df`, `fit_summary`, `distr` and `loglik` for CmdStan.jl results,
  `compare_with_stan`, `cmdstan_info`;
* `using DynamicHMC`: `dhmc_sample`, `dhmc_quap` and the functions for their results;
* `using Turing, MCMCChains`: `turing_sample`, `turing_quap` and the functions for their results;
* `using Makie` or `using CairoMakie`: the plotting functions.
"""
module RegressionAndOtherStories

using Reexport

@reexport using CSV, DataFrames, Distributions
@reexport using StatsBase, Statistics, Random, LinearAlgebra
@reexport using NamedArrays, KernelDensity, LaTeXStrings, Graphs

using PSIS: PSIS
using MCMCDiagnosticTools: ess_rhat
using StatsFuns: logistic, logsumexp, log1pexp, softmax, logaddexp, log1mexp
using SpecialFunctions: loggamma, logabsbinomial
using CategoricalArrays: CategoricalArrays
using DocStringExtensions: SIGNATURES

"""
Default figure size used by the plotting functions and the notebooks.
"""
default_figure_resolution = (1100, 600)

"""
    ros_datadir(parts...)

Path to a Regression and Other Stories dataset shipped with this package.

### Example
```julia
hibbs = CSV.read(ros_datadir("ElectionsEconomy", "hibbs.csv"), DataFrame)
```
"""
ros_datadir(parts...) = normpath(joinpath(@__DIR__, "..", "data", "ROS", parts...))

"""
    jitter(x, j = 0.5)

`x` plus a random draw from `Uniform(-j, j)`, to spread overlapping points in a
plot.
"""
jitter(x, j = 0.5) = x + rand(Uniform(-j, j))

# Generic functions the sampler extensions add methods to
include("interface.jl")

include("general/link.jl")
include("general/model_summary.jl")
include("general/summary_value.jl")
include("general/scale.jl")
include("general/compare_posteriors.jl")
include("general/layout.jl")

# Log probabilities and model comparison
include("loo/lpmf.jl")
include("loo/lppd.jl")
include("loo/psis.jl")
include("loo/loglik.jl")

# Functions of the sampler extensions: stubs, and what needs no sampler package
include("samplers/draws.jl")
include("samplers/dhmc.jl")
include("samplers/turing.jl")
include("samplers/quap.jl")
include("samplers/stan.jl")

include("plotting/ellipse.jl")
# Internal utilities for the plotting extension
include("plotting/bin_vector.jl")
include("plotting/rank_vector.jl")
# Function stubs filled in by the Makie extension
include("plotting/stubs.jl")

function __init__()
    Base.Experimental.register_error_hint(extension_error_hint, MethodError)
end

export
    ros_datadir,
    jitter,
    default_figure_resolution,
    logistic,
    logsumexp,
    log1pexp,
    softmax,
    logaddexp,
    log1mexp,
    summary_value,
    notebook_layout,
    binomial_logit_lpmf,
    poisson_log_lpmf,
    categorical_logit_lpmf,
    neg_binomial_2_log_lpmf,
    ordered_logistic_lpmf

end # module
