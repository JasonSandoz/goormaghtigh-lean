# swarm97 — C19 Lean kernel pilot spec (exact, small)

Spec only. No Lean run in swarm97. Source: `drafts/swarm96_c19_sieve_audit.md`
(density verified, runtime unverified) + `drafts/c19_sieve_bench.py` constants.
Purpose: measure the two deciding unknowns in the Lean **kernel** — per-block
mask cost and scalar-tail cost per surviving bit — at pilot scale, before any
production shape is committed. Closes nothing; `delta_paid=0`, height bound
`M19=35.45` assumed, not proved.

## Fixed constants (copy verbatim, do not re-derive in pilot)

- Branch B: `y ≡ 20 (mod 36)`; wheel primes `[5,7,11,13,17]`;
  `W = 36·5·7·11·13·17 = 3,063,060`; `R = 7,350` residues; density `2.3996e-3`.
- Block length `L = 2^20`; `MASK_L = 2^L - 1`.
- Mask groups (7), periods `P = ∏ group`:
  `[149,191]` P=28,459 · `[19,23,29,31]` P=392,863 · `[37,41,43]` P=65,231 ·
  `[47,53,59]` P=146,969 · `[61,67,71]` P=290,177 · `[73,79,83]` P=478,661 ·
  `[89,97,101]` P=871,933. Sum of periods 2,274,293 bits (~284KB literals).
- Expected surviving bits/block `2.086`; blocks at M=35.45: `5,696,250`;
  scalar bits total `1.188e7`.
- Survival predicate per prime `p` (from bench `qr_surv_set`, T=19):
  `p=149`: `legendre(y-1,149) ≠ -1` (Jacobi `(149/(y-1))`, `149≡1 mod 4`,
  `y-1` odd on Branch B); else `legendre(4·R₃₈(y)-3, p) ≠ -1`, where
  `R₃₈(y) mod p` is the 38-step Horner `acc := (acc*y+1) % p`.
  Legendre via Euler: `a^((p-1)/2) mod p ∈ {0,1}` survives, `p-1` dies.

## 191 double-count fix (mandatory, swarm96 defect 1)

191 is in mask group `[149,191]` and must NOT reappear in the scalar tail.
Scalar prime list is exactly these 34 primes (103..293 excluding **149 and
191**):

```
103 107 109 113 127 131 137 139 151 157 163 167 173 179 181 193 197 199
211 223 227 229 233 239 241 251 257 263 269 271 277 281 283 293
```

Corrected expected final survivors at M=35.45: `8.12e-4` (not `3.23e-4`;
old figure understated by factor `76/191=0.398`). Any pilot output quoting
scalar survival / final survivors must use the 34-prime list; assert
`191 ∉ scalar ∧ 149 ∉ scalar ∧ scalar.length = 34` in the generator.

## Pilot shape (the shape is part of the test — swarm96 defect 6)

One Lean file (proposed `drafts/C19SievePilot.lean`, generated, not hand-edited),
minimal imports only (no wholesale Mathlib). Requirements:

1. **Kernel, not compiler.** Timed phases are closed `Nat` equalities proved
   by `by decide` (or `rfl`), so reduction happens in the kernel checker.
   `#eval` timings do not count toward the gates (report separately if taken).
2. **Single fold, no per-block artefacts.** One tail-recursive fold over the
   block list; accumulator is only `(blockCount, bitCount, scalarSurvivors,
   checksum)` — never a list of per-block windows/accumulators, never one
   theorem/`decide` instance per block. If this shape cannot be written,
   that is a shape-failure result, not a reason to change shape silently.
3. **Masters as literals.** The 7 tiled masters (`tile(master,P,P+L)`,
   `P+L` bits each) are emitted as `Nat` literals by the generator.
   Per block, per group: `window = (tiled >>> offset) &&& MASK_L` with
   `offset = (r * W⁻¹) mod P < P`; block accumulator is the `Nat.land`
   ( `&&&` ) of the 7 windows, starting from `MASK_L`.
4. **Offsets precomputed.** `W⁻¹ mod P` per group and `offset(r)` per sampled
   residue are computed by the generator and emitted as literals — the pilot
   must not charge 7 modular inverses per block (swarm96 defect 4). Note in
   the report that production amortises the same way (per residue, once).
5. **Scalar enumeration included.** Set bits of the final accumulator are
   enumerated in-kernel (e.g. repeated `Nat.log2` / low-bit extraction —
   generator picks one, names it in the report); each surviving bit `m` of
   block `blk`, residue `r` gives `y = r + W*(blk*L + m)`, then the 34-prime
   scalar test runs in listed order with early exit on first `legendre = -1`
   (expected ≈2.07 tests/bit). Count scalar survivors; do not retain them
   beyond a bounded checksum (e.g. XOR/sum mod 2^64).

## Sample (≥1000 blocks, representative offsets)

- Deterministic, seed `20261221` (same as bench). Sample **1024 blocks**:
  residues drawn uniformly from the 7,350 wheel residues (not first-6),
  `blk` uniform in `[0,775)` (not `[0,700)`). Emit the `(r, blk, offsets)`
  list as literals; record seed + sampling code in the generator.
