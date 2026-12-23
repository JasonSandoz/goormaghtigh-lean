# lane131_4 Coleman exact-lift Lean

Verdict: **H2 OPEN, promotions=0, closes=0, true_ann_fused=0,
labels_discharged=0, ~86% unconditional / ~60% LTS (judgement,
unchanged).** The lane130_5 exact-lift lemma is now emitted as a
standalone Lean shard with labels L1/L2/F carried as opaque
hypotheses, and every finite constant in it is bound to an exact
rational recompute (**26/26 checks, 6/6 mutations, EXIT:0**,
deterministic rerun byte-identical). **Lean is UNCHECKED** (no
local Lean this lane, target not on ref — no dispatch faked), so
nothing is promoted: promotion needs verifier + Lean slot EXIT:0
evidence, and even a green slot leaves promotions=0 (labels whole).

Head `58a1236`, branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`.
Owned/written only: `drafts/lane131_4_coleman.{md,lean,py,log}`.
No git commit/push, no local Lean, caps frozen, no R3/Magma.
Source: `drafts/lane130_5_coleman.{md,py}` (+ reps in
`drafts/lane128_4_coleman.log`, pin
`drafts/coleman_t13_p3_logD0_export.json`, read-only).

## 1. Lean shard (`drafts/lane131_4_coleman.lean`, sha256 `397d70bb…`)

Minimal imports only (audited by the verifier):
`Mathlib.Tactic.FieldSimp`, `Mathlib.Tactic.NormNum`,
`Mathlib.Tactic.Ring`. No wholesale Mathlib. `sorry`/`admit`/
`sorryAx` grep = **0 hits**. `#print axioms` on all 10 main/finite
theorems (slot must show standard axioms only).

Design choice vs the lane130_5 printed statement: no `Finset` sums.
`Ahol` (cols <12, coeffs 2^j) and `dot24` (plain dot, 24 cols) are
explicit sums over `Nat → ℚ`; `corr a d16 d22` adds deltas at the
non-holomorphic pivots 16/22 only. Theorems:

- `Ahol_corr`: gate preserved **exactly** (pivots not read by Ahol).
- `dot24_corr`: corrected dot = original + `d16*s 16 + d22*s 22`.
- `exact_lift_correction`: explicit adjugate `d16/d22` (÷ det(16,22),
  only `det ≠ 0` needed) give exact orthogonality to both rows +
  exact gate preservation. Proof `field_simp [hdet]; ring` ×2.
- `exact_lift_one_digit_loss`: `det = 3u`, residuals `3R` ⇒ deltas
  are adjugate(R)/u — exactly one 3-adic digit lost. (Valuation
  bookkeeping v3(δ) ≥ m−1 itself is python-verified, not formalised;
  stated as such in-file.)
- `ExactLiftLabels (L1 L2 F : Prop)` + `exact_lift_of_labels`:
  L1 = s0=9·logD0, s5=27·logD5 identifications mod 3⁹ (ceiling;
  cols 17/18/20 disagree mod 3¹⁰, never quote mod 3¹⁰); L2 =
  basis-factor/Sage-basis pin for logD5, factor folded once,
  plain-dot convention; F = Frobenius F/ΔH/series-tail correctness
  of the disc computation. All three travel unconsumed; with
  `Ahol a = 1` the conclusion is exact Ann∩ + gate exactly 1
  **modulo labels**. No instance at discharged strength exists.
- Finite rows (`decide`/`norm_num`, `maxRecDepth 10000` on the
  24×24 row per agents.md decide rule): reps s0/s5 mod 3¹²
  transcribed; `detRep = -117300469440 = 3·(-39100156480)`, unit
  cofactor ⇒ v3(det)=1; **no unit minor** (all pairs ≡0 mod 3 —
  pre-registered unit-minor criterion unmet as stated, exact lift
  is its proved replacement, quoted whole); α₀ = e₀ +
  (1303448031/3910015648)e₁₆ − (355292379/558573664)e₂₂,
  `Ahol α₀ = 1`, exact ortho equations on both reps.

