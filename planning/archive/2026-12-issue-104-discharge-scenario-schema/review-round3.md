## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: 1 heading read ("Under `R CMD check`, tests run from a temp dir against the INSTALLED package", its opening only); 141 not read.
- `code-check-shell.md`: none read, 79 not read: the diff holds no shell.
- `code-check-spatial.md`: 3 headings read ("FWA main flow is not edge type 1000 alone"; "FWA lookup area follows watershed codes, so side channels get the river's"; "A relation between FWA watershed codes is not a place"); 100 not read.
- `code-check.md`: 18 headings read, 21 not: the prose of all 14 mechanisms (table rows and evidence blocks skipped), "Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1", "Documentation Staleness", "A link to a repo-hosted artifact must be *tracked*, not merely present", "An assertion that matches an interpolated value cannot see the claim around it".

index, diff and changed files read from file

## Findings

- **[severity: bug]** inst/extdata/schemas/nge/discharge_scenario/fwa/v1/segment_monthly.yaml:14-15 — (finding 1) The description says the path's `scenario` key is "rcp45 and rcp85 for CMIP5 runs, **ssp245 and ssp585 for CMIP6 ones**", with nothing to say the second pair is not there. The tree as decided and as wet's reader knows it (`wet_scenario_names`) holds `rcp45` and `rcp85` alone; the CMIP6 runs are other work, not started (wet#399). crate#104's own body and the producing plan both write "**later** `ssp245` and `ssp585`", and the word was lost here.
  Why it matters: this is the fault the branch takes out of the historical YAML, whose `scenario` key listed the same two names with no part behind them. It also makes line 39-40 read wrongly: "Each pathway holds six models" is true of the two rcp pathways, not of the ssp ones just listed.
  Fix: "rcp45 and rcp85, for CMIP5 runs; later ssp245 and ssp585, for CMIP6 ones".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** inst/extdata/schemas/nge/discharge_scenario/fwa/v1/segment_monthly.yaml:41-43 — (finding 2) "how they meet the flow of neighbouring basins **on the coast and the Columbia** has not been checked" names two of the Fraser's three neighbours. The Fraser also borders the Peace. Measured on fwapg: the Fraser's groups McGregor River, Salmon River and Tabor River share about 270 km of boundary with five groups beyond the basin; Crooked River, Parsnip River and Carp Lake, whose polygons are all coded 200, account for 128 km of it. The routed CMIP6 flow is to cover the Peace as well (the decision record's line 67 says so), so the same two products meet there, and no source says that boundary was checked.
  Why it matters: a limit that names its members reads as complete, so a reader takes the Peace side as checked. The producer's own answer 11 has the same two names, so its copy needs the same word.
  Fix: "neighbouring basins (the coast, the Columbia and the Peace)", or "of neighbouring basins" with no list.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** decisions/nge/20261231_discharge_scenario_fwa.md:11 — (finding 3) "**Three** rules differ". Set note by note, the two YAMLs differ in a fourth: the row's key. The historical one is "key, with month and the Hive keys"; this one is "key, with month, **period** and the Hive keys", and a part holds four periods where a historical part holds one. The first bullet gives the default row's rule, not the key's: it does not say that a model's own rows, which are never the default, also come four to a segment and month.
  Why it matters: a join written on the historical key returns four rows a segment here, which wet's loader documentation warns of.
  This hits text an earlier round reworded (the three differing rules replaced "one rule that differs" in round 1's fix), and it is the second time the count was short.
  Fix: drop the count ("What differs:") and add "a row's key holds `period`: a part holds four".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** tests/testthat/test-crt_discharge.R:1-6 — (finding 4) The file's header was left as it was. It says the file covers "the nge/discharge/fwa/v1/* datasets" and "area_source beside coverage and **optional in the segment tables**". The branch adds a test of `discharge_scenario/fwa/v1/segment_monthly`, a segment table where `area_source` is required, and asserts that at line 92.
  Why it matters: the header now denies what the file tests.
  Fix: name the second tree, and say "optional in the historical segment tables, required in the scenario one".
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** CLAUDE.md:27 — (finding 5) The list the branch extends, "wet's published discharge datasets keyed by dataset ID (`segment_monthly`; `segment_daily`; and flow under an emissions pathway)", gives three of the registry's four: `discharge/fwa/v1/watershed_monthly` is missing. The omission is older than the branch; it is reported because the branch rewrote the list. Lowest of the five.
  Fix: add `watershed_monthly`, crate#31.
  - **Rule:** code-check.md "Documentation Staleness"

No other text an earlier round reworded is wrong: "What this departs from", the alternatives' costs, the `coverage` note, the two off-line and `area_source` bullets, and the parenthetical in `20261012_dataset_id_keys.md` each hold.

## Checked and holding

- **The test file.** `test-crt_discharge.R`: 31 expectations pass, no failure, warning or skip. The full suite was not run.
- **The registry row.** Its `canonical_cols` equal the YAML's names in order, its `schema_yaml` exists, and both decision files the YAML names exist. Column types equal the historical dataset's; `required` differs on `area_source` alone.
- **Old wording.** A search of the repository, `planning/` left out, for projection(s), the two ssp names and "segment, month and scenario" found no copy that still promises scenario rows in `discharge/fwa/v1`.
- **The live store.** The historical tree's public manifest, read during this round, names no scenario but `historical`; the scenario tree's manifest is not there yet, which is known.
- **Private text.** Local paths, host names, ports, remote-login commands and credentials searched for in the branch's added lines: none found.

## Enumeration (95 sentences)

The set: every sentence or clause the branch wrote or changed outside `planning/`, then each copy elsewhere of a fact it changed (rows marked "Copy"). A bullet or a note that makes two claims is two rows. 89 are TRUE, none FALSE, 6 TRUE ONLY OF PART. A claim about the tree's own files is checked against the owner's answers and the build's plan and design, since the tree is not built yet.

Short names: "discharge_scenario YAML" and "discharge YAML" are the two `segment_monthly.yaml` files; "20261231 record" and "20261012 record" the two decision records.

| # | file:line | sentence | source | verdict | evidence |
|---|---|---|---|---|---|
| 1 | discharge_scenario YAML:3-6 | Mean monthly and annual discharge per FWA segment under a pathway, published by wet as Hive-partitioned parquet at the prefix | wet planning/active/task_plan.md:72; wet scripts/scenario_output_lib.R:9-13 | TRUE | answer 1's address; monthly and annual depths and flows (upload pending, known) |
| 2 | discharge_scenario YAML:6-9 | The file_name is the dataset ID, from which the prefix and the Postgres table derive | wet R/wet_db_load.R:318-325 `wet_dataset_table()` | TRUE | the pattern allows `_` in the variable: gives `discharge_scenario.fwa_v1_segment_monthly` |
| 3 | discharge_scenario YAML:9-10 | Flow for the past alone is discharge/fwa/v1/segment_monthly | live public manifest | TRUE | 512 monthly, daily and watershed parts, every one `scenario=historical` |
| 4 | discharge_scenario YAML:12-13 | One row per segment, month, period, scenario, forcing and source with a value | wet planning/active/task_plan.md:250; wet R/wet_db_load.R:226 | TRUE | 13 rows a period in every part; the loader's key is these six |
| 5 | discharge_scenario YAML:13 | Three Hive keys in the path are not columns in the files | the YAML's `cols`; the test's Hive-key loop | TRUE | none of the three among the nine columns |
| 6 | discharge_scenario YAML:14-15 | `scenario` (rcp45 and rcp85 for CMIP5 runs, ssp245 and ssp585 for CMIP6 ones) | wet R/wet_segment_monthly.R `wet_scenario_names`; crate#104's body | **TRUE ONLY OF PART** | the tree holds the two rcp pathways alone; issue and plan write "later" before the ssp pair (finding 1) |
| 7 | discharge_scenario YAML:15-16 | `forcing`: a climate model as PCIC spells it, or `ensemble`, the median of the scenario's models | wet scripts/scenario_output_lib.R:31-35, `so_ensemble()`; wet planning/active/task_plan.md:76 | TRUE | names from PCIC's run names; median of six |
| 8 | discharge_scenario YAML:16-18 | `source`: pcic_gridded, PCIC's gridded runoff and baseflow accumulated down the FWA by wet | wet scripts/scenario_output_lib.R:9-11, 40; wet planning/active/task_plan.md:74 | TRUE | RUNOFF + BASEFLOW, `wet_upstream_means()` |
| 9 | discharge_scenario YAML:18-19 | A reader that enables Hive partitioning gets them back as columns | path layout, wet planning/active/task_plan.md:233 | TRUE | `scenario=/forcing=/source=` directories |
| 10 | discharge_scenario YAML:21-22 | Each part holds one top-level drainage and every period of its scenario and forcing | wet planning/active/task_plan.md:50-52 | TRUE | one part a pathway and forcing, code 100, four periods; a row needs the polygon's watershed code to equal the segment's |
| 11 | discharge_scenario YAML:22-23 | Sorted by watershed_group_code so a one-group read prunes | wet planning/active/findings.md, "Phase 4's design" | TRUE | group first in the sort, one row group a group |
| 12 | discharge_scenario YAML:23-24 | A read that names no period gets several rows a segment and month | wet R/wet_db_load.R:41-45 | TRUE | four a segment in each forcing |
| 13 | discharge_scenario YAML:26-27 | Values come through the polygon fwa_streams_watersheds_lut gives | wet scripts/scenario_output_lib.R `so_segment()`; wet scripts/segment_flow_lib.R:22-34 | TRUE | matched on the lookup's `watershed_feature_id` |
| 14 | discharge_scenario YAML:27-28 | A segment off that polygon's own line (side channels and connectors) has no row | wet planning/active/task_plan.md:78; wet scripts/pcic_routed_lib.R:119-123 | TRUE | answer 7; the off-line classes are side channels and two kinds of connection |
| 15 | discharge_scenario YAML:28-32 | On the line with the polygon coded further down, q_m3s is the polygon's depth over the main-flow tree's area, and area_source says so | wet scripts/segment_flow_lib.R `sfl_ratio()`, `sfl_area_source()`; wet scripts/segment_lut_area_lib.R `sla_class()` | TRUE | 11,806 segments, `mainflow_tree` |
| 16 | discharge_scenario YAML:34-35 | The CMIP5 runs have no glacier model, so change at glacier-fed sites lacks glacier retreat | wet research/pcic_scenarios.md, rule 5 and "The Fraser's flows" | TRUE | "The runs hold no glacier" |
| 17 | discharge_scenario YAML:35-37 | A change is within one forcing, less the same scenario and forcing's own 1981-2010, never the other pathway's or a historical run's | wet scripts/scenario_output_lib.R:19; wet research/pcic_scenarios.md, rule 5 | TRUE | the pathways differ before 2006, so each has its own baseline |
| 18 | discharge_scenario YAML:37-38 | The ensemble's two medians subtracted are not the median of the models' changes | wet scripts/scenario_output_lib.R `so_change()`, `so_ensemble()` | TRUE | a median of differences is not in general the difference of medians |
| 19 | discharge_scenario YAML:38-39 | The runs' 1981-2010 flow was scored, and nothing scores a change | wet research/pcic_scenarios.md, "Limits" | TRUE | rule 5 scored both pathways at 73 gauges; same words there |
| 20 | discharge_scenario YAML:39-40 | Each pathway holds six models with one run each, whose range is not a probability | wet scripts/scenario_output_lib.R:31-35; wet data/checks/scenario_output_20260717.txt, runs table | TRUE | true under its own heading (pcic_gridded rows); not of the ssp pathways line 14 lists (finding 1) |
| 21 | discharge_scenario YAML:40-41 | The rows cover the segments whose polygon is in the Fraser's basin | wet planning/active/task_plan.md:80; wet data/checks/scenario_output_20260717.txt, Segments | TRUE | the basin rule of answer 9; less the off-line ones (line 28) and the 102 with no value (line 12) |
| 22 | discharge_scenario YAML:41-43 | How they meet the flow of neighbouring basins on the coast and the Columbia has not been checked | fwapg: watershed groups that share a boundary, and their polygons' codes | **TRUE ONLY OF PART** | the Peace is a neighbour too, and is not checked either (finding 2) |
| 23 | discharge_scenario YAML:52 | linear_feature_id: key, with month, period and the Hive keys | wet R/wet_db_load.R:226 | TRUE | the primary key |
| 24 | discharge_scenario YAML:56 | The segment's group, four letters (e.g. SALR) | wet planning/active/task_plan.md:250-251; fwapg | TRUE | the segment's own group; SALR is coded 100, in the Fraser |
| 25 | discharge_scenario YAML:60 | Month 1-12, or 0 for the annual value (key) | wet scripts/scenario_output_lib.R `so_segment()` | TRUE | the year, then twelve months |
| 26 | discharge_scenario YAML:65-67 | runoff_mm: the mean over the part of the area above the polygon's outlet that has a value, whatever area_source says | wet scripts/scenario_output_lib.R:9-11, `so_segment()` | TRUE | covered mean at the polygon; `sfl_flow()` scales flow only |
| 27 | discharge_scenario YAML:67-69 | Ensemble: the median of the models' depths, month and year each apart, so twelve months need not add up | wet planning/active/findings.md, "Phase 4's design"; wet planning/active/task_plan.md:152-155 | TRUE | taken in each of the 13 months; each model's own do add up |
| 28 | discharge_scenario YAML:74-76 | q_m3s: runoff_mm over the whole of the area area_source names, so a part with no value is taken to yield like the rest | wet scripts/scenario_output_lib.R `so_segment()`; wet planning/active/task_plan.md:79 | TRUE | depth times whole area, times tree over polygon area in the case |
| 29 | discharge_scenario YAML:76-77 | On an ensemble row, the median of the models' flows | wet planning/active/findings.md, "Phase 4's design" | TRUE | one area a segment in every model, so it also equals the median depth over that area |
| 30 | discharge_scenario YAML:82-83 | coverage: share of the area above the polygon's outlet that has a value, 0-1, whatever area_source says | wet scripts/scenario_output_lib.R `so_segment()` (`d$coverage[i]`) | TRUE | read at the lookup's polygon |
| 31 | discharge_scenario YAML:83-84 | The same in every model and in the ensemble | wet planning/active/findings.md, Phase 1 reads | TRUE | coverage and upstream area identical across the 48 accumulations |
| 32 | discharge_scenario YAML:89 | area_source: the upstream area q_m3s is worked out over | wet scripts/segment_flow_lib.R `sfl_flow()` | TRUE | flow only |
| 33 | discharge_scenario YAML:89-91 | polygon: accumulated to the outlet of the polygon the lookup gives | wet scripts/scenario_output_lib.R `so_accumulate()` | TRUE | `upstream_area_m2` at the polygon |
| 34 | discharge_scenario YAML:91-94 | mainflow_tree: upstream_area_ha at the segment, on its polygon's own line with the polygon's local code below its own | wet scripts/segment_flow_lib.R:22-34 | TRUE | `w.localcode_ltree < s.localcode_ltree`, tree area in ha |
| 35 | discharge_scenario YAML:99-100 | period: YYYY-YYYY, both ends counted (key): the four, each 30 years | wet scripts/scenario_output_lib.R:37-38 | TRUE | each vector has 30 years |
| 36 | discharge_scenario YAML:100-101 | 2070 is in both of the last two | wet scripts/scenario_output_lib.R:7-8 | TRUE | 2041:2070 and 2070:2099 |
| 37 | discharge_scenario YAML:106-107 | pick: TRUE on the ensemble's row; exactly one per segment, month, scenario and period | wet planning/active/task_plan.md:76, 152; wet R/wet_db_load.R:209-222 | TRUE | the loader refuses a second; the default is on every segment with a row |
| 38 | discharge_scenario YAML:107-108 | In the historical dataset the default is one per segment, month and scenario | discharge YAML:98 | TRUE | its `pick` note |
| 39 | discharge YAML:10-14 | `scenario` (historical; flow under a pathway is discharge_scenario/...) | live public manifest | TRUE | no other scenario among its keys |
| 40 | discharge YAML:13 | `forcing`: PNWNAmet, climr | live public manifest | TRUE | 219 and 293 parts, no third forcing |
| 41 | discharge YAML:14-15 | `source`: pcic_routed, wet_balance | live public manifest | TRUE | 219 and 293 parts, no third source |
| 42 | discharge YAML:15-16 | A reader that enables Hive partitioning gets them back | live manifest's keys | TRUE | `key=value` directories; reflowed only |
| 43 | discharge YAML:90-92 | period: 1981-2010 for both sources in the historical scenario | wet data/checks/segment_output_20260717.txt, `periods:` | TRUE | routed and balance both 1981-2010 |
| 44 | 20261231 record:1 | Title: a tree of its own, not more partitions | wet planning/active/task_plan.md:72 | TRUE | answer 1 (a) |
| 45 | 20261231 record:8-9 | wet publishes monthly and annual flow under a pathway as its own tree, registered under its dataset ID | crate_registry.csv; wet planning/active/task_plan.md:72 | TRUE | the row's `file_name` is the ID |
| 46 | 20261231 record:9-11 | Its one dataset, segment_monthly, has the nine columns of the historical one | both YAMLs parsed | TRUE | nine names in the same order, same types |
| 47 | 20261231 record:11 | Three rules differ | both YAMLs, note by note | **TRUE ONLY OF PART** | the row's key gains `period`, a fourth (finding 3) |
| 48 | 20261231 record:13 | The default row is one per segment, month, scenario and period | wet planning/active/task_plan.md:152; wet R/wet_db_load.R:209-222 | TRUE | `by_period` for this tree alone |
| 49 | 20261231 record:14-15 | A segment off its polygon's own line has no row; the historical dataset has rows there | wet planning/active/task_plan.md:78; wet data/checks/segment_output_20260717.txt, "By basin" | TRUE | in basin 100 no segment is without a source, so all 12,248 have a historical row |
| 50 | 20261231 record:16 | area_source is required, since no part was written before it | both YAMLs' `required` | TRUE | true here, false there |
| 51 | 20261231 record:18 | discharge/fwa/v1 holds the historical scenario alone | live public manifest | TRUE | 512 of 512 |
| 52 | 20261231 record:22-23 | wet#398 publishes flow on the Fraser's segments from PCIC's twelve gridded CMIP5 runs, four 30-year periods | wet scripts/scenario_output_lib.R:5-8; wet data/checks/scenario_output_20260717.txt | TRUE | six models, two pathways, 48 rows |
| 53 | 20261231 record:27-28 | The historical YAML said projections would be more partitions, in its `scenario` key and `period` note | that YAML at the merge base | TRUE | "historical, ssp245, ssp585"; "A projection partition holds several periods" |
| 54 | 20261231 record:28-29 | No such partition was ever published, so no reader loses one | live public manifest; round 1's read of the tracked manifest and publish reports | TRUE | no scenario but historical |
| 55 | 20261231 record:29-30 | The wording is taken out, and no column of a published dataset changes | the branch's diff | TRUE | two passages of notes; no name, type or `required` line |
| 56 | 20261231 record:34 | A tree is published whole | wet scripts/discharge_publish.R:115-164 | TRUE | every part of the local manifest |
| 57 | 20261231 record:34-35 | One manifest lists every part, and an upload removes what it does not list | wet scripts/discharge_publish.R:147-157 | TRUE | lists the prefix, deletes keys not in the manifest |
| 58 | 20261231 record:35-36 | In one tree, each later build of the past would have to carry the scenario parts or delete them | same lines | TRUE | follows from the deletion |
| 59 | 20261231 record:37-38 | A scenario holds several periods, so one default per segment, month and scenario cannot hold there | wet scripts/scenario_output_lib.R:37-38 | TRUE | four periods, each with a default |
| 60 | 20261231 record:38-39 | Two rules in one dataset would leave a reader of the past to know about the other | wet R/wet_db_load.R:41-45 | TRUE | a judgement; a join with no period gives four rows |
| 61 | 20261231 record:40 | It can be withdrawn without touching the flows people already read | wet planning/active/task_plan.md:72 | TRUE | a separate prefix and manifest |
| 62 | 20261231 record:44-45 | Scenarios are spelled as PCIC spells them in its run names | wet scripts/scenario_output_lib.R:35; wet scripts/channel_scale_pilot.R:193 | TRUE | `ACCESS1-0_rcp45_r1i1p1`; `historical, ssp245`; a naming rule, not a claim of what is held |
| 63 | 20261231 record:46-47 | source is pcic_gridded: whose model made the water, beside pcic_routed | wet planning/active/task_plan.md:74 | TRUE | answer 3 |
| 64 | 20261231 record:47 | That wet accumulates it is in the description | discharge_scenario YAML:17-18 | TRUE | "accumulated down the FWA by wet" |
| 65 | 20261231 record:48-49 | forcing is a model as PCIC spells it, or ensemble, the median over the scenario's models | wet planning/active/task_plan.md:51, 76 | TRUE | as in the YAML |
| 66 | 20261231 record:49 | The run's member is in the published manifest | wet planning/active/task_plan.md:51-52 | TRUE | planned: "in the manifest's provenance"; not built yet, known |
| 67 | 20261231 record:50 | period is the label YYYY-YYYY, both ends counted | wet scripts/scenario_output_lib.R:37-38 | TRUE | 30 years each |
| 68 | 20261231 record:50-51 | 2070 is in both, so that every period is 30 years | wet planning/active/task_plan.md:75; wet scripts/scenario_output_lib.R:38 | TRUE | the runs end in 2099; from 2071 it would be 29 |
| 69 | 20261231 record:55-57 | New partitions: one address, at the cost of the shared uploads and the two rules for a default row | lines 34-39 of the record | TRUE | both costs are named there; reworded in round 1 |
| 70 | 20261231 record:58 | A dataset beside it in the same tree: the same shared uploads | wet scripts/discharge_publish.R:147-157 | TRUE | one prefix, one manifest; reworded in round 1 |
| 71 | 20261231 record:59-61 | A change column: a reader subtracts each model's two rows and takes the median, and nothing stored can disagree | wet planning/active/task_plan.md:77; wet R/wet_segment_monthly.R, its worked example | TRUE | six differences, then the median; reworded in round 1 |
| 72 | 20261231 record:61 | The ensemble's two rows subtracted are not that median | wet scripts/scenario_output_lib.R `so_ensemble()` | TRUE | as line 37 of the YAML |
| 73 | 20261231 record:65-66 | wet conforms each part with crt_schema_conform() under the ID | wet planning/active/task_plan.md:226-227 | TRUE | planned; the call runs on a made-up part in the test |
| 74 | 20261231 record:67-68 | The routed CMIP6 runs for the coast, Columbia and Peace join this tree as other scenarios, with a source of their own | wet#399's body, "The build"; wet planning/backlog.md, batch 70 | TRUE | "the two halves take one" form; planned |
| 75 | 20261231 record:72-73 | The three references | the issues by API; the file in wet | TRUE | both issues are about this work; the research file exists |
| 76 | 20261012 record:26-27 | (Projections came as a tree of their own) | 20261231 record; 20261012 record:23-25 | TRUE | a tree, and one more dataset of that shape; no contrast claimed; reworded in round 1 |
| 77 | NEWS.md:3 | A schema_only entry for the flow per segment wet publishes under a pathway | crate_registry.csv | TRUE | kind `schema_only` |
| 78 | NEWS.md:3 | With the columns of the historical dataset | both YAMLs parsed; the test | TRUE | identical names and order |
| 79 | NEWS.md:3 | One default row per segment, month, scenario and period | discharge_scenario YAML:106-107 | TRUE | same rule |
| 80 | NEWS.md:3 | The historical dataset's wording no longer says scenario rows will join it | discharge YAML, whole file; a search of the package's schemas for the old wording | TRUE | no projection, ssp or GCM left in it |
| 81 | NEWS.md:3 | None was published there, and no column changes | live public manifest; the diff | TRUE | as the record's lines 28-30 |
| 82 | NEWS.md:3 | Why it is a tree of its own is in the decision record | 20261231 record:32-40 | TRUE | "Why a second tree" |
| 83 | CLAUDE.md:27 | wet's published discharge datasets keyed by dataset ID (segment_monthly; segment_daily; and flow under a pathway, crate#104) | crate_registry.csv | **TRUE ONLY OF PART** | three of the four listed: `discharge/fwa/v1/watershed_monthly` is left out, as before the branch (finding 5) |
| 84 | test-crt_discharge.R:81 | Test name: a scenario part conforms, with several periods and the area it stands on | the test's body, run | TRUE | two periods, both area_source values |
| 85 | test-crt_discharge.R:91 | area_source is on every row from the first part, so it is required here | wet planning/active/task_plan.md:147-151; the YAML | TRUE | the part without it is refused |
| 86 | test-crt_discharge.R:93 | The historical dataset's columns, in its order | the test, run | TRUE | `identical()` on the two name vectors |
| 87 | test-crt_discharge.R:103-104 | They live in the path; declaring them would give a second copy that can disagree (loop now covers the new dataset) | the loop, run | TRUE | no Hive key among the four datasets' columns |
| 88 | test-crt_discharge.R:1-3 | Copy: "The nge/discharge/fwa/v1/* datasets wet publishes (crate#31)", and what "is specific to these" | the file's own tests | **TRUE ONLY OF PART** | the file now also tests `discharge_scenario/fwa/v1` (finding 4) |
| 89 | test-crt_discharge.R:4-5 | Copy: area_source "optional in the segment tables" | both YAMLs' `required`; line 92 of the test | **TRUE ONLY OF PART** | required in the new segment table, and the test asserts it (finding 4) |
| 90 | 20261012 record:23-25 | Copy: the design expects more datasets of the same shape, CMIP6 projections among them | wet#399 | TRUE | still expected, in the new tree |
| 91 | 20261012 record:55-57 | Copy: the Hive keys are described, not declared | both YAMLs | TRUE | holds for the new one |
| 92 | segment_daily YAML:10-11, 100-104 | Copy: the Hive keys as in segment_monthly; 1981-2010 in the historical scenario | live public manifest | TRUE | historical alone; promises no projections |
| 93 | segment_daily YAML:108-111 | Copy: exactly one row per segment, day and scenario is the default | wet R/wet_db_load.R:209-222 | TRUE | the scenario tree has no daily dataset |
| 94 | watershed_monthly YAML:8 | Copy: the path carries the same three Hive keys | live public manifest | TRUE | same layout; promises no projections |
| 95 | 20261127_air_temperature_fwa.md:70 | Copy: a future-climate series lands under the same ID as another `scenario` | that record | TRUE | about the air temperature tree, not a fact this branch changed; it stays that record's decision |
