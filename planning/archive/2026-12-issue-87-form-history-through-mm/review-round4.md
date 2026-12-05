# Code-check round 4 for #87 (branch diff against origin/main): the enumeration

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows and `<!-- evidence -->` blocks skipped). The 25 headings under `## Rules that stand alone`, `## Security` and `## Spreadsheets and PDFs`: none read (none names a tool or shape this diff uses).
- code-check-r.md: 11 of 136 headings read in full: "Read-back shape must match write-back shape"; "`dbConnect(SQLite(), path)` CREATES the file, so a read has a write side effect"; "Copy a live SQLite database with its `-wal`"; "`nzchar(NA)` is TRUE — non-empty checks silently pass NA"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "`paste()` with a zero-length argument returns length ONE, not zero"; "A `data-raw/` script must load the source tree, not the installed package"; "`package_version()` errors on a pre-release version string"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "`identical()` on two reader results tests the reader, not the file"; "`on.exit()` at a script's top level never fires". 125 not read.
- code-check-spatial.md: 1 of 101 headings read: "A GeoPackage is a SQLite database, and that leaks in three ways". 100 not read.
- code-check-shell.md: 0 of 77 headings read; the diff runs no shell.

Sources read: mm's `R/mm.R` at its checkout (0.2.1, 26c7d61, the same SHA as the installed copy's `RemoteSha`): `mm_history`, `mm_changeset`, `mm_changes_to_tibble`, `mm_files`, `mm_file_get`, `mm_rebuilt_check`, `mm_check_auth`; mm's `NEWS.md`; the `changeset` subcommand of mm's bundled helper and of the form-tooling package's helper; main's copy of the script; issue #87's body; `.Rbuildignore`.

Probes (read-only; nothing in the repository or the cache was written): counts over the local cache (`changesets/`, `raw/`, `agents/`, `meta/`, `files/`, `rebuilt.txt`, `walk.rds`, `versions.rds`, `failures.txt`), with project names never printed; sha1 of the cached files named in `rebuilt.txt` and of the cached geodiff files not named there; `lintr::lint()` on main's copy and on the branch file. Results used below:

| measured | value |
|---|---|
| changesets cached / in the old shape / record time NA | 1,126 / 0 / 0 |
| changesets whose own time is on or after 2026-11-17 | 20 |
| `raw/`, `agents/`, `meta/` files | 357, 357, 575 |
| `rebuilt.txt` lines / unique | 275 / 274 |
| `walk.rds` rows / (project, version) pairs / projects / paths | 635 / 364 / 12 / 141 |
| non-removed walk rows / their (project, version) pairs / distinct checksums | 595 / 357 / 575 |
| geodiff rows (`updated` and `diff`) / with a summary / checksum in `rebuilt.txt` | 361 / 361 / 274 |
| geodiff rows whose checksum is not in `rebuilt.txt` | 87, each the only row carrying its checksum |
| of those 87 cached files, sha1 equal to the changeset checksum | 87 |
| of the 274 rebuilt cached files, sha1 equal to the checksum | 0 |
| non-geodiff rows whose checksum is in `rebuilt.txt` | 0 |
| latest `created` in `walk.rds` | 2026-11-02 |
| `versions.rds` rows / unique (project, path, version, table) keys | 595 / 595 |
| walk rows with an NA or empty `agent`; NA or empty checksum | 0; 0 |
| `files/`: `.part-wal` / `.part-shm` / `.gpkg-wal` pairs / `.part` | 203 / 203 / 332 / 0 (every `.part-wal` 0 bytes) |
| `failures.txt` lines | 0 |
| lints: main's copy / branch file (in the repo, with `.lintr`) | 12 / 6, none new by linter and line |

## The enumeration

Taken from the diff's `+` lines: (a) every comment sentence the branch added or changed in the script, (b) every sentence on a `+` line of the research note, (c) the claims in task_plan.md's "Decided at the gate", (d) findings.md's sections dated 2026-12-05 (Baseline, Lint, mm against the cached history, The re-run through mm). 89 sentences or clauses checked. "Record" means a measurement findings.md records that no artifact I can read re-derives (it needs the network or another session's scratchpad); a record consistent with every count above is marked holds.

### (a) Script comments (21)

