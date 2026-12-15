using Makie

@testset "Makie extension" begin
    @test Base.get_extension(RegressionAndOtherStories, :MakieExt) !== nothing

    Random.seed!(1)
    df = DataFrame(a = randn(4000), b = randn(4000))   # 4 chains of 1000 draws

    f = trankplot(df, "a")
    @test f isa Figure
    ax = only(filter(x -> x isa Axis, f.content))
    @test length(ax.scene.plots) == 4 * 81

    @test plot_chains(df, [:a, :b]) isa Figure
end
