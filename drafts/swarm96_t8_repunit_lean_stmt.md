# swarm96 — `repunit_eq_of_rawSol` exact Lean statement text

**UNCHECKED.** Light draft only: no Lean check, git, heavy
job, GitHub Actions dispatch, or download was run for this
sheet. Scope: this file only. Inputs:
`drafts/swarm95_repunit_rawsol.md` (statement, cancellation,
`y ≤ 1` exclusion, acceptance) and
`drafts/swarm95_t8_upstream_shape.md` §§1–3 (three upstream
shapes, class-A verdict, `f_t` overload trap). H2 OPEN;
nothing here is checked and no percentage moves.

## 1. Exact Lean text to land (general `t`, then t8 form)

Paste-ready modulo exactly the two landed-signature
adaptations flagged in §4 — main confirms both against the
landed code at discharge; this sheet invents neither.
No new import line is drafted: the text uses only core
`Nat` cancellation lemmas and `omega`, plus `RawSol`,
`GoormaghtighH2Free.repunit`, and
`sub_one_mul_repunit_add_one`, which the host file must
already have in scope. If it does not, that is host-file
wiring for main, not a licence to add a wholesale Mathlib
import.

```lean
theorem repunit_eq_of_rawSol (s : RawSol) (hy : 1 < s.y) :
    s.x ^ 2 + s.x + 1 = GoormaghtighH2Free.repunit s.y (2 * s.t) := by
  -- s.heq : (s.y - 1) * (s.x ^ 2 + s.x + 1) = s.y ^ (2 * s.t) - 1
  have hpos : 0 < s.y - 1 := Nat.sub_pos_of_lt hy
  have hpow : 1 ≤ s.y ^ (2 * s.t) := Nat.one_le_pow _ _ (by omega)
  have h1 : (s.y - 1) * (s.x ^ 2 + s.x + 1) + 1 = s.y ^ (2 * s.t) := by
    rw [s.heq]; omega
  have h2 : (s.y - 1) * (s.x ^ 2 + s.x + 1) + 1
      = (s.y - 1) * GoormaghtighH2Free.repunit s.y (2 * s.t) + 1 := by
    rw [h1, sub_one_mul_repunit_add_one]
  exact Nat.mul_left_cancel hpos (Nat.add_right_cancel h2)

theorem repunit16_eq_of_rawSol_t8 (s : RawSol) (hy : 1 < s.y)
    (ht : s.t = 8) :
    s.x ^ 2 + s.x + 1 = GoormaghtighH2Free.repunit s.y 16 := by
  have h := repunit_eq_of_rawSol s hy
  rw [ht] at h
  exact h
```

Notes on the text, all load-bearing:

- The general lemma is stated once, at general `t`; t8 is
  the one-line corollary with exponent `16` spelled out.
  Do not land a second, t8-only copy of the cancellation
  proof.
- Conclusion is syntactically the repunit equation
  (upstream shape 2). It is **not** `hW`
  (`(2 * s.x + 1) ^ 2 = 1 + 4 * (s.y + … + s.y ^ 15)`),
  not the desk equation, and not slice membership.
  Downstream links (`t8_w_eq_of_upstream_model`,
  `t8_heq_of_w_eq`, `t8_endgame_mem_slice`) stay separate,
  per the shape sheet §3 chain:
  `RawSol.heq → repunit_eq_of_rawSol →` shape 2 `→
  t8_w_eq_of_upstream_model → hW`.
- `hy : 1 < s.y` is explicit and non-negotiable (see §3).
  No hypothesis on `s.t` or `s.x` is needed or wanted:
  given `1 < s.y` the cancellation is valid for every `t`
  (at `t = 0`, `s.heq` is simply unsatisfiable) and
  every `x`.
- If `RawSol` already carries a field of exactly
  `1 < s.y` (any name), drop the explicit `hy` argument
  and use that field — in both theorems above — rather
  than duplicating the hypothesis. A field of only
  `s.y ≠ 1` does **not** suffice in `ℕ` (§3); `hy` stays.

