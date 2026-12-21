# Halving Mumford-invariant `abs_prec` audit (swarm11 2/10)

Scope: read-only audit of `drafts/stoll_halving.py` as on disk at audit time
(sha256 `7399eb0a…416aa9`, 3468 lines; agent1 concurrently editing logging, so
function names below are the stable references, line numbers approximate)
against the t6/t8 EXIT:4 logs `drafts/halving_t6_v3_20261220.log` and
`drafts/halving_t8_v3_20261220.log`, read with `drafts/t6_halving_exec.md`
§4.1 and `drafts/t8_halving_exec.md` §4. No Lean, no git, no CAS run; the only
computation here is arithmetic on the logged integers. This file is the only
edit.

## 0. Verdict up front

1. **The primitive `Padic` accounting does not double-count a denominator.**
   `abs_prec = val + prec` with `prec` = known *relative* bits, and
   add/mul/div propagate it correctly (§2). Granting back a denominator term
   to the logged remainder `abs_prec`s is not justified by the code.
2. **The invariant *threshold* is denominator-mispriced, but that is not what
   refused these runs.** `check_invariant` classifies by
   `min(abs_prec rem) < zero_thresh = N-10`, a scale a remainder of
   denominator-laden coefficients cannot reach even at full relative
   precision (§3). However the logged remainders fail a much weaker,
   correctly-scaled test too: every remainder coefficient is nonzero with
   `val = abs_prec - prec`, `prec = 10..29`, i.e. the defect is *above* its
   own tracked error bound by `prec` bits. No rescaling of the threshold
   (to `T`, to `abs_prec` itself, or `abs_prec + D`) makes these remainders
   pass without also discarding the defect digits (§4).
