# Results per chapter

The CmdStan notebooks were compared with the book's numbers and figures, chapter by chapter. The table lists each chapter's notebooks and what differs from the book; the CmdStan project's [docs/Todo.md](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesCmdStanPluto.jl/blob/main/docs/Todo.md) gives every item with the book's values. The DynamicHMC and Turing columns give, as in [StatisticalRethinking.jl's results](https://statisticalrethinkingjulia.github.io/StatisticalRethinking.jl/dev/results/), the largest |z| = |mean − mean_Stan| / sd_Stan over the parameters of the chapter's models compared with Stan.

| Chapter | CmdStan notebooks | Differences from the book | DHMC vs Stan | Turing vs Stan |
|:--|:-:|:--|:-:|:-:|
| 1. Overview | 1 | – | 0.05 | 0.05 |
| 2. Data and measurement | 2 | figures 2.5 and 2.13 (no data) | 0.03 | 0.04 |
| 3. Some basic methods in mathematics and probability | 1 | – | 0.03 | 0.02 |
| 4. Statistical inference | 1 | – | 0.05 | 0.04 |
| 5. Simulation | 1 | – | no models | no models |
| 6. Background on regression modeling | 1 | – | 0.055 | 0.068 |
| 7. Linear regression with a single predictor | 1 | 100 fake datasets instead of 1000; rounding | 0.08 | 0.10 |
| 8. Fitting regression models | 1 | within a fraction of an sd | 0.04 | 0.09 |
| 9. Prediction and Bayesian inference | 1 | – | 0.024 | 0.047 |
| 10. Linear regression with multiple predictors | 2 | interaction fit, within one sd | 0.072 | 0.078 |
| 11. Assumptions, diagnostics, and model evaluation | 2 | two examples (no data); simulated data | 0.098 | 0.062 |
| 12. Transformations and regression | 2 | figure 12.6 (no data); random folds | 0.045 | 0.049 |
| 13. Logistic regression | 2 | simulated data | 0.056 | 0.062 |
| 14. Working with logistic regression | 2 | figure 14.7 (an illustration); simulated data; 1968 subset | 0.084 | 0.060 |
| 15. Other generalized linear models | 3 | death sentence example (no data) | 0.070 | 0.091 |
| 16. Design and sample size decisions | 2 | rounding | 0.054 | 0.018 |
| 17. Poststratification and missing-data imputation | 2 | Xbox survey and censored data (no data) | 0.041 | 0.048 |
| 18. Causal inference and randomized experiments | 1 | design simulation added | no models | no models |
| 19. Causal inference using regression on the treatment variable | 2 | interaction, within one sd; figure 19.10 | 0.081 | 0.070 |
| 20. Observational studies with all confounders assumed to be measured | 2 | matching with replacement | 0.024 | 0.054 |
| 21. Additional topics in causal inference | 2 | twin-pairs simulation added | 0.059 | 0.057 |
| 22. Advanced regression and multilevel models | 1 | splines and loess replaced | 0.055 | 0.056 |
| A. Computing in R | 1 | – | ok | ok |

"no models": the chapter has no Stan models, and its notebooks are ported unchanged. For appendix A the mode is compared with Stan's optimizer. Chapter 2's second notebook is the health expenditure example.
