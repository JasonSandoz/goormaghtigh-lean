# Halving verify fix spec — verify the half without Cantor doubling

Date: 2026-12-20. H2 swarm27 7/10. Scope: this file only. No Lean,
no git, no CAS/heavy run by author; nothing committed/pushed/
submitted. This is an exact patch spec for a later implementer slot,
not an implemented change and not a run authorisation. Sources:
`drafts/stoll_halving.py` (v6, line numbers below are v6),
`drafts/stoll_q_verifier.py`, `drafts/stoll_51_transcription.md`
§§2/4, `drafts/t11_conditioning_diagnosis.md` §4.1,
`drafts/halving_conditioning_survey.md` §§1–3.

**Verdict: replace all three Cantor-double verifications of a half
with a Stoll Prop. 5.1 hypothesis certificate `(u,v,w,r,s)` plus
explicit quotient witnesses, rechecked by polynomial multiplication
only — no `mumford_add(Q,Q)`, no gcd, no Cantor reduction, no
division by a non-monic leading coefficient in the verifier.
Residuals must be certified zero modulo `2^T` (`T=2e+10`) with
residual `abs_prec >= T`, which is stricter than the current
`_small_known` residual predicate. The Cantor double stays only as
a test/audit cross-check, never in prod acceptance or N pricing.
This deletes the measured amplifier (t11 rep16 depth-1
double−half = +2196 bits; rep32 depth-1 double censored
hidden loss ≥4194 at N=4200, GRH-conditional, no t11 cond2 claim)
but does not by itself price t11: the binding loss moves to
half / `Q+D0` / cert-witness precision and still needs a diag.**

## 1. What is wrong with the current verification

v6 verifies the same half by Cantor doubling three times:

1. `_halve_squarefree`, `stoll_halving.py:1724-1739`: candidate
   `Q=[w,r]` per `deg_w`, `mumford_double(Q)`, trust floor on the
   double, `approx_eq(P, thresh=T)`.
2. `halve`, `:1774-1780`: after squarefree recombination
   `Q=Q_sq+Q_sf`, doubles again.
3. `run_tree`, `:2529-2555`: doubles a third time, logs
   `NODE stage=double role=double_half`, sets
   `half_verified=True` (exported as `doubling_verified`).

`mumford_double` is generic `mumford_add(P,P)` (`:1144-1145`):
Euclid gcds `gcd(a,a)`, `gcd(a,2b)`, degree-`2g` composite, then
`_cantor_reduce` steps `a'=(g_t-b^2)/a` with monic normalisation
by tiny leading coefficients. Measured cost is the binding loss
on every completed curve (binding node always a double-back,
survey §3) and the censored failure at t11. The verification is
also epistemically weaker than it looks: it checks only
`double(Q) ≡ P (mod 2^T)` in Mumford coefficients — the very
coordinates whose conditioning is exploding — while the
construction already computed `(u,v,w,r,s)` satisfying the
hypotheses of a theorem (Stoll Prop. 5.1) whose conclusion is
exactly `2Q=P`. Rechecking the hypotheses is the cheaper and
better-conditioned acceptance test.

What this spec does **not** remove: `Q+D0` Cantor addition in
`run_tree` (construction of the next node, priced separately),
`Q_sq+Q_sf` addition when `a_sq ≠ 1`, squarefree gcd
(`_squarefree_decomp`), and `pp_gcd_ext` for `d_1=gcd(u,w)` /
`d_a=gcd(d_1,a)` inside construction. Those losses remain in
the N budget.

## 2. The certificate and why it implies `2Q=P`

Collapsed setting (transcription §4): `P=[a,b]` reduced,
`a` squarefree (after pre-reduction), `deg a = da ≤ g = t-1`,
`d=gcd(a,g_t)=1`, `c=4`. Construction already produces
`s,u,v,w,r` with `w` monic of minimal degree `deg_w ≤ g`,
`d_1=gcd(u,w)`, `d_a=gcd(d_1,a)`, `d_f=gcd(d_1,g_t)=1`
(degree: `deg d_1 ≤ g < e=deg g_t`, `g_t` irreducible over
`Q_2`), `w_1=w/d_1`, `u_1=u/d_1`, `v_1=v/d_1`, `Q=[w,r]`.

