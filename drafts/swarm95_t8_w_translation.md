# swarm95 replacement — t8 W-coordinate translation (named step for endgame `heq`)

Light spec only: no Lean/git/heavy/GHA dispatch/downloads run
here. Scope: this file only. Input:
`drafts/swarm95_t8_endgame_coverage.md` §3.2/§4.3, which
requires that if the actual endgame point arrives in
`W`-coordinates (`W = 2x + 1`), the translation to the pinned
t8 model equation — the `heq` argument of
`t8_endgame_mem_slice` — is a separate named step, cited by
name at that boundary, never folded silently into the
producer's proof. This sheet pins that step: its exact
statement, what counts as paying it, and its ceilings.
H2 OPEN; nothing here is checked, discharges C2/C3, or moves
a percentage.

## 1. The named step, in one sentence

Main owes one pure-algebra lemma converting the `W`-form
curve equation for the identical endgame point `s`,
`(2*s.x + 1)^2 = 1 + 4*(s.y + … + s.y^15)`, into the pinned
model equation `s.x^2 + s.x = s.y + … + s.y^15` in exactly
the syntactic form `t8_endgame_mem_slice` takes as `heq`;
the endgame coverage argument cites this lemma by name to
produce `heq`, and the producer itself stays
`⟨hcong, heq⟩`.

The algebra is the completing-the-square identity
`(2x + 1)^2 = 4*(x^2 + x) + 1`, so the `W`-form of the model
`x^2 + x = f(y)`, `f(y) = y + … + y^15`, is
`W^2 = 1 + 4*f(y)` — constant `1`, coefficient `4` on every
one of the fifteen terms. Any other constant/coefficient
pair is a different model, not a variant of this step (§3).

## 2. Exact statement

```lean
/-- W-coordinate translation for t8: the `W = 2x + 1` form of
    curve membership for the endgame point `s` implies the
    pinned model equation, in the exact form consumed as
    `heq` by `t8_endgame_mem_slice`. Pure algebra
    (`(2x+1)^2 = 4*(x^2+x) + 1`, cancel `4` over ℤ); the
    hypothesis is the actual point's upstream curve
    membership, named at the application site. -/
theorem t8_heq_of_w_eq (s : CurvePoint 8)
    (hW : (2 * s.x + 1) ^ 2 =
      1 + 4 * (s.y + s.y ^ 2 + s.y ^ 3 + s.y ^ 4 + s.y ^ 5
        + s.y ^ 6 + s.y ^ 7 + s.y ^ 8 + s.y ^ 9 + s.y ^ 10
        + s.y ^ 11 + s.y ^ 12 + s.y ^ 13 + s.y ^ 14
        + s.y ^ 15)) :
    s.x ^ 2 + s.x =
      s.y + s.y ^ 2 + s.y ^ 3 + s.y ^ 4 + s.y ^ 5 + s.y ^ 6
        + s.y ^ 7 + s.y ^ 8 + s.y ^ 9 + s.y ^ 10 + s.y ^ 11
        + s.y ^ 12 + s.y ^ 13 + s.y ^ 14 + s.y ^ 15 := ...
```

Pinned details, all load-bearing:

- **Same point, `W` not a free variable.** `W` enters only
  as the expression `2 * s.x + 1` for the identical `s` fed
  to `t8_endgame_mem_slice` (coverage sheet §3.3). There is
  no independent `W : ℤ` parameter and no parity hypothesis:
  with `W` written this way oddness is definitional, and an
  added `Odd W` / `∃ x, W = 2*x + 1` hypothesis is a sign
  the statement has drifted to a different (adapter) lemma.
- **Conclusion is syntactically `heq`.** The conclusion must
  typecheck as the second argument of
  `t8_endgame_mem_slice s hcong heq` with no cast, rewrite,
  `∑`-unfolding, or reassociation at the application site.
  The polynomial is the fifteen terms `y^1 … y^15` in order,
  term for term as in the producer statement, so its mod-3
  cast remains the already-pinned `t8_slice_curve_eq_mod3`
  route downstream.
- **Hypothesis is the full ℤ equation.** `hW` is over ℤ at
  full strength — not mod 3, not mod anything, not over ℚ
  with a clearing-denominators step left implicit. A mod-3
  `W`-equation does not imply the ℤ `heq` and cannot be
  substituted.
- **Proof route (for the serialized check, not run here):**
  from `hW`, `4 * (s.x^2 + s.x) = 4 * (s.y + … + s.y^15)`
  by `linear_combination hW` (the identity above), then
  cancel the factor `4` over ℤ
  (`mul_left_cancel₀` with `(4 : ℤ) ≠ 0`, or equivalent).
  No division, no `Int.ediv`, no square roots, no case
  split on sign or on the disk: the step is uniform over
  both slice disks (`2x + 1 = 1` resp. `-1` at the centres
  is downstream residue content, not a hypothesis here).
- **Equivalence form acceptable, forward direction cited.**
  Main may instead land
  `t8_w_eq_iff_heq : (2*s.x+1)^2 = 1 + 4*(…) ↔ s.x^2 + s.x = …`
  (same two sides verbatim) provided the coverage argument
  cites its forward direction by name as the `heq` source.
  The converse direction alone, or an unnamed `Iff.mp`
  buried in the producer proof, does not pay the step.
  A main-recorded alias for the lemma name is acceptable in
  the discharge header; the statement is not negotiable
  modulo that alias.

## 3. Rejected variants (each is a defect, not a shortcut)

