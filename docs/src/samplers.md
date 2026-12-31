# Using a sampler

RegressionAndOtherStories.jl works with three samplers. The code for each is a [package extension](https://pkgdocs.julialang.org/v1/creating-packages/#Conditional-loading-of-code-in-packages-(Extensions)): it loads when you load the packages of that sampler next to RegressionAndOtherStories.jl. The extensions are in [StatBookSuiteTools.jl](https://github.com/StatisticalRethinkingJulia/StatBookSuiteTools.jl), which RegressionAndOtherStories.jl loads.

| Sampler | Load with | Adds |
|:--|:--|:--|
| CmdStan.jl | `using RegressionAndOtherStories, CmdStan` | `posterior_df`, `fit_summary`, `distr` and `loglik` for Stan results, `compare_with_stan`, `cmdstan_info` |
| DynamicHMC.jl | `using RegressionAndOtherStories, DynamicHMC, TransformVariables` | `dhmc_sample`, `dhmc_quap`, `posterior_df` of their results, `dhmc_summary`, `tree_summary` |
| Turing.jl | `using RegressionAndOtherStories, Turing, MCMCChains` | `turing_sample`, `turing_quap`, `posterior_df` of their results, `turing_summary`, `sampler_summary` |

The packages of the sampler must be in your environment, for example after `Pkg.add(["RegressionAndOtherStories", "Turing", "MCMCChains"])`. TransformVariables.jl has the transformations (`as`, `asℝ`, `asℝ₊`) that a DynamicHMC model needs.

The examples below fit the incumbent party's vote share on economic growth, with the Hibbs data and simple priors.

## CmdStan.jl

```julia
using RegressionAndOtherStories, CmdStan

hibbs = CSV.read(ros_datadir("ElectionsEconomy", "hibbs.csv"), DataFrame)

m = StanModel("hibbs", "
data { int N; vector[N] growth; vector[N] vote; }
parameters { real a; real b; real<lower=0> sigma; }
model {
    a ~ normal(50, 20);
    b ~ normal(0, 10);
    sigma ~ exponential(0.1);
    vote ~ normal(a + b * growth, sigma);
}")

fit = stan(m, Sample(); data = (N = nrow(hibbs), growth = hibbs.growth, vote = hibbs.vote))
post = posterior_df(fit)
model_summary(post, [:a, :b, :sigma])
```

## DynamicHMC.jl

A struct holds the data, and calling it with the parameters `θ` returns the log density. The transformation has the constraints of the parameters.

```julia
using RegressionAndOtherStories, DynamicHMC, TransformVariables

hibbs = CSV.read(ros_datadir("ElectionsEconomy", "hibbs.csv"), DataFrame)

struct Hibbs
    growth::Vector{Float64}
    vote::Vector{Float64}
end
(m::Hibbs)(θ) = logpdf(Normal(50, 20), θ.a) + logpdf(Normal(0, 10), θ.b) +
    logpdf(Exponential(10), θ.sigma) +
    sum(logpdf.(Normal.(θ.a .+ θ.b .* m.growth, θ.sigma), m.vote))

t = as((a = asℝ, b = asℝ, sigma = asℝ₊))

r = dhmc_sample(Hibbs(hibbs.growth, hibbs.vote), t)
dhmc_summary(r)
post = posterior_df(r)

q = dhmc_quap(Hibbs(hibbs.growth, hibbs.vote), t; init = (a = 46.0, b = 3.0, sigma = 4.0))   # quadratic approximation
```

## Turing.jl

Constraints come from the support of the priors: `sigma ~ Exponential(10)` keeps `sigma` positive.

```julia
using RegressionAndOtherStories, Turing, MCMCChains

hibbs = CSV.read(ros_datadir("ElectionsEconomy", "hibbs.csv"), DataFrame)

@model function hibbs_model(growth, vote)
    a ~ Normal(50, 20)
    b ~ Normal(0, 10)
    sigma ~ Exponential(10)
    for i in eachindex(vote)
        vote[i] ~ Normal(a + b * growth[i], sigma)
    end
end

chn = turing_sample(hibbs_model(hibbs.growth, hibbs.vote))
turing_summary(chn)
post = posterior_df(chn)

q = turing_quap(hibbs_model(hibbs.growth, hibbs.vote); init = (a = 46.0, b = 3.0, sigma = 4.0))   # quadratic approximation
```

Stan's `ordered` is `ordered` of Bijectors.jl: `using Turing.Bijectors: ordered`.

## Comparing with Stan

After `using CmdStan`, [`compare_with_stan`](@ref) runs the Stan version of a model and puts its posterior next to DynamicHMC or Turing draws.

## Moving from the support packages

Up to v3, each sampler had a support package that re-exported RegressionAndOtherStories.jl. Their code is now in RegressionAndOtherStories.jl, under the same names. Replace the `using` line, and in your environment the support package by RegressionAndOtherStories.jl v4 and the packages of the sampler:

| Before | After |
|:--|:--|
| `using RegressionAndOtherStoriesCmdStanPlutoSupport` | `using RegressionAndOtherStories, CmdStan` |
| `using RegressionAndOtherStoriesDHMCPlutoSupport` | `using RegressionAndOtherStories, DynamicHMC, TransformVariables` |
| `using RegressionAndOtherStoriesTuringPlutoSupport` | `using RegressionAndOtherStories, Turing, MCMCChains` |

What else is different:

* The support packages also re-exported CategoricalArrays, DataStructures, Dates, DelimitedFiles, NamedTupleTools, OrderedCollections and Unicode (and the CmdStan one MetaGraphs): load the ones you use yourself, for example `using CategoricalArrays, Dates`.
* The Turing support package also exported `ordered`: add `using Turing.Bijectors: ordered` where you use it.
* The DynamicHMC support package also re-exported LogDensityProblems.jl and TransformedLogDensities.jl: load them yourself if you call them.
* `cmdstan_info()` no longer has the field `support`.

The support packages only work with v3, so an environment can't hold both.
