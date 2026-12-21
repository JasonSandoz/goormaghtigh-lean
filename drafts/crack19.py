#!/usr/bin/env python3
"""Moonshot crack19: ternary Mumford u of degree 5..12 at t17/t18/C19.

Context (repo state, 2026-12-21): H2 open, ~83/57% judgement.
Cyclotomic orbit divisors (crack4/crack13-16, orbit_coords.py) raised
the known span in the computed (GRH-conditional-ambient) 2-Selmer
kernel to

    t17 span 3/5    t18 span 9/11    C19 span 4/6 (incl. D14)

gap exactly 2 at each hard slice.  mumford_gap.py searched, at gap
slices, v-first factor spaces, degree-2 box |a|,|b|<=120, degree-3
box |coeffs|<=8 and degree-4 box |coeffs|<=5 -- but no Mumford u of
degree >=5 outside the cyclotomic families.  Orbit u=Phi_d and D14's
u=Phi_14 are ternary (coeffs in {-1,0,1}); t9's extra generator D1
had degree 8.  Moonshot: the remaining gap-2 generators at
t17/t18/C19 are ternary Mumford u of degree 5..12, which would fill
the span, make enlarged-Gamma cond2 vacuous at the hard slices (as
orbit_cond2.py found at C13/t15), and leave only delta_class
(Poitou/R6) plus Coleman true-annihilator on those rows.

Search space, exact: monic u, deg m in 5..12, coeffs c_0..c_{m-1}
in {-1,0,1}, c_0 != 0 (c_0=0 is a D0 component, already counted).
Necessary condition: w = f_t mod u is a square in Q[y]/(u), hence
Norm(w) is a nonnegative rational square, hence Norm(w) mod p is a
quadratic residue or 0 for every prime p.  Screen: batch determinant
of multiplication-by-w over F_p (numpy, chunked) for 10 primes
101..149; survivors get exact Norm(w) (Bareiss, mumford_gap
machinery) and an exact square test; exact passers get v with
v^2 = w reconstructed componentwise over the Q-factorisation of u
(PARI nfeltissquare + nfbasistoalg for deg>=2 factors -- sqrt comes
back in integral-basis coordinates, converted before use; CRT over
Q for reducible u), verified by exact division u | v^2 - f_t, then
scored by local/kernel span against the orbit (+D14 at C19) base
recomputed via mumford_gap.Slice / orbit_coords machinery.

Calibration (must be recovered, none span-raising vs augmented
base): t17 u=Phi_11 (m=10), t18 u=Phi_7, Phi_9 (m=6), C19
u=Phi_7, Phi_14 (m=6).  Mutation control: f_17+2y at u=Phi_11 has
exact norm 683, nonsquare (f+2 would give w=3, norm 3^10, a square
-- constant mutations at a v=1 orbit divisor are invisible to the
norm filter).  Batch-determinant self-test vs exact norm
mod p on random ternary u.

Kill criterion (pre-registered): no span-raising ternary u at any
of t17/t18/C19 kills this as a closure route (absence in this box
proves nothing about larger coefficients / degree >12).  A raising
hit still owes independence in J(Q) (x) Q, saturation, enlarged
cond2 and Coleman logs; delta_paid=0 either way, GRH labels whole.

Light only: numpy batch screen + exact integer arithmetic; PARI
only on exact-norm passers, function-wrapped, stdin closed, RESULT
asserted.  No git, no Lean, no heavy CAS, no nfhilbert.
"""
import itertools
import os
import subprocess
import sys
import tempfile
import time
from fractions import Fraction
from math import isqrt

import numpy as np

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
sys.path.insert(0, os.path.join(REPO, 'drafts'))

import orbit_coords as oc                    # noqa: E402
from mumford_gap import (Slice, f_coeffs, remainder_mod_monic,  # noqa: E402
                         norm_in_algebra, is_square_int)

TARGETS = [17, 18, 19]
DEGREES = list(range(5, 13))
SCREEN_PRIMES = [101, 103, 107, 109, 113, 127, 131, 137, 139, 149]
GP = os.path.expanduser('~/miniforge3/envs/sage/bin/gp')
CALIB = {
    17: [[1] * 11],                                   # Phi_11
    18: [[1] * 7, [1, 0, 0, 1, 0, 0, 1]],            # Phi_7, Phi_9
    19: [[1] * 7, [1, -1, 1, -1, 1, -1, 1]],         # Phi_7, Phi_14
}
D14_U = [1, -1, 1, -1, 1, -1, 1]
EXPECTED_SPAN = {17: 3, 18: 9, 19: 4}
EXPECTED_KER = {17: 5, 18: 11, 19: 6}


