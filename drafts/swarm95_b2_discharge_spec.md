# swarm95 replacement — B2/B3 discharge spec (post-statement)

Light sheet only: no Lean/git/heavy/GHA dispatch/downloads run
here. Scope: this file only. H2 OPEN.
Inputs: `drafts/swarm95_theory_preflight.md`,
`drafts/theory_b2_descent.lean` (233 lines, namespace
`GoormaghtighTheoryB2`, lines 49–210).

## 1. What is banked, and what it is not

Banked: theory B2 statement EXIT:0, run 50855103096, head
`b78f8eeb8aa656982a7d6ac6c5341cd19bf88ada`, target
`drafts/theory_b2_descent.lean`, empty args, wall 1.56 s,
max RSS 1,954,312 KB (`drafts/banked_20261221_theory_b2_50855103096.log`).
Imports (3, exact): `Mathlib.Algebra.Module.LinearMap.Defs`,
`Mathlib.Algebra.Module.Pi`, `Mathlib.Data.ZMod.Basic`.

That EXIT:0 proves only that six structures and four
projection/arithmetic theorems elaborate:

- `LocalRowsExact` (B2a-ker), `LocalRowsIdentified` (B2a-rows),
  `FakeToTrueUpper` (B2b-upper), `FakeToTrueExact` (B2b-exact),
  `RankLeSelmer` (B3), `RankLeBound` (B3-bound);
- `ker_exact_of_localRowsExact`, `selmer_le_of_upper`,
  `rank_add_torsion_le_of_upper`, `upper_of_exact` — all
  projections/arithmetic, none a discharge.

Zero instances are constructed at any curve. The in-file
footer still says UNCHECKED; per preflight §1 that is stale
bookkeeping, and the banked log above is the evidence.
Conversely "B2 checked" must never be quoted as "B2
discharged" at any curve, strength, or budget (preflight §5).

## 2. Discharge obligations, by structure

A discharge = a named term of the structure at named
parameters, proved from named inputs, banked per §5.
Parameters are part of the claim: curve, `S`, `isoCount`,
budget, normalisation, psi source, `torsionDim`, GRH status
are stated in the same sentence as any discharge claim
(theory file friction rule). No parameter may be
existentially hidden or chosen after the fact to fit.

### 2.1 B2a-ker — `LocalRowsExact`
Parameters owed explicitly: `places`, `S`, `computed`,
`trueAmbient`, `localTarget` (all `ZMod 2`-modules),
`localRows`, `isoCount`, `M`, `toTrue`, `trueMap`,
`TrueLocalConditionAt`. Three sub-debts, failing
independently — all three owed, partial credit named as such:

1. `rows_sound`: `trueMap (toTrue x) = 0 → M x = 0`.
   The sub-debt iso-completion rows break: where
   `isoCount > 0` (C19/t16/t17 risk) the instance must be
   stated for `M` with iso rows removed and consumers quote
   `kerDimUpper`, never bare `kerDim`.
2. `rows_complete`: `M x = 0 → trueMap (toTrue x) = 0`
   at exported primes in `S`.
3. `omitted_complete`: primes outside `S` impose no further
   true condition. At C13 this additionally carries the
   [269] justification (269 divides poly disc, not field
   disc) or an `S ∪ {269}` restatement — a new instance,
   since an instance for `S` does not transfer to an
   enlarged set.

Owed at every curve. `isoUsed = 0` (e.g. t10/t11) removes
the iso flag, not the B2a debt.

### 2.2 B2a-rows — `LocalRowsIdentified`
Sub-debts: `localIdent` (named identification of exported
with true local target), `rows_factor`
(`trueMap (toTrue x) = localIdent (M x)`), `pairing_eq`
(exported pairing = true pairing under `toTrue`).
This is the sigma-route strength (with B1-strong); S1a
rests on it. B2a-ker does not imply it (same kernel,
different pairings), and Gram calibration on representatives
is not `pairing_eq`.

### 2.3 B2b-upper — `FakeToTrueUpper t fakeDimUpper kerPsiBound selmerDim`
Sub-debt: `selmer_le : selmerDim ≤ fakeDimUpper + kerPsiBound`,
with `fakeDimUpper = kerDimUpper` (iso rows deleted) and
`kerPsiBound` a named budget fixed before proof, never
`∃ kerPsiBound`. Rank-bound route consumes this with
B1-weak + B2a-ker + B3 and the budget inequality
`fakeDimUpper + kerPsiBound ≤ t - 3`. That budget is the
single shared `delta_class` budget (B1-weak and B2b-upper
jointly; tightest honest slack `B = 2` at t9/t12) — not
two independent slacks, and proving the inequality per
curve is the consumer's separate debt (`selmer_le_of_upper`
assumes it).

### 2.4 B2b-exact — `FakeToTrueExact t fakeDim kerPsiDim selmerDim`
Sub-debt: `selmer_dim_eq : selmerDim = fakeDim + kerPsiDim`.
Owed only where an exact Selmer dimension is consumed.
Leaf header must pin fake normalisation (N0–N6) and psi
definition source; the equality is false under a different
normalisation. `upper_of_exact` is one-way: a B2b-upper
discharge (e.g. a `delta_class` bound) is never quoted as
exact. At `kerPsiDim = 0` it is discharged only modulo
B1/B2a at certify curves (C7, t6, t8; t4/t5 certify-backed)
— certify alone, without B1/B2a identification of the fake
ambient, discharges nothing here.

