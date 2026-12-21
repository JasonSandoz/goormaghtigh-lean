# C19 halving runbook — cond2 after Selmer JSON export

Date: 2026-12-19 (PST). Scope: this file only. No Lean, no git, no heavy
CAS run in this slot, nothing committed. Sources read verbatim for every
number below: `drafts/pari_20261219_c19_selmer_fast3.log`,
`drafts/c19_export_fast_plan.md`, `drafts/branchB_finish.md`,
`drafts/c13_halving_runbook.md`, `drafts/stoll_q_c13_20261219.log`,
`drafts/stoll_q_c13_20261219_n170.log`, `drafts/stoll_q_c7_validation_20261219.log`,
`drafts/halving_guard_repricing.md`, `drafts/pairing_cost_analysis.md`,
`drafts/stoll_halving.py` (CLI / `validate_selmer` / provenance derivation),
`drafts/generic_selmer_verifier.py` (iso bookkeeping),
`drafts/c13_selmer_export.json` (schema-v2 shape). Anything not pinned by
those files is marked **UNKNOWN** — do not fill it in by analogy at run time.

## 0. Verdict: do not launch C19 halving yet — exporter first, iso label always

C19 Selmer mathematics is computed and logged, but there is **no**
`drafts/c19_selmer_export.json` (verified absent) and no
`drafts/stoll_q_c19_export.json`. The halving driver refuses to run
without a Selmer JSON, by design: test elements γ_j must come verbatim
from a Selmer export and are never re-selected in halving code
(`load_selmer_json` refusal). So the critical path is:

1. **Exporter** (§2): add a schema-v2 JSON writer to the C19 fast
   exporter lineage and rerun it in one serialized CAS slot; generic
   verifier PASS in the same slot. RESULT tokens must reproduce fast3
   exactly or stop/diagnose.
2. **Iso-row handling** (§3): `isoUsed=1` at v=2. Halving may run with
   the label carried, but a cond2 PASS is then conditional on the
   ALGEBRAIC-B2a iso row (plus GRH) and must never be quoted at C13
   (`isoUsed=0`) strength. True-row replacement / B2a justification is
   owed before cond2 is *trusted* (`branchB_finish.md` §3).
3. **Toy + calibration gates** (§5) with the **fast** GP helper only.
   The naive `nfhilbert` helper is dead at C13 and above
   (`pairing_cost_analysis.md` §0: >600 s cap hit on μ=−z at deg 25);
   at deg 37 it is not a fallback, it is a non-starter.
4. **N priced from measured C13 loss** (§4): pre-register **N=230**
   (stability pair 230/240), not the bare floor 84 and not a copy of
   C13's 170.

What is already discharged by C7/C13 (do not redo): driver↔verifier
plumbing, `--toy-batch` / `--calibration-only` modes, trust-floor
pre-pairing checks, fast coord/Gram helper, disk constancy at mod 8
(C7 and C13 both `constancy=mod8`, depth 1, |Y|=4), C13 cond2=1 at
N=170/180 stable. C19 inherits the machinery; it does not inherit
C13's depth, loss, or runtime as facts — those are budget inputs only.

## 1. Pinned C19 inputs (from fast3 log; do not re-derive, do not re-select)

```
RESULT c19_selmer rank=46 kerDim=6 sigma_rank=39/39 cond1=1 g0ok=1 isoUsed=1 depUsed=0 GRH=1
sigmaFast rankAug=39/39 ambientCandRank=39 sel=39 kerSigmaDim=0 cond1=1 g0ok=1
iso-completed v=2 to 18, isoUsed=1
```

- t=19, branch B, genus g=18, e=2t−1=37, pairing length 2t+1=39.
  Expected driver preflight: `s=6 kerSigmaDim=0 rankSigma=6`
  (s = columns of `sigmaMatrix` = kerDim; rankSigma = s − kerSigmaDim).
  If preflight prints anything else, STOP — the export is not fast3.
