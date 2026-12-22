# swarm118 lane2 — t18 gap: premise superseded twice; mismatch already adjudicated, gap already closed

Date: 2026-12-21. Audit only, no Lean/GHA/git run. H2 OPEN,
`delta_paid=0`, `closes=0`. **Do not launch a t18 gap-1 generator
probe.** Every element of the brief (span 10/11, enlarged infeasible
index 2, v missing, deg15 coords mismatch unadjudicated) was true at
`drafts/swarm108_t18_c19_enlarged_feasibility.md` and is now stale.

## 1. The mismatch: exact adjudication (swarm109, EXIT:0)

Source: `drafts/swarm109_crack21_t18_record.md` (light recomputation
~3.5s, exact long division over Q + `Slice(18)` coords recomputed,
not transcribed). Curve `X^2=f_18`, coeffs `[1]+[4]*35`, deg 35,
genus 17; Selmer `drafts/t18_selmer_fast_v3.json` sha256
`4ae025ab3243c7e11f51ff1558e214041cb7b72a3ac57c5e2ef02b3ae0c40850`,
kerDim=kerDimUpper=11, isoUsed=0, GRH-conditional.

- deg14 hit: `u=[1,1,0,1,0,0,1,-1,0,0,0,1,0,0,1]`,
  `v=[-1,0,-2,-4,0,-2,0,0,-2,0,0,0,2,-2]`,
  coords `[1,0,0,1,0,1,1,1,0,1,0]` = header (match=1).
  `Norm(f18 mod u)=933267001237561=30549419^2`, `u|v^2-f18` exact.
- deg15 hit: `u=[-1,1,0,1,-1,0,0,-1,1,-1,1,0,1,1,0,1]`,
  **`v=[-1,0,-4,0,-2,4,-2,0,-2,0,0,-2,0,-2,2]` (v no longer
  missing)**, `u|v^2-f18` exact (quotient recorded in swarm109 §1),
  `Norm=122171941197109772721=11053141689^2`, u separable,
  factorisation `(y^2+y+1)*(deg-13 irreducible)`.
  **Correct coords `[0,1,0,0,0,1,1,1,0,1,0]`; crack21 header
  `[0,1,0,0,1,0,1,0,0,0,0]` is a transcription error.** Proof:
  header vector lies inside base span (rank(base+header)=9=rank
  base), so it cannot be the raising hit crack21's in-code
  classification found; recomputed vector raises 9→10 alone, same
  new direction as deg14 (xor `[1,1,0,1,0,0,0,0,0,0,0]` in base
  span; header xor `[1,1,0,1,1,1,0,1,0,1,0]` not in base span).
  Both hits c11=0, so at that point span stayed 10/11, gap 1,
  pi2 index 2 (1024 vs im sigma 2048) — swarm108/109 numbers were
  correct then.

## 2. The gap: closed by crack24, enlarged now feasible (verified)

- `drafts/crack24.py` RESULT EXIT:0, 174.3s, tested=52,977,698:
  deg14 `u=[1,0,0,0,0,0,2,0,1,0,-1,-1,1,-1,1]`,
  `v=[7,6,2,0,2,2,12,8,8,4,-2,-8,0,-2]`,
  coords `[1,1,1,1,1,1,1,1,1,0,1]`, **c11=1** — exactly swarm108's
  closing test (old span `={c:c11=0}`, annihilator e11).
  Span 10/11→**11/11**.
- `drafts/swarm111_t18_enlarged_recompute.py`: span_new=11/11,
  pi2_new=im_sigma=2048, index_new=1, mutations 64/64, EXIT:0.
  Basis `D0,D3,D5,D6,D7,D9,D11,D12,D18,crack21_deg14,crack24_deg14`;
  crack21_deg15 is non-basis relation/calibration only, with the
  swarm109 corrected coords (swarm111 spec lines 82/171/197-198).
