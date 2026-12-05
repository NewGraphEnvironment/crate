# data-raw/forms_read-history.R
#
# Reads every version of the fish passage forms the sync service (Mergin Maps)
# holds, and lists each column set a crew captured records into as a variant of
# its form (#36). The variants #13 registered came from the form builder's builds and one
# live 2026 capture; this reaches back through each project's history.
#
# Usage (from repo root, in a UTF-8 locale):
#   Rscript data-raw/forms_read-history.R read    # walk + download; resumable
#   Rscript data-raw/forms_read-history.R write   # fixtures + measured table
#
# Needs mm (>= 0.2.0), the R client for Mergin Maps, with its Python stack in
# place (mm::mm_healthcheck() says) and Mergin credentials in the environment
# (MERGIN_USERNAME and MERGIN_PASSWORD, or MERGIN_AUTH), and RSQLite.
#
# ---------------------------------------------------------------------------
# What it reads, and where that goes
#
# `read` walks every version of every project the account can see
# (mm_history(), mm_changeset()), keeps each version of each GeoPackage named
# for one of the five forms, and fetches each distinct file once
# (mm_file_get()). A version's changeset also says which client pushed it
# (its `user_agent`) and, for a GeoPackage pushed as a geodiff, the rows the
# diff inserted, updated and deleted per table. The server may rebuild such a
# version from its base file and diffs, and then the bytes it sends do not
# match the checksum the pushing client computed. Where the server's file listing
# carries a checksum, mm_file_get() accepts such a file only when SQLite's
# integrity check passes and each table the diff touched holds the previous
# version's rows plus its inserts minus its deletes; where it carries none, mm
# checks nothing. So this script refuses a file pushed whole whose bytes differ
# from its changeset's checksum, runs the integrity check itself on every file
# whose bytes differ, and `write` checks every geodiff version's record count
# against its diff. Everything is cached under `cache_dir`, outside the repository,
# because it names projects: crate is public, and nothing that identifies a
# project is committed. A re-run reads the cache and fetches only what is
# missing.
#
# `write` decides which column sets are form versions and writes, into the
# repository, only what carries no project:
#   tests/testthat/fixtures/forms/form_<form>__<id>.csv   name,type per variant
#   data-raw/forms_variants-measured.csv                  one row per variant
# and, into the cache, the measurement behind them (shapes.csv, seasons.csv,
# stems.txt). forms_derive-schemas.R reads the two committed files to register
# the variants of the forms it still derives; for `form_pscis` and
# `form_fiss_site`, whose YAML is the source (#83), a measured variant is added
# to the schema by hand.
#
# ---------------------------------------------------------------------------
# Rules
#
# - A file belongs to the form its name says, longest name first, after an
#   optional leading year (`2022_form_pscis_...`): `form_monitoring_fish_passage`
#   before `form_monitoring`. Archives, backups, `_raw` files, conflicted copies
#   and deployments under another name are all read; the next rule decides.
#   QGIS's `layer_styles` table is not a form table and is skipped.
# - A column set is a form version if records went into it (gate decision 2,
#   2026-11-16): some version of a file in that shape holds more records than
#   the previous version of the same path and table, in the same shape. More
#   records means a record under a key the previous version lacked, holding
#   content none of its records had: a deleted test row and a new record in
#   one sync still count, and a duplicated row or a renumbering re-export does
#   not (a 2025 archive copy's one "new" record was record 35 again). A removal starts a new chain,
#   so a file re-added later is not compared with what it held before. Growth
#   across a shape change is a rebuild carrying records over, so it does not
#   count. A processed copy uploaded once and never captured into does not count.
# - A column set must share at least half its columns with the form's build or
#   with a version already accepted, best of them, or it is not that form
#   whatever the file is called. Rejects are reported for review, not listed.
# - The builds' fingerprints (the variants named `rfp-build-*`, listed first)
#   keep their entries; they are counted here, not added again. Every other
#   variant is this script's output, measured afresh on each run.
# - A new variant is named for the month it first gained records,
#   `capture-YYYY-MM`, with `-a`, `-b` where two share a month, in fingerprint
#   order, the letters continuing past any already listed. An id a schema
#   already lists is never renamed, because harvested tables carry it
#   (`capture-utm-columns-2025` is #13's); its `first_seen` and counts are
#   measured afresh. A listed variant the rule no longer admits stops `write`.

