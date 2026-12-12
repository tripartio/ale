# utils.R miscellaneous internal utility functions

# Classify terminal objects before inspecting their list-like contents.
# A data frame with rows is meaningful even if it has no columns.
obj_node_kind <- function(x) {
  if (inherits(x, 'ggplot')) return('leaf')
  if (is.data.frame(x)) return(if (nrow(x) == 0) 'empty' else 'leaf')
  if (length(x) == 0) return('empty')
  if (rlang::is_bare_list(x)) return('list')
  'leaf'
}


# Count nonempty objects, descending only into simple lists. At depth zero,
# a nonempty list counts as one object; Inf visits every list level.
count_objs <- function(list, iteration_depth = Inf) {
  validate(
    isTRUE(is_scalar_whole(iteration_depth)) || identical(iteration_depth, Inf),
    msg = '{.arg iteration_depth} must be a nonnegative whole number or {.val Inf}.'
  )

  count <- function(x, depth) {
    kind <- obj_node_kind(x)
    if (kind == 'empty') return(0L)
    if (kind == 'leaf' || depth == 0) return(1L)
    sum(vapply(x, \(child) count(child, depth - 1), numeric(1)))
  }

  count(list, iteration_depth)
}


# Prune empty nodes from the bottom up, then promote each sole surviving child.
# Terminal objects (including ggplots and data frames) retain their attributes.
simplify_objs <- function(x) {
  kind <- obj_node_kind(x)
  if (kind == 'empty') return(NULL)
  if (kind == 'leaf') return(x)

  children <- lapply(x, simplify_objs)
  children <- children[!vapply(children, is.null, logical(1))]
  if (length(children) == 0) return(NULL)
  if (length(children) == 1) return(children[[1]])
  children
}



# Select a future strategy that can load a pkgload development package.
#
# future normally records functions from a package namespace as package
# dependencies rather than serializing them. A package loaded from its source
# tree by pkgload is not available to a clean multisession worker through
# library(), so ask each worker to load that same source tree at startup.
# Installed packages retain future's standard multisession behaviour.
#
# @param pkg Name of the package whose development source should be loaded.
# @param session_fn The future strategy to use.
# @return A future strategy function.
# @noRd
future_session <- function(
    pkg = 'ale',
    session_fn = future::multisession
) {
  if (
    "pkgload" %in% loadedNamespaces() &&
      pkgload::is_dev_package(pkg)
  ) {
    package_path <- find.package(pkg)
    worker_startup <- bquote(
      quote(
        pkgload::load_all(
          .(package_path),
          helpers = FALSE,
          quiet = TRUE
        )
      )
    )

    return(future::tweak(
      session_fn,
      rscript_startup = worker_startup
    ))
  }

  session_fn
}



#' Capture and restore the caller's random-number generator
#'
#' Preserve the complete seed vector, its absence, and all RNG kinds. Passing a
#' saved seed vector to set.seed() would instead start a different sequence.
#'
#' @returns A list with RNG kinds and a seed field that is NULL when absent.
#' @noRd
.rng_state <- function() {
  seed <- if (exists('.Random.seed', envir = .GlobalEnv, inherits = FALSE)) {
    base::get('.Random.seed', envir = .GlobalEnv, inherits = FALSE)
  } else {
    NULL
  }
  list(kind = RNGkind(), seed = seed)
}

#' @param state list. State returned by .rng_state().
#' @returns NULL, invisibly.
#' @noRd
.restore_rng <- function(state) {
  if (!identical(RNGkind(), state$kind)) {
    do.call(RNGkind, as.list(state$kind))
  }
  if (is.null(state$seed)) {
    if (exists('.Random.seed', envir = .GlobalEnv, inherits = FALSE)) {
      rm('.Random.seed', envir = .GlobalEnv)
    }
  } else {
    assign('.Random.seed', state$seed, envir = .GlobalEnv)
  }
  invisible(NULL)
}

