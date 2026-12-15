using RegressionAndOtherStories
include("ros_examples.jl")

# Data for section 13.7 of ROS, the arsenic wells in Araihazar, Bangladesh:
#   Arsenic/wells.csv            3020 households with unsafe wells, copied unchanged
#   Arsenic/well_locations.csv   location (x and y in meters) and arsenic level (in hundreds of
#                                micrograms per liter, as in wells.csv) of all measured wells,
#                                taken from the X, Y and As columns of All.csv (figure 13.7). 51 wells
#                                whose X and Y hold longitude and latitude instead of meters are left out.

mkpath(ros_datadir("Arsenic"))
cp(ros_data("Arsenic", "wells.csv"), ros_datadir("Arsenic", "wells.csv"); force=true)

all = CSV.read(ros_data("Arsenic", "All.csv"), DataFrame; missingstring="")
locations = dropmissing(DataFrame(x = all.X, y = all.Y, arsenic = all.As ./ 100))
locations = locations[locations.x .> 1000, :]
CSV.write(ros_datadir("Arsenic", "well_locations.csv"), locations)
