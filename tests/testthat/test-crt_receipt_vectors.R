# The receipt test vectors (#43), the files every implementation of the contract runs.
# Formats are described in data-raw/receipt_vectors.R, which writes them.

vectors_dir <- function() {
  system.file("extdata", "receipt", "vectors", "v1.0.0", package = "crate", mustWork = TRUE)
}

# compare.json tests the register, so it is versioned with the register, not the form (#58).
register_dir <- function() {
  system.file("extdata", "receipt", "register", paste0("v", crate:::receipt_register_version()),
              package = "crate", mustWork = TRUE)
}

# stac.json tests the mapping's STAC rows, so it is versioned with the mapping (#59).
mapping_dir <- function() {
  system.file("extdata", "receipt", "mapping", paste0("v", crate:::receipt_mapping_version()),
              package = "crate", mustWork = TRUE)
}

read_vectors <- function(file) {
  dir <- switch(file, compare.json = register_dir(), stac.json = mapping_dir(), vectors_dir())
  jsonlite::read_json(file.path(dir, file), simplifyVector = FALSE)
}

vector_bits <- function(hex) {
  readBin(as.raw(strtoi(substring(hex, seq(1, 15, 2), seq(2, 16, 2)), 16L)), "double",
          size = 8, endian = "big")
}

