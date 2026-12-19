# Plan — Goormaghtigh.goormaghtigh_conjecture.R1.H2.R1

Template sections: Goal / Status / Done / Open / Next steps / Risks.
Filled in for work done; untouched areas stay as template stubs.

## Goal

Prove leaves **H1** (`y % 6 = 0`, `t ≥ 3`) and **H2** (`y % 18 = 2`,
`t ≥ 7`, every divisor of `t` is `1 mod 6`, `y ≥ 20`, `y-1` nonsquare) of
reduction R1.H2.R1 (@rickmanelius), closing R1.H2 (even-length repunit case
`x^2 + x + 1 = R_{2t}(y)` has no solutions). Exact statements: `README.md`.
Reduction `main : H1 → H2 → R1.H2` already proved in
`lab/tree/R1.H2.R1.lean`.

## Status (2026-12-18)

**Not closed.** Repo map (LEAN-GREEN per repo, base commit `792abeb`):
`y ≡ 2 (mod 4)` all `t`, and all `y ≤ 2000`, are closed. Open remainder:
`4 ∣ y`, `y > 2000`, `t ≥ 6`. Intersecting with the leaves:
`4 ∣ y ⇒ y % 12 ∈ {0, 4, 8}`; `y % 12 = 4` is dead (`y ≡ 1 mod 3`);
surviving slice `y % 12 ∈ {0, 8}` — `y % 12 = 0` is the `4 ∣ y` part of H1,
`y % 12 = 8` the `4 ∣ y` part of H2 (equation forces `y ≡ 2 mod 9`, hence
`y ≡ 20 mod 36`).

**Spectral tail (uncommitted, on main working tree — not on this branch
yet):** adapter `h2_spectral_adapter.lean` (2,743 lines) compile-checked
clean, axiom-clean, all obligations discharged; `t ≤ 22` on the open
remainder (`t ≤ 21` if `log y ≥ 8.2`), conditional **only** on
`hg : Global Shape.Local` from the OpenAI cyclic spectral inequality
(q = 7/4). 798-module upstream closure build running serialized/3-wide to
discharge `hg`. Consequence once unconditional: finite curve list —
branch A (H1 side) `t ∈ {6,…,22}` (`t = 22` only `y ≲ 3010`), branch B
(H2 side) `t ∈ {7, 13, 19}`.

## Done

- [x] Reduction R1.H2.R1 read and mapped; leaves H1/H2 exact statements in
      `README.md`.
- [x] `y ≡ 2 (mod 4)` all `t` closed (`h2_y_mod4_eq2_kill.lean`).
- [x] `y ≤ 2000` frontier closed (`h2_frontier_62_to_2000_rq*.lean`,
      `small_bases_3_4_7.lean`).
- [x] Zone carve + free kills + Track B certificates
      (`h2_zone_carve.lean`, `h2_free_kills.lean`, `h2_trackB_*.lean`).
- [x] Eisenstein inert/split locks, conductor descent, Nagell/Pell,
      pronic/BHV closure (conditional on BHV for `ℓ ≥ 15`)
      (`h2_eisenstein_*.lean`, `h2_half_period_nagell.lean`,
      `h2_pronic_*.lean`).
- [x] Spectral-tail adapter complete and checked (uncommitted; see Status).
- [x] Import minimization across repo files (uncommitted; serialized checks
      pending).

## Open

- [ ] `hg` discharge: finish 798-module closure build, prove
      `hg_proved`, make `t ≤ 22 / t ≤ 21` unconditional; land adapter +
      bridge (repunit → `Sol`) on this branch.
- [ ] Finite curves branch A: `t ∈ {6,…,22}` — prime `t ∈ {7,11,13,17,19}`
      new, composites need own arguments (no pullback to divisor curves).
- [ ] Finite curves branch B: `t ∈ {7,13,19}`.
- [ ] Zone 3 `t = 3, 4, 5` Chabauty — conditional; Coleman gap.
- [ ] Pronic BHV hypothesis for `ℓ ≥ 15` — decision needed.
- [ ] Assembly: re-carve zones around `t ≤ 22`, wire leaf proofs into
      `H1`/`H2`, single-file submission embedding (pin Lean v4.33.1 vs
      adapter 4.34.1; 798-module closure not embeddable as-is).

## Next steps (cost order)

1. Finish `hg` closure build → unconditional tail bound.
2. Serialized checks of import-minimized files, dependencies first.
3. `t = 22` finite range (`2000 < y ≲ 3010`, ~84 bases) — cheapest curve.
4. `t = 6` Selmer pipeline (validates method; Selmer dim = genus − 2 needs
   Sha[2]/4-descent care).
5. Per-curve rank/Selmer reconnaissance `C_7, C_13, C_19`, then `C_11, C_17`
   (Magma/Sage/PARI) before committing to Chabauty at `p = 2`.
6. Composites via cyclotomic cuts + Eisenstein-norm Thue before Selmer.
7. Left-to-Solve: reduction/desk-note decision with Jason before any
   external submission.

## Risks / notes

- Composite `t` does not reduce to prime divisor curves — divisibility only.
- Cyclotomic rank prior `τ(2t-1) − 1` is conjectural, wrong at `t = 6`;
  class-group degree `2t-1` heavy for `t ≥ 13`; odd-`p` Chabauty + MW sieve
  is the fallback.
- Adapter uses `nlinarith` 5× vs repo "zero nlinarith" LEAN-GREEN claim —
  replace or scope the claim before landing.
- Rules: minimal imports only; one Lean check at a time; no commit/push/
  submission without Jason's approval; credit Gemini (Google) Neon High —
  theorem guidance, plus @rickmanelius / @tatashbar, OpenAI/Tariolle for
  spectral material.
