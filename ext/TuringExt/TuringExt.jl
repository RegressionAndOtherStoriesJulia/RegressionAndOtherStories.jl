# Sampling with Turing.jl, loaded with `using Turing, MCMCChains`.

module TuringExt

using RegressionAndOtherStories
using RegressionAndOtherStories: flat_names, flat_values, unflatten, summary_df
import RegressionAndOtherStories: posterior_df, turing_sample, draws_array,
    turing_summary, sampler_summary, turing_elapsed, turing_quap
using Turing
using Turing: DynamicPPL
using MCMCChains: Chains
import ForwardDiff
import ReverseDiff      # for `AutoReverseDiff`

include("sampling.jl")
include("results.jl")
include("quap.jl")

end # module