- Timing ladder: run prefixes of **256 / 512 / 1024** blocks so per-block
  cost is the **slope**, with Lean startup + literal parsing in the intercept.
  Baseline: same file with the fold replaced by a trivial `decide`, timed
  identically, reported as intercept check.
- Two phases per ladder size: **A** mask-only fold (bit count + checksum),
  **B** mask + bit enumeration + scalar tail. Scalar cost/bit =
  `(timeB - timeA) / survivingBits` at 1024 (slope version if A/B intercepts
  differ materially — report both).

## Correctness gates (all must pass before timings mean anything)

1. Density: mean surviving bits/block over 1024 blocks within `[1.7, 2.5]`
   (expected 2.086; sd of mean ≈0.045, so this is a bug screen, not noise).
   Outside ⇒ offset/residue bug; stop, do not quote timings.
2. Naive spot-check: ≥16 sampled `(r, blk)` pairs, window 4096 bits, block
   accumulator bits equal direct per-`y` predicate over all 20 mask primes.
   Include at least one `blk ≥ 700` and residues from the top decile of `r`.
3. Non-vacuous Jacobi test (swarm96 defect 2): `legendre(y-1,149)` compared
   against a direct Jacobi-symbol `(149/(y-1))` implementation for
   `y ≡ 20 (mod 36)`, `y < 5000`, including a `149 ∣ y-1` case (both 0).
4. Master popcount: `popcount(master_g)/P_g` equals exact survival fraction
   per group (generator-side assert, as in bench).
5. 191 assert above; scalar survivors over the pilot reported raw (expected
   ≈0; any survivor is a finding to inspect, not an automatic failure).

## Timing gates (kill criteria from swarm96, frozen)

- **Mask gate: ≤ 632 µs/block** (slope, phase A). `>632 µs` busts the 1h mask
  budget (`5.696e6 · µs/block / 3.6e9` hours); `>5.06 ms/block` busts 8h.
  Reference conversions (mask term only): 150µs⇒0.24h, 500µs⇒0.79h,
  1ms⇒1.58h, 5ms⇒7.9h.
- **Scalar gate: ≤ 300 µs/surviving-bit** (`(B-A)/bits`). Above that, scalar
  alone exceeds ~1h at `1.188e7` bits; remedy to price before proceeding:
  extra masks `{103,107}` (period 11,021, survival 0.295) and `{109,113}`
  (period 12,317, survival 0.262), cutting scalar bits ~13× for 2 more
  windows/block — then re-pilot, do not extrapolate.
- Report wall time, max RSS, and Lean version per run; single serialized
  local run (memory-tight), no parallel Lean. Pilot cap: 600s wall per phase
  size — hitting the cap is itself a FAIL result (slope already ≫ gate),
  record it, do not raise the cap silently.
- Bandwidth context for sanity: 7 windows × 128KB = 896KB touched/block;
  632µs/block ≈ 1.4GB/s materialised — if the measured slope implies
  >~20GB/s, suspect the fold is not actually forcing the windows
  (laziness/sharing artefact) and investigate before believing it.

## Acceptance / reporting

Pilot is accepted as evidence iff: correctness gates 1–5 pass, ladder
256/512/1024 both phases complete under cap, and the report states slope
µs/block, scalar µs/bit, intercept/baseline, RSS, and the extrapolated
mask + scalar hours at 5,696,250 blocks / 1.188e7 bits. Verdicts:
`PASS` both gates · `REDESIGN` scalar gate only (price extra masks) ·
`KILL` mask gate >5.06ms, shape failure, or density mismatch.

Required final line from the pilot run (tee'd to a dated log beside the
generated `.lean`, per swarm96 friction rule):

```
RESULT c19_lean_pilot blocks=1024 bits_per_block=<f> mask_us_per_block=<f> scalar_us_per_bit=<f> scalar_survivors=<n> mask_hours_M35p45=<f> scalar_hours=<f> verdict=<PASS|REDESIGN|KILL> bug191_fixed=1 jacobi_test=1 delta_paid=0 closes=0
EXIT:<0 if PASS, 1 if REDESIGN/KILL/cap-hit, 2 if correctness gate failed>
```

## Out of scope for the pilot

No production run, no height-bound proof, no delta payment, no GHA fan-out,
no per-block theorem generation. Height sensitivity stands: blocks scale as
`e^(M-35.45)` (M=36.45 ⇒ 15.5M blocks; M=37.45 ⇒ 42.1M) — reprice with
measured µs/block if M19 moves; sieve remains non-closing while the height
bound is GRH/delta-dependent.

RESULT swarm97_c19_lean_pilot_spec blocks_min=1024 ladder=256,512,1024 mask_gate_us_per_block=632 scalar_gate_us_per_bit=300 scalar_primes=34 bug191_fixed=1 jacobi_test_required=1 kernel_decide=1 closes=0 delta_paid=0
EXIT:0

## Friction
- Swarm96 audit had no bench timing log to check; this spec therefore makes
  the tee'd dated RESULT log + EXIT line an acceptance requirement, and uses
  a 256/512/1024 slope so startup/literal-parse cost cannot masquerade as
  per-block cost (or hide it).
- Spec-only brief kept memory-tight: constants copied from audit/bench,
  periods and the corrected 34-prime scalar list verified by hand arithmetic,
  no Lean/CAS/GHA touched.
