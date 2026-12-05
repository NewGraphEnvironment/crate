# Code-check round 3 for #87 (branch diff against origin/main)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped). Of the 25 headings under `## Rules that stand alone`, `## Security` and `## Spreadsheets and PDFs`, none read (none names a tool or shape this diff uses).
- code-check-r.md: 7 of 136 headings read in full: "Read-back shape must match write-back shape"; "`dbConnect(SQLite(), path)` CREATES the file, so a read has a write side effect"; "Copy a live SQLite database with its `-wal`"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "`nzchar(NA)` is TRUE — non-empty checks silently pass NA"; "A `data-raw/` script must load the source tree, not the installed package"; "`package_version()` errors on a pre-release version string". 129 not read.
- code-check-spatial.md: 1 of 101 headings read: "A GeoPackage is a SQLite database, and that leaks in three ways". 100 not read.
- code-check-shell.md: 0 of 77 headings read; the diff runs no shell.

mm source read at its checkout (0.2.1, 26c7d61): `mm_history`, `mm_changeset`, `mm_changes_to_tibble`, `mm_files` (how it fills a missing checksum), `mm_file_get`, `mm_rebuilt_check`, and `NEWS.md`. The session's Phase 2 comparison script was read (not run) for how it called `mm_file_get()`.

## The mechanism

All five earlier findings are one assumption: that two artifacts which usually agree are one artifact, so a sentence derived from one is true of the other. The floor comment was written from what the plan said mm 0.2.0 brought, not from mm's NEWS. The research note's "came out the same" took the re-run's counts to be the 2026-11-16 counts. The findings line took "the pair beside the file it fetches" to be "the strays". Decision 6 took the listing checksum to be the changeset checksum. The code defect in round 1 was the same assumption at runtime: the script took "bytes differ from the changeset checksum" to mean "mm's rebuilt-file check ran". mm compares against the listing's checksum and runs no check at all when that is missing.

Round 1's fix corrected the code and wrote the condition into the comment beside the guard (l.142-144). It did not reach the other places that state mm's check as unconditional. Every place in this diff that says what mm verified about a fetched file:

| place | claim | verdict |
|---|---|---|
| script l.26-30 (header) | "mm_file_get() accepts such a file only when SQLite's integrity check passes and each table ... holds the previous version's rows plus its inserts minus its deletes; this script runs the integrity check again" | unconditional; false where the listing has no checksum (finding 1) |
| script l.132-134 (fetch_file's comment) | "mm_file_get() has checked it, and SQLite's integrity check runs again here" | contradicts l.142-144 in the same function (finding 1) |
| script l.142-144 | mm "skips the check where that has no checksum" | true (mm `R/mm.R` `mm_file_get`, `if (!is.na(expected) && nzchar(expected))`) |
| script l.342-343 | an NA changeset checksum gives "nothing to verify it by" | true; it refers to the script's own comparison |
| research/form_versions.md l.74-77 | "`mm::mm_file_get()` accepts such a file only when the version's change for that path is a geodiff, SQLite's integrity check passes, and each table ...; the script runs the integrity check again" | unconditional; same as the header (finding 1) |
| task_plan.md Context, mm bullet (diff l.600) | mm "checks integrity_check and that each touched table holds ..." | unconditional, but an exploration note of what mm's code does; archived with the plan |
| task_plan.md Decision 6 | compares with the changeset's checksum; mm checks the listing's, which can lack one | true (fixed in round 2) |
| review-plan.md, Assumption 5 row | "NA is covered by Gap 3" | not true, as round 1's note said: Gap 3 covers an NA changeset checksum, not an NA listing checksum. A verdict record, so not raised as a finding |
| findings.md Phase 2 | "274 fetched, none refused by mm's rebuilt-file check" | true as worded. The comparison script suppressed mm's messages, so it never saw whether the check ran on each file. The old client refused all 274 with a checksum mismatch, which is good evidence that their listings carry a checksum |

## Findings

- **[fragile]** data-raw/forms_read-history.R:26-30, data-raw/forms_read-history.R:132-134, research/form_versions.md:74-77 — These three passages say mm checked every file the script keeps as rebuilt (integrity plus row counts against the previous version), and that the script runs the integrity check "again". `mm_file_get()` runs that check only when the listing at that version carries a checksum and the bytes differ from it. Where the listing has none, it accepts the file unchecked. The script then keeps a geodiff file on its own `PRAGMA integrity_check` alone, and checks no row counts at fetch time. l.142-144 says exactly this, so `fetch_file()` contradicts itself within twelve lines, and the header and research note repeat the version round 1 corrected. The runtime cost is small: `write`'s `diff_ok` repeats the row-count invariant for every geodiff version with a predecessor in its chain, though not for a table the diff created, which has no predecessor. The risk is the one round 1 named. A reader trusts the unconditional sentence, takes the script's own checks as redundant with mm's, and removes the guard at l.145 or the integrity check. Make the three passages conditional: mm checks a file whose listing carries a checksum, and the script refuses a differing file pushed whole and checks integrity itself on every differing file.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "One fact derived twice"

- **[security]** planning/active/review-round2.md:11 — the round-2 review records the absolute local path of the mm checkout, which carries the developer's home directory and so the machine's login name. crate is public and `planning/` is committed, so the merge publishes a local machine fact. Write it as "mm's checkout" or `mm/R/mm.R`, as this file does. It is the only such path among the lines the branch adds (grep for home-directory and scratch paths over the added lines: one hit).
  - **Rule:** none

No other defect in the script's runtime behaviour. Probed by reading: `changeset_current()` in `read` and `write` uses one predicate. `walk`'s `diff`, `geodiff` and `agent` columns are what `write` requires. `key_of()` cannot match NA, because each key is built by `paste()` of fields that are never NA. `no_sum` drops NA and empty changeset checksums before the dedup. The `rebuilt` flag's guard (`!isTRUE(r$diff)`) uses the same rule as `mm_rebuilt_check()`'s `entry_of()`. And `fetch_file()`'s `on.exit` removes `.part`, `-wal` and `-shm` on both the success and the failure path.

index, diff and changed files read from file
