# Plan — Goormaghtigh.goormaghtigh_conjecture.R1.H1.R1.H1

**Status: PROVED upstream (implication form, reduction `R1.H1.R1` by
@Oceanswave). No work needed on this branch.**

This file follows the standard branch plan template; sections are
marked N/A where the proved status makes them moot.

## Statement

- [x] Exact Lean statement identified — parent `R1.H1` and sibling
      `R1.H1.R1.H2` transcribed in `README.md`; this node's exact
      statement is implication-form with no step page linked, to be
      read from the `R1.H1.R1` reduction file on Left-to-Solve if ever
      needed.
- [x] Proved / disproved / open status recorded: **PROVED**.

## Approach

N/A — already proved by others. The remaining open content of this
reduction is the sibling `R1.H1.R1.H2`
(`(x^2+x+1)(y-1)+1 = y^(2k+5) → x = 5 ∨ x = 90`); effort on the
odd-length case belongs on that branch or on `R1.H1.R2`.

## Files

- `README.md` — problem, statements, theory, formulas.
- `plan.md` — this file.
- No Lean files: nothing to prove here, and the upstream proof lives
  in the Left-to-Solve reduction, not in this repo.

## Checks

N/A — no Lean code on this branch; nothing to compile-check.

## Submission

N/A — already proved upstream; no submission from this branch.

## Log

- 2026-12-18: branch pruned to README + plan (record branch mirroring
  the Left-to-Solve reduction tree); main branch retains all files.
