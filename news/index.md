# Changelog

## ale (development version)

### Bug fixes

- [`ALE()`](https://tripartio.github.io/ale/reference/ALE.md) preserves
  distinct numeric bin boundaries and their observation counts when the
  boundaries share the same default text representation
  ([@Mark-iGit](https://github.com/Mark-iGit),
  [\#56](https://github.com/tripartio/ale/issues/56)).
- [`ALE()`](https://tripartio.github.io/ale/reference/ALE.md) calculates
  effects from base R data frames containing the outcome and a single
  predictor ([@Mark-iGit](https://github.com/Mark-iGit),
  [\#60](https://github.com/tripartio/ale/issues/60)).
- [`ModelBoot()`](https://tripartio.github.io/ale/reference/ModelBoot.md)
  supports outcome-only base R data frames for intercept-only models
  when `output_ale = FALSE`, including held-out predictions and saved
  data samples ([\#60](https://github.com/tripartio/ale/issues/60)).
- `rotate_2d()`, `rotate_3d()`, `x_rotate_3d()`, `intrapolate_2D()`, and
  `intrapolate_3D()` preserve singleton dimensions. `extract_3D_diags()`
  returns each valid diagonal origin once
  ([\#62](https://github.com/tripartio/ale/issues/62)).

### Under the hood

- Completely cleaned up the test suite to be thorough yet minimalist.

## ale 0.6.0

CRAN release: 2026-11-20

### New features

- [`append_stats()`](https://tripartio.github.io/ale/reference/append_stats.md)
  adds or recalculates statistics on existing `ALE` objects, using saved
  bootstrap data and a complete outcome reference when needed;
  [`append_p()`](https://tripartio.github.io/ale/reference/append_stats.md)
  adds or replaces p-values on `ALE` objects or `ModelBoot` objects with
  retained bootstrap data, using an explicitly supplied `ALEpDist`
  distribution and refreshing ALER bands
  ([\#53](https://github.com/tripartio/ale/issues/53)).
- [`summary()`](https://rdrr.io/r/base/summary.html) methods have been
  implemented for `ALE` and `ModelBoot` objects. They print a summary of
  ALE statistics to the console. When there are no ALE statistics
  available, they print a message saying so.
- With the `show_2d_bin_sizes` logical argument
  [`ALEPlots()`](https://tripartio.github.io/ale/reference/ALEPlots.md),
  the 2D ALE plots display of hollow bin-size squares and a % data
  legend is now optional.
  ([\#44](https://github.com/tripartio/ale/issues/44))
- With the `aled_fun` argument of the
  [`ALE()`](https://tripartio.github.io/ale/reference/ALE.md) and
  [`ALEpDist()`](https://tripartio.github.io/ale/reference/ALEpDist.md)
  constructors, we may optionally choose to calculate ALE deviation
  based on standard deviations or variances instead of the default mean
  absolute deviation.
- The widths of 1D ALE plots for non-numerical variables are now
  proportional to the frequency of the data. We find these proportional
  widths more intuitive than the text annotations that previously
  indicated the percentages, which have now been removed. The minimum
  width can be controlled with the `min_col_widths` argument of the
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) method for
  `ALE`.
- For 1D plots of categorical variables, only a maximum of 10 distinct
  values (e.g., factor levels) are now shown (the default 10 is
  adjustable with the `consolid_cats` argument of the
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) method for
  `ALE`). The top `consolid_cats - 1` values in ALE strength are shown
  and all other values are consolidated into an “other” category.
- With the default value `"levels"` of the `fct_order` argument to the
  [`ALE()`](https://tripartio.github.io/ale/reference/ALE.md)
  constructor, unordered factors are now sorted in the order of the
  factor levels (characters columns are sorted in alphabetical order of
  their unique values). An alternative `"y_col"` sorts based on the
  increasing mean values of the predictions of the outcome variable for
  each factor level. The `"ksd"` option allows compatibility with the
  original `ALEPlot` reference implementation.
- The `max_num_bins` argument to the
  [`ALE()`](https://tripartio.github.io/ale/reference/ALE.md)
  constructor now accepts a special list format that allows the
  specification of per-column maximum ALE bin sizes for numeric input
  columns, with dimension-specific defaults for columns not named. For
  details, see documentation for
  [`ALE()`](https://tripartio.github.io/ale/reference/ALE.md).
- Parallelization can be controlled with a global option `ale.parallel`.
  For example, you can set 4 CPU cores with `options(ale.parallel = 4)`.
- The [ranger](https://imbs-hl.github.io/ranger/) package is
  automatically recognized so that `y_col` and `pred_fun` don’t need to
  be specified. In the future, a very few other very popular packages
  and frameworks will also be automatically recognized, but there will
  be no attempt to cover most packages: `pred_fun` remains the general
  way to customize predict functions for packages that don’t work out of
  the box.
- ALE statistics now output ALER (ALER max – ALER min) and NALER (NALER
  max – NALER min) directly, not just the \_max and \_min versions,
  which are retained.

### Performance improvements

- [`ALE()`](https://tripartio.github.io/ale/reference/ALE.md),
  [`ALEpDist()`](https://tripartio.github.io/ale/reference/ALEpDist.md),
  and
  [`ModelBoot()`](https://tripartio.github.io/ale/reference/ModelBoot.md)
  run locally when `parallel = 0` or a batch has at most one job,
  avoiding repeated future preparation inside model and random-variable
  iterations (#noissue). They thus execute faster than before.

### Bug fixes

We have dealt with innumerable bugs during our development journey but,
fortunately, very few publicly signalled bugs. Only fixes for publicly
reported bugs are indicated here.

- [`ALE()`](https://tripartio.github.io/ale/reference/ALE.md) now warns
  early about requested predictors with only one observed value and
  returns zero main and interaction effects for them, including
  bootstrap iterations.
  ([\#43](https://github.com/tripartio/ale/issues/43))
- Unnamed single-column prediction matrices, including binary
  predictions from
  [`nnet::nnet()`](https://rdrr.io/pkg/nnet/man/nnet.html), are now
  accepted and named after the outcome column.
  ([\#41](https://github.com/tripartio/ale/issues/41))
- [`get()`](https://tripartio.github.io/ale/reference/get.md) for `ALE`
  and `ModelBoot` objects now returns named statistics in the requested
  order within each term.
  ([\#40](https://github.com/tripartio/ale/issues/40))
- [`get()`](https://tripartio.github.io/ale/reference/get.md) now raises
  a clear error when confidence regions are requested without p-values.
  [`summary()`](https://rdrr.io/r/base/summary.html) for `ALE` and
  `ModelBoot` objects silently omits confidence-region sections when
  p-values are absent.
  ([\#38](https://github.com/tripartio/ale/issues/38))
- Chained
  [`customize()`](https://tripartio.github.io/ale/reference/customize.md)
  calls with `zoom_x` or `zoom_y` now preserve the existing limits of
  the other axis. ([\#37](https://github.com/tripartio/ale/issues/37))
- [`ALE()`](https://tripartio.github.io/ale/reference/ALE.md) now checks
  the outcome column and prediction type when accepting an `ALEpDist`
  distribution, in addition to the model identity. `ALEpDist` retains
  the original prediction settings, including for surrogates.
  ([\#36](https://github.com/tripartio/ale/issues/36))
- Update parallelization settings to handle massive parallelization
  ([\#16](https://github.com/tripartio/ale/issues/16)) and refactor code
  ([\#17](https://github.com/tripartio/ale/issues/17)).
- Use
  [`parallelly::availableCores()`](https://parallelly.futureverse.org/reference/availableCores.html)
  directly in preparation for its re-export being removed from
  [future](https://future.futureverse.org). The
  [future](https://future.futureverse.org) and
  [parallelly](https://parallelly.futureverse.org) packages are now
  suggested dependencies because both are required dependencies of the
  imported [furrr](https://github.com/futureverse/furrr) package
  ([\#18](https://github.com/tripartio/ale/issues/18)).
- Handle missing 1D ALE bins during model bootstrapping
  ([\#19](https://github.com/tripartio/ale/issues/19)).

### Changed functionality

- [`ALE()`](https://tripartio.github.io/ale/reference/ALE.md),
  [`ALEpDist()`](https://tripartio.github.io/ale/reference/ALEpDist.md),
  and
  [`ModelBoot()`](https://tripartio.github.io/ale/reference/ModelBoot.md)
  use reproducible iteration streams with matching R random inputs in
  serial and parallel execution, and restore the caller’s RNG kinds and
  full seed state. The new stream policy changes historical random
  results (#noissue).

- [`ModelBoot()`](https://tripartio.github.io/ale/reference/ModelBoot.md)
  completes the full-data calculation before bootstrapping and passes
  its canonical ALE bins explicitly to every iteration, giving serial
  and parallel bootstrap calculations the same grids (#noissue).

- [`ALE()`](https://tripartio.github.io/ale/reference/ALE.md),
  [`ModelBoot()`](https://tripartio.github.io/ale/reference/ModelBoot.md),
  [`ALEPlots()`](https://tripartio.github.io/ale/reference/ALEPlots.md),
  their [`get()`](https://tripartio.github.io/ale/reference/get.md)
  methods, and
  [`customize()`](https://tripartio.github.io/ale/reference/customize.md)
  expose complete defaults for fixed string choices and match them
  exactly with
  [`rlang::arg_match()`](https://rlang.r-lib.org/reference/arg_match.html).
  Nullable and mixed-type arguments retain their existing validation and
  forms, and coordinated selector behaviour is preserved.
  [`x_medoids()`](https://tripartio.github.io/ale/reference/x_medoids.md)
  also matches its choices exactly; abbreviated `sort_by` values such as
  “sil” must now be written in full as “silhouette” (#noissue).

- `max_num_bins` defaults to `list(d1 = 1000L, d2 = 10L)` and supports
  independent per-column `except_d1` and `except_d2` limits. Explicit
  lists need defaults or exceptions only for the numeric variables
  requested in each dimension. Use
  [`list()`](https://rdrr.io/r/base/list.html) for non-numeric effects;
  `NULL`, scalar inputs, and the former `default` and `except` elements
  are rejected.

- The `require_same_p` argument of
  [`ALE()`](https://tripartio.github.io/ale/reference/ALE.md) has been
  renamed to `require_p_model_match` without a compatibility alias.
  Setting it to `FALSE` disables all p-value compatibility checks.

- `max_num_bins` now creates `n+1` bins instead of exactly the specified
  `n` bins. The bottom bin is reserved for the minimum value in the
  data. This is a reversion to the original behaviour of the reference
  {ALEPlot} package.

- Parallelization has been disabled by default (`parallel` = 0)
  ([\#16](https://github.com/tripartio/ale/issues/16)).

- The `pred_fun` argument in
  [`ALE()`](https://tripartio.github.io/ale/reference/ALE.md) and other
  constructors now defaults to `NULL`. However, the functionality is
  unchanged: the default still creates the same generic custom
  prediction function as before.

### Documentation

- Added an article that demonstrates how to use the
  [`customize()`](https://tripartio.github.io/ale/reference/customize.md)
  function for `ALEPlots`: [“Customizing ALE
  plots”](https://tripartio.github.io/ale/articles/customize-plots.html).
- Added two articles with examples of applying ALE: [“Analyzing a Large
  Corn Yield Dataset with ALE-Based
  Inference”](https://tripartio.github.io/ale/articles/ale-acdc-corn.html)
  and [“Analyzing a Small Rice Yield Dataset with ALE-Based
  Inference”](https://tripartio.github.io/ale/articles/ale-gomez-rice.html).
- To minimize the size of the CRAN package, all vignettes except for
  [`vignette('ale-intro')`](https://tripartio.github.io/ale/articles/ale-intro.md)
  have been removed from the CRAN package and are now available only on
  the development website at
  <https://tripartio.github.io/ale/articles/>.
- Replaced GAM examples in README to random forests. Converted the
  README file from RMarkdown to Quarto.
- Converted all RMarkdown vignettes and articles to Quarto.
- Updated package logo.

### Under the hood

We now use OpenAI Codex to help development and maintenance. Codex
changes are not specifically highlighted in this change log, but
[numerous
PRs](https://github.com/tripartio/ale/pulls?q=is%3Apr+state%3Aclosed)
are heavily assisted by Codex.

## ale 0.5.3

CRAN release: 2025-09-12

### New features

- [`retrieve_rds()`](https://tripartio.github.io/ale/reference/retrieve_rds.md)
  is a documentation utility function to either retrieve a serialized
  RDS file from a URL or else run a code block if the URL retrieval
  fails. It is used in vignettes, examples and other documentation to
  create or retrieve large objects that are too slow to be created on
  the spot.

## ale 0.5.2

CRAN release: 2025-08-29

### New features

- Customize `ALEPlots` by appending `ggplot` layers with the
  [`customize()`](https://tripartio.github.io/ale/reference/customize.md)
  function.
- Function
  [`invert_probs()`](https://tripartio.github.io/ale/reference/invert_probs.md)
  inverts probabilities (subtracts from 1) for `ALE` and `ALEpDist`
  objects.

### Bug fixes

- The ALEPlot package has been delisted from CRAN, so remove all
  references to it.
- Accordingly, the former vignette or article comparing the {ale} and
  {ALEPlot} packages has been removed.
- Allow numeric binary predictions. Formerly, binary predictions
  errored, even if they were numeric.
- Larger datasets now properly sample. For datasets \> 500 lines, the
  code had a mismatch in the size of the original dataset and the
  sampled dataset.

### Documentation

- Serialize all slow-generating objects in vignettes, examples, and
  other documentation so that they can be more quickly run by users.
  They are now all downloaded directly from GitHub. This significantly
  speeds up package checking and building (though this speedup is
  invisible to users).

## ale 0.5.0

CRAN release: 2025-04-09

We have deeply rethought the vision of this package and have completely
rewritten the entire package to support existing, new, and future
planned functionality. The changes are so radical that there is no
continuity with the previous version 0.3.1. Thus, we’ve skipped a
version number and now are at version 0.5.0.

Honestly, we can’t keep track of all the changes; experienced users are
advised to rerun the vignettes to get up to speed with the new version.
We apologize for the discontinuity but we trust that the latest version
is easier to use and much more functional. What follows is a list of
some of the most notable changes we’ve kept track of.

### Breaking changes

- The underlying algorithm for calculating ALE has been completely
  rewritten to be more scalable.
- In addition to rewriting the code under the hood, the structure of all
  `ale` package objects has been completely rewritten. The latest
  objects are not compatible with earlier versions. However, the new
  structure supports the roadmap of future functionality, so we hope
  that there will be minimal changes in the future that interrupt
  backward compatibility.
- We have created four new [S7](https://rconsortium.github.io/S7/)
  classes to represent different kinds of `ale` package objects:
  - `ALE`: the core `ale` package object that holds ALE data for a model
    (replaces the former
    [`ale()`](https://tripartio.github.io/ale/reference/ale-package.md)
    and `ale_ixn()` functions).
  - `ModelBoot`: results of full-model bootstrapping (replaces the
    former `model_bootstrap()` function).
  - `ALEPlots`: store ALE plots generated from either `ALE` or
    `ModelBoot` with convenient
    [`print()`](https://rdrr.io/r/base/print.html) and
    [`plot()`](https://rdrr.io/r/graphics/plot.default.html) methods.
  - `ALEpDist`: p-value distribution information (replaces the former
    `create_p_dist()` function).
- With the extensive rewrite, we no longer depend on `{ALEPlot}` package
  code and so now claim full authorship of the code. One of the most
  significant implications of this is that we have decided to change the
  package license from the GPL 2 to MIT, which permits maximum
  dissemination of our algorithms.
- `ale_ixn()` has been eliminated and now both 1D and 2D ALE are
  calculated with the
  [`ALE()`](https://tripartio.github.io/ale/reference/ALE.md)
  constructor.
- The `ALE` object constructor no longer produces plots directly. ALE
  plots are now created as `ALEPlots` objects using the newly added
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) methods that
  create all possible plots from the ALE data from `ALE` or `ModelBoot`
  objects. Thus, serializing `ALE` objects now avoids the previous
  problems of environment bloat of the included `ggplot` objects.
- Renamed the `rug_sample_size` argument of the `ALE` constructor to
  `sample_size`. Now it reflects the size of `data` that should be
  sampled in the `ale` object, which can be used not only for rug plots
  but for other purposes.

### New features

- The `x_cols` argument in
  [`ALE()`](https://tripartio.github.io/ale/reference/ALE.md) now
  supports a complex syntax for specifying which specific columns for 1D
  ALE or pairs of columns for 2D interactions are desired. It also
  supports specification using standard R formula syntax.
- New [`get()`](https://tripartio.github.io/ale/reference/get.md)
  methods now provide convenient access to `ALE`, `ModelBoot`, and
  `ALEPlots` objects.
- Confidence regions for 1D ALE are now reported more compactly.
- With the creation of
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) methods,
  eliminated the `compact_plots` to
  [`ale()`](https://tripartio.github.io/ale/reference/ale-package.md).
- [`print()`](https://rdrr.io/r/base/print.html) and
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) methods have
  been added to the `ale_plots` object.
- A [`print()`](https://rdrr.io/r/base/print.html) method has been added
  to the `ALE` object.
- Interactions are now supported between pairs of categorical variables.
  (Before, only numerical pairs or pairs with one numerical and one
  categorical were supported.)
- Bootstrapping is now supported for ALE interactions.
- 2D ALE plots have been completely rewritten. They are still
  implemented as tiled heatmaps but now are faceted by bootstrap
  quantile when ALE is bootstrapped.
- ALE statistics are now supported for interactions, including
  confidence regions.
- Categorical y outcomes are now supported.
- For categorical y outcomes, plots are created for one category at a
  time and also for all categories combined. For 1D ALE, separate plots
  are available for categories overlaid on one plot and for categories
  faceted. For 2D ALE, plots faceted by category are available.
- ‘boot_data’ is now an output option from ale(). It outputs the ALE
  values from each bootstrap iteration.
- `model_bootstrap()` has added various model performance measures that
  are validated using bootstrap validation with the .632 correction.
- The structure of `p_funs` has been completely changed; it has now been
  converted to an object named `ale_p` and the functions are separated
  from the object as internal functions. The function `create_p_funs()`
  has been renamed `create_p_dist()`.
- [`ALEpDist()`](https://tripartio.github.io/ale/reference/ALEpDist.md)
  now produces three types of p-values: “exact” (very slow) with at
  least 1000 random iterations on the original model; “approx” for 100
  to 999 iterations on the original model; and “surrogate” for much
  faster but less reliable p-values based on a surrogate linear model.
  See
  [`ALEpDist()`](https://tripartio.github.io/ale/reference/ALEpDist.md)
  for details.
- Character input data is now accepted as a categorical datatype. It is
  handled the same as unordered factors.
- Plots that display categorical outcomes all on one plot are yet to be
  implemented. For now, each class or category must be plotted at a
  time.
- Although the standard {ALE} class supports 2D ALE interactions with
  ALE bootstrapping, {ModelBoot} does not yet support full-model
  bootstrapping for 2D ALE interactions.

### Bug fixes

We have dealt with innumerable bugs during our development journey but,
fortunately, very few publicly signalled bugs. Only fixes for publicly
reported bugs are indicated here.

- Gracefully fails instead of crashing when the input data has missing
  values.

### Under the hood

One of the most fundamental changes is not directly visible but affects
how some ALE values are calculated. In certain very specific cases, the
ALE values are now slightly different from those of the reference
`{ALEPlot}` package. These are only for non-numerical variables for some
prediction types other than predictions scaled on the response variable.
(E.g., a binary or categorical variable for a logarithmic prediction not
scaled to the same scale as the response variable.) We made this change
for two reasons:

- We can understand our implementation and its interpretation for these
  edge cases much better than that of the reference `{ALEPlot}`
  implementation. These cases are not covered at all in the base ALE
  scientific article and they are poorly documented in the `{ALEPlot}`
  code. We cannot help users to interpret results that we do not
  understand ourselves.
- Our implementation lets us write code that scales smoothly for
  interactions of arbitrary depth. In contrast, the `{ALEPlot}`
  reference implementation is not scalable: custom code must be written
  for each type and each degree of interaction.

Other than for these edge cases, our implementation continues to give
identical results to the reference `{ALEPlot}` package.

Other notable changes that might not be readily visible to users:

- Update required R version to \>= 4.2.0 because it uses the \|\> pipe
  with placeholder.
- Move all performance metrics to a new dedicated package,
  [staccuracy](https://github.com/tripartio/staccuracy).
- Reduce dependencies by doing more with the
  [rlang](https://rlang.r-lib.org) and [cli](https://cli.r-lib.org)
  packages. Reduced the imported functions to a minimum.
- Package messages, warnings, and errors now use
  [cli](https://cli.r-lib.org).
- Replace `{assertthat}` with custom validation functions that adapt
  some `{assertthat}` code.
- Use `helper.R` test files so that some testing objects are available
  to the loaded package.
- Configure [future](https://future.futureverse.org) parallelization
  code to restore original values on exit.
- Configure code that uses a random seed to restore the original system
  seed on exit.
- Improve memory efficiency of `ale_p` objects.
- Update plotting code for compatibility with
  [ggplot2](https://ggplot2.tidyverse.org) 3.5.
- Add testing code coverage with [covr](https://covr.r-lib.org).

### Known issues to be addressed in a future version

- Effects plots for interactions have not yet been implemented.

## ale 0.3.0

CRAN release: 2024-02-13

The most significant updates are the addition of p-values for the ALE
statistics, the launching of a pkgdown website which will henceforth
host the development version of the package, and parallelization of core
functions with a resulting performance boost.

### Breaking changes

- One of the key goals for the `ale` package is that it would be truly
  model-agnostic: it should support any R object that can be considered
  a model, where a model is defined as an object that makes a prediction
  for each input row of data that it is provided. Towards this goal, we
  had to adjust the custom predict function to make it more flexible for
  various kinds of model objects. We are happy that our changes now
  enable support for `tidymodels` objects and various survival models
  (but for now, only those that return single-vector predictions). So,
  **in addition to taking required `object` and `newdata` arguments, the
  custom predict function `pred_fun` in the
  [`ale()`](https://tripartio.github.io/ale/reference/ale-package.md)
  function now also requires an argument for `type` to specify the
  prediction type**, whether it is used or not. This change breaks
  previous code that used custom predict functions, but it allows `ale`
  to analyze many new model types than before. Code that did not require
  custom predict functions should not be affected by this change. See
  the updated documentation of the
  [`ale()`](https://tripartio.github.io/ale/reference/ale-package.md)
  function for details.

- Another change that breaks former code is that the arguments for
  `model_bootstrap()` have been modified. Instead of a cumbersome
  `model_call_string`, **`model_bootstrap()` now uses the
  [insight](https://easystats.github.io/insight/) package to
  automatically detect many R models and directly manipulate the model
  object as needed**. So, the second argument is now the `model` object.
  However, for non-standard models that
  [insight](https://easystats.github.io/insight/) cannot automatically
  parse, a modified `model_call_string` is still available to assure
  model-agnostic functionality. Although this change breaks former code
  that ran `model_bootstrap()`, we believe that the new function
  interface is much more user-friendly.

- A slight change that might break some existing code is that the
  `conf_regions` output associated with ALE statistics has been
  restructured. The new structure provides more useful information. See
  [`help(ale)`](https://tripartio.github.io/ale/reference/ale-package.md)
  for details.

### Other user-visible changes

- The package now uses a **`pkgdown` website located at
  <https://tripartio.github.io/ale/>**. This is where the most recent
  development features will be documented.
- **P-values are now provided for all ALE statistics.** However, their
  calculation is very slow, so they are disabled by default; they must
  be explicitly requested. When requested, they will be automatically
  calculated when possible (for standard R model types); if not, some
  additional steps must be taken for their calculation. See the new
  `create_p_funs()` function for details and an example.
- The **normalization formula for ALE statistics** was changed such that
  very minor differences from the median are normalized as zero. Before
  this adjustment, the former normalization formula could give some tiny
  differences apparently large normalized effects. See the updated
  documentation in `vignette('ale-statistics')` for details. The
  vignette has been expanded with more details on how to properly
  interpret normalized ALE statistics.
- **Normalized ALE range (NALER) is now expressed as percentile points
  relative to the median** (ranging from -50% to +50%) rather than its
  original formulation as absolute percentiles (ranging from 0 to 100%).
  See the updated documentation in `vignette('ale-statistics')` for
  details.
- Performance has been dramatically improved by the addition of
  **parallelization** by default. We use the
  [furrr](https://github.com/futureverse/furrr) library. In our tests,
  practically, we typically found speed-ups of `n – 2` where `n` is the
  number of physical cores (machine learning is generally unable to use
  logical cores). For example, a computer with 4 physical cores should
  see at least ×2 speed-up and a computer with 6 physical cores should
  see at least ×4 speed-up. However, parallelization is tricky with our
  model-agnostic design. When users work with models that follow
  standard R conventions, the `ale` package should be able to
  automatically configure the system for parallelization. But for some
  non-standard models users may have to explicitly list the model’s
  packages in the new `model_packages` argument so that each parallel
  thread can find all necessary functions. This is only a concern if you
  get weird errors. See
  [`help(ale)`](https://tripartio.github.io/ale/reference/ale-package.md)
  for details.
- Fully documented the output of the
  [`ale()`](https://tripartio.github.io/ale/reference/ale-package.md)
  function. See
  [`help(ale)`](https://tripartio.github.io/ale/reference/ale-package.md)
  for details.
- The `median_band_pct` argument to
  [`ale()`](https://tripartio.github.io/ale/reference/ale-package.md)
  now takes a vector of two numbers, one for the inner band and one for
  the outer.
- Switched recommendation of calculating ALE data on test data to
  instead calculate it on the full dataset with the final deployment
  model.
- Replaced `{gridExtra}` with
  [patchwork](https://patchwork.data-imaginist.com) for examples and
  vignettes for printing plots.
- Separated
  [`ale()`](https://tripartio.github.io/ale/reference/ale-package.md)
  function documentation from `ale-package` documentation.
- When p-values are provided, the ALE effects plot now shows the NALED
  band instead of the median band.
- `alt` tags to describe plots for accessibility.
- More accurate rug plots for ALE interaction plots.
- Various minor tweaks to plots.

### Under the hood

- Uses the [insight](https://easystats.github.io/insight/) package to
  automatically detect y_col and model call objects when possible; this
  increases the range of automatic model detection of the `ale` package
  in general.
- We have switched to using the
  [progressr](https://progressr.futureverse.org) package for progress
  bars. With the `cli` progression handler, this enables accurate
  estimated times of arrival (ETA) for long procedures, even with
  parallel computing. A message is displayed once per session informing
  users of how to customize their progress bars. For details, see
  [`help(ale)`](https://tripartio.github.io/ale/reference/ale-package.md),
  particularly the documentation on progress bars and the `silent`
  argument.
- Moved [ggplot2](https://ggplot2.tidyverse.org) from a dependency to an
  import. So, it is no longer automatically loaded with the package.
- More detailed information from internal `var_summary()` function. In
  particular, encodes whether the user is using p-values (ALER band) or
  not (median band).
- Separated validation functions that are reused across other functions
  to internal `validation.R` file.
- Added an argument `compact_plots` to plotting functions to strip plot
  environments to reduce the size of returned objects. See
  [`help(ale)`](https://tripartio.github.io/ale/reference/ale-package.md)
  for details.
- Created `package_scope` environment.
- Many minor bug fixes and improvements. Improved validation of
  problematic inputs and more informative error messages.
- Various minor performance boosts after profiling and refactoring code.

### Known issues to be addressed in a future version

- Bootstrapping is not yet supported for ALE interactions (`ale_ixn()`).
- ALE statistics are not yet supported for ALE interactions
  (`ale_ixn()`).
- [`ale()`](https://tripartio.github.io/ale/reference/ale-package.md)
  does not yet support multi-output model prediction types (e.g.,
  multi-class classification and multi-time survival probabilities).

## ale 0.2.0

CRAN release: 2023-10-19

This version introduces various ALE-based statistics that let ALE be
used for statistical inference, not just interpretable machine learning.
A dedicated vignette introduces this functionality (see “ALE-based
statistics for statistical inference and effect sizes” from the
vignettes link on the main CRAN page at
<https://CRAN.R-project.org/package=ale>). We introduce these statistics
in detail in a working paper: Okoli, Chitu. 2023. “Statistical Inference
Using Machine Learning and Classical Techniques Based on Accumulated
Local Effects (ALE).” arXiv.
<https://doi.org/10.48550/arXiv.2310.09877>. Please note that they might
be further refined after peer review.

### Breaking changes

- We changed the output data structure of the ALE data and plots. This
  was necessary to add ALE statistics. Unfortunately, this change breaks
  any code that refers to objects created by the initial 0.1.0 version,
  especially code for printing plots. However, we felt it was necessary
  because the new structure makes coding in workflows much easier. See
  the vignettes and examples for code examples for how to print plots
  using the new structure.

### Other user-visible changes

- We added new **ALE-based statistics: ALED and ALER** with their
  normalized versions **NALED and NALER**.
  [`ale()`](https://tripartio.github.io/ale/reference/ale-package.md)
  and `model_bootstrap()` now output these statistics. (`ale_ixn()` will
  come later.)
- We added **rug plots** to numeric values and **percentage
  frequencies** to the plots of categories. These indicators give a
  quick visual indication of the distribution of plotted data.
- We added a vignette that introduces **ALE-based statistics**,
  especially effect size measures, and demonstrates how to use them for
  statistical inference: “ALE-based statistics for statistical inference
  and effect sizes” (available from the vignettes link on the main CRAN
  page at <https://CRAN.R-project.org/package=ale>).
- We added a vignette that compares the `ale` package with the reference
  **`{ALEPlot}` package**: “Comparison between `{ALEPlot}` and `ale`
  packages” (available from the vignettes link on the main CRAN page at
  <https://CRAN.R-project.org/package=ale>).
- We added two **datasets**:
  - `var_cars` is a modified version of mtcars that features many
    different types of variables.
  - `census` is a polished version of the adult income dataset used for
    a vignette in the `{ALEPlot}` package.
- **Progress bars** show the progression of the analysis. They can be
  disabled by passing `silent = TRUE` to
  [`ale()`](https://tripartio.github.io/ale/reference/ale-package.md),
  `ale_ixn()`, or `model_bootstrap()`.
- The user can specify a **random seed** by passing the `seed` argument
  to
  [`ale()`](https://tripartio.github.io/ale/reference/ale-package.md),
  `ale_ixn()`, or `model_bootstrap()`.

### Under the hood

By far the most extensive changes have been to assure the accuracy and
stability of the package from a software engineering perspective. Even
though these are not visible to users, they make the package more robust
with hopefully fewer bugs. Indeed, the extensive data validation may
help users debug their own errors.

- Added **data validation** to exported functions. Under the hood, each
  user-facing function carefully validates that the user has entered
  valid data using the `{assertthat}` package; if not, the function
  fails quickly with an appropriate error message.
- Created **unit tests** for exported functions. Under the hood, the
  [testthat](https://testthat.r-lib.org) package is now used for testing
  the outputs of each user-facing function. This should help the code
  base to be more robust going forward with future developments.
- Most importantly, we created **tests that compare results with the
  original reference `{ALEPlot}` package**. These tests should ensure
  that any future code that breaks the accuracy of ALE calculations will
  be caught quickly.
- **Bootstrapped ALE values are now centred on the mean** by default,
  instead of on the median. Mean averaging is generally more stable,
  especially for smaller datasets.
- The code base has been extensively reorganized for more efficient
  development moving forward.
- Numerous bugs have been fixed following internal usage and testing.

### Known issues to be addressed in a future version

- Bootstrapping is not yet supported for ALE interactions (`ale_ixn()`).
- ALE statistics are not yet supported for ALE interactions
  (`ale_ixn()`).

## ale 0.1.0

CRAN release: 2023-08-29

This is the first CRAN release of the `ale` package. Here is its
official description with the initial release:

Accumulated Local Effects (ALE) were initially developed as a
model-agnostic approach for global explanations of the results of
black-box machine learning algorithms. (Apley, Daniel W., and Jingyu
Zhu. “Visualizing the effects of predictor variables in black box
supervised learning models.” Journal of the Royal Statistical Society
Series B: Statistical Methodology 82.4 (2020): 1059-1086
<doi:10.1111/rssb.12377>.) ALE has two primary advantages over other
approaches like partial dependency plots (PDP) and SHapley Additive
exPlanations (SHAP): its values are not affected by the presence of
interactions among variables in a model and its computation is
relatively rapid. This package rewrites the original code from the
‘ALEPlot’ package for calculating ALE data and it completely
reimplements the plotting of ALE values.

(This package uses the same GPL-2 license as the `{ALEPlot}` package.)

This initial release replicates the full functionality of the
`{ALEPlot}` package and a lot more. It currently presents three
functions:

- [`ale()`](https://tripartio.github.io/ale/reference/ale-package.md):
  create data for and plot one-way ALE (single variables). ALE values
  may be bootstrapped.
- `ale_ixn()`: create data for and plot two-way ALE interactions.
  Bootstrapping of the interaction ALE values has not yet been
  implemented.
- `model_bootstrap()`: bootstrap an entire model, not just the ALE
  values. This function returns the bootstrapped model statistics and
  coefficients as well as the bootstrapped ALE values. This is the
  appropriate approach for small samples.

This release provides more details in the following vignettes (they are
all available from the vignettes link on the main CRAN page at
<https://CRAN.R-project.org/package=ale>):

- Introduction to the `ale` package
- Analyzing small datasets (fewer than 2000 rows) with ALE
- [`ale()`](https://tripartio.github.io/ale/reference/ale-package.md)
  function handling of various datatypes for x

### Versioning system

The version numbering system for the {ale} package is an adaptation of
the standard three-number system. So, in a version number of M.m.b
(e.g., 0.5.3), the numbers mean:

- **M** in M.m.b: the major package version (e.g., major version is 0
  for 0.5.3). Changes in major version indicate major changes that are
  fundamentally incompatible with the previous major version.
- **m** in M.m.b: the minor package version (e.g., minor version is 0.5
  for 0.5.3). Minor versions add functionality without breaking
  backwards compatibility with previous releases of the same major
  version.
- **b** in M.m.b: a bug-fix version (e.g., bug-fix version is 3 for
  0.5.3). Bug-fix versions fix bugs in the minor version without adding
  new functionality.

#### Major version 0: beta or experimental status

That said, major version 0 has special meaning: it indicates that the
package is in beta, that is, still in experimental status, meaning that
a stable interface has not yet been settled. New features might be
written that break the functionality of previous 0.x versions. That
said, every minor version is tested with {revdepcheck}. A notification
or pull request will be sent to the maintainers of any packages whose
functionality might be broken due to a change in {ale} functionality.

Normally, if new functionality is added along with bug fixes, then the
bug fixes will be released with the next minor version. However, with
the major version 0, small changes in functionality will sometimes be
released in a bug-fix version.

#### Development version numbering

The numbering system described above is used for packages released to
CRAN. For development versions in between CRAN releases, the {ale}
package adds a fourth component D, that is, an M.m.b.D format. The D is
in YYYYMMDD date format, indicating the release date of the latest
development version after the latest CRAN release. So, version
0.5.3.20260217 is a development version released on February 17, 2026,
after the 0.5.3 CRAN version. However, as the specific date keeps on
changing, the latest development version is simply indicated in the
change log below as “ale (development version)”.
