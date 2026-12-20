# Status 18:05 PST 2026-12-19 — Branch B Selmer complete

H2 OPEN, everything uncommitted (Jason: until both walls finished).

## New: C19 Selmer computed (GRH-conditional)
`drafts/pari_20261219_c19_selmer_fast3.log`, EXIT:0:
```
RESULT c19_selmer rank=46 kerDim=6 sigma_rank=39/39 cond1=1 g0ok=1 isoUsed=1 depUsed=0 GRH=1
```
- Ambient 52, norm rows 8, local spans 18/2/6/4/5/5/4 met;
  kerDim 6 matches brief expectation, far under Exact-3
  threshold t-3=16. Stoll sigma 39/39, cond1=1, g0ok=1.
- isoUsed=1: one v=2 row is maximal-isotropic completion
  (true rows reached span 17/18), so that row is
  ALGEBRAIC-B2a, not a certified Im delta_v witness.
  depUsed=0. Flag downgrade must travel with any quote.
- GRH=1: class group/units GRH-conditional. Do not quote
  kerDim 6 as unconditional. Quotient certify not yet run.
- v=2 Gram via norm-image annihilator (dim 39, ~103-118s,
  0 nfhilbert); odd places 96 nfhilbert calls. Two earlier
  runs failed on nonsquare-unit search at p=3 (f=18 primes):
  1+ax+bx^2 family insufficient even widened to a,b<=30;
  cubic family 1+ax+bx^2+cx^3 (a,b,c<=5) succeeded.
- Export JSON/verifier recomputation for C19 still owed
  (run printed M/ker/d0; no verifier PASS yet).

## New: C13 quotient certify timed out
`drafts/pari_20261219_c13_quotient.log`: bnfcertify(bnf,1)
EXIT:124 after 3600s (clgp trivial printed, no quotient
result). Per pre-registered decision: do not extend/rerun;
C13 remains GRH-CONDITIONAL. Full certify also EXIT:124
earlier. Longer certify is a Jason-level machine commitment.

## Branch B Selmer summary
- C7: rank17 kerDim1=<d0>, sigma15/15 cond1=1, isoUsed=0,
  verifier PASS, h_K=1 certified — UNCONDITIONAL.
- C13: rank43 kerDim2, sigma27/27 cond1=1, isoUsed=0 —
  GRH-conditional (full + quotient certify both EXIT:124).
- C19: rank46 kerDim6, sigma39/39 cond1=1, isoUsed=1 —
  GRH-conditional, one ALGEBRAIC-B2a row.
All three under Exact-3 thresholds (4/10/16) with sigma
cond1=1, so Stoll route inputs exist at every Branch B t,
modulo GRH labels, C19 iso row, JSON/verifier exports, and
true-Ann/generator intersection for Coleman.

## Standing
- Coleman Stage-1 gate PASS t7/t13/t19 (A_full rows 11/21/34,
  prec10 EXIT:0); true-Ann intersection still owed.
- t20/21 Branch A closed modulo assembly wiring (height +
  finite cert EXIT:0). Remaining Branch A t in {6..19}
  (t18 worst, no height bound), small-t, pronic, assembly
  wiring, GateCert3 Lean unchecked.
- Wall 1 math data now computed for Branch B; remaining
  Wall 1 work is provenance (GRH/iso), exports/verifiers,
  269 audit (C13), and Branch A curves. Wall 2 Lean bridge
  (GateCert3, Selmer instantiation) still unchecked.

## Next queue
1. C13/C19 JSON export + verifier recomputation; C13 269
   audit; C19 quotient certify one capped attempt or defer
   with GRH label.
2. Replace C19 iso row with certified true row (widen
   divpoly m=4 search / classify cap) to restore isoUsed=0.
3. Branch A t8 pilot via general fast exporter; t18 first
   among 3|t. Norm-image Gram default at e>=13.
4. GateCert3 Lean extraction/check (serialized, main only);
   C7 Selmer Lean instantiation from verified export.
5. Apply this sheet to STATUS.md/plan/README/OBLIGATIONS
   same turn; retire stacked status sheets.

## Friction footer
- Trouble: nonsquare-unit search family degeneracy at even
  residue degree f=18 burned two C19 runs (~8.5min each
  reaching p=3 setup) — same failure class as C7 p=3 f=6,
  where widening a,b did not help either.
- Rule: nonsquare search enumerates 1+ax+bx^2+cx^3 from the
  start at any prime with f>=6; briefs state splitting types
  at all ramified primes and pre-register the search family
  against max f before launch. Checkpoint fast-place Grams
  so a late-place failure does not repay v=2 setup.
- Status sheets stacking (status_1410..1805) while STATUS.md
  lags: apply latest sheet same turn, one live sheet max.
