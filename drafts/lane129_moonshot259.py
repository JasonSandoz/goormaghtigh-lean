#!/usr/bin/env python3
"""Moonshot259 (lane129): cyclotomic-field point trace at C19.

State: head 8d69180, H2 OPEN, closes=0, delta_paid=t9 only,
C19 span 5/6, gap phi=c5+c6=1, isoUsed=0, kerDimUpper=6, GRH=1.

Mechanism (new): points (y,X) on C19: X^2=f(y), f=1+4y+...+4y^37,
with y in a cyclotomic field K=Q(zeta_d), Gal(K/Q) cyclic of order
phi(d) in {4,6,8,18}.  The Galois trace divisor sum_sigma (sigma y,
sigma X) - phi(d)*infty is Q-rational; its Mumford u is (a power of)
minpoly(y), degree phi(d)<=18, coefficients far outside u/v boxes.
phi(u)=1 would be the missing 6th generator.  Motivation: the known
orbit divisors are exactly the degenerate case y=zeta_d (d=5,7,35,
phi=0); this searches the neighbouring cyclotomic points, not just
the root of unity itself.

Distinctness (grepped): 256 quadratic-field point trace, 258 pure
cubic point trace, lane129_moonshot264 biquadratic V4 quartic trace
(running), 240 quadratic-v norm/trace, orbit divisors u=Phi_d
(y=zeta_d exactly).  No cyclotomic (C4/C6/C8/C18 Galois) point-trace
lane: grep 'cyclotomic point|point trace' over drafts/*.md hits only
256/258/264 titles.  d=8,12,24 (V4 / multiquadratic) excluded to stay
disjoint from 264.

Pre-registered space:
  A) y=sum_{i<phi(d)} c_i zeta_d^i, c_i in [-2,2] (d=5),
     c_i in [-1,1] (d=7,9,15);
  B) y=r+s*zeta_d, r,s in [-40,40], s!=0, d in {5,7,9,15,19}.
LIVE iff a survivor has f(y) a square in K (PARI nfeltissquare),
constructed v with u_full | v^2-f exactly, and phi=1.
KILLED (for this space) iff none.

Exact filter (no false negatives): f(y) square in K =>
N_{K/Q}(f(y)) is a perfect square in Z => for every prime p,
N mod p is QR-or-0.  For p=1 mod d, zeta_d in F_p and
N(f(y)) mod p = prod_{k in (Z/d)^x} f(sigma_k y) mod p, computed
exactly (numpy int64, values < p).  10 such primes per d.
Survivors get exact integer norm (Bareiss det of multiplication
matrix in Z[zeta]/(Phi_d)) + isqrt, then PARI nfeltissquare.
Controls: y=zeta_5, zeta_7 (orbit, f square, u=Phi_d, phi=0),
y=0 (u=Y, phi=0), mutation y=2*zeta_5 (exact norm nonsquare),
annihilator exactly [[0,0,0,0,1,1]] via crack33/moonshot239.
No Lean/commit/dispatch/Magma.  Only this file + .md written.
"""
import itertools, os, subprocess, sys, time
from fractions import Fraction
from math import gcd, isqrt

import numpy as np

REPO = '/home/hatch/workspace/goormaghtigh-lean'
sys.path.insert(0, REPO + '/drafts')
import crack33 as c33, moonshot239 as m239, orbit_coords as oc

GP = os.path.expanduser('~/miniforge3/envs/sage/bin/gp')
T0 = time.time()
def log(s): print(f'[{time.time()-T0:7.1f}s] {s}', flush=True)

F = [1] + [4] * 37          # f19 coeffs low->high

# ---------- cyclotomic ring Z[zeta]/(Phi_d), coeff vectors length phi ----------
def phi_deg(d): return len(oc.cyclo(d)) - 1

