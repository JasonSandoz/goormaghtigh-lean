#!/usr/bin/env python3
"""Moonshot258 (lane129-10): cubic-field point trace at C19.

State (STATUS lane124+125+126 fold, head b456dad): H2 OPEN,
closes=0, delta_paid=t9 only, BridgeInputs fields=6, promotions=0,
C19 span 5/6 gap c5+c6=1 (indices 4,5), isoUsed=0, kerDimUpper=6,
GRH=1.  Moonshots through 256 killed; 257 Teichmuller Coleman
logD5 is lane128_10 (not duplicated).  Numbering: filename
moonshot258.* was free; lane128_10 inventory notes 258 was
earmarked for the lane125_10 mod-4 duplicate -- collision flagged,
task numbering followed.

Mechanism (new search space): points on C19: X^2 = f(y),
f = 1 + 4y + ... + 4y^37, over pure cubic fields K=Q(theta),
theta^3=m, m in {-3,-2,2,3,5,7,10,19}, with
y = a + b*theta + c*theta^2, |a|,|b|,|c| <= 80.  If f(y) is a
square in K, (y,X) is a cubic point; its Galois trace divisor is
rational with Mumford u = minpoly(y) (degree 3, coefficients up to
~10^6, far outside deg-3 u-boxes H<=200 in the territory ledger),
v quadratic interpolating X at the conjugates.  phi=c5+c6=1 would
be the missing C19 generator.

Distinctness: moonshot256 = quadratic-field points (deg-2 u);
240 = quadratic-v norm/trace; 239/241/245/251reciprocal/252mod4 =
rational v-first; orbit divisors u=Phi_d; u-boxes deg<=17 small
coeffs.  Grep 'cubic point|cubic-field' over drafts/*.md +
theories{,2} hits no prior cubic-point lane (only a u-box stage
note that deg-3 u H=200 covers cubic points of moderate height --
our u coefficients reach ~10^6).  b=c=0 hits are calibration only
(y rational, trace = 3P or principal-type, phi forced 0); genuine
hits require (b,c) != (0,0).

Exactness: sieve is a filter with no false negatives (N(f(y)) a
square in Z => N(f(y)) mod p is QR or 0 for every prime p; residue
masks computed exactly in F_p[theta]/(theta^3-m)).  Survivors get
exact integer f(y), exact norm N=A^3+mB^3+m^2C^3-3mABC, isqrt test;
norm-square survivors get exact sqrt in K (sympy factor of
x^2-alpha over K, extracted coeffs verified by exact squaring in
our own ring arithmetic).  Any genuine hit: u | v^2-f exact
rational division, full Slice kernel coords, phi, span recompute,
second norm computation via multiplication-matrix determinant.

PRE-REGISTERED GATE (written before running): LIVE iff a genuine
((b,c)!=(0,0)) hit has phi=1 with all controls passing and span
recompute 5/6->6/6; KILLED (for this height/field space) iff no
genuine phi=1 hit.  Controls must pass or the run is void (assert):
planted square sqrt recovery, rational calibration a=0 hit /
a=1,-1 non-hit, ring-mult formula vs naive polynomial arithmetic,
sieve mask contains a=b=c=0, base span rank 5 with annihilator
exactly c5+c6.  delta_paid=0, closes=0 either way; a hit still
owes saturation/Coleman/delta.  Caps frozen: H=80, 8 fields,
12 sieve primes, <=600s.  No commit/push/dispatch/local Lean/
Magma/shared edits.  Scope drafts/moonshot258.{py,md,log}.

Run: python3 drafts/moonshot258.py
"""
import os
import sys
import time
from fractions import Fraction
from math import isqrt

import numpy as np

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
sys.path.insert(0, os.path.join(REPO, 'drafts'))

T0 = time.time()
H = 80
MS = [-3, -2, 2, 3, 5, 7, 10, 19]
SIEVE_P = [5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43]
CHECKS = []


def check(name, ok, detail=""):
    CHECKS.append((name, bool(ok)))
    print("check %-36s %s %s" % (name, "PASS" if ok else "FAIL", detail),
          flush=True)
    assert ok, name
    return ok


