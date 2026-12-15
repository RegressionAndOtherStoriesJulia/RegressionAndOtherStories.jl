using RegressionAndOtherStories
include("ros_examples.jl")

# Death rates of non-Hispanic whites aged 35-64, by year and sex, 1999-2013
# (used in figures 2.11 and 2.12).

deaths = CSV.read(ros_data("AgePeriodCohort",
    "white_nonhisp_death_rates_from_1999_to_2013_by_sex.txt"), DataFrame; delim='\t')
mkpath(ros_datadir("AgePeriodCohort"))
CSV.write(ros_datadir("AgePeriodCohort", "white_nonhisp_death_rates_by_sex.csv"), deaths)
