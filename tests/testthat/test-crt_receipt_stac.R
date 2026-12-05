# The receipt's fields as a STAC item mirrors them (#59), and the receipt asset (#60).

wc <- function(build = "build_1") {
  system.file("extdata", "receipt", "examples", "worked_case", build, package = "crate",
              mustWork = TRUE)
}

url_file <- "https://stac-extensions.github.io/file/v2.1.0/schema.json"
url_processing <- "https://stac-extensions.github.io/processing/v1.2.0/schema.json"
url_receipt <- "https://newgraphenvironment.github.io/crate/stac/receipt/v1.0.0/schema.json"

test_that("a receipt's identity fields reach the item, each part under its asset", {
  r <- crt_receipt_read(wc())
  s <- crt_receipt_stac(wc(), assets = c(access = "access_check.csv", walks = "walks.csv"))
  expect_identical(names(s), c("stac_extensions", "properties", "assets", "links"))
  expect_identical(unclass(s$stac_extensions), c(url_file, url_processing, url_receipt))
  expect_identical(s$properties$`receipt:recipe_id`, r$recipe$recipe_id)
  expect_identical(s$properties$`processing:datetime`, "2026-11-04T18:22:05Z")
  expect_identical(s$properties$`processing:software`, list(knowledge = "0.14.0", link = "0.31.2"))
  expect_setequal(names(s$assets), c("access", "walks"))
  part <- r$result$parts$access_check.csv
  expect_identical(s$assets$access$`file:checksum`, paste0("1220", part$sha256))
  expect_equal(s$assets$access$`file:size`, part$bytes)
  # A path and the list it reads to give the same fields
  expect_identical(crt_receipt_stac(r, assets = c(access = "access_check.csv", walks = "walks.csv")), s)
  # An array, however many URLs, so a JSON writer cannot unbox it
  expect_match(crate:::crt_receipt_jcs(list(e = crt_receipt_stac(r)$stac_extensions)), "^\\{\"e\":\\[")
})

test_that("a part with no asset is not mirrored, and two assets may name one part", {
  s <- crt_receipt_stac(wc())
  expect_length(s$assets, 0)
  expect_identical(crate:::crt_receipt_jcs(s$assets), "{}")
  # No asset field, so no file extension
  expect_false(url_file %in% s$stac_extensions)
  two <- crt_receipt_stac(wc(), assets = c(a = "walks.csv", b = "walks.csv"))
  expect_identical(two$assets$a, two$assets$b)
})

test_that("a migrated receipt publishes no recipe identity, never a null one", {
  m <- crt_receipt_migrate(system.file("extdata", "receipt", "examples", "legacy", "link_manifest.json",
                                       package = "crate", mustWork = TRUE),
                           "link manifest.json")
  expect_null(m$recipe$recipe_id)
  s <- crt_receipt_stac(m)
  expect_false("receipt:recipe_id" %in% names(s$properties))
  expect_false(url_receipt %in% s$stac_extensions)
  expect_true(url_processing %in% s$stac_extensions)
})

test_that("a repository with no version is left out of processing:software", {
  r <- crt_receipt_read(wc())
  r$recipe$code$link$version <- NULL
  expect_identical(crt_receipt_stac(r)$properties$`processing:software`, list(knowledge = "0.14.0"))
  r$recipe$code$knowledge$version <- NA_character_
  s <- crt_receipt_stac(r)
  expect_false("processing:software" %in% names(s$properties))
  # the time still needs the processing extension
  expect_true(url_processing %in% s$stac_extensions)
})

test_that("the receipt asset carries the digest it was written with, and no size", {
  dig <- digest::digest(file.path(wc(), "receipt.json"), algo = "sha256", file = TRUE)
  s <- crt_receipt_stac(wc(), assets = c(data = "walks.csv"), receipt_asset = "receipt",
                        receipt_sha256 = dig)
  expect_identical(s$assets$receipt, list(`file:checksum` = paste0("1220", dig)))
  expect_true(url_file %in% s$stac_extensions)
})

