# swarm95 replacement — C2 discharge spec (post-statement)

Light sheet only: no Lean/git/heavy/GHA dispatch/downloads run
here. Scope: this file only. H2 OPEN.
Inputs: `drafts/swarm95_b1_discharge_spec.md` (sibling format),
`drafts/theory_c2_disk.lean` (265 lines, namespace
`GoormaghtighH2TheoryC2Disk`),
`drafts/banked_20261221_theory_c2_50855108386.log` (banked
statement evidence).

## 1. What is banked, and what it is not

Banked: theory C2 statement EXIT:0, run 50855108386, head
`b78f8eeb8aa656982a7d6ac6c5341cd19bf88ada`, target
`drafts/theory_c2_disk.lean`, empty args, wall 0:01.26,
max RSS 1,702,348 kB, banked log 1756 B, sha256
`d113454175a1f0c6939204cfdeecdcc888fc873911d171da49c6492c36adc779`
(statement file sha256 at read time
`99cc6602aa91a6978fd846e64a14500192548c49deec53fb7c5ef69baaa28dd9`).
Import (1, exact): `Mathlib.Tactic.Ring`.

That EXIT:0 proves only that the following elaborate:

- `CurvePoint t` (abstract `x y : ℕ`, no curve equation),
  `evalCoeffs`, and `evalCoeffs_eq` (finite algebra:
  length-≥2 truncation `= c0 + c1*u + u^2*K`);
- `GateKind` with exactly two constructors, `alpha0Unit`
  and `newtonPolygon` — deliberately no j0-only constructor;
- `DiskSpec` (C3) and `SeriesShapeTail` (C2) structures;
- two projection theorems, `value_decomposition`
  (`value = c0 + c1*u + u^2*K + p^tailExp*K'` on the
  assigned disk) and `param_dvd_on_slice` (`p ∣ u`).

Zero instances are constructed at any curve, prime, disk,
row, centre, parameter, or precision. "C2 checked" must
never be quoted as "C2 discharged" at any curve/prime/disk,
and C2 here is the general shape+tail spelling — not
GateCert3 `shape` alone, and not the p = 2 Exact-3 bridge
numbering where C2 is only the `y^2 ∣ tail` field and C3
only the parity `diskOf` field. No GRH/B1/B2 hypothesis is
in the types: GRH / `isoUsed` / Stage-1-vs-true-annihilator
status is a property of a discharge (and of its C1 partner),
stated per instance.

## 2. Discharge obligations, by structure

A discharge = a named term of the structure at named
parameters, proved from named inputs, banked per §5.
Parameters are part of the claim: curve `t`, prime `p`,
`prec`, `truncLen`, `tailExp`, `Disk` enumeration, row
`alpha`, `slice`, `diskOf`, `param`, `coeffs`, `tail`,
`value`, `gateKind`, and the concrete propositions behind
`Shape`/`Gate` (resp. `CentreMatches`/`NotInfinity`) are
stated in the same sentence as any discharge claim. No
parameter may be existentially hidden or chosen after the
fact to fit — `tailExp`, `slice`, and the abstract
propositions least of all (§3). Shape, gate, value
identification, tail, and disk assignment are separate
sub-debts failing independently; partial credit is named
as such, field by field.

### 2.1 C3 — `DiskSpec t p Disk slice diskOf param CentreMatches NotInfinity`
Sub-debts, all owed:

1. `ht : 3 ≤ t`, `hp : 2 ≤ p` — plus primality of `p` as
   named finite data (the structure does not carry it).
2. `centre_matches`: every slice point reduces to the
   centre/residue class of its assigned disk, with the
   `#C(F_p)` checksum behind the enumeration. This file
   does not define reduction mod `p`; defining it (model,
   centre list, affine disks vs infinity disk distinct)
   and proving the match is the discharge. "No rational
   centre" is not "empty `Q_p` disk" and must not be used
   to drop a disk.
3. `not_infinity`: endgame slice points are never assigned
   the infinity disk — separate from `centre_matches`
   because infinity has no affine centre to match.
