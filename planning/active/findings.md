# Findings — Receipt: where an input's URL goes, and whether inputs are mirrored onto the STAC item (#88)

## Issue context

**If done:** a catalogue item can say which source file it was made from, with that file's sha256, in names every writer shares, so a STAC client sees the source without opening the receipt. **If never:** the source stays inside `receipt.json` only, and each catalogue that wants it on the item coins its own field.

The air photo catalogue's receipt work (receipts for the air photo catalogue) has, for every item, one source file with no receipt of its own: the BC thumbnail JPG the COG was warped from, fetched from a public URL. The contract places its identity as `recipe.inputs.<name>.sha256`. Two things it does not say:

1. **Where the input's URL goes.** `recipe.inputs.<name>` takes exactly one of `recipe_id`, `version_id`, `sha256` or `none`. The URL is not identity, so it is not recipe; is it `context.inputs.<name>`, or somewhere else?
2. **Whether an input is mirrored onto the STAC item.** Mapping v1.1.0 maps `receipt:recipe_id`, `processing:*` and each part's `file:checksum`, and maps no input. A STAC `derived_from` link carrying the input's URL, `file:checksum` (sha256 multihash) and `file:size` is one option. Another is to leave inputs to the receipt alone.

Options as we see them:
- (a) URL in `context.inputs.<name>`; no item field. The receipt is the only record.
- (b) As (a), plus a mapping row writing each URL-bearing input as a `derived_from` link with `file:checksum` and `file:size`.
- (c) As (b), but only for inputs a package declares public.

Whichever is chosen, it needs a test vector, and stacs' `receipt.stac_fields` follows it.

Related: #80 (a file made from several photos has no way to name them) is the same question for several inputs.

## Exploration (2026-12-05)

- Form v1.0.0 leaves `context.inputs` an untyped object; the writer passes it through, so `href` and `bytes` there need no form version.
- Register v1.0.0 has `context.inputs,record`, so a difference in an href is recorded, never a refusal.
- File extension v2.1.0's schema applies `#/definitions/fields` to `links` items of an Item, so `file:checksum` and `file:size` on a `derived_from` link validate.
- Mapping version is a constant, `receipt_mapping_version()` in `R/crt_receipt_write.R`; `crt_receipt_migrate()` reads its `mapping.csv` through it, so v1.2.0 must carry v1.1.0's older-record rows unchanged.
- `tests/testthat/test-crt_receipt_vectors.R` pins the sha256 of every published `mapping.csv` (frozen versions) and derives the STAC paths from `mapping.csv`.
- #62 (form v1.1.0) names mapping v1.2.0 for itself; #65 (two untabled refusal codes) needs a mapping version too.

## Errors Encountered

| Error | Resolution |
|-------|------------|