## 2. Proof skeleton: what each step is allowed to use

Inputs, exhaustively: `s.heq`, `hy`, and the landed
repunit identity. Nothing else — no `hcong`, no bounds,
no slice/endgame facts, no case split on `t`.

1. `hpos` — positivity of the cancelled factor, from
   `hy` alone. This is the entire content of the
   "`y - 1 ≠ 0`" side condition; it is derived here, in
   this named lemma, and nowhere downstream.
2. `hpow` + `h1` — lift the multiplied form
   `(s.y - 1) * (s.x ^ 2 + s.x + 1) = s.y ^ (2 * s.t) - 1`
   to the `+1` form, so truncated subtraction in `ℕ`
   never has to be reasoned about again. `omega` closes
   `(a - 1) + 1 = a` with `hpow : 1 ≤ a` in context,
   treating `s.y ^ (2 * s.t)` as an atom.
3. `h2` — rewrite both sides to `s.y ^ (2 * s.t)` via
   `h1` and the landed identity
   `sub_one_mul_repunit_add_one`, assumed in the form
   `(y - 1) * repunit y n + 1 = y ^ n` (adaptation rule
   in §4 if the landed form differs).
4. One cancellation step, exactly one:
   `Nat.add_right_cancel` strips the `+1`,
   `Nat.mul_left_cancel hpos` strips the `s.y - 1`
   factor. No other arithmetic touches the equation.

Any proof needing more than `s.heq + hy + repunit
identity` is out of spec and must be escalated, not
absorbed — in particular, discharging the cancellation
from `hcong` or bounds inside
`t8_w_eq_of_upstream_model` is the smuggling defect the
shape sheet §2 warns against.

## 3. Why `hy` cannot be weakened (`y = 1`, `y = 0`)

At `y = 1`, `s.heq` is `0 * (x ^ 2 + x + 1) = 1 - 1`,
vacuous for every `x`, while the conclusion would force
`x ^ 2 + x + 1 = repunit 1 (2 * t) = 2 * t`: false in
general. At `y = 0` in `ℕ`, truncated subtraction makes
`s.heq` vacuous (`0 = 0 - 1`) for `t ≥ 1` while the
conclusion is false for `x ≥ 1`. Hence `1 < s.y`, not
`s.y ≠ 1`, and there is no `y ≤ 1` branch of this lemma
to prove: whoever produces a `RawSol` for the endgame
supplies `1 < s.y` from the problem's nontriviality
hypotheses, or discharges `y ≤ 1` separately upstream.
That discharge does not live here.

## 4. Landed-signature adaptations (the only permitted edits)

Main pins both of these in the discharge header before
landing; adapting to the landed form is allowed,
restating or weakening the conclusion is not.

1. **`RawSol` shape.** If `RawSol` is parameterised
   (e.g. `RawSol t`), keep the landed parameterisation,
   replace `2 * s.t` by the landed exponent expression
   verbatim, and state the t8 corollary at `RawSol 8`
   with `ht` deleted. If the landed `s.heq` is already
   in repunit form rather than the multiplied form
   quoted above, this lemma is unnecessary — report
   that instead of landing a vacuous wrapper.
2. **Repunit identity form.** Quote the landed statement
   of `sub_one_mul_repunit_add_one` in the header. The
   skeleton assumes `(y - 1) * repunit y n + 1 = y ^ n`.
   If the landed form is `(y - 1) * repunit y n =
   y ^ n - 1`, delete the `+1`/`hpow` steps and cancel
   directly on `s.heq`. If it is stated over `ℤ`, state
   this lemma over `ℤ` to match and cancel with
   `mul_left_cancel₀`, `s.y - 1 ≠ 0` from `hy`.

## 5. `f_t` overload trap — avoided by construction

