# Sampling with DynamicHMC.jl, loaded with `using DynamicHMC`.

module DynamicHMCExt

using RegressionAndOtherStories
using RegressionAndOtherStories: flat_names, flat_values, summary_df
import RegressionAndOtherStories: posterior_df, dhmc_sample, draws_array,
    dhmc_summary, tree_summary, dhmc_quap
using DynamicHMC, LogDensityProblems, TransformVariables, TransformedLogDensities
using LogDensityProblemsAD: ADgradient
import ForwardDiff
import ReverseDiff
import Optim

include("sampling.jl")
include("results.jl")
include("quap.jl")

end # module
