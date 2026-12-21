# swarm95 replacement — t8 concrete `Shape` / `value_id` definition text

Light sheet only: no Lean/git/heavy/GHA dispatch/downloads run
here. Scope: this file only. H2 OPEN; nothing here discharges
C2/C3, proves `Shape`, or moves a percentage. This supplies
the definition text owed at `drafts/swarm95_t8_open_pins.md`
§§1, 5 and collected item (i)/(iv) there: the concrete
`Shape` and `value_id` propositions for the t8 pair, carrying
the relative tail form, at the pinned numerals
`prec = 10`, `truncLen = 2`, `tailExp = 2`. Structure
spellings are those of `drafts/theory_c2_disk.lean`
(`SeriesShapeTail`, `evalCoeffs`, `GateKind.alpha0Unit`);
numeral sources are the open-pins sheet, cited per pin below
and not re-derived here.

Assumption stated, not smuggled: `Disk` is the slice pair
(open-pins §3 Option B, constructors below for the export
gate disks `known_y0_W1` / `known_y0_W-1`). Option B is a
main ratification still owed; if main ratifies the full
6-disk enumeration instead, this text must be re-scoped to
the assigned disks before use, because the `coeffs` clauses
below quantify over every constructor of `T8Disk`.

## 1. Pinned instance line (numerals as data, never existentials)

The C2 half of the pair is to be instantiated at exactly

```
SeriesShapeTail 8 3 10 2 2 T8Disk alpha slice diskOf param
  coeffs tail value GateKind.alpha0Unit T8Shape T8Gate
```

i.e. `t = 8`, `p = 3`, `prec = 10`, `truncLen = 2`,
`tailExp = 2`, `gateKind = alpha0Unit`, with `alpha` the
length-14 C1 row of the same name (row identity and export
artefact/sha256 pinned in the discharge header, owed
separately), `slice`/`diskOf`/`param`/`coeffs`/`tail`/`value`
the named data of §§2–3, and `T8Gate` the separate concrete
`Gate` definition (not drafted here; it owes the
`alpha0_hol_mod3 = 1` identification with `c1 = ±1` in this
same normalisation). The three numerals are independent axes
(open-pins §5): `prec = 10` is row-shadow precision,
`truncLen = 2` is the landed lead-coefficient length,
`tailExp = 2` is the series-tail exponent at `v3(y) ≥ 1`;
none is fitted to another, and the only precision inequality
the gate consumes is `prec ≥ 1`.

Prec tie (the sentence the discharge header and the `Shape`
doc comment must carry verbatim in substance): `prec = 10`
indexes row identification precision only — `alphaFull8`'s
last entry `19980` and `d0LogRow8` are mod-`3^10`
representatives and `ortho_mod_3pow10` is the finite
statement at that precision, the exact lift
`c ≡ 19980 (mod 3^10)` being a shadow congruence, not an
exact value — and it does not index coefficient accuracy,
since `coeffs = [0, ±1]` are exact, nor produce `tailExp`,
which comes from `v3(y) ≥ 1` plus the coefficient bound in
§2; guard precision 15 is a stability check only and is not
`prec`. Source: export `prec=10 guard_prec=15 stable=1`,
artefact `coleman_t8_p3_logD0_export_v2.json` (full sha256
owed in the discharge header; the open-pins sheet records
only the truncated form), finite layer `prec8 = 10`.

## 2. Concrete `Shape` definition text

```lean
/-- t8 slice-pair disks (Option B): the known pair at
    `y ≡ 0 (mod 3)`, centres `(0, 0)` and `(0, -1)`.
    Coverage of the slice by this pair, against the
    `#C8(F3) = 6` checksum, is `CentreMatches` text owed
    separately; this type alone asserts no coverage. -/
inductive T8Disk
  | knownY0W1
  | knownY0WNegOne
  deriving DecidableEq

/-- Concrete C2 `Shape` at t8, p = 3, prec = 10,
    truncLen = 2, tailExp = 2.  Prec tie: `prec = 10`
    indexes row identification precision only, namely the
    mod-`3^10` representatives in `alphaFull8` (last entry
    `19980`) and `d0LogRow8` with finite statement
    `ortho_mod_3pow10`; it does not index coefficient
    accuracy (the coefficients below are exact) and does
    not produce `tailExp`.  The relative tail clause is
    the gate content: the absolute bound `9 ∣ tail` alone
    does not exclude `v3(y) ≥ 2` points, so the factor
    `(y * 3)` is carried here, not recovered from
    `tail_bound`. -/
