using RegressionAndOtherStories
include("ros_examples.jl")

# Data for chapter 20 of ROS, copied unchanged:
#   Childcare/cc2.csv   the constructed observational study of the IHDP child care program
#                       (sections 20.5-20.8): 290 treated children from the experiment and
#                       4091 comparison children from the NLSY; see the data dictionary in
#                       ROS-Examples/Childcare/data/datadict.txt

mkpath(ros_datadir("Childcare"))
cp(ros_data("Childcare", "cc2.csv"), ros_datadir("Childcare", "cc2.csv"); force=true)