The symbol `f_t` (and bare `f`, `g_t`) appears nowhere
in the Lean text above, deliberately. Per shape sheet
§1, the repo pin is desk `f_t = R_{2t} - 1`,
`g_t = 4 * R_{2t} - 3`, but field-data drafts write
"`X ^ 2 = f_t(y) = 4 * R_{2t}(y) - 3`"; quoted by symbol
alone, that line reads as a different (class-C) model.
So every equation in this sheet is written with the
definition expanded, never by symbol:

- repunit form (this lemma's conclusion):
  `s.x ^ 2 + s.x + 1 = GoormaghtighH2Free.repunit s.y 16`
  at t8, i.e. `x ^ 2 + x + 1 = 1 + y + … + y ^ 15` when
  unfolded — **not** `x ^ 2 + x + 1 = f_t(y) + 1` with
  `f_t` left to the reader;
- desk form (shape 2, downstream):
  `x ^ 2 + x = y + … + y ^ 15`;
- Selmer/Coleman form (shape 1, downstream):
  `(2 * x + 1) ^ 2 = 1 + 4 * (y + … + y ^ 15)`,
  constant/coefficient pair `(1, 4)`, degree 15 —
  **never** abbreviated `X ^ 2 = f_t(y)`.

If a downstream discharge header needs to name `f_t` or
`g_t` at all, it must quote the definition it means
(`f_t = R_{2t} - 1` vs the field-data `4 * R_{2t} - 3`)
in the same breath; the symbol alone is ambiguous and
is not evidence of class A.

## 6. Acceptance and ceilings

Acceptance (main, at serialized check time; this sheet
claims no check result):

1. Statement landed verbatim as §1, modulo only the §4
   adaptations; conclusion syntactically
   `s.x ^ 2 + s.x + 1 = GoormaghtighH2Free.repunit s.y (2 * s.t)`.
2. Proof body greps clean: only `s.heq`, `hy` (or the
   identical `RawSol` field), `sub_one_mul_repunit_add_one`,
   core `Nat` cancellation, and `omega`; no `hcong`,
   bound, slice, endgame, `f_t`, or `g_t` reference.
3. No `sorry`/`admit`/new axiom; `#print axioms` ⊆
   standard (`propext`, `Classical.choice`, `Quot.sound`).
4. Mutations both break compilation: deleting `hy`
   (statement false at `y = 1`) and replacing `2 * s.t`
   by any other exponent (breaks `h2`). Either mutation
   still compiling means the landed statement is not
   this spec.

Ceilings: this proves exactly one link — multiplied
`RawSol.heq` → repunit equation under `1 < s.y`, plus
its t8 exponent-16 corollary. It does not prove `hW`,
the desk equation, slice membership, any bound or
congruence, or anything else t8-specific; it does not
classify or exclude `y ≤ 1` solutions; and it does not
discharge C2/C3 or any Selmer/Coleman/GRH item.

Friction footer:
Trouble: two independent traps sit on this one link —
multiplied `RawSol.heq` is vacuous at `y = 1` (and
`y = 0` in `ℕ`), so an unguarded or `y ≠ 1`-guarded
statement is false, and the overloaded `f_t` (desk
`R_{2t} - 1` vs field-data `4 * R_{2t} - 3`) makes any
symbol-only quotation of the upstream equation read as
the wrong model. Rule: land `repunit_eq_of_rawSol` with
explicit `hy : 1 < s.y`, cancel `s.y - 1` in exactly one
named step from `s.heq + hy + repunit identity` alone,
spell the t8 exponent as `16`, and write every equation
with definitions expanded — `f_t`/`g_t` never appear.
Measure: §6 acceptance — verbatim conclusion, proof-body
grep clean of `hcong`/bounds/slice/`f_t`, axioms
standard, `hy`-deletion and exponent mutations both
break compilation, Lean check by main only (UNCHECKED
until then).
