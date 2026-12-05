## Outcome

`data-raw/forms_read-history.R` now reads Mergin Maps through mm (>= 0.2.0). It no longer calls the form-tooling package or reaches its internals with `:::`.
- **The five Mergin calls** are now `mm_workspaces()`, `mm_list()`, `mm_history()`, `mm_changeset()` and `mm_file_get()`.
- **One cache.** mm's changesets carry the client that pushed each version and each geodiff's flag and summary, so the raw-record and agent caches went. The changeset cache is now in mm's shape. Each record keeps its own time, and a record is fetched again when it is in the old shape or its time is not the history's.
- **One fetch path.** Every file goes through `mm_file_get()`. A file whose bytes differ from its changeset's checksum is kept only if it was pushed as a geodiff and passes the script's own integrity check.

What was learned:
- mm runs its rebuilt-file check only where the server's file listing carries a checksum. Code-check round 1 found this, and the script now refuses a file pushed whole whose bytes differ, as the old path did.
- The server does not always rebuild a geodiff version: 87 of 361 came back with the pushing client's bytes. That corrected "never match" in the script, the research note (`research/form_versions.md`) and, by mm#14, mm's documentation.

## Measurement

All on 2026-12-05, against the local cache read on 2026-11-16:

- **Baseline.** `write` with main's script reproduced the committed fixtures and `forms_variants-measured.csv`: 361 geodiff versions checked, 274 rebuilt, 0 disagree, 8 measured variants.
- **mm against the cached history.** `mm_changeset()` matched the cached raw record on all 357 form-file versions (client string and time) and on all 595 form paths (geodiff flag and per-table summary; 361 carry one). This took 19 min.
- **Rebuilt files.** All 274 rebuilt files, fetched again through `mm_file_get()`, came back byte-identical to the first fetch. This took 57 min.
- **Re-run through mm.** `read` took 60 min and found 22 projects, 1,126 versions and 0 failures; every record's time equals the history's. The 20 versions added since touch no form file. `write` gave the same outputs: the tree stayed clean, `shapes.csv` and `seasons.csv` were byte-identical, and `versions.rds` was identical on all 595 baseline keys (client, diff_ok, grew, new_records, fingerprint, n).
- **The new fetch path.** One rebuilt file and one file pushed whole were removed from the cache and fetched again: both byte-identical, only the rebuilt one listed, and no `.part-wal`/`-shm` left behind.
- **Review.** `/code-check branch` ran five rounds and ended on an enumeration (`review-verdict.md`). Round 3 caught a local path in a round file; it was folded into its commit before any push.

## Owed

- Tell the owner that the old `raw/` and `agents/` cache directories are unused now and can be deleted by hand, and so are the 406 stray `.part-wal`/`.part-shm` files in `files/` that the old rebuilt-file path left. They sit outside the repository, so nothing in the PR removes them.

Closed by: the pull request for branch 87-read-form-history-through-mm
