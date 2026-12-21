# C13 halving runbook — first real cond2 run

Date: 2026-12-19 (PST). Scope: this file only. No Lean, no git, no heavy
CAS run in this slot, nothing committed. Sources, read verbatim for every
number below: `drafts/c13_q_verify.md`, `drafts/stoll_halving.py` (CLI /
`run_driver` / `build_export` / exit codes), `drafts/stoll_halving_hilbert.gp`,
`drafts/cond2_halving_code_plan.md`, `drafts/stoll_cond2_c13_design.md`,
`drafts/stoll_cond2_c7_design.md` §3, `drafts/halving_guard_repricing.md`.
Anything not pinned by those files is marked **UNKNOWN** — do not fill it
in by analogy at run time.

## 0. Verdict: do not launch C13 yet — four gates precede it

C13 is the first genuine cond2 gate (s=2, kerSigmaDim=0, rank σ=2,
im σ = {0, col0, col1, σ(d0)}, π₂(Γ) = {0, σ(d0)}; cond2 ⇔ Y contains
neither col0 nor col1 — vectors in §1). The Selmer side is pinned and
driver-accepted. But as of this writing there is **no**
`drafts/stoll_q_c13_export.json` and **no** `drafts/stoll_q_c7_export.json`,
and four preconditions in the source plans are unmet:

1. **Driver↔verifier plumbing fixes** (`c13_q_verify.md` §4, items 1–8).
   As-is, a mathematically correct driver export FAILS the verifier
   (missing `testCoeffs` echo; verifier sha256 lookup picks `code_sha256`;
   `cond2_excluded_in_Y` / `nu_terminal_node_indices` / `nprimes` /
   `pairing_vec` / `a_coeffs_mod_2N` / `partition_used` key mismatches;
   non-integral-node encoding undecided; `…-UNVERIFIED` flags pass
   substring checks). Fix + rerun both `--self-test`s + one synthetic
   driver-shaped export through the verifier **before** spending a CAS
   slot. Which side owns each fix is **UNKNOWN** (either works; pin one
   canonical spelling — `c13_q_verify.md` §4 suggests driver fixes (1),
   verifier aliases (3)–(7), sha preference (2), UNVERIFIED rejection (8)).
2. **GP helper toy gate** (§3 below): helper has never been executed.
3. **C7 validation run first** (plan §9 order: C7 → C13; C13 design §2).
   C7 cond2 is vacuous; the run is instrumentation (depth, |Y|, loss L,
   GP per-call price) that prices C13. Skipping it is explicitly
   "not recommended" (repricing §2.2).
4. **C13 precision N is not yet a number** (§4): it is a formula in the
   unmeasured C7 loss. The old `N=70→80` (C13 design §1, plan §3) is
   **superseded** by repricing and must not be used.

## 1. Pinned C13 inputs (do not re-derive, do not re-select)

- Selmer JSON: `drafts/c13_selmer_export.json`, 80,645 bytes, plain JSON,
  sha256 `b7140d9146aeb5c4212e2a4f5d2faf2af98e95d38ef09ae69006192fafd5967e`.
  If the file's sha256 differs at run time, STOP — the pin below is void.
- t=13, branch B, genus g=12, e=2t−1=25, pairing length 2t+1=27,
  `localDim=rankAug=27`, `complete=cond1=true`, s=2, kerSigmaDim=0.
- `testLabels` = `ambient_a0..a24, ambient_a26, ambient_a27` (a25 absent
  by selection, length still 27); `testCoeffs` 27×25 `[num,den]` string
  pairs, denominators {1,2,269,538}. These go to GP verbatim; test
  elements are never re-selected in halving code.
- `sigmaD0 = [0]*15 + [1,1,1,1,0,0,0,0,1,1,1,0]` (= col0⊕col1,
  `d0Coords=[1,1]`).
