# RegressionAndOtherStories.jl

[Regression and Other Stories](https://avehtari.github.io/ROS-Examples/) (ROS) by Andrew Gelman, Jennifer Hill and Aki Vehtari teaches applied regression through worked examples, with R code (rstanarm, brms) and data in [ROS-Examples](https://github.com/avehtari/ROS-Examples). The [RegressionAndOtherStoriesJulia](https://github.com/RegressionAndOtherStoriesJulia) organization offers three Julia projects that work through those examples, chapter by chapter, in [Pluto](https://plutojl.org) notebooks.

RegressionAndOtherStories.jl is the shared base of these projects. It holds the ROS and ARM datasets the notebooks read (`ros_datadir`, `arm_datadir`) and the functions the notebooks share. Each project has a support package that re-exports RegressionAndOtherStories.jl and adds only the code for its own sampler.

!!! note
    v2 is breaking. The v0.19 support functions that v1 still contained, and the raw ROS-Examples and ARM files no notebook reads, are gone; [docs/v2_plan.md](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStories.jl/blob/main/docs/v2_plan.md) lists what was removed and why. RegressionAndOtherStories.jl does not depend on StatisticalRethinking.jl: the functions started there, but ROS keeps its own copy, so changes made for the Statistical Rethinking projects don't affect the ROS notebooks.

## The projects

| Project | Sampler | Support package |
|:--|:--|:--|
| [RegressionAndOtherStoriesCmdStanPluto.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesCmdStanPluto.jl) | [CmdStan.jl](https://github.com/StanJulia/CmdStan.jl) | [RegressionAndOtherStoriesCmdStanPlutoSupport.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesCmdStanPlutoSupport.jl) |
| [RegressionAndOtherStoriesDHMCPluto.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesDHMCPluto.jl) | [DynamicHMC.jl](https://github.com/tpapp/DynamicHMC.jl) | [RegressionAndOtherStoriesDHMCPlutoSupport.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesDHMCPlutoSupport.jl) |
| [RegressionAndOtherStoriesTuringPluto.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesTuringPluto.jl) | [Turing.jl](https://github.com/TuringLang/Turing.jl) | [RegressionAndOtherStoriesTuringPlutoSupport.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesTuringPlutoSupport.jl) |

**RegressionAndOtherStoriesCmdStanPluto** is the reference project. Its models are Stan programs with the priors of the book's rstanarm (`stan_glm`, `stan_polr`, …) and brms calls, so their results can be compared with the book's output. Where the book fits with maximum likelihood (`glm`, `lm`), the notebooks use GLM.jl. Its 36 ROS notebooks cover chapters 1 to 22 and appendix A, plus the health expenditure example, and were checked against the book: its examples, figures and numbers. It also has notebooks for a few chapters of Gelman and Hill's *Data Analysis Using Regression and Multilevel/Hierarchical Models* (ARM).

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

## The support packages

RegressionAndOtherStories.jl v2 holds the datasets the notebooks read, with the scripts that made them from ROS-Examples, and the functions all three projects use: `link`, `model_summary`, `summary_value`, `compare_posteriors`, `lppd`, `psisloo`, `waic`, the Stan-style `*_lpmf` functions, `notebook_layout` and `getellipsepoints` (see [Functions](@ref)). Package extensions add `trankplot` and `plot_chains` (with Makie) and, with CmdStan.jl loaded, `posterior_df` (with `nested = true` for one column per program variable), `fit_summary`, `distr` and `loglik` for Stan results.

Each support package re-exports RegressionAndOtherStories.jl, so a notebook needs one `using` line, and adds what is unique to its sampler:

* **RegressionAndOtherStoriesCmdStanPlutoSupport**: a thin wrapper that also re-exports CmdStan.jl.
* **RegressionAndOtherStoriesDHMCPlutoSupport**: DynamicHMC.jl and TransformVariables.jl, with `dhmc_sample`, `dhmc_summary`, `dhmc_quap` and `posterior_df` of their results.
* **RegressionAndOtherStoriesTuringPlutoSupport**: Turing.jl, with `turing_sample`, `turing_summary`, `turing_quap` and `posterior_df` of their results.

The DHMC and Turing packages also have `compare_with_stan`, which runs the Stan version of a model next to its translation once CmdStan.jl is loaded.

Each support package has its own documentation, with its contents, an example and the reference of its functions: [CmdStan](https://regressionandotherstoriesjulia.github.io/RegressionAndOtherStoriesCmdStanPlutoSupport.jl/dev/), [DynamicHMC](https://regressionandotherstoriesjulia.github.io/RegressionAndOtherStoriesDHMCPlutoSupport.jl/dev/) and [Turing](https://regressionandotherstoriesjulia.github.io/RegressionAndOtherStoriesTuringPlutoSupport.jl/dev/).

So the organization has three layers: RegressionAndOtherStories.jl (datasets, shared functions, extensions), the three support packages (one per sampler), and the notebook projects.

## Running the notebooks

Each project is a Julia environment with chapter-by-chapter Pluto notebooks. Installing a project pulls in both RegressionAndOtherStories.jl and the support package for its sampler; you do not add them yourself. The example uses the CmdStan project; for the others, replace `CmdStan` by `DHMC` or `Turing`.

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

To use them with a sampler, add that sampler's support package instead; it re-exports RegressionAndOtherStories.jl.

## License

The code in this package is released under the [MIT License](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStories.jl/blob/main/LICENSE.md). The data files in `data/` come from [ROS-Examples](https://github.com/avehtari/ROS-Examples) and the examples of Gelman and Hill's ARM book, and remain under the terms of their original sources; [data/README.md](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStories.jl/blob/main/data/README.md) names the sources, as far as they are known.