test_that("what the mapping cannot place is refused, never guessed", {
  dig <- strrep("a", 64)
  expect_error(crt_receipt_stac(wc(), assets = c(data = "nope.csv")), "not a part")
  expect_error(crt_receipt_stac(wc(), receipt_asset = "receipt"), "receipt_sha256")
  expect_error(crt_receipt_stac(wc(), receipt_sha256 = dig), "receipt_asset")
  expect_error(crt_receipt_stac(wc(), assets = c(receipt = "walks.csv"), receipt_asset = "receipt",
                                receipt_sha256 = dig), "both")
  for (bad in c("A", strrep("A", 64), strrep("a", 63), paste0("1220", dig))) {
    expect_error(crt_receipt_stac(wc(), receipt_asset = "receipt", receipt_sha256 = bad), "64 lower-case",
                 info = bad)
  }
  expect_error(crt_receipt_stac(wc(), assets = "walks.csv"), "named")
  expect_error(crt_receipt_stac(wc(), assets = c(a = "walks.csv", a = "access_check.csv")), "named")
  expect_error(crt_receipt_stac(wc(), assets = c(a = NA_character_)), "href")
  expect_error(crt_receipt_stac(list(1)), "receipt")
})

test_that("a field the item would publish is checked before it is mirrored", {
  r <- crt_receipt_read(wc())
  bad <- r
  bad$recipe$recipe_id <- "abc"
  expect_error(crt_receipt_stac(bad), "recipe_id")
  bad <- r
  bad$context$time <- "2026-11-04 18:22:05"
  expect_error(crt_receipt_stac(bad), "context.time")
  bad <- r
  bad$recipe$code$link$version <- 1
  expect_error(crt_receipt_stac(bad), "version")
  bad <- r
  bad$result$parts$walks.csv$bytes <- 1.5
  expect_error(crt_receipt_stac(bad, assets = c(w = "walks.csv")), "bytes")
  bad <- r
  bad$result$parts$walks.csv$sha256 <- "zz"
  expect_error(crt_receipt_stac(bad, assets = c(w = "walks.csv")), "sha256")
})

# An input with an href in context.inputs is published as a via link (#88). The
# helper adds a source file the way a catalogue records one: its bytes' sha256 is identity,
# its URL and size are context.
thumb_href <- "https://example.org/thumbs/bc_1234_567.jpg"
with_input <- function(r, name = "thumbnail", href = thumb_href, bytes = 51234L,
                       recipe = list(sha256 = strrep("b", 64))) {
  r$recipe$inputs[[name]] <- recipe
  r$recipe$recipe_id <- crate:::crt_receipt_recipe_id(r$recipe)
  entry <- list()
  if (!is.null(href)) entry$href <- href
  if (!is.null(bytes)) entry$bytes <- bytes
  r$context$inputs[[name]] <- entry
  r
}

# The code a refusal carries, or NA where the call returns
code <- function(expr) {
  tryCatch({
    expr
    NA_character_
  }, crate_stac_refused = function(e) e$code)
}

test_that("an input with an href becomes a via link carrying its checksum and size", {
  r <- with_input(crt_receipt_read(wc()))
  s <- crt_receipt_stac(r)
  expect_identical(s$links, list(list(rel = "via", href = thumb_href, title = "thumbnail",
                                      `file:checksum` = paste0("1220", strrep("b", 64)),
                                      `file:size` = 51234L)))
  # A link's file fields alone declare the file extension
  expect_length(s$assets, 0)
  expect_true(url_file %in% s$stac_extensions)
  expect_match(crate:::crt_receipt_jcs(list(l = s$links)), "^\\{\"l\":\\[\\{")
})

test_that("file:size only when the receipt records the input's bytes", {
  s <- crt_receipt_stac(with_input(crt_receipt_read(wc()), bytes = NULL))
  expect_named(s$links[[1]], c("rel", "href", "title", "file:checksum"))
  r <- with_input(crt_receipt_read(wc()))
  r$context$inputs$thumbnail$bytes <- NA
  expect_named(crt_receipt_stac(r)$links[[1]], c("rel", "href", "title", "file:checksum"))
})

test_that("an input with no href is not mirrored, and no link means no links", {
  s <- crt_receipt_stac(wc())
  expect_identical(s$links, list())
  expect_identical(crate:::crt_receipt_jcs(s$links), "[]")
  s <- crt_receipt_stac(with_input(crt_receipt_read(wc()), href = NULL))
  expect_identical(s$links, list())
  expect_false(url_file %in% s$stac_extensions)
})

test_that("an input identified another way is linked without a checksum", {
  r <- with_input(crt_receipt_read(wc()), name = "fwa_stream_networks", bytes = NULL,
                  recipe = list(version_id = "3HL4kqtJlcpXroDTDmJ.rmSpXd3dIbrHY"))
  s <- crt_receipt_stac(r)
  expect_identical(s$links, list(list(rel = "via", href = thumb_href, title = "fwa_stream_networks")))
  # No file field anywhere, so no file extension
  expect_false(url_file %in% s$stac_extensions)
})