| # | where | claim | settled by | verdict |
|---|---|---|---|---|
| 1 | l.12-14 | needs mm (>= 0.2.0), its Python stack, `MERGIN_USERNAME`+`MERGIN_PASSWORD` or `MERGIN_AUTH`, RSQLite | mm `mm_check_auth()`; l.85 | holds |
| 2 | l.19-22 | `read` walks every version of every project the account sees, keeps form GeoPackages, fetches each distinct file once | script l.296-358 | holds |
| 3 | l.22-24 | a changeset says the client and, for a geodiff, the per-table rows | mm `mm_changeset()`, `mm_changes_to_tibble()`; 361 of 361 diffs carry a summary | holds |
| 4 | l.24-26 | the server's bytes for a geodiff version "never match" the pushing client's checksum | cache: 87 of 361 geodiff files match | **wrong** (finding 1) |
| 5 | l.26-30 | with a listing checksum mm accepts such a file only on integrity + row counts; with none, mm checks nothing | mm `mm_file_get()` (`!is.na(expected) && nzchar(expected)`), `mm_rebuilt_check()` | holds |
| 6 | l.30-33 | the script refuses a differing file pushed whole, integrity-checks every differing file, and `write` checks every geodiff version's count | script l.148-153, l.435-441; 361 geodiff rows, 361 checked | holds |
| 7 | l.33-36 | cached under `cache_dir`, outside the repository; a re-run fetches only what is missing | l.100-103, l.357 | holds |
| 8 | l.82-84 | changesets carry client, flag, summary from 0.1.0; from 0.2.0 the helper asks `MERGIN_URL`'s server | mm `NEWS.md` 0.1.0, 0.2.0 | holds |
| 9 | l.132-134 | fetched beside the cache path, moved in only once checked | l.140-155 | holds |
| 10 | l.134-135 | a file whose bytes differ from the client's checksum "is one the server rebuilt" | l.148 refuses exactly the case where it is not | **wrong** (finding 2) |
| 11 | l.135-138 | mm checked it only if the listing had a checksum; the integrity check runs here either way; listed in `rebuilt.txt` | mm `mm_file_get()`; l.149-158 | holds |
| 12 | l.141 | opening a WAL-mode file creates `-wal` and `-shm` | SQLite; the 203 stray pairs | holds |
| 13 | l.145 | only a geodiff is rebuilt | mm `mm_file_get()` roxygen; 0 non-geodiff rows in `rebuilt.txt` | holds |
| 14 | l.145-147 | mm verifies against the listing and skips where it has none, so a differing file pushed whole is refused here | mm `mm_file_get()`; l.148 | holds |
| 15 | l.220-221 | cached by project name and version; a re-created project reuses the name | l.311 | holds |
| 16 | l.222-224 | the cache keeps the record's own time; a mismatch is fetched again (`read`) or refused (`write`) | l.314-324, l.411-418 | holds |
| 17 | l.224-225 | an old-shape record is also fetched again or refused | l.231 | holds |
| 18 | l.327-329 | the client is read before the subset; none reads as "", which `client_of()` calls "other" | l.330-334, l.377-382 | holds |
| 19 | l.345-346 | cached by checksum; mm gives NA where the server sent none | mm `fld()`; l.347-349 | holds |
| 20 | l.403-404 | a version without a read file drops out silently | `versions_table()` l.254, l.269 | holds |
| 21 | l.409 | each version's changeset is the history's, by its time | l.410-418 | holds |

### (b) Research note (10)

| # | where | claim | settled by | verdict |
|---|---|---|---|---|
| 22 | l.3-4 | Verified 2026-12-05; #87 "read through mm"; produced with mm 0.2.1 | installed mm 0.2.1 at 26c7d61; #87's title | holds |
| 23 | l.46 | re-read: 22 projects, 1,126 versions | 1,126 changesets; 22 is a record | holds |
| 24 | l.46-48 | the 20 versions added since touch no form file, so every form-file count and variant came out the same | 20 changesets after 2026-11-17; latest walk `created` 2026-11-02; 595 keys, none new | holds |
| 25 | l.72-74 | a geodiff version's bytes "never match" the client's checksum: 274 of the 575 files | cache: 87 geodiff files match | **wrong** (finding 1) |
| 26 | l.74-75 | the listing carried a checksum for all 274; the first read's client refused each on it | accepted tradeoff in the brief | holds |
| 27 | l.75-78 | mm accepts such a file only when geodiff + integrity + row counts; with no listing checksum, nothing | mm `mm_file_get()`, `mm_rebuilt_check()` | holds |
| 28 | l.78-79 | so the script refuses a differing file uploaded whole and integrity-checks every differing file | l.148-153 | holds |
| 29 | l.80 | no file uploaded whole failed the checksum | 0 non-geodiff rows in `rebuilt.txt` | holds |
| 30 | l.80-81 | fetched again through mm, all 274 byte-identical | findings.md Phase 2 (record) | holds |
| 31 | l.104-105 | re-running needs mm (>= 0.2.0), its Python stack, credentials | l.85, mm `mm_check_auth()` | holds |

