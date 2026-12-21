# LTS C7 calibration artifact — spec (H2 swarm2 9/10)

Date: 2026-12-19. Scope: this file only. No Lean check, git, or
heavy CAS was run for this spec; main agent checks serially, one
at a time. Nothing committed, pushed, or submitted; R3 is the
last reduction slot and is spent only on Jason's explicit
approval. Queue position: `drafts/lts_next.md` step 2, after
step 1 (freeze leaf shapes). Sources: `drafts/lts_next.md`,
`drafts/lts_selmer_cert_bridge.md`, `drafts/lts_gatecert_bridge.md`,
`drafts/lts_assembly_bridge.md`, `drafts/lts_r3_bridge.md`,
`drafts/lts_import_lint.md`, `drafts/status_2150.md`,
`drafts/c7_selmer_export.json` (existing export + verifier PASS).

## 0. What the artifact is, and is not

C7 is the calibration curve because it is the only curve with
all three of: unconditional Selmer data (kerDim 1, ambientDim
18, sigma 15/15, cond1=1, isoUsed=0, `bnfcertify=1`), vacuous
Stoll cond2 (rank sigma = 1 with sigmaD0 ≠ 0; im sigma =
pi_2(Gamma)), and a Stage-1 GateCert3 row. The artifact is one
self-contained Lean file closing the C7 slice end-to-end as far
as the theory honestly allows, built to *measure* lines /
decides / check time / memory. That measurement, not any
packaging estimate, sizes H2/H3.

It is not a discharge of H3, H2, or R1.H2, and not a submission
candidate by itself. Two theory layers remain labelled, never
filled by transcription or by `decide` on the numerics:

- Selmer bridges B1 (ambient exhausts K(S,2)), B2a (rows are
  exactly the local conditions), B2b (fake-to-true via ker psi),
  B3 (rank ≤ Selmer dim). The finite layer proves only
  dim ker M = fakeSelmerDim.
- GateCert3 `shape` (series expansion at S, exact valuation on
  the endgame disk) and `vanishes` (alpha in the true
  annihilator Ann). Stage-1 row `[1,0,…,0]`, A(2)=1, is
  necessary-not-sufficient; it is not a true-Ann certificate.

Honest form: either those fields are proved in-file, or they
appear as explicit hypotheses in the artifact's concluding
theorem statement, so the file is visibly conditional. There is
no spare LTS reduction slot for them (R1, R2 exist; R3 is last,
max 3 reductions/problem, leaf cap 4). A structure instance with
unfilled theory fields presented as closed is a spec violation,
however green the finite checks are.

## 1. Frozen leaf shapes (precondition, step 1 of lts_next)

The artifact is calibrated against these shapes; it must not
re-cut any of them. Any re-cut is a Jason decision.

Repo assembly resting point (target of the wiring patch; do not
quote as landed until its serialized check is EXIT:0 — repo
field is `curve_A ≤ 22` pre-patch):

- `curve_A` restated t ≤ 19. NOT ≤ 21: t=20/21 (height bounds
  y<1.8×10^6 / y<12800 plus finite certificate, checked
  separately) and t=22 (ext + log split) are dispatched outside
  the field; a proved slice is never re-labelled as hypothesis.
- `closed_small_assembly` + labelled `pronic_large_t`
  (∀ s, s.y ∈ pronic19 → 2521 ≤ s.t → False), dispatch via
  t % 2520 = 1 ⇒ t ≥ 2521. One canonical `pronic19` definition,
  owned by the assembly namespace once it checks; interim copy
  verbatim with defeq `show` budgeted. Never "closed modulo
  BHV" (BHV false as quantified, Q=0).
- Named equation forms, converted only by the checked glue
  lemma: R3 multiplied `(y-1)*(x^2+x+1) = y^(2*t)-1` ↔ GateCert
  repunit `x^2+x+1 = repunit y (2*t)` for 2 ≤ y
  (`eq_repunit_of_mul` / `mul_of_eq_repunit`, checked EXIT:0).
  Dispatch never converts silently; `2*t` vs `t+t` adapted in
  the skeleton, not in the glue lemma.
