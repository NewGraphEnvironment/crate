# Task: Read form history through mm (#87)

The script calls eight Mergin functions, each of which now has an mm counterpart. Three are internals reached with `:::`, because the exported functions did not return what the script needed:

| line | the call today does | in mm (>= 0.2.0) |
|---|---|---|
| 102-103, 131 | runs the client's Python helper for the raw version record: `user_agent`, `changes$updated[].diff`, `changesets[[path]]$summary` | `mm::mm_changeset()`: `user_agent`, `author` and `created` are attributes, and the `diff` and `geodiff` columns say which updates were pushed as a geodiff and carry that diff's summary |
| 163 | downloads a GeoPackage the server rebuilt from geodiffs, without the checksum check | `mm::mm_file_get(version =)` returns such a file for a version that changed it (mm 0.1.0) |
| 302, 304, 311, 329, 363 | workspaces, list, history, changeset, file_get | `mm::mm_workspaces()`, `mm_list()`, `mm_history()`, `mm_changeset()`, `mm_file_get()` |

Each exported call keeps its arguments; only the name changes (`<prefix>_mergin_<name>()` to `mm::mm_<name>()`).

## Context

`data-raw/forms_read-history.R` reads Mergin Maps through the form-tooling package's `<prefix>_mergin_*` functions, and reaches three of its internals with `:::` (its Python binary and helper-script lookups and its unverified download). mm, a public R client for Mergin Maps, now has a counterpart for each, and its functions will be removed once their callers have switched. If nothing changes, this script stops running then. The goal is that it reads through mm, with no `:::` and no Python helper call of its own, and still writes the same committed outputs.

What exploration found (crate at 733f871, mm origin/main v0.2.1, read 2026-12-05):

- **mm 0.2.1** (its source, `R/mm.R`):
  - `mm_changeset()` (l.1615) returns `diff` and `geodiff` columns (a tibble of `table/insert/update/delete`, or NULL when the changeset has no summary) and `user_agent`, `author` and `created` attributes. `created` is the version record's own time, parsed with `%OS`, and is NA when the server gave none.
  - `mm_file_get()` (l.2748) accepts a GeoPackage the server rebuilt from diffs. Where the server's file listing carries a checksum, it checks `integrity_check` and that each touched table holds the previous version's rows plus inserts minus deletes (`mm_rebuilt_check`, l.2850). This replaces the script's unverified `fetch_rebuilt()`.
  - `mm_workspaces()`, `mm_list()` and `mm_history()` keep their arguments and column names.
- **The installed mm is 0.0.0.9000**: `PKGSTALE mm 0.0.0.9000 -> 0.2.1`, so the build installs 0.2.1 first. The installed form-tooling package still has the three internals, so the current script can be run once as a baseline.
- **The script's own code** (639 lines):
  - The Mergin calls sit at l.102-103 (py lookups), 131 (`raw_changeset` system2), 163 (unverified download), and 302/304/311/329/363 (exported calls).
  - `raw/` JSON cache: `write` reads it for each record's time (`raw_time`, stale check l.442-452), the geodiff summary (`diff_of`, l.471-477) and the client (`agents/*.txt`).
- **The local cache** (`tools::R_user_dir("crate", "cache")/forms_history`, read 2026-11-16): 1,106 changesets (the old shape, no `diff` column), 357 raw records, 575 meta files, 1,651 files, 274 rebuilt checksums, 0 failures.

## Decided at the gate

Mechanism, decided in the plan by Claude and approved by the owner at the plan gate, 2026-12-05 (mechanism is promoted, agent-operations §4):

1. **Work in this worktree.** The `crate#87` argument names this repo. The session runs in its own worktree of crate, not the main checkout.
2. **One changeset cache, in mm's shape.** `changesets/*.rds` holds `mm_changeset()`'s output. A cached record without the `diff` column (the old shape) is fetched again, once: 1,106 calls. `raw/` and `agents/` are no longer read or written. Keeping two caches for one record would be the accretion `CLAUDE.md` warns against.
3. **A record's time is its own.** The cache keeps mm's `created` attribute, the record's own time, instead of overwriting it with the history's.
   - `read` fetches again when that time differs from the history's, and a record that still differs after the refetch is a failure.
   - This applies to every version, not only the 357 with a form file, which were the only ones checked before (plan review, Assumption 1). Phase 4's `read` measures it.
   - `write` refuses a cached record whose time is not the history's for each version holding a form file that is not removed (357), not for every version (code-check rounds 4 and 5). This replaces the `raw/` stale check, and the migration branch at l.320-326 goes.
