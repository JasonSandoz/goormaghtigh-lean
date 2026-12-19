# Plan — R1.H2.R2.H2 (even y ≥ 4, even n ≥ 6, y ∣ x(x+1))

Template sections: Goal / Known / Remaining / Next steps / Checks.
Filled in below from the parent H2 work, since this step overlaps it
almost entirely (it is the even-`y`, `n ≥ 6` slice of R1.H2).

## Goal

Prove (or disprove) the exact statement in README.md:
`∀ x y n, 4 ≤ y → Even y → y < x → 6 ≤ n → Even n → y ∣ x(x+1) →
x²+x+1 = repunit y n → x²+x+1 = 31 ∨ = 8191`, kernel-checked, standard
axioms only, minimal imports.

## Known (inherited from R1.H2 work)

- [x] `y ≡ 2 (mod 4)`: closed for all `t = n/2` (LEAN-GREEN per repo).
      Inside this step that kills half the even-`y` cases immediately.
- [x] `y ≤ 2000`: closed (frontier files `h2_frontier_62_to_2000_rq*`).
- [x] Live remainder: `4 ∣ y`, `y > 2000`, surviving only
      `y ≡ 0, 8 (mod 12)` (`y ≡ 4 (mod 12)` dies mod 3).
- [x] Spectral tail: q = 7/4 cyclic-inequality adapter
      (`h2_spectral_adapter.lean`, 2743 lines, compile-checked clean,
      axiom-clean) gives `t ≤ 22` on the remainder, `t ≤ 21` when
      `log y ≥ 8.2`, `t ∈ {7,13,19}` on `y ≡ 8 (mod 12)` — conditional
      ONLY on `hg : Global Shape.Local` from openai/math
      `d8a83e95f278` (798-module closure build in progress, 3-wide).
- [x] Sibling step R1.H2.R2.H1 (`n = 4`) proved upstream (@danwahl
      reduction); not needed here since `n ≥ 6`.
- [ ] Zone 3 small `t` (`t = 3, 4, 5`, i.e. `n = 6, 8, 10`): Chabauty
      cores exist (`h2_n6_chabauty`, `h2_n8_chabauty`, ct_* files) but
      closures are labelled-conditional; pronic closure conditional
      on BHV for `ℓ ≥ 15`.

## Remaining

1. Discharge `hg` (closure build → `hg_proved` → tail unconditional).
2. Finite curves after the tail: branch `y ≡ 0 (mod 12)`:
   `t ∈ {6,…,22}`; branch `y ≡ 8 (mod 12)`: `t ∈ {7,13,19}`;
   `t = 22` only for `2000 < y ≲ 3010` (finite base range, cheapest).
   Per-curve rank/Selmer reconnaissance first; composite `t` via
   cyclotomic/Eisenstein cuts (no pullback to divisor curves).
3. Small-`t` zone (`t = 3,4,5`) and BHV conditionality decision.
4. Glue: repunit → adapter `Sol` bridge, `y % 12 = 4` exclusion,
   `y ≡ 2 (mod 4)` and `y ≤ 2000` closures, assembly to the exact
   statement; Left-to-Solve single-file embedding assessed infeasible
   for the spectral tail (adapter + 798-module closure, Lean pin
   v4.33.1 vs 4.34.1) — submission shape needs a decision.

## Next steps (in order)

1. Finish serialized/3-wide hg closure build; check `hg_proved`.
2. `t = 22` finite-range kill; `t = 6` Selmer pipeline validation.
3. Reconnaissance for `t = 7, 13, 19`, then `11, 17` and composites.
4. Bridge file + assembly; update README status.

## Checks

- Exactly one Lean check at a time for repo files (upstream closure
  modules may run 3-wide per Jason, 2026-12-18).
- Minimal imports only; never `import Mathlib` wholesale.
- Credit: JasonSandoz; Gemini (Google) Neon High — theorem guidance;
  OpenAI cyclic spectral inequality; Tariolle application.
- No commit/push/submission without Jason's approval.
