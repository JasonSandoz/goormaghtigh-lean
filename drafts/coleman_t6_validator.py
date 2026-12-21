#!/usr/bin/env python3
"""Coleman gate validator: Branch A t=6, p=5 (port of the t8 p3
validator, drafts/coleman_t8_p3_validator.py).

Scope (drafts/coleman_branchA_next.md §0-§3,
drafts/coleman_alt_prime_3divt.md §1-§2,
drafts/branchA_t6_pipeline.md §6):
  t=6, genus g=5, kerDim=3 = thr t-3 (ZERO SLACK),
  UNCONDITIONAL (bnfcertify=1; Selmer RESULT kerDim=3 in
  drafts/pari_20261219_t6_selmer_fast2.log, certify in
  drafts/pari_20261219_t6_certify.log).
  p=3 is BAD reduction here (3 | t, deg gcd(g,g') mod 3 = 10),
  so the Coleman prime is p=5 (good reduction). #C6(F5)=4
  including inf; 3 affine disks, ALL of which must be gated
  (Branch A slice y = 0 mod 12 gives no mod-5 restriction):
    known pair  (y,W) = (0,1), (0,-1)   [desk (0,0),(0,-1)],
    ramified    (y,W) = (1,0) mod 5     [desk (1,2)].
  ONE named row must gate all three disks simultaneously
  (intersection inside the D0 kernel; per-disk existence
  separately proves nothing -- branchA_next.md §3).

Model pins (state these in every export):
  g_t(y) = 4*R_{2t}(y) - 3,  R_{2t} = sum_{i<2t} y^i,
  W = 2x+1, W^2 = g_6(y) (degree 11), basis
  omega_j = y^j dy/W, j<g=5, row alpha = sum_j alpha_j omega_j,
  A(y) = sum_j alpha_j y^j. Known points (y,W)=(0,1),(0,-1),inf
  (recheck this list on import; no extra known point is
  assumed anywhere below).
  Known disks: y is a local parameter, v5(y) >= 1 on the disk,
  F_alpha(y) = sum_{e>=1} c_e y^e with
      c_e = (1/e) * sum_{j<e} alpha_j a_{e-1-j},
      1/W = sum_i a_i y^i,  a_i in Z (exact, below),
  F(D0)=0. The W -> -W disk flips every c_e sign; valuations
  identical, so one computation gates both known disks.
  Ramified disk: centre P* = (r,0) in C(Q5), where r in Z5,
  r = 1 mod 5, g_6(r) = 0 (Hensel root; NOT y=1: g_6(1)=45).
  Local parameter u = W, v5(u) >= 1 on the disk, y(u) even in
  u, and with c0 := F_alpha(P*) (basepoint D0, so
  c0 = int_{(0,0)}^{P*} alpha for a D0-kernel row),
      F_alpha = c0 + sum_{odd e>=1} d_e u^e,
      d_{2k+1} = h_k/(2k+1),
      sum_k h_k u^{2k} = 2*A(y(u))/g_6'(y(u)) in Z5[[u^2]]
  (dy/W = 2 dW/g'(y); g'(r) = 4 mod 5 is a unit, A integral,
  y(u) in Z5[[u^2]], so h_k in Z5 and v5(d_e) >= -v5(e)).
  d_e valuations are recomputed here from alpha via Hensel r
  mod 5^Kc + exact series arithmetic mod 5^Kc -- never taken
  from Sage/GP booleans. c0 is the one genuinely exported
  Coleman number on this disk; it is NOT recomputed here.

CORRECTED GATE (never j0). The j0-only criterion
(j0 = min{j : alpha_j not 0 mod p}) is refuted in general
(drafts/user_thm1_p0_audit.md §3 at p=3; p=5 analogues in the
self-test: alpha=[5,1,0,0,0] has j0=1 and alpha=[0,5,1,0,0]
has j0=2, yet both exhibit a tied Newton minimum at m=1).
This validator REJECTS any export carrying a j0 gate key, and
certifies only, for the single named row, BOTH of:
  known pair: (a) alpha_0 a 5-adic unit (clean sufficient
      case), or (b) finite Newton-polygon unique-minimum
      check: for every m = v5(y) >= 1, min_e (v5(c_e) + e*m)
      is attained at exactly one e, tail v5(c_e) >= -v5(e)
      for integral alpha;
  ramified:   (a) c0 a 5-adic unit, or (b) the same unique-
      minimum check over e in {0} u {odd e>=1} with terms
      c0, d_e and tail v5(d_e) >= -v5(e), m = v5(u) >= 1.
Then F_alpha != 0 at every disk point except the known
centres themselves (and, in the exact c0=0 polygon subcase,
except P* itself, which is not a rational point: W=0 forces
g_6(y)=0, impossible for the endgame slice; the exporter
must still state P* notin C(Q) explicitly if that subcase
is ever used).

Verdict semantics (never conflate):
  PASS_*                gate certified as above.
  NOT_CERTIFIED_TIE     an exact tied minimum is exhibited
                        at some m>=1: the Newton route does
                        not certify this row. This does NOT
                        prove a second zero exists (residue
                        polynomial may have no F5 root);
                        route to other rows / subdisk mod 25
                        / Route B, do not report as closure
                        failure of the curve.
  UNCERTIFIED_PRECISION truncated (mod 5^K) data cannot
                        decide: raise prec or export exact
                        lifts. In particular an uncertified
                        smallest-e term (c1 on known disks,
                        c0 on ramified) eventually competes
                        as m -> infinity, so e.g. c0 = 0 mod
                        5^K never certifies the ramified disk
                        by itself, however large K is.
  REJECT_NONPRIMITIVE   alpha = 0 mod 5: rescale/re-export
                        (normalisation contract, not a claim
                        that the scaled row has extra zeros).

Precision soundness. Mode "mod" (alpha_j, c0 known mod 5^K):
c_e is known mod 5^{K-v5(e)}, d_e mod 5^{K-v5(e)}; a valuation
is certified exact iff the representative valuation is below
that cap, else only the cap lower bound is used. Mode
"exact" (alpha_j, c0 exact integers): c_e exact; d_e still
only certified via the internal Hensel/series computation
mod 5^30, exact iff v5(d_e) < 30 - v5(e). Alpha_0-unit and
c0-unit need only K>=1.

What this validator does NOT do: it does not produce Coleman
data and does not prove annihilator membership. A gate pass
on a D0-kernel row is Stage-1 (necessary-not-sufficient)
until Stoll cond2 halving / finite-index log matrix promotes
the row to true Ann (drafts/coleman_true_ann_plan.md §1-§2).
kerDim=3 is the Selmer kernel dimension; it is NOT asserted
to equal the D0-kernel dimension, whose row count is
reported as-is. See OWED_DATA / `--owed` for every unknown.

Completeness levels (never conflate): a bare named row + c0
passing both gates is GATE_ONLY. FULL_STAGE1_EXPORT
additionally requires the contract fields -- D0 log row
(length 2g=10, standard dot product in the stated basis
order; scaling exponent s>=0 means exported_row =
5^s * true_row), full and holomorphic kernel bases with
hol = full[:5] mod 5^prec, per-basis-row c0 values,
D0-orthogonality of full kernel rows mod 5^prec, combo
coefficients reproducing the named row and its c0, guard-prec
row/c0 unchanged mod 5^K, unit basis factor, Selmer
provenance (kerDim=3, thr=3, unconditional + certify log).
Even a full export is Stage-1 until membership promotion.

Light exact Python only (fractions/integers). No Lean, no
git, no heavy CAS. Usage:
  python3 coleman_t6_validator.py --self-test
  python3 coleman_t6_validator.py --example   # export shape
  python3 coleman_t6_validator.py --owed      # unknowns owed
  python3 coleman_t6_validator.py export.json # gate + completeness
  python3 coleman_t6_validator.py --strict export.json
Exit 0 = PASS (both gates certified; under --strict also
complete Stage-1 export), 1 = FAIL/REJECT/INCOMPLETE-strict.
"""

