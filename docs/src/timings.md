# Timings of the samplers

How long CmdStan, DynamicHMC.jl and Turing.jl take for the models that the three ROS projects share. All fits were timed on the same machine, one at a time, in the way of the [timing rerun of ARMModeling.jl](https://armmodelingjulia.github.io/ARMModeling.jl/dev/timing_rerun/), so the numbers can be compared with that page. The times in [Results per chapter](@ref) are from earlier runs, with the chains of DHMC and Turing one after another.

## Summary

The 87 models take 220 s with CmdStan, 316 s with DynamicHMC and 388 s with Turing (the slowest chain of each model, added up). A few models decide these totals:

* `logit (100 predictors)` and `pspline (question 1)` in chapter 22 take 28 s with CmdStan, 82 s with DHMC and 100 s with Turing.
* The two imputation models of 17.02 take 9 s with CmdStan, 33 s with DHMC and 42 s with Turing.
* Without these four models the totals are close: 182 s for CmdStan, 201 s for DHMC and 246 s for Turing.

54 of the 87 models take less than a second with at least one of the samplers, and for those the choice of sampler hardly matters. Of the 33 models that take a second or more with every sampler, CmdStan is the fastest for 20, DHMC for 7 and Turing for 6. For these 33, the median ratio to CmdStan's time is 1.1 for DHMC and 2.0 for Turing.

CmdStan also needs about 2.7 s to build each program, 252 s for all 87. Compiling a Julia model takes about 0.7 s with DHMC and 5 s with Turing (medians), and about a minute for the horseshoe model `m11.hs` with Turing. Neither is in the tables.

## Remarks

* **The samplers do the same work.** For the slow models the three samplers take about the same number of leapfrog steps, so the differences in time come from the cost of a gradient.
* **Regressions with many coefficients: CmdStan is faster.** With 100 predictors a step takes 1.3 ms with CmdStan, 3.3 ms with DHMC and 4.4 ms with Turing. The horseshoe models (`m11.hs`, `st_fit3`), `m11.weak` and the imputation models of 17.02, with 11 to 64 parameters, show the same.
* **Regressions with one to three predictors and many observations: no clear winner.** Turing is the fastest for `m6.3`, `m6.4`, `earn_fit` and `logmodel_2`, DHMC for `m6.2`.
* **Instrumental variables: DHMC is the fastest.** `iv_a` takes 1.3 s with DHMC and 4.8 s with CmdStan, `iv_rd` 2.5 s and 7.0 s. For `iv_b`, with 20 parameters, DHMC and CmdStan are close (11.3 s and 13.1 s).
* **Logistic, probit and count models: Turing is slower.** It takes about 1.5 to 3 times as long as the other two for most of the models of chapters 13 to 15.
* **Convergence.** The largest R_hat in any run is 1.022 (`fit_basketball` with CmdStan). `pspline (question 1)` has divergent transitions with all three samplers, up to 49 of the 4000.
* **Load.** 13 of the 375 runs with DHMC (in 14.01) and 27 of the 360 with Turing (in 15.02 and 15.03) started at a load above 5. Those notebooks were run again to check. The time of `fit_probit` with Turing was 4.8 s then instead of 7.7 s, so the time in the tables is probably too long. The other 11 models were within about 18%, some faster and some slower. The tables have the first runs.

## How it was run

* One sampler at a time and one notebook at a time: CmdStan, then DHMC, then Turing. Before each notebook the script waited 30 seconds, and then up to 10 minutes for a load below 3.
* Four chains at the same time, each with 1000 warmup iterations and 1000 draws, unless the notebook asks for something else. DHMC uses DynamicHMC's own default warmup.
* Each model ran with the seeds 1 to 5, or 1 to 3 if the first run took more than 2 seconds. The tables have the medians.
* The models, data and Stan programs are those of the Stan comparison at the end of the DHMC and Turing notebooks. The notebooks fit more models than they compare; the others are not in the tables.
* The notebooks that simulate data were run with the same random numbers for each sampler, so the three samplers were given the same data.
* The first run of a Julia model compiles its code, and CmdStan builds an executable for each program. Neither is part of the times.
* A MacBook with an Apple A18 Pro and 8 GB of memory, with macOS 27.4, on 30 and 31 December 2026. Julia 1.13.1, CmdStan 2.40.0, CmdStan.jl 7.0.3, DynamicHMC.jl 3.6.2 and Turing.jl 0.49.1. All ran with `JULIA_NUM_GC_THREADS=1`.

The scripts and the time of every run are in [results/timings](https://github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStories.jl/tree/main/results/timings).

## Totals per chapter

The sum over the models of the time of the slowest chain, warmup and sampling together.

<!-- totals -->

| Ch. | Models | CmdStan (s) | DHMC (s) | Turing (s) |
|:--|--:|--:|--:|--:|
| 0 | 1 | 0.037 | 0.017 | 0.039 |
| 1 | 3 | 0.493 | 0.447 | 1.52 |
| 2 | 1 | 0.062 | 0.047 | 0.046 |
| 3 | 1 | 0.051 | 0.035 | 0.049 |
| 4 | 1 | 0.044 | 0.028 | 0.061 |
| 6 | 5 | 69.0 | 57.9 | 45.9 |
| 7 | 5 | 0.164 | 0.09 | 0.173 |
| 8 | 2 | 0.082 | 0.041 | 0.075 |
| 9 | 4 | 0.729 | 0.461 | 0.682 |
| 10 | 4 | 7.21 | 11.6 | 8.81 |
| 11 | 7 | 6.3 | 21.8 | 24.5 |
| 12 | 7 | 22.5 | 34.2 | 35.4 |
| 13 | 5 | 4.86 | 4.25 | 9.67 |
| 14 | 5 | 11.2 | 12.6 | 21.7 |
| 15 | 13 | 22.6 | 24.8 | 47.1 |
| 16 | 2 | 0.524 | 0.477 | 0.45 |
| 17 | 4 | 11.0 | 34.9 | 46.0 |
| 19 | 5 | 2.28 | 2.55 | 2.37 |
| 20 | 1 | 0.491 | 0.356 | 0.397 |
| 21 | 6 | 31.8 | 27.0 | 42.9 |
| 22 | 5 | 28.5 | 82.2 | 99.7 |
| **All** | 87 | 220 | 316 | 388 |

<!-- end totals -->

## Load of the machine

The median over the models of the load just before a run. It includes what the previous run left behind.

<!-- loads -->

| Ch. | CmdStan | DHMC | Turing |
|:--|--:|--:|--:|
| 0 | 1.4 | 2.3 | 2.5 |
| 1 | 1.8 | 1.7 | 2.2 |
| 2 | 2.0 | 1.8 | 2.0 |
| 3 | 1.8 | 2.0 | 1.4 |
| 4 | 1.4 | 1.6 | 1.3 |
| 6 | 3.9 | 4.0 | 3.8 |
| 7 | 2.2 | 2.2 | 2.1 |
| 8 | 1.8 | 1.9 | 1.9 |
| 9 | 2.1 | 1.7 | 2.0 |
| 10 | 2.3 | 2.0 | 1.8 |
| 11 | 2.2 | 3.3 | 2.4 |
| 12 | 2.0 | 2.6 | 2.7 |
| 13 | 2.1 | 2.2 | 2.7 |
| 14 | 2.1 | 6.1 | 3.5 |
| 15 | 2.6 | 2.4 | 5.2 |
| 16 | 2.2 | 2.4 | 2.4 |
| 17 | 2.1 | 2.6 | 2.7 |
| 19 | 2.0 | 2.3 | 2.3 |
| 20 | 1.9 | 2.4 | 2.5 |
| 21 | 2.2 | 2.9 | 2.8 |
| 22 | 2.8 | 3.3 | 3.4 |

<!-- end loads -->

## Every model

The time of the slowest chain, the smallest bulk ESS over the parameters, that ESS divided by the time, and the largest number of divergent transitions in a run. Many models take less than 0.1 seconds, where small differences are noise. A model that several notebooks use has a line for each.

<!-- fits -->

| Notebook | Model | Build (s) | CmdStan (s) | DHMC (s) | Turing (s) | CmdStan min. ESS | DHMC min. ESS | Turing min. ESS | CmdStan ESS/s | DHMC ESS/s | Turing ESS/s | CmdStan divergent | DHMC divergent | Turing divergent |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| 00 | `m7.1` | 2.5 | 0.037 | 0.017 | 0.039 | 1620 | 1562 | 1667 | 43863 | 91900 | 45051 | 0 | 0 | 0 |
| 01 | `m1.4.1` | 3.6 | 0.159 | 0.173 | 0.693 | 2398 | 2378 | 2305 | 15079 | 13042 | 3251 | 0 | 0 | 0 |
| 01 | `m1.4.2` | 2.5 | 0.155 | 0.171 | 0.659 | 2375 | 2397 | 2472 | 15244 | 13527 | 3908 | 0 | 0 | 0 |
| 01 | `m1.5` | 1.7 | 0.179 | 0.103 | 0.164 | 1802 | 1923 | 1842 | 9900 | 19230 | 11634 | 0 | 0 | 0 |
| 02.01 | `m2.1` | 2.6 | 0.062 | 0.047 | 0.046 | 1531 | 1501 | 1703 | 25100 | 32676 | 39098 | 0 | 0 | 1 |
| 03 | `m3.1` | 2.6 | 0.051 | 0.035 | 0.049 | 2437 | 2463 | 2458 | 47784 | 64311 | 52298 | 0 | 0 | 0 |
| 04 | `m4.1` | 1.9 | 0.044 | 0.028 | 0.061 | 3580 | 3508 | 3471 | 83249 | 125418 | 54567 | 0 | 0 | 0 |
| 06 | `m6.1` | 2.7 | 0.05 | 0.035 | 0.052 | 1608 | 1500 | 1584 | 30709 | 42869 | 30467 | 0 | 0 | 0 |
| 06 | `m6.2` | 1.8 | 18.4 | 10.5 | 11.4 | 1098 | 1108 | 1018 | 60.8 | 106 | 89.9 | 0 | 0 | 0 |
| 06 | `m6.3` | 1.9 | 25.4 | 22.6 | 16.9 | 880 | 1037 | 1173 | 36.8 | 46.6 | 69.9 | 0 | 0 | 1 |
| 06 | `m6.4` | 2.7 | 24.2 | 23.9 | 16.8 | 1047 | 1203 | 1155 | 41.2 | 47.6 | 70.7 | 0 | 0 | 0 |
| 06 | `m6.5` | 2.6 | 1.0 | 0.768 | 0.733 | 1293 | 1361 | 1328 | 1330 | 1751 | 1876 | 0 | 0 | 0 |
| 07 | `m7.1` | 2.8 | 0.04 | 0.019 | 0.043 | 1620 | 1573 | 1667 | 39364 | 72363 | 39420 | 0 | 0 | 0 |
| 07 | `m7.2` | 1.8 | 0.039 | 0.018 | 0.043 | 1612 | 1506 | 1509 | 40475 | 83683 | 33949 | 0 | 0 | 0 |
| 07 | `m7.3.0` | 1.3 | 0.018 | 0.009 | 0.022 | 2443 | 2506 | 2248 | 139471 | 266960 | 105143 | 0 | 0 | 0 |
| 07 | `m7.3.1` | 1.3 | 0.018 | 0.01 | 0.023 | 2785 | 2878 | 2810 | 154706 | 287760 | 122183 | 0 | 0 | 0 |
| 07 | `m7.3.2` | 1.7 | 0.049 | 0.034 | 0.042 | 1979 | 1756 | 1772 | 37488 | 53468 | 42193 | 0 | 0 | 0 |
| 08 | `m8.1` | 2.9 | 0.037 | 0.021 | 0.043 | 1589 | 1504 | 1665 | 41518 | 71638 | 38728 | 0 | 0 | 0 |
| 08 | `m8.2` | 1.7 | 0.045 | 0.02 | 0.032 | 1153 | 1248 | 1299 | 24873 | 60400 | 36978 | 6 | 0 | 1 |
| 09 | `m9.prior hibbs` | 2.8 | 0.041 | 0.019 | 0.038 | 1509 | 1538 | 1550 | 38695 | 80840 | 40784 | 0 | 0 | 0 |
| 09 | `m9.prior weight` | 1.7 | 0.628 | 0.415 | 0.591 | 3447 | 3746 | 3617 | 5393 | 9092 | 6027 | 0 | 0 | 0 |
| 09 | `m9.prior sexratio` | 1.8 | 0.023 | 0.009 | 0.025 | 3380 | 3435 | 3350 | 146952 | 404162 | 149233 | 0 | 0 | 0 |
| 09 | `m9.flat` | 1.7 | 0.037 | 0.018 | 0.028 | 1629 | 1388 | 1579 | 40720 | 77100 | 54203 | 0 | 0 | 0 |
| 10.01 | `kid_fit_3` | 3.4 | 1.18 | 1.38 | 1.17 | 1559 | 1565 | 1623 | 1370 | 1113 | 1410 | 0 | 0 | 1 |
| 10.01 | `kid_fit_4` | 2.5 | 2.51 | 3.59 | 2.96 | 779 | 909 | 824 | 310 | 251 | 278 | 0 | 0 | 2 |
| 10.01 | `e_fit_4` | 2.5 | 2.94 | 5.96 | 4.12 | 1722 | 1636 | 1872 | 585 | 301 | 453 | 0 | 0 | 1 |
| 10.02 | `fit88` | 3.4 | 0.576 | 0.68 | 0.563 | 1069 | 1060 | 1191 | 1802 | 1531 | 2233 | 0 | 0 | 1 |
| 11.01 | `kid_fit_3` | 3.9 | 1.45 | 1.4 | 1.16 | 1559 | 1565 | 1623 | 1086 | 1075 | 1454 | 0 | 0 | 1 |
| 11.01 | `newcomb_fit` | 3.4 | 0.082 | 0.019 | 0.055 | 3001 | 3073 | 2977 | 36032 | 157147 | 56864 | 0 | 0 | 0 |
| 11.01 | `unemp_fit` | 2.6 | 0.166 | 0.112 | 0.122 | 1132 | 1404 | 1290 | 6807 | 12354 | 10075 | 0 | 0 | 0 |
| 11.02 | `kid_fit_3n` | 3.9 | 1.83 | 3.44 | 5.39 | 2024 | 2001 | 1550 | 1136 | 581 | 280 | 0 | 0 | 1 |
| 11.02 | `m11.r2` | 1.6 | 0.024 | 0.012 | 0.032 | 2368 | 2207 | 2402 | 100929 | 179275 | 75059 | 0 | 0 | 0 |
| 11.02 | `m11.weak` | 2.7 | 0.815 | 6.38 | 4.96 | 1486 | 1366 | 1397 | 1826 | 226 | 282 | 0 | 0 | 0 |
| 11.02 | `m11.hs` | 4.4 | 1.93 | 10.5 | 12.8 | 785 | 1170 | 1390 | 497 | 102 | 92.2 | 1 | 5 | 4 |
| 12.01 | `earn_fit` | 4.0 | 8.09 | 7.44 | 5.87 | 1063 | 1103 | 1110 | 135 | 148 | 189 | 0 | 0 | 0 |
| 12.01 | `logmodel_2` | 3.6 | 10.3 | 11.3 | 8.7 | 1246 | 1278 | 1238 | 120 | 113 | 142 | 0 | 0 | 0 |
| 12.01 | `gay_binned` | 3.6 | 0.161 | 0.178 | 0.2 | 1218 | 1101 | 1262 | 7413 | 6137 | 6530 | 0 | 0 | 0 |
| 12.02 | `mesq_fit_2` | 5.2 | 0.265 | 0.781 | 1.25 | 1993 | 1909 | 1716 | 7169 | 2326 | 1354 | 0 | 0 | 0 |
| 12.02 | `st_fit1` | 4.3 | 0.761 | 2.1 | 3.32 | 4358 | 3812 | 4266 | 5638 | 1833 | 1313 | 0 | 0 | 0 |
| 12.02 | `st_fit2` | 4.3 | 0.743 | 2.02 | 3.25 | 6138 | 5858 | 5783 | 8250 | 2886 | 1823 | 0 | 0 | 0 |
| 12.02 | `st_fit3 (horseshoe)` | 4.4 | 2.15 | 10.4 | 12.8 | 1380 | 1443 | 1394 | 641 | 139 | 109 | 0 | 0 | 1 |
| 13.01 | `fit_1` | 3.4 | 0.84 | 0.734 | 1.54 | 888 | 836 | 925 | 1064 | 1123 | 598 | 0 | 0 | 0 |
| 13.01 | `simple_1` | 2.5 | 0.027 | 0.01 | 0.031 | 1427 | 1518 | 1505 | 54196 | 130355 | 46571 | 0 | 0 | 0 |
| 13.01 | `simple_3` | 2.5 | 0.078 | 0.061 | 0.138 | 1088 | 1320 | 1211 | 14317 | 20124 | 8772 | 0 | 0 | 1 |
| 13.02 | `well_fit_1` | 3.3 | 1.45 | 1.07 | 2.91 | 1102 | 1226 | 1267 | 764 | 1108 | 373 | 0 | 0 | 0 |
| 13.02 | `well_fit_3` | 2.5 | 2.47 | 2.37 | 5.05 | 2049 | 1777 | 1952 | 825 | 745 | 392 | 0 | 0 | 0 |
| 14.01 | `sim_fit_2` | 3.4 | 0.102 | 0.118 | 0.128 | 1297 | 1303 | 1619 | 12872 | 11449 | 12464 | 0 | 0 | 0 |
| 14.01 | `fit_4` | 2.5 | 4.15 | 4.38 | 6.0 | 886 | 837 | 898 | 214 | 190 | 142 | 0 | 0 | 0 |
| 14.01 | `fit_8a` | 2.5 | 2.27 | 2.68 | 4.7 | 2733 | 3138 | 2874 | 1184 | 1186 | 611 | 0 | 0 | 0 |
| 14.02 | `fit_7` | 4.1 | 3.04 | 3.39 | 5.76 | 2421 | 2297 | 2405 | 781 | 678 | 407 | 0 | 0 | 1 |
| 14.02 | `fit_9` | 3.1 | 1.65 | 2.03 | 5.1 | 4385 | 4120 | 4815 | 2623 | 2053 | 945 | 0 | 0 | 0 |
| 15.01 | `fit_fake` | 3.6 | 0.077 | 0.061 | 0.121 | 746 | 738 | 918 | 10428 | 11639 | 7585 | 0 | 0 | 0 |
| 15.01 | `roach_nb` | 2.8 | 0.77 | 0.946 | 1.33 | 2533 | 2286 | 2350 | 3363 | 2402 | 1761 | 0 | 0 | 0 |
| 15.01 | `roach_pois` | 2.8 | 0.207 | 0.211 | 2.17 | 2079 | 1932 | 2164 | 10294 | 8994 | 943 | 0 | 0 | 1 |
| 15.01 | `fit_basketball` | 1.9 | 0.797 | 1.35 | 2.42 | 517 | 484 | 546 | 669 | 384 | 219 | 0 | 0 | 0 |
| 15.02 | `fit_probit` | 3.2 | 2.15 | 2.64 | 7.72 | 1150 | 1215 | 1124 | 543 | 425 | 157 | 0 | 0 | 0 |
| 15.02 | `fit_401` | 4.6 | 0.681 | 0.282 | 0.517 | 866 | 962 | 922 | 1376 | 3489 | 1784 | 0 | 0 | 0 |
| 15.02 | `logit (contaminated)` | 1.7 | 0.036 | 0.019 | 0.044 | 2141 | 1885 | 2003 | 56339 | 102921 | 45568 | 0 | 0 | 0 |
| 15.02 | `robit (contaminated)` | 1.6 | 0.215 | 0.066 | 0.11 | 1738 | 1751 | 1803 | 8070 | 27971 | 17337 | 0 | 0 | 1 |
| 15.03 | `fit_logit_1` | 4.1 | 1.51 | 1.09 | 3.92 | 1102 | 1226 | 1267 | 717 | 1087 | 277 | 0 | 0 | 0 |
| 15.03 | `fit_probit_1` | 1.9 | 2.2 | 2.43 | 4.5 | 1150 | 1215 | 1246 | 522 | 478 | 286 | 0 | 0 | 0 |
| 15.03 | `fit_1b` | 2.7 | 10.4 | 11.6 | 15.2 | 1246 | 1278 | 1238 | 119 | 106 | 88.5 | 0 | 0 | 0 |
| 15.03 | `roach_nb` | 3.7 | 0.786 | 1.05 | 2.9 | 2533 | 2286 | 2320 | 3235 | 2171 | 799 | 0 | 0 | 0 |
| 15.03 | `roach_zinb` | 3.0 | 2.8 | 3.04 | 6.22 | 2751 | 2951 | 3007 | 973 | 861 | 493 | 0 | 0 | 1 |
| 16.02 | `fit_1b` | 3.4 | 0.266 | 0.242 | 0.227 | 1796 | 2107 | 1899 | 6573 | 7865 | 8366 | 0 | 0 | 1 |
| 16.02 | `fit_2b` | 2.6 | 0.258 | 0.235 | 0.223 | 2051 | 2082 | 2257 | 8329 | 8862 | 10122 | 0 | 0 | 0 |
| 17.01 | `fit_1` | 3.2 | 0.284 | 0.273 | 1.41 | 2217 | 2172 | 1880 | 7805 | 7152 | 1332 | 0 | 0 | 0 |
| 17.01 | `fit_fake` | 2.6 | 1.28 | 2.0 | 3.06 | 1701 | 1897 | 1899 | 1364 | 950 | 577 | 0 | 0 | 0 |
| 17.02 | `fit_imp_1` | 3.8 | 5.06 | 16.9 | 21.4 | 2467 | 2601 | 2856 | 488 | 154 | 130 | 0 | 0 | 0 |
| 17.02 | `fit_imp_2` | 2.9 | 4.4 | 15.7 | 20.2 | 2513 | 2618 | 2434 | 545 | 167 | 125 | 0 | 0 | 1 |
| 19.01 | `fit_0` | 3.4 | 0.12 | 0.107 | 0.11 | 2248 | 2220 | 1993 | 18115 | 20746 | 19230 | 0 | 0 | 0 |
| 19.01 | `fit_2 (grade 4)` | 2.4 | 0.453 | 0.402 | 0.43 | 1436 | 1374 | 1459 | 2909 | 3319 | 3442 | 0 | 0 | 0 |
| 19.01 | `fit_3 (grade 1)` | 2.5 | 0.392 | 0.405 | 0.431 | 917 | 871 | 969 | 2280 | 2169 | 2243 | 0 | 0 | 0 |
| 19.02 | `fit_incentives` | 2.4 | 0.154 | 0.198 | 0.218 | 2660 | 2243 | 2579 | 17158 | 12125 | 11518 | 0 | 0 | 0 |
| 19.02 | `fit_post_2` | 2.4 | 1.16 | 1.44 | 1.18 | 1129 | 1060 | 1129 | 926 | 724 | 979 | 0 | 0 | 1 |
| 20.01 | `fit_supp (grade 4)` | 3.0 | 0.491 | 0.356 | 0.397 | 1332 | 1380 | 1522 | 2724 | 4002 | 3803 | 0 | 0 | 0 |
| 21.01 | `fit_3a` | 3.3 | 0.593 | 1.0 | 1.67 | 1921 | 1986 | 1857 | 3239 | 1976 | 1086 | 0 | 0 | 0 |
| 21.01 | `iv_a` | 5.0 | 4.78 | 1.27 | 2.72 | 1219 | 1201 | 1281 | 247 | 948 | 418 | 0 | 0 | 1 |
| 21.01 | `iv_b` | 5.0 | 13.1 | 11.3 | 19.9 | 930 | 1072 | 1056 | 68.8 | 95.5 | 53.1 | 0 | 0 | 1 |
| 21.02 | `fit_1b` | 3.5 | 0.57 | 0.631 | 1.87 | 1305 | 1322 | 1570 | 2219 | 1995 | 854 | 0 | 0 | 0 |
| 21.02 | `fit_3b` | 2.5 | 5.74 | 10.3 | 13.3 | 2192 | 2188 | 2410 | 398 | 213 | 170 | 0 | 0 | 0 |
| 21.02 | `iv_rd` | 5.1 | 6.95 | 2.51 | 3.43 | 1821 | 1809 | 1941 | 249 | 722 | 576 | 0 | 0 | 0 |
| 22 | `golf logistic` | 2.7 | 0.037 | 0.032 | 0.076 | 1000 | 1153 | 1126 | 27792 | 34000 | 14435 | 0 | 0 | 1 |
| 22 | `golf trig` | 1.8 | 0.024 | 0.008 | 0.039 | 1429 | 1430 | 1519 | 60462 | 181738 | 38954 | 0 | 0 | 1 |
| 22 | `pspline (question 1)` | 2.7 | 8.45 | 31.5 | 32.5 | 1128 | 1204 | 1285 | 134 | 42.5 | 40.9 | 49 | 42 | 29 |
| 22 | `hibbs` | 2.5 | 0.049 | 0.032 | 0.081 | 1509 | 1538 | 1555 | 32807 | 43949 | 19294 | 0 | 0 | 0 |
| 22 | `logit (100 predictors)` | 2.2 | 19.9 | 50.7 | 67.0 | 4328 | 4140 | 4850 | 220 | 82.7 | 71.9 | 0 | 0 | 0 |

<!-- end fits -->
