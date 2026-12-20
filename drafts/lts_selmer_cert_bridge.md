# LTS Selmer certificate bridge — finite layer into single-file leaves

Date: 2026-12-19. LTS bridge 3/10, disjoint scope: this file only.
No Lean run, no git; main agent checks serially. Nothing here
closes a leaf, H2, or R1.H2; nothing submitted, everything
uncommitted until both walls finish (Jason). Sources:
`h2_selmer_kernel_cert.lean` (154 lines, checked EXIT:0 in 4s at
repo pin v4.34.1, log
`drafts/check_20261219_h2_selmer_kernel_cert.log`, toy instance
only — no real curve instantiated in Lean yet),
`drafts/cert_shape_mapping.md` §3/§6 (canonical shapes),
`drafts/wall2_selmer_bridge_design.md` (bridges B1/B2a/B2b/B3),
`drafts/selmer_lean_instantiation_t7.lean.txt` (355 lines,
unchecked template, written before the C7 export existed),
`drafts/c7_selmer_export.json` + verifier PASS, PARI RESULT lines
cited in §2, `drafts/lts_packaging_plan.md` §0/§3/§4/§6/§7
(constraints; its §3/§4 size estimates predate the Selmer data
and are superseded by §3 below for this layer).

## 0. Verdict

The Selmer finite layer is LTS-packageable now, and it is not the
size problem. Per curve it is three `decide +kernel` matrix
identities over ZMod 2 plus one generic finrank theorem shared
by all curves. The honest blockers are unchanged and are theory,
not packaging: B1 (ambient exhausts K(S,2)), B2a (rows are
exactly the local conditions), B2b (fake-to-true via ker psi),
B3 (rank ≤ Selmer dim) have no Lean proof and no honest field
type yet. In an LTS proof file they therefore cannot be
structure fields filled by transcription — a field whose value
is a proof of B1 is a hypothesis the leaf proof would have to
supply, i.e. the leaf would not be proved. They must either
(a) be proved in-file (library-scale, not this bridge), or
(b) appear in the reduction leaf statement itself, so the leaf
is explicitly conditional and a later reduction discharges it.
Option (b) is the only route consistent with the R3 4-leaf cap
plus per-leaf reductions. This document specifies the finite
layer that sits under either option, so that when B1–B3 land in
some form, instantiation is transcription, not redesign.

## 1. Canonical shape (do not redesign per leaf)

One copy of the generic layer per LTS file that needs it
(H3 Branch B file; H2 Branch A file or its per-t reductions):

- `F2KernelCert ambientDim localRows kernelDim` exactly as in
  `h2_selmer_kernel_cert.lean`: `localMatrix`, `kernelBasis`,
  `basisLeftInv`, `projComplement`, and the three identity
  fields `basis_in_kernel`, `leftInv_basis`, `proj_identity`.
  The projection identity is load-bearing: it proves the kernel
  upper bound (no kernel vector outside the claimed span), which
  list-of-basis shapes (GEN/C7 `kernelBasisMod2`) cannot.
- Generic theorems `ker_eq_range` and
  `finrank_ker_eq_kernelDim`, proved once (~70 lines).
- `SelmerBridgeCert` interface with `fakeDim` renamed
  `fakeSelmerDim` (cert_shape_mapping §1), parameter order
  `(t fakeSelmerDim kerPsiDim selmerDim rank ambientDim
  localRows)`, slack as a field
  `fake_add_ker_le_threshold : fakeSelmerDim + kerPsiDim ≤ t - 3`
  (GEN form wins for umbrella assembly; standalone
  `selmer_dim_le_of_cert` keeps the hypothesis form and the
  umbrella passes the field).
- Assembly output consumed downstream is exactly
  `selmerDim ≤ t - 3 ∧ rank ≤ t - 3`, converted once to
  `rank + 2 ≤ g` with `g = t - 1` at the Coleman interface.
  Threshold arithmetic lives here and nowhere else.

Imports for this layer (audit at submission pin v4.33.1, §6):
the six in the checked file — `Mathlib.Algebra.Field.ZMod`,
`Mathlib.LinearAlgebra.Dimension.Constructions`,
`Mathlib.LinearAlgebra.Dimension.Finrank`,
`Mathlib.Data.Matrix.Mul`,
`Mathlib.LinearAlgebra.Matrix.Notation`,
`Mathlib.LinearAlgebra.Matrix.ToLin`. Minimal-import rule:
copy verbatim to first green at the submission pin, then
minimize and recheck serially. No wholesale `import Mathlib`,
no repo-local import of `h2_selmer_kernel_cert` in a submission
copy — the generic layer is inlined.

## 2. Data inventory (measured, 2026-12-19)

