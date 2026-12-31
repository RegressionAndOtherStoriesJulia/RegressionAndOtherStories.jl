# The Turing extension, loaded as in a Turing notebook
module TuringTests

using RegressionAndOtherStories, Turing, MCMCChains, Test
using RegressionAndOtherStories: StatBookSuiteTools
using CmdStan: CmdStan, StanModel     # for compare_with_stan

@test Base.get_extension(StatBookSuiteTools, :TuringExt) !== nothing

@model function hib(hx, hy)
    a ~ Normal(0, 1000)
    b ~ Normal(0, 1000)
    sigma ~ Uniform(0, 50)
    for i in eachindex(hy)
        hy[i] ~ Normal(a + b * hx[i], sigma)
    end
end

@testset "Election and economy (chapter 7) with Turing.jl" begin
    hibbs = CSV.read(ros_datadir("ElectionsEconomy", "hibbs.csv"), DataFrame)
    hx, hy = hibbs.growth, hibbs.vote; hn = length(hy)
    # The mode is the least-squares fit with sigma = sqrt(RSS / n), and the Laplace covariance
    # is sigma² (X'X)⁻¹ for (a, b) and sigma² / 2n for sigma
    X = [ones(hn) hx]; ab = X \ hy; s = sqrt(sum(abs2, hy - X * ab) / hn)
    V = s^2 * inv(X' * X)
    q = turing_quap(hib(hx, hy); init = (a = mean(hy), b = 1.0, sigma = std(hy)))
    @test q.converged
    @test q.names == ["a", "b", "sigma"]
    @test q.mode ≈ [ab; s] rtol = 1e-3
    @test sqrt.([q.vcov[1, 1], q.vcov[2, 2], q.vcov[3, 3]]) ≈ sqrt.([V[1, 1], V[2, 2], s^2 / 2hn]) rtol = 1e-2
    @test distr(q) isa MvNormal

    chn = turing_sample(hib(hx, hy); rng = Xoshiro(1), init = (a = mean(hy), b = 1.0, sigma = std(hy)))
    @test all(turing_summary(chn).rhat .< 1.02)
    post = posterior_df(chn)
    @test names(post) == ["a", "b", "sigma"]
    # The book's fit: 46.3 + 3.0 growth, residual sd 3.9
    @test median(post.a) ≈ 46.3 atol = 0.3
    @test median(post.b) ≈ 3.0 atol = 0.15
    @test median(post.sigma) ≈ 3.9 atol = 0.2

    if haskey(ENV, "CMDSTAN")
        prog = "
            data { int N; vector[N] x; vector[N] y; }
            parameters { real a; real b; real<lower=0, upper=50> sigma; }
            model { a ~ normal(0, 1000); b ~ normal(0, 1000); y ~ normal(a + b * x, sigma); }"
        res = compare_with_stan("hibbs.test", prog, (N = hn, x = hx, y = hy), post; seed = 1)
        @test res.comparison.model == fill("hibbs.test", 3)
        @test all(abs.(res.comparison.z) .< 0.15)
        @test res.model isa StanModel
        @test res.timing.turing_s == turing_elapsed(post)
        @test res.timing.stan_s > 0
    else
        @info "CMDSTAN not set: skipping the comparison with Stan"
    end
end

end # module
