# lane129_4 — Coleman fusion/logD5: Ann([logD0;logD5]) audit

Verdict: **H2 OPEN, closes=0, promotions=0, true_ann=0. Gate A(2)
PASSES on Ann∩, unit minor genuinely ABSENT — the kernel2 crash was
a genuine negative, not a search bug.** Scaled primitive rows
s0=9·logD0, s5=27·logD5 are *equal mod 3* (rank 1 mod 3), all 276
minors have v≥1, min v=1 (12 pairs), SNF over Z₃ is diag(1,3).
Ann dim=22, saturated Z₃-kernel basis explicit, A_hol=A_full=1 on
basis row 0. Corroborated precision ceiling is **mod 3⁹ for both
scaled rows** (not mod 3¹⁰/3¹²); every conclusion here needs only
rows mod 9, so all of it sits well inside the ceiling. Lane124_3
acceptance (gate + 2×2 unit minor) is **not met**; a v=1 minor is a
one-digit precision loss, not a mathematical death (below), but
labels (iv) discharge is still 0 everywhere (lane128_9), so
promotions stay 0.

Head: brief `b456dad`; actual HEAD at write time `dd21cc1` (shared,
moved during lane). Scope: only `drafts/lane129_4_coleman.*`
written; lane128_4 log/py read-only, not rerun; no commit/push/
dispatch, no local Lean, no Magma, caps frozen.
`drafts/lane129_4_coleman.py` **31/31 checks, 9/9 mutations,
EXIT:0**, deterministic rerun byte-identical log+Lean. Inputs only:
logged scaled rows mod 3¹² + precision/agreement lines in
`drafts/lane128_4_coleman.log` (sibling rerun finished EXIT:0,
13/13, 6/6 during this lane) and pin export
`coleman_t13_p3_logD0_export.json` (sha verified). No F/ΔH
recomputation in this lane.

## 1. Ann, gate, minors (exhaustive, from logged reps)

Both rows primitive (min entry v=0: s0 units at cols 16–21, s5
units at cols 16–21), so primitive scaling is correct and the
mod-3 question is well-posed: unit rescaling preserves it
(mutation-checked, ×2), 3× rescaling would fake v≥2
(mutation-checked). Rows equal mod 3:
`[0,…,0,2,2,2,1,1,1,0,0]`; s5−s0 has min entry v=1 (cols 16–23),
so not equal mod 9. All 276 minors v≥1 — **no unit minor exists**;
exactly 12 minors have v=1, pairs {16,…,21}×{22,23}; the other
264 have v≥2. Rows independent over ℚ (det(16,22)≠0, v=1) ⇒
Ann dim=22. SNF over Z₃: d₁ v=min entry v=0, d₁d₂ v=min minor
v=1 ⇒ diag(1,3) up to units.

Saturated kernel: pivot cols (16,22) (min-valuation minor), basis
vector for each free col j with free coord e_j and pivot coords
from the 2×2 solve. Every pivot coord is 3-integral (numerators
are minors, v≥1, denominator v=1), and free-coord identity ⇒ this
is a basis of the *saturated* Z₃-kernel, reduction rank 22 mod 3.
Trap avoided: the mod-3 kernel is dim 23 (rank 1 mod 3) and
strictly larger — e₂₂ is in it but not in the saturated reduction;
gate values below are on the saturated basis, not the mod-3 kernel.

Gate (exporter definition, `sage_logD0_t13.py`:
A_hol(c)=Σ_{j<12} c_j2^j mod 3, A_full over all 24): A_hol per
saturated basis row = `[1,2,1,2,…,1,2,0,…,0]` (nonzero on exactly
the 12 holomorphic free cols, as expected since s0,s5 hol entries
are all divisible by 3); basis row 0 (free col 0, pivot coords
v≥3) has **A_hol=1, A_full=1**. Gate passes. Substituting the pin
row for s0 gives identical minor/gate conclusions. The disputed
diagonal assembly factor 4^{i−12} (lane127_3) also preserves
no-unit-minor, min v=1 and gate (4^{i−12}≡1 mod 3), though not the
full minor distribution.

What the absent unit minor does and does not kill: pre-registered
lane124_3 acceptance required a unit minor — that fails, quote it
whole. Mathematically, SNF (1,3) means pivot inversion loses one
3-adic digit, not that Ann∩ or a gate row fails to exist: the
saturated basis above is explicit, A(2) is nonzero on it, and the
basis-0 vector (as a Z₃ vector) annihilates the reps exactly,
hence the true scaled rows mod 3⁹ at the corroborated ceiling.
An abstract exact α∈Ann_{ℚ₃} with A(2)≠0 follows *if* the row
identifications (labels L1/L2/L3/S1/shape) hold — they are still
undischarged, so this is not a true-annihilator promotion.

## 2. Precision ceiling, honestly

- **s0: corroborated mod 3⁹ only.** Sage pin (prec-10 claim) vs
  lane128_4 (tracked scaled prec 11–13 claim) agree v≥9 and
  *disagree exactly at v=9, cols 17, 18, 20*. At least one
  precision claim is wrong beyond mod 3⁹; which one is unresolved
  from in-tree data. Log agreement entries 10/11/99 are rep
  artifacts (pin exists only mod 3¹⁰) — capped at 10 here.
  Route-A shadow mod 3⁸ (lane128_9) is unaffected.
