# C13 Selmer JSON export plan (blocking Stoll cond2)

Date: 2026-12-19 ~21:50 PST. Scope: plan only. No Lean, no git,
no CAS run by this agent. Main agent owns the serialized CAS slot.

## 0. Why this is the blocker

- Computed result already exists, log-only:
  `drafts/pari_20261219_c13_selmer_fast3.log` (442s, EXIT:0)
  `RESULT c13_selmer rank=43 kerDim=2 sigma_rank=27/27 cond1=1
  g0ok=1 isoUsed=0 depUsed=0 GRH=1`.
  Ambient 45, S={2,3,538073,1167482317,3456875449,
  140841385373621}, local targets/spans 12/8/5/5/3/5 (38 local
  rows) + 7 norm rows = square M 45x45, rank 43.
- `drafts/stoll_cond2_c13_design.md` §0/§3: C13 is the first
  genuine cond2 gate (s=2, kerSigmaDim=0, rank sigma=2,
  im sigma 4 elements vs pi2(Gamma) 2; vacuity fails).
  Halving export must echo `testLabels`/`testCoeffs` and
  `sigmaMatrix`/`sigmaD0` verbatim from the C13 Selmer export.
  No JSON => nothing verbatim to echo => cond2 cannot start
  honestly. Emit this JSON first; do not hand-transcribe sigma
  data from the log into the halving script.

## 1. Diagnosis: writer absent, not crashed

- `drafts/c13_selmer_fast.gp` (1054 lines) is a hand-parametrised
  C7 copy: header still says `c7_selmer_export.gp`, S_fin=[2,3,17,P],
  M 18x18. Body was adapted (fcurve degree 25, gens 45,
  gens[14]=x^13/2, rest=31, targets [12,8,5,5,3,5], M 45x45,
  sigStageFast(...,45,13,...,14,...)) but the export tail was
  cut: after `sig = sigStageFast(...)` it only prints
  `M=`, `ker=`, `Md0=`, `d0=` (twice), sigma summary, RESULT,
  then `main(); quit;`. There is no `write(...)`, no witjson,
  no kernelCert construction.
- Reusable pieces already in-file, defined but uncalled at tail:
  `sigJson(sig)` (line ~259, full stollSigma object incl.
  testLabels/testCoeffs/sigmaMatrix/sigmaD0/kerSigmaBasis/
  cond1), `jvec`/`jmat` (empty-guarded), `coeffrow`,
  `f2solve` (line ~138). `fastJson()` (~521) is C7-shaped:
  hardcodes gram2/gram3/gram17/gramP + coordGens*/betaCoords*
  for 4 places; C13 has 6 places. It must be generalised
  (keyed by prime string, per c13_export_fast_plan.md §6),
  not called as-is — calling it would silently drop places
  538073/1167482317/3456875449 and mislabel 140841385373621
  as "P" while gram17 would actually be place 3's successor.
- Witnesses are collected in-memory (`witnesses`, 38 entries,
  point/quadpair/divpoly shapes) and fast coords in
  `fastG/fastCoordGens/fastBetaCoords/fastDim/fastMs[1..6]`;
  all lost at exit. Hence a rerun is required; the log alone
  cannot reconstruct witnesses, ambientGeneratorCoeffs,
  testCoeffs, or Gram blocks. Do not attempt log-scraping
  as the export (M/ker/d0 in log are for cross-check only, §5).

## 2. Schema decision: schema v2, C7 keys as subset

Emit `drafts/c13_selmer_export.json` in schema v2 so the
existing `drafts/generic_selmer_verifier.py` verifies it with
no new verifier code. That verifier rejects v1 shapes loudly
(leftKernel vs leftKernelBasis, rank vs rankBound). Keep the
C7 v1 key names where v2 agrees (provenance, normalisation,
t, fakeDim, kerPsiDim, ambientDim, localRows, descentPrimes,
ambientGeneratorCoeffs, kernelCert{localMatrix,kernelBasis,
basisLeftInv,projComplement,rowLabels}, d0, localWitnesses,
betaSpanDims, isotropyChecks, stollSigma, localRowsFast) and
add/rename exactly what v2 requires:

- `schemaVersion: 2`, `branch: "B"`, `genus: 12`, `degree: 25`,
  `threshold: 10` (=t-3), `expectedKerDim: 2`, `kerDim: 2`,
  `fakeDim: 2`, `selmerDim: 2`, `rankBound: 2` (not `rank`;
  rank itself is not computed — cond2/generator search owed).
  kerPsiDim=0 stays THEORY-BRIDGE-B2b-labelled, from
  Cl_S[2]=0 under GRH ambient (bnfsunit res5 printed
  S-classgroup [1,[],[]] in fast3 log; clgp trivial, 12 fu).