- Ambient dim 52, M rank 46, kerDim 6, threshold t−3=16.
  Quote **kerDimUpper=7** (= kerDim + isoUsed), never bare 6, wherever
  the bound is used. 7 ≪ 16, so the iso row is not critical-path for
  the ker bound; it is critical-path for cond2 trust (§3).
- `S_fin = {2, 3, 433, 467, 22259, 393611657377, P51}`,
  P51 = 362510470041896853815854444840444253302767198698173;
  local targets 18,2,6,4,5,5,4 (=44); fast dims v=2: 39, odd
  6,14,10,12,12,10. Index 262144 = 2^18 (odd index part 1: no
  269-style model-bad unramified prime, so no `omittedModelBadPrimes`
  audit is owed at C19 — export `[]`/absent per schema, do not copy
  C13's `[269]`).
- Provenance travelling: **GRH=1** (bnfinit GRH-conditional, clgp
  trivial, 18 units; `bnfcertify` never run at C19 — do not start it
  in the halving slot; full certify at deg 37 is not a plan, quotient
  certify is a separate capped Jason machine-commitment decision),
  **isoUsed=1** (v=2, true span 17/18), depUsed=0, pairing rows
  THEORY-BRIDGE-B2a / Stoll-S1a. Halving copies flags, never upgrades.
- Cond2 shape at s=6: im σ has up to 64 elements (dim ≤ 6);
  cond2 ⇔ Y ∩ colspace(σ) ⊆ {0, σ(d0)}, i.e. none of the other
  ≤62 im-σ elements lies in Y (driver `cond2` computation: excluded =
  Y elements in colspace(σ) ∖ {0, sigmaD0}). This is a much wider
  exclusion than C13's two columns — an inclusion FAIL is a priori
  more likely and is a mathematical outcome, not a bug by default (§6).
- **UNKNOWN until export exists:** `testLabels` (39 labels; which
  ambient indices are selected/absent), `testCoeffs` (39×37 [num,den]
  pairs), `sigmaMatrix` (39×6), `sigmaD0` (length 39, must be nonzero
  or driver refuses), `d0Coords` (length 6), Selmer JSON sha256.
  None of these may be reconstructed from the log's ker/M printout by
  hand; they come from the exporter rerun or not at all.
- Model pin (driver header, exported): `W² = g_t(Y)`,
  `g_t = 1 + 4Y + … + 4Y^(2t−1) = 4R_{2t}(Y) − 3`, `W = 2x+1`, Mumford
  variable `Y` (never coordinate `y`), Stoll constant **c=4**,
  `K₂ = Q₂[z]/(g_{2t})`, θ=1/z, D0 Mumford `a=Y, b=1`
  (pass `--d0-a 0,1 --d0-b 1` explicitly).
- Pairing convention: `vec[j] = (1 − ⟨γ_j, μ⟩₂)/2`,
  `μ = (−1)^d a(θ)`, d=deg a, via fast coord2+Gram helper
  (`drafts/stoll_halving_hilbert_fast.gp`, zero `nfhilbert` calls).

## 2. Exporter needed: C19 Selmer JSON (the blocking step)

Current state: `drafts/c19_selmer_fast.gp` (1054 lines) computes
everything and prints RESULT, but has **no JSON writer** (its header
is still stale C7 text — fix the header in the same edit so the next
agent does not copy it). `drafts/c13_selmer_fast_json.gp` (1327 lines)
is the proven template: same lineage plus schema-v2 JSON tail.
`drafts/make_exporter.py` generates fast exporters from the t8
template with `--schema2`; whether it can regenerate the C19 file
(amb=52, S/targets/normtest for t=19, branch B, expected-ker 6)
without losing the C19-specific true-row search that produced
isoUsed=1 is **UNKNOWN** — check before choosing; hand-porting the
C13 JSON tail onto `c19_selmer_fast.gp` as
`drafts/c19_selmer_fast_json.gp` is the conservative route and keeps
the fast3 computation byte-identical above the tail.

The export must satisfy three consumers, in this order:

1. **Halving driver** (`validate_selmer`, hard refusals): top-level
   `t=19`; `stollSigma` block with `localDim=39`, `rankAug=39`,
   `complete=true`, `cond1=true`, `testLabels`/`testCoeffs` length 39
   (each testCoeffs row exactly 37 [num,den] integer-string pairs,
   den≠0 — `generate_gp_input` asserts row length = 2t−1), `sigmaMatrix`
   39×6 bits, `sigmaD0` length-39 bits and nonzero, `kerSigmaDim=0`.
   Test elements verbatim from the computation; never re-selected,
   never padded/truncated to fit.
2. **Generic Selmer verifier** (`drafts/generic_selmer_verifier.py`,
   schemaVersion=2 as in C13 export): provenance flags, normalisation,
   genus 18, degree 37, threshold 16, expectedKerDim 6, ambientDim 52,
   kernelCert / leftKernelBasis / d0Coords, localWitnesses with
   family counts, betaSpanDims, isotropyChecks, minimalS, fieldDisc
   as string, modelBadPrimes/omittedModelBadPrimes. Verifier
   recomputes σ/kerSigma/cond1/kerDimUpper from exported matrices;
   GP booleans are never trusted.
3. **Iso bookkeeping** (§3): top-level integer `isoUsed=1`,
   `kerDimUpper=7`, `kerDimNoIsoRows` computed by the exporter
   (rank with the iso row dropped; verifier requires
   6 ≤ kerDimNoIsoRows ≤ 7 — do not guess which), exactly one
   `iso`-family witness, and `ALGEBRAIC-B2a` present in
   `provenance.flags`. Any mismatch FAILs verification loudly —
   that is the desired behaviour; do not patch the verifier to pass.

Exporter rerun discipline (one serialized CAS slot, main agent):
pre-register `timeout 1800` wrapper (C13 JSON precedent), log to
`drafts/pari_20261219_c19_selmer_fast_json.log` (actual run date if
different; do not backdate), RESULT/EXIT recorded. Acceptance:
RESULT tokens identical to fast3
(`rank=46 kerDim=6 sigma_rank=39/39 cond1=1 g0ok=1 isoUsed=1 depUsed=0 GRH=1`)
**and** `drafts/c19_selmer_export.json` written **and** generic
verifier PASS same slot. Any token drift = stop and diagnose; the
halving runbook pins in §1 are void until re-pinned. Record the
JSON sha256 in the log/status sheet — the driver embeds it in the
halving export header, and §5 pre-flight checks it.
Cost expectation: fast3 field stage alone was ~209 s
(`stage field+certify ms=209354`, certify skipped) plus Gram/local
stages; total wall is **UNKNOWN** from the log (stage timers wrap
negative) — budget the full 1800 s cap, do not promise less.
Empty-guarded JSON writers (C7 lesson: `concat([])` crashed after
PASS mathematics; empty kerSigmaBasis is the success shape here).

## 3. isoUsed=1 handling (read before quoting any C19 cond2 result)

- What it is: at v=2 the true-row search reached span 17/18; the
  18th row is a maximal-isotropic completion (ALGEBRAIC-B2a), not a
  certified true local row. It can only shrink the exported kernel
  below the true Selmer kernel — exactly the direction that voids
  Route A robustness (`branchB_finish.md` §3): true s may be 7, in
  which case exported σ (39×6) is missing a column and cond2's
  exclusion set is incomplete.
- Driver behaviour (already correct, keep it): provenance derivation
  reads integer `isoUsed` (top-level or stollSigma) or `isoUsed=<n>`
  in flags; absent ⇒ `unknown`, never fabricated 0. Expected RESULT
  suffix for C19: `GRH=1 isoUsed=1`. If it prints `isoUsed=0` or
  `unknown`, provenance inheritance broke — stop, do not accept.
  (Contrast C7 validation RESULT `isoUsed=unknown`: that was a
  legacy export without the field, acceptable only because C7
  cond2 is vacuous and unconditional. Not acceptable at C19.)
- Exporter obligations: §2 item 3. Additionally `provenance.flags`
  must state the iso row's location (v=2, span 17/18) and that
  kerDimUpper=7 is the quotable bound, mirroring C13's flag style
  ("isoUsed=0 so kerDimUpper=kerDim" becomes the isoUsed=1 analogue).
- Quoting rule: a C19 cond2 PASS reads "cond2=1 modulo GRH ambient
  + ALGEBRAIC-B2a iso row at v=2 (kerDimUpper=7) + B2a/S1a pairing
  identification" until one of: (a) true-row replacement via exact
  square test on the uncertified candidates
  (`drafts/iso_row_replacement_plan.md` Route A; do not widen quad
  Amax), re-export with isoUsed=0, halving rerun if σ/testCoeffs
  change; or (b) a written B2a justification that the completion row
  lies in the true annihilator. Lean cert omits iso rows; slack
  (C19 slack 10) absorbs the bound, not the cond2 trust gap.
- Scheduling: iso resolution is **not** a prerequisite for running
  halving (the tree/Y computation does not consume the iso row; only
  the exclusion set does), and Y remains valid data if σ later gains
  a column — cond2 is then recomputed by the verifier from stored Y
  + new σ without rerunning the tree, provided testLabels/testCoeffs
  are unchanged. If test selection changes, Y vectors are
  incomparable and the tree reruns. Record which case holds.

## 4. Caps: precision N priced from C13, depth, timeouts

Trust floor `T = 2e + 10`: C19 e=37 ⇒ **T=84** trustworthy bits.
Driver asserts `min_abs_prec ≥ T` before consuming any pairing
vector (calibration, every tree Q and Q+D0) and for every half /
double(half). Below T = abort before pairing; remedy is the ladder,
never widening tolerance, never resuming across N. CLI floor
`N ≥ max(2e+guard, T) = 84` at `--guard 10` is necessary, not
sufficient: N must also cover the Cantor loss budget, `N ≥ T + L`.

Measured C13 loss (the pricing input, `stoll_q_c13_20261219.log`):
at N=130, tree Q+D0 rep y=28 depth=1 hit `min_abs_prec=57 < T=60`,
i.e. **loss_from_N=73 at depth 1**; ladder rerun N=170 (budget
L≤110) passed: `cond2=1 depth=1 |Y|=4 N=170/180 stable=1
constancy=mod8 calib=1 GRH=1 isoUsed=0`, runtime 245 s for the pair.
C7 validation: depth=1, |Y|=4, N=90/100. Depth 1 at both curves is
evidence, not a C19 fact.

C19 loss budget — derivation, stated so it can be challenged:
loss is N-independent (repricing §1.2: raising N buys trustworthy
bits 1-for-1), so budget L directly. Scale C13's measured 73 by
genus ratio 18/12 = 1.5 ⇒ L≈110 (e-ratio 37/25=1.48 gives the same
≈108; the two scalings agree, which is the only reason to trust
either). Add margin for depth >1 / worse conditioning at deg 37:
**L_budget = 146 = 2×73**. Hence:

- **Pre-registered N_C19 = T + L_budget = 84 + 146 = 230**,
  stability pair **230/240** (driver runs both trees in one
  invocation). Loss budget printed by driver: 146.
- Sanity bounds: same-loss-as-C13 would need only N≥157; genus-scaled
  loss needs N≥194; N=230 covers loss up to 146 before the ladder
  triggers. Do not copy C13's 170 (budget 86 < scaled loss 110 —
  predictable trust-floor abort) and do not use floor 84.
