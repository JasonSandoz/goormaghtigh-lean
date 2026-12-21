# swarm95 replacement — t8 slice consumers/producers audit (Shape A gate)

Light audit only: no Lean/git/heavy/GHA dispatch/downloads run here.
Scope: this file only. Input:
`drafts/swarm95_t8_slice_shape_decision.md` §3 (the audit gate) and
§2 (consumer impact), `drafts/swarm95_t8_slice_tie.md`. Question:
does any consumer/producer in `drafts/` treat the t8 slice as a
partition/coverage predicate over abstract `CurvePoint 8`, or
construct slice membership where the model equation is not already
in hand — either of which would break under **Shape A**
(`T8Slice s := s.y % 12 = 0 ∧ <model equation>`)? H2 OPEN; nothing
here is checked, discharges C2/C3, or moves a percentage.

## Verdict

**Gate PASSES on the drafts evidence: no partition/coverage
consumer and no equation-free slice producer exists in `drafts/`.**
Shape A is available; main may record it with the decision sheet's
§4 sentence verbatim, subject to the two mechanical notes in §3
below. Every slice consumer found is in implication form
(`∀ s, slice s → …`) over an abstract `slice` parameter, so
strengthening the t8 instantiation makes those hypotheses stronger,
never unprovable; the only construction obligations are the owed
endgame/coverage tie, where the point is by construction an actual
curve point and the equation is in hand. Caveat: this audit covers
`drafts/` only, per scope — if a landed (non-draft) file constructs
`T8Slice`/the t8 `slice` instantiation, main re-runs this gate
there before recording; the exact name `T8Slice` occurs in drafts
only in the tie and decision sheets themselves.

## 1. Consumers (all implication-form; verdict per item)

| Consumer (draft) | Form | Shape A verdict |
|---|---|---|
| `DiskSpec.centre_matches` / `not_infinity` / `param_dvd` (`theory_c2_disk.lean:127,131,136`; c2 spec §2.1; promotion pair §2.3) | `∀ s : CurvePoint t, slice s → …`, `slice` abstract parameter | SAFE — gains equation via `t8_slice_curve_eq_mod3`; `param_dvd` proof takes `.1` for `y % 12 = 0` |
| `SeriesShapeTail.value_id` / `tail_bound` (`theory_c2_disk.lean:186,196`; shape text; quotient-integrality; z3 consumer `htail`/`hvalue_id`/`hs : slice s`) | `∀ s, slice s → …`, abstract `slice` | SAFE — stronger hypothesis at t8 instantiation, statements unchanged |
| `param_dvd_on_slice`, `value_decomposition` projections (`theory_c2_disk.lean:208–246`) | take `(hs : slice s)` as hypothesis | SAFE — no unfolding of slice |
| `T8CentreMatches` / `T8NotInfinity` conjuncts (centrematches text §§2–3) | proved *from* slice: conjunct 1 `(s.y : ZMod 3) = 0`, conjunct 2 mod-3 equation | SAFE, indeed the beneficiary — conjunct 1 from `.1`, conjunct 2 from `t8_slice_curve_eq_mod3` by name |
| Congruence-only uses: `3 ∣ y`, `param_dvd` from `y ≡ 0 mod 12` (open-pins §3/§4; z3 lemma `hy3`) | consume `s.y % 12 = 0` content | MECHANICAL — project `.1` (or a named congruence projection) instead of using `hs` directly; no proof-content change |
| `T8Checksum` exhaustiveness / slice-disjointness (centrematches §2; disk ratification) | quantifies over mod-3 residues / omitted disks, not over `CurvePoint 8` membership in the slice | SAFE — not a partition of abstract points into slice vs complement; untouched by Shape A |
| C1-slice `value_id` / `vanishes` (`theory_c1_coleman.lean:81,90`; c1 field design) | `∀ s, slice s → …` over its own abstract `slice` (different predicate/carrier) | SAFE — implication-form; if the t8 slice is ever instantiated there, same stronger-hypothesis argument |

No consumer of the form `∀ s : CurvePoint 8, slice s ∨ …`,
`¬ slice s → …`, or "every point lands in the slice or a
complementary disk" was found anywhere in `drafts/` (searched
`slice s ∨`, `¬ slice`, partition/coverage/exhaust phrasings in the
swarm95 t8/c2 sheets and theory drafts). Coverage language in the
drafts (disk ratification, centrematches §2, promotion pair item 5)
is about the *disk enumeration* covering slice points' residues via
the `#C8(F3) = 6` checksum plus disjointness — a statement proved
from slice membership, not a requirement that off-curve abstract
points be slice members.