# ---------- batch norm screen over F_p ----------
def mul_y_batch(a, coeffs, p):
    """(a * y) mod u for batch a (N,m), u coeffs (N,m) c_0..c_{m-1}."""
    out = np.empty_like(a)
    out[:, 1:] = a[:, :-1]
    out[:, 0] = 0
    out -= a[:, -1:] * coeffs
    return out % p


def batch_norm_mod_p(t, coeffs, p):
    """Norm(f_t mod u) mod p for each ternary u row of coeffs (N,m)."""
    n, m = coeffs.shape
    cur = np.zeros((n, m), dtype=np.int64)
    cur[:, 0] = 1
    acc = np.zeros((n, m), dtype=np.int64)
    for coeff in f_coeffs(t):
        acc = (acc + coeff * cur) % p
        cur = mul_y_batch(cur, coeffs, p)
    # multiplication-by-w matrix, columns w*y^j mod u
    mat = np.empty((n, m, m), dtype=np.int64)
    cur = acc
    for j in range(m):
        mat[:, :, j] = cur
        cur = mul_y_batch(cur, coeffs, p)
    # batch determinant mod p, Gaussian elimination with row pivoting
    inv_table = np.zeros(p, dtype=np.int64)
    for a in range(1, p):
        inv_table[a] = pow(a, -1, p)
    det_sign = np.ones(n, dtype=np.int64)
    det_prod = np.ones(n, dtype=np.int64)
    a = mat
    for col in range(m):
        sub = a[:, col:, col] != 0
        piv = col + np.argmax(sub, axis=1)
        rows = np.arange(n)
        swap = piv != col
        if swap.any():
            tmp = a[rows[swap], col].copy()
            a[rows[swap], col] = a[rows[swap], piv[swap]]
            a[rows[swap], piv[swap]] = tmp
            det_sign[swap] *= -1
        pivot = a[:, col, col]
        det_prod = det_prod * pivot % p
        inv = inv_table[pivot]
        for row in range(col + 1, m):
            factor = a[:, row, col] * inv % p
            a[:, row, col:] = (a[:, row, col:]
                                - factor[:, None] * a[:, col, col:]) % p
    return det_sign * det_prod % p