- `--guard 10` (pass explicitly): sets `zero_thresh = N − guard`
  for Cantor degree/invariant decisions only.
- Abort ladder (precision): trust-floor / PrecisionExhausted abort
  ⇒ rerun whole tree at `N += 40` (270/280), max 2 reruns, then stop
  and reprice from logged per-depth loss. Precision instability
  N vs N+10 ⇒ raise N once (+20), rerun; still unstable ⇒ log
  depth/ν evidence, stop. Never silently extend a cap; expiry =
  record + diagnose, longer = Jason machine-commitment decision.
- Depth cap: `--depth-cap 40` (pre-registered FAIL cap, not a
  budget; raising it to force a pass is forbidden). Actual C19
  depth/|Y|/ν **UNKNOWN**. GP batches per N run = depth+2
  (calibration + levels); mus per batch ≤8 tree + 3 calibration.
- GP timeout: `--gp-timeout` is **per batch**. Fast-helper price at
  deg 37 is unmeasured; proxies: C19 Selmer v=2 Gram construction
  37 columns at ~2.1–3.7 s each (~95 s total, fast3 log) and the
  halving helper recomputes its Gram per batch; C13 fast calibration
  batch (2 mus, deg 25) took 38.1 s elapsed; C13 full pair at
  gp-timeout 600 / outer cap 1800 finished in 245 s. Pre-register
  for C19: **toy/calibration `--gp-timeout 600`**, tree
  **`--gp-timeout 900`** per batch, **outer `timeout 3600`** for the
  whole invocation (pair 230/240; at depth 1 expect ~6 batches,
  Gram-dominated, order 10–15 min — estimate, not a promise).
  If toy batch exceeds ~300 s, stop and reprice caps from the
  measured batch price before the tree slot; do not just raise.
  Helper sets `default(parisize, 4000000000)` (4 GB); confirm free
  memory in pre-flight, one heavy CAS job at a time, no concurrent
  Selmer/certify/Lean.
