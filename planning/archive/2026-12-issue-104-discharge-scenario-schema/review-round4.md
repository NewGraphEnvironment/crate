## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: 2 headings read ("Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "Tests that silently do not run"); the rest by index line only.
- `code-check-shell.md`: none read: the diff holds no shell.
- `code-check-spatial.md`: 3 headings read ("FWA lookup area follows watershed codes, so side channels get the river's"; "A relation between FWA watershed codes is not a place"; "FWA main flow is not edge type 1000 alone"); the rest not read.
- `code-check.md`: 18 headings read: the prose of all 14 mechanisms (table rows and evidence blocks skipped), "Documentation Staleness", "Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1", "A link to a repo-hosted artifact must be *tracked*, not merely present", "An assertion that matches an interpolated value cannot see the claim around it"; the rest not read.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** decisions/nge/20261231_discharge_scenario_fwa.md:11-18 — (finding 1) "What differs:" heads a list that leaves out which row is the default. In the historical dataset `pick` marks one of two **sources**, chosen by a rule that compares their flows; here it always marks the `ensemble` row, the six models' median. The list gives only how many defaults there are (one per period), and nothing else in the record says the ensemble is the default: line 50 names `ensemble` as a forcing and stops there. It was one of the owner's twelve answers (answer 5).
  A second difference in the notes is missing with it: an ensemble row's twelve months need not add up to its year (`runoff_mm`'s note), because each is a median taken apart. So the rows a reader gets by default lose a property each model's own rows keep.
  Why it matters: a reader of the record cannot tell what number they get by default, or why its months do not sum.
  Fix: "the default row (`pick`) is the ensemble's, one per segment, month, scenario **and period**, where the historical dataset's is one of its two sources; its twelve months need not add up to its year".
  This hits text earlier rounds reworded (round 1's list; round 3 dropped its count). Dropping the count did not make the list complete.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** decisions/nge/20261231_discharge_scenario_fwa.md:13-14 — (finding 2) "a join on segment and month **alone** returns a row for each period" is true only inside one scenario and one forcing. The dataset holds two scenarios and seven forcings (six models and the ensemble), so that join returns 4 x 7 x 2 = 56 rows a segment and month, and 8 if only default rows are kept. The producer's loader help makes the same point with the scenario and `pick` named, where four is right.
  Why it matters: a reader who adds `period` to the join, as the sentence suggests, still gets 14 rows.
  Fix: "so a join for one scenario's default rows that does not name a period returns four a segment and month".
  Round 3's fix wrote this sentence.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** inst/extdata/schemas/nge/discharge_scenario/fwa/v1/segment_monthly.yaml:42 — (finding 3) "the basins around it (the coast, the Columbia and the Peace)" still does not name the Skeena. Measured on fwapg, from the watershed groups that share a boundary: the Fraser's groups share about 1,370 km with the Columbia's, 1,130 km with the **Skeena's** (code 400: the Babine, Bulkley, Morice and Sustut groups among them), 1,070 km with the Peace's, and 1,510 km with the coastal codes (900, 910 and the Skagit's 970). The three names are PCIC's modelling domains, in which the Skeena counts as "coast"; the file never says so, and on the ground the Babine and the upper Bulkley are not the coast.
  Why it matters: as in round 3's finding 2, a limit that names its members reads as complete, so a reader working on the Babine or Morice side takes that divide as checked.
  Fix: drop the list ("the flow of the basins around it has not been checked"), which cannot fall short again; or "(the coast, the Skeena, the Columbia and the Peace)".
  Round 3's fix wrote this list.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## The two schemas compared

Both YAMLs parsed with R's `yaml`: the same top-level keys, the same `canonical` keys, nine columns with the same names, order and types. `required` differs on `area_source` alone. `month`'s note is identical; the other eight notes differ:

