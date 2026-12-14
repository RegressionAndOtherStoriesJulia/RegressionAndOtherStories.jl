# RegressionAndOtherStories v1

[![CI](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStories.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStories.jl/actions/workflows/CI.yml)
![Lifecycle](https://img.shields.io/badge/lifecycle-stable-green.svg)

## Purpose

[Regression and Other Stories](https://avehtari.github.io/ROS-Examples/) (ROS) by Andrew Gelman, Jennifer Hill and Aki Vehtari teaches applied regression through worked examples, with R code (rstanarm, brms) and data in [ROS-Examples](https://github.com/avehtari/ROS-Examples). The RegressionAndOtherStoriesJulia organization offers Julia projects that work through those examples, chapter by chapter, in [Pluto](https://plutojl.org) notebooks. Each project has a support package with the functions and datasets its notebooks use.

From v1, RegressionAndOtherStories.jl is an overview package: the entry point to these projects. This README describes them, compares their results with the book, and lists, per chapter, what still differs.

> **Note:** the support functions and datasets of RegressionAndOtherStories.jl v0.19 are still included in v1, but they will be dropped in v2. The projects no longer use them: each gets its functions and datasets from its own support package (below). Code that does `using RegressionAndOtherStories` for these functions should move to one of the support packages.

## The projects

| Project | Models written in | Support package | Status |
|:--|:--|:--|:--|
| [RegressionAndOtherStoriesCmdStanPluto.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesCmdStanPluto.jl) | Stan, run through [CmdStan.jl](https://github.com/StanJulia/CmdStan.jl) v7 | [RegressionAndOtherStoriesCmdStanPlutoSupport.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesCmdStanPlutoSupport.jl) (registered) | available |
| [RegressionAndOtherStoriesDHMCPluto.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesDHMCPluto.jl) | Julia, sampled with [DynamicHMC.jl](https://github.com/tpapp/DynamicHMC.jl) | [RegressionAndOtherStoriesDHMCPlutoSupport.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesDHMCPlutoSupport.jl) (not yet registered) | in progress: getting-started notebook only |
| [RegressionAndOtherStoriesTuringPluto.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesTuringPluto.jl) | [Turing.jl](https://github.com/TuringLang/Turing.jl) `@model`s | [RegressionAndOtherStoriesTuringPlutoSupport.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesTuringPlutoSupport.jl) (not yet registered) | in progress: getting-started notebook only |

**RegressionAndOtherStoriesCmdStanPluto** is the reference project. Its models are Stan programs with the priors of the book's rstanarm (`stan_glm`, `stan_polr`, …) and brms calls, so their results can be compared with the book's output. Where the book fits with maximum likelihood (`glm`, `lm`), the notebooks use GLM.jl. Its 36 ROS notebooks cover chapters 1 to 22 and appendix A, plus the health expenditure example, and were checked against the book: its examples, figures and numbers. It also has notebooks for a few chapters of Gelman and Hill's *Data Analysis Using Regression and Multilevel/Hierarchical Models* (ARM).

**RegressionAndOtherStoriesDHMCPluto** (in progress) will translate the Stan models of the CmdStan notebooks into plain Julia log densities, sampled with DynamicHMC.jl's NUTS.

**RegressionAndOtherStoriesTuringPluto** (in progress) will translate the same models into Turing.jl.

So far each of the two projects has one notebook, `00-Getting started.jl`: the election model of chapter 7, translated and compared with Stan. Their `docs/Todo.md` lists the translation status of every CmdStan notebook.

As in the [StatisticalRethinking](https://github.com/StatisticalRethinkingJulia/StatisticalRethinking.jl) projects, the DynamicHMC and Turing notebooks end with the Stan version of their models, so that both can be run and their posteriors compared.

The earlier projects [ROSStanPluto.jl](https://github.com/RegressionAndOtherStoriesJulia/ROSStanPluto.jl) (StanSample.jl) and [ROSTuringPluto.jl](https://github.com/RegressionAndOtherStoriesJulia/ROSTuringPluto.jl) use RegressionAndOtherStories.jl v0.x. They are superseded by the projects above.

## The support packages

**RegressionAndOtherStoriesCmdStanPlutoSupport** holds the ROS datasets used by the notebooks (`ros_datadir`, and `arm_datadir` for ARM), with the scripts that made them from ROS-Examples. On top of CmdStan.jl it has `posterior_df`, `fit_summary` and `summary_value`, and it has the general helpers: `model_summary`, `hpdi`, `PI`, `link`, `simulate`, `lppd`, `waic`, `psisloo`, the plotting functions (`trankplot`, `pairplot`, `plot_model_coef`, …) and DAG functions with CausalInference.jl as an extension. Its README has a table for moving from StanSample.jl.

[RegressionAndOtherStoriesDHMCPlutoSupport](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesDHMCPlutoSupport.jl) and [RegressionAndOtherStoriesTuringPlutoSupport](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesTuringPlutoSupport.jl) hold the same datasets and general helpers, with their own sampling functions in place of the CmdStan.jl ones (`dhmc_sample`, `dhmc_quap`; `turing_sample`, `turing_quap`). CmdStan.jl is optional in both: loading it adds `compare_with_stan`. They come from the StatisticalRethinking DynamicHMC and Turing support packages. Neither is registered yet: the projects find them through `[sources]`, so clone each next to its project in `~/.julia/dev`.

Most of these functions came from RegressionAndOtherStories.jl v0.19 and [StatisticalRethinking.jl](https://github.com/StatisticalRethinkingJulia/StatisticalRethinking.jl). Collecting only what each project uses keeps its dependency tree small.

## Which project to use

* To follow the book with the models it runs (rstanarm and brms are front ends to Stan), use the **CmdStan** project. It needs a CmdStan installation.
* To see the models written out in Julia, without a modelling language, use the **DynamicHMC** project (in progress).
* To use a probabilistic programming language in Julia, use the **Turing** project (in progress).

The CmdStan project runs on Julia 1.11 or later. Its notebooks activate the project's environment (`~/.julia/dev/RegressionAndOtherStoriesCmdStanPluto`), so clone the project into `~/.julia/dev`; its README shows how. It installs its support package from the registry.

## Results per chapter

The CmdStan notebooks were compared with the book's numbers and figures, chapter by chapter. The table lists each chapter's notebooks and what differs from the book; the project's `docs/Todo.md` gives every item with the book's values. As the DynamicHMC and Turing notebooks are translated, their columns will show, as in the StatisticalRethinking README, the number of models compared with Stan and the largest |z| = |mean − mean_Stan| / sd_Stan over their parameters.

| Chapter | CmdStan notebooks | Differences from the book | DHMC vs Stan | Turing vs Stan |
|:--|:-:|:--|:-:|:-:|
| 1. Overview | 1 | – | – | – |
| 2. Data and measurement | 2 | figures 2.5 and 2.13 (no data) | – | – |
| 3. Some basic methods in mathematics and probability | 1 | – | – | – |
| 4. Statistical inference | 1 | – | – | – |
| 5. Simulation | 1 | – | – | – |
| 6. Background on regression modeling | 1 | – | – | – |
| 7. Linear regression with a single predictor | 1 | 100 fake datasets instead of 1000; rounding | – | – |
| 8. Fitting regression models | 1 | within a fraction of an sd | – | – |
| 9. Prediction and Bayesian inference | 1 | – | – | – |
| 10. Linear regression with multiple predictors | 2 | interaction fit, within one sd | – | – |
| 11. Assumptions, diagnostics, and model evaluation | 2 | two examples (no data); simulated data | – | – |
| 12. Transformations and regression | 2 | figure 12.6 (no data); random folds | – | – |
| 13. Logistic regression | 2 | simulated data | – | – |
| 14. Working with logistic regression | 2 | figure 14.7 (an illustration); simulated data; 1968 subset | – | – |
| 15. Other generalized linear models | 3 | death sentence example (no data) | – | – |
| 16. Design and sample size decisions | 2 | rounding | – | – |
| 17. Poststratification and missing-data imputation | 2 | Xbox survey and censored data (no data) | – | – |
| 18. Causal inference and randomized experiments | 1 | design simulation added | – | – |
| 19. Causal inference using regression on the treatment variable | 2 | interaction, within one sd; figure 19.10 | – | – |
| 20. Observational studies with all confounders assumed to be measured | 2 | matching with replacement | – | – |
| 21. Additional topics in causal inference | 2 | twin-pairs simulation added | – | – |
| 22. Advanced regression and multilevel models | 1 | splines and loess replaced | – | – |
| A. Computing in R | 1 | – | – | – |

In the DHMC and Turing columns, "–" means not yet translated. Chapter 2's second notebook is the health expenditure example.

## Open items per chapter

The comparison of the CmdStan notebooks with the book left these differences (the project's `docs/Todo.md` gives all items, with the book's values):

* **No data in ROS-Examples.** Figures 2.5 and 2.13, figures 11.15 and 11.16 and section 11.7, figure 12.6, the death sentence example of chapter 15, the Xbox survey (figures 17.3 to 17.5) and the censored death penalty appeals (figure 17.8) are left out.
* **Simulated data.** Julia's random numbers are not R's, so simulated examples (chapters 7, 11, 13 and 14, among others) give different numbers than the book; only the conclusions carry over.
* **Chapter 19.** The regression of figure 19.10 gives −1.62, the book −1.5. −1.62 is the exact value for the book's table, and ROS-Examples has no code for it.
* **Chapter 20.** Matching with replacement rests on few distinct controls, so its estimates move several points with small changes in the propensity scores: with states 9.3, against the book's 6.7.
* **Chapter 22.** rstanarm's `stan_gamm4` is replaced by a penalized B-spline model in Stan, and R's `loess` by a small Julia loess with R's defaults.
* **Appendix B** (ten quick tips) is text only and has no notebook.

Throughout, the notebooks fit Stan models with rstanarm's default priors, so the last digit of a summary can differ from the book's `stan_glm` output.

## Installation

To work through the book, install one of the projects as its README shows; RegressionAndOtherStories.jl itself is not needed.

The package can still be added, for its v0.19 support functions and datasets:

```julia
] add RegressionAndOtherStories
```

These will be dropped in v2, after which the package contains only this overview.

## Versions

### Version 1.0.0

1. RegressionAndOtherStories.jl becomes the overview package of the RegressionAndOtherStoriesJulia projects. Its v0.19 support functions and datasets are still included, but will be dropped in v2.

Earlier versions are described in the git history.

## References

Of course this package is focused on:

0. [Gelman, Hill, Vehtari: Regression and Other Stories](https://www.cambridge.org/highereducation/books/regression-and-other-stories/DD20DD6C9057118581076E54E40C372C#overview)

which in a sense is a major update to item 3. below.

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

A good book to understand most of the Julia constructs used in this book is:

12. [Bogumił Kamiński: Julia for Data Analysis](https://www.manning.com/books/julia-for-data-analysis).

## Acknowledgements

Of course, without the excellent textbook by Andrew Gelman, Jennifer Hill and Aki Vehtari, and their examples and data in ROS-Examples, this package would not have been possible.

## Questions and issues

Questions and contributions are very welcome, as are feature requests and suggestions. Please open an [issue](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStories.jl/issues) if you encounter any problems or have a question.
