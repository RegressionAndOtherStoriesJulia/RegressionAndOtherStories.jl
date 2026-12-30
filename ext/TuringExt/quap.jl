# The quadratic approximation of a Turing.jl model. The docstring is in src/samplers/quap.jl.

function turing_quap(model::DynamicPPL.Model; init = nothing, kwargs...)
    kw = isnothing(init) ? (; kwargs...) : (; initial_params = InitFromParams(init), kwargs...)
    mp = maximum_a_posteriori(model; kw...)
    template = (; (Symbol(string(k)) => v for (k, v) in pairs(mp.params))...)
    x̂ = flat_values(template)
    f(x) = logjoint(model, unflatten(template, x))
    H = ForwardDiff.hessian(f, x̂)
    # At a mode the negative Hessian is positive definite. It is not when the
    # optimizer stopped elsewhere, e.g. at a bound of a constrained parameter:
    # then the approximation is not usable; try another `init`.
    at_mode = isposdef(Symmetric(-H))
    at_mode || @warn "turing_quap: the negative Hessian is not positive definite, so this is not a mode; try another `init`." mode = x̂
    V = at_mode ? inv(Symmetric(-H)) : pinv(-H)
    converged = string(mp.optim_result.retcode) == "Success" && at_mode
    TuringQuap(template, flat_names(template), x̂, Matrix((V + V') / 2), converged, mp)
end
