# swarm95 replacement — t8 `ℤ_[3]` consumer lemma + `9 ∣ tail` lemma: exact statements

Light sheet only: no Lean/git/heavy/GHA dispatch/downloads run
here. Scope: this file only. H2 OPEN; nothing here discharges
C2/C3, proves `Shape`, or moves a percentage. Input:
`drafts/swarm95_t8_quotient_integrality.md` §3, which refutes
`∃ K : ℤ` in the relative tail clause of `T8Shape`
(`drafts/swarm95_t8_shape_text.md` §2) and renegotiates it to

```lean
    ∧ (∀ s : CurvePoint 8, slice s →
        ∃ K : ℤ_[3],
          ((tail (diskOf s) s : ℤ) : ℤ_[3])
            = (((s.y : ℤ) : ℤ_[3]) * 3) * K)
```

with `coeffs`/`param` clauses, `prec = 10`, `truncLen = 2`,
`tailExp = 2`, and `T8ValueId` (an equality in `ℤ`) unchanged.
This sheet supplies exactly the two owed consumer-side lemmas
named in quotient-integrality §3 acceptance: (A) the gate
consumer over `ℤ_[3]` (`value s = 0` forces `s.y = 0`), and
(B) the `tail_bound` derivation at `tailExp = 2`
(`9 ∣ tail` in `ℤ`, in the structure field's existential
form). Statements are given self-contained, parametrised over
the instance data, so they do not presuppose that the
renegotiated `T8Shape` text has landed; when it has, the
hypotheses below are its projections verbatim. Spellings
`CurvePoint`, `evalCoeffs`, `T8Disk` are those of
`drafts/theory_c2_disk.lean` / shape text §2. Every Mathlib
name below is a candidate to verify at the serialized check,
not asserted here (no Mathlib checkout was consulted in this
slot; repo grep shows no existing `PadicInt`/`ℤ_[` use).

## 1. Minimal import candidates (never wholesale)

```lean
import Mathlib.NumberTheory.Padics.PadicIntegers
-- ℤ_[p] notation/type, ring structure, toZModPow (candidate)
import Mathlib.Data.ZMod.Basic
-- ZMod (3^2) cast-vanishing ↔ dvd; only if not already
-- transitive through PadicIntegers — drop if check passes
-- without it
import Mathlib.Tactic.Ring
-- ring / push_cast normalisation of the cast identities
import Mathlib.Tactic.NormNum
-- numerals; Fact (Nat.Prime 3) instance below
```

Candidates only, in preference order; the acceptance check
(§5) prunes to the smallest subset that elaborates and
records the surviving list. `import Mathlib` wholesale is
forbidden. Both lemmas need the primality instance in scope
wherever domain/char-zero facts about `ℤ_[3]` are used:

```lean
haveI : Fact (Nat.Prime 3) := ⟨by norm_num⟩
```

(candidate spelling; if `norm_num` does not close
`Nat.Prime 3` under the pruned imports, the fallback is
`Mathlib.Tactic.NormNum.Prime` — already used elsewhere in
repo — or an explicit `by decide`-free primality term
recorded at the check; do not silently widen imports).

## 2. Lemma A0 (unit factor): `±1 + 3K ≠ 0` in `ℤ_[3]`

```lean
/-- The gate factor is a unit of `ℤ_[3]`, in the only form
    the consumer consumes: it is nonzero.  `ε` is the lead
    coefficient `c1 = ±1` on the assigned known disk. -/
theorem t8_z3_unit_factor_ne_zero
    (ε : ℤ) (hε : ε = 1 ∨ ε = -1) (K : ℤ_[3]) :
    ((ε : ℤ) : ℤ_[3]) + 3 * K ≠ 0 := by
  sorry -- proof sketch §4; statement is the deliverable
```

Equivalent `IsUnit (((ε : ℤ) : ℤ_[3]) + 3 * K)` form is
acceptable only if it is proved from the same mod-3
reduction and A0 is derived from it in one step; the
nonvanishing form above is the pinned consumer interface,
so no consumer ever needs the unit group.

## 3. Lemma A (consumer): vanishing forces `s.y = 0`

Core arithmetic, data-free (this is the whole gate step;
everything else is projection/case work):

```lean
/-- Core `ℤ_[3]` gate arithmetic.  `v` is the C1-consumed
    integer value, `y` the slice parameter cast to `ℤ`,
    `ε = c1 = ±1`, `K : ℤ_[3]` the renegotiated relative
    tail quotient.  Cancellation of `ε + 3K` happens in
    `ℤ_[3]` only — never in `ℤ` or `ℚ`. -/
theorem t8_z3_gate_core
    (v y ε : ℤ) (hε : ε = 1 ∨ ε = -1) (K : ℤ_[3])
    (hvalue : ((v : ℤ) : ℤ_[3])
      = ((y : ℤ) : ℤ_[3]) * (((ε : ℤ) : ℤ_[3]) + 3 * K))
    (hv : v = 0) :
    y = 0 := by
  sorry -- proof sketch §4
```

