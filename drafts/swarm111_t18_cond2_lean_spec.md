# swarm111 — t18 ENLARGED registry extension spec (incl. crack24 generator)

Date: 2026-12-21. Scope ONLY this file. Light only: no git/Lean/GHA/heavy
run by author; one light Python recomputation (EXIT:0, ~7s, `Slice(18)`
orbit coords + exact division of both crack hits) to pin coords below
rather than transcribe them. Pattern: `drafts/swarm105_orbit_cond2_lean_bridge_spec.md`
(spec) + `drafts/swarm107_enlarged_generator_result.md` (implemented
generator, mutations 51/51). New fact since swarm108/109: **crack24**
(`drafts/crack24.py`, EXIT:0 on record in its header) found the missing
generator — deg-14 sparse |coeff|=2 Mumford hit, coords last bit c11=1,
span 10/11 → **11/11** in the computed kernel. This spec is the registry
extension that turns that into a cond2 bridge row. It emits nothing and
closes nothing: H2 OPEN, `delta_paid=0`, `closes=0`, no cond2 statement
at t18 until §§6–7 land. Quotable form only, once landed:
`tag=im_eq_pi2Gamma_enlarged, GRH=1, Stage-1`. Never bare "t18 cond2=1".

## 0. Slice pins (registry entry, exact)

Add `"t18"` to `ENLARGED` in `drafts/gen_cond2_bridge.py` (current
sha256 `6057d16258a1ebbf8db16f73f9c392b24f987c3c2760fd3ab498fa69b94351ff`,
ENLARGED_ORDER `["c13","t15"]` → `["c13","t15","t18"]`; CLI flags
`--t18-enlarged-selmer/-orbit/-q` then come free from the existing
ENLARGED_ORDER loops — no new CLI code). Entry fields, mirroring t15:

```python
"t18": dict(
    key="t18", display="t18", suffix="18", infix="t18", t=18,
    branch="A", local_dim=37, expected_ker_dim=11,
    tag="im_eq_pi2Gamma_enlarged",
    expected_selmer_sha256=(
        "4ae025ab3243c7e11f51ff1558e214041cb7b72a3ac57c5e2ef02b3"
        "ae0c40850"),          # drafts/t18_selmer_fast_v3.json
    expected_omitted=[], expected_iso_used=0, expected_dep_used=0,
    expected_ker_dim_upper=11,
    expected_certify_mode=0, expected_certify_result=0,
    basis=[... §1 ...], basis_coords={... §1 ...},
    nonbasis_coords={... §1 ...},
    orbit_meta={... §1 ...}, mumford_meta={... §2 ...},
    reuse_sigma=False,       # no landed t18 q row; sigma emitted fresh
)
```

Logic as swarm105 §0: basis coords spanning F₂¹¹ ⇒ π₂(Γ_enlarged) =
im(σ) as sets (2048 = 2¹¹ vectors of length 37 each side), cond2 holds
for every q-set Y; **q is not computed, no Y/depth/constancy partition
exists or may be fabricated** (§4 refusals). Unlike C13 there is no
landed t18 q row to stay primary — this would be t18's first cond2 row
by any route; the halving/diag lane (swarm93/96 wrapper defects,
prod-cap Jason decision) is retired *for cond2* only if §§6–7 pass, and
its caps/decisions are not altered by this spec.

## 1. Basis (order fixed; coords pinned, recomputed by author)

Basis-only Γ_enlarged, 11 generators = D0 + 8 orbit + crack21 + crack24:

