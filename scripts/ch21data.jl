using RegressionAndOtherStories
include("ros_examples.jl")

# Data for chapter 21 of ROS, copied unchanged:
#   Sesame/sesame.csv         the Sesame Street randomized encouragement experiment (sections
#                             21.1-21.2); see ROS-Examples/Sesame/data/sesame_codebook.txt
#   ChileSchools/chile.csv    the P-900 school program in Chile (section 21.3): large urban
#                             schools, with the assignment variable rule2 (distance from the
#                             regional cutoff), eligibility, participation (p90) and test scores

for (folder, file) in (("Sesame", "sesame.csv"), ("ChileSchools", "chile.csv"))
    mkpath(ros_datadir(folder))
    cp(ros_data(folder, file), ros_datadir(folder, file); force=true)
end
