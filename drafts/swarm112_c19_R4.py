#!/usr/bin/env python3
"""swarm112 C19 R4: orbit variants beyond crack14-16 (theory sheet R4).

Context: C19 X^2=f(y), f=1+4y+...+4y^37, g=18, computed kerDim=6
(kerDimUpper=7, isoUsed=1, GRH=1), known span 5/6 = {c : c5+c6=0}
(indices 4,5).  Closing generator <=> rational divisor class with
c5+c6=1.  This script executes R4 of swarm112_c19_theory.md exactly:

 (a) Mobius orbits y=(a*zeta_d+b)/(c*zeta_d+e), |a|,|b|,|c|,|e|<=2,
     det!=0, phi(d)<=18.  U = (cy-a)^phi * Phi_d((b-ey)/(cy-a))
     (primitive integer form).  Matrices taken up to scalar (primitive,
     canonical sign); U deduplicated.  Roots of U are the Galois
     conjugates of one Mobius image, so U=(minpoly w)^s; a divisor
     exists from this orbit iff f is a square mod w.  Rigorous screen:
     f square mod w => Res(U,f)*lc(U) is a square in Q (since
     Res(U,f)=lc(U)^37 * Norm_w(f)^s), so a Legendre symbol -1 of
     Res(U,f)*lc(U) mod p (p not dividing lc(U)) kills U.  Survivors
     are factored exactly over Z and each distinct irreducible factor
     decided by square_decision below.
 (b) Composed u=Phi_d(y^k), k=2,3, phi(d)*k<=36.  Factored exactly;
     each distinct irreducible factor decided (a factor can be a
     divisor even when the composed u is not).
 (c) v-first repunit partial sums: v=2*R_k(y)+c (R_k=1+...+y^(k-1),
     k<=18) and v=2*(y^l+...+y^k)+c (0<=l<=k<=18), c in -3..3.
     v^2-f factored exactly over Z; every distinct irreducible factor
     w satisfies w | v^2-f, hence is a divisor (v mod w); scored.
     Irreducible v^2-f (deg 37) is div(X-v), principal, coords 0 by
     proof, not scored numerically.  For reducible v^2-f, factors of
     deg<=18 are scored directly and the unique possible deg>18
     factor (exponent 1, since 2*19>37) gets coords from the
     principal-divisor relation sum_i exp_i*coords_i=0; when all
     factors have deg<=18 the relation is asserted as a check.

square_decision(w), w irreducible primitive integer poly, monic
rational form w/lc: (1) f mod w = 0 => ramified flag; (2) exact norm
Norm_w(f)=Res(W,f)/lc^37 must be a square in Q; (3) local obstruction:
for primes p not dividing lc with w squarefree mod p (so p does not
divide disc(w) and factorisation mod p gives the prime ideals), if
f mod some irreducible factor g of w mod p is a nonzero non-square in
F_p[y]/(g), f is not a square in Q[y]/(w); (4) survivors: Hensel
Newton lift of a mod-p square root in (Z/p^k)[y]/(w) plus rational
reconstruction, verified by exact division w | v^2-f over Q.  A
survivor neither killed locally nor reconstructed within the stated
precision cap is reported UNRESOLVED, never silently killed.

Coordinates: orbit_coords.py machinery (local square-class log at the
dyadic prime + exported pairing matrix + sigmaMatrix solve), delta =
(-1)^m u(theta), theta=1/z, i.e. beta = (-1)^m z^m rev_u(z) in K^*,
scaled by lc(u)^2 (a square) to integer coefficients.  Calibrations
asserted: D0, D5, D7, D14, crack20 coords and c5+c6=0, known span
rank 5, square_decision controls (Phi_5/Phi_7/Phi_14/crack20 square
with exact v; y-2 and Phi_19 non-square), resultant-mod-p against
sympy resultant, mutation beta*(1+pi) changes pairing.

Kill criterion (theory sheet): all three families empty of c5+c6=1
=> orbit-variant route closed at C19 at these ranges.  Labels ride
every claim: GRH=1, isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0;
even a hit is iso-gated for enlarged-Gamma cond2 and does not close
a leaf.  Exact arithmetic only; sympy used only for exact factorisation
over Z / mod p and exact resultant.  No git/Lean/GHA.
"""
import itertools
import json
import os
import sys
import time
from fractions import Fraction
from math import gcd, isqrt

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import orbit_coords as oc  # noqa: E402

from sympy import Poly, symbols, factor_list, resultant  # noqa: E402

Y = symbols('y')
F_COEFFS = [1] + [4] * 37          # f, low -> high, deg 37
F_POLY = Poly(sum(c * Y ** i for i, c in enumerate(F_COEFFS)), Y, domain='ZZ')
T_START = time.time()


def log(msg):
    print(f"[{time.time() - T_START:7.1f}s] {msg}", flush=True)


# ---------- exact polynomial utilities (coeffs low -> high) ----------
def trim(a):
    a = list(a)
    while len(a) > 1 and a[-1] == 0:
        a.pop()
    return a


def deg(a):
    a = trim(a)
    return len(a) - 1 if any(a) else -1


def poly_mul(a, b):
    if not any(a) or not any(b):
        return [0]
    r = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        if x:
            for j, z in enumerate(b):
                if z:
                    r[i + j] += x * z
    return trim(r)