| # | name | kind | coords (F₂¹¹) |
|---|---|---|---|
| 1 | `D0` | D0 | `[1,1,1,1,0,0,0,1,0,0,0]` (= export `d0Coords`; pin explicitly, do not use the t15 read-from-export exception) |
| 2 | `D3` | orbit B/C, φ=2 | `[1,1,1,0,0,1,1,0,1,0,0]` |
| 3 | `D5` | orbit A, φ=4 | `[1,0,0,0,0,0,0,0,0,0,0]` |
| 4 | `D6` | orbit C, φ=2 | `[0,0,1,0,0,0,0,0,0,0,0]` |
| 5 | `D7` | orbit A, φ=6 | `[1,1,0,0,0,0,0,0,0,0,0]` |
| 6 | `D9` | orbit C, φ=6 | `[1,1,0,0,0,1,0,0,1,0,0]` |
| 7 | `D11` | orbit B, φ=10 | `[0,0,1,1,1,0,0,1,1,0,0]` |
| 8 | `D12` | orbit C, φ=4 | `[0,0,0,1,0,0,0,0,0,0,0]` |
| 9 | `D18` | orbit C, φ=6 | `[0,0,0,0,1,0,0,0,0,0,0]` |
| 10 | `crack21_deg14` | Mumford deg 14 | `[1,0,0,1,0,1,1,1,0,1,0]` |
| 11 | `crack24_deg14` | Mumford deg 14 | `[1,1,1,1,1,1,1,1,1,0,1]` (c11=1: the closing direction, swarm108 §2 test) |

Provenance: rows 1–9 are swarm108's greedy basis (orbit+D0 span 9,
re-derived by author via `Slice(18)`, D0 calibration asserted in-run);
row 10 is swarm109's adjudicated record; row 11 is crack24's hit.
Author re-verified exact division `u | v² − f₁₈` over Z (remainder 0)
and coords for rows 10–11 in-run. Every basis element except row 11 has
c11=0 (span of rows 1–10 is exactly `{c : c11=0}`, swarm108 §2), so
row 11 is load-bearing and its removal/substitution must refuse (§4).

Non-basis checks only (coords may appear in header/relation text, never
in a def, never promoted): `D33 = [0,0,1,0,1,1,1,0,0,0,0]` (B, φ=20),
`D35 = [1,0,1,1,0,0,0,1,0,0,0]` (A, φ=24),
`D36 = [0,0,0,0,0,1,0,0,0,0,0]` (C, φ=12), and
`crack21_deg15 = [0,1,0,0,0,1,1,1,0,1,0]` (swarm109 recomputed vector;
the crack21 header vector `[0,1,0,0,1,0,1,0,0,0,0]` is a known
transcription error and must refuse if supplied — §4 mutation).
`orbit_meta` = all 11 orbit divisors
`{"3":(["B","C"],2),"5":(["A"],4),"6":(["C"],2),"7":(["A"],6),
"9":(["C"],6),"11":(["B"],10),"12":(["C"],4),"18":(["C"],6),
"33":(["B"],20),"35":(["A"],24),"36":(["C"],12)}` — note this is the
full orbit set (basis ∪ non-basis), as at C13/t15, so relations A/B
(§3) still close over it. Basis degrees: max φ(d)=10 (D11), Mumford
deg 14, both < g=17, so no Mumford reduction is owed for any basis
generator (S1c wording §5); non-basis φ up to 24 is calibration only.

## 2. Schema extension the t18 entry forces (the real work)

C13/t15 basis is D0 + orbit divisors only; three places in the current
generator hard-assume that and will break or silently mislabel t18.
The extension must generalise them by generator *kind*, with C13/t15
behaviour byte-identical (regression gate §6.1):

1. **`validate_enlarged` orbit block**: currently requires artefact
   `orbit` dict keys = `orbit_meta` keys and checks
   d/families/phi/coords/pairing per entry, then relations A/B over
   `orbit_meta`. For t18 the two Mumford generators are not orbit
   divisors: they must live in a separate artefact block (§3) checked
   against a new registry field, e.g.
   `mumford_meta={"crack21_deg14": dict(u=[...], v=[...]),
   "crack24_deg14": dict(u=[...], v=[...])}` with (u,v) pinned exactly
   (low→high): crack21 u=`[1,1,0,1,0,0,1,-1,0,0,0,1,0,0,1]`,
   v=`[-1,0,-2,-4,0,-2,0,0,-2,0,0,0,2,-2]` (swarm109 §1);
   crack24 u=`[1,0,0,0,0,0,2,0,1,0,-1,-1,1,-1,1]`,
   v=`[7,6,2,0,2,2,12,8,8,4,-2,-8,0,-2]` (crack24 header).
   Generator re-checks, in Python, from pins alone: u monic deg 14,
   deg v = 13, exact division `v² − f₁₈ = u·q` over Z (integer
   convolution; f₁₈ coeffs `[1]+[4]*35`), pairing = σ·coords.
   Coords themselves are *not* re-derived by the generator (no local
   log in the generator — same division of labour as orbit coords);
   coords provenance is the verifier artefact (§3), cross-checked
   against §1 pins. Relations A/B run over `orbit_meta` only —
   Mumford generators must not enter either sum.