4. `param_dvd`: `p ∣ param (diskOf s) s` on the slice, for
   the pinned parameter (e.g. `y`, `y - y0`, `y - 2`),
   named per disk. This is the field that puts the point
   in the residue disk where the C2 series is expanded;
   a parameter chosen to make divisibility trivial is
   §3 vacuity, not C3.

### 2.2 C2 — `SeriesShapeTail t p prec truncLen tailExp Disk alpha slice diskOf param coeffs tail value gateKind Shape Gate`
Sub-debts, all owed:

0. Bookkeeping fields, proved not assumed: `ht`, `hp`
   (plus primality as in §2.1.1), `alpha_length :
   alpha.length = 2 * (t - 1)` (full `2g` row, matching
   the C1 row of the same name — same row, not merely
   same length), `truncLen_ge : 2 ≤ truncLen`,
   `coeffs_length` at every disk. Note `prec` and
   `gateKind` occur in no field: the discharge must tie
   `prec` to the coefficient/tail precision actually
   proved and `gateKind` to the gate actually proved
   (§2.2.2), or both are decoration.
1. `shape : Shape` — integral coefficients in the pinned
   model / coordinate order / row normalisation at
   precision `prec`, basis and unit factor pinned.
   `Shape` is an abstract `Prop` parameter: the discharge
   supplies its concrete definition and proves that, not
   an unnamed proposition. A coefficient list in an
   unnamed basis is not shape.
2. `gate : Gate` at the named `gateKind` — either
   `alpha0Unit` (leading coefficient a p-adic unit after
   the pinned normalisation; `A(2) ≢ 0 mod 3` shape at
   p = 3 Branch B, `alpha0_hol_mod3 = 1` shape at t8) or
   `newtonPolygon` (first slope / dominance gap of the
   integral coefficients `c_e`, checked at m = 1 against
   worst-case lower valuations — the m = 1 trap). Never
   the refuted j0-only criterion, never an `alpha_j`
   pattern alone; the kind is data so a discharge cannot
   silently weaken polygon → j0, and `Gate`'s concrete
   definition must actually mention `coeffs`/`gateKind`
   (§3). Dominance quoted at nominal valuations only is
   not a gate.
3. `value_id`: the consumed integer `value s` equals the
   truncated series plus tail on the assigned disk at the
   pinned parameter, for every slice point — `value`
   pinned before discharge (it is the integer the C1
   finite layer consumes), never defined up to the
   conclusions.
4. `tail_bound`: remainder beyond `truncLen` divisible by
   `p ^ tailExp`, exact exponent named (e.g. the `5 * K`
   tail at p = 5; `y^2 * K` in the p = 2 Exact-3
   spelling). This is the field that stops unseen
   coefficients cancelling the gate: a truncated list
   with a unit lead and no tail bound is Stage-1 data,
   not C2. The bound must be proved for the actual
   Coleman remainder at precision `prec`, with the
   `prec`/`truncLen`/`tailExp` relation shown, not
   asserted.

### 2.3 Multi-disk and cross-structure obligations
Multi-disk instances (p = 5, 3 ∣ t) owe one
`SeriesShapeTail` per disk with the *same* row `alpha`;
row identity across disks is the consumer's `same_alpha`
obligation and must be discharged/named, not inferred
from equal lengths. At p = 5 one row must gate every
disk; a per-disk row choice is a different, stronger
claim and is named as such. The C2 and C3 halves of a
pair must share `t, p, Disk, slice, diskOf, param`
literally — a C2 on one disk assignment plus a C3 on
another is two partials, not a pair. Nothing transfers
across curve / prime / disk / row: Branch B p = 3,
Branch A 3 ∤ t p = 3, and 3 ∣ t p = 5 multi-disk
instances are different discharges. Coordinates (model,
centre, parameter, normalisation, tail factor) are pinned
per instance, never existentials chosen after the
conclusion.

### 2.4 Provenance split (applies to §§2.1–2.3)
C2/C3 are p-adic analysis and reduction data; they carry
no GRH/B1/B2 debt themselves, but every discharge is
labelled with the status of the row it consumes:
Stage-1 export vs true-annihilator, `isoUsed`, and the
GRH/certify status of the C1 membership partner. A C2/C3
pair built on a Stage-1 row is labelled Stage-1 and must
not be quoted as true-annihilator Coleman closure.
Stage-1 exports, finite gate rows, disk tables, and
verifier PASSes are inputs to a discharge, never a
substitute for one.

