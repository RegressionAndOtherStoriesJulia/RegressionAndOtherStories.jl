# The Turing extension, loaded as in a Turing notebook
module TuringTests

using RegressionAndOtherStories, Turing, MCMCChains, Test
using Turing.Bijectors: ordered
using CmdStan: CmdStan, StanModel     # for compare_with_stan

@test Base.get_extension(RegressionAndOtherStories, :TuringExt) !== nothing

# The same model as in test_cmdstan.jl, written for Turing.jl
@model function test_model(y)
    mu ~ Normal(0, 5)
    sigma ~ Exponential(1)
    b ~ filldist(Normal(0, 1), 2)
    for i in eachindex(y)
        y[i] ~ Normal(mu, sigma)
    end
end

@testset "Turing.jl helpers" begin
    Random.seed!(1)
    y = randn(50) .+ 3
    m = test_model(y)
    chn = turing_sample(m; ndraws = 500, nchains = 2, rng = Xoshiro(1))

    post = posterior_df(chn)
    @test names(post) == ["mu", "sigma", "b.1", "b.2"]
    @test nrow(post) == 1000
    @test mean(post.mu) ≈ 3 atol = 0.5
    @test all(post.sigma .> 0)
    # chains stacked, in order
    @test post.mu[501:1000] == vec(chn[:mu].data[:, 2])

    # elapsed time, kept with the draws
    @test turing_elapsed(chn) > 0
    @test turing_elapsed(post) == turing_elapsed(chn)
    @test turing_elapsed(post[:, ["mu", "sigma"]]) == turing_elapsed(chn)
    @test ismissing(turing_elapsed(DataFrame(mu = [1.0])))

    s = turing_summary(chn)
    @test s.parameters == names(post)
    @test all(s.rhat .< 1.05)
    ss = sampler_summary(chn)
    @test nrow(ss) == 2 && all(0 .< ss.acceptance_rate .<= 1)
    @test size(draws_array(chn)) == (500, 2, 4)

    # Stan-style names, matrices column-major as in CmdStan
    sn = Base.get_extension(RegressionAndOtherStories, :TuringExt).stan_name
    @test sn(Symbol("b[2]")) == "b.2"
    @test sn("S[1, 2]") == "S.1.2"
    @test sn(:sigma) == "sigma"
    @test sn("L.L[2, 1]") == "L.2.1"

    @testset "init" begin
        ci = turing_sample(m; ndraws = 50, nchains = 2, rng = Xoshiro(3),
            init = (mu = 3.0, sigma = 1.0, b = [0.0, 0.0]))
        @test size(ci, 3) == 2
    end

    @testset "turing_summary of a DataFrame" begin
        ps = copy(post)
        @test Matrix(turing_summary(ps; nchains = 2)[:, 2:end]) ≈ Matrix(s[:, 2:end])
        ps.two_mu = 2 .* ps.mu
        @test turing_summary(ps; nchains = 2).mean[5] ≈ 2 * s.mean[1]
    end

    @testset "ReverseDiff" begin
        yr = [1.2, 0.3, -0.4, 2.1, 0.9]
        @model function mr(y)
            mu ~ Normal(0, 2)
            sigma ~ Exponential(1)
            for i in eachindex(y)
                y[i] ~ Normal(mu, sigma)
            end
        end
        rf = turing_summary(turing_sample(mr(yr); rng = Xoshiro(3)))
        rr = turing_summary(turing_sample(mr(yr); rng = Xoshiro(3),
            sampler = NUTS(; adtype = AutoReverseDiff(; compile = true))))
        @test rr.mean ≈ rf.mean rtol = 0.1
    end

    @testset "ordered" begin
        @model function mo()
            c ~ ordered(MvNormal(zeros(3), 2.0 * I))
        end
        co = turing_sample(mo(); ndraws = 200, nchains = 1, rng = Xoshiro(2))
        po = posterior_df(co)
        @test names(po) == ["c.1", "c.2", "c.3"]
        @test all(po[!, "c.1"] .< po[!, "c.2"] .< po[!, "c.3"])
    end

    @testset "turing_quap" begin
        # Globe tossing (chapter 2): mode 6/9, sd 0.157 as in the book
        @model function globe(k)
            p ~ Uniform(0, 1)
            k ~ Binomial(9, p)
        end
        q = turing_quap(globe(6))
        @test q.converged
        @test q.mode[1] ≈ 2 / 3 atol = 1e-4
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
        @model function hib(hx, hy)
            a ~ Normal(0, 1000)
            b ~ Normal(0, 1000)
            sigma ~ Uniform(0, 50)
            for i in eachindex(hy)
                hy[i] ~ Normal(a + b * hx[i], sigma)
            end
        end
        q = turing_quap(hib(hx, hy); init = (a = mean(hy), b = 1.0, sigma = std(hy)))
        @test q.converged
        @test q.names == ["a", "b", "sigma"]
        @test q.mode ≈ [ab; s] rtol = 1e-3
        @test sqrt.([q.vcov[1, 1], q.vcov[2, 2], q.vcov[3, 3]]) ≈ sqrt.([V[1, 1], V[2, 2], s^2 / 2hn]) rtol = 1e-2
        @test distr(q) isa MvNormal
        @test RegressionAndOtherStories.quap_summary(q).parameters == ["a", "b", "sigma"]
        @test occursin("Quadratic approximation", sprint(show, MIME"text/plain"(), q))

        # a vector parameter
        yq = [0.1, 0.5, 2.1, 1.9]; gq = [1, 1, 2, 2]
        @model function mq(y, g)
            a ~ filldist(Normal(0, 5), 2)
            sigma ~ Exponential(1)
            for i in eachindex(y)
                y[i] ~ Normal(a[g[i]], sigma)
            end
        end
        qq = turing_quap(mq(yq, gq))
        @test qq.names == ["a.1", "a.2", "sigma"]
        # an empty vector parameter (no slopes) has no names, and the names stay Strings
        @model function m0(y)
            a ~ Normal(0, 5)
            b ~ filldist(Normal(0, 1), 0)
            y ~ Normal(a, 1)
        end
        q0 = turing_quap(m0(0.5))
        @test q0.names == ["a"] && q0.names isa Vector{String}
        @test q0.mode[1] ≈ 0.5 / (1 + 1 / 25) atol = 1e-4
    end

    if haskey(ENV, "CMDSTAN")
        @testset "Same posterior as Stan" begin
            stan_model = "
            data { int N; vector[N] y; }
            parameters { real mu; real<lower=0> sigma; vector[2] b; }
            model { mu ~ normal(0, 5); sigma ~ exponential(1); b ~ normal(0, 1);
                    y ~ normal(mu, sigma); }"
            post2 = posterior_df(turing_sample(m; rng = Xoshiro(2)))
            res = compare_with_stan("m.test", stan_model, (N = 50, y = y), post2; seed = 1)
            @test res.comparison.model == fill("m.test", 4)
            @test all(abs.(res.comparison.z) .< 0.15)
            @test res.timing.model == "m.test"
            @test res.model isa StanModel
            @test res.timing.turing_s == turing_elapsed(post2)
            @test res.timing.stan_s > 0 && res.timing.stan_chains_s > 0 && res.timing.stan_compile_s >= 0
        end
    end
end

end # module
