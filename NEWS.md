# RegressionAndOtherStories.jl: versions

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