Exact-arithmetic implication is Stoll Prop. 5.1 verbatim
(transcription §2): if

```
s^2 ≡ (-4)^da · a        (mod g_t)
v   ≡ w·s                (mod g_t)          (5.1a)
v   ≡ u·b                (mod a)            (5.1b)
deg u < da/2,  deg v ≤ g + da/2,  deg w ≤ g,  w monic minimal   (5.2)
r·u_1 ≡ -v_1             (mod w_1·d_a),   r ≡ 0 (mod d_f=1)
```

then `Q=[w,r]` satisfies `2Q=P`. (5.3)
`u^2·g_t = v^2 - (-4)^da·a·w^2` is a consequence, checked anyway
as a sign/`c=4` tripwire. Sanity anchor for the sign conventions:
`φ=v-uW` has norm `v^2-u^2·g_t = (-4)^da·a·w^2`, vanishes at the
`P`-points by (5.1b) and at the conjugate `-Q`-points since
`v+u·r ≡ 0 (mod w)` follows from the `r` congruence
(`v+ur = d_1(v_1+u_1 r)`, divisible by `d_1·w_1·d_a = w·d_a`);
the implementer does not need this divisor argument — Prop. 5.1
is the cited theorem — but any sign flip in the patch that
breaks it must break a residual below, and §6 tests plant each
flip.

Two hypotheses are **not** re-derivable from the certificate
alone and remain trusted construction invariants, stated here so
nobody over-claims the verifier:

- **Minimality of `deg_w`**: the loop tries `deg_w=0..g` in
  order and returns the first success. The cert records
  `deg_w` and the count of smaller degrees rejected; the
  verifier asserts `deg_w ≤ g` and `w` monic, and trusts the
  loop order. (Optional audit mode, §6 test 12, re-runs the
  smaller-degree linear systems and confirms inconsistency;
  that is a linear solve, still no Cantor.)
- **`d_f=1`**: by the degree/irreducibility argument above;
  verifier asserts `deg d_1 < e` and records the argument in
  the cert `method` string. No gcd with `g_t` is computed.

Everything else — including that `d_1` really is `gcd(u,w)` and
`d_a` really is `gcd(d_1,a)` — is certified by Bézout witnesses
(§3, R7), so the verifier needs no gcd either.

## 3. Certificate format and residual list

New dataclass in `stoll_halving.py`, immediately before
`_halve_squarefree` (after `_crt_r`, `:1616-1631`):

```python
@dataclass(frozen=True)
class HalfCert:
    method: str            # "stoll51-cert-v1"
    deg_w: int
    smaller_deg_rejected: int
    u: Tuple[Padic, ...]; v: Tuple[Padic, ...]
    w: Tuple[Padic, ...]; r: Tuple[Padic, ...]   # r pre-reduction mod w
    s: Tuple[Padic, ...]
    d1: Tuple[Padic, ...]; d_a: Tuple[Padic, ...]
    w1: Tuple[Padic, ...]; u1: Tuple[Padic, ...]; v1: Tuple[Padic, ...]
    # quotient / Bezout witnesses (verifier multiplies, never divides)
    k_s: ...    # s^2 - (-4)^da a        = g_t * k_s
    k_ws: ...   # w*s - v               = g_t * k_ws
    k_a: ...    # v - u*b               = a * k_a
    k_w: ...    # v + u*r               = w * k_w
    k_r: ...    # r*u1 + v1             = w1*d_a * k_r
    k_P: ...    # g_t - b^2             = a * k_P
    k_Q: ...    # g_t - r_red^2         = w * k_Q
    t_q: ...    # r - Q.b               = w * t_q
    bez_d1: Tuple[...,...]  # alpha*u + beta*w = d1
    bez_da: Tuple[...,...]  # gamma*d1 + delta*a = d_a
    fac_a: ...  # a = d_a * fac_a
    residual_min_val: int   # filled by verifier, for NODE/export
    residual_min_abs_prec: int
```

