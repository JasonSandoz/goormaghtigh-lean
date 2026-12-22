#!/usr/bin/env python3
"""Moonshot260 (lane129): cyclotomic-field point trace at C19 over Q(zeta19).

State: head 8d69180 at brief (shared tree may move; no reset/checkout).
H2 OPEN, closes=0, delta_paid=t9 only, C19 span 5/6 gap c5+c6=1
(indices 4,5), isoUsed=0, kerDimUpper=6, GRH=1 (STATUS lane127+128
fold).  Scope only drafts/lane129_moonshot260.{py,md}.  No commit/push/
dispatch, no local Lean, no Magma, caps frozen (H=2500 grid below).

Mechanism (new search space): points on C19: X^2 = f(y),
f = 1 + 4y + ... + 4y^37, over the cyclotomic field K = Q(zeta),
zeta = zeta19, with y = a + b*zeta, |a|,|b| <= 2500, b != 0.
[K:Q] = 18 = genus(C19).  If f(y) is a square in K, (y,X) is a
K-point; its Galois trace divisor is rational of degree 18 with
Mumford u = minpoly(a+b*zeta) = sum_{i=0}^{18} b^{18-i} (Y-a)^i
(coefficients up to ~2500^18 ~ 10^61, far outside every u-box /
v-box in the territory ledger), v of degree <= 17 interpolating X
at the conjugates.  phi = c5+c6 = 1 would be the missing C19
generator (span 5/6 -> 6/6).

Distinctness (grepped first): moonshot256 = quadratic-field points
(deg-2 trace), 258 = pure cubic-field points (deg-3), 264 (parallel
lane129, RUNNING at brief) = biquadratic V4 points (deg-4);
239/241/245/251/252mod4 = rational v-first; orbit divisors =
y = zeta_d itself (u = Phi_d, a single point, not a 2-parameter
family in Q(zeta19)); 240 = quadratic-v norm/trace.  Grep
'cyclotomic.*point|point.*cyclotomic|zeta19|Q(zeta' over
drafts/*.md hits only field-design asides (b2b_b3_field_design,
branchA_landscape, status_1850, swarm104_paper3c), no cyclotomic
point-trace search.  b=0 is calibration only (y rational; trace is
18P or 9*div(y-a), phi forced 0) and is excluded from the genuine
grid.  Note f(zeta) = -3 exactly (R38(zeta)=0 since zeta^19=1), and
-3 is NOT a square in K (unique quadratic subfield Q(sqrt19)), so
(a,b)=(0,+-1) is a norm-square non-hit control: norm alone does not
decide squareness, hence the exact stage below.

Exactness: sieve is a filter with no false negatives (f(y) square in
K => N_{K/Q}(f(y)) a square in Z => N mod p is QR-or-0 for every
prime p).  N(a,b) mod p = Res_y(Phi19(y), f(a+by)) mod p (Phi19
monic), computed by exact polynomial resultant over F_p for the
11 sieve primes p <= 43, p != 19 (p=19 is vacuous: Phi19 = (y-1)^18
mod 19, norm = f(a+b)^18).  Survivors get a second exact filter at
primes ell = 1 mod 19 (zeta19 in F_ell, norm = product over the 18
conjugates in F_ell, vectorised).  Final survivors get the EXACT
integer norm (Bareiss determinant of the multiplication-by-alpha
matrix in the basis 1,zeta,...,zeta^17, alpha = f(a+b*zeta) computed
in exact ring arithmetic) and an isqrt test: norm nonsquare is an
exact proof f(y) is not a square in K.  Any norm-square survivor
goes to a Sage/PARI sqrt finder (subprocess, PATH set for gap);
a returned sqrt is verified by exact squaring in our own ring
arithmetic, and any hit then gets u | v^2-f exact rational division,
full Slice kernel coords, phi, and span recompute.  If a norm-square
survivor cannot be resolved by the finder, it is counted unresolved
and the verdict is INCONCLUSIVE, never KILLED.

PRE-REGISTERED GATE (written before running): LIVE iff a genuine
(b != 0) hit has a verified sqrt in K with phi=1 and span recompute
5/6 -> 6/6; KILLED (for this height/field space) iff no genuine
phi=1 hit and zero unresolved norm-square survivors; INCONCLUSIVE
iff unresolved > 0 and no phi=1 hit.  Controls must pass or the run
is void (assert): resultant vs exact norm at (2,3) for all sieve
primes; alpha(0,1) = alpha(-1,0) = -3, alpha(0,0) = 1 exactly;
planted square (1+zeta)^2 recovered by exact ring squaring and its
mutation rejected; sieve masks contain (0,0) and (0,1) (no false
negative on norm-square points); extra-prime filter passes (0,0),
(0,1); base span rank 5/6 with annihilator exactly c5+c6.
delta_paid=0, closes=0 either way; a hit still owes
saturation/Coleman/delta.  No commit/push/dispatch/local Lean/Magma.

Run: python3 drafts/lane129_moonshot260.py
"""
import os
import subprocess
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
H = 2500
SIEVE_P = [5, 7, 11, 13, 17, 23, 29, 31, 37, 41, 43]
N_EXTRA = 14          # primes ell = 1 mod 19 for the second filter
CHECKS = []


