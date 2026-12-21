# Pairing cost analysis: halving helper t4 24 ms vs C13 >600 s (mu = -z)

Date: 2026-12-19 (PST). H2 swarm5 2/10, disjoint scope: this file only.
No Lean, no git, no heavy CAS run for this analysis; all numbers are
from existing logs/code/JSON cited inline.

## 0. Verdict

The naive per-entry `nfhilbert` path in
`drafts/stoll_halving_hilbert.gp` is **dead at C13 and above** — not
slow-by-a-constant, but >25,000× the t4 calibration wall time for
3× the calls, on the *easiest possible* mu (-z, one nonzero
coefficient). Real halving mus (~130–230-bit rows, per
`drafts/halving_guard_repricing.md` §2) can only be worse or equal.
Do not rerun it, do not raise its timeout.

The fix already exists and is already measured at C13: the Selmer
exporter's coord2 + Gram path (`drafts/c13_selmer_fast.gp`) computed
exactly this pairing (including `pairVecMinusZ = sigmaD0`) with
**zero `nfhilbert` calls at v=2**, idealstar structure in 239 ms and
Gram setup in 31,289 ms, and the Gram matrix is exported in
`drafts/c13_selmer_export.json` (`localRowsFast.places["2"].gram`,
27×27). The halving helper simply regressed to the pre-fast-path
design (cond2 plan choice (a), global-lift `nfhilbert`) that the
exporter had already abandoned for cost reasons
(`drafts/nfhilbert_speed.md`). Port coord2+Gram into the helper;
expected cost is seconds per batch, not >600 s per mu.

## 1. Evidence: the two calibration logs

| | t4 | C13 (t=13) |
|---|---|---|
| log | `drafts/pari_20261219_halving_gp_calib_t4.log` | `drafts/pari_20261219_halving_gp_calib_c13.log` |
| deg = e = 2t−1 | 7 | 25 |
| ntest = 2t+1 | 9 | 27 |
| mus | 1, −z | 1, −z |
| `nfhilbert` calls attempted | 2×9 = 18 | 27 done (mu=1) + ≤27 (mu=−z) |
| outcome | `RESULT ... ok=1 elapsed_ms=24`, EXIT:0 | `PAIRVEC idx=1` (all zero) printed, then EXIT:124 |
| wall | 24 ms total incl. `nfinit` | 600 s cap hit inside mu=−z (log start 06:56:27Z, mtime 07:06:27Z) |

Derived bounds (arithmetic, not new measurement):

- t4: ≤24 ms / 18 calls ⇒ ≲1.3 ms/call average, startup included.
- C13 mu=−z: sum of ≤27 calls > ~600 s (mu=1 batch-mate evidently
  negligible, see §2) ⇒ **average >22 s/call, max call >22 s**;
  per-call cost grew by **>10⁴×** from deg 7 to deg 25 while call
  count grew only 3×.
- Tree consequence at the C13 average: call count per N-run is
  `(2t+1)·(3 + 8·(depth+1))` (repricing §3) = 513 calls at depth 1,
  1,377 at depth 5 ⇒ **>3.1 h / >8.4 h per N-run lower bound**,
  doubled for the N/N+10 stability pair, before any N-bit-mu
  height penalty. Calibration alone (3 mus × 27) is >30 min.
  This is a lower bound from a capped run; the true per-call price
  is unmeasured above 22 s and could be far worse.

## 2. Where the time goes in `stoll_halving_hilbert.gp`

Code path (`drafts/stoll_halving_hilbert.gp`): `main()` asserts
shapes, `nf = nfinit(g)` (line 109), `idealprimedec(nf,2)`
(line 110), prints NEWTON, builds gammas via `eltFromRow`
(line 119), then per mu `pairVec` (line 121) =
`vector(#gammas, j, hilbBit(...))` (line 72), each entry one
`nfhilbert(nf, gamma_j, mu, P2)` (line 71).

What the C13 log pins down:

- NEWTON printed ⇒ `nfinit` (deg 25) + `idealprimedec` + all shape
  asserts are **not** the bottleneck; they finished.
- `PAIRVEC idx=1` (mu=1, all-zero vec) printed ⇒ 27 calls
  `nfhilbert(gamma_j, 1, P2)` finished. Symbol (γ,1)=1 is trivial;
  PARI evidently shortcuts or prices it near-zero even at e=25.
  So mu=1 calibrates nothing about per-call cost — it only checks
  the plumbing.