- `modelBadPrimes`: include 269 (disc(f) divisible by 269^2,
  unramified index prime, index=1101824=2^12*269) plus S_fin;
  `omittedModelBadPrimes: [269]`. Generic verifier warns on
  omission by default, errors only under --canonical: correct
  strength, since the 269 audit (§4) is still owed. Never
  export omitted=[] to make --canonical pass.
- `fieldDisc` + `index: 1101824`: fieldDisc prime support
  inside S_fin (2^24 * 538073 * 1167482317 * 3456875449 *
  140841385373621, sign +; signature (1,12) asserted in
  script). Export as decimal string if verifier expects
  string/int per its parser — check parser before writing
  GP string code, do not guess.
- `d0Coords: [1,0]`: ker basis col 1 = d0 exactly (fast3 log:
  d0=[1,0,1,0,0,0,1,0,0,0,1,1,0,...0], ker col2 sparse with
  1s at rows 7,11,12). Assert in GP, don't assume ordering
  survives rerun: compute d0Coords by solving B*c=d0 over F2,
  assert residual 0; if matker column order flips, export
  the computed coords, and note it in RESULT/log.
- `leftKernelBasis`: 45x2 matrix (left ker dim = 45-43 = 2),
  NOT C7's single `leftKernel` vector. Verifier checks it
  annihilates M on the left with rank kerDim=2.
