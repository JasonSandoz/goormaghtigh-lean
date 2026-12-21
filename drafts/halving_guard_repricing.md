# Halving guard repricing: N, depth, runtime (C7 validation → C13)

Scope: analysis of `drafts/stoll_halving.py` guard findings only. No Lean,
no git, no heavy CAS run for this sheet; light Python measurements below
(self-test 11/11 PASS, 0.52 s; plus inline Cantor probes, <2 s total).
Supersedes the *budget numbers* (not the mathematics) in
`cond2_halving_code_plan.md` §3 / `stoll_cond2_c7_design.md` §3.4
(C7 `N=40→50`) and `stoll_cond2_c13_design.md` (C13 `N=70→80`): both
were priced on `guard=10`, which the measurements below refute as a
Cantor-loss budget. `halve()` (Stoll 5.1) is still a TODO gate, so every
tree-depth/runtime number here is a pre-registered budget + measurement
protocol, not a measured tree.

## 1. What the findings actually say

Model pin (unchanged): `W^2 = g_t(Y)`, `g_t = 1+4Y+...+4Y^(2t-1)`
(leading coefficient 4, not monic), genus `t-1`, `e = 2t-1`,
`D0 = [Y, 1]`, disk reps `y = 4,12,20,28` (mod 8) for C7.

### 1.1 Non-integral Mumford data at 2 is intrinsic, not a bug

- `9*D0` at t=7: `deg a = 6`, a-coeff valuations `[-4,-3,-4,-4,-4,-4,0]`,
  b-coeff valuations `[-5,-4,-5,-5,-5,-5]` (self-test asserts
  `not acc.is_integral()`, stoll_halving.py:2283). At t=13, `15*D0`
  already has min valuation −2. Reduced data on this model over `Q_2`
  need not be integral: Cantor reduction divides by the leading
  coefficient of `(g_t − b^2)/a`, and with `lc(g_t)=4` that division
  routinely introduces powers of 2 in denominators
  (`_cantor_reduce`, stoll_halving.py:765ff, comment at :784).
- Consequences already handled correctly, keep them:
  (i) export carries padic coeff dicts, mod-2^N residues only when
  integral (`_node_to_json`, :1526ff) — a verifier must not assume
  residues exist; (ii) `pairing_mu` clears denominators by an *even*
  power of 2 (a square, so the square class in `K_2*` is unchanged),
  row taken mod `2^(N+s)`, `s` = clearing exponent (:866ff; for
  `9*D0`, min val −4 in `a` ⇒ `s=4`).
- Consequence **not** yet handled: `pairing_mu` exports the lift modulo
  `2^(N+s)` regardless of how many bits are actually known
  (`min_abs_prec`). Digits above `min_abs_prec` are fabricated zeros.
  The pairing vector is trustworthy only if `min_abs_prec` exceeds the
  square-class precision threshold (§2), and nothing in `run_tree`
  checks that for the classes actually sent to pairing: the only guard
  check is on `half`, after its parent's pairing vector was already
  consumed, and `Q+D0` is never checked (:1491ff). Calibration
  classes are likewise unchecked. This is the main correctness gap the
  repricing must close — raising `N` alone does not fix a missing check.

### 1.2 Guard consumption is large, jumpy, and N-independent

`guard_bits_consumed = max(0, N − min_abs_prec)` (:719). Measured
(light Python, this sheet; tuples are
`(k, deg a, min coeff val, min_abs_prec, guard_bits_consumed)`):

Multiples of D0, t=7 (exact-integer inputs, cap = N+32):

```
N=40 : k=9 (6,-5,56,0)  k=10 (6,0,16,24)  k=11 (6,0,12,28)  k=12 FAIL PrecisionExhausted
N=80 : k=10 (6,0,56,24) k=12 (6,-5,44,36) k=13 (6,0,4,76)   k=14 FAIL CantorError
N=120: k=13 (6,0,44,76) k=16 (6,-8,27,93)                    k=17 FAIL CantorError
```

Sums of distinct point classes `D0 + i(P_4)+i(P_12)+...` (W known mod 2^N):

```
t=7 : k=2 guard 1, k=3: 7, k=4: 14, k=5: 21, k=6 (deg 6): 33, k=7 (reduction): 45, k=8: 46
      (identical guard at N=40/100/140; at N=40 the k=7 add FAILS pp_div_exact)
t=13: k=6: 33, k=8: 58, k=11: 112, k=12 (deg 12): 134, k=13 (reduction): 157, k=14: 158
      (identical at N=70/130/170 where defined; N=70 fails at k=9, N=130 at k=12)
t=13 multiples of D0: guard 0 through 15*D0, then 30,33,34,35,36 at k=16..20
Calibration adds i(P_y)+D0 (y=4,12,20,28): guard 1 at t=7 and t=13, all N tried.
```

