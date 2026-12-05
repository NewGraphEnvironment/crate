# Task: Receipt: where an input's URL goes, and whether inputs are mirrored onto the STAC item (#88)

**If done:** a catalogue item can say which source file it was made from, with that file's sha256, in names every writer shares, so a STAC client sees the source without opening the receipt. **If never:** the source stays inside `receipt.json` only, and each catalogue that wants it on the item coins its own field.

The air photo catalogue's receipt work has, for every item, one source file with no receipt of its own: the BC thumbnail JPG its COG was warped from, fetched from a public URL. The contract puts that file's identity at `recipe.inputs.<name>.sha256`, but it does not say where the URL goes, or whether the item shows the input. That catalogue is holding off on coining a field until crate decides.

## Context from exploration

- `context.inputs` is `{"type": "object"}` in form v1.0.0 (`inst/extdata/receipt/schema/v1.0.0/schema.json`), and `crt_receipt_write()` passes it through (`R/crt_receipt_write.R:451`). So `context.inputs.<name>.href` is valid in every v1.0.0 receipt today. **No form change and no register change**: the register's `context.inputs` row is already `record`.
- STAC file extension v2.1.0, which `crt_receipt_stac()` already declares, validates `file:*` fields on Links as well as on Assets (checked against its schema.json, 2026-12-05).
- A mapping row change is a new mapping version (`pkgdown/assets/receipt/CHANGELOG.md`), so this becomes **mapping v1.2.0**. #65 also needs one, so it is folded in. #62 had planned to use v1.2.0 for form v1.1.0, so its body has to be renumbered to v1.3.0.

## Decided at the gate (owner, 2026-12-05)

- **Option (b).** The URL goes in `context.inputs.<name>`. Mapping v1.2.0 writes each input that has a URL as a link (rel `via`, below). Option (c)'s "public only" rule adds nothing, since the receipt is published beside the item and any URL in it is public anyway. A writer keeps a URL private by not recording it.
- **The key is `href`**, STAC's own word, so the mapping row needs no rename.
- **The link's rel is `via`** (owner, 2026-12-05, after the plan review): IANA's "source of the information". STAC defines `derived_from` as a link to a STAC entity, and pystac's `Item.get_derived_from()` resolves each as an Item and raises on a JPG. A coined word (`derived_via`) is neither registered nor a URI; the PROV URI was precise but rarely filtered on. This supersedes "derived_from" everywhere below.
- **#65 is folded in.** Its two codes (`assets_not_named`, `href_empty`) get table rows and a case each in mapping v1.2.0, and the PR closes #65 too.

Decided in the plan (mechanism, by the agent at plan time):
- Link shape: `{rel: "via", href, title: <input name>, file:checksum?, file:size?}`. `file:checksum` is the multihash of `recipe.inputs.<name>.sha256` and appears only for a sha256 input. A `recipe_id`, `version_id` or `none` input that has an href still gets a link, with no checksum. `file:size` comes from `context.inputs.<name>.bytes` and appears only when that is recorded. Links are ordered by input name, sorted by code point (`method = "radix"`), so two implementations produce the same array.
- An input with no `href` is not mirrored, which keeps every existing case's expected output unchanged apart from the new `links` member.
- New refusal codes: `input_sha256_not_sha256` (added in Phase 1: a malformed `recipe.inputs.<name>.sha256` that a checksum would be read from, as `part_sha256_not_sha256` is for a part), `input_href_not_string` (`href` present but not a non-empty string), `input_not_in_recipe` (an `href` under a name `recipe.inputs` lacks, so the checksum would be a guess), and `input_bytes_not_whole`. A `context.inputs` or `context.inputs.<name>` that is not an object gets the existing `block_not_object`.
- `crt_receipt_stac()` returns a `links` element (an unnamed list, empty when there are none). The file extension URL is declared when any asset *or link* carries a `file:*` field.
- The case shape in `stac.json` is unchanged, and `expected` gains `links`.

