# swarm112 — t18 enlarged bridge: independent verifier spec (owed)

Scope honoured: light spec only. No git, no Lean, no GHA, no verifier
run; only this file written. Inputs (summarised by keys/hashes, never
`cat`): `drafts/swarm112_t18_enlarged_preflight.md`,
`drafts/swarm111_t18_cond2_lean_spec.md`,
`drafts/swarm111_t18_orbit_cond2_verify.json` (producer artefact,
1,275,760 B, sha256
`bfc8839c707b553482ce1d3205f5f0e369bd266099a463fe4448c052cdef808d`,
schema `swarm111_t18_enlarged_verify/v1`, `mutations_rejected=64`,
`independent_verifier_owed=1`), `drafts/t18_selmer_fast_v3.json`
(sha256 `4ae025ab3243c7e11f51ff1558e214041cb7b72a3ac57c5e2ef02b3ae0c40850`),
`drafts/swarm105_orbit_cond2_verify.py` (independence pattern),
`drafts/swarm111_t18_enlarged_recompute.py` (producer, header only).

## 0. What is owed, and what it does not discharge

The Lean file `swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`
(81 thm / 80 def, sha256 `afa12638…c6d7e`, preflight §1) binds only
finite F₂ data: `gammaCoords18Enlarged`, `sigmaCols18`, `sigmaD0_18`,
and the two 2048×37 enumerations. It contains **no** Mumford `(u,v)`,
no orbit polynomial, and no derivation of any coordinate. A Lean
EXIT:0 therefore proves statements *about the transcribed literals*
only. The external claim — that those coords really are the
δ-coordinates of actual Jacobian divisors `D0, D3, …, crack24_deg14`
on `C₁₈: X² = f₁₈(y)`, `f₁₈ = 1 + 4·Σ_{i=1}^{35} yⁱ` (coeffs
`[1]+[4]*35`, genus 17), in the computed (GRH-conditional) Selmer
kernel — rests today on the producer artefact, whose 64 mutations are
producer self-checks. This spec defines the independent verifier that
discharges that external claim. It discharges nothing else: GRH=1,
Stage-1 not true-annihilator, S1a/S1c, Coleman logs, saturation,
delta_class, and the Lean check itself remain separate owed lanes;
`closes=0`, `delta_paid=0` before and after.

## 1. Artefacts to produce (names fixed here)

- `drafts/swarm112_t18_enlarged_independent_verify.py` — verifier,
  stdlib only, light (exact integer/Fraction arithmetic, F₂ bitmasks;
  no CAS, no Lean, no network).
- `drafts/swarm112_t18_enlarged_independent_verify.json` — output
  artefact, schema `swarm112_t18_enlarged_independent_verify/v1`
  (§3), written atomically (tmp + rename), only on full pass.
- `drafts/swarm112_t18_enlarged_independent_verify.log` — stdout of
  the accepting run, ending in the RESULT line (§6) with `EXIT:0`.

The verifier **reads** (hash-pinned, §2): the Selmer export, the
producer artefact, and — for literal binding only — the Lean file.
It must not modify any of them, and must not import, exec, or
subprocess any producer code (§4).

## 2. Pinned inputs (refuse on any mismatch, before any check)

| input | pin |
|---|---|
| `drafts/t18_selmer_fast_v3.json` | sha256 `4ae025ab…c40850` (full above) |
| `drafts/swarm111_t18_orbit_cond2_verify.json` | sha256 `bfc8839c…808d` (full above) |
| `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean` | sha256 `afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e`, 5,968 lines, 1,157,405 B |

Label pins re-derived from the Selmer export itself, not trusted from
the artefact: `t=18`, `branch="A"`, `kerDim=kerDimUpper=11`,
`stollSigma.localDim=37`, `stollSigma.kerSigmaDim=0`,
`isoUsed=depUsed=0`, `omittedModelBadPrimes=[]`,
`provenance.certifyMode=certifyResult=0` (hence GRH=1),
37 distinct `stollSigma.testLabels`, `sigmaMatrix` 37×11,
`d0Coords=[1,1,1,1,0,0,0,1,0,0,0]`, `sigmaD0 = sigmaMatrix·d0Coords`
(recomputed over F₂). Artefact header must read exactly:
schema `swarm111_t18_enlarged_verify/v1`,
`imports_orbit_coords_or_cond2=0`, `independent_verifier_owed=1`
(the verifier is what retires this flag; it must not accept an
artefact already claiming `0`), `mutations_rejected=64`,
labels `{GRH:1, closes:0, delta_paid:0, stage1_not_true_ann:1}`;
slice `slices["18"]` labels exactly `{GRH:1, certifyResult:0,
isoUsed:0, omittedModelBadPrimes:[], q_computed:0,
tag:"im_eq_pi2Gamma_enlarged"}`, `export_sha256` = Selmer pin,
`t/branch/kerDim/local_dim` as above. Any `qSet`/`Y` key or
`q_computed≠0` anywhere in either JSON: refuse (S1b not applicable;
attaching halving data to this tag re-imports a retired obligation).

