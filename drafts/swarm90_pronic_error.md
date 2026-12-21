# swarm90 9/10 — pronic banked-log error extraction (h2_free_kills + qadic axioms)

Sources (banked, read-only; no Lean/git/heavy run in this scope):
- `drafts/banked_20261221_pronic3_50856563133.log` (latest; qadic FIXED, h2_free_kills FAIL)
- `drafts/banked_20261221_pronic2_50855570104.log` (qadic FAIL, for contrast)
- `drafts/banked_20261221_pronic_50854066306.log` (earlier quad_ideal_bridge fail; superseded by pronic2/3 clean quad axioms)

Pins in pronic3: `qadic_aligned_jay.lean sha256=dd51755d…c90487` (changed from pronic2 `55ef1fb9…8772c`),
`h2_free_kills.lean sha256=8830797d…8ece` (unchanged across all three logs).

## 1. h2_free_kills error (pronic3, the current topo blocker)

```
BUILD start h2_free_kills cap=900
h2_free_kills.lean:83:2: warning: Try this: have̵I̵  (haveI→have linter only, non-blocking)
h2_free_kills.lean:96:58: error: unsolved goals
p x : ℕ
hp : Nat.Prime p
hp2 : p % 3 = 2
hdvd : p ∣ x ^ 2 + x + 1
this : Fact (Nat.Prime p)
z : ZMod p := ↑x
hzeq : 1 ^ 2 + 1 + 1 = 0
h1 : z = 1
h3 : p ∣ 3
⊢ Nat.Prime 3
BUILD end h2_free_kills rc=1 elapsed=2.4s
RESULT pronic_topo upto=9 ok=4/9 fail=h2_free_kills
```

This is the ONLY error in the file. Source line 96 (`not_prime_mod_three_eq_two_dvd_quad`, hz1 branch):

```lean
have hp_eq : p = 3 := (Nat.prime_dvd_prime_iff_eq hp (by norm_num)).mp h3
```

Col 58 = the `(by norm_num)` discharging `Nat.Prime 3`. It fails because the file's
minimal import set (BigOperators.Intervals, Nat.Prime.Basic, Nat.Totient, ZMod.Basic,
IntervalCases/Linarith/LinearCombination/Positivity/Ring/Zify) does not pull in the
`norm_num` primality extension — plain `norm_num` leaves `Nat.Prime 3` unsolved.
(Other `norm_num`s in the file are arithmetic and pass; only the prime one needs the extension.)

### Axiom fallout (pronic3 lines 321–327) — sorryAx is purely downstream of this one error

Clean `[propext, Classical.choice, Quot.sound]`:
`repunit_even_factor`, `h2_quad_eq`, `h2_even_y`, `h2_nine_not_dvd_factor`, `h2_sub_one_not_sq`.

`sorryAx`-tainted (only these two, both depend on the broken lemma):
```
'GoormaghtighH2Free.h2_not_mod_three_eq_one' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
'GoormaghtighH2Free.h2_odd_t_of_mod_three_eq_two' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
```
No literal `sorry` in source — Lean's error recovery inserts sorryAx for the failed proof.

## 2. qadic axiom lines — pronic2 (sorryAx) → pronic3 (clean)

pronic2: `qadic_aligned_jay.lean:489:6: error: unsolved goals` (case h.inr.inr.inr,
`hp : Nat.Prime 4`, `hp_eq : p = 4`, goal `∃ r s, n = 2^r * 3^s`), rc=1, `ok=3/9 fail=qadic_aligned_jay`.
All four qadic theorems sorryAx-tainted:
```
'GoormaghtighQAdic.seqC_ne_pm_one_all'      [propext, sorryAx, Classical.choice, Quot.sound]
'GoormaghtighQAdic.aligned_impossible'      [propext, sorryAx, Classical.choice, Quot.sound]
'GoormaghtighQAdic.prime_power_impossible'  [propext, sorryAx, Classical.choice, Quot.sound]
'GoormaghtighQAdic.six_impossible'          [propext, sorryAx, Classical.choice, Quot.sound]
```

pronic3 (after qadic sha change): rc=0 elapsed=3.2s, only 5 deprecation warnings
(`if_neg`→`ite_eq_right` :273/:281/:388, `if_pos`→`ite_eq_left` :288/:387), and:
```
'GoormaghtighQAdic.seqC_ne_pm_one_all'      depends on axioms: [propext, Classical.choice, Quot.sound]
'GoormaghtighQAdic.aligned_impossible'      depends on axioms: [propext, Classical.choice, Quot.sound]
'GoormaghtighQAdic.prime_power_impossible'  depends on axioms: [propext, Classical.choice, Quot.sound]
'GoormaghtighQAdic.six_impossible'          depends on axioms: [propext, Classical.choice, Quot.sound]
```
=> qadic is DONE/clean; topo advanced 3/9 → 4/9, next blocker is h2_free_kills alone.

## 3. Next fix class (single-line, no new import — preferred)

Class: **missing norm_num-extension under minimal imports → replace tactic proof with term lemma.**
Replace `(by norm_num)` at h2_free_kills.lean:96 with `Nat.prime_three`
(already used elsewhere in-repo, e.g. qadic_aligned_jay.lean, hensel_split.lean):

```lean
have hp_eq : p = 3 := (Nat.prime_dvd_prime_iff_eq hp Nat.prime_three).mp h3
```

Rejected alternative: add `import Mathlib.Tactic.NormNum.Prime` (heavier, violates
import-only-what's-needed when a term lemma exists). Optional same-pass cosmetic:
`haveI`→`have` at :83 to silence linter (check `Fact p.Prime` instance still found —
if ZMod field instance breaks, keep haveI; warning is harmless).

Expected after fix (to verify in serialized main-only Lean slot, NOT run here):
h2_free_kills rc=0, both sorryAx lines clear to standard axioms, topo ok=5/9,
next fail = whatever module follows h2_free_kills in pronic_topo order.

## Friction footer (FOLD)
- FOLD: banked-log triage worked — pronic3 alone pinpoints 1 error / 1 line; contrast
  with pronic2 was needed only to confirm qadic sorryAx→clean transition. Rule kept:
  always read latest banked log first, diff pins (qadic sha changed, h2_free_kills didn't)
  before re-diagnosing. No friction beyond 3 near-duplicate 350-line logs; grep
  `error:|sorryAx|RESULT` first, then sed the failing BUILD block.
