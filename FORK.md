# ecorecipes/inlabru

This is a fork of [inlabru-org/inlabru](https://github.com/inlabru-org/inlabru)
that carries fixes for bugs found while writing an independent implementation
of R-INLA and inlabru (IntegratedNestedLaplaceApproximation.jl). The fixes are
meant for upstream. This fork is not a separate line of development.

## Branches

* `devel` mirrors upstream `devel`. Nothing is committed to it here.
* `fixes` is upstream `devel` at 33256cd4 with one commit per bug, plus this
  file. To install it, use `remotes::install_github("ecorecipes/inlabru@fixes")`.
  It works with the released or development fmesher; fmesher's own fixes are in
  [ecorecipes/fmesher](https://github.com/ecorecipes/fmesher) (branch `fixes`).
* `fix/NNN-slug` branches each hold one commit on top of upstream `devel`: the
  fix for one bug, with its tests. Each corresponds to one upstream report, and
  can become a pull request on its own.

| Topic branch | Bug |
|---|---|
| `fix/001-bm-marginal-dqfun-inverse` | `bm_marginal(inverse = TRUE)`: the Jacobian calls `dqfun` at a quantile |
| `fix/002-fullchain-drops-eval-functions` | `<component>_eval()` in predictors fails with the default `autodiff = "fullchain"` |
| `fix/003-sample-lgcp-spherical-strategies` | `sample.lgcp()`: the spherical strategies always fail |
| `fix/004-forward-difference-jacobian` | linearisation by forward differences with a fixed step; `bru_method$finite_diff` and `bru_method$taylor` never read |
| `fix/005-logitsum-logit-string` | `aggregate = "logitsum_logit"` always errors |

Each commit message explains the bug, the fix and the tests. The commits on
`fixes` are the topic commits applied in order. The default behaviour is
unchanged, apart from the bug fixes themselves. For example,
`bru_method$finite_diff` still defaults to `"forward"`, with the same steps as
before.
