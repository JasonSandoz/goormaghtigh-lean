#!/usr/bin/env python3
"""Moonshot256 (lane128-9): quadratic-field point trace at C19.

Mechanism (new): search for points on C19: X^2 = f(y),
f = 1 + 4y + ... + 4y^37, over quadratic fields Q(sqrt(d))
(incl. Eisenstein integers Z[omega], d=-3 in the ring-of-integers
basis, natural for x^2+x+1 = Norm form), with y = a + b*sqrt(d)
resp. a + b*omega, |a|,|b| <= 1500.  If f(y) is a square in the
quadratic field, (y,X) is a quadratic point; its Galois trace
divisor (y,X) + (y',X') - 2*inf is a rational divisor class with
Mumford u = (Y-y)(Y-y') monic quadratic (coeffs up to ~1e6, far
outside every u-box / v-box in the territory ledger), v linear
rational interpolating X,X'.  phi = c5+c6 = 1 would be the missing
C19 generator (span 5/6, gap c5+c6=1, isoUsed=0, kerDimUpper=6,
GRH=1 per STATUS lane124+125+126 fold; crack33 import banner
isoUsed=1/kerDimUpper=7 is stale, superseded).

Distinctness: moonshot240 = v-first over Q(sqrt(d)) (v polynomial
over the quadratic field, norm factors degree ~72); 239/241/245 =
rational v-first; orbit divisors = cyclotomic u=Phi_d; u-boxes =
deg<=17 coeff<=3 etc.  No prior lane searches quadratic *points*
(y in a quadratic field, f(y) square there) and traces them:
grep 'quadratic point|symmetric square|trace divisor' over
drafts/*.md + theories{,2} hits only 240's title and an unrelated
theories2/t01 aside.  b=0 hits are calibration only: y rational,
trace = div(Y-a) principal (X irrational) or 2P (X rational),
phi forced 0.  Genuine hits require b != 0.

Exact square test in Q(sqrt(d)): alpha=A+B*sqrt(d) is a square
iff N(alpha)=A^2-dB^2 is a rational square n^2 and
Tr(alpha)+2n or Tr(alpha)-2n is a rational square s^2 (s=2p for
sqrt=p+q*sqrt(d), q=B/s; s=0 case p=0, alpha=d*q^2 handled);
constructed sqrt is verified by exact squaring.  Eisenstein:
alpha=A+B*omega, N=A^2-AB+B^2, Tr=2A-B, sqrt=p+q*omega,
s=2p-q, q=B/s, p=(s+q)/2, verified exact; s=0 case alpha=-3p^2.
Sieve (exact filter, no false negatives): N(f(y)) a square in Z
implies N(f(y)) mod p is a quadratic residue or 0 for every prime
p; residue-class masks mod p in {5,...,43} (12 primes) are
computed exactly in the ring mod p and broadcast over the grid.
Survivors get the exact test.  Any genuine hit: u | v^2-f exact
rational division, full Slice kernel coords, phi, span recompute.

Pre-registered: LIVE iff a genuine (b!=0) hit has phi=1;
KILLED (for this height/field space) iff none.  delta_paid=0,
closes=0 either way; a hit still owes saturation/Coleman/delta.
No commit/push, no local Lean, no Magma.  Scope drafts/moonshot256*.

RESULT template: RESULT moonshot256 fields=<n> grid=<g> tested=<t>
sieve_survivors=<s> calib_b0_hits=<c> genuine_hits=<h>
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
H = 1500
DS = [-3, -1, 2, 3, 5, 6, 7, 10, 13, 17, 19, 37, 149]
SIEVE_P = [5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43]


def log(msg):
    print(f'[{time.time() - T0:7.1f}s] {msg}', flush=True)


# ---------- exact ring arithmetic ----------
def f_quad(a, b, d):
    """f(a+b*sqrt(d)) = A+B*sqrt(d), exact integers."""
    # power = y^i, total = sum_{i=1}^{37} y^i
    pa, pb = 1, 0
    ta, tb = 0, 0
    for _ in range(37):
        pa, pb = pa * a + d * pb * b, pa * b + pb * a
        ta += pa
        tb += pb
    return 1 + 4 * ta, 4 * tb


def f_eis(a, b):
    """f(a+b*omega) = A+B*omega, omega^2=-1-omega, exact."""
    pa, pb = 1, 0
    ta, tb = 0, 0
    for _ in range(37):
        # (pa+pb*w)(a+b*w) = (pa*a-pb*b) + (pa*b+pb*a-pb*b) w
        pa, pb = pa * a - pb * b, pa * b + pb * a - pb * b
        ta += pa
        tb += pb
    return 1 + 4 * ta, 4 * tb


def rat_sqrt(fr):
    """sqrt of Fraction >=0 if rational square, else None."""
    if fr < 0:
        return None
    n, dn = isqrt(fr.numerator), isqrt(fr.denominator)
    if n * n == fr.numerator and dn * dn == fr.denominator:
        return Fraction(n, dn)
    return None


def sqrt_quad(A, B, d):
    """(p,q) Fractions with (p+q*sqrt(d))^2=A+B*sqrt(d), or None."""
    if A == 0 and B == 0:
        return Fraction(0), Fraction(0)
    N = A * A - d * B * B
    if N < 0:
        return None
    n = isqrt(N)
    if n * n != N:
        return None
    for s2 in (2 * A + 2 * n, 2 * A - 2 * n):
        s = rat_sqrt(Fraction(s2))
        if s is None:
            continue
        if s > 0:
            p, q = s / 2, Fraction(B) / s
        elif B == 0:
            q = rat_sqrt(Fraction(A, d))
            if q is None:
                continue
            p = Fraction(0)
        else:
            continue
        if p * p + d * q * q == A and 2 * p * q == B:
            return p, q
    return None


def sqrt_eis(A, B):
    """(p,q) Fractions with (p+q*omega)^2=A+B*omega, or None."""
    if A == 0 and B == 0:
        return Fraction(0), Fraction(0)
    N = A * A - A * B + B * B
    n = isqrt(N)
    if n * n != N:
        return None
    tr = 2 * A - B
    for s2 in (tr + 2 * n, tr - 2 * n):
        s = rat_sqrt(Fraction(s2))
        if s is None:
            continue
        if s > 0:
            q = Fraction(B) / s
            p = (s + q) / 2
        elif B == 0:
            p = rat_sqrt(Fraction(-A, 3))
            if p is None:
                continue
            q = 2 * p
        else:
            continue
        if p * p - q * q == A and 2 * p * q - q * q == B:
            return p, q
    return None


# ---------- modular sieve masks ----------
def mask_quad(d, p):
    """mask[a%p, b%p] = N(f(a+b*sqrt(d))) QR-or-0 mod p."""
    qr = {(x * x) % p for x in range(p)}
    mask = np.zeros((p, p), dtype=bool)
    for a in range(p):
        for b in range(p):
            pa, pb, ta, tb = 1, 0, 0, 0
            for _ in range(37):
                pa, pb = (pa * a + d * pb * b) % p, (pa * b + pb * a) % p
                ta = (ta + pa) % p
                tb = (tb + pb) % p
            A, B = (1 + 4 * ta) % p, (4 * tb) % p
            mask[a, b] = ((A * A - d * B * B) % p) in qr
    return mask


def mask_eis(p):
    qr = {(x * x) % p for x in range(p)}
    mask = np.zeros((p, p), dtype=bool)
    for a in range(p):
        for b in range(p):
            pa, pb, ta, tb = 1, 0, 0, 0
            for _ in range(37):
                pa, pb = (pa * a - pb * b) % p, \
                    (pa * b + pb * a - pb * b) % p
                ta = (ta + pa) % p
                tb = (tb + pb) % p
            A, B = (1 + 4 * ta) % p, (4 * tb) % p
            mask[a, b] = ((A * A - A * B + B * B) % p) in qr
    return mask


def survivors(mask_fn):
    """Grid points (a,b), |a|,|b|<=H, passing all sieve primes."""
    vals = np.arange(-H, H + 1)
    keep = np.ones((len(vals), len(vals)), dtype=bool)
    for p in SIEVE_P:
        m = mask_fn(p)
        keep &= m[np.ix_(vals % p, vals % p)]
    idx = np.argwhere(keep)
    return [(int(vals[i]), int(vals[j])) for i, j in idx]


# ---------- rational poly division check ----------
def divides_rat(u, v):
    """u monic integer deg2, v Fraction coeffs: u | v^2-f over Q?"""
    f = [Fraction(1)] + [Fraction(4)] * 37
    diff = [Fraction(0)] * 38
    for i, x in enumerate(v):
        for j, y in enumerate(v):
            diff[i + j] += x * y
    for i, c in enumerate(f):
        diff[i] -= c
    a = diff[:]
    for k in range(len(a) - 1, 1, -1):
        c = a[k]
        if c:
            a[k] -= c * u[2]
            a[k - 1] -= c * u[1]
            a[k - 2] -= c * u[0]
    return a[0] == 0 and a[1] == 0


def main():
    # self-tests: square test positive/negative/mutation
    assert sqrt_quad(9 + 5 * 4, 2 * 3 * 2, 5) == (3, 2)      # (3+2sqrt5)^2
    assert sqrt_quad(2, 1, 5) is None                        # N=-1
    assert sqrt_quad(-3, 0, -3) == (0, 1)                    # sqrt(-3)
    assert sqrt_quad(149, 0, 149) == (0, 1)
    assert sqrt_quad(30, 0, 5) is None                       # 30, 6 nonsq
    # (2+3w)^2 = 4-9 + (12-9)w = -5+3w
    assert sqrt_eis(-5, 3) == (2, 3)
    assert sqrt_eis(2, 1) is None                            # N=3
    assert sqrt_eis(-3, 0) == (1, 2)                         # (1+2w)^2=-3
    # f evaluations at rational points
    assert f_quad(0, 0, 5) == (1, 0)
    assert f_quad(-1, 0, -3) == (-3, 0)
    assert f_quad(1, 0, 149) == (149, 0)
    assert f_eis(-1, 0) == (-3, 0)
    # sieve mask has no false negative on known hits
    for d in DS:
        for p in SIEVE_P:
            assert mask_quad(d, p)[0, 0], (d, p)             # a=b=0, N=1
    log('self_test square_test=1 f_eval=1 sieve_no_false_neg_a0=1')

    sl, base_local, base_kernel = c33.build_base(19)
    assert (sl.ker_dim, oc.f2_rank(base_kernel)) == (6, 5)
    assert m239.annihilator(base_kernel, sl.ker_dim) == [[0, 0, 0, 0, 1, 1]]
    log(f'base rank=5/6 annihilator=c5+c6 d0={base_kernel[0]} '
        f'phi_d0={(base_kernel[0][4] + base_kernel[0][5]) % 2}')

    tested = 0
    surv_total = 0
    calib = []          # b=0 hits (field, a)
    genuine = {}        # u tuple -> (field, a, b, v, kernel, phi)
    fields = [('Q(sqrt(%d))' % d, d) for d in DS] + [('Q(omega)', None)]
    for name, d in fields:
        if d is None:
            pts = survivors(mask_eis)
        else:
            pts = survivors(lambda p, d=d: mask_quad(d, p))
        tested += (2 * H + 1) ** 2
        surv_total += len(pts)
        hits_here = 0
        for a, b in pts:
            if d is None:
                A, B = f_eis(a, b)
                sq = sqrt_eis(A, B)
            else:
                A, B = f_quad(a, b, d)
                sq = sqrt_quad(A, B, d)
            if sq is None:
                continue
            hits_here += 1
            if b == 0:
                calib.append((name, a))
                continue
            p_, q_ = sq
            if d is None:
                u = [a * a - a * b + b * b, -(2 * a - b), 1]
            else:
                u = [a * a - d * b * b, -2 * a, 1]
            slope = q_ / b
            beta = p_ - q_ * a / b
            v = [beta, slope]
            assert divides_rat(u, v), (name, a, b, u, v)
            key = tuple(u)
            if key in genuine:
                continue
            local, kernel = sl.coords_of_beta(
                [Fraction(c) for c in m239.beta_of_u_int(sl, u)])
            assert kernel is not None, (name, a, b, u, 'outside kernel')
            phi = (kernel[4] + kernel[5]) % 2
            genuine[key] = (name, a, b, v, kernel, phi)
            print(f'HIT field={name} a={a} b={b} u={u} v={v} '
                  f'kernel_coords={kernel} phi={phi}', flush=True)
        log(f'field={name} survivors={len(pts)} exact_hits={hits_here} '
            f'calib_cum={len(calib)} genuine_cum={len(genuine)}')

    # calibration completeness: a=0 every field; a=-1 d=-3/Eis; a=1 d=149
    assert all(any(nm == name and a == 0 for nm, a in calib)
               for name, _ in fields), calib
    assert ('Q(sqrt(-3))', -1) in calib and ('Q(omega)', -1) in calib
    assert ('Q(sqrt(149))', 1) in calib
    raising = [g for g in genuine.values() if g[5] == 1]
    span_after = oc.f2_rank(base_kernel + [g[4] for g in raising]) \
        if raising else 5
    print(f'RESULT moonshot256 fields={len(fields)} grid={2 * H + 1} '
          f'tested={tested} sieve_survivors={surv_total} '
          f'calib_b0_hits={len(calib)} genuine_hits={len(genuine)} '
          f'genuine_phi1={len(raising)} span=5/6->{span_after}/6 '
          f'verdict={"LIVE" if raising else "KILLED"} '
          f'isoUsed=0 kerDimUpper=6 delta_paid=0 closes=0 grh=1',
          flush=True)
    print(f'EXIT:0 elapsed={time.time() - T0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
