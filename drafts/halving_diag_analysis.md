# t6 halving diagnostic N=260: NODE-loss analysis, rep16 depth-1 failure, `pp_trim` test predictions (swarm12 8/10)

Scope: analysis only of `drafts/halving_t6_diag_n260_20261220.log`
(t=6, s=3, kerDim=3, kerSigmaDim=0, N=260, trust floor T=32,
loss budget N−T=228, reps [4,8,12,16,20,24,28,32], diagnostic /
no-PASS-claim), read against `drafts/stoll_halving.py` as on disk
(`pp_trim`, `_halve_squarefree`, `Mumford.create/check_invariant`)
and `drafts/halving_invariant_audit.md` §§3–7. No Lean, no git,
no CAS/heavy run; the only computation is arithmetic on logged
integers. This file is the only edit. **No cond2 claim**: the run
is EXIT:4 and incomplete (aborts at depth 1, rep 16).

## 0. Verdict up front

1. **Loss is a function of v₂(rep), not of rep magnitude, at every
   node observed.** Depth-0 half loss is exactly
   `L = 15 + 14·(v₂(rep) − 2)` on all 8 reps (rep 28 loses exactly
   what rep 4 loses; rep 24 = rep 8). Repricing by "worst rep y"
   is wrong; price by v₂ class and depth.
2. **Depth is the expensive axis, and it is barely sampled.**
   Verified half loss: depth 0 max 57 (rep 32); depth 1 rep 8
   already 121, double-back 151. The only other depth-1 halve
   attempted, rep 16, produced an unverified candidate at loss
   214 and failed the Mumford invariant. Depth ≥ 2 is unobserved,
   reps 20–32 at depth 1 never got pairing results (pairing-stage
   NODEs for them were precomputed; the abort at rep 16 precedes
   their `pairing_result`/`halve`). Any `L(depth)` curve fitted
   through depth 0–1 is an extrapolation over an abort, not a
   measurement of the tree.
3. **The rep16 failure is not a trust-floor failure.** Input loss
   66 (min_abs_prec 194), candidate min_abs_prec 46 > T=32, loss
   214 < budget 228 — yet the invariant remainder is nonzero
   16–68 bits *below* its own tracked error bound. So
   `N ≥ T + L_max` is not a sufficient repricing criterion for
   this driver as-is: at N=260 that inequality already held at
   the failing node and the node still refused, correctly.
   Either the candidate is genuinely defective (free-variable /
   CRT-ambiguity choice in `_halve_squarefree`), or some upstream
   `abs_prec` is fabricated — `pp_trim` remains the prime named
   suspect (audit §5.1), now with a same-node test available (§4).
4. **Do not raise N as the next step.** Raising N first confounds
   the one clean experiment this log enables: a deterministic
   same-N=260 rerun under trim instrumentation/patch, where
   "log identical NODE-for-NODE" vs "first divergence at node X"
   is a sharp verdict (§4). N-laddering before that repeats the
   100/140/180 mistake the audit already flagged.

## 1. NODE losses L(depth), recomputed

`loss_from_N = max(0, N − min_abs_prec)` (so the calibration D0
node at min_abs_prec 292 = cap reports loss 0; surplus above N is
clipped and invisible — do not read loss 0 as "exactly N").

### 1.1 Depth 0 (complete: all 8 reps paired and halved)

At depth 0 the coset-0 pairing vector is nonzero and the D0-coset
vector is 0 for every rep, so the D0 coset is halved each time.
Input to `halve` is uniformly loss 1 (deg_a=2, min_abs_prec 259).

| rep | v₂(rep) | half loss (deg_a=5) | Δ vs input | double(half) loss | double − half |
|---|---|---|---|---|---|
| 4, 12, 20, 28 | 2 | 15 | 14 | 17 | +2 |
| 8, 24 | 3 | 29 | 28 | 27 | −2 |
| 16 | 4 | 43 | 42 | 38 | −5 |
| 32 | 5 | 57 | 56 | 49 | −8 |

