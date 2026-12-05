# Findings — Read form history through mm (#87)

## Issue context

**If we do it:** `data-raw/forms_read-history.R` reads Mergin Maps through [mm](https://github.com/NewGraphEnvironment/mm), a public R client for Mergin Maps, and no longer reaches into another package's internals with `:::`. **If we never do:** the script stops running when the functions it calls are removed from the package that holds them now, which follows once their callers have switched to mm.

## Problem

The script calls eight Mergin functions, each of which now has an mm counterpart. Three are internals reached with `:::`, because the exported functions did not return what the script needed:

| line | the call today does | in mm (>= 0.2.0) |
|---|---|---|
| 102-103, 131 | runs the client's Python helper for the raw version record: `user_agent`, `changes$updated[].diff`, `changesets[[path]]$summary` | `mm::mm_changeset()`: `user_agent`, `author` and `created` are attributes, and the `diff` and `geodiff` columns say which updates were pushed as a geodiff and carry that diff's summary |
| 163 | downloads a GeoPackage the server rebuilt from geodiffs, without the checksum check | `mm::mm_file_get(version =)` returns such a file for a version that changed it (mm 0.1.0) |
| 302, 304, 311, 329, 363 | workspaces, list, history, changeset, file_get | `mm::mm_workspaces()`, `mm_list()`, `mm_history()`, `mm_changeset()`, `mm_file_get()` |

Each exported call keeps its arguments; only the name changes (`<prefix>_mergin_<name>()` to `mm::mm_<name>()`).

## Proposed

- Swap the five exported calls for their mm names.
- Build the raw-record fields the script reads from `mm::mm_changeset()`'s attributes and columns, and drop the helper call and the `py_bin`/`py_script` lookups.
- Fetch rebuilt files with `mm::mm_file_get()`, keeping the script's own `PRAGMA integrity_check`, and drop the unverified download.
- Check the result against the cached history: the client string, the geodiff flags and summaries, and every rebuilt file the cache holds should come back the same. Measured on a sample when mm 0.1.0 was built, 12 of 12 rebuilt fetches returned and the client string matched the raw read.

## Errors Encountered

| Error | Resolution |
|-------|------------|

## Baseline (Phase 1, 2026-12-05)

- mm 0.2.1 installed (RemoteSha 26c7d61); `mm::mm_healthcheck()` all green, server version 2026.12.0.
- The cache, read 2026-11-16, holds 1,106 changesets in the old shape, 357 raw records, 357 agent files, 575 meta files and 274 rebuilt checksums. Its changeset, raw and agent files, `rebuilt.txt` and `walk.rds` are backed up in the session scratchpad before the new `read` rewrites them.
- `write` with the script at origin/main and the cache as read: `361 geodiff versions checked against their diff (274 rebuilt by the server); 0 disagree`, `wrote 8 measured variants`. The tree stayed clean, so the cache reproduces the committed fixtures and `forms_variants-measured.csv`.
- The cache's `files/` also holds 204 `.part-wal` and 204 `.part-shm` files. The old rebuilt-file path opened `.part` read-only, which leaves those beside it, and then renamed `.part` away. `fetch_file()` removes the pair beside a file it fetches, so a new run leaves none; the ones already there stay until removed by hand, since their files are cached and not fetched again. The 334 `.gpkg-wal`/`-shm` pairs are what `file_meta()` leaves when it opens a cached file; that is unchanged.

## Lint (Phase 3)

`lintr::lint()` with the repo's `.lintr`: 12 lints on main's copy and 6 on the rewrite, none new by linter and source line.

## mm against the cached history (Phase 2, 2026-12-05)

Produced by the session-scratchpad script `compare_mm.R` (not committed: it reads project names). It reads the backed-up `walk.rds` and `raw/`, so nothing in the cache it compares against had been rewritten.

- **Version records** (17:49 to 18:08 UTC, 19 min): `mm::mm_changeset()` against the cached raw record for the 357 form-file versions. 357 read. The client string matches on 357, and the record's time on 357. Over the 595 form paths in them, the geodiff flag matches on 595 and the per-table summary (table, insert, update, delete) on 595; 361 of those paths carry a summary. Both reads come from the same server field through the same helper call, so the time count can catch only a parse difference. The record-against-history check on all versions is Phase 4's `read`.
- **Rebuilt files** (17:49 to 18:46 UTC, 57 min): each of the 274 checksums in `rebuilt.txt` fetched again with `mm::mm_file_get(version =)` at the version the old run fetched it. 274 fetched, none refused by mm's rebuilt-file check, and 274 byte-identical (sha1) to the cached file. So the server rebuilds these files the same way each time, and the `file_meta()` fallback was not needed.

## The re-run through mm (Phase 4, 2026-12-05)

- **`read`** (18:46 to 19:46 UTC, 60 min, most of it fetching the 1,106 cached changesets again in mm's shape and 20 new ones): 22 projects, 1,126 versions, 575 distinct form files, 0 failures. Every one of the 1,126 changesets is now in mm's shape. Each record's own time equals the history's for all 1,126, not only the 357 form-file versions checked before (plan review, Assumption 1). The 20 versions created since 2026-11-16 touch no form file: the walk still has 635 form-file rows over 364 versions (595 rows over 357 versions once removals are left out), and no growth comes from those versions.
- **`write`**: `361 geodiff versions checked against their diff (274 rebuilt by the server); 0 disagree`, `wrote 8 measured variants`, the same as the baseline. The tree stays clean, so the fixtures and `forms_variants-measured.csv` are unchanged. `shapes.csv` and `seasons.csv` are byte-identical to the baseline's. On the baseline's 595 `(project, path, version, table)` keys, `versions.rds` is identical on `client`, `agent`, `diff_ok`, `grew`, `new_records`, `fingerprint` and `n`, with no new keys.
- **The new fetch path.** Every file was already cached, so `fetch_file()` had not run. One rebuilt file and one file uploaded whole were moved out of the cache and `read` was run again (19:46 to 19:47 UTC, 0 failures). Both came back byte-identical. Only the rebuilt one was appended to `rebuilt.txt`, which `write` reads as unique lines. The fetch left no `.part-wal`/`-shm`, and it cleared the stray pair the old run had left at that same `.part` path (408 stray files before, 406 after). A final `write` gave the same results as above.
- **Not exercised by data.** No form file lacks a checksum, no client string is missing, no diff lacks a summary, and every row of `vt` matches one in the walk, so those branches (the no-checksum failure, `NA`→`""`, delta 0, the `anyNA(wi)` stop) are read from the code, not measured.
- The script calls no `<prefix>_mergin_` function of the form-tooling package and uses no `:::`.

## Code-check round 4 (enumeration)

The enumeration found 87 GeoPackage versions pushed as a geodiff whose fetched bytes match their checksum. That contradicts "never match", which this branch had kept in the script header and the research note (both corrected), and mm's own `mm_file_get()` documentation ("cannot match"), filed as mm#14.