### (c) task_plan.md, "Decided at the gate" (25)

| # | decision | claim | settled by | verdict |
|---|---|---|---|---|
| 32 | intro | approved at the plan gate, 2026-12-05 | progress.md (record) | holds |
| 33 | 1 | the session runs in its own worktree | the checkout is a worktree | holds |
| 34 | 2 | `changesets/*.rds` holds `mm_changeset()`'s output | l.315, l.325 | holds |
| 35 | 2 | an old-shape record is fetched again once: 1,106 calls | Baseline: 1,106 old-shape | holds |
| 36 | 2 | `raw/` and `agents/` are no longer read or written | grep of the script | holds |
| 37 | 3 | the cache keeps mm's `created` instead of the history's | l.325; main's overwrite removed | holds |
| 38 | 3 | `read` fetches again on a mismatch; still differing is a failure | l.314-324 | holds |
| 39 | 3 | applies to every version; Phase 4 measures it | loop over `h$version`; 1,126 changesets, 0 failures | holds |
| 40 | 3 | "`write` refuses **any** cached record whose time is not the history's" | l.405-418 check only versions with a non-removed form file (357 of 1,126) | **wrong** (finding 3) |
| 41 | 3 | replaces the `raw/` stale check; the migration branch at l.320-326 goes | main's script l.320-326 | holds |
| 42 | 4 | mm returns NA when the server gave no `user_agent` | mm `mm_changeset()` `scalar()` | holds |
| 43 | 4 | mapped to "", so `client_of()` says "other", as before | l.334; main wrote "" for a NULL `user_agent` | holds |
| 44 | 4 | on main NA meant "never read", which `write` refused | main: `no_raw` stop, and `grew & is.na(client)` stop | holds |
| 45 | 5 | `walk` carries `diff` and `geodiff`; `write` reads the summary there | l.436-439 | holds |
| 46 | 5 | a diff with no summary counts as delta 0 "for a file whose bytes matched" | l.438-439 apply delta 0 to any such diff, including a differing file mm never checked | incomplete (finding 3) |
| 47 | 5 | "mm refuses to fetch a rebuilt file whose diff has no summary, where the old path accepted it on the integrity check alone" | mm refuses only where the listing has a checksum; with none, the script keeps it on its integrity check alone, as the old path did | **wrong** (finding 3) |
| 48 | 5 | no cached diff lacks a summary | 361 of 361 form-path diffs; 399 of 399 recorded | holds |
| 49 | 6 | fetches to `.part` with `mm_file_get(version =, overwrite = TRUE)` | l.143 | holds |
| 50 | 6 | "If the file's sha1 differs from the changeset's checksum, the server rebuilt it" | l.148 refuses a differing file pushed whole | **wrong** (finding 2) |
| 51 | 6 | mm checks against the listing, which can lack one; round 1 added the refusal | mm `mm_file_get()`; l.148 | holds |
| 52 | 6 | the script runs its own integrity check (the issue keeps it) and appends to `rebuilt.txt` | #87 "keeping the script's own `PRAGMA integrity_check`"; l.149-158 | holds |
| 53 | 6 | `fetch_rebuilt()` and the "Checksum mismatch" branch go | the diff | holds |
| 54 | 7 | stops at load below mm 0.2.0, the issue's floor, and the header says so | l.85-88, l.12; #87's table | holds |
| 55 | 8 | `data-raw/` and `research/` are not shipped | `.Rbuildignore` `^data-raw$`, `^research$` | holds |
| 56 | 9 | the comparison script stays in the scratchpad; aggregates only in findings.md | findings.md (record) | holds |

### (d) findings.md, sections dated 2026-12-05 (33)

