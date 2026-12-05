# Changelog

The provenance receipt contract has three published parts, each versioned on its own
([crate#58](https://github.com/NewGraphEnvironment/crate/issues/58)):

| part | what it decides | carried by | published at |
|---|---|---|---|
| form | the fields a receipt has | every receipt, as `output.receipt_version` | `receipt/v<X.Y.Z>/schema.json` |
| register | what a difference in each field does to a comparison's verdict | every comparison, as `register` | `receipt/register/v<X.Y.Z>/register.csv` |
| mapping | how an older record's fields become a receipt's, and how a receipt's fields become a STAC item's | nothing yet: neither a migrated receipt nor an item names the mapping version it was built under | `receipt/mapping/v<X.Y.Z>/mapping.csv` |

Rules:

- **A released version is never edited.** A change is a new version directory beside the old
  one, and the old one stays, because receipts and comparisons already made name it.
- **Any row change in the register is a new register version.** A row whose `action` changes
  changes published verdicts.
- **Any row change in the mapping is a new mapping version.** It changes what a migrated
  receipt or a STAC item holds.
- **A form change brings a register change**, because the register has one row per field of
  the form. A register or mapping change leaves the form alone, so it never moves the number
  a receipt carries.
- **Each register version names the form version it covers.**
- **A change in the code that reads a part is a change in that part.** A comparison's verdict
  also depends on rules in code (when a fingerprint difference is `within`, what makes a recipe
  unknown), a migration on the mapping's transforms, and an item on the code that executes the
  mapping's STAC rows. A code change that moves any expected value in a register version's
  `compare.json` or a mapping version's `stac.json`, or changes what a mapping transform produces,
  is a new register or mapping version, even when no row changes.

## mapping v1.2.0 (2026-12-05)

A receipt's inputs reach the item, and the `assets` argument's own refusals are tabled
([crate#88](https://github.com/NewGraphEnvironment/crate/issues/88),
[crate#65](https://github.com/NewGraphEnvironment/crate/issues/65)). The rows for older records and
the v1.1.0 `STAC item` rows are unchanged: every v1.1.0 case gives the same item under v1.2.0,
with an empty `links` beside it. The form and the register are unchanged: `context.inputs` was
already an open object, recorded and never identity.

- Where an input was read from goes in `context.inputs.<name>.href`, and its size in
  `context.inputs.<name>.bytes`. The URL is context, never identity: the input's identity stays in
  `recipe.inputs.<name>`.
- Three new rows: each input whose context records an `href` is a STAC link, `rel` `via`,
  titled with the input's name, in the order of the names by code point. The `href` is an http,
  https or s3 URL. It carries `file:checksum` (multihash) when the recipe identifies the input by its `sha256`,
  and `file:size` when its bytes are recorded. An input with no `href`, or whose context entry is
  not an object, is not linked, and `recipe.inputs` is read only for a linked input; a writer that
  must not publish where an input lives leaves its `href` out.
- The relation is IANA's `via` (the source of the information), not STAC's `derived_from`, which
  names a STAC entity and which clients resolve as one.
- The file extension is listed when a link carries a `file:` field, as well as an asset.
- New refusal codes: `input_href_not_string`, `input_href_not_url`, `input_not_in_recipe`,
  `input_sha256_not_sha256` and `input_bytes_not_whole`; and `assets_not_named` and `href_empty`, which crate's code already
  raised and the table and the vectors lacked.
- `stac.json`'s `expected` gains `links`, an array.

## mapping v1.1.0 (2026-11-10)

The `STAC item` rows now say what an implementation must do where v1.0.0 was silent, and
`stac.json` pins it ([crate#59](https://github.com/NewGraphEnvironment/crate/issues/59),
[crate#60](https://github.com/NewGraphEnvironment/crate/issues/60)). The rows for older records are
unchanged, so a migration under v1.1.0 holds what it held under v1.0.0.

- A migrated receipt (`output.migrated_from`) leaves `receipt:recipe_id` out; an item never
  publishes a null identity. A `recipe_id` missing on any other receipt is refused, since its item
  would read as migrated, and so is one set on a migrated receipt.
- `context.time` is required, and must be a real instant.
- The receipt must be of form v1.0.0 (`output.receipt_version`).
- A value the item publishes is checked against the form schema, and a block or entry that is
  present but not an object, `null` included, is refused rather than read as absent.
- A refusal has a code, which `stac.json` gives and an implementation is compared by.
- A repository whose `version` is null is left out of `processing:software`, and with none versioned
  the property is left out.
- A part no asset names is not mirrored, and two assets may name one part. An asset whose href
  names no part is an error, never a guessed or omitted checksum.
- A new row: the asset that links the receipt carries `file:checksum`, the multihash of SHA-256 over
  the published receipt's bytes, which the writer returns, never from a part. It carries no
  `file:size`, deliberately.
- `stac.json`, installed beside `mapping.csv`: receipts and the item fields each maps to, or a
  refusal.

## register v1.0.0 (2026-11-09)

First published at a versioned URL. It covers form v1.0.0. The rows are the ones crate has
shipped since v0.12.0, unchanged.

## mapping v1.0.0 (2026-11-09)

First published at a versioned URL. The rows are the ones crate has shipped since v0.12.0,
unchanged.

## form v1.0.0 (2026-11-05)

First release. See [crate#43](https://github.com/NewGraphEnvironment/crate/issues/43).