## 3. Output artefact schema (exact)

Top level, no extra keys:
`{schema, verifier, inputs, labels, independence, slices,
mutations, mutations_rejected, verdict}` where

- `schema = "swarm112_t18_enlarged_independent_verify/v1"`;
  `verifier = "drafts/swarm112_t18_enlarged_independent_verify.py"`.
- `inputs = {selmer:{path,sha256}, producer_artefact:{path,sha256},
  lean:{path,sha256,lines,bytes}}` — values as pinned in §2.
- `labels = {GRH:1, closes:0, delta_paid:0, stage1_not_true_ann:1,
  q_computed:0, tag:"im_eq_pi2Gamma_enlarged"}` — verbatim ceilings;
  a verifier emitting GRH=0 or closes=1 is itself a failure.
- `independence = {imports_producer:0, imported_modules:[...],
  ast_guard:1}` (§4).
- `slices = {"18": {...}}` with exactly:
  `basis` (11 names, §5.1 order), `basis_coords`, `coords` (all 15
  names: basis + `D33,D35,D36,crack21_deg15`), `orbit` (11 entries
  keyed by `d` as string, each `{d,families,phi,u,v,q,beta,local,
  pairing,coords}`), `mumford` (3 entries, each
  `{basis,degree,u,v,q,beta,local,pairing,coords,norm,norm_sqrt,
  separable:1}`), `d0:{beta,local,pairing,coords}`,
  `sigma_shape:[37,11]`, `sigmaD0`, `span_enlarged:11`,
  `span_without_crack24:10`, `pi2_size:2048`, `im_sigma_size:2048`,
  `pi2_sha256`, `im_sigma_sha256` (both must equal
  `a5bacb3458c1620a5bb47fb7a76067bb5b1cd99cc802c46c080ac9691c37d71b`,
  hash of the canonical JSON of the sorted enumeration — verifier
  states its canonicalisation in the log and checks it reproduces
  the producer's value on the producer's enumeration before trusting
  the comparison), `pi2_eq_im_sigma:1`, `cond1_enlarged:1`,
  `cond2_vacuous_enlarged:1`, `lean_binding:{gamma_rows:11,
  sigma_cols:11, pi2_rows:2048, im_rows:2048, all_equal:1}`.
  Enumerations themselves are **not** re-emitted (hashes + sizes
  only — the 1.28 MB producer artefact is the friction the preflight
  flagged; do not duplicate it).
- `mutations`: list of `{id, label, rejected:1}` (§5.6);
  `mutations_rejected = len(mutations)`, must be ≥ the §5.6 floor.
- `verdict = {independent_verifier_owed:0, quotable_tag:
  "im_eq_pi2Gamma_enlarged", GRH:1, stage1_not_true_ann:1,
  closes:0, delta_paid:0}`.

All coefficient lists low→high, plain JSON ints (no floats, no
strings); all F₂ vectors lists of 0/1 ints of stated length.

## 4. Independence requirements (binding)

Common-mode break, swarm105 pattern, enforced in-code:

- AST-inspect own imports at startup; refuse if any of
  `orbit_coords, orbit_cond2, mumford_gap, crack21, crack24,
  gen_cond2_bridge, swarm111_t18_enlarged_recompute` (or any
  `drafts/` module) is imported, and assert none is in `sys.modules`.
  Stdlib only (`ast, copy, hashlib, json, os, sys, fractions`).
- Disjoint implementations of every producer-shared computation:
  cyclotomic `Φ_d` by Möbius product `∏_{e|d}(x^e−1)^{μ(d/e)}`
  (producer: recursion); polynomial division/multiplication by own
  Fraction convolution; dyadic local square-class log in
  `A = R₂/8R₂`, `R₂ = Z[z,π]`, `π = z¹⁸/2`, own representation
  (swarm105 §header mathematics at t=18: filtration basis
  `{π} ∪ {1+πⁱ : i odd < 2e} ∪ {5}`, `e=35`) — same mathematics,
  no shared code; F₂ linear algebra on integer bitmasks (producer:
  list RREF). Coords must be **recomputed from `(u,v)`/orbit data**,
  never read from the artefact and compared to themselves: the
  artefact's coords/pairings/enumerations are claims under test,
  loaded only into the claim-checker side.
