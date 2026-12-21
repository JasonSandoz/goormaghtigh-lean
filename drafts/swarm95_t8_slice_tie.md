# swarm95 replacement — t8 slice-to-curve equation tie

Light sheet only: no Lean/git/heavy/GHA dispatch/downloads run
here. Scope: this file only. Input:
`drafts/swarm95_t8_centrematches_text.md` §0/§3 conjunct 2/§4,
which leaves exactly one named debt: the slice definition must
supply, by name, the tie from a slice point to an actual point
of the t8 model `x^2 + x = y + y^2 + ... + y^15`, because
`CurvePoint 8` itself carries no equation. This sheet pins
that debt: the name main owes, its exact statement, and what
counts as paying it. H2 OPEN; nothing here is checked,
discharges C2/C3, or moves a percentage.

## 1. The named debt

Main owes, in the discharge file (or an upstream file it
imports), the following lemma under exactly this name, or a
main-recorded alias for it:

```lean
/-- Slice-to-curve tie for t8: a slice point lies on the t8
    model over ℤ. This is the sole source of the mod-3 curve
    equation conjunct in `T8CentreMatches`/`T8NotInfinity`;
    `CurvePoint 8` carries no equation of its own. -/
theorem t8_slice_curve_eq (s : CurvePoint 8)
    (hs : T8Slice s) :
    s.x ^ 2 + s.x =
      s.y + s.y ^ 2 + s.y ^ 3 + s.y ^ 4 + s.y ^ 5 + s.y ^ 6
        + s.y ^ 7 + s.y ^ 8 + s.y ^ 9 + s.y ^ 10 + s.y ^ 11
        + s.y ^ 12 + s.y ^ 13 + s.y ^ 14 + s.y ^ 15 := ...
```

together with its cast corollary, which is the form
`CentreMatches`/`NotInfinity` actually consume (conjunct 2 of
each, verbatim):

```lean
/-- Mod-3 form of `t8_slice_curve_eq`, matching the equation
    conjunct of `T8CentreMatches`/`T8NotInfinity` exactly. -/
theorem t8_slice_curve_eq_mod3 (s : CurvePoint 8)
    (hs : T8Slice s) :
    (s.x : ZMod 3) ^ 2 + (s.x : ZMod 3)
      = t8FMod3 (s.y : ZMod 3) := ...
```

Here `T8Slice` denotes the landed slice predicate — the
`slice` argument in the pinned instantiation
`DiskSpec 8 3 T8Disk slice t8DiskOf param T8CentreMatches
T8NotInfinity` (centrematches text §4). If the landed
predicate has a different name, main records the alias in the
discharge file header; the lemma name and statement above do
not change. The polynomial is written out in full, term for
term matching `t8FMod3` (centrematches text §1), so the cast
corollary is a termwise `Int.cast`/`push_cast` step with no
re-indexing, no sum-manipulation, and no hidden
reassociation between the ℤ and `ZMod 3` forms.

## 2. What `T8Slice` must contain for the lemma to be provable

The lemma is **not** provable from the congruence alone. If
`T8Slice s` unfolds to only `s.y % 12 = 0` (or any condition
on `s.y` alone), then `t8_slice_curve_eq` is false for an
abstract `CurvePoint 8`: the type carries no equation, so a
point with `y % 12 = 0` and arbitrary `x` satisfies the slice
and violates the model. Stating the lemma over a
congruence-only slice therefore forces a `sorry`, a new
axiom, or a vacuous repair downstream — all defects.

Exactly one of the following two shapes pays the debt; main
picks one and records the choice with the ratification
sentence:

