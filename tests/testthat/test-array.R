# Check directional intrapolation, rotation, and neighbour replacement on ALE grids.

test_that('2D intrapolation returns directional estimates (#noissue)', {
  x <- rbind(
    c(NA, 4, 2, 14),
    c(4, NA, NA, 16),
    c(10, 6, 20, 22)
  )

  # Only interpolated cells appear in each directional matrix. The missing
  # corner has no bounds and remains missing in all four directions.
  empty <- matrix(NA_real_, nrow(x), ncol(x))
  expected <- list(row = empty, col = empty, nwse = empty, swne = empty)

  # Divide the row interval from 4 to 16 into thirds. The other estimates
  # are midpoints. The missing corner leaves one NWSE diagonal unbounded.
  expected$row[2L, 2:3] <- c(8, 12)
  expected$col[2L, 2:3] <- c(5, 11)
  expected$nwse[2L, 3L] <- 13
  expected$swne[2L, 2:3] <- c(6, 10)

  expect_identical(intrapolate_2D(x, consolidate = FALSE), expected)
})

test_that('intrapolation keeps singleton axes in two and three dimensions (#60)', {
  input <- c(1, NA_real_, 3)
  expected <- c(NA_real_, 2, NA_real_)

  for (it.dim in list(c(3L, 1L), c(1L, 3L))) {
    expect_identical(intrapolate_2D(array(input, it.dim)), array(expected, it.dim))
  }
  for (it.dim in list(c(3L, 1L, 1L), c(1L, 3L, 1L), c(1L, 1L, 3L))) {
    expect_identical(intrapolate_3D(array(input, it.dim)), array(expected, it.dim))
  }
})

test_that('3D rotations move values around singleton axes (#60)', {
  x <- array(as.numeric(1:6), c(1L, 3L, 2L))
  expected <- list(
    row = array(c(4, 1, 5, 2, 6, 3), c(1L, 2L, 3L)),
    column = array(c(4, 1, 5, 2, 6, 3), c(2L, 3L, 1L)),
    depth = array(c(3, 2, 1, 6, 5, 4), c(3L, 1L, 2L))
  )
  cartesian_axes <- c(row = 'x', column = 'y', depth = 'z')
  for (nm.axis in names(cartesian_axes)) {
    rotated <- rotate_3d(x, nm.axis)
    restored <- x_rotate_3d(rotated, cartesian_axes[[nm.axis]], clockwise = TRUE)
    expect_identical(
      list(rotated = rotated, restored = restored),
      list(rotated = expected[[nm.axis]], restored = x)
    )
  }
})

test_that('nearest-neighbour imputation replaces a single missing cell (#60)', {
  skip_if_not_installed('yaImpute')
  effects <- matrix(c(NA_real_, 30, 7, 40, 50, 60), nrow = 2L)
  bins <- list(
    list(ceilings = 0:2, x_type = 'numeric'),
    list(ceilings = 0:3, x_type = 'numeric')
  )

  # Moving one column is closer on the normalized grid than moving one row.
  expected <- effects
  expected[1, 1] <- 7
  expect_identical(nn_na_delta_pred(effects, bins), expected)
})
