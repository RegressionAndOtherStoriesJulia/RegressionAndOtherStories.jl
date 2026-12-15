# Plan: RegressionAndOtherStories.jl v2.0.0 and the three support packages

Status: 15 December 2026. Decisions R1–R6 taken as recommended (section 5);
R1 was then reversed: RegressionAndOtherStories.jl v2 does not depend on
StatisticalRethinking.jl, and R4 and R6 changed with it. Steps 1–5 and 7 are
done on branches that are pushed but not merged (section 6); the registrations
(step 6) are open.

This plan follows the StatisticalRethinking.jl v6 plan
(`StatisticalRethinking.jl/docs/v6_plan.md`) and reuses its structure.

## Goal

RegressionAndOtherStories.jl v2 becomes the shared base of the three ROS
notebook projects. The three support packages keep only the code that belongs
to their own sampler.

* **RegressionAndOtherStories.jl v2** holds the datasets the notebooks read,
  `ros_datadir` and `arm_datadir`, and the functions that all three notebook
  projects use.
* **RegressionAndOtherStoriesCmdStanPlutoSupport**,
  **RegressionAndOtherStoriesDHMCPlutoSupport** and
  **RegressionAndOtherStoriesTuringPlutoSupport** keep only code that is
  unique to CmdStan, DynamicHMC or Turing.
* Every function that a package keeps is used by its notebooks: shared code in
  all three projects, support code in its own project.
* Most of the shared code is already in StatisticalRethinking.jl v6, file for
  file. RegressionAndOtherStories.jl v2 takes its own copy of the part the ROS
  notebooks use, so it does not depend on StatisticalRethinking.jl
  (decision R1, revised).

## 1. Where things stand

These are the versions surveyed:

* RegressionAndOtherStories.jl v1.0.0, commit `bfe1a65`
* CmdStan support v0.2.0, commit `dc56fdc` (registered)
* DHMC support v0.1.0, commit `ee970c1` (not registered)
* Turing support v0.1.0, commit `87582d9` (not registered)
* StatisticalRethinking.jl v6.0.0, branch `v6`, commit `81da2969` (not yet
  registered)

### 1.1 RegressionAndOtherStories.jl v1

* Its README already says that the support functions and datasets of v0.19
  are still in v1 and will be dropped in v2. No notebook in the three projects
  loads RegressionAndOtherStories.jl; they all load their own support package.
* `src/` and `ext/` hold about 2430 lines: the v0.19 helpers (`General/`,
  `PlottingSupport/`, `CausalInferenceSupport/`, `GraphVizSupport/`,
  `Utilities/`), `Maintenance/reset_notebooks.jl`, and `Require/` folders.
* It still loads its extensions with `Requires` (`@require` blocks for Makie,
  StanSample, CausalInference and GraphViz), and has a `StanExt` for
  StanSample.jl, which no current project uses.
* `data/` is 151 MB: 53 files in `ROS/` (120 MB), 263 in `ARM/` (31 MB) and an
  empty `ARMM/`. Many are raw ROS-Examples and ARM files (`.asc`, `.inp`,
  `.dta`, `.sfun`, `.ps`, `.pdf`, …).
* The README's project table is out of date: it still describes the DynamicHMC
  and Turing projects as "getting-started notebook only".

### 1.2 The support packages: two lineages

The source files were compared by name across the four packages, with the
package names normalised, using checksums.

* **RegressionAndOtherStories.jl ≈ CmdStan support.** The CmdStan package was
  made from RegressionAndOtherStories.jl v0.19. It has the same layout
  (`General/`, `PlottingSupport/`, `Require/Makie/`), still uses `Requires`
  for its extensions, and adds `Stan/results.jl`, `lppd.jl` and `psis.jl`.
* **DHMC = Turing support.** These two were made from the StatisticalRethinking
  DHMC and Turing support packages, and have that layout (`general/`,
  `comparison/`, `causal/`, `plotting/`, `notebook/`).

