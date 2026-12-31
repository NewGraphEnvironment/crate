## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: no section read, 142 headings by index only.
- `code-check-shell.md`: no section read, 79 headings by index only: the diff holds no shell.
- `code-check-spatial.md`: no section read, 103 headings by index only.
- `code-check.md`: 15 headings read, 24 not: the prose of all 14 mechanisms (table rows skipped) and "Documentation Staleness".

index, diff and changed files read from file

## Clean

No issues found.

- **The cut left nothing dangling.** The decision record was read once from top to bottom. No later section counts, names or leans on the list "What differs"; "The default row's rule differs" carries its own reason, and "the two rules for a default row" points at it.
- **The pointer holds.** The schema file states each rule the list gave, and the two round 4 found missing from it: the default row is the ensemble's (lines 105-106), one per segment, month, scenario and period (105-106), the key (51), no row off the polygon's own line (27-28), `area_source` required (86), and an ensemble row's months not adding up to its year (66-68).
- **Tests.** `test-crt_discharge.R`: 31 expectations, no failure, error, warning or skip. `test-crt_registry_integrity.R`: 852, the same. The full suite was not run.
- **Private text.** Local paths, local addresses, ports, remote logins and credentials searched for in the branch's added lines outside `planning/`: none found.

Outside this branch, not a finding: wet's `scripts/scenario_publish_lib.R`, lines 33-34, still gives the published source description the list of basins this commit cut from the schema. Round 4 measured that list as short of the Skeena, so the producer's copy needs the same cut before the upload.

## Enumeration (38 sentences: each sentence the newest commit wrote or changed outside `planning/`, then each sentence left on the branch that states or leans on what it cut)

Rows 1-4 are the commit's own; the rest are what is left. A sentence that makes two claims is two rows. 38 are TRUE, none FALSE, none TRUE ONLY OF PART.

Short names: "scenario YAML" and "historical YAML" are the two `segment_monthly.yaml` files; "20261231 record" and "20261012 record" the two decision records.