import json
import sys
from fractions import Fraction

T, P, G = 6, 5, 5          # genus g = t-1; p=5 (p=3 bad, 3|t)
KERDIM, THR = 3, 3         # Selmer kerDim = threshold t-3, zero slack
PROVENANCE = ("unconditional (bnfcertify=1); kerDim=3 = thr=3 "
              "zero slack")
EXACT_D_PREC = 30          # internal Hensel/series prec, exact mode
M_AUDIT_CAP = 5000         # finite Newton audit cap (see below)


# ---------------------------------------------------------------- series
def g_coeffs(t=T):
    """g_t(y) = 4*sum_{i<2t} y^i - 3, coefficients low->high."""
    c = [4] * (2 * t)
    c[0] -= 3
    return c  # [1,4,4,...,4], degree 2t-1 = 11 = 2g+1


def _poly_eval(coeffs, x):
    out = 0
    for c in reversed(coeffs):
        out = out * x + c
    return out


def _deriv(coeffs):
    return [i * c for i, c in enumerate(coeffs)][1:]


def inv_W_series(n, t=T):
    """Exact a_0..a_{n-1} with 1/W = sum a_i y^i, W^2 = g_t(y),
    W(0)=+1. a_i in Z; computed over Q, integrality asserted.
    (Known P0- disk: W -> -W flips every a_i sign; c_e -> -c_e,
    valuations identical, so one computation gates both.)"""
    g = g_coeffs(t)
    w = [Fraction(1)]
    for n_ in range(1, n):
        gn = g[n_] if n_ < len(g) else 0
        s = sum(w[i] * w[n_ - i] for i in range(1, n_))
        w.append((Fraction(gn) - s) / 2)
    a = [Fraction(1)]
    for n_ in range(1, n):
        a.append(-sum(w[i] * a[n_ - i] for i in range(1, n_ + 1)))
    assert all(x.denominator == 1 for x in a), "a_i not integral"
    return [int(x) for x in a]


def vp(n, p=P):
    """v_p of nonzero int/Fraction; None for 0 (= +infinity)."""
    if n == 0:
        return None
    if isinstance(n, Fraction):
        return vp(n.numerator, p) - vp(n.denominator, p)
    n = abs(n)
    v = 0
    while n % p == 0:
        n //= p
        v += 1
    return v


def disk_checksum(t=T, p=P):
    """#C_t(F_p) affine by enumeration + residue disk table,
    coordinates (y,W)."""
    g = g_coeffs(t)
    disks = []
    for y in range(p):
        gy = sum(c * y**i for i, c in enumerate(g)) % p
        for w in range(p):
            if w * w % p == gy:
                disks.append({"y_mod_p": y, "W_mod_p": w,
                              "ramified": w == 0,
                              "known": y == 0 and w in (1, p - 1)})
    return disks


