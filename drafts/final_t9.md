# final_t9 — enlarged-Γ generator search, execute-or-STOP

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS run by author.

## State, quoted whole

Leaf R1.H2.R1.H1 (Branch A, y≡0 mod 6) first; H2 OPEN
(~81% unconditional / ~55% LTS-submittable, judgement). Nothing solved,
nothing uploadable to Left to Solve.

t9: GRH-conditional, kerDim s=4, threshold 6, slack B=2 (tightest with t12),
cond1=0 genuine (kerSigmaDim=1) — paircheck PASS on GHA run 50848701579,
`RESULT t9_cond1_paircheck v_all_plus=1 d0_pattern_ok=1 calls=38`, EXIT:0.
δ_class ≤ 2 still open; δ_unit=0. R4b t9 certify diag (cap600) is a parallel
δ slot, not a gate for this lane. Targets for a second generator D1:
T1=(1,0,1,1), T2=(0,0,1,0); existence not guaranteed, r∈{2,4} ceiling —
exhaustion of a search box is never NONE-EXIST. D1 alone closes nothing:
cond2 (4-coset generalisation), Coleman p=5 annihilating log D0+log D1,
Lean row naming D1, and δ_class≤2 all remain owed after a hit.

Artefact state carried from `then_t9.md`: skeleton
`drafts/impl_t9_gen_search.py` present, calibration on record
(`CALIBRATE_OK aux=64 cond_hash=ed62d28dd5f85de4 d0Coords=1001
planted_u0=pass`); installed driver `drafts/t9_gen_search.py` absent.
This sheet breaches the prior expiry by being staffed; logged as such.
Next artefact must be the filled driver + toy-verifier RESULT log,
or a dated STOP — not another sheet.

## Final, in order (main-held)

1. Preflight sha asserts on skeleton + pinned t9 export; drift = STOP,
   never re-derive targets from a drifted export.
2. Byte-identical install as `drafts/t9_gen_search.py`; recalibrate and
   reproduce the CALIBRATE_OK line exactly.
3. Fill the exact-stage verifier (Mumford identity + δ-coords from the
   pinned export; GP per-row assignments, `quit;`, definitions-load toy
   RESULT — missing RESULT = failure, GP EXIT:0 alone proves nothing).
4. Toy gate as hard precondition before any search box: u=y ⇒ (1,0,0,1)
   (α-sign anchor), u=y² ⇒ 0, planted-u0 pass, plus mutation/refusal
   controls. Sign convention re-verified here, since no known D1 exists
   to check it against later.
5. Fill boxes A-int → B1/B2 → benchmark gate → B3 → E1; first slot
   8,175,095 tests, cap3600 frozen, GHA kind=python (parallel per-target;
   local Lean/CAS serialization unchanged). No cap raise in-slot;
   expiry recorded as expiry.
6. Conjunctive acceptance parsed from artefact `slot.log`: EXIT +
   RESULT + survivor JSON + same-slot verifier PASS. Off-target hits
   labelled off-target (finite-index exit, never cond1). Exhaustion
   routed as box-exhausted only.
7. Same-turn fold into STATUS/plan/OBLIGATIONS/status sheet with labels
   whole; replacement work launched before reporting.

## Do not

- No further t9 prep sheet until a gate log or dated STOP lands.
- No cond2/Coleman/Lean claim from a D1 hit alone; no LTS upload.
- No bare "H1" — fully-qualified leaf names only.
- No silent cap/N escalation; caps frozen as authorised.

## Friction footer

Trouble: ≥8 t9 prep sheets since the paircheck gate landed, zero gate
artefacts — prep:gate failure, expiry clauses written but unenforced by
staffing (this sheet included). Smallest fixing rule: a gate-landed lane
gets one execution trigger, then is returned unstaffed until a gate log
or dated STOP; verified skeletons ship as filled driver + toy RESULT in
the same swarm. Measure next swarm by artefact kind: target ≥1 t9 gate
log, 0 new t9 prep sheets; keep/revise/prune the rule on that count.
