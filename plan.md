# Plan — `Goormaghtigh.goormaghtigh_conjecture.R1.H2.R2`

<!-- Template: Status / Done / Remaining / Approach / Risks / Checks.
     Fill in as work is done; leave sections as TODO on untouched branches. -->

## Status

- Node type: reduction of `R1.H2` (even-length case), by @danwahl.
- Reduction itself: **accepted/proved** (`main : H1 → H2 → R1.H2`).
- Child `H1` ($n = 4$): **proved** — see branch `...R1.H2.R2.H1`.
- Child `H2` ($n \ge 6$ even): **open**, 11 points. This is the only
  remaining obligation on this route; proving it closes `R1.H2`.

## Done

- [x] Parity: $y$ odd impossible ($R_n(y) \equiv n \pmod 2$, $x^2+x+1$ odd).
- [x] $y = 2$ eliminated for all even $n \ge 4$ via
      $(2^{k+1}-(2x+1))(2^{k+1}+(2x+1)) = 7$.
- [x] Forced $4 \le y < x$, $y$ even, $y \mid x(x+1)$.
- [x] Split $n = 4$ (`H1`) vs $n \ge 6$ (`H2`); `main` assembled in
      `lab/tree/R1.H2.R2.lean`.
- [x] `H1` proved by coprime-cube factorisation
      $(x-y)(x+y+1) = y^3$ (`lab/tree/proofs-R1.H2.R2.H1.lean`,
      standalone `h2_r2_h1.lean`).

## Remaining

- [ ] Prove child `H2`: $x^2+x+1 = R_{2t}(y)$, $t \ge 3$, $4 \le y < x$,
      $y$ even, $y \mid x(x+1)$ ⇒ value in $\{31, 8191\}$
      (in fact no solutions expected). Work lives on `main` /
      branch `...R1.H2.R2.H2`; known state there: $y \equiv 2 \pmod 4$
      and $y \le 2000$ closed, spectral tail $t \le 22$ on
      $4 \mid y$, $y > 2000$ conditional on the upstream cyclic
      inequality, finite curves $t \in \{6,\dots,22\}$ remaining.

## Approach

1. Nothing further needed at this node itself — it is a pure
   reduction. All effort goes to child `H2`.
2. When `H2` is proved, assemble `main h1 h2` and submit against
   step `R1.H2`; update this file and the README status.

## Risks / notes

- The sibling reduction `R1.H2.R1` (@rickmanelius) is an alternative
  route to `R1.H2`; work should not be duplicated across both —
  `main` holds the shared corpus.
- Submission form is single-file (Lean v4.33.1 pin on Left to Solve);
  the `H2` proof may not embed directly — check format before
  promising a submission.

## Checks

- No Lean check run for this branch restructuring (orchestrator
  serializes all checks). Files are byte-identical to `792abeb`
  except added `README.md` / `plan.md` and pruned irrelevant files.
- TODO (orchestrator): serialized check of `lab/tree/R1.H2.R2.lean`
  + `h2_r2_h1.lean` in a suitable environment (imports
  `OMAReductions.…` / Mathlib are external to this branch).