Exact fits on the observed range (4 distinct v₂ classes, each
replicated): half loss `15 + 14(v₂−2)`, halve Δ `14(v₂−1)`.
Double-back loss is *not* monotone in the half loss (it improves
relative to the half as v₂ grows: +2, −2, −5, −8), so the binding
depth-0 quantity is the half itself, worst 57 at rep 32 —
nowhere near budget 228. Depth 0 was never the problem; at
N=100 (budget 68) depth 0 would also have fit, which retroactively
confirms the N=100/140 EXIT:4s were depth ≥ 1 nodes (audit §1
could not name them; this log makes that inference safe, though
it does not prove they were this same rep16 node — see §3.3).

### 1.2 Depth 1 (partial: pairing precomputed for all reps; results only to rep 16)

Depth-1 node = Q (depth-0 half, coset 0, loss = depth-0 half
loss) and Q+D0 (coset D0). The addition Q+D0 costs an increment
that is again purely v₂-driven:

| rep | v₂ | Q loss | Q+D0 loss | addition increment | depth-1 pairing vec (0 / D0) | halve attempted |
|---|---|---|---|---|---|---|
| 4, 12 | 2 | 15 | 18 | +3 | nonzero / nonzero | no (both cosets excluded) |
| 8 | 3 | 29 | 41 | +12 | nonzero / **0** | yes — success |
| 16 | 4 | 43 | 66 | +23 | nonzero / **0** | yes — **FAIL** |
| 20, 28 | 2 | 15 | 18 | +3 | not reached | — |
| 24 | 3 | 29 | 41 | +12 | not reached | — |
| 32 | 5 | 57 | 91 | +34 | not reached | — |

Addition increments +3/+12/+23/+34 for v₂=2/3/4/5 (steps
+9/+11/+11; no clean linear law claimed on 4 points, but the
v₂-only dependence is exact, including rep 28 = rep 4 and
rep 24 = rep 8).

Observed depth-1 halves:

| rep | input loss | half loss | halve Δ | double(half) loss | status |
|---|---|---|---|---|---|
| 8 | 41 | 121 | **80** | 151 (+30 vs half) | verified |
| 16 | 66 | 214 (candidate) | **148** (to candidate) | — | invariant FAIL, §2 |

Two warnings against over-reading this table. (i) The depth-1
halve Δ (80 at v₂=3, 148-to-candidate at v₂=4) is roughly
3–3.5× the depth-0 Δ at the same v₂ (28, 42); if that ratio
persists, depth 2 — unobserved — is where budget 228 breaks
even for v₂=3 (rep 8 depth-2 input would start near loss
121 + addition increment, halve Δ plausibly ≥ 80 again).
That is a reason to instrument, not a priced prediction.
(ii) The rep16 "214" is the loss of a *rejected candidate*
inside `check_invariant`, not of a verified half; quoting it
as `L(1)` in a repricing formula (as a curve-average loss)
would repeat the status-sheet error the swarm12 friction rule
already names. It is a lower bound on what a verified rep16
depth-1 half would cost *if* the candidate is the true half
seen at insufficient precision, and meaningless if the
candidate is simply wrong (§2, §4 distinguish these).

### 1.3 What L(depth) can and cannot support

- Supported: `L₀^half(v₂) = 15 + 14(v₂−2)`, `L₀^input = 1`,
  depth-1 Q+D0 input losses {18, 41, 66, 91} by v₂ class,
  one verified depth-1 half (rep 8, 121/151).
- Not supported: any total-tree loss, any depth ≥ 2 number,
  depth-1 outcomes for reps 20–32 (pattern suggests reps
  20/28 behave like 4/12 — no halve — and 24 like 8, 32 like
  16, but the log does not show their vectors; do not quote
  the pattern as the result), and any N repricing of the form
  `N = T + L_max` — §0.3 shows that criterion already held at
  the failing node.

## 2. The rep16 depth-1 failure, dissected

Node: `stage=halve rep=16 depth=1 path=root/D0`, input deg_a=5,
min_abs_prec 194, loss 66. Pairing vector for the D0 coset is 0,
so the class is divisible and a half must exist; refusal is a
driver/precision event, not a cond2 exclusion.

`_halve_squarefree` diagnostics by deg_w:

