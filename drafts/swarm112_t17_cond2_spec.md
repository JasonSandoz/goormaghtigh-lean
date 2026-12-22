# swarm112 — t17 ENLARGED registry extension spec (crack30 basis, iso-gated)

Date: 2026-12-21. Scope ONLY this file. Light only: no git/Lean/GHA/heavy
run by author; one light Python recomputation (EXIT:0, exact division of
all four Mumford pairs below, F2 rank/relations, sigma pairings and
pi2/im-sigma enumeration from `drafts/t17_selmer_fast_v3.json`) to pin
coords rather than transcribe them. Pattern: `drafts/swarm111_t18_cond2_lean_spec.md`
(mirrored), on the generator as landed for t18 (`drafts/gen_cond2_bridge.py`
sha256 `445129f936c1a6a62e0c459bd8d4e748129d815cbd725cb3bb75187fd4d79b83`,
ENLARGED_ORDER `["c13","t15","t18"]`, kind-tagged generators + `mumford_meta`
already implemented). New fact since swarm108: **crack30** (`drafts/crack30.py`
header Result, EXIT:0, 159.7s) found the missing x4=1 generator — deg-8
Mumford hit, coords `[1,1,1,1,0]`, span 4/5 → **5/5 in the computed kernel**,
plus a second raising deg-12 hit and one non-raising deg-12 hit.

**Ceiling that dominates everything below: t17 is iso-gated, unlike t18.**
Current export `drafts/t17_selmer_fast_v3.json` (sha256
`7c4f7f18f98d12ada29b63b87712fd05d5e5925baeb601dda063ae1268808769`) carries
`isoUsed=2`, `kerDim=5`, `kerDimUpper=7`, `certifyMode=certifyResult=0`
(GRH-conditional ambient), `depUsed=0`, `omittedModelBadPrimes=[]`,
branch A, genus 16, `stollSigma.localDim=35`, `kerSigmaDim=0`, cond1=1.
Route A v4 already ran and failed to discharge (GHA 50896493486,
exactTests=63, exactCertAccepted=0; `drafts/swarm111_t17_iso_failure_diag.md`:
0/63 most likely genuine, Route A as designed dead, diag slot owed before
any Route B cap decision). So this spec emits nothing, staffs no emit, and
closes nothing: H2 OPEN, `delta_paid=0`, `closes=0`, **no cond2 statement
at t17, quotable or otherwise, until §6.0 (iso discharge) + §§6–7 land**.
In particular the generator's existing hard refusals (`kerDimUpper != s`,
artefact label `isoUsed != 0` in `validate_enlarged`) are correct and must
NOT be generalised away to admit the v3 export: a registry entry pinned to
the v3 sha256, or `expected_iso_used=2` / `expected_ker_dim_upper=7` in an
enlarged entry, is a refusal-rule violation (§4), not an implementation
option. True Selmer could be larger than the computed kernel (up to
kerDimUpper 7); full span in the computed kernel does not give
pi2 = im(sigma_true). Quotable form only, once every gate lands:
`tag=im_eq_pi2Gamma_enlarged, GRH=1, Stage-1`. Never bare "t17 cond2=1",
never bare kerDim=5 as exact s while isoUsed=2.

## 0. Slice pins (registry entry template, exact; sha256 deliberately unpinned)

Add `"t17"` to `ENLARGED` in `drafts/gen_cond2_bridge.py` **only in the
same change that pins an isoUsed=0 re-export** (§6.0); ENLARGED_ORDER
`["c13","t15","t18"]` → `["c13","t15","t17","t18"]` (t-order; CLI flags
`--t17-enlarged-selmer/-orbit/-q` then come free from the existing
ENLARGED_ORDER loops — no new CLI code). Entry fields, mirroring t18:

```python
"t17": dict(
    key="t17", display="t17", suffix="17", infix="t17", t=17,
    branch="A", local_dim=35, expected_ker_dim=5,
    tag="im_eq_pi2Gamma_enlarged",
    expected_selmer_sha256=(
        "<isoUsed=0 re-export sha256 — TBD at discharge; "
        "the v3 pin 7c4f7f18...8769 must REFUSE>"),
    expected_omitted=[], expected_iso_used=0, expected_dep_used=0,
    expected_ker_dim_upper=5,
    expected_certify_mode=0, expected_certify_result=0,
    expected_artefact_schema="swarm112_t17_enlarged_verify/v1",
    verifier_citation=(
        "drafts/swarm112_t17_enlarged_recompute.py (artefact "
        "generated from recompute; independent verifier OWED)"),
    basis=[... §1 ...], generators=[... §1 kinds ...],
    basis_coords={... §1 ...}, nonbasis_coords={... §1 ...},
    orbit_meta={... §1 ...}, mumford_meta={... §2 ...},
    reuse_sigma=False,       # no landed t17 q row; sigma emitted fresh
)
```