test_that("links are in the order of their input names, by code point", {
  r <- crt_receipt_read(wc())
  r <- with_input(r, name = "b", href = "https://example.org/b.jpg")
  r <- with_input(r, name = "a", href = "https://example.org/a.jpg")
  r <- with_input(r, name = "Z", href = "https://example.org/Z.jpg")
  expect_identical(vapply(crt_receipt_stac(r)$links, `[[`, "", "title"), c("Z", "a", "b"))
})

test_that("an input the mapping cannot place is refused with its code", {
  r <- with_input(crt_receipt_read(wc()))
  for (bad in list("", 1L, TRUE, list("x"), c("a", "b"))) {
    x <- r
    x$context$inputs$thumbnail$href <- bad
    expect_identical(code(crt_receipt_stac(x)), "input_href_not_string", info = format(bad))
  }
  x <- r
  x$recipe$inputs$thumbnail <- NULL
  x$recipe$recipe_id <- crate:::crt_receipt_recipe_id(x$recipe)
  expect_identical(code(crt_receipt_stac(x)), "input_not_in_recipe")
  for (bad in list(1.5, -1L, "51234", TRUE)) {
    x <- r
    x$context$inputs$thumbnail$bytes <- bad
    expect_identical(code(crt_receipt_stac(x)), "input_bytes_not_whole", info = format(bad))
  }
  for (bad in list(NULL, "zz", toupper(strrep("b", 64)), 1L)) {
    x <- r
    x$recipe$inputs$thumbnail <- list(sha256 = bad)
    x$recipe$recipe_id <- crate:::crt_receipt_recipe_id(x$recipe)
    expect_identical(code(crt_receipt_stac(x)), "input_sha256_not_sha256", info = format(bad))
  }
  not_urls <- c(
    "data/raw/bc_1234.jpg",
    "/Users/someone/bc_1234.jpg",
    "C:/photos/bc_1234.jpg",
    "//host/x.jpg",
    "file:///Users/someone/bc_1234.jpg",
    "javascript:alert(1)",
    "https://example.org/a b.jpg",
    "https://example.org/a.jpg\n",
    "HTTPS://example.org/a.jpg",
    "https://",
    "https://user:secret@example.org/a.jpg",
    "s3://key@bucket/a.tif",
    "https://token@example.org/a.jpg",
    "https:///Users/someone/a.jpg",
    "https://?x",
    "s3:///key"
  )
  for (bad in not_urls) {
    x <- r
    x$context$inputs$thumbnail$href <- bad
    expect_identical(code(crt_receipt_stac(x)), "input_href_not_url", info = bad)
  }
  urls <- c(
    "http://example.org/a.jpg",
    "s3://bucket/key/a.tif",
    "https://example.org/\u00e9.jpg",
    "https://example.org/a@2x.jpg",
    "https://example.org/a.jpg?q=a@b",
    "https://example.org/a.jpg#a@b",
    "https://example.org:8443/a.jpg",
    "https://example.org"
  )
  for (ok in urls) {
    x <- r
    x$context$inputs$thumbnail$href <- ok
    expect_identical(crt_receipt_stac(x)$links[[1]]$href, ok, info = ok)
  }
  for (path in list(c("context", "inputs"), c("recipe", "inputs"), c("recipe", "inputs", "thumbnail"))) {
    x <- r
    x[[path]] <- "x"
    if (path[1] == "recipe") x$recipe$recipe_id <- crate:::crt_receipt_recipe_id(x$recipe)
    expect_identical(code(crt_receipt_stac(x)), "block_not_object", info = paste(path, collapse = "."))
  }
})

test_that("an input entry that is not an object records no href, and is not linked", {
  # A writer may keep a digest in context.inputs as a string; the form allows it
  r <- with_input(crt_receipt_read(wc()))
  r$context$inputs$evidence_md5 <- "a;b;c"
  s <- crt_receipt_stac(r)
  expect_identical(vapply(s$links, `[[`, "", "title"), "thumbnail")
  # recipe.inputs is read only for an input that is linked, and bytes only beside an href
  x <- crt_receipt_read(wc())
  x$recipe$inputs <- "x"
  x$context$inputs <- list(evidence_md5 = "a;b;c", thumbnail = list(bytes = 1.5))
  expect_identical(crt_receipt_stac(x)$links, list())
})

