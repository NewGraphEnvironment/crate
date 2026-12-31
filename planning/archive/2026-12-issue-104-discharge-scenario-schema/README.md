# A schema for wet's scenario flows per segment (#104)

What was reviewed: the branch that registers `discharge_scenario/fwa/v1/segment_monthly` and takes the promise of scenario
partitions out of `discharge/fwa/v1/segment_monthly`. There is no plan here because the work is one phase of
NewGraphEnvironment/wet#406, whose plan holds the decisions; this directory keeps the review rounds.

## The review

Five rounds (`review-round1.md` to `review-round5.md`), three of them enumerations. Every finding was a sentence true only of
part of what it named: five in round 1, one in round 2, five in round 3, three in round 4. The last three were cut, not
reworded, and round 5 checked the 38 sentences the cut touched or left leaning on it and found nothing. No finding was in the
schema's columns. crate's whole suite passed on the third round's fixes (31 files, 3,307 expectations).
