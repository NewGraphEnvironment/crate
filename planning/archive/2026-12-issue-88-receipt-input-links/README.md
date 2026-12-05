## Outcome

Receipt mapping v1.2.0 answers #88. Where an input was fetched goes in `context.inputs.<name>.href`, with its size as `bytes`. These are context, never identity. `crt_receipt_stac()` publishes each such input as an item link with rel `via`, titled with the input's name, carrying `file:checksum` from `recipe.inputs.<name>.sha256` and `file:size` from `bytes`. No form or register change was needed: `context.inputs` was already an open, recorded object.

The owner chose option (b), the key `href`, and folding in #65, whose two `assets` refusal codes are now tabled and pinned. After the Plan review found that STAC defines `derived_from` as a link to a STAC entity, and that pystac's `get_derived_from()` raises on anything else, the owner chose rel `via` in its place.

What was learned:
- **Prose rules the readers never checked.** The rule that R and Python agree caught every difference in logic. It could not catch R-side state the JSON vectors never carry (encoding marks, the session locale, jsonlite's writer and reader), or a property neither reading was told to check (credentials in a URL, an empty host).
- **Released data constrains the guards.** knowledge already publishes a string in `context.inputs`, so an entry there that is not an object is skipped rather than refused.
- **An href is now one URL pattern per reading**, refusing a local path, a `file:` URI, credentials and an empty host. The vectors carry a state for every part of the URL grammar, so a looser implementation fails them.

Follow-ups: a stacs issue to bring `receipt.stac_fields` to v1.2.0; #89, the receipt reader cutting a string at U+0000; and #62, renumbered to mapping v1.3.0.

## Measurement

- **Vectors:** `stac.json` grew from 142 cases (v1.1.0) to 227 (v1.2.0). Every v1.1.0 case gives the same item under v1.2.0, apart from an empty `links`, checked case by case. The Python crosscheck reports 0 mismatches on both versions.
- **Review:** `/code-check branch` ran four rounds, with 4, 2, 2 and 3 findings, all fixed. Rounds 2, 3 and 4 each found a defect inside the previous round's fix: locale-dependent `enc2utf8()`, the lookup matching raw names while the order used byte keys, and the vectors pinning one userinfo form only. The loop ended on an enumeration:
  - Input names over 3 × 3 encoding marks and 2 locales: 18 of 18 combinations give code-point order and find every input. A first probe reported 3 differences. They came from the probe's own `paste0()` and `jsonlite::write_json()` translating names under C, not from the code.
  - The href guard over 30 URL-grammar states: nine weaker patterns are each caught by the vectors, with 14, 3, 2, 1, 4, 1, 1, 5 and 1 mismatches.
- **Tests:** the full suite has 3275 passes, 0 failures and 0 skips. The receipt tests pass under `LC_ALL=C` and en_US.UTF-8. `test-crt_receipt_write.R`'s "file names the receipt" test errors under `LC_ALL=C`, on main too, so it predates this branch.

## Evidence

`planning/archive/2026-12-issue-88-receipt-input-links/enum/*` holds the name and href enumerations, run from the package root. `review-*.md` beside this README holds each round's findings.

## Owed

- Comment on the air photo catalogue's receipt issue that crate's answer has shipped in mapping v1.2.0 (key `context.inputs.<name>.href`), in words, after the release tag.

Closed by: the pull request for branch 88-receipt-where-an-input-s-url-goes-and-wh
