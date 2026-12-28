using RegressionAndOtherStories
using CmdStan     # loads the CmdStanExt extension; running Stan needs ENV["CMDSTAN"]
using Test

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

    @testset "jitter" begin
        Random.seed!(1)
        x = [jitter(1.0) for _ in 1:1000]
        @test all(0.5 .<= x .<= 1.5)
        @test all(abs.(jitter.(zeros(100), 0.1)) .<= 0.1)
    end

    include(joinpath(@__DIR__, "test_functions.jl"))
    include(joinpath(@__DIR__, "test_makie.jl"))
    include(joinpath(@__DIR__, "test_cmdstan.jl"))
end