pkgload::load_all(quiet = TRUE)
source("data-raw/forms_gpkg-decl.R")

# mm's changesets carry the client, the geodiff flag and its summary from
# 0.1.0; from 0.2.0 its helper also asks the server MERGIN_URL names, as the
# command-line client does.
if (utils::packageVersion("mm") < "0.2.0") {
  stop("Needs mm (>= 0.2.0); this library has ", utils::packageVersion("mm"),
       ". Install it with pak::pak(\"NewGraphEnvironment/mm\").", call. = FALSE)
}

if (!isTRUE(l10n_info()[["UTF-8"]])) {
  stop("Run in a UTF-8 locale (e.g. LC_ALL=en_US.UTF-8); this session is ",
       Sys.getlocale("LC_CTYPE"), ".", call. = FALSE)
}

mode <- commandArgs(trailingOnly = TRUE)
if (length(mode) != 1L || !mode %in% c("read", "write")) {
  stop("Usage: Rscript data-raw/forms_read-history.R read|write", call. = FALSE)
}

cache_dir <- Sys.getenv(
  "CRATE_FORMS_HISTORY_CACHE",
  file.path(tools::R_user_dir("crate", "cache"), "forms_history")
)
for (d in c("changesets", "files", "meta")) {
  dir.create(file.path(cache_dir, d), recursive = TRUE, showWarnings = FALSE)
}

forms <- c("monitoring_fish_passage", "monitoring_general", "fiss_site", "pscis",
           "monitoring")
form_re <- sprintf("^(?:[0-9]{4}_)?form_(%s)", paste(forms, collapse = "|"))


form_of <- function(path) {
  m <- regmatches(basename(path), regexec(form_re, basename(path), perl = TRUE))
  vapply(m, function(x) if (length(x) == 2) x[[2]] else NA_character_, character(1))
}

# One call, retried once: a long walk meets the odd dropped connection, and a
# failure that stays is recorded, not skipped (`write` refuses while any remain).
retry <- function(expr_fn, what) {
  for (i in 1:2) {
    out <- tryCatch(suppressMessages(expr_fn()), error = function(e) e)
    if (!inherits(out, "error")) return(out)
    if (i == 1) Sys.sleep(5)
  }
  message("FAILED ", what, ": ", conditionMessage(out))
  out
}

safe <- function(x) gsub("[^A-Za-z0-9_.-]", "_", x)

# Fetch one form file into the cache. Fetched beside the cache path and moved
# in only once checked, so a failed download never leaves a file a later run
# would take as read. A file pushed as a geodiff whose bytes differ from the
# checksum the pushing client computed is one the server rebuilt; a file
# pushed whole whose bytes differ is refused. mm_file_get() has checked a
# rebuilt file only if the server's listing carried a checksum, so SQLite's
# integrity check runs here either way before it is kept and its checksum is
# listed in `rebuilt.txt`.
fetch_file <- function(r, gpkg) {
  part <- paste0(gpkg, ".part")
  # Opening a WAL-mode file creates -wal and -shm beside it.
  on.exit(unlink(paste0(part, c("", "-wal", "-shm"))))
  suppressMessages(mm::mm_file_get(r$project, r$path, part, r$version, overwrite = TRUE))
  rebuilt <- !identical(digest::digest(file = part, algo = "sha1"), r$checksum)
  # Only a geodiff is rebuilt. mm_file_get() verifies against the server's file
  # listing and skips the check where that has no checksum, so a file pushed
  # whole whose bytes differ is refused here.
  if (rebuilt && !isTRUE(r$diff)) stop("bytes differ from the checksum of a file pushed whole")
  if (rebuilt) {
    con <- DBI::dbConnect(RSQLite::SQLite(), part, flags = RSQLite::SQLITE_RO)
    ok <- DBI::dbGetQuery(con, "PRAGMA integrity_check")[[1]]
    DBI::dbDisconnect(con)
    if (!identical(ok, "ok")) stop("integrity check: ", paste(ok, collapse = "; "))
  }
  if (!file.rename(part, gpkg)) stop("could not move into the cache")
  if (rebuilt) {
    cat(r$checksum, "\n", sep = "", file = file.path(cache_dir, "rebuilt.txt"), append = TRUE)
  }
  invisible(gpkg)
}

