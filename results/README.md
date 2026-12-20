# Results of the notebook runs

The table in `docs/src/results.md` comes from these files. Every ROS notebook of RegressionAndOtherStoriesDHMCPluto (`dhmc/`) and RegressionAndOtherStoriesTuringPluto (`turing/`) was run with the Stan comparison on (`ROS_STAN=true`), one at a time, on one Apple Silicon Mac with Julia 1.13.5 and CmdStan 2.40, on 20 December 2026.

Per notebook (named by its number, e.g. `10.01`; `A` for appendix A):

* `<nb>_cmp.csv`: `compare_posteriors` of every model: posterior mean and sd of each parameter with DynamicHMC or Turing and with Stan, and z = (mean − mean_Stan) / sd_Stan.
* `<nb>_time.csv`: `stan_timing`: elapsed seconds of the DynamicHMC or Turing run (`dhmc_s`, `turing_s`), of the CmdStan run (`stan_s`), Stan's own time for its 4 chains summed (`stan_chains_s`) and compiling the Stan program (`stan_compile_s`).
* `<nb>_nb.txt`: elapsed seconds of the whole notebook.
* `A_mode.csv`: appendix A's mode next to the one of Stan's optimizer.

Notebooks without models have only `_nb.txt`.

To run them again, with both projects and their support packages cloned in `~/.julia/dev`, and CmdStan.jl in an environment stacked on the load path (see [Testing the notebooks](https://regressionandotherstoriesjulia.github.io/RegressionAndOtherStories.jl/dev/testing/)):

```
./runall.sh ~/.julia/dev/RegressionAndOtherStoriesDHMCPluto dhmc
./runall.sh ~/.julia/dev/RegressionAndOtherStoriesTuringPluto turing
```

`runall.sh` skips notebooks that already have results; delete the folder for a fresh run. It writes a log per notebook and `progress.txt`, with the exit code and the system load after each notebook (not committed). `collect.jl` runs one notebook and writes its files. `chapters.jl` builds the per-chapter table; run it with a project that has CSV.jl and DataFrames.jl, e.g. `julia --project=$HOME/.julia/dev/RegressionAndOtherStoriesDHMCPluto chapters.jl`. It also counts the open items per chapter in RegressionAndOtherStoriesCmdStanPluto's `docs/Todo.md`, and prints the models at or above 0.1 and the slowest ones.
