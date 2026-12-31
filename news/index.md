# Changelog

## crate (development version)

- A `schema_only` entry for the flow per stream segment wet publishes
  under an emissions pathway (NewGraphEnvironment/wet#398):
  `nge/discharge_scenario/fwa/v1/segment_monthly`, with the columns of
  `nge/discharge/fwa/v1/segment_monthly` and one default row per
  segment, month, scenario and period. The historical dataset’s wording
  no longer says scenario rows will join it; none was published there,
  and no column changes. Why it is a tree of its own is in
  `decisions/nge/20261231_discharge_scenario_fwa.md`
  ([\#104](https://github.com/NewGraphEnvironment/crate/issues/104)).

## crate 0.28.0 (2026-12-26)

- `nge/discharge/fwa/v1/segment_monthly` and
  `nge/discharge/fwa/v1/segment_daily` gain an optional `area_source`
  column, directly after `coverage`: the upstream area behind the water
  balance’s `q_m3s` and routed PCIC’s `runoff_mm`. It reads `polygon`
  for the area at the outlet of the segment’s polygon, and
  `mainflow_tree` on the water balance’s rows where the segment is on
  that polygon’s own line and the polygon is coded further down the
  river: there the flow is the polygon’s depth of runoff over the
  main-flow tree’s area at the segment. Routed PCIC’s rows read
  `polygon` throughout. The column is added to v1, so a part written
  before it still conforms
  ([\#100](https://github.com/NewGraphEnvironment/crate/issues/100)).
- Development only: the workflows’ actions are pinned to a commit, and a
  pre-commit hook scans for secrets.

## crate 0.27.0 (2026-12-25)

- `nge/catchment/fwa/v1/segment_traits` gains an optional `area_source`
  column, directly after `log_area`: `polygon` where the segment’s
  upstream area is accumulated over the fundamental watersheds to its
  polygon’s outlet, `mainflow_tree` where the segment is on that
  polygon’s own line, the polygon is coded further down the river, and
  the area is the main-flow tree’s at the segment. The column is added
  to v1, so a part written before it still conforms.
  `decisions/nge/20261012_dataset_id_keys.md` now says when mending a
  published column is a correction inside its version
  ([\#98](https://github.com/NewGraphEnvironment/crate/issues/98)).

## crate 0.26.0 (2026-12-19)

- `nge/habitat/fwa/v1/segment` gains an optional `mapping_code_barrier`
  column, directly after `access`: the barrier token of the species’
  mapping code, one word on the crossings and dams downstream of an
  accessible segment (`NONE`, `MODELLED`, `ASSESSED`, `DAM` or
  `REMEDIATED` under link’s shipped rules). The column is added to v1,
  so a part written before it still conforms and a loader reads it there
  as NA (NewGraphEnvironment/link#630).

## crate 0.25.0 (2026-12-05)

- Receipt mapping v1.2.0: where an input was fetched goes in
  `context.inputs.<name>.href`, and its size in
  `context.inputs.<name>.bytes`, both context and never identity.
  [`crt_receipt_stac()`](https://newgraphenvironment.github.io/crate/reference/crt_receipt_stac.md)
  publishes each input that has an `href` as an item link with rel
  `via`, carrying `file:checksum` when the recipe identifies the input
  by its `sha256` and `file:size` when its bytes are recorded, so a STAC
  client sees an item’s source without opening the receipt. An `href`
  must be a public `http`, `https` or `s3` URL; the form and the
  register are unchanged
  ([\#88](https://github.com/NewGraphEnvironment/crate/issues/88)).
- The two refusal codes
  [`crt_receipt_stac()`](https://newgraphenvironment.github.io/crate/reference/crt_receipt_stac.md)
  raises for a malformed `assets` argument, `assets_not_named` and
  `href_empty`, are in mapping v1.2.0’s code table and `stac.json`
  ([\#65](https://github.com/NewGraphEnvironment/crate/issues/65)).

## crate 0.24.0 (2026-12-03)

- A `schema_only` entry for the per-segment catchment traits wet
  publishes (NewGraphEnvironment/wet#249):
  `nge/catchment/fwa/v1/segment_traits`, one row per Freshwater Atlas
  segment with the eight traits wet’s whole-station temperature baseline
  reads at its stations (upstream means of elevation, easting, northing,
  the 50 % snowmelt day and peak snow water equivalent; log upstream
  area; glacier and lake cover), the fundamental watershed they are read
  at, a `trait_status` saying whether they are the segment’s own, and
  the segment’s midpoint. What it bends in the dataset-ID rule, a
  dataset with no time step, is in
  `decisions/nge/20261203_catchment_traits_fwa.md`
  ([\#85](https://github.com/NewGraphEnvironment/crate/issues/85)).

## crate 0.23.0 (2026-11-30)

- `nge/form_fiss_site`: `method_for_wetted_width` is a `string` with the
  thirteen methods `method_for_channel_width` carries, as the provincial
  Fish Data Submission template validates both columns against one list;
  it was a `double` with no values
  ([\#83](https://github.com/NewGraphEnvironment/crate/issues/83)).
  `nge/form_pscis`: the note on `outlet_pool_depth_0_01m` says why the
  column is metres despite its name. Both YAMLs are now the source:
  their headers say so, and `data-raw/forms_derive-schemas.R` no longer
  writes them (the first half of
  [\#79](https://github.com/NewGraphEnvironment/crate/issues/79)’s item
  2).
- `nge/form_fiss_site` lists the two builds of the form since the form
  builder read its types from this schema, each with its fingerprint and
  fixture: `rfp-build-2026-11-b`, the current one, with
  `method_for_wetted_width` TEXT, and `rfp-build-2026-11-a`, with the
  seven `method_for_*` and `utm_method` columns TEXT and
  `method_for_wetted_width` still REAL
  ([\#79](https://github.com/NewGraphEnvironment/crate/issues/79)’s item
  1). `rfp-build-2026-08` now says it is the build from before then. A
  form’s builds are the variants named `rfp-build-*`, listed first.

## crate 0.22.0 (2026-11-28)

- Two `schema_only` entries for the per-segment air temperature wet
  publishes (NewGraphEnvironment/wet#216):
  `nge/air_temperature/fwa/v1/segment_cell`, one row per Freshwater
  Atlas segment giving the ERA5-Land cell whose series it reads
  (`cell_id`, numbered on the regular 0.1° grid ERA5-Land is distributed
  on, so a larger cube renumbers nothing), the cell’s status (`own`,
  `moved`, `no_data`, `outside`) and the segment midpoint and elevation
  that took it; and `nge/air_temperature/fwa/v1/cell_daily`, one row per
  used cell and local day with `tmean_c`, `tmax_c` and `tmin_c`. What
  the two bend in the dataset-ID rule, and why, is in
  `decisions/nge/20261127_air_temperature_fwa.md`
  ([\#81](https://github.com/NewGraphEnvironment/crate/issues/81)).
- A `date` schema type, for a calendar day with no time or zone:
  [`crt_schema_apply()`](https://newgraphenvironment.github.io/crate/reference/crt_schema_apply.md)
  keeps a `Date`, reads `YYYY-MM-DD` (surrounding whitespace trimmed, an
  empty string as missing), and refuses a `POSIXct` or a number, which
  fall on a day only given a zone or an origin
  ([\#81](https://github.com/NewGraphEnvironment/crate/issues/81)).

## crate 0.21.0 (2026-11-18)

- `nge/photo_files` gains an optional `symlink` column (string): the
  target a symbolic link at `path` names, as the link holds it, not
  resolved; a missing value means the row is not known to be a link.
  Only a link at the last component of `path` is marked, and a row with
  `symlink` is not a copy; which rows are one file is not in the table.
  The reasoning is in `decisions/nge/20261118_photo_files_symlink.md`
  ([\#76](https://github.com/NewGraphEnvironment/crate/issues/76)).

## crate 0.20.0 (2026-11-18)

- `dfo/nuseds_all_areas`, a `file` entry for Fisheries and Oceans
  Canada’s NuSEDS All Areas escapement file, with its `2026-06-01`
  variant as received: 51 columns in lower snake case, one row per
  estimate (`act_id`; population, stream and year is the key), counts as
  `double` because filled cells hold decimals and `1e+05`, the ids as
  `string` because `act_id` reaches 2,146,955,744, and the `DD-MON-YY`
  dates as written. The fixture is 51 rows of the release, whose terms
  are listed in a new `inst/NOTICE.md` (Open Government Licence –
  Canada); the reasoning is in
  `decisions/dfo/20261117_nuseds_all_areas.md`
  ([\#74](https://github.com/NewGraphEnvironment/crate/issues/74)).
- [`crt_ingest()`](https://newgraphenvironment.github.io/crate/reference/crt_ingest.md)
  reads every column as character, so the schema, not readr’s guess,
  decides each type and no number is reparsed with locale rules (`1,208`
  no longer becomes 1208; the first half of
  [\#41](https://github.com/NewGraphEnvironment/crate/issues/41)).
- An upstream variant can declare its `encoding`.
  [`crt_ingest()`](https://newgraphenvironment.github.io/crate/reference/crt_ingest.md)
  reads the header, picks the variant, and reads the file in that
  encoding, UTF-8 where it declares none. A file read as UTF-8 whose
  bytes are not UTF-8 is refused. Under a single-byte variant the bytes
  are checked before the read: UTF-8 multibyte text, or a byte the
  encoding does not define, is refused, because readr 2.2.0 crashes R on
  an undefined byte rather than raising. The NuSEDS variant declares
  `windows-1252`.

## crate 0.19.0 (2026-11-17)

- `nge/habitat/fwa/v1/segment`, a `schema_only` entry for link’s habitat
  export: one row per stream segment, link config and species, keyed by
  FWA position, with the habitat flags, the segment’s size and gradient,
  their ratios to the build’s thresholds, and the species’ access code
  `access` (0, 1, 2, -9), which link adds to v1 as an optional column so
  a part published before it still conforms. The YAML is link’s, moved
  byte for byte (NewGraphEnvironment/link#333,
  NewGraphEnvironment/link#423); the reasoning is in
  `decisions/nge/20261117_habitat_segment.md`.

## crate 0.18.0 (2026-11-16)

- The five fish passage form schemas list the versions crews captured
  records into from 2023 on, read from the sync service’s version
  history, so
  [`crt_schema_variant()`](https://newgraphenvironment.github.io/crate/reference/crt_schema_variant.md)
  names a 2023–2025 record’s version and
  [`crt_schema_conform()`](https://newgraphenvironment.github.io/crate/reference/crt_schema_conform.md)
  no longer warns that its fingerprint is unknown: 7 more
  `upstream_variants` (`form_pscis` 2, `form_fiss_site` 3,
  `form_monitoring` 2), each with a description of how its columns
  differ from the build’s. A column set counts if a file in that shape
  gained a record: under a new key, with content the version before it
  did not hold, so processed copies and duplicated rows are not listed.
  Columns only earlier versions carry are declared, typed, with a
  `variants` key naming the versions that have them, which
  [`crt_schema_cols()`](https://newgraphenvironment.github.io/crate/reference/crt_schema_cols.md)
  returns as a new list column so a form builder can leave them out.
  `form_monitoring`’s `site_id` is now a string, because a 2024 version
  holds site names there, and `capture-utm-columns-2025`’s `first_seen`
  is the measured 2024-09. The method and counts are in
  `research/form_versions.md`
  ([\#36](https://github.com/NewGraphEnvironment/crate/issues/36)).

## crate 0.17.0 (2026-11-16)

- Two `schema_only` entries for photos, which a caller conforms to with
  [`crt_schema_conform()`](https://newgraphenvironment.github.io/crate/reference/crt_schema_conform.md).
  `nge/photo_files` has one row per file, keyed by `(checksum, path)`:
  `checksum` is the SHA-256 of the file’s bytes, the digest a receipt
  carries for each part, so a resized copy that keeps its original’s
  name is a row of its own, and its `derived_from` holds the original’s
  checksum. `time` is a UTC instant only where the camera wrote an
  offset; the wall clock is in `time_local` and the offset in
  `time_offset`, so a local time is never read as UTC. Position is
  `gps_lon` and `gps_lat`. `nge/photo_links` says what each photo shows:
  a form record by its full key
  `(project, form, source_version, record_id)`, or a site and view. The
  grades `identified` and `record`
  ([`crt_schema_grade()`](https://newgraphenvironment.github.io/crate/reference/crt_schema_grade.md))
  say which rows are complete enough to use. The reasoning is in
  `decisions/nge/20261116_photo_tables.md`
  ([\#67](https://github.com/NewGraphEnvironment/crate/issues/67)).

## crate 0.16.0 (2026-11-11)

- [`crt_receipt_stac()`](https://newgraphenvironment.github.io/crate/reference/crt_receipt_stac.md)
  maps a receipt to the fields a STAC item mirrors from it:
  `receipt:recipe_id`, `processing:datetime`, `processing:software`, and
  each asset’s `file:checksum` and `file:size`. It executes the receipt
  mapping’s `STAC item` rows, which until now nothing in crate ran.
  Mapping v1.1.0 (`inst/extdata/receipt/mapping/v1.1.0/`, published at
  `https://newgraphenvironment.github.io/crate/receipt/mapping/v1.1.0/mapping.csv`)
  states what v1.0.0 left open. A migrated receipt leaves
  `receipt:recipe_id` out, a missing one on any other receipt is
  refused, and a null `version` is left out of `processing:software`. A
  part no asset names is not mirrored, and an asset whose href names no
  part is refused. The asset that links the receipt carries
  `file:checksum`, the digest of the published receipt’s bytes, and no
  `file:size`. Each refusal is an error of class `crate_stac_refused`
  carrying a `code`. `stac.json` beside the mapping holds 142 cases,
  every path the mapping reads crossed with every state, each with the
  item fields it maps to or the code of its refusal, for every
  implementation to run
  ([\#59](https://github.com/NewGraphEnvironment/crate/issues/59)).
- **Breaking:**
  [`crt_receipt_write()`](https://newgraphenvironment.github.io/crate/reference/crt_receipt_write.md)
  returns the SHA-256 of the bytes it wrote, invisibly, rather than the
  receipt. That digest is what an item’s receipt asset carries as
  `file:checksum`, and nothing else can compute it. To read the receipt,
  use
  [`crt_receipt_read()`](https://newgraphenvironment.github.io/crate/reference/crt_receipt_read.md),
  which returns exactly what was written; the list
  [`crt_receipt_write()`](https://newgraphenvironment.github.io/crate/reference/crt_receipt_write.md)
  returned held `NA` where the file holds `null`
  ([\#60](https://github.com/NewGraphEnvironment/crate/issues/60)).
- The note on `form_capture`’s `harvested_at` column
  (`inst/extdata/schemas/nge/form_capture.yaml`) describes an internal
  issue in words rather than naming it. No code change.

## crate 0.15.1 (2026-11-09)

- The README, which is also the pkgdown home page, is now the opening,
  one example of each of crate’s jobs with its real output, and
  pointers: Learn more, Ecosystem, Citation and License. How a
  registered file is read (the runtime, datetimes as instants, and how a
  variant is matched) moved to a new
  [`vignette("reading")`](https://newgraphenvironment.github.io/crate/articles/reading.md),
  and how to register a new file or table to
  `inst/extdata/schemas/README.md`. The DESCRIPTION `Title` is now
  “Canonical Schemas for Changing Data and Provenance Receipts”. No code
  change
  ([\#54](https://github.com/NewGraphEnvironment/crate/issues/54)).

## crate 0.15.0 (2026-11-09)

- The receipt register and mapping are versioned on their own, apart
  from the receipt’s form. `register.csv` and `mapping.csv` moved to
  `inst/extdata/receipt/register/v1.0.0/` and
  `inst/extdata/receipt/mapping/v1.0.0/` (rows unchanged), and are
  published at
  `https://newgraphenvironment.github.io/crate/receipt/register/v1.0.0/register.csv`
  and `.../receipt/mapping/v1.0.0/mapping.csv`, with a changelog at
  `.../receipt/CHANGELOG.md` stating the rules. `compare.json` tests the
  register’s actions, so it moved from `vectors/v1.0.0/` to
  `register/v1.0.0/`, byte for byte. A receipt’s `receipt_version` still
  names its form only, so a register or mapping change never moves it.
  [`crt_receipt_compare()`](https://newgraphenvironment.github.io/crate/reference/crt_receipt_compare.md)
  now returns `register`, the version the verdict was judged under, and
  `overrides`, the action a package’s declaration gave each field it
  changed; [`print()`](https://rdrr.io/r/base/print.html) names both. A
  released contract file can no longer change: the pkgdown workflow
  compares each with the first release tag that holds it
  ([\#58](https://github.com/NewGraphEnvironment/crate/issues/58)).

## crate 0.14.1 (2026-11-08)

- The README, which is also the pkgdown home page, now names both of
  crate’s jobs, canonical schemas for data that changes shape and
  provenance receipts for outputs, and has a Provenance receipts section
  that writes a receipt and compares two builds. The receipt vignette
  says a subclass of `Date` or `POSIXct`, such as data.table’s `IDate`,
  is spelled as its base class. The README and the vignette no longer
  say that stacs implements receipts, which is still planned
  ([stacs#12](https://github.com/NewGraphEnvironment/stacs/issues/12)).
  No code change
  ([\#52](https://github.com/NewGraphEnvironment/crate/issues/52)).

## crate 0.14.0 (2026-11-06)

- [`crt_table_fingerprint()`](https://newgraphenvironment.github.io/crate/reference/crt_table_fingerprint.md)
  fingerprints a subclass of `Date` or `POSIXct`, such as data.table’s
  `IDate`, as its base class, so a table read with `data.table::fread()`
  gets the same fingerprint as the same table read any other way, in
  [`crt_receipt_write()`](https://newgraphenvironment.github.io/crate/reference/crt_receipt_write.md)
  and in
  [`crt_receipt_compare()`](https://newgraphenvironment.github.io/crate/reference/crt_receipt_compare.md)’s
  re-read alike. The class must end in the base class, on numeric
  storage; a column carrying an extra attribute is still refused, and
  every plain `Date` and `POSIXct` column keeps its canonical form
  ([\#49](https://github.com/NewGraphEnvironment/crate/issues/49)).

## crate 0.13.0 (2026-11-06)

- `crt_receipt_write(file =)` names the receipt inside `dir` (default
  `receipt.json`), so outputs that share a directory keep one receipt
  each. A name with a path separator, or not ending `.json`, is refused,
  and so is one the filesystem resolves to a file the receipt hashes (a
  part, a config file or the lockfile), which the write would otherwise
  replace
  ([\#47](https://github.com/NewGraphEnvironment/crate/issues/47)).

## crate 0.12.1 (2026-11-06)

- The package title is now “Canonical Schemas and Data Governance for
  Changing Data”, saying what crate is for rather than whose it is
  ([\#45](https://github.com/NewGraphEnvironment/crate/issues/45)).

## crate 0.12.0 (2026-11-06)

crate holds the provenance receipt: one `receipt.json` per output, in
one shape any language can write, saying what the output is, how it was
made, what came out, and where and when. Any rebuild can then be
compared with its reference copy and answered `identical`, `equivalent`
within a declared tolerance, or `different`, naming each field that
differed
([\#43](https://github.com/NewGraphEnvironment/crate/issues/43)). See
[`vignette("receipt")`](https://newgraphenvironment.github.io/crate/articles/receipt.md).

- The contract: a JSON Schema published at
  `https://newgraphenvironment.github.io/crate/receipt/v1.0.0/schema.json`;
  `recipe_id`, a SHA-256 over the RFC 8785 canonical JSON of the recipe;
  a table fingerprint over a declared canonical form; and test vectors
  in `inst/extdata/receipt/vectors/v1.0.0/` that every implementation
  runs (Python’s, in stacs, among them).
- [`crt_receipt_write()`](https://newgraphenvironment.github.io/crate/reference/crt_receipt_write.md)
  computes the ids, fingerprints and digests and writes the receipt;
  [`crt_receipt_read()`](https://newgraphenvironment.github.io/crate/reference/crt_receipt_read.md)
  and
  [`crt_receipt_validate()`](https://newgraphenvironment.github.io/crate/reference/crt_receipt_validate.md)
  read and check one;
  [`crt_receipt_keys()`](https://newgraphenvironment.github.io/crate/reference/crt_receipt_keys.md)
  reads a package’s declaration of its recipe, tables and tolerances.
- [`crt_receipt_compare()`](https://newgraphenvironment.github.io/crate/reference/crt_receipt_compare.md)
  gives the verdict, deciding what a difference in each field does from
  a per-field register (`inst/extdata/receipt/register.csv`). Supplied
  with both builds’ tables, it re-reads them, checks each against its
  receipt, and accepts cells within tolerance.
- [`crt_table_fingerprint()`](https://newgraphenvironment.github.io/crate/reference/crt_table_fingerprint.md)
  hashes a table’s values;
  [`crt_schema_fingerprint()`](https://newgraphenvironment.github.io/crate/reference/crt_schema_fingerprint.md)
  still hashes its column names and types.
- [`crt_receipt_migrate()`](https://newgraphenvironment.github.io/crate/reference/crt_receipt_migrate.md)
  reads link’s `manifest.json` and floodplains’ `provenance.json` as
  receipts through a mapping table that also lists STAC’s keys.
- A `receipt:` STAC field schema (`receipt:recipe_id`) is published
  beside `lidarbc:` and `las:`.

## crate 0.11.0 (2026-10-31)

`nge/fish_data` reads NGE individual fish data from any season to one
set of 29 columns with the same types, so seasons stack and a PIT-tagged
fish can be followed between them
([\#6](https://github.com/NewGraphEnvironment/crate/issues/6)). It is
the first `nge` entry
[`crt_ingest()`](https://newgraphenvironment.github.io/crate/reference/crt_ingest.md)
reads: `crt_ingest("nge", "fish_data", path)` takes the 2023 individual
fish files and the 2024 onward field sheet. Names follow the provincial
FISS individual fish template and the field form (`species`,
`length_mm`, `weight_g`, `haul_number_pass_number`), 2023 PIT tags
written into `comments` are read into `pit_tag_id`, and `date` is an ISO
day. See the [decision
entry](https://github.com/NewGraphEnvironment/crate/blob/main/decisions/nge/20261031_fish_data_canonical.md).

## crate 0.10.0 (2026-10-31)

- The schemas README now names the data consolidation umbrella
  ([\#38](https://github.com/NewGraphEnvironment/crate/issues/38)) as
  the home of the QC rules that will read `values` and `range`, in place
  of the issue it replaced. No code change.

## crate 0.9.0 (2026-10-31)

The five fish passage field forms have canonical schemas:
`nge/form_pscis`, `form_fiss_site`, `form_monitoring_fish_passage`,
`form_monitoring_general` and `form_monitoring`
([\#13](https://github.com/NewGraphEnvironment/crate/issues/13)). Each
says what every form column means: its type, units, allowed values,
range, what a photo path is relative to, and what a null means. The
meaning is taken from the field definitions the forms are built from, by
`data-raw/forms_derive-schemas.R`. Each schema also lists the form’s
known versions with the fingerprint a capture of each produces. See the
[decision
entry](https://github.com/NewGraphEnvironment/crate/blob/main/decisions/nge/20261030_form_schemas_fish_passage.md).

- [`crt_schema_fingerprint()`](https://newgraphenvironment.github.io/crate/reference/crt_schema_fingerprint.md)
  is now the one definition of a capture’s `schema_version`. It hashes
  the joined string’s bytes rather than R’s serialization of it, so
  tables harvested before this release carry different values until they
  are harvested again.
- [`crt_schema_cols()`](https://newgraphenvironment.github.io/crate/reference/crt_schema_cols.md),
  [`crt_schema_grade()`](https://newgraphenvironment.github.io/crate/reference/crt_schema_grade.md)
  and
  [`crt_schema_variant()`](https://newgraphenvironment.github.io/crate/reference/crt_schema_variant.md)
  return a schema’s column meanings, which records meet each of its
  grades, and which known version each record was captured with.
- [`crt_schema_conform()`](https://newgraphenvironment.github.io/crate/reference/crt_schema_conform.md)
  warns, with class `crate_unknown_fingerprint`, on a fingerprint the
  schema does not list.
- [`crt_schema_read()`](https://newgraphenvironment.github.io/crate/reference/crt_schema_read.md)
  no longer drops part of a schema that contains non-ASCII text when R
  runs in a C locale.
- `citation("crate")` and `CITATION.cff` carry the package’s Zenodo
  concept DOI, which resolves to every archived release.

## crate 0.8.0 (2026-10-20)

`nge/discharge/fwa/v1/segment_daily` declares the columns of the daily
discharge wet publishes beside `segment_monthly`
(NewGraphEnvironment/wet#99): one row per FWA segment, source and day of
a 365-day common year, keyed by `doy` in place of `month`. Its
description says what the days are for each source, and how they relate
to the published months
([\#33](https://github.com/NewGraphEnvironment/crate/issues/33)).

- `segment_monthly`’s `period` note now says both sources are 1981-2010,
  as they have been since NewGraphEnvironment/wet#103.

## crate 0.7.0 (2026-10-12)

`nge/discharge/fwa/v1/segment_monthly` and
`nge/discharge/fwa/v1/watershed_monthly` declare the columns of the
per-segment and per-watershed discharge that wet publishes
(NewGraphEnvironment/wet#7). They are the first entries keyed by a
**dataset ID**, `<variable>/<network>/<version>/<unit>_<timebase>`, the
same string that names the data’s S3 prefix and Postgres table
([\#31](https://github.com/NewGraphEnvironment/crate/issues/31)).

- A registry row’s schema must now sit at
  `schemas/<source>/<file_name>.yaml`; every existing row already did.
  See the [decision
  entry](https://github.com/NewGraphEnvironment/crate/blob/main/decisions/nge/20261012_dataset_id_keys.md).

## crate 0.6.1 (2026-10-12)

Every PR and every push to `main` now runs `R CMD check` and the whole
test suite
([\#11](https://github.com/NewGraphEnvironment/crate/issues/11)). Before
this, nothing ran the suite in CI.

- The check fails on warnings. Every run prints its skipped tests, and a
  skip for a reason other than the six expected ones adds a warning to
  the run summary.
- Those six tests need the source tree, which `R CMD check` does not
  have, so a second pass runs the suite from the checkout, where any
  skip fails the run.
- `CITATION.cff` is no longer in the built package.

## crate 0.6.0 (2026-10-11)

`lidarbc` v1.1.0 adds `lidarbc:datetime_unknown`, a boolean that is
`true` when neither LidarBC’s file name nor its path carries a date, so
the item’s `datetime` is a placeholder. stac-elevation-bc’s 2,288 albers
items will carry it once their rewrite
(NewGraphEnvironment/stac_dem_bc#2) publishes. The schema is at
`https://newgraphenvironment.github.io/crate/stac/lidarbc/v1.1.0/schema.json`
([\#26](https://github.com/NewGraphEnvironment/crate/issues/26)).

- v1.0.0 is unchanged and stays published for the items that name it.
  This is the first version added under the never-edit rule.

## crate 0.5.0 (2026-10-10)

crate now publishes JSON Schemas for the custom fields NGE’s STAC
catalogues write, starting with `lidarbc:` (LidarBC’s objectstore paths
and file names) and `las:` (the LAS format’s version and point format),
at
`https://newgraphenvironment.github.io/crate/stac/<prefix>/v1.0.0/schema.json`
([\#23](https://github.com/NewGraphEnvironment/crate/issues/23)).

- An item lists the URL in `stac_extensions`, and pystac then checks
  each field’s type: a point format of 11 or an unknown `lidarbc:` field
  fails validation.
- A released version is never edited. A change is a new version beside
  it, and the site build fails if a version already on `gh-pages` would
  change or disappear. See the [decision
  entry](https://github.com/NewGraphEnvironment/crate/blob/main/decisions/nge/20261010_stac_field_schemas.md).

## crate 0.4.0 (2026-09-02)

`nge/track_sessions` declares the four columns a crew fills in when they
stop recording — `track_name`, `track_type`, `track_description`,
`named_by` — and `nge/track_annotations` becomes the table of overrides
for them.

- The four are optional strings. An rfp-deployed tracking layer carries
  them (new upstream variant `mergin-tracking-rfp-2026-08`); a layer the
  plugin created on its own, or a GPX import, does not, and still
  conforms. A layer carrying some but not all is drift the reader must
  abort on — crate sees a frame, not a variant.
- `track_annotations` now carries `track_name`, `track_type` and
  `track_description`, same names and types as the captured columns, and
  drops `notes`. The rule, stated once: a non-key annotation column
  sharing a captured column’s name overrides it where non-`NA`,
  `coalesce(annotation, captured)`. A reader that assigns instead of
  coalescing blanks every unannotated session, which is why the rule is
  written down rather than left to each consumer.
- `track_type` is an open string; the value list is the capture tool’s
  convention, recorded in the variant description and not enforced. See
  the [decision
  entry](https://github.com/NewGraphEnvironment/crate/blob/main/decisions/nge/20260902_track_naming_captured_and_overridden.md)
  for why captured beats annotated and why the annotation table was
  reshaped rather than extended.

## crate 0.3.0 (2026-09-01)

`nge/form_capture` gains `source_version`, the upstream version a record
was captured at.

- Deliberately a column rather than a consumer-side manifest field,
  which is the opposite of the usual rule. That rule exists because
  stamping the upstream’s *current* version on every row churns a
  snapshot’s bytes for reasons unrelated to the data; a per-row capture
  version is fixed at capture and never moves. It is also what keeps
  `(project, form, source_version, record_id)` unique once a rebuild has
  restarted `record_id` at 1.
- `schema_version` now documents **how it is computed** — `<n>-<digest>`
  over sorted `name:type` pairs of the capture’s own columns, hashing a
  joined string rather than a vector. Two producers computing it
  differently would give two genuinely different vintages the same
  version by accident, so the rule belongs with the declaration rather
  than with each caller.

## crate 0.2.0 (2026-09-01)

New `schema_only` entry `nge/form_capture`: the envelope every captured
field-form record carries — `project`, `form`, `record_id`,
`schema_version`, `captured_at` — and nothing about what any observation
means.

- Vintage is a column, not a filename. Two shapes of one form are one
  logical table, distinguished by `schema_version`; a column absent from
  the older vintage is null there and `schema_version` says why, which
  is what separates “not asked” from “not answered”.
- Per-form column meaning is still
  [\#13](https://github.com/NewGraphEnvironment/crate/issues/13). The
  envelope leans on
  [`crt_schema_conform()`](https://newgraphenvironment.github.io/crate/reference/crt_schema_conform.md)’s
  documented floor-not-ceiling behaviour, so a form’s own columns pass
  through untouched until
  [\#13](https://github.com/NewGraphEnvironment/crate/issues/13) defines
  them. See the [decision
  entry](https://github.com/NewGraphEnvironment/crate/blob/main/decisions/nge/20260901_form_capture_envelope.md)
  for why an envelope rather than waiting, and why `harvested_at` is not
  a column.

## crate 0.1.0 (2026-08-24)

crate can now declare a canonical shape for data it does not read, and
can type a column as an instant.

- [`crt_schema_conform()`](https://newgraphenvironment.github.io/crate/reference/crt_schema_conform.md)
  takes a data frame you already have and holds it to a registered
  canonical schema.
  [`crt_ingest()`](https://newgraphenvironment.github.io/crate/reference/crt_ingest.md)
  calls it rather than reimplementing validation and typing, so a file
  and a caller-supplied frame get identical treatment.
- New canonical type `datetime`. It never moves an instant: a `POSIXct`
  has its timezone attribute stamped to UTC rather than converted,
  because several readers return correct UTC instants carrying no
  timezone label and “correcting” the rendering injects a real
  whole-hour error into every join.
- The registry gains a `kind` column. `schema_only` entries declare a
  shape crate does not read;
  [`crt_ingest()`](https://newgraphenvironment.github.io/crate/reference/crt_ingest.md)
  aborts on them naming
  [`crt_schema_conform()`](https://newgraphenvironment.github.io/crate/reference/crt_schema_conform.md).
- First `schema_only` entries: `nge/track_sessions`,
  `nge/track_vertices` and `nge/track_annotations`, the canonical shape
  of a GPS track. See the [decision
  entry](https://github.com/NewGraphEnvironment/crate/blob/main/decisions/nge/20260824_track_canonical_two_tables.md)
  for why a track is two tables and why annotations are a third.
- `test-crt_registry_integrity.R` walks the registry and the schemas
  directory rather than a hand-written list, so a row without a YAML, a
  YAML without a row, or a declared type nothing implements fails the
  suite.

## crate 0.0.2 (2026-04-29)

Schema-as-contract scope settled and Convention C naming locked in (see
[crate#4](https://github.com/NewGraphEnvironment/crate/issues/4)).

- Every function in the crate namespace now prefixed `crt_*`,
  family-namespaced (`crt_schema_*`, `crt_registry_*`, `crt_handler_*`).
- New `crt_schema_*` family:
  [`crt_schema_read()`](https://newgraphenvironment.github.io/crate/reference/crt_schema_read.md)
  (load YAML by relative path),
  [`crt_schema_apply()`](https://newgraphenvironment.github.io/crate/reference/crt_schema_apply.md)
  (canonical type enforcement),
  [`crt_schema_validate()`](https://newgraphenvironment.github.io/crate/reference/crt_schema_validate.md)
  (required-cols enforcement).
- [`crt_ingest()`](https://newgraphenvironment.github.io/crate/reference/crt_ingest.md)
  now validates required cols and enforces canonical types after handler
  dispatch — schema YAML is the single source of truth.

## crate 0.0.1 (2026-04-28)

Initial release. Source-explicit dispatcher (`crt_ingest`) plus
first-instance handler for `bcfp/user_habitat_classification` (handles
both pre-2026-04-26 long and current 2026-04-26 wide upstream variants →
canonical wide).