The §1 coords are pinned relative to the **v3 computed kernel basis**.
They carry over to the discharged row only if the isoUsed=0 re-export
preserves, value-for-value: kerDim=5, localDim=35, branch A,
`d0Coords=[1,0,1,0,0]`, kerSigmaDim=0, omitted=[], depUsed=0,
certify 0/0 — and the verifier artefact (§3) re-derives every §1 coord
against that export. If discharge lands kerDim≠5 (bounded by old
kerDimUpper=7; swarm110 §6), or d0Coords/coords move, this spec is void
as pinned: re-pin basis/coords/sha256 in a dated successor spec before
staffing the generator slot; do not edit pins silently to fit. A sigma
change with coords preserved is main-re-price + artefact recompute, not
a silent accept.

Logic as swarm105 §0 / swarm111 §0, conditional on §6.0: basis coords
spanning F2^5 ⇒ pi2(Gamma_enlarged) = im(sigma) as sets (32 = 2^5 vectors
of length 35 each side; author-enumerated from v3 sigma, §1), cond2 holds
for every q-set Y; **q is not computed, no Y/depth/constancy partition
exists or may be fabricated** (§4 refusals). There is no landed t17 q row
to stay primary — this would be t17's first cond2 row by any route; the
halving lane (exclusion set now 0 in the computed kernel, was 16 at
span 4/5, 30 under <D0>) is retired *for cond2* only if §§6–7 pass, and
its caps/decisions are not altered by this spec. No N ceiling is set,
raised, or needed by this spec (stale N=8170 stays banned).

## 1. Basis (order fixed; coords pinned, recomputed by author)

Basis-only Gamma_enlarged, 5 generators = D0 + 2 orbit + crack21_deg16 +
crack30_deg8 (crack30's deg-8 hit is the basis generator: smallest degree,
first raising hit; the deg-12 raising hit is a non-basis check, §1 below):

| # | name | kind | coords (F2^5) |
|---|---|---|---|
| 1 | `D0` | D0 | `[1,0,1,0,0]` (= export `d0Coords`; pin explicitly, do not use the t15 read-from-export exception) |
| 2 | `D3` | orbit A, phi=2 | `[1,0,0,0,0]` |
| 3 | `D11` | orbit A, phi=10 | `[1,1,0,0,0]` |
| 4 | `crack21_deg16` | Mumford deg 16 | `[1,1,0,0,1]` |
| 5 | `crack30_deg8` | Mumford deg 8 | `[1,1,1,1,0]` (x4=1: the closing direction, swarm108 §2 test) |

Provenance: rows 1–4 are swarm108's greedy basis (span 4/5, span exactly
`{x : x4=0}` with x4 = 4th coordinate, index 3); row 5 is crack30 raising
hit 1. Author re-verified in-run: exact division `u | v^2 - f_17` over Z
(remainder 0, integer quotient) for rows 4–5 and both non-basis Mumford
pairs; rank rows 1–4 = 4, rank rows 1–5 = 5; every basis element except
row 5 has x4=0, so row 5 is load-bearing and its removal/substitution
must refuse (§4); D0 calibration `combo(sigmaCols, d0Coords) = sigmaD0`
against v3 sigma; pi2 = im sigma = 32 vectors of length 35 from v3 sigma
+ §1 coords. Coords themselves are producer/verifier-artefact provenance
(§3), as at t18 — the generator does not re-derive them (no local log in
the generator).