Reading of the data:

1. **Loss is N-independent**: raising `N` by Δ raises `min_abs_prec` by
   exactly Δ in every series above. So `N` buys trustworthy bits
   1-for-1; there is no precision cliff to find, only a loss budget `L`
   to cover: `min_abs_prec = N − L` (point-input case).
2. **`guard=10` is refuted as a loss budget.** A single full-genus
   composition at t=7 loses 33 bits, 45 with one reduction; t=13 loses
   134–157. Even the D0-multiple path jumps 0 → 24 → 28 → 36 → 76.
   The old C7 price `N=40` leaves `min_abs_prec = 7` on a 6-point sum —
   far below the `2e = 26` square-class threshold — and the k=7 add
   outright fails. Depth-0/1 calibration (guard 1) is the *only* regime
   the old price covers.
3. **The metric under-reports for exact inputs.** D0 multiples start
   with `min_abs_prec = cap = N+32` (32 free bits), so reported
   consumption 24 at `10*D0` is really a 56-bit loss from cap
   (72→16, 112→56, 152→96). Tree nodes descend from `W_y` known mod
   2^N, so the point-sum series (loss measured from N) is the honest
   proxy; D0 multiples are a lower bound dressed as 0 until the jump.
   Any future metric should report `loss = input_min_abs_prec −
   output_min_abs_prec` per operation, not distance below N.
4. **Mechanism**: the disk points cluster 2-adically (`y ≡ 0 mod 4`),
   so interpolation/Vandermonde denominators carry large 2-adic
   valuation: `sum_{i<j} v2(y_i − y_j) = 45` for `y = 0,4,12,20,28,36`
   — the same order as the 33–45 bits lost. Mumford coordinates of
   classes supported near the disk are ill-conditioned at 2 on this
   model; halves of disk classes should be assumed to inherit this
   until measured otherwise. They are *not* generic sums, so 45/157
   are proxies (plausibly pessimistic), not predictions.
5. **Failure mode is fail-closed** (PrecisionExhausted/CantorError,
   invariant check refuses), which is good: under-priced N aborts
   rather than silently corrupting — *except* the pairing-lift gap in
   §1.1, where low `min_abs_prec` does not abort. Fix that check first.

## 2. Repriced precision rule

Decouple the two jobs `guard` currently conflates:

- **Trust floor** `T = 2e + 10` trustworthy bits (`min_abs_prec ≥ T`)
  for every class whose pairing vector is consumed, every half, and
  `double(half)` in the verification. (`2e` from the
  `1 + m^(2e+1)` square-class argument, plan §2.2; +10 margin kept.)
  C7: `T = 36`. C13: `T = 60`.
- **Loss budget** `L` = max over the tree of `N − min_abs_prec`
  (point-input accounting). Require `N ≥ T + L`.
- Abort criterion becomes `min_abs_prec < T` checked **before** a batch
  is sent to pairing (all of Q, Q+D0, calibration classes), replacing
  `half.guard_bits_consumed() > guard` (:1491). Interim
  parameterisation with current code: set `guard := N − T`, which makes
  `zero_thresh = T` and the existing half-check equivalent to
  `min_abs_prec ≥ T` for halves only — still missing Q/Q+D0/calibration,
  so the code change is required, not optional. Note
  `precision_floor = 2e + guard` then equals `N − 10`, satisfied.

### 2.1 C7 validation price (measure, don't assume)

- **`N = 90`, stability rerun `N = 100`** (was 40/50). Covers loss
  budget `L ≤ 54`: the full 45-bit reduction proxy plus ~9 bits of
  cumulative depth loss. Python Cantor cost at N=100–140 measured
  ≤0.1 s per series — N is nearly free on the Python side; the only
  N-sensitive cost is GP `nfhilbert` on ~N-bit mu rows, measured in §4
  step 2 before committing.
- Purpose of C7 is now explicitly *instrumentation*: record actual
  `L` per node/depth, actual depth, actual GP per-call price. C7
  cond2 is vacuous (s=1, ker=0), so a C7 abort-and-rerun costs nothing
  mathematically — spend it to price C13.