#' Start a reproducible simulation independently of the caller's RNG kinds
#'
#' @param seed numeric(1). Seed for the simulation.
#' @returns NULL, invisibly.
#' @noRd
.set_seed <- function(seed) {
  RNGkind("L'Ecuyer-CMRG", 'Inversion', 'Rejection')
  set.seed(seed)
  invisible(NULL)
}

#' Prepare a stable random-number stream for each iteration
#'
#' Streams depend on the supplied seed and iteration order, not worker count or
#' chunking. Their generation leaves the caller's RNG state unchanged.
#'
#' @param seed numeric(1). Seed for the batch.
#' @param n_jobs non-negative integer(1). Number of streams to prepare.
#' @returns A list of complete RNG seed vectors, in iteration order.
#' @noRd
.rng_streams <- function(seed, n_jobs) {
  rng_state <- .rng_state()
  on.exit(.restore_rng(rng_state), add = TRUE)
  .set_seed(seed)
  streams <- vector('list', n_jobs)
  if (n_jobs > 0L) {
    # Reserve the initial stream for constructor setup, such as drawing
    # bootstrap rows, and give the jobs subsequent, disjoint streams.
    stream <- parallel::nextRNGStream(
      base::get('.Random.seed', envir = .GlobalEnv)
    )
    for (i.job in 1:n_jobs) {
      streams[[i.job]] <- stream
      stream <- parallel::nextRNGStream(stream)
    }
  }
  streams
}

#' Evaluate a local calculation in its assigned stream
#'
#' @param stream integer. Complete RNG seed vector for this calculation.
#' @param code expression. Calculation to evaluate.
#' @returns The value of code.
#' @noRd
.with_rng_stream <- function(stream, code) {
  rng_state <- .rng_state()
  on.exit(.restore_rng(rng_state), add = TRUE)
  assign('.Random.seed', stream, envir = .GlobalEnv)
  force(code)
}

#' Resolve explicit model-call globals in the original caller
#'
#' @param globals character. Names referenced by a model-call string.
#' @param envir environment. Original caller environment.
#' @returns A named list of the existing bindings, including NULL values.
#' @noRd
.call_globals <- function(globals, envir) {
  found <- vapply(globals, exists, logical(1), envir = envir, inherits = TRUE)
  mget(globals[found], envir = envir, inherits = TRUE)
}

#' Map jobs locally or prepare one future batch
#'
#' Local execution never prepares futures or changes the caller's future plan.
#' Both paths use the same per-job streams. Explicit globals cover dependencies
#' used inside model-call strings, which static function discovery cannot see.
#'
#' @param .x vector or list. Jobs to execute.
#' @param .f function. Calculation for one job.
#' @param parallel non-negative integer(1). Resolved worker setting.
#' @param seed numeric(1) or list. Batch seed or already prepared RNG streams.
#' @param packages character or NULL. Required worker packages.
#' @param globals character. Additional global names used in model-call strings.
#' @param env_globals environment. Environment containing explicit globals.
#' @returns A list of job results in input order, retaining input names.
#' @noRd
.map_jobs <- function(
  .x, .f, parallel, seed, packages = NULL, globals = character(),
  env_globals = parent.frame()
) {
  rng_state <- .rng_state()
  on.exit(.restore_rng(rng_state), add = TRUE)
  n_jobs <- length(.x)
  streams <- if (is.list(seed)) seed else .rng_streams(seed, n_jobs)
  if (parallel == 0L || n_jobs <= 1L) {
    return(purrr::map2(.x, streams, function(it.job, it.stream) {
      .with_rng_stream(it.stream, .f(it.job))
    }))
  }

  # Gather dependencies once for this batch, including custom predictor
  # closures. Supplying the resulting list avoids another recursive scan in
  # furrr, including its per-chunk scan of arguments that are already data.
  dependencies <- future::getGlobalsAndPackages(.f, envir = environment(.f))
  worker_globals <- as.list(dependencies$globals)
  if (length(globals) > 0L) {
    explicit_globals <- .call_globals(globals, env_globals)
    worker_globals[names(explicit_globals)] <- explicit_globals
  }

  future::plan(future_session(), workers = parallel) |>
    with(local = TRUE)
  furrr::future_map(
    .x, .f,
    .options = furrr::furrr_options(
      seed = streams,
      globals = worker_globals,
      packages = unique(c(packages, dependencies$packages))
    ),
    .env_globals = env_globals
  )
}

