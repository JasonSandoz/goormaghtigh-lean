# R1.H1 Lean assembly — first reduction, finish order

Date: 2026-12-21. Scope: this file only; no Lean/git/heavy CAS run by
this agent. Jason directive: solve one reduction at a time, starting
with the first (R1.H1), then keep going.

## Target (exact)

`lab/tree/R1.lean:26-29`, namespace
`OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1`:

```lean
def H1 : Prop :=
  ∀ x y n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Odd n →
    Goormaghtigh.repunit x 3 = Goormaghtigh.repunit y n →
      Goormaghtigh.repunit x 3 = 31 ∨ Goormaghtigh.repunit x 3 = 8191
```

This is Yuan 2005 (J. Number Theory 112, 20-25): only solutions
31 = R_3(5) = R_5(2) and 8191 = R_3(90) = R_13(2); n=3 empty since
bases would coincide. Note the name collision: R3's internal H1
(spectral tail t≥23) is a different leaf — never quote one for the
other.

## Landed / checked (repo evidence)

- `pell1.lean` (185 lines, Mathlib-only, minimal imports): elementary
  Pell-descent half of Yuan/He. Theorems `pell_congruence`,
  `dvd_or_dvd_succ_of_repunit_eq`, and conditional
  `no_solution_of_le` — Le's lemma (He 2009 Lemma 4, after Le 2002)
  enters only as a named hypothesis, NOT proved.
- `pell1.log`: all three theorems depend only on standard axioms
  [propext, Classical.choice, Quot.sound].
- Design source: `lab/round3-outside.md` §2 (descent replacing He's
  continued fractions).

So H1 is exactly one named lemma away in Lean: Le's lemma.

## Assembly order

1. **State Le's lemma exactly** as the hypothesis shape consumed by
   `no_solution_of_le` (copy signature verbatim; no restatement drift).
2. **Prove Le's lemma** — the sole remaining mathematical debt.
   Routes in order: (a) elementary descent extension of pell1
   machinery; (b) He 2009 continued-fraction argument formalised;
   (c) if both stall, split H1 by a new LTS reduction leaf carrying
   Le's lemma as the single hypothesis (Jason decision: reduction
   slots are scarce, R3 already holds H2's last slot — H1's slot
   accounting must be confirmed before spending).
3. **Wire**: `no_solution_of_le` + Le ⇒ H1, handling n=3 (x=y
   contradiction), n=5/n=13 solution identification (31/8191
   disjunction), repunit definition match with upstream
   `Goormaghtigh.repunit` (pell1 defines it locally — defeq/copy
   check owed, do not assume).
4. **Check** serialized main-only (or GHA heavy-slot): EXIT:0 log +
   axioms scratch standard-only + same-turn md fold
   (STATUS/plan/OBLIGATIONS/README).
5. **Then next reduction** per Jason's order; H1 closure does not
   move H2's ~81%/55% estimate.

## Acceptance

- H1 proved with no hypothesis fields, standard axioms only, log +
  sha recorded; or, if route (c), leaf statement byte-identical to
  Le's lemma as consumed, labelled published-not-formalised.
- No claim "H1 solved" from `no_solution_of_le` alone — conditional
  closure is not closure.

## Friction footer

- Trouble: H1 name collision (R1.H1 Yuan vs R3-internal H1 spectral
  tail) invites false closure quotes. Rule: every H1 mention carries
  its parent reduction (R1.H1 / R3.H1) in the same line.
- Trouble: conditional theorem (`no_solution_of_le`) reads as done.
  Rule: assembly sheets open with the exact unproved hypothesis list;
  here it is exactly {Le's lemma}.
