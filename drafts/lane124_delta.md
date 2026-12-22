# lane124-2 delta consumption — t14 S-witness slot FAIL EXIT:1, 2-line fix priced

**Verdict: H2 OPEN, closes=0, delta_paid=t9 only — unchanged.
Next delta field chosen t14; its committed Lean artefact was
dispatched once on ref and FAILED EXIT:1 (117s) on exactly 2
errors, both `decide` free-variable errors in non-load-bearing
examples (:2803,:2807). Everything load-bearing passed:
sIdeal kind/clause, WitnessData Sfin/sIdeal_id, sWitnessesT14
validity decide, delta_le_5_of_linkage_t14 + budget_t14, and
13/13 #print axioms standard [propext, Classical.choice,
Quot.sound], no sorryAx. Exact 2-line patch priced below;
not applied/redispached (no-commit scope: fixed target must be
committed by coordinator before a slot can see it). Even after
PASS, delta_paid=0 at t14: hC (170496-entry prefix) + linkage
gamma/arch/m1 + sIdeal_id discharge owed.**

## Field choice (t10/t12/t14/t15/t16)
- t10: done — hC discharged run 51171411826 EXIT:0, axioms
  11/11 (drafts/lane123_2_poitou.md).
- t11/C13 (brief context, now superseded): delta2 #eval-only
  EXIT:0 (51170624170/51170634301); chunked-hC lane_next files
  now both PASS — t11 run 51180694468 EXIT:0 elapsed 805s,
  C13 run 51180700754 EXIT:0 elapsed 237s, axioms 8/8 standard
  each (harvested this lane). hC discharged t11/C13 subsets;
  delta_paid still 0 there (linkage owed).
- t12 (+2.183851 incl-S_lb), t15 (+2.488271 record-level
  78490 records), t16 (+2.216737, 412437 records): alpha
  artifact-only/partial in-repo (lane118_delta.md,
  alpha_in_extract=0), no Lean cert. Not next.
- t14 (+2.1440 incl-S scorer, cert-shape FP +0.952883,
  excl-S -1.262255): alpha in-repo, S-witness artefact
  committed slot-owed. **Chosen.**

## Artefact + dispatch (once, deduped)
drafts/lane123_9_deltaconsume.lean 2858L sha256
c9a7e56ee0652801782356efa4817bdafed042c6b6cc84a714bae4e6e94b379a
(matches lane123_9_deltaconsume.md), on ref, remote=local head
03f0deadc58242ab12ceedea30969e510191e923, sorry/native_decide/
admit grep 0. No banked slot for this target; completed recent
runs identified by target (51182627109 t18bridge, 51180700754
lane_next_delta_c13, 51180705836 lane_next_coleman);
in-progress targets unidentifiable via gh until completion.
```
gh workflow run heavy-slot.yml --ref \
  Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean \
  -f target=drafts/lane123_9_deltaconsume.lean \
  -f inner_timeout_seconds=7200 -f timeout_minutes=180
```
Run 51183223930 head 03f0dea created 2026-12-22T22:11:41Z.
slot.log extract: drafts/lane124_delta_slot.log.

## slot.log key lines (verbatim)
```
kind: lean
target: drafts/lane123_9_deltaconsume.lean
head: 03f0deadc58242ab12ceedea30969e510191e923
drafts/lane123_9_deltaconsume.lean:2803:50: error: Expected type must not contain free variables
drafts/lane123_9_deltaconsume.lean:2807:49: error: Expected type must not contain free variables
'Lane123DeltaT14.delta_le_5_of_linkage_t14' depends on axioms: [propext, Classical.choice, Quot.sound]
'Lane123DeltaT14.budget_t14' depends on axioms: [propext, Classical.choice, Quot.sound]
Maximum resident set size (kbytes): 4484500
elapsed_seconds: 117
EXIT:1
```
13/13 axiom lines standard (11 base incl. t10sub hC/spec/
margin/delta/budget + 2 t14); no other errors. The 2 errors are
the shape examples at :2802-2810:
`example (principal) : 6 + (certT14WithS principal).B ≤ 14-3
:= by show 6+5 ≤ 14-3; decide` and the `.d = 2^(.B+1)` twin —
`decide` rejects the expected type still mentioning free
`principal` despite the `show`.

## Exact patch priced (coordinator applies+commits, redispatch once)
In drafts/lane123_9_deltaconsume.lean, both examples: replace
`decide` with `decide +revert` (the slot Hint verbatim), or
delete the 2 examples (non-load-bearing; budget_t14 already
kernel-checks `(by decide)` for ker 6/t 14 internally).
Redispatch: same command above. Acceptance: slot.log
target/head match, EXIT:0, error grep 0, 13/13 axioms standard.
Expected Lean ~117s (this run, errors included).
Then next delta step is NOT another bridge: hC t14 via chunked
prefix (~216 t10-sized chunks) or FP-sum certificate, plus
sIdeal_id/gamma/arch/m1 linkage — delta_paid moves only then.
t12/t15/t16 S-witness emission can reuse this base once PASS.

RESULT lane124_delta slice=t14 run=51183223930 head=03f0dea target=drafts/lane123_9_deltaconsume.lean EXIT=1 elapsed_seconds=117 maxRSS_kB=4484500 errors=2_decide_freevar_2803_2807 axioms_standard=13/13 sorryAx=0 t14_theorems_clean=1 patch_priced=decide_plus_revert_x2 patch_applied=0 committed=0 redispatched=0 t11_chunked_hC_run=51180694468_EXIT0_805s c13_chunked_hC_run=51180700754_EXIT0_237s delta_paid=t9_only closes=0
EXIT:1

## Friction footer
- Trouble: `show <closed>; decide` still fails when the
  original expected type mentions a free variable — decide
  checks the expected type, not the shown goal. Rule: emitted
  shape examples over a parameterised cert use
  `decide +revert` or no example; grep emitted files for
  `show.*\n.*decide` under a binder before dispatch.
  Measure: redispatch EXIT:0 with 2-line patch.
- Trouble: brief "t11/C13 Lean EXIT0" was already superseded
  twice (chunked hC dispatched, both PASS during this lane).
  Rule: delta briefs quote hC state per slice (eval-only vs
  kernel) + run ids as-of spawn; dedupe by slot.log target.
- What worked: one slot priced the whole S-witness wiring in
  117s; axioms 13/13 standard despite EXIT:1, so fix is
  2 lines, not a redesign. slot.log extract banked beside md.