| Part | ROS.jl | CmdStan | DHMC | Turing | State |
|---|:-:|:-:|:-:|:-:|---|
| `data/` (49 files, 66 MB) | – | ✓ | ✓ | ✓ | byte-identical in the three support packages (1.4) |
| bin_vector, errorbars, jitter, nested_columns | ✓ | ✓ | ✓ | ✓ | identical in all four |
| hpdi, PI, link, logprob, simulate, model_summary, rank_vector | ✓ | ✓ | ✓ | ✓ | two versions: ROS.jl = CmdStan, DHMC = Turing |
| estimparam, lin, meanlowerupper | ✓ | ✓ | ✓ | ✓ | three versions (ROS.jl, CmdStan, DHMC = Turing) |
| zscore_transform | ✓ | ✓ | ✓ | ✓ | CmdStan = DHMC = Turing; ROS.jl differs |
| lppd, psis (psisloo, waic, pk_qualify) | – | ✓ | ✓ | ✓ | identical |
| plotting (plot_chains, trankplot, pairplot, plot_model_coef, cov_ellipse) | src + Require | src + Require | stubs + MakieExt | stubs + MakieExt | two implementations |
| `ext/` MakieExt, GraphVizExt, CausalInferenceExt | ✓ | ✓ | ✓ | ✓ | two versions: ROS.jl = CmdStan (loaded with `Requires`), DHMC = Turing (package extensions) |
| `posterior_df`, `fit_summary`, `distr` for a `StanResult` / `QuapResult` | – | src/Stan/results.jl | ext/CmdStanExt.jl | ext/CmdStanExt.jl | three copies; only CmdStan's `posterior_df` has the `nested` keyword |
| `summary_value` | – | Stan/results.jl | general/summary_value.jl | stan/stubs.jl | same function in three files |
| `compare_models`, `loglik` | – | – | ✓ | ✓ | DHMC and Turing only |
| `*_lpmf` (5 functions) | – | – | ✓ | ✓ | DHMC = Turing, byte-identical |
| `compare_posteriors`, `compare_with_stan` | – | – | ✓ | ✓ | differ only in labels and timing columns |
| sampling, quap, `Regression` | – | – | dhmc/ | turing/ | one implementation per sampler |

So roughly 1500 lines of source code are kept three or four times over, and
the 66 MB of data three times (plus the 151 MB in RegressionAndOtherStories.jl).

### 1.3 Overlap with StatisticalRethinking.jl v6

The DHMC support package's files were compared with StatisticalRethinking.jl
v6 (branch `v6`). These files are byte-identical apart from the package name:

* `general/`: PI, estimparam, hpdi, link, logprob, meanlowerupper,
  model_summary, simulate, summary_value;
* `comparison/`: lppd, psis, sample_dataframe; `dhmc/lpmf.jl`;
* `causal/` dag, dag_types; `plotting/stubs.jl`; `notebook/layout.jl`;
  `utilities/` bin_vector, rank_vector;
* `ext/` MakieExt, GraphVizExt.

They differ in `compare_models`, `scale.jl` (v6 dropped `scale!`),
`CausalInferenceExt` and `CmdStanExt` (v6 has the Stan-result methods in it).

Not in StatisticalRethinking.jl v6, so specific to ROS: `ros_datadir`,
`arm_datadir`, `jitter`, `errorbars_mean`, `errorbars_draws`,
`zscore_transform`, `nested_column_to_array`, `lin`, and the `nested` keyword
of `posterior_df(::StanResult)`.

### 1.4 What the notebooks call

Calls to every function the four packages define and export were counted in
the notebooks: 46 CmdStan (36 ROS, 10 ARM), 37 DHMC and 37 Turing notebooks.
Stan program text, Markdown and comments were left out, and only calls
(`f(` and `f.(`) were counted, so words like "Regression" in titles do not
count. The tables give the number of calls, with the number of notebooks in
brackets.

**Used by all three projects:**

