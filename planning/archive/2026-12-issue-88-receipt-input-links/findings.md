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

## /code-check enumeration (2026-12-05, after round 3)

Mechanism (round 3): the vectors and the Python crosscheck read one JSON value the same way, so whatever R does outside that value (encoding marks, the session locale, in-memory state) is invisible to both. The candidate set by construction: every operation the link code applies to an input name, on every combination that state can take.

- Operations on a name in `crt_receipt_stac()`: the order (`order()` on `stac_name_bytes()`), the recipe lookup (`match()` on `stac_name_bytes()` both sides), and the positional reads `cin[[k]]` and `inputs[[at]]`. Nothing else reads a name; the refusal messages interpolate it only as text.
- States: the context's name and the recipe's name each marked UTF-8, unknown (UTF-8 bytes) or latin1, under `en_US.UTF-8` and `C`: 3 × 3 × 2 = 18, over six names (ASCII, é, decomposed e + U+0301, U+FF21, an astral emoji, A), latin1 where representable.
- Result (`planning/archive/2026-12-issue-88-receipt-input-links/enum/names_marks_locales.R`): 18 of 18 give code-point order and find every input. A first probe built names with `paste0()` and round-tripped them through `jsonlite::write_json()`; under C both translate through the native encoding, which produced 3 apparent differences belonging to the probe, not the code.
- The href guards under C: `test-crt_receipt_stac.R`'s accepted and refused hrefs (a non-ASCII path included) pass under `LC_ALL=C` and UTF-8.

## /code-check enumeration, the href guard (after round 4)

Round 4 showed the vectors pinned only one userinfo form, so a looser second implementation passed all 215 cases. The href guard is now one pattern in each reading, and the vectors carry a state for each part of the URL grammar it reads (scheme, authority: userinfo, empty host, port; path, query, fragment; space, tab, newline, DEL, non-ASCII): 30 states for `context.inputs[thumbnail].href`, 227 cases in all, R and Python agreeing on every one. `planning/archive/2026-12-issue-88-receipt-input-links/enum/href_mutants.py` runs nine weaker patterns a second implementation might write (round 1's scheme-only check, userinfo unchecked, `user:password@` only, `@` checked up to `/` only, an empty host, spaces, an upper-case scheme, `file:`, a tab) against the vectors: every one gives at least one mismatch (14, 3, 2, 1, 4, 1, 1, 5, 1). Each example the README's `input_href_not_url` row names as refused is one of those states, refused.

Round 4's enumeration audit: the name is also published, as the link's `title`, as given; under C a caller's `jsonlite::toJSON()` writes an unknown-marked name as escape text, which is the caller's writer, as the R checklist says to leave it. The probe compares hrefs; titles follow the same order. Mixed marks within one block measured in both locales: code-point order.