- No `PAIRVEC idx=2`, no RESULT ⇒ the entire 600 s burned inside
  `pairVec` for mu=−z, i.e. inside one or more of the 27
  `nfhilbert(gamma_j, -z, P2)` calls. `pairVec` is a single
  `vector(...)` with no per-j print/flush, so **which j hung is
  unknown** — first call vs. sum of many is not distinguishable
  from this log. That missing instrumentation is itself a finding
  (§5).
- Everything else in the helper is trivial: `eltFromRow` is
  degree-24 polynomial assembly; `parisize` 4 GB (line 64) is not
  implicated (no stack error, EXIT:124 is the external timeout).

Why one `nfhilbert` call is so expensive here (mechanism per
`drafts/nfhilbert_speed.md` §2, consistent with both logs):

1. **Wild ramification.** P2 is totally ramified, e=2t−1, residue
   field F2. The symbol is decided by unit square classes modulo
   P2^(2e+1): precision exponent 15 at t4, 27 at C7, **51 at C13**,
   75 at C19; modulus norm 2^(2e+1). PARI must in effect solve/test
   a norm equation for K_P2(√γ)/K_P2 — a degree-2(2t−1) local
   extension (deg 50 at C13) — essentially from scratch per call.
2. **No caching across calls.** `nfhilbert(nf,a,b,pr)` takes no
   precomputed local structure. The prime, field, and one argument
   (−z, or the fixed gamma list across tree mus) are constant
   across thousands of calls, yet the local machinery is re-derived
   every time. The mathematically sufficient object is one
   (2t+1)-dim F2 coordinate system on K_P2*/squares plus its Gram
   matrix; a pairing vector is then a dot product.
3. **Element height is not the driver here.** mu=−z is as small as
   a mu gets. C13 gammas (testCoeffs in the export JSON, labels
   ambient_a0…a24, a26, a27) are mostly dense 25-coefficient rows
   with 4–5-digit numerators (row 19: 8 digits; rows 1–3, 13–15
   sparse/small) — modest. Deg-5 toy in `nfhilbert_speed.md` §3
   likewise found 74-bit coefficients *not* slower per call. So
   shrinking representatives will not rescue this path; and real
   halving mus at N≈130–230 bits add height on top of an already
   dead baseline.

## 3. Scaling summary

Per-call `nfhilbert` at P2 vs. e=2t−1 (measured/inferred, sources
noted; do not extrapolate a clean law — the point is the cliff):

| t | e | 2e+1 | per-call price | source |
|---|---|---|---|---|
| 3 (toy) | 5 | 11 | ~0.5–1 ms | `nfhilbert_speed.md` §3 (GP 2.17.4, indicative) |
| 4 | 7 | 15 | ≲1.3 ms avg incl. startup | calib log, 24 ms/18 calls |
| 7 | 13 | 27 | ~10²–10³ ms inferred | `nfhilbert_speed.md` §3 (beta stage minutes at span 2/6) |
| 13 | 25 | 51 | **>22 s avg, capped** | calib log, EXIT:124 @600 s |
| 19 | 37 | 75 | unmeasured, presumably ≫ C13 | — |

Total naive cost = calls × per-call, and both factors grow with t:
calls per mu = 2t+1, mus per N-run ~8·depth, per-call cost
superpolynomial-looking in e (modulus norm doubles per unit e).
There is no t in Branch B (7/13/19) or Branch A (t≥6) where the
naive helper is the right tool beyond toy calibration; even C7
tree pricing under naive `nfhilbert` (765 calls at depth 5 ×
~0.1–1 s) is minutes-to-tens-of-minutes per N-run for a *vacuous*
cond2 — spend that slot on the coord path instead and C7 becomes
the instrumentation run repricing §2.1 wants.

Contrast, coord path measured at C13
(`drafts/pari_20261219_c13_selmer_fast4.log`):
`fast idealstar structure_ms=239` (modulus P2^51, cyc = 26 twos),
`fast place v=2 dim=27 setup_ms=31289 nfhilbert_calls=0` (that
31 s is the norm-image Gram construction, `gram2NormImage`,
27 basis columns at ~0.75–1.5 s each), then sigma stage by dot
products with `pairVecMinusZ = sigmaD0` asserted in-exporter.
Per-element `coord2` = valuation parity + `ideallog % 2`
(`c13_selmer_fast.gp` lines 279–284); deg-5 toy priced ideallog
~70× under nfhilbert, and at C13 the whole v=2 setup is 31 s once
vs. >600 s for a single naive mu.

