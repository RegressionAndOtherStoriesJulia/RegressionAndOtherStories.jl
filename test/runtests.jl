using RegressionAndOtherStories
using Test

# Before a sampler is loaded, an error says which package to load
@testset "Without the samplers" begin
    hint(f, args...) = try
        f(args...)
    catch e
        sprint(showerror, e)
    end
    @test Base.get_extension(RegressionAndOtherStories, :CmdStanExt) === nothing
    @test Base.get_extension(RegressionAndOtherStories, :DynamicHMCExt) === nothing
    @test Base.get_extension(RegressionAndOtherStories, :TuringExt) === nothing
    @test occursin("using CmdStan", hint(compare_with_stan, "m", "", nothing, DataFrame()))
    @test occursin("using CmdStan", hint(cmdstan_info))
    @test occursin("using DynamicHMC", hint(dhmc_sample, identity, nothing))
    @test occursin("using DynamicHMC", hint(dhmc_quap, identity, nothing))
    @test occursin("using Turing, MCMCChains", hint(turing_sample, nothing))
    @test occursin("using Turing, MCMCChains", hint(turing_quap, nothing))
    # The sampler of a table of draws
    post = DataFrame(a = [1.0, 2.0])
    @test_throws "sampler" RegressionAndOtherStories.draws_sampler(post)
    metadata!(post, "turing_elapsed", 1.0; style = :note)
    @test RegressionAndOtherStories.draws_sampler(post) == "turing"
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

    @testset "jitter" begin
        Random.seed!(1)
        x = [jitter(1.0) for _ in 1:1000]
        @test all(0.5 .<= x .<= 1.5)
        @test all(abs.(jitter.(zeros(100), 0.1)) .<= 0.1)
    end

    include(joinpath(@__DIR__, "test_functions.jl"))
    include(joinpath(@__DIR__, "test_makie.jl"))
    include(joinpath(@__DIR__, "test_cmdstan.jl"))
    include(joinpath(@__DIR__, "test_dhmc.jl"))
    include(joinpath(@__DIR__, "test_turing.jl"))
end
