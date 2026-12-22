# lane123-2 Poitou redispatch

**Verdict: DISCHARGED. The redispatch had already happened
before this lane ran — run 51171411826 (created
2026-12-22T21:13:36Z, head 7b34ab4 = the fix commit itself)
completed success; this lane did NOT dispatch a duplicate.
slot.log harvested to
drafts/lane123_2_poitou_slot51171411826.log: EXIT:0,
elapsed_seconds: 104, max RSS 4480172 kB, 11/11 #print axioms
standard [propext, Classical.choice, Quot.sound], sorryAx/error
grep 0. hC + checkBDDFMargin_spec + margin_certT10sub +
delta_le_5_of_linkage_t10sub + budget_t10sub +
delta_class_le_of_linkage + budget_of_linkage all clean.
delta_paid still t9 only (gamma/arch/m1/linkage owed per
lane122 report); closes=0.**

## Verification chain
- Original slot 51170042640: kind=lean,
  target=drafts/lane122_poitou_fix.lean, head 3d37337,
  inner timeout 7200 (`timeout 7200 lean -j1 -s65536 ...`
  in slot.log), EXIT:1, 2 direction bugs :898/:979
  (drafts/lane122_poitou_fix.md).
- Fix commit 7b34ab4 corrected both in-tree (hf rw direction
  now :897 `rw [witnessTermLowerK_eq ...]`; hprod difference
  now :981 `poitouCeilingUpper cert - certWeightLower cert`).
  Fix is ancestor of local+remote head 88b7b30 on
  Goormaghtigh.goormaghtigh_conjecture.R1.H2 (ls-remote
  verified).
- Dedupe before dispatch: recent heavy-slot runs listed;
  newest run 51171411826 head 7b34ab4 was checked via
  `gh run view --log` — target drafts/lane122_poitou_fix.lean,
  i.e. the redispatch already existed and succeeded. No
  duplicate dispatched by this lane.
- Artifact heavy-slot-log downloaded (TMPDIR under
  ~/workspace; /tmp is 99% full), slot.log quoted below.

## slot.log key lines (verbatim)
```
kind: lean
target: drafts/lane122_poitou_fix.lean
head: 7b34ab45a892f1e6ada856aa60715a9478067197
'PoitouLinkageNs.delta_class_le_of_linkage' depends on axioms: [propext, Classical.choice, Quot.sound]
'Lane118PoitouSubset.check_certT10sub' depends on axioms: [propext, Classical.choice, Quot.sound]
'PoitouBDDF.checkBDDFMargin_spec' depends on axioms: [propext, Classical.choice, Quot.sound]
'Lane118PoitouSubset.margin_certT10sub' depends on axioms: [propext, Classical.choice, Quot.sound]
'Lane118PoitouSubset.delta_le_5_of_linkage_t10sub' depends on axioms: [propext, Classical.choice, Quot.sound]
'Lane118PoitouSubset.budget_t10sub' depends on axioms: [propext, Classical.choice, Quot.sound]
elapsed_seconds: 104
EXIT:0
```
Remaining warnings only: linter :119-120, push_neg deprecated
:975. No errors.

RESULT lane123_2_poitou run=51171411826 headSha=7b34ab4 target=drafts/lane122_poitou_fix.lean EXIT:0 axioms_standard=11/11 sorryAx=0 errors=0 hC_discharged=1 spec_margin_delta_budget_clean=1 duplicate_dispatch_by_this_lane=0 delta_paid=t9_only closes=0
EXIT:0

## Friction footer
- Trouble: brief said "NOT redispatched" but run 51171411826
  (head=fix commit) already existed — brief state was stale
  by ~15 min. Rule: dedupe-check recent runs + identify
  target via `gh run view --log` grep before every dispatch,
  even when brief asserts not-dispatched. Measure: zero
  duplicate dispatches this lane.
- Trouble: artifact download failed "no space left on
  device" — /tmp tmpfs 99% full (318M lane118_assembly9
  etc.). Rule: always TMPDIR=~/workspace/... for
  `gh run download`. Worked immediately on retry.
- What worked: slot.log harvest priced verdict exactly
  (11/11 standard, EXIT:0, 104s, RSS 4480172 kB).