- **Shape A (equation inside the slice definition).**
  `T8Slice s` is (or is amended to be) a conjunction carrying
  both the congruence and the model equation, e.g.

  ```lean
  def T8Slice (s : CurvePoint 8) : Prop :=
    s.y % 12 = 0
      ∧ s.x ^ 2 + s.x =
          s.y + s.y ^ 2 + s.y ^ 3 + s.y ^ 4 + s.y ^ 5 + s.y ^ 6
            + s.y ^ 7 + s.y ^ 8 + s.y ^ 9 + s.y ^ 10 + s.y ^ 11
            + s.y ^ 12 + s.y ^ 13 + s.y ^ 14 + s.y ^ 15
  ```

  Then `t8_slice_curve_eq` is the second projection, and the
  congruence projection separately feeds conjunct 1
  (`(s.y : ZMod 3) = 0`, from `3 ∣ y`). Amending the slice
  definition this way is a spec change: every existing
  consumer of `slice` must be re-checked against the stronger
  predicate, and that re-check is part of acceptance (§3.5),
  not an afterthought.

- **Shape B (equation as a separate named hypothesis).**
  The slice predicate stays congruence-only, and main instead
  lands a named on-curve predicate, e.g.

  ```lean
  def T8OnCurve (s : CurvePoint 8) : Prop :=
    s.x ^ 2 + s.x =
      s.y + s.y ^ 2 + s.y ^ 3 + s.y ^ 4 + s.y ^ 5 + s.y ^ 6
        + s.y ^ 7 + s.y ^ 8 + s.y ^ 9 + s.y ^ 10 + s.y ^ 11
        + s.y ^ 12 + s.y ^ 13 + s.y ^ 14 + s.y ^ 15
  ```

  with `t8_slice_curve_eq` restated to take
  `(hs : T8Slice s) (hc : T8OnCurve s)`, and every consumer
  that needs the equation conjunct — in particular the
  `centre_matches`/`not_infinity` proofs — threading `hc`
  explicitly. Under Shape B the `DiskSpec` fields alone do
  not supply the equation; if the `DiskSpec` interface cannot
  thread the extra hypothesis to those proofs, Shape B does
  not pay the debt and Shape A (or an interface amendment
  main records) is required. Discovering that at discharge
  time and quietly dropping the equation conjunct is the
  vacuity defect, not a fallback.

Either shape: the equation enters exactly once, by name, at
the slice boundary. It must not be re-assumed inside
`T8CentreMatches`/`T8NotInfinity` as a hypothesis of those
definitions (centrematches text §0), and it must not be
derived from `T8Checksum` — the checksum is a statement about
residues of points already known to satisfy the equation mod
3, so deriving the equation from it would be circular.

## 3. Acceptance

The tie is paid when all of the following hold in the landed,
main-checked discharge; a dispatch claiming the tie before
then is a defect:

1. **Name and statement.** `t8_slice_curve_eq` (and
   `t8_slice_curve_eq_mod3`) exist with the statements in §1,
   modulo only the recorded `T8Slice` alias and, under Shape
   B, the extra `T8OnCurve` hypothesis. The polynomial has
   all fifteen terms `y^1..y^15`, in order, matching
   `t8FMod3` termwise; a truncated, re-indexed, or
   `∑`-form variant that does not cast termwise to
   `t8FMod3 (s.y : ZMod 3)` does not match conjunct 2 and is
   not accepted without a main-recorded amendment.
2. **Proof source.** The proof of `t8_slice_curve_eq` is a
   projection of the slice/on-curve definition (Shape A/B) or
   a derivation from the actual curve-membership data that
   definition wraps — never `sorry`, never a new axiom,
   never an assumption added to `CurvePoint 8`, and never a
   consequence of `T8CentreMatches`/`T8NotInfinity`
   themselves (that direction is circular: they consume the
   tie).
3. **Cast step.** `t8_slice_curve_eq_mod3` is proved from
   `t8_slice_curve_eq` by casting the ℤ equation to
   `ZMod 3` (`Int.cast` congruence / `push_cast` after
   unfolding `t8FMod3`), with the resulting statement
   syntactically the equation conjunct of
   `T8CentreMatches`/`T8NotInfinity`. If the cast needs a
   lemma relating `t8FMod3` to the cast polynomial, that
   lemma is stated and proved by `rfl`/`push_cast` on the
   explicit fifteen terms, not asserted.
