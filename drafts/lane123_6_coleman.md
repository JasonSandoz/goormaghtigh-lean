# lane123-6 — Coleman promotion attempt, saturation244 live slice C13

Verdict first: **H2 OPEN ~86% uncond / ~60% LTS (judgement,
unchanged), closes=0, promotions=0, true_ann_fused=0.**
C13 attempted end-to-end exact (checker EXIT:0, 26/26, mutations
7/7): Route A finite conjunction re-verified independently,
`slice_true_ann_modulo_labels=1`; **no promotion claimed** —
theory labels + Lean cert instance still owed, and the
saturation-consuming enlarged-Γ Route B is blocked on exactly
one missing finite input, the Coleman log row of D5 (spec §4).
New exact catch: the exported lift shadow is certified only
**mod 3^8, not mod 3^10** (§2).

Slice choice: C13 is the only saturation244-live slice
(sat3=1 at Coleman ℓ=3, lane122-verified, J(Q)[3]=0 pinned)
with both a Coleman export and Stoll cond2 on disk. t12/t15/t17
(s=7/5/5, sat5/sat5/sat3=1) have no Coleman export JSON in
`drafts/` and would each need s basis logs; t18 sat5 missing
(per brief). Write scope `drafts/lane123_6_coleman.*` only;
no Lean, no commit/push, caps frozen, no Magma.

## 1. Which route consumes saturation (structural finding)