| # | section | claim | settled by | verdict |
|---|---|---|---|---|
| 57 | Baseline | mm 0.2.1 installed, `RemoteSha` 26c7d61 | installed DESCRIPTION | holds |
| 58 | Baseline | healthcheck green, server 2026.12.0 | record | holds |
| 59 | Baseline | the 2026-11-16 cache: 1,106 old changesets, 357 raw, 357 agent, 575 meta, 274 rebuilt | 357, 357, 575, 274 unique now | holds |
| 60 | Baseline | records backed up in the scratchpad | record | holds |
| 61 | Baseline | main's `write`: 361 / 274 / 0 disagree, 8 variants, tree clean | record | holds |
| 62 | Baseline | 204 `.part-wal` and 204 `.part-shm` | 203 + 203 after one pair cleared | holds |
| 63 | Baseline | the old path opened `.part` read-only and renamed it away, leaving them | main's `fetch_rebuilt()` unlinks only `tmp` | holds |
| 64 | Baseline | `fetch_file()` removes the pair beside what it fetches; the old strays stay | l.142 | holds |
| 65 | Baseline | 334 `.gpkg-wal`/`-shm` pairs from `file_meta()`; unchanged | 1,651 files at exploration = 575 + 408 + 668; 332 now, after two files were moved out | holds |
| 66 | Lint | 12 lints on main's copy, 6 on the rewrite, none new | reproduced | holds |
| 67 | Phase 2 | `compare_mm.R` read the backups | record | holds |
| 68 | Phase 2 | 357 records read; client 357, time 357 | record | holds |
| 69 | Phase 2 | 595 form paths; flag and summary match on 595; 361 carry a summary | 595 non-removed rows over 357 versions; 361 summaries | holds |
| 70 | Phase 2 | both reads come from the same server field through the same helper call | both helpers' `changeset` dump `project_version_info()` identically | holds |
| 71 | Phase 2 | 274 refetched, none refused, 274 byte-identical | record; 0 of 274 cached files match their checksum | holds |
| 72 | Phase 2 | the server rebuilds these the same way each time; no `file_meta()` fallback needed | #71 | holds |
| 73 | Phase 4 | `read`: 22 projects, 1,126 versions, 575 files, 0 failures | 1,126; 575; `failures.txt` empty; 22 a record | holds |
| 74 | Phase 4 | "most of it fetching the 1,126 changesets **again**" | 1,106 were fetched again; the 20 newer ones for the first time | **wrong** in a detail (finding 4) |
| 75 | Phase 4 | every changeset now in mm's shape | 0 old-shape | holds |
| 76 | Phase 4 | every record's time equals the history's, all 1,126 | l.320-323 with 0 failures | holds |
| 77 | Phase 4 | the 20 newer versions touch no form file | latest walk `created` 2026-11-02 | holds |
| 78 | Phase 4 | "the walk still has 635 form-file rows over **357** versions" | 635 rows span 364 versions; 357 is the count for the 595 non-removed rows | **wrong** (finding 4) |
| 79 | Phase 4 | `write`: same geodiff line and variants; tree clean | record | holds |
| 80 | Phase 4 | `shapes.csv`, `seasons.csv` byte-identical | record | holds |
| 81 | Phase 4 | `versions.rds` identical on the baseline's 595 keys, no new keys | 595 rows, 595 unique keys | holds |
| 82 | Phase 4 | every file was cached, so `fetch_file()` had not run | `rebuilt.txt` gained one line, from the forced refetch | holds |
| 83 | Phase 4 | one rebuilt and one whole file refetched, 0 failures, byte-identical | record | holds |
| 84 | Phase 4 | only the rebuilt one was appended; `write` reads unique lines | 275 lines, 274 unique; l.443 | holds |
| 85 | Phase 4 | no new `.part-wal`/`-shm`; one stray pair cleared, 408 to 406 | 406 now | holds |
| 86 | Phase 4 | a final `write` gave the same results | record | holds |
| 87 | Phase 4 | no form file lacks a checksum, no client string is missing, no diff lacks a summary | 0; 0; 361 of 361 | holds |
| 88 | Phase 4 | "no **walk row** fails to match `vt`", the branch being the `anyNA(wi)` stop | `anyNA(wi)` (l.425-426) matches each `vt` row into `walk`; 40 removed walk rows have no `vt` row by design | **wrong** (finding 4) |
| 89 | Phase 4 | the script calls no `<prefix>_mergin_` function and uses no `:::` | grep: 0 hits | holds |

