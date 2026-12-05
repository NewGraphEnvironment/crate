# Code-check round 5 for #87: the terminal enumeration of round 4's fixes (a529b47)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the opening prose of all 14 H3s under `## Mechanisms`, with "A guard's scope, escape hatches, and remedies", "One fact derived twice" and "A guard that fails toward pass" read as the rules this round applies. The 25 headings under `## Rules that stand alone`, `## Security` and `## Spreadsheets and PDFs`: none read (a529b47 changes only comments and prose, and none names a tool or shape it uses).
- code-check-r.md: 0 of 136 headings read this round; a529b47 changes no R code (round 4 read the 11 that apply to the script).
- code-check-spatial.md: 0 of 101 headings read; no code changed.
- code-check-shell.md: 0 of 77 headings read; the diff runs no shell.

Sources read: the round-4 fix diff (a529b47); the script as it stands (all of `fetch_file()`, `changeset_current()`, `versions_table()`, `read_history()`, `write_variants()` to the geodiff check); mm's `R/mm.R` at 26c7d61 (0.2.1): `mm_file_get()` roxygen and body (l.2705-2819), `mm_rebuilt_check()` (l.2821-2930), `mm_changes_to_tibble()`'s `diff` column (l.1694-1695), `mm_changeset()`'s attributes; `research/form_versions.md`; `planning/active/findings.md`; `planning/active/task_plan.md`; `review-round4.md` for its rows.

Probes (read-only, from a scratch directory; nothing in the repository or the cache was written; no project name printed), over the local cache:

| measured | value |
|---|---|
| `walk.rds` rows / (project, version) pairs | 635 / 364 |
| non-removed rows / their pairs / distinct checksums | 595 / 357 / 575 |
| versions whose only form-file rows are removals | 7 (11 removal rows; 4 of them on a path with later rows) |
| `rebuilt.txt` lines / unique | 275 / 274 |
| geodiff rows (all `updated`) / with checksum in `rebuilt.txt` / not | 361 / 274 / 87 |
| the 87: distinct checksums / each the only row carrying it / sha1 equal to checksum | 87 / 87 / 87 |
| non-geodiff rows whose checksum is in `rebuilt.txt` | 0 |
| geodiff rows with no summary | 0 |
| `versions.rds` rows / `diff_ok` not NA / rows with no match in `walk` | 595 / 361 / 0 |
| changesets cached / own `created` on or after 2026-11-17 | 1,126 / 20 |
| latest `created` in `walk.rds` | 2026-11-02 |
| what follows each geodiff version on its path (matching 87): another diff / none / removal / whole update | 23 / 41 / 19 / 4 |
| the same for the 274 rebuilt | 240 / 0 / 0 / 34 |

## 1. Every sentence a529b47 adds or changes (review-round4.md excluded: a record of the past round)