Full consumer, hypotheses spelled as the renegotiated
`T8Shape` projections plus `T8ValueId` plus C1 vanishing
(shape text §§2–3, quotient-integrality §3):

```lean
/-- t8 consumer over `ℤ_[3]`: on the slice, the renegotiated
    relative tail clause (`K : ℤ_[3]`, not `K : ℤ`), the
    exact lead coefficients `[0, ±1]`, `param = y`, and
    `T8ValueId`, together with C1 vanishing `value s = 0`,
    force `s.y = 0`.  Excludes no point by itself: C1
    vanishing at this same `value`/`alpha`, C3 centre
    match, and the gate identification are separate debts. -/
theorem t8_z3_consumer
    (slice : CurvePoint 8 → Prop)
    (diskOf : CurvePoint 8 → T8Disk)
    (param : T8Disk → CurvePoint 8 → ℤ)
    (coeffs : T8Disk → List ℤ)
    (tail : T8Disk → CurvePoint 8 → ℤ)
    (value : CurvePoint 8 → ℤ)
    (hcoeffsW1 : coeffs T8Disk.knownY0W1 = [0, 1])
    (hcoeffsWNegOne : coeffs T8Disk.knownY0WNegOne = [0, -1])
    (hparam : ∀ (d : T8Disk) (s : CurvePoint 8),
        param d s = (s.y : ℤ))
    (htail : ∀ s : CurvePoint 8, slice s →
        ∃ K : ℤ_[3],
          ((tail (diskOf s) s : ℤ) : ℤ_[3])
            = (((s.y : ℤ) : ℤ_[3]) * 3) * K)
    (hvalue_id : ∀ s : CurvePoint 8, slice s →
        value s
          = evalCoeffs (coeffs (diskOf s)) (param (diskOf s) s)
            + tail (diskOf s) s)
    (s : CurvePoint 8) (hs : slice s)
    (hvanish : value s = 0) :
    s.y = 0 := by
  sorry -- proof sketch §4
```

Notes on the statement, each load-bearing:

- `htail` is quotient-integrality §3 verbatim, including
  both casts `((tail … : ℤ) : ℤ_[3])` and
  `(((s.y : ℤ) : ℤ_[3]) * 3)`. Reintroducing `∃ K : ℤ`,
  weakening to `tail = 3 * K`, or to bare `9 ∣ tail` voids
  this lemma's use (pre-registered defect triggers,
  quotient-integrality §3).
- The `coeffs` length clause of `T8Shape`
  (`∀ d, (coeffs d).length = 2`) is *not* a hypothesis
  here: the two exact list equalities already fix the
  truncation on both constructors, and the consumer must
  not consume more of `Shape` than it needs. If main
  prefers hypotheses as `T8Shape …` projections once the
  renegotiated definition lands, that is a restatement
  with identical content, recorded as such — not a new
  lemma.
- Conclusion is `s.y = 0` in `ℕ` (the `CurvePoint.y`
  field), reached via `(s.y : ℤ) = 0`; no statement about
  `s.x`, off-slice points, or disk coverage is made.

## 4. Lemma B (`9 ∣ tail`): `tail_bound` at `tailExp = 2`

Bridge lemma, stated and proved in the discharge, never
assumed (quotient-integrality §3):

```lean
/-- An integer divisible by `9` in `ℤ_[3]` is divisible by
    `9` in `ℤ`.  This is the only place the `ℤ_[3]`
    quotient is brought back to `ℤ`, and it is legitimate
    precisely because `9 = 3^2` is a power of the prime:
    no prime-to-3 divisibility is claimed or needed. -/
theorem int_dvd_nine_of_padicInt_dvd
    (n : ℤ) (h : ∃ K : ℤ_[3], ((n : ℤ) : ℤ_[3]) = 9 * K) :
    9 ∣ n := by
  sorry -- proof sketch §5
```

Consumer form, matching the `SeriesShapeTail.tail_bound`
field spelling at `p = 3`, `tailExp = 2`
(`drafts/theory_c2_disk.lean`:
`∃ K : ℤ, tail (diskOf s) s = (p : ℤ) ^ tailExp * K`):

