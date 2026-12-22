# lane129-9 assembly — remaining BridgeInputs suppliers audit + one piece

Verdict first: H2 OPEN, closes=0, fields=6, delta_paid=t9 only,
promotions=0. No field discharged this lane. Executed piece:
`closed_small_t` domain shrink shard
(`drafts/lane129_9_assembly.lean`, Lean-UNCHECKED, mirror
EXIT:0) — cheapest genuine supplier piece among
curve_A/curve_B/closed_small_t. Field count stays 6 even on
slot PASS; only the `closed_small_t` supplier obligation
shrinks. Brief head b456dad, head at writing dd21cc1 (shared,
moved; BridgeInputs re-parsed at dd21cc1, fields unchanged).
closed_small_assembly slot 51197619657 is lane129-2's; not
touched/duplicated here. No commit/push/dispatch/local Lean.

## 1. Field audit (bridge `h2_spectral_bridge_full.lean:3104`)

| field | type (short) | supplier state | next genuine piece cost |
|---|---|---|---|
| hg :3108 | Global Shape.Local | proved elsewhere (`hg_proved`, h2_spectral_hg_full.lean:2788, EXIT:0 standard axioms) but 798-module OAI closure, LTS labelled-leaf / wire-last; not in this lane's candidate set | merge+closure slot, high cost/risk |
| closed_small_assembly :3114 | y≤2000 → t%2520=1 ∧ y∈pronic19 | artefact lane123_7; dep chain iterated to dep18; target slot 51197619657 in progress (lane129-2) | owned elsewhere |
| pronic_large_t :3123 | y∈pronic19, t≥2521 → False | LABELLED: Matveev external + m=1 seq bridge owed; BHV false as quantified, never wire | wall |
| closed_small_t :3128 | 2000<y, 4∣y, t≤5 → False | t∈{3,4,5} Chabauty/Coleman: t4/t5 certify+cond2 finite layers done, t3 p13 route; theory/promotion owed, promotions=0 | **finite slice below: 1572 cases, primes ≤83** |
| curve_A :3137 | y%12=0, 6≤t≤19 → False | 14 curves Selmer/cond2/Coleman/delta; delta_paid t9 only, cond2/Coleman owed per curve | finite slice 2000<y≤4096: 2450 cases, 8 primes ≤199 (mirror-counted this lane) |
| curve_B :3141 | y%12=8, log y≥8.2, t∈{7,13,19} → False | C7 unconditional/cond2 vacuous, C13 GRH, C19 span 5/6 gap c5+c6=1; delta/Coleman owed | raise finite threshold to y≤20000: 5001 cases, 9 primes ≤199 + Real.log threshold proof |

Finite-slice comparison is apples-to-apples (same modular-kill
pattern as discharged `curve_B_small`, slot 51168232789 EXIT:0):
closed_small_t slice is smallest on cases (1572 < 2450 < 5001),
largest prime (83 < 199), and needs no log-bound proof.
Caveat, exact: a finite slice does not reduce the unbounded
supplier's real work (rational-point closure is y-unbounded);
it only removes that subdomain from the field statement
formally. That is the whole claim.

## 2. Executed piece (shard, Lean-unchecked)

`drafts/lane129_9_assembly.lean` imports the canonical bridge
only. Contents:
- `finite_kill_small_t`: ∀ k<524, t∈[3,4,5], ∃ p∈[11,17,23,53,
  67,79,83], ∀ r<p, (r²+3)%p ≠ (4·geomMod (2004+4k) p (2t))%p,
  by `decide +kernel` (524 bases = 2000<y≤4096, 4∣y; ×3 t).
- `closed_small_t_le4096_of_rawSol`: that slice of the field,
  via bridge `repunit_sum_eq_of_rawSol` + `geomMod_modEq`
  (pattern verbatim from `curve_B_small_of_rawSol`).
