# Lane8 (next) — pronic/Matveev wiring EXECUTED

2026-12-22. Head `61206ff`. Disjoint: this file only, no commit,
no Lean, no GHA, caps untouched. Executed: (1) fresh end-to-end
re-run `python3 drafts/pdf_matveev.py` (~3s, GP via sage env);
(2) wiring/statement-form gate (inline python, exact field list).

Verdict: H2 OPEN, closes=0, delta_paid=0 this lane (t9 only
overall), judgement ~86%/~60% unchanged. `pronic_large_t` still
LABELLED/undischarged, supplier_wired=0. Not closer in Lean
terms; this lane banks the statement-form audit solve121 owed
and two exact main-held patches below.

## Executed facts

1. Matveev re-run identical: bases=19, gamma_total=62,
   certify_all=1, worst_T0=7.966e16 (y=992), worst_t_red=11.21
   (y=72) << 2521, margin 2509.79. RESULT+EXIT:0 (below).
2. BridgeInputs now **6 fields** [hg, closed_small_assembly,
   pronic_large_t, closed_small_t, curve_A, curve_B]
   (`curve_B_small` discharged lane122-9 since solve121's 7).
   Use site `H.pronic_large_t s hpronic` ×1 in `no_rawSol`;
   dispatch arith `t%2520=1 ∧ t≥3 ⇒ t≥2521` re-verified.
   **Stale gate found:** `drafts/solve121_pronic.py` asserts
   `len(fields)==7` — it would now FAIL. Patch A below.
3. Bridge doc for `pronic_large_t` still names only the m=1
   sequence route; Matveev mentions in bridge = 0, despite the
   banked Matveev route (solve121). Doc is stale, field is not
   wrong. Patch B below (docs-only, main-held).
4. Statement-form audit of the external Matveev use
   (`pdf_matveev.py:36-45,197-215`), all checked:
   - Form: Λ=ε^k·(γ/4)·y^(−t)−1, n=3 logs, D=2, exponents
     (k,1,−t), B=max(k,t,1). Constant
     1.4·30^6·3^4.5·D²(1+log D)=9.697413e11 ✓ (BMS shape).
   - A1=log ε: D·h(ε)=2·(log ε/2) (norm +1, conjugates
     ε,ε⁻¹), dominates |log ε| equality ✓.
   - A2=2 log y: D·h(y)=2 log y ≥ |log y| ✓.
   - A3=max(2h(γ/4),|log(γ/4)|,0.16)+0.01, h from primitive
     min-poly 16x²−8ax+N0 over gcd; b≠0 forced (N0 squarefree
     >1, γ∉ℚ) so degree 2 ✓. γ>0 sign-normalised exactly ✓.
   - Λ≠0: Λ=0 ⇒ α=4y^t ⇒ ᾱ=0, contra N(α)=3y+1>0 ✓.
     α-norm identity re-verified all 19 bases at planted t=1:
     4y²−(y−1)(2k+1)²=3y+1, y=k(k+1) ✓ (general t: coefficient
     identity from X²=4R−3, (y−1)R=y^{2t}−1).
   - **Certificate gaps (not bound-threatening, margin 2509):**
     (a) `matveev_T0` uses B=max(kmax,t,1) with kmax an upper
     bound on k; k≥0 / |k|≤B is not asserted — needs
     `assert abs(log_gamma) < 2521*log(y)` (true by ~2500×:
     |log γ|≲30 vs 2521·log72≈10785) so k>0 at t≥2521.
     (b) A1=log_eps and log_gamma are float, no interval
     margin (A3 alone has +0.01); relative error ~1e-16 vs
     margin 2509 — harmless numerically, owed for a Lean-data
     certificate. Patch C below.

## Exact patches for main (not applied here, disjoint lane)

A. `drafts/solve121_pronic.py`: `assert len(fields) == 7` →
   exact-list assert
   `assert fields == ['hg','closed_small_assembly','pronic_large_t','closed_small_t','curve_A','curve_B'], fields`
   (names, not counts — per solve121 friction rule).
B. `h2_spectral_bridge_full.lean` `pronic_large_t` doc: append
   "Second labelled route: external Matveev 3-log + exact
   lattice reduction, all 19 bases, worst t_red≤11.21<<2521,
   gamma_total=62, bnfcertify=1 (`drafts/pdf_matveev.py`,
   `drafts/solve121_pronic.log`, audit
   `drafts/lane_next_pronic.md`); Matveev has no Lean form on
   pin v4.34.1/Mathlib d13f23b7, so this route is LABELLED
   external, never a discharge."
C. `drafts/pdf_matveev.py` in gamma loop, before `matveev_T0`:
   `assert abs(log_gamma) < 2521*math.log(y)` and use
   `log_eps*(1+1e-12)` for A1 (float-margin hardening).

## Next

Main applies A+B (docs/gate only, no Lean check needed for A;
B is docstring — ride next bridge slot, do not spend a slot).
Real discharge still needs one of: m=1 orientation bridge
(survivors (380,5),(552,8),(600,8),(1892,11)) or Lean Matveev
port + gamma/interval certs as Lean data. Do not staff another
pronic audit sheet without one of those artefacts.

RESULT pdf_matveev bases=19 gamma_total=62 certify_all=1 worst_T0=7.966e+16 worst_t_red=11.21 t_red_below_2521=1 matveev_external=1 lean_matveev_pin_mismatch=1 delta_paid=0 closes=0
EXIT:0
RESULT lane_next_pronic fields=6 pronic_large_t=LABELLED_UNDISCHARGED matveev_bridge_mentions=0 solve121_gate_stale_fields7=1 statement_form_audit=1 alpha_identity19=1 dispatch_arith=1 supplier_wired=0 delta_paid=0 closes=0
EXIT:0

## Friction footer
- Trouble: solve121 gate went stale within hours (fields 7→6
  via curve_B_small discharge) because it asserted a count;
  bridge doc likewise lags the banked Matveev route.
- Rule: gates assert exact field-name lists; a discharge that
  removes a BridgeInputs field must grep `len(fields)`/field
  counts in drafts gates same cycle.
- Measure: patches A+B applied by main; next pronic artefact =
  m=1 bridge or Lean Matveev data, else lane is padding.
