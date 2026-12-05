# Code-check round 2 for #87 (branch diff against origin/main)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped). Of the 26 other headings, none read (none names a tool or shape this diff uses).
- code-check-r.md: 9 of 136 headings read in full: "Read-back shape must match write-back shape"; "A `data-raw/` script must load the source tree, not the installed package"; "`nzchar(NA)` is TRUE — non-empty checks silently pass NA"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "`paste()` with a zero-length argument returns length ONE, not zero"; "`dbConnect(SQLite(), path)` CREATES the file, so a read has a write side effect"; "Copy a live SQLite database with its `-wal`"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "A database driver's value is not a base R type — and it fails twice". 127 not read.
- code-check-spatial.md: 1 of 101 headings read: "A GeoPackage is a SQLite database, and that leaks in three ways". 100 not read.
- code-check-shell.md: 0 of 77 headings read; the diff runs no shell.

mm source read at mm's `R/mm.R` (0.2.1, 26c7d61): `mm_history`, `mm_changeset`, `mm_changes_to_tibble`, `mm_download_file`, `mm_py_run`, `mm_py_json`, `mm_files`, `mm_file_get`, `mm_rebuilt_check`, the column names of `mm_list` and `mm_workspaces`, and `NEWS.md`. Commit d3681c2 read on its own.

## Round-1 fixes

- The mm floor comment (script l.80-82) now matches mm's NEWS: the three changeset fields under 0.1.0, `MERGIN_URL` under 0.2.0.
- The new guard (l.145, `rebuilt && !isTRUE(r$diff)`) is sound. `r$diff` comes from the same record at the same `(path, version)` that `mm_rebuilt_check()` reads through `entry_of()`, with the same rule: `updated` and a non-null `diff`. So wherever the listing carries a checksum, mm accepts a mismatch only when `r$diff` is TRUE, and the guard cannot refuse a file mm accepted. It fires only where mm skipped its check (no listing checksum), or where the listing and changeset checksums differ. That second case is loud and never measured. `r$diff` is never NA (`identical(...) & vapply(...)`), and each `walk` row's version changed its path, so `mm_rebuilt_check()` never takes its file-history branch here.
- The research note's sentence now claims only the form-file counts and the variants, which findings.md's Phase 4 entry supports.
- findings.md's Baseline now says the strays already in the cache stay until removed by hand, and task_plan's owed item names the 406.

## Findings

- **[fragile]** planning/active/task_plan.md:583 — Decision 6 says "If the file's sha1 differs from the **listing** checksum, the server rebuilt it." The script compares the download with the **changeset's** checksum (`r$checksum`, data-raw/forms_read-history.R:141). mm compares it with the listing's (mm `R/mm.R` ~l.2780). That difference is the reason for round 1's guard: the guard's comment at l.142-144 says so, and Phase 3's folded item repeats it. As the decision is worded, the script's check would be the same check mm already ran, so a reader of the archived plan could take the comparison and the guard after it as redundant. Change "listing checksum" to "the checksum the version's changeset records". No runtime effect.
  - **Rule:** none

No defect in the script's runtime behaviour.

## Notes (not findings)

- **An interrupted fetch undercounts `rebuilt.txt`.** If a run dies between `file.rename()` (l.152) and the append to `rebuilt.txt` (l.154), the cached file is never fetched again and its checksum never reaches `rebuilt.txt`. That lowers only the "(N rebuilt by the server)" count in `write`'s message, not `diff_ok`. The old `fetch_rebuilt()` had the same order. Not new.
- **`ua` is never NULL on the paths that reach l.331.** `if (is.na(ua))` would error, outside `retry()`, on a cached changeset that has the `diff` and `geodiff` columns but no `user_agent` attribute. Every mm from 0.1.0 on sets that attribute, and anything older lacks the columns and is fetched again. So no reachable cache holds such a record.

index, diff and changed files read from file
