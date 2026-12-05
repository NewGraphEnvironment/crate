# Receipt mapping, v1.2.0

How an older provenance record's fields become a receipt's, and how a receipt's fields become a STAC
item's ([crate#43](https://github.com/NewGraphEnvironment/crate/issues/43), versioned in
[crate#58](https://github.com/NewGraphEnvironment/crate/issues/58); the STAC rows executed and
pinned in [crate#59](https://github.com/NewGraphEnvironment/crate/issues/59) and
[crate#60](https://github.com/NewGraphEnvironment/crate/issues/60); an input linked from the item in
[crate#88](https://github.com/NewGraphEnvironment/crate/issues/88), and the `assets` argument's own
refusals tabled in [crate#65](https://github.com/NewGraphEnvironment/crate/issues/65)).

| file | what it is |
|---|---|
| `mapping.csv` | `source_format`, `source_field`, `receipt_key`, `transform`, `stac_key`, `note`: one row per field of each older format, and the `STAC item` rows |
| `stac.json` | the vectors for the `STAC item` rows: each case is a receipt and the item fields it maps to, or a refusal |

`mapping.csv` is published at
`https://newgraphenvironment.github.io/crate/receipt/mapping/v1.2.0/mapping.csv`.

**`stac.json`**: each case is `{name, receipt, assets, receipt_asset, receipt_sha256, expected,
error}`.

- `assets` maps an asset key to its href relative to the item, which is the path a part is keyed by.
- `receipt_asset` and `receipt_sha256` are the key of the asset that links the receipt and the
  SHA-256 of the published receipt's bytes, or `null`.
- Where `error` is `null`, the item fields are `expected`: `stac_extensions` (an array, in order),
  `properties`, `assets` and `links` (an array, in order: empty when no input has an href).
  Compare them as canonical JSON (RFC 8785), so member order within an object does not matter.
- Where `error` is a code, the implementation must refuse the case with that code, and `expected`
  is `null`. Compare codes, never messages.

| code | refused |
|---|---|
| `block_not_object` | the receipt, or a block or entry it reads (`output`, `recipe`, `result`, `context`, `recipe.code` and each entry, `result.parts` and each part, `recipe.inputs` and a linked input's entry, `context.inputs`), present but not an object, `null` included: never read as absent |
| `receipt_version_unknown` | `output.receipt_version` is not `1.0.0`, the form this mapping reads, or is missing |
| `recipe_id_missing` | `recipe.recipe_id` null or missing on a receipt that was not migrated (no `output.migrated_from`), whose item would read as migrated |
| `recipe_id_on_migrated` | `recipe.recipe_id` set on a migrated receipt |
| `recipe_id_not_sha256` | `recipe.recipe_id` not exactly 64 lower-case hex digits |
| `time_not_utc` | `context.time` missing, null, not the form's pattern, or not a real instant (a month, a day that month has, hours 00-23, minutes and seconds 00-59) |
| `version_not_string` | a `recipe.code` entry's `version` that is not a non-empty string (null and missing are left out) |
| `repo_name_empty` | a `recipe.code` entry with an empty name, which would key `processing:software` |
| `assets_not_named` | an asset with an empty key (in R also: `assets` not a named character vector, or a key given twice, which a JSON object cannot carry) |
| `href_empty` | an asset whose href is empty |
| `href_not_a_part` | an asset whose href names no part |
| `part_sha256_not_sha256` | that part's `sha256` not exactly 64 lower-case hex digits |
| `bytes_not_whole` | that part's `bytes` not a whole number of at least 0 |
| `input_href_not_string` | a `context.inputs` entry's `href` present and not null, and not a non-empty string |
| `input_href_not_url` | that `href` not a URL a reader can fetch: it must start `http://`, `https://` or `s3://`, in lower case; then a host (the authority, up to the first `/`, `?` or `#`) that is not empty and holds no `@`, so no credentials; then, optionally, a path, query or fragment; with no ASCII space or control character (U+0001 to U+0020, U+007F) anywhere, to the end of the string. So a relative path, a local path, a `file:` URI, an empty host (`https:///Users/...`), a trailing newline and `user:password@` or `token@` are refused |
| `input_not_in_recipe` | a `context.inputs` entry with an `href` whose name `recipe.inputs` lacks, the empty name included: a link names an input of the recipe |
| `input_sha256_not_sha256` | a linked input's `recipe.inputs.<name>.sha256`, present, not exactly 64 lower-case hex digits |
| `input_bytes_not_whole` | a linked input's `context.inputs.<name>.bytes`, present and not null, not a whole number of at least 0 |
| `receipt_asset_not_string`, `receipt_asset_empty` | the receipt asset's key not a string, or empty |
| `receipt_asset_in_assets` | the receipt asset's key also an asset's |
| `receipt_asset_without_digest`, `digest_without_receipt_asset` | one of `receipt_asset` and `receipt_sha256` without the other |
| `digest_not_sha256` | `receipt_sha256` not exactly 64 lower-case hex digits |

A SHA-256 is exactly 64 lower-case ASCII hex digits: a pattern that also matches before a trailing
newline (Python's `$` with `re.match`) or any Unicode digit (`\d`) is not enough.

**Links.** Each input whose `context.inputs.<name>` records an `href` is a link `{rel:
"via", href, title: <name>}`, in the order of the names by Unicode code point (UTF-8 byte
order, which is what Python's `sorted` gives, and R's radix sort over each name's UTF-8 bytes). It carries `file:checksum`, the
multihash of `recipe.inputs.<name>.sha256`, only when the recipe identifies the input by its
sha256, and `file:size` only when `context.inputs.<name>.bytes` is recorded. The file extension is
listed when an asset or a link carries a `file:` field. The relation is IANA's `via`, "the source of
the information", not STAC's `derived_from`, which names a STAC entity: a client resolving
`derived_from` links as items (pystac's `Item.get_derived_from()`) would fail on a source file.

What is read, in this order, for each name of `context.inputs` (itself an object, or refused):
the entry, which when it is not an object records no href and is skipped, since `context.inputs`
is open and a writer may keep a digest there as a string; its `href`, which when missing or `null`
leaves the entry unlinked and the rest of it unread (its `bytes` included); the `href`'s type, then
whether it is a URL; `recipe.inputs`, read only now, for a linked input, and its entry for the name, both
objects or refused; that entry's `sha256` when the key is present, where `null` is refused like any
other value that is not a SHA-256, since it is identity (a `null` `href` or `bytes` is read as
absent); and `bytes`. The `sha256` names exactly the bytes the `href` serves. The URL is context,
never identity: a writer that must not publish an input's location leaves its `href` out. The
`sha256` of an input with an `href` hashes exactly the bytes the `href` serves, so an input whose
`sha256` is a digest of its content rather than its file bytes (as the `inputs.{input}.hash` row
above maps an older record's) records no `href`. The `href` is published verbatim, so it must be
the input's public, unsigned URL: a signed query (a
pre-signed S3 or SAS URL) cannot be told by its shape from any other, and is not refused.

**Which cases.** A few cases show the mapping's rules on the worked case. The rest are generated:
every path the mapping reads (each `STAC item` row's receipt key, every ancestor of it, and
`output.receipt_version` and `output.migrated_from`), each in every state that reaches its guard:
absent, `null`, the wrong type, empty, and each way its value can be malformed. A case changes one
path, its `recipe_id` recomputed for a change inside the recipe, so it is refused for that path
alone. A string receipt is not a case: crate's R reads a string as a path. Each
`assets` value is a string, its href; any other type is outside the contract.

**What a reading checks.** The values it publishes, the keys it publishes, and what decides them:
`output.receipt_version`, `output.migrated_from` (by its presence, as the form schema's `if` does),
`recipe.recipe_id` and `context.time`. It does not validate the rest of the receipt; validate it
against the form schema for that. A `version` that is missing reads as `null`, since the item is the
same either way. The receipts are I-JSON (RFC 7493), which RFC 8785 requires, so a duplicated key is
outside the contract: parsers disagree on which copy they keep. So is a string holding U+0000:
jsonlite, which crate's R reads with, ends the string there, and Python keeps it
([crate#89](https://github.com/NewGraphEnvironment/crate/issues/89)).

Read the receipts' numbers as the hashing vectors in `inst/extdata/receipt/vectors/v1.0.0/`
describe.

The rows that differ from earlier versions are listed in the changelog at
`https://newgraphenvironment.github.io/crate/receipt/CHANGELOG.md`. A released version is never
edited: a row change, or a code change that moves a value in `stac.json`, is a new version
directory beside this one. `data-raw/receipt_vectors.R` in crate's repository writes `stac.json`.