- **Route A, Γ=⟨D0⟩** (existing `slice_true_ann=1`): S1c gives
  n·i(P)=m·D0, n≠0 ⇒ n·F_α(P)=m⟨α,log D0⟩=0 ⇒ F_α(P)=0.
  **Saturation is not consumed at all** — sat244 buys Route A
  nothing. (Consistent with `coleman_true_ann_plan.md`: "no
  saturation index".)
- **Route B, enlarged Γ=⟨D0,D5⟩**: α must annihilate both logs;
  primitivity of the gate row mod 3 against log J(Q) needs
  index prime to 3, i.e. exactly sat244 claim C (Γ∩3J(Q)=3Γ,
  plus rank equality GRH-labelled, plus J[3]=0 pin). This is
  the only promotion shape sat244 feeds. Its cond2 is vacuous
  (coords D0=[1,1], D5=[1,0] span F2², |im σ|=4, rechecked;
  δ-coords provenance swarm103, not recomputed here), dropping
  S1b, keeping GRH+[269].

## 2. Route A finite conjunction, recomputed (`lane123_6_coleman.py`)

Pins sha256-verified: Coleman export `8dd9c0dd…`, Stoll export
`c2b3d040…`, `moonshot244.log` `b130b6af…`, lane122 verify log
`33de6479…` (split run: stage/torsion lines bound, no
RESULT/EXIT in that file — verdict is in its .md).
Own recomputation, no `true_ann_*` import:

- Mumford exact over Z: D0 (u=y,v=1), D5 (u=Φ₅=1+y+y²+y³+y⁴,
  v=1), u monic/squarefree, u∣v²−g₁₃, deg D5=4≤g=12.
- 23 kernel rows, ortho vs exported log row ≡0 mod 3^10;
  kernel rank mod 3 recomputed = exported 15; log row min
  valuation −2 (nonzero over Q₃, Ann dim 23).
- Gate: **Branch-B A(2)-unit**, A_hol(2)≡1 mod 3, hol part
  e₀ mod 3, sole S-disk y≡2 mod 3, no c0. Brief's P0
  α₀-unit/c_e-polygon shape is Branch-A (t8); α₀=1 here is
  incidental, not the gate, and no polygon is owed.
- cond1=1 (kerSigmaDim=0, σD0≠0 in span), cond2 recomputed
  Y∩span(im σ)⊆{0,σD0}, π₂Γ={0,σD0}, claimed cond2=true;
  GRH=true and [269] omission label present in provenance.
- **Lift shadow precision (new):** exported row = 3²·true row
  (mv=−2) with reps mod 3^10, so the true log row is certified
  only mod 3^8. Exact lift α=e₀+c·ω₂₃, c=−L₀/L₂₃, v₃(c)=2,
  pivot L₂₃ true valuation 0 (unit, checked) — lift exists
  exactly over Q₃, but shadow c≡19476 is certified only
  **mod 3^8** (19476 mod 3^8=6354, recomputed from
  −(4536/9)/(2304/9) mod 3^8; gate dot on reps
  =760·3^10 exactly). Quoting "c≡19476 mod 3^10" overstates
  the export by 3². Same 3^8 ceiling applies to every kernel
  row's ortho against the true log. Fix is the already-owed
  v2 re-export (prec10 + guard15, `coleman_c13_row_plan.md`),
  or quote mod 3^8. Gate mod 3 unaffected.
- Mutations 7/7 killed: gate e₀→3, shadow +1 (ortho),
  cond2 Y-injection, claimed-cond2 flip, D5 v-flip (Mumford),
  coords span break, sat-line tamper.

## 3. Missing lemma/input, precisely (promotion conjunction)

Finite side Route A: complete modulo §2 precision ceiling.
Promotion still blocked by, in dependence order:

1. **L1** exported row = scaled Coleman log D0 (same class as
   Stoll Γ generator); **L2** basis-factor/pairing audit at C13
   (owed, t8 audit does not transfer); **L3** plain-dot pairing.
2. **S1a** σ identification with GRH + [269] completeness debt
   (certify EXIT:124×2 on record, no rerun authorised);
   **S1b** halving completeness qSet⊇q(i(X)+Γ) (Route A) or
   vacuity wiring (Route B, §1); **S1c** Stoll Thm 2.1 +
   saturation⇒vanishing as labelled field.
3. **Shape** S-disk series identification (b0=2A(2) unit finite
   side done; tail/series = theory, no Mathlib Coleman library).
4. **Lean fused cert instance** for C13 (finite layer + fused
   labelled field + axioms + mutations, GHA slot on committed
   target) — cert_instances=0, so promotions=0 regardless of
   finite PASS. No t8 rows 87–97/98 analogue exists for C13 yet.
5. Route B only: **log D5 row** (§4), then Ann=ker[logD0;logD5]
   (expected dim 22 full / ≥10 holomorphic — dimension is not
   a certificate), gate row with A(2)≢0 mod 3 exhibited on the
   intersection (gate-trap possible), exact lift via a 2×2
   unit minor of the stacked log matrix at two non-holomorphic
   pivot columns, shadow precision stated with both scalings.

## 4. Log-D5 slot spec (not run this lane — blocked, named)

Not launched: MemAvailable was ~213MiB at lane start (recovered
to ~1GiB) with other heavy CAS in flight (gp t18 charpoly,
lane123-5 shards) — one-heavy-CAS rule + genus-12 degree-4
extension Coleman is exactly the OOM profile that kills
neighbours. GHA alternative needs a committed target;
commit/push forbidden this lane. Next slot, caps frozen
(prec10, internal guard8, timeout 600s as pre-registered in
`coleman_c13_row_plan.md`):

- K=Q₃(ζ₅) unramified degree 4 (ord₅(3)=4); points
  P=(ζ₅, W=1), P′=(ζ₅, W=−1) in monic model
  X=ζ₅/4, V=±1/4¹³. Coleman integral P′→P on basis over K;
  log D5 = (1/2)·Tr_{K/Q₃}(integral) since [D5′]=−[D5] and
  the four conjugates are the D5 support. Same ω-factor
  2·4^{i+1−13} and /2 convention as `sage_logD0_t13.py`.
- Calibration in same process: recompute log D0, must match
  pinned export true row mod 3^8; Galois-trace invariance;
  export scaling exponent computed, never hardcoded.
- Acceptance: RESULT+EXIT:0, row length 24, Ann intersection
  + A(2) gate + 2×2 unit minor exhibited by an exact checker
  (this lane's script extended), mutations binding. Failure
  modes pre-registered: Sage Coleman unsupported over
  non-Qp base (then: Frobenius-matrix implementation is a
  research slot, not a cap raise), basis drift, gate trap
  (A(2)≡0 on whole Ann — then Route B dead at C13, Route A
  unaffected).

```
RESULT lane123_6_coleman slice=C13 routeA_finite=1 slice_true_ann_modulo_labels=1 gate=A2_unit_mod3 lift_shadow_mod=3^8_not_3^10 cond1=1 cond2=1 grh=1 omitted269=1 enlarged_span=2/2 sat3_C13=1_tors_pinned routeB_missing=logD5_row+Ann_gate_lift labels_owed=L1_L2_L3_S1a_S1b_or_vacuity_S1c_shape lean_cert=0 promotions=0 true_ann_fused=0 closes=0 checks=26/26 mutations=7/7
EXIT:0
```

## Friction footer
- Trouble: brief's P0 gate (α₀-unit/c_e polygon) is Branch-A
  shape; C13's sole gate disk is Branch-B S-disk (A(2)-unit,
  no c0). Rule: briefs quote gate kind per branch/slice.
- Trouble: "shadow mod p^prec" template wording ignores the
  3² export scaling at C13 (certified mod 3^8 only); first
  checker run also bound sat-log strings from the .md RESULT
  format, not the .log format (EXIT:1, fixed, log overwritten).
  Rule: shadow precision = prec − scaling exponent, stated in
  every export; bind log strings from the log, never the .md.
- Trouble: saturation premise artefacts are split across
  moonshot244.log (RESULT+EXIT) and lane122 verify log (no
  RESULT/EXIT, split run). Rule: verification logs carry
  RESULT+EXIT even when split per slice.
- Guessed: nothing load-bearing; H2 % unchanged judgement.
  Not verified: label maths, δ-coords (swarm103 provenance),
  log D5 existence/gate on Ann, Sage-over-extension support.
