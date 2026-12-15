"""
    RegressionAndOtherStories

The datasets and the functions shared by the three Regression and Other Stories
notebook projects: RegressionAndOtherStoriesCmdStanPluto,
RegressionAndOtherStoriesDHMCPluto and RegressionAndOtherStoriesTuringPluto.

Each project loads its support package (RegressionAndOtherStoriesCmdStanPlutoSupport,
RegressionAndOtherStoriesDHMCPlutoSupport or RegressionAndOtherStoriesTuringPlutoSupport),
which re-exports this package and adds the code for its sampler.

This package re-exports StatisticalRethinking.jl (v6), which holds the general
functions (`model_summary`, `link`, `lppd`, `psisloo`, the plotting functions, …),
and adds the ROS and ARM datasets (`ros_datadir`, `arm_datadir`) and `jitter`.
"""
module RegressionAndOtherStories

using Reexport

@reexport using StatisticalRethinking

"""
    ros_datadir(parts...)

Path to a Regression and Other Stories dataset shipped with this package.

### Example
```julia
hibbs = CSV.read(ros_datadir("ElectionsEconomy", "hibbs.csv"), DataFrame)
```
"""
ros_datadir(parts...) = normpath(joinpath(@__DIR__, "..", "data", "ROS", parts...))

"""
    arm_datadir(parts...)

Path to a dataset of Gelman and Hill's *Data Analysis Using Regression and
Multilevel/Hierarchical Models* (ARM) shipped with this package.

### Example
```julia
radon = CSV.read(arm_datadir("radon", "radon.csv"), DataFrame)
```
"""
arm_datadir(parts...) = normpath(joinpath(@__DIR__, "..", "data", "ARM", parts...))

"""
    jitter(x, j = 0.5)

`x` plus a random draw from `Uniform(-j, j)`, to spread overlapping points in a
plot.
"""
jitter(x, j = 0.5) = x + rand(Uniform(-j, j))

export ros_datadir, arm_datadir, jitter

end # module