- `W^2 = 4*f(y)` (missing `+1`), `W^2 = 1 + f(y)` (missing
  factor `4`), or `4*f(y)` with the `4` distributed over
  only some terms: wrong model; if the upstream curve
  definition genuinely has one of these shapes, reconciling
  it with `1 + 4*f(y)` is a separate named model-identity
  step main owes upstream — it must not be absorbed by
  restating this lemma to match.
- `W = 2x - 1`: gives `x^2 - x = f(y)`, the wrong sign on
  the linear term. The pinned convention is `W = 2x + 1`
  (centres `x = 0 / -1`, `W = 1 / -1`); a sign flip here
  silently swaps which centre is which downstream.
- `(W^2 - 1) / 4 = f(y)` with integer division, or
  `x := (W - 1) / 2` for an independent `W`: ℤ division
  truncates, so without a named oddness/existence step
  (`∃ x, W = 2*x + 1`) producing the actual `s` with
  `2*s.x + 1 = W` and the same `s.y`, this manufactures a
  point that may not be the endgame point. That adapter —
  upstream `(y, W)` pair to `s : CurvePoint 8` — is owed by
  name at the same boundary if the point arrives that way;
  this lemma starts only once `s` exists.
- Deriving `hW` (or `heq` directly) from `T8Checksum`,
  `T8CentreMatches`, or `T8NotInfinity`: circular, all three
  consume the equation (coverage sheet §3.2). `hW`'s source
  is the actual point's upstream curve membership, named at
  the application site; an `hW` whose provenance cannot be
  named is treated as smuggled, exactly as for `heq`.
- Folding the translation into `t8_endgame_mem_slice`'s
  proof or into `t8_slice_curve_eq`: both are pinned to be
  the anonymous constructor / second projection
  respectively; the translation must be citable by name
  between them.

## 4. Acceptance

The step is paid when all of the following hold in the
landed, main-checked discharge; a dispatch claiming the
`heq` source before then is a defect:

1. **Lemma present, statement exact.** `t8_heq_of_w_eq`
   (recorded alias, or the §2 equivalence with forward
   direction cited) exists with the §2 statement: hypothesis
   `(2*s.x + 1)^2 = 1 + 4*(fifteen terms)`, conclusion the
   producer's `heq` verbatim, over ℤ, for `s : CurvePoint 8`.
2. **Actually applied at the boundary.** The endgame
   coverage argument produces its `heq` by applying this
   lemma to the actual point's `hW`, and feeds the result
   to `t8_endgame_mem_slice` for the identical `s` that
   `hcong` is about. A translation lemma that exists but is
   never applied, with `heq` obtained some other unnamed
   way, does not pay the step — and conversely, if the
   endgame point arrives already in `(x, y)` model form so
   no translation is needed, the discharge header says so
   explicitly instead of landing this lemma unused.
3. **Sources named.** The discharge header or application
   site names: the source of `hW` (upstream curve
   membership of the actual point, plus the `(y, W)`-to-`s`
   adapter and any upstream model-identity step if used),
   and this lemma as the `hW → heq` step. Together with the
   `hcong` source this completes coverage sheet §4.3.
4. **No strengthening.** The lemma asserts nothing about
   abstract `CurvePoint 8` points beyond the implication
   for the given `s`: no partition, no `∀ s, T8Slice s ∨ …`,
   no claim that every `W`-point comes from an `s`. It also
   does not touch `hcong`: the `% 12 = 0` congruence is
   produced separately at full strength (coverage sheet
   §3.1) and is neither hypothesis nor conclusion here.
5. **Check discipline.** Lands only with main's serialized
   Lean check, axioms clean (no `sorryAx`, no new axioms),
   in the same check as the producer application it feeds.
   This sheet runs no check and claims none.

## 5. Ceilings

- This is a pure-algebra identity step. It does not prove
  that the actual endgame point satisfies `hW`, does not
  certify the upstream curve definition against the pinned
  model (any `g(y) = 1 + 4*f(y)` model identity is a
  separate named step), and does not construct `s` from an
  upstream `(y, W)` pair.
- It supplies only the `heq` conjunct's provenance. It does
  not prove `hcong`, the coverage case analysis, slice
  membership by itself, or any exclusion: `DiskSpec`
  fields, `T8Checksum`/disjointness, and the Coleman/gate
  machinery downstream are untouched, and C2/C3 remain
  undischarged by this step alone.
- Nothing here speaks off-slice or about the ramified /
  `y ≡ 1` disks; the identity holds for every `s` but is
  only owed, and only cited, at the endgame slice boundary.
- No percentage movement. H2 remains OPEN.

Friction footer:
Trouble: the `W`-translation is trivial algebra, which is
exactly why it gets folded silently into a producer proof or
restated to match whatever shape the upstream definition
happens to have — and the failure modes (missing `+1`,
missing factor `4`, `W = 2x - 1` sign flip, truncating
`(W-1)/2`, mod-3-only hypothesis) all elaborate fine while
changing the model or the point, surfacing only as an
unbacked `heq` at discharge. Rule: `heq` is produced by
citing `t8_heq_of_w_eq` by name, hypothesis
`(2*s.x+1)^2 = 1 + 4*(y + … + y^15)` over ℤ for the
identical `s`, conclusion syntactically the producer's
`heq`; any other upstream shape is reconciled by a separate
named model-identity/adapter step, never by restating this
lemma. Measure: lemma cited at the coverage application
site with `hW`'s source named; producer proof still
`⟨hcong, heq⟩`; zero `sorry`/new axioms in the same
serialized check; no division, parity hypothesis, or
independent `W` variable in the statement.
