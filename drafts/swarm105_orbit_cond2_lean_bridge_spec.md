# swarm105 — orbit_cond2 Lean bridge generator spec (C13 + t15 enlarged Γ)

Date: 2026-12-21. Scope ONLY this file. Light only: no git/Lean/heavy/
GHA run by author. Source of truth: `drafts/swarm103_orbit_cond2_integration.md`
(§§3–6), producer `drafts/orbit_cond2.py` (EXIT:0 on record there),
existing generator `drafts/gen_cond2_bridge.py` + bridge
`drafts/h2_stoll_cond2_bridge.lean` header/shape conventions (read, not run).
This is a spec for the §5 generator slot; it emits nothing and closes
nothing. H2 OPEN; `delta_paid=0`, `closes=0`.

## 0. What is being specified

Extend `gen_cond2_bridge.py` with one new spec kind, tag
**`im_eq_pi2Gamma_enlarged`**, instantiated twice:

| slice | branch | s=kerDim | localDim | basis Γ_enlarged | \|π₂\|=\|im σ\| | Selmer sha256 pin |
|---|---|---|---|---|---|---|
| C13 | B | 2 | 27 | D0, D5 | 4 | `b7140d9146aeb5c4212e2a4f5d2faf2af98e95d38ef09ae69006192fafd5967e` |
| t15 | A | 5 | 31 | D0, D3, D6, D9, D15 | 32 | `ab73496125d116a0eee7b9d2da5c62e952fbc0bd84cc0cb8538ac112fcbbd2c3` |

Logic (swarm103 §1): cond2 is `q(i(X)+Γ) ∩ im(σ) ⊆ π₂(Γ)`; basis
coords spanning all of F₂^s gives π₂(Γ_enlarged) = im(σ) as sets, so
the inclusion holds for every q-set Y, computed or not. **q is not
computed for this route; there is no Y, no depth, no constancy
partition, and none may be fabricated** (§2 refusal rules). Existing
rows are untouched: in particular the landed C13 `q_computed` row
(`cond2_c13`, verifier ok=1) stays primary until this spec's rows are
Lean-checked *and* the §4 independent verifier of swarm103 lands;
main then decides which row S1c consumes. The t4 selmer-only vacuity
row (`im_eq_pi2Gamma`, Γ=⟨D0⟩) is a different tag and must not be
conflated with this one.

## 1. Inputs (generator refuses on any mismatch)

Per slice, exactly two inputs, both sha256-pinned in the spec table
inside the generator (existing A1 pattern):

1. The Selmer export (C13 / t15 v3), pin above. Generator re-derives
   from it: `kerDim = kerDimUpper = s`, `sigmaMatrix` (localDim×s),
   `sigmaD0`, `d0Coords`, `kerSigmaDim = 0`, `isoUsed = 0`,
   `certifyResult = 0`, `omittedModelBadPrimes` (`[269]` C13, `[]` t15).
   Any drift → refuse-to-emit, labelled, EXIT≠0. No "transcribed, not
   re-verified" pin for these two rows: the file is passed in and the
   hash checked (unlike the C7/C13 q-row pins in the current header).
2. The orbit-cond2 export artefact (swarm103 §4, owed; this spec
   assumes its shape): per slice `tag = "im_eq_pi2Gamma_enlarged"`,
   `q_computed = 0`, basis list `[{name, d, family, phi, coords}]`,
   all-orbit coords (calibration/relations only, §3), Selmer sha256,
   labels GRH/`[269]`/isoUsed/certifyResult. Generator cross-checks
   every field against input 1 and against its own re-derivation
   (§4); the artefact is never trusted for span/π₂/im-σ.

Basis coords the generator must reproduce exactly (swarm103 §1;
D0 from export `d0Coords`, calibration δ(D0) = −z):

- C13: `D0 = [1,1]`, `D5 = [1,0]`. (Non-basis checks only:
  `D23 = [1,1]`, `D25 = [0,1]`.)
- t15: `D0 = d0Coords` (read from export, pinned in header at emit;
  not stated in swarm103, do not hardcode from memory),
  `D3 = [0,1,1,1,0]`, `D6 = [1,0,0,0,0]`, `D9 = [0,0,0,1,1]`,
  `D15 = [0,0,1,0,0]`. (Non-basis checks only: `D27 = [0,0,0,1,0]`,
  `D29 = [0,1,1,1,1]`, `D30 = [1,1,0,0,0]`.)

