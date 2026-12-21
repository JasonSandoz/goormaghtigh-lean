# swarm95 replacement — t8 CentreMatches / NotInfinity definition text

Light sheet only: no Lean/git/heavy/GHA dispatch/downloads run
here. Scope: this file only. H2 OPEN; nothing here is checked,
discharges C2/C3, or moves a percentage. Input:
`drafts/swarm95_t8_disk_ratification.md` acceptance items 3–5
(Option B slice pair; checksum and slice-disjointness carried
inside the concrete definitions, not by the 2-constructor type).
This sheet supplies the definition text those items demand, in
LTS shape: plain definitions, finite data, no string literals,
no new axiom, no hidden existential. Main still owes the
ratification sentence, the spec amendment, and the serialized
check; a dispatch consuming this text before those land is a
defect per the ratification brief §3.

## 0. Pins the text depends on (named, not assumed silently)

- Coordinate order is `(y, x)` throughout, matching the sourced
  enumeration `(y,x) ∈ {(0,0), (0,2), (1,0), (1,2), (2,1)}`
  (open-pins §3). The ratification sentence's centres `(0,0)` /
  `(0,-1)` are the same pair with the second coordinate written
  as the integer representative `x = -1`; mod 3 that is `x = 2`.
  One order, one representative convention, recorded here so no
  later sheet swaps them.
- Model: `x^2 + x = f(y)`, `f(y) = y + y^2 + ... + y^15`
  (branchA t8 pipeline §model; `W = 2x + 1`). The slice is
  `y % 12 = 0` together with the tie to an actual curve point;
  that tie is owed by name from the slice definition (pair plan
  §2.3.5). The definitions below therefore state the mod-3 curve
  equation as a conjunct to be proved from the slice tie, never
  as a hypothesis smuggled into `CurvePoint 8`, which carries no
  equation.
- `T8Disk` has exactly `knownY0W1` / `knownY0WNegOne`
  (ratification §1 spellings). `diskOf` is pinned in §1 below,
  including its off-slice value by name (acceptance item 3).

## 1. Pinned auxiliary data (as it will appear in the discharge file)

```lean
inductive T8Disk where
  | knownY0W1
  | knownY0WNegOne

/-- Assigned disk by `x mod 3`. Off-slice value named:
    `x % 3 = 1` (and any residue other than 0) maps to
    `knownY0WNegOne`. No slice point attains it; §2 excludes
    it by content, so the default is irrelevant, not silent. -/
def t8DiskOf (s : CurvePoint 8) : T8Disk :=
  if s.x % 3 = 0 then T8Disk.knownY0W1 else T8Disk.knownY0WNegOne

/-- Centre of each slice disk, as `(y, x)` residues mod 3.
    `knownY0WNegOne` centre is `x = -1`, i.e. `2` in `ZMod 3`;
    `2x + 1 = 1` resp. `-1` at the two centres. -/
def t8Centre : T8Disk → ZMod 3 × ZMod 3
  | T8Disk.knownY0W1 => (0, 0)
  | T8Disk.knownY0WNegOne => (0, 2)

/-- Full residue enumeration: five affine disks `(y, x)` plus
    infinity, the latter as `none`. This list is the checksum
    carrier; the slice type `T8Disk` does not carry it. -/
def t8FullResidueDisks : List (Option (ZMod 3 × ZMod 3)) :=
  [some (0, 0), some (0, 2), some (1, 0), some (1, 2),
   some (2, 1), none]

/-- The t8 model polynomial mod 3, written out in full so the
    checksum is a finite check on explicit data. -/
def t8FMod3 (y : ZMod 3) : ZMod 3 :=
  y + y^2 + y^3 + y^4 + y^5 + y^6 + y^7 + y^8 + y^9 + y^10
    + y^11 + y^12 + y^13 + y^14 + y^15

/-- Residue of an abstract point, `(y, x)` order. -/
def t8Residue (s : CurvePoint 8) : ZMod 3 × ZMod 3 :=
  ((s.y : ZMod 3), (s.x : ZMod 3))
```

## 2. The checksum and disjointness content (proved once, by finite check)

```lean
/-- `#C8(F3) = 6`: the full list has six distinct entries and
    exhausts the affine solutions of the model mod 3. -/
def T8Checksum : Prop :=
  t8FullResidueDisks.length = 6
    ∧ t8FullResidueDisks.Nodup
    ∧ ∀ y x : ZMod 3,
        (x^2 + x = t8FMod3 y ↔ some (y, x) ∈ t8FullResidueDisks)