def log(msg):
    print("[%7.1fs] %s" % (time.time() - T0, msg), flush=True)


# ---------- exact pure-cubic ring arithmetic, theta^3 = m ----------
def mul(u, v, m):
    A, B, C = u
    D, E, F = v
    return (A * D + m * (B * F + C * E),
            A * E + B * D + m * C * F,
            A * F + B * E + C * D)


def f_of_y(y, m):
    """f(y) = 1 + 4*(y+...+y^37) exact in K."""
    power = (1, 0, 0)
    tot = (0, 0, 0)
    for _ in range(37):
        power = mul(power, y, m)
        tot = (tot[0] + power[0], tot[1] + power[1], tot[2] + power[2])
    return (1 + 4 * tot[0], 4 * tot[1], 4 * tot[2])


def norm(u, m):
    A, B, C = u
    return A ** 3 + m * B ** 3 + m * m * C ** 3 - 3 * m * A * B * C


def norm_det(u, m):
    """Independent norm: determinant of multiplication-by-u matrix."""
    cols = [mul(u, e, m) for e in [(1, 0, 0), (0, 1, 0), (0, 0, 1)]]
    (a, b, c), (d, e, f), (g, h, i) = cols[0], cols[1], cols[2]
    # matrix rows from columns
    return (a * (e * i - f * h) - d * (b * i - c * h)
            + g * (b * f - c * e))


def sqrt_cubic(alpha, m):
    """(p,q,r) Fractions with (p+q*th+r*th^2)^2 = alpha, or None.
    Via sympy factorisation of x^2-alpha over K; result verified by
    exact squaring in our arithmetic before returning."""
    from sympy import CRootOf, Poly, factor_list, symbols
    x = symbols('x')
    th = CRootOf(x ** 3 - m, 0)
    A, B, C = alpha
    expr = A + B * th + C * th ** 2
    _, factors = factor_list(x ** 2 - expr, extension=th)
    for fac, _exp in factors:
        c1 = fac.coeff(x, 1)
        if c1 == 0 or fac.coeff(x, 2) != 0:
            continue
        root = -fac.coeff(x, 0) / c1
        # root is a polynomial in th; collect coeffs, reduce th^3=m
        poly = Poly(root.expand(), th)
        coeffs = [Fraction(0)] * 3
        for (deg,), cf in poly.as_dict().items():
            cf = Fraction(cf.p, cf.q)
            if deg == 0:
                coeffs[0] += cf
            elif deg == 1:
                coeffs[1] += cf
            elif deg == 2:
                coeffs[2] += cf
            elif deg == 3:
                coeffs[0] += m * cf
            elif deg == 4:
                coeffs[1] += m * cf
            else:
                raise AssertionError(('deg', deg))
        sq = mul(tuple(coeffs), tuple(coeffs), m)
        if sq == tuple(Fraction(v) for v in alpha):
            return tuple(coeffs)
    return None


def minpoly_u(a, b, c, m):
    """Coeffs low->high of minpoly of y=a+b*th+c*th^2 (deg 3 if y
    not rational; formula valid regardless)."""
    e1 = 3 * a
    a2 = a * a + 2 * m * b * c          # const coeff of y^2
    e2 = (e1 * e1 - 3 * a2) // 2
    assert (e1 * e1 - 3 * a2) % 2 == 0
    e3 = norm((a, b, c), m)
    return [Fraction(-e3), Fraction(e2), Fraction(-e1), Fraction(1)]


def interp_v(a, b, c, m, X):
    """v deg<=2 with v(y)=X, exact Fractions (solve 3x3)."""
    y = (Fraction(a), Fraction(b), Fraction(c))
    y2 = mul(y, y, m)
    cols = [(Fraction(1), Fraction(0), Fraction(0)), y, y2]
    # Gaussian elimination, matrix rows = basis coords
    mat = [[cols[j][i] for j in range(3)] + [X[i]] for i in range(3)]
    for col in range(3):
        piv = next(r for r in range(col, 3) if mat[r][col] != 0)
        mat[col], mat[piv] = mat[piv], mat[col]
        pv = mat[col][col]
        mat[col] = [v / pv for v in mat[col]]
        for r in range(3):
            if r != col and mat[r][col] != 0:
                fct = mat[r][col]
                mat[r] = [v - fct * w for v, w in zip(mat[r], mat[col])]
    return [mat[i][3] for i in range(3)]