def T8Shape
    (slice : CurvePoint 8 → Prop)
    (diskOf : CurvePoint 8 → T8Disk)
    (param : T8Disk → CurvePoint 8 → ℤ)
    (coeffs : T8Disk → List ℤ)
    (tail : T8Disk → CurvePoint 8 → ℤ) : Prop :=
  -- Exact lead coefficients, truncLen = 2 on every disk:
  -- c0 = 0 exactly at both centres, c1 = +1 / -1.
  coeffs T8Disk.knownY0W1 = [0, 1]
    ∧ coeffs T8Disk.knownY0WNegOne = [0, -1]
    ∧ (∀ d : T8Disk, (coeffs d).length = 2)
    -- Local parameter is y on both known disks; the disk
    -- distinction is carried by coeffs, not by param.
    ∧ (∀ (d : T8Disk) (s : CurvePoint 8),
        param d s = (s.y : ℤ))
    -- Relative tail form on the slice, K integral:
    -- tail = (y * 3) * K, not merely 3 * K and not
    -- merely 9 ∣ tail.
    ∧ (∀ s : CurvePoint 8, slice s →
        ∃ K : ℤ, tail (diskOf s) s = ((s.y : ℤ) * 3) * K)
```

What proving `T8Shape` owes, clause by clause (the
definition is concrete; the proof is labelled theory, not
supplied here):

- `coeffs` clauses: generator-transcribed from the checked
  finite layer (`leadCoeffsZeroZero8 = [0, 1]`,
  `leadCoeffsZeroNegOne8 = [0, -1]`), exact values, with
  `c1 = ±α0` and `α_hol = [1, 0, …, 0]` exact under the
  lift in the pinned normalisation (open-pins §§2, 5;
  `coleman_promotion_next.md` §2.2). No coefficient beyond
  the lead pair is claimed; `truncLen > 2` would need the
  new artefact priced in open-pins §2.
- `param` clause: local parameter `y` at both centres
  (`f'(0) = 1`, `2x + 1 = ±1` a unit at each centre;
  open-pins §4). The `ℕ → ℤ` cast of `CurvePoint.y` is
  explicit, as written.
- Relative tail clause: integral `α` in the pinned
  normalisation plus the coefficient bound
  `v3(c_e) ≥ -v3(e)` for `e ≥ 2` (export contract §3,
  known-pair Newton form), giving term valuation
  `≥ e·v3(y) - v3(e)` with binding cases `e = 2, 3` at
  `v3(y) = 1`, in the relative form `tail = (y·3)·K` of
  the old Branch A p3 bridge C2 field
  (`coleman_promotion_next.md` §§0, 2.5). Ceiling, stated
  plainly: the 3-adic coefficient bound alone yields a
  3-adic quotient; the clause as written asserts `K : ℤ`,
  i.e. integrality of the quotient `tail / (3y)` for the
  integer `tail` the structure consumes, and the proof
  must justify that integrality from the exact series
  identification, not from valuations alone. If that
  justification fails, this clause — not the numeral
  `tailExp` — is what must be renegotiated with main;
  silently weakening to `tail = 3 * K` or to `9 ∣ tail`
  reintroduces the cancellation the gate exists to exclude
  (open-pins §1).
- Off-slice values of `tail` are unconstrained by design;
  every consumer quantifies over slice points only, and
  `diskOf` off-slice values remain owed in the `DiskSpec`
  text (open-pins §3), shown irrelevant via
  `CentreMatches`, never a silent default.

Derived, not assumed: `tail_bound` at `tailExp = 2`
follows from the relative clause plus C3 `param_dvd`
(`3 ∣ param (diskOf s) s`, i.e. `3 ∣ (s.y : ℤ)` by the
`param` clause, from slice `y ≡ 0 (mod 12)`): writing
`(s.y : ℤ) = 3 * y'`, the tail is
`(3 * y' * 3) * K = (3 : ℤ) ^ 2 * (y' * K)`, which is the
structure field at `p = 3`, `tailExp = 2`. `tailExp = 1`
(the bare `3K` form) is gate-insufficient and
`tailExp ≥ 3` is unsourced; neither may be substituted
(open-pins §1).

