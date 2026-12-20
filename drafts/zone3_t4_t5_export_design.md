# Small-t C4/C5 Selmer export design — general script (2026-12-19)

FOCUS H2. Design only: no Lean run, no git, no heavy CAS by this
agent. Nothing here closes C4, C5, `closed_small_t`, or H2.
Base: `drafts/zone3_t4_t5_pipeline.md` (thresholds, field data,
gates), `drafts/zone3_audit.md` §4, exporter
`drafts/selmer_export_general.gp` (schema v2, unrun at t=4,5).
All runs below are main-agent serial CAS (one heavy job at a
time; `bnfcertify` C13 currently owns the slot), then a generic
verifier, then serialized Lean instantiation. Uncommitted until
both walls finished.

Terminology: "small-t curves C4/C5", not Zone 3 (name collision).
Curve C_t: x²+x = h_t(y), genus t−1, descent field
K=Q[z]/(g_{2t}), g_{2t}=z^{2t−1}+4(z^{2t−2}+…+1), D0=[(0,0)−∞],
δ(D0)=−z. Normalisation as exported by the general script:
odd-degree model, S-unit ambient, D0 counted, torsion not
subtracted (N0–N6).

## 0. Thresholds — zero slack at both t

| t | g | deg K | sig | unit rank | S_fin (pinned) | \|S_K\| | ambient = t+\|S_K\| | M | Exact-3 threshold t−3 | expected ker | expected rank M |
|---|---|-------|-----|-----------|----------------|---------|----------------------|---|------------------------|--------------|-----------------|
| 4 | 3 | 7 | (1,3) | 3 | {2,3,23,282809} | 10 | 14 | 14×14 | **1** | 1 (=⟨d0⟩) | 13 |
| 5 | 4 | 9 | (1,4) | 4 | {2,3,16739804569} | 10 | 15 | 15×15 | **2** | 2 (=⟨d0,d3⟩ claimed) | 13 |

Field inputs (pipeline §0, sympy/audit, to be confirmed by the
export run itself, not assumed): t4 disc(g8)=−2¹²·23·282809,
index 8, d_K=−2⁶·23·282809; t5 disc(g10)=2¹⁶·16739804569,
index 16 **predicted, unverified**, d_K=2⁸·P predicted.
Splitting types: t4 2:(1⁷), 3:(1,1)(2,1)³, 23:(1,2)(1,1)(4,1),
282809:(1,2)(5,1); t5 2:(1⁹), 3:(1,1)(4,1)²,
P:(1,2)(1,1)⁴(3,1). The script prints `dec` types and
disc/index/sign — mismatch against this table is a stop, not a
silent S change (see §2 on pinning S explicitly).

