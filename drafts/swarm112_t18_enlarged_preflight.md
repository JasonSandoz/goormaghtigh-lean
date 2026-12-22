# swarm112 t18 enlarged cond2 bridge — preflight (no dispatch)

Scope honoured: light preflight only. No git, no Lean run, no GHA
dispatch. Only this file written. Inputs read:
`drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`,
`drafts/swarm111_t18_orbit_cond2_verify.json`,
`drafts/t18_selmer_fast_v3.json`, `drafts/gen_cond2_bridge.py`
(registry + `--check`), `drafts/swarm111_t18_cond2_lean_spec.md`.

## Verdict

Dispatch-ready for a Lean check (main's call where/how — see §5);
**not** quotable as cond2 PASS. The finite data binds exactly, the
generator regenerates byte-identically, and the file is clean of
sorry/axioms/imports — but the t18 artefact is still producer
self-checked (`independent_verifier_owed = 1`), GRH = 1, Stage-1 not
true-annihilator, `closes = 0`, `delta_paid = 0`. A Lean EXIT:0 would
discharge only the finite layer; S1a/S1c, Coleman logs of the 11 basis
generators, saturation beyond span-full, and delta_class/GRH removal
remain separate owed lanes (header gate 12 says the same).

## 1. File identity / counts

- `swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`: 5,968 lines,
  1,157,405 bytes on disk, sha256
  `afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e`.
- **81 theorems, 80 defs**, all names unique, one namespace
  (`GoormaghtighH2StollCond2`), no lemmas. Delta vs predecessors:
  69 thm / 65 def (`h2_stoll_cond2_bridge.lean`, 69,506 B) →
  77 / 74 (`swarm107_..._enlarged.lean`, 93,945 B) → 81 / 80 here.
  The +4 theorems are exactly the t18 enlarged quartet; +6 defs are
  `zero37`, `sigmaCols18`, `sigmaD0_18`, `gammaCoords18Enlarged`,
  `pi2Gamma18Enlarged`, `imSigma18`.
- New t18 theorems (all `decide +kernel`, lines 5883–5914):
  `shape_t18_enlarged` (lengths 11/37, |pi2| = |im| = 2048, both
  Nodup), `span_gamma_t18_enlarged_eq_univ`,
  `cond1_t18_enlarged`, and headline
  `cond2_t18_im_eq_pi2Gamma_enlarged : imSigma18 = pi2Gamma18Enlarged`.
- Every one of the 81 theorems is proved by a lone `decide +kernel`
  line (81 such lines, 0 plain `decide` proof lines).

## 2. Axioms / sorry scan (static; no Lean run)

- `sorry`: 0. `admit`: 0. `sorryAx`: 0. `axiom` declarations: 0
  (the word occurs only in header prose, lines 240/257).
  `unsafe`/`extern`/`@[implemented_by]`/`partial def`: 0.
- `native_decide`: 0 in code — sole occurrence is header line 312
  ("never native_decide"). So no `Lean.ofReduceBool` risk by
  construction; kernel `decide` only.
- `#print axioms`: **absent from the file** (0). The axioms gate
  therefore has to be supplied by the check harness (append/print for
  at least the 4 new t18 theorems, ideally all 81), as with the
  69-theorem gate on record (51 none / 18 propext). Static scan
  cannot substitute: expected outcome is none/propext per theorem,
  but that is a prediction to verify, not a result.

## 3. Imports: minimal (none)

- Zero `import` lines: Init.Prelude only, `List Bool` +
  `decide +kernel`, no Mathlib at all — satisfies the
  import-only-what-is-needed rule in its strongest form, and matches
  the predecessor files' shape (no new import risk introduced by t18).
- Prelude-only discipline intact: `allCoeffs` matches
  `Nat.zero`/`Nat.succ` (no OfNat numeral patterns, the 2026-12-19
  EXIT:1 failure mode).

## 4. Binding to crack24 basis / verify JSON (re-derived here, Python)

Artefact: `swarm111_t18_orbit_cond2_verify.json`, 1,275,760 B,
sha256 `bfc8839c707b553482ce1d3205f5f0e369bd266099a463fe4448c052cdef808d`
(matches the pin in the Lean header); schema
`swarm111_t18_enlarged_verify/v1`, producer
`swarm111_t18_enlarged_recompute.py`, `mutations_rejected = 64`
(producer self-check), `independent_verifier_owed = 1`,
`imports_orbit_coords_or_cond2 = 0`, labels GRH=1 / closes=0 /
delta_paid=0 / stage1_not_true_ann=1. Selmer input
`t18_selmer_fast_v3.json` sha256
`4ae025ab3243c7e11f51ff1558e214041cb7b72a3ac57c5e2ef02b3ae0c40850`
(matches header pin and artefact `export_sha256`); kerDim =
kerDimUpper = 11, localDim 37, branch A, certify 0/0, isoUsed =
depUsed = 0, omittedModelBadPrimes = [].

Independent re-derivation from the Lean literals vs the JSONs:

- Basis order `D0,D3,D5,D6,D7,D9,D11,D12,D18,crack21_deg14,
  crack24_deg14`; `gammaCoords18Enlarged` (11×11) equals artefact
  `basis_coords` in that order, row for row.
- **crack24 binding**: last gamma row =
  `[1,1,1,1,1,1,1,1,1,0,1]` = artefact `basis_coords.crack24_deg14`
  = `mumford.crack24_deg14.coords` = spec/generator pin. Note the
  Lean file binds only these coords; the Mumford pair itself
  (u = [1,0,0,0,0,0,2,0,1,0,-1,-1,1,-1,1],
  v = [7,6,2,0,2,2,12,8,8,4,-2,-8,0,-2], deg 14, u | v²−f₁₈ exact)
  lives in the artefact/generator registry, not in Lean — its
  exactness is an external-artefact claim, which is precisely what
  the owed independent verifier must discharge.
- `sigmaCols18` = transpose of Selmer `stollSigma.sigmaMatrix`
  (37×11) exactly; `sigmaD0_18` = `stollSigma.sigmaD0` exactly;
  D0 coords `[1,1,1,1,0,0,0,1,0,0,0]` agree across Selmer
  `d0Coords`, artefact, header, gamma row 0.
- `pi2Gamma18Enlarged` and `imSigma18`: each 2048×37 literal
  (~526 KB of the file each), both equal the artefact's
  `pi2_enlarged` / `im_sigma` elementwise, equal to each other,
  sorted, Nodup (2048 distinct). Artefact `pi2_sha256` =
  `im_sigma_sha256` =
  `a5bacb3458c1620a5bb47fb7a76067bb5b1cd99cc802c46c080ac9691c37d71b`.
- Finite semantics simulated: rank(gamma) = 11, span = all 2048
  coeff vectors (span 11/11); rank(sigmaCols) = 11, ker σ = {0}
  (cond1 content, kerSigmaDim = 0); combo-enumeration of pi2
  (σ∘gamma) and of im σ both reproduce the transcribed 2048-row
  sets. So all four t18 theorem statements are true of the
  transcribed data; a check failure would be elaboration/kernel
  resource failure, not false data.
- Generator `--check` (read-only, canonical q curves + t4 +
  C13/t15/t18 enlarged flags, `--out` = this file): **PASS,
  byte-identical**, sha256 as above, EXIT:0; t18 line
  `s=11, |pi2|=|im|=2048, q_computed=0`. The 12 generator warnings
  are the known C7/C13-no-Selmer and grh=null/RREF ones, all already
  flagged in the header; none is t18-specific.

## 5. Dispatch readiness (not dispatched)

Ready as a single-file check target; the only risk is size, and it
is material: 1.16 MB vs 94 KB for the 77-theorem predecessor
(≈12×), driven by two 2048×37 Bool literals. The expensive theorems
are `shape_t18_enlarged` (Nodup over 2048 rows ×2) and
`cond2_t18_im_eq_pi2Gamma_enlarged` (2048×37 list equality), both
kernel `decide`. Header gate 12 already pre-registers the fallback:
if OOM/timeout, split per-theorem/per-row (phi-t10 precedent) or use
a GHA heavy slot — main's call, caps frozen, do not retry the same
shape. Recommendation: GHA heavy slot first (local memory ceiling
is the known host constraint; serialized local slot is the scarce
resource), with the harness appending `#print axioms` for the 4 new
theorems (all 81 if cheap) and requiring RESULT+EXIT in slot.log
plus the correct `--ref` per standing rule. Preconditions before
quoting, in order: (a) independent verifier for the t18 artefact
(owed; mutations 64 are producer-side), (b) Lean EXIT:0 + axioms
gate, (c) only then status-sheet update retiring the halving fork
for cond2 and superseding the swarm108 gap-1 headline. Until (a)+(b):
tag stays `im_eq_pi2Gamma_enlarged`, GRH=1, Stage-1, not PASS.

RESULT swarm112_t18_enlarged_preflight file=swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean sha256=afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e lines=5968 theorems=81 defs=80 t18_new=4 imports=0 sorry=0 admit=0 axiom_decl=0 native_decide_code=0 print_axioms_in_file=0 gen_check=byte_identical_EXIT0 crack24_coords_bound=1 basis_span=11/11 pi2_eq_im=2048 verifier_owed=1 GRH=1 dispatch_ready=1 dispatched=0 lean_run=0 delta_paid=0 closes=0 EXIT:0

Friction footer: the verify JSON is 1.28 MB of mostly 2048-row
enumerations, so naive `cat` dumps ~200 KB into context before any
summary is visible — preflight briefs on enlarged artefacts should
say "summarise JSON by keys/hashes, never cat" up front. Also the
file carries no `#print axioms`, so "axioms scan" can only ever be
static here; smallest fixing rule: generated bridge files should
emit the `#print axioms` block themselves (or the dispatch spec
must name the harness that appends it), so the axioms gate is part
of the artefact, not tribal knowledge. Measure: next bridge
generation includes the print block and `--check` stays
byte-identical; next enlarged preflight opens with a key/hash
summary and zero truncated dumps.
