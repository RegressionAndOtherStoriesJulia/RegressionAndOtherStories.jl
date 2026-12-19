# Testing the notebooks

Each notebook project has a test script, `test/runtests.jl`, that runs its notebooks from top to bottom, each in its own Julia process, and records one test per notebook. It works the same way in the CmdStan, DHMC and Turing projects.

The test checks that every cell runs without an error. It does not check plots or interactive behaviour, and it does not compare results with the book; those comparisons are in [Results per chapter](@ref).

## Running the test

Run it from the project's folder. This example uses the CmdStan project; for the others, replace `CmdStan` by `DHMC` or `Turing`:

```
$ cd ~/.julia/dev/RegressionAndOtherStoriesCmdStanPluto
$ julia --project=. test/runtests.jl
```

This runs all notebooks of the project, which can take an hour or more. The first line shows how many notebooks were selected and where their logs are; the results follow when all of them have finished:

```
Running 2 notebooks, 4 at a time (logs in /var/folders/.../jl_O4vYbS).
ok           46s  ROS/02.01-Data and Measurement.jl
ok           21s  ROS/02.02-Health expenditure.jl
Test Summary: | Pass  Total  Time
Notebooks     |    2      2  0.0s
```

The cells run in the order in which they are saved in the file, not in Pluto's dependency order, so a cell must come after the cells it uses.

A notebook that fails is marked `FAILED` or `TIMED OUT`, with the path of its log and, if there is one, the start of the error message.

## The ROS variables

Environment variables control the run:

| Variable | Meaning | Default |
|:--|:--|:--|
| `ROS_NOTEBOOKS` | which notebooks to run | all |
| `ROS_NTASKS` | number of notebooks run at the same time | 4 |
| `ROS_TIMEOUT` | seconds allowed per notebook | 1200 (CmdStan), 2400 (DHMC, Turing) |
| `ROS_STAN` | `true`: also run the Stan comparisons (DHMC and Turing only) | `false` |
| `ROS_SLOW` | `true`: also run the slow notebooks; `false`: skip them (DHMC and Turing only) | `false`, or `true` when `ROS_NOTEBOOKS` is set |

Put them in front of the command to set them for that run only. The examples below are run from the project's folder.

### ROS\_NOTEBOOKS: select notebooks

A notebook runs if its path below `notebooks/` contains the given text. Upper and lower case matter. Several texts are separated by commas; a notebook then needs to match only one of them.

One notebook:

```
$ ROS_NOTEBOOKS="ROS/11.02" julia --project=. test/runtests.jl
```

All notebooks of chapter 11:

```
$ ROS_NOTEBOOKS="ROS/11" julia --project=. test/runtests.jl
```

Chapters 4, 5 and 13:

```
$ ROS_NOTEBOOKS="ROS/04,ROS/05,ROS/13" julia --project=. test/runtests.jl
```

Only the notebooks of Gelman and Hill's ARM book (CmdStan project):

```
$ ROS_NOTEBOOKS="ARM/" julia --project=. test/runtests.jl
```

Include the folder, as in `ROS/14`: the text `14` alone matches any path with 14 in it. If no notebook matches, the script stops with an error. A text in a list that matches nothing is not reported as long as another one does match, so check the number of notebooks on the first line.

### ROS\_NTASKS: notebooks at the same time

Each notebook is a separate Julia process, so running fewer at a time needs less memory. Turing notebooks need the most; on a computer with 16 GB, use 2:

```
$ ROS_NTASKS=2 julia --project=. test/runtests.jl
```

One at a time, e.g. when the timings matter:

```
$ ROS_NTASKS=1 ROS_NOTEBOOKS="ROS/13" julia --project=. test/runtests.jl
```

### ROS\_TIMEOUT: time per notebook

A notebook that takes longer is stopped and counts as a failure. Notebook 17.02 is by far the slowest; on a slow computer, its Turing version can need more than the default. This allows 90 minutes:

```
$ ROS_TIMEOUT=5400 ROS_NOTEBOOKS="ROS/17.02" julia --project=. test/runtests.jl
```

### ROS\_STAN: compare with Stan

The DHMC and Turing notebooks list the Stan version of their models, but do not run it unless `ROS_STAN` is `true`. That needs CmdStan.jl in Julia's default environment (add it once with `julia -e 'using Pkg; Pkg.add("CmdStan")'`) and a [CmdStan](https://mc-stan.org/docs/cmdstan-guide/installation.html) installation:

```
$ ROS_STAN=true ROS_NOTEBOOKS="ROS/08" julia --project=. test/runtests.jl
```

`ROS_STAN` is read by the notebooks themselves, so it also works in Pluto, where you can see the comparison:

```
$ ROS_STAN=true julia -e 'using Pluto; Pluto.run()'
```

Or set `compare_stan` to `true` in a notebook's `compare_stan` cell. The notebooks of the CmdStan project always run Stan and ignore `ROS_STAN`.

`test/check_notebook.jl` runs one notebook and prints the comparison:

```
$ ROS_STAN=true julia --project=. test/check_notebook.jl "notebooks/ROS/00-Getting started.jl"
```

### ROS\_SLOW: the slow notebooks

The DHMC and Turing projects list their slow notebooks in `test/slow_notebooks.txt` (now only 17.02). A run of all notebooks skips them, unless `ROS_SLOW` is `true`:

```
$ ROS_SLOW=true julia --project=. test/runtests.jl
```

A run with `ROS_NOTEBOOKS` includes the slow notebooks it selects, unless `ROS_SLOW` is `false`.

### From the Julia REPL

Where the shell has no `NAME=value command` form, as on Windows, set the variables in Julia. Start it with `julia --project=.` in the project's folder:

```julia
withenv("ROS_NOTEBOOKS" => "ROS/04,ROS/05", "ROS_NTASKS" => "2") do
    include("test/runtests.jl")
end
```

## On GitHub

Each project's *Notebooks* workflow runs the same script every Sunday, and can be started by hand from the project's Actions page. It uses `ROS_NOTEBOOKS` to split the notebooks over four parallel jobs. The DHMC and Turing workflows install CmdStan and set `ROS_STAN`, so they also run the Stan comparisons. The weekly run includes the slow notebooks; a run started by hand does so unless its `slow` box is unchecked. If a job fails, its notebook logs are attached to the run.

## Tests of the packages

RegressionAndOtherStories.jl and the support packages have their own tests, of their functions. Run them with Julia's package manager, e.g.:

```julia
using Pkg
Pkg.test("RegressionAndOtherStories")
```
