# Results per chapter

How the three projects compare, chapter by chapter, as in [StatisticalRethinking.jl's results](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/dev/results/):

* **Book vs CmdStan**: the number of places where a CmdStan notebook still differs from the book, from the CmdStan project's [docs/Todo.md](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesCmdStanPluto.jl/blob/main/docs/Todo.md); [Open items per chapter](open_items.md) describes them.
* **DHMC vs Stan** and **Turing vs Stan**: the number of models compared and the largest |z| over all their parameters, where z = (mean − mean_Stan) / sd_Stan. A translation counts as done when |z| stays below about 0.1.
* **Time**: elapsed seconds of the DynamicHMC and Turing runs (4 chains one after another, including Julia's compilation of each model's first run) and Stan's own time for its 4 chains, summed over the chapter's models.

| Chapter | Book vs CmdStan: open | DHMC vs Stan: models, max \|z\| | Turing vs Stan: models, max \|z\| | DHMC (s) | Turing (s) | Stan chains (s) |
|:--|:-:|:-:|:-:|--:|--:|--:|
| 0. Getting started | – | 1, 0.08 | 1, 0.04 | 0.0 | 1.4 | 0.1 |
| 1. Overview | 0 | 3, 0.04 | 3, 0.06 | 0.9 | 4.0 | 0.9 |
| 2. Data and measurement | 2 | 1, 0.01 | 1, 0.03 | 0.2 | 1.6 | 0.1 |
| 3. Some basic methods in mathematics and probability | 0 | 1, 0.05 | 1, 0.02 | 0.2 | 1.5 | 0.1 |
| 4. Statistical inference | 0 | 1, 0.04 | 1, 0.03 | 0.1 | 1.5 | 0.1 |
| 5. Simulation | 0 | 0, – | 0, – | – | – | – |
| 6. Background on regression modeling | 0 | 5, 0.08 | 5, 0.09 | 58.4 | 63.0 | 127 |
| 7. Linear regression with a single predictor | 2 | 5, 0.07 | 5, 0.06 | 0.3 | 2.8 | 0.4 |
| 8. Fitting regression models | 1 | 2, 0.03 | 2, 0.03 | 0.1 | 2.0 | 0.2 |
| 9. Prediction and Bayesian inference | 0 | 4, 0.05 | 4, 0.06 | 0.7 | 2.8 | 1.3 |
| 10. Linear regression with multiple predictors | 1 | 4, 0.07 | 4, 0.13 | 12.6 | 11.8 | 11.9 |
| 11. Assumptions, diagnostics, and model evaluation | 3 | 7, 0.07 | 7, 0.07 | 38.4 | 37.7 | 10.8 |
| 12. Transformations and regression | 2 | 7, 0.07 | 7, 0.06 | 43.3 | 48.6 | 40.9 |
| 13. Logistic regression | 1 | 5, 0.08 | 5, 0.11 | 5.4 | 11.0 | 8.7 |
| 14. Working with logistic regression | 4 | 5, 0.08 | 5, 0.06 | 14.4 | 25.3 | 19.5 |
| 15. Other generalized linear models | 2 | 13, 0.10 | 13, 0.08 | 29.3 | 44.7 | 38.0 |
| 16. Design and sample size decisions | 1 | 2, 0.04 | 2, 0.03 | 0.6 | 1.1 | 1.0 |
| 17. Poststratification and missing-data imputation | 2 | 4, 0.05 | 4, 0.03 | 40.0 | 35.1 | 19.4 |
| 18. Causal inference and randomized experiments | 1 | 0, – | 0, – | – | – | – |
| 19. Causal inference using regression on the treatment variable | 3 | 5, 0.06 | 5, 0.11 | 3.2 | 7.0 | 4.1 |
| 20. Observational studies with all confounders assumed to be measured | 2 | 1, 0.06 | 1, 0.01 | 0.5 | 0.5 | 0.9 |
| 21. Additional topics in causal inference | 2 | 6, 0.05 | 6, 0.07 | 27.7 | 32.0 | 54.1 |
| 22. Advanced regression and multilevel models | 3 | 5, 0.05 | 5, 0.07 | 66.8 | 83.2 | 52.5 |
| A. Computing in R | 0 | 0, – | 0, – | – | – | – |
| **Total** | | 87 | 87 | 343 | 419 | 392 |

All 37 notebooks of each project ran without an error, with the Stan comparison on (`ROS_STAN=true`). Of the 87 models, |z| stays below 0.1 for all parameters of all 87 with DynamicHMC and of 84 with Turing. The other three are just above the line, at about a tenth of a posterior sd: kid_fit_4 in 10.01, the interaction model (0.13, for the intercept and the interaction), fit_1 in 13.01 (0.11) and fit_3 for grade 1 in 19.01 (0.11). This is Monte Carlo variation between runs: the previous comparison gave 0.08, 0.06 and 0.07 for these chapters.

Chapters 5 and 18 have no Stan models. Appendix A finds a mode instead of sampling: DynamicHMC's and Turing's notebooks find x = 2.5 with lp__ = 27.5, the same as Stan's optimizer.

Timings were measured on one Apple Silicon Mac (M5), with Julia 1.13.5, CmdStan 2.40 and all three projects' current versions, on 20 December 2026, one notebook at a time. The DHMC and Turing columns are elapsed times of 4 chains run one after another, and include Julia's compilation of each model's first run, which dominates for the small models. The Stan column is Stan's own time for its 4 chains, summed, so it compares with the other two; compiling the Stan programs is not included. The whole notebooks, including data, plots and the Stan runs, took 44 minutes for DynamicHMC and 71 for Turing. In chapter 22 the penalized spline (question 1) and the logistic regression with 100 predictors take most of the time; with Turing so do the horseshoe models of chapters 11 and 12 (23 s each, against 3 s for Stan). The results of every model, and the scripts that produced them, are in [results/](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStories.jl/blob/main/results/README.md).
