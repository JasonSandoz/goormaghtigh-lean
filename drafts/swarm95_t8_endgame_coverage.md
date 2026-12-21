# swarm95 replacement — t8 endgame coverage producer duty (Shape A)

Light spec only: no Lean/git/heavy/GHA dispatch/downloads run
here. Scope: this file only. Input:
`drafts/swarm95_t8_slice_consumers.md` §§2–3 (gate passes on
drafts; the one named producer duty), with the Shape A
definition and model equation from
`drafts/swarm95_t8_slice_tie.md` §2 /
`drafts/swarm95_t8_slice_shape_decision.md` §4. This sheet pins
exactly what the endgame/coverage landing must construct, from
what sources, and what counts as paying it. H2 OPEN; nothing
here is checked, discharges C2/C3, or moves a percentage.

## 1. The duty, in one sentence

Under Shape A the endgame coverage argument is the **sole
producer** of slice membership, and at that boundary — where
the point is by construction an actual curve point — it must
construct `T8Slice s` by supplying **both** conjuncts together,
once: the congruence `s.y % 12 = 0` and the t8 model equation.
Shape A creates no new mathematical debt here (both conjuncts
are already owed: congruence from the slice pin / endgame case,
equation from the slice-to-curve tie); it only forces them to
be supplied together, in the type, at this one boundary,
instead of threaded per consumer. Every other slice use is
implication-form over an abstract `slice` parameter and
constructs nothing (consumers audit §1).

## 2. Exact producer statement

The producer obligation is discharged by a lemma of exactly
this shape (name below, or a main-recorded alias in the
discharge header; statement unchanged modulo the recorded
`T8Slice` alias):

```lean
/-- Endgame slice producer (Shape A): the actual endgame
    point, known to lie in the t8 slice congruence class and
    on the t8 model, is a slice point. Both hypotheses are
    supplied at the endgame boundary from actual curve-point
    data; neither is assumed for abstract `CurvePoint 8`. -/
theorem t8_endgame_mem_slice (s : CurvePoint 8)
    (hcong : s.y % 12 = 0)
    (heq : s.x ^ 2 + s.x =
      s.y + s.y ^ 2 + s.y ^ 3 + s.y ^ 4 + s.y ^ 5 + s.y ^ 6
        + s.y ^ 7 + s.y ^ 8 + s.y ^ 9 + s.y ^ 10 + s.y ^ 11
        + s.y ^ 12 + s.y ^ 13 + s.y ^ 14 + s.y ^ 15) :
    T8Slice s :=
  ⟨hcong, heq⟩
```

where `T8Slice` is the Shape A definition verbatim (decision
sheet §4): `s.y % 12 = 0 ∧ <the same fifteen-term equation>`,
so the proof is the anonymous constructor and nothing else —
no unfolding trick, no cast, no re-indexing. The polynomial
is written out in full, term for term as in
`t8_slice_curve_eq`, so `heq` is syntactically the second
conjunct and its mod-3 cast is the already-pinned
`t8_slice_curve_eq_mod3` route.

Two readings, both required to be the same lemma:

- **Pointwise (the endgame use).** `s` is the specific actual
  point the endgame produces (or each member of the actual
  family it quantifies over). The coverage argument applies
  `t8_endgame_mem_slice` to that `s` and feeds the resulting
  `T8Slice s` to the `DiskSpec` consumers
  (`centre_matches` / `not_infinity` / `param_dvd` /
  `value_id` / `tail_bound`) as their `hs`.
- **Not a partition.** The lemma quantifies over `s` only
  together with `hcong` and `heq`; it asserts nothing of the
  form `∀ s : CurvePoint 8, T8Slice s ∨ …`, nothing about
  `¬ T8Slice s`, and no coverage of off-curve abstract points.
  A coverage statement that needs every abstract point to land
  in the slice or a complementary disk is **not** this duty
  and, if one surfaces at landing, triggers the decision
  sheet §3 fallback (restrict quantification to on-curve
  points, else Shape B with its interface amendment) — Shape
  A must not be recorded over it.

## 3. Where each conjunct must come from

1. **`hcong` — from the endgame slice case, not assumed.**
   The congruence is the content of "this actual point is in
   the slice the consumer needs excluded" (promotion pair
   item 5: coverage argued, not assumed). Its proof is
   whatever endgame case analysis / slice pin places the
   actual point in the `y ≡ 0 mod 12` class. It must not be
   obtained by unfolding a `T8Slice` hypothesis (circular —
   that is what is being constructed) and must not be
   weakened to `3 ∣ s.y` or `(s.y : ZMod 3) = 0`: the
   definition takes `% 12 = 0`, and the weaker forms are
   downstream projections (`.1`), not producer inputs.