# ---------------------------------------------------------------- Newton
# A term is (e, v, lb): v = certified exact valuation or None;
# lb = certified lower bound or None. (e, None, None) is an
# exact zero; (e, None, lb) is uncertified with v >= lb.
def newton_unique_min(terms, E, label):
    """Unique-minimum audit for m>=1 over `terms` (e<=E) plus
    tail e>E with v(term_e) >= -v5(e) >= -e/5, i.e. term value
    >= e*(m-1/5) >= (E+1)*(m-1/5). Returns verdict dict."""
    exact = [(e, v) for e, v, _lb in terms if v is not None]
    if not exact:
        return {"verdict": "UNCERTIFIED_PRECISION", "disk": label,
                "reason": "no term with certified exact finite "
                          "valuation; raise prec / exact lifts"}
    e_star, v_star = min(exact)  # smallest e among exact finite
    for e, v, lb in terms:
        if e < e_star and not (v is None and lb is None):
            return {"verdict": "UNCERTIFIED_PRECISION", "disk": label,
                    "reason": f"e={e} term valuation uncertified "
                              f"(>= {lb}) with e below first exact "
                              f"e*={e_star}: it eventually competes "
                              "as m grows; raise prec / exact value"}
    # Beyond M, e_star strictly beats every competitor lower
    # bound and the tail (differences increase in m).
    M = 1
    for e, _v, lb in terms:
        if e > e_star and lb is not None:
            M = max(M, (v_star - lb) // (e - e_star) + 1)
    # tail: need (E+1)*(m-1/5) > v_star + e_star*m
    num = Fraction(E + 1, 5) + v_star
    den = (E + 1) - e_star
    M = max(M, int(num // den) + 1)
    if M > M_AUDIT_CAP:
        return {"verdict": "UNCERTIFIED_PRECISION", "disk": label,
                "reason": f"Newton audit would need m up to {M} "
                          f"> cap {M_AUDIT_CAP} (huge leading "
                          "valuation?); rescale row / audit "
                          "analytically, do not report as FAIL"}
    winners = {}
    for m in range(1, M + 1):
        vals = [(v + e * m, e) for e, v in exact]
        vmin = min(v for v, _e in vals)
        win = [e for v, e in vals if v == vmin]
        tail_lb = Fraction(E + 1) * (m - Fraction(1, 5))
        lbs = [(lb + e * m, e) for e, v, lb in terms
               if lb is not None and not (v is not None
                                          and v + e * m == vmin)]
        if len(win) >= 2 and all(x >= vmin for x, _e in lbs) \
                and tail_lb >= vmin:
            return {"verdict": "NOT_CERTIFIED_TIE", "disk": label,
                    "first_tie": {"m": m, "e": win, "value": vmin},
                    "reason": f"m={m}: exact tied minimum "
                              f"{vmin} at e={win}; Newton route "
                              "does not certify this row (tie "
                              "alone does not prove a zero); "
                              "route: other kernel combinations, "
                              "subdisk mod 25, Route B"}
        if len(win) != 1 or any(x <= vmin for x, _e in lbs) \
                or not tail_lb > vmin:
            bad = [e for x, e in lbs if x <= vmin]
            return {"verdict": "UNCERTIFIED_PRECISION",
                    "disk": label,
                    "reason": f"m={m}: lower bound(s) at e={bad} "
                              f"or tail ({tail_lb}) do not "
                              f"exclude tie/beat of exact min "
                              f"{vmin} at e={win}; raise prec/E"}
        winners[m] = win[0]
    return {"verdict": "PASS_POLYGON", "disk": label,
            "winner_e_first_exact": e_star, "v_star": v_star,
            "winners_by_m": {str(m): winners[m]
                             for m in sorted(winners)[:12]},
            "m_checked": f"1..{M} (+monotonicity/tail beyond)"}


def c_coeffs(alpha, E, a):
    """c_e = (1/e) sum_{j<e} alpha_j a_{e-1-j}, e=1..E, exact."""
    return [Fraction(sum(alpha[j] * a[e - 1 - j]
                         for j in range(min(e, len(alpha)))), e)
            for e in range(1, E + 1)]


def _check_row(alpha, mode, K):
    assert len(alpha) == G, f"row length {len(alpha)} != g={G}"
    assert all(isinstance(x, int) and not isinstance(x, bool)
               for x in alpha), "alpha not integral reps"
    assert mode in ("exact", "mod"), "mode exact|mod"
    if mode == "mod":
        assert isinstance(K, int) and K >= 1, "mod mode needs K>=1"


def gate_known(alpha, mode="exact", K=None, E=80):
    """Corrected gate on the known pair (y=0 mod 5, W=+-1)."""
    _check_row(alpha, mode, K)
    if all(x % P == 0 for x in alpha):
        return {"verdict": "REJECT_NONPRIMITIVE", "disk": "known_pair",
                "reason": "alpha = 0 mod 5; rescale / re-export"}
    res = {"disk": "known_pair", "alpha0_mod5": alpha[0] % P,
           "mode": mode, "K": K}
    if alpha[0] % P != 0:
        # c_1 = alpha_0 unit; e>=2: e*m - v5(e) > m for m>=1.
        res.update(verdict="PASS_ALPHA0_UNIT", winner_e=1)
        return res
    a = inv_W_series(E + 1)
    terms = []
    for e, c in enumerate(c_coeffs(alpha, E, a), start=1):
        v = vp(c)
        if mode == "exact":
            terms.append((e, v, v))
        else:
            cap = K - vp(e)      # c_e known mod 5^cap
            if v is not None and v < cap:
                terms.append((e, v, v))
            else:
                terms.append((e, None,
                              cap if v is None else min(v, cap)))
    res.update(newton_unique_min(terms, E, "known_pair"))
    res["c_valuations"] = [t[1] for t in terms[:12]]
    return res


# ------------------------------------------------------- ramified disk
def hensel_r(Kc):
    """r mod 5^Kc with g_6(r)=0, r=1 mod 5 (Newton; g'(1)=264)."""
    mod = P ** Kc
    g, gp = g_coeffs(), _deriv(g_coeffs())
    r = 1
    for _ in range(Kc + 2):
        r = (r - _poly_eval(g, r)
             * pow(_poly_eval(gp, r) % mod, -1, mod)) % mod
    assert _poly_eval(g, r) % mod == 0 and r % P == 1
    return r


def _series_mul(a, b, N, mod):
    out = [0] * (N + 1)
    for i, x in enumerate(a[:N + 1]):
        if x:
            for j in range(N + 1 - i):
                out[i + j] = (out[i + j] + x * b[j]) % mod
    return out


def _series_eval(coeffs, Y, N, mod):
    out = [0] * (N + 1)
    for c in reversed(coeffs):
        out = _series_mul(out, Y, N, mod)
        out[0] = (out[0] + c) % mod
    return out


def ramified_series(alpha, Kc, E=80):
    """H(s)=2*A(y(s))/g'(y(s)) mod (5^Kc, s^{N+1}), s=u^2,
    y(s) the Hensel branch g(y)=s, y(0)=r. Returns (r, H, Y).
    Alpha is reduced mod 5^Kc (exact or mod-K reps alike)."""
    mod = P ** Kc
    N = E // 2
    g, gp = g_coeffs(), _deriv(g_coeffs())
    r = hensel_r(Kc)
    Y = [r] + [0] * N
    inv_gp_r = pow(_poly_eval(gp, r) % mod, -1, mod)
    for k in range(1, N + 1):
        coeff = _series_eval(g, Y, N, mod)[k]
        Y[k] = ((1 if k == 1 else 0) - coeff) * inv_gp_r % mod
    assert _series_eval(g, Y, N, mod) == [0, 1] + [0] * (N - 1)
    A_Y = _series_eval([x % mod for x in alpha], Y, N, mod)
    gp_Y = _series_eval(gp, Y, N, mod)
    # series inverse of gp_Y (constant term a unit)
    inv = [0] * (N + 1)
    inv[0] = pow(gp_Y[0], -1, mod)
    for k in range(1, N + 1):
        inv[k] = (-sum(gp_Y[i] * inv[k - i]
                       for i in range(1, k + 1)) * inv[0]) % mod
    H = [2 * x % mod for x in _series_mul(A_Y, inv, N, mod)]
    assert _series_mul(H, gp_Y, N, mod) == \
        [2 * x % mod for x in A_Y]
    return r, H, Y


def gate_ramified(alpha, c0, mode="exact", K=None, E=80):
    """Corrected gate on the ramified disk (y=1, W=0 mod 5;
    centre P*=(r,0), u=W). c0 = F_alpha(P*), D0 basepoint."""
    _check_row(alpha, mode, K)
    assert isinstance(c0, (int, Fraction)) \
        and not isinstance(c0, bool), "c0 must be int/Fraction rep"
    if all(x % P == 0 for x in alpha):
        return {"verdict": "REJECT_NONPRIMITIVE", "disk": "ramified_y1",
                "reason": "alpha = 0 mod 5; rescale / re-export"}
    Kc = K if mode == "mod" else EXACT_D_PREC
    r, H, _Y = ramified_series(alpha, Kc, E)
    res = {"disk": "ramified_y1", "mode": mode, "K": K,
           "centre_r_mod5": r % P,
           "d1_mod5": (H[0] % P),  # d_1 = h_0 = 2A(r)/g'(r) = 3A(1) mod 5
           "A1_mod5": sum(alpha) % P}
    assert res["d1_mod5"] == 3 * res["A1_mod5"] % P
    if mode == "exact":
        v0 = vp(c0)
        c0_term = (0, v0, v0)
    else:
        v0 = vp(c0)
        c0_term = (0, v0, v0) if (v0 is not None and v0 < K) \
            else (0, None, K)
    res["c0_valuation"] = c0_term[1]
    if c0_term[1] == 0:
        # tail e>=1 odd: e*m - v5(e) >= 1 > 0 for m>=1.
        res.update(verdict="PASS_C0_UNIT", winner_e=0)
        return res
    terms = [c0_term]
    for k in range(0, E // 2):
        e = 2 * k + 1
        if e > E:
            break
        vh = vp(H[k]) if H[k] % (P ** Kc) != 0 else None
        if vh is not None and vh < Kc:
            terms.append((e, vh - vp(e), vh - vp(e)))
        else:
            terms.append((e, None, Kc - vp(e)))
    res.update(newton_unique_min(terms, E, "ramified_y1"))
    res["d_valuations"] = {str(e): v for e, v, _lb in terms[1:7]}
    return res


def gate_row(alpha, c0, mode="exact", K=None, E=80):
    """ONE row, ALL disks: known pair AND ramified must pass."""
    known = gate_known(alpha, mode, K, E)
    ram = gate_ramified(alpha, c0, mode, K, E)
    if known["verdict"].startswith("PASS") \
            and ram["verdict"].startswith("PASS"):
        verdict = "PASS_ALL_DISKS"
    elif "REJECT_NONPRIMITIVE" in (known["verdict"], ram["verdict"]):
        verdict = "REJECT_NONPRIMITIVE"
    elif "NOT_CERTIFIED_TIE" in (known["verdict"], ram["verdict"]):
        verdict = "NOT_CERTIFIED_TIE"
    else:
        verdict = "UNCERTIFIED_PRECISION"
    return {"verdict": verdict, "known_pair": known,
            "ramified_y1": ram}


def intersection_search(basis_rows, c0_basis_mod5):
    """F5 combination of D0-kernel basis rows with alpha_0 and
    c0 both units (normalised =1): the clean-gate intersection.
    c0 is linear in alpha, so per-basis-row c0 values mod 5
    determine it. Failure here does not exclude polygon rows;
    it routes to polygon search / subdisk / more rows."""
    d = len(basis_rows)
    assert len(c0_basis_mod5) == d
    # Solve M coeffs = [1,1] over F5, M rows = functionals.
    M = [[basis_rows[i][0] % P for i in range(d)] + [1],
         [c0_basis_mod5[i] % P for i in range(d)] + [1]]
    piv, row = [], 0
    for col in range(d):
        sel = next((i for i in range(row, 2) if M[i][col] % P), None)
        if sel is None:
            continue
        M[row], M[sel] = M[sel], M[row]
        inv = pow(M[row][col], -1, P)
        M[row] = [x * inv % P for x in M[row]]
        for i in range(2):
            if i != row and M[i][col] % P:
                f = M[i][col]
                M[i] = [(x - f * y) % P for x, y in zip(M[i], M[row])]
        piv.append(col)
        row += 1
        if row == 2:
            break
    for i in range(2):
        if all(M[i][c] % P == 0 for c in range(d)) and M[i][d] % P:
            return {"found": False,
                    "alpha0_functional_zero":
                        all(r[0] % P == 0 for r in basis_rows),
                    "c0_functional_zero":
                        all(c % P == 0 for c in c0_basis_mod5),
                    "reason": "no F5 combination has alpha_0 and "
                              "c0 both units (functionals vanish "
                              "or are proportional with wrong "
                              "ratio); polygon rows / subdisk "
                              "mod 25 / more rows remain"}
    coeffs = [0] * d
    for i, col in enumerate(piv):
        coeffs[col] = M[i][d] % P
    row_mod5 = [sum(coeffs[i] * basis_rows[i][j]
                    for i in range(d)) % P for j in range(G)]
    c0_mod5 = sum(coeffs[i] * c0_basis_mod5[i] for i in range(d)) % P
    assert row_mod5[0] == 1 and c0_mod5 == 1
    return {"found": True, "coeffs_mod5": coeffs,
            "row_mod5": row_mod5, "c0_mod5": c0_mod5}


# ---------------------------------------------------------------- export
EXAMPLE_EXPORT = {
    "schema": "coleman_branchA_t6_p5/v1",
    "t": 6, "p": 5, "genus": 5,
    "model": "W^2 = g_6(y) = 4*R_12(y)-3, W=2x+1",
    "basis": "omega_j = y^j dy/W, j=0..4 (holomorphic truncation)",
    "basis_factor": "<Sage conversion factor, a 5-adic unit "
                    "(Sage basis half ours: factor 2); record anyway>",
    "known_points_yW": [[0, 1], [0, -1], "inf"],
    "disks": "<disk_checksum() output; #C6(F5) affine=3, all gated: "
             "known (0,+-1) + ramified (1,0)>",
    "prec": 10, "guard_prec": "<rerun prec; gate row + c0 unchanged>",
    "sage_version": "<version>",
    "selmer": {"kerDim": 3, "threshold": 3, "provenance": PROVENANCE,
               "log_pointer": "drafts/pari_20261219_t6_selmer_fast2.log",
               "certify_log_pointer":
                   "drafts/pari_20261219_t6_certify.log"},
    "D0_log_row_mod": "<length-2g=10 integer reps mod 5^prec>",
    "D0_log_scaling_exponent": "<int s>=0: exported = 5^s * true row; "
                               "kernel orthogonality is the standard "
                               "dot product in the stated basis order>",
    "kernel_basis_hol_mod": "<rows length g=5, reps mod 5^prec; "
                            "must equal full rows truncated [:5]>",
    "kernel_basis_full_mod": "<rows length 2g=10, D0-orthogonal "
                              "mod 5^prec; row count reported, not "
                              "assumed = kerDim=3>",
    "kernel_basis_c0_mod": "<c0 = int_{D0}^{P*} per hol basis row, "
                            "reps mod 5^prec, aligned with "
                            "kernel_basis_hol_mod>",
    "named_gate_row": {"alpha_hol": "<length-5 integer reps>",
                       "alpha_full": "<length-10 reps; [:5] = alpha_hol "
                                     "mod 5^K, stop on disagreement>",
                       "alpha_hol_guard": "<guard-prec reps; unchanged "
                                          "mod 5^K, same gate verdict>",
                       "c0": "<int rep mod 5^K: F_alpha(P*), "
                             "P*=(r,0), r=1 mod 5 root of g_6, "
                             "basepoint D0=(0,0); state if Sage "
                             "integral used another basepoint>",
                       "c0_guard": "<guard-prec rep; unchanged mod 5^K>",
                       "mode": "mod", "K": 10,
                       "combo_coeffs": "<exact ints if combination of "
                                       "hol basis; checked mod 5^K "
                                       "for row and c0>",
                       "combo_coeffs_mod5": "<alternative: checked "
                                            "mod 5 only>"},
    "membership": "Stage-1 D0-only until cond2/Route-B promotion; "
                  "gate pass is necessary-not-sufficient",
    # FORBIDDEN: any "j0" gate field. Validator rejects it.
}

OWED_DATA = """\
REAL COLEMAN DATA STILL OWED for t=6 (nothing below exists yet;
this validator certifies gates on exported rows, it creates none):
1. Sage D0 Coleman log export at p=5, prec 10 + guard rerun,
   scaled monic model, variable 'x', basis length 2g=10,
   differential conversion factor recorded (Sage basis half
   ours, factor 2, a 5-adic unit), K(p)**int(...) never float
   p**negative; one long-lived process per (t,p,prec). Export
   D0 log row + scaling exponent s>=0 (exported = 5^s * true
   row; orthogonality = standard dot in stated basis order --
   transform first if Sage uses a pairing) and kernel basis
   (full 2g and holomorphic g truncation, hol = full[:5] mod
   5^prec; D0-kernel row count reported, not assumed =
   Selmer kerDim=3). Validate with --strict: bare gate pass
   = GATE_ONLY.
2. Ramified-disk c0 values: c0 = int_{D0}^{P*} alpha for each
   kernel basis row and the named row, P*=(r,0), r the Hensel
   root of g_6 with r=1 mod 5 (NOT y=1, g_6(1)=45), via Sage
   coleman_integral; basepoint convention stated (D0=(0,0);
   F(D0)=0 for D0-kernel rows is what identifies this with
   F_alpha(P*) for F vanishing at rational points). Guard-prec
   c0 unchanged mod 5^K. This file recomputes d_e valuations
   from alpha itself, but c0 cannot be recomputed here.
3. ONE named primitive gate row gating ALL THREE disks
   (known pair alpha_0-unit or c_e polygon; ramified c0-unit
   or c0/d_e polygon), combination coefficients reproducing
   row and c0, reps mod 5^K with K=prec stated. Intersection
   check first: alpha_0 and c0 functionals on the D0 kernel
   mod 5 (intersection_search); if the clean intersection is
   empty, polygon rows, then subdisk mod 25, then more rows
   (Stoll/parity) / Route B -- per coleman_branchA_next.md
   §3. No backup Coleman prime at t=6 (#C(F7)=13, #C(F11)=12
   rejected); do not silently switch prime. Log failing disk
   + row-space dimension as evidence.
4. Provenance block: kerDim=3/thr=3 ZERO SLACK, unconditional
   (bnfcertify=1), Selmer + certify log pointers, Sage
   version/prec. Known-points list (0,0),(0,-1),inf rechecked
   on import -- any extra known point changes gate types.
5. Membership promotion (separate, long pole): Stoll cond2
   halving at p=2 or finite-index log matrix, turning the
   Stage-1 D0 row into a true-Ann row. Zero slack means
   rank<=3 is exactly the threshold; gate pass alone closes
   nothing.
6. Lean instantiation of the named row + c0 in the checked
   Branch A p5 multi-disk bridge (serialized, main agent
   only; p5 C3 diskOf_spec discharge owed per branchA_next
   §4)."""


def _int_list(x, n=None):
    return (isinstance(x, list) and (n is None or len(x) == n)
            and all(isinstance(v, int) and not isinstance(v, bool)
                    for v in x))


def _has_j0_key(obj):
    """Any dict key mentioning j0, at any nesting depth.
    (Values are not scanned: a note saying 'j0 refuted' is fine.)"""
    if isinstance(obj, dict):
        return any("j0" in str(k).lower() or _has_j0_key(v)
                   for k, v in obj.items())
    if isinstance(obj, list):
        return any(_has_j0_key(v) for v in obj)
    return False


def _is_placeholder(x):
    return x is None or (isinstance(x, str)
                         and ("<" in x or x.strip() == ""))


def completeness_missing(exp):
    """Contract fields absent/placeholder. Empty list =
    FULL_STAGE1_EXPORT shape (still not true-Ann)."""
    row = exp.get("named_gate_row", {})
    miss = []
    for k in ("schema", "model", "basis", "basis_factor",
              "known_points_yW", "disks", "prec", "guard_prec",
              "sage_version", "selmer", "D0_log_row_mod",
              "D0_log_scaling_exponent", "kernel_basis_hol_mod",
              "kernel_basis_full_mod", "kernel_basis_c0_mod"):
        if _is_placeholder(exp.get(k)):
            miss.append(k)
    for k in ("alpha_hol", "alpha_full", "alpha_hol_guard",
              "c0", "c0_guard"):
        if _is_placeholder(row.get(k)):
            miss.append(f"named_gate_row.{k}")
    if _is_placeholder(row.get("combo_coeffs")) and \
       _is_placeholder(row.get("combo_coeffs_mod5")):
        miss.append("named_gate_row.combo_coeffs[_mod5] "
                    "(or state row is a basis row itself)")
    return miss


def validate_export(exp):
    errs, notes = [], []
    if _has_j0_key(exp):
        errs.append("j0 gate claim present: REFUTED criterion, "
                    "never export (user_thm1_p0_audit.md §3)")
    for k, v in [("t", T), ("p", P), ("genus", G)]:
        if exp.get(k) != v:
            errs.append(f"{k}={exp.get(k)!r} != {v} "
                        "(p=5 at t=6; p=3 is bad reduction)")
    disks = disk_checksum()
    notes.append(f"#C6(F5) affine={len(disks)} disks={disks}")
    if len(disks) != 3 or sorted(
            (d["y_mod_p"], d["W_mod_p"]) for d in disks) != \
            [(0, 1), (0, 4), (1, 0)]:
        errs.append("disk checksum mismatch: expected #C6(F5)=3 "
                    "affine (0,1),(0,4) known + (1,0) ramified")
    assert g_coeffs()[0] == 1 and _poly_eval(g_coeffs(), 1) == 45
    if isinstance(exp.get("disks"), list):
        canon = lambda ds: sorted(
            (d.get("y_mod_p"), d.get("W_mod_p"),
             bool(d.get("ramified")), bool(d.get("known")))
            for d in ds if isinstance(d, dict))
        if canon(exp["disks"]) != canon(disks):
            errs.append("exported disks != recomputed #C6(F5) table")
    if not _is_placeholder(exp.get("known_points_yW")) and \
       exp.get("known_points_yW") != [[0, 1], [0, -1], "inf"]:
        errs.append("known_points_yW != [[0,1],[0,-1],'inf'] "
                    "(coordinate order y,W; desk (0,0),(0,-1))")
    sel = exp.get("selmer")
    if isinstance(sel, dict):
        if sel.get("kerDim") != KERDIM or sel.get("threshold") != THR:
            errs.append(f"selmer kerDim/threshold != {KERDIM}/{THR} "
                        "(zero slack; do not round)")
        if "unconditional" not in str(sel.get("provenance", "")):
            errs.append("selmer provenance must state unconditional "
                        "(bnfcertify=1) for t6; GRH label = stale")
        for k in ("log_pointer", "certify_log_pointer"):
            if _is_placeholder(sel.get(k)):
                errs.append(f"selmer.{k} missing")
    prec, guard = exp.get("prec"), exp.get("guard_prec")
    if isinstance(prec, int) and isinstance(guard, int) \
       and not guard > prec >= 1:
        errs.append("need guard_prec > prec >= 1 (rerun +guard)")
    bf = exp.get("basis_factor")
    if isinstance(bf, int) and bf % P == 0:
        errs.append("basis_factor not a 5-adic unit")
    if _int_list(bf, 2) and (bf[0] % P == 0 or bf[1] % P == 0):
        errs.append("basis_factor [num,den] not a 5-adic unit")
    row = exp.get("named_gate_row", {})
    if row.get("mode") == "mod" and isinstance(prec, int) \
       and row.get("K") != prec:
        errs.append("named row K != prec: state one precision")
    alpha, c0 = row.get("alpha_hol"), row.get("c0")
    if not _int_list(alpha, G):
        errs.append("named_gate_row.alpha_hol must be length-5 ints")
        return errs, notes, None
    if _is_placeholder(c0) or not isinstance(c0, int) \
            or isinstance(c0, bool):
        errs.append("named_gate_row.c0 must be an int rep "
                    "(ramified disk cannot be gated without it)")
        return errs, notes, None
    if row.get("mode", "exact") not in ("exact", "mod") or \
       (row.get("mode") == "mod"
        and not (isinstance(row.get("K"), int) and row["K"] >= 1)):
        errs.append("named row mode/K invalid: mode exact|mod, "
                    "mod needs integer K>=1")
        return errs, notes, None
    mode, K = row.get("mode", "exact"), row.get("K")
    K = K if mode == "mod" else None
    mod = P ** K if K else P
    full = row.get("alpha_full")
    if not _is_placeholder(full):
        if not _int_list(full, 2 * G) or \
           any((full[j] - alpha[j]) % mod if K
               else full[j] != alpha[j] for j in range(G)):
            errs.append("A_full[:5]/A_hol disagreement"
                        f"{f' mod {mod}' if K else ' (exact)'}: "
                        "STOP, basis convention collision")
    grow, gc0 = row.get("alpha_hol_guard"), row.get("c0_guard")
    if not _is_placeholder(grow):
        if not _int_list(grow, G) or \
           any((grow[j] - alpha[j]) % mod if K
               else grow[j] != alpha[j] for j in range(G)):
            errs.append("guard row changed mod 5^K: precision "
                        "unstable, do not export gate row")
    if not _is_placeholder(gc0):
        if not isinstance(gc0, int) or isinstance(gc0, bool) or \
           ((gc0 - c0) % mod if K else gc0 != c0):
            errs.append("guard c0 changed mod 5^K: precision "
                        "unstable, do not export c0")
    if not _is_placeholder(grow) and _int_list(grow, G) \
            and isinstance(gc0, int) and not isinstance(gc0, bool):
        if gate_row(grow, gc0, mode, K)["verdict"] != \
                gate_row(alpha, c0, mode, K)["verdict"]:
            errs.append("guard row/c0 gate verdict differs")
    gate = gate_row(alpha, c0, mode, K)
    notes.append(f"gate: {gate}")
    if gate["verdict"] != "PASS_ALL_DISKS":
        errs.append(f"gate not certified on all disks: "
                    f"{gate['verdict']} known="
                    f"{gate['known_pair']['verdict']} ramified="
                    f"{gate['ramified_y1']['verdict']}")
    basis = exp.get("kernel_basis_hol_mod")
    full_basis = exp.get("kernel_basis_full_mod")
    basis_c0 = exp.get("kernel_basis_c0_mod")
    d0 = exp.get("D0_log_row_mod")
    pmod = P ** prec if isinstance(prec, int) and prec >= 1 else mod
    if not _is_placeholder(basis):
        if not (isinstance(basis, list) and basis
                and all(_int_list(r, G) for r in basis)):
            errs.append("kernel_basis_hol_mod: nonempty rows length 5")
            basis = None
        else:
            notes.append(f"D0-kernel hol rows={len(basis)} "
                         "(not assumed = kerDim=3)")
            if _int_list(basis_c0, len(basis)):
                notes.append("clean-gate intersection search: "
                             f"{intersection_search(basis, basis_c0)}")
    if not _is_placeholder(basis_c0) and not (
            isinstance(basis, list) and basis
            and _int_list(basis_c0, len(basis))):
        errs.append("kernel_basis_c0_mod: int list aligned with "
                    "kernel_basis_hol_mod")
    if not _is_placeholder(full_basis):
        if not (isinstance(full_basis, list) and full_basis
                and all(_int_list(r, 2 * G) for r in full_basis)):
            errs.append("kernel_basis_full_mod: nonempty rows length 10")
        else:
            if isinstance(basis, list) and basis and (
                    len(full_basis) != len(basis) or any(
                        (full_basis[i][j] - basis[i][j]) % pmod
                        for i in range(len(basis))
                        for j in range(G))):
                errs.append("kernel hol != full[:5] mod 5^prec: "
                            "STOP, basis convention collision")
            if _int_list(d0, 2 * G):
                bad = [i for i, r in enumerate(full_basis)
                       if sum(d0[j] * r[j] for j in range(2 * G))
                       % pmod]
                if bad:
                    errs.append(f"D0-orthogonality fails mod 5^prec "
                                f"for full kernel rows {bad} "
                                "(standard dot, stated basis order)")
    if not _is_placeholder(d0) and not _int_list(d0, 2 * G):
        errs.append("D0_log_row_mod must be length-10 ints")
    s = exp.get("D0_log_scaling_exponent")
    if not _is_placeholder(s) and not (isinstance(s, int)
                                       and not isinstance(s, bool)
                                       and s >= 0):
        errs.append("D0_log_scaling_exponent: int s>=0 "
                    "(exported = 5^s * true row)")
    # Combo coefficients must reproduce named row AND its c0:
    # exact coeffs mod 5^K, mod5 coeffs only mod 5.
    for field, cmod in (("combo_coeffs", mod),
                        ("combo_coeffs_mod5", P)):
        coeffs = row.get(field)
        if _is_placeholder(coeffs):
            continue
        if not isinstance(basis, list) or not basis:
            errs.append(f"{field} given but no hol kernel basis")
            continue
        ok = _int_list(coeffs, len(basis)) and all(
            (sum(coeffs[i] * basis[i][j]
                 for i in range(len(basis))) - alpha[j]) % cmod == 0
            if (K or field.endswith("_mod5"))
            else sum(coeffs[i] * basis[i][j]
                     for i in range(len(basis))) == alpha[j]
            for j in range(G))
        if ok and _int_list(basis_c0, len(basis)):
            combo_c0 = sum(coeffs[i] * basis_c0[i]
                           for i in range(len(basis)))
            ok = (combo_c0 - c0) % cmod == 0 \
                if (K or field.endswith("_mod5")) else combo_c0 == c0
        if not ok:
            errs.append(f"{field} do not reproduce alpha_hol/c0 "
                        f"{'mod ' + str(cmod) if K or field.endswith('_mod5') else 'exactly'}")
    if "Stage-1" not in str(exp.get("membership", "")):
        errs.append("membership must carry Stage-1 label until "
                    "cond2/Route-B promotion")
    miss = completeness_missing(exp)
    notes.append("completeness: " + (
        "FULL_STAGE1_EXPORT shape (still not true-Ann)"
        if not miss else
        f"GATE_ONLY/incomplete, missing {miss}"))
    return errs, notes, gate


# ---------------------------------------------------------------- tests
def self_test():
    a = inv_W_series(13)
    assert a[:8] == [1, -2, 4, -10, 26, -70, 192, -534], a
    disks = disk_checksum()
    assert [(d["y_mod_p"], d["W_mod_p"]) for d in disks] == \
        [(0, 1), (0, 4), (1, 0)], disks
    assert _poly_eval(g_coeffs(), 1) == 45  # centre is r, not y=1
    r = hensel_r(6)
    assert r % 5 == 1 and _poly_eval(g_coeffs(), r) % 5**6 == 0
    # Ramified series residuals + d1 = 3*A(1) mod 5.
    for alpha in ([1, 0, 0, 0, 0], [1, 4, 0, 0, 0], [2, -1, 4, 0, 3]):
        rr, H, Y = ramified_series(alpha, 6, E=40)
        assert _series_eval(g_coeffs(), Y, 20, 5**6) == \
            [0, 1] + [0] * 19
        assert H[0] % 5 == 3 * (sum(alpha) % 5) % 5
    pad = lambda row: row + [0] * (G - len(row))
    # Known pair: alpha_0 unit, both modes, K=1 suffices.
    assert gate_known(pad([1, 5, -7]))["verdict"] == "PASS_ALPHA0_UNIT"
    assert gate_known(pad([2]), "mod", K=1)["verdict"] \
        == "PASS_ALPHA0_UNIT"
    # j0 counterexamples at p=5 MUST NOT pass (tied min, m=1).
    for bad in ([5, 1], [0, 5, 1]):
        v = gate_known(pad(bad))
        assert v["verdict"] == "NOT_CERTIFIED_TIE" \
            and v["first_tie"]["m"] == 1, (bad, v)
    # Polygon passes without unit alpha_0 (j0 cannot see these).
    for row in ([5, 0, 0, 1], [-5, 0, 1]):
        v = gate_known(pad(row))
        assert v["verdict"] == "PASS_POLYGON", (row, v)
    # Truncation: c1 uncertified mod 5^1; [5,0,0,1] mod 5^2 passes.
    assert gate_known(pad([0, 1]), "mod", K=1)["verdict"] \
        == "UNCERTIFIED_PRECISION"
    assert gate_known(pad([5, 0, 0, 1]), "mod", K=2)["verdict"] \
        == "PASS_POLYGON"
    # Non-primitive rows rejected loudly, not silently rescaled.
    assert gate_known(pad([5, 10]))["verdict"] == "REJECT_NONPRIMITIVE"
    # Ramified: c0 unit; c0 v=1 + d1 divisible (A(1)=5) polygon;
    # c0 v=1 + d1 unit (A(1)=1) tied at m=1; exact c0=0 + d1
    # unit polygon; c0=0 mod 5^2 uncertified (eventual tie).
    assert gate_ramified(pad([1]), 1)["verdict"] == "PASS_C0_UNIT"
    assert gate_ramified(pad([1]), 1, "mod", K=1)["verdict"] \
        == "PASS_C0_UNIT"
    v = gate_ramified(pad([1, 4]), 5)
    assert v["verdict"] == "PASS_POLYGON", v
    v = gate_ramified(pad([1]), 5)
    assert v["verdict"] == "NOT_CERTIFIED_TIE" \
        and v["first_tie"]["m"] == 1, v
    assert gate_ramified(pad([1]), 0)["verdict"] == "PASS_POLYGON"
    assert gate_ramified(pad([1]), 0, "mod", K=2)["verdict"] \
        == "UNCERTIFIED_PRECISION"
    # One row, all disks: both halves required.
    assert gate_row(pad([1]), 1)["verdict"] == "PASS_ALL_DISKS"
    assert gate_row(pad([1]), 5)["verdict"] == "NOT_CERTIFIED_TIE"
    assert gate_row(pad([5, 1]), 1)["verdict"] == "NOT_CERTIFIED_TIE"
    # Intersection search: functionals, not per-disk existence.
    hit = intersection_search([pad([1]), pad([0, 1])], [0, 1])
    assert hit["found"] and hit["row_mod5"][0] == 1 \
        and hit["c0_mod5"] == 1
    assert not intersection_search([pad([1]), pad([0, 1])],
                                   [0, 0])["found"]
    assert not intersection_search([pad([0, 1])], [1])["found"]
    # Export validation: good bare shape passes gate, j0 rejected.
    good = {"t": 6, "p": 5, "genus": 5,
            "membership": "Stage-1 D0-only",
            "named_gate_row": {"alpha_hol": pad([1]), "c0": 1,
                               "mode": "mod", "K": 10}}
    errs, _, _ = validate_export(good)
    assert not errs, errs
    bad = dict(good, named_gate_row={"alpha_hol": pad([0, 0, 1]),
                                     "c0": 1, "j0": 2,
                                     "mode": "exact"})
    errs, _, _ = validate_export(bad)
    assert any("j0" in e for e in errs), errs
    # Tail bound + both-known-disks sign + brute Newton audit.
    a60 = inv_W_series(61)
    for row in (pad([1, 5, -7]), pad([5, 1]), pad([0, 5, 1]),
                pad([5, 0, 0, 1]), [2, -1, 4, 0, 3]):
        cs = c_coeffs(row, 60, a60)
        for e, c in enumerate(cs, start=1):
            assert c == 0 or vp(c) >= -vp(e), (row, e, c)
        cs_neg = c_coeffs(row, 60, [-x for x in a60])
        assert [vp(c) for c in cs] == [vp(c) for c in cs_neg]
    for row, want in ((pad([1, 5, -7]), "PASS"),
                      (pad([5, 0, 0, 1]), "PASS"),
                      (pad([5, 1]), "NOT"), (pad([0, 5, 1]), "NOT")):
        v = gate_known(row)
        assert v["verdict"].startswith(want), v
        cs = c_coeffs(row, 60, a60)
        for m in range(1, 13):
            vals = [(vp(c) + e * m, e)
                    for e, c in enumerate(cs, start=1) if c != 0]
            mn = min(x for x, _e in vals)
            if want == "PASS":
                assert len([e for x, e in vals if x == mn]) == 1, \
                    (row, m)
        if want == "NOT":
            m = v["first_tie"]["m"]
            vals = [(vp(c) + e * m, e)
                    for e, c in enumerate(cs, start=1) if c != 0]
            mn = min(x for x, _e in vals)
            assert len([e for x, e in vals if x == mn]) >= 2
    # Lift stability mod 5^K.
    for k in range(-2, 3):
        assert gate_known([5 + 25 * k, 25 * k, 0, 1 + 25 * k, 0],
                          "mod", K=2)["verdict"] == "PASS_POLYGON"
        assert gate_row([1 + 5 * k, 5 * k, 0, 0, 0], 1 + 5 * k,
                        "mod", K=1)["verdict"] == "PASS_ALL_DISKS"
    # Completeness: bare row is GATE_ONLY, never full export.
    assert completeness_missing(good), "bare row must be incomplete"
    # Synthetic FULL_STAGE1 shape fixture (shape test only,
    # NOT Coleman data): D0 row e_1, kernel row e_0, c0=1, prec 2.
    full_exp = {
        "schema": "coleman_branchA_t6_p5/v1", "t": 6, "p": 5,
        "genus": 5, "model": "W^2=g_6(y)", "basis": "y^j dy/W",
        "basis_factor": 2, "known_points_yW": [[0, 1], [0, -1], "inf"],
        "disks": disks, "prec": 2, "guard_prec": 3,
        "sage_version": "synthetic-fixture",
        "selmer": {"kerDim": 3, "threshold": 3,
                   "provenance": PROVENANCE,
                   "log_pointer":
                       "drafts/pari_20261219_t6_selmer_fast2.log",
                   "certify_log_pointer":
                       "drafts/pari_20261219_t6_certify.log"},
        "D0_log_row_mod": [0, 1] + [0] * 8,
        "D0_log_scaling_exponent": 0,
        "kernel_basis_hol_mod": [pad([1])],
        "kernel_basis_full_mod": [[1] + [0] * 9],
        "kernel_basis_c0_mod": [1],
        "membership": "Stage-1 D0-only",
        "named_gate_row": {"alpha_hol": pad([1]),
                           "alpha_full": [1] + [0] * 9,
                           "alpha_hol_guard": pad([1]),
                           "c0": 1, "c0_guard": 1,
                           "mode": "mod", "K": 2,
                           "combo_coeffs": [1]}}
    errs, notes, _ = validate_export(full_exp)
    assert not errs and not completeness_missing(full_exp), (errs, notes)
    # Each contract violation is rejected, not silently passed.
    import copy
    for mutate in (
            lambda e: e["named_gate_row"].update(combo_coeffs=[2]),
            lambda e: e.update(kernel_basis_c0_mod=[2]),
            lambda e: e["named_gate_row"].update(
                alpha_full=[1, 1] + [0] * 8),
            lambda e: e["named_gate_row"].update(
                alpha_hol_guard=pad([1, 1])),
            lambda e: e["named_gate_row"].update(c0_guard=6),
            lambda e: e["named_gate_row"].update(c0=5, c0_guard=5),
            lambda e: e.update(D0_log_row_mod=[1] + [0] * 9),
            lambda e: e.update(selmer=dict(e["selmer"],
                                           provenance="GRH")),
            lambda e: e.update(selmer=dict(e["selmer"],
                                           threshold=5)),
            lambda e: e["named_gate_row"].update(nested={"j0": 1})):
        e2 = copy.deepcopy(full_exp); mutate(e2)
        errs, _, _ = validate_export(e2)
        assert errs, "contract violation not rejected"
    print("SELF-TEST PASS: series, disk checksum (#C6(F5)=3 affine, "
          "known pair + ramified (1,0)), Hensel centre r (not y=1), "
          "ramified series/d1=3A(1) mod 5, alpha0-unit, c0-unit, "
          "c_e and c0/d_e Newton polygon, j0 counterexamples tied "
          "not passed, truncation soundness (incl. c0=0 mod 5^K "
          "uncertified), one-row-all-disks, intersection search, "
          "tail bound, both-disk sign, brute Newton m=1..12, lift "
          "stability, GATE_ONLY vs FULL_STAGE1 completeness, "
          "combo/c0/guard/D0-orthogonality/provenance rejection")


if __name__ == "__main__":
    if "--self-test" in sys.argv:
        self_test()
    elif "--example" in sys.argv:
        print(json.dumps(EXAMPLE_EXPORT, indent=2))
    elif "--owed" in sys.argv:
        print(OWED_DATA)
    elif len(sys.argv) in (2, 3) and \
            (len(sys.argv) == 2 or sys.argv[1] == "--strict"):
        strict = len(sys.argv) == 3
        with open(sys.argv[-1]) as f:
            exp = json.load(f)
        errs, notes, _gate = validate_export(exp)
        for n in notes:
            print(n)
        miss = completeness_missing(exp)
        if strict and miss:
            errs = errs + [f"INCOMPLETE under --strict, "
                           f"missing {miss}"]
        if errs:
            print("REJECT/FAIL:"); [print(" -", e) for e in errs]
            sys.exit(1)
        print("PASS: one row gates all 3 disks (known pair + "
              "ramified)"
              + ("; FULL_STAGE1_EXPORT shape" if not miss
                 else "; GATE_ONLY (incomplete export, see above)")
              + " (Stage-1 until membership promotion)")
    else:
        print(__doc__); print(OWED_DATA); sys.exit(2)

# Friction footer
# - Slowed by: t6 is NOT a mechanical t8 port -- p flips 3->5
#   (3|t bad reduction), thr=kerDim=3 zero slack (not ker<thr),
#   and a third ramified disk appears whose centre is the
#   Hensel root r=1 mod 5, not y=1; briefs naming only "t6
#   ker3" hide all three. Rule: Coleman briefs state
#   (t, p, kerDim vs thr, disk table) in the first line, per
#   coleman_branchA_next.md friction footer.
# - Guessed: nothing about real data -- c0, D0 kernel, alpha_0/c0
#   functionals, membership all explicit unknowns (OWED_DATA);
#   synthetic fixture is shape-only. Tie semantics deliberately
#   weakened vs t8 FAIL: a tied Newton minimum does not prove
#   a zero, so verdict is NOT_CERTIFIED_TIE.
# - Rule that would help: exporters ship per-basis-row c0 with
#   the kernel basis (intersection_search needs it before a
#   named row is chosen), not only the named row's c0.