- Excluded candidates (cond2 ⇔ neither is in Y):
  - col0 = `[0]*17 + [1,1,1,1,1,1,0,1,1,1]`
  - col1 = `[0]*15 + [1,1,0,0,1,1,1,1,1,0,0,1]`
- `imSigmaBasis` in the export is exactly **2** vectors (col0, col1),
  not 4 — the C13 design §3 "4 vectors" line is stale (`c13_q_verify.md` §1).
- Provenance travelling: GRH-conditional ambient (bnfcertify full +
  quotient EXIT:124 @3600s — do not rerun without Jason machine
  commitment), `isoUsed=0`, `omittedModelBadPrimes=[269]` audit owed,
  pairing rows THEORY-BRIDGE-B2a. Halving copies flags, never upgrades.
- Model pin (driver header, exported): `W² = g_t(Y)`,
  `g_t = 1 + 4Y + … + 4Y^(2t−1) = 4R_{2t}(Y) − 3`, `W = 2x+1`, Mumford
  variable `Y` (never coordinate `y`), Stoll constant **c=4** (leading
  coefficient; `g_t` is not monic), `K₂ = Q₂[z]/(g_{2t})`,
  `g_{2t} = z^(2t−1) + 4(z^(2t−2)+…+1)`, θ=1/z, D0 Mumford `a=Y, b=1`
  (CLI defaults `--d0-a 0,1 --d0-b 1`; pass explicitly, §5).
- Pairing convention: `vec[j] = (1 − ⟨γ_j, μ⟩₂)/2`,
  `μ = (−1)^d a(θ)`, d=deg a, global-lift `nfhilbert` (choice (a)).

## 2. Disk: modulus, residue, representatives — derivation and its limit

- Pinned disk (C13 design §1, plan §0, C7 design §3.1):
  `X = {y ≡ 4 (mod 8)}`, i.e. `--disk-mod 8 --disk-residue 4`.
- Representatives: `--disk-reps 4,12,20,28`. Derivation of the rep set
  from the congruence: these are exactly the four residue classes
  mod 32 that reduce to 4 mod 8, so constancy of Y is tested across all
  mod-32 lifts of the disk, not at one point. The driver hard-checks
  `y % disk_mod == disk_residue % disk_mod` for each rep (exit 2 if not).
- **UNKNOWN / asserted-not-derived:** the claim "Branch B slice
  `y % 36 = 20` lands in this subdisk" (C7 design §2, C13 design §1) is
  stated in the designs without a derivation in any file read here, and
  `y ≡ 20 (mod 36)` alone does not imply `y ≡ 4 (mod 8)`. Treat the
  disk as a pinned design input whose Branch-B justification lives
  upstream (Stoll Thm 2.1 setup / bypass design); if that pin is
  challenged, stop and re-pin — do not adjust reps ad hoc.
- Per rep: `P_y = (y, W_y)`, `W_y = sqrt(g_t(y)) ∈ Z₂` mod 2^N,
  `i(P_y)` Mumford `(a,b) = (Y−y, W_y)`. Requires `g_t(y) ≡ 1 (mod 8)`
  (driver asserts; true for even y). Sqrt branch: `--sqrt-sign 1`
  (Hensel branch ≡1 mod 4; pass explicitly — the sign is exported and
  flipping it is the hyperelliptic involution, a different run).
- Constancy: Y must be equal across the 4 reps, else the driver refuses
  a PASS export (exit 3, §6) unless `--allow-partition-union` is given
  explicitly. **First run: do not pass `--allow-partition-union`.**
  Automatic subdivision `y mod 2^k` is not implemented (TODO gate).
  Whether constancy actually holds at mod 8 is **UNKNOWN** (Cor 3.2
  guarantees a finite partition, not this one).

## 3. GP helper gate (before any tree batch)