```

Desk verification of the third conjunct (the serialized check
re-proves it, e.g. by `decide` over the nine `(y, x)` pairs or
by explicit case split; this sheet runs neither):

- `y = 0`: `t8FMod3 0 = 0`; `x^2 + x = 0` at `x = 0` (`0`) and
  `x = 2` (`4 + 2 = 6 = 0`), not at `x = 1` (`2`). Disks
  `(0,0)`, `(0,2)` — the known pair.
- `y = 1`: `t8FMod3 1 = 15 = 0` mod 3; same `x` solutions
  `0, 2`. Disks `(1,0)`, `(1,2)` — the `y ≡ 1` pair.
- `y = 2`: `t8FMod3 2 = 2` (alternating sum of fifteen `±1`
  terms, `= -1 = 2` mod 3); `x^2 + x = 2` only at `x = 1`
  (`x = 0` gives `0`, `x = 2` gives `0`). Disk `(2,1)` — the
  ramified disk.
- Total: 5 affine disks, plus infinity `none`, is 6. No affine
  solution is omitted and none is listed twice; that is the
  whole content of `#C8(F3) = 6` at this instance.

Slice-disjointness is then a residue statement, not a type
statement: a point with `y ≡ 0 mod 3` has residue first
coordinate `0`, so its residue differs from `(1,0)`, `(1,2)`
(first coordinate `1`) and from `(2,1)` (first coordinate `2`),
and being an affine residue `some (y, x)` it differs from
`none`. §3 writes exactly that, per point, so the disjointness
is proved where it is consumed.

## 3. `CentreMatches` definition text

```lean
/-- Concrete `CentreMatches` for the t8 slice pair. Every
    conjunct is content: slice residue, curve equation mod 3,
    the forced `x` residues, centre agreement with the assigned
    disk, the `#C8(F3) = 6` checksum, and slice-disjointness of
    the four omitted disks. Nothing here follows from
    constructor exhaustion on `T8Disk`. -/
def T8CentreMatches (s : CurvePoint 8) : Prop :=
  (s.y : ZMod 3) = 0
    ∧ (s.x : ZMod 3)^2 + (s.x : ZMod 3) = t8FMod3 (s.y : ZMod 3)
    ∧ ((s.x : ZMod 3) = 0 ∨ (s.x : ZMod 3) = 2)
    ∧ t8Residue s = t8Centre (t8DiskOf s)
    ∧ T8Checksum
    ∧ t8Residue s ≠ (1, 0)
    ∧ t8Residue s ≠ (1, 2)
    ∧ t8Residue s ≠ (2, 1)
    ∧ some (t8Residue s) ≠ none
    ∧ some (t8Residue s) ∈ t8FullResidueDisks
```

Why each conjunct is there, and what proves it from the slice:

1. `(s.y : ZMod 3) = 0` — from slice `y % 12 = 0`, hence
   `3 ∣ y`. This is the carrying step: `y = 0 mod 3` is what
   forces the point into the known pair and out of the
   `y ≡ 1` pair and the ramified `y ≡ 2` disk.
2. Curve equation mod 3 — cast of the integer model equation
   `x^2 + x = y + ... + y^15` supplied by the slice-to-curve
   tie (§0). If the landed slice definition does not supply
   that tie by name, this conjunct is unprovable and the
   discharge stops there; weakening the definition to drop it
   is the vacuity defect, not a repair.
3. `(s.x : ZMod 3) = 0 ∨ (s.x : ZMod 3) = 2` — derived, and
   stated so consumers need not re-derive it: conjunct 1 gives
   `t8FMod3 (s.y : ZMod 3) = 0` (every term carries a factor
   `y`), so conjunct 2 reads `x^2 + x = x * (x + 1) = 0` in the
   field `ZMod 3`, hence `x = 0` or `x = -1 = 2`. The excluded
   residue `x = 1` is exactly the off-slice `t8DiskOf` default
   branch of §1, shown unattainable here rather than ignored.
4. `t8Residue s = t8Centre (t8DiskOf s)` — case split on
   conjunct 3: `x ≡ 0` gives `s.x % 3 = 0`, so
   `t8DiskOf s = knownY0W1` and residue `(0, 0)`; `x ≡ 2` gives
   `s.x % 3 = 2 ≠ 0`, so `t8DiskOf s = knownY0WNegOne` and
   residue `(0, 2)`, the `x = -1` centre. Centre agreement is
   thus proved from residues, not read off the type.
5. `T8Checksum` — §2, proved once by finite check and reused;
   it is a conjunct so that any consumer of `CentreMatches`
   sees the full-enumeration coverage the slice type omits.
6. The three `≠` conjuncts plus `some (t8Residue s) ≠ none` —
   slice-disjointness of `(1,0)`, `(1,2)`, `(2,1)`, and
   infinity, each from conjunct 1 (first coordinate `0`) or
   from the residue being affine. Named individually so no
   omitted disk is waved at collectively.
7. `some (t8Residue s) ∈ t8FullResidueDisks` — from conjunct 2
   via the checksum's exhaustiveness direction: the point's
   residue is one of the six enumerated disks, and by
   conjuncts 4 and 6 it is one of the two known ones. This is
   the coverage sentence Option B owes.

## 4. `NotInfinity` definition text

```lean
/-- Concrete `NotInfinity` for the t8 slice pair: the point's
    residue, under the full six-disk enumeration, is the affine
    centre of its assigned known disk — in particular not the
    infinity entry `none`, and not any omitted affine disk.
    Proved from the slice residues and the checksum; not
    `True`, and not constructor exhaustion on `T8Disk`, since
    the statement is about `t8Residue s` in the full list. -/
