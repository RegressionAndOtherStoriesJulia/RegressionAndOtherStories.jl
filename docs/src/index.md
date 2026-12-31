# RegressionAndOtherStories.jl

[Regression and Other Stories](https://avehtari.github.io/ROS-Examples/) (ROS) by Andrew Gelman, Jennifer Hill and Aki Vehtari teaches applied regression through worked examples, with R code (rstanarm, brms) and data in [ROS-Examples](https://github.com/avehtari/ROS-Examples). The [RegressionAndOtherStoriesJulia](https://github.com/RegressionAndOtherStoriesJulia) organization offers three Julia projects that work through those examples, chapter by chapter, in [Pluto](https://plutojl.org) notebooks.

RegressionAndOtherStories.jl is the shared base of these projects. It holds the ROS datasets the notebooks read (`ros_datadir`) and gives them their functions. Those come from [StatBookSuiteTools.jl](https://github.com/StatisticalRethinkingJulia/StatBookSuiteTools.jl), which this suite shares with those of other books. The code for each sampler loads with that sampler's package (see [Using a sampler](@ref)).

!!! note
    v4 takes in the code of the three support packages, which are no longer needed (see [Moving from the support packages](@ref)).

    v3 removes `arm_datadir` and the datasets of Gelman and Hill's ARM book, which are now in [ARMModeling.jl](https://github.com/ARMModelingJulia/ARMModeling.jl). v2 was breaking too: the v0.19 support functions that v1 still contained, and the raw ROS-Examples and ARM files no notebook reads, are gone; [docs/v2_plan.md](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStories.jl/blob/main/docs/v2_plan.md) lists what was removed and why. RegressionAndOtherStories.jl does not depend on StatisticalRethinking.jl: since v4.1 both take the functions they share from StatBookSuiteTools.jl. ROS allows one minor version of it, and moves to the next when its notebooks have been checked, so a change made for another book doesn't reach the ROS notebooks unnoticed.

## The projects

| Project | Sampler |
|:--|:--|
| [RegressionAndOtherStoriesCmdStanPluto.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesCmdStanPluto.jl) | [CmdStan.jl](https://github.com/StanJulia/CmdStan.jl) |
| [RegressionAndOtherStoriesDHMCPluto.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesDHMCPluto.jl) | [DynamicHMC.jl](https://github.com/tpapp/DynamicHMC.jl) |
| [RegressionAndOtherStoriesTuringPluto.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesTuringPluto.jl) | [Turing.jl](https://github.com/TuringLang/Turing.jl) |

**RegressionAndOtherStoriesCmdStanPluto** is the reference project. Its models are Stan programs with the priors of the book's rstanarm (`stan_glm`, `stan_polr`, …) and brms calls, so their results can be compared with the book's output. Where the book fits with maximum likelihood (`glm`, `lm`), the notebooks use GLM.jl. Its 36 ROS notebooks cover chapters 1 to 22 and appendix A, plus the health expenditure example, and were checked against the book: its examples, figures and numbers.

**RegressionAndOtherStoriesDHMCPluto** translates the Stan models of the CmdStan notebooks into plain Julia log densities, sampled with DynamicHMC.jl's NUTS.

**RegressionAndOtherStoriesTuringPluto** translates the same models into Turing.jl.

Both cover the 36 ROS notebooks of the CmdStan project, plus a getting-started notebook. As in the [StatisticalRethinking](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/dev/) projects, their notebooks end with the Stan version of their models, so that both can be run and their posteriors compared. Every translated model is compared with its Stan version; their `docs/Todo.md` lists the result per notebook.

How the three compare, chapter by chapter, is in [Results per chapter](@ref); where the CmdStan notebooks still differ from the book is in [Open items per chapter](@ref).

The earlier projects [ROSStanPluto.jl](https://github.com/RegressionAndOtherStoriesJulia/ROSStanPluto.jl) (StanSample.jl) and [ROSTuringPluto.jl](https://github.com/RegressionAndOtherStoriesJulia/ROSTuringPluto.jl) use RegressionAndOtherStories.jl v0.x. They are superseded by the projects above.

## Which project to use

* To follow the book with the models it runs (rstanarm and brms are front ends to Stan), use the **CmdStan** project. It needs a CmdStan installation.
* To see the models written out in Julia, without a modelling language, use the **DynamicHMC** project.
* To use a probabilistic programming language in Julia, use the **Turing** project.

All three run on Julia 1.11 or later.

## RegressionAndOtherStories.jl

RegressionAndOtherStories.jl holds the datasets the notebooks read, with the scripts that made them from ROS-Examples, and exports the functions of StatBookSuiteTools.jl that the projects use: `link`, `model_summary`, `summary_value`, `compare_posteriors`, `lppd`, `psisloo`, `waic`, the Stan-style `*_lpmf` functions, `notebook_layout` and `getellipsepoints` (see [Functions](@ref)).

Code that needs a heavy package is a package extension of StatBookSuiteTools.jl, which loads with that package:

* the samplers: CmdStan.jl, DynamicHMC.jl and Turing.jl; see [Using a sampler](@ref);
* the plotting functions `trankplot` and `plot_chains`, with Makie.

So the organization has two layers: RegressionAndOtherStories.jl and the notebook projects. Below them is StatBookSuiteTools.jl, with the code that several book suites share. Until v3 there was a layer in between, with a support package for each sampler; see [Moving from the support packages](@ref).

## Running the notebooks

Each project is a Julia environment with chapter-by-chapter Pluto notebooks. Installing a project pulls in RegressionAndOtherStories.jl and the packages of its sampler; you do not add them yourself. The example uses the CmdStan project; for the others, replace `CmdStan` by `DHMC` or `Turing`.

1. Clone the project into `~/.julia/dev` (the notebooks activate the environment at that path) and install its dependencies:

   ```
   $ cd ~/.julia/dev
   $ git clone https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesCmdStanPluto.jl.git RegressionAndOtherStoriesCmdStanPluto
   $ cd RegressionAndOtherStoriesCmdStanPluto
   $ julia --project=. -e 'using Pkg; Pkg.instantiate()'
   ```

2. Start Pluto from an environment that includes it, e.g. Julia's default environment (add it once with `julia -e 'using Pkg; Pkg.add("Pluto")'`):

   ```
   $ cd notebooks
   $ julia -e 'using Pluto; Pluto.run()'
   ```

3. Pluto opens in your browser. Type `./` in the `open a file` box and pick a notebook collection and a notebook.

The CmdStan project also needs a [CmdStan](https://mc-stan.org/docs/cmdstan-guide/installation.html) installation, with the environment variable `CMDSTAN` set to its folder. Each project's README has more details. To check that the notebooks run, see [Testing the notebooks](@ref). For maintainers, [Suite notes](@ref) relates the ROS repositories to the guidelines shared by the three book suites.

## Using RegressionAndOtherStories.jl on its own

The datasets and shared functions can be used without the notebooks, e.g. for updating the functions:

```julia
] add RegressionAndOtherStories
```

```julia
using RegressionAndOtherStories
hibbs = CSV.read(ros_datadir("ElectionsEconomy", "hibbs.csv"), DataFrame)
```

To use them with a sampler, also add and load the packages of that sampler: CmdStan.jl; DynamicHMC.jl and TransformVariables.jl; or Turing.jl and MCMCChains.jl. See [Using a sampler](@ref).

## License

The code in this package is released under the [MIT License](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStories.jl/blob/main/LICENSE.md). The data files in `data/` come from [ROS-Examples](https://github.com/avehtari/ROS-Examples) and remain under the terms of their original sources; [data/README.md](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStories.jl/blob/main/data/README.md) names the sources, as far as they are known.
