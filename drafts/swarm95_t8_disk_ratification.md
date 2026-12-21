# swarm95 replacement — t8 Disk Option B slice-pair ratification brief for main

Light sheet only: no Lean/git/heavy/GHA dispatch/downloads run
here. Scope: this file only. H2 OPEN; nothing here discharges
C2/C3, proves `Shape`/`CentreMatches`/`NotInfinity`, or moves a
percentage. Inputs read: `drafts/swarm95_t8_open_pins.md` §3
(Option A full 6-disk vs Option B slice pair, priced; B
recommended) and `drafts/swarm95_t8_z3_consumer_lemma.md`
(consumer already parametrised over the slice pair
`T8Disk.knownY0W1` / `T8Disk.knownY0WNegOne`, `coeffs = [0,±1]`,
`param = y`, renegotiated `∃ K : ℤ_[3]` relative tail clause).
Purpose: give main the exact sentence to record, the exact spec
wording amendment it entails, and the acceptance gate — so the
ratification is one recorded decision, not a silent drift from
spec §3's literal "actual residue-disk enumeration" wording
(open-pins §3).

## 1. Exact sentence for main to record (verbatim, or amend in place)

Record in the discharge header and in the governing spec
(`drafts/swarm95_c2_discharge_spec.md`, §3 — see §2 below),
one live wording in both places, dated, attributed to main:

> Ratified (main, <date>): for the t8 instance (`p = 3`,
> `prec = 10`, `truncLen = 2`, `tailExp = 2`,
> `gateKind = alpha0Unit`), `Disk` is the slice-relevant
> enumeration `T8Disk` with exactly two constructors,
> `knownY0W1` (centre `(0,0)`, `coeffs = [0, 1]`) and
> `knownY0WNegOne` (centre `(0,-1)`, `coeffs = [0, -1]`),
> i.e. the `known_y0_W1` / `known_y0_W-1` pair of the open-pins
> sheet; coverage of the full residue enumeration is carried
> not by the type but by the `#C8(F3) = 6` checksum (5 affine
> disks `(0,0), (0,2), (1,0), (1,2), (2,1)` plus infinity)
> together with slice-disjointness of the other four disks,
> both proved inside the concrete `CentreMatches` definition,
> and `NotInfinity` is the concrete proposition that the
> assigned disk is one of this known pair under that
> enumeration — not `True`, not vacuous-by-type.

Notes on the sentence, each load-bearing:

- Constructor spellings are the z3-consumer sheet's
  (`knownY0W1`, `knownY0WNegOne`), since that sheet's
  `t8_z3_consumer` / `t8_tail_bound_z3` statements already
  case on them; the open-pins spellings (`known_y0_W1`,
  `known_y0_W-1`) are named as aliases in the sentence so no
  later sheet treats them as different disks. If main prefers
  the open-pins spellings in Lean, amend the sentence and the
  z3 sheet together — one spelling live, recorded either way.
- The sentence ratifies the *type*, not the coverage proof:
  `#C8(F3) = 6` and slice-disjointness are still owed as
  content of `CentreMatches` (open-pins §3, Option B cost).
  Recording the sentence without those definition texts
  leaves `Disk` main-owed exactly as before; it only removes
  the Option A/B ambiguity.
- Scope is the t8 instance only. The sentence does not
  ratify slice-pair `Disk` for any other curve/`t`; each
  instance re-prices full-vs-slice against its own landed
  data (a curve whose slice meets a ramified or `y ≢ 0` disk
  may not have B available at this price).

## 2. Spec wording amendment entailed (exact replacement text)

In `drafts/swarm95_c2_discharge_spec.md` §3, the literal
requirement (as quoted in open-pins §3) "`Disk` the actual
residue-disk enumeration with `#C(F_p)` checksum" is amended
for slice instances to read:

> `Disk` is either (A) the actual residue-disk enumeration
> with `#C(F_p)` checksum, or (B) — only where main has
> ratified it in writing for that instance, pre-dispatch —
> the slice-relevant sub-enumeration, provided the discharge
> carries (i) the `#C(F_p)` checksum for the full
> enumeration, (ii) a proof, inside the concrete
> `CentreMatches` definition, that every slice point's
> residue disk is in the sub-enumeration (equivalently,
> slice-disjointness of every omitted disk), and (iii) a
> concrete `NotInfinity` proposition stating the assigned
> disk is one of the enumerated slice disks under the full
> enumeration. Under (B), every structure field quantifying
> over `Disk` (`coeffs_length`, `param`, `tail`) must have
> landed, sourced data at every constructor; filling omitted
> or slice constructors with arbitrary data to satisfy a
> quantifier is the vacuity this section forbids, under
> either option.

Amendment discipline:

- The amendment is additive (A remains available and is the
  default); it does not retroactively ratify any existing
  slice-typed artefact. t8 becomes compliant only when §1's
  sentence is recorded *and* §3's acceptance items land.
- `theory_c2_disk.lean`'s "affine disks plus infinity,
  distinguished" comment (open-pins §3) must be annotated at
  the same time to point at amended §3 (A)/(B), so the
  structure file does not keep asserting the unamended
  reading. Annotation only — no structure change is entailed
  by Option B, since `coeffs`/`param`/`tail` totality over a
  2-constructor `Disk` is exactly what landed t8 data
  supplies.
- If main instead chooses Option A for t8, this brief is
  void: record that choice, and the priced artefacts of
  open-pins §3 Option A (sourced `coeffs`/`param`/`tail` at
  the `y≡1` pair, ramified `y≡2` disk, and infinity, or a
  structure amendment making `coeffs` slice-scoped) become
  the dispatch preconditions. Do not dispatch A-shaped
  fields with B-shaped data or vice versa.

## 3. Acceptance (all owed before a t8 discharge dispatch consumes Option B)

1. §1 sentence recorded verbatim-or-amended in discharge
   header + spec §3, dated, main-attributed; §2 amendment
   applied to spec §3 and annotated in `theory_c2_disk.lean`.
   One live wording; superseded wording struck, not left
   parallel.
