# Tests for array.R
#
# Most array.R functionality is tested in other code. This test file only covers options that are skipped in other tests to assure complete coverage.

test_that('2D intrapolation preserves directional and singleton shapes (#62)', {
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

  # The second column has a missing midpoint between 4 and 6.
  column <- x[, 2L, drop = FALSE]
  expected_column <- matrix(c(NA_real_, 5, NA_real_), ncol = 1L)
  expect_identical(intrapolate_2D(column), expected_column)
  expect_identical(intrapolate_2D(t(column)), t(expected_column))
})

test_that('3D rotations preserve array shape and orientation (#62)', {
  x <- array(1:6, c(1L, 3L, 2L))
  expected <- array(c(3, 2, 1, 6, 5, 4), c(3L, 1L, 2L))
  expect_identical(rotate_3d(x, axis = 'depth'), expected)
  expect_identical(x_rotate_3d(x, axis = 'z'), expected)
  expect_equal(rotate_3d(expected, axis = 'depth', clockwise = TRUE), x)

  # Move the fixed depth axis to the row or column position, keeping each
  # 1-by-3 slice in the same orientation.
  row_first <- c(3L, 1L, 2L)
  col_second <- c(1L, 3L, 2L)
  expect_identical(
    rotate_3d(aperm(x, row_first), axis = 'row'),
    aperm(expected, row_first)
  )
  expect_identical(
    rotate_3d(aperm(x, col_second), axis = 'column'),
    aperm(expected, col_second)
  )

  # On a regular array, each 3-by-2 slice starts with its second column.
  regular <- array(1:12, c(3L, 2L, 2L))
  expected_regular <- array(
    c(4, 1, 5, 2, 6, 3, 10, 7, 11, 8, 12, 9), c(2L, 3L, 2L)
  )
  expect_identical(rotate_3d(regular, axis = 'depth'), expected_regular)
})

test_that('3D intrapolation keeps the two singleton dimensions (#62)', {
  line <- array(c(1, NA_real_, 3), c(3L, 1L, 1L))
  expected <- array(c(NA_real_, 2, NA_real_), dim(line))
  expect_identical(intrapolate_3D(line), expected)

  # Reorient the same line so its only non-singleton axis is depth.
  depth_last <- c(2L, 3L, 1L)
  expect_identical(
    intrapolate_3D(aperm(line, depth_last)),
    aperm(expected, depth_last)
  )
})

test_that('3D diagonal origins stay in bounds on singleton axes (#62)', {
  slab <- array(1:4, c(2L, 2L, 1L))
  expect_equal(
    do.call(rbind, map(extract_3D_diags(slab), 'origin')),
    rbind(c(1, 1, 1), c(2, 1, 1), c(1, 2, 1), c(2, 2, 1))
  )

  # At depth 2 the column-singleton slab has origins only in column 1.
  column_slab <- aperm(slab, c(1L, 3L, 2L))
  expect_equal(
    do.call(rbind, map(extract_3D_diags(column_slab), 'origin')),
    rbind(c(1, 1, 1), c(2, 1, 1), c(1, 1, 2), c(2, 1, 2))
  )
})