Witnesses are computed in construction with the existing
`pp_div_exact` (monic divisors `a,w,w_1·d_a` — division by
leading coefficient exactly 1, no precision loss beyond tracked
`abs_prec`) except `k_s,k_ws`, whose divisor `g_t` has leading
coefficient 4: that division happens once, in construction,
never in the verifier. Its precision cost is bounded and must
be measured/logged (§6 test 10); if `k_s/k_ws` coefficients lose
more than a few bits, that loss enters the N budget as
`L_cert` — it is not allowed to silently eat the trust margin,
because R1/R2 residuals below will fail closed if it does.

Verifier `verify_half_cert(P, Q, cert) -> HalfCert` (returns
cert with residual fields filled; raises
`HalvingVerificationError` / `PrecisionExhaustedError`):

Residual predicate, new helper `_cert_small(c, ctx)`:
`c.abs_prec >= T and c.is_small(T)`. This is strictly stronger
than `_small_known` (`:1279-1284`, `is_small(min(T, abs_prec))`,
which accepts a residual known only to `abs_prec=6`). Every
residual coefficient must satisfy `_cert_small`. Precondition:
`ctx.zero_thresh >= T`, else refuse — `pp_trim` drops trailing
coefficients certified zero only at `zero_thresh` scale, and
the verifier pads trimmed residuals to expected length with
`Padic.zero(cap, zero_thresh)`; that padding is honest only
under the precondition. (All priced runs have
`N-guard >> T`; the check makes it explicit.)

Checks, in order, all via `pp_mul/pp_sub/pp_add/pp_scale` only:

- **R0 shape/trust**: same ctx; `assert_trustworthy(P)`,
  `assert_trustworthy(Q)`; `Q.deg_a == deg_w ≤ g`;
  `w` monic (leading coeff `approx_eq(1, T)`, `val=0`);
  `2·deg u < da` or `u` empty; `deg v ≤ g + da//2`;
  `deg s < e`; `deg d_1 < e`; `list(Q.a)` coeffwise
  `approx_eq(w, T)`.
- **R1** `s^2 - (-4)^da·a - g_t·k_s` residual `_cert_small`.
- **R2** `w·s - v - g_t·k_ws` residual.
- **R3** `v - u·b - a·k_a` residual.
- **R4** `v + u·r - w·k_w` residual. (Implied by R7+R8;
  kept — it is the `-Q` sign tripwire and costs one multiply.)
- **R5** (5.3): `u^2·g_t - v^2 + (-4)^da·a·w^2` residual.
- **R6** factorisations: `w-d_1·w_1`, `u-d_1·u_1`, `v-d_1·v_1`,
  `a-d_a·fac_a` residuals. (`u` empty ⇒ `u_1` empty, `d_1`
  monic `w` up to unit — construction `:1717-1718` already
  special-cases this; cert must record it, not crash.)
- **R7** Bézout: `alpha·u + beta·w - d_1` and
  `gamma·d_1 + delta·a - d_a` residuals. Together with R6
  this certifies `d_1=gcd(u,w)`, `d_a=gcd(d_1,a)` up to units;
  monic normalisation of `d_1,d_a` asserted in R0 style.
- **R8** `r·u_1 + v_1 - (w_1·d_a)·k_r` residual.
- **R9** invariants: `g_t - b^2 - a·k_P`,
  `g_t - Q.b^2 - w·k_Q`, `r - Q.b - w·t_q` residuals;
  `deg Q.b < deg_w` (or `Q.b` empty when `deg_w=0`).

No check on `min_abs_prec(u,v,s)` individually: they are
witnesses, and R1–R5 residual `abs_prec >= T` is the discipline
that matters (a perturbation of `u` at valuation `≥T` is
invisible mod `2^T`, exactly as it was to the old double check).
Log `min_abs_prec` of `u,v,s,k_s,k_ws` in the cert summary for
pricing.

Finite-precision honesty: neither the old check
(`double(Q)≡P mod 2^T`) nor this one is a rigorous interval
proof that the exact half was found; both are trust-floor
acceptance at the same epistemic level as the rest of the
driver (pairing consumed at `min_abs_prec ≥ T`). This spec
claims: exact-arithmetic equivalence via Prop. 5.1, strictly
stronger residual discipline, and removal of the amplifier.
It does not claim the cert proves `2Q=P` over `Q_2` from
approximate data, and export wording must not claim it either
(§5).

