using CairoMakie
using RegressionAndOtherStories
using Random
using Test

Random.seed!(1)
df = DataFrame(a = randn(4000))   # 4 chains of 1000 draws

@testset "trankplot" begin
    f = trankplot(df, "a")
    @test f isa Figure
    # one axis, 4 chains x (40 steps + 40 vertical connectors + 1 closing line)
    ax = only(filter(x -> x isa Axis, f.content))
    @test length(ax.scene.plots) == 4 * 81
end
