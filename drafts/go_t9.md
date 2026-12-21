# go_t9 — execute trigger (swarm9 6/10)

Scope: this file only. No Lean/git/heavy CAS run by author.
Head at writing: `81bb8c3`. Skeleton `drafts/impl_t9_gen_search.py`
sha256 prefix `cac12c4f94d57564`, calibration on record
`CALIBRATE_OK aux=64 cond_hash=ed62d28dd5f85de4 d0Coords=1001
planted_u0=pass`. `drafts/t9_gen_search.py` still absent — this
sheet is a main-execution trigger, not new design; prior t9 exec
cards (`fold_t9_exec.md` and predecessors) are inputs, superseded
as instructions by this order.

## State, quoted whole

Leaf R1.H2.R1.H1 (Branch A, y≡0 mod 6) first; H2 OPEN,
~81% unconditional / ~55% LTS-submittable (judgement, unchanged),
nothing solved, nothing uploadable to Left to Solve.
t9: GRH-conditional, kerDim=4, threshold 6, slack B=2 (tightest
with t12), cond1=0 genuine — paircheck PASS on GHA run
50848701579 (`v_all_plus=1 d0_pattern_ok=1 calls=38`, EXIT:0) —
kerSigmaDim=1, isoUsed=0, δ_class≤2 open, δ_unit=0.
Enlarged-Γ targets T1=(1,0,1,1), T2=(0,0,1,0); existence not
guaranteed, r∈{2,4}; exhaustion ≠ NONE-EXIST; off-target hit =
finite-index exit, never cond1. A D1 alone closes nothing: cond2
(4 cosets), Coleman p=5 annihilating log D0+log D1, δ_class≤2,
Lean row and LTS packaging all remain. R4b t9 certify diag
(cap600) is a parallel δ slot, not a gate for this lane; its
result folds separately, no cap escalation either lane.

## Go order (main-held, same turn)

1. Preflight: assert skeleton sha prefix `cac12c4f`, export pin
   `7158fdee…21944`, stubs present; any drift = STOP, dated note,
   no silent re-derive.
2. Install byte-identical as `drafts/t9_gen_search.py`;
   recalibrate; require exact `CALIBRATE_OK` line above.
3. Fill exact-stage verifier before any search box: Mumford
   identity + δ-coords from pinned export; GP per-row assignments,
   `quit;`, definitions-load toy RESULT (missing RESULT =
   failure, GP EXIT:0 alone is void).
4. Toy gate (hard precondition): u=y ⇒ (1,0,0,1) α-sign anchor,
   u=y² ⇒ 0, planted-u0 pass, plus mutation/refusal controls.
   Sign convention re-verified here, not assumed from build sheet.
5. Boxes A-int → B1 → B2 → benchmark gate → B3 → E1, first slot
   8,175,095 tests, cap3600 frozen, GHA kind=python, parallel
   per-target; job timeout is headroom only, inner cap binds.
6. Acceptance, conjunctive, parsed from artefact `slot.log`:
   EXIT + RESULT + survivor JSON in artefact + same-slot verifier
   PASS + head sha + peak RSS. Missing RESULT/JSON = failure.
   Pre-registered routing: on-target hit → driver/verifier
   generalisation to 4 cosets, cond2 RHS unchanged; off-target →
   labelled finite-index exit; exhaustion → recorded as
   exhaustion only; EXIT:124 → censored, no cap raise, Jason
   decision to reprice.
7. Same-turn fold: STATUS / plan / OBLIGATIONS / README /
   status sheet superseded in place, labels quoted whole,
   replacement work launched before reporting. Commit/push only
   within Jason's approval scope; R3 held; no LTS upload from
   any t9 sub-result.

## Do not

- No new t9 prep sheet after this one; next t9 artefact must be
  filled-driver sha + toy-verifier RESULT log, or a dated STOP.
- No hand-editing survivor tables into Lean; no tolerance
  widening; no cap/N escalation in-slot.
- No quoting cond1 repair, D1, or paircheck PASS as t9 closure,
  δ progress, or GRH removal.

## Friction footer

Trouble: t9 lane accumulated ≥6 prep/exec sheets after the
paircheck gate landed, with zero filled-driver or toy-verifier
artefacts — prep:gate failure, expiry clauses written but
unenforced (this sheet itself is the logged breach, kept to one
trigger). Rule: a lane whose gate artefact has landed gets
exactly one main-execution trigger; thereafter it is returned
unstaffed until a gate log or dated STOP exists. Apply in next
swarm briefs; measure lanes staffed past expiry (target 0) and
prep:gate ratio per lane; keep/revise/prune by that count.