Blind-compile risks (UNCHECKED, named): `simp only [Ahol/dot24,
corr]` reducing Nat-literal `if`s before `ring`; `field_simp
[hdet]` normal form then `ring`; `simpa [hdet] using h0/h5`;
`decide` cost on the 576-pair row. Each is a one-line fix if the
slot disagrees; none affects the python-verified arithmetic.

## 2. Python recompute (`drafts/lane131_4_coleman.py`, sha256 `6a9f5852…`; log `drafts/lane131_4_coleman.log`)

Exact `Fraction` arithmetic, recomputed from the lane128_4 reps +
pin export (not copied from lane130_5 prose): det(16,22) =
−117300469440, v=1; α₀ pivot coords as above, v=4/3, exact ortho,
A_hol=1; 276 minors min v=1 (12 at v=1), no unit minor; pin
agreement mod 3⁹ only, disagree cols exactly [17,18,20].
Adversarial perturbed true rows s_rep+3^m·ε: m=9 (156 cases,
worst δ v=8) and m=2 (156 cases, worst δ v=1) — exact ortho,
gate=1, integral, det_true v=1; m=1 integral; m=0 integrality
fails (1/24 basis cases); all 12 holomorphic basis rows gate 2^j
preserved; one-digit-loss formula exact (40 random R pairs).
Lean binding: s0rep/s5rep lists, det/α₀/ortho literals, L1/L2/F
structure, theorem names, dot24 24 terms / Ahol 12 terms, import
list, sorryAx grep=0, `#print axioms` ≥5 — all checked against
the recompute. Mutations 6/6: holomorphic pivot breaks gate;
det v=2 loses digit; α₀=3 gate non-unit; wrong-sign δ fails
ortho; unit-minor criterion refuses while lift exists; flipping
s0rep[16] breaks det+ortho binding.

## 3. Dispatch (coordinator; NOT run here)

Target is **not on the ref** (`git ls-tree HEAD
drafts/lane131_4_coleman.lean` empty at `58a1236`) and the heavy
slot guard refuses targets absent from the ref (agents.md
heavy-slot rule), so no dispatch was attempted. Coordinator:
commit/push the four lane131_4 files under approval, dedupe
recent heavy-slot runs for this target at the pushed head, then

```
TMPDIR=~/workspace gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane131_4_coleman.lean -f inner_timeout_seconds=1800 -f timeout_minutes=60
```

Acceptance: artefact `slot.log` shows target + pushed head +
`EXIT:0` (lean kind, no RESULT line), `#print axioms` output
standard-only, sorryAx=0. **Even on PASS: promotions=0,
labels_discharged=0** — L1/L2/F, saturation consumption (S1c) and
the fused cert instance remain owed (lane130_5 §2–3 unchanged).

## Real vs prep

Real: exact-lift finite algebra now in Lean-ready proved-statement
form (stronger than lane130_5's residual-only printed statement:
full dot24 orthogonality + gate + one-digit-loss + labelled
wrapper), with all constants machine-bound to exact recompute.
Prep: the Lean check itself (slot owed), label discharge.
No close, no promotion, % unchanged.

```
RESULT lane131_4_coleman exact_lift_lean=UNCHECKED det_v=1 pivots=16,22_nonhol alpha0_gate_exact=1 m9_delta_v_ge8 m2_delta_v_ge1 threshold_m1_integral m0_integrality_can_fail lean_constants_bound=1 sorryAx_grep=0 labels_discharged=0 promotions=0 true_ann_fused=0 closes=0 checks=26/26 mutations=6/6
EXIT:0
```

## Friction footer
- Trouble: lane130_5's printed Lean used `∑ j` over `Fin 24`,
  needing BigOperators imports + Fin-literal `Function.update`
  simp behaviour, both blind-compile risks. Fix applied: explicit
  `Nat → ℚ` sums (Ahol/dot24), Nat-literal ifs. Rule: for
  UNCHECKED shards prefer explicit finite sums over Finset/Fin
  machinery when the dimension is fixed and small.
- Trouble: none in recompute; lane130_5 numbers all reproduced
  exactly (det, α₀ coords, m=9/2 worst δ v, disagree cols).
- Guessed: Lean compiles as written (risks named §1). Not
  verified: label mathematics L1/L2/F, row identifications mod 3⁹,
  slot status of other UNCHECKED Coleman shards, pushed-ref
  currency beyond head `58a1236`.
