# The nge/catchment/fwa/v1/segment_traits dataset wet publishes (crate#85).
#
# The registry-integrity guards already walk every schema; this file covers what
# is specific to it: the types a part is written with, a segment with no traits
# kept as NA, area_source beside log_area and optional (crate#98), and that the Hive
# keys in the path are not declared as columns.

test_that("a segment_traits part conforms, with a segment that has no polygon kept as NA", {
  x <- data.frame(
    linear_feature_id = c(701234.0, 701235.0), watershed_group_code = "BULK",
    watershed_feature_id = c(9123456, NA), trait_status = c("own", "no_watershed"),
    point_x = c(-126.61, -126.62), point_y = c(54.43, 54.44),
    elev = c(1012.5, NA), e_km = c(1003.2, NA), n_km = c(1101.7, NA), snowmelt_doy_50 = c(131.4, NA),
    swe_max = c(212.9, NA), log_area = c(2.31, NA), area_source = c("polygon", NA), glacier = c(0, NA), lake_cover = c(0.012, NA),
    bc_fraction = c(1, NA), coverage = c(1, NA), stringsAsFactors = FALSE
  )
  out <- crt_schema_conform(x, "nge", "catchment/fwa/v1/segment_traits")
  expect_type(out$linear_feature_id, "integer")
  expect_type(out$watershed_feature_id, "integer")
  expect_identical(out$watershed_feature_id, c(9123456L, NA))
  expect_type(out$trait_status, "character")
  for (k in c("elev", "log_area", "glacier", "lake_cover", "coverage")) expect_type(out[[k]], "double")
  expect_identical(out$area_source, c("polygon", NA))
  expect_identical(match("area_source", names(out)), match("log_area", names(out)) + 1L)
  # a part written before the column still conforms
  before <- x[setdiff(names(x), "area_source")]
  old <- crt_schema_conform(before, "nge", "catchment/fwa/v1/segment_traits")
  expect_identical(old[names(before)], out[names(before)])
  x$trait_status <- NULL
  expect_error(crt_schema_conform(x, "nge", "catchment/fwa/v1/segment_traits"), "trait_status")
})

test_that("the Hive keys are not declared as columns", {
  entry <- crate:::crt_registry_entry("nge", "catchment/fwa/v1/segment_traits")
  cols <- vapply(crt_schema_read(entry$schema_yaml)$canonical$cols, `[[`, character(1), "name")
  expect_length(intersect(cols, c("scenario", "forcing", "source")), 0L)
  # the registry row names every column, in the schema's order
  expect_identical(strsplit(entry$canonical_cols, ",")[[1]], cols)
})