2. **`enlarged_section` family annotation**: `fams` does
   `spec['orbit_meta'][b[1:]]` for every non-D0 basis name — KeyError /
   garbage for `crack21_deg14`. Generalise to a per-basis annotation
   sourced from kind: orbit → `D11 (B, phi=10)`, Mumford →
   `crack24_deg14 (Mumford deg 14, u|v^2-f_18 exact)`, D0 bare.
   C13/t15 annotation strings must not change by one byte.
3. **Header rows** (`header_text` enlarged block + module docstring
   lines 56–66): currently enumerate C13/t15 bases in prose. Add the
   t18 row (§5 ceilings) and update the docstring slice list; the
   C13/t15 header text must stay byte-identical when t18 flags are
   absent, and unchanged-but-for-appended-t18-row when present.

No other generator change is authorised by this spec: `simulate_enlarged`,
enumeration sorting, atomic write, `--check`, and the E1–E5 refusal
labels are reused as-is. In particular do not add a t18 q/halving path,
do not touch `CURVES`/`ORDER`, and do not generalise to t16/t17/C19
(each still needs its own screen; C19 additionally blocked on
isoUsed=1, swarm108 §3).

## 3. Inputs (two, both sha256-pinned; refuse on any mismatch)

1. **Selmer export** `drafts/t18_selmer_fast_v3.json`, pin §0, passed
   via `--t18-enlarged-selmer` and hash-checked (never a transcribed
   pin). Generator re-derives: `kerDim = kerDimUpper = 11`,
   `sigmaMatrix` (37×11), `sigmaD0`, `d0Coords` (§1 row 1),
   `kerSigmaDim = 0`, `isoUsed = depUsed = 0`,
   `certifyMode = certifyResult = 0` (provenance block),
   `omittedModelBadPrimes = []`, branch A, 37 distinct testLabels.
2. **Verifier artefact** (owed, §6.2 — does not exist yet; swarm108 §4
   item 3): independent verifier output, schema string pinned in both
   spec and artefact before either slot is staffed (swarm107 friction
   rule). Required shape: extend `swarm105_orbit_cond2_verify/v1`
   semantics to a new schema, e.g. `swarm111_t18_enlarged_verify/v1`,
   with `imports_orbit_coords_or_cond2 = 0`, `mutations_rejected ≥ 1`,
   and `slices["18"]` carrying: labels exactly
   `{GRH:1, certifyResult:0, isoUsed:0, omittedModelBadPrimes:[],
   q_computed:0, tag:"im_eq_pi2Gamma_enlarged"}`, t/branch/kerDim/
   local_dim/export_sha256/d0_coords/sigmaD0 agreeing with input 1,
   `basis` = §1 name list in order, `basis_coords` + `coords` for all
   basis + non-basis names (§1 values), `orbit` block for the 11 orbit
   divisors (d/families/phi/coords/pairing), `mumford` block for
   crack21_deg14/crack24_deg14/crack21_deg15 (u, v, coords, pairing;
   exact-division quotient q recorded so `v²−f₁₈ = u·q` is checkable
   by convolution alone, swarm109 rule), `pi2_enlarged`/`im_sigma`
   enumerations, and verdict fields `span_enlarged=11`,
   `pi2_eq_im_sigma=1`, `cond1_enlarged=1`,
   `cond2_vacuous_enlarged=1`. The verifier must recompute coords from
   (u,v)/orbit data independently (not import `orbit_coords`/
   `orbit_cond2`/`mumford_gap` coords paths — crack24's own in-run
   assertion is producer self-check, not verification), and must
   adjudicate crack21_deg15 to the swarm109 vector. Generator
   cross-checks every field against input 1, §1 pins, and its own
   re-derivation; the artefact is never trusted for span/π₂/im-σ.

