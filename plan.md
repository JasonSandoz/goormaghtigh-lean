# Plan — `Goormaghtigh.goormaghtigh_conjecture.R1.H2.R2.H1`

<!-- Template: Status / Done / Remaining / Approach / Risks / Checks.
     Fill in as work is done; leave sections as TODO on untouched branches. -->

## Status

- Node type: leaf step ($n = 4$ case) of reduction `R1.H2.R2`
  (@danwahl) of `R1.H2`.
- **PROVED** on Left to Solve. No open obligation on this branch.

## Done

- [x] Exact statement recovered from `lab/tree/R1.H2.R2.lean`
      (`def H1`, see README).
- [x] Proof by coprime-cube factorisation:
      $(x-y)(x+y+1) = y^3$, factors coprime (difference $2y+1$,
      coprime to $y$), so $x-y = u^3$, $x+y+1 = v^3$, $y = uv$,
      and $v^3-u^3 = 2uv+1$ contradicts the cube-gap bound
      $v^3-u^3 \ge u^2+uv+v^2 \ge 3uv$.
- [x] Stronger form proved: no solutions with $1 \le y < x$ at all
      (`no_sol_t2` in `h2_r2_h1.lean`); hypotheses $4 \le y$,
      `Even y` unused.
- [x] Submission-form proof kept at
      `lab/tree/proofs-R1.H2.R2.H1.lean` (`OMA.solution`).
- [x] Branch pruned to relevant files only; README + this plan added.

## Remaining

- [ ] Nothing mathematical. Optional: minimal-import pass on
      `h2_r2_h1.lean` (currently `import Mathlib` wholesale — repo
      rule is minimal imports; needs a serialized check, so it is
      left for the orchestrator, not done blind).

## Approach

- Closed. If the parent reduction is ever re-submitted, this proof
  is the `H1` input to `main : H1 → H2 → R1.H2`.

## Risks / notes

- `lab/tree/proofs-R1.H2.R2.H1.lean` imports the external
  `OMAReductions.…R1_H2_R2` module, so it does not check standalone
  from this branch alone; `h2_r2_h1.lean` is the self-contained
  version (Mathlib only).

## Checks

- No Lean check run for this branch restructuring (orchestrator
  serializes all checks). Proof files are byte-identical to
  `792abeb`; only `README.md` / `plan.md` added and irrelevant
  files pruned.
- TODO (orchestrator): serialized re-check of `h2_r2_h1.lean`
  (expected: clean, axioms `propext`/`Classical.choice`/`Quot.sound`
  only, per `#print axioms H1`).