2. `Disk` inductive definition text as it will appear in the
   discharge file: exactly the two constructors of §1, no
   extra constructor (in particular no infinity constructor
   smuggled back in — that reopens Option A's price), no
   `deriving`-hidden content relied on by consumers.
3. `diskOf` definition text, total on abstract
   `CurvePoint 8`, including its off-slice values by name
   (e.g. `x ≡ 1 mod 3`, which no slice point attains):
   the off-slice branch must be shown irrelevant via
   `CentreMatches`, not left as a silent default
   (open-pins §3). On-slice assignment is by `x mod 3`
   (`x ≡ 0 ↦ knownY0W1`, `x ≡ 2 ↦ knownY0WNegOne`, matching
   centres `(0,0)` / `(0,-1)`).
4. `CentreMatches` definition text carrying the coverage
   argument: slice point ⇒ `y ≡ 0 mod 3`; curve equation
   mod 3 ⇒ `x ≡ 0 or 2`; assigned centre matches; and the
   `#C8(F3) = 6` checksum with the other four disks
   (`(1,0)`, `(1,2)`, `(2,1)`, infinity) named as
   slice-disjoint. A `CentreMatches` that merely restates
   `diskOf s = knownY0W1 ∨ diskOf s = knownY0WNegOne`
   (true by type under B) fails this item — that is the
   vacuity-by-type the ratification sentence excludes.
5. `NotInfinity` definition text: concrete proposition per
   §1/§2(iii), proved for slice points from the same
   checksum/disjointness content, not `True`, not discharged
   by constructor exhaustion alone.
6. Field-data audit over the 2 constructors, each with source
   named in the header: `coeffs = [0, 1]` / `[0, -1]`
   (`leadCoeffs*8`, exact; open-pins §2), `param d s =
   (s.y : ℤ)` on both (open-pins §4), `tail` with the
   renegotiated `∃ K : ℤ_[3]` relative clause
   `tail = ((y·3) : ℤ_[3])·K` — not `∃ K : ℤ`, not bare
   `9 ∣ tail` (z3-consumer sheet §§3–4, defect triggers
   there). `coeffs_length` at `truncLen = 2` then holds by
   the two exact list equalities, as the z3 consumer already
   assumes.
7. Consumer compatibility: `t8_z3_consumer` and
   `t8_tail_bound_z3` statements (z3 sheet §§3–4) elaborate
   against the ratified `T8Disk`/`diskOf` spellings
   unchanged in substance; any spelling repair recorded in
   the serialized check log per that sheet's §6, which
   remains the governing acceptance for the lemmas
   themselves (EXIT:0, `sorry` count 0, `#print axioms`
   clean, pruned imports, defect grep). This brief adds no
   second, weaker check.
8. Provenance/labels untouched by this ratification and
   still owed per open-pins §6: `Shape` text carrying the
   `tailExp = 2` / `prec = 10` ties, `Gate` text identifying
   `alpha0_hol_mod3 = 1` with `c1 = ±1`, `value_id` pin,
   Stage-1-vs-true-Ann label. Option B ratification
   discharges none of them; a dispatch citing this brief as
   covering them is a defect.

## 4. Ceilings (what Option B, even fully accepted, does not give)

- No coverage for free: B moves the `#C8(F3) = 6` checksum
  and slice-disjointness from the type into
  `CentreMatches`/`NotInfinity` proof obligations. Until
  item 4/5 texts exist and check, the slice pair is an
  enumeration of convenience, and any claim sentence must
  say so.
- No off-slice content: B says nothing about points in the
  `y≡1` pair, the ramified `y≡2` disk, or infinity, and
  must not be quoted as a residue-disk classification of
  `C8` — only as slice coverage, via item 4.
- No gate exclusion by itself: with `coeffs`/`param`/`tail`
  as in item 6, exclusion of `s.y ≠ 0` slice points still
  needs C1 vanishing at the same `value`/`alpha`, the
  `Gate` identification, and the z3 consumer lemma checked
  (z3 sheet §3 notes); `tailExp = 2` / `9 ∣ tail` alone
  does not exclude `v3(y) ≥ 2` points (open-pins §1
  ceiling) — the relative `ℤ_[3]` clause is the load-bearing
  form, and B does not strengthen or weaken it.
- No precedent: ratifying B for t8 (slice meets only the
  known pair, both centres unramified with `param = y`,
  exact `[0,±1]` landed) does not price B for any other
  `t`; instances whose slice meets further disks, or lack
  exact lead coefficients at every slice constructor, fail
  §2(B)'s landed-data proviso and stay at Option A or
  main-owed.
- No percentage movement: this brief is a decision record
  template. H2 remains OPEN; C2/C3 remain undischarged
  until the discharge file with items 1–8 lands and checks
  serialized by main.

Friction footer:
Trouble: Option B is the only priced-feasible `Disk` for t8
(every field has landed data at the two known constructors,
and the z3 consumer already cases on exactly that pair), yet
it deviates from spec §3's literal wording — so the path of
least resistance is to let the 2-constructor type land
silently and quote the `#C8(F3) = 6` checksum as if the type
carried it, at which point `CentreMatches`/`NotInfinity`
collapse to vacuous-by-type and the coverage argument exists
nowhere. Rule: slice-pair `Disk` is usable only under a
dated main ratification sentence recorded in header + spec,
with the spec amended to the (A)/(B) wording above and the
checksum/disjointness content proved inside concrete
`CentreMatches`/`NotInfinity` texts; absent any one of
sentence, amendment, or definition texts, `Disk` is
reported main-owed, never "resolved by Option B". Measure:
zero t8 dispatches with a 2-constructor `Disk` and no
recorded ratification sentence; zero `CentreMatches`/
`NotInfinity` definitions dischargeable by constructor
exhaustion alone; one live spec §3 wording, with the
(A)/(B) amendment and t8 ratification cross-referenced.
