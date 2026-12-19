# Plan — Goormaghtigh.goormaghtigh_conjecture.R1

Template: fill in each section as work is done. Delete guidance in
parentheses when a section is filled. Status key: ☐ not started ·
◐ in progress · ☑ done · ⚠ blocked (say on what).

## Goal

Prove (or disprove) the target statement for this branch — see `README.md`
for the exact Lean statement. For a reduction branch: prove
`main : H1 → … → Hk → parent` and track each hypothesis to closure on its
own child branch.

## Status

- Reduction file: ☑ `lab/tree/R1.lean` — H1/H2/H3 defined,
  `main : H1 → H2 → H3 → type_of% @Goormaghtigh.goormaghtigh_conjecture`
  proved (sorting by length/parity). Credit @tatashbar.
- Hypotheses: ☐ H1 open · ☐ H2 open · ☐ H3 open (22 pts each on
  Left to Solve; none closed yet).

## Children

| Child branch | Statement (short) | Status | Notes |
|---|---|---|---|
| `...R1.H1` | $R_3(x) = R_n(y)$, $n$ odd $\ge 3$ ⇒ value 31 or 8191 | ☐ open | Yuan 2005 in literature; needs Lean proof. Sub-reductions R1 (@Oceanswave), R2 (@danwahl), one proved leaf each. |
| `...R1.H2` | $R_3(x) = R_n(y)$, $n$ even ⇒ value 31 or 8191 | ☐ open | Parity forces $y$ even. Our main development branch: $y \equiv 2 \pmod 4$ all $t$ and $y \le 2000$ closed in repo; spectral tail gives $t \le 22$ on the $4 \mid y$, $y > 2000$ remainder conditional on upstream `hg`. Sub-reductions R1 (@rickmanelius), R2 (@danwahl, H1 proved). |
| `...R1.H3` | $R_m(x) = R_n(y)$, $m, n \ge 4$ ⇒ value 31 or 8191 | ☐ open | Hardest case. Sub-reductions R1 (@galkatz373), R2 (@i-kacba), R3 (@danwahl), all leaves open. |

(Full names prefixed `Goormaghtigh.goormaghtigh_conjecture`.)

## Approach

1. ☐ Close H1 by formalizing Yuan 2005 (or via its child reductions
   R1.H1.R1 / R1.H1.R2 leaves).
2. ◐ Close H2: finish the finite-curve list left by the spectral tail
   ($t \le 22$; branch A $t \in \{6,\dots,22\}$, branch B
   $t \in \{7,13,19\}$) — see `...R1.H2` branch `plan.md`.
3. ☐ Close H3 via child reductions; no quadratic side, expect
   Bilu–Hanrot–Tzanakis / primitive-divisor / abc-type input.
4. ☐ Assemble: H1 + H2 + H3 + `main` ⇒ conjecture; prepare Left-to-Solve
   submission files per `submission/MANIFEST.md` (single file per step,
   standard axioms only, credits in header).

## Known results / literature

- Yuan, J. Number Theory 112 (2005) — H1 case.
- (Add: partial results, bounds, and references as they are used.)

## Risks / blockers

- ⚠ H2 spectral tail is conditional on discharging upstream
  `hg : Global Shape.Local` (798-module closure build) and does not
  embed in a single-file submission as-is.
- (Add: gaps, conditional inputs, and what would unblock them.)

## Log

- 2026-12-18: Branch pruned to R1-relevant files only; README + this plan
  added. Full work remains on `main` and child branches.