- The δ convention is pinned here so it cannot drift silently:
  for Mumford/orbit `u` of degree `m`,
  `beta = (−1)^m · rev(u)`, times `z` (prepend 0 coeff) if `m` odd;
  `delta(D0) = −z`, i.e. `beta=[0,-1]`. Local coords of `beta` via
  the dyadic log; ambient solve `Aamb·a = local` against the
  export's ambient/pairing data with well-definedness checked
  (`ker(Aamb) ⊆ ker(P)`, ambiguity dim reported and pairing shown
  independent of the chosen solution); `pairing = P·a`;
  `coords` = unique `c` with `sigmaMatrix·c = pairing` (uniqueness
  from `ker σ = 0`, checked, §5.4). D0 calibration: recomputed D0
  coords/pairing must equal export `d0Coords`/`sigmaD0` — this is
  the convention anchor; if it fails, stop, do not flip signs to fit.

## 5. Checks (all must pass; each failure = labelled refusal, EXIT≠0,
no artefact written)

### 5.1 Basis and coords (claims under test)

Basis, order fixed: `D0,D3,D5,D6,D7,D9,D11,D12,D18,crack21_deg14,
crack24_deg14` with coords (F₂¹¹) respectively
`[1,1,1,1,0,0,0,1,0,0,0]`, `[1,1,1,0,0,1,1,0,1,0,0]`,
`[1,0,0,0,0,0,0,0,0,0,0]`, `[0,0,1,0,0,0,0,0,0,0,0]`,
`[1,1,0,0,0,0,0,0,0,0,0]`, `[1,1,0,0,0,1,0,0,1,0,0]`,
`[0,0,1,1,1,0,0,1,1,0,0]`, `[0,0,0,1,0,0,0,0,0,0,0]`,
`[0,0,0,0,1,0,0,0,0,0,0]`, `[1,0,0,1,0,1,1,1,0,1,0]`,
`[1,1,1,1,1,1,1,1,1,0,1]`. Non-basis (calibration only, never
promoted): `D33=[0,0,1,0,1,1,1,0,0,0,0]`,
`D35=[1,0,1,1,0,0,0,1,0,0,0]`, `D36=[0,0,0,0,0,1,0,0,0,0,0]`,
`crack21_deg15=[0,1,0,0,0,1,1,1,0,1,0]` — the swarm109 adjudicated
vector; the erroneous header vector `[0,1,0,0,1,0,1,0,0,0,0]`
anywhere in the artefact is a refusal. Every recomputed coord (§4)
must equal its claim; every pairing must equal both the artefact's
`pairing` and `sigmaMatrix·coords` recomputed.

### 5.2 Mumford exactness (external to Lean — the core of this spec)

For each of `crack21_deg14`, `crack24_deg14` (basis) and
`crack21_deg15` (non-basis), from the pinned `(u,v)` below — not
from the artefact, which is checked against these pins:

- crack21_deg14: `u=[1,1,0,1,0,0,1,-1,0,0,0,1,0,0,1]`,
  `v=[-1,0,-2,-4,0,-2,0,0,-2,0,0,0,2,-2]`,
  `q=[0,-4,4,0,4,8,4,0,0,-4,8,0,4,-4,-8,-4,0,0,0,-4,-4,-4]`.
- crack24_deg14: `u=[1,0,0,0,0,0,2,0,1,0,-1,-1,1,-1,1]`,
  `v=[7,6,2,0,2,2,12,8,8,4,-2,-8,0,-2]`,
  `q=[48,80,60,20,28,48,100,100,88,68,32,-32,-36,-24,-20,-28,-28,-16,-8,-8,-8,-4]`.
- crack21_deg15: `u=[-1,1,0,1,-1,0,0,-1,1,-1,1,0,1,1,0,1]`,
  `v=[-1,0,-4,0,-2,4,-2,0,-2,0,0,-2,0,-2,2]`,
  `q=[0,4,0,4,-8,0,-12,12,-4,8,-12,4,-4,4,-8,-4,0,4,0,-4,-4]`.