- Scheduling caps (standing rules): Lean checks serialized
  main-agent only (not part of this slot); nothing
  committed/pushed/submitted without Jason approval.

## 5. Disk and exact commands

Disk (same Branch B pin as C7/C13): `X = {y ≡ 4 (mod 8)}`,
`--disk-mod 8 --disk-residue 4 --disk-reps 4,12,20,28` (the four
mod-32 lifts of 4 mod 8; driver hard-checks each rep on-disk).
Branch B slice `y ≡ 20 (mod 36)` landing in this disk is a pinned
design input whose derivation lives upstream (see C13 runbook §2
UNKNOWN note) — if challenged, stop and re-pin, do not adjust reps
ad hoc. Per rep `P_y=(y,W_y)`, `W_y=sqrt(g_t(y)) ∈ Z₂` mod 2^N,
`--sqrt-sign 1` (Hensel branch ≡1 mod 4; pass explicitly).
Constancy: Y equal across 4 reps or driver refuses PASS export
(exit 3). **First run: no `--allow-partition-union`, no `--force`.**
Constancy at mod 8 held at C7/C13; at C19 it is **UNKNOWN**
(Cor 3.2 guarantees a finite partition, not this one).

Run from repo root `~/workspace/goormaghtigh-lean`. Pre-flight
(light, no CAS): Selmer JSON exists + sha256 matches §2 record,
generic verifier PASS on it, no other heavy CAS/Lean job, free
memory ≥ helper parisize, output file absent.

