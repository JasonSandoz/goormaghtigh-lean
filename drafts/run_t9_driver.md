# Run: t9 generator-search driver (main-held, next artefact = code + log)

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS
run by author. This sheet expires after one swarm: the next t9
artefact must be the filled driver sha + toy-verifier RESULT
log, or a dated STOP. A further prep sheet is unstaffed.

Measured at writing (re-measure at run; drift = STOP):
skeleton `drafts/impl_t9_gen_search.py` sha256
`cac12c4f94d57564aa236277ca403e6d97fc5389b7608198b60aa878d40cca1e`,
stubs `stage_a_int` :137 / `stage_b` :138 / `stage_e` :139,
`drafts/t9_gen_search.py` absent, calibration on record
`CALIBRATE_OK aux=64 cond_hash=ed62d28dd5f85de4
d0Coords=1001 planted_u0=pass`.

## State quotable whole

t9 v3 GRH-conditional, kerDim s=4/threshold 6/slack 2,
cond1=0, kerSigmaDim=1, ker σ=⟨(1,0,1,1)⟩,
d0Coords=(1,0,0,1), isoUsed=0, clgp order 2, export
`drafts/t9_selmer_fast_v3.json` sha256 `7158fdee…21944`.
Paircheck PASS (GHA 50848701579, `v_all_plus=1
d0_pattern_ok=1 calls=38`) ⇒ cond1=0 genuine, Γ=⟨D0⟩
halving blocked. Repair iff coords(D1) ∈
{T1=(1,0,1,1), T2=(0,0,1,0)}; off-target = finite-index
exit, never repair. Existence ceiling r∈{2,4}; exhaustion
≠ `NONE-EXIST`, ≠ r=2 proof. Verified D1 alone closes
nothing (δ_class≤2, B1/B2a/B2b/B3/C1/C2 owed); no LTS
upload from this lane.

## Run order (stop at first failure)

1. Preflight: skeleton + export sha256 exact,
   `t9_gen_search.py` absent. Mismatch ⇒ STOP verbatim;
   never re-pin or re-derive T1/T2 to match drift.
2. Install byte-identical (`cp impl_ → t9_gen_search.py`),
   `--calibrate` must reproduce the exact RESULT above,
   EXIT:0. Missing RESULT = failure at any EXIT.
3. Exact verifier in installed driver only: monic u,
   deg ≤8, integer coeffs as strings, no floats; GP
   recomputes Mumford identity v²≡4f₉+1 (mod u) and
   δ-coords from pinned export, (−1)^d applied. GP
   per-row assignments / wrapped `main()`, ends `quit;`,
   definitions-load toy RESULT before real work.
4. Toy gate (hard precondition, α-sign anchor):
   u=y ⇒ (1,0,0,1); u=y² ⇒ 0; planted-u0 pass; mutation
   + refusal controls fail as designed. Any toy failure
   ⇒ no box opens.
5. Boxes A-int → B1/B2 → benchmark gate → B3 → E1,
   8,175,095 tests, cap3600 frozen, GHA kind=python,
   parallel per-target. No in-slot cap raise/rerun.
6. Acceptance conjunctive, parsed from artefact
   `slot.log`: EXIT + RESULT + survivor JSON + same-slot
   verifier. Hit/off-target/exhaustion/expiry routing
   pre-registered in `exec_t9_driver_apply.md`; labels
   ride every number whole.

## Do not

- Do not edit the skeleton (calibration record) or pin
  asserts; do not shorten the state block above.
- Do not quote exhaustion as nonexistence, off-target
  as cond1 repair, or D1 as t9 closure.
- Do not dispatch before toy gate passes; GP EXIT:0
  without RESULT is failure (paircheck void precedent).

## Friction footer

Trouble: t9 lane stacked prep sheets (build/apply/gate/
exec) while driver stayed a skeleton — prep:gate failure,
same pattern as sheet-shaped readiness twice before.
Rule: one-swarm expiry on run sheets; next artefact is
filled driver sha + toy-verifier RESULT log or dated
STOP, verified by sha256 + RESULT grep at fold. Apply
in next briefs; keep/revise by whether gate log lands.
