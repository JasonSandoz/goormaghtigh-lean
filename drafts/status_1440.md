# Status 2026-12-19 14:40 PST (draft append for STATUS.md)

## Update 2026-12-19 14:40 PST
- t=19 Coleman log D0 Stage-1 PASS (Sage 10.10, p=3,
  prec 10, 409.04s, EXIT:0):
  drafts/sage_20261219_t19_logD0_prec10.log,
  export drafts/coleman_t19_p3_logD0_export.json.
  RESULT kernel_dim=35, A_full_pass_rows=34,
  A_hol_pass_rows=18, gate_row=0; root 467336 mod 3^12,
  g' mod 9 = 4. Named primitive annihilator row with
  A(2) != 0 mod 3 exists at D0-only stage for C19.
  Necessary, not sufficient: true Ann still needs
  Selmer/generator intersection; saturation guards /
  prec-15 confirm per plan before quoting as gate.
  With t=13 Stage-1 PASS (14:30), both C13/C19 now
  have D0-stage gate rows; Coleman side is no longer
  the blocker — Selmer s / true-Ann intersection is.
  t=7 log D0 run in flight at write time
  (drafts/sage_20261219_t7_logD0_prec10.log, no RESULT
  yet — do not quote).
- C7 Selmer row5=row13 identified
  (drafts/c7_row5_row13.md): global Hilbert
  reciprocity for beta0=-1/z (the D0 class), not norm
  double-count. Norm + genuine point rows rank 12
  with that unique dependence — point matrix exactly
  as independent as reciprocity allows. The 5 iso rows
  add only 2 rank (12->14) where 5 needed; all three
  excess dependencies involve iso rows. Excess kernel
  is entirely iso-row / true-local-restriction-rank
  phenomenon (incl. v=3 possibly imposing 0 on
  ambient). M rank 14, ker 4, d0 in ker (fast13);
  do not quote s=1, s=4, or ker 4 as Selmer dimension.
  Next: direct nfhilbert beta0 row at v=P (predicted
  zero), direct v=3 rows y0!=0, witness-back /
  global-independence criterion for v=2 iso rows.
- t=20/21 Branch A closed modulo assembly wiring,
  unchanged (height + finite cert EXIT:0).
- C13/C19 class groups GRH-conditional unchanged
  (C13 certify EXIT:124; quotient after export).
  C7 h_K=1 certified unconditional.
- Everything uncommitted per Jason; H2 OPEN:
  Branch A t in {6..19} (20/21 wiring only),
  Branch B t in {7,13,19}, small-t, pronic/assembly.
  GateCert3 Lean draft still unchecked.

## Friction footer
- Trouble: status sheets stacking every ~10 min
  (1410/1420/1425/1430/1440) while STATUS.md itself
  lags; readers must diff five drafts to find current
  state. Rule: apply the latest status sheet into
  STATUS.md same turn it is written and mark earlier
  sheets superseded in place; one live sheet max.
- Trouble: iso-completion met within-place span
  targets yet added only 2/5 global rank — span was
  reported as progress while rank was the gate.
  Rule: every local-row completion reports global
  stacked rank increment in the same log line as span;
  span without rank increment is not progress.