```lean
/-- `tail_bound` derivation for t8 from the renegotiated
    relative clause plus `3 ∣ y` on the slice (C3
    `param_dvd` composed with the `param` clause, from
    slice `y ≡ 0 (mod 12)`; supplied here as `hy3`, whose
    provenance the discharge header names).  Derived, not
    assumed; strictly weaker than `htail` and never a
    substitute for it in the gate (shape text §2). -/
theorem t8_tail_bound_z3
    (slice : CurvePoint 8 → Prop)
    (diskOf : CurvePoint 8 → T8Disk)
    (tail : T8Disk → CurvePoint 8 → ℤ)
    (htail : ∀ s : CurvePoint 8, slice s →
        ∃ K : ℤ_[3],
          ((tail (diskOf s) s : ℤ) : ℤ_[3])
            = (((s.y : ℤ) : ℤ_[3]) * 3) * K)
    (s : CurvePoint 8) (hs : slice s)
    (hy3 : (3 : ℤ) ∣ (s.y : ℤ)) :
    ∃ K' : ℤ, tail (diskOf s) s = (3 : ℤ) ^ 2 * K' := by
  sorry -- proof sketch §5
```

`hy3` is a hypothesis, not derived here, because its
source (slice congruence / C3 `param_dvd`) belongs to the
`DiskSpec` text still owed (shape text §4); the discharge
must name which source supplies it. At `s.y = 0` both
lemmas still hold (`htail` then forces
`((tail … : ℤ) : ℤ_[3]) = 0`, consistent with `c0 = 0`).

## 5. Proof sketches (for the serialized check; none run here)

A0. Reduce mod 3. Candidate route: apply the ring hom
`PadicInt.toZModPow 1 : ℤ_[3] →+* ZMod (3 ^ 1)`
(candidate name/spelling — verify at check; alternatives
to try in order: a `PadicInt.toZMod`-style map if that is
the pinned spelling, or `PadicInt.ker_toZModPow`-style
characterisation). Under it, `3 * K ↦ 0` and
`((ε : ℤ) : ℤ_[3]) ↦ (ε : ZMod 3) = ±1 ≠ 0` by `hε` case
split + `decide`/`norm_num` on `ZMod 3`. If
`ε + 3K = 0` in `ℤ_[3]`, its image is `0`, contradiction.
Fallback if no reduction hom is available under pruned
imports: valuation route (`PadicInt.valuation` /
`PadicInt.norm` candidates: `v₃(ε) = 0 < v₃(3K)`, so
`v₃(ε + 3K) = 0`, in particular nonzero) — heavier; only
if the hom route fails, and the failure is recorded.

A-core. `hv` cast to `ℤ_[3]` gives
`((y : ℤ) : ℤ_[3]) * (ε + 3K) = 0`. `ℤ_[3]` is a domain
(candidate: instance under `Fact (Nat.Prime 3)`, consumed
via `mul_eq_zero`); A0 kills the second factor, so
`((y : ℤ) : ℤ_[3]) = 0`. Injectivity of `ℤ → ℤ_[3]`
(candidate: `CharZero ℤ_[3]` instance under the same
`Fact`, consumed via `Int.cast_injective` /
`Int.cast_eq_zero` spellings — verify) gives `y = 0`.
No step cancels anything in `ℤ`/`ℚ`; `K` never leaves
`ℤ_[3]`.

A-full. Obtain `⟨K, hK⟩ := htail s hs`. Case on
`diskOf s`: on `knownY0W1`, `hvalue_id`, `hcoeffsW1`,
`hparam` give `value s = (s.y : ℤ) + tail (diskOf s) s`
in `ℤ` (`evalCoeffs [0, 1] u = u` by `simp [evalCoeffs]`
/ `ring`); on `knownY0WNegOne`,
`value s = -(s.y : ℤ) + tail (diskOf s) s`. Cast the
relevant identity to `ℤ_[3]`, rewrite with `hK`, and
normalise (`push_cast`, `ring_nf` candidates) to
`((value s : ℤ) : ℤ_[3]) = ((s.y : ℤ) : ℤ_[3]) * (±1 + 3K)`
with `ε = 1` resp. `ε = -1`. Apply A-core with
`v := value s`, `y := (s.y : ℤ)`; conclude
`(s.y : ℤ) = 0`, hence `s.y = 0` (`Int.ofNat_eq_zero` /
`Nat.cast_eq_zero` candidate). The two cases must share
the A-core application — duplicating the cancellation
per disk is a defect, since it is exactly where a
`ℤ`-cancellation could be smuggled into one branch.

