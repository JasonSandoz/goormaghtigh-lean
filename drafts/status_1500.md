# Status 2026-12-19 ~15:00 PST (supersedes status_1440)

## Headline: C7 Selmer PASS
- `drafts/pari_20261219_c7_selmer_fast16.log`:
  **RESULT c7_selmer PASS rank=17 kerDim=1**,
  d0=[0,1,0,0,0,1,1,0,...], sigma_rank=15/15,
  cond1=1, g0ok=1, fast_calls=175,
  **isoUsed=0, depUsed=0**. Export JSON written
  (`drafts/c7_selmer_export.json`, 16670 bytes).
- All local rows are true rows (point / quadpair /
  divpoly with Im-membership certificates); spans
  6/2/2/3, global rank 17 = norm 5 + local 13 − 1
  reciprocity dependence. s=1 now computed, not
  brief-claimed. Verifier recomputation still owed
  before PASS is citable end-to-end (quadpair/divpoly
  certs exporter-asserted).
- Path here: fast coord+Gram (175 nfhilbert vs
  1800s timeout), nonsquare search 1+a*x+b*x^2,
  per-place norm test sets, true-row Families Q/C
  with global-rank acceptance. Iso-completion rows
  (fast8–fast13, rank 14/ker 4) superseded, not
  citable.

## Coleman Branch B
- Stage-1 log D0 gate PASS all t: t7 kernel 11,
  11/11 A_full rows; t13 kernel 23, 21 rows;
  t19 kernel 35, 34 rows (Sage prec10, EXIT:0).
  Necessary-not-sufficient: true Ann needs
  Selmer/generator intersection. C7 s=1 now supplies
  its input; C13/C19 Selmer still owed.

## Unchanged
- t=20/21 Branch A closed modulo assembly wiring
  (height + finite cert EXIT:0).
- C7 h_K=1 certified unconditional. C13/C19 class
  groups GRH-conditional (C13 certify EXIT:124;
  quotient after export).
- H2 OPEN, everything uncommitted per Jason:
  Branch A t in {6..19} (20/21 wiring only),
  Branch B t in {7,13,19} (C7 Selmer+Coleman inputs
  now in hand, assembly/Lean owed), small-t,
  pronic/assembly. GateCert3 Lean draft unchecked.

## Next
1. Verifier branches for quadpair/divpoly + rerun
   verifier on fast16 JSON.
2. Port fast+true-row exporter to general/C13/C19;
   C13 export (GRH-labelled) + 269 audit, quotient
   certify; then C19.
3. Lean: GateCert3 check, C7 instantiation from
   export, t20/21 wiring.

## Friction footer
- Trouble: JSON writer crashed on empty kerSigma
  (concat([])) after all mathematics passed —
  success path untested because kerSigmaDim=0 never
  occurred before. Rule: every JSON writer guards
  empty vector/matrix (jvec/jmat/sigJ*) and a
  toy export with empty kernel is part of exporter
  acceptance, not discovered at PASS.
- Trouble: classify cap 2000 stopped v=2 true-row
  search at span 5/6 (rank 16) though divpoly row
  was 1 try away. Rule: caps are per-family with
  remaining-span print; hitting a cap with span
  short auto-raises once before iso fallback.
- Trouble: status sheets still stacking
  (1410..1500) while STATUS.md lags. Rule stands:
  apply latest into STATUS.md same turn, mark
  earlier sheets superseded; one live sheet max.
