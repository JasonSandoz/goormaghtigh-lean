# swarm95 replacement — t8 promotion pair open pins, resolved-or-priced

Light sheet only: no Lean/git/heavy/GHA dispatch/downloads run
here. Scope: this file only. H2 OPEN; nothing here discharges
C2/C3 or moves a percentage.
Inputs (drafts only): `drafts/swarm95_t8_promotion_pair.md`
(the pair plan; pins owed at its §§1, 2.2.0, 2.2.4, 2.3.2,
2.3.4), `drafts/swarm95_c2_discharge_spec.md` (governing spec),
`drafts/theory_c2_disk.lean` (structure spellings),
`drafts/coleman_promotion_next.md`,
`drafts/coleman_t8_promotion_exact.md`,
`drafts/coleman_export_contract.md`,
`drafts/branchA_t8_selmer_pipeline.md`,
`drafts/branchA_pipeline_generalization.md`,
`drafts/h2_coleman_t8_finite.lean` (finite layer header/data).

Verdict in one line: four pins have a sourced value
(`truncLen = 2`, `param = y`, `prec = 10` with the tie in §5,
`tailExp = 2` conditional on the Shape text in §1); `Disk`
has a sourced enumeration but the full-vs-slice choice is a
main ratification, priced in §3. No pin below is a discharge:
each value still needs the named main artefact before dispatch,
and the pair's other sub-debts (row identity, concrete
`Shape`/`Gate`/`CentreMatches`/`NotInfinity`, `value_id`,
provenance label) are untouched by this sheet.

## 1. `tailExp` — resolved `2`, conditional on Shape text; `1` is gate-insufficient, `≥ 3` unsourced

- Sourced forms in drafts: old Branch A p3 bridge C2 field
  `tail = (y·3)·K` (`coleman_promotion_next.md` §§0, 2.5;
  `t8_promotion_exec.md` same form), and the looser "tail 3K
  form" (`branchA_pipeline_generalization.md` §3, imported
  from the Branch B redesign mapping where the `c1·v` term is
  absorbed into `3K` — that absorption does not apply here,
  where `c1·y` is kept explicit in the truncation).
- With `truncLen = 2` (§2) and `param = y` (§4), the structure
  tail is `Σ_{e≥2} c_e y^e` on the slice (`v3(y) ≥ 1`).
  The export contract's tail bound `v_p(c_e) ≥ −v_p(e)`
  (`coleman_export_contract.md` §3, known-pair Newton form)
  gives term valuation `≥ e·v3(y) − v3(e) ≥ 2` for every
  `e ≥ 2` (binding cases `e = 2` and `e = 3`, both giving 2
  at `v3(y) = 1`). Consistently, `(y·3)·K` with `3 ∣ y` is
  divisible by `9`. So `tailExp = 2` is the exact absolute
  exponent the drafts justify.
- `tailExp = 1` (the bare `3K` quote) is **not** the exponent
  the gate arithmetic consumes (spec §3): `value = ±y + 3K'`
  with `v3(y) = 1` can cancel (`y = 3`, `K' = ∓1`), so a pair
  banked at `tailExp = 1` does not exclude the `m = 1` slice
  points. Banking it as the gate exponent is a defect, not a
  conservative choice.
- `tailExp ≥ 3` has no source: the `e = 2, 3` terms attain
  valuation exactly 2 at `v3(y) = 1` under the only coefficient
  bound in drafts, and no draft computes `c2`/`c3` for the t8
  row to show extra divisibility. Claiming it is numeral
  shopping (spec §3).
- Ceiling even at `tailExp = 2`: the absolute bound `9 ∣ tail`
  alone does not exclude `v3(y) ≥ 2` points (`value = ±y + 9K'`
  can cancel at `y = 9`). Exclusion needs the *relative* tail
  form — `tail = (y·3)·K` or `tail = y^2·K` — carried inside
  the concrete `Shape`/`value_id` definitions, as the old
  bridge field had it. The structure's `tail_bound` field
  cannot express that; do not let `tailExp = 2` be quoted as
  if it could.
- Main-owed artefact (exact): the concrete `Shape` definition
  text for the discharge file, stating (a) integral `α` in the
  pinned normalisation, (b) the coefficient bound
  `v3(c_e) ≥ −v3(e)` (or the `(y·3)·K` relative form directly)
  as labelled theory with its source named, so `tailExp = 2`
  is proved from it rather than asserted beside it. Without
  that text, `tailExp` stays main-owed at any value.