Step A — self-tests (light Python, no GP; record actual lines):

```sh
python3 drafts/stoll_halving.py --self-test
python3 drafts/stoll_q_verifier.py --self-test
```

Step B — GP toy gate (first C19 GP use; measures deg-37 batch price):

```sh
timeout 900 python3 drafts/stoll_halving.py --toy-batch \
  --t 19 --selmer-json drafts/c19_selmer_export.json \
  --N 230 --guard 10 --branch B --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp \
  --gp-timeout 600 \
  > drafts/stoll_q_c19_toy_20261219.log 2>&1; echo "EXIT:$?" >> drafts/stoll_q_c19_toy_20261219.log
```

Expected: `RESULT stoll_q_toy t=19 s=6 mu1_zero=1
mu_minus_z_sigmaD0=1 newton_e=37 newton_f=1 nprimes=1 pass=1 …`,
exit 0. NEWTON e=37/f=1/nprimes=1 is the exported J(Q₂)[2]=0
certificate. Failure ⇒ stop; definitions-load/toy diagnosis before
any tree batch. Record wall time — it prices Step D caps (§4).

Step C — calibration-only (production pairing path, no tree/export):

```sh
timeout 900 python3 drafts/stoll_halving.py --calibration-only \
  --t 19 --selmer-json drafts/c19_selmer_export.json \
  --disk-mod 8 --disk-residue 4 --disk-reps 4,12,20,28 \
  --N 230 --guard 10 --depth-cap 40 \
  --branch B --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp \
  --gp-timeout 600 \
  > drafts/stoll_q_c19_calib_20261219.log 2>&1; echo "EXIT:$?" >> drafts/stoll_q_c19_calib_20261219.log
```

