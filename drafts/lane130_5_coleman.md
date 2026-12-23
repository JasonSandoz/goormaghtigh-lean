# lane130-5 Coleman label discharge / promotions

Verdict: **H2 OPEN, promotions=0, closes=0, true_ann_fused=0,
~86% unconditional / ~60% LTS (judgement, unchanged).** Real step:
**the C13 Route-B unit-minor blocker is retired by proof** — a v=1
minor with non-holomorphic pivots suffices for an integral exact
annihilator with gate preserved exactly (lemma + adversarial exact
verification below). That discharges criterion (ii) exact-lift
*finite algebra* modulo row-identification labels; **no label is
discharged, so no promotion.** Pre-registered lane124_3 acceptance
(unit minor) remains unmet as stated — quote whole; this is a proved
replacement criterion, not a retroactive pass.

Head `ba7e9c1`, branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`.
Caps frozen, no R3/Magma, no git/commit/push/local-Lean. Owned:
this file + `drafts/lane130_5_coleman.py` (sha256 `9a3c2ca6…`,
**18/18 checks, 5/5 mutations, EXIT:0**, deterministic rerun
byte-identical stdout; no .log/.lean written per ownership).

## 1. Exact-lift lemma (new, proved + machine-verified finite side)

Lemma (Z₃): s0,s5 ∈ Z₃²⁴ scaled log rows, pivot cols a,b ≥ 12,
M=[[s0[a],s0[b]],[s5[a],s5[b]]], v₃(det M)=1. α ∈ Z₃²⁴ with
A_hol(α)=1 exactly, residuals r_i=α·s_i, v₃(r_i)≥m. Then δ supported
on {a,b}, Mδ=−r, exists over Q₃ with v₃(δ)≥m−1 (adjugate integral),
α′=α+δ has α′·s_i=0 **exactly** both rows and A_hol(α′)=1 **exactly**
(A_hol reads cols <12 only; pivots non-holomorphic). m≥2 ⇒ α′
integral, α′≡α mod 3^(m−1); m=1 still integral; m=0 integrality
can fail (exhibited 1/24 basis perturbations).

C13 application, recomputed from `lane128_4_coleman.log` reps +
pin export (sha/agreement rechecked; ceiling mod 3⁹ only, cols
17/18/20 disagree mod 3¹⁰):
- α = e₀ + x₁₆e₁₆ + x₂₂e₂₂, x₁₆=1303448031/3910015648 (v=4),
  x₂₂=−355292379/558573664 (v=3); exact ortho on reps, A_hol(α)=1.
- det(16,22)=−117300469440, v=1; exhaustive 276 minors min v=1,
  no unit minor (recomputed).
- Adversarial: s_true=s_rep+3^m·ε, ε basis ±/random integral,
  156 cases each m=9 (δ v≥8, worst exactly 8) and m=2 (δ v≥1):
  exact ortho over Q, gate=1, α′ integral, det_true v=1, all pass.
- All 12 holomorphic saturated basis rows: A_hol=2^j unit, preserved
  under correction on perturbed rows.
- Mutations 5/5: holomorphic pivot breaks gate preservation;
  det v=2 loses the digit; α₀=3 gate non-unit; wrong-sign δ fails
  ortho; unit-minor criterion refuses this instance while lift exists.

Consequence, precisely: **if** s0=9·logD0 and s5=27·logD5
identifications hold mod 3⁹ (labels L1/L2/F/ΔH/tail — undischarged),
then ∃ integral exact α′∈Ann(logD0)∩Ann(logD5), A_hol(α′)=1,
α′≡α mod 3⁸. Route-B criteria (i) gate + Ann∩ + (ii) exact lift are
then finite-algebra complete; remaining Route-B blockers are labels
(iv), saturation consumption S1c, and Lean cert (v). Saturation
witness form already banked lane128_9 (UNCHECKED shard).

## 2. Current label/promotion state (recomputed where finite)

Finite gates recomputed this lane: t7/C13 kernel ortho mod 3¹⁰ true
(11/11, 23/23 rows), t19 ortho **false** (matches export flag,
refused), t8 `PASS_ALPHA0_UNIT` α₀-pass rows=1 (finite presence).
Everything else from banked lanes 122/124_4/125_9/128_9/129_4,
not re-derived: t8 labels 11/11 digest-value-bound presence-only,
rows §12 Coleman 87–97 open 11/11, row98 absent, cert_instances=0;
C13 Route-A packaging EXIT:0 51187575726 axioms std, shadow mod 3⁸
only; t8 fused packaging EXIT:0 51151868211, P₀ α₀-unit disjunct
finite PASS, c_e Newton polygon not computed/not needed on that
disjunct, j0 unused/insufficient.

Why nothing else discharges now: labels L1/L2/L3/S1a/S1b/S1c/shape
are opaque `Prop` hypotheses in the fused certs
(`lane124_coleman_gate.lean` C13FusedCert; t8 rows 87–97) — there
is no instantiated statement in-tree to prove; discharge requires
formalised Coleman/Stoll identification (no Mathlib Coleman
library) or LTS theory-field citation route. Presence/digests/
packaging EXIT:0 discharge nothing.

## 3. Blockers per curve/label

| slice | finite gate (exact) | blocker(s), precise |
|---|---|---|
| C13 Route B | gate A_hol=1 exact, Ann∩ dim22, exact lift lemma §1, sat3 witness form (lane128_9) | L1 s0/s5=log identifications mod 3⁹ (F/ΔH/tail labels, s0 pin-vs-lane128_4 mod 3¹⁰ disagreement cols 17/18/20 unresolved); L2 basis-factor/Sage pin for logD5 row; L3 plain-dot pairing; S1a σ ID + GRH/[269] whole; S1b halving/vacuity; S1c Stoll 2.1+sat consumption; shape/series ID; Lean fused cert instance + slot EXIT:0 (lane128_4/128_9/129_4 shards UNCHECKED) |
| C13 Route A | A(2)-unit, shadow 6354 mod 3⁸, cond2 finite, packaging EXIT:0 | same labels (iv) discharge 0; exact lift labelled; GRH/[269] |
| t8 | P₀ α₀-unit finite PASS (c_e polygon not computed, not needed; j0 insufficient), shadow 19980 mod 3¹⁰, cond2 finite | rows 87–92/94/95 theory discharge (L1 log ID, L3 pairing, S1a σ/Selmer, S1b halving, S1c Thm 2.1, shape c₀=0/c₁ signs, α₀-sufficiency), L2 field absent, row98 absent, cert instance 0, enlarged logs D3/D5 missing for Route B |
| t7 (C7) | ortho/gate finite, slice_ann modulo labels | labels discharge 0; VALIDATION-ONLY-NOT-C7-GATE flag travels; s=1 |
| t5/t6 | Stage-1 polygon PASS banked logs | export JSON not on disk (t5, α₀ sign flips between banked runs), labels/L2 owed, fused cert 0 |
| t12/t15/t17/t18 | cond2 enlarged-vacuous finite (t18 merged slot not quotable) | no Coleman export/gate row, basis logs missing (s=7/5/5/11), labels owed, fused cert 0 |
| t19 | — | ortho_mod_ok=false recomputed; refused, do not use |

## 4. Lean-ready rows / coordinator dispatch

`lane130_5_coleman.py` prints the exact statement
(`LEAN_STATEMENT_BEGIN…END`): `c13_exact_lift_correction` over
`Fin 24 -> Rat`, explicit adjugate δ formulas, proof
`field_simp; ring` ×2 (UNCHECKED — no local Lean this lane), plus
integrality addendum statement and finite `decide` rows to pin
(det(16,22), α₀ pivot coords, A_hol=1, 276-pair no-unit-minor).
Coordinator: emit `drafts/lane130_5_coleman.lean` from that block +
finite rows (imports only what is needed), commit/push under
approval, dedupe recent heavy-slot runs for the target at pushed
head, then

```
TMPDIR=~/workspace/gh_tmp gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane130_5_coleman.lean -f inner_timeout_seconds=1800 -f timeout_minutes=60
```

Acceptance: slot.log target+head+`EXIT:0` (lean kind, no RESULT),
axioms standard-only, sorryAx=0. Even on PASS promotions=0.
Queued UNCHECKED Coleman shards also owed slots/harvest:
lane128_4, lane128_9, lane129_4 (lane125_9 fusion EXIT:1
51192871176 eraseDups sole error, fix+redispatch owed).

## Real vs prep

Real: unit-minor blocker retired by proved lemma with exact
adversarial verification; C13 Route-B (i)+(ii) finite-algebra
complete modulo labels; t7/C13/t19/t8 finite gates recomputed.
Prep: Lean statement/dispatch card. No label discharged, no
promotion, no close; % unchanged.

```
RESULT lane130_5_coleman exact_lift_lemma=1 unit_minor_needed=0 det_v=1 pivots=16,22_nonhol alpha0_gate_exact=1 m9_delta_v_ge8 m2_delta_v_ge1 threshold_m1_integral m0_integrality_can_fail all12_hol_rows_gate_preserved checks=18/18 mutations=5/5 labels_discharged=0 promotions=0 true_ann_fused=0 closes=0
EXIT:0
```

## Friction footer
- Trouble: first hol-pivot/wrong-sign mutations perturbed cols
  3/5 where α=0 — vacuous, correctly failed (EXIT:1); fixed to
  col 0 (α₀=1), 5/5. Rule: mutation perturbation must hit a
  coordinate the tested quantity actually reads.
- Trouble: brief context (t8 11/11, P₀) lags tree (C13 logD5/
  Ann∩ lanes 128_4/129_4 are the live front). Rule: read latest
  lane129_* Coleman sheet before scoping a Coleman lane.
- Guessed: Lean statement compiles as printed (field_simp/ring
  over Finset sums). Not verified: label mathematics, row
  identifications mod 3⁹, F/ΔH/tail, slot status of UNCHECKED
  shards, pushed-ref currency.