Non-basis checks only (coords may appear in header/relation text, never
in a def, never promoted): `D31 = [1,0,1,0,0]` (B, phi=30; = D0 coords),
`D33 = [1,1,1,0,0]` (A, phi=20),
`crack30_deg12_alt = [1,0,1,1,1]` (Mumford deg 12, crack30 raising hit 2,
x4=1 — alternate closing generator, calibration only; swapping it into
the basis is a different Gamma and must refuse, §4), and
`crack30_deg12_nonraising = [1,1,1,0,1]` (Mumford deg 12, x4=0).
`orbit_meta` = all 4 orbit divisors
`{"3":(["A"],2),"11":(["A"],10),"31":(["B"],30),"33":(["A"],20)}` — the
full orbit set (basis ∪ non-basis), as at C13/t15/t18, so relations A/B
still close over it; author-verified: A-sum D3+D11+D33 = `[1,0,1,0,0]` =
d0Coords, B-sum D31 = d0Coords. Families at t=17 per `orbit_coords.py`:
A: d | 33, v=1; B: d | 31, v=2y+1; C: d | 34 with 3 | d — empty at t17,
no C divisor exists or may be invented. Basis degrees: max phi(d)=10
(D11), Mumford deg 8 and deg 16 = g; deg 16 is genus-degree, **not**
< g — do not copy t18's "all < g" wording. No Mumford reduction is owed
for the basis pairs as stated (u monic, deg v < deg u ≤ g), but the S1c
wording (§5) must say deg ≤ g, and Coleman-log primitivity for the
deg-16 generator is a separate owed lane. Non-basis phi=30 (D31) > g is
calibration only.

Pairings (author-recomputed from v3 sigmaMatrix, `pairing = sigma·coords`,
length 35; artefact must reproduce these against the discharged export
if sigma is preserved, §0): D0/D31 = sigmaD0 with support at indices
22,23,25,26,27; D3 support 27,34; D11 support 21,25;
crack21_deg16 support 21,22,24,26,27,28,30,34;
crack30_deg8 support 22,25,27,28,34; D33 support 21,22,23,25,27,34;
crack30_deg12_alt support 21,24,25,27,28,33,34;
crack30_deg12_nonraising support 21,23,24,25,27,28,32.
(0-based indices into the length-35 vector; full vectors live in the
artefact, not transcribed here.)

## 2. Schema extension the t17 entry forces (small; t18 did the heavy part)

Unlike t18, the kind machinery already exists (`generators` kind tags,
`mumford_meta`, kind-branched annotation). Three hard-coded t18 assumptions
remain and will mislabel t17; generalise them by spec fields, with
C13/t15/t18 behaviour byte-identical (regression gate §6.1):

1. **`header_text` Mumford block**: currently fires on
   `spec.get("mumford_meta")` and prints t18's literal text
   (`kerDim = kerDimUpper = 11`, basis `D0,D3,...,D18 + crack21_deg14 +
   crack24_deg14`, non-basis `D33,D35,D36,crack21_deg15`, swarm111
   verifier line). For t17 every literal is wrong. Generalise to derive
   from the spec (basis/non-basis name lists, `expected_ker_dim`,
   `verifier_citation`, halving-retirement line only where priced) or
   branch explicitly on `spec["key"]`; t18's emitted header bytes must
   not change.
2. **`enlarged_section` non-basis sentence**: currently
   `non-basis D33,D35,D36,crack21_deg15 are ...` whenever `mumford_meta`
   is present. Derive the non-basis name list from
   `nonbasis_coords` keys (insertion order = §1 order:
   D31,D33,crack30_deg12_alt,crack30_deg12_nonraising) for every slice;
   C13/t15 (no `mumford_meta`) and t18 strings byte-identical.
