# Open items per chapter

The comparison of the CmdStan notebooks with the book left these differences (the CmdStan project's [docs/Todo.md](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStoriesCmdStanPluto.jl/blob/main/docs/Todo.md) gives all items, with the book's values):

* **No data in ROS-Examples.** Figures 2.5 and 2.13, figures 11.15 and 11.16 and section 11.7, figure 12.6, the death sentence example of chapter 15, the Xbox survey (figures 17.3 to 17.5) and the censored death penalty appeals (figure 17.8) are left out.
* **Simulated data.** Julia's random numbers are not R's, so simulated examples (chapters 7, 11, 13 and 14, among others) give different numbers than the book; only the conclusions carry over.
* **Chapter 19.** The regression of figure 19.10 gives −1.62, the book −1.5. −1.62 is the exact value for the book's table, and ROS-Examples has no code for it.
* **Chapter 20.** Matching with replacement rests on few distinct controls, so its estimates move several points with small changes in the propensity scores: with states 9.3, against the book's 6.7.
* **Chapter 22.** rstanarm's `stan_gamm4` is replaced by a penalized B-spline model in Stan, and R's `loess` by a small Julia loess with R's defaults.
* **Appendix B** (ten quick tips) is text only and has no notebook.

Throughout, the notebooks fit Stan models with rstanarm's default priors, so the last digit of a summary can differ from the book's `stan_glm` output.
