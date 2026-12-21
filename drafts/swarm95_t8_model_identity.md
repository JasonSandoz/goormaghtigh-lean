# swarm95 replacement — t8 upstream model-identity (if `W` shape mismatches)

Light spec only: no Lean/git/heavy/GHA dispatch/downloads run
here. Scope: this file only. Input:
`drafts/swarm95_t8_w_translation.md` §3, which pins
`t8_heq_of_w_eq` to hypothesis
`(2*s.x + 1)^2 = 1 + 4*(s.y + … + s.y^15)` and requires that
if the upstream curve definition genuinely arrives in any
other shape, reconciling it with `1 + 4*f(y)`,
`f(y) = y + … + y^15`, is a separate named model-identity
step owed upstream — never absorbed by restating
`t8_heq_of_w_eq` to match. This sheet pins that step: when
it is owed, its exact statement, what counts as paying it,
and its ceilings. H2 OPEN; nothing here is checked,
discharges C2/C3, or moves a percentage.

## 1. The named step, in one sentence

If — and only if — the actual endgame point's upstream curve
membership does not already have, verbatim, the shape
`(2*s.x + 1)^2 = 1 + 4*(s.y + … + s.y^15)` consumed by
`t8_heq_of_w_eq`, main owes one named lemma,
`t8_w_eq_of_upstream_model`, taking that upstream equation
(copied verbatim, for the identical point `s`) to exactly
that hypothesis `hW`; the coverage argument then cites the
chain `hUp → t8_w_eq_of_upstream_model → t8_heq_of_w_eq →
t8_endgame_mem_slice` by name, and no link in the chain is
folded silently into another.

If the upstream shape already matches `hW` verbatim, this
step is not owed and no lemma is landed unused: the
discharge header says so explicitly (translation sheet §4.2
applies mutatis mutandis). A mismatch discovered at the
boundary is never repaired by editing the statement of
`t8_heq_of_w_eq`, `t8_endgame_mem_slice`, or the pinned
fifteen-term polynomial.

## 2. Exact statement

The conclusion is fixed; only the hypothesis slot is filled
by the upstream shape, copied character-for-character from
the upstream definition (modulo the coordinate relations in
§2.2), never paraphrased into a shape that is easier to
prove from.

### 2.1 Primary form (upstream equation already in `s.x`/`s.y`)

```lean
/-- Upstream model identity for t8: the upstream curve
    equation for the endgame point `s`, in whatever shape
    the upstream definition states it, is the pinned
    `W = 2x + 1` model equation consumed by
    `t8_heq_of_w_eq`. Pure algebra over ℤ (ring
    normalisation / `linear_combination` from `hUp` alone);
    `hUp` is the actual point's upstream curve membership,
    named at the application site. -/
theorem t8_w_eq_of_upstream_model (s : CurvePoint 8)
    (hUp : <upstream equation for s, verbatim>) :
    (2 * s.x + 1) ^ 2 =
      1 + 4 * (s.y + s.y ^ 2 + s.y ^ 3 + s.y ^ 4 + s.y ^ 5
        + s.y ^ 6 + s.y ^ 7 + s.y ^ 8 + s.y ^ 9 + s.y ^ 10
        + s.y ^ 11 + s.y ^ 12 + s.y ^ 13 + s.y ^ 14
        + s.y ^ 15) := ...
```

Pinned details, all load-bearing:

- **Conclusion is syntactically `hW`.** It must typecheck as
  the hypothesis argument of `t8_heq_of_w_eq s hW` with no
  cast, rewrite, `∑`-unfolding, reassociation, or
  coefficient redistribution at the application site: LHS
  `(2 * s.x + 1)^2`, constant `1`, factor `4` outside the
  parenthesis, fifteen terms `s.y^1 … s.y^15` in order.
