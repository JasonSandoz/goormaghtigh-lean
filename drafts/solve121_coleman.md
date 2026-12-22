# solve121 — Lane3 Coleman fusion: true-ann instance t7/t8/C13

Verdict first: **H2 OPEN (~86% uncond / ~60% LTS, judgement),
closes=0, promotions=0, true_ann_fused=0.** Executed the finite
true-ann instance for t7/t8/C13 independently (own recomputation,
no import of `true_ann_intersection.analyse`): slice-true-Ann
modulo labelled theory = 1 for all three. That does **not**
promote: fused t8 Lean PASS + labels 11/11 presence-only +
cert_instances=0 + §12 Coleman rows 87–97 OPEN 11/11 + row98
absent ⇒ promotions=0 (lane121/122 conjunction unchanged).

## Execution (`drafts/solve121_coleman.py`, log `.log`, EXIT:0)

Per curve, from paired Coleman D0-log + Stoll cond2 JSON:
ortho (all kernel rows · logD0 ≡ 0 mod 3^10), gate (Branch B
A(2) mod 3 on holomorphic truncation; t8 α₀ mod 3), cond1
(kerSigmaDim=0, σ(d0)≠0 ∈ span), cond2 recomputed
(Y ∩ span_F2(imSigmaBasis) ⊆ {0,σ(d0)}, |inter|=2, π₂Γ={0,σ(d0)},
claimed cond2=True).

| t | genus | kernel_dim/rows | ortho | gate | gate_pass_rows | s | cond1/cond2/π₂ | slice_ann | labels |
|---|---|---|---|---|---|---|---|---|---|
| 7 (C7) | 6 | 11/11 | 1 | A2:1 | 6 | 1 | 1/1/1 | 1 | GRH=False, VALIDATION-ONLY-NOT-C7-GATE travels |
| 8 | 7 | 13/13 | 1 | alpha0:1 | 1 | 3 | 1/1/1 | 1 | certify-backed, GRH header None |
| 13 (C13) | 12 | 23/23 | 1 | A2:1 | 12 | 2 | 1/1/1 | 1 | GRH=True (certify EXIT:124×2, no rerun; prime-269 audit owed) |

Mutations 12/12 killed (4/curve: gate→0, kernel ortho perturb,
claimed cond2→False, cond2-Y injection t8/C13 / π₂ corruption t7
where s=1 span={0,σ(d0)} admits no outside class). Cross-check:
agrees with `true_ann_intersection.py` + `true_ann_all.py
--self-test` (promoted_exact=[7,8,13], t19 refused ortho_vp=9<10),
both EXIT:0 this lane — agreement is corroboration, the solve121
numbers are recomputed, not copied.

Fused binding rehashed: `lane117_coleman_t8_promotion.lean`
sha256 cdf94c94…ae51b = GHA 51151868211 PASS bytes; axioms
51161531698 EXIT:0 (lane121). Labels 11/11 digest/presence only
(lane122 value-binding pending its slot; lane122 gate slot1
EXIT:1 omega/rewrite in row92_c3_shrink — not this lane's file,
do not quote as PASS).

## What this buys / does not

Buys: a single executable instance tying the three slice-true-Ann
curves to the fused-PASS/labels/promotions conjunction, mutation-
guarded. Does not buy: any promotion, cert instance, row 87–97/98
discharge, GRH removal at C13, or closure. Next real gate remains
cert-instance packaging (LTS theory fields for §12 rows 87–92/94/95
or discharge) + row98 at emission + canonical landing.

RESULT solve121_coleman slice_true_ann_t7_t8_C13=1 mutations=12/12 fused_sha_ok=1 fused_pass_gha=51151868211 labels=11/11_presence_only rows87_97_open=11/11 row98=0 cert_instances=0 promotions=0 true_ann_fused=0 closes=0 EXIT:0

## Friction footer
- Trouble: "promoted_slice_true_ann=1" (finite) vs "promotions=0"
  (Lean cert) collide in briefs. Rule: always qualify
  slice_true_ann vs promotions/true_ann_fused in same sentence.
- Trouble: t7 s=1 makes cond2-Y mutation impossible (span exactly
  {0,σ(d0)}); substituted π₂ corruption, named in output.
- Trouble: lane122_coleman_gate slot EXIT:1 in shared tree could be
  misread as fused failure; fused PASS is 51151868211 on cdf94c94
  bytes, rehashed here. Rule: quote run+sha, never "latest slot".
- Guessed: nothing load-bearing. Not verified: label maths,
  Coleman/Stoll theory identification, C13 GRH/269, row98.
