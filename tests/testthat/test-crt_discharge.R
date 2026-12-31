# The nge/discharge/fwa/v1/* datasets wet publishes (crate#31), and
# nge/discharge_scenario/fwa/v1/segment_monthly (crate#104).
#
# The registry-integrity guards already walk every schema; this file covers what
# is specific to these: the types a published part is written with, area_source
# beside coverage, optional in the discharge/fwa/v1 segment tables (crate#100) and
# required in the scenario one, and that the
# Hive keys in the path are not declared as columns.

segment <- function() {
  data.frame(
    linear_feature_id = c(701234.0, 701234.0),
    watershed_group_code = c("BULK", "BULK"),
    month = c(0, 1),
    runoff_mm = c(512.3, NA),
    q_m3s = c(3.1, 0.8),
    coverage = c(NA, NA),
    period = c("1981-2010", "1981-2010"),
    pick = c(TRUE, TRUE),
    stringsAsFactors = FALSE
  )
}

test_that("a segment part conforms to its declared types", {
  out <- crt_schema_conform(segment(), "nge", "discharge/fwa/v1/segment_monthly")
  expect_type(out$linear_feature_id, "integer")
  expect_type(out$month, "integer")
  expect_type(out$runoff_mm, "double")
  expect_type(out$coverage, "double")
  expect_type(out$period, "character")
  expect_type(out$pick, "logical")
})

test_that("a segment part missing pick is refused", {
  x <- segment()
  x$pick <- NULL
  expect_error(
    crt_schema_conform(x, "nge", "discharge/fwa/v1/segment_monthly"),
    "pick"
  )
})

test_that("a watershed part conforms", {
  x <- data.frame(
    watershed_feature_id = 1234.0, watershed_group_code = "SALR", month = 0,
    runoff_mm = 400, q_m3s = 2, coverage = 1, bc_fraction = 1, period = "1981-2010"
  )
  out <- crt_schema_conform(x, "nge", "discharge/fwa/v1/watershed_monthly")
  expect_type(out$watershed_feature_id, "integer")
  expect_type(out$period, "character")
})

test_that("a daily segment part conforms, keyed by doy", {
  x <- data.frame(
    linear_feature_id = c(701234.0, 701234.0), watershed_group_code = "BULK", doy = c(1, 365),
    runoff_mm = c(1.2, NA), q_m3s = c(0.8, 0.7), coverage = c(1, 1), period = "1981-2010", pick = TRUE
  )
  out <- crt_schema_conform(x, "nge", "discharge/fwa/v1/segment_daily")
  expect_type(out$linear_feature_id, "integer")
  expect_type(out$doy, "integer")
  expect_type(out$runoff_mm, "double")
  expect_type(out$pick, "logical")
  x$doy <- NULL
  expect_error(crt_schema_conform(x, "nge", "discharge/fwa/v1/segment_daily"), "doy")
})

test_that("a segment part says which area a row stands on, and one without the column conforms", {
  for (f in c("segment_monthly", "segment_daily")) {
    dataset <- paste0("discharge/fwa/v1/", f)
    before <- segment()
    if (f == "segment_daily") names(before)[names(before) == "month"] <- "doy"
    x <- cbind(before, area_source = c("polygon", "mainflow_tree"))
    out <- crt_schema_conform(x, "nge", dataset)
    expect_identical(out$area_source, c("polygon", "mainflow_tree"))
    entry <- crate:::crt_registry_entry("nge", dataset)
    cols <- vapply(crt_schema_read(entry$schema_yaml)$canonical$cols, `[[`, character(1), "name")
    expect_identical(match("area_source", cols), match("coverage", cols) + 1L)
    old <- crt_schema_conform(before, "nge", dataset)
    expect_identical(old[names(before)], out[names(before)])
  }
})

test_that("a scenario part conforms, with several periods and the area it stands on", {
  dataset <- "discharge_scenario/fwa/v1/segment_monthly"
  x <- cbind(segment(), area_source = c("polygon", "mainflow_tree"))
  x$coverage <- c(1, 0.98)
  x <- rbind(x, transform(x, period = "2070-2099"))
  out <- crt_schema_conform(x, "nge", dataset)
  expect_type(out$linear_feature_id, "integer")
  expect_type(out$month, "integer")
  expect_type(out$pick, "logical")
  expect_identical(unique(out$period), c("1981-2010", "2070-2099"))
  # area_source is on every row from the first part, so it is required here
  expect_error(crt_schema_conform(x[setdiff(names(x), "area_source")], "nge", dataset), "area_source")
  # the historical dataset's columns, in its order
  cols <- function(f) {
    entry <- crate:::crt_registry_entry("nge", f)
    vapply(crt_schema_read(entry$schema_yaml)$canonical$cols, `[[`, character(1), "name")
  }
  expect_identical(cols(dataset), cols("discharge/fwa/v1/segment_monthly"))
  expect_identical(strsplit(crate:::crt_registry_entry("nge", dataset)$canonical_cols, ",")[[1]], cols(dataset))
})

test_that("the Hive keys are not declared as columns", {
  # They live in the path; declaring them would make every written part carry a
  # second copy that can disagree with the directory it sits in.
  for (f in c("discharge/fwa/v1/segment_monthly", "discharge/fwa/v1/watershed_monthly",
              "discharge/fwa/v1/segment_daily", "discharge_scenario/fwa/v1/segment_monthly")) {
    entry <- crate:::crt_registry_entry("nge", f)
    cols <- vapply(crt_schema_read(entry$schema_yaml)$canonical$cols, `[[`, character(1), "name")
    expect_length(intersect(cols, c("scenario", "forcing", "source")), 0L)
  }
})