B-bridge. Obtain `⟨K, hK⟩`. Apply
`PadicInt.toZModPow 2 : ℤ_[3] →+* ZMod (3 ^ 2)`
(candidate as in A0) to `hK`: LHS maps to `(n : ZMod 9)`
(candidate simp lemma: `toZModPow` of an integer cast is
the `ZMod` cast — name to verify, e.g. a
`toZModPow_intCast`-style lemma; if absent, prove the
one-line compatibility from the hom's definition at the
check and record it), RHS maps to `9 * (image of K) = 0`
in `ZMod 9`. So `(n : ZMod 9) = 0`, i.e. `9 ∣ n`
(candidate: `ZMod.intCast_zmod_eq_zero_iff_dvd` /
`Int.cast_zmod_eq_zero_iff_dvd` spelling — verify; the
`ZMod 9` vs `ZMod (3^2)` numeral normalisation is
`norm_num`'s job, recorded if it needs help). Fallback:
`ker_toZModPow`-style characterisation of
`{x : ℤ_[3] | toZModPow 2 x = 0} = (9)` composed with
the same cast compatibility. Valuation fallback as in
A0 only if both fail, failure recorded.

B-consumer. Obtain `⟨K, hK⟩ := htail s hs` and
`⟨y', hy'⟩ := hy3`. In `ℤ_[3]`:
`((tail … : ℤ) : ℤ_[3]) = (((s.y : ℤ) : ℤ_[3]) * 3) * K
= 9 * (((y' : ℤ) : ℤ_[3]) * K)` by casting `hy'`
(`(s.y : ℤ) = 3 * y'`) and `ring`. B-bridge gives
`9 ∣ tail (diskOf s) s`; destructuring the dvd and
rewriting `9 = (3 : ℤ) ^ 2` (`norm_num`/`ring`) yields
the field form `∃ K' : ℤ, tail … = (3 : ℤ) ^ 2 * K'`.
Note `K'` is obtained from B-bridge, not from `K`:
asserting `K' = y' * K` in `ℤ` would reintroduce the
refuted `K : ℤ` claim and is forbidden.

## 6. Acceptance (EXIT criteria; none discharged here)

All owed before any discharge dispatch consumes A or B;
this sheet supplies statements/sketches only:

- Main ratification of the renegotiated clause
  (quotient-integrality §3) recorded against shape text
  §2 in place, one live wording, is a precondition —
  A/B proved against an unratified clause are still
  useful but must be labelled as such.
- Serialized Lean check by main only, one target file
  containing A0, A-core, A-full, B-bridge, B-consumer
  with the statements above character-for-character in
  substance (any spelling repair — import names,
  `toZModPow` candidate, cast lemma names — recorded in
  the check log, statement content unchanged):
  **EXIT:0** required, with `sorry`/`admit` count 0 in
  the checked file (the `sorry`s above are placeholders
  in this draft, never in the checked artefact).
- `#print axioms` on `t8_z3_consumer` and
  `t8_tail_bound_z3`: only `propext`, `Classical.choice`,
  `Quot.sound` (or a subset); any other axiom, in
  particular any `sorryAx`, is EXIT-fail regardless of
  elaboration success.
- Import audit: surviving imports are a subset of §1's
  candidates (plus recorded fallback
  `Mathlib.Tactic.NormNum.Prime` if needed); no wholesale
  `import Mathlib`; pruned list recorded with the check.
- Defect grep on the checked file, all must be absent:
  `∃ K : ℤ,` in any relative-tail position,
  `tail = 3 * K` form, cancellation of `±1 + 3 * K`
  outside `ℤ_[3]`, and any `K' = y' * K`-in-`ℤ`
  identification. Presence of any one voids the
  discharge until re-ratified (quotient-integrality §3
  triggers, restated).
- Failure handling pre-registered: if `toZModPow` (or
  equivalent reduction hom) does not exist under that
  spelling at pin, the check log records the actual
  spelling found and §5 is amended to it — statements
  A0/A/B do not change. If no reduction hom is available
  under minimal imports at all, stop and report to main
  with the valuation-fallback cost; do not widen imports
  silently and do not restate A/B over `ℚ_[3]`/`ℚ` to
  make the proof easier (that changes the quotient ring
  and reopens quotient-integrality §2 gap 3).

Friction footer:
Trouble: the renegotiated clause typechecks with casts
that invite two silent slides — cancelling `±1 + 3K` as
if `K` were rational/integral (it is only a `ℤ_[3]` unit,
nonzero by mod-3 reduction), and reading the derived
`∃ K' : ℤ, tail = 3^2 * K'` back as `K' = y' * K` in `ℤ`,
which is the refuted `K : ℤ` clause returning through the
`tail_bound` door; both slides elaborate fine and would
only surface as an unprovable or vacuous discharge.
Rule: the consumer is stated in two layers (data-free
`ℤ_[3]` core + projection wrapper) so cancellation exists
in exactly one place, in `ℤ_[3]`, via A0; the `9 ∣ tail`
bridge is a named lemma proved by `toZModPow 2`, and its
output `K'` is never identified with `y' * K` outside
`ℤ_[3]`. Measure: zero checked files with `∃ K : ℤ` in
the relative clause or a `K' = y' * K` identification in
`ℤ`; one serialized EXIT:0 check with clean
`#print axioms` for both `t8_z3_consumer` and
`t8_tail_bound_z3` before either is consumed; import
list a recorded subset of the §1 candidates.