| column or key | what differs | in the record? |
|---|---|---|
| linear_feature_id | the key gains `period` | yes, line 13 (its consequence: finding 2) |
| watershed_group_code | the example group | not a difference in the data |
| runoff_mm | no `NA` rows, as one source and no off-line segment; an ensemble row's months need not add up to its year | the first follows from line 16; the second is **missing** (finding 1) |
| q_m3s | one source's rule; the median on an ensemble row | names, lines 48-51 |
| coverage | no `NA`, as there are no routed rows | follows from the source, line 48 |
| area_source | required | yes, line 18 |
| period | four values where there was one | trigger, line 25; names, line 52 |
| pick | the grain | yes, line 15 |
| pick | which row: the ensemble's, not a choice between two sources | **missing** (finding 1) |
| path keys | other values of `scenario`, `forcing` and `source`; `forcing` can be a median | names, lines 46-51 |
| extent | the Fraser's segments, not the province's | trigger, line 24 |
| off-line segments | no row | yes, line 16 |
| decisions | the same two files, in the other order | not a difference |

## Checked and holding

- **The code.** The YAML parses. `test-crt_discharge.R`: 31 expectations, no failure, error, warning or skip. `test-crt_registry_integrity.R`: 852, the same. The full suite was not run.
- **Round 3's other fixes.** The `scenario` key's "later", the six models tied to the two rcp pathways, the test file's header and the four discharge datasets in `CLAUDE.md` each hold.
- **Outside the branch, not a finding:** crate#104's body still says "The rows differ from the historical dataset's in three rules", the count round 3 took out of the record.
- **Private text.** Local paths, host names, ports, remote-login commands and credentials searched for in the branch's added lines: none found.

## Enumeration (44 sentences)

The set: each sentence, list item or comment the newest commit wrote or changed (rows 1-15), then each other sentence on the branch, or copy in a file it touches or cites, that states the same facts: pathways, models, periods, the basins, what differs, and the discharge group's datasets. A sentence that makes two claims is two rows. 41 are TRUE, none FALSE, 3 TRUE ONLY OF PART.

Short names: "discharge_scenario YAML" and "discharge YAML" are the two `segment_monthly.yaml` files; "20261231 record" and "20261012 record" the two decision records.