def qr_mask(det, p):
    table = np.zeros(p, dtype=bool)
    table[0] = True
    for a in range(1, p):
        table[a] = pow(a, (p - 1) // 2, p) == 1
    return table[det]


def ternary_coeffs(m):
    """All (c_0..c_{m-1}) in {-1,0,1}^m with c_0 != 0, as (N,m) array."""
    n = 2 * 3 ** (m - 1)
    idx = np.arange(n, dtype=np.int64)
    coeffs = np.empty((n, m), dtype=np.int64)
    coeffs[:, 0] = np.where(idx % 2 == 0, -1, 1)
    rest = idx // 2
    for i in range(1, m):
        coeffs[:, i] = rest % 3 - 1
        rest //= 3
    return coeffs


def screen(t, m):
    """Ternary u of degree m passing Norm(w) QR screen at all primes."""
    coeffs = ternary_coeffs(m)
    tested = len(coeffs)
    for p in SCREEN_PRIMES:
        keep = np.zeros(len(coeffs), dtype=bool)
        chunk = 16384
        for s in range(0, len(coeffs), chunk):
            part = coeffs[s:s + chunk]
            keep[s:s + chunk] = qr_mask(batch_norm_mod_p(t, part, p), p)
        coeffs = coeffs[keep]
        if len(coeffs) == 0:
            break
    return tested, [list(map(int, row)) + [1] for row in coeffs]


# ---------- exact v reconstruction (PARI per factor + CRT over Q) ----------
def poly_str(coeffs):
    terms = []
    for i, c in enumerate(coeffs):
        if c:
            terms.append(f'({c})*x^{i}' if i else f'({c})')
    return '+'.join(terms) if terms else '0'


def pari_sqrt(u, w):
    """v coeffs (Fractions, len deg u) with v^2=w in Q[y]/(u), u
    irreducible deg>=2, or None.  PARI nfeltissquare; sqrt converted
    from integral basis via nfbasistoalg before reading coeffs."""
    script = (
        'main()={\n'
        f'  my(u = {poly_str(u)});\n'
        f'  my(w = {poly_str(w)});\n'
        '  my(nf = nfinit(u));\n'
        '  my(sq);\n'
        '  my(r = nfeltissquare(nf, Mod(w,u), &sq));\n'
        '  if(r, print("RESULT r=1 coeffs=", Vec(lift(nfbasistoalg(nf,sq)))),'
        ' print("RESULT r=0"));\n'
        '};\nmain();\nquit;\n')
    with tempfile.NamedTemporaryFile('w', suffix='.gp',
                                     delete=False) as fh:
        fh.write(script)
        path = fh.name
    try:
        out = subprocess.run([GP, '-q', path], stdin=subprocess.DEVNULL,
                             capture_output=True, text=True, timeout=120)
    finally:
        os.unlink(path)
    line = next((ln for ln in out.stdout.splitlines()
                 if ln.startswith('RESULT')), None)
    assert line is not None, ('no RESULT from gp', out.stdout, out.stderr)
    if 'r=0' in line:
        return None
    raw = line.split('coeffs=[', 1)[1].rstrip(']')
    vals = [Fraction(x.strip()) for x in raw.split(',') if x.strip()]
    coeffs = vals[::-1]                      # Vec(lift) is high->low
    coeffs += [Fraction(0)] * (len(u) - 1 - len(coeffs))
    return coeffs[:len(u) - 1]


def trim(a):
    a = list(a)
    while len(a) > 1 and a[-1] == 0:
        a.pop()
    return a


def poly_mod_frac(a, b):
    a = [Fraction(x) for x in a]
    b = [Fraction(x) for x in b]
    while len(a) >= len(b) and any(a):
        c = a[-1] / b[-1]
        k = len(a) - len(b)
        for j in range(len(b)):
            a[k + j] -= c * b[j]
        a = trim(a)
    return a


def poly_inv_mod_frac(a, b):
    """Inverse of a modulo b over Q (coprime), extended Euclid."""
    r0, r1 = [Fraction(x) for x in b], poly_mod_frac(a, b)
    s0, s1 = [Fraction(0)], [Fraction(1)]
    while any(r1) and len(r1) > 1:
        # quotient of r0 by r1
        q = [Fraction(0)] * (len(r0) - len(r1) + 1)
        rem = r0[:]
        while len(rem) >= len(r1) and any(rem):
            c = rem[-1] / r1[-1]
            k = len(rem) - len(r1)
            q[k] = c
            for j in range(len(r1)):
                rem[k + j] -= c * r1[j]
            rem = trim(rem)
        # s_new = s0 - q*s1
        prod = [Fraction(0)] * (len(q) + len(s1) - 1)
        for i, qi in enumerate(q):
            for j, sj in enumerate(s1):
                prod[i + j] += qi * sj
        s_new = [Fraction(0)] * max(len(s0), len(prod))
        for i, x in enumerate(s0):
            s_new[i] += x
        for i, x in enumerate(prod):
            s_new[i] -= x
        r0, r1, s0, s1 = r1, rem, s1, trim(s_new)
    assert len(r1) == 1 and r1[0] != 0, 'not coprime'
    return poly_mod_frac([x / r1[0] for x in s1], b)


def reconstruct_v_exact(t, u, w):
    """All v (up to sign, one returned) with u | v^2 - f_t, or []."""
    from sympy import Poly, symbols, factor_list
    y = symbols('y')
    upoly = Poly(sum(c * y ** i for i, c in enumerate(u)), y)
    _, factors = factor_list(upoly)
    if any(e > 1 for _, e in factors):
        return []                            # non-separable, flagged caller
    # componentwise sqrt
    comps = []
    for fac, _ in factors:
        ui = [int(c) for c in fac.all_coeffs()[::-1]]
        wi = poly_mod_frac(w, ui)
        wi += [Fraction(0)] * (len(ui) - 1 - len(wi))
        if all(x == 0 for x in wi):
            vi = [Fraction(0)] * (len(ui) - 1)
        elif len(ui) == 2:                   # linear factor y-a
            c = wi[0]
            if c < 0 or is_square_int(c.numerator) is None \
                    or is_square_int(c.denominator) is None:
                return []
            vi = [Fraction(isqrt(c.numerator), isqrt(c.denominator))]
        else:
            vi = pari_sqrt(ui, [int(x) for x in wi])
            if vi is None:
                return []
        comps.append((ui, vi))
    # CRT combine v = vi (mod ui)
    mod, v = comps[0]
    mod = [Fraction(x) for x in mod]
    for ui, vi in comps[1:]:
        ui_f = [Fraction(x) for x in ui]
        inv = poly_inv_mod_frac(mod, ui_f)
        diff = [Fraction(0)] * max(len(v), len(vi))
        for i, x in enumerate(vi):
            diff[i] += x
        for i, x in enumerate(v):
            diff[i] -= x
        step = poly_mod_frac(
            [sum(diff[i] * inv[j - i] for i in range(len(diff))
                 if 0 <= j - i < len(inv))
             for j in range(len(diff) + len(inv) - 1)], ui_f)
        prod = [Fraction(0)] * (len(mod) + len(step) - 1)
        for i, x in enumerate(mod):
            for j, s in enumerate(step):
                prod[i + j] += x * s
        v_new = [Fraction(0)] * max(len(v), len(prod))
        for i, x in enumerate(v):
            v_new[i] += x
        for i, x in enumerate(prod):
            v_new[i] += x
        v = v_new
        new_mod = [Fraction(0)] * (len(mod) + len(ui_f) - 1)
        for i, x in enumerate(mod):
            for j, s in enumerate(ui_f):
                new_mod[i + j] += x * s
        mod = new_mod
        v = poly_mod_frac(v, mod)
    v += [Fraction(0)] * (len(u) - 1 - len(v))
    v = v[:len(u) - 1]
    # exact verification: u | v^2 - f_t over Q
    num = [Fraction(-c) for c in f_coeffs(t)]
    for i, xi in enumerate(v):
        for j, xj in enumerate(v):
            if i + j >= len(num):
                num += [Fraction(0)] * (i + j - len(num) + 1)
            num[i + j] += xi * xj
    assert all(x == 0 for x in poly_mod_frac(num, u)), (t, u, v)
    return [v]


def main():
    t_start = time.time()
    rng = np.random.default_rng(20261221)
    # self-test: batch determinant vs exact norm mod p
    for m in (5, 6, 8):
        coeffs = ternary_coeffs(m)[rng.choice(2 * 3 ** (m - 1), 25,
                                              replace=False)]
        for p in (101, 103):
            got = batch_norm_mod_p(17, coeffs, p)
            for row, g in zip(coeffs, got):
                u = list(map(int, row)) + [1]
                exact = norm_in_algebra(remainder_mod_monic(17, u), u) % p
                assert int(g) == exact, (m, p, u, g, exact)
    # mutation control: f_17 + 2y at u=Phi_11, exact norm 683 nonsquare
    u11 = [1] * 11
    w_mut = remainder_mod_monic(17, u11)
    w_mut[1] += 2
    assert norm_in_algebra(w_mut, u11) == 683
    assert is_square_int(683) is None
    # CRT regression: u=Phi_6*Phi_12 at t18, w=-3, reducible u
    assert reconstruct_v_exact(18, [1, -1, 0, 1, 0, -1, 1],
                               [-3, 0, 0, 0, 0, 0])
    print('self_test batch_det_vs_exact_norm=1 mutation_f_plus_2y_norm683=1 '
          'crt_reducible=1 '
          f'primes={SCREEN_PRIMES} degrees={DEGREES}')

    summary = {}
    for t in TARGETS:
        sl = Slice(t)
        base_local = [sl.d0_local] + sl.orbit_local
        base_kernel = [sl.d0_coords] + sl.orbit_kernel
        if t == 19:                          # adjoin D14 (crack14-16)
            local, kernel = sl.coords_of_beta(
                sl.beta_of_u([Fraction(c) for c in D14_U]))
            assert kernel == [1, 1, 0, 1, 0, 0], kernel
            base_local.append(local)
            base_kernel.append(kernel)
        span = oc.f2_rank(base_local)
        assert span == oc.f2_rank(base_kernel) == EXPECTED_SPAN[t], t
        assert sl.ker_dim == EXPECTED_KER[t], t
        print(f't={t} kerDim={sl.ker_dim} base_span={span} '
              f'gap={sl.ker_dim - span} isoUsed={sl.export.get("isoUsed")}')

        hits, raising, ramified = [], [], []
        tot_tested = tot_screen = tot_norm_pass = 0
        for m in DEGREES:
            tested, survivors = screen(t, m)
            tot_tested += tested
            tot_screen += len(survivors)
            m_hits = 0
            for u in survivors:
                w = remainder_mod_monic(t, u)
                if all(x == 0 for x in w):
                    ramified.append(u)
                    continue
                nrm = norm_in_algebra(w, u)
                if nrm == 0:
                    ramified.append(u)       # gcd(u,f_t) nontrivial
                    continue
                if is_square_int(nrm) is None:
                    continue
                tot_norm_pass += 1
                # separability: gcd(u,u') = 1 via discriminant != 0
                from sympy import Poly, symbols, gcd as poly_gcd
                y = symbols('y')
                up = Poly(sum(c * y ** i for i, c in enumerate(u)), y)
                if poly_gcd(up, up.diff()).degree() > 0:
                    ramified.append(u)
                    continue
                for v in reconstruct_v_exact(t, u, w):
                    local, kernel = sl.coords_of_beta(
                        sl.beta_of_u([Fraction(c) for c in u]))
                    new_local = oc.f2_rank(base_local + [local])
                    new_kernel = (oc.f2_rank(base_kernel + [kernel])
                                  if kernel is not None else None)
                    hit = (u, v, new_local, new_kernel, local, kernel)
                    hits.append(hit)
                    m_hits += 1
                    if new_local > span:
                        raising.append(hit)
            print(f'  m={m} tested={tested} screen_survivors='
                  f'{len(survivors)} hits={m_hits}')
        # calibration: known orbit u recovered, none raising
        hit_us = [h[0] for h in hits]
        for u in CALIB[t]:
            assert u in hit_us, (t, 'calibration u not recovered', u)
            assert all(h[2] == span for h in hits if h[0] == u), (t, u)
        combined_local = oc.f2_rank(base_local + [h[4] for h in hits])
        combined_kernel = oc.f2_rank(
            base_kernel + [h[5] for h in hits if h[5] is not None])
        # cond1 shape for enlarged span: sigma injective on it?
        sigma_rank = oc.f2_rank(
            [oc.mat_vec(sl.sigma_mat, c) for c in base_kernel]
            + [oc.mat_vec(sl.sigma_mat, h[5])
               for h in hits if h[5] is not None])
        print(f'  t={t} combined_span_local={combined_local} '
              f'combined_span_kernel={combined_kernel} '
              f'sigma_rank_enlarged={sigma_rank}')
        for u, v, nl, nk, local, kernel in hits:
            print(f'    hit t={t} u={u} v={v} new_local_span={nl} '
                  f'new_kernel_span={nk} kernel_coords={kernel}')
        print(f'  t={t} tested={tot_tested} screen_survivors={tot_screen} '
              f'exact_norm_pass={tot_norm_pass} hits={len(hits)} '
              f'raising={len(raising)} ramified={len(ramified)} '
              f'elapsed={time.time() - t_start:.1f}s')
        summary[t] = dict(span=span, ker=sl.ker_dim, tested=tot_tested,
                          screen=tot_screen, norm_pass=tot_norm_pass,
                          hits=len(hits), raising=len(raising),
                          ramified=len(ramified),
                          combined_local=combined_local,
                          combined_kernel=combined_kernel, sigma_rank=sigma_rank)

    total_raising = sum(s['raising'] for s in summary.values())
    print('RESULT crack19 '
          + ' '.join(f"t{t}:span{summary[t]['span']}/ker{summary[t]['ker']}"
                     f"/tested{summary[t]['tested']}"
                     f"/hits{summary[t]['hits']}"
                     f"/raising{summary[t]['raising']}"
                     f"/combined{summary[t]['combined_local']}"
                     f"/sigma_rank{summary[t]['sigma_rank']}"
                     for t in TARGETS)
          + f' degrees=5..12 ternary=1 calib_recovered=1'
          + f' span_raising_hits={total_raising}'
          + f' kill_as_closure={1 if total_raising == 0 else 0}'
          + ' delta_paid=0 closes=0 grh_labels_whole=1')
    print('Friction footer: mumford_gap boxes stopped at degree 4 and '
          'v-first spaces, so gap-2 at t17/t18/C19 was unsearched for '
          'Mumford u of degree >=5 outside cyclotomic families; rule '
          'recorded here -- span-gap claims state the (degree, '
          'coefficient) box searched per slice, norm-square is only a '
          'filter (exact v reconstruction + division + span scoring '
          'decide), PARI sqrt is integral-basis until nfbasistoalg, '
          'and a ternary-box absence is not a generator-height bound. '
          'Saturation/cond2/Coleman/delta_class remain owed before '
          'any rank-equality or closure claim.')
    return 0


if __name__ == '__main__':
    sys.exit(main())