## 4. Exact driver patch (`drafts/stoll_halving.py`, v6 → v7)

1. **Header** (`:1-210`): replace "mandatory doubling
   verification" wording (`:10-11, :41-42, :140-141, :189-190`)
   with cert verification per this spec; `CODE_VERSION`
   (`:243-256`) → `v7 (halve verified by Stoll 5.1 hypothesis
   certificate, multiplication-only residuals mod 2^T, no
   Cantor double in acceptance; ...)`. Sha change ⇒ toy/calib
   rerun + repricing, per standing rule.
2. **`_halve_squarefree` → returns `(Q, cert)`**: capture
   `s` (`:1643`), Bézout coefficients from the two
   `pp_gcd_ext` calls (`:1717-1719`, currently discarded —
   keep them), quotients `w1,u1,v1` (`:1722-1724`). After
   `Q=Mumford.create(ctx,w,r)` (`:1725`), build witnesses
   `k_s,k_ws,k_a,k_w,k_r,k_P,k_Q,t_q,fac_a` via `pp_div_exact`
   (failure ⇒ candidate rejected, appended to `diagnostics`
   like other candidate failures, loop continues). Replace
   `:1724-1739` double block with
   `cert = verify_half_cert(P, Q, cert)`; on
   `HalvingError`, diagnostic + continue to next `deg_w`
   (same control flow as now). The existing (5.3) pre-check
   (`:1704-1713`, `_small_known`) may stay as a cheap filter
   but acceptance is R5's `_cert_small`; do not let the weaker
   predicate remain the only (5.3) gate. Final error message
   (`:1740-1746`): "no minimal monic w … produced a
   certificate-verified half", diagnostics unchanged in shape.
3. **`halve` → `halve_certified(P) -> (Q, cert_or_None)`**,
   `halve(P)` kept as wrapper returning `Q` only (API for
   existing callers/tests). Cases:
   - `deg_a=0`: `(identity, None)`, method `"identity"`.
   - `a_sf` trivial (`len(a_sf)≤1`, e.g. `2D_0`): `Q=Q_sq`,
     cert `None`, method `"squarefree-only"`; verification =
     reconstruction residual `a - a_sq^2·a_sf` upgraded to
     `_cert_small` (in `_squarefree_decomp`, `:1561-1567`,
     replace `_small_known` there too — it is now load-bearing
     acceptance, since the comment "final doubling
     verification catches a wrong decomposition" becomes false)
     + `Q_sq` invariant (Mumford.create) + `b ≡ Q_sq.b
     (mod a_sq)` residual.
   - general: `(Q_sf, cert)` from `_halve_squarefree`;
     `Q = Q_sf` if `a_sq` trivial else
     `mumford_add(Q_sq, Q_sf)` (construction, kept);
     `assert_trustworthy(Q)`; reconstruction residual as
     above; `b` congruence mod `a_sq` and mod `a_sf`.
     Delete `:1774-1780` double block. Justification cited in
     code: transcription §2 squarefree paragraph +
     `2Q_sf=P_sf` cert.
4. **`run_tree`** (`:2367-2575`): `halve_fn` contract changes
   to return `(half, cert)`; default `halve_certified`.
   Delete `:2529-2555` double block; instead:
   `assert_trustworthy(half)`, then if `cert is not None`:
   `verify_half_cert(half_input, half, cert)` (re-verification
   at tree level is multiplication-only and catches a wrong
   or mismatched half from any `halve_fn`); log
   `NODE stage=verify … role=half_cert deg_w=<d>
   residual_min_val=<v> residual_min_abs_prec=<p>
   method=<m>`; failure ⇒ `_fail_at_node(..., "verify", …)`.
   `stage=double` disappears from logs — grep consumers first
   (v6: only driver, verifier, `c13_q_verify.md` mention it;
   pricing sheets parse `loss_from_N` by stage and must be
   told the binding stage is now `halve`/`verify`/`pairing`).
5. **`NodeRecord`** (`:2346-2356`): rename
   `doubling_verified` → `half_verified`, add
   `half_verification: str` (method or `"root"`),
   `cert_residual_min_abs_prec: Optional[int]`. Tree state
   `half_verified` (`:2383`) already named correctly; thread
   method/residual through `st[...]` alongside it
   (`:2472,2477`).
6. **Export** (`_node_to_json :2602-2645`, header `:2807-2808`):
   node keys `half_verified`, `halfVerified`,
   `half_verification`, `cert_residual_min_abs_prec`;
   **do not** emit `doubling_verified: true` — no double was
   computed, and a true flag would be a false claim to the
   verifier. Emit `doubling_verified: false` explicitly or
   omit; §5 verifier patch accepts either. Header `halve`
   string → `"Stoll Prop 5.1 collapsed (5.1), minimal monic w,
   CRT r, hypothesis-certificate verified mod 2^T
   (stoll51-cert-v1, no Cantor double)"`.
7. **No skip flag, no audit flag in prod path.** Optional
   `--verify-double-audit` CLI flag is **rejected** in this
   spec: an audit double that can fail a prod run reintroduces
   the amplifier as a gate; audit comparison belongs in
   self-tests and in the one-off cross-validation run (§7),
   where disagreement is investigated, not auto-fatal to a
   priced slot. `mumford_double` itself stays (tests,
   calibration construction, `2D_0`/`2P_4` fixtures).

## 5. Verifier patch (`drafts/stoll_q_verifier.py`)

At `:820-828`: accept a non-root node iff
`doubling_verified is True` (legacy v6 exports, unchanged
meaning) **or** (`halfVerified`/`half_verified is True` and
`half_verification == "stoll51-cert-v1"` and
`cert_residual_min_abs_prec >= trust_floor` when present).
Reject if both routes absent/false, and reject
`doubling_verified is True` together with a cert method string
claiming no double (contradictory provenance). Error message
updated: "non-root node not half-verified (doubling or
stoll51-cert-v1)". The verifier still does not recompute
halving arithmetic (its `:42` independence note stands); it
checks the claim's shape, as before. Exporting the full cert
for independent residual recomputation is future work, not
this patch — flag it in the header `halve` string discussion,
do not half-export witnesses.

