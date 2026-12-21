# Next: Coleman t10 Stage-1 export (p=3)

Jason 2026-12-21: one reduction at a time, first first
(R1.H2.R1.H1 Branch A), don't stop. This is the exact next Coleman
slot after the t8 promotion template. No Lean/git/heavy CAS run for
this sheet.

## State quotable whole (labels ride every number)

t10: GRH-conditional, kerDim=2/threshold7/slack5, cond1=1,
cond2=1 production s=2 N=1340/1350 constancy mod4, Q-verifier ok,
Stage-1 not true-Ann, δ_unit=0, δ_class≤5 open, isoUsed=0.
Coleman Stage-1 export: **none exists**. Coleman-closed count: 0.
φ t10 split bridge Lean check in flight on GitHub Actions
heavy-slot — not landed, do not quote as checked.

## Slot definition

- Curve: Branch A t=10, desk x²+x+1=R₂₀(y), y≡0 mod12, genus 9.
- Prime: p=3 primary (3∤t). p=5 Exact-3-shaped fallback only if p3
  gate fails; p=7 never primary.
- gate= α₀-unit disjunct first (alpha0_hol_mod3≠0); if that fails,
  c_e Newton-polygon unique-minimum on exported integral
  coefficients. **j0 criterion banned** — briefs/exports without a
  gate= field are returned unstaffed.
- Model/coordinate order pinned as t8: scaled monic Sage model,
  polynomial variable 'x', basis length 2g=18, differential
  conversion ω_i=2·4^{i+1-t}·(X^i dX/(2V)); report A_full and
  A_hol pass rows, stop on disagreement.
- Known points (0,0),(0,-1),∞ with substitution checks shipped.
- Precision prec10 default (Branch B Stage-1 precedent); any raise
  is a new priced slot, never in-slot.
- Venue: GitHub Actions heavy-slot (local VM balloon ~6.15 GiB,
  effective ~1.8 GiB; runner 15 GiB). Sage not on runner by
  default — slot needs Sage install step or a PARI-only logD0
  variant; that choice is main's at dispatch, recorded in log.
  Parallel dispatch OK per-target; same target serializes.

## Acceptance bundle (all, same slot)

1. RESULT line: kernel_dim, A_full_pass_rows, A_hol_pass_rows,
   gate_row, gate= value, elapsed, GRH=1 label.
2. Export JSON with sha256 recorded; string coefficients.
3. Validator PASS (t8 validator pattern) + mutation spot-check.
4. Log with EXIT, peak RSS, head sha, tool/version that ran.
Missing RESULT = failure even if EXIT:0. Stage-1 PASS is
necessary-not-sufficient: true-Ann intersection, fused Lean emit,
serialized check, axioms, mutations all still owed before any
"t10 Coleman-closed" claim.

## Order around this slot

t8 promotion template → **t10 p3 export** → t12 p5 → t14 p3 →
t11 p3 → promotions same order → δ_class (t12 B=2 binding) →
assembly curve_A ≤19 wiring. φ t10 check landing does not block
the export; export landing does not close t10.

## Do-not list

- No closure claim from cond2 or Stage-1 alone.
- No silent cap/precision extension; expiry recorded, rerun priced.
- GRH/Stage-1 labels never flattened to unconditional.
- No Magma route (no licence).

## Friction footer

- Friction: t10 Coleman state was scattered across
  coleman_branchA_next/export_contract/t10_t14_close with three
  different orderings; rule: next-slot sheet names one slot, one
  gate=, one acceptance bundle, and the venue constraint (Sage on
  runner) up front — dispatch briefs copy this sheet, not the
  scattered predecessors.
