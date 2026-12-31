# The DynamicHMC extension, loaded as in a DynamicHMC notebook
module DHMCTests

using RegressionAndOtherStories, DynamicHMC, TransformVariables, Test
using CmdStan     # for compare_with_stan

@test Base.get_extension(RegressionAndOtherStories, :DynamicHMCExt) !== nothing

# The same model as in test_cmdstan.jl, written for DynamicHMC.jl
struct TestModel
    y::Vector{Float64}
end

loglik_terms(m::TestModel, θ) = [logpdf(Normal(θ.mu, θ.sigma), y) for y in m.y]
(m::TestModel)(θ) = logpdf(Normal(0, 5), θ.mu) + logpdf(Exponential(1), θ.sigma) +
    sum(x -> logpdf(Normal(0, 1), x), θ.b) + sum(loglik_terms(m, θ))

@testset "DynamicHMC.jl helpers" begin
    Random.seed!(1)
    m = TestModel(randn(50) .+ 3)
    t = as((mu = asℝ, sigma = asℝ₊, b = as(Vector, 2)))
    r = dhmc_sample(m, t; ndraws = 500, nchains = 2, rng = Xoshiro(1))

    post = posterior_df(r)
    @test names(post) == ["mu", "sigma", "b.1", "b.2"]
    @test nrow(post) == 1000
    @test mean(post.mu) ≈ 3 atol = 0.5
    @test all(post.sigma .> 0)

    # elapsed time per chain, kept with the draws
    @test length(r.elapsed) == 2 && all(r.elapsed .> 0)
    @test dhmc_elapsed(r) == sum(r.elapsed)
    @test dhmc_elapsed(post) == dhmc_elapsed(r)
    @test dhmc_elapsed(post[:, ["mu", "sigma"]]) == dhmc_elapsed(r)
    @test ismissing(dhmc_elapsed(DataFrame(mu = [1.0])))

    s = dhmc_summary(r)
    @test s.parameters == names(post)
    @test all(s.rhat .< 1.05)
    @test occursin("acceptance rate", sprint(show, tree_summary(r)))

    # Stan-style names for matrices: column-major, as in CmdStan
    θ = TransformVariables.transform(as((S = as(Array, 2, 2),)), zeros(4))
    @test RegressionAndOtherStories.flat_names(θ) == ["S.1.1", "S.2.1", "S.1.2", "S.2.2"]
    # an empty vector parameter (e.g. no slopes) has no names, and the names stay Strings
    θ0 = TransformVariables.transform(as((a = asℝ, b = as(Vector, 0))), zeros(1))
    @test RegressionAndOtherStories.flat_names(θ0) == ["a"]
    @test RegressionAndOtherStories.flat_names(θ0) isa Vector{String}
    q0 = dhmc_quap(θ -> logpdf(Normal(θ.a, 1), 0.5), as((a = asℝ, b = as(Vector, 0))))
    @test q0.names == ["a"]

    @test q0.mode[1] ≈ 0.5 atol = 1e-6

    @testset "ReverseDiff" begin
        y = [1.2, 0.3, -0.4, 2.1, 0.9]
        mf(θ) = logpdf(Normal(0, 2), θ.mu) + logpdf(Exponential(1), θ.sigma) + sum(logpdf.(Normal(θ.mu, θ.sigma), y))
        tf = as((mu = asℝ, sigma = asℝ₊))
        rf = dhmc_summary(dhmc_sample(mf, tf; rng = Xoshiro(3)))
        rr = dhmc_summary(dhmc_sample(mf, tf; rng = Xoshiro(3), ad = :ReverseDiff))
        @test rr.mean ≈ rf.mean rtol = 0.05
    end

    @testset "dhmc_summary of a DataFrame" begin
        rs = dhmc_sample(θ -> logpdf(Normal(1, 2), θ.mu), as((mu = asℝ,)); rng = Xoshiro(5))
        ps = posterior_df(rs)
        @test Matrix(dhmc_summary(ps)[:, 2:end]) ≈ Matrix(dhmc_summary(rs)[:, 2:end])
        ps.two_mu = 2 .* ps.mu
        @test dhmc_summary(ps).mean[2] ≈ 2 * dhmc_summary(rs).mean[1]
    end

    @testset "dhmc_quap" begin
        # Globe tossing (chapter 2): mode 6/9, sd 0.157 as in the book
        globe(θ) = logpdf(Uniform(0, 1), θ.p) + logpdf(Binomial(9, θ.p; check_args = false), 6)
        q = dhmc_quap(globe, as((p = as𝕀,)))
        @test q.converged
        @test q.mode[1] ≈ 2 / 3 atol = 1e-5
        @test sqrt(q.vcov[1, 1]) ≈ 0.157 atol = 0.001
        @test distr(q) isa Normal
        @test size(posterior_df(q; draws = 10)) == (10, 1)

        # Election and economy (ROS chapter 7), vote ~ a + b * growth with flat
        # priors: the mode is the least-squares fit with sigma = sqrt(RSS / n), and
        # the Laplace covariance is sigma² (X'X)⁻¹ for (a, b) and sigma² / 2n for sigma
        hibbs = CSV.read(ros_datadir("ElectionsEconomy", "hibbs.csv"), DataFrame)
        hx, hy = hibbs.growth, hibbs.vote; hn = length(hy)
        X = [ones(hn) hx]; ab = X \ hy; s = sqrt(sum(abs2, hy - X * ab) / hn)
        V = s^2 * inv(X' * X)
        hib(θ) = logpdf(Normal(0, 1000), θ.a) + logpdf(Normal(0, 1000), θ.b) +
            logpdf(Uniform(0, 50), θ.sigma) + loglikelihood(Normal(0, 1), (hy .- θ.a .- θ.b .* hx) ./ θ.sigma) -
            hn * log(θ.sigma)
        q = dhmc_quap(hib, as((a = asℝ, b = asℝ, sigma = as(Real, 0, 50))); init = (a = 40.0, b = 1.0, sigma = 10.0))
        @test q.names == ["a", "b", "sigma"]
        @test q.mode ≈ [ab; s] rtol = 1e-3
        @test sqrt.([q.vcov[1, 1], q.vcov[2, 2], q.vcov[3, 3]]) ≈ sqrt.([V[1, 1], V[2, 2], s^2 / 2hn]) rtol = 1e-2
        @test distr(q) isa MvNormal
        @test RegressionAndOtherStories.quap_summary(q).parameters == ["a", "b", "sigma"]
        @test occursin("Quadratic approximation", sprint(show, MIME"text/plain"(), q))

        r_init = dhmc_sample(m, t; ndraws = 200, nchains = 1, rng = Xoshiro(3),
            init = (mu = 3.0, sigma = 1.0, b = [0.0, 0.0]))
        @test mean(posterior_df(r_init).mu) ≈ 3 atol = 0.5

        A = draws_array(r)
        @test size(A) == (500, 2, 4)
    end

    if haskey(ENV, "CMDSTAN")
        @testset "Same posterior as Stan" begin
            stan_model = "
            data { int N; vector[N] y; }
            parameters { real mu; real<lower=0> sigma; vector[2] b; }
            model { mu ~ normal(0, 5); sigma ~ exponential(1); b ~ normal(0, 1);
                    y ~ normal(mu, sigma); }"
            fit = stan(StanModel("srsupport_dhmc", stan_model), Sample();
                data = (N = 50, y = m.y), seed = 1)
            c = compare_posteriors(posterior_df(dhmc_sample(m, t; rng = Xoshiro(2))), posterior_df(fit);
                labels = ("dhmc", "stan"))
            @test all(abs.(c.z) .< 0.15)

            post2 = posterior_df(dhmc_sample(m, t; rng = Xoshiro(2)))
            res = compare_with_stan("m.test", stan_model, (N = 50, y = m.y), post2; seed = 1)
            @test res.comparison.model == fill("m.test", 4)
            @test all(abs.(res.comparison.z) .< 0.15)
            @test res.timing.model == "m.test"
            @test res.model isa StanModel
            @test res.timing.dhmc_s == dhmc_elapsed(post2)
            @test res.timing.stan_s > 0 && res.timing.stan_chains_s > 0 && res.timing.stan_compile_s >= 0
        end
    end
end

end # module
