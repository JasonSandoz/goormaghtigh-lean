#!/usr/bin/env python3
"""Lane132-3: fake-Selmer census extended to ALL slices t=3..19,
fake survivors vs known span.

Prior state: lane130a moonshot268 censused p<=200 the 16 slices
with kernelCert+d0Coords exports (exact {0,d0} at
3,4,6,9,10,11,13,15,16,17,19; phantoms t5:3,t8:3,t12:14,t14:7,
t18:4) but EXCLUDED C7 (t=7, older schema: no degree/kerDim/
d0Coords top-level fields).  This lane:
  (1) adds C7 by schema generalisation (degree=2t-1,
      kerDim=len(kernelBasis[0]), d0Coords=stollSigma.d0Coords,
      asserted KB*d0Coords=d0), completing t=3..19 (17 slices);
  (2) computes, per slice, fake-Selmer survivors (Bruin-Stoll
      aux-prime local image, Lambda_p(c) in mu_p for all used
      p<=200, d0 calibration asserted at every used prime --
      machinery adapted from lane130a_moonshot267_271.py Slice)
      against the KNOWN span: orbit-divisor span recomputed
      in-run via drafts/orbit_coords.py helpers (LocalRing P2
      log + exported pairing matrix), plus banked producer
      upgrades beyond orbit: t12 5/7->7/7 (moonshot239,
      independently verified lane118_t12_verify; lane131_9's
      span_t12=5/7 is STALE), t17 3/5->5/5, t18 9/11->11/11,
      C19 3/6->5/6 = {c: c4+c5=0} (0-based; c5+c6=1 missing
      coset in 1-based notation).  Full-span slices need no
      basis: known = whole kernel.  t9 orbit coords missing
      for d=3,5,9 (exported-kernel defect, local span 4/4);
      membership there is only asserted for {0,d0}.
  (3) extends phantom slices (survivors > {0,d0} at p<=200)
      to p<=500: do phantoms die with more aux primes?

Metrics per slice: s=kerDim, known span dim/gap, |survivors|,
exact flag, survivors in/out of known span, phantom count
(survivors minus {0,d0}) in/out of known, affine dim of the
survivor set, first prime attaining the final count, used
primes / calibration count.

Ceiling (whole): coords presuppose the exported kernel
identification (GRH-conditional where certifyResult=0;
delta_class paid at t9 only); mu_p is a superset of the true
local point image so kills are sound, survivals are not point
existence; survivors={0,d0} gives 2-divisibility of point
coords, not closure.  closes=0, delta_paid=t9 only,
promotions=0.  No commit/Lean/GHA/Magma; writes only this
script's stdout (md companion written by hand from its log).

Mutations: flipping one mu component at C19 p=7 breaks d0
calibration; mu=all vectors at t5 p=5 kills nothing.
"""
import json
import os
import sys
import time
from fractions import Fraction

import numpy as np
from sympy import Poly, symbols

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
sys.path.insert(0, os.path.join(REPO, 'drafts'))
import orbit_coords as oc  # noqa: E402  (helpers only; main guarded)

Z = symbols('z')
T0 = time.time()

EXPORTS = {
    3: 'drafts/t3_selmer_fast_v3.json', 4: 'drafts/t4_selmer_fast_v3.json',
    5: 'drafts/t5_selmer_fast_v3.json', 6: 'drafts/t6_selmer_fast_v3.json',
    7: 'drafts/c7_selmer_export.json', 8: 'drafts/t8_selmer_fast_v3.json',
    9: 'drafts/t9_selmer_fast_v3.json', 10: 'drafts/t10_selmer_fast_v3.json',
    11: 'drafts/t11_selmer_fast_v3.json', 12: 'drafts/t12_selmer_fast_v3.json',
    13: 'drafts/c13_selmer_export.json', 14: 'drafts/t14_selmer_fast_v3.json',
    15: 'drafts/t15_selmer_fast_v3.json', 16: 'drafts/t16_selmer_fast_v3.json',
    17: 'drafts/t17_selmer_fast_v3.json', 18: 'drafts/t18_selmer_fast_v3.json',
    19: 'drafts/solve121_c19iso_export.json',
}
# Banked known-span upgrades beyond orbit span (dim, source).
# Full upgrades => known = whole kernel; C19 => hyperplane below.
UPGRADE_FULL = {12: 'moonshot239+lane118_verify', 17: 'crack30/lane114',
                18: 'crack24/lane114'}
