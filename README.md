# RegressionAndOtherStories v2

[![CI](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStories.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStories.jl/actions/workflows/CI.yml)
[![Coverage](https://codecov.io/gh/RegressionAndOtherStoriesJulia/RegressionAndOtherStories.jl/branch/main/graph/badge.svg)](https://codecov.io/gh/RegressionAndOtherStoriesJulia/RegressionAndOtherStories.jl)
[![Docs stable](https://img.shields.io/badge/docs-stable-blue.svg)](https://regressionandotherstoriesjulia.github.io/RegressionAndOtherStories.jl/stable)
[![Docs dev](https://img.shields.io/badge/docs-dev-blue.svg)](https://regressionandotherstoriesjulia.github.io/RegressionAndOtherStories.jl/dev)
![Lifecycle](https://img.shields.io/badge/lifecycle-stable-green.svg)

## Purpose

[Regression and Other Stories](https://avehtari.github.io/ROS-Examples/) (ROS) by Andrew Gelman, Jennifer Hill and Aki Vehtari teaches applied regression through worked examples, with R code (rstanarm, brms) and data in [ROS-Examples](https://github.com/avehtari/ROS-Examples). The RegressionAndOtherStoriesJulia organization offers Julia projects that work through those examples, chapter by chapter, in [Pluto](https://plutojl.org) notebooks. Each project has a support package with the functions and datasets its notebooks use.

RegressionAndOtherStories.jl is the shared base of these projects: it holds the ROS and ARM datasets the notebooks read (`ros_datadir`, `arm_datadir`) and the functions the notebooks share (`posterior_df`, `model_summary`, `link`, `lppd`, `psisloo`, the plotting functions, …). It does not depend on StatisticalRethinking.jl: the functions started there, but ROS keeps its own copy, so changes made for the Statistical Rethinking projects don't affect the ROS notebooks. Each project's support package re-exports it and adds the code for its sampler.

> **Note:** v2 is breaking. The v0.19 support functions that v1 still contained (and the raw ROS-Examples and ARM files no notebook reads) are gone; `docs/v2_plan.md` lists what was removed and why.

## The projects

| Project | Sampler | Support package |
|:--|:--|:--|
| [RegressionAndOtherStoriesCmdStanPluto.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesCmdStanPluto.jl) | [CmdStan.jl](https://github.com/StanJulia/CmdStan.jl) | [RegressionAndOtherStoriesCmdStanPlutoSupport.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesCmdStanPlutoSupport.jl) |
| [RegressionAndOtherStoriesDHMCPluto.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesDHMCPluto.jl) | [DynamicHMC.jl](https://github.com/tpapp/DynamicHMC.jl) | [RegressionAndOtherStoriesDHMCPlutoSupport.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesDHMCPlutoSupport.jl) |
| [RegressionAndOtherStoriesTuringPluto.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesTuringPluto.jl) | [Turing.jl](https://github.com/TuringLang/Turing.jl) | [RegressionAndOtherStoriesTuringPlutoSupport.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesTuringPlutoSupport.jl) |

* To follow the book with the models it runs (rstanarm and brms are front ends to Stan), use the **CmdStan** project. It needs a CmdStan installation.
* To see the models written out in Julia, without a modelling language, use the **DynamicHMC** project.
* To use a probabilistic programming language in Julia, use the **Turing** project.

## Documentation

The [documentation](https://regressionandotherstoriesjulia.github.io/RegressionAndOtherStories.jl/dev/) describes the projects and the support packages in more detail, and has:

* [Results per chapter](https://regressionandotherstoriesjulia.github.io/RegressionAndOtherStories.jl/dev/results/): the CmdStan notebooks compared with the book, and DHMC and Turing against Stan;
* [Open items per chapter](https://regressionandotherstoriesjulia.github.io/RegressionAndOtherStories.jl/dev/open_items/): where the CmdStan notebooks still differ from the book;
* [Functions](https://regressionandotherstoriesjulia.github.io/RegressionAndOtherStories.jl/dev/functions/): the reference of RegressionAndOtherStories.jl's functions.

Each support package has its own documentation, with its contents, an example and the reference of its functions: [CmdStan](https://regressionandotherstoriesjulia.github.io/RegressionAndOtherStoriesCmdStanPlutoSupport.jl/dev/), [DynamicHMC](https://regressionandotherstoriesjulia.github.io/RegressionAndOtherStoriesDHMCPlutoSupport.jl/dev/) and [Turing](https://regressionandotherstoriesjulia.github.io/RegressionAndOtherStoriesTuringPlutoSupport.jl/dev/).

## Running the notebooks

Each project is a Julia environment with chapter-by-chapter Pluto notebooks. Installing a project pulls in both RegressionAndOtherStories.jl and the support package for its sampler; you do not add them yourself. The projects run on Julia 1.11 or later. Clone a project into `~/.julia/dev` (the notebooks activate the environment at that path) and follow its README; [Running the notebooks](https://regressionandotherstoriesjulia.github.io/RegressionAndOtherStories.jl/dev/#Running-the-notebooks) shows the steps.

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

## Versions

### Version 2.0.1

1. Documentation: the [docs site](https://regressionandotherstoriesjulia.github.io/RegressionAndOtherStories.jl/stable/) has the projects, results and open items per chapter, references and the function reference, including the methods of the CmdStan and Makie extensions; the README is a summary.
2. `trankplot` and `plot_chains` have docstrings with their arguments.

### Version 2.0.0

1. RegressionAndOtherStories.jl becomes the shared base of the three support packages: it holds the datasets the notebooks read (from the CmdStan support package, with the scripts that made them from ROS-Examples) and the functions the notebooks share. It no longer depends on other packages of the ROS or Statistical Rethinking sets.
2. Breaking: the v0.19 support functions, the `Requires` and StanSample.jl code, the raw ROS-Examples and ARM data files, and `ros_path`, `ros_data`, `armm_datadir` are removed. See `docs/v2_plan.md`.

### Version 1.0.0

1. RegressionAndOtherStories.jl becomes the overview package of the RegressionAndOtherStoriesJulia projects.

Earlier versions are described in the git history.

## References

Of course this package is focused on:

0. [Gelman, Hill, Vehtari: Regression and Other Stories](https://www.cambridge.org/highereducation/books/regression-and-other-stories/DD20DD6C9057118581076E54E40C372C#overview)

which in a sense is a major update of item 3. below.

There is no shortage of other good books on Bayesian statistics. A few of my favorites are:

1. [Bolstad: Introduction to Bayesian statistics](http://www.wiley.com/WileyCDA/WileyTitle/productCd-1118593227.html)

2. [Bolstad: Understanding Computational Bayesian Statistics](http://www.wiley.com/WileyCDA/WileyTitle/productCd-0470046090.html)

3. [Gelman, Hill: Data Analysis Using Regression and Multilevel/Hierarchical Models](http://www.stat.columbia.edu/~gelman/arm/)

4. [McElreath: Statistical Rethinking](http://xcelab.net/rm/statistical-rethinking/)

5. [Kruschke: Doing Bayesian Data Analysis](https://sites.google.com/site/doingbayesiandataanalysis/what-s-new-in-2nd-ed)

6. [Lee, Wagenmakers: Bayesian Cognitive Modeling](https://www.cambridge.org/us/academic/subjects/psychology/psychology-research-methods-and-statistics/bayesian-cognitive-modeling-practical-course?format=PB&isbn=9781107603578)

7. [Betancourt: A Conceptual Introduction to Hamiltonian Monte Carlo](https://arxiv.org/abs/1701.02434)

8. [Gelman, Carlin, and others: Bayesian Data Analysis](http://www.stat.columbia.edu/~gelman/book/)

9. [Pearl, Glymour, Jewell: Causal Inference in Statistics: A Primer](https://www.wiley.com/en-us/Causal+Inference+in+Statistics%3A+A+Primer-p-9781119186847)

10. [Pearl, Judea and MacKenzie, Dana: The Book of Why](https://www.basicbooks.com/titles/judea-pearl/the-book-of-why/9780465097616/)

11. [Scott Cunningham: Causal Inference - the mixtapes](https://mixtape.scunning.com)

12. [Gelman, Vehtari, McElreath et al.: Bayesian Workflow](https://github.com/avehtari/Bayesian-Workflow) (CRC Press, 2026)

A good book to understand most of the Julia constructs used in the notebooks is:

13. [Bogumił Kamiński: Julia for Data Analysis](https://www.manning.com/books/julia-for-data-analysis).

## License

The code in this package is released under the [MIT License](LICENSE.md). The data files in `data/` come from [ROS-Examples](https://github.com/avehtari/ROS-Examples) and the examples of Gelman and Hill's ARM book, and remain under the terms of their original sources.

## Acknowledgements

Of course, without the excellent textbook by Andrew Gelman, Jennifer Hill and Aki Vehtari, and their examples and data in ROS-Examples, this package would not have been possible.

## Questions and issues

Questions and contributions are very welcome, as are feature requests and suggestions. Please open an [issue](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStories.jl/issues) if you encounter any problems or have a question.
