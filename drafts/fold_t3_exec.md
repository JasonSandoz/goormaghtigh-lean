# swarm8 6/10 — FOLD t3 exec: gate evidence or dated STOP

Scope: ONLY this file. NO Lean/git/heavy CAS run by author; nothing
committed/pushed/submitted by author. Supersedes the t3 prep chain
(probe → adjudication → G2 → impl → apply → gate → exec → run → do)
as inputs only; this is the fold instruction, not new design.

## State, quotable whole

- Leaf R1.H2.R1.H1 (Branch A, y≡0 mod 6) first; H2 OPEN,
  ~81% unconditional / ~55% LTS-submittable (judgement, unchanged).
  Nothing solved, nothing uploadable to Left to Solve.
- t3 genus 2; Exact-3 threshold t−3=0 fails by design; p=13
  Chabauty-side route. Field unconditional: certify toy2
  `RESULT t3_certify mode=full cert=1 clgp=1 fu=2`.
- Probe GHA 50848709075 EXIT:0:
  `RESULT t3_field_probe disc=89424 disc_ok=0 clgp_order=1 fu_count=2 n2=1 n3=2 n23=2 gp=[2, 17, 3]`
  Adjudicated: d_K=89424=2⁴·3⁵·23; 1430784 was disc(g), ratio
  16=index² (index 4). Ramified {2,3,23}; no kill condition hit.
- Frozen G2: amb=8, targets=[2,1,1], M 8×8, S=[2,3,23],
  norm tests `[[-1,2,5],[-1,3],[5,23]]`, fieldDisc 89424.
- Pre-state re-verified at writing: `drafts/t3_selmer_fast_v3.gp`
  ABSENT; workflow artefact copy `drafts/*.json`
  (heavy-slot.yml:99) so exporter JSON rides the artefact.
  Re-grep both at execution minute; drift = STOP, not silent fix.

## Execute + fold (main-held, same turn, caps frozen)

1. Generate schema-v2 via `make_exporter.py`, frozen params,
   certify merged from toy2. Pass: EXIT:0, nfhilbert count 0,
   sha256 recorded. Hand edit = regenerate, never patch.
2. Definitions-load toy RESULT from generated GP (per-row
   assignments, `quit;`). Missing RESULT = failure — GP exits 0
   on syntax error (precedent: t9 paircheck void 50846501482).
3. Push within Jason's approval scope; dispatch GHA heavy-slot
   kind=gp target=drafts/t3_selmer_fast_v3.gp
   inner_timeout_seconds=900 (frozen), timeout_minutes=30
   (headroom only). Quote apt GP version + head sha in fold.
4. Acceptance parsed from artefact `slot.log`, never run
   conclusion: EXIT + exact RESULT + exporter JSON in artefact
   + verifier same slot (`--allow-over-threshold` non-canonical,
   label travels if used).

## Pre-registered routing

- kerDim=1 + FAIL_ker_above_threshold: PASS shape (expected).
- kerDim=0: exporter bug, STOP and re-derive; never a kill.
- kerDim≥2: t3 Chabauty route dead; stop-and-report, labels whole.
- EXIT:124: expiry-as-finding at cap900; no rerun/cap raise
  without fresh Jason decision.
- Missing RESULT/JSON: failure even if run green.

## Fold checklist (same turn as landing)

- STATUS.md + drafts/status_2217.md supersede-in-place (one live
  sheet); plan.md / OBLIGATIONS.md / README.md where superseded.
- RESULT verbatim; labels whole; stale-phrase grep for
  "t3 probe pending" / disc(g) constant / bare "H1".
- Ceiling stated: t3 landing closes no leaf/reduction, pays
  nothing toward δ_class (unbounded; tightest t9/t12 B=2),
  no LTS upload from t3 alone.
- Replacement work launched before reporting; commit only within
  Jason's approval scope, hash reported.

## Do-not

No cap raise/rerun, no hand-patched exporter, no v1 schema, no
disc(g) acceptance constant, no kerDim quoted without routing
label, no further t3 prep sheet — gate log or dated STOP only.

## Friction footer

- Trouble: t3 lane prep:gate failure — ≥8 prep sheets, zero
  generated `.gp`, zero gate logs; each sheet correctly named
  the next artefact and none produced it. This fold sheet is
  itself past the lane's expiry and exists only because main
  staffed it; logged, not hidden.
- Rule (smallest fix): a lane whose card expires unexecuted gets
  exactly one main-execution trigger; after that, staffing
  another prep sheet in the lane is the violation — log it in
  agents.md same turn (trigger/action/expected effect) and
  staff the gate artefact or a dated STOP instead.
- Measure: next swarm, count t3 artefacts by kind (prep vs
  gate). Keep rule iff first new t3 artefact is generated sha /
  toy RESULT / slot.log / dated STOP; revise if prep sheets
  recur despite the trigger.