- Abort ladder (pre-registered): if any node hits `min_abs_prec < 36`,
  abort before pairing that batch, rerun whole tree at `N += 40`
  (130/140), max 2 reruns, then stop and reprice from the logged
  per-depth loss increments. Never widen tolerance, never resume a
  tree across N (pairing vectors from two precisions must not mix).

### 2.2 C13 price (formula, filled by C7 measurement)

- Starting `N_C13 = 60 + L_budget`,
  `L_budget = max(70, 2·L_C7_actual + 20)`, stability `N+10`.
  - If C7 actual `L ≈ 45` (proxy-like): `N = 170/180`.
  - If C7 actual `L ≤ 25` (halves much better conditioned than sums):
    `N = 130/140`.
  - Proxy-only fallback if C7 instrumentation is skipped (not
    recommended): `L = 157` ⇒ `N = 220/230`. Python still trivial
    (t=13, N=170 point-sum series: 0.20 s); GP row size ~220 bits is
    the unknown, hence measure first.
- Same abort ladder: `N += 40`, max 2 reruns, trust floor 60.
- Do not start C13 halving before its Selmer JSON exists and validates
  (standing rule; test elements verbatim, never re-selected).

## 3. Depth budget

- Depth is unmeasured (`halve()` TODO); known: depth ≥ 1 on the
  `i(P_4)+D0` coset at C7. Keep **depth cap 40 as a FAIL cap**, not a
  budget: hitting it exports/reports FAIL with the partial path
  (current `DepthCapExceeded` behaviour), never a silent truncation,
  and raising the cap to force a pass is forbidden (plan §7).
- Budget scenarios (per N run, 4 reps, ≤8 classes/level, one GP batch
  per level + 1 calibration batch of 3): batches `= depth + 2`;
  `nfhilbert` calls `= (2t+1)·(3 + 8·(depth+1))` worst case
  (terminal level included; reps that terminate early reduce this).

  | depth | C7 calls/N-run (×15) | C13 calls/N-run (×27) |
  |-------|---------------------|------------------------|
  | 1     | 285                 | 513                    |
  | 3     | 525                 | 945                    |
  | 5     | 765                 | 1,377                  |
  | 10    | 1,365               | 2,457                  |
  | 40 (cap) | 4,965            | 8,937                  |

  Double for the N/N+10 stability pair. If constancy fails and the disk
  subdivides, reps multiply — reprice before running, partition union
  only as the labelled export it already is.
- Loss-vs-depth is the real depth risk: if each halve+add-D0+double
  cycle loses `δ` bits, `L ≈ L_0 + depth·δ`. The C7 run must log
  `min_abs_prec` per depth so `δ` is measured; if `δ ≥ 5`, depth 10
  alone eats the whole C7 margin and the ladder (§2.1) triggers —
  that is a measurement outcome, not a failure of the method.

## 4. Runtime budget + exact measurement protocol

Python side is negligible at any priced N (measured: self-test 0.52 s;
t=13/N=170 Cantor series 0.20 s). Runtime = GP batches: per-batch
startup (`nfinit` of degree `2t−1` = 13 for C7, 25 for C13) +
`nfhilbert` calls. Both unmeasured; the driver's current 3600 s
per-batch timeout (`--gp-timeout`, :1815) is a hang-guard, not a budget,
and must not be the first sign of trouble. One heavy CAS job at a time
(standing rule); each step below is one slot, RESULT line or it failed.

**Step 0 — Cantor loss probes (light Python, no CAS slot).**
Reproduce §1.2 series at the priced N (C7: 90/100; C13: per §2.2):
D0 multiples to k=20, point sums to deg genus + 2 reductions,
calibration adds. Record per-k `(deg, min val, min_abs_prec, loss)`.
Pass: no failure before full genus + 1 reduction; loss ≤ budget.
This is the regression test for any Cantor-layer change.

**Step 1 — trust-floor check lands (code, before any GP slot).**
`min_abs_prec ≥ T` asserted pre-pairing for calibration, Q, Q+D0, half,
double(half); per-node export already carries `trustworthy_bits`
(:1546) — add `loss_from_N` and depth-indexed min. Self-test must add:
a planted low-precision class (e.g. 6-point sum at N=40,
min_abs_prec=7) is refused before pairing, not paired.