def ring_mul(a, b, mod):
    """mod = Phi_d coeffs low->high, monic. Exact integer arithmetic."""
    n = len(mod) - 1
    prod = [0] * (2 * n - 1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                if y: prod[i + j] += x * y
    for k in range(2 * n - 2, n - 1, -1):
        c = prod[k]
        if c:
            for i in range(n):
                prod[k - n + i] -= c * mod[i]
    return prod[:n]

def ring_f_of_y(y, mod):
    """alpha = f(y) in the ring, Horner. y = coeff vector."""
    n = len(mod) - 1
    alpha = [4] + [0] * (n - 1)
    for j in range(36, 0, -1):
        alpha = ring_mul(alpha, y, mod); alpha[0] += 4
    alpha = ring_mul(alpha, y, mod); alpha[0] += 1
    return alpha

def ring_norm(alpha, mod):
    """det of multiplication-by-alpha matrix, Bareiss exact."""
    n = len(mod) - 1
    cols = []
    basis = [1] + [0] * (n - 1)
    cur = basis[:]
    for _ in range(n):
        cols.append(ring_mul(alpha, cur, mod))
        cur = ring_mul(cur, [0, 1] + [0] * (n - 2) if n > 1 else [0], mod) \
            if n > 1 else cur
    M = [[cols[j][i] for j in range(n)] for i in range(n)]
    sign = 1; prev = 1
    for k in range(n - 1):
        if M[k][k] == 0:
            sw = next((i for i in range(k + 1, n) if M[i][k] != 0), None)
            if sw is None: return 0
            M[k], M[sw] = M[sw], M[k]; sign = -sign
        for i in range(k + 1, n):
            for j in range(k + 1, n):
                M[i][j] = (M[i][j] * M[k][k] - M[i][k] * M[k][j]) // prev
        prev = M[k][k]
    return sign * M[n - 1][n - 1]

def is_square_int(n):
    if n < 0: return False
    r = isqrt(n); return r * r == n

# ---------- mod-p QR filter, p = 1 mod d ----------
def primes_1_mod_d(d, count):
    out, k = [], 1
    while len(out) < count:
        p = k * d + 1; k += 1
        if p > 2 and all(p % q for q in range(2, isqrt(p) + 1)):
            out.append(p)
    return out

def zeta_in_fp(d, p):
    for g in range(2, p):
        z = pow(g, (p - 1) // d, p)
        if z != 1 and all(pow(z, e, p) != 1
                          for e in range(1, d) if d % e == 0):
            return z
    raise AssertionError((d, p))

def filter_candidates(d, Y):
    """Y: (N,phi) int array, y=sum c_i zeta^i. Keep rows whose
    N(f(y)) mod p is QR-or-0 for 10 primes p=1 mod d."""
    n = phi_deg(d)
    keep = np.ones(len(Y), dtype=bool)
    units = [k for k in range(1, d) if gcd(k, d) == 1]
    assert len(units) == n
    for p in primes_1_mod_d(d, 10):
        z = zeta_in_fp(d, p)
        Z = np.array([[pow(z, i * k, p) for k in units]
                      for i in range(n)], dtype=np.int64)   # (phi,phi)
        Yk = (Y[keep] % p) @ Z % p                          # sigma_k(y)
        acc = np.full(Yk.shape, 4, dtype=np.int64)
        for _ in range(36):
            acc = (acc * Yk + 4) % p
        acc = (acc * Yk + 1) % p                            # f(sigma_k y)
        norm_mod = np.prod(acc, axis=1) % p
        qr = np.zeros(p, dtype=bool)
        qr[(np.arange(p) ** 2) % p] = True
        sub = qr[norm_mod]
        idx = np.flatnonzero(keep)
        keep[idx[~sub]] = False
        if not keep.any(): break
    return keep

# ---------- candidate families ----------
def candidates(d):
    n = phi_deg(d); rows, tags = [], []
    if d == 5:
        for c in itertools.product(range(-2, 3), repeat=n):
            rows.append(c); tags.append(('A', c))
    if d in (7, 9, 15):
        for c in itertools.product((-1, 0, 1), repeat=n):
            rows.append(c); tags.append(('A', c))
    if d in (5, 7, 9, 15, 19):
        for r in range(-40, 41):
            for s in range(-40, 41):
                if s == 0: continue
                c = [0] * n; c[0] = r; c[1] = s
                rows.append(tuple(c)); tags.append(('B', (r, s)))
    return np.array(rows, dtype=np.int64), tags

# ---------- PARI square test in K ----------
def pari_square(d, alpha):
    """alpha coeff vector in basis 1,zeta,...; returns sqrt vector or None."""
    mod = oc.cyclo(d)
    poly = '+'.join(f'({c})*x^{i}' for i, c in enumerate(mod) if c)
    elt = '+'.join(f'({c})*x^{i}' for i, c in enumerate(alpha) if c) or '0'
    script = (f'nf=nfinit({poly});\n'
              f'print(nfeltissquare(nf,Mod({elt},{poly}),&y));\n'
              f'print(lift(y));\nprint(nf.zk);\n')
    out = subprocess.run([GP, '-q'], input=script, capture_output=True,
                         text=True, timeout=300)
    lines = out.stdout.strip().splitlines()
    assert lines and lines[0] in ('0', '1'), (d, out.stdout, out.stderr)
    if lines[0] == '0': return None
    # y is a column vector in PARI's nf.zk basis (not the power basis);
    # convert to power basis 1,zeta,... via the printed zk polynomials.
    import sympy as sp
    x = sp.symbols('x')
    if '[' not in lines[1]:   # rational sqrt, printed as a scalar
        vec = [Fraction(lines[1].strip())] + [Fraction(0)] * (phi_deg(d) - 1)
        assert vec[0] ** 2 == alpha[0] and all(c == 0 for c in alpha[1:])
        return vec
    body = lines[1].strip().rstrip('~').strip('[]')
    coords = [Fraction(tok.strip()) for tok in body.split(',') if tok.strip()]
    zk_body = lines[2].strip().strip('[]')
    zk = [sp.Poly(sp.sympify(tok.strip().replace('^', '**')), x)
          for tok in zk_body.split(',')]
    assert len(coords) == len(zk) == phi_deg(d), (d, lines)
    vec = [Fraction(0)] * phi_deg(d)
    for c, b in zip(coords, zk):
        for mon, coeff in b.as_dict().items():
            vec[mon[0]] += c * Fraction(coeff.p, coeff.q)
    # exact verification: vec^2 == alpha in the ring (rational coeffs)
    n = phi_deg(d); mod = oc.cyclo(d)
    prod = [Fraction(0)] * (2 * n - 1)
    for i, a in enumerate(vec):
        for j, b in enumerate(vec): prod[i + j] += a * b
    for k in range(2 * n - 2, n - 1, -1):
        c = prod[k]
        if c:
            for i in range(n): prod[k - n + i] -= c * mod[i]
    assert prod[:n] == [Fraction(c) for c in alpha], (d, vec, alpha)
    return vec

# ---------- u_full, v construction, phi scoring ----------
def u_and_v(d, yvec, xvec):
    """u_full = prod_sigma (Y - sigma y) via resultant; v deg<phi with
    v(y)=X in K (linear system over Q). Returns (u coeffs, v coeffs)."""
    import sympy as sp
    t, Y = sp.symbols('t Y')
    mod = oc.cyclo(d)
    phi_poly = sum(c * t**i for i, c in enumerate(mod))
    ypoly = sum(int(c) * t**i for i, c in enumerate(yvec))
    u = sp.resultant(phi_poly, Y - ypoly, t)
    u_poly = sp.Poly(sp.expand(u), Y)
    u_coeffs = [Fraction(c.p, c.q) for c in u_poly.all_coeffs()[::-1]]
    n = phi_deg(d)
    # powers y^j in K, solve sum_j v_j y^j = X
    modl = list(mod)
    powers, cur = [], [1] + [0] * (n - 1)
    yint = [int(c) for c in yvec]
    for _ in range(n):
        powers.append(cur); cur = ring_mul(cur, yint, modl)
    M = sp.Matrix([[powers[j][i] for j in range(n)] for i in range(n)])
    rhs = sp.Matrix([sp.Rational(c.numerator, c.denominator) for c in xvec])
    if M.det() == 0:
        return u_coeffs, None
    sol = M.LUsolve(rhs)
    v_coeffs = [Fraction(c.p, c.q) for c in sol]
    return u_coeffs, v_coeffs

def poly_divides(u, v):
    """exact: u | v^2 - f over Q? u,v Fraction coeff lists low->high."""
    def trim(a):
        a = list(a)
        while len(a) > 1 and a[-1] == 0: a.pop()
        return a
    w = [Fraction(0)] * (2 * len(v) - 1)
    for i, a in enumerate(v):
        for j, b in enumerate(v): w[i + j] += a * b
    for i, c in enumerate(F):
        if i >= len(w): w += [Fraction(0)] * (i - len(w) + 1)
        w[i] -= c
    w, u = trim(w), trim(u)
    while len(w) >= len(u) and any(w):
        c = w[-1] / u[-1]; k = len(w) - len(u)
        for i in range(len(u)): w[k + i] -= c * u[i]
        w = trim(w)
    return not any(w)

def main():
    sl, bl, bk = c33.build_base(19)
    assert m239.annihilator(bk, sl.ker_dim) == [[0, 0, 0, 0, 1, 1]]
    def phi_of_u(u):
        local, kernel = sl.coords_of_beta(sl.beta_of_u(u))
        assert kernel is not None, u
        return (kernel[4] + kernel[5]) % 2, kernel
    log('base span 5/6, annihilator c5+c6 validated')

    # controls: orbit points y=zeta_5, zeta_7; y=0; mutation 2*zeta_5
    for d in (5, 7):
        n = phi_deg(d); y = [0] * n; y[1] = 1
        alpha = ring_f_of_y(y, oc.cyclo(d))
        assert is_square_int(ring_norm(alpha, oc.cyclo(d))), d
        sq = pari_square(d, alpha); assert sq is not None, d
        u, v = u_and_v(d, y, sq)
        assert u == [Fraction(c) for c in oc.cyclo(d)], (d, u)
        assert v is not None and poly_divides(u, v), d
        assert phi_of_u(u)[0] == 0, d
        log(f'control y=zeta_{d}: f square, u=Phi_{d}, phi=0 OK')
    assert phi_of_u([Fraction(0), Fraction(1)])[0] == 0
    y = [0, 2, 0, 0]
    assert not is_square_int(ring_norm(ring_f_of_y(y, oc.cyclo(5)),
                                       oc.cyclo(5)))
    log('controls y=0 phi=0; mutation y=2*zeta_5 norm nonsquare OK')

    total = survivors = norm_sq = square_hits = raising = 0
    hit_rows = []
    for d in (5, 7, 9, 15, 19):
        Y, tags = candidates(d)
        keep = filter_candidates(d, Y)
        idx = np.flatnonzero(keep)
        total += len(Y); survivors += len(idx)
        log(f'd={d} phi={phi_deg(d)} candidates={len(Y)} '
            f'filter_survivors={len(idx)}')
        seen = set()
        for i in idx:
            c = tuple(int(x) for x in Y[i])
            if c in seen: continue
            seen.add(c)
            alpha = ring_f_of_y(list(c), oc.cyclo(d))
            if not is_square_int(ring_norm(alpha, oc.cyclo(d))):
                continue
            norm_sq += 1
            sq = pari_square(d, alpha)
            if sq is None: continue
            square_hits += 1
            u, v = u_and_v(d, list(c), sq)
            # factor u over Q; score squarefree part factors with the
            # constructed v (u_full may be a power of minpoly(y))
            import sympy as sp
            Ys = sp.symbols('Y')
            upoly = sum(sp.Rational(cc.numerator, cc.denominator) * Ys**j
                        for j, cc in enumerate(u))
            facs = sp.factor_list(upoly)[1]
            row = {'d': d, 'tag': tags[i], 'y': c,
                   'u_deg': len(u) - 1,
                   'facs': [(str(f), e) for f, e in facs],
                   'v_ok': bool(v is not None and poly_divides(u, v))}
            phis = []
            for fac, e in facs:
                fp = sp.Poly(fac, Ys)
                fc = [Fraction(cc.p, cc.q)
                      for cc in fp.all_coeffs()[::-1]]
                if len(fc) - 1 <= 18 and v is not None \
                        and poly_divides(fc, v):
                    ph, ker = phi_of_u(fc)
                    phis.append((len(fc) - 1, e, ph, ker))
                    if (e * ph) % 2 == 1: raising += 1
            row['phis'] = phis
            hit_rows.append(row)
            log(f'  SQUARE HIT d={d} tag={tags[i]} y={c} {row}')
    log(f'total={total} survivors={survivors} norm_square={norm_sq} '
        f'square_hits={square_hits} raising={raising}')
    verdict = 'LIVE' if raising else 'KILLED'
    print(f'RESULT lane129_moonshot259 mechanism=cyclotomic_point_trace '
          f'fields=5,7,9,15,19 candidates={total} '
          f'filter_survivors={survivors} norm_square={norm_sq} '
          f'square_hits={square_hits} raising={raising} '
          f'span=5/6->{"6/6" if raising else "5/6"} verdict={verdict} '
          f'isoUsed=0 kerDimUpper=6 delta_paid=0 closes=0 grh=1 EXIT:0')
    return 0

if __name__ == '__main__':
    sys.exit(main())