test_that("an href under an empty input name is refused, never read as null", {
  r <- crt_receipt_read(wc())
  r$context$inputs <- stats::setNames(list(list(href = thumb_href)), "")
  expect_identical(code(crt_receipt_stac(r)), "input_not_in_recipe")
})

test_that("an input name in a native encoding orders as its UTF-8 bytes", {
  # A name read from a file name is marked unknown, which radix ordering refuses as is
  e <- rawToChar(as.raw(c(0xc3, 0xa9)))
  r <- with_input(crt_receipt_read(wc()), name = e, href = "https://example.org/e.jpg")
  r <- with_input(r, name = "z", href = "https://example.org/z.jpg")
  expect_identical(vapply(crt_receipt_stac(r)$links, `[[`, "", "href"),
                   c("https://example.org/z.jpg", "https://example.org/e.jpg"))
})

test_that("an input is found in the recipe whatever its name's encoding mark", {
  # One side read from a file (UTF-8), the other named in memory (unknown), in any locale
  e <- rawToChar(as.raw(c(0xc3, 0xa9)))
  r <- crt_receipt_read(wc())
  r$recipe$inputs[[enc2utf8("\u00e9")]] <- list(sha256 = strrep("b", 64))
  r$context$inputs <- stats::setNames(list(list(href = "https://example.org/e.jpg")), e)
  expect_identical(vapply(crt_receipt_stac(r)$links, `[[`, "", "href"), "https://example.org/e.jpg")
})

test_that("links follow code points, not UTF-16 code units", {
  r <- crt_receipt_read(wc())
  r <- with_input(r, name = "\U0001F600", href = "https://example.org/emoji.jpg")
  r <- with_input(r, name = "\uFF21", href = "https://example.org/fullwidth.jpg")
  r <- with_input(r, name = "z", href = "https://example.org/z.jpg")
  expect_identical(vapply(crt_receipt_stac(r)$links, `[[`, "", "title"), c("z", "\uFF21", "\U0001F600"))
})

test_that("the assets argument's own refusals carry their codes (#65)", {
  expect_identical(code(crt_receipt_stac(wc(), assets = stats::setNames("x.csv", ""))), "assets_not_named")
  expect_identical(code(crt_receipt_stac(wc(), assets = c(data = ""))), "href_empty")
})

# The published field schema is what #59 says defines a conforming item, so an item built
# from each vector case must pass it. The schema is published from the source tree.
test_that("an item built from each case passes the receipt field schema", {
  pkg <- testthat::test_path("..", "..")
  if (!file.exists(file.path(pkg, "_pkgdown.yml"))) {
    testthat::skip("source tree not available (R CMD check)")
  }
  testthat::skip_if_not_installed("jsonvalidate")
  stac <- file.path(pkg, "pkgdown", "assets", "stac", "receipt")
  base <- jsonlite::read_json(file.path(stac, "examples", "item.json"), simplifyVector = FALSE)
  schema <- file.path(stac, "v1.0.0", "schema.json")
  cases <- jsonlite::read_json(system.file("extdata", "receipt", "mapping",
                                           paste0("v", crate:::receipt_mapping_version()), "stac.json",
                                           package = "crate", mustWork = TRUE),
                               simplifyVector = FALSE)
  n <- 0
  for (cs in cases[vapply(cases, function(cs) is.null(cs$error), TRUE)]) {
    s <- crt_receipt_stac(cs$receipt, assets = if (length(cs$assets)) unlist(cs$assets),
                          receipt_asset = cs$receipt_asset, receipt_sha256 = cs$receipt_sha256)
    item <- base
    item$stac_extensions <- as.list(s$stac_extensions)
    item$properties <- c(list(datetime = base$properties$datetime), s$properties)
    item$assets <- lapply(s$assets, function(a) c(list(href = "x", roles = list("data")), a))
    item$links <- c(base$links, s$links)
    # The schema applies to an item that lists it; one with no receipt field (a migrated
    # receipt's) lists it not, and carries no receipt: field it would check
    url <- "https://newgraphenvironment.github.io/crate/stac/receipt/v1.0.0/schema.json"
    if (!url %in% s$stac_extensions) {
      expect_false(any(startsWith(names(s$properties), "receipt:")), info = cs$name)
      next
    }
    txt <- crate:::crt_receipt_jcs(item)
    ok <- jsonvalidate::json_validate(txt, schema, engine = "ajv", verbose = TRUE)
    expect_true(ok, info = cs$name)
    n <- n + 1
  }
  expect_gt(n, 5)
})