## 6. Tests (all light Python, in `run_self_tests`)

Existing tests to update: synthetic tree (`:3433-3462`,
`synthetic_halve` returns `(P4_50, real_cert)` where
`real_cert = halve_certified(two_P4)[1]`; wrong-half case
returns `(D0_50, real_cert)` and must still raise
`HalvingVerificationError`, now at `stage=verify`), node-log
test (`:3860-3900`, `stage=double` → `stage=verify`,
`FAIL stage=verify`), export synthetic (new keys, no
`doubling_verified: true`), halve-real (`:3591-3645`, keep the
test-only `mumford_double(Q_h).approx_eq(S_h)` cross-check —
that is exactly where the double belongs).

New test `halve-cert-verify-no-cantor-double`:

1. Accept: t=7 N=90 and t=3 N=60 calibration halves
   (`i(P_4)+D_0`), `halve(2P_4)`, `halve(2D_0)`
   (squarefree-only), identity. Assert residual fields
   `residual_min_val ≥ T`, `residual_min_abs_prec ≥ T`.
2. **No-double proof**: monkeypatch-count `mumford_double`
   (module global) around `halve_certified` + a synthetic
   `run_tree`; assert count `== 0`. This is the regression
   test for the whole patch.
3. Mutations, each must raise `HalvingVerificationError`:
   flip one `r` coefficient digit at valuation `<T`;
   flip one `w` coefficient; `u → -u` alone; `v → -v` alone;
   `s → -s` alone; cert of `P` presented against a different
   input `P'`; cert presented with `Q` replaced by `Q+D_0`;
   `k_s` recomputed with `c=1` factor `(-1)^da` in place of
   `(-4)^da` (the historical transcription error must fail
   R1/R5, not pass).
4. Accept-under-symmetry: `(s,u,v) → (-s,-u,-v)` with same
   `w,r` must still verify (sign of `s` flips `(u,v)`, `Q`
   unchanged — transcription §4).