- **Hypothesis is verbatim upstream, at full ℤ strength.**
  `hUp` is the upstream definition's equation for the
  identical `s`, over ℤ — not mod 3 or mod anything, not
  over ℚ with denominators cleared implicitly, not a
  consequence of the upstream equation chosen post hoc
  because it happens to imply `hW`. If the upstream
  statement is a membership/predicate rather than a raw
  equation, `hUp` is that predicate applied to `s` and the
  proof unfolds it by its defining equation, named in the
  discharge header; a predicate whose unfolding cannot be
  named does not pay the step.
- **Proof is identity, not constraint.** The proof must go
  through by ring normalisation from `hUp` alone
  (`linear_combination hUp`, or `ring_nf` at `hUp ⊢` then
  exact match), possibly after substituting the §2.2
  coordinate relations. Equivalently: the two sides are the
  same polynomial identity. If the proof needs any fact
  about this particular `s` beyond `hUp` and the coordinate
  relations — a value or bound for `s.y`, `hcong`, a
  checksum, a disk/residue condition, case splits on sign
  or centre — it is not a model identity (§3, class C) and
  must not be landed under this name.
- **Universal in `y` when the RHS differs syntactically.**
  If the upstream RHS is a polynomial `g(s.y)` not
  syntactically `1 + 4*(s.y + … + s.y^15)`, the identity
  being claimed is `∀ y : ℤ, g(y) = 1 + 4*(y + … + y^15)`
  (coefficient-wise), and the proof must establish it as
  such (ring identity), not merely at the one value `s.y`.
  A pointwise equality at `s.y` obtained from knowing
  `s.y` (enumeration, residue, checksum) certifies an
  intersection point of two curves, not identity of models.

### 2.2 Coordinate-relation form (upstream `(yUp, W)` or shifted variables)

If the upstream point arrives as an independent pair
`(yUp, W)` or in shifted coordinates, the `(y, W)`-to-`s`
adapter (translation sheet §3) is still owed by name and
is not this lemma. Once the adapter has produced the actual
`s`, this step may take the form:

```lean
theorem t8_w_eq_of_upstream_model (s : CurvePoint 8)
    (W yUp : ℤ)
    (hWcoord : W = 2 * s.x + 1)
    (hycoord : yUp = s.y)
    (hUp : <upstream equation in W and yUp, verbatim>) :
    (2 * s.x + 1) ^ 2 =
      1 + 4 * (s.y + s.y ^ 2 + … + s.y ^ 15) := ...
```