def divides_rat(u, v):
    """Exact check u | v^2 - f over Q."""
    f = [Fraction(1)] + [Fraction(4)] * 37
    num = [-c for c in f]
    for i, x in enumerate(v):
        for j, yv in enumerate(v):
            num[i + j] += x * yv
    rem = num[:]
    for k in range(len(rem) - 1, len(u) - 2, -1):
        cf = rem[k] / u[-1]
        for j in range(len(u)):
            rem[k - len(u) + 1 + j] -= cf * u[j]
    return all(vv == 0 for vv in rem[:len(u) - 1])


# ---------- sieve masks mod p ----------
def residue_mask(m, p):
    """bool[p,p,p]: N(f(a+b th+c th^2)) QR-or-0 mod p."""
    idx = np.arange(p, dtype=np.int64)
    A, B, C = np.meshgrid(idx, idx, idx, indexing='ij')
    # power = y^i in ring mod p; tot = sum
    pA = np.ones_like(A); pB = np.zeros_like(A); pC = np.zeros_like(A)
    tA = np.zeros_like(A); tB = np.zeros_like(A); tC = np.zeros_like(A)
    mm = m % p
    for _ in range(37):
        nA = (pA * A + mm * (pB * C + pC * B)) % p
        nB = (pA * B + pB * A + mm * pC * C) % p
        nC = (pA * C + pB * B + pC * A) % p
        pA, pB, pC = nA, nB, nC
        tA = (tA + pA) % p; tB = (tB + pB) % p; tC = (tC + pC) % p
    fA = (1 + 4 * tA) % p; fB = (4 * tB) % p; fC = (4 * tC) % p
    N = (fA ** 3 + mm * fB ** 3 + mm * mm * fC ** 3
         - 3 * mm * fA * fB * fC) % p
    qr = np.zeros(p, dtype=bool)
    for s in range(p):
        qr[(s * s) % p] = True
    return qr[N]


