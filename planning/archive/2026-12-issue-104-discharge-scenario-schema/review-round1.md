## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: 4 headings read ("Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "Tests that silently do not run"; "`expect_false(identical(x, y))` cannot fail when the two are different types"; "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests"); 138 not read.
- `code-check-shell.md`: none read, 79 not read: the diff holds no shell.
- `code-check-spatial.md`: 2 headings read ("FWA lookup area follows watershed codes, so side channels get the river's"; "FWA main flow is not edge type 1000 alone"); 101 not read.
- `code-check.md`: 18 headings read, 21 not: the prose of all 14 mechanisms (table rows and evidence blocks skipped), "Documentation Staleness", "Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1", "A link to a repo-hosted artifact must be *tracked*, not merely present", "An assertion that matches an interpolated value cannot see the claim around it".

index, diff and changed files read from file

## Findings

- **[severity: bug]** decisions/nge/20261231_discharge_scenario_fwa.md:23 — The record says `20261012_dataset_id_keys.md` "expected projections as more partitions of the same dataset". It does not, in its current text or in any commit of it: line 24 there says the design "expects more **datasets of the same shape**: CMIP6 projections, ...". Only the YAML of `discharge/fwa/v1/segment_monthly` (its `scenario` key and `period` note) promised partitions. So the new tree follows the earlier decision and departs from the YAML's wording alone.
  The parenthetical this diff adds to the earlier decision (20261012_dataset_id_keys.md:26-27, "Projections came as a tree of their own **instead**") carries the same error: a tree of its own holding one more dataset of the same shape is what that sentence expected.
  Fix: attribute the partitions to the YAML only, and drop "instead" (or the parenthetical's contrast).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** decisions/nge/20261231_discharge_scenario_fwa.md:10-12 — "has the nine columns of `discharge/fwa/v1/segment_monthly`, and **one rule that differs**: the default row". The nine columns are right; "one rule" is not. The two YAMLs differ in at least two more rules:
  1. A segment off its polygon's own line has no row here (new YAML, "has no row"). In the historical dataset it has rows, carrying the other line's area (`area_source` note there: "which is another line's where the segment is off that polygon's own line"). The producer's report counts 12,248 such segments in the Fraser. The owner answered this as its own question (answer 7), and this record never mentions it.
  2. `area_source` is `required: true` here and `required: false` there, and the new test asserts that difference.
  Why it matters: a reader who trusts the sentence joins the two datasets on segment and expects the same segments; 12,248 drop out with no reason given in the record of the decision.
  Fix: name the differences, the missing rows above all.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** inst/extdata/schemas/nge/discharge_scenario/fwa/v1/segment_monthly.yaml:83 — The `coverage` note ends "**The segment's own**, the same in every model and in the ensemble." On rows where `area_source` is `mainflow_tree` it is not the segment's own: `so_segment()` takes `d$coverage` at the lookup polygon, whose outlet is further down the river (11,806 segments with a value). It contradicts the note's first sentence ("the area upstream of the polygon's outlet"), and the same file uses "the segment's own upstream area" (line 30) for the main-flow tree's area. The historical YAML says it correctly: "at the polygon's outlet whatever area_source says".
  Fix: "at the polygon's outlet whatever area_source says; the same in every model and in the ensemble".
  - **Rule:** code-check-spatial.md "FWA lookup area follows watershed codes, so side channels get the river's" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** decisions/nge/20261231_discharge_scenario_fwa.md:55-56 — "A column for the change from 1981-2010: a reader subtracts two rows". That holds for one model's rows. It is wrong for the default rows, the ones a reader gets without choosing: the schema this diff adds says "the ensemble's two medians subtracted are not the median of the models' changes", and that median needs all six models' rows in both periods. As written, the record recommends the subtraction the schema warns against, and it understates what leaving the column out costs.
  Fix: "a reader subtracts two rows of one model; the median change is taken over the six models' differences".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** decisions/nge/20261231_discharge_scenario_fwa.md:53 — "at the cost of **the two points above**". "Why a second tree" lists three points, and the third (it can be withdrawn without touching the flows people already read) is also lost with new `scenario=` partitions. The next alternative, a dataset in the same tree, says only "the same shared uploads" and loses it too.
  Fix: "the three points above".
  - **Rule:** code-check.md "One fact derived twice"

## Checked and holding

- The four periods, each 30 years, with 2070 in the last two; six models with one run each per pathway; the names `rcp45` and `rcp85`: `scripts/scenario_output_lib.R` and the producer's report.
- `runoff_mm` as the mean over the covered part, `q_m3s` as that depth over the whole upstream area, the tree's area only on the segment's own line where the polygon's local code sorts below: `so_segment()`, `sfl_ratio()`, `sla_class()`.
- The ensemble as the median, each month and the year taken apart; the default row and its key: `so_ensemble()` and the plan's answer 5.
- The limits (no glacier model, change within one run, only 1981-2010 scored, the range not a probability, the boundary not checked): the producer's findings file.
- "An upload removes what it does not list": the producer's publish script deletes keys its manifest does not name.
- "No such partition was ever published": the live public manifest, read today, names no scenario but `historical`, nor do the tracked manifest and publish reports. The forcings published are PNWNAmet and climr, as the edited note says.
- The YAML parses, and every column name and note reads back as text. The registry row's columns equal the YAML's, in order. `test-crt_discharge.R` (31 expectations) and `test-crt_registry_integrity.R` (852) pass with no failure, error or skip. The full suite was not run.
- No copy of the old projection wording is left in the package's schemas, NEWS or documentation.
- Private text: host names, local paths, credentials, private repository links and client names searched for in the diff; none found.
