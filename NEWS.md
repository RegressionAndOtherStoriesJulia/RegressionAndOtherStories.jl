# RegressionAndOtherStories.jl: versions

## Version 4.1.0

1. The functions, and the code for each sampler, come from [StatBookSuiteTools.jl](https://github.com/StatisticalRethinkingJulia/StatBookSuiteTools.jl), which the ARM, SR and ROS suites share. The same names are exported, and the notebooks' `using` lines stay the same.
2. `turing_sample` no longer keeps the last warmup step as the first draw of each chain, so its results change slightly.
3. `dhmc_sample` rejects steps where the model throws a `DomainError`, as Stan does, looks for a valid starting point, takes a starting point per chain and a `delta`, and checks the compiled ReverseDiff tape.

## Version 4.0.0

1. The code of the three support packages (RegressionAndOtherStoriesCmdStanPlutoSupport, RegressionAndOtherStoriesDHMCPlutoSupport and RegressionAndOtherStoriesTuringPlutoSupport) is now in RegressionAndOtherStories.jl, as package extensions: it loads with `using CmdStan`, `using DynamicHMC` or `using Turing, MCMCChains`. [Using a sampler](https://regressionandotherstoriesjulia.github.io/RegressionAndOtherStories.jl/dev/samplers/) has an example of each.
2. Breaking: the support packages work with v3 only. [Moving from the support packages](https://regressionandotherstoriesjulia.github.io/RegressionAndOtherStories.jl/dev/samplers/#Moving-from-the-support-packages) lists what changes, such as the packages they re-exported.
3. `dhmc_summary` and `turing_summary` can select parameters, and a function called without its sampler says which package to load.

## Version 3.0.0

1. Breaking: `arm_datadir` and the datasets of Gelman and Hill's *Data Analysis Using Regression and Multilevel/Hierarchical Models* (`data/ARM/`) are removed. The notebooks for that book, which were the only ones to read them, are now in the [ARMModelingJulia](https://github.com/ARMModelingJulia) projects; [ARMModeling.jl](https://github.com/ARMModelingJulia/ARMModeling.jl) has the same files and its own `arm_datadir`. Nothing else changed.

## Version 2.0.2

1. Documentation: a page on testing the notebooks (the `ROS_` variables and the comparison with Stan); Results per chapter in the format of StatisticalRethinking.jl, with models, largest |z| and timings per chapter for DynamicHMC and Turing, from a fresh run of all notebooks; the per-chapter differences from the book on the Open items page.
2. `results/`: the results of every model and the scripts that produced them.
3. `data/README.md`: the contents, original sources and license of the datasets.
4. The version history moved from the README to NEWS.md. No changes to the code.

## Version 2.0.1

1. Documentation: the [docs site](https://regressionandotherstoriesjulia.github.io/RegressionAndOtherStories.jl/stable/) has the projects, results and open items per chapter, references and the function reference, including the methods of the CmdStan and Makie extensions; the README is a summary.
2. `trankplot` and `plot_chains` have docstrings with their arguments.

## Version 2.0.0

1. RegressionAndOtherStories.jl becomes the shared base of the three support packages: it holds the datasets the notebooks read (from the CmdStan support package, with the scripts that made them from ROS-Examples) and the functions the notebooks share. It no longer depends on other packages of the ROS or Statistical Rethinking sets.
2. Breaking: the v0.19 support functions, the `Requires` and StanSample.jl code, the raw ROS-Examples and ARM data files, and `ros_path`, `ros_data`, `armm_datadir` are removed. See `docs/v2_plan.md`.

## Version 1.0.0

1. RegressionAndOtherStories.jl becomes the overview package of the RegressionAndOtherStoriesJulia projects.

Earlier versions are described in the git history.