- **s5 scaled: corroborated mod 3⁹ only.** Second-method agreement
  unscaled v≥6 ⇒ scaled (×27) v≥9, exactly 9 at cols 1, 16, 17,
  18. Tracked scaled prec lower bound 9–11 is a claim, not
  corroboration. Residual min v=4 (D5) / v=7 (D0) is consistency
  of the solves, not a ceiling.
- Second method shares F and Tr(ΔHz) with the first, so agreement
  does not certify F/ΔHz; D0 calibration certifies the primitive
  machinery at the D0 point, transfer to ζ₅ evaluation is labelled;
  tail bound is stability-verified, not proved (sibling docstring).
  So: finite reps arithmetic below is exact; identification of reps
  with log rows mod 3⁹ is conditional on those labelled inputs.
- Needed precision: no-unit-minor needs rows mod 3; det v=1 +
  saturated gate need rows mod 9. Perturbations by multiples of
  3² and of 3⁹ (20 random each) preserve min-minor v=1 and gate;
  replacing s5 by s0 destroys v=1 (mod-9 data load-bearing, and we
  have mod 3⁹); flipping one s5 entry by 1 creates a unit minor
  (mod-3 data load-bearing).

## 3. Crash diagnosis

Genuine negative. A unit-minor-only pivot search returns None on
the logged rows (reconstruction in-script; original crashed code
was overwritten by the sibling fix, so the reconstruction is
labelled as such), and the exhaustive 276-minor computation proves
no unit minor was missed: primitive rows equal mod 3 ⇒ every minor
divisible by 3. Controls: synthetic rows with a unit minor are
found; synthetic congruent primitive rows return None with min
v=1. The bug was code assuming the pre-registered unit pivot
exists; the sibling fix (min-valuation pivot, det v=1 recorded,
unit_minor=0) is the correct handling and its RESULT line quotes
the failure whole.

## 4. Lean shard (UNCHECKED)

`drafts/lane129_4_coleman.lean` (84 lines, sha256 `ae1e1b2d…`, no
imports, `decide`, `#print axioms` ×8): mod-3⁹ reps, saturated
basis mod 9, theorems rows-equal-mod-3, no-unit-minor (all pairs),
minor(16,22) v=1, basis ortho mod 9, gate basis-0 A_hol=A_full=1,
basis free-coord identity mod 3, s0=pin mod 3⁹, flip mutation.
All 8 statements mirror-verified in Python before emission;
hygiene grep clean. Finite reps arithmetic only.
Coordinator dispatch (after commit/push, dedupe recent heavy-slot
runs for this target at pushed head first):

```
TMPDIR=~/workspace/gh_tmp gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane129_4_coleman.lean -f inner_timeout_seconds=1800 -f timeout_minutes=60
```

Acceptance: slot.log target+head+`EXIT:0` (lean kind, no RESULT),
8 axiom lines standard-only, sorryAx=0. Even on PASS promotions=0.

## Real vs prep

Real: Ann∩ finite structure settled from logged rows — dim 22,
SNF (1,3), saturated basis, gate passes, unit minor genuinely
absent, crash diagnosed, precision ceiling cut to mod 3⁹ with the
s0 pin disagreement localised to cols 17/18/20. Prep: Lean shard
(UNCHECKED), dispatch card. No label discharged, no exact-lift
cert, no promotion, no close. Next genuine step: decide whether
Route B acceptance is re-registered with a v=1 minor (one-digit
loss, shadow mod 3⁸ from mod-3⁹ rows) or the unit-minor criterion
stands as a kill; and resolve which of pin/lane128_4 is wrong
mod 3¹⁰ at cols 17/18/20 before anyone quotes s0 beyond mod 3⁹.

```
RESULT lane129_4_coleman ann_dim=22 rank_mod3=1 rows_equal_mod3=1 primitive_both=1 unit_minor=0 min_minor_v=1 v1_pairs=12 snf_Z3=(1,3) saturated_basis=22 gate_A_hol_basis0=1 gate_A_full_basis0=1 gate_hol_nonzero_basis_rows=12of22 ceiling_s0_mod3pow9 ceiling_s5_scaled_mod3pow9 joint_mod3pow9 s0_pin_disagree_mod3pow10_cols=17,18,20 crash=genuine_no_unit_minor_code_assumed_unit_pivot lean_shard=UNCHECKED_shaae1e1b2d checks=31/31 mutations=9/9 promotions=0 true_ann=0 closes=0
EXIT:0
```

## Friction footer
- Trouble: brief head `b456dad` superseded mid-lane (`dd21cc1`);
  sibling log was overwritten and rows only appeared after its
  rerun finished. Rule: parse logged rows from the finished log
  (EXIT line present), never from a brief summary; quote actual
  HEAD.
- Trouble: first diag-factor mutation claimed full minor
  distribution preserved — false (det mixes d_a,d_b); only
  no-unit-minor/min-v/gate survive. Rule: mutation claims checked
  at the strength stated, weaken the claim not the test.
- Trouble: agreement v=99 entries in sibling log are rep artifacts
  beyond pin precision. Rule: cap agreement valuations at the
  smaller rep precision before quoting a ceiling.
- Guessed: Lean shard compiles in slot (decide over 24×24 dets +
  22×24 ortho, small ints). Not verified: which s0 source is wrong
  mod 3¹⁰, F/ΔHz/tail labels, label mathematics, pushed-ref
  currency.
