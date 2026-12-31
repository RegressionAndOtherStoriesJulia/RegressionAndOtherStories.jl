using RegressionAndOtherStories
using RegressionAndOtherStories: StatBookSuiteTools
using Test

# Before a sampler is loaded, an error says which package to load
@testset "Without the samplers" begin
    hint(f, args...) = try
        f(args...)
    catch e
        sprint(showerror, e)
    end
    @test Base.get_extension(StatBookSuiteTools, :CmdStanExt) === nothing
    @test Base.get_extension(StatBookSuiteTools, :DynamicHMCExt) === nothing
    @test Base.get_extension(StatBookSuiteTools, :TuringExt) === nothing
    @test occursin("using CmdStan", hint(compare_with_stan, "m", "", nothing, DataFrame()))
    @test occursin("using CmdStan", hint(cmdstan_info))
    @test occursin("using DynamicHMC", hint(dhmc_sample, identity, nothing))
    @test occursin("using DynamicHMC", hint(dhmc_quap, identity, nothing))
    @test occursin("using Turing, MCMCChains", hint(turing_sample, nothing))
    @test occursin("using Turing, MCMCChains", hint(turing_quap, nothing))
end

using CmdStan     # loads the CmdStanExt extension; running Stan needs ENV["CMDSTAN"]

@testset "RegressionAndOtherStories" begin
    @testset "data" begin
        @test isfile(ros_datadir("ElectionsEconomy", "hibbs.csv"))
        @test !isdefined(RegressionAndOtherStories, :arm_datadir)   # removed in 3.0.0
        hibbs = CSV.read(ros_datadir("ElectionsEconomy", "hibbs.csv"), DataFrame)
        @test nrow(hibbs) == 16
        @test names(hibbs) == ["year", "growth", "vote", "inc_party_candidate", "other_candidate"]

        # Every csv file in data/ reads
        for (root, _, files) in walkdir(ros_datadir()), f in files
            endswith(f, ".csv") || continue
            @testset "$(relpath(joinpath(root, f), dirname(ros_datadir())))" begin
                @test nrow(CSV.read(joinpath(root, f), DataFrame)) > 0
            end
        end
    end

    # What the notebooks use is exported here, and is the function of StatBookSuiteTools.jl,
    # which has the tests of these functions
    @testset "shared functions" begin
        for f in (:posterior_df, :fit_summary, :distr, :model_summary, :link, :jitter, :lppd,
                :psisloo, :waic, :loglik, :dhmc_sample, :dhmc_quap, :turing_sample,
                :turing_quap, :compare_with_stan, :trankplot, :getellipsepoints,
                :notebook_layout)
            @test Base.isexported(RegressionAndOtherStories, f)
            @test getproperty(RegressionAndOtherStories, f) === getproperty(StatBookSuiteTools, f)
        end
    end

    include(joinpath(@__DIR__, "test_makie.jl"))
    include(joinpath(@__DIR__, "test_cmdstan.jl"))
    include(joinpath(@__DIR__, "test_dhmc.jl"))
    include(joinpath(@__DIR__, "test_turing.jl"))
end