RESULT lines from PARI logs; `kerDim` is the fake-Selmer kernel
dim of the stacked norm+local matrix M, `cond1` is the Stoll
sigma condition. All matrices are square: localRows = ambientDim
(norm rows + local rows), so `localMatrix` and `projComplement`
are each ambientDim² F2 entries.

Branch B (H3): C7 amb 18, kerDim 1, sigma 15/15, cond1=1,
isoUsed=0, h_K=1 bnfcertify-certified, JSON export + verifier
PASS. C13 amb 45, kerDim 2, sigma 27/27, cond1=1, isoUsed=0,
GRH-conditional (full and quotient bnfcertify both EXIT:124).
C19 amb 52, kerDim 6, sigma 39/39, cond1=1, isoUsed=1 (one
ALGEBRAIC-B2a iso row at v=2, to be replaced by a true row
before its data is quoted as exact), GRH-conditional.

Branch A (H2) done: t6 amb 16 kerDim 3 depUsed=1; t8 amb 28
kerDim 3; t9 amb 32 kerDim 4, clgp order 2 (Cl[2] contribution
must be carried in kerPsiDim accounting, slack t-3=6 still
absorbs kerDim 4 + 1); t10 amb 39 kerDim 2; t11 amb 26
kerDim 4. All sigma full rank 2t+1, cond1=1, isoUsed=0,
GRH-labelled. In flight / owed: t14 amb 47 (running at write
time, no RESULT quotable); t12 amb 39, t15 amb 34+c3,
t16 amb 56, t17 amb 31, t18 amb 45+c3 (plans in
`drafts/branchA_t*_export.md`); t19 reuses C19 data, no
duplicate slot. t20/21 need no Selmer data (height + finite
certificate, closed modulo wiring); t22 eliminated.

Slack check against threshold t-3: every completed curve has
kerDim ≤ t-3 with margin except t6 (kerDim 3 = t-3, zero
slack: kerPsiDim must be 0 there, so t6's clgp-trivial GRH
label is load-bearing and its certify slot matters most).
kerPsiDim = 0 is never required in general; the field is
`fakeSelmerDim + kerPsiDim ≤ t - 3`.

## 3. Size and decide budget (supersedes packaging-plan estimates)

Per curve, F2 data transcribed: localMatrix amb² +
projComplement amb² + kernelBasis amb·kerDim +
basisLeftInv kerDim·amb entries. At matrix-notation density
(~3 chars/entry) the largest curve (t16, amb 56) is
2·56²·3 ≈ 19 KB; C19 (amb 52) ≈ 16 KB; C7 ≈ 2 KB. Whole
Branch B layer ≈ 35 KB of data + ~150 lines generic + ~30
lines per-curve instance/assembly. Whole Branch A layer
(11 curves, amb 16–56) ≈ 130 KB data if all in one file —
that, not the machinery, is what pushes H2 toward a per-t or
t-range reduction of its own step; per-curve files are each
comfortably inside the ~1,300-line / ~130 KB soft ceiling.
Decide load: exactly 3 `decide +kernel` identities per curve
(33 total Branch A, 9 Branch B), largest a 56×56 ZMod 2
matrix product equality. This must be timed once at the
largest size before the shape is committed (main agent,
serialized): if kernel decide on 56×56 is slow, fallback is
bitmask-row encoding (rows as Nat, identities by decide on
Nat bitwise ops) plus one conversion lemma to the matrix
form — do not silently switch encoding per curve.

What is deliberately NOT transcribed into LTS files:
`ambientGeneratorCoeffs` (rational unit/S-prime generator
coefficients — the largest data in the JSON, consumed by no
Lean theorem while B1 is absent; provenance header names the
export instead), `localWitnesses` square certificates and
`isotropyChecks` (exporter-asserted, verifier-recomputed, not
Lean-checkable as exported — schema gaps 2–3 of the t7
template), `minimalS` rank/kerDim (no matrix exported, gap 4),
`localRowsFast` Gram/coordinate blocks (exporter internals;
the rows they produce are already in localMatrix). Stoll sigma
data (`stollSigma`: sigmaMatrix (2t+1)×kerDim, sigmaD0,
cond1) is transcribed only into the file whose Coleman/Stoll
consumer actually reads it, as data with its S1a theory label;
it is not part of the Selmer kernel cert and must not be
counted as discharging B2a/B3.

## 4. Schema fixes required before transcription

From the t7 template gaps, still open:
1. `localWitnesses_length` demands localRows witnesses; export
   has localRows − normRows (13 vs 18 at C7). Restate the
   interface length as the local-row count, or drop the field
   from the LTS interface entirely (witnesses are not
   transcribed, §3). Do not pad with norm-row quadruples.
2. Witness quadruple encoding is lossy (signs/numerators
   dropped). If witnesses ever enter Lean, redefine the type
   first (cert_shape_mapping §3); until then no witness field.