## 3. Anti-vacuity guards (apply to every discharge)

These types are easy to inhabit vacuously; a term that
does so is a defect, not a discharge:

- No abstract-proposition instantiation: `Shape`, `Gate`,
  `CentreMatches`, `NotInfinity` are `Prop` parameters,
  so `Shape = Gate = True` satisfies §2.2.1–2 for free.
  Each must be a concrete, named definition mentioning
  the objects it constrains (`coeffs`, `gateKind`, centre/
  reduction data), proved as stated.
- No empty-slice / trivial-disk instantiation:
  `slice = fun _ => False`, `Disk = Unit`/`Empty`,
  constant `diskOf`, `param = 0`, `tail = 0`, `value`
  defined as the truncated evaluation, `tailExp = 0`
  (`p^0 = 1`, tail bound free), arbitrary `coeffs` of the
  right length, and any length-`2(t-1)` `alpha` jointly
  satisfy every field. `slice` must be the actual endgame
  slice the consumer needs excluded (coverage argued, not
  assumed), `Disk` the actual residue-disk enumeration
  with `#C(F_p)` checksum, `param`/`coeffs`/`tail` tied
  by name to the Coleman expansion of the named row on
  the named disk, `tailExp ≥ 1` with the exact exponent
  the gate arithmetic consumes.
- No untied parameters: `prec` and `gateKind` are
  field-inert (§2.2.0), `CurvePoint` carries no curve
  equation, and nothing in either structure ties
  `coeffs` to `alpha` or `value` to C1. The discharge
  file supplies each tie by name (row → coefficients
  derivation pinned by artefact, `value` = C1's consumed
  integer, slice points = actual curve points).
- No numeral shopping: `truncLen`/`tailExp`/`prec` set
  after the fact to whatever the export happens to
  satisfy, gate dominance checked at nominal instead of
  worst-case (m = 1) valuations, or normalisation changed
  between shape, gate, and tail so each holds in a
  different scaling.
- No strength laundering: shape ≠ gate, gate ≠ tail,
  C2 ≠ C2+C3 pair, pair ≠ point exclusion (needs C1
  `value s = 0` + gate arithmetic, §6), Stage-1 ≠
  true-annihilator, general-spelling C2 ≠ Exact-3 C2.
  Each claim names its structure(s) and fields.

## 4. First instance owed

Dependency order, not convenience order: the statement
file's own footer names the first instances owed as the
t8 promotion C2/C3 pair and the p = 5 multi-disk
same-row family, and t8 is the single-disk pilot (finite
layer already emitted and checked; full promotion not
started) — so the first instance owed is **one concrete
`SeriesShapeTail` + `DiskSpec` pair at t8** (`alpha`
length `2 * (8 - 1) = 14`, the C1 row of the same name;
main names `p` — 3 ∤ 8, so p = 3 Branch A unless it
states otherwise — `prec`, `truncLen`, `tailExp`, disk
enumeration, parameter, and row export, with
`gateKind = alpha0Unit` on the `alpha0_hol_mod3 = 1`
shape or the polygon alternative named instead), with
§2 parameters concrete, `Shape`/`Gate`/`CentreMatches`/
`NotInfinity` concretely defined (§3), and Stage-1-vs-
true-annihilator provenance stated (§2.4). If Coleman
integration / reduction mod `p` is not yet formalised
enough for the §2.2.1/§2.1.2 identifications, those
identification lemmas are the first sub-debts and the
instance is labelled conditional/partial until they
bank — a term over abstract propositions is not the
first instance. Explicitly not first: the p = 5
multi-disk same-row family (harder; `same_alpha` across
disks — second, not pilot), any per-disk-row p = 5
claim quoted as same-row, a j0-only or `alpha_j`-pattern
gate (refuted / insufficient), and any empty-slice or
`True`-proposition term. A banked t8 pair also does not
by itself exclude any point: that still owes C1
vanishing at the same `value`/`alpha` plus the gate
zero-count. Until the first pair banks, every C2/C3
consumer leaf stays conditional and quotes the
structure + curve/prime/disk/row/`tailExp` it carries.

