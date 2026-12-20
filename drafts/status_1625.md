# Status 16:25 PST 2026-12-19 — C13 Selmer kerDim 2

H2 OPEN, everything uncommitted (Jason: until both walls finished).

## New: C13 Selmer computed (GRH-conditional)
`drafts/pari_20261219_c13_selmer_fast3.log`, EXIT:0, 442s:
```
RESULT c13_selmer rank=43 kerDim=2 sigma_rank=27/27 cond1=1 g0ok=1 isoUsed=0 depUsed=0 GRH=1
```
- Ambient 45, norm rank 7, local spans 12/8/5/5/3/5 all met with
  certified true rows (point/quadpair/divpoly), isoUsed=0, depUsed=0.
- kerDim 2 beats brief expectation 3 and is far under Exact-3
  threshold t-3=10. Stoll sigma 27/27, cond1=1, g0ok=1.
- GRH=1: class group/units GRH-conditional (full bnfcertify
  EXIT:124 earlier; quotient certify is next, one attempt capped).
  Do not quote kerDim 2 as unconditional.
- v=2 Gram via norm-image annihilator (31s, 0 nfhilbert) after
  nfhilbert Gram timed out EXIT:124 at e=25; single nfhilbert
  call >2min measured. Odd places 93 nfhilbert calls total.
- Export JSON/verifier recomputation for C13 still owed (run
  printed M/ker/d0; no verifier PASS yet). 269 index-prime audit
  from legacy exporter not yet re-run in fast script.

## Standing
- C7 Selmer PASS unconditional: rank17 kerDim1=<d0>, sigma15/15
  cond1=1, verifier PASS (fast16). h_K=1 certified.
- Coleman Stage-1 gate PASS t7/t13/t19 (A_full rows 11/21/34);
  true-Ann intersection still owed — now unblocked at t13 by
  kerDim2 + sigma cond1, pending GRH/quotient + generator data.
- t20/21 Branch A closed modulo assembly wiring (height+finite
  cert EXIT:0). Remaining Branch A t in {6..19} (t18 worst, no
  height bound), Branch B t=19 Selmer owed, small-t, pronic,
  assembly wiring, GateCert3 Lean unchecked.
- C19: GRH-conditional, Selmer not yet run; port fast exporter
  (norm-image Gram essential at e=37).

## Next queue
1. C13 quotient bnfcertify(bnf,1) one attempt capped 3600s.
2. C13 JSON export + verifier; 269 audit.
3. C19 fast exporter port + run (GRH-labelled).
4. Branch A t8 pilot via general fast exporter; t18 priority.
5. GateCert3 Lean extraction/check (serialized, main only).

## Friction footer
- Trouble: C13 first fast run burned 3600s EXIT:124 in v2 Gram
  nfhilbert (378 calls, per-call price unmeasured at e=25);
  restart then killed the fixed run mid-local-rows.
- Rule: call-count x measured per-call price before launch,
  heartbeat/checkpoint long loops; norm-image Gram is now the
  default v2 pairing at e>=13, nfhilbert Gram banned there.
- Status sheets stacking (status_1410..1625) while STATUS.md
  lags: apply latest sheet to STATUS.md same turn, one live
  sheet max.