| # | where | sentence (clause) | about | settled by | verdict |
|---|---|---|---|---|---|
| 1 | script l.24-25 | the server may rebuild such a version from its base file and diffs | the server | cache: 274 geodiff files differ and passed mm's rebuilt-file check in Phase 2; 87 match | holds |
| 2 | script l.25-26 | and then the bytes it sends do not match the client's checksum | the server's bytes | 0 of the 274 cached rebuilt files has sha1 equal to its checksum | holds |
| 3 | script l.133-134 | a file pushed as a geodiff whose bytes differ is one the server rebuilt | the script's classification | l.145, l.149-150; mm `mm_rebuilt_check()` passed all 274 (findings, Phase 2) | holds |
| 4 | script l.134-135 | a file pushed whole whose bytes differ is refused | `fetch_file()` | l.149 `stop()`; mm also refuses where the listing has a checksum (mm l.2793-2806) | holds |
| 5 | script l.135-136 | mm_file_get() has checked a rebuilt file only if the listing carried a checksum | mm | mm l.2779-2780 `!is.na(expected) && nzchar(expected)` | holds |
| 6 | script l.136-137 | so the integrity check runs here either way before it is kept | `fetch_file()` | l.150-154 run before the rename at l.156 | holds |
| 7 | script l.137-138 | and its checksum is listed in `rebuilt.txt` | `fetch_file()` | l.157-158 | holds |
| 8 | findings l.51 | most of the 60 min was fetching the 1,106 cached changesets again and 20 new ones | the Phase 4 run | 1,106 old-shape at baseline; 20 changesets created on or after 2026-11-17; 1,126 now (the time share is a record) | holds |
| 9 | findings l.51 | the walk still has 635 form-file rows over 364 versions | `walk.rds` | 635 / 364 re-derived | holds |
| 10 | findings l.51 | 595 rows over 357 versions once removals are left out | `walk.rds` | 595 / 357 re-derived | holds |
| 11 | findings l.54 | every row of `vt` matches one in the walk | `write`'s `match()` at l.426 | 0 of 595 `versions.rds` rows unmatched | holds |
| 12 | findings l.54 | so the `anyNA(wi)` stop is read from the code, not measured | the branch | follows from #11 | holds |
| 13 | findings l.59 | 87 geodiff versions' fetched bytes match their checksum | the cache | 87 of 87 sha1 equal, each the only row with its checksum | holds |
| 14 | findings l.59 | the server does not rebuild every geodiff version | the server | inferred from #13: a rebuild of a client-written SQLite file landing on the client's exact bytes is not a credible alternative | holds (inference; see Notes) |
| 15 | findings l.59 | that contradicts "never match" | the old wording | the 87 | holds |
| 16 | findings l.59 | "(corrected here)" | findings.md | "never match" appears in no version of findings.md or task_plan.md (grep of a529b47^); it was corrected in the script header and the research note | **wrong** (finding 2) |
| 17 | findings l.59 | and mm's `mm_file_get()` documentation ("cannot match") | mm | mm l.2721-2722 | holds |
| 18 | findings l.59 | filed as mm#14 | GitHub | not checkable without the network, which this round may not reach | unsettled here |
| 19 | task_plan l.38 | `write` refuses a cached record whose time is not the history's for each of the 357 versions with a form file | `write_variants()` | l.411-418: `ver` is the unique (project, version, created) of non-removed rows = 357 | holds |
| 20 | task_plan l.38 | "the ones its tables are built from" | `versions_table()` | l.269 builds `seg` from removal rows before l.270 drops them; 7 versions hold only removal rows (4 of whose 11 rows split a chain with later rows), and their changesets are not checked | **wrong** (finding 1) |
| 21 | task_plan l.40 | a diff with no summary counts as delta 0 for a file mm passed without its rebuilt-file check (matched bytes, or no listing checksum) | `write` l.439-440 with mm | l.439-440 apply delta 0 to any summary-less diff; mm refuses a summary-less rebuilt file only where it checks (mm l.2876-2880), so those two are the cases that reach `write` | holds |
| 22 | task_plan l.40 | where the listing carries a checksum, mm refuses a rebuilt file whose diff has no summary | mm | mm l.2876-2880 | holds |
| 23 | task_plan l.40 | where the old path accepted it on the integrity check alone | main's `fetch_rebuilt()` | round 4 #47's reading of main | holds |
| 24 | task_plan l.40 | no cached diff lacks one | the cache | 0 of 361 | holds |
| 25 | task_plan l.42 | a geodiff file whose sha1 differs from the changeset's checksum: the server rebuilt it | as #3 | as #3 | holds |
| 26 | task_plan l.42 | a file pushed whole that differs is refused | as #4 | l.149 | holds |
| 27 | task_plan l.42 | mm itself checks against the file listing, which can lack a checksum | mm | mm l.2771, l.2779-2780 | holds |
| 28 | research l.72 | the server can rebuild a version pushed as a geodiff | as #1 | as #1 | holds |
| 29 | research l.72-74 | and then its bytes do not match: 274 of the 575 files | the cache | 274 of 575 distinct checksums in `rebuilt.txt`; 0 of 274 match | holds |
| 30 | research l.74 | all at geodiff versions | the cache | 274 of 274 among geodiff rows; 0 non-geodiff | holds |
| 31 | research l.74-75 | the other 87 geodiff versions came back with matching bytes | the cache | 87 of 87; 274 + 87 = 361 | holds |

