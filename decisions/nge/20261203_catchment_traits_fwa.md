# Catchment traits per stream segment: a dataset with no time step

**Date:** 2026-12-03
**Schemas:** `schemas/nge/catchment/fwa/v1/segment_traits.yaml`

## Decision

wet publishes, for every BC Freshwater Atlas stream segment, the eight
catchment traits its whole-station temperature baseline reads at its stations,
with the point a prediction is made at, as one tree, `catchment/fwa/v1`, with
one dataset, `segment_traits`. It is registered under its dataset ID, as the
discharge and air temperature datasets are (`20261012_dataset_id_keys.md`), and
its parts sit under the same Hive keys
(`scenario=historical/forcing=ERA5-Land/source=wet_upstream`).

## Trigger

NewGraphEnvironment/wet#249: a model that predicts stream temperature from
catchment traits, fitted at stations, needs the same traits at every segment it
predicts, and a network model needs one prediction point per segment.

## What this bends, and why

- **A dataset with no time step.** The traits are upstream means of the
  DEM, of position and of 1981-2010 snow normals, and accumulated areas: one
  value per segment. The name keeps the
  `<unit>_<timebase>` shape, the second word naming what a row holds, as
  `air_temperature/fwa/v1/segment_cell` does (`20261127_air_temperature_fwa.md`).
- **`catchment` as the variable.** The tree holds several variables (elevation,
  position, snow, area, glacier and lake cover), all properties of what lies
  upstream of a segment. One tree keeps them under one manifest and one
  receipt; a variable each would need eight trees rebuilt in step.
- **`forcing=ERA5-Land`.** Two of the eight are means of ERA5-Land snow
  normals, so the key names that product, as the discharge datasets' balance
  names `climr`. The other six come from the DEM, the 30-arcsecond grid's
  cell centres and the Freshwater Atlas.
- **`source=wet_upstream`.** The producing step, wet's upstream accumulation,
  in the `<word>_<word>` form wet's part parser accepts.

## Alternatives considered

- **`catchment_traits/fwa/v1/segment_static`**: the same length; "static" says
  less than "traits" about what a row holds.
- **A shorter `source`** (`wet_sums`), so a small example tree could be bundled
  in wet under R's 100-byte tarball path limit: wet's example builds its tree
  in a temporary directory instead.
- **Waiting for #68's rename of `nge`**: the dataset moves with the two
  published trees if the rename goes ahead; each manifest names its schema at a
  release tag, which keeps resolving.

## Consequences

- wet's build conforms each part with
  `crt_schema_conform(df, "nge", "catchment/fwa/v1/segment_traits")`.
- New traits are new columns; a redefined trait is a new version.

## References

- NewGraphEnvironment/crate#85
- NewGraphEnvironment/wet#249, NewGraphEnvironment/wet#270