**Step 2 — C7 calibration-only GP batch (first CAS slot).**
Requires a calibration-only mode or moving the HALVE gate after
calibration in `run_driver` (currently :1746ff blocks calibration
too). Batch = 3 mus × 15 test coeffs = 45 `nfhilbert` calls at N=90,
then same at N=40 for price comparison (vectors must agree; N=40
calibration loss is 1 bit, so this comparison is sound). Record:
wall time, GP startup vs per-call split (helper prints timing RESULT
lines or driver timestamps batch start/end; missing RESULT = failure),
vec(i(P_4)) = vec(D0) = sigmaD0, vec(i(P_4)+D0) = 0.
Outputs: `p_call` (s/call at N=90), `p_start` (s/batch), and the
N-scaling factor 40→90. Extrapolate C13 only as
`p_call(C13) ≈ p_call(C7) × (27/15) × degree factor` with the degree
factor *stated as a guess* until a C13 calibration batch measures it.

**Step 3 — C7 tree at N=90, then N=100 (two CAS slots).**
Pre-register from step 2: expected wall
`= 2 × [(depth+2)·p_start + calls(depth)·p_call]`, depth unknown ⇒
cap each run at `max(600 s, 4 × depth-5 estimate)`; per-batch timeout
`= max(300 s, 4 × (p_start + 8·15·p_call))`, replacing the 3600 s
default for these runs. Record per level: batch wall time, classes,
min `min_abs_prec`, loss increment δ, vecs. Pass: Y/depth/node vecs
identical N=90 vs 100, constancy on reps 4,12,20,28, depth < 40,
excluded list empty. Any abort → §2.1 ladder, logged with the depth
and δ at abort.

**Step 4 — fill C13 price, C13 calibration batch, then tree.**
`N_C13` from §2.2 using measured `L_C7`; calibration batch
(3 × 27 = 81 calls) measures `p_call(C13)`, `p_start(C13)` directly —
no extrapolation past this point. Tree caps as step 3 with C13 numbers
(depth-5 scenario: 1,377 calls/N-run). Same ladder, trust floor 60.

**Step 5 — log and fold back.** RESULT lines carry
`t, depth, |Y|, N pair, L_max, δ_max, p_call, p_start, wall, stable,
cond2`. Update plan/design docs' N numbers in place with this sheet
named as superseding evidence; do not leave 40/50 or 70/80 standing.

Illustrative totals (C7, depth 3, both N runs, 1,050 calls):
`p_call = 0.01 s ⇒ ~11 s + startups; 0.1 s ⇒ ~105 s; 1 s ⇒ ~17.5 min`.
C13 depth 3, both runs, 1,890 calls: `0.1 s ⇒ ~3.2 min; 1 s ⇒ ~31 min`
— the difference between a coffee and a machine-commitment decision is
exactly `p_call`, which is why step 2 precedes every tree slot.

## 5. What does not change

- Pairing normalisation, test elements verbatim from Selmer JSON,
  calibration through the production path, doubling verification with
  no skip flag, unique halves from J(Q_2)[2]=0 (Newton cert exported),
  cond2 recomputed in export, provenance flags never upgraded.
- Non-integral data stays: no integral-model rewrite is priced here.
  If `L_actual` at C7 turns out proxy-sized (~45) *and* δ per depth is
  large, the alternative worth pricing next is a model/coordinate
  change at 2 (integral model, different Mumford variable) — that is
  a new design sheet, not a guard tweak, and it invalidates calibration
  until re-run through the production path.

## Friction footer
- Slowed by: `guard` conflating square-class trust floor with Cantor
  loss budget, and `guard_bits_consumed` measuring distance below N
  (with 32 free cap bits for exact inputs) instead of loss from input
  precision — the headline numbers (0 until 9*D0, then 24) hide a
  56-bit loss and made `guard=10` look plausible in three design docs.
  Also: `run_driver`'s HALVE gate blocks calibration, so the cheapest
  GP measurement (step 2) needs a code change before it can run.
- Guessed: halves of disk classes lose bits like point sums do
  (proxy, possibly pessimistic — C7 instrumentation exists to replace
  this guess); depth small (budgeted to cap 40, not predicted);
  `nfhilbert` per-call price and its N/degree scaling (entirely
  unmeasured; step 2/4 protocol, no number asserted); trust floor
  `2e+10` inherited from plan §2.2, not re-derived here.
- Rule that would help: any precision budget in a design doc must state
  trust floor and loss budget as separate numbers, each with its
  measurement or proxy named (`N ≥ T + L`, T from theory, L from a
  named Cantor probe), and any class sent to a pairing/CAS oracle must
  assert `min_abs_prec ≥ T` at the call site — a guard check on a
  downstream object (the half) does not protect data already consumed.