## 2. Producers (construction of slice membership)

| Producer candidate (draft) | Equation in hand? | Shape A verdict |
|---|---|---|
| Exact `T8Slice` construction | — | NONE EXISTS in drafts: the name occurs only in `swarm95_t8_slice_tie.md` (proposed def + tie lemmas) and the decision sheet. No proof term constructs it |
| Concrete t8 `slice := …` instantiation | — | NONE EXISTS in drafts: every use keeps `slice` an abstract parameter (`DiskSpec 8 3 T8Disk slice t8DiskOf …` with `slice` uninstantiated); open-pins pins `param`/`Disk` but no slice definition. The Shape A definition *is* the first instantiation, so nothing prior breaks |
| Endgame coverage obligation: "`slice` is the actual endgame slice the consumer needs excluded, coverage argued not assumed; slice points tied to actual curve points" (promotion pair item 5; c2 spec anti-vacuity clause) | Yes — the endgame point is an actual rational/curve point; the tie is already owed "by name" | SAFE with duty noted (§3): whoever lands the coverage argument must supply the equation conjunct at that boundary (via the W-coordinate translation if the point arrives in W form, per tie sheet §4) — Shape A makes that existing debt explicit in the type, it does not create it |
| `t8DiskOf` total function incl. off-slice value `x ≡ 1 mod 3 ↦ knownY0WNegOne` (centrematches §1; disk ratification item 3; open-pins §3) | n/a — assigns a disk to every abstract `CurvePoint 8`, constructs no slice membership | SAFE — totality of `diskOf` is not a slice partition; off-slice branch remains irrelevant via `centre_matches`, exactly as already required |
| Known-point / nonemptiness witnesses for the slice | — | NONE FOUND in the swarm95 t8/c2 sheets or `theory_c2_disk.lean` (no `Nonempty`/`∃ … slice` construction); if main later adds one at a known curve point, the equation is in hand there by definition |
| Anti-vacuity bans: `slice = fun _ => False`, empty slice (c2 spec; promotion pair) | n/a | SAFE — Shape A slice is inhabited by actual slice curve points (e.g. the known pair), so strengthening does not collapse it to the banned empty case; main should not let the equation conjunct be misread as licence for a vacuous slice |

## 3. Mechanical notes for main at landing

1. **Projection churn, same serialized check:** any concrete t8
   proof that unfolded the congruence-only slice (`param_dvd`,
   centre conjunct 1, `3 ∣ y` steps) now projects `.1` first.
   Abstract-parameter consumers need no edit. This is the decision
   sheet §2 re-check; it is mandatory but content-free.
2. **Producer duty is named, not new:** the one place Shape A adds
   a proof obligation is the owed endgame coverage argument, which
   must now *construct* `T8Slice s` — congruence plus equation —
   for the actual endgame point. Both conjuncts are already owed
   there (congruence from the slice pin, equation from the
   slice-to-curve tie); Shape A only forces them to be supplied
   together, once, at that boundary instead of threaded per
   consumer. If that boundary turns out to quantify over abstract
   `CurvePoint 8` with no equation available — contrary to every
   draft formulation found here — the decision sheet §3 fallback
   (restrict quantification to on-curve points, else Shape B with
   its interface amendment) applies, and A must not be recorded.

## 4. Ceilings

- Drafts-only audit: landed Lean sources outside `drafts/` were out
  of scope and unchecked here; the gate verdict is conditional on
  main confirming no non-draft producer/partition consumer exists.
- This audit does not land the `T8Slice` definition, tie lemmas,
  projection churn, or coverage argument, and does not discharge
  C2/C3 or prove `T8Checksum`/disjointness.
- No percentage movement. H2 remains OPEN.

Friction footer:
Trouble: the slice is mostly an abstract parameter in drafts, so
"consumers of T8Slice" barely exist under that name; the breakage
risk hides in implication-form consumers (safe), the total
`diskOf` (safe, not a partition), and the one owed coverage
producer (equation already in hand) — conflating disk-enumeration
coverage with slice-as-partition would wrongly kill Shape A, while
missing a real equation-free producer would wrongly ratify it.
Rule: Shape A gate = search for `slice s ∨ …` / `¬ slice` /
construction sites, not for the word "coverage"; record A only
with zero partition consumers and zero equation-free producers,
and name the endgame producer duty in the landing. Measure:
decision §4 sentence recorded verbatim; `centre_matches`/
`not_infinity` cite `t8_slice_curve_eq_mod3`; congruence consumers
project `.1`; zero `sorry`/new axioms in the same serialized
check.