def poly_pow(a, k):
    r = [1]
    for _ in range(k):
        r = poly_mul(r, a)
    return r


def poly_add(a, b):
    n = max(len(a), len(b))
    return trim([(a[i] if i < len(a) else 0) + (b[i] if i < len(b) else 0)
                 for i in range(n)])


def poly_scale(c, a):
    return trim([c * x for x in a])


def primitive(a):
    """Primitive integer form, leading coeff > 0."""
    a = trim([int(x) for x in a])
    g = 0
    for x in a:
        g = gcd(g, abs(x))
    if g > 1:
        a = [x // g for x in a]
    if a[-1] < 0:
        a = [-x for x in a]
    return a


def monic_rational(W):
    lc = W[-1]
    return [Fraction(x, lc) for x in W]


def poly_mod_monic(a, w):
    """a mod monic w over Q (Fractions), result deg < deg w."""
    m = len(w) - 1
    a = [Fraction(x) for x in a]
    if len(a) < m:
        a += [Fraction(0)] * (m - len(a))
    for k in range(len(a) - 1, m - 1, -1):
        c = a[k]
        if c:
            for j in range(m + 1):
                a[k - m + j] -= c * w[j]
    return a[:m]


def divides_monic(w, a):
    """Exact check w | a over Q, w monic rational."""
    return all(x == 0 for x in poly_mod_monic(a, w))


def is_square_frac(x):
    x = Fraction(x)
    if x < 0:
        return False
    if x == 0:
        return True
    return isqrt(x.numerator) ** 2 == x.numerator and \
        isqrt(x.denominator) ** 2 == x.denominator


def euler_phi(n):
    r, m, p = n, n, 2
    while p * p <= m:
        if m % p == 0:
            while m % p == 0:
                m //= p
            r -= r // p
        p += 1
    if m > 1:
        r -= r // m
    return r


def sympy_poly(coeffs):
    return Poly(sum(int(c) * Y ** i for i, c in enumerate(coeffs)), Y,
                domain='ZZ')


def coeffs_of(poly):
    d = poly.degree()
    return [int(poly.nth(i)) for i in range(d + 1)]


def factor_exact(coeffs):
    """Exact factorisation over Z: (unit, [(primitive factor, exp)]).
    Verified by multiplying back out."""
    coeffs = trim(coeffs)
    unit, facs = factor_list(sympy_poly(coeffs))
    out = []
    prod = [int(unit)]
    for fac, exp in facs:
        fc = primitive(coeffs_of(fac))
        out.append((fc, int(exp)))
        for _ in range(exp):
            prod = poly_mul(prod, fc)
    assert prod == coeffs, (coeffs, prod)
    return int(unit), out


# ---------- resultant mod p / Legendre screen ----------
def _pmod(a, b, p):
    a = trim([x % p for x in a])
    db = len(b) - 1
    inv = pow(b[-1] % p, -1, p)
    while len(a) - 1 >= db and any(a):
        k = len(a) - 1 - db
        c = a[-1] * inv % p
        if c:
            for j in range(db + 1):
                a[k + j] = (a[k + j] - c * b[j]) % p
        a = trim(a)
    return a


def resultant_mod(a, b, p):
    """Res(a,b) mod p, assuming deg reductions are the true degrees
    (p does not divide either leading coeff)."""
    a = trim([x % p for x in a])
    b = trim([x % p for x in b])
    # recursion below computes (-1)^(deg a deg b) * Res(a,b) (checked
    # against product formula on split polys); correct at the end
    sign = -1 if (len(a) - 1) % 2 and (len(b) - 1) % 2 else 1
    result = 1
    while True:
        da, db = len(a) - 1, len(b) - 1
        if da < db:
            a, b = b, a
            da, db = db, da
            if da % 2 and db % 2:
                result = -result
        if db == 0:
            result = result * pow(b[0], da, p)
            return sign * result % p
        r = _pmod(a, b, p)
        if not any(r):
            return 0
        dr = len(r) - 1
        result = result * pow(b[-1], da - dr, p) % p
        if dr % 2 and db % 2:
            result = -result
        a, b = b, r


def legendre_kills(U, primes):
    """True if some prime proves Res(U,f)*lc(U) is not a square in Q."""
    lc = U[-1]
    for p in primes:
        if lc % p == 0:
            continue
        val = resultant_mod(U, F_COEFFS, p) * (lc % p) % p
        if val and pow(val, (p - 1) // 2, p) == p - 1:
            return p
    return None


# ---------- finite-field / Hensel square root in Q[y]/(w) ----------
def _mulmod_p(a, b, g, p):
    """a*b mod g over F_p, g monic, coeffs low->high lists."""
    d = len(g) - 1
    prod = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        if x:
            for j, z in enumerate(b):
                if z:
                    prod[i + j] = (prod[i + j] + x * z) % p
    for k in range(len(prod) - 1, d - 1, -1):
        c = prod[k] % p
        if c:
            for j in range(d):
                prod[k - d + j] = (prod[k - d + j] - c * g[j]) % p
    return trim(prod[:d]) if len(prod) >= d else trim(prod)


def _powmod_p(a, e, g, p):
    r = [1]
    base = trim([x % p for x in a])
    while e:
        if e & 1:
            r = _mulmod_p(r, base, g, p)
        base = _mulmod_p(base, base, g, p)
        e >>= 1
    return r


def _egcd_p(a, b, p):
    """(g, s, t) with s*a + t*b = g over F_p[y]."""
    if not any(trim(b)):
        return trim(a), [1], [0]
    # iterative extended Eucldiean
    old_r, r = trim([x % p for x in a]), trim([x % p for x in b])
    old_s, s = [1], [0]
    old_t, t = [0], [1]
    while any(r):
        # quotient old_r / r
        q = [0] * max(1, len(old_r) - len(r) + 1)
        rem = old_r[:]
        inv = pow(r[-1], -1, p)
        while len(rem) - 1 >= len(r) - 1 and any(rem):
            k = len(rem) - 1 - (len(r) - 1)
            c = rem[-1] * inv % p
            q[k] = c
            for j in range(len(r)):
                rem[k + j] = (rem[k + j] - c * r[j]) % p
            rem = trim(rem)
        q = trim(q)
        old_r, r = r, rem
        old_s, s = s, trim([x % p for x in
                            poly_add(old_s, poly_scale(-1, poly_mul(q, s)))])
        old_t, t = t, trim([x % p for x in
                            poly_add(old_t, poly_scale(-1, poly_mul(q, t)))])
    return old_r, old_s, old_t


def _invmod_p(a, g, p):
    gg, s, _ = _egcd_p(a, g, p)
    assert len(gg) == 1 and gg[0] % p != 0, (a, g, p, gg)
    inv = pow(gg[0] % p, -1, p)
    return _pmod([x * inv % p for x in s], g, p)


def sqrt_finite_field(a, g, p):
    """sqrt of a in F_p[y]/(g), g irreducible; None if non-square.
    Tonelli-Shanks.  a != 0."""
    d = len(g) - 1
    q = p ** d
    a = _pmod(a, g, p)
    assert any(a)
    if pow(q, 1) == 2:
        return a
    leg = _powmod_p(a, (q - 1) // 2, g, p)
    if leg != [1]:
        assert leg == [p - 1], (a, g, p, leg)
        return None
    # q - 1 = 2^s * t, t odd
    s, t = 0, q - 1
    while t % 2 == 0:
        t //= 2
        s += 1
    if s == 1:
        return _powmod_p(a, (q + 1) // 4, g, p)
    # find quadratic nonresidue z
    z = None
    cands = [[c] for c in range(2, p)] + \
        [[c, 1] for c in range(p)] + [[1, 1], [0, 1], [1, 0, 1], [2, 1]]
    for cand in cands:
        cand = _pmod(cand, g, p)
        if any(cand) and _powmod_p(cand, (q - 1) // 2, g, p) == [p - 1]:
            z = cand
            break
    assert z is not None, (g, p)
    c = _powmod_p(z, t, g, p)
    r = _powmod_p(a, (t + 1) // 2, g, p)
    tt = _powmod_p(a, t, g, p)
    m = s
    while tt != [1]:
        i = 1
        tt2 = _mulmod_p(tt, tt, g, p)
        while tt2 != [1]:
            tt2 = _mulmod_p(tt2, tt2, g, p)
            i += 1
            assert i < m
        b = _powmod_p(c, 1 << (m - i - 1), g, p)
        r = _mulmod_p(r, b, g, p)
        c = _mulmod_p(b, b, g, p)
        tt = _mulmod_p(tt, c, g, p)
        m = i
    assert _mulmod_p(r, r, g, p) == a
    return r


def _ring_mul(a, b, w_mod, M):
    """Multiply in (Z/M)[y]/(w_mod), w_mod monic deg m, a,b deg < m."""
    m = len(w_mod) - 1
    prod = [0] * (2 * m - 1)
    for i, x in enumerate(a):
        if x:
            for j, z in enumerate(b):
                if z:
                    prod[i + j] = (prod[i + j] + x * z) % M
    for k in range(len(prod) - 1, m - 1, -1):
        c = prod[k] % M
        if c:
            for j in range(m):
                prod[k - m + j] = (prod[k - m + j] - c * w_mod[j]) % M
    return [x % M for x in prod[:m]]


def rational_reconstruct(r, M):
    """Fraction a/b == r (mod M) with |a|, b <= sqrt(M/2), or None."""
    bound = isqrt(M // 2)
    # extended Eucldiean on (M, r)
    old_r, rr = M, r % M
    old_s, s = 0, 1
    while rr > bound:
        q = old_r // rr
        old_r, rr = rr, old_r - q * rr
        old_s, s = s, old_s - q * s
    a, b = rr, s
    if b < 0:
        a, b = -a, -b
    if b == 0 or b > bound or abs(a) > bound or gcd(a, b) != 1:
        return None
    if (a - b * r) % M != 0:
        return None
    return Fraction(a, b)


def hensel_sqrt(W, primes):
    """Try to construct v over Q with v^2 = f (mod w), w=W/lc monic.
    Returns v coeffs (Fractions, deg < deg w) verified exactly, or None."""
    lc = W[-1]
    m = len(W) - 1
    w = monic_rational(W)
    for p in primes:
        if lc % p == 0 or p == 2:
            continue
        facs = factor_mod_p(W, p)
        if facs is None:
            continue  # not squarefree mod p
        # sqrt mod p via CRT over irreducible factors
        w_mod_p = [x * pow(lc, -1, p) % p for x in W]
        roots = []
        ok = True
        for g, _exp in facs:
            a = _pmod(F_COEFFS, g, p)
            if not any(a):
                ok = False
                break
            r = sqrt_finite_field(a, g, p)
            if r is None:
                ok = False
                break
            roots.append((g, r))
        if not ok:
            continue
        v0 = [0] * m
        for g, r in roots:
            # Mi = w_mod_p / g exact over F_p
            Mi = _pdiv_exact(w_mod_p, g, p)
            inv = _invmod_p(Mi, g, p)
            term = _mulmod_p(_mulmod_p(r, inv, w_mod_p, p), Mi, w_mod_p, p) \
                if len(w_mod_p) > 2 else None
            if term is None:
                term = r[:]
            for i in range(min(m, len(term))):
                v0[i] = (v0[i] + term[i]) % p
        # verify v0^2 = f (mod w, p)
        if _mulmod_p(v0, v0, w_mod_p, p) != _pmod(F_COEFFS, w_mod_p, p):
            continue
        # Newton lift modulus p -> p^2 -> p^4 ... ; cap ~8192 bits
        M = p
        v = v0[:]
        while M.bit_length() <= 8192:
            # try reconstruction at current precision
            cand = [rational_reconstruct(x, M) for x in v]
            if all(c is not None for c in cand):
                vq = trim(cand) if any(cand) else [Fraction(0)]
                diff = poly_add(poly_mul(vq, vq),
                                [-Fraction(c) for c in F_COEFFS])
                if divides_monic(w, diff):
                    return vq
            M_new = M * M
            lc_inv = pow(lc, -1, M_new)
            w_mod = [x * lc_inv % M_new for x in W]
            v_ext = [x % M_new for x in v] + [0] * (m - len(v))
            # inverse of 2v in (Z/M_new)[y]/(w): lift from mod p inverse
            u = [(2 * x) % M_new for x in v_ext]
            inv_u = _invmod_p([x % p for x in u], w_mod_p, p)
            inv_u = inv_u + [0] * (m - len(inv_u))
            cur = p
            while cur < M_new:
                nxt = min(cur * cur, M_new)
                # inv <- inv*(2 - u*inv) mod (w, nxt)
                w_n = [x % nxt for x in w_mod]
                u_n = [x % nxt for x in u]
                prod = _ring_mul(u_n, [x % nxt for x in inv_u], w_n, nxt)
                two_minus = [(-x) % nxt for x in prod]
                two_minus[0] = (two_minus[0] + 2) % nxt
                inv_u = _ring_mul([x % nxt for x in inv_u], two_minus,
                                  w_n, nxt)
                cur = nxt
            err = _ring_mul(v_ext, v_ext, w_mod, M_new)
            f_mod = poly_mod_monic(F_COEFFS, w)
            # f mod w over Q has denominators dividing lc powers; instead
            # compute f reduced mod w_mod over Z/M_new directly:
            f_red = [0] * m
            tmp = [c % M_new for c in F_COEFFS]
            for k in range(len(tmp) - 1, m - 1, -1):
                c = tmp[k]
                if c:
                    for j in range(m + 1):
                        tmp[k - m + j] = (tmp[k - m + j] - c * w_mod[j]) % M_new
            f_red = tmp[:m]
            err = [(err[i] - f_red[i]) % M_new for i in range(m)]
            corr = _ring_mul(err, inv_u, w_mod, M_new)
            v = [(v_ext[i] - corr[i]) % M_new for i in range(m)]
            M = M_new
        return None
    return None


def _pdiv_exact(a, b, p):
    a = trim([x % p for x in a])
    db = len(b) - 1
    inv = pow(b[-1], -1, p)
    q = [0] * max(1, len(a) - db)
    while len(a) - 1 >= db and any(a):
        k = len(a) - 1 - db
        c = a[-1] * inv % p
        q[k] = c
        for j in range(db + 1):
            a[k + j] = (a[k + j] - c * b[j]) % p
        a = trim(a)
    assert not any(a), (a, b, p)
    return trim(q)


def factor_mod_p(W, p):
    """Irreducible factors of W mod p (monic, low->high) with exponents,
    or None if W mod p is not squarefree."""
    if W[-1] % p == 0:
        return None
    _unit, facs = factor_list(sympy_poly(W), modulus=p)
    out = []
    for fac, exp in facs:
        if int(exp) > 1:
            return None
        fc = coeffs_of(fac)
        # make monic mod p
        inv = pow(fc[-1] % p, -1, p)
        fc = trim([x * inv % p for x in fc])
        out.append((fc, int(exp)))
    return out


LOCAL_PRIMES = [5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53]


def square_decision(W):
    """Decide whether f is a square in Q[y]/(w), w = W/lc(W) irreducible.
    Returns (status, v_or_None, info)."""
    lc = W[-1]
    w = monic_rational(W)
    m = len(W) - 1
    if m == 1:
        r = -w[0]
        fr = sum(Fraction(c) * r ** i for i, c in enumerate(F_COEFFS))
        if is_square_frac(fr):
            s = Fraction(isqrt(fr.numerator), isqrt(fr.denominator))
            return 'square', [s], f'f({r})={fr}'
        return 'nonsquare_norm', None, f'f({r})={fr} non-square'
    if all(x == 0 for x in poly_mod_monic(F_COEFFS, w)):
        return 'ramified', None, 'w | f'
    # sympy resultant carries the same (-1)^(37m) sign convention as
    # resultant_mod above; Norm_w(f) = Res_standard(W,f)/lc^37
    res = int(resultant(sympy_poly(W), F_POLY, Y))
    norm = Fraction(((-1) ** m) * res, lc ** 37)
    if not is_square_frac(norm):
        return 'nonsquare_norm', None, f'norm digits={len(str(abs(norm.numerator)))}'
    # local obstruction
    for p in LOCAL_PRIMES:
        if lc % p == 0:
            continue
        facs = factor_mod_p(W, p)
        if facs is None:
            continue
        for g, _exp in facs:
            d = len(g) - 1
            a = _pmod(F_COEFFS, g, p)
            if not any(a):
                continue
            # Legendre symbol in F_{p^d}
            leg = _powmod_p(a, (p ** d - 1) // 2, g, p)
            if leg == [p - 1]:
                return 'nonsquare_local', None, f'p={p} factor_deg={d}'
            assert leg == [1], (W, p, g, leg)
    v = hensel_sqrt(W, LOCAL_PRIMES)
    if v is not None:
        return 'square', v, 'hensel+reconstruction exact-verified'
    return 'unresolved', None, 'norm square, no local obstruction, ' \
        'reconstruction failed within precision cap'


# ---------- C19 scorer (orbit_coords machinery) ----------
class Scorer:
    def __init__(self):
        with open(os.path.join(HERE, 'c19_selmer_export.json')) as fh:
            e = json.load(fh)
        assert e['kerDim'] == 6 and e['kerDimUpper'] == 7 and e['isoUsed'] == 1
        self.ring = oc.LocalRing(19)
        sigma = e['stollSigma']
        self.pair_mat = sigma['sigmaPairingMatrix']
        self.sigma_mat = sigma['sigmaMatrix']
        kernel_basis = e.get('kernelBasis') or e['kernelCert']['kernelBasis']
        assert oc.mat_mul(self.pair_mat, kernel_basis) == self.sigma_mat
        ambient = [oc.coeffs_from_export_row(r)
                   for r in e['ambientGeneratorCoeffs']]
        amb_coords = [self.ring.coords_of_poly(g) for g in ambient]
        self.aamb = [[amb_coords[j][i] for j in range(len(ambient))]
                     for i in range(39)]
        # linear map local coords -> pairing, defined on span(aamb):
        # basis of col(aamb) from independent columns, extended arbitrarily
        cols = [[self.aamb[i][j] for i in range(39)]
                for j in range(len(ambient))]
        basis, basis_pairing, rank = [], [], 0
        for j, col in enumerate(cols):
            if oc.f2_rank(basis + [col]) > rank:
                basis.append(col)
                basis_pairing.append([self.pair_mat[i][j] for i in range(39)])
                rank += 1
        # complete to a basis of F2^39 with standard basis vectors
        full = basis[:]
        full_pairing = basis_pairing[:]
        for i in range(39):
            e_i = [1 if k == i else 0 for k in range(39)]
            if oc.f2_rank(full + [e_i]) > len(full):
                full.append(e_i)
                full_pairing.append([0] * 39)
            if len(full) == 39:
                break
        assert len(full) == 39
        # M = full_pairing_matrix * full^{-1} over F2 (columns basis)
        # solve full^T? We need M with M @ full[:,j] = full_pairing[j].
        # Solve for each row of M: full^T @ M^T = full_pairing^T columns.
        full_mat = [[full[j][i] for j in range(39)] for i in range(39)]
        self.local_to_pairing = []
        for i in range(39):
            rhs = [full_pairing[j][i] for j in range(39)]
            sol = oc.f2_solve([[full_mat[r][c] for r in range(39)]
                               for c in range(39)], rhs)
            assert sol is not None and not sol[1]
            self.local_to_pairing.append(sol[0])
        # verify on ambient generators
        for j, col in enumerate(cols):
            assert oc.mat_vec(self.local_to_pairing, col) == \
                [self.pair_mat[i][j] for i in range(39)]
        # left inverse of sigma_mat (39x6, rank 6): S @ sigma = I6
        assert oc.f2_rank(self.sigma_mat) == 6
        self.sigma_left_inv = []
        for i in range(6):
            rhs = [1 if k == i else 0 for k in range(6)]
            # solve x^T sigma = rhs^T  <=> sigma^T x = rhs, x in F2^39;
            # particular solution from f2_solve on sigma^T (6x39)
            sol = oc.f2_solve([[self.sigma_mat[r][c] for r in range(39)]
                               for c in range(6)], rhs)
            assert sol is not None
            self.sigma_left_inv.append(sol[0])
        for i in range(6):
            for j in range(6):
                val = sum(self.sigma_left_inv[i][r] * self.sigma_mat[r][j]
                          for r in range(39)) % 2
                assert val == (1 if i == j else 0)
        self.cache = {}

    def coords_of_beta(self, beta):
        """Kernel coords of delta element beta (integer coeffs in z),
        or None if pairing vector is outside sigma column space."""
        local = self.ring.coords_of_poly([Fraction(x) for x in beta])
        pairing = oc.mat_vec(self.local_to_pairing, local)
        coords = oc.mat_vec(self.sigma_left_inv, pairing)
        if oc.mat_vec(self.sigma_mat, coords) != pairing:
            return None
        return coords

    def coords_of_u(self, W):
        """Coords of divisor class with primitive integer u-polynomial W
        (monic rational form W/lc).  Cached by W."""
        key = tuple(W)
        if key in self.cache:
            return self.cache[key]
        m = len(W) - 1
        lc = W[-1]
        # beta = lc * (-1)^m z^m rev_W(z)  (delta scaled by lc^2, a square)
        beta = [0] * (2 * m + 1)
        for j, c in enumerate(W):
            beta[2 * m - j] = lc * ((-1) ** m) * c
        coords = self.coords_of_beta(beta)
        self.cache[key] = coords
        return coords


def functional(coords):
    return (coords[4] + coords[5]) % 2


# ---------- family (c) worker (top-level for multiprocessing) ----------
def factor_v_first(v):
    v2 = poly_mul(list(v), list(v))
    h = poly_add(v2, [-c for c in F_COEFFS])
    _unit, facs = factor_exact(h)
    return v, [(tuple(fc), exp) for fc, exp in facs]


def main():
    scorer = Scorer()

    # ----- calibrations -----
    known = {
        'D0': [0, 1],
        'D5': oc.cyclo(5),
        'D7': oc.cyclo(7),
        'D14': oc.cyclo(14),
        'crack20': [-1, 0, 0, 0, 0, 0, -1, 1],
    }
    known_coords = {}
    for name, u in known.items():
        c = scorer.coords_of_u(primitive(u))
        assert c is not None, name
        assert functional(c) == 0, (name, c)
        known_coords[name] = c
        log(f"calib {name} coords={c} c5+c6=0")
    assert known_coords['D0'] == [1, 0, 1, 0, 0, 0]
    assert known_coords['crack20'] == [1, 1, 1, 1, 1, 1]
    assert oc.f2_rank(list(known_coords.values())) == 5
    # mutation: beta*(1+pi) must change pairing/coords of D14
    beta14 = [0] * 13
    for j, c in enumerate(oc.cyclo(14)):
        beta14[12 - j] = c
    mut = oc.poly_mul_mod_g(beta14,
                            [a + b for a, b in zip([1] + [0] * 36,
                                                   oc.pi_poly(19))], 19)
    assert scorer.ring.coords_of_poly(mut) != \
        scorer.ring.coords_of_poly([Fraction(x) for x in beta14])
    # resultant_mod: product-formula sign + agreement with sympy
    # (sympy carries (-1)^(mn) convention, hence the sign factor)
    assert resultant_mod([-1, 1], [1, 1], 101) == 2
    assert resultant_mod([-6, 11, -6, 1], [1, 1], 101) == 24
    for U in [oc.cyclo(19), [-1, 0, 0, 0, 0, 0, -1, 1], [2, -3, 1, 0, 5]]:
        res = int(resultant(sympy_poly(U), F_POLY, Y))
        for p in [101, 103, 107]:
            if U[-1] % p:
                sign = -1 if (len(U) - 1) % 2 else 1  # (-1)^(37m)=(-1)^m
                assert resultant_mod(U, F_COEFFS, p) == sign * res % p, (U, p)
    # square_decision controls
    for name, W, expect in [('Phi5', oc.cyclo(5), 'square'),
                            ('Phi7', oc.cyclo(7), 'square'),
                            ('Phi14', oc.cyclo(14), 'square'),
                            ('crack20', [-1, 0, 0, 0, 0, 0, -1, 1], 'square'),
                            ('y-2', [-2, 1], 'nonsquare_norm'),
                            ('Phi19', oc.cyclo(19), None)]:
        status, v, info = square_decision(primitive(W))
        log(f"calib square_decision {name}: {status} ({info}) v={v}")
        if expect:
            assert status == expect, (name, status)
        else:
            assert status != 'square' and status != 'unresolved', (name, status)
        if status == 'square':
            diff = poly_add(poly_mul(v, v), [-Fraction(c) for c in F_COEFFS])
            assert divides_monic(monic_rational(primitive(W)), diff)
    log("calibrations OK: known span rank 5, all c5+c6=0")

    hits = []          # square factors scored, all families (distinct W)
    seen_square = {}   # W tuple -> hit record
    unresolved = []

    def record_square(family, provenance, W, v):
        key = tuple(W)
        if key in seen_square:
            seen_square[key]['also'].append(f"{family}:{provenance}")
            return seen_square[key]
        coords = scorer.coords_of_u(W)
        rec = {'family': family, 'provenance': provenance, 'W': W,
               'deg': len(W) - 1, 'v': v, 'coords': coords,
               'functional': None if coords is None else functional(coords),
               'also': []}
        seen_square[key] = rec
        hits.append(rec)
        log(f"HIT {family} {provenance} deg={rec['deg']} W={W} v={v} "
            f"coords={coords} c5+c6={rec['functional']}")
        return rec

    decision_cache = {}

    def decide_and_record(family, provenance, W):
        key = tuple(W)
        if key not in decision_cache:
            decision_cache[key] = square_decision(W)
        status, v, info = decision_cache[key]
        if status == 'square':
            record_square(family, provenance, W, v)
        elif status == 'unresolved':
            unresolved.append((family, provenance, W, info))
            log(f"UNRESOLVED {family} {provenance} W={W} {info}")
        elif status == 'ramified':
            log(f"RAMIFIED {family} {provenance} W={W} (w|f, not scored)")
        return status

    # ----- (a) Mobius orbits -----
    ds_a = [d for d in range(1, 501) if euler_phi(d) <= 18]
    assert max(ds_a) == 60
    matrices = []
    for a, b, c, e in itertools.product(range(-2, 3), repeat=4):
        if a * e - b * c == 0:
            continue
        if gcd(gcd(abs(a), abs(b)), gcd(abs(c), abs(e))) != 1:
            continue
        first = next(x for x in (a, b, c, e) if x != 0)
        if first < 0:
            continue
        matrices.append((a, b, c, e))
    mobius = {}   # U tuple -> provenance
    raw_a = 0
    for (a, b, c, e) in matrices:
        A = [b, -e]      # b - e y
        B = [-a, c]      # c y - a
        B_powers = [poly_pow(B, k) for k in range(19)]
        for d in ds_a:
            ph = oc.cyclo(d)
            m = len(ph) - 1
            # U = sum_j ph_j A^j B^(m-j) by Horner:
            # res_k = A*res_{k+1} + ph_k B^(m-k)
            res = [ph[m]]
            for k in range(m - 1, -1, -1):
                res = poly_add(poly_mul(A, res),
                               poly_scale(ph[k], B_powers[m - k]))
            if deg(res) != m:
                # only d<=2: denominator c*zeta+e=0, orbit point at
                # infinity, class trivial; no finite factor to score
                assert d <= 2 and deg(res) < m, (a, b, c, e, d, res)
                raw_a += 1
                continue
            U = tuple(primitive(res))
            raw_a += 1
            if U not in mobius:
                mobius[U] = f"d={d},(a,b,c,e)=({a},{b},{c},{e})"
    log(f"(a) Mobius: d values={len(ds_a)} matrices={len(matrices)} "
        f"raw={raw_a} dedup U={len(mobius)}")
    screen_primes = [101, 103, 107, 109, 113, 127, 131, 137, 139, 149,
                     151, 157]
    survivors_a = []
    for U, prov in mobius.items():
        if legendre_kills(list(U), screen_primes) is None:
            survivors_a.append((U, prov))
    log(f"(a) Legendre norm screen survivors={len(survivors_a)} "
        f"killed={len(mobius) - len(survivors_a)}")
    status_counts_a = {}
    for U, prov in survivors_a:
        _unit, facs = factor_exact(list(U))
        for fc, _exp in facs:
            st = decide_and_record('mobius', prov, fc)
            status_counts_a[st] = status_counts_a.get(st, 0) + 1
    log(f"(a) survivor factor decisions: {status_counts_a}")

    # ----- (b) composed Phi_d(y^k) -----
    composed = {}
    for k in (2, 3):
        for d in range(1, 501):
            if euler_phi(d) * k <= 36:
                ph = oc.cyclo(d)
                U = [0] * (k * (len(ph) - 1) + 1)
                for j, cj in enumerate(ph):
                    U[k * j] = cj
                U = tuple(primitive(U))
                if U not in composed:
                    composed[U] = f"d={d},k={k}"
    log(f"(b) composed: dedup U={len(composed)}")
    status_counts_b = {}
    for U, prov in composed.items():
        _unit, facs = factor_exact(list(U))
        for fc, _exp in facs:
            st = decide_and_record('composed', prov, fc)
            status_counts_b[st] = status_counts_b.get(st, 0) + 1
    log(f"(b) factor decisions: {status_counts_b}")

    # ----- (c) v-first repunit partial sums -----
    v_set = {}
    for k in range(1, 19):
        for c in range(-3, 4):
            v = [2] * k
            v[0] += c
            v_set.setdefault(tuple(trim(v)), f"2R_{k}{c:+d}")
    for l in range(0, 19):
        for k in range(l, 19):
            for c in range(-3, 4):
                v = [0] * (k + 1)
                for i in range(l, k + 1):
                    v[i] = 2
                v[0] += c
                v_set.setdefault(tuple(trim(v)),
                                 f"2(y^{l}+..+y^{k}){c:+d}")
    vs = sorted(v_set)
    log(f"(c) v-first: dedup v={len(vs)}; factoring v^2-f exactly")
    try:
        import multiprocessing as mp
        with mp.get_context('fork').Pool(2) as pool:
            factored = pool.map(factor_v_first, vs, chunksize=8)
    except Exception as exc:  # fall back to sequential, same results
        log(f"(c) multiprocessing unavailable ({exc}); sequential")
        factored = [factor_v_first(v) for v in vs]
    n_irred = 0
    n_reducible = 0
    c_factor_coords = {}   # W tuple -> coords (distinct factors, deg<=37)
    c_occurrences = {}
    for v, facs in factored:
        # exact verification: each factor divides v^2-f over Q
        h = poly_add(poly_mul(list(v), list(v)), [-c for c in F_COEFFS])
        for fc_t, _exp in facs:
            assert divides_monic(monic_rational(list(fc_t)), h), (v, fc_t)
            c_occurrences[fc_t] = c_occurrences.get(fc_t, 0) + 1
        if len(facs) == 1 and facs[0][1] == 1 and len(facs[0][0]) - 1 == 37:
            n_irred += 1
            c_factor_coords.setdefault(facs[0][0], [0] * 6)  # principal
            continue
        n_reducible += 1
        # score deg<=18 factors directly; deduce deg>18 factor if present
        small_sum = [0] * 6
        large = None
        for fc_t, exp in facs:
            fc = list(fc_t)
            if len(fc) - 1 > 18:
                assert large is None and exp == 1
                large = fc_t
                continue
            coords = scorer.coords_of_u(fc)
            assert coords is not None, (v, fc)
            c_factor_coords[fc_t] = coords
            if exp % 2:
                small_sum = [x ^ y for x, y in zip(small_sum, coords)]
        if large is not None:
            # principal relation: coords(large) = sum of small (char 2)
            if large in c_factor_coords:
                assert c_factor_coords[large] == small_sum, (v, large)
            c_factor_coords[large] = small_sum
        else:
            assert small_sum == [0] * 6, (v, small_sum)
    log(f"(c) irreducible v^2-f={n_irred} reducible={n_reducible} "
        f"distinct factors={len(c_factor_coords)}")
    # record (c) distinct factors with deg<=18 as square hits (v known
    # from first occurrence); deg>18 factors reported via coords table
    first_v = {}
    for v, facs in factored:
        for fc_t, _exp in facs:
            first_v.setdefault(fc_t, v)
    for fc_t, coords in sorted(c_factor_coords.items(),
                               key=lambda kv: (len(kv[0]), kv[0])):
        if len(fc_t) - 1 <= 18:
            v = first_v[fc_t]
            v_red = poly_mod_monic(list(v), monic_rational(list(fc_t)))
            record_square('vfirst', f"v={v_set[v]}", list(fc_t),
                          trim(v_red) if any(v_red) else [Fraction(0)])
    c_coords_hist = {}
    for coords in c_factor_coords.values():
        c_coords_hist[tuple(coords)] = c_coords_hist.get(tuple(coords), 0) + 1
    log(f"(c) distinct-factor coords histogram: "
        f"{sorted(c_coords_hist.items())}")
    c_functional1 = [fc for fc, coords in c_factor_coords.items()
                     if functional(coords) == 1]
    for fc in c_functional1:
        log(f"(c) CLOSING factor deg={len(fc)-1} W={list(fc)} "
            f"coords={c_factor_coords[fc]} first v={first_v[fc]} "
            f"occurrences={c_occurrences[fc]}")

    closing = [r for r in hits if r['functional'] == 1]
    # also closing via (c) large factors not in hits list
    closing_c_large = [fc for fc in c_functional1 if len(fc) - 1 > 18]
    log(f"distinct square factors scored (deg<=18 or a/b): {len(hits)}; "
        f"closing c5+c6=1 among them: {len(closing)}; "
        f"closing (c) large factors: {len(closing_c_large)}; "
        f"unresolved: {len(unresolved)}")
    for r in hits:
        log(f"  square factor {r['family']} {r['provenance']} deg={r['deg']} "
            f"coords={r['coords']} c5+c6={r['functional']} "
            f"also={len(r['also'])} other provenances")
    if closing or closing_c_large:
        new_span = oc.f2_rank(list(known_coords.values()) +
                              [r['coords'] for r in closing] +
                              [c_factor_coords[fc]
                               for fc in closing_c_large])
        log(f"known span with closing hits: rank {new_span}/6")
    print(f"RESULT swarm112_c19_R4 "
          f"mobius_raw={raw_a} mobius_dedup={len(mobius)} "
          f"mobius_screen_survivors={len(survivors_a)} "
          f"composed_dedup={len(composed)} "
          f"vfirst_v={len(vs)} vfirst_irreducible={n_irred} "
          f"vfirst_reducible={n_reducible} "
          f"vfirst_distinct_factors={len(c_factor_coords)} "
          f"distinct_square_factors_deg_le_18_or_ab={len(hits)} "
          f"closing_c5c6_1={len(closing) + len(closing_c_large)} "
          f"unresolved={len(unresolved)} "
          f"known_span=5/6 delta_paid=0 closes=0 grh=1 isoUsed=1 "
          f"kerDimUpper=7 EXIT:0")
    print("Friction footer: R4's three families are each cheap to state "
          "but the exact square decision in Q[y]/(w) is the real cost: "
          "norm-square alone leaves survivors (16/496 raw at d=19 in "
          "probing) and sympy algebraic-field factorisation of "
          "T^2-f(alpha) did not finish in 120s even for controls, so "
          "the decision here is norm + rigorous local obstruction at "
          "squarefree-mod-p primes + Hensel/rational reconstruction "
          "with exact verification, unresolved survivors reported "
          "rather than killed.  Rule: orbit-variant claims must state "
          "the square-decision method and its unresolved list; a "
          "norm-screen survivor is not a divisor and a screen kill "
          "without a Legendre/local witness is not a proof.")
    return 0


if __name__ == '__main__':
    sys.exit(main())