31 checked: 28 hold, 2 are wrong (#16, #20), 1 is unsettled here (#18).

## 2. Round 4's wrong rows, as fixed

| round 4 # | now | verdict |
|---|---|---|
| #4 (script "never match") | #1, #2 | holds |
| #25 (research "never match") | #28-#31 | holds; 274 + 87 = 361 now reconciles with the 361 checked two sentences later |
| #10 (script "differs, so rebuilt") | #3, #4 | holds |
| #50 (Decision 6, same) | #25-#27 | holds |
| #40 (Decision 3 "any cached record") | #19 | holds; the purpose clause added with it (#20) is wrong in a detail |
| #47 (Decision 5 "mm refuses") | #22, #23 | holds |
| #74 ("1,126 changesets again") | #8 | holds |
| #78 ("635 rows over 357 versions") | #9, #10 | holds |
| #88 ("no walk row fails to match") | #11 | holds |
| #46 (incomplete, Decision 5 delta 0) | #21 | holds |

## 3. Sentences round 4 marked "holds", against a529b47's changed facts

Grep of the branch's added lines (review files excluded) for "never", "cannot match", "always", "rebuil", "357", "364", "any cached", "again", "walk row", "every geodiff", "all 274", "differ": no remaining "never match" or unconditional "rebuilds" outside the quotation in findings l.59. The sentences that leaned on the changed facts:

- Script l.26-29 and research l.75-79, "accepts such a file only when ...": the referent is now a rebuilt file whose bytes differ, which is what mm checks (mm l.2782-2812). Holds.
- Script l.30-32, "refuses a file pushed whole ..., runs the integrity check on every file whose bytes differ, and `write` checks every geodiff version's record count": the 87 matching files are geodiff versions with no integrity check and with a count check (361 `diff_ok` values). Holds.
- Script l.145, "Only a geodiff is rebuilt": still true; 0 non-geodiff rows in `rebuilt.txt`. Holds.
- findings Phase 4 `write` line, "(274 rebuilt by the server)": the message counts geodiff rows whose checksum is in `rebuilt.txt` (l.446), 274; consistent with "may rebuild". Holds.
- findings l.46 and l.51, and task_plan l.37 and l.56, "the 357 form-file versions": l.51 now says what 357 counts (versions with a non-removed form-file row), so these read consistently within findings.md; see Notes for task_plan l.56.

No sentence round 4 marked "holds" was made wrong by a529b47.

No runtime defect: a529b47 changes only comment lines in the script (two hunks, l.24-26 and l.133-138), and the code those comments describe is unchanged since round 4, which probed it.

## Findings

- **[fragile]** planning/active/task_plan.md:38 (Decision 3) — The clause a529b47 added, "for each of the 357 versions with a form file, the ones its tables are built from", names the wrong set as the tables' source. `versions_table()` builds `seg` from the walk's removal rows (l.269) and only then drops rows with no fingerprint (l.270), so the tables are also built from the removal rows of the 7 versions that hold nothing but removals (11 rows, 4 of them on a path with later rows, so they split a chain). `write` does not check those 7 versions' changeset times. This is the same two-sets mechanism round 4 found in findings l.51 (364 versions against 357), restated in the clause that fixed Decision 3. No runtime effect: `write` reads the removal itself from `walk.rds`, never from the changeset, so the unchecked 7 change nothing it computes. Say "the versions whose form files its tables read", or drop the clause.
  - **Rule:** code-check.md "One fact derived twice"

- **[fragile]** planning/active/findings.md:59 — "That contradicts "never match" (corrected here)". "Never match" was never in findings.md or task_plan.md (none in a529b47^); it was corrected in the script header and `research/form_versions.md`. A reader who looks for the correction in this file finds none. Say "(corrected in the script header and the research note)".
  - **Rule:** none

## Notes (not findings)

- **mm#14 is unverified this round.** The brief bars the network. One call settles it before the merge: `gh issue view 14 --repo NewGraphEnvironment/mm --json title,state`, and its title should be about `mm_file_get()`'s "cannot match".
- **#14's inference is sound but has an alternative.** "The server does not rebuild every geodiff version" infers provenance from matching bytes. The cache does not say why those 87 were served as pushed: 41 are the last version of their path and 19 precede a removal, but 23 precede another diff, and none of the 274 rebuilt is a path's last version. The research note states only what was measured ("came back with matching bytes"), which is the safer form if this sentence is ever carried out of findings.md.
- **Outside the enumerated set, same shape:** task_plan.md l.21 (exploration notes) says "`mm_file_get()` accepts a GeoPackage the server rebuilt from diffs. It checks `integrity_check` and ..." unconditionally; mm checks only where the listing carries a checksum. And task_plan.md l.56 says "the 357 form-file versions in `walk.rds`", where `walk.rds` holds rows for 364 versions and 357 is the non-removed subset. Neither was enumerated by round 4 or changed by a529b47; both are planning text that the archive will keep.

index, diff and changed files read from file

## Fixes after this round, checked by the session (the enumeration's last step)

Both findings were inside round 4's fixes, so each sentence was cut back to what its source settles rather than reworded again. The two notes of the same shape were fixed as well. Each edit is checked against its source:

| edit | settled by | verdict |
|---|---|---|
| task_plan Decision 3: `write` checks the time "for each version holding a form file that is not removed (357), not for every version" | the script's `write` builds `ver` from `got`, the walk's non-removed rows; 357 measured (round 5, task 1) | holds |
| task_plan l.21: mm checks integrity and row counts "where the server's file listing carries a checksum" | mm `R/mm.R` 2779-2780, the checksum gate around the rebuilt-file check | holds |
| task_plan l.56: "the 357 versions in `walk.rds` holding a form file that is not removed" | the comparison script read `unique(project, version)` of the non-removed rows: 357 | holds |
| findings: "never match" was kept in the script header and the research note, both corrected; the inference that the server does not rebuild every geodiff version is cut | rounds 4 and 5: the phrase was in those two places until a529b47 | holds |
| "filed as mm#14" (round 5's one unsettled row) | `gh issue view 14 --repo NewGraphEnvironment/mm`: open, titled for this documentation fix | holds |
