# Datasets

The datasets of the Regression and Other Stories notebook projects
(RegressionAndOtherStoriesCmdStanPluto, RegressionAndOtherStoriesDHMCPluto and
RegressionAndOtherStoriesTuringPluto), in two folders. Read them with `ros_datadir` and
`arm_datadir`:

```julia
using RegressionAndOtherStories
hibbs = CSV.read(ros_datadir("ElectionsEconomy", "hibbs.csv"), DataFrame)
radon = CSV.read(arm_datadir("radon", "radon.csv"), DataFrame)
```

Missing values are written as `NA` in some files; read those with `missingstring = "NA"`.

## ROS

The data of *Regression and Other Stories* (Gelman, Hill and Vehtari), from
[ROS-Examples](https://github.com/avehtari/ROS-Examples), one folder per example, with the
folder names used there (`PeaceKeeping` is `Peacekeeping` there). Files marked "copy" are
identical to the file in ROS-Examples. The others were converted to csv or derived from its
files; a script in [scripts/](../scripts) is named where there is one. "Notebooks" gives the
notebooks that read the file, by chapter number.

Original sources are given as far as ROS-Examples or the scripts name them. "Not stated"
means that the files checked there name no source; the book itself may.

| File | Contents | Original source | Made by | Notebooks |
|---|---|---|---|---|
| `AgePeriodCohort/white_nonhisp_death_rates_by_sex.csv` | Death rates of non-Hispanic whites aged 35-64 by age, year and sex, 1999-2013 | not stated | `deathrates.jl` | 02.01 |
| `Arsenic/wells.csv` | 3020 households with unsafe wells in Araihazar, Bangladesh: switched wells or not, arsenic level, distance | not stated | copy | 13.02, 14.01, 14.02, 15.02, 15.03 |
| `Arsenic/well_locations.csv` | Location and arsenic level of 6457 wells in the same area | not stated | `ch13data.jl` | 13.02 |
| `Childcare/cc2.csv` | Infant Health and Development Program (290 children) and a comparison group (4091 children) from the National Longitudinal Survey of Youth | Brooks-Gunn, Liaw and Klebanov (1992), Journal of Pediatrics 120, 350-359; `datadict.txt` in ROS-Examples describes the variables | copy | 20.02 |
| `ChileSchools/chile.csv` | Test scores of large urban schools around the P-900 school program in Chile | Chay, McEwan and Urquiola (2005), American Economic Review 95, 1237-1258 | copy | 21.02 |
| `Congress/congress.csv` | U.S. congressional elections 1986, 1988 and 1990, by district | not stated | copy | 10.02 |
| `Congress/congress_swings.csv` | U.S. congressional elections 1948-50, 1968-70 and 1988-90, by district | not stated | `congress.jl` | 02.01 |
| `Coop/coop.csv` | Vote tallies in the election of a residential co-op board; only altered or numbered candidate names are kept | not stated | `coop.jl` | 04 |
| `Death/polls.csv` | Polls on support for the death penalty in the U.S. | not stated | no script | 04 |
| `Death/dataforandy.csv` | Death sentences, reversals and executions in 34 U.S. states | not stated | no script | none |
| `Earnings/earnings.csv` | Earnings, height, weight and other answers of 1816 respondents | Ross, Work, Family, and Well-Being in the United States, 1990 (ICPSR 6666) | copy | 05, 06, 09, 10.01, 11.02, 12.01, 15.03 |
| `ElectionsEconomy/hibbs.csv` | Economic growth and the incumbent party's vote share in 16 U.S. presidential elections | not stated | `hibbs.jl` | 01, 07, 08, 09, 22 (and 00 of the DHMC and Turing projects) |
| `ElectricCompany/electric.csv` | Reading test scores of classes in an experiment with the educational television show *The Electric Company* | not stated | no script | 01, 19.01, 20.01 |
| `Gay/gay_by_age.csv` | Support for same-sex marriage, by age | 2004 National Annenberg Election Survey | `ch12data.jl` | 12.01, 22 |
| `Gay/gay_know_by_age.csv` | Whether respondents know someone gay, by age | 2004 National Annenberg Election Survey | `ch22data.jl` | 22 |
| `Golf/golf.txt` | Professional golfers' putts by distance (two header lines, then `x n y`) | Berry (1996) | copy | 22 |
| `HDI/hdi.csv` | Human Development Index of the U.S. states and DC | not stated | `hdi.jl` | 02.01 |
| `HDI/votes.csv` | Presidential vote and average income by U.S. state and election year | not stated | no script | 02.01 |
| `HealthExpenditure/healthdata.csv` | Health spending and life expectancy in 30 countries, the most recent value from 1960-2007 | OECD | `healthexpenditure.jl` | 02.01, 02.02 |
| `Helicopters/helicopters.csv` | Flight times of 20 paper helicopters | example data of ROS-Examples | `helicopters.jl` | 01 |
| `Imputation/SIS.csv` | Income and demographics of 1501 New York City families, with missing values | Social Indicators Survey, wave 3 (2001) | copy | 17.02 |
| `Incentives/incentives.csv` | Meta-analysis of incentives in sample surveys | Singer et al. (1999); shared with the authors of ROS with permission | copy | 19.02 |
| `Introclass/gradesW4315.csv` | Homework, midterm and final scores of 52 students | not stated | `ch11data.jl` | 11.01 |
| `KidIQ/kidiq.csv` | Test scores of 434 children, with their mother's education, IQ, work and age | not stated | copy | 10.01, 10.02, 11.01, 11.02, 12.01 |
| `Mesquite/mesquite.csv` | Size and leaf weight of 46 mesquite bushes | not stated | `ch12data.jl` | 12.02 |
| `NES/nes.csv` | National Election Study, years 1952-2000 | National Election Study | no script | 10.02, 13.01, 14.02 |
| `Names/allnames_clean.csv` | Number of U.S. babies per first name, sex and year from 1880 on | Social Security Administration | copy | 02.01 |
| `Newcomb/newcomb.csv` | Simon Newcomb's 66 measurements of the speed of light | Stigler (1977) | copy | 11.01 |
| `PeaceKeeping/peacekeeping.csv` | Time until the return of civil war, with and without United Nations peacekeeping | not stated | no script | 01 |
| `PearsonLee/heights.csv` | Heights of 5524 mother-daughter pairs | Pearson and Lee (1903), from the R package HistData | no script | 06 |
| `Pew/pew.csv` | 31,201 respondents of a pre-election survey | Pew Research Center | no script | 02.01 |
| `Pew/pid_incprop.csv`, `Pew/ideo_incprop.csv`, `Pew/party_incprop.csv` | Cumulative proportions of party identification, ideology and vote by income, computed from the Pew data | Pew Research Center | no script | 02.01 |
| `Poststrat/poll.csv` | Reconstruction (not the raw answers) of a CBS News poll of 12-16 October 2016: vote and party identification | percentages reported by CBS News | copy | 17.01 |
| `Roaches/roaches.csv` | Roaches in 262 apartments in an experiment on pest management | not stated | copy | 15.01, 15.03 |
| `Sesame/sesame.csv` | Experiment with encouraging 240 children to watch *Sesame Street* | not stated; `sesame_codebook.txt` in ROS-Examples describes the variables | copy | 21.01 |
| `Storable/2playergames.csv`, `Storable/3playergames.csv`, `Storable/6playergames.csv` | Votes in an economic experiment on "storable votes" | not stated | copy | 15.02 |
| `Student/student-merged.csv` | Grades and 26 predictors of 382 Portuguese secondary school students | Cortez and Silva (2008), [UCI Student Performance data](https://archive.ics.uci.edu/ml/datasets/Student+Performance) | copy | 12.02 |
| `Unemployment/unemp.csv` | U.S. annual unemployment rate, 1947-2016 | not stated | `ch11data.jl` | 11.01 |

The conversion scripts need a copy of ROS-Examples; `scripts/ros_examples.jl` says how to
point to it.

## ARM

The data of Gelman and Hill, *Data Analysis Using Regression and Multilevel/Hierarchical
Models* (2007). Only the ARM notebooks of the CmdStan project read them; the column gives the
chapter. There are no scripts for these files.

| File | Contents | Notebooks |
|---|---|---|
| `Death/polls.csv` | Same file as `ROS/Death/polls.csv` | 02 |
| `KidIQ/kidiq.csv` | Same file as `ROS/KidIQ/kidiq.csv` | 03 |
| `earnings/heights.csv` | Earnings and height of 2029 respondents | 04 |
| `nes/nes.csv` | Same file as `ROS/NES/nes.csv` | 05 |
| `radon/radon.csv` | 12,777 measurements of radon in U.S. houses | 12, 13 |
| `radon/cty.csv` | Uranium and location of U.S. counties | 12, 13 |
| `wells/wells.csv` | The 3020 households of `ROS/Arsenic/wells.csv`, in another layout | 05 |

## License

The [MIT License](../LICENSE.md) of this package covers its code, not these datasets. The
datasets remain under the terms of their original sources.

ROS-Examples has no license that covers all its data: its R package `rosdata` has a BSD
license for the code and refers to each example's folder for the data. So check the folder of
the example in ROS-Examples, and the original source, before using a dataset elsewhere.