#' Map paired iteration inputs with the shared execution policy
#'
#' @param .x,.y vector or list. Paired inputs of the same length.
#' @inheritParams .map_jobs
#' @returns A list of job results in input order, retaining names from .x.
#' @noRd
.map2_jobs <- function(
  .x, .y, .f, parallel, seed, packages = NULL, globals = character(),
  env_globals = parent.frame()
) {
  indices <- if (length(.x) > 0L) 1:length(.x) else integer()
  names(indices) <- names(.x)
  calculate_pair <- function(i.job) .f(.x[[i.job]], .y[[i.job]])
  .map_jobs(
    indices, calculate_pair, parallel, seed, packages, globals, env_globals
  )
}

# Mathematical operations ------------

#' Calculate the mode(s) of an atomic object
#'
#' This function calculates the mode(s) of an atomic vector, including numeric, logical, and factor types. If there is more than one mode, all modes are returned sorted.
#'
#' The function is named "modes" (plural) instead of "mode" to alert the user that it might return more than one mode.
#'
#' @noRd
#'
#' @param x An atomic vector (numeric, logical, or factor).
#'
#' @return A vector containing the mode(s) of `x`. The returned vector has the same datatype as the input `x`. If multiple modes exist, they are returned in sorted order.
#'
#' @examples
#' modes(c(1, 2, 3, 3, 4, 4, 5))
#' modes(c(TRUE, TRUE, FALSE, TRUE, FALSE, FALSE))
#' modes(factor(c("apple", "banana", "apple", "cherry", "cherry", "banana", "banana")))
#'
modes <- function(x) {
  if (!is.atomic(x)) {
    cli_abort(c(
      'x' = '{.arg x} must be an atomic datatype.',
      'i' = '{.arg x} is of class {.cls class(x)}.'
    ))
  }

  class_x <- class(x)[1]

  freq_table <- table(x)
  max_freq <- max(freq_table)

  # Extract the mode(s)
  m <- names(freq_table[freq_table == max_freq])

  # Assign class of the mode(s) to class of x
  if (class_x %in% c('factor', 'ordered')) {
    m <- factor(
      m,
      levels = levels(x),
      ordered = is.ordered(x)
    )
  } else {
    m <- m |> methods::as(class_x)
  }

  m <- if (length(m) > 1) {
    sort(m)
  } else {
    m
  }

  # Returning the mode(s)
  return(m)
}



# Extract key details or parameters from objects --------------

#' Reduce a dataframe to a sample (retains the structure of its columns)
#'
#' @noRd
#'
#' @param data input dataframe
#' @param y_vals y values, y predictions, or a sample thereof
#' @param sample_size size of data to sample
#' @param seed random seed
#'
#' @return a list
params_data <- function(
    data,
    y_vals,
    sample_size = 500,
    seed = 0
) {
  n_rows = nrow(data)

  # If data is large, reduce it to a sample of sample_size; else return the full dataset
  if (n_rows > sample_size) {
    rng_state <- .rng_state()
    on.exit(.restore_rng(rng_state), add = TRUE)
    .set_seed(seed)
    sample_rows <- sample(1:n_rows, sample_size)

    data <- data[sample_rows, , drop = FALSE]
    y_vals <- y_vals[sample_rows, , drop = FALSE]
  }

  list(
    data_sample = data,
    y_vals_sample = y_vals,
    nrow = n_rows
  )
}


