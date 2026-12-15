# The functions this package shares with the notebooks (from StatisticalRethinking.jl v6)

@testset "link" begin
    d = DataFrame(:a => [1, 2], :b => [1, 1])
    @test link(d, (r, x) -> r.a + x * r.b, 1:2) == [[2, 3], [3, 4]]
end

@testset "model_summary" begin
    Random.seed!(1)
    df = DataFrame(a = randn(10_000) .+ 5, b = 2 .* randn(10_000))
    ms = model_summary(df, [:a, :b])
    @test names(ms) == ["parameters", "median", "mad_sd", "mean", "std"]
    @test ms.parameters == ["a", "b"]
    @test ms.mean[1] ≈ 5 atol=0.05
    @test ms.std[2] ≈ 2 atol=0.05
    @test model_summary(df, ["a"]).parameters == ["a"]
end

@testset "scale_df_cols!" begin
    df = DataFrame(x = [1.0, 2.0, 3.0], y = [2.0, 4.0, 9.0])
    scale_df_cols!(df, :x)
    @test df.x_s ≈ [-1.0, 0.0, 1.0]
    scale_df_cols!(df, [:y], "_z")
    @test mean(df.y_z) ≈ 0 atol=1e-12
    @test std(df.y_z) ≈ 1
end

@testset "lppd" begin
    df = DataFrame(:mu => [0.0, 1.0])
    @test lppd(df, (r, x) -> Normal(r.mu + x, 1.0), 0:3, 3:-1:0) ≈
        [-3.5331959794720684, -1.1380087295845114, -1.9106724357818656, -6.082335295491998]
end

@testset "logistic and summary_value" begin
    @test logistic(0.0) == 0.5
    ms = DataFrame(parameters = ["a", "b"], mean = [1.0, 2.0], std = [0.1, 0.2])
    @test summary_value(ms, :b, :mean) == 2.0
    @test summary_value(ms, "a", "std") == 0.1
    fs = DataFrame(name = ["a", "b[1]"], Mean = [1.0, 3.0])
    @test summary_value(fs, "b[1]", :Mean) == 3.0
    @test_throws ArgumentError summary_value(ms, :c, :mean)
end

@testset "psisloo and waic" begin
    # Normal model with known sd: compare with exact leave-one-out
    rng = Random.Xoshiro(7)
    y = randn(rng, 20)
    n = length(y)
    mu = mean(y) .+ randn(rng, 4000) ./ sqrt(n)
    ll = [logpdf(Normal(m, 1), yi) for m in mu, yi in y]
    exact = [logpdf(Normal((sum(y) - yi) / (n - 1), sqrt(1 + 1 / (n - 1))), yi) for yi in y]

    loo, loos, ks = psisloo(ll)
    @test loos ≈ exact atol = 0.03
    @test loo ≈ sum(loos)
    @test length(ks) == n
    @test psisloo(collect(ll')')[2] ≈ loos     # also accepts an adjoint

    w = waic(ll)
    @test w.WAIC ≈ -2loo atol = 0.1
    @test w.WAIC ≈ -2 * (w.lppd - w.penalty)
    @test sum(waic(ll; pointwise = true).WAIC) ≈ w.WAIC

    @test var2([1, 2, 3]) ≈ 2 / 3
    @test pk_qualify([0.1, 0.5, 0.6, 0.7, 0.9, 1.0, 1.1, Inf, NaN]) ==
        (good = 2, ok = 2, bad = 2, very_bad = 3)
end

@testset "Stan-style lpmfs" begin
    for (k, n, eta) in [(0, 5, -1.3), (3, 10, 0.4), (7, 7, 2.0)]
        @test binomial_logit_lpmf(k, n, eta) ≈ logpdf(Binomial(n, logistic(eta)), k)
    end
    @test isfinite(binomial_logit_lpmf(3, 10, 40.0))   # logistic(40.0) rounds to 1
    for (k, eta) in [(0, -0.5), (4, 1.2), (30, 3.3)]
        @test poisson_log_lpmf(k, eta) ≈ logpdf(Poisson(exp(eta)), k)
    end
    @test categorical_logit_lpmf(2, (0.3, -1.1, 0.0)) ≈ log(softmax([0.3, -1.1, 0.0])[2])
    for (k, eta, phi) in [(0, 0.5, 2.0), (7, 2.1, 0.7), (40, 3.0, 15.0)]
        mu = exp(eta)
        @test neg_binomial_2_log_lpmf(k, eta, phi) ≈ logpdf(NegativeBinomial(phi, phi / (mu + phi)), k)
    end
    c = [-1.9, -1.2, -0.7, 0.3, 0.9, 1.8]
    for eta in [-0.8, 0.0, 1.3]
        p = diff([0.0; 1 .- logistic.(eta .- c); 1.0])
        @test [ordered_logistic_lpmf(k, eta, c) for k in 1:7] ≈ log.(p)
    end
    @test isfinite(ordered_logistic_lpmf(4, 50.0, c))
end

@testset "compare_posteriors" begin
    p1 = DataFrame("a.1" => [1.0, 2.0, 3.0], "a.2" => [0.0, 0.0, 3.0], "b" => [1.0, 1.0, 4.0])
    p2 = DataFrame("a.1" => [2.0, 3.0, 4.0], "b" => [1.0, 2.0, 3.0])
    c = compare_posteriors(p1, p2; labels = ("dhmc", "stan"))
    @test c.parameters == ["a.1", "b"]
    @test c.z ≈ [-1.0, 0.0]
    @test names(c) == ["parameters", "mean_dhmc", "mean_stan", "sd_dhmc", "sd_stan", "z"]
    @test compare_posteriors(p1, p2, [:a]; labels = ("turing", "stan")).parameters == ["a.1"]
end

@testset "getellipsepoints" begin
    x, y = getellipsepoints([1.0, 2.0], [4.0 0.0; 0.0 1.0], 0.95)
    @test length(x) == length(y) == 100
    r = sqrt(quantile(Chisq(2), 0.95))
    @test maximum(x) ≈ 1 + 2r atol = 0.01
    @test maximum(y) ≈ 2 + r atol = 0.01
end

@testset "notebook_layout" begin
    @test notebook_layout() isa HTML
    @test occursin("38%", repr("text/html", notebook_layout(right = "max(200px, 38%)")))
end

@testset "generic functions" begin
    # Declared here; methods come from the CmdStan extension and the support packages
    for f in (posterior_df, fit_summary, distr)
        @test f isa Function
        @test parentmodule(f) === RegressionAndOtherStories
    end
end