| Function | CmdStan | DHMC | Turing |
|---|---|---|---|
| `ros_datadir` | 69 (32) | 66 (32) | 66 (32) |
| `arm_datadir` | 10 (7) | 1 (1) | 1 (1) |
| `default_figure_resolution` | 127 (29) | 96 (23) | 96 (23) |
| `model_summary` | 69 (36) | 54 (31) | 54 (31) |
| `posterior_df` | 80 (38) | 59 (31) | 59 (31) |
| `summary_value` | 65 (15) | 54 (12) | 54 (12) |
| `link` | 12 (3) | 8 (2) | 8 (2) |
| `lppd` | 8 (7) | 8 (7) | 8 (7) |
| `psisloo` | 10 (8) | 9 (7) | 9 (7) |
| `pk_qualify` | 9 (8) | 8 (7) | 8 (7) |
| `getellipsepoints` | 4 (2) | 4 (2) | 4 (2) |
| `plot_chains` | 5 (3) | 3 (2) | 3 (2) |
| `trankplot` | 1 (1) | 1 (1) | 1 (1) |

**Used by one project only:**

| Project | Functions |
|---|---|
| CmdStan | `fit_summary` 40 (15), `jitter` 3 (1), `waic` 2 (1), `scale_df_cols!` 1 (1), `posterior_df(…; nested = true)` 8 (3 ARM notebooks) |
| DHMC | `dhmc_sample` 58 (31), `dhmc_summary` 20 (11), `dhmc_quap` 4 (3), `tree_summary` 1, `transformation` 1 |
| Turing | `turing_sample` 58 (31), `turing_summary` 20 (11), `turing_quap` 4 (3), `sampler_summary` 1 |

**Used by DHMC and Turing, but not by CmdStan:**

* `compare_with_stan` 63 (31) in each;
* `loglik` (2 notebooks; the CmdStan notebooks define their own);
* `binomial_logit_lpmf`, `poisson_log_lpmf`, `neg_binomial_2_log_lpmf`,
  `ordered_logistic_lpmf`; in the CmdStan notebooks these appear only inside
  Stan program text;
* `log1pexp`, `logistic`, `log1mexp`, `logaddexp` (re-exported from StatsFuns);
* `notebook_layout` (1 notebook).

**Defined but never called in any notebook:**

* general: `hpdi`, `PI`, `lin`, `logprob`, `meanlowerupper`, `estimparam`,
  `simulate`, `errorbars_mean`, `errorbars_draws`, `zscore_transform`,
  `nested_column_to_array`;
* plotting: `plot_model_coef`, `pairplot`;
* all DAG functions (`DAG`, `create_*_dag`, `gvplot`, `to_gv`, `all_paths`,
  `adjustment_sets`, …): ROS does not use causal graphs;
* `ros_path`, `ros_data`, `armm_datadir`, the constant `ROS`;
* DHMC and Turing: `Regression`, `OrderedVector`, `quap_summary`,
  `draws_array`, `pointwise_loglik`, `compare_models`, `categorical_logit_lpmf`,
  `softmax`, `logsumexp`, `distr`, `turing_model`; `compare_posteriors`,
  `dhmc_elapsed` and `turing_elapsed` are called internally by
  `compare_with_stan`.

### 1.5 Data files

* The notebooks read 39 different files through `ros_datadir` and
  `arm_datadir` (plus one loop over `Storable`). They are all in the support
  packages' `data/` (49 files: 42 in `ROS/`, 7 in `ARM/`), which is identical
  in all three.
* The CmdStan support package's `scripts/` (`ch11data.jl` … `ch22data.jl`)
  made several of these files from ROS-Examples.
* RegressionAndOtherStories.jl's `data/` is a different selection:
  * it lacks many files the notebooks read (`Arsenic/wells.csv`,
    `Childcare/cc2.csv`, `Coop/coop.csv`, `Gay/*.csv`, …);
  * it has raw files the notebooks do not read (65 MB in `ROS/`, most of the
    31 MB in `ARM/`);
  * `HealthExpenditure/healthdata.csv` differs in 8 rows. The support version
    is the one corrected to ROS-Examples (CmdStan support v0.1.1).

## 2. Target layout

### 2.1 RegressionAndOtherStories.jl v2.0.0