3. Therefore the EXIT:4s are, by the driver's own tracked accounting, one of:
   (a) a genuine invariant defect of the candidate `a,b` presented to
   `Mumford.create` (wrong/approximate half candidate, CRT ambiguity,
   free-variable choice), or (b) upstream `abs_prec` overstatement
   (fabricated digits) at one of the specific sites in §5 — `pp_trim`
   dropping zero-at-low-precision coefficients is the prime suspect — or
   (c) a degree decision taken at a precision the coefficients do not
   support. The logs cannot distinguish (a)/(b)/(c), nor even name the node:
   FAIL lines carry no rep/depth/path/call-site (already flagged in
   t6 exec §4.1; agent1's logging is the fix in flight).
4. **Do not buy more N, and do not "fix" the threshold and rerun.** Either
   move alone can convert a genuine defect into a silent pass or repeat the
   refusal at a deeper node. Sequence: planted self-tests (§6, light, no GP)
   → one instrumented diagnostic run measuring the §7 list → only then
   reprice `N` or patch accounting, with the patch named in the log header.

## 1. The logged numbers, recomputed

`prec := abs_prec - val` per remainder coefficient (not in the logs; derived):

| run | N | rem vals | rem abs_precs | prec (all coeffs) | min abs | naive loss N−minabs | zero_thresh |
|---|---|---|---|---|---|---|---|
| t6 | 100 | −66,−68,−71,−71,−73 | −44,−46,−49,−49,−51 | **22 uniform** | −51 | 151 | 90 |
| t6 | 140 | −99,−102,−106,−107,−110 | −70,−73,−77,−78,−81 | **29 uniform** | −81 | 221 | 130 |
| t8 | 120 | −95…−103 (7) | −75…−83 | **20 uniform** | −83 | 203 | 110 |
| t8 | 160 | −48…−56 (7) | 80,−38,−39,−41,−41,−43,−44 | 128, then 10–12 | −44 | 204 | 150 |
| t8 | 200 | −108…−122 (7) | −98…−112 | **10 uniform** | −112 | 312 | 190 |

Observations the exec sheets did not extract:

- **Uniform `prec` across remainder coefficients** (except t8 N=160 coeff 0).
  That is the fingerprint of a single bottleneck relative precision
  propagating through `min(prec)` in mul/div (§2): the remainder inherits
  one input's relative-bit count, shifted by valuations. It is *not* the
  fingerprint of independent per-coefficient losses.
- **Remainder length = genus** (5 at t6, 7 at t8), so `deg a = g`: full-genus
  reduced data, consistent with the t6 N=180 halve diagnostic (`deg a=5`,
  `deg_w=5` the only consistent degree). The failing `create` is presenting
  full-degree data, wherever in the tree it sits.
- **"Vals scale with N" is only loosely true and not monotone.**
  t6 100→140: Δval −33…−37, Δabs −26…−30, `prec` *rose* 22→29.
  t8 120→160: Δval **+47 uniform**, Δabs ≈ +38, `prec` fell 20→~11 —
  that looks like the *same* node seen better (val improved by more than
  ΔN=40) with a worse relative bottleneck. t8 160→200: Δval −60…−66 —
  a different/deeper node, or a different tree path taken because degree
  decisions are precision-dependent. t8 120→200 net Δval is only −13…−19
  for ΔN=80. So there is no clean `val ≈ −cN` law to extrapolate; the
  three-point "loss curve" reading (151/221/149 at t6) mixes nodes, as
  t6 exec §4.1 already warned. Any diagnosis must first establish
  *same-node identity across N* (§7), otherwise scaling arguments are void.
- **t8 N=160 coeff 0 is anomalous**: `val=−48, abs_prec=80, prec=128`
  against siblings `prec≈11`. One remainder coefficient arrived via a
  near-exact path (exact-integer/`cap` provenance) while the rest hit the
  bottleneck. Mixed provenance inside one remainder is itself diagnostic
  data — per-coefficient provenance, or at least a/b/q coefficient triples,
  must be logged (§7); the current FAIL line hides it.

## 2. Primitive accounting: no double-count

`Padic` (~L407): value `unit·2^val`, `unit` odd, known modulo
`2^(val+prec)`; `abs_prec = val+prec`; zero-at-precision has `val=None`,
true valuation `≥ abs_prec`. `cap = N+32` bounds `abs_prec`.

- **Add** (~L484): `abs_target = min(abs_prec₁, abs_prec₂, cap)`; sum formed
  modulo `2^(abs_target−m)`, `m` = min valuation; cancellation raises `val`
  and `_make` shrinks `prec` so `abs_prec` is preserved. Correct: error of a
  sum is bounded by the larger summand error, `2^min(abs_prec)`.
- **Mul** (~L511): `prec = min(prec₁, prec₂)`, so
  `abs_prec_out = val₁+val₂+min(prec₁,prec₂) = min(abs_prec₁+val₂, abs_prec₂+val₁)`.
  Correct and generally tight: `δ(xy) ≈ x·δy + y·δx`.
- **Div** (~L520): same `min(prec)`, `val = val₁−val₂`. Correct relative-error
  propagation. Division by a denominator `2^D` (`val=−D`) shifts `abs_prec`
  down by exactly `D` *once*, because the quotient genuinely is known to
  `D` fewer absolute bits at fixed relative precision. That is not
  double-counting; it is the definition of absolute precision.
- **Zero cases**: `zero · x` gets `abs_prec = abs_prec_zero + val_x`;
  `zero / x` gets `abs_prec_zero − val_x`. Correct.
- **Constructors**: `from_residue` sets `abs_prec = N` exactly;
  `from_int`/`pp_zero` set `abs_prec = cap` (exact integers / exact zero —
  honest, since the value is exact, merely truncated at `cap`).

Conclusion: if every input coefficient's `abs_prec` is honest, every derived
`abs_prec` — including the invariant remainder's — is an honest absolute
error bound, denominator included exactly as many times as the algebra
actually amplifies error. The double-count hypothesis, as a claim about
`Padic` arithmetic, is **refuted**.

## 3. Where a denominator *is* counted against the wrong scale: the threshold

`Mumford.check_invariant` (~L784) computes
`rem = (b² − g_t) mod a` and refuses if any coefficient is not
`_is_small_known`, i.e. `val ≥ min(zero_thresh, abs_prec)` with
`zero_thresh = N − guard = N−10`; the refusal is labelled
`PrecisionExhaustedError` iff `min(abs_prec rem) < zero_thresh`.

Suppose `a,b` coefficients have valuation `≈ −D` (denominator `2^D`, the
normal situation for full-genus data on this model at 2) and relative
precision `p`, so `min_abs_prec ≈ p − D`. Trust floor demands
`p − D ≥ T`. But `b²` has valuation `≈ −2D` and `abs_prec ≈ p − 2D`, and
the mod-`a` reduction multiplies quotient coefficients (valuation `≈ −2D`
at the top) by `a` coefficients (valuation `−D`), so
`abs_prec(rem) ≈ p − 2D` or worse — i.e. roughly `min_abs_prec − D`.
Demanding `abs_prec(rem) ≥ N−10` therefore demands `p ≥ N − 10 + 2D`,
which fails for any `D > 5` even if `p = N` (full relative precision) and
`min_abs_prec` comfortably exceeds `T`. In that sense the *classification*
threshold double-charges the denominator: `D` is already inside
`min_abs_prec`, and the remainder's extra `−D` is then compared against an
absolute `N−10` scale that was priced for integral data.

The correctly-scaled consistency question for the invariant is not
"`abs_prec(rem) ≥ N−10`" but "**is `rem` zero within its own tracked error
bound**", i.e. every coefficient zero-at-precision (`val=None`) — for a
nonzero coefficient `val ≥ abs_prec` would require `prec ≤ 0`, impossible —
plus a *reported* (not gated) `abs_prec(rem)` so the strength of the sanity
check is visible. The real trust gates already exist elsewhere and are
correctly scaled: `assert_trustworthy` (`min_abs_prec ≥ T` before pairing /
for half and double) and double-back `approx_eq` modulo `2^T`.

**But** — and this is the part that must not be lost — re-scaling the
threshold does not rescue the logged runs, next section.

## 4. Why these remainders fail every honest rescaling

For each logged coefficient, `val = abs_prec − prec` with `prec ≥ 10`.
If `a,b` approximated a true divisor with coefficient errors
`≤ 2^abs_prec` (honest inputs), then `rem(a,b)` would differ from the true
remainder `0` by at most the tracked bound: each computed coefficient would
be zero-at-precision or have `val ≥ abs_prec`. The logged coefficients are
nonzero `prec` bits *below* that bound. Equivalently the invariant defect
is `2^val` with `val ≪ T` and `val ≪ abs_prec`: it is a real defect at the
scale the arithmetic can see, not an artefact of comparing against `N−10`.

Granting back one denominator term does not fix it either: a corrected
`abs_prec' = abs_prec + D` reaching `T` at t6 N=100 needs `D ≥ 83`
(`min abs_prec −51`, `T=32`), while the remainder valuations themselves
(`−66…−73`) bound any single-denominator story well below that; and even
then `val < abs_prec'` would still hold, so the defect would remain
unexplained, merely relabelled. The same arithmetic at t8 N=200 needs
`D ≥ 152` against `|val| ≤ 122`. **Double-count is therefore refuted as
the explanation of these EXIT:4s**, while remaining a real (secondary)
mispricing of the refusal *label* and of any future `abs_prec(rem)` gate.

So at the failing `create`, at least one of these holds:
(a) `a,b` is genuinely not a divisor to anywhere near the claimed
precision (candidate defect); (b) some input `abs_prec` overstates true
accuracy (fabrication upstream, §5); (c) a degree/trim decision discarded
terms comparable to the defect. Note (a) is *expected* behaviour for a
wrong `deg_w`/CRT-ambiguous/free-variable candidate in `halve` — the
invariant check doing its job — and must not be weakened away.

## 5. Upstream fabrication / decision sites to audit (ranked)

1. **`pp_trim` (~L622)** pops a trailing coefficient if `val is None`
   *regardless of `abs_prec`*, or `val ≥ zero_thresh`. A zero-at-precision
   coefficient with `abs_prec = −50` asserts only true valuation `≥ −50`;
   trimming it and later padding with `pp_zero` (`abs_prec = cap`, exact
   zero) fabricates ~`cap+50` bits. Every polynomial op trims, so this can
   poison degree decisions in `pp_gcd_ext`, `_cantor_reduce`,
   `_squarefree_decomp`, and the invariant remainder itself. This is the
   single most suspicious site for (b)/(c). Fix shape (for the patch slot,
   not this audit): trim only if `val ≥ zero_thresh` or
   (`val is None and abs_prec ≥ zero_thresh`); otherwise keep the
   coefficient and let degree logic see the uncertainty — or refuse.
2. **`_solve_linear_padic` free variables (~L1040)**: free variables are set
   to exact `pp_zero`. If `null_dim > 0` in the (5.1) system, the chosen
   `w` is one point of an affine family, presented as exact in those
   coordinates; a wrong choice gives a genuine invariant defect (case (a))
   and the `halve` diagnostic on the `create`-exception path does not even
   print `null_dim`/`modulus_deg` (only the (5.3)/double-back paths do).
3. **CRT ambiguity in `_crt_r`**: if `modulus_deg < deg w`, `r` is a
   representative of a coset, returned anyway (by design, doubling check
   decides) — but the invariant check inside `Mumford.create(ctx, w, r)`
   fires *before* that doubling check, so CRT ambiguity surfaces as an
   invariant EXIT:4 with no `modulus_deg` in the message.
4. **`Mumford.create` monic overwrite (~L771)**: after scaling by `1/lc`,
   `a[-1]` is replaced by exact `1` (`abs_prec = cap`). Mathematically the
   true scaled leading coefficient *is* exactly 1 (same `lc` cancels), so
   this is correlation-correct; same for `_pp_monic`. Not a suspect, listed
   so nobody "fixes" it into a loss.
5. **`_sqrt_in_K2` stopping rule**: already hardened (iterates to alpha's
   own precision; comment at ~L1145 records the earlier overstatement).
   Residual risk is in `_kz_inv`'s linear solve inheriting site 2.
6. **`_is_small_known` / `_small_known` residuals** in (5.3), squarefree
   reconstruction, congruence solvability: judged against
   `min(T or zero_thresh, abs_prec)`, so a residual with very negative
   `abs_prec` and `val` just below it can pass as "small known" only if
   zero-at-precision — actually for nonzero coefficients
   `val ≥ min(thresh, abs_prec)` with `abs_prec < thresh` requires
   `val ≥ abs_prec`, impossible; so these checks are stricter than they
   look, not looser. Not a fabrication source.
7. **Degree decisions in `pp_gcd_ext`/`pp_divmod`** at `zero_thresh`:
   a leading coefficient with `val` near `zero_thresh` but tiny `prec`
   (huge denominator, few relative bits) can flip a gcd degree between
   `N` values — a mechanism for the non-monotone t8 path in §1. Log
   decision margins (§7).

## 6. Planted self-test design (light, no GP, no tree)

Add to the existing self-test section (next code slot; this audit does not
edit the driver). Each plant has a *predicted* outcome under honest
accounting, so a failure names the broken layer.

**P1 — Truncated true divisor (tests check-path honesty + threshold scale).**
At `t=6`, `N_ref=300`, build a full-genus true divisor `X` as a sum of
point classes (reps `4,8,…,32` subset reaching `deg a = 5`) or
`X = halve(double(X₀))`. Truncate every coefficient with `truncate_abs(A₀)`
for `A₀ ∈ {T, T+20, 80, 120}`, construct `Mumford(ctx, a, b)` directly
(bypassing `create`), and record `D=−min val`, `min_abs_prec`, and per-
coefficient `(val, prec, abs_prec)` of `rem = (b²−g_t) mod a`.
Predictions: (i) every rem coefficient zero-at-precision
(`val=None`) — if any is nonzero with `val < abs_prec`, the check path
itself (pp_mul/pp_mod/pp_trim) fabricates or discards, case (b) proven
in vitro; (ii) `abs_prec(rem) ≈ A₀ − D` (quantifies §3: report
`A₀ − abs_prec(rem)` vs `D`); (iii) `check_invariant` as currently coded
refuses for small `A₀` despite (i) — demonstrating the threshold mispricing
in isolation, with a *known-good* divisor. This is the plant t6 exec §4.1
step 2 asked for, with the acceptance criterion corrected: the invariant
to assert is `rem` zero-at-own-precision, **not** `abs_prec(rem) ≥ T`
(which §3 shows is false by construction when `D` is large).

**P2 — Perturbed divisor (tests defect visibility / case (a) signature).**
Same `X`, perturb one `b` coefficient by exactly `2^k` for
`k` sweeping `abs_prec(b_i) − 30 … abs_prec(b_i) + 10`. Prediction:
`val(rem)` tracks `k + val(2b mod a)` 1-for-1 once `k` is below the error
bound, `abs_prec(rem)` stays pinned, so `prec(rem) = abs_prec − val`
grows as the perturbation grows. If the production FAIL signature
(uniform `prec`, `val` spacing 1–3 per coefficient) matches a P2
perturbation at some `k`, the production candidate is simply defective at
that scale; if no `k` reproduces uniform `prec`, look to (b).

**P3 — Denominator-only Padic plants (tests §2 in vitro).**
`x` with `val=−D, prec=p` for `D ∈ {10, 40, 80}`, `p ∈ {10, 22, 29}`
(the logged bottleneck values): assert `abs_prec(x²) = p−2D`,
`abs_prec(x²/x) = p−D`, `abs_prec(x + zero(cap, −50)) = −50`, and
`pp_trim([1, zero(cap,−50)])` behaviour — the last is *expected to fail*
the honest-accounting assertion today (site §5.1), documenting the bug
before the fix and passing after.

**P4 — Exact half doubled, full genus (production-shaped).**
`t=6` and `t=8`, `X` full-genus point sum, `P = mumford_double(X)`,
`Q = halve(P)` at `N ∈ {80, 120, 160, 200, 260}`; log for `Q` and
`double(Q)`: `deg a`, `D`, `min_abs_prec`, `min prec`, rem triples.
Predictions under honest accounting: `Q` passes invariant at every `N`
where `min_abs_prec(Q) ≥ T`, rem zero-at-own-precision, and
`loss_from_N` is `N`-independent at this fixed node. Any `N` where
`min_abs_prec ≥ T` but invariant refuses with nonzero rem reproduces the
production failure in a controlled, GP-free setting and localises it to
`halve`/`create` rather than tree/GP interaction.

**P5 — Free-variable / CRT plants.** Force a (5.1)-shaped solve with
`null_dim ≥ 1` and a CRT with `modulus_deg < deg w`; assert the diagnostic
message carries `null_dim`/`modulus_deg` (currently fails on the
`create`-exception path, §5.2–5.3).

Gate: P1–P4 green (with P3's trim assertion documenting current failure
until patched) before any production/diagnostic tree slot is spent.

## 7. What the diagnostic run must measure

One run, instrumented driver (agent1 logging + the fields below), at a
single pre-registered `N_diag` chosen *after* §6 (t6 exec §4.1's `N=260`
headroom guess is acceptable as a diagnostic, not as repricing), output to
a diagnostic filename, no PASS claim even on EXIT:0. Per node and per FAIL:

1. **Identity**: rep `y`, depth, path/coset, call site (`tree Q+D0` add /
   `halve` candidate `deg_w` / `double(half)` / squarefree `P_sf`,`Q_sq` /
   neg), `deg a`, `deg b`. Without this, cross-`N` scaling talk is void (§1).
2. **Coefficient triples** `(val, prec, abs_prec)` for all of `a`, `b`, and
   for the invariant quotient `q` and remainder `rem`; derived `D=−min val`,
   `min_abs_prec`, `min prec`, `loss_from_N`, per-depth `δ`.
3. **Counterfactual margins** at the failing `create`:
   `val(rem) − abs_prec(rem)` (= `−prec`, the defect-above-bound),
   `val(rem) − T`, `abs_prec(rem) − (N−10)`, `abs_prec(rem) + D − T`,
   `abs_prec(rem) + 2D − T`. These five numbers settle, on production data,
   whether any denominator grant-back could have passed (§4 predicts no).
4. **`halve` internals** when the site is a candidate: `deg_w`, `null_dim`,
   CRT `modulus_deg`, (5.3) residual triples, solve residual `val/abs_prec`
   per `deg_w`, `alpha_abs` and `s` coefficient triples from `_sqrt_in_K2`.
5. **Trim/degree-decision log**: count and min `abs_prec` of coefficients
   dropped by `pp_trim` with `abs_prec < zero_thresh`; gcd/divmod leading-
   coefficient `(val, prec)` at each degree decision (margin to
   `zero_thresh`). This directly tests suspect §5.1/§5.7 on production data.
6. **Same-node cross-`N` identity**: the diagnostic log must be diffable
   against the N=100/140 (t6) / 120/160/200 (t8) FAILs by
   (rep, depth, path, deg a) so "deeper node" vs "same node, worse vals"
   is decided by data, not by val magnitude.

Decision rules pre-registered: if rem is zero-at-own-precision at every
node and only the `N−10` classification fired → threshold patch (§3) +
reprice `N = T + L_max + 10` from measured `L(depth)`. If any rem is
nonzero below its bound at a node whose inputs pass P1-style honesty →
candidate defect: fix `halve` candidate generation (free vars / CRT /
solve residuals), not `N`. If trim drops with `abs_prec ≪ zero_thresh`
precede the failure → `pp_trim` patch first, rerun §6, then diagnostic
again. If `δ` per depth is large (≥ ~30) with depth still growing →
stop and price the coordinate/model alternative (repricing §5), a
main/Jason decision.

## 8. Explicit non-recommendations

- No further `+40` ladder steps at t6/t8 on the current driver: spent
  three times each, and §1 shows the points are not one loss curve.
- No threshold widening (`guard`, `zero_thresh`, or accepting
  `val ≥ abs_prec − prec`) as a standalone "fix": §4 shows it would
  certify a defect `10–29` bits above the tracked error bound.
- No quoting these EXIT:4s as cond2 failures, and no `N`-scaling law
  (`val ≈ −0.8N` etc.) in status docs: §1 refutes the clean law.

## Friction footer

- Slowed by: FAIL lines carrying only remainder vals/abs_precs — no node
  identity, no a/b triples, no call site — so the audit had to reconstruct
  `prec` and node shape (full genus) from the remainder alone, and
  same-node-vs-deeper-node across `N` is undecidable from the record.
  Concurrent logging edits by agent1 also meant line numbers had to be
  treated as approximate and pinned by sha256/function name.
- Guessed: that the failing `create` presents full-genus data (from
  remainder length = genus — solid) and that t8 N=160 is the same node as
  N=120 (from uniform Δval=+47 — plausible, unproven); `D` for the
  production nodes is unknown until a/b triples are logged, so §4's
  grant-back bound uses remainder vals as the only available scale.
- Rule that would help: every precision refusal must log
  `(rep, depth, path, call site, deg a, D, min_abs_prec, min prec)` plus
  coefficient triples for the object refused — a FAIL line without node
  identity wastes the CAS slot, because neither repricing nor an
  accounting audit can be grounded on it. And any future invariant gate
  must state its scale (`abs_prec(rem)` vs `T` vs `N−guard`) next to the
  denominator `D` it will be applied at; thresholds priced on integral
  data silently misfire on denominator-laden Mumford data.
