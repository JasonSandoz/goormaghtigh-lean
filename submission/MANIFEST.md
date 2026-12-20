# Reduction submission package — Goormaghtigh (Round 9, prepared, NOT submitted)

> **Scope/currency note (2026-12-19, head 1c3418e):** this package
> targets R1.H3 and R1.H1.R2.H2, not R1.H2. It is NOT submitted.
> R-numbers below must be re-verified against the live reduction
> tree before reuse (R1.H3.R2 already exists). Referenced .lean
> files and check logs are not in this repo. Submission pin
> Lean v4.33.1; repo H2 work is v4.34.1. See `agents.md`,
> `drafts/md_consistency.md`, `drafts/lts_lint_audit.md`.

Jay chose Option 3 (reduction submission, not Le acquisition, not Jacobi
341/5461). Answer to Jay's check: the k=2 fencepost
`R_n(y) ≠ R_{2n-1}(x)` (n ≥ 4) was formalized by the lab in Round 7
(fencepost.lean, 379 lines, checked clean), was NOT on main, and is
contained in no leaf. It is in File 1 below — highest-ROI piece.

A reduction file must literally prove `H1 → … → Hk → <parent step>`
(2–4 leaves, lint-enforced; tools/lint.py). Fragments enter only by
strengthening leaves or discharging cases in `main`. Three files:

## File 1 — H3 fencepost + gap-two (highest ROI)
`Goormaghtigh.goormaghtigh_conjecture.R1.H3.R2.lean` (878 lines)
Parent step R1.H3; competing with R1.H3.R1. Leaves = R1.H3.R1 branch
leaves (normalization adapted, credit @galkatz373 in header) strengthened:
- H1 even branch + `m ≠ 2*n-1` + `y ≠ x+2`
- H2 Mersenne branch + `m ≠ 2*n-1`
- H3 general branch + `m ≠ 2*n-1` + `¬(y=x+2 ∧ Even m ∧ Even n ∧ Odd x)`
Discharged in main: fencepost family (4,7),(5,9),(6,11),… and gap-two
even-even (odd bases, even lengths). Unconditional. Closes/splits no
existing leaf; leaves remain wide open. Odd-odd gap-two not in this file
(Phase A below).

## File 2 — Le-split (conditional, honestly labelled)
`Goormaghtigh.goormaghtigh_conjecture.R1.H1.R2.H2.R1.lean` (237 lines)
Parent step R1.H1.R2.H2 (3≤y<x, 5≤n odd; statement fetched from main,
lab/tree/R1.H1.R2.lean). Leaves H1/H2 = the two conclusions of Le's lemma
(1<gcd x y; ¬y∣x) — literature-proved (Le 2002 via Yuan 2005/He 2009),
proof text not obtained, NOT proved in file. Proved in file: Pell descent
(y∣x ∨ y∣x+1) elementarily; modulo the leaves, no solutions. Standard
axioms do NOT detect the conditionality — hypotheses are leaf arguments.

## File 3 — Runge n-split
`Goormaghtigh.goormaghtigh_conjecture.R1.H1.R2.H2.R2.lean` (1294 lines)
Parent step R1.H1.R2.H2 (competing with File 2). Lengths n∈{5,7,9,11,13}
discharged in main (case35/37 chunk1; case39/311/313 runge2, per-k Runge
ceiling x≤2^{2k-1}, no bound uniform in k, decide+kernel finite checks).
Residue n≥15 split by n%4 into H1/H2. Fixed-length results
literature-covered (Yuan), Lean-new. Closes no leaf.

## Excluded / deferred, with justification
- abc2 (conditional finiteness mod AbcNat 20): excluded from reductions.
  abc gives a bound, not the classification; complementary leaf would be
  an astronomical finite check. Desk value: DONE note only.
- h2mod5: dropped, audited subsumed by R1.H2.R1 branch hypotheses.
- jacobi257/jacobi205 (257/65537/205/3277): deferred to second batch.
  Vehicle is leaf-targeted reductions of R1.H2.R1.H1/H2; thinning
  provably cannot close H2 (CRT/Hensel witness, 0% ceiling).
- chunk1/pell1/runge2/fencepost/gap2: included via Files 1–3 above.

## Verification (coordinator, logs grepped independently)
Environment: submission pin Lean v4.33.1, formal-conjectures checkout
Mathlib build; parent step H stubbed verbatim from tree files in
submission/check/check{1,2,3}.lean (real files import parent
OMAReductions modules, which only exist once reductions are merged /
prepared by tools/check.sh). Lint: all three files ok=true via
tools/lint.py with parent reduction files present.
- File 2: check exit 0, 0 errors, main axioms
  [propext, Classical.choice, Quot.sound]. 1 check.
- File 1: 3 errors → 2 errors (gap-two length orientation in glue,
  fencepost rw) → clean exit 0, 0 errors, standard axioms. 3 checks.
- File 3: 8 errors (coeff_monomial_apply unknown at v4.33.1; renamed to
  coeff_monomial) → clean exit 0, 0 errors, standard axioms. 2 checks.
Wall time per check here 12–21 min under CPU throttling (user+sys
~3–4 min); checker limit 30 min. Computational estimate ~3 min merged
on unthrottled infra. Memory not measured.
Duplication audit (Quantum, grep over lab/tree): headlines novel vs main
tree; PR #287307 code not in workspace — verdict vs it by recorded
Mersenne-leaf scope only, live diff still owed by main agent.

## Phase A — odd-odd gap-two (status in final report)
gap2odd.lean written from Outside blueprint + Pure proof + Skeptic fixes
(h_j factor 2, cheap 3∣y split). If it lands clean, File 1 leaves can be
simplified to y≠x+2 everywhere in a follow-up; package as-is does not
depend on it.

## Submission steps remaining (main agent / Jay; lab did none)
1. Sync clone with upstream main; re-verify tree, open PRs (incl.
   #287307), R-number assignment per target, current lint on main.
2. Confirm lease mechanics per step id (oma.sh reduce requires lease on
   that id; root lease may not cover steps; submit releases lease, so
   three files = three sequential lease cycles, one PR each).
3. Per file: tools/oma.sh reduce <parent-id>, fill from submission/
   file, tools/oma.sh check <id>.R<n>, grep log independently,
   tools/oma.sh submit <id>.R<n> (Jay approves; OMA_AGENT/OMA_MODEL set;
   credit @JasonSandoz in headers).
4. abc2: DONE desk note only, conditional labelling explicit.
Nothing submitted by the lab. No desk notes posted. Lease untouched.