```
RegressionAndOtherStories.jl/
  data/                  the support packages' data/ (section 3)
  scripts/               the chNNdata.jl scripts that made the derived datasets
  src/
    RegressionAndOtherStories.jl   ros_datadir, arm_datadir, jitter; re-exports
                                   CSV, DataFrames, Distributions, StatsBase, …
    interface.jl         posterior_df, fit_summary, distr (methods in the
                         extensions and the support packages)
    general/             link, model_summary, summary_value, scale_df_cols!,
                         compare_posteriors, notebook_layout
    loo/                 the Stan-style *_lpmf functions, lppd, psisloo,
                         pk_qualify, waic, loglik
    plotting/            getellipsepoints, the trankplot and plot_chains stubs
  ext/
    CmdStanExt.jl        posterior_df (with `nested`), fit_summary, distr,
                         loglik for StanResult and QuapResult
    MakieExt.jl          trankplot, plot_chains
  test/
```

* The functions are copied from StatisticalRethinking.jl v6, limited to the 18
  that the ROS notebooks and support packages call (out of its 65 exports), with
  the internal helpers they need.
* It re-exports the same packages StatisticalRethinking.jl v6 does (CSV,
  DataFrames, Distributions, StatsBase, Statistics, Random, LinearAlgebra,
  NamedArrays, KernelDensity, LaTeXStrings, Graphs) and the StatsFuns
  functions, so the notebooks' names don't change.
* The `nested` keyword of `posterior_df(::StanResult)` is in its own
  `CmdStanExt` (R4).
* **Removed:** all of the v1 `src/` and `ext/` (including `Require/`, the
  `Requires` and StanSample dependencies, `Maintenance/reset_notebooks.jl`),
  the functions nothing uses (R5), and the raw data (R3).
* Julia compat `1.11`, the same as the notebook projects.

**Why not depend on StatisticalRethinking.jl** (R1 as first decided): ROS is
essentially finished, while StatisticalRethinking.jl keeps changing for its own
book. With the dependency, a change made there (a summary's rounding or
columns, a default) would reach every ROS notebook, and all of them would need
rechecking; compat bounds only guard against declared breaking changes. It
would also widen the ROS namespace with every new SR export. The cost of the
copy is about 500 lines that rarely change; a fix in one copy can be ported to
the other when needed.

### 2.2 RegressionAndOtherStoriesCmdStanPlutoSupport (next version 0.3.0)

* Depends on `RegressionAndOtherStories = "2"` and CmdStan, and does
  `@reexport using RegressionAndOtherStories, CmdStan`. CmdStan being loaded
  makes the Stan-result methods active.
* Its own code: `fit_summary` and `waic` come from the base, so little or
  nothing is left. It stays as the "environment" package of the CmdStan
  notebooks (R2), so their `using` cell does not change.
* Its `data/`, `scripts/` (moved to the base), `General/`, `PlottingSupport/`,
  `CausalInferenceSupport/`, `GraphVizSupport/`, `Require/`, `Stan/`,
  `Utilities/` and `ext/` all go, and so do `Requires` and its other
  dependencies.

### 2.3 RegressionAndOtherStoriesDHMCPlutoSupport (first registered version)

* Depends on `RegressionAndOtherStories = "2"` and does
  `@reexport using RegressionAndOtherStories`, plus DynamicHMC and friends, as
  now.
* Keeps `dhmc/`: `DHMCResult`, `dhmc_sample`, `dhmc_summary`, `tree_summary`,
  `dhmc_elapsed`, `DHMCQuap`, `dhmc_quap`, `transformation`, and
  `posterior_df(::DHMCResult)`, `posterior_df(::DHMCQuap)`.
* Keeps `compare_with_stan` in a slimmer `ext/CmdStanExt.jl`.
* Drops everything that moved to the base, and the unused `Regression`,
  `OrderedVector`, `quap_summary`, `draws_array`, `pointwise_loglik` (R5).

### 2.4 RegressionAndOtherStoriesTuringPlutoSupport (first registered version)

This mirrors the DHMC package: it keeps `turing_sample`, `turing_summary`,
`sampler_summary`, `turing_elapsed`, `TuringQuap`, `turing_quap`, the
`posterior_df` methods for Turing results and `compare_with_stan`, and
re-exports Turing.

Since neither package is registered yet, their first registered versions are
already the slim ones. That is a reason to keep holding their registration
until this plan is done.

## 3. Data