- Interim fields: curve_A t≤19, curve_B, closed_small_assembly,
  pronic_large_t, hg-adjacent fields.

R3 leaves H1–H4 exactly as stated in
`reductions/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3.lean`
(glue EXIT:0, stubbed parent, standard axioms, 312 lines;
not checked at submission pin, not submitted):

- H1: spectral tail, t ≥ 23 on its slice (4 ∣ y, y > 2000,
  y % 12 ∈ {0,8}). Labelled leaf; spectral/OAI material is
  never inlined (3 external `OAI.*` imports = sole import
  failure; 798-module closure).
- H2: Branch A, y % 12 = 0, 6 ≤ t ≤ 22, y > 2000. Do NOT
  shrink to t ≤ 19 (rejected, recorded in
  `drafts/lts_r3_bridge.md`: t20/21 proof not embeddable —
  finite cert 39,149 bytes / 300 decides + spectral OAI
  closure; honesty via header disclosure, internal dispatch
  t≤19 / 20 / 21 / 22 in the eventual H2 proof file).
- H3: Branch B, y % 36 = 20, t ∈ {7,13,19}, y > 2000,
  concluding `(y - 1) * (x ^ 2 + x + 1) ≠ y ^ (2 * t) - 1`.
  The C7 artifact calibrates the t=7 third of H3 only.
- H4: y % 4 = 2 ∨ y ≤ 2000 ∨ t ≤ 5, guard 2 ≤ t essential.

## 2. Artifact contents (one file, in order)

1. Header (§5 template): provenance, labels, credits, what is
   and is not proved. Written for the exact bytes; re-synced
   to STATUS in the same turn any check lands.
2. Imports (§4 union, deduplicated, specific Mathlib modules
   only; parent import only if the file is shaped as a leaf
   proof, which the calibration file is not required to be).
3. Generic Selmer finite layer, inlined once (no repo-local
   import of `h2_selmer_kernel_cert`): `F2KernelCert
   ambientDim localRows kernelDim` exactly as checked
   (`localMatrix`, `kernelBasis`, `basisLeftInv`,
   `projComplement`; identity fields `basis_in_kernel`,
   `leftInv_basis`, `proj_identity` — the projection identity
   is load-bearing, it proves no kernel vector lies outside
   the claimed span), generic theorems `ker_eq_range` and
   `finrank_ker_eq_kernelDim` proved once (~70 lines), applied
   at C7, never restated per curve.
4. C7 instance transcribed from schema-v2 JSON (§3) by
   generator, never hand-copied: amb 18, localRows 18
   (square: norm rows + local rows), kerDim 1, kerDimUpper 1.
   Exactly 3 `decide +kernel` matrix identities over ZMod 2.
   Slack field `fakeSelmerDim + kerPsiDim ≤ t - 3`
   (1 + 0 ≤ 4) proved by omega from exported numbers.
   Assembly output exactly `selmerDim ≤ t - 3 ∧ rank ≤ t - 3`,
   converted once to `rank + 2 ≤ g`, g = t - 1, at the Coleman
   interface; threshold arithmetic lives here and nowhere else.
5. Stoll sigma data for C7 only because the cond2-vacuity
   consumer reads it: sigmaMatrix (2t+1)×kerDim = 15×1,
   sigmaD0, cond1=1, with its S1a theory label, plus the
   vacuity screen recorded as data (rank sigma = 1,
   sigmaD0 ≠ 0 ⇒ cond2 vacuous). No placeholder qSet for C7
   cond2. cond1=1 is a finite F2 fact; its Stoll content is a
   labelled bridge, not a Selmer dimension proof.
6. GateCert3 t=7 finite gate (`GateCert3 7 6 gateValue7`,
   ~180 lines embedded for all three t; C7 share measured
   separately): row_length / genus / gate and root checks
   `gAtTwo 7 % 3`, `gDerivAtTwo 7 % 3` by `decide +kernel`
   (fallback `by norm_num [gAtTwo, gDerivAtTwo, repunit]` only
   if decide stalls, recorded if used). `shape` / `vanishes`
   discharged or honestly leafed per §0 — at spec time they
   are leafed. `CurveSol` gets no `2 ≤ x` field to match H3;
   `gateValue` stays a parameter, not forced common across t.