def T8NotInfinity (s : CurvePoint 8) : Prop :=
  (s.y : ZMod 3) = 0
    ∧ (s.x : ZMod 3)^2 + (s.x : ZMod 3) = t8FMod3 (s.y : ZMod 3)
    ∧ some (t8Residue s) ∈ t8FullResidueDisks
    ∧ some (t8Residue s) ≠ none
    ∧ some (t8Residue s) = some (t8Centre (t8DiskOf s))
    ∧ t8Residue s ≠ (1, 0)
    ∧ t8Residue s ≠ (1, 2)
    ∧ t8Residue s ≠ (2, 1)
    ∧ T8Checksum
```

Proof route from the slice, sharing §3's steps 1–4 and 6–7:
`y ≡ 0 mod 3` and the mod-3 equation force `x ≡ 0 or 2`, the
checksum places `some (t8Residue s)` in the full list, the
disjointness conjuncts exclude the three omitted affine disks,
`some _ ≠ none` excludes infinity by form, and centre agreement
identifies the surviving entry as the assigned known disk. A
proof that cases on `t8DiskOf s` alone and never touches
`t8Residue s`, the equation, or the checksum does not prove
this definition and must be rejected at review — that is the
vacuity-by-type failure the ratification sentence excludes,
restated as a reviewable property of the proof term's inputs.

Instantiation shape for the C3 pair, once main ratifies:
`DiskSpec 8 3 T8Disk slice t8DiskOf param T8CentreMatches
T8NotInfinity`, with `centre_matches` / `not_infinity` proved
by the routes above and `param_dvd` from `3 ∣ y` as already
pinned (open-pins §4). The two definitions deliberately repeat
the residue/equation/checksum conjuncts instead of one
referencing the other, so neither field's content depends on
the other's proof being present; if main prefers a shared
coverage predicate, that refactor must keep every conjunct
visible in both unfoldings.

## 5. Defect triggers and ceilings

- Dropping the equation conjunct, the checksum conjunct, or any
  named disjointness conjunct from either definition, or
  replacing either definition by a disjunction over `T8Disk`
  constructors, reopens vacuity-by-type: defect, per
  ratification acceptance items 4–5.
- Swapping coordinate order to `(x, y)` in any one of
  `t8Centre`, `t8FullResidueDisks`, `t8Residue` without swapping
  all three silently moves the known pair to `(0,0)`/`(2,0)`
  and breaks conjunct 4 against the sourced enumeration; the
  `(y, x)` pin in §0 is part of the text.
- The checksum is a statement about residues mod 3 only. It
  gives slice coverage of the known pair; it says nothing
  about `coeffs`/`param`/`tail` at omitted disks, nothing
  off-slice, and nothing about gate exclusion, which still
  needs C1 vanishing, the `Gate` identification, and the z3
  consumer checked (ratification §4 ceilings, unchanged).
- `T8Checksum`'s exhaustiveness direction quantifies over
  `ZMod 3` pairs; if the serialized check finds `decide`
  unavailable or too heavy at this shape, the fallback is the
  explicit nine-case split tabulated in §2, not a weaker
  checksum (length alone, without exhaustiveness, does not
  carry coverage).
- No percentage movement: this is definition text for main to
  ratify and check. H2 remains OPEN; C2/C3 remain
  undischarged until the discharge file lands and checks
  serialized by main.

Friction footer:
Trouble: under Option B the coverage argument has no home in
the type, so it either lives verbatim inside
`CentreMatches`/`NotInfinity` or it lives nowhere — and the
failure mode is quiet, since a vacuous pair of definitions
still elaborates, still fills the `DiskSpec` fields, and only
shows up when a consumer asks why the slice misses the other
four disks. Rule: t8 `CentreMatches`/`NotInfinity` are the
texts in §§3–4 or a main-recorded amendment of them, with the
`y = 0 mod 3` carrying step, the `x = 0 or 2` consequence, the
`#C8(F3) = 6` checksum, and each omitted disk named in a
disjointness conjunct; any discharge whose definitions omit a
conjunct, or whose proofs never use the residue/equation/
checksum inputs, is reported as vacuity-by-type, not as a
discharge. Measure: zero t8 `DiskSpec` terms whose
`CentreMatches`/`NotInfinity` unfold to constructor
disjunctions or `True`; every accepted proof of
`centre_matches`/`not_infinity` cites the slice residue, the
mod-3 equation, and `T8Checksum` by name.
