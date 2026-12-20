# Status 2026-12-19 14:25 PST (draft append for STATUS.md)

## Update 2026-12-19 14:25 PST
- t=20/21 Branch A closed modulo assembly wiring (unchanged
  since 13:05): constA=202/100 height bounds EXIT:0 +
  finite certificate EXIT:0 (101s). C70 ECM / deg-41 bnfinit
  off critical path. Wiring patch designed
  (drafts/t20_t21_wiring.md: restate curve_A to t<=19),
  not yet applied/checked.
- C7 Selmer fast exporter implemented and iterated
  (fast..fast13 logs): idealstar structure 10ms, fast places
  setup ~9.7s total, 151 nfhilbert calls (vs 10^3-10^4
  legacy). Beta spans now reach targets at every place
  (v=2: 6/6 via iso-completion after point families 3/6;
  v=3: 2/2 iso; v=17: 2/2; v=P: 3/3) BUT stacked matrix
  M rank=14, not 17: RESULT FAIL rank M != 17
  (drafts/pari_20261219_c7_selmer_fast13.log). So local rows
  span targets yet total rank short by 3 — row correctness /
  iso-completion / norm-row overlap under diagnosis; s=1
  still NOT computed, no kerDim/sigma/cond1 quotable.
  Export JSON is a 5-byte stub, not data.
- Sage log D0 t=13 (prec10) launched serialized ~14:24 PST,
  timeout 1800, log drafts/sage_20261219_t13_logD0_prec10.log;
  outcome pending at writing. Purpose: A(2) gate row
  existence for C13 (empirical, dim Ann does not imply).
- C13/C19 GRH-conditional unchanged (certify EXIT:124);
  quotient after export. Coleman C7 gate conditional on
  s=1 + named row A(2) mod 3 != 0, unchanged.
- Everything uncommitted; H2 OPEN: Branch A t in {6..19}
  (20/21 wiring only), Branch B t in {7,13,19}, small-t,
  pronic/assembly.

## Friction footer
- Trouble: fast exporter burned 13 iterations; spans hitting
  targets masked rank shortfall until stacked-matrix assert.
  Rule: exporter acceptance prints rank contribution per
  place (incremental rank of stacked rows) during local
  loop, not only span counts; span target != rank target
  when iso-completed rows may lie in norm-row span.
- Trouble: STATUS body stale within ~1h again (13:05 says
  fast design ready; by 14:25 implemented + rank FAIL).
  Rule: CAS RESULT lines append to STATUS same turn with
  stage reached / not-computed list.
