using RegressionAndOtherStories
include("ros_examples.jl")

# Data for chapter 22 of ROS:
#   Golf/golf.txt                 putts in professional golf by distance (section 22.6), copied
#                                 unchanged (two header lines, then columns x, n, y)
#   Gay/gay_know_by_age.csv       whether respondents know someone gay, by age (section 22.7):
#                                 the counts of Yes and No answers to gayKnowSomeone in
#                                 naes04.csv for each age from 18 to 91, ages above 91 counted
#                                 as 91, made the same way as gay_by_age.csv (scripts/ch12data.jl)

mkpath(ros_datadir("Golf"))
cp(ros_data("Golf", "golf.txt"), ros_datadir("Golf", "golf.txt"); force=true)

naes = CSV.read(ros_data("Gay", "naes04.csv"), DataFrame; missingstring="NA")
naes = dropmissing(naes[:, [:age, :gayKnowSomeone]])
naes.age = min.(naes.age, 91)
know = combine(groupby(naes[naes.age .>= 18, :], :age; sort=true),
    :gayKnowSomeone => (r -> count(==("Yes"), r)) => :yes,
    :gayKnowSomeone => (r -> count(==("No"), r)) => :no)
know.know = know.yes ./ (know.yes .+ know.no)
CSV.write(ros_datadir("Gay", "gay_know_by_age.csv"), know)
