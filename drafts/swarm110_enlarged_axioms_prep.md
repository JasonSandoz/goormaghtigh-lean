# swarm110 — enlarged-bridge axioms scratch prep (light only)

Date: 2026-12-21. Scope honoured: no git, no Lean, no heavy CAS,
no GHA dispatched by author; only the two files named below
written. H2 OPEN; `delta_paid=0`, `closes=0`. Quotable form only:
`tag=im_eq_pi2Gamma_enlarged, GRH=1, Stage-1` (+ `[269]` at C13).
Nothing here closes C13 or t15.

## State consumed

- Enlarged staging bridge Lean check PASSED on GHA run
  `50894385955`, `EXIT:0` (given in brief; not re-verified here —
  no GHA access in this slot). That discharges the first of
  swarm107's two serialized acceptance gates (bridge check);
  the axioms gate below is the remaining one.
- Source staging file unchanged:
  `drafts/swarm107_h2_stoll_cond2_bridge_enlarged.lean`,
  sha256 `de60d0e1b47f36d5e0e2cf54e51209023de502da88dafd7fc3c71f03b06d6389`
  (matches swarm107/swarm108 pins, re-hashed this run), 1748 lines.

## What landed (working tree, uncommitted)

- `drafts/cond2_enlarged_axioms_scratch.lean`, sha256
  `a8e75ebeb2146bdff474297b9058b0708453e5f20109090b348d791d7b57be08`,
  1756 lines = staging copy + exactly the 8 `#print axioms` lines
  from `drafts/swarm107_enlarged_generator_result.md` appended at
  lines 1749–1756 (after the trailing comment block; names fully
  qualified, namespace `GoormaghtighH2StollCond2` closed at staging
  line 1691, so placement is valid). `diff` vs staging: 8 added
  lines, 0 removed/changed; `grep -c '^#print axioms'` = 8.
  Theorems covered (staging lines 1528/1539/1544/1552,
  1663/1674/1679/1687):
  `shape_c13_enlarged`, `span_gamma_c13_enlarged_eq_univ`,
  `cond1_c13_enlarged`, `cond2_c13_im_eq_pi2Gamma_enlarged`,
  `shape_t15_enlarged`, `span_gamma_t15_enlarged_eq_univ`,
  `cond1_t15_enlarged`, `cond2_t15_im_eq_pi2Gamma_enlarged`.

## Exact GHA dispatch for main (NOT dispatched here)

Prereq: scratch committed/pushed on the R1.H2 ref first
(dispatch checks the ref, not the working tree; the workflow's
guard step refuses a target absent on that ref). Pins are
workflow-enforced: Lean v4.34.1, Mathlib d13f23b7. `oai` stays
false (default) — this file has no OAI imports.

```bash
cd ~/workspace/goormaghtigh-lean
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean \
  -f target=drafts/cond2_enlarged_axioms_scratch.lean \
  -f inner_timeout_seconds=1800 -f timeout_minutes=60
```

Inner 1800s is headroom over swarm107's 600s local cap, not a
cap raise on any Jason-frozen CAS budget: the identical bridge
body already elaborated to `EXIT:0` in run 50894385955, so the
only marginal cost is 8 axiom prints. If main prefers the
600s figure verbatim, substitute `inner_timeout_seconds=600`;
nothing else changes.

## Acceptance (all from the one slot.log)

1. Artifact `slot.log` retrieved; `target:
   drafts/cond2_enlarged_axioms_scratch.lean`, head sha, and
   `EXIT:0` present (wrong-ref runs are vacuous — require
   RESULT/EXIT lines in slot.log per standing rule).
2. Exactly 8 axiom reports, one per theorem above; expected
   8× "does not depend on any axioms" (all `decide +kernel`,
   no `native_decide`). Any `sorryAx` = FAIL: bridge returns
   to the generator, no hand patch. Any standard-axiom
   dependence (propext/Classical.choice/Quot.sound) is not a
   failure but must be recorded per theorem, not rounded to
   "none".
3. On green: enlarged promotion's axioms gate is discharged;
   status/queue/obligations updates (t15 halving fork
   retired-for-cond2, C13 second route, S1c basis-only wording)
   are main's same-turn fold. Semantics unchanged: GRH=1,
   Stage-1, `q_computed=0`, C13 `[269]` and q-row-primary
   decision, Coleman logs of new basis generators, and
   delta_class/GRH removal remain separate owed lanes.

RESULT swarm110_enlarged_axioms_prep staging_sha256=de60d0e1b47f36d5e0e2cf54e51209023de502da88dafd7fc3c71f03b06d6389 scratch_sha256=a8e75ebeb2146bdff474297b9058b0708453e5f20109090b348d791d7b57be08 print_axioms=8 diff_added=8 diff_removed=0 staging_gha=50894385955 staging_EXIT=0 lean_run=0 gha_dispatched=0 delta_paid=0 closes=0 EXIT:0

Friction footer: none in the copy itself — swarm107's recipe was
copy-paste exact and the staging sha still matched its pin.
Standing friction only: the brief's GHA run id/EXIT had to be
taken on trust because light slots have no `gh` access, so this
file cannot quote slot.log elapsed/RSS/head for 50894385955.
Smallest fixing rule: a brief that hands a light slot a GHA
result includes the slot.log RESULT/EXIT line (head sha +
elapsed) verbatim, so prep sheets quote evidence, not the
brief. Measure: next prep sheet citing a prior run contains
that line.