## 4. Refusal rules (binding, labelled E1–E5; EXIT≠0, no partial write)

All swarm105 §2 / swarm107 refusals, instantiated at t18, plus the
Mumford-specific ones. Each must be a labelled mutation (§6.3):

- **qSet supplied**: `--t18-enlarged-q`, or any `qSet`/`Y`/
  `cond2_tag="q_computed"` field in either input, or `q_computed≠0`.
  S1b stays not-applicable; attaching the t18 halving Y (if a diag run
  ever produces one) to this row re-imports the retired obligation.
- Tag ≠ `im_eq_pi2Gamma_enlarged`; slice outside
  `{c13,t15,t18}` (t16/t17/C19 still refused — no silent generalisation
  in either direction: adding t18 must not loosen the others).
- Label flips vs §0: GRH 1→0, certify 0/0→anything, isoUsed/depUsed
  0→1, omitted `[]`→nonempty, kerDim/kerDimUpper ≠ 11,
  kerSigmaDim ≠ 0 (refuse until main re-prices, swarm105 §2),
  branch ≠ A, localDim ≠ 37, wrong Selmer sha256, wrong artefact
  schema/independence/mutations header.
- Basis not exactly §1 (names/order/kinds), any basis coord ≠ §1,
  D0 coords ≠ export `d0Coords`, span rank ≠ 11, π₂ ≠ im σ in
  simulation, enumeration drop/duplicate, old π₂(⟨D0⟩) (2 elements)
  or span-10 π₂ (1024 elements, the pre-crack24 index-2 subspace)
  substituted for π₂_enlarged (2048).
- Non-basis promotion: D33/D35/D36/crack21_deg15 in the basis list;
  crack21_deg15 with the wrong header coords
  `[0,1,0,0,1,0,1,0,0,0,0]` anywhere in the artefact.
- Mumford drift: u/v ≠ §2 pins (including v sign flip — `(u,−v)` is
  the involuted divisor; coords are u-only, but the pin is exact so a
  sign flip is drift, refuse rather than silently accept), u non-monic
  or deg ≠ 14, exact division fails, pairing ≠ σ·coords, Mumford
  generator appearing in the artefact `orbit` block or in a relation
  A/B sum, orbit divisor appearing in the `mumford` block.
- Enlarged-only emit (no q curves in the same emit), as existing E3.
  (`reuse_sigma=False`, so no C13-style reuse gate applies; instead
  refuse if `sigmaCols18`/`sigmaD0_18`/`zero37` would collide with an
  existing def in the same emit — none exists today, assert it.)

## 5. Emitted defs, theorems, header ceilings, S1c wording

Defs (names fixed here; Init.Prelude only, no wholesale Mathlib, never
`native_decide`): fresh `sigmaCols18` (11 cols × 37), `sigmaD0_18`,
`zero37` (if absent), `gammaCoords18Enlarged` (§1 coords in basis
order), `pi2Gamma18Enlarged` and `imSigma18` (sorted lexicographic,
nodup, 2048 vectors of length 37 each). **No `qSet18Enlarged`, no
testLabels analogue**; `qSet` occurs in the t18 section zero times
(header refusal text only). Size warning, priced now: the two
enumerations are ~4096 lines of 37-bit vectors — 64× the t15 row.
`decide +kernel` on the headline/span/cond1 theorems (§5 shapes) is
the acceptance risk (phi-t10 precedent); §7 prices the check and
pre-registers the split fallback. Do not shrink the row by emitting
only one enumeration or a ∀-membership paraphrase without main
re-pricing — the sorted-list equality is the headline (swarm105 §5).

