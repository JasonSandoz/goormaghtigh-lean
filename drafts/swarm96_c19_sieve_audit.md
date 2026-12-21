# swarm96 — C19 sieve bench audit (`drafts/c19_sieve_bench.py`)

Light audit only: read the script, recomputed exact survival counts for
primes ≤ 293 and closed-form block/survivor arithmetic. Heavy bench NOT
rerun; no Lean/GHA/git. No saved run log for the bench exists in
`drafts/`, so its printed timing line is not on record — the runtime
claim is audited as a formula, not as a measured number.

## Verdict

**Density / block / survivor arithmetic: VERIFIED (one correction).
Runtime extrapolation: NOT VERIFIED — proxy flaws + unpriced scalar
tail + unmeasured Lean kernel factor. Sieve closes nothing by itself
(script is honest: `delta_paid=0`, height bound assumed).**

## Verified claims

- **Branch B wheel.** `y ≡ 20 (mod 36)`, wheel primes 5,7,11,13,17.
  Exact surv counts recomputed independently:
  `surv = [3, 5, 7, 7, 10]`, so `R = 3·5·7·7·10 = 7,350`,
  `W = 36·5·7·11·13·17 = 3,063,060`, density `7350/W = 2.3996e-3`.
  CRT independence is exact (wheel primes ∤ 36). The corrected
  Branch-A figures (ρ≈0.0041, 4,200 residues, W=1,021,020) are indeed
  wrong for C19; the script's correction stands. Primes 2,3 are the
  only primes ≤293 not sieved; they are encoded by the branch residue
  (for `y≡20 mod 36`: `4R₃₈(y)−3 ≡ 1 mod 2`, `≡ 0 mod 3`, Legendre
  0/1, never −1) — no loss, though the script never states this.
- **Mask survival / bits per block.** Exact surv per mask prime
  recomputed; group survivals 0.2003, 0.1210, 0.1821, 0.1482, 0.2122,
  0.1311, 0.1094; product `1.9895e-6`; at `L=2^20`,
  **expected bits/block = 2.086** — claim "~2.09, not <1" correct.
  This mean is exact (CRT density over full period, popcount assert in
  script is the right check), not a Poisson assumption. But
  `P(acc=0)=e^-2.086=12.4%` IS only a Poisson heuristic; the actual
  zero-block fraction was not computed. Early-exit-on-zero claim
  verified: mean bits after masks 1..6 are 210k, 25.4k, 4.63k, 686,
  145, 19.1 — zero before the last mask is negligible in any order.
- **Blocks at M19=35.45.** `Y=e^35.45=2.487e15`, `Y/W=8.121e8`,
  775 blocks/residue, **blocks = 7,350·775 = 5,696,250 ≈ 5.7e6** —
  claim correct (not 9.7e6). Last partial block per residue counted
  full: ≤0.13% waste. Scalar-tail bits `5.696e6 · 2.086 = 1.188e7`
  — claim "~1.2e7" correct.
- **Shared-master shift algebra.** Bit `m` for residue `r` needs
  master bit `k ≡ m + r·W⁻¹ (mod P)`, valid since `gcd(W,P)=1`
  (asserted). Offset formula, `tile` doubling, and window extraction
  `(tiled >> offset) & maskL` with `offset < P`, tiled length `P+L`,
  are all correct. Master periods sum to 2.27M bits (~284KB as
  literals) — proof-term size for masks is not a problem.
- **Jacobi reduction.** `149 ≡ 1 (mod 4)` ⇒ `(149/(y−1)) = ((y−1)/149)`
  for odd `y−1>0`; Branch B gives `y` even, `y−1` odd. If `149 | y−1`
  both sides are 0. `surv(149)=75=(149+1)/2` exact. Reasoning sound.

## Defects found

1. **191 double-counted in scalar tail (material, fix before quoting).**
   191 is in mask group 1 `[149,191]` AND in the scalar list
   (primes 103..293 excluding only 149). Comment "149 already in
   masks" misses 191. Effect: `scalar_survival` and
   `expected_final_survivors` are understated by factor
   `surv(191)/191 = 76/191 = 0.398`. Corrected expected final
   survivors at M=35.45: `3.23e-4 / 0.398 = 8.12e-4` — still ≪1, so
   the qualitative conclusion survives, but the printed number is
   wrong. (Redundant 191 test in an actual run is harmless logically,
   pure waste.)
2. **Vacuous Jacobi self-test.** The loop asserts
   `legendre(y-1,149) in (-1,0,1)` — always true, never compares
   against the actual Jacobi symbol `(149/(y−1))`. The reciprocity
   pin is asserted in prose, tested nowhere. Fix: compare against a
   direct Jacobi implementation on the same range.
3. **Correctness test is thin.** Block-vs-naive checked only for the
   first 6 wheel residues, block 0, window 4096. The shift algebra is
   residue-independent so this is probably enough, but a production
   run should spot-check random residues at random block offsets
   (blk up to 774) before trusting 5.7M blocks.
4. **Timing proxy not representative.** 60 samples, single pass, no
   repeats/CI; residues = first 6 only (offsets are a function of
   `r`, so offset distribution is not sampled over the 7,350);
   `blk ∈ [0,700)` vs 775 needed. Python timing also charges 7
   modular inverses `pow(W,-1,P)` per block, which a real
   implementation precomputes per residue — overstates that part —
   while omitting surviving-bit enumeration entirely (see 5).
