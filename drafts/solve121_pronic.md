# Lane10 solve121 — pronic/Matveev wiring+check EXECUTED

2026-12-22. Head `20a83e2` at execution. Gate:
`drafts/solve121_pronic.py` -> `drafts/solve121_pronic.log`
RESULT+EXIT:0 (re-runs `drafts/pdf_matveev.py` end-to-end, ~5s,
GP via sage env; no Lean, no GHA, caps untouched).

Verdict: H2 OPEN, closes=0, delta_paid t9 only, judgement
~86%/~60% unchanged. `pronic_large_t` still LABELLED/undischarged
in BridgeInputs (7 fields: hg, closed_small_assembly,
pronic_large_t, closed_small_t, curve_A, curve_B, curve_B_small);
use site `H.pronic_large_t s hpronic` in `no_rawSol`; no supplier
imported/called in bridge (doc mention of
`h2_pronic_universal.lean` only). This lane is a check execution,
not a discharge and not closer in Lean terms.

## Executed facts

1. Matveev route (was script-on-disk since 2026-12-21, no banked
   log / no STATUS fold found): now run and banked. All 19 pronic
   bases, gamma_total=62, bnfcertify=1 at every base (unconditional
   quadratic class groups; nonprincipal ideals dropped, e.g.
   y=1640 gamma=2/8 ideals, y=1332 d0=11 not 1331), Matveev
   worst T0=7.966e16 (y=992), exact lattice reduction
   worst t_red<=11.21 (y=72) << 2521 at every base/gamma.
   Ceiling whole: Matveev is EXTERNAL/labelled, no Lean Matveev
   on pin (v4.34.1/Mathlib d13f23b7), interval log certificates
   are script-level, assembly wiring owed. Pronic slice is
   closed modulo those labels only — never quote as
   `pronic_large_t` discharged.
2. Sequence-kill route arithmetic re-verified per base: every
   y=k(k+1) in bridge `pronic19` (list == pdf_matveev BASES, no
   drift) has a non-Wieferich prime p|(2k+1), p<=89 (smallest
   choices in log; y=1560 p=79 not 13). So formalised
   `h2_pronic_universal_non_wieferich` (sorry-free) applies at
   sequence level for all 19; missing piece remains the m=1
   bridge RawSol -> pronicSeq = +-1 (orientation/collapse),
   not BHV. BHV `Q != 0` repair is now present in
   `h2_pronic_complete_bhv.lean` (2 hits, :206/:211) — supersedes
   older "repair ready, not applied" sheets; BHV itself stays
   OPEN-PUBLISHED, never a discharge.
3. Mutations in gate: non-pronic 73 rejected; Wieferich 1093
   detected (pow check fires), so non-Wieferich test is not
   vacuous.

## Next (either route, both wiring/formalisation-bound)

- Matveev: statement-form audit of external Matveev (heights/B)
  vs a labelled BridgeInputs replacement field, or port; then
  gamma/interval certificates as Lean data. Cheapest honest
  step: replace `pronic_large_t` doc route with the two labelled
  routes + this log pointer (docs-only, main-held).
- Sequence: m=1 orientation bridge (surviving splits
  (380,5),(552,8),(600,8),(1892,11) collapse certificates).
Do not staff another pronic prep/audit sheet without one of
these artefacts.

RESULT solve121_pronic fields=7 pronic_large_t=LABELLED_UNDISCHARGED bases=19 nonwieferich_all=1 p_max=89 matveev_gamma_total=62 certify_all=1 worst_T0=7.966e+16 worst_t_red=11.21 t_red_below_2521=1 matveev_external=1 lean_matveev_on_pin=0 supplier_wired=0 bhv_Q_ne_zero=2 delta_paid=0 closes=0
EXIT:0

## Friction footer
- Trouble: pdf_matveev.py sat 1 day as written-not-run/not-folded
  (no log, zero STATUS mentions) while pronic prep sheets
  accumulated; first gate run also false-failed on doc-mention
  grep and a field regex missing capitals (curve_A) reporting
  fields=4 — wiring greps must distinguish doc/import/call and
  be mutation-checked.
- Rule: a script claiming a bound is not landed until its
  RESULT+EXIT log is banked and folded same cycle; gate scripts
  assert exact field lists (names, not counts from loose regex).
- Measure: next pronic artefact = labelled-field docs diff or
  m=1 bridge artefact; another audit sheet = failure.