Checks per record, exact integer arithmetic only:
(i) shape: `u` monic, `deg u = degree ∈ {14,14,15}`, `u₀≠0`,
`deg v < deg u`, `deg u ≤ g=17` (reduced; no Mumford reduction
owed); (ii) **exact division**: `v² − f₁₈ = u·q` by convolution
with the pinned `q`, *and* independently by own long division
(remainder exactly 0, quotient equals pinned `q`) — both, so a
wrong-but-consistent `(u,q)` pair cannot pass on convolution alone
against a transcribed `f₁₈`; `f₁₈` itself constructed from
`[1]+[4]*35` in code, never read from any artefact;
(iii) separability `gcd(u,u′)=1` and `gcd(u, f₁₈ mod u)=1` by own
Euclid over Q; (iv) `Norm(f₁₈ mod u)` by own Sylvester/Bareiss
resultant is a perfect square, root recorded (crack24 pin:
`11677227265391080761 = 3417195819²`); (v) `beta` per §4, coords
recomputed per §4 equal §5.1 claims — in particular crack24
`c11=1` (last coord), the load-bearing closing direction: every
other basis element has `c11=0`. Sign discipline: `(u,−v)` is the
involuted divisor; a `v` sign flip vs pin is drift and refuses,
even though coords are `u`-only.

### 5.3 Orbit divisors

All 11: `{"3":([B,C],2),"5":([A],4),"6":([C],2),"7":([A],6),
"9":([C],6),"11":([B],10),"12":([C],4),"18":([C],6),"33":([B],20),
"35":([A],24),"36":([C],12)}` (families, φ(d)). Per `d`:
`u=Φ_d` recomputed (§4), family `v` constructed in code
(A: `v=1`; B: `v=2y+1`; C: `v=2y^{d/3}+1`), reduced `v mod u` when
`deg v ≥ deg u` (the D6 trap: family-C `v=1+2y²` vs `Φ₆`), exact
division `u | v²−f₁₈` (quotient recorded), coords recomputed =
claims. Reducedness gate (`deg u ≤ 17`) applies **only** to Mumford
records: D33/D35 have `deg Φ_d = 20/24 > g` and are genuine
non-reduced calibration records — a blanket gate refusing them is a
verifier bug. Relations A/B (family sums over `orbit_meta` only;
Mumford generators never enter either sum) close to `d0Coords` in
local, pairing, and kernel coords. Mumford name in `orbit` block or
orbit name in `mumford` block: refuse.

### 5.4 Finite layer (recomputed, artefact never trusted)

`rank(sigmaMatrix)=11`, `ker σ={0}` (cond1 content);
`sigmaMatrix = P·kernelBasis` against export data;
local-log self-tests (basis representatives, random unit squares
vanish, multiplicativity, `(1+z)²` global square, `delta·(1+π)`
sensitivity — swarm105 set, seeded deterministically);
basis coords rank 11, span = all 2048 coeff vectors; span without
crack24 = 10, exactly `{c : c11=0}`, annihilator `e11`;
`pi2 = {σ(Σ εᵢ·coordsᵢ)}` and `im σ = {σ(c)}` enumerated
independently (basis-only and all-15-generators versions agree),
each 2048 distinct sorted length-37 vectors, equal as sets, hashes
as §3; old `pi2(⟨D0⟩)` = 2 elements and span-10 `pi2` = 1024
reproduced as negative controls. Hence cond2 vacuous for every
q-set Y — stated as vacuity, never as a computed q.

### 5.5 Lean literal binding (static; no Lean run)

Parse the pinned Lean file's literals (own parser; the file is data,
never executed): `gammaCoords18Enlarged` rows = §5.1 basis coords in
order; `sigmaCols18` = transpose of export `sigmaMatrix`;
`sigmaD0_18` = export `sigmaD0`; `pi2Gamma18Enlarged` and
`imSigma18` each 2048×37, sorted, Nodup, elementwise equal to the
verifier's own §5.4 enumerations and to each other. Static scans
re-asserted: 81 theorems / 80 defs, 0 `import`, 0
`sorry/admit/sorryAx`/axiom-decl/`native_decide` in code, every
theorem `decide +kernel`. This binding is what connects the external
`(u,v)` claim to the Lean literals; without it the verifier verifies
a claim about JSON, not about the bridge file. `#print axioms`
remains absent from the file — axioms gate stays with the Lean
harness, not this verifier.

### 5.6 Mutations (binding; same checker accepts truth, rejects all)