# A vector table back to the data frame it encodes.
decode_table <- function(tbl) {
  cols <- lapply(tbl$columns, function(col) {
    vals <- col$values
    na <- vapply(vals, is.null, TRUE)
    # NA where the vector holds null, the values elsewhere
    fill <- function(empty, got) {
      v <- rep(empty, length(vals))
      v[!na] <- got
      v
    }
    switch(col$type,
      character = fill(NA_character_, unlist(vals[!na])),
      integer = fill(NA_integer_, as.integer(unlist(vals[!na]))),
      logical = fill(NA, unlist(vals[!na])),
      double = fill(NA_real_, vapply(vals[!na], vector_bits, 0)),
      date = as.Date(fill(NA_character_, unlist(vals[!na]))),
      datetime = as.POSIXct(fill(NA_character_, unlist(vals[!na])), format = "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
      stop("unknown column type ", col$type)
    )
  })
  as.data.frame(cols, stringsAsFactors = FALSE, check.names = FALSE, optional = TRUE)
}

# A runner per file, so a vector file added with no runner fails here.
test_that("every vector file has a runner", {
  expect_setequal(list.files(vectors_dir()),
                  c("README.md", "numbers.json", "jcs.json", "recipe_id.json", "fingerprint.json"))
  expect_setequal(list.files(register_dir()), c("README.md", "register.csv", "compare.json"))
  expect_setequal(list.files(mapping_dir()), c("README.md", "mapping.csv", "stac.json"))
})

# Released files never change (pkgdown/assets/receipt/CHANGELOG.md). A test that runs
# them against crate's own output cannot see an edit made together with the code change
# that moved them, so each file's bytes are pinned here, and a new version directory adds
# its rows (#58). These pins live in the same tree as the files, so they are the backstop
# for R CMD check only: the pkgdown workflow compares the same files with the first
# release tag that holds each, which a commit cannot edit. A contract file is any file in
# inst/extdata/receipt/<part>/vX.Y.Z/ except its README.md. A mismatch here means a
# released file changed: restore it, never update its pin.
test_that("every released contract file has the bytes it was released with", {
  released <- c(
    "schema/v1.0.0/schema.json" = "c13454ce8617b10257b3f3118c16f88d1604107fe832728768c91e6041b0ed74",
    "vectors/v1.0.0/fingerprint.json" = "e78889f39885007cc4073f5cad3d608bf80ce3aa647db0d3b72294ec36d5e806",
    "vectors/v1.0.0/jcs.json" = "e1cf99f542e8df07baa78f4d0147c83d37807514710b265dfe0ae774d3c84cd3",
    "vectors/v1.0.0/numbers.json" = "5f5c146d4fdd4534e0f84af056a2104fecedcf36426e7ff4cfb27bdc16938a7a",
    "vectors/v1.0.0/recipe_id.json" = "3dd279efb59158aa4591f6f619d6ecb273c9e7b104b716dd479ba9229b212e96",
    "register/v1.0.0/compare.json" = "916f30136c42ce823d55d560138cb6860ab28f0d1bb314a54433c858ac53bc27",
    "register/v1.0.0/register.csv" = "f60f171dbae277d3c5b54999d76b2a53d49e1e0cfba725ac36091a9fbd28b4d2",
    "mapping/v1.0.0/mapping.csv" = "d71d34d1681ec126231d133c5191595d2bb842fa778465e60fb4ada7e1bd53ef",
    "mapping/v1.1.0/mapping.csv" = "796af7c73460ac74ea57ad30ea7edaf3d69d1c2b076e3a1aed18efcfd6c1e0db",
    "mapping/v1.1.0/stac.json" = "6cdeebdc99fcd8b2de35c1b3f55eb7d511de63b9ae1507f05542c001f5d2a267",
    "mapping/v1.2.0/mapping.csv" = "3151f7ae0830816782ae0eba555098ce322d747c2aaf7dc821087a03ad0df1c9",
    "mapping/v1.2.0/stac.json" = "439329bb98a6adf9c8315028805cfb7a5392fa1636a99931fbfb0963c5e60abb"
  )
  root <- system.file("extdata", "receipt", package = "crate", mustWork = TRUE)
  on_disk <- list.files(root, recursive = TRUE)
  on_disk <- on_disk[grepl("^[^/]+/v[0-9]+[.][0-9]+[.][0-9]+/[^/]+$", on_disk) &
                       basename(on_disk) != "README.md"]
  expect_setequal(on_disk, names(released))
  for (f in names(released)) {
    expect_identical(digest::digest(file = file.path(root, f), algo = "sha256"), released[[f]],
                     info = f)
  }
})

test_that("numbers.json: RFC 8785 number spelling", {
  cases <- read_vectors("numbers.json")
  expect_gt(length(cases), 2600)
  x <- vapply(cases, function(cs) vector_bits(cs$bits), 0)
  want <- vapply(cases, `[[`, "", "expected")
  got <- crate:::jcs_numbers(x)
  expect_identical(got, want)
})

test_that("jcs.json: canonical JSON of each input", {
  for (cs in read_vectors("jcs.json")) {
    value <- jsonlite::parse_json(cs$input_json, simplifyVector = FALSE)
    expect_identical(crate:::crt_receipt_jcs(value), enc2utf8(cs$expected), info = cs$name)
  }
})

test_that("recipe_id.json: canonical recipe and its id", {
  cases <- read_vectors("recipe_id.json")
  for (cs in cases) {
    recipe <- jsonlite::parse_json(cs$recipe_json, simplifyVector = FALSE)
    without <- recipe
    without[["recipe_id"]] <- NULL
    expect_identical(crate:::crt_receipt_jcs(without), enc2utf8(cs$jcs), info = cs$name)
    expect_identical(crate:::crt_receipt_recipe_id(recipe), cs$recipe_id, info = cs$name)
  }
  ids <- stats::setNames(vapply(cases, `[[`, "", "recipe_id"), vapply(cases, `[[`, "", "name"))
  expect_identical(ids[["worked case"]], ids[["worked case, members in another order"]])
  expect_false(ids[["empty recipe"]] == ids[["a seed makes another recipe"]])
})

test_that("fingerprint.json: canonical table and its fingerprint", {
  cases <- read_vectors("fingerprint.json")
  for (cs in cases) {
    df <- decode_table(cs$table)
    tol <- cs$tolerance
    expect_identical(crate:::table_canonical(df, tol), enc2utf8(cs$canonical), info = cs$name)
    expect_identical(crt_table_fingerprint(df, tol), cs$sha256, info = cs$name)
  }
  sha <- stats::setNames(vapply(cases, `[[`, "", "sha256"), vapply(cases, `[[`, "", "name"))
  # The worked case: apart when exact, one fingerprint under the declared tolerance
  expect_false(sha[["worked case, first build, exact"]] == sha[["worked case, second build, exact"]])
  expect_identical(sha[["worked case, first build, km to 1e-9"]],
                   sha[["worked case, second build, km to 1e-9"]])
})

test_that("compare.json: verdict and the fields that differed", {
  cases <- read_vectors("compare.json")
  expect_gt(length(cases), 5)
  for (cs in cases) {
    x <- crt_receipt_compare(cs$a, cs$b)
    expect_identical(x$verdict, cs$verdict, info = cs$name)
    d <- x$differences[order(x$differences$field, method = "radix"), ]
    want <- do.call(rbind, lapply(cs$differences, as.data.frame))
    if (is.null(want)) want <- data.frame(field = character(), action = character())
    expect_identical(d$field, want$field, info = cs$name)
    expect_identical(d$action, want$action, info = cs$name)
  }
  verdicts <- vapply(cases, `[[`, "", "verdict")
  expect_setequal(unique(verdicts), c("identical", "equivalent", "different"))
})

test_that("stac.json: the item fields each receipt maps to, or the code of its refusal", {
  cases <- read_vectors("stac.json")
  expect_gt(length(cases), 100)
  for (cs in cases) {
    out <- tryCatch(
      crt_receipt_stac(cs$receipt, assets = if (length(cs$assets)) unlist(cs$assets),
                       receipt_asset = cs$receipt_asset, receipt_sha256 = cs$receipt_sha256),
      crate_stac_refused = function(e) e
    )
    # Compared by the code the condition carries, never by its message
    if (!is.null(cs$error)) {
      expect_null(cs$expected, info = cs$name)
      expect_s3_class(out, "crate_stac_refused")
      expect_identical(out$code, cs$error, info = cs$name)
      next
    }
    expect_false(inherits(out, "condition"), info = cs$name)
    expect_identical(crate:::crt_receipt_jcs(out), crate:::crt_receipt_jcs(cs$expected), info = cs$name)
  }
  # what the mapping decides, pinned in the vectors themselves
  named <- stats::setNames(cases, vapply(cases, `[[`, "", "name"))
  migrated <- named[["a migrated receipt: no receipt:recipe_id, never a null one"]]
  expect_null(migrated$receipt$recipe$recipe_id)
  expect_false("receipt:recipe_id" %in% names(migrated$expected$properties))
  receipt_only <- named[["the receipt asset alone: file:checksum, no file:size"]]$expected$assets$receipt
  expect_identical(names(receipt_only), "file:checksum")
  linked <- named[["an input with an href, sha256 and bytes: a link with file:checksum and file:size"]]
  expect_identical(vapply(linked$expected$links, `[[`, "", "rel"), "derived_from")
  expect_identical(linked$expected$links[[1]][["file:checksum"]],
                   paste0("1220", linked$receipt$recipe$inputs$thumbnail$sha256))
})

# Every path the mapping reads is a case in every state that reaches its guard. The paths
# are derived here from mapping.csv, apart from the generator's list: each STAC row's
# receipt_key, every ancestor of it, and the two values that decide what the rest mean
# (output.receipt_version, output.migrated_from). A path added to the mapping and not to
# data-raw/receipt_vectors.R fails here.
test_that("stac.json covers every path the mapping reads, absent, null and the wrong type", {
  m <- utils::read.csv(file.path(mapping_dir(), "mapping.csv"), stringsAsFactors = FALSE,
                       na.strings = character())
  keys <- m$receipt_key[m$source_format == "STAC item" & nzchar(m$receipt_key) &
                          !startsWith(m$receipt_key, "context.legacy")]
  expect_setequal(keys, c("context.time", "recipe.code[{repo}].version", "recipe.recipe_id",
                          "result.parts[*].sha256", "result.parts[*].bytes",
                          "context.inputs[*].href", "recipe.inputs[*].sha256", "context.inputs[*].bytes"))
  # {repo} is link; a part is walks.csv, and an input thumbnail, as the generator names them
  keys <- sub("[{repo}]", "[link]", keys, fixed = TRUE)
  keys <- sub("inputs[*]", "inputs[thumbnail]", keys, fixed = TRUE)
  keys <- sub("[*]", "[walks.csv]", keys, fixed = TRUE)
  # each key's ancestors: cut at every `.` or `[` outside a bracket
  ancestors <- unlist(lapply(keys, function(k) {
    # mask what is inside brackets, at the same length, so walks.csv's dot is not a cut
    masked <- k
    for (m in regmatches(k, gregexpr("\\[[^]]*\\]", k))[[1]]) {
      masked <- sub(m, paste0("[", strrep("_", nchar(m) - 2), "]"), masked, fixed = TRUE)
    }
    cuts <- gregexpr("[.[]", masked)[[1]]
    c(substring(k, 1, cuts - 1), k)
  }))
  paths <- unique(c(ancestors, "output", "output.receipt_version", "output.migrated_from"))
  names_ <- vapply(read_vectors("stac.json"), `[[`, "", "name")
  for (p in paths) {
    have <- names_[startsWith(names_, paste0(p, " "))]
    expect_gt(length(have), 0, label = p)
    if (p == "output.migrated_from") next
    for (st in c("absent", "null")) expect_true(paste(p, st) %in% have, info = paste(p, st))
    expect_true(any(paste(p, c("a number", "a string", "true", "an array")) %in% have), info = p)
  }
  for (st in c("null", "an array", "a number", "true")) expect_true(paste("receipt", st) %in% names_)
})