## 4. Speedup options, ranked

### 1. Port coord2 + Gram into the halving helper (do this)

Replace `hilbBit`/`pairVec` internals; keep the HALV_*/START/
NEWTON/PAIRVEC/RESULT grammar and driver contract unchanged.

- Setup per batch: `nfinit`, P2, uniformiser π = x^t/2 (assert
  `idealval = 1`; pattern from `c13_selmer_fast.gp:869`,
  `x^13/2`, generalised in the t10–t19 exporters as `x^t/2`),
  `bid2 = idealstar(nf, idealpow(nf,P2,2e+1), 2, 2)` (assert
  `#bid2.cyc = 2e` all even), `coord2` as in the exporter.
- Gram, two sub-variants:
  - **1a. Pass the exported Gram in** (`HALV_GRAM`, from
    `localRowsFast.places["2"].gram`): per-batch setup is then
    idealstar (239 ms at C13) + 27 gamma coords + nmu mu coords +
    F2 dots. Expected seconds per batch. Risk: Gram is expressed
    in the coord basis of the exporter's `bid2`; idealstar
    generator order must reproduce across runs/versions. That risk
    is *checkable cheaply and exactly* (anchors below) — if an
    anchor fails, fall to 1b, never silently proceed.
  - **1b. Recompute Gram in-helper** via `gram2NormImage` +
    `normGens2` ported from `c13_selmer_fast.gp` (lines ~373–430):
    self-consistent in whatever coord basis the current `bid2`
    gives, zero `nfhilbert`, measured 31,289 ms at C13. Per tree
    level that is ~31 s × (depth+2) batches ≈ 3–4 min at depth 5 —
    acceptable, and the driver can cache the computed Gram +
    gamma coords (keyed by t + testCoeffs hash) and pass them back
    in later batches, collapsing to 1a after the first batch.
- Mandatory anchors in-helper (all exact F2, ~free): mu=1 ↦ zero
  vec; mu=−z ↦ sigmaD0 (driver passes it, or assert against
  `sigmaPairingMatrix` consistency: with gamma coord matrix C,
  Cᵀ·G·C must equal the exported `sigmaPairingMatrix` 27×27 —
  this pins Gram, coord basis, and gamma order simultaneously).
  These replace the naive path's implicit "PARI said so" with a
  stronger audit trail, same theory labelling (B2a/Stoll-S1a
  identification unchanged; this is arithmetic, not proof strength).
- Driver change is small: `generate_gp_input` additionally emits
  `HALV_GRAM` (and optionally cached `HALV_TESTCOORDS`); parser
  unchanged. `--gp-timeout` default 3600 s in `stoll_halving.py`
  must be replaced by the pre-registered caps in §5.

### 2. Bilinearity over a sparse basis, `nfhilbert` only on reps (fallback)

Fix a basis of K_P2*/squares from sparse reps (π, 5, 1+π^(2i−1)
as in `gram2NormImage`), price the ≤(2t+1)(2t+2)/2 = 378 basis-pair
symbols at C13 once, derive everything else by dot product.
Only viable if sparse-rep symbols are dramatically cheaper than
dense-gamma symbols — unmeasured, and the mu=−z evidence (tiny mu,
still >600 s) suggests the cost is in the local machinery, not
argument size, so reps may hang too. Strictly dominated by
option 1, which needs no `nfhilbert` at all. Keep only as the
fallback if idealstar/ideallog somehow fails at some t (it did
not at C13; structure 239 ms).

### 3. Constant-factor call reduction on the naive path (not a fix)

Skip mu=1 (trivially zero), memoise by mu, symmetry, drop
redundant calibration entries: ≤2–3× per `nfhilbert_speed.md`
§4.2. Against a >22 s/call average and >10³ calls, 2–3× changes
nothing. Worth doing *inside* option 1 (cache gamma coords, skip
zero mus) where it is free; not worth a CAS slot on its own.

### 4. Representative shrinking / basis change for gammas

Reduce gamma_j modulo squares or into an integral basis to shrink
coefficients. Height is not the driver (§2.3: mu=−z, 4–5-digit
gammas, deg-5 toy). Expected gain ~1×. Do not staff.

### 5. Parallelise gamma rows / mus across GP processes

Linear in cores at best, against a >10⁴× per-call blowup, and it
collides with the standing one-heavy-CAS-job rule. No.

### 6. Raise timeout / parisize, newer GP, wait longer

