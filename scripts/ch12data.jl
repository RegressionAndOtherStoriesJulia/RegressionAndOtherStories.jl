using RegressionAndOtherStories
include("ros_examples.jl")

# Data for chapter 12 of ROS:
#   Mesquite/mesquite.csv        46 mesquite bushes (section 12.6), converted from mesquite.dat
#   Student/student-merged.csv   Portuguese students' grades (section 12.7), copied unchanged
#   Gay/gay_by_age.csv           support for same-sex marriage by age (section 12.5): the counts of
#                                Yes and No answers in naes04.csv for each age from 18 to 91, with
#                                ages above 91 counted as 91, as in ROS-Examples' gay_simple.Rmd

# mesquite.dat is separated by runs of spaces
lines = filter(!isempty, strip.(readlines(ros_data("Mesquite", "mesquite.dat"))))
header = split(lines[1])
rows = split.(lines[2:end])
mesquite = DataFrame([[r[j] for r in rows] for j in eachindex(header)], header)
for n in names(mesquite)
    n == "group" && continue
    v = parse.(Float64, mesquite[!, n])
    mesquite[!, n] = all(isinteger, v) ? Int.(v) : v
end
mkpath(ros_datadir("Mesquite"))
CSV.write(ros_datadir("Mesquite", "mesquite.csv"), mesquite)

mkpath(ros_datadir("Student"))
cp(ros_data("Student", "student-merged.csv"), ros_datadir("Student", "student-merged.csv"); force=true)

naes = CSV.read(ros_data("Gay", "naes04.csv"), DataFrame; missingstring="NA")
naes = dropmissing(naes[:, [:age, :gayFavorStateMarriage]])
naes.age = min.(naes.age, 91)
gay = combine(groupby(naes[naes.age .>= 18, :], :age; sort=true),
    :gayFavorStateMarriage => (r -> count(==("Yes"), r)) => :yes,
    :gayFavorStateMarriage => (r -> count(==("No"), r)) => :no)
gay.support = gay.yes ./ (gay.yes .+ gay.no)
mkpath(ros_datadir("Gay"))
CSV.write(ros_datadir("Gay", "gay_by_age.csv"), gay)