- `drafts/swarm112_t18_enlarged_independent_verify.log` RESULT
  EXIT:0: span=11/11, span_without_crack24=10, crack24_c11=1,
  mumford_exact=3/3, orbit_exact=11/11, coords_recomputed=15/15,
  pi2=im_sigma=2048, pi2_eq_im=1, cond1=1, lean_binding=1,
  imports_producer=0, **mutations=136/136**, GRH=1, stage1=1,
  q_computed=0. Enlarged-Gamma cond2 vacuity tag
  `im_eq_pi2Gamma_enlarged` is feasible at t18 (computed-kernel
  only); index-2 infeasibility is retired.
- Corroborated: `drafts/swarm116_t18_next.md` ("do NOT launch a
  gap-1 producer", premise superseded), `drafts/swarm117_q1_t18_repin.md`
  (crack24 11/11 chain on ref), `drafts/swarm116_producer_ledger_spec.md:118`
  ("gap-1 briefs forbidden" for t18).

## 3. Exact remaining fix (one line, outside this lane's write scope)

`drafts/crack21.py:96` docstring still carries the wrong deg15
coords `[0,1,0,0,1,0,1,0,0,0,0]`. Fix = replace that one vector
with `[0,1,0,0,0,1,1,1,0,1,0]` (and cite swarm109 record; ideally
add the deg15 v above). No downstream artefact consumed the wrong
vector as truth: consumers already pin it as the known-wrong
negative control (`drafts/gen_cond2_bridge.py:1063-1065`,
`drafts/swarm112_t18_enlarged_independent_verify.py:121`
`WRONG_CRACK21_15`, crack22.py:78/110 match=0 check) — those
references must NOT be "fixed", only the crack21 docstring claim.
This lane writes only this sheet, so the edit is flagged, not done.

## 4. Next step (not a generator probe)

Main-held Lean slot on `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`
sha256 `afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e`,
5,968 lines, 81 theorems, `--check` byte-identical (swarm112
preflight), caps inner1800/min60/oai=false precedent, mandatory
`--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`, dedupe before
dispatch; then axioms gate (4 t18 theorems min, subset of
{propext, Classical.choice, Quot.sound}). Per swarm116_t18_next /
swarm117_q1_t18_repin. Ceilings whole: GRH=1, Stage-1,
q_computed=0, isoUsed=0, kerDimUpper=11, localDim=37; never bare
"t18 cond2=1"; delta_class/certify, saturation (3-sat UNKNOWN),
Coleman logs of 11 basis gens, S1a/S1c still owed. No Jason
decision owed for the slot at precedent caps; cap raise / same-shape
retry after OOM would need Jason.

RESULT swarm118_t18_gap premise=superseded mismatch_adjudicated=swarm109 deg15_coords=[0,1,0,0,0,1,1,1,0,1,0] header_wrong=[0,1,0,0,1,0,1,0,0,0,0] v_missing=0 span=11/11 crack24_c11=1 pi2_eq_im=2048 verifier_mutations=136/136 remaining_fix=crack21.py:96_docstring_one_line generator_probe=0 next=main_lean_slot+axioms GRH=1 stage1=1 q_computed=0 lean_run=0 gha_run=0 git_run=0 delta_paid=0 closes=0 EXIT:0

Friction footer: brief was written from swarm108-era state (and
lagging STATUS/memory headline 10/11) after swarm109+111+112+116+117
had already adjudicated, closed, and independently verified t18 —
third recorded instance of this exact stale t18 gap-1 brief
(swarm116_t18_next, swarm116 ledger "gap-1 briefs forbidden").
Smallest fixing rule: swarm briefs for a slice must cite the latest
`swarm*_t18_next`/producer-ledger RESULT line and its date, and main
greps `span=11/11|gap-1 briefs forbidden` for the slice before
dispatching any producer lane; a lane whose premise grep hits a
superseded RESULT writes the audit sheet only (as here) and main
reassigns it same-turn. Also: crack21.py:96 wrong vector survived
because swarm109's write scope excluded it — adjudication sheets
should carry a one-line docstring-fix permission for the exact
vector they adjudicate.
