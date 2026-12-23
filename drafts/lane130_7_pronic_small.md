# lane130-7 pronic/closed_small_t shrink follow-on

Verdict: H2 OPEN, closes=0, fields=5 IN TREE at ba7e9c1 but
NOT yet quotable as checked (bridge recheck 51204205704
@ba7e9c1 in_progress at writing — do not redispatch it),
judgement ~86% unconditional / ~60% LTS unchanged, delta_paid
t9 only, promotions=0. No field discharged this lane; exact
next shrink prepared + mirror EXIT:0, Lean-UNCHECKED.
Caps frozen, no R3/Magma, no git/commit/push/local-Lean/dispatch.

Owned: drafts/lane130_7_pronic_small.{md,lean,py,log} only
(new shard; stale lane129_9 file not edited).

## 1. BridgeInputs = 5 verified in tree

`h2_spectral_bridge_full.lean:3107` structure BridgeInputs,
mirror-parsed exact fields:
[hg, pronic_large_t, closed_small_t, curve_A, curve_B]
- hg : Global Shape.Local
- pronic_large_t : ∀ s, s.y ∈ pronic19 → 2521 ≤ s.t → False
- closed_small_t : ∀ s, 2000 < s.y → 4 ∣ s.y → s.t ≤ 5 → False
- curve_A : ∀ s, s.y % 12 = 0 → 6 ≤ s.t → s.t ≤ 19 → False
- curve_B : ∀ s, s.y % 12 = 8 → 82/10 ≤ Real.log s.y →
  (t=7∨13∨19) → False
`closed_small_assembly_of_rawSol` inlined §4b, used in
no_rawSol (y≤2000 → t%2520=1 ∧ y∈pronic19 → pronic_large_t).
STATUS head fold agrees (6->5 applied, recheck pending).

Blocker for quoting fields=5 CHECKED: exactly run
51204205704 (heavy-slot, headSha ba7e9c1…, in_progress;
lane130-2 harvest owns it). Exact run needed = none new;
acceptance EXIT:0 + sorryAx=0 in its slot.log. If it fails,
harvest first error; do not dispatch my shard until bridge
passes (it imports the bridge, same failure would repeat).

## 2. Next shrinkable: closed_small_t (not pronic)

Pronic: lane129_8 already prepared the r=2 dispatch shrink
(label 19->16 bases, 272/992 closed in-shard, Lean-unchecked,
dispatch card in drafts/lane129_8_pronic.md; lane129 slots
51203996586..51204065246 @92866b3 in flight/completed,
lane130-2 harvest maps them). Duplicating it = waste; next
pronic step after its slot is r=3 mixed-pattern certificates
(research, no exact patch yet). pronic_large_t stays LABELLED.

closed_small_t: lane129_9 shrink shard is now STALE — its
BridgeInputsShrunk has 6 fields incl. closed_small_assembly
and toBridgeInputs sets that now-nonexistent field, so it
cannot typecheck against ba7e9c1; its dispatch card also
lists only 4 repo_deps vs the bridge's new imports. Even if
a lane129 slot passes it @92866b3 (6-field bridge), that
verdict does not transfer to ba7e9c1 apply.

Prepared instead: drafts/lane130_7_pronic_small.lean =
lane129_9 transformed by exact anchors (generator+mirror
drafts/lane130_7_pronic_small.py -> .log EXIT:0):
- finite_kill_small_t: k<524 (2000<y≤4096, 4∣y), t∈{3,4,5},
  p∈{11,17,23,53,67,79,83}, decide+kernel. Mirror: 1572
  cases uncovered=0, first-kill {11:858,17:407,23:174,53:59,
  67:46,79:19,83:9}; drop-prime mutations uncover
  4/15/9/8/13/8/9 (all load-bearing).
- closed_small_t_le4096_of_rawSol (that slice, unconditional).
- BridgeInputsShrunk: 5 fields [hg, pronic_large_t,
  closed_small_t_shrunk (4096<y, 4∣y, t≤5, y%12∈{0,8}),
  curve_A, curve_B], other four verbatim vs bridge (mirror).
- toBridgeInputs (y%12=4 free via not_mod12_four),
  no_rawSol_shrunk, #print axioms x3, sorry/admit/native=0.

Ceiling exact: on slot PASS quotable only "closed_small_t
shrunk to 4096<y, y%12∈{0,8}". NOT discharged, no t∈{3,4,5}
closed, fields stay 5, % unmoved; supplier still owes all
y>4096 both residues (Chabauty/Coleman, promotions=0).
Optional apply after PASS: replace canonical field type with
closed_small_t_shrunk type + inline slice proof at no_rawSol
use site; fields stay 5 either way.

## 3. Dispatch card (coordinator; deduped)

Dedupe: target is new (not bridge 51204205704, not stale
lane129_9, not lane129_8 pronic); still dedupe by
target+head immediately before dispatch. Prereq: commit
drafts/lane130_7_pronic_small.{lean,py,md,log} on ref
Goormaghtigh.goormaghtigh_conjecture.R1.H2 AND bridge
51204205704 EXIT:0. repo_deps = exact 18-file repo closure
of the bridge (mirror-verified complete, no extras; order =
lane129_2 card whose 18/18 deps passed 51197619657):
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane130_7_pronic_small.lean -f oai=true -f timeout_minutes=120 -f repo_deps="h2_t20_t21_finite.lean h2_t22_y4096_ext.lean h2_y_mod4_eq2_kill.lean h2_spectral_bridge_full.lean h2_free_kills.lean h2_real_quad_theory1.lean h2_small_unit_and_squares.lean h2_zone5_cuts_and_nagell.lean h2_frontier_62_to_2000_rq.lean h2_closed_small_52.lean quad_ideal_bridge.lean hensel_split.lean h2_trackB_engine.lean small_bases_3_4_7.lean qadic_aligned_jay.lean h2_trackB_ruleB.lean h2_trackB_helpers.lean h2_trackB_closed.lean"
Accept: slot.log EXIT:0 (kind=lean, RESULT may be absent),
axioms finite_kill_small_t ⊆[propext], other two
⊆[propext,Classical.choice,Quot.sound], sorryAx=0.
On EXIT:1 harvest first error verbatim; do not widen
primes/bound silently (mutations load-bearing).

RESULT lane130_7 fields_tree=5 fields_checked=pending_51204205704 closes=0 judgement=86/60 shard=drafts/lane130_7_pronic_small.lean mirror_EXIT0 cases=1572 uncovered=0 mutations=7/7 lean=UNCHECKED pronic=labelled_lane129_8_not_duplicated dispatch=card_only_after_commit_and_bridge_PASS
EXIT:0

## Friction footer
- Trouble: applying 6->5 silently staled lane129_9's shrink
  shard + its 4-dep dispatch card (bridge gained 3 imports);
  a PASS @92866b3 would have looked quotable at ba7e9c1.
- Rule: any BridgeInputs field deletion must grep drafts/ for
  BridgeInputsShrunk/toBridgeInputs shards and re-issue or
  retire them in the same fold; dispatch cards recompute the
  target's repo import closure, never copy a pre-apply card.
- Measure: bridge 51204205704 EXIT:0 then this shard slot
  EXIT:0/std axioms with fields quoted 5; quoting shrink as
  discharge or fields<5 = failure.