Explicitly the losing move (`nfhilbert_speed.md` §5.3, repricing
§4): the 600 s cap already bought a >22 s/call lower bound and a
>8 h depth-5 lower bound. More wall time buys a worse bound, not
a pairing vector. Never silently extend (standing rule).

### 7. Hand-rolled local square-class coordinates

Reimplementing idealstar for the totally-ramified residue-F2 case.
Only if option 1's idealstar gate fails at some future t; at C13
it is measured working. Do not build speculatively.

## 5. Measurement plan (caps pre-registered, one CAS slot at a time)

Instrumentation first (code, no CAS slot): helper prints per-stage
`getwalltime()` diffs (never `gettime()` — reset trap,
`nfhilbert_speed.md` friction footer): nfinit ms, idealstar ms,
gamma-coord ms, per-mu coord ms, RESULT elapsed_ms; GP version in
START line. Any future naive-path probe prints j + timestamp
*before* each `nfhilbert` call so a hang names its gamma.

Then, in order, each its own slot with RESULT line or it failed:

1. **C13 coord calibration batch** (option 1a; mus = 1, −z):
   cap **180 s** (expected ≪60 s: 0.24 s idealstar + 29 coords +
   dots; cap is >5× the 31 s Gram-recompute fallback 1b, so the
   same cap covers either variant). Pass: PAIRVEC idx1 = 0,
   idx2 = sigmaD0 = [0×15,1,1,1,1,0,0,0,0,1,1,1,0] exactly,
   CᵀGC = sigmaPairingMatrix anchor holds. Anchor failure ⇒
   rerun as 1b under same cap; second failure ⇒ stop, diagnose,
   do not extend.
2. **Scaling probes** (same 2-mu batch): t=7 cap 120 s, t=10
   cap 120 s — price `p_start(t)` + `p_coord(t)` for the tree
   budget formula, replacing repricing §4's `p_call` with
   per-mu coord price. (t4 already priced naive; coord t4 is a
   free sanity rerun inside step 1's slot only if wall allows —
   do not spend a slot on it.)
3. **Real-height mu probe**: one synthetic mu row at N=170-bit
   coefficient size (C13 repricing midpoint), t=13, cap 180 s.
   Prices the height dependence the −z calibration cannot see;
   pass/fail is timing + RESULT, vector value itself is not a
   calibration target.
4. **Only if option 1 fails**: naive single-call probes,
   gamma indices [1, 4, 14, 19] (sparse, first dense, sparse,
   8-digit) × mu=−z, separate batches, cap **60 s each**, per-j
   pre-print. Purpose is locating the hang for option 2 pricing,
   not reviving the naive path. Total worst case 240 s, then stop.
5. **Tree budgets** from measured prices, per repricing §4 step 3
   shape: per-batch `--gp-timeout = max(300 s, 4 × (p_start +
   8·p_mu))`, per-N-run cap `max(600 s, 4 × depth-5 estimate)`,
   recorded in the run log before launch. The 3600 s driver
   default is retired for halving batches once step 1 lands.

Explicit non-goals: no rerun of the naive C13 27-call batch at any
cap; no C19 naive probe (e=37 extrapolation is not needed to
reject it); no certify/Selmer reruns — this is pairing arithmetic
only.

## Friction footer

- Slowed: the C13 calibration log cannot say which gamma_j hung
  (single `vector(...)`, no per-j print), and mu=1 completing
  first masked the per-call price until the 600 s cap — the batch
  design spent its whole budget learning a lower bound. Also had
  to reconstruct the 600 s cap from log start/mtime; the log
  itself records only EXIT:124.
- Guessed: that mu=1's 27 calls were negligible (inferred from
  PAIRVEC idx=1 printing and (γ,1)=1 triviality; no per-mu timing
  in log); that idealstar generator order reproduces across runs
  (flagged as checkable risk in option 1a, with 1b fallback);
  per-call C7 price is the earlier doc's inference, not a
  measurement.
- Rule that would help: any GP batch helper prints (a) GP version
  + per-stage getwalltime ms, (b) a flushed pre-call line for any
  single call that could exceed ~10 s, and (c) its pre-registered
  cap in the START line — so a timeout log alone prices the hang,
  names the input, and shows the cap was a decision, not a
  default. And: before a helper reimplements pairing arithmetic,
  the brief must state whether the exporter already solved it
  (here: coord2+Gram, measured, Gram exported) — reuse is the
  default, re-derivation needs a stated reason.
