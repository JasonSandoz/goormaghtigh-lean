# Plan — Goormaghtigh.goormaghtigh_conjecture.R1.H3.R3.H2

**Status: OPEN (11 pts); untouched in this repo — template plan, fill in as work happens.**

## Statement

- [x] Exact Lean statement transcribed in `README.md`
      (2026-12-18, Left-to-Solve step page / reduction-tree map).
- [x] Status recorded: OPEN, 11 pts. Hypothesis H2 of reduction R1.H3.R3 (@danwahl).

## Approach

- [ ] Split sub-cases: $m$ even / $n$ even / both; parities of $x,y$;
      kill impossible parity combos mod 2/mod 4.
- [ ] Even-length factorisation $R_{2k}(b)=R_k(b)(b^k+1)$,
      $\gcd\mid2$, as first Lean lemmas.
- [ ] Literature check (primitive divisors, Nagell–Ljunggren, Baker)
      and decide attack vs. further reduction.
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