Helper: `drafts/stoll_halving_hilbert.gp` (driver default: same directory
as `stoll_halving.py`; override `--gp-helper PATH`). Protocol: driver
writes a temp batch file defining exactly `HALV_T`, `HALV_TESTCOEFFS`
(27 rows × 25 rational literals `num/den`, verbatim values/order),
`HALV_MUS` (one row per μ, exactly 25 integer coefficients, low-to-high
in z; `[]` = Newton-only), then runs `gp -q <input.gp> <helper.gp>`.
Helper prints, in order, exactly one each of:

```
START stoll_halving_hilbert t=13 nmu=<n> ntest=27 deg=25
NEWTON stoll_halving_hilbert t=13 prime=2 nprimes=1 e=25 f=1
PAIRVEC idx=<i> vec=[<27 bits>]        (i 1-based, input order)
RESULT stoll_halving_hilbert t=13 nmu=<n> ntest=27 e=25 f=1 nprimes=1 ok=1 elapsed_ms=<ms>
```

or `RESULT stoll_halving_hilbert FAIL <msg>` + `error()`. Missing
START/NEWTON/RESULT, wrong counts, or scrambled/0-based idx = failure
(GP can exit 0 on syntax error). The NEWTON line (nprimes=1, e=25, f=1)
is the exported J(Q₂)[2]=0 certificate — asserted by the driver, never
from memory. Helper sets `default(parisize, 4000000000)` (4 GB, copied
from selmer_fast convention, unmeasured for nfhilbert at deg 25).

Gate discipline (driver header TODO GP-HELPER-UNEXECUTED): **first GP use
must be a toy batch through `GpPairingOracle`: μ=1 → zero vector (length
27), μ=−z → sigmaD0 (§1), before any tree batch.** Calibration vectors
then go through the same production path; there is no special-case
pairing code.

