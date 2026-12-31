"""
    RegressionAndOtherStories

The datasets and the functions shared by the three Regression and Other Stories
notebook projects: RegressionAndOtherStoriesCmdStanPluto,
RegressionAndOtherStoriesDHMCPluto and RegressionAndOtherStoriesTuringPluto.

It holds the ROS datasets (`ros_datadir`) and exports the functions of StatBookSuiteTools.jl
that the notebooks use, and share with those of other books (`posterior_df`, `model_summary`,
`link`, `lppd`, `psisloo`, …). The code for each sampler and the plotting functions load with
these packages:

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

# The functions that the notebooks of several book suites share
using StatBookSuiteTools

"""
    ros_datadir(parts...)

Path to a Regression and Other Stories dataset shipped with this package.

### Example
```julia
hibbs = CSV.read(ros_datadir("ElectionsEconomy", "hibbs.csv"), DataFrame)
```
"""
ros_datadir(parts...) = normpath(joinpath(@__DIR__, "..", "data", "ROS", parts...))

# The functions of StatBookSuiteTools.jl that the notebooks use
export
    # draws and summaries
    posterior_df,
    fit_summary,
    distr,
    model_summary,
    summary_value,
    compare_posteriors,
    link,
    scale_df_cols!,
    jitter,
    # samplers
    compare_with_stan,
    cmdstan_info,
    DHMCResult,
    dhmc_sample,
    draws_array,
    dhmc_summary,
    tree_summary,
    dhmc_elapsed,
    DHMCQuap,
    dhmc_quap,
    turing_sample,
    turing_summary,
    sampler_summary,
    turing_elapsed,
    TuringQuap,
    turing_quap,
    # log probabilities and model comparison
    logistic,
    logsumexp,
    log1pexp,
    softmax,
    logaddexp,
    log1mexp,
    binomial_logit_lpmf,
    poisson_log_lpmf,
    categorical_logit_lpmf,
    neg_binomial_2_log_lpmf,
    ordered_logistic_lpmf,
    loglik,
    lppd,
    psisloo,
    pk_qualify,
    waic,
    var2,
    # plots and notebooks
    trankplot,
    plot_chains,
    getellipsepoints,
    notebook_layout,
    default_figure_resolution

export
    ros_datadir

end # module