89 checked: 79 hold, 1 is incomplete (#46, part of finding 3), and 9 are wrong (#4, #10, #25, #40, #47, #50, #74, #78, #88). #4 and #25 are one claim in two files, as are #10 and #50, so the 9 make four findings.

## Findings

- **[fragile]** data-raw/forms_read-history.R:24-26 and research/form_versions.md:72-74 — Both say the server's bytes for a geodiff version "never match" the checksum the pushing client computed. The cache says otherwise. Of the 361 geodiff form-file rows, 274 have their checksum in `rebuilt.txt`. The other 87 do not: each is the only row carrying its checksum, and each cached file's sha1 equals that checksum. So for 87 geodiff versions the server sent bytes that match. The research note pairs "never match" with "274 of the 575 files", and the next sentence says "every geodiff version with a predecessor (361)", so a reader is left to reconcile 274 with 361 on a false premise. A reader who trusts "never" could write a check that every geodiff version appears in `rebuilt.txt`, and it would fire on 87 healthy rows. Nothing in the script depends on "never": `rebuilt` is measured per file, so there is no runtime effect. The sentence predates this branch, but this branch rewrote both lines. Say "may not match", and in the research note "274 of the 361 geodiff versions' files; the other 87 came back matching their checksum". mm's own roxygen for `mm_file_get()` says the bytes "cannot match". mm is first-party, so that sentence wants the same correction there, in an mm issue.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile]** data-raw/forms_read-history.R:134-135 and planning/active/task_plan.md:42 (Decision 6) — Both say a file whose bytes differ from the changeset's checksum *is* one the server rebuilt. Thirteen lines later, l.148 refuses exactly the case where it is not: a file pushed whole whose bytes differ. The decision's own parenthetical names that refusal, so the sentence and its parenthetical disagree. This is round 1's runtime defect stated as a definition, the inference "differs, so rebuilt". A reader who takes the definition at its word reads l.148's guard as unreachable. Say "a differing file is either rebuilt from geodiffs, if its change was a diff, or refused".
  - **Rule:** code-check.md "A guard that fails toward pass" (a comment stating a property is an unexecuted claim)

- **[fragile]** planning/active/task_plan.md:38 and :40 (Decisions 3 and 5) — Two more unconditional sentences, the round-3 mechanism again, in the section the brief named.
  - Decision 3: "`write` refuses any cached record whose time is not the history's." `write` checks only the changesets of versions with a non-removed form-file row (l.405-418), which is 357 of the 1,126 cached.
  - Decision 5: "mm refuses to fetch a rebuilt file whose diff has no summary, where the old path accepted it on the integrity check alone." mm refuses only where the version's listing carries a checksum. Where it carries none, mm runs no check, and the script keeps the file on its integrity check alone, exactly as the old path did.
  - Decision 5's "delta 0 for a file whose bytes matched" is incomplete in the same way. The 87 matching geodiff files make it reachable, but l.438-439 also apply delta 0 to a differing file mm never checked.

  No runtime effect: a wrong delta 0 makes `diff_ok` FALSE and `write` stops loudly. But these decisions are archived as the plan's record. Make each conditional: "for the versions `write` reads", and "where the listing carries a checksum".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile]** planning/active/findings.md:51 and :54 — Three recorded statements that the cache contradicts:
  - "635 form-file rows over 357 versions": the 635 rows span 364 versions. 357 is the version count for the 595 non-removed rows. The two counts come from different sets.
  - "fetching the 1,126 changesets again": 1,106 were fetched again. The 20 created after the first read were fetched for the first time.
  - "no walk row fails to match `vt`": the `anyNA(wi)` stop matches each `vt` row into `walk`, not the reverse. The 40 removed walk rows have no `vt` row, by design.

  None changes a conclusion. findings.md is the measurement record the archive README will index, so its counts should name the set they count.
  - **Rule:** code-check.md "One fact derived twice"

No runtime defect found in the script. Probed by reading: every path through `fetch_file()` either renames a checked `.part` or unlinks it with its `-wal`/`-shm`. An error inside the integrity check leaves the connection open until garbage collection, but the file is unlinked and `retry()` refetches it, as on main. `paste("no checksum", ...)[no_sum]` on a zero-row `got` gives `character(0)`, because indexing by `logical(0)` drops the one phantom element `paste()` makes. `changeset_current()` uses one predicate in `read` and `write`. `key_of()` builds keys from fields that are never NA.

## Notes (not findings)

- **A stale `-wal` beside `.part`.** If a `-wal` from an earlier run sat beside `.part`, l.150's read-only open would replay it, and the integrity check would read a view that differs from the bytes kept (code-check-r.md, "Copy a live SQLite database with its `-wal`"). The 203 strays the old run left are all 0 bytes, and they sit beside checksums that are already cached, so none is ever met. A new run leaves none (l.142).

index, diff and changed files read from file