4. **Consumption.** The `centre_matches` and `not_infinity`
   proofs cite `t8_slice_curve_eq_mod3` by name for their
   equation conjuncts (centrematches text §3 step 2, §4 proof
   route). A proof of either field that never touches the
   tie has either dropped the conjunct or smuggled the
   equation in elsewhere; both are reported as
   vacuity-by-type, per the centrematches friction rule.
5. **No silent spec drift.** Under Shape A, every prior
   consumer of the slice predicate is re-checked against the
   strengthened definition in the same serialized check; under
   Shape B, every consumer needing the equation threads
   `T8OnCurve` explicitly. The congruence content is
   unchanged in both shapes: `s.y % 12 = 0` still yields
   `(s.y : ZMod 3) = 0` and `3 ∣ y` for `param_dvd`, and the
   tie neither weakens nor replaces that step.
6. **Check discipline.** The lemmas land only with main's
   serialized Lean check (axioms clean: no `sorryAx`, no new
   axioms beyond the standard ones the file already reports).
   This sheet runs no check and claims none.

## 4. Ceilings

- The tie supplies exactly one conjunct of
  `T8CentreMatches`/`T8NotInfinity` (the mod-3 equation) and
  nothing else. It does not prove the `x ≡ 0 or 2`
  consequence, centre agreement, `T8Checksum`, or any
  disjointness conjunct; those still need the carrying step
  `y ≡ 0 mod 3`, the finite checksum check, and the residue
  arguments of centrematches text §§2–4.
- The tie is a statement about slice points only. It says
  nothing off-slice: points in the `y ≡ 1` pair `(1,0)`/`(1,2)`
  or the ramified disk `(2,1)` are excluded by the congruence
  and disjointness conjuncts, not by this lemma, and no
  `coeffs`/`param`/`tail` content at omitted disks follows
  from it.
- The ℤ equation is the t8 model as pinned
  (`x^2 + x = y + ... + y^15`, `W = 2x + 1`); the tie does not
  re-derive that model from the Goormaghtigh setup, certify
  the model against any upstream curve definition, or bridge
  to Coleman/gate exclusion. If the upstream definition of a
  t8 curve point uses a different model (e.g. in `W`
  coordinates), the translation to this polynomial is a
  separate named step main owes at the same boundary — it
  must not be folded silently into `t8_slice_curve_eq`'s
  proof.
- No percentage movement: this is the statement of a debt and
  its acceptance test. H2 remains OPEN; C2/C3 remain
  undischarged until the tie, the centrematches definitions,
  and the discharge file land and check serialized by main.

Friction footer:
Trouble: the equation conjunct of `CentreMatches` is the one
place where Option B's coverage argument touches actual
curve membership, and it is also the easiest conjunct to fake
— a congruence-only slice plus an abstract `CurvePoint 8`
makes the equation unprovable, yet every surrounding
definition still elaborates, so the gap surfaces only as a
`sorry`, a smuggled hypothesis, or a quietly dropped conjunct
at discharge time. Rule: the tie exists as
`t8_slice_curve_eq`/`t8_slice_curve_eq_mod3` with the §1
statements, sourced from an equation-carrying slice
definition (Shape A) or a threaded `T8OnCurve` hypothesis
(Shape B), cited by name in both `centre_matches` and
`not_infinity`; any discharge whose equation conjunct is
proved without the tie, or whose slice is congruence-only
while claiming the tie, is reported as vacuity-by-type, not
as a discharge. Measure: zero `sorry`/new axioms in the t8
discharge's axiom report; both field proofs cite
`t8_slice_curve_eq_mod3`; the slice definition's shape (A or
B) is recorded in the discharge header alongside the
ratification sentence.
