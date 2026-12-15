# RegressionAndOtherStories.jl

The datasets and shared functions of the three Regression and Other Stories
notebook projects.

```@docs
RegressionAndOtherStories
```

## Datasets

```@docs
ros_datadir
arm_datadir
```

## Posteriors and summaries

The methods for CmdStan.jl results are loaded with `using CmdStan`.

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

## Plotting and notebooks

`trankplot` and `plot_chains` need `using Makie` or `using CairoMakie`.

```@docs
trankplot
plot_chains
getellipsepoints
notebook_layout
default_figure_resolution
```