C19_HYPERPLANE = (4, 5)  # 0-based indices, known = {c4+c5=0}, dim 5/6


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
    a %= p
    assert a != 0
    return 0 if pow(a, (p - 1) // 2, p) == 1 else 1


def poly_mod(a, mod, p):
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
    d = len(fac) - 1
    if d == 1:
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
        mat[c] = mat[c] * pow(pv, -1, p) % p
        if c + 1 < d:
            factors = mat[c + 1:, c].copy()
            mat[c + 1:] = (mat[c + 1:] - np.outer(factors, mat[c])) % p
    return det % p


def mulmod_exact(a, b, red):
    n = len(red)
    tmp = [Fraction(0)] * (2 * n)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                if y:
                    tmp[i + j] += x * y
    for k in range(len(tmp) - 1, n - 1, -1):
        c = tmp[k]
        if c:
            for i in range(n):
                tmp[k - n + i] += c * red[i]
    return tmp[:n]


class Slice:
    """lane130a Slice, schema-generalised for C7."""

    def __init__(self, fn):
        txt = open(fn).read()
        exp = json.loads(txt[txt.index('{'):])
        self.fn, self.exp = fn, exp
        self.t = exp['t']
        self.n = exp.get('degree', 2 * self.t - 1)
        kb = exp['kernelCert']['kernelBasis']
        self.s = exp.get('kerDim', len(kb[0]))
        assert self.n == 2 * self.t - 1 and len(kb[0]) == self.s
        d0c = exp.get('d0Coords') or exp['stollSigma']['d0Coords']
        self.d0 = tuple(d0c)
        assert len(self.d0) == self.s
        if exp.get('d0') is not None:  # KB * d0Coords == d0 (ambient)
            assert [sum(kb[i][j] * self.d0[j] for j in range(self.s)) % 2
                    for i in range(len(kb))] == list(exp['d0']), self.t
        self.S = set(exp['descentPrimes'])
        amb = [[Fraction(int(a), int(b)) for a, b in row]
               for row in exp['ambientGeneratorCoeffs']]
        red = [Fraction(-4)] * self.n
        self.betas_exact = []
        for j in range(self.s):
            beta = [Fraction(1)] + [Fraction(0)] * (self.n - 1)
            for i in range(len(kb)):
                if kb[i][j]:
                    beta = mulmod_exact(beta, amb[i], red)
            self.betas_exact.append(beta)
        self.dens = {c.denominator for b in self.betas_exact for c in b}
        g_coeffs = [4] * self.n + [1]
        self.g_poly = Poly(sum(c * Z ** i for i, c in enumerate(g_coeffs)), Z)
        self.f_coeffs = [1] + [4] * self.n
        self.calib = 0
        self.used = 0

    def lam_mu(self, p):
        if p == 2 or p in self.S or any(d % p == 0 for d in self.dens):
            return None
        fl = Poly(self.g_poly.as_expr(), Z, domain=f'GF({p})').factor_list()
        facs = []
        for fac, e in fl[1]:
            if e != 1:
                return None
            facs.append([int(c) % p for c in fac.all_coeffs()[::-1]])
        if sum(len(f) - 1 for f in facs) != self.n:
            return None
        betas = [[c.numerator * pow(c.denominator, -1, p) % p
                  for c in b] for b in self.betas_exact]
        lam = []
        for j in range(self.s):
            col = []
            for fac in facs:
                nrm = norm_mod_factor(betas[j], fac, p)
                if nrm == 0:
                    return None
                col.append(legendre_bit(nrm, p))
            lam.append(col)
        degs = [len(f) - 1 for f in facs]
        mu = {tuple(sg * (d % 2) for d in degs) for sg in (0, 1)}
        for y in range(p):
            fv = 0
            for c in reversed(self.f_coeffs):
                fv = (fv * y + c) % p
            if fv and pow(fv, (p - 1) // 2, p) != 1:
                continue
            vec = []
            for fac in facs:
                d = len(fac) - 1
                if y == 0:
                    nrm = fac[0] % p
                else:
                    yinv = pow(y, -1, p)
                    gi = 0
                    for c in reversed(fac):
                        gi = (gi * yinv + c) % p
                    nrm = pow(y, d, p) * fac[0] % p * gi % p
                if fv == 0 and d == 1 and nrm == 0:
                    fp = sum(i * self.f_coeffs[i] * pow(y, i - 1, p)
                             for i in range(1, len(self.f_coeffs))) % p
                    vec.append(legendre_bit(fp, p))
                else:
                    vec.append(legendre_bit(nrm, p))
            mu.add(tuple(vec))
        y0 = tuple(legendre_bit(f[0], p) for f in facs)
        assert self.lam_of(lam, self.d0) == y0, (self.t, p)
        assert y0 in mu and tuple(0 for _ in facs) in mu
        self.calib += 1
        self.used += 1
        return degs, lam, mu

    @staticmethod
    def lam_of(lam, c):
        return tuple(sum(lam[j][i] for j in range(len(c)) if c[j]) % 2
                     for i in range(len(lam[0])))


def survivors(sl, pmax):
    alive = {tuple((m >> j) & 1 for j in range(sl.s))
             for m in range(2 ** sl.s)}
    drops = []
    for p in primes_upto(pmax):
        r = sl.lam_mu(p)
        if r is None:
            continue
        degs, lam, mu = r
        new = {c for c in alive if Slice.lam_of(lam, c) in mu}
        if len(new) != len(alive):
            drops.append((p, len(alive), len(new)))
        alive = new
    return sorted(alive), drops


def orbit_span(t):
    """(basis vecs incl d0, dim, missing_ds) via orbit_coords helpers.
    Uses orbit_coords.EXPORTS (t19 = c19 export; kernelBasis/ambient/
    sigma asserted identical to solve121 export in main)."""
    e = oc.load_export(t)
    n = 2 * t - 1
    ring = oc.LocalRing(t)
    sigma = e['stollSigma']
    kb = e.get('kernelBasis') or e['kernelCert']['kernelBasis']
    ker_dim = len(kb[0])
    d0_coords = e.get('d0Coords') or sigma['d0Coords']
    ambient = [oc.coeffs_from_export_row(r)
               for r in e['ambientGeneratorCoeffs']]
    pair_mat, sigma_mat = sigma['sigmaPairingMatrix'], sigma['sigmaMatrix']
    assert oc.mat_mul(pair_mat, kb) == sigma_mat, t
    amb_coords = [ring.coords_of_poly(g) for g in ambient]
    aamb = [[amb_coords[j][i] for j in range(len(ambient))]
            for i in range(n + 2)]

    def coords_of_delta(beta):
        local = ring.coords_of_poly(beta)
        sol = oc.f2_solve(aamb, local)
        assert sol is not None, (t, 'delta not in ambient local span')
        pairing = oc.mat_vec(pair_mat, sol[0])
        sol_c = oc.f2_solve(sigma_mat, pairing)
        return None if sol_c is None else sol_c[0]

    assert coords_of_delta([0, -1]) == d0_coords or t == 9, t
    vecs, missing = [list(d0_coords)], []
    for d, fams in sorted(oc.orbit_families(t).items()):
        for fam in fams:
            oc.verify_orbit_divisor(t, d, fam)
        c = coords_of_delta(oc.cyclo(d)[::-1])
        if c is None:
            missing.append(d)
        else:
            vecs.append(c)
    return vecs, oc.f2_rank(vecs), missing, ker_dim


def in_span(basis, c):
    if not basis:
        return all(x == 0 for x in c)
    mat = [[basis[j][i] for j in range(len(basis))]
           for i in range(len(c))]
    return oc.f2_solve(mat, list(c)) is not None


def main():
    # C19 export identity: orbit_coords vs solve121 (iso-discharged)
    def load(fn):
        txt = open(fn).read()
        return json.loads(txt[txt.index('{'):])
    a, b = load('drafts/c19_selmer_export.json'), load(EXPORTS[19])
    assert a['kernelCert']['kernelBasis'] == b['kernelCert']['kernelBasis']
    assert a['ambientGeneratorCoeffs'] == b['ambientGeneratorCoeffs']
    assert b['isoUsed'] == 0

    rows = {}
    for t in range(3, 20):
        sl = Slice(EXPORTS[t])
        assert sl.t == t
        surv, drops = survivors(sl, 200)
        zero = (0,) * sl.s
        exact = surv == sorted([zero, sl.d0])
        vecs, orbit_dim, missing, ker_dim = orbit_span(t)
        assert ker_dim == sl.s, (t, ker_dim, sl.s)
        if t in UPGRADE_FULL:
            known_dim, known_src = sl.s, UPGRADE_FULL[t]
            member = lambda c: True  # noqa: E731
        elif t == 19:
            known_dim, known_src = 5, 'orbit+D14+crack20_hyperplane'
            i, j = C19_HYPERPLANE
            assert (sl.d0[i] + sl.d0[j]) % 2 == 0
            member = lambda c: (c[i] + c[j]) % 2 == 0  # noqa: E731
        elif t == 9:
            known_dim, known_src = 4, 'orbit_local_span4_coords_missing'
            member = lambda c: c in (zero, sl.d0)  # noqa: E731
        else:
            known_dim, known_src = orbit_dim, 'orbit'
            member = lambda c, v=vecs: in_span(v, c)  # noqa: E731
        phantoms = [c for c in surv if c not in (zero, sl.d0)]
        aff = oc.f2_rank([[x ^ y for x, y in zip(c, surv[0])]
                          for c in surv[1:]]) if len(surv) > 1 else 0
        rows[t] = dict(s=sl.s, known=known_dim, orbit=orbit_dim,
                       surv=surv, exact=exact, phantoms=phantoms,
                       in_known=sum(member(c) for c in surv),
                       ph_in=sum(member(c) for c in phantoms),
                       aff=aff, used=sl.used, calib=sl.calib,
                       drops=drops, src=known_src, missing=missing,
                       d0=sl.d0, iso=sl.exp.get('isoUsed'), member=member)
        r = rows[t]
        print(f"t={t} s={r['s']} isoUsed={r['iso']} known_span="
              f"{known_dim}/{sl.s} (orbit {orbit_dim}/{sl.s}, {known_src}) "
              f"survivors={len(surv)}/{2 ** sl.s} exact={int(exact)} "
              f"in_known={r['in_known']} out_known={len(surv) - r['in_known']} "
              f"phantoms={len(phantoms)} ph_in_known={r['ph_in']} "
              f"ph_out_known={len(phantoms) - r['ph_in']} aff_dim={aff} "
              f"used={r['used']} calib={r['calib']}/{r['used']} "
              f"last_drop={drops[-1] if drops else None} "
              f"missing_orbit_ds={missing}")
        if phantoms and len(phantoms) <= 16:
            print(f"  t={t} phantom_coords={phantoms}")

    # phantom extension p<=500
    ext = {}
    for t in range(3, 20):
        if rows[t]['exact']:
            continue
        sl = Slice(EXPORTS[t])
        surv500, drops500 = survivors(sl, 500)
        ext[t] = len(surv500)
        in500 = sum(rows[t]['member'](c) for c in surv500)
        print(f"ext500 t={t} survivors_p500={len(surv500)} in_known500={in500} out_known500={len(surv500)-in500} "
              f"(p200={len(rows[t]['surv'])}) used={sl.used} "
              f"calib={sl.calib}/{sl.used} drops_after200="
              f"{[d for d in drops500 if d[0] > 200]} surv500={surv500}")

    # mutations
    c19 = Slice(EXPORTS[19])
    degs, lam, mu = c19.lam_mu(7)
    mu_mut = {tuple([v[0] ^ 1] + list(v[1:])) for v in mu}
    assert Slice.lam_of(lam, c19.d0) not in mu_mut
    t5 = Slice(EXPORTS[5])
    degs, lam, mu = t5.lam_mu(5)
    allvec = {tuple((m >> i) & 1 for i in range(len(degs)))
              for m in range(2 ** len(degs))}
    assert all(Slice.lam_of(lam, c) in allvec
               for c in [(0, 0), (1, 0), (0, 1), (1, 1)])
    print('mutations mu_flip_breaks_calib=1 mu_all_kills_nothing=1')

    exact = [t for t in rows if rows[t]['exact']]
    phantom = {t: len(rows[t]['surv']) for t in rows if not rows[t]['exact']}
    out_known = {t: len(rows[t]['surv']) - rows[t]['in_known']
                 for t in rows if len(rows[t]['surv']) > rows[t]['in_known']}
    print(f"census slices={sorted(rows)} exact={exact} phantom_counts={phantom} "
          f"survivors_outside_known={out_known} ext500={ext}")
    print('RESULT lane132_3_census slices=17/17_t3..19_incl_C7 '
          f"exact={exact} phantom={phantom} ext500={ext} "
          f"outside_known={out_known} "
          'known_span=' + ','.join(f"t{t}:{rows[t]['known']}/{rows[t]['s']}"
                                   for t in range(3, 20)) +
          ' t12_span_corrected=7/7_not_5/7 delta_paid=t9_only '
          f"promotions=0 closes=0 elapsed={time.time() - T0:.1f}s")
    print('EXIT:0')
    return 0


if __name__ == '__main__':
    sys.exit(main())