7. Equation-form glue for the t=7 slice via
   `eq_repunit_of_mul`, and the concluding theorem whose
   statement names every remaining theory hypothesis
   (B1/B2a/B2b/B3, shape, vanishes) explicitly. One namespace
   in the file; keep theorem names STATUS/OBLIGATIONS cite
   (`no_curve_sol_of_gate3`, `gate_factor_ne_zero`,
   `margin_not_dvd`, `finrank_ker_eq_kernelDim`).

Deliberately not transcribed: `ambientGeneratorCoeffs` (largest
JSON data, consumed by no Lean theorem while B1 is absent;
header names the export instead), `localWitnesses` square
certificates and `isotropyChecks` (exporter-asserted,
verifier-recomputed, not Lean-checkable as exported),
`minimalS` rank/kerDim (no matrix exported), `localRowsFast`
Gram/coordinate blocks (exporter internals; rows already in
localMatrix).

## 3. JSON schema v2 (exporter → verifier → Lean consumer)

Schema v2 is the existing C7 export shape (`provenance`,
`normalisation`, `t`, `fakeDim`, `kerPsiDim`, `selmerDim`,
`rank`, `ambientDim`, `localRows`, `descentPrimes`,
`ambientGeneratorCoeffs`, `kernelCert{localMatrix,
kernelBasis, basisLeftInv, projComplement, rowLabels}`, `d0`,
`leftKernel`, `localWitnesses`, `betaSpanDims`,
`isotropyChecks`, `stollSigma{...}`, `localRowsFast`,
`minimalS`) with these fixes applied before any transcription.
The schema ships with the Lean consumer template; generator-
asserted tables only, no hand-copied survivor/kernel tables.

Fixes (from `lts_selmer_cert_bridge.md` §4 and `lts_next.md`
step 3):

1. Witness-length mismatch: interface length is the local-row
   count (localRows − normRows; 13 vs 18 at C7), or the field
   is dropped from the LTS interface entirely (preferred,
   witnesses are not transcribed). Never pad with norm-row
   quadruples.
2. Lossy witness quadruple (signs/numerators dropped): no
   witness field in v2. If witnesses ever enter Lean, the type
   is redefined first (cert_shape_mapping §3).
3. Drop the large-prime primality field
   (`descentPrimes_prime`; 17-digit at C7, larger later, not
   norm_num-feasible, nothing downstream consumes it while
   B1/B2a are absent). Prime values may remain as data;
   primality is not asserted to Lean.
4. Add `kerDimUpper`: kernel dim with iso rows deleted, the
   only quotable bound when isoUsed > 0. Quote upper, never
   bare kerDim as exact, for C19/t16/t17 (kerDimUpper 7/5/7
   vs thresholds 16/13/14 — slack absorbs). At C7 isoUsed=0,
   so kerDimUpper = kerDim = 1, and v2 still emits both so
   the consumer has one code path. Also emit `isoUsed` /
   `depUsed` counts and per-row provenance flags (exact point
   row vs ALGEBRAIC-B2a iso row) in `rowLabels` order; flags
   travel into the Lean header, never upgraded in
   transcription.
5. Exact GRH provenance header per curve, verbatim from
   export: tool + version, script, sha256, date, certify flag
   (`bnfcertify=1` / quotient-only / EXIT:124 with cap /
   not run), normalisation (odd-degree model, S_fin, D0
   counted, torsion not subtracted). A bare kerDim without
   normalisation is not importable. Current labels: C7, t6, t8
   unconditional (`bnfcertify=1` each); C13/C19 and t9–t18
   GRH-conditional (t9–t12 full certify EXIT:124 @900s, C13
   full+quotient EXIT:124 @3600s; caps are never silently
   extended — longer runs are a Jason machine-commitment
   decision). Note `lts_selmer_cert_bridge.md` §5 predates
   t6/t8 certification; `drafts/status_2150.md` governs.