4. **A missing client string reads as `""`.** mm returns `NA` when the server gave no `user_agent`. The script maps it to `""`, so `client_of()` still says `"other"`, as before. Today `NA` means "never read", which `write` refuses.
5. **The geodiff check reads the walk.** `walk` carries the `diff` and `geodiff` columns of each form-file row, and `write` takes the summary from there instead of from `raw/`. A diff with no summary still counts as delta 0 for a file mm passed without its rebuilt-file check (bytes that matched, or a listing with no checksum). Where the listing carries a checksum, mm refuses to fetch a *rebuilt* file whose diff has no summary, where the old path accepted it on the integrity check alone (code-check round 4): intended, and no cached diff lacks one (plan review, Gap 2).
6. **One fetch path.** The script fetches to `.part` with `mm::mm_file_get(version =, overwrite = TRUE)`.
   - If a file pushed as a geodiff has a sha1 that differs from the checksum the version's changeset records, the server rebuilt it; a file pushed whole that differs is refused (code-check round 1: mm itself checks against the file listing, which can lack a checksum). The script then runs its own `PRAGMA integrity_check` (the issue keeps it) and appends the checksum to `rebuilt.txt`, so `write`'s rebuilt count still works.
   - `fetch_rebuilt()` and the `"Checksum mismatch"` branch go.
7. **Version floor.** The script stops at load if `packageVersion("mm") < "0.2.0"` (the issue's floor), and the header says so.
8. **No release.** `data-raw/` and `research/` are not shipped, so there is no NEWS bullet and no version bump. The PR body says so.
9. **The comparison script stays in the scratchpad.** It reads project names, and crate is public. Only aggregate counts go into `findings.md`.

## Phase 1: Install and baseline

- [x] Install mm 0.2.1 (`pak::pak("NewGraphEnvironment/mm")`), report the version, and run `mm::mm_healthcheck()`
- [x] Copy `changesets/`, `raw/`, `agents/`, `rebuilt.txt` and `walk.rds` from the cache to the scratchpad, because the new `read` rewrites `changesets/`
- [x] Baseline: `Rscript data-raw/forms_read-history.R write` with the current script and cache. Expect `git status` clean for `tests/testthat/fixtures/forms/` and `data-raw/forms_variants-measured.csv`, and record its geodiff line ("N geodiff versions checked … M rebuilt; 0 disagree")

## Phase 2: Check mm against the cached history (the issue's check)

- [x] Scratch script, for each of the 357 versions in `walk.rds` holding a form file that is not removed: compare `mm::mm_changeset()` with the cached raw record. Count matches for:
  - the client string
  - the record's time
  - each form path's geodiff flag
  - each form path's per-table summary
- [x] Fetch each of the 274 rebuilt checksums again with `mm::mm_file_get(version =)` into a temp dir, and compare its sha1 with the cached file's
- [x] Record the counts in `findings.md`. Any mismatch stops the build: it goes to the owner with the cases (counts only, no project names)

## Phase 3: Rewrite the script to read through mm

- [x] `data-raw/forms_read-history.R`:
  - the five exported calls become `mm::mm_workspaces()`, `mm_list()`, `mm_history()`, `mm_changeset()` and `mm_file_get()`
  - drop `py_bin`/`py_script`, `raw_changeset()`, `diff_of()` and `fetch_rebuilt()`
  - one fetch path (decision 6)
  - the cache rules (decisions 2–5)
  - the mm floor (decision 7)
- [x] Folded from code-check round 1: `fetch_file()` refuses a file pushed whole whose bytes differ (the old path refused it; mm skips its own check where the listing has no checksum); proved with a mocked fetch, and all 274 rebuilt files' rows carry the geodiff flag
- [x] Folded from the plan review: `read` lists a form file with no checksum as a failure (mm returns NA where the old client errored), and `write` stops on a walk row it cannot match
- [x] Rewrite the header comment (l.12-34) to describe mm, its rebuilt-file check and the single cache, and remove the text about the form-tooling package's refusal
- [x] `lintr::lint("data-raw/forms_read-history.R")`: no lint the baseline file lacks (per-line comparison)

## Phase 4: Run it

- [x] Only after Phase 2's counts are in: `read`, timed with `date -u`: 0 failures, every changeset in mm's shape. Record how many form-file versions were created after 2026-11-16
- [x] `write`:
  - the fixtures and `forms_variants-measured.csv` are unchanged from the committed copies, or each difference is traced to a version created after 2026-11-16 (named by count and month, never by project)
  - the geodiff line: 0 disagree, and the checked and rebuilt counts grown from 361 and 274 by no more than the number of new form-file versions
  - the new `versions.rds`, restricted to the baseline's `(project, path, version, table)` keys, matches the backed-up baseline on `client`, `diff_ok`, `grew` and `new_records` (plan review, Acceptance 1)
- [x] `grep -c` that the script has no `<prefix>_mergin_` call of the form-tooling package and no `:::`

## Phase 5: Research note

- [x] `research/form_versions.md`:
  - the `**Verified:**` date, and `**Produced by:**` naming mm 0.2.x
  - the "Files the server rebuilt" paragraph says mm checks them (integrity and row counts against the previous version), with the re-run's numbers

## Owed at the end (reported, done after merge)

- [ ] Tell the owner that the old `raw/` and `agents/` cache directories are unused now and can be deleted by hand, and so are the 406 stray `.part-wal`/`.part-shm` files in `files/` that the old rebuilt-file path left. They sit outside the repository, so nothing in the PR removes them.

## Validation

- [x] Phase 1's baseline and Phase 4's `write` give the same committed outputs (or every difference is traced)
- [x] `/code-check branch` clean
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion, then `/gh-pr-push` (no `Bump:`, no release)