# Each record's key and a hash of everything else it holds, geometry included,
# so a later version's new records can be told from copies of old ones.
row_hashes <- function(con, t, pk) {
  d <- DBI::dbGetQuery(con, sprintf('SELECT * FROM "%s"', t))
  if (!nrow(d)) return(data.frame(pk = character(0), h = character(0)))
  as_text <- function(v) {
    if (is.list(v)) {
      vapply(v, function(r) if (is.null(r)) "\001" else paste(as.character(r), collapse = ""), "")
    } else {
      ifelse(is.na(v), "\001", as.character(v))
    }
  }
  txt <- do.call(paste, c(lapply(d[setdiff(names(d), pk)], as_text), sep = "\037"))
  key <- do.call(paste, c(lapply(d[pk], as.character), sep = "\037"))
  data.frame(pk = key,
             h = vapply(txt, digest::digest, "", algo = "xxhash64", serialize = FALSE,
                        USE.NAMES = FALSE),
             stringsAsFactors = FALSE)
}

# What one file holds, per form table: declared types, fingerprint, records,
# largest row id, and whether its primary key is the single INTEGER a harvest
# drops as the row id (if not, a harvester's column set may differ).
file_meta <- function(checksum) {
  gpkg <- file.path(cache_dir, "files", paste0(checksum, ".gpkg"))
  tables <- setdiff(gpkg_tables(gpkg), "layer_styles")
  con <- DBI::dbConnect(RSQLite::SQLite(), gpkg, flags = RSQLite::SQLITE_RO)
  on.exit(DBI::dbDisconnect(con))
  lapply(tables, function(t) {
    info <- DBI::dbGetQuery(con, sprintf('PRAGMA table_info("%s")', t))
    pk <- info$name[info$pk > 0]
    int_pk <- length(pk) == 1 && toupper(info$type[info$pk > 0]) == "INTEGER"
    max_pk <- if (int_pk) {
      DBI::dbGetQuery(con, sprintf('SELECT max("%s") AS m FROM "%s"', pk, t))$m
    } else {
      NA
    }
    decl <- gpkg_decl(gpkg, t)
    list(table = t, decl = decl, fingerprint = crt_schema_fingerprint(decl),
         n = gpkg_nrow(gpkg, t), max_pk = as.numeric(max_pk), int_pk = int_pk,
         rows = row_hashes(con, t, pk))
  })
}

# What a cached record was read with: the code that turns a file into one. A
# record is keyed by the file's checksum, so without this a change to how a
# file is read would leave every cached record as the old code read it.
# The runtime is in it too: a row hash is text R and RSQLite make of a value.
reader_version <- function() {
  digest::digest(c(deparse(gpkg_tables), deparse(gpkg_decl), deparse(gpkg_nrow),
                   deparse(file_meta),
                   deparse(row_hashes), deparse(crt_schema_fingerprint),
                   R.version.string, as.character(utils::packageVersion("RSQLite")),
                   as.character(utils::packageVersion("DBI")),
                   as.character(utils::packageVersion("digest"))),
                 algo = "xxhash64")
}

# A version's changeset is cached by project name and version number, and a
# name does not identify a project: one deleted and created again reuses it.
# So each cached changeset keeps the time its own record gives the version
# (mm_changeset()'s `created`), and one whose time is not the history's is
# fetched again (`read`) or refused (`write`). So is one cached in the shape
# an older client returned, without the geodiff columns.
same_time <- function(a, b) {
  identical(format(as.POSIXct(a, tz = "UTC"), "%Y-%m-%dT%H:%M:%S", tz = "UTC"),
            format(as.POSIXct(b, tz = "UTC"), "%Y-%m-%dT%H:%M:%S", tz = "UTC"))
}
changeset_current <- function(cs, when) {
  !is.null(cs) && all(c("diff", "geodiff") %in% names(cs)) &&
    same_time(attr(cs, "created"), when)
}

meta_current <- function(meta_f, reader = reader_version()) {
  file.exists(meta_f) && identical(attr(readRDS(meta_f), "reader"), reader)
}

# ---- one row per (project, path, version, table), with growth ----------------