3. `descentPrimes_prime` for the large ramified prime
   (17-digit at C7, larger later) cannot be assumed
   norm_num-feasible; either export a primality certificate
   form Lean can check cheaply, or drop the primality field
   from the LTS interface (nothing downstream consumes it
   while B1/B2a are absent). Dropping is preferred.
4. Exporter must emit, per curve, the exact Lean-ready tables
   (localMatrix, kernelBasis, basisLeftInv, projComplement)
   in pinned row order with row labels, plus d0 and
   leftKernel as cross-checks. C7 JSON already has this shape
   (`kernelCert` block); C13/C19/Branch A fast exporters
   currently print M/ker to log only — JSON emission in the
   C7 schema is owed before transcription, with empty-vector
   guards (the C7 post-PASS concat crash) and verifier
   recomputation in the same slot.
5. Header provenance per curve, verbatim from export:
   tool + version, script, sha256, date, GRH/certify flag,
   normalisation (odd-degree model, S_fin, D0 counted,
   torsion not subtracted). A bare kerDim without
   normalisation is not importable. No double-quote character
   anywhere in submission copies, comments included; credit
   Gemini (Google) Neon High in every derived file.

## 5. Honesty labels that must survive packaging

- B1/B2a: absent fields, named obligations; header states the
  finite layer proves dim ker M = fakeSelmerDim and nothing
  about K(S,2) or local conditions.
- B2b `selmer_dim_eq` and B3 `rank_le_selmer`: labelled theory
  fields; in a leaf proof they are either proved or part of
  the leaf statement (§0), never filled by `by decide` on the
  numerics alone — the numeric instance (e.g. 1 = 1 + 0 at C7)
  is not the bridge.
- GRH: every curve except C7 is GRH-conditional today
  (bnfinit class group, certify timed out or not run; t9 clgp
  order 2 likewise). Header and STATUS label it; no leaf is
  claimed closed on GRH data without Jason decision. t6
  zero-slack makes its label load-bearing (§2).
- isoUsed/depUsed: C19 isoUsed=1 row is ALGEBRAIC-B2a, not an
  exact local row; t6 depUsed=1 likewise flagged. Replace
  with true quad/divisor rows or carry the flag into the leaf
  statement; do not transcribe as exact.
- cond1=1 is a finite F2 fact about the sigma matrix; its
  Stoll S1a content is a labelled bridge, not a Selmer
  dimension proof.

## 6. Instantiation order and acceptance gates

Serialized, main agent only, smallest first; each step green
log + axiom scratch (standard axioms only, scratch never
submitted) + STATUS/OBLIGATIONS update before the next.
1. C7 instance from existing JSON (amb 18): transcription
   only, 3 decide identities; proves the pipeline end-to-end
   at repo pin, then submission pin v4.33.1 (import/module
   drift check per packaging plan §6).
2. Largest-size decide timing: t16-shaped 56×56 identity
   (synthetic or real when t16 lands) before committing
   Branch A to one file vs per-t reduction.
3. C13, then C19 after iso-row replacement; JSON emission +
   verifier first (§4.4).
4. Branch A in exporter-completion order t8, t10, t11, t9
   (clgp accounting), t6 (zero slack), then t14/12/16/15/17/18
   as data lands; t19 reuses C19 instance.
5. Only then leaf assembly: Selmer layer + Coleman layer +
   B1–B3 in whatever form §0 resolves to. Packaging estimate
   for H2/H3 is replaced by measured size/time of the first
   assembled curve file, not extrapolated from §3.

Acceptance per curve instance: identities decide-green,
`finrank_ker_eq_kernelDim` applied (not restated), slack field
proved by omega from exported numbers, header provenance +
GRH/iso flags present, forbidden-token lint zero, axioms
subset of {propext, Classical.choice, Quot.sound}.

## Friction footer

- Slowed by: three overlapping shape sources (kernel cert file,
  cert_shape_mapping, t7 template) with the template predating
  the export it templates; packaging-plan size estimates
  predating all Selmer data. Reconciling which numbers were
  measured vs estimated took longer than the bridge design.
- Guessed: 56×56 decide +kernel cost (untimed — gate 2 exists
  because of this); that dropping descentPrimes_prime and
  ambientGeneratorCoeffs loses nothing downstream (true while
  B1/B2a absent, recheck when they land); t14/t15/t18 ambient
  dims from plans, c3 unresolved for t15/t18.
- Rule that would help: exporter briefs ship the Lean-ready
  JSON schema (C7 kernelCert block) as part of acceptance, so
  no curve lands as log-only M/ker prints needing a second
  emission pass; packaging briefs name which estimates a new
  measured result supersedes, in the same turn the result
  lands. Candidate for agents.md trouble log.
