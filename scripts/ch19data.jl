using RegressionAndOtherStories
include("ros_examples.jl")

# Data for chapter 19 of ROS, copied unchanged:
#   Incentives/incentives.csv   the meta-analysis of incentives in sample surveys (section 19.5):
#                               difference in response rate (rr_diff, percentage points) against
#                               the incentive's value and indicators for prepay, gift and burden

mkpath(ros_datadir("Incentives"))
cp(ros_data("Incentives", "incentives.csv"), ros_datadir("Incentives", "incentives.csv"); force=true)