## Phase 1: Tests first
- [x] `tests/testthat/test-crt_receipt_stac.R`: cases that fail until Phase 2 lands: an input with href and sha256 gives one link with checksum and title; `bytes` gives `file:size`; an input with no href gives no link; a `version_id` input with href gives a link without a checksum; the links come out in input-name order; each new refusal code fires; the file extension is declared for a link alone; and `assets_not_named` and `href_empty` (#65) are refused.
- [x] Mutation check: remove the href guard and the order sort, and confirm the tests go red.

## Phase 2: `crt_receipt_stac()` maps inputs
- [x] `R/crt_receipt_stac.R`: read `context.inputs` (with `stac_block`), check each entry, build `links`, and extend the extension-URL rule. Roxygen gets a "Links" bullet under "What it mirrors" and the new codes under "Refusals". Point it at mapping v1.2.0.
- [x] `receipt_mapping_version()` → `"1.2.0"` (`R/crt_receipt_write.R:211`), and update the roxygen paths in `R/crt_receipt_migrate.R` and `R/crt_receipt_write.R` (the `context$inputs` doc says `href` and `bytes`).
- [x] `devtools::document()`, then `lintr::lint_package()`, comparing per line against main.

## Phase 3: Mapping v1.2.0 and its vectors
- [x] `inst/extdata/receipt/mapping/v1.2.0/`: `mapping.csv` is v1.1.0's plus one `STAC item` row for `links[derived_from]` (receipt keys `context.inputs[*].href`, `recipe.inputs[*].sha256` with `multihash`, `context.inputs[*].bytes`) and a note giving the rules above. `README.md` adds the `links` member and the five codes. v1.1.0 is left untouched.
- [x] `data-raw/receipt_vectors.R`: worked cases for inputs (a sha256 input with href and bytes; one without bytes; a version_id input; no href; two inputs out of name order), path-state cases for `context.inputs`, `context.inputs.<name>`, `.href` and `.bytes`, and the two #65 cases. Then regenerate `stac.json` into v1.2.0.
- [x] `tests/testthat/test-crt_receipt_vectors.R`: the paths derived from `mapping.csv` cover the new row; add v1.2.0's `mapping.csv` sha256 to the frozen-file list.
- [x] `data-raw/receipt_vectors_crosscheck.py`: its own reading of the links row, and run it over v1.2.0 (and again over v1.1.0, which must still pass).
- [x] Publish: `pkgdown/assets/receipt/mapping/v1.2.0/mapping.csv`, plus a CHANGELOG `## mapping v1.2.0` entry (the links row, `href` and `bytes` in `context.inputs`, the five codes, no form or register change).

## Phase 4: Docs
- [x] `vignettes/receipt.Rmd`: mapping section → v1.2.0, with one worked input (thumbnail URL, sha256, bytes) shown as its item link.
- [x] `research/provenance_receipt.md`: `context.inputs` table row (`href`, `bytes`), a decision paragraph (URL is context, never identity; mirrored as `derived_from`; why "public only" is moot), and the Verified line.
- [x] `CLAUDE.md` status: one clause saying inputs are linked (rel `via`) since #88. `NEWS.md`: written by `/gh-pr-merge` at release, as every entry is a version heading.

## Phase 5: Cross-repo follow-ups (our repos)
- [x] Open a stacs issue so `receipt.stac_fields` runs mapping v1.2.0's `stac.json`, covering links and #65's two codes.
- [x] Edit #62's body to renumber its mapping version from v1.2.0 to v1.3.0.
- [x] Edit #88's body with a `## Decisions` section recording the three gate decisions.

## Owed at the end (reported, done after merge)

- [ ] Comment on the air photo catalogue's receipt issue that crate's answer has shipped in mapping v1.2.0 (key `context.inputs.<name>.href`), in words, after the release tag.

## Validation

- [x] Tests pass (`devtools::test()`), including the frozen-file sha256 test for v1.0.0 and v1.1.0.
- [x] `/code-check` clean (`/code-check branch` once over the branch).
- [x] PWF checkboxes match landed work.
- [ ] `/planning-archive` on completion.

How each change is proved:
- `pkgdown::check_pkgdown()`, plus a local vignette render.
- `python -I data-raw/receipt_vectors_crosscheck.py` passes on mapping v1.1.0 and v1.2.0.
- Every v1.1.0 case's `expected` under v1.2.0 matches except for the added empty `links`: diff the two `stac.json` files with `links` stripped.
