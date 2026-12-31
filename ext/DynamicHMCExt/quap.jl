# The quadratic approximation of a translated model. The docstring is in src/samplers/quap.jl.

function dhmc_quap(model, t; init = nothing)
    f(x) = -model(TransformVariables.transform(t, x))
    g!(G, x) = ForwardDiff.gradient!(G, f, x)
    x0 = isnothing(init) ? zeros(TransformVariables.dimension(t)) :
        collect(Float64, TransformVariables.inverse(t, init))
    # Step 1, with the log Jacobian of t: it goes to -Inf at the bounds of a
    # constrained parameter, which keeps the optimizer away from them. Without
    # it the log density is flat far out on the unconstrained scale, where
    # the optimizer can stop with a zero gradient at a bound.
    function fj(x)
        θ, logjac = TransformVariables.transform_and_logjac(t, x)
        -(model(θ) + logjac)
    end
    gj!(G, x) = ForwardDiff.gradient!(G, fj, x)
    x1 = Optim.minimizer(Optim.optimize(fj, gj!, x0, Optim.LBFGS()))
    # Step 2, without the Jacobian, from there: the mode of the parameters
    res = Optim.optimize(f, g!, x1, Optim.LBFGS())
    x̂ = Optim.minimizer(res)
    # Covariance on the unconstrained scale, mapped to the parameters with the
    # Jacobian of the transformation. At the mode the gradient is zero, so this
    # equals the inverse negative Hessian on the scale of the parameters.
    H = ForwardDiff.hessian(f, x̂)
    to_values(x) = flat_values(TransformVariables.transform(t, x))
    J = ForwardDiff.jacobian(to_values, x̂)
    V = J * (H \ J')
    names = flat_names(TransformVariables.transform(t, x̂))
    DHMCQuap(t, names, to_values(x̂), (V + V') / 2, Optim.converged(res), res)
end
