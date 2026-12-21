# t8 promotion step 1 — basis-factor / pivot audit (swarm50 1/10)

Date: 2026-12-20. Queue source: `drafts/t8_promotion_queue_exact.md`
(step 1 of 5). Landed export read-only:
`drafts/coleman_t8_p3_logD0_export_v2.json`
(sha256 `3beb4c5723506620f5c45840b6d942197e48315f4bdc5e45d6969cb882a2c768`,
5985 bytes; matches sha in `coleman_t8_p3_validate_20261220.log`,
validator EXIT:0). No Lean/git/CAS run; generator/bridge untouched;
nothing committed/pushed/submitted. All checks below are exact
integer arithmetic on the landed JSON (mod `3^10 = 59049`).

**Verdict: PASS for step 1.** No shape defect found; ceiling stays
"both halves landed, promotion owed" — this audit is not a true
annihilator, not membership beyond cond2, not "t8 closed". Counts
unchanged (promotions 0, Coleman-closed curves 0, H2 open).

## Basis-factor audit

- Shape: length-14 list of `[num, den]` pairs, `i = 0..13`
  (`2g = 14`, `g = 7`, holomorphic = first 7, per export `basis`).
  This is the shape the validator skips (it only unit-checks an
  `int` or a length-2 list) — eyeball pin done here instead, as
  the queue's slot discipline requires.
- Every pair equals `2·4^(i+1−t)`, `t = 8`, exactly:
  `1/8192, 1/2048, 1/512, 1/128, 1/32, 1/8, 1/2, 2, 8, 32, 128,
  512, 2048, 8192`. Monotone ×4 per index, crossover between
  `i=6` (`1/2`) and `i=7` (`2`); no index transposition.
- Every `num` and `den` is a power of 2, hence a 3-adic unit
  (`num % 3 != 0`, `den % 3 != 0`, all 14). Rescaling by these
  factors cannot create or destroy 3-adic primitivity of any
  coordinate, in particular `alpha_0`.
- Direction (read from exporter `coleman_t8_export_fix.py`,
  read-only, not re-run): exported `D0_log_row_mod[i]` is built as
  `factor_i · raw_i / 2` (then `·3^s`, below), under the pinned
  identity `omega_i = 2·4^(i+1−t) · Sage basis_i`. So kernel
  coordinates are in the repo basis `omega_j = y^j dy/W` **iff**
  that identity holds; the identity itself is inherited from the
  exporter pins, not re-derived here (no CAS in this slot). This
  is the one non-JSON-verifiable link in step 1 and must be
  carried as a labelled assumption into the fused certificate
  (step 4), not silently dropped.

## Pivot audit

- `D0_log_row_mod` length 14, all entries in `[0, 59049)`;
  `D0_log_scaling_exponent s = 1`, `D0_log_min_valuation = −1`
  (consistent: `s = max(0, −mv)`; exported row = `3·true row`,
  kernel unaffected by the nonzero scalar).
- Pivot column: `D0[13] = 44465 ≡ 2 (mod 3)`, a 3-adic unit.
  Hence the 1×14 row has a unique free coordinate at index 13
  and `kernel_basis_full_mod` is in exact RREF shape: 13 rows,
  columns `0..12` the identity, column 13 free:
  `[19980, 23328, 36252, 48087, 486, 58941, 22869, 56313, 22524,
  27765, 57342, 23069, 26765]`.
- Orthogonality recomputed: `D0 · kernel_row ≡ 0 (mod 3^10)` for
  all 13 rows; each free entry equals `−D0[r]·D0[13]^(−1) mod 3^10`
  exactly, so the kernel basis is the full kernel of the exported
  row mod `3^10`, not a sub-basis. `kernel_dim = 13 = 2g−1`
  (D0-log) ≠ Selmer `kerDim = 3`; no dimension-counting gate row.
- `kernel_basis_hol_mod[r] = kernel_basis_full_mod[r][:7]` for all
  13 rows (rows 7..12 hol-truncate to zero, as RREF forces).
  `alpha0_hol_mod3_per_basis_row = [1,0,…,0]`,
  `alpha0_hol_pass_rows = 1`: row 0 is the unique gate row, no
  combo search ambiguity (`combo_coeffs = e_0`,
  `basis_row_index = 0`).
- Named row = kernel row 0 verbatim: `alpha_full = e_0 + 19980·e_13`,
  `alpha_hol = alpha_hol_guard = [1,0,0,0,0,0,0]`,
  normalisation `alpha_0 = 1 mod 3`, `gate_status =
  PASS_ALPHA0_UNIT`, `guard_stable = true`, `ortho_mod_ok = true`,
  prec 10 / guard 15. `c = 19980`, `v_3(c) = 3` (`c ≡ 0 mod 27`,
  not mod 81) — recorded so step 2's lift does not mistake `c`
  for a unit or for 0.
- Uniqueness for step 2: with `alpha_0 = 1` fixed and pivot at
  index 13 a unit, `c ≡ 19980 (mod 3^10)` is the *only* lift
  coordinate; there is no second free parameter to absorb a
  shape error. Any defect in the basis-factor identity above
  would move `c`, which is why it is labelled, not assumed away.

## Hand-off to step 2 (not done here)

Exact lift `α = ω₀ + c·ω₁₃`, `c ≡ 19980 (mod 3^10)`, on top of
this audited row; then S1a/S1b/S1c labels (main supplies values),
single-row fused certificate (no vacuous log fill, no two-row
rank substitution, generator-transcribed), serialized Lean check
(main only, target/command main-pinned). Label carried throughout:
unconditional, `alpha0_hol_mod3=1`, prec10/guard15.

## Friction footer
- Trouble: "pivot audit" is undefined in the queue sheet; the
  landed kernel is already RREF, so a naive audit re-asserts the
  exporter's own `ortho_mod_ok`. Rule applied: recompute from
  `D0_log_row_mod` alone (dot products + implied free entries via
  `D0[13]^(−1)`) and check the basis-factor formula index-by-index
  against `2·4^(i+1−t)`, i.e. verify the two things the validator
  demonstrably skips. Measure: every number above is reproducible
  from the JSON + sha256 with integer arithmetic only.
- Trouble: basis-factor *direction* cannot be verified from JSON
  alone; reading the exporter shows where the factor is applied
  but the `omega_i = factor·Sage basis_i` identity remains an
  inherited pin. Rule applied: state it as a labelled assumption
  for step 4 instead of letting "audit PASS" absorb it.
- Guessed: nothing measured beyond the landed JSON; counts/labels
  inherited from the queue sheet and go stale on the next landing.
