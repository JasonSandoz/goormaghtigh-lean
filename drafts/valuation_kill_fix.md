# valuation_kill fix sheet (2026-12-19)

Target: `h2_valuation_kill.lean`, check log
`drafts/check_20261219_valuation_kill.log` EXIT:1 (52s).
No Lean run by author; main agent applies + checks serially.

## Diagnosis (all errors, grouped)

1. **Unknown tactic `ring` / `linarith`** (lines 77, 96, 110, 127,
   161, 181, 206; knock-on unsolved goals 65, 89, 100, 120, 155,
   175, 197). Imports were only BigOperators / ZMod.Basic /
   NormNum; neither tactic is in that closure. `push_cast`,
   `exact_mod_cast`, `convert`, `omega`, `decide` (incl. ZMod 81)
   all elaborated clean — no errors reported there.
2. **`Int.prime_three.dvd_of_dvd_pow` unknown constant**
   (91, 103, 106). `Int.prime_three : Prime (3:ℤ)` exists
   (`Mathlib/Data/Nat/Prime/Int.lean:63`) but is not imported,
   and unparenthesised dot notation resolves as a constant name
   `Int.prime_three.dvd_of_dvd_pow`, not `Prime.dvd_of_dvd_pow`
   applied to the proof. Correct forms (both used in-repo):
   `Prime.dvd_of_dvd_pow Int.prime_three h` or
   `(Int.prime_three).dvd_of_dvd_pow h`.
3. **`Nat.mod_mod_of_dvd` rewrite direction** (250, 258):
   lemma LHS is `y % 27 % 9`, RHS `y % 9`; `rw [← …]` searched
   for `y % 9` in goal `y % 27 % 9 = 2`. Drop the `←`.
4. **Latent, masked by (1): `linarith` cannot close 77 or 110
   even once imported.** At 77 goal atom `(2↑x+1)^2` ≠ atoms
   `↑x^2, ↑x` in `h'`; at 110 `(3u)^2` ≠ `u^2`. Both need ring
   normalisation first. Fixes below use `linear_combination`
   (77) and `omega` on the linearised form (110), so
   `Mathlib.Tactic.Linarith` is **not** needed at all.

## Exact edits

Imports — replace lines 46–48 with:

```lean
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Nat.Prime.Int
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
```

(`Data.Nat.Prime.Int` for `Int.prime_three`; `Tactic.Ring` for
`ring` at 96/115/127 and inside the three `convert … <;> ring`
cast blocks; `Tactic.LinearCombination` for line 77 only.
Nothing else added; no wholesale Mathlib.)

Line 77: `linarith [h']` →
```lean
  linear_combination 4 * h'
```
Check: goal − 4·(h′ LHS − h′ RHS)
= (4x²+4x+1 − 4S + 3) − 4(x²+x+1 − S) = 0. ✓

Lines 91, 103: `Int.prime_three.dvd_of_dvd_pow (by rw [h]; exact h3)` →
```lean
    Prime.dvd_of_dvd_pow Int.prime_three (by rw [h]; exact h3)
```

Lines 105–110, replace whole `hu3` block:
```lean
  have hu3 : (3 : ℤ) ∣ u := by
    refine Prime.dvd_of_dvd_pow Int.prime_three ?_
    obtain ⟨k, hk⟩ := h27
    refine ⟨k, ?_⟩
    have h9 : 9 * u ^ 2 = 27 * k := by
      have hthis : (3 * u) ^ 2 = 27 * k := by rw [← hu, h, hk]
      linear_combination hthis
    omega
```
(Goal after `refine ⟨k, ?_⟩` is `u ^ 2 = 3 * k`; `omega` treats
`u^2`, `k` as atoms, coefficients linear. Note original
`use k` + `linarith [this]` had the atom mismatch of §4.)

Lines 250, 258: `rw [← Nat.mod_mod_of_dvd …]` →
`rw [Nat.mod_mod_of_dvd y (by norm_num : 9 ∣ 27)]`
(resp. `27 ∣ 81`). Goal becomes `y % 9 = 2` / `y % 27 = 2`,
closed by existing `exact hy9` / `exact h27`.

Header comment lines 38–42 ("Minimal imports…") and footer
failure-point list: update to name the three added imports and
mark points 1–3, 5 resolved-by-this-sheet; point 4 (ZMod 81
decide) already passed in the failed run — delete fallback
worry, keep size note.

## Expected result / residual risk

All 15 logged errors addressed; no other lines touched.
Residual: `linear_combination` normal-form matching at 77
(casts `↑(2x+1)` after `push_cast` — goal in log is already
`(2 * ↑x + 1) ^ 2 = …`, matches h′ atoms after ring_nf ✓);
`Prime.dvd_of_dvd_pow` implicit `n ≠ 0` side condition — in-repo
uses (`hp.dvd_of_dvd_pow h'`, spectral adapter:1362) take the
dvd proof only, exponent inferred from `X ^ 2`. If a side goal
appears, append `(by norm_num)` argument per its signature.
Recheck: `./h2_check.sh h2_valuation_kill.lean
drafts/check_20261219_valuation_kill_v2.log`, accept EXIT:0.

## Friction footer

- Trouble: draft guessed tactic availability from a 3-import
  header; `ring`/`linarith` absent, and two `linarith` calls
  were atom-mismatched anyway (would have failed next round).
- Rule: Lean drafts state, per tactic used, the import that
  provides it (checklist in brief); `linarith` on goals
  containing unexpanded powers is banned — use
  `linear_combination` or `ring_nf` first. Dot-notation on a
  namespaced theorem (`Int.prime_three.…`) must be
  parenthesised or written `Prime.dvd_of_dvd_pow Int.prime_three`.
- Expected effect: first-check EXIT:0 rate up; one fewer
  serialized check slot burned per draft.