5. Precision fabrication: truncate one residual-bearing
   witness coefficient to `abs_prec = T-1` (via
   `truncate_abs`) ⇒ refuse, even though `_small_known`
   would have accepted. Planted directly on `k_a`.
6. Non-monic / degree plants: `w` scaled by 2; `deg_w = g+1`
   cert; `deg u` violating (5.2). Each refused at R0.
7. `u=0` path: construct or fixture a case with `u` empty if
   reachable at t=3; if not reachable, unit-test
   `verify_half_cert` R6/R7 handling with synthetic polys and
   say so in the test name (no curve claim).
8. Cross-check vs double (test only): for every accept case
   in (1), `mumford_double(Q).approx_eq(P, thresh=T)` —
   cert acceptance and double acceptance agree where both
   are computable.
9. Wrong-half tree: §6 preamble case, `FAIL stage=verify`
   carries node fields.
10. Witness-loss measurement: print/assert
    `min_abs_prec(k_s), min_abs_prec(k_ws)` at t=7/3;
    assert loss vs `min_abs_prec(s)` is `< T` (expected
    single-digit bits from division by 4; record actual in
    test output for pricing `L_cert`).
11. Export/verifier: synthetic export with cert flags passes
    updated verifier logic; same export with
    `half_verified=false`, and with contradictory
    `doubling_verified=true` + cert method, both rejected.
12. Audit-mode minimality (optional, labelled): re-run
    smaller-`deg_w` systems for the t=7 calibration half,
    confirm each inconsistent at `≥T` residual valuation.
    Not in prod path.

Self-test count and names updated; `--self-test` must pass
before any toy/calib rerun is scheduled.

## 7. Rollout gates and pricing consequences

In order, each main-scheduled (one heavy CAS at a time;
nothing here authorises a run):

1. Implement §4+§5, self-tests §6 pass.
2. Toy batch + calibration rerun at existing priced N for one
   completed curve (t6 or t8, unconditional): sha changed,
   standing rule. Compare `Y`, tree shape, pairing vectors
   against v6 export — must be identical; node losses will
   differ (no `double` stage) and that is expected.
3. Cross-validation diag on that curve: cert acceptance at
   every node where v6 double acceptance held. Any
   disagreement stops the rollout (fail-closed; investigate
   as a possible transcription/sign bug the double used to
   catch — §2 residual-trust list is where to look first).
4. Only then reprice: `N ≥ T + max(L_half, L_Q+D0, L_pairing,
   L_cert)` from a fresh diag; double-back loss columns in
   existing pricing sheets are void for v7 and must not be
   carried over. t11 in particular gets **no** N from this
   spec: its rep32 depth-1 half loss is unmeasured (candidate
   never logged before the double failed), so t11 still needs
   an overshoot diag under v7, priced by main/Jason as a
   machine-commitment decision. GRH-conditional label travels
   with every t11 number.
5. Docs fold-in (STATUS/plan/README/OBLIGATIONS/agents.md,
   pricing sheets, `c13_q_verify.md`) in the integration slot,
   per standing rules — not in the driver patch slot.

## Friction footer

- Slowed: the acceptance semantics are spread across three
  double sites, the export flag, and the verifier, so a
  one-line "skip the double" patch would have left a false
  `doubling_verified: true` claim and a tree-level synthetic
  wrong-half test with nothing catching it; the spec had to
  move verification into a cert the tree rechecks instead.
- Guessed: that `k_s/k_ws` witness division by `g_t`
  (leading coeff 4) costs only single-digit bits — unmeasured
  until §6 test 10 runs; that cert residuals at prod N clear
  `abs_prec ≥ T` on curves priced for the double (they should,
  since double loss ≥ half loss everywhere on record, but
  `u/v` witness precision has never been logged); t11 half
  loss remains a guess by analogy, explicitly not priced here.
- Rule: any future acceptance check that is more expensive
  than the construction it verifies must justify itself
  against a hypothesis-certificate check first — when
  verification loss exceeds construction loss at any completed
  node (here +2196 vs +377 at t11 rep16), the verifier, not
  N, is the first thing to fix; and a verification flag in an
  export must name the method actually run, never the method
  it replaced.