- **UNKNOWN / blocker:** there is currently **no CLI** for the toy batch
  or for calibration-only mode. `run_driver` goes straight from preflight
  to `calibrate(...)` (first GP batch = 3 calibration μ's) then the tree.
  So the toy gate cannot be discharged by a command in this runbook; it
  needs either a small driver addition (toy/calibration-only mode) or a
  separately briefed manual batch. Do not silently treat the calibration
  batch as the toy batch — that is exactly the substitution the gate
  forbids. (Repricing §4 step 2 likewise needs calibration-only mode for
  the C7 price measurement.)
- Also **UNKNOWN**: GP per-call price `p_call` and per-batch startup
  `p_start` at deg 25 / priced N (entirely unmeasured; repricing §4).
  Hence no honest total wall-time cap exists yet (§4).

## 4. Caps: precision, depth, timeouts

- Trust floor `T = 2e + 10 = 60` trustworthy bits: driver asserts
  `min_abs_prec ≥ T` **before** consuming any pairing vector
  (calibration, every tree Q and Q+D0) and for every half / double(half)
  (doubling checked mod 2^T). Below T = abort before pairing; remedy is
  the ladder below, never widening tolerance, never resuming across N.
- Precision floor enforced by CLI: `N ≥ max(2e+guard, T) = 60` at the
  default `--guard 10` (exit 2 below). This floor is necessary, **not**
  sufficient: N must also cover the Cantor loss budget, `N ≥ T + L`.
- **N for C13 (formula, not yet a number):**
  `N_C13 = 60 + L_budget`, `L_budget = max(70, 2·L_C7_actual + 20)`,
  stability rerun at `N+10` (driver does both trees in one invocation,
  §5). Worked cases from repricing §2.2: L_C7≈45 ⇒ N=170 (pair 170/180);
  L_C7≤25 ⇒ N=130 (130/140); proxy-only fallback if C7 instrumentation
  is skipped (not recommended): L=157 ⇒ N=220 (220/230).
  **UNKNOWN:** `L_C7_actual` (no C7 run yet), hence `N_C13`. The runbook
  command in §5 is exact modulo this one substituted integer; whoever
  fills it must record L_C7_actual and the arithmetic in the log header.
  Do not use 70/80.
- `--guard 10` (default; pass explicitly): now only sets
  `zero_thresh = N − guard` for degree/invariant decisions inside Cantor
  arithmetic; it is no longer the pairing-trust criterion.
- Depth cap: `--depth-cap 40` (pre-registered FAIL cap, not a budget;
  raising it to force a pass is forbidden). Actual depth **UNKNOWN**
  (budget scenarios: batches = depth+2 per N run; nfhilbert calls
  `27·(3 + 8·(depth+1))` worst case per N run, doubled for the pair;
  depth 5 ⇒ 1,377 calls/N run).
- GP timeout: `--gp-timeout` is **per batch**, driver default 3600s.
  That default is a hang-guard, not a budget (repricing §4). Pre-register
  from measured prices once known:
  per-batch `max(300s, 4·(p_start + 8·27·p_call))`, whole-run cap
  `max(600s, 4 × depth-5 estimate)` per N run (repricing §4 step 3
  form, C13 numbers). **UNKNOWN until p_call/p_start are measured** —
  fill `--gp-timeout <seconds>` from that formula and record it; do not
  silently keep 3600 as if it were a budget, and never silently extend
  an expired cap (expiry = record + diagnose; longer = Jason
  machine-commitment decision).
- Abort ladder (precision): trust-floor / precision abort ⇒ rerun whole
  tree at `N += 40`, max 2 reruns, then stop and reprice from logged
  per-depth loss. Precision instability N vs N+10 ⇒ raise N once (+20),
  rerun; still unstable ⇒ log depth/ν evidence, stop (plan §7).
- Scheduling caps (standing rules): one heavy CAS job at a time (the GP
  batches are the CAS slot; no concurrent Selmer/certify/Lean), Lean
  checks serialized main-agent only (not part of this slot), nothing
  committed/pushed/submitted without Jason approval.

## 5. Exact commands

Run from repo root `~/workspace/goormaghtigh-lean`. Pre-flight (light,
no CAS): confirm Selmer sha256 (§1), no other heavy CAS/Lean job, free
memory, output file absent (driver refuses overwrite without `--force`;
**first run: no `--force`**).

Step A — self-tests (both must be green; light Python, no GP):

```sh
python3 drafts/stoll_halving.py --self-test
python3 drafts/stoll_q_verifier.py --self-test
```

Expected: driver `RESULT self_test stoll_halving groups=<n> …` PASS,
exit 0 (group count **UNKNOWN** post-plumbing-fixes; 11/11 at repricing
time, before halve() landed — record the actual line, do not assert a
stale count); verifier `RESULT stoll_q_verifier self_test=PASS failures=0`,
exit 0 (15/15 at `c13_q_verify.md` time; same recording rule).

Step B — GP toy gate (§3): **no command exists yet — UNKNOWN/blocker.**
Do not proceed to Step D until the toy batch (μ=1 → 0-vector,
μ=−z → sigmaD0) has run green through `GpPairingOracle` by whatever
sanctioned entry point is added, and the C7 validation run
(`--t 7 --selmer-json drafts/c7_selmer_export.json --disk-mod 8
--disk-residue 4 --disk-reps 4,12,20,28 --N 90 --depth-cap 40
--branch B --validation-only --output drafts/stoll_q_c7_export.json`,
pair 90/100 internal) has measured `L_C7_actual`, depth, `p_call`,
`p_start`. (C7 command shape is the driver header's own usage example;
its `--gp-timeout` likewise to be pre-registered from repricing §4.)

Step C — fill the two measured integers: `N_C13` (§4 formula) and
`--gp-timeout` (§4 formula). Record both derivations in the run log.

Step D — the first real C13 halving run (one invocation does calibration
+ tree at N, then calibration + tree at N+10, stability assert, export):

```sh
python3 drafts/stoll_halving.py \
  --t 13 \
  --selmer-json drafts/c13_selmer_export.json \
  --disk-mod 8 --disk-residue 4 --disk-reps 4,12,20,28 \
  --N <N_C13> --guard 10 --depth-cap 40 \
  --branch B --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert.gp \
  --gp-timeout <pre-registered-seconds> \
  --output drafts/stoll_q_c13_export.json \
  > drafts/stoll_q_c13_20261219.log 2>&1; echo "EXIT:$?" >> drafts/stoll_q_c13_20261219.log
```

Explicitly **absent** on first run: `--validation-only` (that tag is
C7-only; C13 tag must be `q_computed`), `--allow-partition-union`,
`--force`. Log filename follows plan §1 (`stoll_q_c{t}_20261219.log`);
if the run date differs, the date in the filename is **UNKNOWN** —
use the actual run date and record it, do not backdate.

Step E — verifier, same slot, immediately after (only if export exists):

```sh
python3 drafts/stoll_q_verifier.py drafts/stoll_q_c13_export.json drafts/c13_selmer_export.json
```

## 6. Expected outputs and stop conditions

Driver stdout (Step D), in order:

```
stoll_q preflight t=13 s=2 kerSigmaDim=0 rankSigma=2 sigmaD0_nonzero=1 cond2_tag=q_computed N=<N_C13> floor=60 reps=[4, 12, 20, 28]
stoll_q trust_floor T=60 N=<N_C13> loss_budget=<N_C13-60> (repricing: C7 priced N=90/100, C13 per SS2.2 formula)
RESULT stoll_q t=13 s=2 cond2=<0|1> tag=q_computed depth=<d> |Y|=<n> N=<N_C13>/<N_C13+10> stable=1 constancy=mod8 calib=1 GRH=1 isoUsed=0
```

(`GRH=1 isoUsed=0` expected from inherited provenance; if either prints
`unknown`, provenance inheritance broke — stop and diagnose, do not
accept.) Missing RESULT line = failure, whatever the exit code.

Calibration (inside Step D, before any tree; failure stops the run, no
tree, no export): `vec(i(P_4)) = pairVec4MinusTheta = sigmaD0`,
`vec(D0) = sigmaD0`, `vec(i(P_4)+D0) = 0` (length-27 zero), all through
the production GP path. Failure = normalisation/sign/model mismatch:
fix the declaration, do not run the tree.

Exit codes (driver `main`): `0` acceptance.overall true; `2`
config/Selmer-validation error (incl. N below floor 60, rep off-disk,
output exists without `--force`); `3` TODO gate (helper missing;
constancy failure without `--allow-partition-union` — no PASS export
written); `4` halving failure **or** export written with
acceptance.overall false. Distinguish the two exit-4 cases by whether
`drafts/stoll_q_c13_export.json` + RESULT line exist.

Outcomes:

- **PASS** (exit 0, `cond2=1`, stable=1, constancy=mod8, calib=1,
  depth<40, excluded list empty): still not accepted until Step E
  verifier PASS (exit 0, `consistent=1, cond2=1`). Acceptance bundle =
  verifier PASS + calibration green + N→N+10 Y-stability; no single leg
  suffices, and the verifier does not check halving arithmetic beyond
  doubling flags, tree completeness, disk constancy (Cor 3.2/partition),
  sigmaMatrix correctness (GRH/B2a), or the Newton cert behind
  J(Q₂)[2]=0 (S1b labels stand). Consequence if accepted: Stoll
  cond1+cond2 complete for C13 modulo GRH ambient + B2a/S1a/S1c labels.
- **Inclusion FAIL** (export written, `cond2=0`, col0 or col1 in Y,
  exit 4; verifier `consistent=1, cond2=0`, nonzero exit): genuine
  mathematical outcome, not a bug by default. Recheck calibration +
  precision once (rerun N+20), then route C13 to Route B (generator
  search/parity, s=2); do not widen partition or raise depth cap to
  make it pass. Export the FAIL; do not overwrite it with `--force`.
- **Calibration FAIL / pairing homomorphism FAIL**
  (`vec(Q+D0) ≠ vec(Q)+sigmaD0`) / both-cosets-divisible / half does
  not double back mod 2^60 / odd-valuation sqrt refusal on a
  pairing-divisible node: stop, no export; declaration or code bug
  until proven otherwise. A half that does not double back is never
  exported as data; there is no skip flag.
- **Trust-floor / precision abort** (`min_abs_prec < 60` before pairing,
  PrecisionExhausted, invariant unverifiable): §4 ladder (`N += 40`,
  max 2 reruns, whole tree, no resume across N).
- **Precision instability** (Y/depth/node vecs differ N vs N+10):
  no PASS export; §4 (+20 once, then stop + reprice).
- **Depth cap 40 hit**: exit 4, partial path in the error message,
  **no export written** (FAIL-export from partial tree is future work —
  record the path vectors from the log; Y must not be silently
  truncated or reconstructed by hand).
- **Constancy FAIL** (Y differs across reps 4,12,20,28): exit 3, no
  PASS export. Next step is a briefed decision (subdivide disk /
  partition union as labelled export), not an immediate rerun with
  `--allow-partition-union` in the same slot.
- **GP helper FAIL** (FAIL line, missing RESULT, wrong e/f/nprimes,
  PAIRVEC count/order/length mismatch, batch timeout): abort run;
  definitions-load/toy check before any rerun. Batch timeout expiry =
  record + diagnose, never silent extend.
- **Verifier FAIL on a cond2=1 export**: first suspect the §0.1 plumbing
  mismatches (key spellings, sha lookup, testCoeffs echo), not cond2.
  Do not debug plumbing as mathematics.

Bookkeeping on RESULT (parent agent, same turn): STATUS row with
`s=2, kerSigmaDim=0, rankSigma=2, sigmaD0_nonzero=1, cond2 tag=q_computed`,
depth/|Y|/runtime/L_max as next curve's budget, provenance labels
carried (GRH=1, isoUsed=0, B2a). Lean instantiation is a separate
serialized main-only check, not part of the CAS slot. Nothing
committed/pushed/submitted without Jason approval.

## 7. Unknowns register (explicit; none may be guessed at run time)

1. `L_C7_actual` ⇒ `N_C13` (formula §4; candidates 130/170/220 by case).
2. `p_call`, `p_start` at deg 25 ⇒ `--gp-timeout` and total wall cap.
3. Toy-batch / calibration-only entry point (does not exist; §3).
4. Plumbing-fix ownership + canonical key spellings (§0.1); non-integral
   node encoding decision.
5. Branch-B disk justification derivation (§2); constancy at mod 8;
   actual depth, |Y|, ν.
6. Driver self-test group count after plumbing fixes; run-date log name.
7. Whether `a25`'s absence from testLabels has a recorded selection
   reason (length/rank checks pass; provenance line owed, not blocking).

## Friction footer

- Slowed by: the "first C13 command" does not exist as a single runnable
  line today — N is a formula in an unmeasured C7 quantity, the GP toy
  gate has no CLI, and eight driver↔verifier key mismatches guarantee a
  verifier FAIL on the first export; three design docs also still carry
  superseded N=70/80 numbers that repricing refuted, so every number
  had to be checked for which document supersedes which.
- Guessed: nothing numerical — unknowns are registered in §7 instead.
  The one interpretive call: reps 4,12,20,28 read as "all mod-32 lifts
  of 4 mod 8" (true arithmetically; whether that was the designers'
  intent vs. arbitrary samples is not recorded in the files read).
- Rule that would help: a runbook brief should state up front which
  quantities are pinned numbers vs. formulas awaiting a named
  measurement, and superseded budget numbers should be struck in place
  in the design docs (repricing §4 step 5 already asks for this) so the
  next agent does not have to re-derive the supersession graph.
