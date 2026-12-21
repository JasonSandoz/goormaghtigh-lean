# R1.H1 acceptance — what counts as solved

Written 2026-12-21 (R1.H1-first swarm 10/10). Acceptance definition
only; no Lean/git/heavy CAS run for this sheet. Jason's order
2026-12-21: solve one revision/reduction at a time, starting with the
first, until all are solved. This sheet pins the finish line for the
first one so "done" cannot drift.

## Which H1 (name collision — read first)

Two different `H1`s exist in this repo; only the first is the target:

1. **TARGET — `Goormaghtigh.goormaghtigh_conjecture.R1.H1`**, odd case,
   `lab/tree/R1.lean:26-29`, namespace
   `OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1`:
   ```lean
   def H1 : Prop :=
     ∀ x y n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Odd n →
       Goormaghtigh.repunit x 3 = Goormaghtigh.repunit y n →
         Goormaghtigh.repunit x 3 = 31 ∨ Goormaghtigh.repunit x 3 = 8191
   ```
   Mathematically Yuan 2005 (J. Number Theory 112, 20–25): only
   solutions 31 = repunit 5 3 = repunit 2 5 and
   8191 = repunit 90 3 = repunit 2 13. Known theorem, formalisation
   open. LTS step open, 22 pts (`drafts/lefttosolve/reduction_tree_map.md`,
   fetched 2026-12-18).
2. NOT the target — `R1.H2.R3.H1`, spectral-tail leaf
   (`reductions/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3.lean:62`):
   t ≥ 23 slice of the even case. Discharging it is H2 work, does not
   count toward R1.H1, and must never be reported as "H1 solved".

Existing partial credit on the target (tree map 2026-12-18):
R1.H1.R1.H1 PROVED, R1.H1.R1.H2 open (11 pts);
R1.H1.R2.H1 PROVED (y=2 case), R1.H1.R2.H2 open (11 pts).
Neither open leaf proved ⇒ R1.H1 not solved, regardless of slices.

## Solved = all of the following, conjunctively

1. **Exact statement.** A theorem whose statement is `H1` above,
   character-for-character in hypotheses/conclusion (no added
   hypotheses, no weakened conclusion, no `y < x` / `y ∣ x(x+1)` /
   size side-conditions left as assumptions — those are leaf shapes,
   and a proved leaf is progress, not H1). Restating in multiplied
   form `(y-1)*(x^2+x+1) = y^n - 1` counts only with a checked
   equivalence/dispatch lemma landing back on the exact `H1`.
2. **Checked.** Serialized main-only Lean check EXIT:0 on the pinned
   toolchain (Lean v4.34.1, Mathlib d13f23b7), log saved in drafts/
   with file sha256, head, elapsed, peak RSS. GHA heavy-slot run
   counts if log artefact is downloaded and folded same turn.
   A `--check`/generator PASS, a sheet, or a CAS RESULT is not a check.
3. **Axioms clean.** `#print axioms` in a scratch file (never in the
   submission file): subset of {propext, Classical.choice, Quot.sound}
   only. Any `sorryAx` ⇒ not solved, however green the check.
4. **No forbidden tokens** in the proof file: no
   sorry/admit/axiom/native_decide/macro/syntax/elab/attribute,
   no `#`-commands, no double-quote characters (LTS lint).
5. **Self-contained LTS shape.** Single file, Mathlib-only specific
   imports (only what is needed, never wholesale), no external/OAI
   imports, compiles within LTS CI budget (~30 min / ~7 GB) — verify
   on the GHA runner numbers, not by assertion.
6. **No labelled debt.** Zero hypothesis fields, structure fields, or
   "theory leaf" assumptions carrying mathematical content. If the
   proof routes through R1.H1.R1.H2 or R1.H1.R2.H2, that leaf must be
   proved in-file (or in the same submission), not assumed. GRH- or
   CAS-conditional steps ⇒ labelled conditional, not solved.
7. **Credits/header.** Yuan 2005 cited; Gemini (Google) Neon High
   theorem-guidance credit per standing rule; header states H1 solved
   and H2/H3 still open (no root-conjecture claim).
8. **Docs same turn.** STATUS.md / plan.md / README.md /
   OBLIGATIONS.md / agents.md updated in the turn the check lands,
   with log path + sha; estimate denominators restated (H1 done moves
   root progress, does not change H2's ~81%/~55% by itself).
9. **Branch discipline.** Work lands on branch
   `Goormaghtigh.goormaghtigh_conjecture.R1.H1`; commit/push/submit
   only on Jason's explicit approval for that action. "Solved" in-repo
   ≠ submitted; LTS acceptance is a separate, later event and is not
   claimed until it happens.

## Explicitly not solved

- Yuan cited/quoted without formalisation.
- Either open leaf (R1.H1.R1.H2, R1.H1.R2.H2) proved alone, or both
  leaves proved but no checked dispatch to exact `H1`.
- y=2 case only (already PROVED as R1.H1.R2.H1), finite slices,
  bounded n/y, or computational search evidence.
- R3 spectral H1 leaf, H2 cond2/Selmer/Coleman progress, or any
  even-n result — different target.
- Green check with sorryAx, extra axioms, or unlabelled CAS/GRH input.

## Order after H1

Per Jason's one-at-a-time order: R1.H1 → R1.H2 → R1.H3, each with its
own acceptance sheet written before work starts, same conjunctive
shape (exact statement, checked, axioms, lint, self-contained, no
labelled debt, credits, docs, branch + approval gates).

## Friction footer

- Name collision H1 (R1 odd case vs R3 spectral leaf) is a live
  overclaim hazard; rule: every H1 claim names its full step path
  (`R1.H1` vs `R1.H2.R3.H1`) in the same line, briefs without the
  path are returned unstaffed.
- "Known theorem" (Yuan) invites counting citation as closure; rule:
  acceptance is formalisation-shaped only, literature status is
  provenance, never a discharge.
- Leaf-shaped progress (11-pt sub-leaves) reads as near-done; rule:
  report leaf state and H1 state as a pair, H1 stays "open" until
  item 1–9 all hold.