Row budget (general formulas: norm rows 1+|S_fin|; beta target
t−1 at v=2, #primes-above-v −1 at odd v; M square):

| t | norm rows | local rows by v | local total | minimal-S (drop 3) |
|---|-----------|-----------------|-------------|--------------------|
| 4 | 5 (sign,2,3,23,282809) | 2:3, 3:3, 23:2, 282809:1 | 9 | 10×10, ker must agree |
| 5 | 4 (sign,2,3,P) | 2:4, 3:2, P:5 | 11 | 12×12, ker must agree |

Zero-slack consequences, pre-registered (pipeline §0):
- ker above threshold at either t kills p=2 Exact-3 there
  (extra Selmer class / Sha[2] / ker ψ>0 indistinguishable from
  the matrix alone). It does **not** kill the curve: odd-p
  Chabauty/MW sieve (pipeline §5: t4 p=5, t5 p=3) needs only
  rank<g, and kerDim still exports a rank bound. Do not spend
  CAS time forcing p=2.
- ker below expected is also a stop: t4 ker=0 contradicts
  d0∈ker, d0≠0 (script asserts both, so ker≥1 or it dies
  earlier); t5 ker=1 contradicts the claimed rank-2 / D3
  independent class — either the claim is wrong or the matrix
  is, diagnose before any Coleman annihilator count is set.
- Rank lower bound stays load-bearing and is **not** supplied
  by this export: rank≤kerDim (B3) plus D0 (t4) / D0,D3 (t5)
  independent non-torsion (pipeline §3) is what pins
  rank=kerDim and Sha[2]=0.

## 1. Why the general script, and what it does not do

`selmer_export_general.gp` already implements the pipeline §2
design generically: pinned ambient basis (−1, fundamental
units, π₂=z^t/2, π₃=−1−z tried first and valuation/norm
validated, `bnfisprincipal` e=0 fallback for the rest), D0
coordinates via `bnfisunit` with reconstruction asserted, norm
matrix with rank asserted, beta search with span targets,
isotropy (incl. self-pairing) asserted per accepted beta,
stacked square M, d0∈ker asserted, minimal-S cross-check when
3 is a removable anchor (it is at both t: 3∤disc), F2 kernel
basis / left inverse / projComplement with all three
F2KernelCert identities verified in GP before export, schema-v2
JSON with provenance, flags, witnesses, row labels. No per-t
script fork is needed; t=4,5 are env parameters.

Gaps the design must route around, not paper over:
1. **Threshold assertion precedes export.** The script asserts
   `kerDim <= threshold` (and `kerDim == expectedKer` if set)
   before writing JSON. A zero-slack failure therefore leaves
   no matrix export — only the log line `M rank=… kerDim=…`
   printed just before the assert. §3 two-phase run fixes this
   without editing the script.
2. **No D3 identification at t5.** Kernel basis columns are
   raw `matker` output; `d0Coords` locates d0 in that basis,
   but the second basis vector is unidentified. It must not be
   labelled d3 in STATUS/OBLIGATIONS until the D3 descent
   coordinates are derived and matched (pipeline §2: guessing
   d3 forbidden; a-posteriori identification labelled as such).
3. **Certify flag vocabulary.** `SELMER_CERTIFY_MODE=2` runs
   full `bnfcertify(bnf)` in-script and exports flag
   `CERTIFIED`; mode 1 (quotient) or an external result via
   `SELMER_CERTIFY_RESULT=1` exports the weaker
   `CERTIFIED-QUOTIENT` wording even if the external run was
   full. So: certify in-script with mode 2, do not pre-certify
   separately (pipeline Step A is subsumed; deg 7/9 vs C7
   deg 13 certified in 3.8s, so seconds expected — expectation,
   not a measured bound). Note the script calls `bnfinit(g)`
   without flag 1; full certify returning 1 is what certifies
   class group + units, and the export flag says exactly that.
   If mode 2 stalls, fall back to mode 1 and record units as
   uncertified — do not upgrade the flag by hand.
4. **Verifier is C7-hardcoded.** `c7_selmer_export_verifier.py`
   pins ambient 18, ker 1, C7 primes/labels. It cannot verify
   t4/t5 exports. §4 specifies the generic verifier; writing
   it is a separate disjoint-scope task, not part of the CAS
   run.
5. `parisize` is set to 4 GB in-script on a ~7.8 GiB machine:
   run only with the CAS slot free and no Lean check in
   parallel (serialized rule), pre-flight `free -h` in the log.

## 2. Pinned parameters

Pin S explicitly via `SELMER_S` rather than relying on the
default (field-disc primes + 3): at t5 the index/d_K are
predictions, and an explicit S makes any disc surprise show up
as an assertion/dec-type mismatch instead of a silently
different ambient. Model-bad primes (dividing disc(g)) are then
a subset of S at both t, so `omittedModelBadPrimes` must export
as `[]` — non-empty is a stop (269 rule), not a warning to
wave through. `SELMER_BRANCH=zone3` (label only; curve depends
on t). `SELMER_CAND_MAX` default 2000; beta targets are small
(≤5 per place), candidate families include integers ±k and
k/p, k/p² — widen only on a named span-short failure.

## 3. Run protocol (main agent, serial, t4 before t5)

Phase 1 — exploratory export (always): threshold override so a
zero-slack failure still exports the matrix for the odd-p
fallback and diagnosis. The override is visible in the JSON
`threshold` field and the log; this export is never the
canonical one.

```sh
cd ~/workspace/goormaghtigh-lean
SELMER_T=4 SELMER_BRANCH=zone3 SELMER_S=2,3,23,282809 \
  SELMER_CERTIFY_MODE=2 SELMER_THRESHOLD=99 \
  SELMER_OUT=drafts/t4_selmer_export_exploratory.json \
  timeout 1800 gp -q drafts/selmer_export_general.gp \
  > drafts/pari_20261219_t4_selmer_exploratory.log 2>&1; echo EXIT:$?
```

t5 identically with `SELMER_T=5 SELMER_S=2,3,16739804569`,
`t5_…` paths. Acceptance to proceed: EXIT 0, `RESULT
selmer_general PASS` line, certFlag `CERTIFIED`, dec types and
disc/index/sign match §0 (t5 index 16 confirmed or stop and
recompute S/d_K), `omittedModelBadPrimes=[]`, minimal-S ker
agrees, beta span dims equal §0 row budget, isotropy all true.

Phase 2 — canonical strict export (only if phase-1 kerDim is
at threshold): rerun with defaults for threshold and expected
ker asserted, canonical output path. Cheap at these degrees;
the rerun, not a hand-edited JSON, is the evidence.

```sh
SELMER_T=4 SELMER_BRANCH=zone3 SELMER_S=2,3,23,282809 \
  SELMER_CERTIFY_MODE=2 SELMER_EXPECTED_KER=1 \
  SELMER_OUT=drafts/t4_selmer_export.json \
  timeout 1800 gp -q drafts/selmer_export_general.gp \
  > drafts/pari_20261219_t4_selmer.log 2>&1; echo EXIT:$?
# t5: SELMER_T=5 SELMER_S=2,3,16739804569 SELMER_EXPECTED_KER=2
#     SELMER_OUT=drafts/t5_selmer_export.json
```

Outcome table (read kerDim from phase 1; phase 2 only on pass):

| t | kerDim | verdict |
|---|--------|---------|
| 4 | 1 | Exact-3 threshold met; dim Sel=1 under CERTIFIED+B2b; rank=1 pending §3 lower bound. Phase 2 + verifier + Lean F2KernelCert instance. |
| 4 | ≥2 | p=2 Exact-3 dead at t4. Export stands as rank bound rank≤kerDim; pipeline §5 route 2 (p=5 sieve/Coleman) primary. No phase 2. |
| 5 | 2 | Threshold met; dim Sel=2 under flags; rank=2 pending D0/D3 lower bound + D3 identification (gap 2). Phase 2 + verifier + Lean instance. |
| 5 | 1 | Stop: contradicts claimed D3 class. Diagnose beta span / S / D3 claim before proceeding; do not set annihilator count. |
| 5 | ≥3 | p=2 Exact-3 dead at t5; rank bound exported; p=3 sieve route primary, index-72 flag (pipeline §3/§5) still owed. No phase 2. |

Any assertion failure (d0∉ker, d0=0, isotropy, span short,
e≠0 in `bnfisprincipal`, class group nontrivial, certify≠1)
is a pipeline/field bug or a Gate-A event per pipeline §1–2:
log preserves the named place/prime; fix cause, rerun phase 1.
STATUS.md updated same turn a log lands (agents.md CAS-log
rule), with kerDim stated as computed, never rounded to
expected.

## 4. Generic verifier spec (separate task, before Lean)

Parameterised by the export's own fields, no hardcoded dims.
Must check, exactly over F2 / rationals, exit 0/1/2 as the C7
verifier:
- schema v2; t, branch, genus, degree, threshold (canonical
  export: threshold=t−3, expectedKerDim=kerDim), certifyMode=2,
  certifyResult=1, flags contain `CERTIFIED` and B2a/B2b/B3
  theory-bridge labels (finite data verified; bridges stay
  labelled obligations, as in the C7 verifier header);
- descentPrimes equals pinned S (§2), omittedModelBadPrimes
  empty, ambientDim = t+|S_K| recomputed from betaSpanDims
  targets (t−1 at 2, #dec−1 odd — dec counts cross-checked
  against §0 splitting types, supplied as verifier input);
- localMatrix square ambientDim, entries 0/1, rowLabels length
  ambientDim with norm labels first in S order, rank =
  ambientDim−kerDim, leftKernelBasis dim = kerDim and
  annihilates M on the left;
- three identities: M·kernelBasis=0, basisLeftInv·kernelBasis=I,
  kernelBasis·basisLeftInv + projComplement·M = I;
- d0 nonzero, M·d0=0, kernelBasis·d0Coords=d0; t4 additionally
  kerDim=1 forces d0Coords=[1] (ker=⟨d0⟩, check it);
- ambientGeneratorCoeffs shape ambientDim×degree of
  [num,den] string pairs; localWitnesses count = local-row
  total (9 at t4, 11 at t5), each witness v in S, fY0
  recomputed from y0 and t and matched, square certificate
  rechecked (valuation 0 + unit 1 mod 8 / Legendre 1);
- minimalS size/rank/kerDim match §0 (10/9/1 t4 canonical,
  12/10/2 t5 canonical; exploratory: kerDim as computed).
Mutation tests rerun (flip a matrix entry, a d0 coordinate, a
witness y0 — each must fail), following the C7 verifier
pattern. Verifier PASS is required before the Lean
F2KernelCert instance is drafted from the export; Lean check
itself is main-agent serialized, matrix decide/kernel cost at
14×14/15×15 expected trivial.

## 5. What this export does and does not discharge

Does (on canonical PASS + verifier PASS): dim Sel = kerDim at
threshold under CERTIFIED class/units + labelled B1/B2a/B2b,
rankBound = kerDim under B3, concrete F2KernelCert data for
the Lean bridge, minimal-S consistency. Feeds pipeline §6
steps 2–3 and the Coleman annihilator count g−rank (2 at both
t, once rank lower bound lands).

Does not: rank lower bound or Sha[2]=0 (pipeline §3), D3
identification / index parity at t5, Coleman/sieve seal
(pipeline §5, p=2 data-source problem unchanged), the
exhaustiveness structure fix (pipeline §4 — do not instantiate
the current `rational_points` shape), wiring to
`h_zone3_t4/t5`, `closed_small_t`, or R3 H4 (t3 + t2 leaf still
owed). OBLIGATIONS: t4 rows 36–42 close per-field only with
log+verifier evidence; t5 rows must be created at structure
creation (pipeline §4), this export alone creates none.

## Friction footer

- Slowed by: reconciling three sources with different
  conventions — pipeline §2 (per-t C7-style export, Step A
  separate certify), general script (schema v2, in-script
  certify modes, threshold-assert-before-export), C7 verifier
  (hardcoded dims) — none states how t4/t5 specifically should
  invoke the general script.
- Guessed: certify runtime at deg 7/9 (extrapolated from C7),
  beta candidate sufficiency at 282809/P (targets 1 and 5;
  assertions fail loudly), t5 index 16 (inherited prediction,
  labelled, run confirms or stops).
- Rule that would help: general-script header states the
  exploratory-vs-canonical run pattern for zero-slack t
  (threshold assertion precedes export, so a failing t exports
  nothing) — or the script exports before asserting threshold,
  with PASS/FAIL in the RESULT line only.