3. **Docstring / registry comment**: module docstring enlarged paragraph
   and the ENLARGED comment ("Exactly three slices; no silent
   generalisation to t16/t17/C19") must be updated to name t17, its
   basis, its artefact schema, and the iso gate; t16/C19 remain refused
   (C19 additionally isoUsed=1 + span 5/6, crack30 kill for its box).

`mumford_meta` pins (u, v low→high, exact; generator re-checks from pins
alone: u monic of stated degree, deg v = degree−1 with v[-1]≠0, exact
division `v^2 - f_17 = u·q` over Z by integer convolution, f_17 coeffs
`[1]+[4]*33`, pairing = sigma·coords; relations A/B over `orbit_meta`
only — Mumford generators never enter either sum):

```python
mumford_meta={
    "crack21_deg16": dict(
        degree=16, basis=True,
        u=[1,0,-1,0,1,0,-1,0,1,1,-1,-1,1,1,-1,-1,1],
        v=[3,2,-2,-2,0,0,-2,-2,2,4,0,-4,0,2,-2,-4]),
    "crack30_deg8": dict(
        degree=8, basis=True,
        u=[1,-1,-2,1,2,0,-1,0,1],
        v=[5,-4,-10,10,16,0,-8,-6]),
    "crack30_deg12_alt": dict(
        degree=12, basis=False,
        u=[1,1,2,0,0,-2,-1,-2,0,0,2,1,1],
        v=[-9,-6,-8,6,4,10,4,8,-4,-6,-10,-2]),
    "crack30_deg12_nonraising": dict(
        degree=12, basis=False,
        u=[2,2,1,1,1,0,-1,-1,0,1,0,0,1],
        v=[1,-2,-4,0,4,4,4,4,4,0,-4,-4])},
```

Author-verified quotients q (artefact records q so `v^2-f_17 = u·q` is
checkable by convolution alone, swarm109 rule): crack21_deg16 q length
18, crack30_deg8 q length 26, both deg-12 q length 22; all integer,
remainder 0. The existing `crack21_deg15` wrong-header-coords special
case in `validate_enlarged` is keyed on that name being in `mumford_meta`
and correctly does not fire at t17 — leave it; do not add a t17 analogue
(no known transcription-error vector exists at t17).

No other generator change is authorised by this spec: `validate_enlarged`
refusal logic (incl. the iso/kerDimUpper hard gates), `simulate_enlarged`,
enumeration sorting, atomic write, `--check`, and the E1–E5 refusal labels
are reused as-is. In particular do not add a t17 q/halving path, do not
touch `CURVES`/`ORDER`, and do not generalise to t16/C19.

## 3. Inputs (two, both sha256-pinned at staffing time; refuse on any mismatch)

1. **Selmer export**: the isoUsed=0 re-export from §6.0 (path/sha256 TBD
   there; **not** `drafts/t17_selmer_fast_v3.json`), passed via
   `--t17-enlarged-selmer` and hash-checked against the §0 pin (never a
   transcribed pin). Generator re-derives: `kerDim = kerDimUpper = 5`,
   `sigmaMatrix` (35×5), `sigmaD0`, `d0Coords` (§1 row 1),
   `kerSigmaDim = 0`, `isoUsed = depUsed = 0`,
   `certifyMode = certifyResult = 0` (provenance block),
   `omittedModelBadPrimes = []`, branch A, 35 distinct testLabels.
2. **Verifier artefact** (owed, §6.2 — does not exist yet): independent
   verifier output, schema string pinned in both spec and artefact
   before either slot is staffed (swarm107 friction rule). Required
   shape: `swarm112_t17_enlarged_verify/v1`, with
   `imports_orbit_coords_or_cond2 = 0`, `mutations_rejected ≥ 1`, and
   `slices["17"]` carrying: labels exactly
   `{GRH:1, certifyResult:0, isoUsed:0, omittedModelBadPrimes:[],
   q_computed:0, tag:"im_eq_pi2Gamma_enlarged"}`, t/branch/kerDim/
   local_dim/export_sha256/d0_coords/sigmaD0 agreeing with input 1,
   `basis` = §1 name list in order, `basis_coords` + `coords` for all
   basis + non-basis names (§1 values), `orbit` block for the 4 orbit
   divisors (d/families/phi/coords/pairing), `mumford` block for
   crack21_deg16/crack30_deg8/crack30_deg12_alt/
   crack30_deg12_nonraising (u, v, q, coords, pairing), `pi2_enlarged`/
   `im_sigma` enumerations (32 each, length 35), and verdict fields
   `span_enlarged=5`, `pi2_eq_im_sigma=1`, `cond1_enlarged=1`,
   `cond2_vacuous_enlarged=1`. The verifier must recompute coords from
   (u,v)/orbit data independently (not import `orbit_coords`/
   `orbit_cond2`/`mumford_gap` coords paths — crack30's own in-run
   assertion is producer self-check, not verification), against the
   discharged export, not v3. Generator cross-checks every field against
   input 1, §1 pins, and its own re-derivation; the artefact is never
   trusted for span/pi2/im-sigma.

## 4. Refusal rules (binding, labelled E1–E5; EXIT≠0, no partial write)

All swarm105 §2 / swarm107 / swarm111 §4 refusals, instantiated at t17,
plus the iso-specific ones. Each must be a labelled mutation (§6.3):

- **Iso gate (the t17-specific wall)**: Selmer input with `isoUsed≠0` or
  `kerDimUpper≠5` — in particular the v3 export itself
  (sha256 `7c4f7f18...8769`, isoUsed=2, kerDimUpper=7) supplied as the
  enlarged Selmer input must refuse even if every other field matches;
  artefact label `isoUsed≠0`; registry entry with
  `expected_iso_used≠0` or `expected_ker_dim_upper≠5` (code-review
  refusal: never land such an entry). Weakening `validate_enlarged`'s
  `kerDimUpper != s` or `want_labels isoUsed: 0` checks to admit t17 is
  out of scope and must refuse at review.
- **qSet supplied**: `--t17-enlarged-q`, or any `qSet`/`Y`/
  `cond2_tag="q_computed"` field in either input, or `q_computed≠0`.
  S1b stays not-applicable.
- Tag ≠ `im_eq_pi2Gamma_enlarged`; slice outside
  `{c13,t15,t17,t18}` (t16/C19 still refused — adding t17 must not
  loosen the others).
- Label flips vs §0: GRH 1→0, certify 0/0→anything, depUsed 0→1,
  omitted `[]`→nonempty, kerDim/kerDimUpper ≠ 5, kerSigmaDim ≠ 0,
  branch ≠ A, localDim ≠ 35, wrong Selmer sha256, wrong artefact
  schema/independence/mutations header.
- Basis not exactly §1 (names/order/kinds), any basis coord ≠ §1,
  D0 coords ≠ export `d0Coords`, span rank ≠ 5, pi2 ≠ im sigma in
  simulation, enumeration drop/duplicate, old pi2(<D0>) (2 elements)
  or span-4 pi2 (16 elements, the pre-crack30 index-2 subspace
  `{x4=0}`) substituted for pi2_enlarged (32).
- Non-basis promotion: D31/D33/crack30_deg12_alt/
  crack30_deg12_nonraising in the basis list — including the
  mathematically-valid swap crack30_deg8 ↔ crack30_deg12_alt (different
  Gamma, different S1c; refuse, re-spec if main wants it).
- Mumford drift: u/v ≠ §2 pins (including v sign flip — `(u,−v)` is the
  involuted divisor; coords are u-only, but the pin is exact so a sign
  flip is drift, refuse rather than silently accept), u non-monic or
  degree ≠ pin (16/8/12/12), exact division fails, pairing ≠ sigma·coords,
  Mumford generator in the artefact `orbit` block or in a relation A/B
  sum, orbit divisor in the `mumford` block, invented C-family divisor.
- Enlarged-only emit (no q curves in the same emit), as existing E3.
  (`reuse_sigma=False`, so no C13-style reuse gate applies; instead
  refuse if `sigmaCols17`/`sigmaD0_17`/`zero35` would collide with an
  existing def in the same emit — none exists today, assert it.)

## 5. Emitted defs, theorems, header ceilings, S1c wording

Defs (names fixed here; Init.Prelude only, no wholesale Mathlib, never
`native_decide`): fresh `sigmaCols17` (5 cols × 35), `sigmaD0_17`,
`zero35` (if absent), `gammaCoords17Enlarged` (§1 coords in basis
order), `pi2Gamma17Enlarged` and `imSigma17` (sorted lexicographic,
nodup, 32 vectors of length 35 each). **No `qSet17Enlarged`, no
testLabels analogue**; `qSet` occurs in the t17 section zero times
(header refusal text only). Size: the two enumerations are 64 lines of
35-bit vectors — t15-scale (s=5), no phi-t10/t18 size risk; do not
pre-register a split.

Theorems (all `by decide +kernel`, shapes verbatim from swarm105 §5 /
`enlarged_section` with `<t>=t17`, `<sfx>=17`, s=5, localDim=35, 2^s=32):
`shape_t17_enlarged`, `span_gamma_t17_enlarged_eq_univ`,
`cond1_t17_enlarged`, `cond2_t17_im_eq_pi2Gamma_enlarged`
(`imSigma17 = pi2Gamma17Enlarged`). No theorem mentions q/Y/`qSet`.

Header t17 row, verbatim ceilings (values filled by generator; §2.1
generalisation must produce exactly this content for t17):
`tag = im_eq_pi2Gamma_enlarged, q_computed = 0 (no q export, no qSet
def; generator refuses a supplied qSet — S1b not applicable), GRH = 1,
isoUsed = 0, depUsed = 0, certifyMode = certifyResult = 0, kerDim =
kerDimUpper = 5, kerSigmaDim = 0, omittedModelBadPrimes = [],
Stage-1 not true-annihilator, S1a/S1c labelled obligations outside
this file. Basis D0,D3,D11 (orbit) + crack21_deg16 + crack30_deg8
(Mumford deg 16/8, u|v^2-f_17 exact); non-basis
D31,D33,crack30_deg12_alt,crack30_deg12_nonraising are
relation/calibration checks, not generators. Nothing here closes t17.`
Plus Selmer sha256 (§0 pin, discharged export), basis coords (§1),
artefact sha256, verifier citation — until §6.2 lands the header must
say `verifier: OWED — producer self-checked only` and the row is not
quotable as PASS. The header must not claim the iso gate was never
there: cite the discharged export's provenance (isoUsed 2→0 route) in
the verifier citation line or status sheet, so a reader does not mistake
this row for one that was always quotable.

S1c restatement (basis-only; adopt when main wires the row, post-§6.0):

> S1c (enlarged Gamma, t17): Gamma := Gamma_enlarged = ⟨D0, D3, D11,
> crack21_deg16, crack30_deg8⟩, where D_d is the orbit divisor with
> u = Phi_d and v explicit per family (A: d | 33, v = 1; B: d | 31,
> v = 2y+1; no C family at t17) and the two crack generators are the
> Mumford pairs (u, v) pinned in swarm112 §2, identity u | v^2 − f_17
> exact over Z in all cases, delta-coordinates and sign convention as
> in `drafts/orbit_cond2.py` (delta(D0) = −z calibration). Basis degrees
> phi(d) ≤ 10 and Mumford deg 8 and deg 16 = g, all ≤ g = 16, so no
> Mumford reduction is owed as stated; Gamma is defined by the basis
> subset only — D31, D33, crack30_deg12_alt,
> crack30_deg12_nonraising are relation/calibration checks, not
> generators. 2-saturation of Gamma_enlarged holds only via span-full +
> Selmer identification, i.e. GRH-labelled (certifyResult = 0) and only
> on the isoUsed=0 discharged export (kerDim = kerDimUpper = 5);
> 3-saturation is not claimed (Coleman log primitivity only, not
> cond2). With pi2(Gamma_enlarged) = im(sigma) (bridge headline),
> Stoll cond2 holds for every q-set; S1b is not applicable. S1a
> identification unchanged.

## 6. Generator-side acceptance (light; before any Lean)

0. **Iso discharge first (blocking, separate lane)**: an isoUsed=0
   re-export landing with the §0 preservation checklist, via the
   swarm111-diag → Route B (cap decision Jason/main's) or written
   Route C path — this spec prices none of those and authorises no cap
   raise. Until then the generator slot must not be staffed except for
   the §2 generalisation + mutation gate against staging inputs clearly
   labelled non-quotable, and no ENLARGED entry for t17 may land pinned
   to v3. If discharge changes kerDim/coords, stop and re-spec (§0).
1. **Regression**: canonical swarm107 command `--check` against the
   landed bridge PASS byte-identical; canonical C13+t15 enlarged staging
   emit byte-identical to `drafts/swarm107_h2_stoll_cond2_bridge_enlarged.lean`
   (sha256 `de60d0e1...6389`); C13+t15+t18 staging emit byte-identical to
   `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`
   (sha256 `afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e`)
   — proves the §2 generalisation changed no existing byte. Diff of the
   t17 staging emit vs that file touches only header (appended t17 row)
   + t17 section; existing rows byte-unchanged, zero duplicated
   def/theorem names (`uniq -d` empty).
2. **Verifier artefact** (§3 input 2) landed first or in parallel,
   EXIT:0, its own mutations all rejected; header citation updated from
   OWED before any PASS is quoted. Producer (crack30) self-check alone
   never suffices; artefact coords computed against v3 do not suffice
   either — discharged export only.
3. **Mutation gate** (extend the swarm107/swarm111 enlarged mutations
   sibling; every §4 bullet a labelled mutation, all EXIT≠0): supply v3
   export as Selmer input (iso gate), flip artefact isoUsed label,
   flip one basis-coord bit (each kind), flip crack30_deg8 x4 1→0, swap
   crack30_deg8↔crack30_deg12_alt in basis, promote each non-basis name,
   flip one u/v coefficient (each Mumford pair), v sign flip, break
   exact division, Mumford-in-orbit-block, Mumford-in-relation-sum,
   invented C divisor, flip one sigma/pairing entry, flip sigmaD0,
   break relation A/B or D0 calibration, wrong sha256 (either input),
   each label flip, qSet supplied (CLI + field), old-pi2 and span-4-pi2
   substitution, enumeration drop/duplicate, non-spanning same-size
   basis (e.g. crack30_deg8 replaced by D33), kerDim 5±1, t16/C19 slice
   refusal still firing.
4. **Simulation**: generator recomputes span rank 5, pi2 = im sigma
   (32 each), D0 calibration, and all four §5 theorems by direct
   evaluation before emitting; `--check` on the t17 staging emit PASS
   byte-identical, never writes. Staging only — bridge not edited in
   place; main promotes by regenerating (swarm107 pattern), with the
   full canonical command + expected sha256 recorded in the result sheet.

## 7. Serialized Lean acceptance (main agent only)

1. Promote by regenerating with `--t17-enlarged-selmer <discharged export>
   --t17-enlarged-orbit <artefact>` added to the canonical command;
   record sha256. (Only after §6.0–6.4 all pass.)
2. Serialized Lean check, main agent only, one at a time (repo rule), or
   the approved per-target GHA heavy slot with RESULT+EXIT in slot.log:
   bridge EXIT:0, then axioms gate on the four t17 theorems (expect no
   axioms beyond the existing bridge profile; no `native_decide` axiom,
   no sorryAx). Log names:
   `drafts/check_<date>_cond2_bridge_enlarged_t17.log` + `..._axioms.log`.
   s=5 enumerations are t15-scale; no size split pre-registered. A failed
   check is reported as failed, not as cond2 evidence either way.
3. Only after both EXIT:0: status/queue sheets updated (t17 cond2 row
   landed enlarged-route on discharged export, halving fork
   retired-for-cond2, swarm108 gap-1 + iso-gate headlines superseded with
   dated lines), S1c wording §5 into obligations. Still owed, separate
   lanes: Coleman logs of the 5 basis generators (incl. crack21_deg16 /
   crack30_deg8), saturation beyond span-full, delta_class/GRH removal
   (certify at t17). None is discharged by this row; `delta_paid` stays
   0 until delta_class pays.

RESULT swarm112_t17_cond2_spec tag=im_eq_pi2Gamma_enlarged slice=t17 s=5 localDim=35 basis=D0,D3,D11,crack21_deg16,crack30_deg8 crack30_deg8_coords=[1,1,1,1,0] x4=1 span_computed_kernel=5/5 pi2_eq_im=32 selmer_v3_sha256=7c4f7f18f98d12ada29b63b87712fd05d5e5925baeb601dda063ae1268808769 isoUsed=2 kerDimUpper=7 iso_gate_shut=1 emit_authorised=0 qSet_refused=1 schema_extension=header_mumford_block+nonbasis_sentence+docstring verifier_owed=1 generator_owed=1 lean_run=0 delta_paid=0 closes=0 EXIT:0

Friction footer: mirroring swarm111 (t18) for t17 is a trap in exactly
one place — t18's spec could pin its Selmer sha256 and staff the
generator immediately because isoUsed=0/kerDimUpper=kerDim already held,
while t17's identical-looking span-full result sits behind isoUsed=2/
kerDimUpper=7 with Route A already failed (0/63); a copy-paste spec that
pinned the v3 sha256 would have staffed an emit the generator correctly
refuses, or worse, pressured weakening the iso refusal to make it pass.
Smallest fixing rule: every enlarged-slice spec states its iso/certify
gate state in the first paragraph and pins the Selmer sha256 only when
isoUsed=0 already holds; otherwise the sha256 field is an explicit TBD
with the current export named as a must-refuse mutation. Secondary
friction: t18's landing hard-coded its basis/non-basis literals into
`header_text`/`enlarged_section` behind a `mumford_meta` presence test,
so the second Mumford slice pays a de-hardcoding tax the first did not
price. Rule: generator text derives from spec fields from the first
slice that needs it, never from slice literals behind a feature test.
Measure: t17 generator slot diff touches exactly the three §2 sites,
C13/t15/t18 staging byte-identical, v3-export mutation refused, and no
ENLARGED entry lands before iso discharge.