5. **Scalar tail unpriced — the extrapolation is incomplete.**
   Total cost = `blocks · mask_cost + 1.188e7 · scalar_cost_per_bit`.
   Script prices only the first term. Expected Legendre tests per
   surviving bit ≈ 2.07 (early exit, listed order) ⇒ ~2.46e7 tests,
   each naively a 38-step repunit + powmod if done scalar in kernel.
   At 10µs/bit scalar adds 2min; 100µs/bit ⇒ 20min; 1ms/bit ⇒ 3.3h.
   Whether scalar or masks dominate is unknown until both are
   measured in Lean. Note the design lever the script doesn't price:
   extra small-period masks (e.g. {103,107} period 11,021, survival
   0.295; {109,113} period 12,317, survival 0.262) would cut scalar
   bits ~13× for 2 more windows/block — worth it iff scalar/bit is
   expensive relative to a 128KB window AND.
6. **Bandwidth sanity on the 40–150µs/block claim.** 7 windows ×
   128KB = 896KB materialised per block; 5.696M blocks ⇒ 5.23TB
   touched. 40µs/block implies 22.9GB/s, 150µs/block implies
   6.1GB/s, before AND writes and shifted intermediates (Python
   `(tiled>>offset)` allocates up to ~240KB per group). 40µs is
   implausible as a sustained rate; 150µs is optimistic-but-possible
   in GMP, unproven in Lean kernel. Conversion table (mask term
   only): 150µs⇒0.24h, 500µs⇒0.79h, 1ms⇒1.58h, 5ms⇒7.9h. So even a
   10–30× Lean slowdown over the claim stays in hours — IF the shape
   is a single kernel fold over blocks. The real risk is shape, not
   limb speed: per-block theorems/`decide` instances (5.7M of them),
   retained accumulator lists (5.7M×128KB), or recursion-depth/stack
   blowup would each be fatal regardless of GMP speed. Script
   correctly flags the Lean factor as "the deciding unknown"; this
   audit agrees and adds scalar/bit as co-deciding.
7. **Height sensitivity one-sided.** Script tabulates M=29..32
   (cheaper) but not M>35.45. Blocks scale as `e^(M−35.45)`:
   M=36.45 ⇒ 2.72× (15.5M blocks), M=37.45 ⇒ 7.39× (42.1M blocks).
   The whole pricing rests on the assumed spectral bound, which this
   script does not prove (`height_bound_assumed=1`, honest).

## Kill criteria

Kill or redesign the C19 sieve route if any of:

- **Lean per-block cost** (7 shift/land + bit enumeration, measured
  in kernel on ≥1000 blocks) exceeds budget: >632µs/block busts a 1h
  mask budget; >5.06ms/block busts 8h. Formula: hours =
  5.696e6 · µs/block / 3.6e9.
- **Scalar cost** >~300µs/surviving-bit (>1h scalar alone) without
  adding the {103,107}/{109,113} masks or vectorising the tail.
- **Shape failure**: implementation needs per-block proof terms,
  retains per-block accumulators, or kernel recursion over 5.7M
  blocks stack-overflows / OOMs at current memory headroom. Any of
  these kills it independent of µs/block.
- **Height bound moves up**: M19 ≥ ~37.5 (≥7.4× blocks) with Lean
  per-block ≥1ms ⇒ >12h mask term alone; reprice before proceeding.
  Also kill as a *closing* route while the height bound itself
  remains GRH/delta-dependent — sieve pays no delta.
- **Density mismatch in a pilot**: run 10k random blocks; if mean
  surviving bits deviates from 2.086 by >3× (or zero-block fraction
  wildly off ~12%), stop — indicates offset/residue bug, not noise
  (sd of the mean over 10k blocks ≈ 0.014 bits).
- **Preconditions before any production run**: fix 191 double-count,
  make Jacobi self-test non-vacuous, random residue/block
  correctness spot-checks, recorded timing log (none exists now).

## Bottom line

Wheel/mask/block/survivor arithmetic is sound and the Branch-B
correction is real; expected final survivors 8.1e-4 (corrected) at
the assumed height. Nothing here yet prices the two things that
decide feasibility in Lean: kernel per-block shape/cost and scalar
tail cost per bit. Next step is a small Lean kernel pilot
(≥1000 blocks + scalar enumeration), not a bigger Python bench.

RESULT swarm96_c19_sieve_audit verdict=density_verified_runtime_unverified R=7350 W=3063060 bits_per_block=2.086 blocks_M35p45=5696250 scalar_bits=1.188e7 final_survivors_corrected=8.12e-4 bug191=1 jacobi_test_vacuous=1 scalar_unpriced=1 closes=0 delta_paid=0

## Friction
- No saved bench output log in drafts/ — timing claim had to be
  audited as formula + bandwidth bound, not against a recorded run.
  Rule: bench scripts should tee a dated RESULT log beside the .py.
- Memory-tight brief correctly kept this to exact-count arithmetic;
  surv counts for p≤293 are milliseconds and settled every density
  claim without touching master-mask construction.
