#!/usr/bin/env python3
"""Moonshot264 (lane129): biquadratic (V4) quartic point trace at C19.

State: head 8d69180, H2 OPEN, closes=0, delta_paid=t9 only,
C19 span 5/6, gap phi=c5+c6=1, isoUsed=0, kerDimUpper=6, GRH=1.

Mechanism (new search space): points on C19: X^2=f(y),
f=1+4*(y+...+y^37), over biquadratic fields K=Q(sqrt(d1),sqrt(d2)),
y=a+b*sqrt(d1)+c*sqrt(d2)+e*sqrt(d1*d2), |a|,|b|,|c|,|e|<=32,
8 fields (below).  If f(y) is a square in K and y has degree 4
(at least two of b,c,e nonzero), the Galois trace divisor is a
rational divisor class with Mumford u=minpoly(y) (degree 4,
coefficients up to ~1e8, far outside deg-4 u-boxes) and v cubic
interpolating the conjugate X-values.  phi=c5+c6=1 would be the
missing C19 generator.  y in a quadratic subfield (at most one of
b,c,e nonzero) is calibration only: its trace is twice a quadratic
trace or a sum of principal pairs, phi forced 0.

Distinctness: moonshot256=quadratic-field points (deg-2 u),
258=cubic-field points (deg-3 u), 240=v-first over Q(sqrt(d)),
239/241/245=rational v-first, orbit divisors u=Phi_d, u-boxes
deg<=17 small coeffs.  Grep 'biquadratic|quartic point|degree-4
point' over drafts/*.md+theories{,2} hits only an unrelated CM
biquadratic identity in repo_scan_B.md; no quartic-point lane.

Exactness: sieve is a filter with no false negatives (f(y) a square
in K => N_{K/Q}(f(y)) a square in Z => QR-or-0 mod p for every p;
residue masks computed exactly in the ring mod p, vectorised).
Survivors get exact integer f(y), exact norm (tower formula,
control-checked against the conjugate product), and an exact
square test in K via the quadratic tower Q(sqrt(d1))<K (complete:
alpha square => N_{K/K1}(alpha) square in K1 and the two
half-sum elements are squares in K1; every constructed sqrt is
verified by exact squaring in K).  Genuine hits: u|v^2-f exact,
full Slice kernel coords, phi, span recompute.

PRE-REGISTERED GATE (before running): LIVE iff a genuine
(deg-4 y) hit has phi=1 with all controls passing and span
recompute 5/6->6/6; KILLED (for this height/field space) iff no
genuine phi=1 hit.  Controls must pass or the run is void
(assert): planted square sqrt recovery + mutation rejection,
rational f values, sieve mask contains y=0, norm=tower vs
conjugate product, synthetic minpoly/interpolation, base span
rank 5 with annihilator exactly c5+c6, calibration a=0 hit in
every field and a=-1 hit exactly in the sqrt(-3) fields.
delta_paid=0, closes=0 either way; a hit still owes
saturation/Coleman/delta.  Caps frozen: H=32, 8 fields, 10 sieve
primes, <=600s.  No commit/push/dispatch/local Lean/Magma/shared
edits.  Scope drafts/lane129_moonshot264.{py,md,log}.

Run: python3 -u drafts/lane129_moonshot264.py

RESULT template: RESULT moonshot264 fields=<n> H=<h> tested=<t>
sieve_survivors=<s> subfield_hits=<c> genuine_hits=<g>
genuine_phi1=<r> span=5/6-><x>/6 verdict=<KILLED|LIVE>
isoUsed=0 kerDimUpper=6 delta_paid=0 closes=0 grh=1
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

import crack33 as c33          # noqa: E402
import moonshot239 as m239     # noqa: E402
import orbit_coords as oc      # noqa: E402

T0 = time.time()
H = 32
FIELDS = [(-3, -1), (-3, 2), (-3, 5), (-3, 149),
          (-1, 2), (2, 3), (2, 5), (3, 5)]
SIEVE_P = [5, 7, 11, 13, 17, 19, 23, 29, 31, 37]


def log(msg):
    print(f'[{time.time() - T0:7.1f}s] {msg}', flush=True)


# ---------- exact ring arithmetic, basis 1,s1,s2,s1*s2 ----------
def mul(x, y, d1, d2):
    a, b, c, e = x
    a2, b2, c2, e2 = y
    return (a * a2 + d1 * b * b2 + d2 * c * c2 + d1 * d2 * e * e2,
            a * b2 + b * a2 + d2 * (c * e2 + e * c2),
            a * c2 + c * a2 + d1 * (b * e2 + e * b2),
            a * e2 + e * a2 + b * c2 + c * b2)


def f_eval(y, d1, d2):
    """f(y)=1+4*(y+...+y^37) exact in K."""
    power = (1, 0, 0, 0)
    tot = [0, 0, 0, 0]
    for _ in range(37):
        power = mul(power, y, d1, d2)
        for i in range(4):
            tot[i] += power[i]
    return (1 + 4 * tot[0], 4 * tot[1], 4 * tot[2], 4 * tot[3])


def norm_K(alpha, d1, d2):
    """N_{K/Q}(alpha) via tower K1=Q(sqrt(d1)): alpha=P+Q*s2."""
    A, B, C, E = alpha
    u = (A * A + d1 * B * B) - d2 * (C * C + d1 * E * E)
    v = 2 * A * B - d2 * 2 * C * E
    return u * u - d1 * v * v


def rat_sqrt(fr):
    if fr < 0:
        return None
    n, dn = isqrt(fr.numerator), isqrt(fr.denominator)
    if n * n == fr.numerator and dn * dn == fr.denominator:
        return Fraction(n, dn)
    return None


def quad_sqrt(u, v, d):
    """(p,q) Fractions, (p+q*sqrt(d))^2=u+v*sqrt(d), or None. Complete."""
    u, v = Fraction(u), Fraction(v)
    if u == 0 and v == 0:
        return Fraction(0), Fraction(0)
    n = rat_sqrt(u * u - d * v * v)
    if n is None:
        return None
    for s in (n, -n):
        p = rat_sqrt((u + s) / 2)
        if p is None:
            continue
        if p > 0:
            q = v / (2 * p)
            if p * p + d * q * q == u and 2 * p * q == v:
                return p, q
        elif v == 0:
            q = rat_sqrt(u / d)
            if q is not None and d * q * q == u:
                return Fraction(0), q
    return None


def sqrt_K(alpha, d1, d2):
    """sqrt of alpha in K as Fraction 4-tuple, or None. Complete:
    alpha=P+Q*s2 (P,Q in K1); sqrt=P'+Q'*s2 needs
    P'^2=(P+delta)/2, d2*Q'^2=(P-delta)/2, delta^2=P^2-d2*Q^2."""
    A, B, C, E = [Fraction(x) for x in alpha]
    if A == B == C == E == 0:
        return (Fraction(0),) * 4
    # P=(A,B), Q=(C,E) in K1 basis 1,s1
    du = (A * A + d1 * B * B) - d2 * (C * C + d1 * E * E)
    dv = 2 * A * B - d2 * 2 * C * E
    delta = quad_sqrt(du, dv, d1)
    if delta is None:
        return None
    for sgn in (1, -1):
        eu, ev = (A + sgn * delta[0]) / 2, (B + sgn * delta[1]) / 2
        fu = (A - sgn * delta[0]) / (2 * d2)
        fv = (B - sgn * delta[1]) / (2 * d2)
        pp = quad_sqrt(eu, ev, d1)
        qq = quad_sqrt(fu, fv, d1)
        if pp is None or qq is None:
            continue
        for qs in (1, -1):
            cand = (pp[0], pp[1], qs * qq[0], qs * qq[1])
            if mul(cand, cand, d1, d2) == tuple(
                    Fraction(x) for x in alpha):
                return cand
    return None


# ---------- modular sieve masks (vectorised, cached) ----------
_MASK_CACHE = {}


def _vmul(x, y, d1, d2, p):
    a, b, c, e = x
    a2, b2, c2, e2 = y
    return ((a * a2 + d1 * b * b2 + d2 * c * c2
             + d1 * d2 * e * e2) % p,
            (a * b2 + b * a2 + d2 * (c * e2 + e * c2)) % p,
            (a * c2 + c * a2 + d1 * (b * e2 + e * b2)) % p,
            (a * e2 + e * a2 + b * c2 + c * b2) % p)


def mask_biquad(d1, d2, p):
    """mask[a,b,c,e] = N(f(y)) QR-or-0 mod p, y over residues mod p.
    Geometric series by binary block doubling: block (P,S),
    P=y^L, S=sum_{i<L} y^i; combine A then B: P=P_A P_B,
    S=S_A+P_A S_B.  f=1+4*y*S_37.  Cached: the y=0 control and
    the survivor sieve share each mask (first run recomputed all
    80 masks in the control and timed out EXIT:124 at 590s with
    7/8 fields done, genuine=0; same space/gate, only faster)."""
    key = (d1, d2, p)
    if key in _MASK_CACHE:
        return _MASK_CACHE[key]
    idx = np.arange(p, dtype=np.int64)
    Y = np.meshgrid(idx, idx, idx, idx, indexing='ij')
    one = np.ones_like(Y[0])
    zero = np.zeros_like(Y[0])
    # result block length 0; base block length 1: P=y, S=1
    rP = (one, zero, zero, zero)
    rS = (zero, zero, zero, zero)
    bP = tuple(Y)
    bS = (one, zero, zero, zero)
    n = 37
    while n:
        if n & 1:
            rS = tuple((rS[i] + _vmul(rP, bS, d1, d2, p)[i]) % p
                       for i in range(4))
            rP = _vmul(rP, bP, d1, d2, p)
        n >>= 1
        if n:
            bS = tuple((bS[i] + _vmul(bP, bS, d1, d2, p)[i]) % p
                       for i in range(4))
            bP = _vmul(bP, bP, d1, d2, p)
    ys = _vmul(tuple(Y), rS, d1, d2, p)   # y+...+y^37
    fa = (1 + 4 * ys[0]) % p
    fb = (4 * ys[1]) % p
    fc = (4 * ys[2]) % p
    fe = (4 * ys[3]) % p
    u = ((fa * fa + d1 * fb * fb) - d2 * (fc * fc + d1 * fe * fe)) % p
    v = (2 * fa * fb - d2 * 2 * fc * fe) % p
    norm = (u * u - d1 * v * v) % p
    qr = np.zeros(p, dtype=bool)
    qr[(np.arange(p) ** 2) % p] = True
    _MASK_CACHE[key] = qr[norm]
    return _MASK_CACHE[key]


def survivors(d1, d2):
    vals = np.arange(-H, H + 1)
    keep = np.ones((len(vals),) * 4, dtype=bool)
    for p in SIEVE_P:
        m = mask_biquad(d1, d2, p)
        keep &= m[np.ix_(vals % p, vals % p, vals % p, vals % p)]
    idx = np.argwhere(keep)
    return [tuple(int(vals[i]) for i in row) for row in idx]


# ---------- minpoly / interpolation over Q ----------
def solve_rat(mat, rhs):
    """Exact Fraction Gaussian elimination, square nonsingular."""
    n = len(rhs)
    aug = [list(mat[i]) + [rhs[i]] for i in range(n)]
    for col in range(n):
        piv = next(i for i in range(col, n) if aug[i][col] != 0)
        aug[col], aug[piv] = aug[piv], aug[col]
        pv = aug[col][col]
        aug[col] = [x / pv for x in aug[col]]
        for i in range(n):
            if i != col and aug[i][col] != 0:
                f = aug[i][col]
                aug[i] = [x - f * y for x, y in zip(aug[i], aug[col])]
    return [aug[i][n] for i in range(n)]


def powers_coords(y, d1, d2, upto):
    out = []
    power = (Fraction(1), Fraction(0), Fraction(0), Fraction(0))
    yf = tuple(Fraction(x) for x in y)
    for _ in range(upto + 1):
        out.append(power)
        power = mul(power, yf, d1, d2)
    return out


def minpoly_v(y, x_sqrt, d1, d2):
    """u=minpoly(y) deg4 (int coeffs low->high), v cubic with v(y)=X."""
    pw = powers_coords(y, d1, d2, 4)
    # u: y^4 = -(u0+u1 y+u2 y^2+u3 y^3); columns are coords of y^i
    mat = [[pw[j][i] for j in range(4)] for i in range(4)]
    sol = solve_rat(mat, list(pw[4]))
    u = [-s for s in sol] + [Fraction(1)]
    assert all(c.denominator == 1 for c in u), u
    v = solve_rat(mat, list(x_sqrt))
    # verify v(y)=X and u(y)=0 in K
    acc = (Fraction(0),) * 4
    for coeff, p in zip(v, pw):
        acc = tuple(acc[i] + coeff * p[i] for i in range(4))
    assert acc == tuple(x_sqrt), (acc, x_sqrt)
    acc = (Fraction(0),) * 4
    for coeff, p in zip(u, pw + [pw[4]]):
        acc = tuple(acc[i] + coeff * p[i] for i in range(4))
    assert acc == (Fraction(0),) * 4, acc
    return [int(c) for c in u], v


def divides_rat(u, v):
    """u monic deg4 int, v Fraction coeffs deg<4: u | v^2-f over Q?"""
    f = [Fraction(1)] + [Fraction(4)] * 37
    diff = [Fraction(0)] * 38
    for i, x in enumerate(v):
        for j, y in enumerate(v):
            diff[i + j] += x * y
    for i, c in enumerate(f):
        diff[i] -= c
    a = diff[:]
    for k in range(len(a) - 1, 3, -1):
        c = a[k]
        if c:
            for j in range(5):
                a[k - 4 + j] -= c * u[j]
    return all(x == 0 for x in a[:4])


def main():
    # ---- controls ----
    for d1, d2 in FIELDS:
        assert f_eval((0, 0, 0, 0), d1, d2) == (1, 0, 0, 0)
        assert f_eval((-1, 0, 0, 0), d1, d2) == (-3, 0, 0, 0)
        assert f_eval((1, 0, 0, 0), d1, d2) == (149, 0, 0, 0)
    # planted square + mutation, in (2,3) and (-3,5)
    for d1, d2 in [(2, 3), (-3, 5)]:
        z = (2, -1, 3, 1)
        alpha = mul(z, z, d1, d2)
        got = sqrt_K(alpha, d1, d2)
        assert got is not None
        assert mul(got, got, d1, d2) == tuple(Fraction(x) for x in alpha)
        mut = (alpha[0] + 1,) + alpha[1:]
        assert sqrt_K(mut, d1, d2) is None, (d1, d2, mut)
        # norm: tower vs conjugate product
        y = (3, -2, 1, 2)
        al = f_eval(y, d1, d2)
        prod = (1, 0, 0, 0)
        for s1 in (1, -1):
            for s2 in (1, -1):
                conj = (al[0], s1 * al[1], s2 * al[2], s1 * s2 * al[3])
                prod = mul(prod, conj, d1, d2)
        assert prod == (norm_K(al, d1, d2), 0, 0, 0), (prod, al)
    # synthetic minpoly/interpolation
    u_syn, v_syn = minpoly_v((1, 1, 1, 0),
                             (Fraction(2), Fraction(-1),
                              Fraction(3), Fraction(1)), 2, 3)
    assert len(u_syn) == 5 and u_syn[4] == 1
    log(f'control planted=1 mutation=1 norm=1 minpoly_u={u_syn} '
        f'v={v_syn}')
    # sieve no false negative at y=0
    for d1, d2 in FIELDS:
        for p in SIEVE_P:
            assert mask_biquad(d1, d2, p)[0, 0, 0, 0], (d1, d2, p)
    log('control sieve_no_false_neg_y0=1')

    sl, base_local, base_kernel = c33.build_base(19)
    assert (sl.ker_dim, oc.f2_rank(base_kernel)) == (6, 5)
    assert m239.annihilator(base_kernel, sl.ker_dim) == [[0, 0, 0, 0, 1, 1]]
    log(f'base rank=5/6 annihilator=c5+c6 d0={base_kernel[0]} '
        f'phi_d0={(base_kernel[0][4] + base_kernel[0][5]) % 2}')

    tested = 0
    surv_total = 0
    subfield = []       # (field, y)
    genuine = {}        # u tuple -> (field, y, v, kernel, phi)
    for d1, d2 in FIELDS:
        pts = survivors(d1, d2)
        tested += (2 * H + 1) ** 4
        surv_total += len(pts)
        hits_here = 0
        for y in pts:
            alpha = f_eval(y, d1, d2)
            nrm = norm_K(alpha, d1, d2)
            if nrm < 0:
                continue
            rn = isqrt(nrm)
            if rn * rn != nrm:
                continue
            sq = sqrt_K(alpha, d1, d2)
            if sq is None:
                continue
            hits_here += 1
            nz = sum(1 for x in y[1:] if x != 0)
            if nz <= 1:
                subfield.append(((d1, d2), y))
                continue
            u, v = minpoly_v(y, sq, d1, d2)
            assert divides_rat(u, v), ((d1, d2), y, u, v)
            key = tuple(u)
            if key in genuine:
                continue
            local, kernel = sl.coords_of_beta(
                [Fraction(c) for c in m239.beta_of_u_int(sl, u)])
            assert kernel is not None, ((d1, d2), y, u, 'outside kernel')
            phi = (kernel[4] + kernel[5]) % 2
            genuine[key] = ((d1, d2), y, v, kernel, phi)
            print(f'HIT field=({d1},{d2}) y={y} u={u} v={v} '
                  f'kernel_coords={kernel} phi={phi}', flush=True)
        log(f'field=({d1},{d2}) survivors={len(pts)} '
            f'exact_hits={hits_here} subfield_cum={len(subfield)} '
            f'genuine_cum={len(genuine)}')

    # calibration completeness
    for d1, d2 in FIELDS:
        assert ((d1, d2), (0, 0, 0, 0)) in subfield, (d1, d2)
        has_m3 = (d1 == -3 or d2 == -3 or d1 * d2 == -3)
        assert (((d1, d2), (-1, 0, 0, 0)) in subfield) == has_m3, (d1, d2)
    assert ((-3, 149), (1, 0, 0, 0)) in subfield
    log(f'calibration subfield_hits={len(subfield)} '
        f'sample={subfield[:12]}')

    raising = [g for g in genuine.values() if g[4] == 1]
    span_after = oc.f2_rank(base_kernel + [g[3] for g in raising]) \
        if raising else 5
    print(f'RESULT moonshot264 fields={len(FIELDS)} H={H} '
          f'tested={tested} sieve_survivors={surv_total} '
          f'subfield_hits={len(subfield)} genuine_hits={len(genuine)} '
          f'genuine_phi1={len(raising)} span=5/6->{span_after}/6 '
          f'verdict={"LIVE" if raising else "KILLED"} '
          f'isoUsed=0 kerDimUpper=6 delta_paid=0 closes=0 grh=1',
          flush=True)
    print(f'EXIT:0 elapsed={time.time() - T0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
