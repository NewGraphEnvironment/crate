# Plan review for #88 (Plan agent, spawned 2026-12-05T17:35:13Z, read the tree mid-Phase 3)

Findings as reported, each with the verdict reached by probing.

| # | kind | finding | verdict |
|---|---|---|---|
| 1 | Blocker | `context.inputs.<name>` that is not an object refused as `block_not_object`; knowledge publishes `context.inputs.evidence_md5` as a string (R/grade_receipt.R, origin/HEAD), so every knowledge grade receipt would be refused under v1.2.0 | **Confirmed** by reading knowledge. Fix: an entry that is not an object is not linked (it records no href); `context.inputs` itself must be an object. Case added |
| 2 | Gap | one mapping row cannot carry three receipt keys | Already three rows in the tree; plan text corrected |
| 3 | Gap | v1.2.0 `stac.json` must be pinned too | Already pinned |
| 4 | Gap | test hard-codes the STAC keys and `[*]` → `walks.csv` | Already extended |
| 5 | Gap | generator needs a base with an input | Already `b1i` |
| 6 | Gap | empty asset key needs a sentinel | Already `empty_asset_key()` |
| 7 | Gap | six codes, not five; v1.2.0 README `block_not_object` row | Plan already amended in Phase 1; README row lists the new blocks |
| 8 | Ordering | (a) bad `bytes` with no href not refused; (b) `recipe.inputs` read even with no href | (a) Pinned with a case, both implementations skip. (b) Made lazy in R and Python: `recipe.inputs` read only for a linked input; pinned with a case |
| 9 | Gap | an empty input name: R's `x[[""]]` is NULL, so `block_not_object` for the wrong reason | **Confirmed**. Fix: entries read by position; an href under `""` is refused `input_not_in_recipe` (the form forbids an empty recipe input name). Case added |
| 10 | Gap | crosscheck must branch on version | Already branches on the directory's version |
| 11 | Ordering | bump and `mapping.csv` in one step | Landed one commit apart (6b5ee95 then f109b58); the tree between them failed migrate. Noted, not rewritten |
| 12 | Assumption | `input_not_in_recipe` justified wrongly; a migrated receipt's `sha256` may be a content digest | Rationale reworded ("a link names an input of the recipe"). Migrated branch **declined**: `crt_receipt_migrate()` never writes `context.inputs`; the README states that `href` names exactly the bytes the sha256 hashes |
| 13 | Assumption | what an href may be; `derived_from` means a STAC entity | Relative or local path: refuse an href with no URI scheme, `input_href_not_absolute`. `derived_from`: **confirmed** (STAC best-practices: "URL to a STAC Entity"; pystac 1.16.1 `Item.get_derived_from()` resolves each link as an Item and raises). Put to the owner |
| 14 | Gap | sort order untested beyond ASCII | Case added with a BMP-private-use-range name and an astral one, which UTF-16 order would swap |
| 15 | Gap | assets values other than strings | README states an `assets` value is a string; other types outside the contract |
| 16 | Scope | other v1.1.0 mentions: stac/receipt README, research doc, vignette | Folded into Phase 4 |
| 17 | Acceptance | links never validated in an item | Schema test now builds the item with its links |
| 18 | Acceptance | what is already right | Noted |
