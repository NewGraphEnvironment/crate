# Discharge under an emissions pathway: a tree of its own, not more partitions

**Date:** 2026-12-31
**Schemas:** `schemas/nge/discharge_scenario/fwa/v1/segment_monthly.yaml`, `schemas/nge/discharge/fwa/v1/segment_monthly.yaml`

## Decision

wet publishes mean monthly and annual flow under an emissions pathway as a tree
of its own, `discharge_scenario/fwa/v1`, registered under its dataset ID. Its
one dataset, `segment_monthly`, has the nine columns of
`discharge/fwa/v1/segment_monthly`, and one rule that differs: the default row
(`pick`) is one per segment, month, scenario **and period**.

`discharge/fwa/v1` holds the historical scenario alone.

## Trigger

NewGraphEnvironment/wet#398 publishes flow on the Fraser's segments from PCIC's
twelve gridded CMIP5 runs, for four 30-year periods.

## What this departs from

`20261012_dataset_id_keys.md` expected projections as more partitions of the
same dataset, and `discharge/fwa/v1/segment_monthly` said so in its `scenario`
key and its `period` note. No such partition was ever published, so no reader
loses one. The wording is taken out, and no column of a published dataset
changes.

## Why a second tree

- **A tree is published whole.** One manifest lists every part, and an upload
  removes what it does not list. In one tree, each later build of the past
  would have to carry the scenario parts or delete them.
- **The default row's rule differs.** A scenario holds several periods, so one
  default per segment, month and scenario cannot hold there. Two rules in one
  dataset would leave a reader of the past to know about the other.
- **It can be withdrawn** without touching the flows people already read.

## Names

- **Scenarios** are spelled as PCIC spells them in its run names: `rcp45` and
  `rcp85` for CMIP5, `ssp245` and `ssp585` for CMIP6.
- **`source` is `pcic_gridded`:** whose model made the water, beside
  `pcic_routed`. That wet accumulates it is in the description.
- **`forcing` is a model as PCIC spells it, or `ensemble`,** the median over the
  scenario's models. The run's member is in the published manifest.
- **`period` is the label `YYYY-YYYY`,** both ends counted. 2070 is in both
  2041-2070 and 2070-2099, so that every period is 30 years.

## Alternatives considered

- **New `scenario=` partitions of `discharge/fwa/v1/segment_monthly`:** one
  address for past and future, at the cost of the two points above.
- **A dataset beside it in the same tree:** the same shared uploads.
- **A column for the change from 1981-2010:** a reader subtracts two rows, and
  nothing stored can then disagree with the flows.

## Consequences

- wet conforms each part with
  `crt_schema_conform(df, "nge", "discharge_scenario/fwa/v1/segment_monthly")`.
- The routed CMIP6 runs for the coast, Columbia and Peace join this tree as
  other scenarios, with a `source` of their own.

## References

- NewGraphEnvironment/crate#104
- NewGraphEnvironment/wet#398 and wet's `research/pcic_scenarios.md`