# Round all decimal (non-integer) columns in a dataframe df by dp number of decimal places
decimal_df <- function(df, dp = 3) {
  # Get numeric columns that are not integers
  decimal_columns <-
    df |>
    select(where(\(.col) is.numeric(.col) & !rlang::is_integerish(.col))) |>
    names()

  df |>
    # Format decimal columns with dp decimal places
    mutate(across(all_of(decimal_columns), \(.col) round(.col, dp)))
}


# Calculate an MD5 hash from a raw vector across supported R versions
md5sum_raw <- function(raw, md5sum = tools::md5sum) {
  # R versions before 4.5.1 don't support the tools::md5sum(bytes) argument,
  # so create a temporary-file fallback for older versions.
  hash <- if ("bytes" %in% names(formals(md5sum))) {
    md5sum(bytes = raw)
  } else {
    tf <- tempfile(fileext = ".bin")
    on.exit(unlink(tf), add = TRUE)
    writeBin(raw, tf)
    md5sum(tf)
  }

  # md5sum() names file-based results with the input path. Do not let that
  # transient path become part of package objects or their snapshots.
  unname(hash)
}


# Reduce a model to text descriptions of its key elements
params_model <- function(model) {
  hash <- model |>
    serialize(NULL) |>
    md5sum_raw()

  list(
    class = class(model),
    hash  = hash
  )
}



# Miscellaneous ------------


#' Find Non-Character Elements in a Nested List
#'
#' Recursively traverses a nested list structure and returns all non-character elements found within a specified maximum recursion depth. The top-level of the list is considered depth 1. Any elements nested deeper than the specified `max_depth` are ignored.
#'
#' @noRd
#'
#' @param x A list (possibly nested) or an atomic element. If `x` is a list, the function will recursively search its elements.
#' @param max_depth An integer specifying the maximum depth to inspect. Elements at a depth greater than `max_depth` will be ignored. The default value is 2.
#' @param current_depth Internal parameter to track the current recursion depth. This parameter is managed by the function and should not be supplied by the user.
#'
#' @returns A list of non-character elements found within the list at depths less than or equal to `max_depth`. If no such elements are found, the function returns `NULL`.
#'
#' @details The function uses recursion to traverse the list. It starts with a default `current_depth` of 0, meaning that the top-level elements are at depth 1. When `max_depth` is set to 2, only elements in the top-level list and one level deep are inspected.
#'
#' @examples
#' lst1 <- list("a", "b", list("c", "d"))            # All character – should return NULL
#' lst2 <- list("a", 1, list("c", "d"))                # Contains a numeric – should return list(1)
#' lst3 <- list("a", "b", list("c", 2))                # Numeric in nested list – should return list(2)
#' lst4 <- list("a", 1, list("c", 2, list(3)))         # Numeric 3 is at depth 3 and should be ignored
#' lst5 <- list(NULL, 1, list("c", "d"))                # Contains a numeric – should return list(1)
#'
#' extract_non_characters(lst1, max_depth = 2)
#' extract_non_characters(lst2, max_depth = 2)
#' extract_non_characters(lst3, max_depth = 2)
#' extract_non_characters(lst4, max_depth = 2)
#' extract_non_characters(lst5, max_depth = 2)
#'
extract_non_characters <- function(x, max_depth = 2, current_depth = 0) {
  # validate(is.list(x))

  # If x is atomic (not a list), then its "depth" is current_depth.
  if (!is.list(x)) {
    # If we are within the allowed depth and x is not a character, return it.
    if (current_depth <= max_depth && !is.character(x)) {
      return(list(x))
    } else {
      return(list())  # nocov
    }
  }

  # x is a list. If we are already at the max depth, then do not descend any further.
  if (current_depth == max_depth) {
    return(list())
  }

  # Otherwise, we are allowed to look inside this list.
  # Increase the depth by 1 for its elements.
  result <- x |>
    map(\(it.el) extract_non_characters(it.el, max_depth, current_depth + 1)) |>
    purrr::list_flatten()

  # At the very top (current_depth == 0), if nothing was found, return NULL.
  if (current_depth == 0 && length(result) == 0) {
    return(NULL)
  }

  result
}