Expected: `vec(i(P_4)) = vec(D0) = sigmaD0`, `vec(i(P_4)+D0) = 0`
(length 39). Failure = normalisation/sign/model mismatch: fix the
declaration, do not run the tree.

Step D — the C19 halving run (one invocation: calibration + tree at
N=230, then N=240, stability assert, export):

```sh
timeout 3600 python3 drafts/stoll_halving.py \
  --t 19 \
  --selmer-json drafts/c19_selmer_export.json \
  --disk-mod 8 --disk-residue 4 --disk-reps 4,12,20,28 \
  --N 230 --guard 10 --depth-cap 40 \
  --branch B --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp \
  --gp-timeout 900 \
  --output drafts/stoll_q_c19_export.json \
  > drafts/stoll_q_c19_20261219.log 2>&1; echo "EXIT:$?" >> drafts/stoll_q_c19_20261219.log
```

Explicitly **absent** on first run: `--validation-only` (C7-only tag;
C19 tag must be `q_computed`), `--allow-partition-union`, `--force`.
Log filenames use actual run date if not 2026-12-19; do not backdate.

Step E — verifier, same slot, immediately after (only if export exists):

```sh
python3 drafts/stoll_q_verifier.py drafts/stoll_q_c19_export.json drafts/c19_selmer_export.json
```

## 6. Expected outputs and stop conditions

Driver stdout (Step D), in order:

```
stoll_q preflight t=19 s=6 kerSigmaDim=0 rankSigma=6 sigmaD0_nonzero=1 mode=tree cond2_tag=q_computed N=230 floor=84 reps=[4, 12, 20, 28]
stoll_q trust_floor T=84 N=230 loss_budget=146 (…)
RESULT stoll_q t=19 s=6 cond2=<0|1> tag=q_computed depth=<d> |Y|=<n> N=230/240 stable=1 constancy=mod8 calib=1 GRH=1 isoUsed=1
```

Missing RESULT line = failure, whatever the exit code. Exit codes:
`0` acceptance.overall true; `2` config/Selmer-validation error
(incl. N below floor 84, rep off-disk, output exists without
`--force`, missing Selmer JSON); `3` TODO gate (helper missing;
constancy failure without `--allow-partition-union` — no PASS export);
`4` halving failure **or** export written with acceptance.overall
false (distinguish by export + RESULT existence).

Outcomes:

- **PASS** (exit 0, `cond2=1`, stable=1, constancy=mod8, calib=1,
  depth<40, excluded empty, `GRH=1 isoUsed=1`): accepted only after
  Step E verifier PASS. Quote per §3 (GRH + iso-row + B2a labels);
  Stoll cond1+cond2 then complete for C19 modulo those labels.
  Verifier does not check halving arithmetic beyond doubling flags,
  tree completeness, disk constancy, σ correctness, or the Newton
  cert — S1b labels stand.
- **Inclusion FAIL** (export written, `cond2=0`, some excluded im-σ
  element in Y, exit 4): genuine mathematical outcome, not a bug by
  default — with ≤62 excluded candidates this is the live risk at
  s=6. Recheck calibration + precision once (rerun N+20), then route
  C19 to Route B (generator search/parity; note s≤7 via kerDimUpper
  until isoUsed=0, parity not s=6). Export the FAIL; never overwrite
  with `--force`, never widen partition / raise depth cap to pass.
  Also record whether the offending element involves the iso-row
  kernel direction — if σ later changes, §3 recomputation applies.
- **Calibration FAIL / homomorphism FAIL** (`vec(Q+D0) ≠ vec(Q)+sigmaD0`)
  / both-cosets-divisible / half does not double back mod 2^84 /
  odd-valuation sqrt refusal: stop, no export; declaration or code
  bug until proven otherwise. No skip flag exists.
