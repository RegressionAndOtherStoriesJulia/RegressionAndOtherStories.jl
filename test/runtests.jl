using RegressionAndOtherStories
using Test

@testset "RegressionAndOtherStories" begin
    @testset "data" begin
        @test isfile(ros_datadir("ElectionsEconomy", "hibbs.csv"))
        @test isfile(arm_datadir("radon", "radon.csv"))
        hibbs = CSV.read(ros_datadir("ElectionsEconomy", "hibbs.csv"), DataFrame)
        @test nrow(hibbs) == 16
        @test names(hibbs) == ["year", "growth", "vote", "inc_party_candidate", "other_candidate"]

        # Every csv file in data/ reads
        for dir in (ros_datadir(), arm_datadir()), (root, _, files) in walkdir(dir), f in files
            endswith(f, ".csv") || continue
            @testset "$(relpath(joinpath(root, f), dirname(dir)))" begin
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

    @testset "re-exported from StatisticalRethinking" begin
        for f in (:model_summary, :posterior_df, :summary_value, :link, :lppd,
                  :psisloo, :pk_qualify, :waic, :fit_summary, :loglik, :getellipsepoints,
                  :plot_chains, :trankplot, :notebook_layout, :default_figure_resolution,
                  :binomial_logit_lpmf, :poisson_log_lpmf, :neg_binomial_2_log_lpmf,
                  :ordered_logistic_lpmf, :logistic, :log1pexp, Symbol("scale_df_cols!"))
            @test Base.isexported(RegressionAndOtherStories, f)
        end
    end
end
