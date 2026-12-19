# Plan — Goormaghtigh.goormaghtigh_conjecture.R1.H3.R1.H2

Template plan. This branch is **untouched**: no proof work has been done on
this step yet. Fill in each section as work happens; delete this notice
when the first real entry lands.

## Goal

Prove (or disprove) the exact statement in `README.md`:
`2^m - 1 = repunit y n` has no solutions with `3 ≤ y`, `4 ≤ n < m`, `Odd y → Odd n`.
Submission form: single file, kernel-accepted, no `sorry`, axioms ⊆
{`propext`, `Classical.choice`, `Quot.sound`}, no `native_decide`.
Verify the exact `OMA.solution` target against the live step page first.

## Status

- [ ] Exact target statement verified against Left to Solve step page
- [ ] Literature check: not already solved elsewhere (see `agent.txt` step 0)
- [ ] Small-parameter search / sanity bounds recorded
- [ ] Proof strategy chosen
- [ ] Lean formalization drafted (minimal imports only)
- [ ] Serialized Lean check passed (orchestrator runs checks, one at a time)
- [ ] `#print axioms` clean
- [ ] Submission prepared — **no submission without Jason's approval**

## Known inputs (from parent reduction / repo)

- Parent reduction preloads: `3 ≤ y`, `4 ≤ n < m`, `Odd y → Odd n`,
  cross equation `(y-1)(2^m-1) = y^n-1`.
- Fencepost: `m = 2n - 1` excluded (`fencepost.lean`).
- Known near-misses are exactly `n = 3`: `31 = R_3(5)`, `8191 = R_3(90)`.

## Workstreams

1. **Recon.** Search bounds, known results (Zsigmondy primitive divisors,
   LTE, Nagell–Ljunggren, Bugeaud–Mignotte–Siksek-type bounds), check
   whether fixed-length subcases are already in the literature.
2. **Elementary filters.** Parity, coprimality, size window, composite
   length factorization, fencepost/gap-two exclusions already in repo.
3. **Main argument.** Primitive-divisor/order congruences vs. size;
   modular sieves for surviving congruence classes; abc-conditional
   finiteness as fallback (label conditionality explicitly).
4. **Formalization.** One self-contained Lean file; import only needed
   Mathlib modules; keep helper lemmas general enough to reuse on
   sibling branches.
5. **Verification.** Orchestrator-serialized check; axiom audit; update
   this plan and README status.

## Log

- 2026-12-18: branch created from `792abeb`, pruned to relevant files,
  README + this template plan added. No proof work yet.
