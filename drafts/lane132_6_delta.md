# lane132_6 — δ_class × fake-Selmer: what is unconditional, BDDF/Poitou price at C19/t17/t18

**Verdict: fake-Selmer pinning needs STRONG δ_class=0 exactly; BDDF/Poitou
WEAK (δ≤B, B=4..10) buys zero pinning at any B≥1, and at these three
slices BDDF numeric fails anyway (margin est −17.8/−25.6/−30.3 at
B0=1e6). STRONG-via-BDDF margin est −96/−99/−108 — not a route.
closes=0, delta_paid=t9 only, GRH=1, span C19 5/6, t17 5/5, t18 11/11.**
Only `drafts/lane132_6_delta.{md,py,log}` written; py EXIT:0. No commit/Lean/GHA.

## 1. The interaction, exactly

Computed kernel V_comp (dim s: C19 6, t17 5, t18 11) ⊆ true Selmer
V_true, dim V_true ≤ s+δ_class (δ_unit=0 banked; missing part is
Cl_S(K)[2] classes with no explicit representative). A rational point
P has δ(P)=y−θ ∈ V_true unconditionally; write δ(P)=β_c·ε with
β_c∈V_comp, ε in an unknown complement of dim ≤δ_class.

Sieve data is unconditional: Λ_p(β_c) and μ_p(C(Q_p)) are finite
computations on explicit elements (C19 p=7 separator
Λ_7(c)[deg18]=c5+c6, μ_7 deg18-component 0, lane130_1/lane131_9;
survivors {0,d0} over p≤200). What GRH gates is only ε=1, i.e.
completeness of V_comp. Point condition is Λ_p(β_c)·Λ_p(ε)∈μ_p,
and Λ_p(ε) is unconstrained a priori (ε satisfies S-local Selmer
conditions by definition; nothing controls it at p=7∉S).

Consequences, no partial credit (finite model in .py, asserted):
- δ_class=0 ⇒ pinning as stated (C19 coords {0,d0}).
- δ_class≥1 ⇒ one unknown ε with separator component 1 rescues the
  whole missing coset. **WEAK δ≤B for any B≥1 — which is all
  BDDF/Poitou can ever pay at B>0 — does not decondition pinning,
  cond1/cond2-vacuity (t17/t18 enlarged-Γ: extra ε can enlarge
  im σ_true beyond π2(Γ)), or saturation.** Same ceiling as
  design_delta_class_fix §0.1, now applied to the sieve: there is
  no "δ small enough" regime; the threshold is 0, not B.
- Immunity alternative (only escape short of δ=0): prove
  Λ_p(ε)=0 on separator components for all ε in the complement,
  i.e. control the Cl_S[2]→local-at-7 map on unknown classes.
  That is a statement about the unknown group itself; no current
  artefact prices it, and BDDF pairing witnesses (split/principal
  certificates bounding 2-rank) do not identify ε's local class.

## 2. What remains unconditional today

1. The 32 explicit missing-coset two-covers at C19 have no Q_7
   point (local insolubility of named covers — Bruin–Stoll fake
   Selmer ∩ V_comp). Completeness of that set is the GRH part.
2. Dichotomy: any rational point with δ(P)∉{1,d0} (C19) witnesses
   δ_class≥1. Equivalently δ(P)∈ker φ_true for the deg18
   functional φ, with ker φ_true∩V_comp = known span 5/6.
3. δ_unit=0, explicit β_j/local matrices given ambient, iso
   discharges (t17 kerUpper 7→5, C19 7→6), spans in V_comp.
Nothing here closes a slice or moves delta_paid/% (~86/~60).

## 3. BDDF/Poitou consumption price, repriced at current B

Iso discharges weakened the WEAK target since swarm129 sheets
(B=thr−kerDimUpper; ceiling pole 4·∫f/d, d=2^{B+1}, ∫f=39.0 at
A=Bt=32.5). Recomputed in .py from banked margins (exact W_S,
W_all est 40.1±1.5 anchor, B0=1e6 — estimate, envelope unmeasured):

| slice | B old→now | ceiling now | margin est incl-S | crossing est (slope 3.5) | STRONG (B=0) margin est |
|---|---|---|---|---|---|
| t17 | 7→9 | 61.796 | −17.81±1.5 | ~1.6e8 | −95.7 |
| t18 | 4→4 | 72.826 | −25.59±1.5 | ~1.5e9 | −98.7 |
| C19 | 9→10 | 74.456 | −30.27±1.5 | ~5.7e9 | −108.2 |

Poitou formalisation (shared gate: m1 journal waiver-vs-fetch =
Jason decision, hIdent pin/F2, arch/l5/fDom/witnessData/linkage;
hC checked t11/C13, C13 hAssembly fused lane131_8 UNCHECKED) is
necessary for any BDDF payment but buys **0 at these three slices
even if fully paid**: numeric margin is 18–30 points negative at
frozen B0, crossings are Jason-scale campaigns (1e8–1e9, caps
frozen, no authorisation taken here), and the payment would be
WEAK-only, which §1 shows cannot feed pinning/cond2/saturation.
Its value is at t10–t16/C13 where margins/envelopes pass — do not
justify Poitou work by C19/t17/t18. STRONG δ=0 routes at deg
33/35/37: bnfcertify never attempted/past cliff (log10|d| 72–83),
BDDF-STRONG crossing est 1e18–1e19 — both dead as priced; live
options are immunity (§1) or a consumption theorem that works
with δ≥1 unknown ε (e.g. rank-bound + sieve hybrid: WEAK gives
dim V_true≤thr, sieve restricts V_comp-component; ε-directions
still need Coleman/saturation control — unpriced theory audit).

RESULT lane132_6_delta pinning_needs=delta0 weak_rescue_at_delta_ge1=1 t17_B=9 margin_est=-17.81 cross_est=1.6e8 t18_B=4 margin_est=-25.59 cross_est=1.5e9 C19_B=10 margin_est=-30.27 cross_est=5.7e9 strong_margins_est=-95.7,-98.7,-108.2 poitou_buys_hard3=0 delta_paid=t9_only closes=0 grh=1 EXIT:0

## Friction footer
- Trouble: swarm129 BDDF sheets quote stale B/ceilings (pre-iso
  kerDimUpper 7/7 for t17/C19); repricing changed margins by
  0.46/0.08 — immaterial vs deficit but quotable tuples must use
  B=9/10. Rule: BDDF sheets stamp kerDimUpper+iso status in RESULT.
- Guessed: W_all=40.1±1.5 anchor and slope 3.5 inherited from
  swarm129 (envelope unmeasured at hard slices); crossings are
  order-of-magnitude only. Immunity route unpriced — named, not costed.
- Rule that would help: every fake-Selmer/sieve claim states
  "needs δ=0, WEAK δ≤B insufficient" in its RESULT line, so BDDF
  progress is never misread as sieve deconditioning. Measure: next
  sieve RESULT carries delta_needed=0.
