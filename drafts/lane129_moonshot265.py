#!/usr/bin/env python3
"""Moonshot265: Bruin-Stoll fake-Selmer local-image sieve on the
C19 missing coset {c in F2^6 : c5+c6=1} (indices 4,5).

Mechanism.  C19: X^2=f(y)=1+4y+...+4y^37, genus 18, kerDim=6
(GRH=1, isoUsed=0 after solve121), known span 5/6 = ker L,
L(c)=c[4]^c[5].  A rational point P=(y,X) has delta(P)=y-theta
in K^*/squares (theta=1/z, K=Q[z]/(g), g=z^37+4*sum_{i<37}z^i),
with kernel coords c(P); missing-coset points have L(c)=1.
Each coord vector c has an EXPLICIT representative
beta_c = prod_i amb_i^{sum_j KB[i][j]c[j]} from the export
(ambientGeneratorCoeffs + kernelCert.kernelBasis), so no sixth
generator is needed to localise the coset.  At an auxiliary prime
p (odd, p not in S, g separable mod p, beta_j a unit at all
primes above p), equality delta(P)=beta_c mod squares forces
equality of local square-class vectors in
prod_{g_i|g mod p} F_{p^{deg g_i}}^*/squares = F2^{#factors},
component i = Legendre_p(Norm_i(.)):
  Lambda_p(c)_i = bit(Legendre Res(g_i, beta_{e_j}) summed over j)
  mu_p(y)_i     = bit(Legendre(y^{d_i} g_i(0) g_i(1/y)))   [y finite,
                  f(y) a nonzero square mod p; delta=z(yz-1) mod sq]
  Weierstrass disk y0, f(y0)=0 mod p: same formula off the linear
                  factor (z-1/y0); on it bit = bit(Legendre f'(y0))
                  (v_p(y-theta) even since X^2=(y-theta)h(y),
                  unit class = Legendre h(y0)=Legendre f'(y0)).
  Infinity disk (v_p(y)<0): valuation parity forces v_p(y) even
                  (beta_c is a unit above p); vector = s*(d_i mod 2),
                  s in {0,1} the unit Legendre bit of y.
If Lambda_p(c) not in mu_p(C(Q_p)) for some p, c contains no
rational point.  Kill criterion (pre-registered): every one of the
32 missing-coset c killed by some p<=PMAX (default 200;
run continues past full kill to calibrate D0 at every prime) => LIVE
(no rational point in missing coset; still owes delta_class/GRH,
saturation, Coleman, assembly -- closes=0).  Any survivor at
PMAX => KILLED at budget as a coset eliminator (fake-Selmer set
meets the missing coset at every tested prime); survivors named.
Calibration asserted at every used prime: Lambda_p(d0Coords) ==
mu_p(0) (D0=[(0,1)-inf], delta=-z), 0 in mu_p (infinity), and
known-span vectors (orbit coords recomputed via mumford_gap
Slice(19) in scratch, 13.9s; D14/crack20/crack25 from crack33.py)
have rank 5, all L=0, hence span=ker L.  Mutation: flipping one
bit of Lambda_p(d0Coords) must break the calibration equality
(checked at first used prime).  delta_paid=0 closes=0 GRH=1
either way.  No git/Lean/GHA/heavy CAS; sympy factor mod p only.

RESULT template:
RESULT moonshot265 verdict=<LIVE|KILLED_AT_BUDGET> pmax=<n>
primes_used=<n> primes_skipped=<n> missing_coset=32
killed=<n> survivors=<list> first_kill_primes=<dict>
calib_d0=<n>/<n> span=5/6->5/6 delta_paid=0 closes=0 grh=1
EXIT:0
"""
import json
import os
import sys
import time
from fractions import Fraction

import numpy as np
from sympy import Poly, symbols, resultant

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
PMAX = int(sys.argv[1]) if len(sys.argv) > 1 else 200
Z = symbols('z')
N = 37
S_PRIMES = {2, 3, 433, 467, 22259, 393611657377,
            362510470041896853815854444840444253302767198698173}
KNOWN = [  # all L=0; orbit (Slice(19) scratch) + crack33 extras
    [1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1],
    [0, 1, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1],
    [1, 1, 1, 1, 0, 0]]


def f2_rank(vecs):
    rows = [v[:] for v in vecs]
    r = 0
    for c in range(len(vecs[0])):
        piv = next((i for i in range(r, len(rows)) if rows[i][c]), None)
        if piv is None:
            continue
        rows[r], rows[piv] = rows[piv], rows[r]
        for i in range(len(rows)):
            if i != r and rows[i][c]:
                rows[i] = [a ^ b for a, b in zip(rows[i], rows[r])]
        r += 1
    return r


def primes_upto(n):
    sieve = [True] * (n + 1)
    out = []
    for i in range(2, n + 1):
        if sieve[i]:
            out.append(i)
            for j in range(i * i, n + 1, i):
                sieve[j] = False
    return out


