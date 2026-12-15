# Create data/ROS/HealthExpenditure/healthdata.csv from the OECD tables in
# ROS-Examples (needs ENV["JULIA_ROS_HOME"]), as HealthExpenditure/data/healthexpenditure_setup.R
# in ROS-Examples does: for each of the 30 countries, the most recent value from 1960-2007.

using RegressionAndOtherStories
include("ros_examples.jl")

function read_page(file)
    df = CSV.read(file, DataFrame; header=4, limit=30, types=String)
    years = intersect(string.(1960:2007), names(df))
    values = [something.(tryparse.(Float64, coalesce.(Vector(row[years]), "")), missing)
        for row in eachrow(df)]
    recent = [all(ismissing, v) ? missing : v[findlast(!ismissing, v)] for v in values]
    (countries = String.(df[:, 1]), recent = recent)
end

expend = read_page(ros_data("HealthExpenditure", "healthexpenditure.csv"))
life = read_page(ros_data("HealthExpenditure", "lifeexpectancy.csv"))
@assert expend.countries == life.countries

short_names = Dict("Czech Republic" => "Czech", "New Zealand" => "N.Zealand",
    "Slovak Republic" => "Slovakia", "United Kingdom" => "UK", "United States" => "USA")

df = DataFrame(
    country = [get(short_names, c, c) for c in expend.countries],
    spending = Int.(expend.recent),
    lifespan = life.recent
)

df |> display

CSV.write(ros_datadir("HealthExpenditure", "healthdata.csv"), df)