versions_table <- function(walk) {
  rows <- lapply(seq_len(nrow(walk)), function(i) {
    r <- walk[i, ]
    base <- data.frame(project = r$project, path = r$path, form = r$form,
                       version = r$version, vnum = as.integer(sub("^v", "", r$version)),
                       created = r$created, change = r$change, checksum = r$checksum,
                       stringsAsFactors = FALSE)
    na <- data.frame(table = NA_character_, fingerprint = NA_character_, n = NA_real_,
                     max_pk = NA_real_, int_pk = NA, stringsAsFactors = FALSE)
    na <- cbind(base, na)
    na$rows <- list(NULL)
    if (r$change == "removed") return(na)
    meta_f <- file.path(cache_dir, "meta", paste0(r$checksum, ".rds"))
    if (!file.exists(meta_f)) return(na)
    meta <- readRDS(meta_f)
    if (!length(meta)) return(na)
    do.call(rbind, lapply(meta, function(m) {
      out <- cbind(base, data.frame(table = m$table, fingerprint = m$fingerprint,
                                    n = as.numeric(m$n), max_pk = m$max_pk, int_pk = m$int_pk,
                                    stringsAsFactors = FALSE))
      out$rows <- list(m$rows)
      out
    }))
  })
  vt <- do.call(rbind, rows)

  vt <- vt[order(vt$project, vt$path, vt$vnum, method = "radix"), ]
  vt$seg <- ave(as.integer(vt$change == "removed"), vt$project, vt$path, FUN = cumsum)
  vt <- vt[!is.na(vt$fingerprint), ]
  vt$chain <- paste(vt$project, vt$path, vt$seg, vt$table, sep = "\r")
  vt <- vt[order(vt$chain, vt$vnum, method = "radix"), ]
  # Grew: same chain and shape as the version before, and holding a record
  # with a key that version lacked and content none of its records had. A copy
  # of an old record under a new key (a duplicated row, a re-export that
  # renumbers) is not a record going in.
  prev <- c(NA, utils::head(seq_len(nrow(vt)), -1))
  prev[c(TRUE, vt$chain[-1] != vt$chain[-nrow(vt)])] <- NA
  vt$new_records <- vapply(seq_len(nrow(vt)), function(i) {
    j <- prev[i]
    if (is.na(j) || vt$fingerprint[j] != vt$fingerprint[i]) return(NA_integer_)
    a <- vt$rows[[j]]
    b <- vt$rows[[i]]
    sum(!b$pk %in% a$pk & !b$h %in% a$h)
  }, integer(1))
  vt$grew <- !is.na(vt$new_records) & vt$new_records > 0
  vt$rows <- NULL
  vt
}

# ---- read ---------------------------------------------------------------------

read_history <- function() {
  # Until this run ends, the history is incomplete: `write` must not trust a
  # previous run's empty failure list.
  writeLines("read in progress or interrupted", file.path(cache_dir, "failures.txt"))
  ws <- suppressMessages(mm::mm_workspaces())$name
  projects <- unique(unlist(lapply(ws, function(w) {
    suppressMessages(mm::mm_list(w))$project
  })))
  message(length(projects), " projects")
  failures <- character(0)

  walk <- list()
  for (p in projects) {
    h <- retry(function() mm::mm_history(p), paste("history", p))
    if (inherits(h, "error")) {
      failures <- c(failures, paste("history", p))
      next
    }
    for (v in h$version) {
      f <- file.path(cache_dir, "changesets", paste0(safe(p), "__", v, ".rds"))
      when <- h$created[h$version == v]
      cs <- if (file.exists(f)) readRDS(f)
      if (!changeset_current(cs, when)) {
        cs <- retry(function() mm::mm_changeset(p, v), paste("changeset", p, v))
        if (inherits(cs, "error")) {
          failures <- c(failures, paste("changeset", p, v))
          next
        }
        if (!changeset_current(cs, when)) {
          message("FAILED changeset ", p, " ", v, ": its record's time is not the history's")
          failures <- c(failures, paste("changeset time", p, v))
          next
        }
        saveRDS(cs, f)
      }
      # The client that pushed the version, read before the subset below, which
      # may drop attributes; none given reads as "", which write's client_of()
      # calls "other".
      ua <- attr(cs, "user_agent")
      cs <- cs[grepl("[.]gpkg$", cs$path) & !is.na(form_of(cs$path)), ]
      if (nrow(cs)) {
        cs$created <- when
        cs$agent <- if (is.na(ua)) "" else ua
        walk[[length(walk) + 1]] <- cs
      }
    }
    message(p, ": ", nrow(h), " versions")
  }
  walk <- do.call(rbind, walk)
  walk$form <- form_of(walk$path)
  saveRDS(walk, file.path(cache_dir, "walk.rds"))

  got <- walk[walk$change != "removed", ]
  # A file is cached by its checksum, and mm gives NA where the server sent
  # none: such a file has no key to cache it under and nothing to verify it by.
  no_sum <- is.na(got$checksum) | !nzchar(got$checksum)
  failures <- c(failures, paste("no checksum", got$project, got$path, got$version)[no_sum])
  got <- got[!no_sum, ]
  got <- got[!duplicated(got$checksum), ]
  message(nrow(got), " distinct form files to read")
  reader <- reader_version()
  for (i in seq_len(nrow(got))) {
    r <- got[i, ]
    meta_f <- file.path(cache_dir, "meta", paste0(r$checksum, ".rds"))
    gpkg <- file.path(cache_dir, "files", paste0(r$checksum, ".gpkg"))
    if (!file.exists(gpkg)) {
      res <- retry(function() fetch_file(r, gpkg), paste("file", r$project, r$path, r$version))
      if (inherits(res, "error")) {
        failures <- c(failures, paste("file", r$project, r$path, r$version))
        next
      }
    }
    # Re-read when the cached record was read by other code.
    if (!meta_current(meta_f, reader)) {
      saveRDS(structure(file_meta(r$checksum), reader = reader), meta_f)
    }
    if (i %% 25 == 0) message(i, "/", nrow(got), " read")
  }

  writeLines(failures, file.path(cache_dir, "failures.txt"))
  message("done; ", length(failures), " failures (", file.path(cache_dir, "failures.txt"), ")")
}

