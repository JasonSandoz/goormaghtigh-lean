# lane131_2 DOCS FOLD — lane130_9 hunks applied at head 58a1236

Verdict: H2 OPEN, closes=0, delta_paid=t9 only, promotions=0,
C19 span 5/6, judgement ~86%/~60% unchanged. Docs fold only;
no git commit, no Lean/GHA by this lane.

## Hunk check vs head 58a1236 (none pre-applied, none skipped)

Commit 58a1236 added lane130 artefacts (incl. lane130_9 hunk
draft itself) but touched none of the five docs: STATUS still
lane129 headline (fields=6), OBLIGATIONS top delta
lane124+125+126, plan/README top fold lane123-1, agents.md top
note lane123-1, no lane129/130 friction section. All 6 hunks
applied (STATUS headline + addendum, OBLIGATIONS delta, plan
fold, README delta, agents.md section); zero duplicates skipped.

## Adaptations from draft (draft was written at ba7e9c1, pre-verification)

1. Head updated ba7e9c1 -> 58a1236 in all five docs.
2. Moonshot265: draft said UNVERIFIED pending lane130-1.
   Superseded in tree: `drafts/lane130_1_moonshot265_verify.md`
   LIVE_CONFIRMED (42 checks EXIT:0, p=7 kills 32/32 missing
   coset c5+c6=1), commit 58a1236 message same. Folded as
   LIVE narrow, GRH-presupposed (kernel identification,
   certifyMode=0), span 5/6, not a sixth generator, no
   span/delta_paid/cond2 row moves.
3. Lane128 delta/arch fixes: draft said fixes owed lane130-3.
   At 58a1236 lane130-3 fixes are in tree
   (lane128_3/5/7 edited; RESULT lean_checked=pending_dispatch).
   Folded as fixes in tree UNCHECKED pending dispatch, slot
   EXIT:1 verdicts stand, no blind redispatch.
4. BridgeInputs fields=5: Variant A kept. No evidence in tree
   that bridge recheck 51204205704 completed
   (`drafts/lane130_2_harvest.md`: IN_PROGRESS, no verdict).
   Every doc says fields=5 in-tree only, not checked-quotable,
   pending 51204205704 RESULT+EXIT:0. closed_small_assembly
   discharge (51200947078 EXIT:0) kept distinct from bridge check.
5. agents.md: draft's four friction rules verbatim plus one
   added rule (fold all five docs in one turn / verify brief
   vs tree), from lane130_9's own friction footer.

## Diff stat (this lane, 5 docs)

```
 OBLIGATIONS.md | 21 +++++++++++++++++++++
 README.md      | 19 +++++++++++++++++++
 STATUS.md      | 22 ++++++++++++++++++++--
 agents.md      | 39 +++++++++++++++++++++++++++++++++++++++
 plan.md        | 21 +++++++++++++++++++++
 5 files changed, 120 insertions(+), 2 deletions(-)
```
Plus this report `drafts/lane131_2_docs.md` (untracked).
Pre-existing shared-tree dirt (drafts/__pycache__ deletions,
untracked logs) untouched, not this lane's.

## Stale-contradiction verification (grep)

- New heads of STATUS/OBLIGATIONS/plan/README all state:
  H2 OPEN, closes=0, delta_paid t9 only, promotions=0,
  C19 span 5/6, fields=5 pending 51204205704, moonshot265
  LIVE narrow GRH-presupposed.
- Bad-claim grep over top 60 lines of the four status docs
  (`moonshot265.*UNVERIFIED`, `fields=5 checked`,
  `closes=[1-9]`, solved claims, excluding negations):
  no matches (grep exit 1).
- Older folds below (fields=6/7, lane123-1 etc.) remain as
  superseded history under explicit "supersedes below where
  conflict" banners, per draft instruction; not deleted.
- OBLIGATIONS row 16 closed_small_t OPEN untouched (discharged
  field was closed_small_assembly, different field).

RESULT lane131_2_docs hunks_applied=6/6 duplicates_skipped=0 docs=STATUS,OBLIGATIONS,plan,README,agents head=58a1236 closes=0 delta_paid=t9_only promotions=0 span=5/6 moonshot265=LIVE_narrow_GRH_presupposed fields=5_pending_bridge_51204205704
EXIT:0

## Friction footer
- Trouble: hunk draft was one generation stale on two facts
  (moonshot265 unverified, lane128 fixes owed) because head
  moved ba7e9c1->58a1236 after drafting. Fix applied: verified
  each hunk claim against lane130_1/2/3 artefacts + commit
  stat before applying, adapted wording, recorded deviations
  above instead of applying verbatim. Rule added to agents.md.
- Trouble: shared tree has large pre-existing pycache/log dirt;
  diff stat scoped to the five owned docs to keep signal clean.
- Guessed: nothing; bridge verdict explicitly pending, no
  checked claim made without in-tree evidence.
