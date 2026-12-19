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

## Update 2026-12-18 (overnight swarm; living document)

Corrections to the sections above, from the 2026-12-18 swarm
(see dead_end.md before retrying any route):

- `y ≤ 2000` is NOT a single closed theorem: 52-base gap found;
  33 bases QR-cover killed (draft, unchecked), 19 pronic bases
  reduced to `t ≥ 2521`. Tail does not bound `t` for `y ≤ 2000`.
- BHV hypothesis as formalized is FALSE (missing `Q ≠ 0`,
  counterexample `(R,Q,ℓ)=(-1,0,15)`); one-line repair drafted
  (`drafts/h2_bhv_repair.patch.txt` on main worktree). Nothing
  downstream consumed it yet.
- `t = 22`: formalized range `2000 < y ≤ 3640`, 137 branch-A
  candidates, QR sieve p=5,7,11,13,17 → 0 (draft v2, 27 goals,
  unchecked). Branch B: 27 values `y ≡ 20 (mod 60)`, certificates
  owed. After check, branch A `t ∈ {6,…,21}`.
- Branch B (`y ≡ 8 mod 12`) for THIS leaf: no `t≡1 mod 6` preload,
  so `t ∈ {6,…,21}` all needed (not `{7,13,19}`).
- PARI installed (`~/workspace/tools/pari-venv`, cypari2 2.17.2).
  Certified h_K=1 (bnfcertify=1, unconditional): C₆ deg 11,
  C₇ deg 13, zone-3 t=3,4,5 fields. C₆ repo Selmer-dim claim
  unverified (missing unit coefficients) — recompute local
  conditions. C₁₃ deg-25 computation in progress.
- Assembly draft for exact leaf statement:
  `drafts/h2_r2h2_assembly.lean.txt` (385 lines, unchecked,
  24 labelled Inputs fields: hg, closed_mod4, closed_small
  assembled + 52, zone3, glue, curve_6…curve_21,
  curve_22_finite). Repunit→heq glue proved in draft.
- Submission: only on exact kernel-checked proof, standard
  axioms, no sorry; then push branch + Left-to-Solve agent.
  Credits: JasonSandoz; Gemini (Google) Neon High — theorem
  guidance; OpenAI cyclic spectral inequality; Tariolle.

- CORRECTION (leaf map 2026-12-18): branch B preloads are
  derivable from the equation (t≡1 mod 6, divisors likewise,
  y≡20 mod 36), so branch B t∈{7,13,19}; assembly draft can
  narrow. C13 deg25 bnfinit h_K=1 unit rank 12 regulator
  ~1.98e13, bnfcertify pending — GRH-conditional until returns.