def log(msg):
    print(f'[{time.time() - T0:7.1f}s] {msg}', flush=True)


def check(name, ok, detail=''):
    CHECKS.append((name, bool(ok)))
    print(f'check {name:36s} {"PASS" if ok else "FAIL"} {detail}',
          flush=True)
    assert ok, name


# ---------- exact ring arithmetic in K = Q(zeta19), basis zeta^0..17
def alpha_coeffs(a, b):
    """f(a+b*zeta) coeffs in basis 1..zeta^17, exact integers.

    Computed in the cyclic representation Z[zeta]/(zeta^19-1), then
    converted via 1+zeta+...+zeta^18 = 0 (subtract coeff of zeta^18).
    """
    cyc = [0] * 19
    pw = [0] * 19
    pw[0] = 1
    for _ in range(37):
        npw = [0] * 19
        for j in range(19):
            if pw[j]:
                npw[j] += pw[j] * a
                npw[(j + 1) % 19] += pw[j] * b
        pw = npw
        for j in range(19):
            cyc[j] += 4 * pw[j]
    cyc[0] += 1
    return [cyc[i] - cyc[18] for i in range(18)]


def ring_mul(u, v):
    """Product in K, coeffs (int/Fraction) in basis zeta^0..17."""
    c = [Fraction(0)] * 35
    for i, x in enumerate(u):
        if x:
            for j, y in enumerate(v):
                if y:
                    c[i + j] += Fraction(x) * Fraction(y)
    for i in range(34, 18, -1):        # zeta^19 = 1
        c[i - 19] += c[i]
    for j in range(18):                # zeta^18 = -(1+...+zeta^17)
        c[j] -= c[18]
    return c[:18]


def norm_exact(al):
    """N_{K/Q}(alpha) exact: Bareiss det of multiplication matrix."""
    cyc = list(al) + [0]
    M = [[0] * 18 for _ in range(18)]
    for i in range(18):
        sh = [cyc[(j - i) % 19] for j in range(19)]
        for j in range(18):
            M[j][i] = sh[j] - sh[18]
    n, prev, sign = 18, 1, 1
    A = [row[:] for row in M]
    for k in range(n - 1):
        if A[k][k] == 0:
            piv = next((r for r in range(k + 1, n) if A[r][k] != 0),
                       None)
            if piv is None:
                return 0
            A[k], A[piv] = A[piv], A[k]
            sign = -sign
        for i in range(k + 1, n):
            for j in range(k + 1, n):
                A[i][j] = (A[i][j] * A[k][k]
                           - A[i][k] * A[k][j]) // prev
            A[i][k] = 0
        prev = A[k][k]
    return sign * A[n - 1][n - 1]


# ---------- resultant over F_p (norm mod p) ----------
def _trim(a):
    while a and a[-1] == 0:
        a.pop()
    return a


def _poly_mod(a, b, p):
    a = a[:]
    inv = pow(b[-1], -1, p)
    while len(a) >= len(b) and a:
        k = len(a) - len(b)
        c = a[-1] * inv % p
        for i in range(len(b)):
            a[k + i] = (a[k + i] - c * b[i]) % p
        _trim(a)
    return a


