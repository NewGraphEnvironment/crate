# A published dataset is keyed by its dataset ID

**Date:** 2026-10-12
**Schemas:** `schemas/nge/discharge/fwa/v1/segment_monthly.yaml`, `schemas/nge/discharge/fwa/v1/watershed_monthly.yaml`

## Decision

A dataset NGE publishes as files is registered under its **dataset ID**, a path
of the form `<variable>/<network>/<version>/<unit>_<timebase>`, used verbatim as
the `file_name`. The first two are `discharge/fwa/v1/segment_monthly` and
`discharge/fwa/v1/watershed_monthly`, the per-segment and per-watershed
discharge wet publishes. The schema YAML sits at
`schemas/<source>/<file_name>.yaml`, so for these it is nested
(`schemas/nge/discharge/fwa/v1/segment_monthly.yaml`). A registry-integrity test
now holds every row to that path rule.

The same ID is the S3 prefix (`s3://fresh-bc/discharge/fwa/v1/segment_monthly/`)
and, with the variable as the schema and the rest joined by `_`, the Postgres
table (`discharge.fwa_v1_segment_monthly`). One identifier, one rule, no lookup.

## Trigger

wet#7 publishes discharge, and the design settled on 2026-10-12 expects more
datasets of the same shape: CMIP6 projections, water temperature and oxygen
saturation from PCIC's hydromosaic, other groups' estimates (Poisson
Consulting), possibly a national network (CHN). (Projections came as a tree of
their own instead: `20261231_discharge_scenario_fwa.md`.) Each needs its column contract
somewhere, and a flat name such as `discharge_fwa_segment` would have needed a
mapping to the bucket and the database written down per dataset.

## Rationale

- crate places no constraint on `file_name` or `schema_yaml`
  (`crt_registry_entry()` matches the string; `crt_schema_read()` resolves any
  bundled path), so nothing in crate changes.
- Every existing row already satisfied `schema_yaml ==
  schemas/<source>/<file_name>.yaml`. Making it a tested rule means anyone
  holding a dataset ID finds its schema without reading the registry.
- The version in the ID is the *schema* version. Data are overwritten within
  it; a renamed or redefined column is a new version and a new YAML beside the
  old one, which stays for readers of the old files.
- **A correction stays inside the version** (added 2026-12-25, crate#98). A
  column is published for a quantity (a segment's upstream area) and made by a
  recipe (the area at its polygon's outlet). Where the recipe gives some rows
  another thing than that quantity, mending those rows does not redefine the
  column: its readers want the mended value at the address they already read,
  and the column's note says how each row is now made. A column whose quantity
  changes is redefined, and is a new version. It is a correction only when
  the column's name, type and units stay, every row outside the fault keeps its
  value, and the rows that changed can be told apart in the data, by an optional
  column where nothing already there does it. The publisher keeps the earlier
  parts until every dataset made from the same quantity is mended too.
  The first is `log_area` in `catchment/fwa/v1/segment_traits`; the second, below,
  is the water balance's flow in the segment discharge tables.
- The Hive keys in the published path (`scenario`, `forcing`, `source`) are
  described, not declared: they are not columns in the files, and
  `crt_schema_conform()` is applied to a file's frame before it is written.

## Alternatives considered

- **Flat names** (`discharge_fwa_segment`): readable, but a second naming scheme
  beside the bucket's, kept in step by hand.
- **A `wet` source family**: crate's `source` names who the data belong to;
  these are NGE's published products, which `nge` already means. The producing
  tool is recorded in the published manifest and in the `source` Hive key.

## Consequences

- wet's publish script conforms each part with
  `crt_schema_conform(df, "nge", "discharge/fwa/v1/segment_monthly")`.
- A new published dataset is a new YAML at its ID's path and a registry row.
- `crt_files(source = "nge")` now mixes table names (`track_sessions`) and
  dataset IDs. Both obey the path rule.

## Correction, 2026-12-26: the balance's flow on a segment measured further down its river

`segment_monthly` and `segment_daily` read a segment's upstream area at the
outlet of the polygon the lookup gives it. On the segments
`20261203_catchment_traits_fwa.md` describes, that outlet is further down the
river. There `wet_balance`'s `q_m3s` now stands on the main-flow tree's area at
the segment, and the new optional column `area_source`, directly after
`coverage`, reads `mainflow_tree` on those rows and `polygon` on every other.

- **Only that flow moves.** Every other value, `pick` among them, and every
  other row stays as it was.
- **The balance keeps the polygon's depth of runoff.** Its `runoff_mm` and
  `coverage` are still those of everything upstream of the polygon's outlet,
  since nothing works out the segment's own.
- **`pcic_routed` is not adjusted yet.** fwapg shares the flow generated above
  each of PCIC's outlets out by the same polygon areas
  (NewGraphEnvironment/fwapg#68), so most of its flows on those segments are at
  the polygon's outlet, as the area its depth is over is. Dividing them by the
  segment's own area would have given a depth of neither place. Where a segment
  holds one of PCIC's own outlets the share is the whole, and only the depth is
  over the polygon's area. Its rows read `polygon`, and `pick` compares its
  flow with the balance's at the polygon's outlet.
- **`watershed_monthly` has no such column:** its rows are the polygons.

## References

- NewGraphEnvironment/crate#31, NewGraphEnvironment/crate#98, NewGraphEnvironment/crate#100
- NewGraphEnvironment/wet#364, NewGraphEnvironment/wet#374, NewGraphEnvironment/wet#387,
  NewGraphEnvironment/fwapg#68
- NewGraphEnvironment/wet#7 and wet's `research/discharge_publish.md`
