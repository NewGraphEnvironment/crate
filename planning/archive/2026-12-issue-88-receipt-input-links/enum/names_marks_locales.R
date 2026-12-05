suppressMessages(devtools::load_all(quiet = TRUE))
wc <- system.file("extdata", "receipt", "examples", "worked_case", "build_1", package = "crate")
base <- crt_receipt_read(wc)
# names as UTF-8 bytes, so no step of the probe translates them through the locale
raw_names <- list(c(0x7a), c(0xc3, 0xa9), c(0xef, 0xbc, 0xa1), c(0xf0, 0x9f, 0x98, 0x80), c(0x41), c(0x65, 0xcc, 0x81))
mk <- function(b, how) {
  x <- rawToChar(as.raw(b))
  if (how == "latin1") { if (any(b > 0x7f) && !(length(b) == 2 && b[1] == 0xc3)) return(NA_character_)
    if (length(b) == 2 && b[1] == 0xc3) { x <- rawToChar(as.raw(b[2] + 0x40)); Encoding(x) <- "latin1"; return(x) }
    return(x) }
  Encoding(x) <- if (how == "utf8") "UTF-8" else "unknown"
  x
}
want <- c(5, 6, 1, 2, 3, 4)   # code point order: A, e+U+0301, z, e-acute, fullwidth A, emoji
n <- 0; bad <- 0
for (cm in c("utf8", "unknown", "latin1")) for (rm in c("utf8", "unknown", "latin1")) {
  r <- base; keep <- integer()
  for (i in seq_along(raw_names)) {
    cn <- mk(raw_names[[i]], cm); rn <- mk(raw_names[[i]], rm)
    if (is.na(cn) || is.na(rn)) next
    keep <- c(keep, i)
    r$recipe$inputs <- c(r$recipe$inputs, stats::setNames(list(list(sha256 = strrep("b", 64))), rn))
    r$context$inputs <- c(r$context$inputs, stats::setNames(list(list(href = sprintf("https://example.org/%d.jpg", i))), cn))
  }
  r$recipe$recipe_id <- crate:::crt_receipt_recipe_id(r$recipe)
  got <- tryCatch(as.integer(sub("\\.jpg$", "", sub(".*/", "", vapply(crt_receipt_stac(r)$links, `[[`, "", "href")))),
                  error = function(e) conditionMessage(e))
  exp <- want[want %in% keep]
  ok <- identical(got, as.integer(exp)); n <- n + 1; if (!ok) bad <- bad + 1
  cat(sprintf("%-8s %-8s %s got=[%s] want=[%s]\n", cm, rm, if (ok) "OK  " else "BAD ", paste(got, collapse = ","), paste(exp, collapse = ",")))
}
cat(Sys.getlocale("LC_COLLATE"), "combinations", n, "bad", bad, "\n")
