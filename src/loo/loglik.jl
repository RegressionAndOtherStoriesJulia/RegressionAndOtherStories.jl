"""
    loglik(x)

Pointwise log likelihood, draws × observations: a matrix is returned as is; for
a `StanResult` or `QuapResult` it is taken from the `log_lik` columns of its
draws (a `vector[N] log_lik` in `generated quantities`; the CmdStanExt
extension, needs `using CmdStan`).
"""
loglik(x::AbstractMatrix{<:Real}) = x

export
    loglik
