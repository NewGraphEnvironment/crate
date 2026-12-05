# Progress — Read form history through mm (#87)

## Session 2026-12-05

- Plan-mode exploration — phases approved by user
- Created branch `87-read-form-history-through-mm` off origin/main
- Scaffolded PWF baseline from issue #87 with approved phases
- Next: start Phase 1

## Phases 1-4, 2026-12-05

- Phase 1: mm 0.2.1 installed and healthy; the baseline `write` with main's script reproduces the committed outputs; cache records and the baseline `versions.rds` backed up in the scratchpad.
- Phase 3 (landed before Phase 2's results; nothing it changed touched what Phase 2 read): the script reads through mm (f40f68c); plan review folded in (fa128b5).
- Phase 2: mm's changesets and rebuilt-file fetches match the cached history on every count (5805e04).
- Phase 4: `read` and `write` through mm give the same outputs as the baseline on every key; the new fetch path exercised on one rebuilt and one whole file.
- Next: Phase 5, the research note.

## Phase 5 and review, 2026-12-05

- Phase 5: the research note says the history is read through mm (6701293).
- `/code-check branch`: five rounds, ended on an enumeration (review-verdict.md). Round 1 restored the refusal of a file pushed whole whose bytes differ (proved with a mocked fetch). Rounds 2-5 corrected claims, among them "never match": 87 geodiff versions came back unrebuilt, filed in mm as mm#14. Round 3 caught a local path in a round file, folded into its commit before any push.
- Next: `/planning-archive`, then `/gh-pr-push`.
