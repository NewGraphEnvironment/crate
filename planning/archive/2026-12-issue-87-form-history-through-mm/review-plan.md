# Plan review for #87 (Plan agent, 2026-12-05, background, while Phases 1 and 3 landed)

Blockers raised: 0
Owner forks: 0

| # | finding | verdict |
|---|---|---|
| Gap 1 | The client string cannot ride on attributes through the subset and `rbind`, and `versions_table()` drops extra columns. The rewrite also dropped the `grew & is.na(client)` guard. | Already handled in the rewrite: `ua` is read before the subset, `cs$agent` is a column, and `write` matches `vt` to `walk` by key. Folded: `write` stops on an unmatched key (`anyNA(wi)`), the one way an `NA` client could reach the output now. |
| Gap 2 | `mm_rebuilt_check` refuses a rebuilt file whose diff has no changeset summary. The old path accepted it on the integrity check alone. | Confirmed (mm `R/mm.R` 2898-2901). Intended: a rebuilt file that cannot be checked against its diff is refused. No cached diff lacks a summary (399 of 399). Decision 5 now says so. |
| Gap 3 | mm returns NA for a missing checksum, and `mm_file_get` then skips verification. Every such row would share the `files/NA.gpkg` key. | Confirmed (mm `fld()`, `R/mm.R` 2782). Folded: `read` lists such a file as a failure and does not fetch it. |
| Ordering 1 | Phase 3 ran before Phase 2. Phase 2 must read the backed-up `walk.rds`, and Phase 4's `read` must wait for Phase 2. | Phase 2 reads the scratchpad copy (`compare_mm.R` takes `walk.rds` from the backup). Phase 4 now says it waits for Phase 2. |
| Ordering 2 | The baseline `versions.rds` and `shapes.csv` were not backed up. | Folded: copied to the scratchpad by 17:55 UTC, before any new `write` ran (mtime 17:48 UTC, the baseline run). |
| Assumption 1 | Decision 3 compares the record's time with the history's for all 1,106 versions, but only the 357 form-file versions were ever checked. Phase 2's time count compares mm with the same JSON field the helper returned before. | Correct on both counts. Kept on every version (a re-created project changes them all), and measured by Phase 4's `read`, whose failure list counts `changeset time` cases. If any non-form version fails only on time, the rule is narrowed to form-file versions. |
| Assumption 2 | The time parsing is equivalent on the cached data. | Agreed, no change. |
| Assumption 3 | The `NA`→`""` and no-summary parity rests on reading the code. Phase 2 cannot exercise either branch. | Agreed. Phase 2 is not cited as evidence for them. |
| Assumption 4 | The server may not rebuild files byte-for-byte the same. | If Phase 2 finds a sha1 difference, the two files are compared by `file_meta()` (fingerprint, record count, row hashes) before anything is called a mismatch. |
| Assumption 5 | The changeset checksum and the listing checksum agree, except where one is NA. | Agreed. An NA *changeset* checksum is covered by Gap 3. Corrected by code-check round 1: where the *listing* has no checksum, mm runs no check at all, so the script now refuses a file pushed whole whose bytes differ. |
| Assumption 6 | `rbind` works. | Agreed; probed too. |
| Scope | Decision 3 goes beyond the issue. The `-wal`/`-shm` cleanup is not in the plan. | Both are named in the PR body. |
| Acceptance 1 | "Unchanged, or traced to later versions" cannot fail. | Folded: Phase 4 compares the new `versions.rds`, restricted to the baseline's `(project, path, version, table)` keys, with the baseline on `client`, `diff_ok`, `grew` and `new_records`. |
| Acceptance 2 | "Counts grown" accepts any increase. | Folded: growth is bounded by the number of form-file versions created after 2026-11-16 that `read` finds. |

## Files the plan names

data-raw/forms_read-history.R
research/form_versions.md
