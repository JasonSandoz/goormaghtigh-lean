# Status — R1_H2_R1_H2

Single source of truth. Update on every material change; README/plan.md link here, never contradict it.

- **Exact statement:** `H2` in README.md, verbatim from `lab/tree/R1.H2.R1.lean`: ∀ x y t, 2≤x → 7≤t → 20≤y → y%18=2 → t%6=1 → (∀d∣t, d%6=1) → y<x → x%3=1 → ¬IsSquare(y-1) → prime-factor → ¬9∣x²+x+1 → cube congruence → cube-split → mod (y-1) → y%17/y%13/y%7 sets → jacobiSym(4y+1)241≠-1 → repunit x 3 ≠ repunit y (2t).
- **State:** OPEN. Conditional reduction: modulo `hg` + closed regions, branch B reduces to t∈{7,13,19} curves + finite y≤3640 sieve. No proof claim.
- **Last verified check:** spectral adapter compile-clean 2026-12-18 (2743 lines, zero warnings, standard axioms), conditional only on `hg`. hg closure build in progress (~438/798 at 23:47 PST); no parallel Lean checks until done.
- **Open obligations:** OBLIGATIONS.md rows 1-10.
- **Next action:** C7 Selmer dim go/no-go (≤4) via PARI; hg completion then serialized checks.
- **Definition of done:** exact statement kernel-checked, no sorry, standard axioms only (#print axioms), minimal imports, pushed detailed, then Left-to-Solve submission.

## Claim discipline
Never write "proved/closed/green" without a check log from this branch. Labelled hypotheses stay labelled. GRH-conditional computations are hypotheses, never absorbed. Consult dead_end.md before retrying.
