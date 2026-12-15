using RegressionAndOtherStories
include("ros_examples.jl")

# Data for chapter 15 of ROS, copied unchanged:
#   Roaches/roaches.csv          262 apartments in the integrated pest management study
#                                (sections 15.2 and 15.8)
#   Storable/2playergames.csv,
#   Storable/3playergames.csv,
#   Storable/6playergames.csv    the storable votes experiment (section 15.5)

mkpath(ros_datadir("Roaches"))
cp(ros_data("Roaches", "roaches.csv"), ros_datadir("Roaches", "roaches.csv"); force=true)

mkpath(ros_datadir("Storable"))
for f in ("2playergames.csv", "3playergames.csv", "6playergames.csv")
	cp(ros_data("Storable", f), ros_datadir("Storable", f); force=true)
end
