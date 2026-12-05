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