def grid_mask(m):
    n = 2 * H + 1
    mask = np.ones((n, n, n), dtype=bool)
    for p in SIEVE_P:
        rm = residue_mask(m, p)
        reps = (n // p + 2,) * 3
        tiled = np.tile(rm, reps)
        off = (-H) % p
        # grid index i -> residue (i-H) mod p = (i+off) mod p
        mask &= tiled[off:off + n, off:off + n, off:off + n]
    return mask


def main():
    # ---- controls ----
    # ring mult vs naive polynomial arithmetic mod th^3-m
    def naive(u, v, m):
        prod = [0] * 5
        for i, x in enumerate(u):
            for j, yv in enumerate(v):
                prod[i + j] += x * yv
        return (prod[0] + m * prod[3], prod[1] + m * prod[4], prod[2])
    ok = all(mul(u, v, m) == naive(u, v, m)
             for m in MS for u in [(1, 2, 3), (-2, 0, 5)]
             for v in [(3, -1, 2), (0, 4, -3)])
    check("ring_mult_vs_naive", ok)
    ok = all(norm(u, m) == norm_det(u, m)
             for m in MS for u in [(1, 2, 3), (-2, 0, 5), (7, -3, 1)])
    check("norm_vs_det", ok)
    # planted square sqrt recovery + non-square rejection
    for m in (2, 5, -3):
        beta = (Fraction(1), Fraction(2), Fraction(3))
        alpha = mul(beta, beta, m)
        got = sqrt_cubic(alpha, m)
        check("planted_sqrt_m%d" % m,
              got is not None and mul(got, got, m) == alpha)
    check("nonsquare_theta_m2", sqrt_cubic((0, 1, 0), 2) is None)
    # rational calibration: f(0)=1 square, f(1)=149, f(-1)=-3 not
    check("calib_f0", f_of_y((0, 0, 0), 2) == (1, 0, 0))
    check("calib_f1", f_of_y((1, 0, 0), 2) == (149, 0, 0))
    check("calib_fm1", f_of_y((-1, 0, 0), 2) == (-3, 0, 0))
    # minpoly/interp/divides on a planted divisor: y=0 point
    u0 = minpoly_u(0, 0, 0, 2)
    check("minpoly_rational", u0 == [0, 0, 0, 1])
    # base span / annihilator recompute
    from mumford_gap import Slice
    import orbit_coords as oc
    sl = Slice(19)
    base = [sl.d0_coords] + sl.orbit_kernel + [[1, 1, 0, 1, 0, 0],
                                               [1, 1, 1, 1, 1, 1]]
    check("base_span_rank5", oc.f2_rank(base) == 5,
          "kerDim=%d base=%s" % (sl.ker_dim, base))
    check("base_phi_all0",
          all((r[4] + r[5]) % 2 == 0 for r in base))
    check("sieve_mask_contains_origin",
          all(residue_mask(m, p)[0, 0, 0] for m in MS for p in SIEVE_P))

    tested = 0
    surv_total = 0
    norm_sq = 0
    calib = []
    genuine = {}
    for m in MS:
        mask = grid_mask(m)
        tested += mask.size
        surv = np.argwhere(mask)
        surv_total += len(surv)
        hits_here = 0
        for ia, ib, ic in surv:
            a, b, c = int(ia) - H, int(ib) - H, int(ic) - H
            alpha = f_of_y((a, b, c), m)
            N = norm(alpha, m)
            if N < 0:
                continue
            r = isqrt(N)
            if r * r != N:
                continue
            norm_sq += 1
            # second norm computation on norm-square survivors
            assert norm_det(alpha, m) == N
            X = sqrt_cubic(alpha, m)
            if X is None:
                continue
            hits_here += 1
            if b == 0 and c == 0:
                calib.append((m, a))
                continue
            u = minpoly_u(a, b, c, m)
            v = interp_v(a, b, c, m, X)
            assert divides_rat(u, v), (m, a, b, c, u, v)
            local, kernel = sl.coords_of_beta(
                [Fraction(cc) for cc in sl.beta_of_u(u)])
            assert kernel is not None, (m, a, b, c, 'outside kernel')
            phi = (kernel[4] + kernel[5]) % 2
            key = tuple(u)
            if key not in genuine:
                genuine[key] = (m, a, b, c, v, kernel, phi)
            print("HIT m=%d a=%d b=%d c=%d u=%s v=%s kernel=%s phi=%d"
                  % (m, a, b, c, u, v, kernel, phi), flush=True)
        log("field m=%d survivors=%d exact_hits=%d calib_cum=%d "
            "genuine_cum=%d" % (m, len(surv), hits_here, len(calib),
                                len(genuine)))
    check("calib_a0_every_field",
          all(any(mm == m and a == 0 for mm, a in calib) for m in MS),
          str(calib))
    raising = [g for g in genuine.values() if g[6] == 1]
    span_after = oc.f2_rank(base + [g[5] for g in raising]) \
        if raising else 5
    verdict = "LIVE" if raising else "KILLED"
    print("RESULT moonshot258 fields=%d grid=%d tested=%d "
          "sieve_survivors=%d norm_square=%d calib_hits=%d "
          "genuine_hits=%d genuine_phi1=%d span=5/6->%d/6 "
          "verdict=%s isoUsed=0 kerDimUpper=6 delta_paid=0 closes=0 "
          "grh=1" % (len(MS), 2 * H + 1, tested, surv_total, norm_sq,
                     len(calib), len(genuine), len(raising), span_after,
                     verdict), flush=True)
    print("EXIT:0 elapsed=%.1fs" % (time.time() - T0), flush=True)
    return 0


if __name__ == '__main__':
    sys.exit(main())