## 2. `truncLen` — resolved `2`

- Source: the only coefficient lists landed for t8 are length 2:
  `leadCoeffsZeroZero8 = [0, 1]`, `leadCoeffsZeroNegOne8 =
  [0, −1]` (`h2_coleman_t8_finite.lean`, checked finite layer;
  `coleman_promotion_next.md` §4.2.3, `coleman_t8_promotion_exact.md`
  "Lead c0=0 exactly both centres, c1=+1/−1 pinned").
  `truncLen = 2` meets `truncLen_ge : 2 ≤ truncLen` exactly and
  matches the consumer decomposition `c0 + c1·u + u^2·K`
  (spec §1) with the `u^2·K` part identically zero at this
  length — the gate content is `c0 = 0`, `¬3 ∣ c1`.
- `truncLen > 2` is priced, not free: `c2, c3, …` for the t8
  row are in no landed artefact (the export carries the row
  and `c0 = {}` known-disk route, no series coefficients beyond
  the lead pair). They are in principle derivable from exact
  `α_hol = [1,0,…,0]` via `c_e = (1/e)Σ_{j<e} α_j a_{e−1−j}`
  (`coleman_export_contract.md` §3), but the per-disk sign
  convention for the `a_i` and the resulting `c_e` values are
  pinned in no draft, and lengthening the truncation re-derives
  the tail (§1) and `value_id`. Artefact needed before any
  `truncLen > 2` dispatch: a generator-emitted per-disk
  coefficient list with sha256, sign pin per centre, and the
  recomputed tail exponent — a new sheet, not a numeral change.
- Main-owed artefact: one-line ratification `truncLen = 2`
  in the discharge header, citing `leadCoeffs*8` as the
  `coeffs` source per disk (generator-transcribed, not
  hand-copied, per pair plan §2.1).

## 3. `Disk` — enumeration sourced; full-vs-slice is main's ratification, priced both ways

Sourced enumeration (`branchA_t8_selmer_pipeline.md` §6,
exact desk enumeration): affine residue disks at p = 3 are
`(y,x) ∈ {(0,0), (0,2), (1,0), (1,2), (2,1)}`, `#C8(F3) = 5`
affine, `6` with infinity (`coleman_export_contract.md` §5 t8
row; `coleman_t8_p3_exec.md` header). Slice `y ≡ 0 mod 12`
lands only in the known pair `(0,0)` / `(0,−1)`, i.e.
`gate_disks = [known_y0_W1, known_y0_W-1]`; the `y ≡ 1` pair
and `y ≡ 2` ramified disk are slice-disjoint
(`coleman_promotion_next.md` §2.1). That much is resolved.
The open choice is what the structure's `Disk` type is:

- **Option A — full enumeration (6 constructors: 5 affine +
  infinity).** Matches spec §3 literally ("`Disk` the actual
  residue-disk enumeration with `#C(F_p)` checksum") and
  `theory_c2_disk.lean` ("affine disks plus infinity,
  distinguished"). Cost, priced: `coeffs_length` quantifies
  over *every* `d : Disk`, and `param`/`tail` are total on
  `Disk`, so the discharge must supply length-2 `coeffs`, a
  parameter, and a tail at the `y≡1` pair, the ramified
  `y≡2` disk, and infinity — where no t8 artefact supplies
  series data (export `c0 = {}`, known-pair only), the
  ramified-disk parameter is pinned in no t8 draft, and
  infinity has no affine parameter at all. Filling those with
  arbitrary length-2 lists is exactly the vacuity spec §3
  forbids; scoping `Shape`/`Gate` to assigned disks only must
  then be written into their definitions. Artefacts needed:
  per-disk `coeffs`/`param` definitions for 4 non-slice disks
  with sources, or a structure amendment making `coeffs`
  slice-scoped. Neither exists in drafts.
- **Option B — slice enumeration (2 constructors:
  `known_y0_W1`, `known_y0_W-1`).** Every field then has landed
  data: `coeffs = [0,±1]` (§2), `param = y` (§4),
  `diskOf` by `x mod 3` on the slice. Cost, priced: it
  deviates from spec §3's wording, so main must ratify the
  reading "`Disk` = slice-relevant enumeration, coverage
  proved by the `#C8(F3) = 6` checksum + slice-disjointness
  of the other four disks" — the checksum argument moves into
  the concrete `CentreMatches` definition (slice point ⇒
  `y ≡ 0 mod 3`, curve equation mod 3 ⇒ `x ≡ 0 or 2`, assigned
  centre matches), and `NotInfinity` must be the concrete
  proposition that the assigned disk is one of the known pair
  under that enumeration, not `True` and not vacuous-by-type.
  Also owed under B: `diskOf` is total on abstract
  `CurvePoint` (no curve equation in the type), so its value
  off-slice (e.g. `x ≡ 1 mod 3`) must be defined by name and
  shown irrelevant via `CentreMatches`, not left as a silent
  default.
- Recommendation (judgement, main decides): **B**, because A
  demands four disks of data no consumer uses and no draft
  supplies, while B's entire cost is one ratification sentence
  plus honest `CentreMatches`/`NotInfinity` definitions.
  Main-owed artefact (exact, either option): the `Disk`
  inductive definition as it will appear in the discharge
  file, the `diskOf` definition including off-slice values,
  and the `CentreMatches`/`NotInfinity` definition texts
  carrying the `#C8(F3) = 6` checksum. Until those texts exist,
  `Disk` is main-owed regardless of option.

## 4. Parameter — resolved `param d s = (s.y : ℤ)` on both known disks

- Sources: `branchA_t8_selmer_pipeline.md` §6 (local parameter
  `y`, `f'(0) = 1`, `2x+1 = ±1` unit at both centres;
  `F_alpha = c1·y + c2·y^2 + …`, `c1 = ±a0`);
  `branchA_pipeline_generalization.md` §3 ("parameter y …
  series coeffs [0,±a0] shape"). The candidates `y − y0`,
  `y − 2` in spec §2.1.4 / pair plan §2.3.4 are generic
  examples (ramified/other-curve shapes); at the t8 known pair
  `y0 = 0`, so `y − y0` *is* `y`, and `y − 2` belongs to the
  slice-disjoint ramified disk, not this instance.
- `param_dvd` then is `3 ∣ y` from slice `y ≡ 0 mod 12`
  (`coleman_promotion_next.md` §2.5: shrink to proved lemma
  if possible, `three_dvd_y_of_sol` already named there).
  Disk distinction is carried by `coeffs` (`c1 = +1` vs `−1`),
  not by the parameter — same `param` function on both disks,
  which is what makes the C2/C3 pair share `param` literally
  (spec §2.3).
- Interaction with §3: under Option A this resolution covers
  only the known pair; parameters at the other four disks
  remain unsourced (part of A's price). Under Option B the
  parameter pin is complete.
- Main-owed artefact: the one-line `param` definition in the
  discharge file (with the `ℕ → ℤ` cast of `CurvePoint.y`
  explicit) and the `param_dvd` proof route named (proved
  lemma vs labelled field, with OBLIGATIONS row either way).

## 5. `prec` tie — resolved `prec = 10`, tied to row-shadow precision only

- Value sourced: export `prec=10 guard_prec=15 stable=1`
  (`coleman_promotion_next.md` §0 RESULT line; export artefact
  `coleman_t8_p3_logD0_export_v2.json`, sha256 `3beb4c57…a2c768`
  per that sheet), finite layer `prec8 = 10`
  (`h2_coleman_t8_finite.lean`). `prec = 15` would be the
  guard precision — a stability check, not the structure's
  `prec`; do not substitute it.
- The tie (spec §2.2.0: `prec` is field-inert, so the discharge
  must state what it indexes): `prec = 10` indexes **row
  identification precision only** — `alphaFull8`'s last entry
  `19980` and `d0LogRow8` are mod-`3^10` representatives,
  `ortho_mod_3pow10` is the finite statement at that precision,
  and the exact lift `c ≡ 19980 (mod 3^10)` is a shadow
  congruence, not an exact value (`coleman_t8_promotion_exact.md`
  Landed section). It does **not** index coefficient accuracy:
  `coeffs = [0,±1]` are exact (`c0 = 0` exactly at both
  centres, `c1 = ±α0` with `α_hol = [1,0,…,0]` exact under the
  lift, `coleman_promotion_next.md` §2.2), and it does not
  produce `tailExp` (§1: that comes from `v3(y) ≥ 1` plus the
  `c_e` bound). Relation among the three numerals, stated
  plainly so none is fitted to another: `prec = 10` (row
  shadow), `truncLen = 2` (lead coefficients), `tailExp = 2`
  (series tail at `v3(y) ≥ 1`) are independent axes; the only
  precision inequality the gate consumes is `prec ≥ 1`
  (`alpha0_hol_mod3 = 1`).
- Failure mode priced: if the concrete `Shape` definition
  claims "integral coefficients at precision `prec`" without
  naming the mod-`3^10` row reps above, `prec` is decoration
  and the discharge fails spec §2.2.0 on audit even if it
  elaborates.
- Main-owed artefact (exact): the `Shape` definition text
  (same artefact as §1) containing the sentence tying
  `prec = 10` to the `alphaFull8`/`d0LogRow8` mod-`3^10`
  representatives and `ortho_mod_3pow10`, plus the export
  sha256 in the discharge header. `gateKind = alpha0Unit`
  needs the parallel one-line tie to `alpha0_hol_mod3 = 1`
  (already pinned in the pair plan §1; listed here only
  because it is the other field-inert parameter).

## 6. Dispatch-ready pin block (for main to ratify verbatim or amend)

```
t = 8, p = 3, gateKind = alpha0Unit (alpha0_hol_mod3 = 1)
prec = 10        -- row-shadow precision: alphaFull8/d0LogRow8
                 -- mod 3^10 reps, ortho_mod_3pow10; guard 15
                 -- is stability only, not prec
truncLen = 2     -- coeffs known_y0_W1 = [0, 1],
                 -- coeffs known_y0_W-1 = [0, -1] (exact)
tailExp = 2      -- from v3(y) >= 1 + v3(c_e) >= -v3(e), e >= 2;
                 -- relative form tail = (y*3)*K carried in
                 -- Shape/value_id text (main-owed, §1)
param d s = (s.y : Int)   -- both known disks; param_dvd from
                          -- y = 0 mod 12
Disk = Option B slice pair {known_y0_W1, known_y0_W-1}
       with #C8(F3) = 6 checksum in CentreMatches text
       -- OR Option A full 6-disk enumeration at the price
       -- in §3; main ratifies one, in writing, pre-dispatch
```

Still main-owed before any dispatch, collected: (i) `Shape`
definition text carrying §§1+5 ties; (ii) `Disk`/`diskOf`/
`CentreMatches`/`NotInfinity` definition texts (§3);
(iii) `Gate` definition mentioning `coeffs`/`gateKind` and
identifying `alpha0_hol_mod3 = 1` with `c1 = ±1` in the same
normalisation (pair plan §2.2.2); (iv) `value_id` pin naming
the C1-consumed integer; (v) Stage-1-vs-true-Ann provenance
label for the claim sentence. This sheet resolves numerals;
it supplies none of (i)–(v), and a discharge dispatched on
these numerals with abstract propositions is still the
vacuous term spec §3 forbids.

Friction footer:
Trouble: each open pin has a plausible numeral sitting in a
neighbouring draft (`3K` tail, guard 15, gate-disks-as-`Disk`,
`y − 2` parameter), and every one of those transplants is
wrong or incomplete for this structure — `tailExp = 1` cannot
exclude `v3(y) = 1` points, `prec = 15` is guard not shadow
precision, the gate pair is not the residue enumeration
without a ratified coverage argument, and `y − 2` is the
slice-disjoint ramified disk's parameter; conversely the
correct values (`tailExp = 2`, `truncLen = 2`, `param = y`,
`prec = 10`) each rest on a different draft's spelling (old
bridge field, finite layer, pipeline sheet, export RESULT),
so quoting any of them without its source invites the next
sheet to re-derive or silently alter it. Rule: a pin is
resolved only with its source artefact and the field it
feeds named in the same sentence, the `prec`/`truncLen`/
`tailExp` axes are stated as independent (no numeral fitted
to another), and any pin whose value depends on a definition
text that does not yet exist (`Shape` for `tailExp`/`prec`,
`CentreMatches` for `Disk`) is labelled main-owed with the
exact text owed, never "resolved" outright. Measure: zero
dispatches carrying a pin without source + owed-text status;
zero `tailExp = 1` or `prec = 15` instances banked as the
t8 pair; zero `Disk` instances whose coverage argument is
absent from the claim sentence.