- `minimalS`: present exactly when 3 is an unramified anchor
  in S (verifier rule). 3 in S_fin, unramified iff 3∤t
  (t=13: yes). But C7's minimalS was a hand-picked
  keepc/keepr submatrix; no C13 analogue has been derived.
  Options, in order: (a) check verifier's exact minimalS
  consistency conditions and whether absence-with-anchor is
  error or warning; (b) if error, derive keep sets by the
  same rule (drop S-generator cols/rows for primes above 3?
  — derive, don't copy C7 indices) and assert rank/ker/d0
  in GP before export; (c) never fabricate rank/kerDim
  numbers to satisfy shape. Flag chosen option in provenance.

## 3. Kernel cert at kerDim=2 (the part C7 code cannot copy)

C7 tail hardcodes ker=1: kernelBasis=matrix(18,1,...,d0),
L = unit vector at first 1 of d0, C solves C*M = I + B*L.
Generalise to B 45x2, L 2x45, C 45x45:

1. `ker = matker(Mod(M,2))`; assert matsize=[45,2], lift to
   integer 0/1 matrix B. Assert M*B=0, Md0=0, d0!=0.
2. Choose L as rows e_{j1}, e_{j2} where the 2x2 minor
   B[[j1,j2],:] is invertible over F2 (search pivot rows;
   from fast3 ker, rows 1 and 7 give [[1,0],[1,1]]).
   Then L*B is invertible, not necessarily I: either export
   L' = (L*B)^{-1} L so identity 2 is exactly
   basisLeftInv*kernelBasis = I_2, or pick j1,j2 making
   L*B=I directly. Prefer L' construction: works for any
   pivot pair, no search fragility. Assert in GP.
3. C row-by-row via existing f2solve(M~, rhs_i) with
   rhs_i = e_i + (B*L')[i,:] (C7 formula with B*L' replacing
   d0*L). Assert all 45 solves succeed (solvable iff rhs
   orthogonal to left ker; B*L' is the projection onto ker
   along im M, so this is a real check, not a formality).
4. Verify all three identities in GP before write, exactly
   as C7 tail does: M*B=0; L'*B=I_2; B*L' + C*M = I_45.
   Any failure: print RESULT FAIL with which identity, write
   no JSON (a partial/stale JSON is worse than none; delete
   or rename any pre-existing c13 json at script start).

## 4. Remaining export blocks

- provenance: tool = actual gp version that runs (record
  `version()` output; C7 JSON says 2.15.4, Sage-env gp has
  reported 2.17.4 — export the real one), script path,
  sha256 of the edited exporter (externstr sha256sum, as C7),
  date, flags with GRH honesty: field/units/class
  GRH-CONDITIONAL (bnfinit default; full and quotient
  bnfcertify both EXIT:124 at 3600s — state both, no silent
  upgrade), ambient GRH-conditional-by-construction, norm
  EXACT, beta witnesses EXACT/EXACT-divisor with
  cert-exporter-asserted wording (isoUsed=0, so no
  ALGEBRAIC-B2a rows — assert isoUsed==0 before choosing
  flag text; if rerun iso-completes, flag text and this
  plan's kerDim exactness both change, stop and report),
  pairing rows THEORY-BRIDGE-B2a, B2b/B3 labels,
  sigmaPairing THEORY-BRIDGE-B2a/Stoll-S1a, cond1
  verifier-recomputed, 269 omitted-model-bad audit owed.
  Generic verifier checks certify-flag consistency vs
  certifyMode/certifyResult: set those fields to the
  GRH-conditional values its parser expects (read verifier
  §provenance first; canonical mode must FAIL on this
  export, default mode PASS with 269 warning).
- normalisation: odd-degree model X^2=f(y); S-unit ambient;
  S_fin=[2,3,538073,1167482317,3456875449,140841385373621];
  D0 counted; torsion not subtracted; gens order a0=-1,
  a1..a12=bnf.fu, a13=x^13/2 (piIdx 14), a14..a44 principal
  gens of rest primes in dec order. Pin gens order in the
  string: testCoeffs/cond2 echo depends on it.
- ambientGeneratorCoeffs: 45 x 25 [num,den] string pairs via
  coeffrow(gens[i]) — check coeffrow emits degree-25 length
  (C7: 13); if it hardcodes 13, fix parametrically.
  Verifier: reduced, den>0, a0=-1.
- rowLabels (45): norm_sign, norm_2, norm_3, norm_538073,
  norm_1167482317, norm_3456875449, norm_140841385373621,
  then loc<p>_<i> per place with counts 12/8/5/5/3/5.
  Generate programmatically from Sfin+targets; verifier
  checks order against betaSpanDims. No hand-typed list.
- localWitnesses: 38 entries, witjson branches copied from
  C7 tail (iso branch kept but must be unreachable:
  assert isoUsed==0; quadpair/divpoly before point branch).
  Count per place must equal betaSpanDims (verifier).
  Note verifier recomputes f(y0) and square cert only for
  point witnesses; quadpair/divpoly certs remain
  exporter-asserted — flag text says so (§4 provenance).
- betaSpanDims {2:12,3:8,538073:5,1167482317:5,
  3456875449:3,140841385373621:5} generated from spandims,
  isotropyChecks all true (asserted in-script per beta).
  Row budget check: 7 norm + 38 = 45 = ambientDim
  = t + |S_K| = 13+32. Verifier recomputes both.
- stollSigma: sigJson(sig) verbatim — already in file.
  Expected: localDim 27, rankAug 27, sigmaMatrix 27x2,
  sigmaD0 length 27, kerSigmaDim 0, kerSigmaBasis []
  (empty-guarded jmat — this exact empty case crashed C7
  writer once; toy-test sigJson on kerSigmaDim=0 shape
  before the run), cond1 true, g0ok true, testLabels/
  testCoeffs length 27. These are the cond2 echo source:
  after export, freeze sha256 of JSON in cond2 brief.
- localRowsFast: generalise fastJson to keyed-by-prime:
  coordDims [27,18,12,12,8,12], setupMs, nfhilbertCalls
  (93 at end of fast setup in fast3; total incl. spot-checks
  whatever rerun prints — export variable, not constant),
  gram/coordGens/betaCoords per prime string. Flags:
  coords+Gram THEORY-BRIDGE-B2a; v=2 Gram norm-image
  (0 nfhilbert at P2, e=25 — state method, it differs
  from C7 calibration story), odd places nfhilbert-
  calibrated on reps; rows verifier-recomputable from
  gram+coordGens+betaCoords. If generic verifier ignores
  localRowsFast, still export it: cond2/Lean consumers and
  row-recomputation audit need it.
- 269 audit: NOT in this export's critical path, but do not
  lose it: either (a) same rerun, after JSON write, evaluate
  beta rows at 269 on ker M (must vanish if local condition
  at 269 is implied) + enlarged-S variant agreement, printed
  to log only; or (b) explicitly defer with omitted=[269]
  warning standing. (a) costs one odd-place setup at 269
  (splitting unknown until idealprimedec; 269|index so not
  derivable mod 269). Recommend (b) for this slot — JSON
  unblocks cond2; 269 audit is its own slot — but record
  deferral in provenance flags so warning is never mistaken
  for oversight. Jason/main-agent call if slot time allows.

## 5. Rerun protocol (main agent, serialized CAS slot)

1. Edit exporter tail only (header fix included: name, S_fin,
   expected RESULT; stale C7 header is how this was missed).
   Definitions-load syntax check first (strip main() call,
   DEFS_OK), plus toy empty-kerSigma sigJson and kerDim=2
   kernel-cert identity test on a small synthetic M.
   GP exits 0 on syntax error: missing RESULT = failure.
2. Pre-flight: PATH=$HOME/miniforge3/envs/sage/bin:$PATH,
   record gp version, sha256 exporter, free memory; delete/
   rename any stale drafts/c13_selmer_export.json.
3. Run: timeout 1800 gp -q drafts/c13_selmer_fast.gp >
   drafts/pari_20261219_c13_selmer_fast4.log 2>&1
   (fast3 took 442s; 1800 cap is headroom, not expectation).
   One heavy CAS job at a time; t9 quotient/certify ladder
   must not overlap.
4. Acceptance, same slot: EXIT:0; RESULT line identical
   tokens to fast3 (rank=43 kerDim=2 sigma_rank=27/27
   cond1=1 g0ok=1 isoUsed=0 depUsed=0 GRH=1) — any drift
   stops the line: diagnose (unit basis change? candidate
   order?) before trusting JSON, do not just re-baseline.
   Cross-check exported M/d0/ker against fast3 log prints
   (parse log M= block, compare F2 matrices in Python;
   d0 exact string above). JSON parses with plain
   json.load — no leading "json\n" header line (C7 export
   has one and needed stripping; write() the object only).
5. Verifier same slot:
   python3 drafts/generic_selmer_verifier.py
     drafts/c13_selmer_export.json
     --expect-t 13 --expect-primes 2,3,538073,1167482317,3456875449,140841385373621
   Expect PASS with exactly the 269-omission warning (and
   GRH flag note). --canonical must fail (GRH + 269):
   run it once to confirm it fails for those reasons only.
   Mutation sanity: flip one sigmaMatrix entry in a copy,
   verifier/cond2-echo check must catch mismatch vs
   sigmaPairingMatrix — if generic verifier doesn't check
   stollSigma internals, add that check to cond2 verifier
   spec, not by editing generic verifier in this slot.
6. Same-turn docs: STATUS.md + status sheet (C13 JSON
   emitted, verifier PASS, sha256, 269 deferred/audited),
   stoll_cond2_c13_design.md dependency marked cleared with
   JSON sha256, OBLIGATIONS row update. Uncommitted, per
   Jason rule. Then cond2 halving (C7 validation first,
   per cond2 design) is unblocked.

## 6. Risks / do-not-do

- Do not rerun legacy drafts/c13_selmer_export.gp
  (per-candidate nfhilbert, infeasible at e=25).
- Do not copy C7 tail constants (18, 5 norm rows, labels,
  minimalS indices, betaSpanDims, rank=17 assert). Every
  dimension derives from amb=45, Sfin, targets, spandims.
  Outcome asserts (rank 43, kerDim 2) are reports to match
  fast3, labelled as such; internal-consistency asserts
  (identities, spans, isotropy, norm identities) are hard.
- bnfinit unit basis could in principle differ across gp
  versions: provenance gp version + M cross-check (§5.4)
  is the guard. If M differs but RESULT tokens match,
  JSON is still self-consistent — but cond2 testCoeffs
  must come from this JSON, and STATUS must note basis
  change vs fast3 log. Never mix log sigma with JSON gens.
- Size: ambientGeneratorCoeffs 45x25 rationals + Gram/coords
  blocks; expect low hundreds of KB. Fine for verifier;
  Lean consumer takes kernelCert + sigma only (per LTS
  Selmer bridge note), not whole file.

## Friction footer

- Slowed: C13 "exporter" never exported — adapted C7 copy
  with tail cut and header unedited, so RESULT line read as
  completion while JSON/verifier silently owed; cond2 design
  then blocked on testCoeffs that exist only in a dead
  process's memory. Three schema conventions (C7 v1, general
  v2, log-only per-t) forced a schema decision before any
  code could be specified.
- Guessed: generic verifier's exact fieldDisc/certifyMode/
  minimalS expectations (flagged as read-before-coding in
  §2/§4, not asserted); rerun determinism of bnfinit units
  (guarded by M cross-check, §5.4).
- Rule: an exporter is not done at RESULT — acceptance is
  JSON written + verifier PASS in the same CAS slot, header
  states schema version + output path, and any downstream
  brief (cond2) states JSON existence + sha256 up front.
  Per-t scripts adopt schema v2 verbatim; no new v1 exports.
