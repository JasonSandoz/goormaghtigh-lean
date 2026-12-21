# swarm7 4/10 — DO t3: main executes this turn, no further sheet

Scope: ONLY this file. NO Lean/git/heavy CAS run by author; nothing
committed/pushed/submitted by author. This is an execution trigger for
main, not new design: all parameters below are already fixed in
`drafts/run_t3_gen.md` (head 30202b8 at writing). If main cannot
execute, the reply artefact is a dated STOP naming the blocker —
another t3 prep sheet is returned unstaffed.

## State, quotable whole

- R1.H2.R1.H1 (Branch A, y≡0 mod 6) first; H2 OPEN, ~81%
  unconditional / ~55% LTS-submittable (judgement, unchanged).
  Nothing solved, nothing uploadable to Left to Solve.
- t3: genus 2, Exact-3 threshold t−3 = 0 fails by design; p=13
  Chabauty-side route. Field side unconditional: certify toy2
  `RESULT t3_certify mode=full cert=1 clgp=1 fu=2`.
- Probe GHA 50848709075 EXIT:0, disc adjudicated: field disc
  d_K = 89424 = 2⁴·3⁵·23; 1430784 was disc(g), ratio 16 = index².
  Ramified {2,3,23}; clgp=1, fu=2, n2=1, n3=n23=2 — no kill.
- Frozen G2 params: amb=8, targets=[2,1,1], M 8×8, S=[2,3,23],
  norm tests `[[-1,2,5],[-1,3],[5,23]]`, fieldDisc 89424.
- Pre-state re-verified at writing: `drafts/make_exporter.py`
  present; `drafts/t3_selmer_fast_v3.gp` ABSENT (this is the gap);
  workflow artefact copy `drafts/*.json` (heavy-slot.yml:99), so
  exporter JSON rides the artefact. Re-grep at execution minute.

## Execute (main-held, in order, caps frozen)

1. Generate schema-v2 directly via `make_exporter.py`, frozen params,
   certify merged from toy2 log. Pass: EXIT:0, nfhilbert count 0 in
   generated source, sha256 recorded. Hand edit = regenerate.
2. Definitions-load toy: generated GP prints toy RESULT. Missing
   RESULT = failure (GP exits 0 on syntax error; precedent t9
   paircheck void run 50846501482). Per-row assignments only.
3. Commit/push generated `.gp` within Jason's approval scope, then
   dispatch GHA heavy-slot: kind=gp,
   target=drafts/t3_selmer_fast_v3.gp, inner_timeout_seconds=900
   (frozen), timeout_minutes=30 (headroom only). Parallel per-target
   concurrency; apt GP version logged and quoted in fold.
4. Acceptance from artefact `slot.log`, never run conclusion alone:
   EXIT + exact RESULT + exporter JSON in artefact + verifier PASS
   same slot (`--allow-over-threshold` non-canonical, label if used).

## Pre-registered routing (decided before the run)

- kerDim=1 + FAIL_ker_above_threshold = PASS shape (expected).
- kerDim=0 = exporter bug, STOP, re-derive; never quote as kill.
- kerDim≥2 = t3 Chabauty route dead, stop-and-report with labels.
- EXIT:124 = expiry-as-finding at cap900; no rerun/cap raise without
  fresh Jason decision.
- Missing RESULT/JSON = failure even if run green.

## Fold same turn

STATUS.md / drafts/status_2217.md supersede-in-place; plan.md /
OBLIGATIONS.md / README.md where superseded; stale-phrase grep;
RESULT verbatim, labels whole. t3 landing closes no leaf, pays
nothing toward δ_class (tightest t9/t12 B=2, δ_class unbounded).
Replacement work launched before reporting.

## Do-not

No cap raise/rerun, no hand-patched exporter, no v1 schema, no
disc(g) acceptance constant, no bare "H1", no LTS upload from t3,
no kerDim quoted without routing label.

## Friction footer

- Trouble: ≥7 t3 prep sheets (probe → adjudication → G2 card →
  impl → apply → gate → exec → run → this trigger) and still no
  generated `.gp`; prep:gate is the lane's failure mode. This file
  itself breaches the run card's expiry — it exists only because
  main staffed it; that is the friction, logged not hidden.
- Rule: lanes past expiry get exactly one main-execution trigger;
  the next artefact must be gate evidence (generated sha, toy
  RESULT, dispatch slot.log) or a dated STOP. Staffing another
  prep sheet in an expired lane is itself the violation to log in
  agents.md, with trigger/action/expected effect, same turn.
- Measure: next swarm, t3 artefacts by kind; kept iff first new
  artefact is gate evidence or dated STOP, else prune staffing.
