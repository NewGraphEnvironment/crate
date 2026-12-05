# Code-check round 1 for #87 (branch diff against origin/main)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped). Of the 26 other headings, none read (none names a tool or shape this diff uses).
- code-check-r.md: 8 of 136 headings read in full: "Read-back shape must match write-back shape"; "A `data-raw/` script must load the source tree, not the installed package"; "`nzchar(NA)` is TRUE — non-empty checks silently pass NA"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "`paste()` with a zero-length argument returns length ONE, not zero"; "`dbConnect(SQLite(), path)` CREATES the file, so a read has a write side effect"; "Copy a live SQLite database with its `-wal`"; "`on.exit()` at a script's top level never fires". 128 not read.
- code-check-spatial.md: 3 of 101 headings read: "A GeoPackage is a SQLite database, and that leaks in three ways"; "Restoring a GeoPackage from a copy: refuse sidecars before the first read, delete them before the copy-back"; "The same leak reaches R and OGR SQL, and a GeoPackage's bytes are not its content". 98 not read.
- code-check-shell.md: 0 of 77 headings read; the diff runs no shell.

Probes (read-only, scratch dir): `rbind` of `mm:::mm_changes_to_tibble()` results with and without a geodiff summary, in both orders, keeps the `geodiff` list column and the added `created` column intact. mm source read at `R/mm.R` (0.2.1): `mm_history`, `mm_changeset`, `mm_changes_to_tibble`, `mm_files`, `mm_file_get`, `mm_rebuilt_check`, and mm's `NEWS.md`.

## Findings

No defect in the script's runtime behaviour. Three claims the code or the recorded measurements do not support:

- **[fragile]** data-raw/forms_read-history.R:80-81 — the comment justifying the floor says 0.2.0 is "the first mm whose changesets carry the client, the geodiff flag and its summary". mm's `NEWS.md` lists all three under 0.1.0 ("Since the first development version (#2): `mm_changeset()` keeps three fields ... Two new columns say which updates were pushed as a geodiff"); 0.2.0 only made the helper use `MERGIN_URL`. The floor is still right, so nothing breaks today. But half of its stated reason is false, and someone who checks it against NEWS could lower the floor to 0.1.0 and lose the `MERGIN_URL` fix, which is the half that is true.
  - **Rule:** none

- **[fragile]** research/form_versions.md:46-49 — "Read again through mm on 2026-12-05 (#87): 22 projects and 1,126 versions ... and everything below came out the same." The first bullet below it reads "21 projects, 1,106 versions", which is the 2026-11-16 count, not the re-run's. So the sentence contradicts the bullet it introduces. findings.md's Phase 4 entry supports the narrower claim: the form-file counts, the fixtures, `shapes.csv` and `seasons.csv` were unchanged. Say that, for example "every form-file count below came out the same".
  - **Rule:** none

- **[fragile]** planning/active/findings.md:36 — after counting the 204 + 204 stray `.part-wal`/`.part-shm` files, the Baseline section says "`fetch_file()` now removes them." `fetch_file()` removes only the pair beside the `.part` it is fetching. Every one of those checksums is already cached and is never fetched again, so the strays stay. The file's own Phase 4 entry measures this: 408 before, 406 after one forced refetch. The "Owed at the end" list in task_plan.md names only `raw/` and `agents/` for hand deletion, so as written nobody is told the remaining 406 strays need removing by hand.
  - **Rule:** none

## Notes (not findings)

- **A path where the integrity check is the only check.** data-raw/forms_read-history.R:139-146. `mm_file_get()` checks the download against the *listing's* checksum and skips every check when that checksum is NA or empty (mm `R/mm.R` ~l.2782). The script compares against the *changeset's* checksum. If the listing has no checksum but the changeset has one, a mismatching file is classed "rebuilt" and accepted on `PRAGMA integrity_check` alone, even if it was uploaded whole. That covers a truncated download that still opens. The plan review's Assumption 5 counts this as "covered by Gap 3", but Gap 3 only handles an NA *changeset* checksum. This is not a regression: the old path accepted such a file with no check at all, and no NA checksum occurs in the measured data. The old script refused "checksum mismatch on a file pushed whole" itself; restoring that costs one line: `if (rebuilt && !isTRUE(r$diff)) stop(...)`. The header (l.26-29) and the research note (l.73-75) say mm accepts a rebuilt file "only when" both checks pass, which is true except in this case.
- **Both times NA reads as a match** (not new in this diff). `same_time()` returns TRUE when both sides are NA, because `identical(NA_character_, NA_character_)`. So `changeset_current()` would pass a record whose time is NA against a history time that is also NA. That needs the server to omit or reformat the time in both endpoints at once. A one-sided change fails loudly as `changeset time`.
- **Private-package reference.** planning/active/findings.md:55 names the form-tooling package's function prefix, which every other added line writes as `<prefix>`. It is not a new disclosure: main's script called those functions by name, and the repo's CLAUDE.md names the package. It is still inconsistent with how the rest of the diff writes it.

index, diff and changed files read from file
