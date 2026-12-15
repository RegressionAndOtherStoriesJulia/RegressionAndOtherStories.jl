using RegressionAndOtherStories
include("ros_examples.jl")

# Data for chapter 17 of ROS, copied unchanged:
#   Poststrat/poll.csv     the reconstructed CBS News poll of October 2016: vote (1 = Trump,
#                          0 = Clinton, NA = neither) and party identification (section 17.1)
#   Imputation/SIS.csv     the 2001 Social Indicators Survey of New York City families, with
#                          missing earnings and interest income (sections 17.3-17.5)

mkpath(ros_datadir("Poststrat"))
cp(ros_data("Poststrat", "poll.csv"), ros_datadir("Poststrat", "poll.csv"); force=true)

mkpath(ros_datadir("Imputation"))
cp(ros_data("Imputation", "SIS.csv"), ros_datadir("Imputation", "SIS.csv"); force=true)
