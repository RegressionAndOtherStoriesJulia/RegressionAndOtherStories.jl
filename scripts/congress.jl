using RegressionAndOtherStories
include("ros_examples.jl")

# Congressional elections used in figure 2.10 (1948-50, 1968-70, 1988-90).
# Each ROS-Examples file Congress/data/<year>.asc has one row per district:
# state code (ICPSR), district, incumbency, Democratic votes, Republican votes
# (-9 is missing).

years = [1948, 1950, 1968, 1970, 1988, 1990]
congress = DataFrame()
for year in years
    m = readdlm(ros_data("Congress", "$(year).asc"), Int)
    append!(congress, DataFrame(year=year, state=m[:, 1], district=m[:, 2],
        inc=m[:, 3], dvote=m[:, 4], rvote=m[:, 5]))
end
mkpath(ros_datadir("Congress"))
CSV.write(ros_datadir("Congress", "congress_swings.csv"), congress)
