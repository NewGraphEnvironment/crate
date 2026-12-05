# Progress — Receipt: where an input's URL goes, and whether inputs are mirrored onto the STAC item (#88)

## Session 2026-12-05

- Plan-mode exploration — phases approved by user
- Created branch `88-receipt-where-an-input-s-url-goes-and-wh` off origin/main
- Scaffolded PWF baseline from issue #88 with approved phases
- Next: start Phase 1
- Phase 1: tests for input links and #65's codes in `test-crt_receipt_stac.R`; 7 tests red as written (the #65 test passes already: the code has both codes, the contract lacks them). Added `input_sha256_not_sha256` to the plan's codes.
- Phase 1 mutation check, in a scratch copy: no href guard → "no href" test red; no sort → the order test red.
- Phase 2: `crt_receipt_stac()` builds `links`; `receipt_mapping_version()` is 1.2.0; roxygen and an example of a linked input. Touched files lint clean against main (two test-helper lints fixed). Migrate and the vector-schema test error until Phase 3 installs mapping v1.2.0.
- Phase 3: mapping v1.2.0 (`mapping.csv` = v1.1.0's rows plus three link rows; README with the links rule and six new codes). Generator: 200 cases (142 before), and every v1.1.0 case comes out identical apart from an empty `links`, checked case by case. Python crosscheck: 0 mismatches on v1.1.0 (142), v1.2.0 (200) and the hashing vectors. Published copy and CHANGELOG entry; vectors, STAC, migrate and schema tests pass.
- Plan review landed (`review-88.md`). Fixed: an entry of `context.inputs` that is not an object is skipped (knowledge publishes a string there), `recipe.inputs` read only for a linked input, entries read by position (an empty name is `input_not_in_recipe`), href must be an absolute URI (`input_href_not_absolute`), and a code-point order case that UTF-16 order would swap. 207 cases; crosscheck agrees on all, and v1.1.0's 142 are unchanged. Open: the link's `rel`, since STAC defines `derived_from` as a link to a STAC entity, and pystac's `Item.get_derived_from()` raises on anything else.
- Owner chose rel `via` for the input link. Renamed throughout, then regenerated (207 cases) and re-pinned v1.2.0; the crosscheck shows 0 mismatches on v1.1.0 and v1.2.0, and the receipt tests are green.
- Phase 4: vignette (input example under STAC items, v1.2.0 paths, rendered locally), research doc (context.inputs row, decision paragraph, v1.2.0 paths, Verified line), `pkgdown/assets/stac/receipt/README.md`, CLAUDE.md status. NEWS left to /gh-pr-merge.
- Phase 5: stacs follow-up filed in stacs (mapping v1.2.0 in receipt.stac_fields); #62 body renumbered to mapping v1.3.0; #88 body gains ## Decisions.
- /code-check branch round 1: 4 fragile findings, all fixed. An href must be an http, https or s3 URL with no ASCII space or control character (`input_href_not_url`, replacing the scheme-only check, which let a `file:` URI through); the mapping.csv note names the URL refusal and the skipped entry; input bytes states drop 2^53, which jsonlite writes as a smaller safe integer; input names are put in UTF-8 and ordered as bytes. 213 cases, crosscheck 0 mismatches.
- /code-check round 2: 2 fragile findings, both fixed. enc2utf8() on a name marked unknown rewrote it as escape text in a non-UTF-8 session (inside round 1's fix): now only latin1 names are converted, and the tests pass under LC_ALL=C and UTF-8. U+0000: jsonlite cuts a string there, so the README puts it outside the contract beside duplicated keys, and the URL rule's range starts at U+0001. The reader defect is filed as #89.
