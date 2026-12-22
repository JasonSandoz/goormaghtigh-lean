# swarm117 lane19 — Q1 scratch-build recipe verified in-memory

2026-12-21. In-memory simulation only of the recipe in
`drafts/swarm117_q1_t18_repin.md` (`cp` source → scratch, then
`sed -n '93,173p' drafts/swarm112_axioms_harness.md >>` scratch).
Scratch was NOT written; no dispatch/Lean/git/other writes.
This file is the only write. H2 OPEN, closes=0, delta_paid=0.

## Verdict: recipe exact; predicted scratch pinned

- Source `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`:
  sha256 `afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e`
  (= repin pin), 1,157,405 B, 5,968 lines, ends with newline,
  CRLF=0, `#print axioms` count in source = 0.
- Harness `drafts/swarm112_axioms_harness.md`:
  sha256 `c0ef26ecac248db3db85656c7695ca0e0e0ec9be95db22e63d74cb1d9aae2b86`
  (= repin pin), 307 lines. Lines 93–173 are exactly the print
  block: fence ```lean at :92 and ``` at :174 are both excluded
  by the sed range; no blank lines, no trailing whitespace,
  no non-print lines inside the range.
- Block (93–173): 81 lines, 4,558 B,
  sha256 `7b3f1744e17746bde8306b8f47b8b5e14047065a87f197a04e6d241daee48d9e`,
  first `#print axioms GoormaghtighH2StollCond2.shape_c7`,
  last `#print axioms GoormaghtighH2StollCond2.cond2_t18_im_eq_pi2Gamma_enlarged`.
- Simulated scratch (source bytes + block bytes, in memory):
  **1,161,963 B, 6,049 lines,
  sha256 `badac5ae77b47a88027fed5141223e2cce41943b65aeb755c77cb7dee9f7a32a`**.
  Main: after building, `sha256sum` must equal this; any
  mismatch = STOP (wrong source/harness bytes or range drift).
  Scratch `drafts/cond2_enlarged_t18_axioms_scratch.lean`
  confirmed still absent in worktree at check time.

## Counts / names

- Theorems (`^theorem <name>`): 81, all unique, no duplicates;
  no `private`/`protected` theorem forms, `^lemma` count 0, so
  the grep extraction misses nothing.
- Print lines: 81, all parse as
  `#print axioms GoormaghtighH2StollCond2.<name>`, all unique,
  no duplicates.
- Name sets equal both directions: theorem−print = ∅,
  print−theorem = ∅. Stronger: **order identical** (81/81
  positions match source order), so slot.log reports line up
  1:1 with theorem order.
- Simulated `grep -c '^#print axioms'` on scratch = 81 ✓
  (repin gate). Diff source→scratch is by construction only
  the 81 appended lines, 0 removed/changed ✓.
- Namespace: single `namespace GoormaghtighH2StollCond2` at
  :325, `end` at :5911; all 81 theorems at :1000–:5907 sit
  inside it, so the fully-qualified print names resolve after
  the `end`. Append point is after the trailing `-/` comment
  close at :5968 (source newline-terminated), so no comment
  swallows the print block.
- t18 quartet positions 78–81 in both lists:
  `shape_t18_enlarged`, `span_gamma_t18_enlarged_eq_univ`,
  `cond1_t18_enlarged`, `cond2_t18_im_eq_pi2Gamma_enlarged`.

## What this does / does not buy

Buys: build step is deterministic and pre-pinned — main can
build+commit+dispatch per repin sheet and verify the built
scratch against sha256 `badac5ae…a32a` before committing,
instead of discovering range/name drift after a slot.
Does not buy: any Lean/axioms evidence (lean_run=0); ceiling
unchanged (GRH=1, Stage-1, q_computed=0, isoUsed=0,
kerDimUpper=11; never bare "t18 cond2=1"). Acceptance gates in
repin sheet (81 reports, standard axioms only, predicted
63 none / 18 propext) still govern after dispatch.

RESULT swarm117_q1_scratch_check recipe=cp_plus_sed_93_173 source_sha256=afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e harness_sha256=c0ef26ecac248db3db85656c7695ca0e0e0ec9be95db22e63d74cb1d9aae2b86 block_lines=81 block_bytes=4558 block_sha256=7b3f1744e17746bde8306b8f47b8b5e14047065a87f197a04e6d241daee48d9e sim_scratch_bytes=1161963 sim_scratch_lines=6049 sim_scratch_sha256=badac5ae77b47a88027fed5141223e2cce41943b65aeb755c77cb7dee9f7a32a theorems=81_unique prints=81_unique name_sets_equal=1 order_equal=81of81 fence_excluded=1 scratch_written=0 scratch_absent=1 dispatched=0 lean_run=0 git_writes=0 delta_paid=0 closes=0 H2_open EXIT:0

## Friction footer
- Trouble: none in the recipe; the repin sheet's gates
  (count=81, diff, sorted name-set) are all satisfiable but
  only checked after main writes the scratch, so a drifted
  harness range would be found post-build. Rule: dispatch
  sheets that build a file by concatenation carry the
  predicted output sha256 (computable in-memory, as here)
  so the builder verifies one hash instead of three greps.
  Measure: next build+commit sheet includes predicted sha;
  builder reports match/mismatch in the commit note.
- Guessed: nothing; all counts/hashes computed from the
  actual bytes this lane. Not verified: Lean elaboration,
  axiom profiles, H1/commit/dispatch (main-held).