| # | file:line | sentence | source | verdict | evidence |
|---|---|---|---|---|---|
| 1 | 20261231 record:9-11 | Its one dataset, `segment_monthly`, has the nine columns of the historical one | both YAMLs parsed; test line 100 | TRUE | same nine names in order, same types |
| 2 | 20261231 record:11-12 | The rules for its rows are in the schema file | scenario YAML:27-28, 51, 66-68, 86, 105-106 | TRUE | all six rules asked for are stated there |
| 3 | scenario YAML:40-41 | The rows cover the segments whose polygon is in the Fraser's basin | wet planning/active/task_plan.md, answer 9; wet scripts/scenario_publish_lib.R `sp_segments()` | TRUE | the polygon's basin decides; less the off-line ones (27-28) and those with no value (12-13) |
| 4 | scenario YAML:41-42 | How they meet the flow of the basins around it has not been checked | wet#399's body, "The boundary check" | TRUE | still to be measured; no basin named, so none is left out |
| 5 | 20261231 record:8-9 | wet publishes monthly and annual flow under a pathway as its own tree, registered under its dataset ID | crate_registry.csv:10; answer 1 | TRUE | the row's `file_name` is the ID; upload pending, known |
| 6 | 20261231 record:14 | `discharge/fwa/v1` holds the historical scenario alone | live public manifest, read in this round | TRUE | 512 parts, every one `scenario=historical` |
| 7 | 20261231 record:18-19 | The Fraser's segments, twelve gridded CMIP5 runs, four 30-year periods | wet scripts/scenario_output_lib.R:31-38 | TRUE | six models by two pathways; four vectors of 30 years |
| 8 | 20261231 record:23-24 | The historical schema said projections would be more partitions, in its `scenario` key and `period` note | that YAML on origin/main, lines 11 and 92 | TRUE | both passages are there |
| 9 | 20261231 record:24-25 | No such partition was ever published | live public manifest; rounds 1 and 3 | TRUE | none there |
| 10 | 20261231 record:25-26 | The wording is taken out, and no column of a published dataset changes | the branch's diff | TRUE | notes only; no name, type or `required` line |
| 11 | 20261231 record:30-32 | One manifest lists every part, and an upload removes what it does not list | wet scripts/discharge_publish.R:149-157 | TRUE | lists the prefix and deletes keys not in the manifest |
| 12 | 20261231 record:33-34 | The default row's rule differs: several periods, so one default per segment, month and scenario cannot hold there | scenario YAML:105-107; historical YAML:98 | TRUE | stands without the cut list |
| 13 | 20261231 record:34-35 | Two rules in one dataset would leave a reader of the past to know about the other | wet R/wet_db_load.R:43-45 | TRUE | "two rules" are the two default-row rules in the sentence before |
| 14 | 20261231 record:43 | That wet accumulates it is in the description | scenario YAML:17-18 | TRUE | "accumulated down the FWA by wet" |
| 15 | 20261231 record:44-45 | `forcing` is a model as PCIC spells it, or `ensemble`, the median over the scenario's models | wet `sp_ensemble_values()` | TRUE | median of the six |
| 16 | 20261231 record:46-47 | `period`: both ends counted, 2070 in both of the last two, every period 30 years | wet scripts/scenario_output_lib.R:37-38 | TRUE | 2041:2070 and 2070:2099 |
| 17 | 20261231 record:51-53 | One address, at the cost of the shared uploads and the two rules for a default row | the same record, lines 30-35 | TRUE | both costs are still in the record |
| 18 | 20261231 record:55-57 | The change is the median of each model's difference; the ensemble's two rows subtracted are not that median | scenario YAML:37-38 | TRUE | same statement in both files |
| 19 | 20261231 record:61-62 | wet conforms each part with `crt_schema_conform()` under the ID | wet `sp_conform()`, `sp_dataset` | TRUE | the call is in the writer |
| 20 | 20261231 record:63-64 | The routed CMIP6 runs for the coast, Columbia and Peace join this tree as other scenarios, with a source of their own | wet#399, title | TRUE | PCIC's domains of a product, not a list of the Fraser's neighbours |
| 21 | scenario YAML:12-13 | One row per segment, month, period, scenario, forcing and source with a value | wet `sp_rows()`; wet R/wet_db_load.R:226 | TRUE | 13 rows a period in each part; the loader's key |
| 22 | scenario YAML:23-24 | A read that names no period gets several rows a segment and month | wet R/wet_db_load.R:43-45 | TRUE | four in one part, more across parts |
| 23 | scenario YAML:27-28 | A segment off its polygon's own line has no row | answer 7; `sp_segments()` keeps `own_line` | TRUE | side channels and connectors left out |
| 24 | scenario YAML:28-32 | On the line with the polygon coded further down, the polygon's depth over the segment's own area, and `area_source` says so | wet scripts/segment_flow_lib.R; wet scripts/scenario_publish_lib.R:25-28 | TRUE | `mainflow_tree` there |
| 25 | scenario YAML:39-40 | rcp45 and rcp85 each hold six models with one run each, whose range is not a probability | wet scripts/scenario_output_lib.R:31-35; wet research/pcic_scenarios.md:100 | TRUE | six names, one member each |
| 26 | scenario YAML:51 | `linear_feature_id`: key, with month, period and the Hive keys | wet R/wet_db_load.R:226 | TRUE | the primary key |
| 27 | scenario YAML:66-68 | On an ensemble row, each month and the year are medians taken apart, so twelve months need not add up to the year | wet `sp_ensemble_values()` | TRUE | the median is taken in each of 13 columns |
| 28 | scenario YAML:84-86 | `area_source` is required | both YAMLs' `required`; test line 94 | TRUE | the only column whose `required` differs; a part without it is refused |
| 29 | scenario YAML:97-100 | The four periods, each 30 years, 2070 in the last two | wet R/wet_segment_monthly.R:143 | TRUE | same four labels |
| 30 | scenario YAML:105 | `pick` is TRUE on the default row, the ensemble's | answer 5; wet `sp_check_part()` | TRUE | the default on every ensemble row, on no model's row |
| 31 | scenario YAML:105-106 | Exactly one row per segment, month, scenario and period is TRUE | wet R/wet_db_load.R:209-222 | TRUE | the loader refuses a second |
| 32 | scenario YAML:106-107 | In the historical dataset the default is one per segment, month and scenario | historical YAML:98 | TRUE | same grain |
| 33 | historical YAML:11-12 | `scenario`: historical; flow under a pathway is the other dataset | live public manifest | TRUE | no other scenario |
| 34 | historical YAML:91-92 | 1981-2010 for both sources in the historical scenario | round 4, row 25; the diff | TRUE | no projection wording left; line not touched since |
| 35 | NEWS.md:3 | The columns of the historical dataset, and one default row per segment, month, scenario and period; why it is a tree of its own is in the record | both YAMLs; 20261231 record:28-36 | TRUE | leans on no list; the section it names is still there |
| 36 | CLAUDE.md:27 | wet's published discharge datasets: the four | crate_registry.csv:7-10 | TRUE | four rows, the same four |
| 37 | test-crt_discharge.R:4-8, 93, 95 | Header and comments: `area_source` optional in the historical segment tables, required in the scenario one; the historical dataset's columns, in its order | the tests, run | TRUE | none cites the record's list |
| 38 | 20261012 record:26-27 | (Projections came as a tree of their own: the 20261231 record) | that record, lines 8-9 | TRUE | the file exists and says so |