1. The support packages' 49 files are the reference (R3): the notebook results
   were produced with them, and `healthdata.csv` there is the corrected
   version. They move into RegressionAndOtherStories.jl's `data/`, in the same
   `ROS/` and `ARM/` folders, so `ros_datadir("HDI", "hdi.csv")` keeps
   working.
2. The CmdStan support package's `scripts/` move along, so every derived file
   can be made again from ROS-Examples.
3. The raw ROS-Examples and ARM files in v1's `data/` that no notebook reads go
   (about 85 MB). They stay in the git history and in ROS-Examples itself.
4. The empty `ARMM/` and `armm_datadir` go.
5. Add `data/README.md`: each file, the chapter that uses it, its source
   (ROS-Examples as is, or made by a script) and the CSV conventions.
6. `ros_datadir(parts...)` and `arm_datadir(parts...)` keep their form,
   `normpath(@__DIR__, "..", "data", "ROS", parts...)`. Since the
   support packages re-export RegressionAndOtherStories.jl, the notebooks'
   calls then resolve to its `data/`.

## 4. Order of work

Each step leaves all three notebook projects running.

1. **`nested` keyword** for `posterior_df(::StanResult)` (R4). Done on
   StatisticalRethinking.jl's `v6` branch first, then copied into
   RegressionAndOtherStories.jl's own `CmdStanExt`.
2. **RegressionAndOtherStories.jl, branch `v2`.**
   * Set the version to 2.0.0.
   * Replace `src/` and `ext/` with section 2.1.
   * Replace `data/` (section 3) and move the data scripts.
   * New tests: every file in `data/` reads with `CSV.read`, and
     `ros_datadir` / `arm_datadir` resolve.
3. **CmdStan support package, branch `v0.3`.**
   * Depend on RegressionAndOtherStories.jl through `[sources]`.
   * Delete the moved code and run its tests.
   * Run all 46 CmdStan notebooks (`test/runtests.jl`) and compare them with
     the current results.
4. **DHMC and Turing support packages, the same way.**
   * Then run all DHMC and Turing notebooks with `ROS_STAN=true`
     (`ROS_SLOW=true` included). The largest |z| per notebook, as recorded in
     each project's `docs/Todo.md`, should not change: the models and seeds
     are the same.
5. **Notebooks.** Changes only where names change. With the re-export, each
   notebook's `using RegressionAndOtherStoriesXPlutoSupport` cell stays as it
   is. Check that no notebook relied on a dropped function (section 1.4).
6. **Register, in this order:**
   1. RegressionAndOtherStories.jl v2.0.0, breaking, with release notes that
      list the removed v1 functions and data;
   2. the CmdStan support package 0.3.0, then the DHMC and Turing support
      packages, each with compat `RegressionAndOtherStories = "2"`;
   3. remove the temporary `[sources]` entries before each registration, and
      from the notebook projects afterwards.
7. **Docs and READMEs.**
   * The RegressionAndOtherStories.jl README describes v2 as the shared base
     ("data and shared functions; the support packages add the sampler"), and
     its project table and per-chapter results are brought up to date: all
     chapters are now translated in the DynamicHMC and Turing projects.
   * Each support README shrinks to its sampler-specific functions.
   * The notebook projects' READMEs say that the support packages are
     registered, and drop the "clone next to the project" note.

## 5. Decisions (taken 15 December 2026)

* **R1 (revised).** RegressionAndOtherStories.jl v2 does not depend on
  StatisticalRethinking.jl: it holds its own copy of the functions the ROS
  notebooks use (section 2.1). First decided the other way (`@reexport using
  StatisticalRethinking`, one copy of the shared code); reversed because changes
  made for the Statistical Rethinking projects would then require rechecking
  all ROS notebooks.
* **R2.** RegressionAndOtherStoriesCmdStanPlutoSupport stays, as a thin
  wrapper that re-exports RegressionAndOtherStories.jl and CmdStan.
  This is the same as StatisticalRethinking's D2.
* **R3.** The support packages' 49 data files are the reference, and
  RegressionAndOtherStories.jl v2 ships only those (66 MB instead of 151 MB).
  Keeping the raw files as well would make every install download them.
* **R4.** The `nested` keyword, used by three ARM notebooks, goes into
  RegressionAndOtherStories.jl's `posterior_df(::StanResult)`, so the CmdStan
  support package needs no method of its own. (StatisticalRethinking.jl's `v6`
  branch has it too.)