## 5. Acceptance — RESULT/EXIT for a discharge dispatch

Pre-dispatch: preflight greps verbatim on the discharge
file (imports copied from closest checked sibling, no
wholesale `import Mathlib`, zero `sorry|admit|axiom`,
zero `native_decide|#print|set_option`, quotes comment-only,
one namespace, friction footer, named head, sanity
envelope). A discharge file is a new file/target, not an
edit that rewrites the banked statement file's meaning;
if it imports or copies the structures, the copy is
diffed against `theory_c2_disk.lean` at head `b78f8ee`
and any drift named. Any CAS/export input the proof
consumes (row, coefficients, disk table, gate row) is
pinned by artefact + sha256 in the file header, with
caps frozen (cap raises are Jason decisions, not dispatch
defaults).

Banking (per B1 spec §5): slot.log `EXIT:0` at a named
head is the evidence, never workflow conclusion; bank
log + size + sha256 even on failure; no `RESULT` line is
expected for lean kind, so absence of RESULT is not a
failure and a RESULT-like line in output is not
acceptance. Wall/RSS must sit in the pre-stated envelope
(statement file: 1.26 s / ~1.70 GB; a near-instant
tiny-RSS EXIT means wrong target/head — do not bank).
The banked claim sentence names: structure(s) (C2 / C3 /
pair), curve, prime, `prec`/`truncLen`/`tailExp`, disk
enumeration + assigned disk(s), row `alpha` + export,
parameter, `gateKind`, sub-fields proved, concrete
`Shape`/`Gate` definitions, Stage-1/true-annihilator +
GRH/`isoUsed` provenance, run id, head, sha256.
Anything less is "statement elaborates" or "partial",
never "C2 discharged".

## 6. Ceilings

Statement EXIT:0 (50855108386) + this spec move no
percentage, discharge zero instances, and de-condition
no leaf. Even a banked first t8 pair (§4) discharges
C2+C3 at that curve/prime/disk/row/precision only: no
transfer to other curves, primes, disks, rows, or the
p = 5 family; slice ≠ global. `value_decomposition` and
`param_dvd_on_slice` are projections, not discharges:
excluding a point additionally needs C1 vanishing
(`value s = 0`), C3 centre match, and the gate
arithmetic, each separately labelled — C2/C3 with C1
still labelled is progress, not closure, and C1
vanishing without C2/C3 excludes no point. A unit
leading coefficient, a disk table, a verifier PASS, and
cond2 production each pay only their named input part
and none pays the tail bound, the disk specification,
or the §2.2.1/§2.1.2 identifications; the j0-only
criterion remains refuted and must not re-enter as a
gate route without new evidence named as such.

Friction footer:
Trouble: C2 statement EXIT:0 is quotable as "C2 done"
while zero instances exist; the structures are vacuously
inhabitable (`Shape = Gate = True`, empty slice, trivial
`Disk`, `param = tail = 0`, `tailExp = 0`, arbitrary
right-length `coeffs`/`alpha`), `prec`/`gateKind` are
field-inert, `CurvePoint` carries no equation, and
shape/gate/tail/disk plus Stage-1/true-annihilator and
general-vs-Exact-3 spellings collapse in casual quoting.
Rule: every discharge claim names structure(s) + curve +
prime + `prec`/`truncLen`/`tailExp` + disk enumeration +
row/export + parameter + `gateKind` + provenance in one
sentence, passes §3 anti-vacuity guards (concrete
`Shape`/`Gate`/`CentreMatches` definitions, real slice
and disk enumeration, exact tail exponent), and banks by
slot.log EXIT:0 at a named head with sha256 (§5); first
instance owed is the t8 C2/C3 promotion pair (§4), never
the p = 5 family or an abstract-proposition term.
Measure: zero "C2 discharged" quotes without that
sentence; zero banked instances failing §3 on audit;
zero consumers citing a gate without naming the tail
factor and the assigned disk.
