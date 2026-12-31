@testset "CmdStan.jl" begin
    @test Base.get_extension(StatBookSuiteTools, :CmdStanExt) !== nothing
    @test cmdstan_info().regressionandotherstories == pkgversion(RegressionAndOtherStories)
    if haskey(ENV, "CMDSTAN")
        # Election and economy (chapter 7): vote ~ growth
        hibbs = CSV.read(ros_datadir("ElectionsEconomy", "hibbs.csv"), DataFrame)
        m = StanModel("hibbs", "
            data { int N; vector[N] x; vector[N] y; }
            parameters { real a; real b; real<lower=0> sigma; }
            model { y ~ normal(a + b * x, sigma); }")
        data = (N = nrow(hibbs), x = hibbs.growth, y = hibbs.vote)
        post = posterior_df(stan(m, Sample(); data, seed = 1))
        @test names(post) == ["a", "b", "sigma"]
        # The book's fit: 46.3 + 3.0 growth, residual sd 3.9
        @test median(post.a) ≈ 46.3 atol = 0.3
        @test median(post.b) ≈ 3.0 atol = 0.15
        @test median(post.sigma) ≈ 3.9 atol = 0.2
        q = quap(m; data, init = (a = 40.0, b = 1.0, sigma = 5.0), seed = 1)
        @test distr(q) isa MvNormal && length(distr(q)) == 3
    else
        @info "CMDSTAN not set: skipping the CmdStan.jl tests"
    end
end
