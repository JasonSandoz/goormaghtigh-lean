# Next δ step — t12 (Branch A, R1.H2.R1.H1)

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS run.

## State, quotable whole

- t12: kerDim=7, threshold t−3=9, **honest slack B=2** (tightest with t9),
  cond1=1, cond2=1 prod verified, GRH-conditional, Stage-1 not true-Ann.
- δ_unit^hi=0 (sweep done); remaining debt is δ_class ≤ 2 alone.
- Full certify EXIT:124 @900s (t9–t12); past certify cliff, no rerun on spec.
- Dead routes, do not revive: Route A (reciprocity shave=0), immunity R3,
  R1 literature, all six R5 routes.

## Next step, in order

1. **Slot V identification for t12** (R2 lane, after t16→t15→t10 order in
   `r1h1_delta_order.md` unless main reorders for B=2 tightness): expected
   s=0 lands S-unit identification, pays nothing toward δ_class; a paying
   surprise forces δ re-derivation before any quote. GHA heavy-slot venue,
   cap300 frozen, RESULT+log+verifier bundle, gp version logged (apt ≠
   Sage-env 2.17.4).
2. **R4 lane**: R4b t9 diag (running on GHA) prices longer certify; t12
   diag only if R4b rate extrapolation makes cap-feasible case and Jason
   approves the spend. No silent cap extension.
3. **R6 fallback**: deferred to pre-R3 / δ-exhaustion trigger (defaults).

## Acceptance

δ_class ≤ 2 for t12 counts only with: named route + hypotheses, RESULT
line + export + verifier same slot, GRH label removed for t12 only if the
bound is unconditional. Slot V s=0 alone changes no label.

## Friction footer

- Trouble: B=2 fields (t9/t12) tempt cap escalation after EXIT:124s.
  Rule: tightest-B gets identification + pricing first, spend only on a
  measured rate + Jason approval; caps frozen in-slot.
- Trouble: bare "H1" naming collision (R1.H1 odd-n vs R1.H2.R1.H1 Branch A).
  Rule: fully-qualified leaf name in every brief/sheet.