| # | file:line | sentence | source | verdict | evidence |
|---|---|---|---|---|---|
| 1 | CLAUDE.md:27 | wet's published discharge datasets are `segment_monthly` (crate#31), `segment_daily` (crate#33), `watershed_monthly`, and flow under a pathway (crate#104) | crate_registry.csv:7-10 | TRUE | four `discharge*` rows in the registry, the same four listed; reworded after round 3 |
| 2 | 20261231 record:10-11 | What differs: (the list's heading, no count) | both YAMLs, column by column and key by key | **TRUE ONLY OF PART** | which row is the default is missing, and so is what the ensemble does to a year's sum (finding 1) |
| 3 | 20261231 record:13 | A row's key gains `period` | discharge_scenario YAML:52, 99; discharge YAML, linear_feature_id and period notes | TRUE | "key, with month, period and the Hive keys" against "key, with month and the Hive keys" |
| 4 | 20261231 record:13-14 | So a join on segment and month alone returns a row for each period | wet scripts/scenario_publish_lib.R `sp_part_key()`, `sp_rows()`; wet R/wet_db_load.R:38-45 | **TRUE ONLY OF PART** | four rows only inside one scenario and one forcing; the whole dataset gives 4 x 7 x 2 = 56, its default rows 8 (finding 2) |
| 5 | discharge_scenario YAML:14-15 | `scenario`: rcp45 and rcp85, of CMIP5 runs | wet R/wet_segment_monthly.R:142 `wet_scenario_names`; wet scripts/scenario_output_lib.R:33 | TRUE | those two, both from CMIP5 runs |
| 6 | discharge_scenario YAML:14-15 | Later ssp245 and ssp585, of CMIP6 ones | wet#399's body (open); crate#104's body | TRUE | eight whole models under each of the two; "later" is now said |
| 7 | discharge_scenario YAML:39-40 | rcp45 and rcp85 each hold six models with one run each | wet scripts/scenario_output_lib.R:31-35 | TRUE | `so_cmip5` names six models with one member each, crossed with two pathways: twelve runs |
| 8 | discharge_scenario YAML:40 | The six models' range is not a probability | wet research/pcic_scenarios.md, "Limits" | TRUE | same limit stated there |
| 9 | discharge_scenario YAML:40-41 | The rows cover the segments whose polygon is in the Fraser's basin | wet planning/active/task_plan.md:80; wet scripts/scenario_publish_lib.R `sp_segments()` | TRUE | answer 9; less the off-line ones (line 27) and those with no value (line 12) |
| 10 | discharge_scenario YAML:41-43 | How they meet the flow of the basins around it (the coast, the Columbia and the Peace) has not been checked: that it is unchecked | wet#399's body, "The boundary check" | TRUE | still to be measured |
| 11 | discharge_scenario YAML:42 | The basins around the Fraser are the coast, the Columbia and the Peace | fwapg: watershed groups sharing a boundary, by the first field of their polygons' code; wet scripts/scenario_basis_lib.R:10-13 | **TRUE ONLY OF PART** | the Skeena shares about 1,130 km with it; it is "coast" only as a PCIC domain, which the file does not say (finding 3) |
| 12 | test-crt_discharge.R:1-2 | The file covers the `discharge/fwa/v1/*` datasets and `discharge_scenario/fwa/v1/segment_monthly` | the file's own tests, run | TRUE | all four are read in the Hive-key loop, line 107 |
| 13 | test-crt_discharge.R:4-6 | `area_source` beside `coverage`, optional in the discharge/fwa/v1 segment tables | both historical segment YAMLs; test lines 68-80 | TRUE | `required: false` in both; position asserted |
| 14 | test-crt_discharge.R:7 | Required in the scenario one | discharge_scenario YAML:87; test line 94 | TRUE | `required: true`; a part without it is refused |
| 15 | test-crt_discharge.R:7-8 | The Hive keys in the path are not declared as columns | test, last block, run | TRUE | no `scenario`, `forcing` or `source` in the four |
| 16 | 20261231 record:46-47 | Scenarios are spelled as PCIC spells them: rcp45 and rcp85 for CMIP5, ssp245 and ssp585 for CMIP6 | wet scripts/scenario_output_lib.R:35; wet#399 | TRUE | a naming rule; does not say the second pair is held |
| 17 | 20261231 record:24-25 | Flow on the Fraser's segments from PCIC's twelve gridded CMIP5 runs, for four 30-year periods | wet scripts/scenario_output_lib.R:31-38 | TRUE | 6 x 2 runs; each period vector has 30 years |
| 18 | 20261231 record:50-51 | `forcing` is a model, or `ensemble`, the median over the scenario's models | wet scripts/scenario_publish_lib.R `sp_ensemble_values()` | TRUE | median of the six; does not say it is the default row (finding 1) |
| 19 | 20261231 record:52-53 | period: both ends counted, 2070 in both of the last two, every period 30 years | wet scripts/scenario_output_lib.R:37-38 | TRUE | 2041:2070 and 2070:2099 |
| 20 | 20261231 record:69-70 | The routed CMIP6 runs for the coast, Columbia and Peace join this tree as other scenarios, with a source of their own | wet#399, title and "The build" | TRUE | here the three are PCIC's domains of a PCIC product, not a list of the Fraser's neighbours |
| 21 | discharge_scenario YAML:15-16 | `forcing`: a climate model as PCIC spells it, or `ensemble`, the median of the scenario's models | wet scripts/scenario_output_lib.R:31-32 | TRUE | names from the run names |
| 22 | discharge_scenario YAML:99-101 | The four periods, each 30 years, 2070 in the last two | wet R/wet_segment_monthly.R:143 | TRUE | same four labels |
| 23 | discharge YAML:11-12 | `scenario`: historical; flow under a pathway is the other dataset | rounds 2 and 3's reads of the live public manifest (not repeated here) | TRUE | no other scenario published |
| 24 | discharge YAML:13-14 | `forcing` PNWNAmet, climr; `source` pcic_routed, wet_balance | same | TRUE | two of each |
| 25 | discharge YAML, period note | 1981-2010 for both sources in the historical scenario | wet data/checks/segment_output_20260717.txt | TRUE | one period; no projection wording left |
| 26 | 20261231 record:10-11 | Its one dataset, `segment_monthly`, has the nine columns of the historical one | both YAMLs parsed; test line 100 | TRUE | same names, order and types |
| 27 | 20261231 record:15 | The default row is one per segment, month, scenario and period | discharge_scenario YAML:106-107; wet R/wet_db_load.R, `by_period` | TRUE | the grain is right; the choice of row is not given (finding 1) |
| 28 | 20261231 record:16-17 | An off-line segment has no row; the historical dataset has rows there | wet scripts/scenario_publish_lib.R `sp_segments()`; wet data/checks/segment_output_20260717.txt, "By basin" | TRUE | `own_line` required here; in basin 100 the "neither" column is 0 |
| 29 | 20261231 record:18 | `area_source` is required, since no part was written before it | both YAMLs' `required` | TRUE | true here, false there; the only `required` that differs |
| 30 | 20261231 record:20 | `discharge/fwa/v1` holds the historical scenario alone | as row for discharge YAML:11-12 | TRUE | no other scenario |
| 31 | 20261231 record:39-40 | The default row's rule differs: one default per segment, month and scenario cannot hold there | wet scripts/scenario_output_lib.R:37-38 | TRUE | four periods, each with a default |
| 32 | discharge_scenario YAML:12-13 | One row per segment, month, period, scenario, forcing and source with a value | wet scripts/scenario_publish_lib.R `sp_rows()` | TRUE | 13 rows a period in each part |
| 33 | discharge_scenario YAML:23-24 | A read that names no period gets several rows a segment and month | same | TRUE | "several" holds in one part (4) and in all of them (56) |
| 34 | discharge_scenario YAML:27-28 | A segment off its polygon's own line has no row | `sp_segments()` | TRUE | as above |
| 35 | discharge_scenario YAML:52 | linear_feature_id: key, with month, period and the Hive keys | wet R/wet_db_load.R, `key_cols` | TRUE | the table's primary key |
| 36 | discharge_scenario YAML:89-94 | The two `area_source` values and where mainflow_tree applies | wet scripts/segment_flow_lib.R; wet scripts/segment_lut_area_lib.R | TRUE | own line and polygon's local code below the segment's |
| 37 | discharge_scenario YAML:106-107 | `pick` TRUE on the ensemble's row; exactly one per segment, month, scenario and period | wet planning/active/task_plan.md:76; `sp_check_part()` | TRUE | answer 5 |
| 38 | discharge_scenario YAML:107-108 | In the historical dataset the default is one per segment, month and scenario | discharge YAML, pick note | TRUE | same grain there |
| 39 | NEWS.md:3 | The columns of the historical dataset, and one default row per segment, month, scenario and period | both YAMLs | TRUE | claims no other difference and no completeness |
| 40 | NEWS.md:3 | The historical wording no longer says scenario rows will join it | a search of the historical YAMLs for projection, ssp, rcp and GCM | TRUE | none left |
| 41 | 20261012 record:10-12 | Copy: the first two dataset IDs are `segment_monthly` and `watershed_monthly` | that record; crate_registry.csv | TRUE | about the first two, not all |
| 42 | 20261012 record:26-27 | (Projections came as a tree of their own) | 20261231 record:8-9 | TRUE | as decided |
| 43 | 20261203_catchment_traits_fwa.md:74-75 | Copy: the two segment discharge tables are to carry `area_source` | the historical segment YAMLs | TRUE | dated decision about the two of its day; they do |
| 44 | test-crt_discharge.R:107-108 | The Hive-key loop's four datasets | crate_registry.csv:7-10 | TRUE | all four |
