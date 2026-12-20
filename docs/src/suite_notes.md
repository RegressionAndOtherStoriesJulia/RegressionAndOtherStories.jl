# Suite notes

The ROS packages and notebook projects form one of three *book suites*, with Statistical Rethinking (SR) and Bayesian Workflow (BW). The three follow the same [Guidelines for a book suite](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/dev/guidelines/), kept in StatisticalRethinking.jl's documentation. Those guidelines use SR's names in their examples. This page gives the ROS names, and the places where ROS deliberately differs.

## Names

| Guidelines | ROS |
|:--|:--|
| `ORG` | [RegressionAndOtherStoriesJulia](https://github.com/RegressionAndOtherStoriesJulia) |
| `BASE` | [RegressionAndOtherStories.jl](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStories.jl) |
| `SUPPORT` | RegressionAndOtherStories**X**PlutoSupport.jl: [CmdStan](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesCmdStanPlutoSupport.jl), [DHMC](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesDHMCPlutoSupport.jl), [Turing](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesTuringPlutoSupport.jl) |
| `NB` | RegressionAndOtherStories**X**Pluto.jl: [CmdStan](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesCmdStanPluto.jl), [DHMC](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesDHMCPluto.jl), [Turing](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesTuringPluto.jl) |
| prefix of the test variables (`SRP_`) | `ROS_`: `ROS_NOTEBOOKS`, `ROS_NTASKS`, `ROS_TIMEOUT`, `ROS_STAN`, and `ROS_SLOW` (see below and [Testing the notebooks](testing.md)) |
| notebook folder (`notebooks/SR2/`) | `notebooks/ROS/`; the CmdStan project also has `notebooks/ARM/` |
| path of the datasets (`sr_datadir`) | `ros_datadir`, and `arm_datadir` for the ARM datasets |
| default branch | `main` in all seven repositories |

Each repository works on a version branch (`v2` in the base package, `v0.3` in the CmdStan projects, `v0.2` in the DHMC and Turing projects) that is pushed to both itself and `main`.

## Where ROS differs

* **Two books.** Besides *Regression and Other Stories*, the CmdStan project has notebooks for *Data Analysis Using Regression and Multilevel/Hierarchical Models* (ARM), in `notebooks/ARM/`. They are not translated for DynamicHMC and Turing, and not yet checked against the ARM book; chapter 1 is a placeholder and chapters 6 to 8 are templates. The base package holds the ARM datasets too.
* **Checked against the book, not against R.** SR's CmdStan notebooks were compared with the book's R code, run box by box. ROS's were compared with the numbers and figures printed in the book, which fits its models with rstanarm and brms; the notebooks write those models out in Stan. So [Results per chapter](results.md) counts the open differences from the book per chapter, without SR's count of fixed items.
* **One model for many fits.** From chapter 10 on, one Stan program often serves many fits, as rstanarm's `stan_glm` does: a linear or logistic regression with a matrix of predictors. The DHMC and Turing notebooks then write out one general model below that Stan program, and use it for each fit, as the guidelines allow.
* **A mode instead of a posterior.** Appendix A finds a maximum with an optimizer, so its DHMC and Turing versions are compared with Stan's optimizer instead of with `compare_posteriors`.
* **Slow notebooks.** The DHMC and Turing projects list their slow notebooks (now 17.02, missing-data imputation) in `test/slow_notebooks.txt`. An extra variable, `ROS_SLOW`, decides whether a run includes them; the weekly run does, and a run started by hand does when its `slow` box is checked.
* **Downgrade workflow.** All four packages also have `Downgrade.yml`, which tests them with the lowest versions their compat entries allow.
* **Name of the key.** The support packages' deploy key and secret are called `COMPATHELPER_PRIV`, not `DOCUMENTER_KEY`. They do the same job; only the name differs. The base package uses `DOCUMENTER_KEY`.

## Changing this page

When the guidelines change, check the ROS repositories against them, and record here any place where ROS keeps a different choice, with the reason. A difference without a reason is better removed than recorded.
