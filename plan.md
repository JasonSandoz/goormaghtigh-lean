# Plan — Goormaghtigh.goormaghtigh_conjecture.R1.H3.R3

**Status: OPEN reduction node; no work done in this repo on R1.H3.R3 yet (repo effort so far is R1.H2). Template plan — fill in as work happens.**

## Statement

- [x] Exact Lean statement transcribed in `README.md`
      (2026-12-18, Left-to-Solve step page / reduction-tree map).
- [x] Status recorded: OPEN reduction node: both hypotheses H1, H2 open (11 pts each). Proving both closes R1.H3.

## Approach

- [ ] Prove leaf H1 on branch `...R1.H3.R3.H1` (odd lengths).
- [ ] Prove leaf H2 on branch `...R1.H3.R3.H2` (even length present).
- [ ] Confirm upstream glue `H1 → H2 → R1.H3` statement/module name
      before submitting either leaf.
- [ ] Minimal imports only in any Lean file (never wholesale
      `import Mathlib`); serialize Lean checks (one at a time).

## Files

- `README.md` — problem, exact statement, theory, formulas.
- `plan.md` — this file.
- `lab/tree/R1.lean` — parent reduction reference.
- (add proof files here as work starts; keep branch pruned to
  files relevant to this node — everything else lives on `main`)

## Checks

- [ ] Lean check of any proof file (serialized, orchestrator-run).
- [ ] Axiom audit: only propext / Classical.choice / Quot.sound.

## Submission

- [ ] Submission file shape confirmed against Left-to-Solve
      requirements before submitting; Jason approval first.
- [ ] Credits line included.

## Log

- 2026-12-18: branch pruned to README + plan + parent reduction
  reference (mirroring Left-to-Solve reduction tree); no proof work
  on this node yet.
