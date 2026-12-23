# lane131-7 closed_small shrink: dispatch BLOCKED on bridge

Verdict: H2 OPEN, closes=0, judgement ~86% unconditional /
~60% LTS unchanged, delta_paid t9 only, promotions=0.
NO DISPATCH this lane. Bridge run 51204205704 checked twice
via `gh run view` (00:18Z and 00:20Z, 2026-12-23):
status=in_progress, conclusion="", headSha=ba7e9c1c7219…,
created 2026-12-23T00:04:24Z. No slot.log exists to harvest,
so no EXIT:0 evidence; dispatching the shrink shard (which
imports the bridge) now would repeat any bridge failure and
burn a slot. Caps frozen, no R3/Magma, no git/commit/push/
local-Lean.

Owned: drafts/lane131_7_shrink.{md,lean,py,log} only.

## 1. State verified at head 58a1236

- Target on ref: `git ls-tree HEAD` contains
  drafts/lane130_7_pronic_small.lean (committed in 58a1236,
  one commit after bridge head ba7e9c1). All 18 repo_deps
  also on ref (mirror PASS).
- BridgeInputs in tree = 5 fields [hg, pronic_large_t,
  closed_small_t, curve_A, curve_B]; BridgeInputsShrunk
  (lane130-7) = 5 fields, other four types verbatim
  (whitespace-normalised substring check, both files).
- Fields impact: 5 -> 5 even if both slots pass. This is a
  domain shrink of closed_small_t (2000<y -> 4096<y plus
  y%12 in {0,8}), NOT a discharge; never quote 5->4.
  Fields=5 CHECKED is itself still pending bridge
  51204205704 EXIT:0 + sorryAx=0 in its slot.log.

## 2. Shrink arithmetic independently recomputed

drafts/lane131_7_shrink.py -> .log EXIT:0 (direct pow-sum
mod p, not lane130-7's geom recurrence):
- Slice bases: y in (2000,4096], 4|y = 524 values,
  2004..4096 step 4, y=2004+4k, k<524 (k=523 -> 4096,
  k=524 -> 4100 > 4096). t: RawSol.ht 3<=t and t<=5 gives
  t in {3,4,5}. Cases 524*3 = 1572.
- Finite kill p in {11,17,23,53,67,79,83}: uncovered=0,
  first-kill {11:858, 17:407, 23:174, 53:59, 67:46, 79:19,
  83:9}, identical to lane130-7. Drop-prime mutations
  uncover 4/15/9/8/13/8/9 — all 7 primes load-bearing.
- Partition: 4|y forces y%12 in {0,4,8}; residue 4 excluded
  by bridge not_mod12_four (present, used once in shard);
  y<=4096 slice + y>4096 shrunk domain exhaust the
  canonical domain (logic-table check to y<20000).
- sorryAx/sorry/admit/native_decide grep: 0 hits in both
  lane130-7 shard and lane131-7 audit lean. Shard has
  decide+kernel once, #print axioms x3.
- repo import closure of bridge recomputed = 18 files,
  exactly the dispatch card set, no extras/missing.

drafts/lane131_7_shrink.lean = partition-wiring audit only
(shrunk + slice hypotheses -> canonical closed_small_t type
via not_mod12_four; no finite kill, discharges nothing,
Lean-UNCHECKED). Do NOT dispatch it instead of lane130-7;
use only to bisect wiring vs decide+kernel if that slot
fails.

## 3. Exact dispatch (coordinator, ONLY after bridge PASS)

Preconditions, in order: (a) harvest 51204205704 slot.log:
EXIT:0 and sorryAx=0 (if EXIT:1, harvest first error
verbatim, fix bridge, do not dispatch shrink); (b) dedupe
by target+head against runs at the then-current ref head —
target drafts/lane130_7_pronic_small.lean must still be on
ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 (it is at
58a1236; lane131-7 files need not be committed). Then:

gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane130_7_pronic_small.lean -f oai=true -f timeout_minutes=120 -f repo_deps="h2_t20_t21_finite.lean h2_t22_y4096_ext.lean h2_y_mod4_eq2_kill.lean h2_spectral_bridge_full.lean h2_free_kills.lean h2_real_quad_theory1.lean h2_small_unit_and_squares.lean h2_zone5_cuts_and_nagell.lean h2_frontier_62_to_2000_rq.lean h2_closed_small_52.lean quad_ideal_bridge.lean hensel_split.lean h2_trackB_engine.lean small_bases_3_4_7.lean qadic_aligned_jay.lean h2_trackB_ruleB.lean h2_trackB_helpers.lean h2_trackB_closed.lean"

Accept: slot.log EXIT:0 (kind=lean, RESULT may be absent),
axioms finite_kill_small_t subset [propext], other two
subset [propext,Classical.choice,Quot.sound], sorryAx=0.
Quotable on PASS only: "closed_small_t shrunk to 4096<y,
y%12 in {0,8}; fields 5->5, closes=0". Supplier still owes
all y>4096, t in {3,4,5}, both residues. On EXIT:1 harvest
first error verbatim; do not widen primes/bound silently
(mutations load-bearing).

RESULT lane131_7 bridge_51204205704=in_progress@ba7e9c1 dispatch=BLOCKED target_on_ref=58a1236 recompute_EXIT0 cases=1572 uncovered=0 mutations=7/7 sorryAx_grep=0 closure=18/18 fields=5->5 fields_checked=pending closes=0 judgement=86/60 lean=UNCHECKED
EXIT:0

## Friction footer
- Trouble: shrink target reached ref (58a1236) while its
  bridge prerequisite (51204205704 @ba7e9c1) was still
  in_progress, so "target on ref" alone looked dispatchable;
  the gating evidence (bridge slot.log EXIT:0) did not exist.
- Rule: dispatch cards must state both gates separately —
  target-on-ref AND prerequisite slot.log EXIT:0 harvested —
  and a lane that finds the second gate pending prepares the
  exact command + recompute instead of dispatching on hope.
- Measure: bridge harvest EXIT:0, then exactly one shrink
  slot for lane130-7 target at the then-head, EXIT:0/std
  axioms, fields quoted 5->5; a duplicate or pre-bridge
  dispatch, or any 5->4 quote, = failure.