- `BridgeInputsShrunk`: 6 fields, five verbatim,
  `closed_small_t_shrunk` on 4096<y ∧ y%12∈{0,8} (y%12=4
  excluded by bridge `not_mod12_four`, free).
- `BridgeInputsShrunk.toBridgeInputs`, `no_rawSol_shrunk`,
  `#print axioms` ×3. No sorry/admit (grep in mirror).

Mirror `drafts/lane129_9_assembly.py` → `.log` EXIT:0:
cases=1572 uncovered=0, first-kill counts
{11:858, 17:407, 23:174, 53:59, 67:46, 79:19, 83:9},
domain bijection 2004..4096 step4, geomMod recursion=closed
form (84 samples), BridgeInputs parse = 6 fields exact,
Lean-token binding, sorry/admit=0.
Mutations 13/13 fail coverage (load-bearing): drop each prime
(uncovered 4/15/9/8/13/8/9), k<605 incl. first uncovered
(4420,t=4), t+=6 (4), y0=2002 mod4=2 (7), odd-y step2 (7),
exponent 2t−1 (16), constant r²+1 (16). Bound headroom noted:
same primes cover k<604 (y≤4416); 4096 kept (canonical
log-split/curve_B_small bound, cheaper decide), extension
not taken.

## 3. Exact ceiling

On slot RESULT+EXIT:0 + standard axioms only: quotable =
"`closed_small_t` shrunk to 4096<y, y%12∈{0,8}; 2000<y≤4096
slice and y%12=4 subcase proved elementarily". NOT quotable:
closed_small_t discharged, any t∈{3,4,5} closed, fields<6,
delta/Coleman/Selmer progress, % move. Supplier still owes
all y>4096, both residues, t=3/4/5 (theory/promotion,
promotions=0). Until slot PASS: Lean-UNCHECKED shard only.

## 4. Dispatch card (integrator; not dispatched this lane)

Prereq: commit `drafts/lane129_9_assembly.{lean,py,md,log}`
on ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 (shard must
be on-ref; dedupe by target+head immediately before dispatch).
heavy-slot kind=lean oai=true timeout_minutes=120
target=drafts/lane129_9_assembly.lean
repo_deps="h2_t20_t21_finite.lean h2_t22_y4096_ext.lean
h2_y_mod4_eq2_kill.lean h2_spectral_bridge_full.lean"
(same 4 deps as lane122 slot 51168232789 EXIT:0).
Accept: slot.log RESULT+EXIT:0; axioms finite_kill_small_t
⊆[propext], closed_small_t_le4096_of_rawSol + no_rawSol_shrunk
⊆[propext, Classical.choice, Quot.sound], sorryAx=0.
On PASS, integrator may apply shrink to canonical bridge
(replace closed_small_t field type + inline slice proof at
use site, or adopt BridgeInputsShrunk) and fold STATUS/
OBLIGATIONS same turn; fields stay 6 either way.
On EXIT:1: harvest first error verbatim; do not widen prime
list/bound silently (mutations show both are load-bearing).

RESULT lane129_9_assembly verdict=no_field_discharged cheapest=closed_small_t_finite_slice shard=drafts/lane129_9_assembly.lean mirror_EXIT0 cases=1572 uncovered=0 mutations=13/13 fields=6 closes=0 delta_paid=t9_only promotions=0 lean=UNCHECKED dispatch=card_only
EXIT:0

## Friction footer
- Trouble: brief head b456dad moved to dd21cc1 mid-lane
  (re-parsed BridgeInputs, unchanged); first mutation set
  included two non-load-bearing mutations (k<525, y0 shift
  both still cover — bound headroom to y≤4416), caught by
  mirror EXIT:1 and replaced with first-uncovered bound.
- Rule: finite-kill shards pre-register first-uncovered case
  beyond the bound; a bound mutation that still covers is a
  finding (headroom), not a pass.
- Measure: slot EXIT:0 + standard axioms, then shrink applied
  with fields quoted as 6; quoting closed_small_t discharged
  or fields<6 from this shard = failure.
