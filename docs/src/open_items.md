# Open items per chapter

The comparison of the CmdStan notebooks with the book left these differences. The CmdStan project's [docs/Todo.md](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesCmdStanPluto.jl/blob/main/docs/Todo.md) gives every item, with the book's values; [Results per chapter](results.md) counts them per chapter. The DynamicHMC and Turing translations have no open items: every model is translated and agrees with Stan.

* **Chapter 2.** Figures 2.5 (redistricting) and 2.13 (death rates by region) are left out: ROS-Examples doesn't have their data.
* **Chapter 7.** The coverage simulation runs 100 fake datasets instead of the book's 1000, to keep Pluto fast. The forecast differs in the last digit, because the book rounds the coefficients first.
* **Chapter 8.** The Fibonacci fit agrees with the book within a fraction of a standard error.
* **Chapter 10.** The interaction fit differs from the book by less than one standard error.
* **Chapter 11.** Figures 11.15 and 11.16 (adult survey) and the kid IQ split by birth year (section 11.7) have no data; the notebook makes the same point with the earnings data. The K-fold example is simulated, so its numbers differ from the book's.
* **Chapter 12.** Figure 12.6 (handedness) has no data. The mesquite comparison uses random folds, so its difference differs a little from the book's.
* **Chapters 13 and 14.** Simulated examples (the prior simulation in 13, figure 14.1) differ from the book's draws. Figure 14.7, a made-up illustration, is left out. The 1968 NES subset has 847 respondents, the book 876, and the number of binned residuals outside the bounds changes slightly from run to run.
* **Chapter 15.** The death sentence example has no data. In the roaches zero-inflated model one apartment has Pareto k > 1, so that LOO value is uncertain.
* **Chapter 16.** The Rosado sample size is 172, the book's 180: the book rounds 2.34 to 2.4.
* **Chapter 17.** The Xbox survey (figures 17.3 to 17.5) and the censored death penalty appeals (figure 17.8) have no data.
* **Chapter 18.** The design simulation (section 18.6) adds twin and individual deviations to the book's tables, which otherwise make blocking trivially perfect: an addition, not the book's.
* **Chapter 19.** The interaction model is within one standard error of the book's. The regression of figure 19.10 gives −1.62, the book −1.5. −1.62 is the exact value for the book's table, and ROS-Examples has no code for it. The arsenic illustration at the end of the chapter, which only discusses a chapter 13 model, is left out.
* **Chapter 20.** Matching with replacement rests on few distinct controls, so its estimates move several points with small changes in the propensity scores: with states 9.3, against the book's 6.7. One more treated unit (13, the book 12) has a propensity score above all controls.
* **Chapter 21.** The two-stage least squares standard errors differ in the second decimal. Section 21.4 has no data in the book, so the notebook uses its own twin-pairs simulation; difference-in-differences is text only.
* **Chapter 22.** rstanarm's `stan_gamm4` is replaced by a penalized B-spline model in Stan, and R's `loess` by a small Julia loess with R's defaults; there are no book numbers to compare, only figure 22.6. Sections 22.1 to 22.5, the Gaussian process and BART parts of 22.7, are text only, and the 10,000 × 100 logistic regression of 22.8 is simulated.
* **Appendix B** (ten quick tips) is text only and has no notebook.

Throughout, the notebooks fit Stan models with rstanarm's default priors (or the priors of the book's `brm` calls), so the last digit of a summary can differ from the book's `stan_glm` output. Julia's random numbers are not R's, so simulated examples give different numbers than the book; only the conclusions carry over.