6. Lean-ready tables in pinned row order with row labels,
   plus `d0` and `leftKernel` as cross-checks; empty-vector
   guards (the C7 post-PASS concat crash) in the exporter.
   `stollSigma.testCoeffs` / `testLabels` must match the
   exporter verbatim (blocking dependency for the C13 cond2
   halving gate).

Verifier contract: recomputes quadpair / divpoly / iso
branches and all F2 identities (M·kernelBasis, leftInv,
projComplement, d0 ∈ ker M, left-kernel dim, sigma rank /
cond1) from the JSON alone; the square certificate is
exporter-asserted until the verifier recomputes it, and the
JSON flags say so per row. Exporter briefs ship this schema as
part of acceptance, so no curve lands as log-only M/ker prints
needing a second emission pass (C13/C19/Branch A are log-only
today; their v2 emission is `lts_next.md` step 3, not this
artifact).

## 4. Import checklist

- Specific Mathlib modules only; never wholesale
  `import Mathlib`; no repo-local imports; no `OAI.*` or other
  external-repo imports; no `module` / `public import` headers
  unless LTS lint is confirmed to accept them. Parent
  `OMAReductions.*` import only in a leaf-proof-shaped file.
- Starting union for the calibration file (copy verbatim to
  first green, then minimise in rechecked batches, adding the
  exact defining module when a transitive identifier breaks —
  never restoring a bundle; R3 JacobiSymbol lesson):
  - Selmer layer (6, as checked): `Mathlib.Algebra.Field.ZMod`,
    `Mathlib.LinearAlgebra.Dimension.Constructions`,
    `Mathlib.LinearAlgebra.Dimension.Finrank`,
    `Mathlib.Data.Matrix.Mul`,
    `Mathlib.LinearAlgebra.Matrix.Notation`,
    `Mathlib.LinearAlgebra.Matrix.ToLin`.
  - GateCert3 (2): `Mathlib.Tactic.NormNum`,
    `Mathlib.Algebra.BigOperators.Group.Finset.Basic`.
  - C7 certs (7, only the parts the artifact actually uses):
    NormNum, Ring, Linarith,
    BigOperators.Group.Finset.Basic, Polynomial.Degree.Defs,
    ZMod.Basic, Polynomial.Resultant.Basic (prefix
    `Mathlib.` / `Mathlib.Tactic.` / `Mathlib.Algebra.` /
    `Mathlib.Data.` as in `lts_import_lint.md`).
  Deduplicated union is the candidate list, not a green claim:
  each import must earn its place at the serialized check.
- Import lists are pin-specific: audit at repo pin Lean
  v4.34.1 / Mathlib d13f23b7 first, then submission pin
  v4.33.1 (module renames fixed in the submission copy only).
  R3's 16→10 minimisation is audited, not yet applied/green;
  do not quote 10 as green, and do not copy R3's list here.

## 5. Header checklist (template constraints)

The header is linted as text, comments included, on exact
bytes. It must contain, with no double-quote character and none
of the eight forbidden tokens named anywhere in the file
(reword instead of naming them):

- Identity: calibration artifact for the t=7 slice of R3 H3;
  parent step `Goormaghtigh.goormaghtigh_conjecture.R1.H2`;
  explicitly not a leaf discharge, not submitted.
- Credits, scoped: JasonSandoz; theorem guidance Gemini
  (Google) Neon High. OpenAI (`openai/math`) / Tariolle
  (arXiv:2612.26449) credits belong to spectral-tail H1
  material only — do not copy them onto this file.
- Provenance per §3.5 verbatim: PARI/gp version, exporter
  script + sha256, date, `bnfcertify=1` (C7 unconditional),
  normalisation, isoUsed=0, kerDim = kerDimUpper = 1,
  sigma 15/15, cond1=1, cond2 vacuous with the screen values.
- Honesty labels: finite layer proves dim ker M = 1 and
  nothing about K(S,2) or local conditions; B1/B2a absent
  named obligations; B2b/B3 labelled theory; GateCert3 shape /
  vanishes status (leafed until discharged); Stage-1 row
  necessary-not-sufficient; square cert exporter-asserted,
  rows verifier-recomputed; equation form on both sides of
  the glue with the conversion lemma named.
