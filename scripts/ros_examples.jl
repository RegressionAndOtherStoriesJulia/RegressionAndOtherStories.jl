# Paths to the raw files of ROS-Examples (https://github.com/avehtari/ROS-Examples),
# for the scripts in this folder that make the csv files in data/ROS from them.
# Set the environment variable JULIA_ROS_HOME to the ROS-Examples folder.

function ros_path(dataset::Union{AbstractString, Missing} = missing)
    haskey(ENV, "JULIA_ROS_HOME") || error("set JULIA_ROS_HOME to the ROS-Examples folder")
    root = ENV["JULIA_ROS_HOME"]
    ismissing(dataset) ? normpath(root) : normpath(joinpath(root, dataset))
end

ros_data(dataset, parts...) = normpath(joinpath(ros_path(dataset), "data", parts...))