(full fifteen terms as in §2.1; `…` here is only this
sheet's abbreviation, never the landed statement).
`hWcoord`/`hycoord` are the adapter's output for the
identical `s` — proved equalities, not definitions imposed
after the fact, and not `∃ x, W = 2*x + 1` for some `x`
unrelated to `s.x`. Affine relabellings are handled here
and only here: e.g. upstream `W = 2*xUp - 1` pays the step
only with a proved relation `xUp = s.x + 1` (so
`W = 2*s.x + 1`); upstream `W = 2*s.x - 1` with no such
relation is class C (§3), since it gives `s.x^2 - s.x =
f(s.y)`, a different model.

## 3. Classification of mismatches (decide before landing anything)

- **Class A — same identity, different syntax. Payable.**
  Expanded `(2*s.x+1)^2 = 4*s.x^2 + 4*s.x + 1`; factor `4`
  distributed over all fifteen terms; terms reordered;
  `∑`-form that unfolds definitionally to the fifteen
  terms; both sides scaled by a common nonzero constant
  with cancellation over ℤ named in the proof. Proof:
  `linear_combination` / ring normalisation from `hUp`
  alone. This is the expected case and the only routine
  one.
- **Class B — affine coordinate relabelling. Payable via
  §2.2.** Upstream variables differ from `(s.x, s.y)` by a
  proved affine relation (`W = 2*xUp - 1` with
  `xUp = s.x + 1`; `yUp = s.y + c` only if the resulting
  polynomial still ring-normalises to `1 + 4*f(s.y)`, which
  for `c ≠ 0` it generally will not — then it is class C).
  The relations are hypotheses with named sources, and the
  composed proof is still pure algebra.
- **Class C — genuinely different model. NOT payable as
  identity; stop and escalate.** Constant/coefficient pairs
  other than `(1, 4)`: `W^2 = 4*f(y)` (missing `+1`),
  `W^2 = 1 + f(y)` (missing factor `4`), `4` distributed
  over only some terms, `W = 2x - 1` in the same `x`,
  degree ≠ 15 or missing/extra terms in `f`, sign flips.
  These do not imply `hW` as identities: e.g.
  `W^2 = c + k*f(y)` together with `hW` forces
  `(k - 4)*f(y) = 1 - c`, an extra constraint on the point,
  not a translation. Landing `t8_w_eq_of_upstream_model`
  in this case would require smuggling that constraint
  from somewhere — `hcong`, checksum, enumeration of `y`,
  disk data — which is circular or unbacked (translation
  sheet §3). The correct outcomes are only: (i) the
  upstream definition is corrected upstream, by name, and
  `hUp` re-derived; or (ii) main records that the upstream
  curve is a different curve and the endgame argument is
  reworked against it — a main/Jason-level decision, not a
  lemma. A dispatch that quietly proves class C under this
  name, or restates `t8_heq_of_w_eq` to match class C, is a
  defect.
- **Class D — division / root / rational forms. Payable
  only with named clearing steps.** `(W^2 - 1)/4 = f(y)`
  with `Int.ediv`, `x := (W - 1)/2`, equations over ℚ, or
  `W = ±√(1 + 4*f(y))`: ℤ division truncates and roots
  lose the sign/centre, so these pay the step only after a
  named oddness/existence adapter (`∃ x, W = 2*x + 1`
  producing the actual `s`, translation sheet §3) and, for
  ℚ, a named clearing-denominators step landing back at
  the full ℤ equation. The division/root form itself is
  never `hUp` in §2.1 with the clearing left implicit.

## 4. Rejected variants (each is a defect, not a shortcut)

- Restating `t8_heq_of_w_eq` (or the producer's `heq`) to
  match the upstream shape, in any class: the pinned model
  is fixed; reconciliation happens here, upstream of it.
- Proving the implication using `T8Checksum`,
  `T8CentreMatches`, `T8NotInfinity`, `hcong`, `heq`
  itself, slice/disk membership, or a known value/residue
  of `s.y`: circular or intersection-not-identity
  (§2.1, §3 class C). `hUp`'s only source is the actual
  point's upstream curve membership, named at the
  application site; unnameable provenance is smuggled,
  exactly as for `hW`/`heq`.
- A converse-only or unnamed form: an `Iff` whose forward
  direction is not cited by name as the `hW` source, or
  the identity inlined into the coverage proof, does not
  pay the step. (Equivalence with both sides verbatim and
  forward direction cited is acceptable, as in translation
  sheet §2; a main-recorded alias for the lemma name is
  acceptable in the discharge header, the statement is not
  negotiable modulo that alias.)
- Quantifier strengthening: `∀ s, UpstreamModel s →
  T8Slice s`, a partition of `CurvePoint 8`, or a claim
  that every upstream point arises from an `s`. This lemma
  is the single implication for the given `s` (plus, in
  §2.2, the adapter's coordinate equalities for that `s`).
- Mod-`m` identity for any `m` (in particular mod 3, where
  several class-C shapes become indistinguishable): the
  identity is over ℤ at full strength or it is not paid.

## 5. Acceptance

The step is paid when all of the following hold in the
landed, main-checked discharge; a dispatch claiming the
`hW` source before then is a defect:

1. **Mismatch classified.** The discharge header states
   which class (§3 A/B/D; C means stop, §3) the upstream
   shape fell in, quotes the upstream equation verbatim,
   and names its source (upstream definition / membership
   result for the actual point). If there was no mismatch,
   the header says so and no lemma was landed.
2. **Lemma present, statement exact.**
   `t8_w_eq_of_upstream_model` (recorded alias, or cited
   forward direction of a verbatim equivalence) exists with
   the §2.1 or §2.2 statement: hypothesis the verbatim
   upstream equation (plus adapter coordinate equalities in
   §2.2), conclusion syntactically the `hW` of
   `t8_heq_of_w_eq`, over ℤ, for `s : CurvePoint 8`.
3. **Proof is pure identity.** Ring normalisation /
   `linear_combination` from `hUp` (and §2.2 relations)
   alone; universal-in-`y` if the RHS differed
   syntactically; no `hcong`, checksum, residue, value of
   `s.y`, sign/centre case split, division, or roots beyond
   the named class-D clearing steps.
4. **Actually applied in the named chain.** Coverage
   produces `hW` by applying this lemma to the actual
   point's `hUp`, feeds it to `t8_heq_of_w_eq`, and feeds
   that `heq` to `t8_endgame_mem_slice`, all for the
   identical `s` that `hcong` is about. An identity lemma
   that exists but is bypassed, with `hW` obtained some
   other unnamed way, does not pay the step. Together with
   the `hcong` and `hUp` sources this completes the
   translation sheet §4.3 source-naming.
5. **No strengthening, check discipline.** Nothing beyond
   the single implication for the given `s`; `hcong`
   (`% 12 = 0`) untouched, neither hypothesis nor
   conclusion. Lands only with main's serialized Lean
   check, axioms clean (no `sorryAx`, no new axioms), in
   the same check as the `t8_heq_of_w_eq` application it
   feeds. This sheet runs no check and claims none.

## 6. Ceilings

- This is a pure-algebra identity step between two
  equations. It does not prove the actual endgame point
  satisfies the upstream equation, does not construct `s`
  from an upstream `(y, W)` pair (the adapter is separate),
  and does not certify the upstream definition is the
  intended curve beyond the equation identity proved.
- In class C it proves nothing at all: a genuinely
  different upstream model is not reconciled by this sheet,
  and the gap it reveals (wrong upstream definition, or
  endgame argued against the wrong curve) remains open
  until main corrects upstream or reworks the argument.
  This step must never be used to paper over that gap.
- It supplies only `hW`'s provenance. It does not prove
  `hcong`, the coverage case analysis, slice membership by
  itself, or any exclusion: `DiskSpec` fields,
  `T8Checksum`/disjointness, and the Coleman/gate machinery
  downstream are untouched, and C2/C3 remain undischarged
  by this step alone.
- Nothing here speaks off-slice or about the ramified /
  `y ≡ 1` disks; the identity holds for every `s` but is
  only owed, and only cited, at the endgame slice boundary.
- No percentage movement. H2 remains OPEN.

Friction footer:
Trouble: a shape mismatch at the `W` boundary invites the
two silent repairs — restate `t8_heq_of_w_eq` to match
upstream, or prove the "identity" using whatever extra fact
about the point is at hand (`hcong`, checksum, known `y`) —
and both elaborate fine while changing the model or
smuggling the constraint `(k - 4)*f(y) = 1 - c` that a
class-C shape secretly needs, surfacing only as an unbacked
`heq` at discharge. Rule: mismatch is classified first
(A syntax / B affine relabelling / D division-rational with
named clearing — payable by `t8_w_eq_of_upstream_model`,
verbatim `hUp` to syntactic `hW`, pure ring identity for
the identical `s`; C genuinely different model — stop,
escalate, never prove under this name); the pinned lemma
and polynomial are never restated to match upstream.
Measure: class and verbatim upstream equation named in the
discharge header; chain `hUp → t8_w_eq_of_upstream_model →
t8_heq_of_w_eq → t8_endgame_mem_slice` cited by name for
the identical `s`; proof from `hUp` (+ adapter relations)
alone, universal in `y`; zero `sorry`/new axioms in the
same serialized check; no mod-`m`, division, or
point-specific hypothesis in the statement.