def resultant_modp(a, b, p):
    a = _trim([x % p for x in a])
    b = _trim([x % p for x in b])
    if not a or not b:
        return 0
    if len(a) < len(b):
        r = resultant_modp(b, a, p)
        return (-r) % p if (len(a) - 1) * (len(b) - 1) % 2 else r
    if len(b) == 1:
        return pow(b[0], len(a) - 1, p)
    r = _poly_mod(a, b, p)
    if not r:
        return 0
    val = (pow(b[-1], (len(a) - 1) - (len(r) - 1), p)
           * resultant_modp(b, r, p)) % p
    if (len(a) - 1) * (len(b) - 1) % 2:
        val = (-val) % p
    return val


def norm_modp(a, b, p):
    """N(f(a+b*zeta)) mod p = Res_y(Phi19(y), f(a+by)) mod p."""
    g = [0] * 38
    pw = [1]
    for _ in range(37):
        pw2 = [0] * (len(pw) + 1)
        for j, c in enumerate(pw):
            pw2[j] = (pw2[j] + c * a) % p
            pw2[j + 1] = (pw2[j + 1] + c * b) % p
        pw = pw2
        for j, c in enumerate(pw):
            g[j] = (g[j] + 4 * c) % p
    g[0] = (g[0] + 1) % p
    return resultant_modp([1] * 19, g, p)


def sieve_mask(p):
    qr = {(x * x) % p for x in range(p)}
    mask = np.zeros((p, p), dtype=bool)
    for a in range(p):
        for b in range(p):
            mask[a, b] = norm_modp(a, b, p) in qr
    return mask


# ---------- second filter: primes ell = 1 mod 19, vectorised ----------
def extra_primes(n):
    out, m = [], 191
    while len(out) < n:
        if (m - 1) % 19 == 0 and all(m % q for q in range(2, isqrt(m) + 1)):
            out.append(m)
        m += 1
    return out


def powmod_vec(base, e, mod):
    out = np.ones_like(base)
    b = base % mod
    while e:
        if e & 1:
            out = out * b % mod
        b = b * b % mod
        e >>= 1
    return out