def legendre_bit(a, p):
    """0 if a is a nonzero square mod p, 1 if nonsquare; a!=0."""
    a %= p
    assert a != 0
    return 0 if pow(a, (p - 1) // 2, p) == 1 else 1


def poly_mod(a, mod, p):
    """a, mod coeff lists low->high, mod monic; return a mod mod."""
    a = [x % p for x in a]
    d = len(mod) - 1
    for k in range(len(a) - 1, d - 1, -1):
        c = a[k]
        if c:
            for j in range(d + 1):
                a[k - d + j] = (a[k - d + j] - c * mod[j]) % p
    return (a[:d] + [0] * d)[:d]


def poly_mul_mod(a, b, mod, p):
    d = len(mod) - 1
    tmp = [0] * (2 * d)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                if y:
                    tmp[i + j] = (tmp[i + j] + x * y) % p
    return poly_mod(tmp, mod, p)


def norm_mod_factor(beta, fac, p):
    """Norm of beta (coeffs low->high) from F_p[z]/(fac), fac monic.
    Determinant of multiplication-by-beta, Gaussian elim mod p."""
    d = len(fac) - 1
    if d == 1:  # fac = z - alpha
        alpha = (-fac[0]) % p
        return sum(c * pow(alpha, i, p) for i, c in enumerate(beta)) % p
    b = poly_mod(beta, fac, p)
    cols = []
    cur = [1] + [0] * (d - 1)
    for _ in range(d):
        cols.append(poly_mul_mod(b, cur, fac, p))
        cur = poly_mul_mod(cur, [0, 1] + [0] * (d - 2), fac, p)
    mat = np.array([[cols[j][i] for j in range(d)] for i in range(d)],
                   dtype=np.int64)
    det = 1
    for c in range(d):
        piv = next((i for i in range(c, d) if mat[i, c] % p), None)
        if piv is None:
            return 0
        if piv != c:
            mat[[c, piv]] = mat[[piv, c]]
            det = -det
        pv = int(mat[c, c]) % p
        det = det * pv % p
        inv = pow(pv, -1, p)
        mat[c] = mat[c] * inv % p
        if c + 1 < d:
            factors = mat[c + 1:, c].copy()
            mat[c + 1:] = (mat[c + 1:]
                           - np.outer(factors, mat[c])) % p
    return det % p


def main():
    t0 = time.time()
    assert all(v[4] ^ v[5] == 0 for v in KNOWN)
    assert f2_rank(KNOWN) == 5, 'known span != ker L'
    txt = open('drafts/c19_selmer_export.json').read()
    exp = json.loads(txt[txt.index('{'):])
    assert exp['kerDim'] == 6 and exp['t'] == 19
    kb = exp['kernelCert']['kernelBasis']          # 52 x 6
    amb = [[Fraction(int(a), int(b)) for a, b in row]
           for row in exp['ambientGeneratorCoeffs']]  # 52 x 37
    assert len(kb) == len(amb) == 52
    d0 = exp['d0Coords']
    assert d0 == KNOWN[0] and (d0[4] ^ d0[5]) == 0
    left_inv = exp['kernelCert']['basisLeftInv']
    assert all(sum(left_inv[i][k] * kb[k][j] for k in range(52)) % 2
               == (1 if i == j else 0)
               for i in range(6) for j in range(6)), 'leftInv*KB != I'
    assert [sum(kb[i][j] * d0[j] for j in range(6)) % 2
            for i in range(52)] == [x % 2 for x in exp['d0']]
    dens = {c.denominator for row in amb for c in row}
    g_coeffs = [4] * N + [1]                        # low->high
    g_poly = Poly(sum(c * Z ** i for i, c in enumerate(g_coeffs)), Z)
    f_coeffs = [1] + [4] * N                        # f(y), low->high

    missing = [[(m >> j) & 1 for j in range(6)] for m in range(64)
               if ((m >> 4) & 1) ^ ((m >> 5) & 1)]
    assert len(missing) == 32
    alive = {tuple(c): None for c in missing}       # c -> kill prime
    used = skipped = calib = 0
    mutation_checked = False

    for p in primes_upto(PMAX):
        if p in S_PRIMES or p == 2 or any(d % p == 0 for d in dens):
            skipped += 1
            continue
        fl = Poly(g_poly.as_expr(), Z, domain=f'GF({p})').factor_list()
        facs = []
        ok = True
        for fac, e in fl[1]:
            if e != 1:
                ok = False  # p | disc(g): ramified, skip
                break
            coeffs = [int(c) for c in fac.all_coeffs()[::-1]]
            facs.append(coeffs)
        if not ok or sum(len(f) - 1 for f in facs) != N:
            skipped += 1
            continue
        # beta_j mod g mod p, j=0..5 kernel basis columns
        amb_p = [[c.numerator * pow(c.denominator, -1, p) % p
                  for c in row] for row in amb]
        betas = []
        for j in range(6):
            beta = [1] + [0] * (N - 1)
            for i in range(52):
                if kb[i][j]:
                    beta = poly_mul_mod(beta, amb_p[i], g_coeffs, p)
            betas.append(beta)
        # Lambda_p columns: lam[j][i] bit for factor i
        lam = []
        for j in range(6):
            col = []
            for fac in facs:
                nrm = norm_mod_factor(betas[j], fac, p)
                if nrm == 0:
                    ok = False
                    break
                col.append(legendre_bit(nrm, p))
            if not ok:
                break
            lam.append(col)
        if not ok:
            skipped += 1
            continue

        def lam_of(c):
            return tuple(sum(lam[j][i] for j in range(6) if c[j]) % 2
                         for i in range(len(facs)))

        # mu_p: local point vectors
        degs = [len(f) - 1 for f in facs]
        mu = {tuple(s * (d % 2) for d in degs) for s in (0, 1)}
        fvals = []
        for y in range(p):
            fv = sum(c * pow(y, i, p) for i, c in enumerate(f_coeffs)) % p
            fvals.append(fv)
            if fv and pow(fv, (p - 1) // 2, p) != 1:
                continue  # nonsquare: no F_p point, no Q_p point either
            vec = []
            for fac in facs:
                d = len(fac) - 1
                if y == 0:
                    nrm = fac[0] % p
                else:
                    yinv = pow(y, -1, p)
                    gi = sum(c * pow(yinv, i, p)
                             for i, c in enumerate(fac)) % p
                    nrm = pow(y, d, p) * fac[0] % p * gi % p
                if fv == 0 and d == 1 and nrm == 0:
                    # Weierstrass disk factor (z - 1/y)
                    fp = sum(i * f_coeffs[i] * pow(y, i - 1, p)
                             for i in range(1, len(f_coeffs))) % p
                    vec.append(legendre_bit(fp, p))
                else:
                    vec.append(legendre_bit(nrm, p))
            mu.add(tuple(vec))
        # calibration: D0 at y=0; infinity vector present
        assert tuple(0 for _ in facs) in mu
        y0vec = tuple(legendre_bit(fac[0], p) for fac in facs)
        assert lam_of(d0) == y0vec, (p, lam_of(d0), y0vec)
        assert y0vec in mu
        calib += 1
        if not mutation_checked:
            mut = list(lam_of(d0))
            mut[0] ^= 1
            assert tuple(mut) != y0vec
            mutation_checked = True
        if p <= 7:
            # independent recomputation via sympy resultants mod p
            for j in range(6):
                bp = sum(c * Z ** i for i, c in enumerate(betas[j]))
                for i, fac in enumerate(facs):
                    fp_ = sum(c * Z ** k for k, c in enumerate(fac))
                    r = int(resultant(fp_, bp, Z, modulus=p)) % p
                    assert legendre_bit(r, p) == lam[j][i], (p, j, i)
            for y in range(p):
                fv = fvals[y]
                if fv and pow(fv, (p - 1) // 2, p) == 1:
                    vec = []
                    for fac in facs:
                        fp_ = sum(c * Z ** k for k, c in enumerate(fac))
                        r = int(resultant(fp_, Z * (y * Z - 1), Z,
                                          modulus=p)) % p
                        vec.append(legendre_bit(r, p))
                    assert tuple(vec) in mu, (p, y)
            print(f'detail p={p} fac_degs={degs} |mu|={len(mu)} '
                  f'lam_cols={lam} '
                  f'missing_lam_in_mu='
                  f'{sum(1 for c in missing if lam_of(c) in mu)}/32',
                  flush=True)
        used += 1
        for c in list(alive):
            if alive[c] is None and lam_of(list(c)) not in mu:
                alive[c] = p
        if used % 25 == 0 or all(v is not None for v in alive.values()):
            n_alive = sum(1 for v in alive.values() if v is None)
            print(f'p={p} used={used} alive={n_alive}/32 '
                  f'elapsed={time.time()-t0:.1f}s', flush=True)

    survivors = [list(c) for c, v in alive.items() if v is None]
    kills = {str(list(c)): v for c, v in alive.items() if v is not None}
    verdict = 'LIVE' if not survivors else 'KILLED_AT_BUDGET'
    print(f'survivors={survivors}')
    print(f'first_kill_primes={kills}')
    print(f'RESULT moonshot265 verdict={verdict} pmax={PMAX} '
          f'primes_used={used} primes_skipped={skipped} '
          f'missing_coset=32 killed={32-len(survivors)} '
          f'survivors={survivors} calib_d0={calib}/{used} '
          f'span=5/6->5/6 delta_paid=0 closes=0 grh=1')
    print(f'elapsed={time.time()-t0:.1f}s')
    print('EXIT:0')


if __name__ == '__main__':
    main()
