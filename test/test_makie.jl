using Makie

@testset "Makie extension" begin
    @test Base.get_extension(StatBookSuiteTools, :MakieExt) !== nothing

    Random.seed!(1)
    df = DataFrame(a = randn(4000), b = randn(4000))   # 4 chains of 1000 draws

    @test trankplot(df, "a") isa Figure
    @test plot_chains(df, [:a, :b]) isa Figure
end