Floor: ≥64, i.e. at least the producer's count, independently
generated. Required families, each labelled, each run through the
identical claim-checker that accepts the genuine claim:
every `u` coeff ±1 and every `v` coeff +1 for crack24 (29) and
crack21_deg14 (29) — exact-division or pin refusal; `v` sign flip
both; every basis coord bit flipped (11×11 sampled deterministically
≥22, must include crack24 `c11` flip and each basis element's first
set bit); each basis element dropped (11 — span/pi2 refusal,
crack24 drop must land on the 1024-element index-2 subspace);
crack24 replaced by crack21_deg14 duplicate; non-basis promotion
(D33/D35/D36/crack21_deg15 into basis, 4); crack21_deg15 wrong-header
coords substituted; pairing bit flips (≥4, incl. crack24);
sigma column zeroed / two columns swapped; label flips (GRH 1→0,
certify 0→1, isoUsed/depUsed 0→1, omitted `[]→[269]`,
kerDim/kerDimUpper 11→10/12, kerSigmaDim 0→1, branch A→B,
localDim 37→36, tag changed, `q_computed` 0→1, `qSet` key injected,
`independent_verifier_owed` 1→0 in producer artefact); hash tampering
(each of the three §2 pins, 1 hex digit); enumeration drop/duplicate/
single-bit flip in producer `pi2_enlarged` and `im_sigma`;
span-10 (1024) and `⟨D0⟩` (2) enumerations substituted for
`pi2_enlarged`; basis order permuted; Mumford record moved into
`orbit` block and vice versa. A mutation that is *accepted*, or
rejected only by a code path the genuine claim does not traverse
(e.g. a mutation-only assert), fails the verifier.

## 6. Acceptance

All of: verifier EXIT:0; artefact + log written as §1/§3;
`mutations_rejected ≥ 64` with every §5.6 family present;
`independence.imports_producer=0` with AST guard on; RESULT line in
log and artefact verdict agree, of the form

```
RESULT swarm112_t18_enlarged_independent_verify basis=11 span=11/11 span_without_crack24=10 crack24_c11=1 mumford_exact=3/3 orbit_exact=11/11 coords_recomputed=15/15 pi2=2048 im_sigma=2048 pi2_eq_im=1 cond1=1 lean_binding=1 imports_producer=0 mutations=<n>/<n> GRH=1 stage1=1 q_computed=0 delta_paid=0 closes=0 EXIT:0
```

Only then: `independent_verifier_owed` retires for t18, and the row
becomes quotable as `tag=im_eq_pi2Gamma_enlarged, GRH=1, Stage-1`
(never bare "t18 cond2=1") *jointly* with the Lean EXIT:0 + axioms
gate (preflight §5 preconditions (a)+(b), in that order). Either
alone is insufficient: verifier without Lean leaves the finite layer
unchecked by the kernel; Lean without verifier leaves the coords
unbound to any divisor. On any failure: no artefact, EXIT≠0, failure
label + first failing check reported; do not edit pins, coords, or
labels to make it pass — a genuine mismatch is a finding about the
producer artefact/bridge, to be escalated, not patched over.
Caps frozen: this is a light exact-arithmetic run (producer
recompute was ~7 s); anything needing CAS/Lean/GHA is out of scope
and means the spec was misread.

RESULT swarm112_t18_verifier_spec file=drafts/swarm112_t18_verifier_spec.md verifier_owed=1 producer_mutations=64 mutation_floor=64 mumford_records=3 orbit_records=11 basis=11 span_claim=11/11 pi2_claim=2048 lean_binding_required=1 imports_producer_required=0 GRH=1 stage1=1 q_computed=0 delta_paid=0 closes=0 lean_run=0 dispatched=0 EXIT:0

Friction footer: the producer artefact already carries everything a
verifier needs except independence — same schema family, pins, and
mutation count — so the failure mode to guard is a verifier that
re-reads artefact coords/enumerations and "checks" them against
themselves, or imports `mumford_gap`/`orbit_coords` for the local log
and inherits a common-mode bug. Smallest fixing rule, encoded above:
coords recomputed from pinned `(u,v)`/orbit data with disjoint
implementations, artefact values loaded only as claims, AST import
guard asserted in-code, and Lean-literal binding included so the
verified claim attaches to the bridge file rather than to JSON.
Measure: the implementing slot produces artefact+log with
`imports_producer=0`, mutations ≥64 all rejected through the genuine
checker, and zero transcribed coords; preflight (a) then retires
without re-derivation debate.