2. **`heq` — from actual curve membership, by name.** The
   equation is the actual point's curve membership in the
   pinned model `x^2 + x = y + … + y^15`. If the endgame
   point arrives in `W`-coordinates (`W = 2x + 1`) or any
   upstream curve definition, the translation to this
   polynomial is a **separate named step** main owes at this
   same boundary (tie sheet §4), cited by name in the
   production of `heq` — never folded silently into the
   producer's proof, and never derived from `T8Checksum`,
   `T8CentreMatches`, or `T8NotInfinity` (all three consume
   the equation; deriving it from them is circular).
3. **Same point, both conjuncts.** `hcong` and `heq` must be
   about the identical `s` (same coordinates, same
   translation) that is fed to the consumers. Producing
   congruence for one representative and equation for another
   (e.g. pre- vs post-`W`-translation) and joining them is a
   defect even if each half checks.

## 4. Acceptance

The producer duty is paid when all of the following hold in
the landed, main-checked discharge; a dispatch claiming
coverage before then is a defect:

1. **Shape A recorded.** The discharge header carries the
   decision sheet §4 ratification sentence verbatim, and
   `T8Slice` unfolds to congruence `∧` fifteen-term equation
   exactly as there. (Conditional per consumers audit §4:
   main first confirms no non-draft file constructs
   `T8Slice`/the t8 `slice` instantiation or partitions
   abstract `CurvePoint 8`; this sheet audits nothing
   outside `drafts/`.)
2. **Producer present and used.** `t8_endgame_mem_slice`
   (or recorded alias) exists with the §2 statement, proof
   `⟨hcong, heq⟩` up to definitional unfolding, and the
   endgame coverage argument actually applies it to the
   actual point to obtain the `hs` its consumers take. A
   producer lemma that exists but is never applied, with
   `hs` obtained some other way, does not pay the duty.
3. **Sources named.** The landing names, in the discharge
   header or at the application site, the source of `hcong`
   (endgame case / slice pin) and of `heq` (actual curve
   membership, plus the named `W`-coordinate translation if
   used). An `heq` whose provenance cannot be named is
   treated as smuggled.
4. **No vacuity.** The slice so produced is the actual
   endgame slice: not `fun _ => False`, not empty, and the
   equation conjunct is not licence to shrink the slice
   below the points the consumer needs excluded (consumers
   audit §2, anti-vacuity row). Conversely the producer must
   not be strengthened into a partition claim over abstract
   points (§2 above).
5. **Consumers unchanged.** Abstract-parameter consumers
   need no edit; concrete t8 congruence-only steps project
   `.1`; `centre_matches`/`not_infinity` cite
   `t8_slice_curve_eq_mod3` by name (tie sheet §3.4). All in
   the same serialized check as the strengthened definition.
6. **Check discipline.** Lands only with main's serialized
   Lean check, axioms clean (no `sorryAx`, no new axioms).
   This sheet runs no check and claims none.

## 5. Ceilings

- This sheet specifies the producer duty only. It does not
  prove that the actual endgame point satisfies `hcong`
  (the coverage case analysis), does not supply `heq` or the
  `W`-translation, and does not land `T8Slice`, the tie
  lemmas, or the producer lemma.
- Constructing `T8Slice s` for the actual point does not by
  itself exclude anything: exclusion still needs the
  `DiskSpec` fields, `T8Checksum`/disjointness, and the
  Coleman/gate machinery downstream. C2/C3 remain
  undischarged by this duty alone.
- Nothing here speaks off-slice: points failing the
  congruence (the `y ≡ 1` pair, the ramified disk) are
  handled by the disjointness/congruence conjuncts, not by
  this producer, and `t8DiskOf`'s total off-slice branch
  remains irrelevant exactly as already required.
- No percentage movement. H2 remains OPEN.

Friction footer:
Trouble: Shape A's only real cost hides at this one boundary
and is easy to misstate both ways — as "coverage breaks"
(it does not: the endgame point is an actual curve point and
the equation is already in hand) or as "nothing to do" (the
congruence and equation must now be constructed together,
for the identical point, with named sources, or the slice
hypothesis consumers receive is unbacked). Rule: coverage
lands as `t8_endgame_mem_slice` applied to the actual point,
`hcong` from the endgame slice case at full `% 12 = 0`
strength, `heq` from named curve membership (named
`W`-translation if used), never from checksum/centre fields
and never as a partition over abstract `CurvePoint 8`.
Measure: producer cited at the coverage application site;
both conjunct sources named in the discharge; zero
`sorry`/new axioms in the same serialized check; no
`slice s ∨ …` / `¬ slice` statement introduced.