## 2. Refusal rules (binding, each labelled; never bare counts)

The generator must refuse-to-emit (EXIT≠0, no partial write, atomic
temp-file pattern as existing) when any of these holds:

- **qSet supplied**: a `--*-q` argument, a `qSet`/`Y`/`cond2_tag =
  "q_computed"` field in either input, or `q_computed ≠ 0` for an
  enlarged spec. S1b must stay not-applicable; an enlarged row with a
  qSet attached would silently re-import the halving obligation this
  route retires. (Mirror: existing q rows refuse a missing Y; enlarged
  rows refuse a present one.)
- Tag ≠ `im_eq_pi2Gamma_enlarged`, or tag present on a slice not in
  the spec table (no silent generalisation to t16/t17/t18 — each
  needs its own enlarged-Γ screen first, swarm103 §2/§7.6).
- Label flips vs §1 pins: GRH true→false, `certifyResult` 0→1,
  `isoUsed` 0→1, C13 omitted `[269]`→`[]`, t15 `[]`→nonempty,
  `kerDim` s±1, `kerSigmaDim ≠ 0` (row shape §5 survives it in
  principle, but emit is refused until main re-prices: cond1 would no
  longer be automatic and swarm103's verdict was proved at ker σ = 0).
- Basis not exactly the §0 list (name/d/order), basis coords ≠ §1,
  span not full, π₂ ≠ im σ in the Python simulation (§4), duplicate
  or missing element in either enumeration, old π₂(⟨D0⟩) (2 elements)
  substituted for π₂_enlarged.
- Non-basis orbit divisor promoted into the basis (D23/D25 at C13,
  D27/D29/D30 at t15): basis-only definition, §6. Their coords may
  appear only in header relation/calibration text, never in a def.

## 3. Emitted data defs (per slice; names fixed by this spec)

Reuse existing bridge helpers (`combo`, `allCoeffs`, `zero27`, …);
Init.Prelude only, no wholesale Mathlib import, never `native_decide`
(existing bridge discipline).

- `sigmaCols<sfx> : List (List Bool)` — columns of `sigmaMatrix`,
  s columns of length localDim. **C13: reuse the existing
  `sigmaCols13`/`sigmaD0_13`/`zero27` defs; do not re-emit duplicates**
  (same Selmer pin; generator asserts byte-equality with what it would
  emit). t15: new `sigmaCols15` (5×31), `sigmaD0_15`, `zero31` if absent.
- `gammaCoords<sfx>Enlarged : List (List Bool)` — basis coords in
  basis order, each length s: `gammaCoords13Enlarged = [[true,true],
  [true,false]]`; `gammaCoords15Enlarged` = [D0, D3, D6, D9, D15]
  coords per §1. Doc comment names the generators (D0, D5 / D0, D3,
  D6, D9, D15), families, and "basis-only Γ_enlarged, §6 S1c wording".
- `pi2Gamma<sfx>Enlarged : List (List Bool)` — enumeration of
  π₂(Γ_enlarged) = { combo sigmaCols (combo gammaCoordsEnlarged c) :
  c ∈ allCoeffs s }, **sorted lexicographically (false < true),
  nodup**, 4 (C13) / 32 (t15) vectors of length localDim.
- `imSigma<sfx> : List (List Bool)` — enumeration of
  { combo sigmaCols c : c ∈ allCoeffs s }, same sorting, same sizes.
  Emitted as data (not just a theorem RHS) so the headline is a
  list-equality `decide +kernel` can check without re-folding, and so
  a dropped/duplicated element is a visible diff.
- **No `qSet<sfx>Enlarged`, no `testLabels` analogue.** Absence is the
  point; §2 makes presence a refusal, and the header says so.

## 4. Generator-side simulation (before emitting, A1–A6 pattern)

In Python, from input 1 + §1 coords only (not from the artefact's
enumerations): recompute span of basis coords (rank = s), ker σ,
π₂_enlarged and im σ as sets, assert equality and sizes 4/32, assert
D0 calibration `combo sigmaCols d0Coords = sigmaD0`, assert every
theorem in §5 by direct evaluation. Simulate-then-emit: if simulation
fails, refuse; never emit a theorem Python has not verified. `--check`
regenerates from the same inputs and diffs byte-identical, never
writes (existing contract). Mutation gate for the generator slot
(swarm103 §6, binding labels): flip one basis-coord bit, swap D5↔D23
labels, flip one σ/pairing entry, flip `sigmaD0`, break relation A/B
or D0 calibration, wrong sha256, each §2 label flip, qSet supplied,
old-π₂ substitution, drop/duplicate one enumeration element,
non-spanning same-size basis, kerDim s±1 — each must EXIT≠0. (The 14
in-script drop/zero-basis controls of `orbit_cond2.py` are producer
controls, not a substitute.)

## 5. Theorem shapes (per slice; `<t>` = `c13` / `t15`, `<sfx>` = 13 / 15)

All `by decide +kernel`. Statement shapes fixed; proof term is the
generator's only freedom, and it is `decide +kernel` or refuse.

```lean
theorem shape_<t>_enlarged :
    (∀ col ∈ sigmaCols<sfx>, col.length = <localDim>) ∧
    sigmaCols<sfx>.length = <s> ∧
    (∀ v ∈ gammaCoords<sfx>Enlarged, v.length = <s>) ∧
    gammaCoords<sfx>Enlarged.length = <s> ∧
    (∀ v ∈ pi2Gamma<sfx>Enlarged, v.length = <localDim>) ∧
    pi2Gamma<sfx>Enlarged.length = <2^s> ∧ pi2Gamma<sfx>Enlarged.Nodup ∧
    (∀ v ∈ imSigma<sfx>, v.length = <localDim>) ∧
    imSigma<sfx>.length = <2^s> ∧ imSigma<sfx>.Nodup

theorem span_gamma_<t>_enlarged_eq_univ :
    ∀ c ∈ allCoeffs <s>,
      c ∈ (allCoeffs <s>).map (combo gammaCoords<sfx>Enlarged)

theorem cond1_<t>_enlarged :
    ∀ c ∈ allCoeffs <s>, combo sigmaCols<sfx> c = zero<localDim> →
      c ∈ (allCoeffs <s>).map (combo gammaCoords<sfx>Enlarged)

theorem cond2_<t>_im_eq_pi2Gamma_enlarged :
    imSigma<sfx> = pi2Gamma<sfx>Enlarged
```

Notes: `cond1_*_enlarged` keeps the general ker σ ⊆ span Γ_enlarged
statement even though ker σ = 0 at both slices (cond1 was automatic
before enlargement; enlargement buys cond2, swarm103 §1) so the row
shape survives a future kerSigmaDim change — but §2 refuses emit if
kerSigmaDim ≠ 0 until re-priced. Headline is sorted/nodup list
equality, not a ∀-membership paraphrase: it is the finite content of
π₂(Γ_enlarged) = im(σ), from which cond2 for every Y follows at the
S1c layer (§6), not in this file. No theorem mentions q, Y, or
`qSet`; grep for `qSet` in the enlarged sections must return only the
header refusal text. t15 enumeration is 32×31-bit: small, no OOM-shape
risk expected (judgement, phi-t10 precedent); if the serialized check
balloons, split per-row — do not retry the same shape.

## 6. Header ceilings/labels + S1c restatement wording

Header gains two rows (C13-enlarged, t15) in the existing frozen-input
style; every quotable sentence carries its labels whole. Required
header text, verbatim ceilings (generator templates, values filled):

- Both: `tag = im_eq_pi2Gamma_enlarged, q_computed = 0 (no q export,
  no qSet def; generator refuses a supplied qSet — S1b not
  applicable), GRH = true, isoUsed = 0, certifyResult = 0,
  kerDim = kerDimUpper = <s>, kerSigmaDim = 0, Stage-1 not
  true-annihilator, S1a/S1c labelled obligations outside this file.
  Nothing here closes <slice>.` Plus Selmer sha256 (§0), basis list
  with coords, orbit-export sha256, independent-verifier log citation
  (swarm103 §4; until it exists the header must say
  `verifier: OWED — producer self-checked only` and the row is not
  quotable as PASS).
- C13 additionally: `omittedModelBadPrimes = [269] — completeness
  debt stands; if discharge finds dim Sel = 3 this row is void until
  recomputed. Second cond2 route beside landed q_computed row
  cond2_c13 (primary until main decides otherwise); this row deletes
  nothing already landed.`
- t15 additionally: `omittedModelBadPrimes = []`. And: `cond2 halving
  fork retired for cond2 (swarm103); do not quote the subset-diag
  EXIT:4 as cond2 evidence either way.`

S1c restatement (obligations/wiring text, basis-only; swarm103 §3.3).
Exact wording to adopt when main wires either row:

> S1c (enlarged Γ): Γ := Γ_enlarged = ⟨D0, D5⟩ at C13,
> ⟨D0, D3, D6, D9, D15⟩ at t15, where D_d is the orbit divisor with
> u = Φ_d and v explicit per family (A: d | 2t−1, v = 1; B: d | 2t−3,
> v = 2y+1; C: d | 2t, 3 | d, v = 2y^(d/3)+1), identity Φ_d | v² − f_t
> exact over Z, δ-coordinates and sign convention as in
> `drafts/orbit_cond2.py` (δ(D0) = −z calibration). Basis φ(d) ≤ 8 < g
> (12 / 14), so no Mumford reduction is owed; Γ is defined by the
> basis subset only — non-basis orbit divisors (C13 D23, D25; t15
> D27, D29, D30) are relation/calibration checks, not generators.
> 2-saturation of Γ_enlarged holds only via span-full + Selmer
> identification, i.e. GRH-labelled (certifyResult = 0 both slices;
> C13 additionally modulo the [269] debt); 3-saturation is not
> claimed (Coleman log primitivity only, not cond2). With
> π₂(Γ_enlarged) = im(σ) (bridge headline), Stoll cond2 holds for
> every q-set; S1b is not applicable. S1a identification unchanged.

No bare "cond2=1" / "t15 cond2 PASS" anywhere: minimum quotable form
is `tag=im_eq_pi2Gamma_enlarged, GRH=1, Stage-1` (+ `[269]` at C13).

## 7. Serialized Lean acceptance (main agent only)

1. Generator slot (light coding): implement §§1–6, mutation gate §4
   all EXIT≠0 with binding labels, `--check` PASS byte-identical,
   diff vs current bridge touches only header + enlarged sections
   (existing 11-curve rows byte-unchanged; C13 q row untouched).
2. Independent verifier (swarm103 §4) landed first or in parallel;
   header citation updated from OWED before any PASS is quoted.
3. Serialized Lean check, main agent only, one at a time (repo rule):
   bridge file checks EXIT:0; then axioms gate on the four new
   theorems per slice (no `native_decide` axiom, no sorryAx);
   record both logs in `drafts/` per existing naming
   (`check_<date>_cond2_bridge_enlarged.log`, `..._axioms.log`).
4. Only then: status/queue sheets updated (t15 halving fork
   retired-for-cond2, C13 second route, vacuity-screen "only C7"
   headline superseded with dated line), S1c wording §6 adopted in
   obligations text, main decides C13 primary row. Coleman logs of
   new basis generators, δ_class/GRH removal, C13 `[269]` discharge
   remain separate owed lanes (R4/caps = Jason decisions, frozen).

RESULT swarm105_orbit_cond2_lean_bridge_spec tag=im_eq_pi2Gamma_enlarged slices=C13,t15 basis_C13=D0,D5 basis_t15=D0,D3,D6,D9,D15 qSet_refused=1 gammaCoords_pi2GammaEnlarged_imSigma_defs=spec span_cond1_headline_shapes=spec header_ceilings=spec s1c_basis_only_wording=spec lean_run=0 verifier_owed=1 generator_owed=1 delta_paid=0 closes=0 EXIT:0

Friction footer: swarm103 §5 left theorem names "illustrative,
main/generator decides" and the C13 def-name collision unpriced —
`sigmaCols13`/`sigmaD0_13` already exist for the q_computed row, so a
generator slot starting from §5 alone would either duplicate defs
(Lean error, serialized slot burned) or improvise names the S1c text
then can't cite. Smallest fixing rule: a bridge spec fixes def/theorem
names and states reuse-vs-new per def before the generator slot is
staffed. Measure: generator slot diff shows zero renamed/duplicated
existing defs and header/S1c cite the §5 names verbatim.