# ---- write --------------------------------------------------------------------

client_of <- function(ua) {
  out <- rep("other", length(ua))
  out[grepl("Plugin/|QGIS|Python-client|Mergin-SDK", ua, ignore.case = TRUE)] <- "desktop"
  out[grepl("android|ios|iphone|ipad|Input/|MerginMaps", ua, ignore.case = TRUE)] <- "mobile"
  out[is.na(ua)] <- NA_character_
  out
}

fixture_decl <- function(form, id) {
  x <- utils::read.csv(
    sprintf("tests/testthat/fixtures/forms/form_%s__%s.csv", form, id),
    colClasses = "character"
  )
  stats::setNames(x$type, x$name)
}

write_variants <- function() {
  failures <- readLines(file.path(cache_dir, "failures.txt"))
  if (length(failures)) {
    stop(length(failures), " reads failed; re-run `read` until none remain:\n",
         paste(utils::head(failures, 10), collapse = "\n"), call. = FALSE)
  }
  walk <- readRDS(file.path(cache_dir, "walk.rds"))
  if (!all(c("diff", "geodiff", "agent") %in% names(walk))) {
    stop("walk.rds was read by an older version of this script; re-run `read`.", call. = FALSE)
  }
  # Every form file must have been read: a version without one would drop out
  # of the table below without a word.
  got <- walk[walk$change != "removed", ]
  reader <- reader_version()
  no_meta <- !vapply(file.path(cache_dir, "meta", paste0(got$checksum, ".rds")),
                     meta_current, logical(1), reader = reader)
  # And each version's changeset is the one the history names, by its time.
  ver <- unique(got[, c("project", "version", "created")])
  stale <- !vapply(seq_len(nrow(ver)), function(i) {
    f <- file.path(cache_dir, "changesets", paste0(safe(ver$project[i]), "__", ver$version[i], ".rds"))
    file.exists(f) && changeset_current(readRDS(f), ver$created[i])
  }, logical(1))
  if (any(stale)) {
    stop(sum(stale), " changesets are missing or not the versions the history names ",
         "(a project re-created under its name?); re-run `read`.", call. = FALSE)
  }
  if (any(no_meta)) {
    stop(sum(no_meta), " form files are not read, or were read by other code; re-run `read`.",
         call. = FALSE)
  }
  vt <- versions_table(walk)
  key_of <- function(x) paste(x$project, x$version, x$path, sep = "\r")
  wi <- match(key_of(vt), key_of(walk))
  if (anyNA(wi)) stop("A version is missing from walk.rds; re-run `read`.", call. = FALSE)
  vt$agent <- walk$agent[wi]
  vt$client <- client_of(vt$agent)

  # A version pushed as a geodiff must hold exactly the records its diff says:
  # the count before it, plus the rows inserted, minus the rows deleted. This is
  # what makes a file the server rebuilt a measurement and not a guess.
  prev_n <- ave(vt$n, vt$chain, FUN = function(y) c(NA, utils::head(y, -1)))
  vt$diff_ok <- NA
  for (i in which(vt$change == "updated" & !is.na(prev_n))) {
    if (!isTRUE(walk$diff[wi[i]])) next
    s <- walk$geodiff[[wi[i]]]
    k <- if (is.null(s)) integer(0) else which(s$table == vt$table[i])
    delta <- if (length(k)) s$insert[k[1]] - s$delete[k[1]] else 0
    vt$diff_ok[i] <- vt$n[i] - prev_n[i] == delta
  }
  rb <- file.path(cache_dir, "rebuilt.txt")
  rebuilt <- if (file.exists(rb)) unique(readLines(rb)) else character(0)
  message(sum(!is.na(vt$diff_ok)), " geodiff versions checked against their diff (",
          sum(vt$checksum %in% rebuilt & !is.na(vt$diff_ok)), " rebuilt by the server); ",
          sum(vt$diff_ok %in% FALSE), " disagree")
  if (any(vt$diff_ok %in% FALSE)) {
    bad <- vt[vt$diff_ok %in% FALSE, c("form", "version", "n")]
    stop("Record counts disagree with their geodiff:\n",
         paste(utils::capture.output(print(utils::head(bad, 10))), collapse = "\n"),
         call. = FALSE)
  }
  saveRDS(vt, file.path(cache_dir, "versions.rds"))

  decl_of <- list()
  for (f in list.files(file.path(cache_dir, "meta"), full.names = TRUE)) {
    for (m in readRDS(f)) decl_of[[m$fingerprint]] <- m$decl
  }

  report <- list()
  for (form in forms) {
    schema <- crt_schema_get("nge", paste0("form_", form))
    # The form builder's builds, the variants named `rfp-build-*` (listed first);
    # the rest are this script's own output, so a re-run measures them again
    # rather than keeping them.
    builds <- Filter(function(v) startsWith(v$id, "rfp-build-"), schema$upstream_variants)
    if (!length(builds)) stop("form_", form, " lists no rfp-build-* variant", call. = FALSE)
    build_cols <- lapply(builds, function(b) names(fixture_decl(form, b$id)))
    listed <- vapply(builds, `[[`, "", "fingerprint")
    v <- vt[vt$form == form, ]
    rows <- lapply(unique(v$fingerprint), function(fp) {
      w <- v[v$fingerprint == fp, ]
      g <- w[w$grew, ]
      data.frame(
        form = form, fingerprint = fp, n_cols = length(decl_of[[fp]]),
        listed = fp %in% listed, grew = nrow(g) > 0,
        grew_mobile = sum(g$client == "mobile"), grew_desktop = sum(g$client != "mobile"),
        first_grew = if (nrow(g)) format(min(g$created), "%Y-%m") else NA_character_,
        years_grew = paste(sort(unique(format(g$created, "%Y"))), collapse = " "),
        first_seen = format(min(w$created), "%Y-%m"),
        n_versions = nrow(w), n_versions_grew = nrow(g),
        n_projects = length(unique(w$project)),
        n_projects_grew = length(unique(g$project)),
        non_int_pk = any(!w$int_pk),
        stringsAsFactors = FALSE
      )
    })
    r <- do.call(rbind, rows)
    if (is.null(r)) next
    # Overlap: share of a shape's columns found in the build or in a version
    # already accepted, best of them, accepting until nothing changes.
    refs <- build_cols
    r$overlap <- NA_real_
    r$accepted <- FALSE
    repeat {
      changed <- FALSE
      for (i in which(r$grew & !r$accepted)) {
        cols <- names(decl_of[[r$fingerprint[i]]])
        ov <- max(vapply(refs, function(ref) length(intersect(cols, ref)) / length(cols), 0))
        r$overlap[i] <- round(ov, 2)
        if (ov >= 0.5) {
          r$accepted[i] <- TRUE
          refs[[length(refs) + 1]] <- cols
          changed <- TRUE
        }
      }
      if (!changed) break
    }
    for (i in which(!r$grew)) {
      cols <- names(decl_of[[r$fingerprint[i]]])
      r$overlap[i] <- round(max(vapply(refs, function(ref) {
        length(intersect(cols, ref)) / max(length(cols), 1)
      }, 0)), 2)
    }
    report[[form]] <- r
  }
  report <- do.call(rbind, report)
  utils::write.csv(report, file.path(cache_dir, "shapes.csv"), row.names = FALSE)

  # Per season: how many accepted shapes took records that year.
  acc <- report[report$accepted, ]
  seasons <- do.call(rbind, lapply(forms, function(f) {
    yrs <- unlist(strsplit(acc$years_grew[acc$form == f], " "))
    data.frame(form = f, year = as.character(2023:2026),
               shapes = vapply(as.character(2023:2026), function(y) sum(yrs == y), 0L))
  }))
  utils::write.csv(seasons, file.path(cache_dir, "seasons.csv"), row.names = FALSE)

  # Everything that names a project or a deployment, for the privacy grep.
  stems <- unique(c(sub("^[^/]*/", "", vt$project), vt$project,
                    sub("[.]gpkg$", "", basename(walk$path))))
  writeLines(stems, file.path(cache_dir, "stems.txt"))

  # An id a schema already lists is kept: harvested tables carry it. Only a
  # fingerprint no schema lists is named, and a listed one the rule no longer
  # admits stops the run rather than vanish.
  key <- function(f, fp) paste(f, fp)
  published <- do.call(rbind, lapply(forms, function(form) {
    vs <- Filter(function(v) !startsWith(v$id, "rfp-build-"),
                 crt_schema_get("nge", paste0("form_", form))$upstream_variants)
    if (!length(vs)) return(NULL)
    data.frame(form = form, fingerprint = vapply(vs, `[[`, "", "fingerprint"),
               id = vapply(vs, `[[`, "", "id"), stringsAsFactors = FALSE)
  }))
  if (is.null(published)) {
    published <- data.frame(form = character(0), fingerprint = character(0), id = character(0))
  }
  admitted <- key(report$form, report$fingerprint)[report$accepted]
  gone <- published[!key(published$form, published$fingerprint) %in% admitted, ]
  if (nrow(gone)) {
    stop("Listed variants the history no longer admits: ",
         paste0("form_", gone$form, " ", gone$id, collapse = ", "), call. = FALSE)
  }

  keep <- report[report$accepted, ]
  keep <- keep[order(keep$form, keep$first_grew, keep$fingerprint, method = "radix"), ]
  keep$id <- published$id[match(key(keep$form, keep$fingerprint),
                                key(published$form, published$fingerprint))]
  for (form in unique(keep$form)) {
    k <- which(keep$form == form & !keep$listed & is.na(keep$id))
    used <- keep$id[keep$form == form & !is.na(keep$id)]
    for (i in k) {
      month <- keep$first_grew[i]
      base <- paste0("capture-", month)
      kin <- used[used == base | startsWith(used, paste0(base, "-"))]
      if (!length(kin) && sum(keep$first_grew[k] == month) == 1) {
        id <- base
      } else {
        taken <- sub(paste0("^", base, "-?"), "", kin)
        taken[taken == ""] <- "a"
        id <- paste0(base, "-", setdiff(letters, taken)[1])
      }
      keep$id[i] <- id
      used <- c(used, id)
    }
  }

  # The builds stay as the schemas list them; the measured table holds the rest.
  out <- keep[!keep$listed, ]
  for (i in seq_len(nrow(out))) {
    decl <- decl_of[[out$fingerprint[i]]]
    bad <- grepl("[,\"\r\n]", names(decl))
    if (any(bad)) stop("A column name a CSV fixture cannot hold: ", names(decl)[bad][1])
    fx <- sprintf("tests/testthat/fixtures/forms/form_%s__%s.csv", out$form[i], out$id[i])
    utils::write.csv(data.frame(name = names(decl), type = unname(decl)), fx,
                     row.names = FALSE, quote = FALSE)
  }
  measured <- data.frame(
    form = paste0("form_", out$form), id = out$id, fingerprint = out$fingerprint,
    first_seen = out$first_grew, n_versions = out$n_versions_grew,
    n_projects = out$n_projects_grew,
    # How records reached it: the field app, or only a desktop client (a
    # processed copy added to by hand).
    grew_from = c("the field app and a desktop client", "the field app",
                  "a desktop client only")[1 + (out$grew_desktop == 0) + 2 * (out$grew_mobile == 0)],
    stringsAsFactors = FALSE
  )
  utils::write.csv(measured, "data-raw/forms_variants-measured.csv", row.names = FALSE)
  message("wrote ", nrow(measured), " measured variants; shapes report at ",
          file.path(cache_dir, "shapes.csv"))
}

if (mode == "read") read_history() else write_variants()
