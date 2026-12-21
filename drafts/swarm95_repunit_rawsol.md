# swarm95 replacement — `repunit_eq_of_rawSol` spec

Light spec only: no Lean/git/heavy/GHA dispatch/downloads run
here. Scope: this file only. Input:
`drafts/swarm95_t8_upstream_shape.md` §1 shape 3, §2 (multiplied
`RawSol.heq` is not pure class A; route through this named link
first), §3 chain. H2 OPEN; nothing checked, no percentage moves.

## 1. Exact statement to land

General-`t` (not t8-specific), natural-number form, field names
as quoted in the shape sheet (`s.x`, `s.y`, `s.t`, `s.heq`):

```lean
theorem repunit_eq_of_rawSol (s : RawSol) (hy : 1 < s.y) :
    s.x ^ 2 + s.x + 1 = GoormaghtighH2Free.repunit s.y (2 * s.t) := by
  ...
```

- If `RawSol` already carries a field of exactly `1 < s.y`
  (any name), drop the explicit `hy` argument and use that
  field; do not add a second, duplicate hypothesis. If it
  carries only `s.y ≠ 1`, that is **not** sufficient in `ℕ`
  (see §3) and the explicit `hy : 1 < s.y` stays.
- If `RawSol` is parameterised (e.g. `RawSol t`), keep the
  landed parameterisation and replace `2 * s.t` by the landed
  exponent expression verbatim; nothing else in this spec
  changes. Main confirms the landed signature at discharge —
  this sheet does not invent it.
- Conclusion is syntactically the repunit equation (shape 2
  upstream), **not** `hW`, not `x^2 + x = f(y)`, not slice
  membership. Downstream links (`t8_w_eq_of_upstream_model`,
  `t8_heq_of_w_eq`, `t8_endgame_mem_slice`) are separate.

## 2. Proof obligation: the `y - 1` cancellation, isolated

Inputs allowed, exhaustively: `s.heq`, `hy`, and the landed
repunit identity. Nothing else — no `hcong`, no bounds, no
slice/endgame facts, no case split on `t`.

```lean
  -- s.heq : (s.y - 1) * (s.x ^ 2 + s.x + 1) = s.y ^ (2 * s.t) - 1
  have hpos : 0 < s.y - 1 := Nat.sub_pos_of_lt hy
  have hpow : 1 ≤ s.y ^ (2 * s.t) := Nat.one_le_pow _ _ (by omega)
  have h1 : (s.y - 1) * (s.x ^ 2 + s.x + 1) + 1 = s.y ^ (2 * s.t) := by
    rw [s.heq]; omega  -- (a - 1) + 1 = a needs hpow in context
  have h2 : (s.y - 1) * (s.x ^ 2 + s.x + 1) + 1
      = (s.y - 1) * GoormaghtighH2Free.repunit s.y (2 * s.t) + 1 := by
    rw [h1, sub_one_mul_repunit_add_one]  -- landed form, see below
  exact Nat.mul_left_cancel hpos (Nat.add_right_cancel h2)
```

Pin before writing: quote the landed statement of
`sub_one_mul_repunit_add_one` in the discharge header. The
skeleton assumes `(y - 1) * repunit y n + 1 = y ^ n`. If the
landed form is instead `(y - 1) * repunit y n = y ^ n - 1`,
delete the `+1`/`hpow` steps and cancel directly on `s.heq`;
if it is stated over `ℤ`, this lemma is stated over `ℤ` to
match and cancellation is `mul_left_cancel₀` with
`s.y - 1 ≠ 0` from `hy`. Adapting to the landed form is
allowed; restating/weakening the conclusion is not.

The cancellation itself is exactly one step,
`Nat.mul_left_cancel hpos`, with positivity derived from
`hy` alone. Any proof needing more than `s.heq + hy +
repunit identity` is out of spec and must be escalated, not
absorbed.

## 3. The `y = 1` case (and `y = 0`): excluded, not handled

At `y = 1`, `s.heq` is `0 * (x^2+x+1) = 1 - 1`, i.e. vacuous:
it holds for every `x`, while the conclusion would force
`x^2+x+1 = repunit 1 (2t) = 2t`. So the conclusion is
**false** without a `y` hypothesis; there is no `y = 1`
branch of this lemma to prove. Same trap at `y = 0` in `ℕ`:
truncated subtraction makes `s.heq` vacuous (`0 = 0 - 1`)
for `t ≥ 1`, conclusion false for `x ≥ 1` — hence
`1 < s.y`, not merely `s.y ≠ 1`.

Consequences for the chain:

- Whoever produces a `RawSol` for the endgame must supply
  `1 < s.y` (from the problem's nontriviality hypotheses,
  upstream of this lemma) or discharge `y ≤ 1` separately
  as a trivial/small case. That discharge does not live
  here and must not be smuggled into this proof.
- No hypothesis on `s.t` or `s.x` is needed: given
  `1 < s.y`, cancellation is valid for every `t` (including
  `t = 0`, where `s.heq` is then simply unsatisfiable) and
  every `x`.

## 4. Acceptance

1. Statement landed verbatim as §1 (modulo the two flagged
   landed-signature adaptations), conclusion syntactically
   `s.x ^ 2 + s.x + 1 = GoormaghtighH2Free.repunit s.y (2 * s.t)`.
2. Proof term uses only `s.heq`, `hy` (or the equivalent
   `RawSol` field), `sub_one_mul_repunit_add_one`, and
   generic `ℕ` cancellation/`omega`; grep of the proof body
   shows no `hcong`, bound, slice, or endgame reference.
3. No `sorry`/`admit`/new axiom; `#print axioms` ⊆ standard
   (`propext`, `Classical.choice`, `Quot.sound`).
4. Mutation sanity (main, at check time): deleting `hy`
   makes the statement false (`y = 1`, any `x` with
   `x^2+x+1 ≠ 2t`); replacing `2 * s.t` by any other
   exponent breaks step `h2`. Either mutation still
   compiling means the landed statement is not this spec.
5. Lean check by main only, serialized, per standing rules;
   this sheet claims no check result.

## 5. Ceilings

- Proves exactly one link: multiplied `RawSol.heq` →
  repunit equation, under `1 < s.y`. It does not prove
  `hW`, the desk equation, slice membership, any bound or
  congruence, or anything t8-specific.
- Does not classify or exclude `y ≤ 1` solutions; that
  obligation stays with the upstream producer of `RawSol`.
- Does not discharge C2/C3 or any Selmer/Coleman/GRH item;
  class-A status of shapes 1–2 (shape sheet §2) is
  unchanged and still owed its own identity lemma.
- If the landed `RawSol.heq` differs from the multiplied
  form quoted in shape sheet §1 (e.g. already repunit
  form), this lemma is unnecessary — report that rather
  than landing a vacuous wrapper.

Friction footer:
Trouble: multiplied `RawSol.heq` looks like a ring identity
away from the repunit equation, but at `y = 1` (and `y = 0`
in `ℕ`, via truncated subtraction) it is vacuous and the
conclusion is false, so an unguarded statement is
unprovable and a `y ≠ 1` guard is still too weak in `ℕ`.
Rule: state `repunit_eq_of_rawSol` with `hy : 1 < s.y`
explicit (or the identical `RawSol` field), cancel `y - 1`
in exactly one named step from `s.heq + hy + repunit
identity` alone, and leave `y ≤ 1` to the upstream
producer. Measure: acceptance §4 — verbatim conclusion,
proof-body grep clean of `hcong`/bounds/slice, axioms
standard, `hy`-deletion and exponent mutations both break
compilation.