- deg_w = 0..4: linear system inconsistent, residual rhs
  vals −3, 2, 4, 16, 6 at abs_precs 156, 158, 159, 155, 156
  (relative precisions 159, 156, 155, 139, 150). These are
  decisive inconsistencies — residual valuations far below
  both T=32 (except deg_w=3's 16, still below) and their own
  error bounds. No precision story rescues deg_w < 5; the
  minimal w really has degree 5 = genus, as at rep 8 depth 1
  (half deg_a=5) and as the audit inferred for the earlier
  full-genus remainders.
- deg_w = 5: system consistent, (5.3) internal check
  `u²g_t = v² − (−4)^da·a·w²` passed `_small_known` (no
  diff53 diagnostic), then `Mumford.create(ctx, w, r)` raised
  in `check_invariant`: remainder of `(r² − g_t) mod w` has
  vals [−44, −46, −49, −49, −51],
  abs_precs [24, −28, −30, −33, −33], i.e. relative precisions
  **[68, 18, 19, 16, 18]**.
  Candidate coefficients: a_vals [−13, −15, −18, −18, −20, 0],
  a_abs_precs [55, 57, 59, 61, 63, 83] (precisions
  [68, 72, 77, 79, 83, 83]); b_vals [−22, −24, −27, −27, −29],
  b_abs_precs [46, 48, 50, 52, 54] (precisions
  [68, 72, 77, 79, 83]); min_abs_prec 46, loss 214.

Reading of those numbers:

1. **The defect is real at the tracked scale.** Every remainder
   coefficient is nonzero 16–68 bits below its own error bound
   (audit §4 argument, now at a named node). No threshold
   rescaling (zero_thresh = N−10 = 250 is indeed mispriced for
   denominator-laden data, audit §3) makes this remainder pass
   honestly; the candidate as presented is not a divisor to
   anywhere near its claimed precision.
2. **Coefficient 0 is anomalous, again.** Its remainder
   precision 68 equals the candidate's minimum coefficient
   precision (68, shared by a₀ and b₀); coefficients 1–4
   collapse to 16–19. Same mixed-provenance fingerprint the
   audit noted at t8 N=160 (one coefficient via a near-exact
   path, siblings via a bottleneck). A single uniform
   bottleneck would give uniform remainder precision (t6
   N=100: 22 uniform; N=140: 29 uniform); here the bottleneck
   hits only coefficients 1–4. Whatever fabricated or
   mis-chosen input feeds this candidate, it does not feed
   coefficient 0 the same way.
3. **The failure is downstream of (5.3).** w, u, v satisfied
   (5.3); the defect enters in `d1 = gcd(u,w)`, `d_a = gcd(d1,a)`,
   the CRT construction of r (`_crt_r`), `Mumford.create`'s own
   trims/monic scaling, or the invariant check's polynomial
   arithmetic — or it was already present as a wrong-but-(5.3)-
   consistent choice: a free variable in the (5.1) solve set to
   exact 0 (`null_dim > 0`), or an r representative that is only
   determined modulo a CRT modulus of degree < deg_w = 5
   (`modulus_deg < 5`). The FAIL line still does not carry
   `null_dim` or `modulus_deg` on the create-exception path
   (audit §§5.2–5.3, §7.4 — unfixed), so the log cannot rank
   these. That is the single cheapest logging gap to close.
4. **The final candidate was not itself trimmed into shape.**
   a = w has all 6 coefficients present with nonzero vals
   except the exact leading 1; b = r has all 5 coefficients
   with nonzero vals, and len(b) < len(a) so `create` does not
   even run `b mod a`. If `pp_trim` is the culprit, it acted on
   an *intermediate* polynomial (gcd/CRT/divmod/check path),
   not on the presented a/b — the test in §4 must therefore
   log trim drops with call context, not just at `create`.

### 2.1 Cross-N identity: suggestive, not established

This remainder's vals [−44, −46, −49, −49, −51] coincide
exactly with the t6 N=100 remainder's *abs_precs*, and its
abs_precs for coefficients 1–4 are the N=100 vals shifted by
+38. That is a striking numerical coincidence and consistent
with "same node, seen at higher N" (audit §7.6), but the
N=100 log has no node identity, so same-node identity remains
unproven and no val-vs-N scaling law may be quoted from it.
The N=180 failure (trust floor on double(half candidate),
loss 149) is a different refusal shape at an unnamed node and
must not be spliced onto this node's loss curve.

## 3. Hypotheses for the defect

- **H_trim** (audit §5.1): `pp_trim` pops a trailing coefficient
  whenever `val is None`, *regardless of abs_prec*
  (`stoll_halving.py`: `while p and (p[-1].val is None or
  p[-1].val >= ctx.zero_thresh)`). A zero-at-precision
  coefficient with abs_prec = −50 only asserts true valuation
  ≥ −50; dropping it and later padding with exact `pp_zero`
  (abs_prec = cap = 292 here) fabricates ~342 bits and can
  flip degree decisions in gcd/divmod/Cantor paths. The
  `val >= zero_thresh` arm is safe (val ≥ 250 forces
  abs_prec > 250); only the `val is None` arm is dangerous,
  and only when abs_prec ≪ zero_thresh.
- **H_choice**: `null_dim > 0` in the deg_w=5 (5.1) solve
  (free variables pinned to exact 0) and/or CRT
  `modulus_deg < 5`, so r is a wrong representative of a coset
  and the invariant check is doing its job on a genuinely
  defective candidate. Predicts the defect survives any
  accounting patch and moves when the free choice moves.
- **H_precision**: honest accounting, true candidate, but
  ill-conditioned Mumford coordinates at this node amplify
  input error beyond what the tracked bounds claim — i.e.
  some other fabrication site (audit §5.5–5.7) or a degree
  decision taken at unsupported precision. Predicts the defect
  precision (16–19, coeff 0 aside) shrinks toward 0 as N
  grows at this same node, with candidate loss staying ≈ 214
  (loss N-independent at a fixed node).

These are not exclusive (a trim drop can *cause* a wrong gcd
degree, hence a wrong CRT modulus), which is why the test
order matters: instrument first, patch second, raise N last.

## 4. `pp_trim` hypothesis: test design and pre-registered predictions

All steps at the **same N=260, same reps, same diagnostic
filename discipline, no PASS claim**, so the current log is the
control. Determinism is the instrument: any divergence is
attributable to the change made, and only to it.

### Step A — instrumentation only (no behaviour change)

Log every `pp_trim` drop of a `val is None` coefficient with
abs_prec < zero_thresh (=250): call context, degree before/
after, dropped abs_prec; aggregate count and minimum abs_prec
by band (abs_prec < T=32; 32 ≤ abs_prec < 250), and first
occurrence by (rep, depth, stage). Also add `null_dim`,
`modulus_deg`, deg d1, deg d_a to the create-exception
diagnostic (audit §7.4).

Predictions:
- **A0 (sanity, must hold):** NODE table and FAIL line identical
  to the current log. If not, the instrumentation changed
  behaviour and nothing downstream is interpretable.
- **A1 (H_trim material):** at least one drop with
  abs_prec < T on the path to rep16/depth1 (a drop that can
  move values at the trust scale), or drops in the
  T..250 band feeding degree decisions. A drop with
  abs_prec in, say, [100, 250) fabricates guard bits only —
  it can flip a zero_thresh decision but cannot by itself
  create a defect at remainder vals −44..−51.
- **A2 (H_trim refuted for this node):** zero dangerous drops
  anywhere up to the failure. Then H_trim is dead *as the
  explanation of rep16 depth 1* (it remains a latent bug
  worth fixing on its own merits), and H_choice/H_precision
  take over, ranked by the new `null_dim`/`modulus_deg` fields:
  `modulus_deg < 5` or `null_dim > 0` ⇒ H_choice primary.
- **A3:** if the first dangerous drop occurs at depth 0 or
  rep 8 depth 1 — nodes that currently *verify* — then those
  verifications were partly luck (double-back mod 2^T passed
  despite fabricated bits), and their pairing vectors must be
  re-earned under the patch before any cond2 use. This is the
  highest-stakes branch and the reason Step A precedes any
  production rerun at other curves (t8/C13/C19 share the code).

### Step B — patch, same N=260

Patch shape (audit §5.1): trim a `val is None` coefficient only
if abs_prec ≥ zero_thresh; otherwise keep it and let degree
logic see the uncertainty, or refuse with a named
PrecisionExhaustedError. Pre-register that **an earlier honest
refusal is a successful diagnostic outcome, not a regression** —
EXIT:0 is not the acceptance criterion for this run.

Predictions by hypothesis:
- **H_trim true and material:** first divergence from the
  control log at or before the first dangerous drop found in
  Step A. Concretely one of: (i) failure moves earlier/different
  stage (gcd/divmod leading coefficient zero-at-precision,
  deg_a > genus at create, Cantor-reduce refusal) with honestly
  low min_abs_prec; (ii) same rep16/depth1 node reached but
  candidate min_abs_prec drops well below 46 and/or deg_a
  changes, and the remainder is zero-at-own-precision or its
  defect precision collapses from 16–19 toward 0; (iii) losses
  L at already-verified nodes increase (min_abs_prec falls) —
  the honest price of bits that were previously fabricated.
  Pairing vectors at nodes reached before divergence should be
  unchanged; a vector flip would indict the *bits*, not just
  the bookkeeping, and must be reported as such.
- **H_trim false for this node:** log identical NODE-for-NODE
  through the same FAIL with the same remainder triples.
  Combined with A2 this closes H_trim for rep16 and redirects
  to H_choice (fix candidate generation: enumerate/constrain
  free variables, resolve CRT ambiguity before `create`, or
  move the invariant check after a doubling test on
  representatives) — not to N.
- **Mixed (guard-band drops only):** divergence confined to
  bookkeeping (losses rise, zero_thresh decisions change) with
  candidate defect precision essentially unchanged at 16–19.
  Verdict: pp_trim was fabricating guard bits but is not the
  defect source; keep the patch, pursue H_choice.

### Step C — planted tests (light, no tree, audit §6)

- P3 unit: `pp_trim([1, zero(cap, −50)])` currently drops to
  degree 0; patched, it must keep degree 1 or refuse. This
  must fail before the patch and pass after — it documents
  the bug in vitro regardless of the production verdict.
- P1 truncated true divisor: remainder zero-at-own-precision
  at every truncation; any nonzero remainder below its bound
  proves the check path itself (pp_mul/pp_mod/pp_trim)
  fabricates, independent of candidate generation.

### Step D — only then, higher N at the same node

If Steps A–C leave H_precision standing, one pre-registered
N > 260 diagnostic (fresh decision, not a ladder step) with
predictions: candidate loss ≈ 214 (N-independent at fixed
node), min_abs_prec ≈ 46 + ΔN, remainder zero-at-own-precision
(defect precision → 0) and the node verifies. If instead
defect precision stays ≈ 16–19 (coeff 0 ≈ 68) while abs_precs
shift by ΔN, the candidate is defective at a fixed relative
scale — H_choice/fabrication confirmed, and further N is
provably wasted on this node. Either outcome is decisive;
that is the point of pre-registering it.

## 5. Explicit non-recommendations

- No N > 260 run before Steps A–B: it destroys the same-N
  control that makes the trim test sharp, and §0.3 shows the
  trust-floor budget was not the binding constraint anyway.
- No widening of `zero_thresh`/`guard`/tolerance to pass this
  remainder: it is nonzero 16–68 bits below its own bound.
- No quoting L(1) = 214, depth-1 vectors for reps 20–32, or a
  val-vs-N law from the N=100 coincidence (§2.1) in status docs.
- No cond2 language for t6 from this log: depth 0 + rep 8
  depth 1 verified nodes are necessary progress, the tree is
  incomplete, EXIT:4 stands.

## Friction footer

- Slowed by: the FAIL line still lacks `null_dim`/`modulus_deg`
  on the create-exception path (flagged in audit §§5.2–5.3/§7.4,
  still unfixed), so H_choice cannot be ranked from the log and
  §4 has to spend a whole instrumentation step to recover two
  integers the driver already computed. Also `loss_from_N`
  clipping at 0 hides cap-surplus (calibration D0 at 292), and
  depth-1 pairing NODEs are precomputed for reps whose
  `pairing_result` is never reached, inviting over-reading of
  an aborted tree as a complete depth-1 sweep.
- Rule: every `halve` diagnostic path (not just double-back)
  carries `null_dim`, `modulus_deg`, deg d1/d_a; trim-drop
  logging (context + dropped abs_prec, banded vs T/zero_thresh)
  lands with the next driver touch, before any N change; loss
  tables in status/analysis docs are quoted by (depth, v₂(rep),
  stage) with aborted/unreached cells marked, never as a
  per-curve or per-depth scalar.