* **R5.** Unused functions are removed: `lin`, `errorbars_mean`,
  `errorbars_draws`, `zscore_transform`, `nested_column_to_array`, `ros_path`,
  `ros_data`, `armm_datadir`, `ROS`, and in DHMC/Turing `Regression`,
  `OrderedVector`, `quap_summary`, `draws_array`, `pointwise_loglik`.
  Of the StatisticalRethinking.jl v6 functions, those no ROS notebook uses
  (`hpdi`, `PI`, `simulate`, `compare_models`, `pairplot`, `plot_model_coef`,
  the DAG functions, …) are not copied.
* **R6.** The DHMC and Turing support packages are registered only after
  RegressionAndOtherStories.jl v2; with R1 revised they no longer wait for
  StatisticalRethinking.jl v6.

## 6. Implementation notes

The work so far, on branches that are pushed but not merged:

| Repository | Branch | Commit | Result |
|---|---|---|---|
| StatisticalRethinking.jl | `v6` | `d68178b5` | `posterior_df(::StanResult; nested = true)`; not needed by ROS any more, harmless |
| RegressionAndOtherStories.jl | `v2` | `d85af67` | v2.0.0: the data, `ros_datadir`, `arm_datadir`, `jitter` and its own copy of the shared functions; 130 tests pass |
| RegressionAndOtherStoriesCmdStanPlutoSupport | `v0.3` | `48f6e76` | v0.3.0, a thin wrapper; 17 tests pass |
| RegressionAndOtherStoriesDHMCPlutoSupport | `v0.2` | `d0db3af` | v0.2.0, the DynamicHMC code only; 48 tests pass |
| RegressionAndOtherStoriesTuringPlutoSupport | `v0.2` | `7f93497` | v0.2.0, the Turing code only; 48 tests pass |
| RegressionAndOtherStoriesCmdStanPluto | `v0.3` | `e5fd499` | all 46 notebooks run against the self-contained v2 |
| RegressionAndOtherStoriesDHMCPluto | `v0.2` | `c14284f` | all 37 notebooks run with `ROS_STAN=true`, `ROS_SLOW=true` |
| RegressionAndOtherStoriesTuringPluto | `v0.2` | `53c51fa` | the same |

Choices made while implementing:

* The DHMC and Turing support packages take their code from
  StatisticalRethinkingDHMCPlutoSupport and StatisticalRethinkingTuringPlutoSupport
  v0.2 (built on StatisticalRethinking.jl v6), which is identical to theirs apart
  from what StatisticalRethinking.jl now holds.
* `draws_array` and `quap_summary` are used inside the DHMC and Turing code, so
  they stay as internal helpers; they are no longer exported. `transformation`
  and `turing_model` went with `Regression`.
* `ros_path` and `ros_data` are not in the package; the data scripts get them
  from `scripts/ros_examples.jl`.
* The support packages keep re-exporting the packages the notebooks used through
  them before (CategoricalArrays, Dates, DataStructures, NamedTupleTools,
  OrderedCollections, DelimitedFiles, Unicode, and MetaGraphs for CmdStan), so
  the notebooks' `using` cells need no change.
* The DHMC and Turing support tests used `Howell1.csv` from
  StatisticalRethinking.jl for their quadratic-approximation checks; they now
  use the hibbs data, checked against least squares.
* The notebook runs check that every cell executes. A recheck of the Stan
  comparisons of notebooks 09 and 15.02 in both projects gave largest |z| values
  of 0.068 (DynamicHMC) and 0.067 (Turing). These differ from the values in the
  projects' `docs/Todo.md`, as reruns did before this change: the sampler code
  is unchanged, and the Stan side of each comparison is a new fit on each run.
* Until RegressionAndOtherStories.jl v2 is registered, the support packages'
  and the DHMC and Turing projects' CI check out its `v2` branch next to them.
* RegressionAndOtherStories.jl's tests also pass with the lowest version of
  every dependency that `[compat]` allows, on Julia 1.11; the Downgrade workflow
  keeps checking that. A Documentation workflow builds and deploys the docs.
