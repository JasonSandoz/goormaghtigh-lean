# Status 2026-12-19 ~16:05 PST (supersedes status_1500)

## Headline: C13 fast exporter timed out in fast-place setup
- `drafts/pari_20261219_c13_selmer_fast1.log`: **EXIT:124,
  timeout 3600s**, no RESULT, no rank/kerDim/sigma.
  Do not quote any C13 Selmer dimension from this run.
- What did complete, fast: idealstar structure 244ms
  (cyc = twenty-six 2s, as expected at deg 25);
  field sign [1,12], index 1101824, clgp trivial,
  12 fundamental units (GRH-conditional, certify
  skipped by design); S splitting as pinned
  (2:(25,1); 3: nine primes; 538073 / 1167482317 /
  3456875449 / 140841385373621: 6/6/4/6 primes,
  |S_K|=32); bnfsunit S-classgroup trivial;
  all 31 principal S-generators a14..a44 computed
  with empty exponent vectors; ambient basis stage
  reached in ~seconds.
- Localisation: log stops after "stage ambient
  basis", i.e. inside `setupFastPlaces()` before the
  first "fast place" print — the v=2 Gram
  calibration (dim 27, ~378 nfhilbert calls at the
  totally ramified e=25 prime) is the prime suspect.
  Which call/row it stalled on is not in the log:
  no per-call heartbeat was printed. Per-call
  nfhilbert price at e=25 was flagged unmeasured in
  `c13_export_fast_plan.md`; C7's ~80ms/call at e=13
  plainly does not extrapolate.
- Next C13 step is redesign, not rerun: time ONE
  nfhilbert call at P2 (light pre-flight), then
  either budget 378 × measured price, shrink the
  Gram calibration (symplectic basis / fewer reps /
  pairing via ideallog coordinates instead of
  nfhilbert), or checkpoint Gram rows to disk so a
  timeout keeps partial progress. 269 audit and
  quotient certify remain after a successful export,
  not before.

## C7 Selmer PASS stands (calibration complete)
- `drafts/pari_20261219_c7_selmer_fast16.log`:
  **RESULT c7_selmer PASS rank=17 kerDim=1**,
  sigma_rank=15/15, cond1=1, g0ok=1, fast_calls=175,
  **isoUsed=0, depUsed=0**; spans 6/2/2/3, all rows
  true rows (point/quadpair/divpoly).
- Verifier: PASS (0 errors, 0 warnings) on the
  export JSON after stripping its leading `json`
  header line; rank(M)=17, dim ker=1, left ker=1
  (reciprocity) recomputed. Quadpair/divpoly square
  certs remain exporter-asserted per flag text.
- C7 h_K=1 certified unconditional (bnfcertify=1).

## Coleman Branch B
- Stage-1 log D0 gate PASS all t (Sage prec10,
  EXIT:0): t7 kernel_dim=11, A_full_pass_rows=11;
  t13 kernel_dim=23, 21 rows; t19 kernel_dim=35,
  34 rows. Necessary-not-sufficient: true Ann needs
  Selmer/generator intersection — C7 s=1 supplies
  its input; C13/C19 Selmer still owed, and C13 is
  now blocked on Gram cost, above.

## Unchanged
- t=20/21 Branch A closed modulo assembly wiring
  (height bounds + finite cert EXIT:0); C70/deg-41
  off critical path.
- C13/C19 class groups GRH-conditional (C13 full
  bnfcertify EXIT:124 earlier; quotient certify only
  after export). No silent GRH upgrade.
- H2 OPEN, everything uncommitted per Jason (until
  both walls finished): Branch A t in {6..19}
  (20/21 wiring only; t=18 worst, no height bound),
  Branch B t in {7,13,19}, small-t, pronic/assembly.
  GateCert3 Lean draft still unchecked.

## Next
1. C13 Gram redesign: single-call nfhilbert timing
   at e=25 first; heartbeat + checkpointing in
   `gramFromReps`; only then a budgeted rerun.
2. Lean (serialized, main agent): GateCert3 check,
   C7 instantiation from fast16 export, t20/21
   assembly wiring.
3. Port lessons to C19/general exporter before any
   deg-37 run — same Gram wall, worse.

## Friction footer
- Trouble: full 3600s C13 slot launched with the
  e=25 per-call nfhilbert price unmeasured, despite
  the plan's pre-flight timing gate; the hour bought
  no Gram row and no localisation finer than
  "setupFastPlaces". Rule: budget = call-count ×
  measured per-call price at target ramification
  BEFORE launch, enforced — an unmeasured price is
  a stop, not a footnote; long Gram loops print a
  heartbeat (row/call count + elapsed) and
  checkpoint partial matrices so EXIT:124 still
  returns data.
- Trouble: status sheets keep stacking
  (1410..1605) while STATUS.md lags. Rule stands:
  apply latest into STATUS.md same turn, mark
  earlier sheets superseded; one live sheet max.
