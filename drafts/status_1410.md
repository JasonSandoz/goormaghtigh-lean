# Status 2026-12-19 14:10 PST

H2 OPEN. Everything uncommitted; nothing pushed/submitted
(Jason: leave uncommitted until both walls finished).

## Closed / checked

- t=20/21 Branch A closed modulo assembly wiring: constA=202/100
  height bounds (t20 y<1800000, t21 y<12800) EXIT:0 in
  bridge_full; finite certificate `h2_t20_t21_finite.lean`
  EXIT:0 in 101s (`drafts/check_20261219_t20_t21_finite_v5.log`;
  t20 forcing primes 5/41, step 2460, 19 survivors; t21
  24 survivors; witness primes <=59). C70 ECM and degree-41
  bnfinit off critical path. Wiring plan:
  `drafts/t20_t21_wiring.md` (restate curve_A to t<=19).
- Valuation-kill Lean EXIT:0.
- C7 h_K=1 certified unconditional (bnfcertify=1, reproduced in
  every exporter run).

## Wall 1 (Selmer) — in progress, s=1 not yet computed

- C13 full bnfcertify EXIT:124 (>1h deg25); C13/C19 remain
  GRH-CONDITIONAL. Quotient certify after C13 export; no silent
  flag upgrade.
- C7 export legacy runs failed: beta span v=2 2/6, then
  nfhilbert throughput timeout EXIT:124 at 1800s.
- Fast local rows implemented (idealstar/ideallog coordinates +
  Gram matrix once per place, rows by F2 dot product;
  `drafts/c7_fast_exporter_code.md`, toy t=3 validated):
  idealstar structure 10ms, v=2 Gram setup ~9.6s / 121
  nfhilbert calls, all places ~9.9s / 151 calls total.
- Fast run 3 (`drafts/pari_20261219_c7_selmer_fast3.log`):
  spot-check v=2 OK, beta span reached 3/6 (y0=0, 2, 5/4 —
  infinity-disk candidate now contributing), then FAIL beta
  span short. Candidate pool still too thin at v=2; Patch B
  maximal-isotropic completion is the guaranteed fallback
  (`drafts/c7_export_v2_patch.md`).
- coordOdd even-f bug found en route: norm-to-F_p Legendre is
  always +1 when f even; residue-field Legendre required.
  Fast run 4 in progress at write time (log through norm
  matrix rank=5, no RESULT yet) — do not quote matrix/kerDim/
  sigma-rank/cond1 until RESULT PASS + verifier.

## Wall 2 (Coleman) — design ready, data gated

- C7 S-centred exact valuation v3(F_alpha(P))=m resolves probe
  conflict; closure conditional on Selmer s=1 + one named
  primitive row A(2) mod 3 != 0.
- C13/C19 generalisation audited; dim(Ann) does not imply a
  row outside ker(A(2) mod 3) — per-t row empirical until
  Sage log D0 / sigma export.
- GateCert3 Lean draft ready (`drafts/coleman_gate_lean_draft.md`),
  unchecked; p=7 Branch B rejected as route.

## Remaining

Branch A t in {6..18} (F(t)<0, no spectral height bound;
Selmer/Coleman only, t=18 worst, t=8 pilot next after C7
calibration), Branch B t in {7,13,19}, small-t, pronic/
assembly wiring. Queue: `drafts/cas_queue_1305.md`.

## Friction footer

- Trouble: STATUS body stale within the hour twice today;
  append sheets stacked unapplied; exporter candidate pool
  thinness only visible after full runs; coordOdd norm-Legendre
  silently degenerate at even f (toy t=3 did not cover f=6).
- Rule: result turns update STATUS same turn with RESULT/EXIT
  quoted verbatim and stage reached/not-computed named; toy
  validation must cover the target's splitting types (incl.
  even f) before production; beta-span briefs state per-family
  span prediction and Patch B fallback pre-registered.
- Expected effect: no stale-status reconciliation cost; span
  failures become pre-registered branch switches, not surprises.