Theorems (all `by decide +kernel`, shapes verbatim from swarm105 §5
with `<t>=t18`, `<sfx>=18`, s=11, localDim=37, 2^s=2048):
`shape_t18_enlarged`, `span_gamma_t18_enlarged_eq_univ`,
`cond1_t18_enlarged`, `cond2_t18_im_eq_pi2Gamma_enlarged`
(`imSigma18 = pi2Gamma18Enlarged`). No theorem mentions q/Y/`qSet`.

Header t18 row, verbatim ceilings (values filled by generator):
`tag = im_eq_pi2Gamma_enlarged, q_computed = 0 (no q export, no qSet
def; generator refuses a supplied qSet — S1b not applicable), GRH = 1,
isoUsed = 0, depUsed = 0, certifyMode = certifyResult = 0, kerDim =
kerDimUpper = 11, kerSigmaDim = 0, omittedModelBadPrimes = [],
Stage-1 not true-annihilator, S1a/S1c labelled obligations outside
this file. Basis D0,D3,D5,D6,D7,D9,D11,D12,D18 (orbit) +
crack21_deg14 + crack24_deg14 (Mumford deg 14, u|v^2-f_18 exact);
non-basis D33,D35,D36,crack21_deg15 are relation/calibration checks,
not generators. Nothing here closes t18.` Plus Selmer sha256 (§0),
basis coords (§1), artefact sha256, verifier citation — until §6.2
lands the header must say `verifier: OWED — producer self-checked
only` and the row is not quotable as PASS.

S1c restatement (basis-only; adopt when main wires the row):

> S1c (enlarged Γ, t18): Γ := Γ_enlarged = ⟨D0, D3, D5, D6, D7, D9,
> D11, D12, D18, crack21_deg14, crack24_deg14⟩, where D_d is the orbit
> divisor with u = Φ_d and v explicit per family (A: d | 35, v = 1;
> B: d | 33, v = 2y+1; C: d | 36, 3 | d, v = 2y^(d/3)+1) and the two
> crack generators are the Mumford pairs (u, v) pinned in swarm111 §2,
> identity u | v² − f₁₈ exact over Z in all cases, δ-coordinates and
> sign convention as in `drafts/orbit_cond2.py` (δ(D0) = −z
> calibration). Basis degrees φ(d) ≤ 10 and Mumford deg 14, all
> < g = 17, so no Mumford reduction is owed; Γ is defined by the basis
> subset only — D33, D35, D36, crack21_deg15 are relation/calibration
> checks, not generators. 2-saturation of Γ_enlarged holds only via
> span-full + Selmer identification, i.e. GRH-labelled
> (certifyResult = 0); 3-saturation is not claimed (Coleman log
> primitivity only, not cond2). With π₂(Γ_enlarged) = im(σ) (bridge
> headline), Stoll cond2 holds for every q-set; S1b is not applicable.
> S1a identification unchanged.

## 6. Generator-side acceptance (light; before any Lean)

1. **Regression**: canonical swarm107 command `--check` against the
   landed bridge PASS byte-identical; canonical C13+t15 enlarged
   staging emit byte-identical to
   `drafts/swarm107_h2_stoll_cond2_bridge_enlarged.lean`
   (sha256 `de60d0e1…6389`) — proves §2 generalisation changed no
   existing byte. Diff of the t18 staging emit vs that file touches
   only header (appended t18 row) + t18 section; existing rows
   byte-unchanged, zero duplicated def/theorem names (`uniq -d` empty).
2. **Verifier artefact** (§3 input 2) landed first or in parallel,
   EXIT:0, its own mutations all rejected; header citation updated
   from OWED before any PASS is quoted. Producer (crack24) self-check
   alone never suffices.