def extra_filter(pts, primes):
    """Keep pts whose norm is QR-or-0 mod every ell in primes."""
    if not pts:
        return pts
    A = np.array([a for a, _ in pts], dtype=np.int64)
    B = np.array([b for _, b in pts], dtype=np.int64)
    keep = np.ones(len(pts), dtype=bool)
    for ell in primes:
        w = next(pow(h, (ell - 1) // 19, ell) for h in range(2, 100)
                 if pow(h, (ell - 1) // 19, ell) != 1)
        powers = np.array([pow(w, k, ell) for k in range(1, 19)],
                          dtype=np.int64)
        Y = (A[:, None] + B[:, None] * powers[None, :]) % ell
        acc = np.full(Y.shape, 4, dtype=np.int64)
        for _ in range(36):
            acc = (acc * Y + 4) % ell
        F = (acc * Y + 1) % ell
        norm = np.ones(len(pts), dtype=np.int64)
        for k in range(18):
            norm = norm * F[:, k] % ell
        leg = powmod_vec(norm, (ell - 1) // 2, ell)
        keep &= (leg == 0) | (leg == 1)
        log(f'extra ell={ell} survivors={int(keep.sum())}')
        if not keep.any():
            break
    return [pts[i] for i in range(len(pts)) if keep[i]]


# ---------- Sage sqrt finder (only for norm-square survivors) ----------
def sage_sqrt(al):
    """Return (status, coeffs): status in {square, nonsquare, unresolved}.

    coeffs are Fractions in basis zeta^0..17, verified by caller.
    """
    sage_py = os.path.expanduser('~/miniforge3/envs/sage/bin/python')
    if not os.path.exists(sage_py):
        return 'unresolved', None
    script = (
        "from sage.all import NumberField, PolynomialRing, QQ\n"
        "R=PolynomialRing(QQ,'y'); y=R.gen()\n"
        "phi=sum(y**i for i in range(19))\n"
        "K=NumberField(phi,'z'); z=K.gen()\n"
        f"al={list(al)!r}\n"
        "alpha=sum(c*z**i for i,c in enumerate(al))\n"
        "print('ISSQUARE', int(alpha.is_square()))\n"
        "if alpha.is_square():\n"
        "    s=alpha.sqrt()\n"
        "    cs=list(s.polynomial().coefficients(sparse=False))\n"
        "    cs=cs+[0]*(18-len(cs))\n"
        "    print('SQRT', ','.join(str(c) for c in cs[:18]))\n"
    )
    env = dict(os.environ)
    env['PATH'] = (os.path.expanduser('~/miniforge3/envs/sage/bin')
                   + ':' + env.get('PATH', ''))
    try:
        out = subprocess.run([sage_py, '-c', script], capture_output=True,
                             text=True, timeout=300, env=env)
    except Exception as e:                       # noqa: BLE001
        log(f'sage finder exception {e!r}')
        return 'unresolved', None
    if out.returncode != 0:
        log(f'sage finder rc={out.returncode} err={out.stderr[-300:]}')
        return 'unresolved', None
    lines = out.stdout.strip().splitlines()
    issq = [ln for ln in lines if ln.startswith('ISSQUARE')]
    if not issq:
        return 'unresolved', None
    if issq[0].split()[1] == '0':
        return 'nonsquare', None
    sqrt_lines = [ln for ln in lines if ln.startswith('SQRT')]
    if not sqrt_lines:
        return 'unresolved', None
    coeffs = [Fraction(s) for s in sqrt_lines[0].split()[1].split(',')]
    return 'square', coeffs


# ---------- hit construction ----------
def build_u_v(a, b, xcoeffs):
    """u = minpoly(a+b*zeta), v interpolating X (coeffs in zeta basis)."""
    from math import comb
    u = [0] * 19
    for i in range(19):
        coef = b ** (18 - i)
        for j in range(i + 1):
            u[j] += coef * comb(i, j) * (-a) ** (i - j)
    v = [Fraction(0)] * 18
    for jj, x in enumerate(xcoeffs):
        if not x:
            continue
        for j in range(jj + 1):
            v[j] += (Fraction(x) * comb(jj, j) * (-a) ** (jj - j)
                     / Fraction(b) ** jj)
    return u, v


def divides_rat(u, v):
    """u monic deg18 integer, v Fraction coeffs: u | v^2-f over Q?"""
    diff = [Fraction(0)] * 38
    for i, x in enumerate(v):
        for j, y in enumerate(v):
            diff[i + j] += x * y
    diff[0] -= 1
    for i in range(1, 38):
        diff[i] -= 4
    a = diff[:]
    for k in range(37, 17, -1):
        c = a[k]
        if c:
            for i in range(19):
                a[k - 18 + i] -= c * u[i]
    return all(x == 0 for x in a[:18])


def main():
    # ---- controls ----
    check('alpha(0,1)=-3', alpha_coeffs(0, 1) == [-3] + [0] * 17)
    check('alpha(-1,0)=-3', alpha_coeffs(-1, 0) == [-3] + [0] * 17)
    check('alpha(0,0)=1', alpha_coeffs(0, 0) == [1] + [0] * 17)
    check('norm(-3)=3^18', norm_exact([-3] + [0] * 17) == 3 ** 18)
    n23 = norm_exact(alpha_coeffs(2, 3))
    check('resultant=exact norm (2,3) all sieve p',
          all(norm_modp(2, 3, p) == n23 % p for p in SIEVE_P),
          f'norm_digits={len(str(abs(n23)))}')
    check('norm_modp(0,1)=(-3)^18',
          all(norm_modp(0, 1, p) == pow(-3, 18, p) for p in SIEVE_P))
    beta = [1, 1] + [0] * 16
    planted = ring_mul(beta, beta)
    check('planted (1+zeta)^2 exact',
          planted == [Fraction(1), Fraction(2), Fraction(1)]
          + [Fraction(0)] * 15)
    mutated = planted[:]
    mutated[0] += 1
    check('mutation rejected', ring_mul(beta, beta) != mutated)
    masks = {}
    for p in SIEVE_P:
        masks[p] = sieve_mask(p)
        assert masks[p][0, 0] and masks[p][0, 1], p
    check('sieve masks no false neg (0,0),(0,1)', True,
          'densities=' + ','.join(
              f'{p}:{masks[p].mean():.3f}' for p in SIEVE_P))
    primes_extra = extra_primes(N_EXTRA)
    check('extra filter passes (0,0),(0,1)',
          extra_filter([(0, 0), (0, 1)], primes_extra)
          == [(0, 0), (0, 1)], f'primes={primes_extra}')

    sl, base_local, base_kernel = c33.build_base(19)
    check('base span 5/6 annihilator c5+c6',
          sl.ker_dim == 6 and oc.f2_rank(base_kernel) == 5
          and m239.annihilator(base_kernel, sl.ker_dim)
          == [[0, 0, 0, 0, 1, 1]])

    # ---- sieve grid, b != 0 ----
    vals = np.arange(-H, H + 1)
    keep = np.ones((len(vals), len(vals)), dtype=bool)
    for p in SIEVE_P:
        keep &= masks[p][np.ix_(vals % p, vals % p)]
        log(f'sieve p={p} survivors={int(keep.sum())}')
    keep[:, H] = False                     # b = 0 calibration column
    idx = np.argwhere(keep)
    pts = [(int(vals[i]), int(vals[j])) for i, j in idx]
    tested = (2 * H + 1) ** 2 - (2 * H + 1)
    log(f'grid tested_b_nonzero={tested} sieve_survivors={len(pts)}')

    pts2 = extra_filter(pts, primes_extra)
    log(f'after extra filter survivors={len(pts2)}')

    # ---- exact norm stage ----
    norm_square = []
    for a, b in pts2:
        al = alpha_coeffs(a, b)
        N = norm_exact(al)
        if N >= 0 and isqrt(N) ** 2 == N:
            norm_square.append((a, b, al))
            log(f'NORM-SQUARE a={a} b={b} norm_digits='
                f'{len(str(abs(N)))}')
    log(f'exact stage done norm_square={len(norm_square)} '
        f'of {len(pts2)}')

    # ---- resolve norm-square survivors ----
    genuine = {}
    unresolved = 0
    nonsquare_resolved = 0
    for a, b, al in norm_square:
        status, xcoeffs = sage_sqrt(al)
        log(f'sage sqrt a={a} b={b} status={status}')
        if status == 'unresolved':
            unresolved += 1
            continue
        if status == 'nonsquare':
            nonsquare_resolved += 1
            continue
        # verified sqrt: exact squaring in our ring arithmetic
        assert ring_mul(xcoeffs, xcoeffs) == [Fraction(c) for c in al], \
            (a, b)
        u, v = build_u_v(a, b, xcoeffs)
        assert u[18] == 1 and divides_rat(u, v), (a, b)
        key = tuple(u)
        if key in genuine:
            continue
        local, kernel = sl.coords_of_beta(
            [Fraction(c) for c in m239.beta_of_u_int(sl, u)])
        assert kernel is not None, (a, b, 'outside kernel')
        phi = (kernel[4] + kernel[5]) % 2
        genuine[key] = (a, b, u, v, kernel, phi)
        print(f'HIT a={a} b={b} u={u} kernel_coords={kernel} '
              f'phi={phi}', flush=True)

    raising = [g for g in genuine.values() if g[5] == 1]
    span_after = (oc.f2_rank(base_kernel + [g[4] for g in raising])
                  if raising else 5)
    if raising:
        verdict = 'LIVE'
    elif unresolved:
        verdict = 'INCONCLUSIVE'
    else:
        verdict = 'KILLED'
    print(f'RESULT moonshot260 field=Q(zeta19) grid={2 * H + 1} '
          f'tested_b_nonzero={tested} sieve_survivors={len(pts)} '
          f'extra_survivors={len(pts2)} norm_square={len(norm_square)} '
          f'nonsquare_resolved={nonsquare_resolved} '
          f'unresolved={unresolved} genuine_hits={len(genuine)} '
          f'genuine_phi1={len(raising)} span=5/6->{span_after}/6 '
          f'verdict={verdict} isoUsed=0 kerDimUpper=6 delta_paid=0 '
          f'closes=0 grh=1', flush=True)
    print(f'EXIT:0 elapsed={time.time() - T0:.1f}s checks='
          f'{sum(ok for _, ok in CHECKS)}/{len(CHECKS)}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
