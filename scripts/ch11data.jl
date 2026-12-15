using RegressionAndOtherStories
include("ros_examples.jl")

# Data for chapter 11 of ROS, converted from ROS-Examples to csv files:
#   Introclass/gradesW4315.csv  homework, midterm and final scores of 52 students (section 11.3)
#   Newcomb/newcomb.csv         Simon Newcomb's 66 speed-of-light measurements (section 11.4)
#   Unemployment/unemp.csv      US annual unemployment rate, 1947-2016 (section 11.5)

# The files are separated by a mix of spaces and tabs, so they are split on whitespace.
function convert_data(folder, infile, outfile)
    lines = filter(!isempty, strip.(readlines(ros_data(folder, infile))))
    header = split(lines[1])
    rows = [parse.(Float64, split(l)) for l in lines[2:end]]
    @assert all(length(r) == length(header) for r in rows)
    df = DataFrame([[r[j] for r in rows] for j in eachindex(header)], header)
    for n in names(df)
        all(isinteger, df[!, n]) && (df[!, n] = Int.(df[!, n]))
    end
    mkpath(ros_datadir(folder))
    CSV.write(ros_datadir(folder, outfile), df)
    df
end

convert_data("Introclass", "gradesW4315.dat", "gradesW4315.csv")
convert_data("Newcomb", "newcomb.txt", "newcomb.csv")
convert_data("Unemployment", "unemp.txt", "unemp.csv")