3. **Mutation gate** (extend `drafts/swarm107_enlarged_mutations.py`
   or a swarm111 sibling; every §4 bullet a labelled mutation, all
   EXIT≠0): flip one basis-coord bit (each kind), flip crack24 c11
   1→0, swap crack24↔crack21_deg15 labels, supply crack21_deg15 header
   coords, flip one u/v coefficient, v sign flip, break exact
   division, Mumford-in-orbit-block, Mumford-in-relation-sum, flip one
   σ/pairing entry, flip sigmaD0, break relation A/B or D0 calibration,
   wrong sha256 (either input), each label flip, qSet supplied (CLI +
   field), old-π₂ and span-10-π₂ substitution, enumeration
   drop/duplicate, non-spanning same-size basis (e.g. crack24 replaced
   by D33), kerDim 11±1, t16/t17/C19 slice refusal still firing.
4. **Simulation**: generator recomputes span rank 11, π₂ = im σ
   (2048 each), D0 calibration, and all four §5 theorems by direct
   evaluation before emitting; `--check` on the t18 staging emit PASS
   byte-identical, never writes. Staging only — bridge not edited in
   place; main promotes by regenerating (swarm107 pattern), with the
   full canonical command + expected sha256 recorded in the result
   sheet.

## 7. Serialized Lean acceptance (main agent only)

1. Promote by regenerating with `--t18-enlarged-selmer
   drafts/t18_selmer_fast_v3.json --t18-enlarged-orbit <artefact>`
   added to the swarm107 canonical command; record sha256.
2. Serialized Lean check, main agent only, one at a time (repo rule),
   or the approved per-target GHA heavy slot with RESULT+EXIT in
   slot.log: bridge EXIT:0, then axioms gate on the four t18 theorems
   (expect no axioms beyond the existing bridge profile; no
   `native_decide` axiom, no sorryAx). Log names:
   `drafts/check_<date>_cond2_bridge_enlarged_t18.log` + `..._axioms.log`.
   **Size risk pre-registered**: s=11 enumerations are 64× t15; if the
   check OOMs/times out, do not retry the same shape — split the t18
   section per-theorem/per-row (phi-t10 precedent) or move the check
   to a GHA heavy slot, main's call, caps frozen. A failed check is
   reported as failed, not as cond2 evidence either way.
3. Only after both EXIT:0: status/queue sheets updated (t18 cond2 row
   landed enlarged-route, halving fork retired-for-cond2, swarm108
   gap-1 headline superseded with dated line), S1c wording §5 into
   obligations. Still owed, separate lanes: Coleman logs of the 11
   basis generators (incl. crack21/crack24), saturation beyond
   span-full, delta_class/GRH removal (certify at t18), crack21
   docstring coords correction (swarm109 §3). None is discharged by
   this row; `delta_paid` stays 0 until delta_class pays.

RESULT swarm111_t18_cond2_lean_spec tag=im_eq_pi2Gamma_enlarged slice=t18 s=11 localDim=37 basis=D0,D3,D5,D6,D7,D9,D11,D12,D18,crack21_deg14,crack24_deg14 crack24_coords=[1,1,1,1,1,1,1,1,1,0,1] c11=1 span=11/11 pi2_eq_im=2048 selmer_sha256=4ae025ab3243c7e11f51ff1558e214041cb7b72a3ac57c5e2ef02b3ae0c40850 qSet_refused=1 schema_extension=mumford_meta+kind_annotation+header_row verifier_owed=1 generator_owed=1 lean_run=0 delta_paid=0 closes=0 EXIT:0

Friction footer: the swarm105/107 pattern silently assumed every
enlarged basis is D0 + orbit divisors, so "add t18 to the registry"
looks like a one-dict change but actually breaks in three places
(validate orbit block, section family annotation, header prose) the
moment a basis contains a non-orbit Mumford generator — and t18's
closing generator is exactly that, as t17's would be. Smallest fixing
rule: enlarged-registry entries declare each basis generator's kind
(D0/orbit/Mumford) with kind-specific pins, and generator code branches
on kind, never on name shape (`b[1:]` parsing). Measure: t18 generator
slot diff shows kind-branching in exactly the three §2 sites, C13/t15
staging byte-identical, and the next non-orbit basis (t17) needs only
a registry entry + artefact, no generator surgery.
