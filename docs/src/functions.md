# Functions

The datasets and functions of RegressionAndOtherStories.jl. The functions come from [StatBookSuiteTools.jl](https://github.com/StatisticalRethinkingJulia/StatBookSuiteTools.jl) and are exported here.

```@docs
RegressionAndOtherStories
```

## Datasets

```@docs
ros_datadir
```

## Posteriors and summaries

`posterior_df`, `fit_summary` and `distr` get their methods when the package of the sampler is loaded; see [Using a sampler](@ref).

```@docs
posterior_df
fit_summary
distr
model_summary
summary_value
compare_posteriors
link
scale_df_cols!
jitter
```

## Log probabilities and model comparison

```@docs
binomial_logit_lpmf
poisson_log_lpmf
categorical_logit_lpmf
neg_binomial_2_log_lpmf
ordered_logistic_lpmf
loglik
lppd
psisloo
pk_qualify
waic
var2
```

## CmdStan.jl

These need `using CmdStan`.

```@docs
compare_with_stan
cmdstan_info
```

## DynamicHMC.jl

These need `using DynamicHMC`.

```@docs
dhmc_sample
DHMCResult
dhmc_quap
DHMCQuap
dhmc_summary
draws_array
tree_summary
dhmc_elapsed
```

## Turing.jl

These need `using Turing, MCMCChains`. [`draws_array`](@ref) also works on `Chains`.

```@docs
turing_sample
turing_quap
TuringQuap
turing_summary
sampler_summary
turing_elapsed
```

## Plotting and notebooks

`trankplot` and `plot_chains` need `using Makie` or `using CairoMakie`.

```@docs
trankplot
plot_chains
getellipsepoints
notebook_layout
default_figure_resolution
```
