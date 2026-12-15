# RegressionAndOtherStories.jl v2.0.0: release notes

To use with the registration comment on the release commit:

```
@JuliaRegistrator register

Release notes:

<the text below>
```

## Breaking changes

RegressionAndOtherStories.jl v2 is the shared base of the three ROS notebook projects (CmdStan, DynamicHMC and Turing). Each project's support package re-exports it and adds the code for its own sampler. v2 holds the datasets and the functions the notebooks use; everything else is gone.

### Removed functions
* Data helpers: `ros_path`, `ros_data`, `armm_datadir` and the constant `ROS`. `ros_datadir` and `arm_datadir` remain.
* `lin`, `errorbars_mean`, `errorbars_draws`, `zscore_transform`, `nested_column_to_array`, `hpdi`, `PI`, `estimparam`, `meanlowerupper`, `simulate`, `logprob`.
* Plotting: `pairplot`, `plot_model_coef`, `plot_models`.
* The causal-graph and GraphViz functions: `PCDAG`, `FCIDAG`, `GESDAG`, `create_pcalg_gauss_dag`, `create_pcalg_cmi_dag`, `create_fci_dag`, `create_ges_dag`, `skeleton_graph`, `all_paths`, `gvplot`, `to_gv`, `create_png_image`, …
* The StanSample.jl integration and the Turing extension. Stan results are now CmdStan.jl results.

### Removed dependencies and re-exports
* No longer depends on StanSample, GLM, Parameters, Requires, CausalInference, GraphViz or CairoMakie.
* No longer re-exports DelimitedFiles, Unicode, OrderedCollections, CategoricalArrays, DataStructures, NamedTupleTools, Dates or MetaGraphs. RegressionAndOtherStoriesCmdStanPlutoSupport 0.3 still re-exports them, as the DynamicHMC and Turing support packages will, so the notebooks need no change.

### Data
* `data/` now holds the 49 datasets the notebooks read (66 MB, down from 151 MB). The raw ROS-Examples and ARM files are no longer shipped.
* The scripts that made the derived datasets from ROS-Examples are in `scripts/`.
* `healthdata.csv` is replaced by the corrected version the notebooks use.

### Julia
* Requires Julia 1.11 or later.

## New

* Results as `DataFrame`s:
  * `posterior_df`, `fit_summary` and `distr`, generic functions. CmdStan.jl methods load with `using CmdStan`; the support packages add methods for DynamicHMC and Turing results.
  * `posterior_df(fit; nested = true)` gives one column per Stan program variable.
* Summaries: `summary_value` and `compare_posteriors`.
* Model comparison: `loglik`, `lppd`, `psisloo`, `pk_qualify`, `waic` and `var2`.
* Stan-style log mass functions on the linear-predictor scale: `binomial_logit_lpmf`, `poisson_log_lpmf`, `categorical_logit_lpmf`, `neg_binomial_2_log_lpmf` and `ordered_logistic_lpmf`. The StatsFuns functions `logistic`, `logsumexp`, `log1pexp`, `softmax`, `logaddexp` and `log1mexp` are also exported.
* `notebook_layout` sets a Pluto notebook's page width.
* `getellipsepoints` no longer needs Makie.

## Unchanged

`ros_datadir`, `arm_datadir`, `jitter`, `link`, `model_summary`, `scale_df_cols!` and `default_figure_resolution` work as before. `trankplot` and `plot_chains` do too, once Makie or CairoMakie is loaded.

Most of the shared functions are copied from StatisticalRethinking.jl v6. RegressionAndOtherStories.jl does not depend on it, so changes made for the Statistical Rethinking projects don't affect the ROS notebooks.
