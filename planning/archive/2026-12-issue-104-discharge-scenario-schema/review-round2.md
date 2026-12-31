## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: 6 headings read ("`expect_false(identical(x, y))` cannot fail when the two are different types"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "Tests that silently do not run"; "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "testthat counts an uncaught error under `error`, not `failed`"); 136 not read.
- `code-check-shell.md`: none read, 79 not read: the diff holds no shell.
- `code-check-spatial.md`: 3 headings read ("FWA lookup area follows watershed codes, so side channels get the river's"; "FWA main flow is not edge type 1000 alone"; "A relation between FWA watershed codes is not a place"); 100 not read.
- `code-check.md`: 18 headings read, 21 not: the prose of all 14 mechanisms (table rows and evidence blocks skipped), "Documentation Staleness", "Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1", "A link to a repo-hosted artifact must be *tracked*, not merely present", "An assertion that matches an interpolated value cannot see the claim around it".

index, diff and changed files read from file

## Findings

- **[severity: bug]** decisions/nge/20261231_discharge_scenario_fwa.md:15-16 — "a segment off its polygon's own line has no row, where the historical dataset gives it **that line's flow**". This is true of the historical dataset's `wet_balance` rows only. That dataset holds two sources, and on these segments its `pcic_routed` row is not the other line's flow: the producer's `research/water_balance_method.md` says "Routed there is the line's own water", and `research/discharge_publish.md` says the balance "is another line's flow there and is the default only where routed PCIC has none". Off the line `pick` never falls from routed to the balance, so wherever routed PCIC has a value (72,242 such segments province-wide; in the Fraser, all but 1,342 of its 1,012,101 segments have both sources) the row a reader gets by default is not that line's flow.
  Why it matters: the record tells a reader that the historical rows on side channels and connectors carry another stream's flow, when most of the default ones do not. It also gives a wrong reason for the difference: the scenario tree has no row there because its one source reaches a segment through the polygon, not because the past is published wrongly.
  Fix: name the source, e.g. "where the historical dataset has rows: routed PCIC's, and the balance's, which carry that line's flow".
  An earlier round's fix wrote this: the "three rules differ" list replaced "one rule that differs".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check-spatial.md "FWA lookup area follows watershed codes, so side channels get the river's"

## Checked and holding

- **The earlier fixes.** `pick` and `area_source` in the "three rules" list; "What this departs from" (the old YAML did promise partitions in its `scenario` key and `period` note); both alternatives' costs; the change column's subtraction (each model's two rows, then the median); the parenthetical in `20261012_dataset_id_keys.md`; the new `coverage` note.
- **Periods and runs.** Four periods of 30 years, 2070 in the last two; six models with one run each per pathway, twelve runs; `rcp45` and `rcp85`, and `ssp245` and `ssp585`, as PCIC's run names spell them: `scripts/scenario_output_lib.R`, the report, `scripts/scenario_basis.R`.
- **Depth, flow and area.** `runoff_mm` is the mean over the covered part above the polygon's outlet; `q_m3s` is that depth over the whole area `area_source` names; `mainflow_tree` only on the polygon's own line with the polygon's local code below the segment's: `so_accumulate()`, `so_segment()`, `sfl_ratio()`, `sla_class()`.
- **The ensemble.** The median of the models, each month and the year apart, for depth and flow; one area per segment in every model, so the note's "depth over the area" holds on ensemble rows too.
- **Coverage "the same in every model and in the ensemble".** The producer's findings record coverage and upstream area identical across all 48 accumulations.
- **"Each part file holds one FWA top-level drainage".** A published segment is on its polygon's own line, which requires the same watershed code, so every one of the Fraser's is coded 100.
- **The limits.** No glacier model; a change within one run; only 1981-2010 scored; the range not a probability; the boundary not checked: `research/pcic_scenarios.md`.
- **The default row.** The ensemble's, one per segment, month, scenario and period: the plan's answer 5. Per segment, month and scenario in the historical dataset: its own YAML.
- **"No such partition was ever published".** The live public manifest, read during this round, names only `scenario=historical`, with forcings climr and PNWNAmet, as the edited YAML now says.
- **"An upload removes what it does not list".** The producer's publish script deletes the keys its manifest does not name.
- **The code.** The YAML parses and each column's name, type, `required` and note read back as written; the registry row's columns equal the YAML's. `test-crt_discharge.R` (31 expectations) and `test-crt_registry_integrity.R` (852) pass with no failure, error or skip. The full suite was not run.
- **The diff reviewed** is byte-identical to the branch's own against `origin/main`, `planning/` left out.
- **Private text.** Local paths, host names, ports, remote-login commands and credentials searched for in the branch's added lines: none found.