- No stale status: header state (checked / unchecked, pin,
  import count) matches the latest check log and STATUS in
  the same turn. The current GateCert draft header never
  ships as-is.

## 6. Lint + measurement protocol (acceptance)

Serialized, main agent only, smallest first; quiesce swarm and
pre-flight memory before the check. In order:

1. Text lint on exact bytes before Lean: every `^import` line
   matches the allowlist (§4); word-boundary grep over raw
   text, comments included, for the eight forbidden tokens —
   zero hits; zero line-initial `#`; zero double-quote
   characters; zero `@[` until attribute-syntax status is
   confirmed.
2. Serialized check at repo pin v4.34.1: log command / exit /
   elapsed / peak memory. Acceptance: 3 Selmer decide
   identities green, GateCert3 finite checks green,
   `finrank_ker_eq_kernelDim` applied not restated, slack by
   omega, concluding statement carries the §0 hypotheses.
3. Axioms in a scratch file only (never in the artifact):
   subset of {propext, Classical.choice, Quot.sound}.
4. Submission-pin check v4.33.1; import/module drift fixed in
   the submission copy only, then lint re-grep on the new
   exact bytes.
5. Measurement record (the deliverable): total lines / bytes;
   lines and bytes split generic-layer / C7 data / GateCert3 /
   glue; `decide` count split by kind (3 Selmer identities,
   GateCert3 finite checks, any fallback norm_num recorded);
   check wall time and peak memory at each pin; largest
   finite check named. C7 F2 data expectation ~2 KB
   (amb 18); whole Branch B layer ~35 KB data + ~150 lines
   generic + ~30 lines per curve — measured C7 numbers
   replace these estimates for H3, and only for H3-shaped
   curves.
6. Extrapolation discipline: C7 measurement does not size the
   56×56 decide (t16; timed separately before Branch A shape
   is committed — fallback bitmask-row encoding plus one
   conversion lemma, never a silent per-curve switch), does
   not size H4 (naive ~7,766 lines / 1,411 decides, ~6×
   ceiling; batching experiment decides single-file vs
   reduction split before R3), and does not discharge any
   theory field. Coleman bridge dedup (floor ~3,200 lines
   before per-curve data) is a separate packaging
   prerequisite.
7. On EXIT:0, update STATUS / plan / README / OBLIGATIONS and
   `drafts/lts_next.md` queue in the same turn; header
   re-synced. On failure, log verbatim, no silent cap or
   encoding change, hypothesis stated before any rerun.

Do-not-write, from this artifact alone: "H3 closed", "C7
closed" unqualified (finite layer + vacuous cond2 + leafed
shape/vanishes), "gate rows verified" unqualified, any %
closure claim, bare kerDim for iso-row curves, GRH labels
dropped for C13/C19/t9–t18, `curve_A ≤ 19` as current state
before the wiring patch lands, H2 leaf shrink to t≤19.

## Friction footer

- Trouble: the calibration step was one bullet in `lts_next.md`
  step 2, but its inputs live in five bridge notes with
  different vintages — the Selmer bridge still labels t6/t8
  GRH-conditional, the assembly bridge quotes `curve_A ≤ 22`
  as current while the queue freezes t≤19 as target, and the
  C7 JSON on disk is pre-v2 (no kerDimUpper, witness and
  primality fields still present). Reconciling which numbers
  are measured, targeted, or superseded took longer than
  writing the spec.
- Rule: every calibration/packaging spec states, per input,
  its vintage and governing source when notes disagree
  (status sheet > bridge note for data status; queue >
  bridge note for target shapes), and names the schema
  version the on-disk export actually is versus the version
  the consumer requires. Briefs state input form, superseded
  patch, canonical owner, and interim resting point.
- Expected effect: the first closed curve is built once,
  against frozen shapes and schema v2, and its measurement —
  not re-derived estimates — sizes H2/H3; no agent re-proposes
  the rejected H2 shrink or transcribes pre-v2 JSON.