- **Trust-floor / precision abort** (`min_abs_prec < 84`): §4 ladder
  (N+=40, max 2 reruns, whole tree, no resume across N). Log the
  aborting node's loss_from_N — it replaces the §4 scaling estimate
  with a C19 measurement for the rerun price.
- **Precision instability** (Y/depth/vecs differ 230 vs 240): no
  PASS export; +20 once, then stop + reprice.
- **Depth cap 40 hit**: exit 4, partial path in error message, no
  export. Record path vectors from log; Y must not be truncated or
  reconstructed by hand.
- **Constancy FAIL** (Y differs across reps): exit 3, no PASS
  export. Next step is a briefed decision (subdivide / labelled
  partition union), not an immediate `--allow-partition-union` rerun.
- **GP helper FAIL** (FAIL line, missing RESULT, wrong e/f/nprimes,
  PAIRVEC count/order/length mismatch — length must be 39, batch
  timeout): abort; toy check before any rerun. Confirm the fast
  helper was used; a naive-helper run at deg 37 is void, not slow.
- **Exporter drift** (§2 RESULT ≠ fast3, verifier FAIL, iso fields
  inconsistent): halving does not start. Fix exporter, not verifier,
  not driver pins.

Bookkeeping on RESULT (parent agent, same turn): STATUS row with
`s=6, kerSigmaDim=0, rankSigma=6, sigmaD0_nonzero=1,
cond2 tag=q_computed, GRH=1, isoUsed=1, kerDimUpper=7`,
depth/|Y|/runtime/L_max recorded as Branch A t19 budget input
(t19 reuses this field/Selmer state; no duplicate bnfinit). Lean
instantiation (σ 39×6, qSet=Y) is a separate serialized main-only
check, not part of the CAS slot. Update STATUS/plan/README/
OBLIGATIONS/agents.md on material change. Nothing
committed/pushed/submitted without Jason approval.

## 7. Unknowns register (explicit; none may be guessed at run time)

1. Selmer JSON contents: testLabels/testCoeffs/sigmaMatrix/sigmaD0/
   d0Coords/sha256 — all await the §2 exporter rerun.
2. `kerDimNoIsoRows` (6 or 7) — exporter computes, verifier checks.
3. Whether `make_exporter.py --schema2` can regenerate C19 without
   losing the true-row search, vs hand-ported C13 JSON tail (§2).
4. C19 actual depth, |Y|, ν, loss L (budget 146 is a scaled estimate
   from C13 loss 73, §4), constancy at mod 8.
5. Fast-helper batch price at deg 37 ⇒ whether gp-timeout 900 /
   outer 3600 are comfortable or tight (toy batch measures it).
6. Iso-row resolution route/timing (§3); whether σ/test selection
   changes when it lands (determines Y reuse vs tree rerun).
7. Exporter rerun total wall (cap 1800 pre-registered; fast3 log
   timers do not pin it).

## Friction footer

- Slowed by: C19 "data done" (ker6, σ39/39, cond1=1) reads as
  halving-ready, but the one artifact the driver actually consumes
  — Selmer JSON with verbatim testCoeffs — does not exist, and the
  exporter that produced the RESULT has no JSON writer and a stale
  C7 header; meanwhile `branchB_finish.md` still says cond2/JSON are
  owed for C13 too, so every C13 precedent had to be re-verified
  against logs/exports rather than the finish sheet.
- Guessed: the N=230 price is an explicit estimate, not a
  measurement — genus-scaled C13 loss (73×1.5≈110) plus margin to
  L_budget=146; caps gp-timeout 900 / outer 3600 are likewise
  pre-registered from Gram-column proxies until the toy batch
  measures deg-37 batch price. Both are labelled as estimates with
  ladders, not presented as pinned.
- Rule that would help: a Selmer RESULT line should not be quotable
  as "done" until its JSON export + verifier PASS exist in the same
  slot (C13 now satisfies this; C19 does not), and finish sheets
  should be superseded in place on every RESULT so the next runbook
  does not have to re-derive which debts are already paid.
