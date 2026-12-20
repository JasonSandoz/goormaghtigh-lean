# Status 2026-12-19 14:30 PST (draft append for STATUS.md)

## Update 2026-12-19 14:30 PST
- t=13 Coleman log D0 Stage-1 PASS (Sage 10.10, p=3,
  prec 10, 82.74s, EXIT:0):
  drafts/sage_20261219_t13_logD0_prec10_v3.log,
  export drafts/coleman_t13_p3_logD0_export.json.
  RESULT kernel_dim=23, A_full_pass_rows=21,
  A_hol_pass_rows=12, gate_row=0. So a named primitive
  annihilator row with A(2) != 0 mod 3 exists at the
  D0-only stage for C13. Necessary, not sufficient:
  true Ann still needs Selmer/generator intersection;
  saturation guards / prec-15 confirm per plan before
  quoting as gate. Two earlier attempts failed on
  float exponent (p**negative int) — script bug, fixed
  via K(p)**int; logs _prec10.log/_v2.log are the
  failures, _v3.log is the pass. Do not cite v1/v2.
- C7 Selmer: M rank 14, ker 4, d0 in ker, spans 6/2/2/3
  (fast13 log); expectation under audit
  (drafts/c7_ker4_audit.md). Brief claim s=1 was never
  computed/proved; ker 4 contradicts the brief, no
  proved fact, and sits exactly at threshold t-3=4.
  Current ker bounds true dim Sel from neither side
  (5/13 local rows iso-completed, not proved in
  Im delta_v). Block cumranks 5/11/12/13/14: one
  deficit per odd place; minimal-S submatrix ker stays
  4. v=3 discriminator now DONE (fast13 DEBUG lines):
  rowFast = rowDirect = zero row for y0=0 beta, coord
  ranks [15,6,6,8] full — v=3 Gram/coords not
  degenerate; point rows at v=3 genuinely vanish on
  ambient. Next decisive: identify row5=row13
  functional, witness-back v=2 iso rows, restate
  expected rank before any rerun assert. Do not quote
  s=1, s=4, or ker 4 as Selmer dimension.
- t=20/21 Branch A closed modulo assembly wiring,
  unchanged (height + finite cert EXIT:0; wiring
  designed, not applied/checked).
- C13/C19 class groups GRH-conditional unchanged
  (C13 certify EXIT:124; quotient after export).
  C7 h_K=1 certified unconditional.
- Everything uncommitted per Jason; H2 OPEN:
  Branch A t in {6..19} (20/21 wiring only),
  Branch B t in {7,13,19}, small-t, pronic/assembly.
  GateCert3 Lean draft still unchecked.

## Friction footer
- Trouble: Sage script passed --self-test yet crashed
  twice in production on p**mv with mv negative
  (float), a path self-test never exercised.
  Rule: gate scripts self-test the exact production
  scaling path with a negative-valuation toy vector;
  p-adic scaling always via K(p)**int, never int**int
  with possibly negative exponent.
- Trouble: ker4 audit listed v=3 nfhilbert-vs-rowFast
  check as outstanding while fast13 log already
  contained it (both zero). Rule: audit "decisive
  next" lists grep the latest log for DEBUG/RESULT
  lines before declaring a discriminator unrun.