### 2.5 B3 — `RankLeSelmer rank torsionDim selmerDim`; B3-bound — `RankLeBound rank selmerBound`
Sub-debts: `rank_add_torsion_le : rank + torsionDim ≤ selmerDim`
resp. `rank_le : rank ≤ selmerBound`. `torsionDim =
dim J(Q)[2]` is a named parameter, expected 0 (f_t
irreducible) but never silently 0; dropping it assumes
`J(Q)[2] = 0` unrecorded. `rank` must be tied to abstract
Jacobian vocabulary, never defined from `selmerDim` (that
makes B3 vacuous while looking proved). `rank_ge_one` is a
separate field with separate provenance, not asserted here.
Open at every curve including C7; no Jacobian/descent API
in Mathlib at pin d13f23b7, no discharge route known today.
Numeric instances at C7 (`1 = 1 + 0`, `1 ≤ 1`) are
arithmetic, not descent, and `decide`-filling any B2b/B3
field from exported numerals is forbidden.

## 3. Anti-vacuity guards (apply to every discharge)

These types are easy to inhabit vacuously; a term that does
so is a defect, not a discharge:

- No trivial-ambient instantiation: `computed`/`trueAmbient`
  chosen as `0`/unit, `M = 0` with `trueMap = 0`, or
  `TrueLocalConditionAt := fun _ _ => True` to make
  §2.1 fields free. `computed`, `M`, `toTrue`, `trueMap`
  must be tied by name to the exported matrix and B1's
  injection into `K(S,2)` for that curve/`S`.
- No numeral shopping: `selmerDim`/`rank`/`fakeDimUpper`
  defined from each other or from the inequality being
  proved; `kerPsiBound`/`selmerBound` inflated to fit
  (budget must meet §2.3's `≤ t - 3` close to be consumed,
  and the slack `B` quoted).
- No strength laundering: ker≠rows, upper≠exact,
  bound≠exact-sequence; each claim names its structure.
- GRH is a property of a discharge, stated per instance;
  no GRH/B1/normalisation hypothesis is in the types, so
  none may be smuggled in via parameter choice either.

## 4. First instance owed

Dependency order, not convenience order: B2b-exact at
`kerPsiDim = 0` and every rank-bound consumption are
modulo B1/B2a, and B3 has no route — so the first instance
owed is **one `LocalRowsExact` (B2a-ker) at one certify
curve (C7, t6, or t8; main picks by `isoCount = 0` and
exported-`S` availability, naming the choice and why)**,
with all §2.1 parameters concrete and §3 guards satisfied.
Explicitly not first: B3/`RankLeBound` at any curve,
standalone B2b-exact, B2a-rows (sigma route, after ker),
and any C7 numeric `decide` instance (C7's psi domain is
zero, so C7 cannot distinguish psi behaviours; a C7 B2a-ker
instance is plumbing corroboration for rows, and must be
labelled as such, not as fake-to-true evidence).
Until that instance banks, every B2/B3 consumer leaf stays
conditional and quotes the structure it carries.

## 5. Acceptance — RESULT/EXIT for a discharge dispatch

Pre-dispatch: preflight §4 greps verbatim on the discharge
file (imports copied from closest checked sibling, no
wholesale `import Mathlib`, zero `sorry|admit|axiom`,
zero `native_decide|#print|set_option`, quotes comment-only,
one namespace, friction footer, named head, sanity envelope).
A discharge file is a new file/target, not an edit that
rewrites the banked statement file's meaning; if it imports
or copies the structures, the copy is diffed against
`theory_b2_descent.lean` at head `b78f8ee` and any drift
named.

Banking (per preflight §4 / `swarm95_c1_fix_spec.md` §3):
slot.log `EXIT:0` at a named head is the evidence, never
workflow conclusion; bank log + size + sha256 even on
failure; no `RESULT` line is expected for lean kind, so
absence of RESULT is not a failure and a RESULT-like line
in output is not acceptance. Wall/RSS must sit in the
stated envelope (statement file: 1.56 s / ~1.95 GB; a
near-instant tiny-RSS EXIT means wrong target/head — do
not bank). The banked claim sentence names: structure,
curve, `S`, `isoCount`, sub-fields proved, budget/slack
where applicable, normalisation + psi source (B2b-exact),
`torsionDim` (B3), GRH status, run id, head, sha256.
Anything less is "statement elaborates" or "partial",
never "B2 discharged".

## 6. Ceilings

Statement EXIT:0 (50855103096) + this spec move no
percentage, discharge zero instances, and de-condition no
leaf. Even a banked first B2a-ker instance (§4) discharges
B2a-ker at that curve/`S`/`isoCount` only: no transfer to
other curves, enlarged `S`, B2a-rows, B2b, or B3; slice ≠
global. B1-weak/delta slack never de-conditions a sigma
row; cond2/verifier PASS ≠ vanishing; finite kernel checks,
Gram calibration, and `isoUsed = 0` discharge none of
these fields. B3 remains open everywhere until a real
descent route exists; B2b-exact remains modulo B1/B2a even
at certify curves.

Friction footer:
Trouble: B2 statement EXIT:0 is quotable as "B2 done"
while zero instances exist; the structures are also
vacuously inhabitable (trivial ambients, inflated budgets,
numeral `decide` at C7), and strengths/sub-debts
(ker vs rows, upper vs exact, sound/complete/omitted,
[269], iso rows, `torsionDim`) collapse in casual quoting.
Rule: every discharge claim names structure + curve + `S`
+ `isoCount` + sub-fields + budget/slack + GRH status in
one sentence, passes §3 anti-vacuity guards, and banks by
slot.log EXIT:0 at a named head with sha256 (§5); first
instance owed is one B2a-ker at a named certify curve (§4),
never B3 or a C7 numeric instance. Measure: zero "B2
discharged" quotes without that sentence; zero banked
instances failing §3 on audit.
