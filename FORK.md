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
| `fix/006-augmented-model-inla-subset` | augmented models (crw2, fgn, fgn2, ...): INLA gets the wrong nodes unless the inputs are 1, ..., n |
| `fix/007-besag2-component-size` | besag2 components fail without `n` (set to the graph's size) |
| `fix/008-deprecated-option-ignore-branch` | `bru_options_deprecated()`: options to be ignored are "converted" to `""` |
| `fix/009-bru-summarise-moment-scaling` | `bru_summarise()`: skewness and excess kurtosis scaled by the wrong powers |
| `fix/010-pandemic-latent-unreached-nodes` | `autodiff = "pandemic"`: latent nodes used only through `<label>_latent` are never updated |
| `fix/011-bru-initial-fit-crash` | `bru(options = list(bru_initial = <bru fit>))` fails in `c.bru_log()` |
| `fix/012-materncov-bands-correlation-swapped` | `materncov.bands()`: the correlation band's lower and upper bounds are swapped |
| `fix/013-materncov-bands-covariance-sd0` | `materncov.bands()`: no covariance band when the log-variance sd is 0 |
| `fix/014-spde-posterior-alpha` | `spde.posterior()` draws the Matern curves with alpha = 2 for every model |
| `fix/015-lgcp-ic-intercept-only-nan` | `lgcp_IC()` gives NaN criteria for an intercept-only predictor |
| `fix/016-control-fixed-cdf-no-effect` | `control.fixed`'s `cdf` and `quantiles` have no effect through `bru()` (documented) |
| `fix/017-hierarchical-basis-documented-defaults` | `make_hierarchical_mesh_basis()` documents `method = "laplace"` and `alpha = (1 + d) / 2` as defaults, but uses `"graphdistance"` and `alpha = 1` (documented) |
| `fix/018-cv-partition-dots-unused` | `cv_partition()` documents `...` as unused, but passes it to `fm_nonconvex_hull()` (documented) |
| `fix/019-cv-partition-grid-defaults` | `cv_partition()` fails with its default (`NULL`) grid arguments unless given `nrows` and `ncols`, or `resolution` alone |

Each commit message explains the bug, the fix and the tests. The commits on
`fixes` are the topic commits applied in order; the tests of 006–015 and 019
are in new test files of their own (016–018 change documentation only). 019
changes behaviour only where `cv_partition()` failed: without grid arguments
it takes terra's default grid of 10 rows and 10 columns, and `resolution`
takes precedence over `nrows` and `ncols`. The default behaviour is
unchanged, apart from the bug fixes themselves. For example,
`bru_method$finite_diff` still defaults to `"forward"`, with the same steps as
before.
