using RegressionAndOtherStories
include("ros_examples.jl")

# Vote tallies in the co-op board election (section 4.6), after 600, 1200, 2444,
# 3444, 4444 and 5553 votes. The first column of Riverbay.csv holds the candidates'
# original names; only the altered names used in the book are kept, and the
# candidates without one are numbered.

raw = CSV.read(ros_data("Coop", "Riverbay.csv"), DataFrame; header=false, missingstring="NA")
coop = DataFrame(candidate=[ismissing(n) ? "Candidate $i" : n for (i, n) in enumerate(raw[:, 8])])
for (j, voters) in enumerate([600, 1200, 2444, 3444, 4444, 5553])
    coop[!, "votes_$voters"] = raw[:, j + 1]
end
mkpath(ros_datadir("Coop"))
CSV.write(ros_datadir("Coop", "coop.csv"), coop)