## 3. Concrete `value_id` definition text

```lean
/-- Concrete C2 value identification at t8: `value s` is
    the integer the C1 finite layer consumes for the same
    row `alpha`, named before discharge and never defined
    as the truncated evaluation; on the slice it equals
    the length-2 truncation at parameter `y` plus the
    relative-form tail. -/
def T8ValueId
    (slice : CurvePoint 8 → Prop)
    (diskOf : CurvePoint 8 → T8Disk)
    (param : T8Disk → CurvePoint 8 → ℤ)
    (coeffs : T8Disk → List ℤ)
    (tail : T8Disk → CurvePoint 8 → ℤ)
    (value : CurvePoint 8 → ℤ) : Prop :=
  ∀ s : CurvePoint 8, slice s →
    value s
      = evalCoeffs (coeffs (diskOf s)) (param (diskOf s) s)
        + tail (diskOf s) s
```

The structure's `value_id` field is exactly `T8ValueId`
applied to the instance data — no projection or weakening
step — so the field proof is the identification of the
C1-consumed integer with truncated series plus tail on the
assigned disk at parameter `y`, for every slice point.
`value` defined as `evalCoeffs … + tail …` by fiat is the
vacuity the spec forbids; `value` must be pinned from the
C1 side first (same `alpha`, same normalisation as `Shape`
and `Gate`), and the Stage-1-vs-true-annihilator provenance
label travels in the claim sentence, not inside this
proposition.

Consumer consequence, by cases on `diskOf s` using
`T8Shape` (this is the arithmetic the pair exists to feed,
stated here so the definitions can be audited against it):
on the slice,
`value s = (s.y : ℤ) + ((s.y : ℤ) * 3) * K` on
`knownY0W1` and `value s = -(s.y : ℤ) + ((s.y : ℤ) * 3) * K`
on `knownY0WNegOne`, i.e.
`value s = (s.y : ℤ) * (±1 + 3 * K)` with `±1 + 3 * K ≠ 0`;
combined with C1 vanishing `value s = 0` this forces
`s.y = 0`, which is the exclusion the absolute bound
`9 ∣ tail` cannot deliver. Exclusion still additionally
needs C1 vanishing at this same `value`/`alpha`, C3 centre
match, and the gate identification; `T8Shape` + `T8ValueId`
alone exclude no point.

## 4. Still owed around this text (not supplied here)

`Disk` Option B ratification and the
`diskOf`/`CentreMatches`/`NotInfinity` texts carrying the
`#C8(F3) = 6` checksum; concrete `T8Gate` at
`alpha0Unit`; row identity + full export sha256 in the
discharge header; proof of `T8Shape` (labelled theory,
§2 ceilings) and of `T8ValueId` (C1-side pin); provenance
label in the claim sentence. A discharge using these
definitions with any of those still abstract is partial,
never C2 discharged at t8.

Friction footer:
Trouble: the three numerals `prec = 10`, `truncLen = 2`,
`tailExp = 2` sit next to each other in the instance line
and invite being read as one precision story, while the
absolute tail bound `9 ∣ tail` that `tailExp = 2` names is
strictly weaker than the relative form `tail = (y * 3) * K`
the gate arithmetic consumes — a discharge can elaborate
with all three numerals correct and still exclude nothing
if the relative factor is dropped, `prec` is left as
decoration, or `K` is quietly taken in a ring where
`±1 + 3 * K` can vanish. Rule: the relative tail clause
with `K : ℤ` lives inside the concrete `Shape` text, the
prec tie sentence naming the mod-`3^10` row representatives
lives in the `Shape` doc comment and discharge header, the
three numerals are stated as independent axes with sources,
and any weakening of the relative clause is a main
renegotiation, never a silent edit. Measure: zero t8
dispatches whose `Shape` lacks the `(y * 3) * K` clause or
the prec tie sentence; zero `tailExp` quotes unaccompanied
by the relative form; zero `value` definitions defined as
the truncated evaluation.
