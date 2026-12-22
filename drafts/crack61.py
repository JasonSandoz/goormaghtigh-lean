#!/usr/bin/env python3
"""crack61: C19 R2-A (drafts/swarm112_c19_R2.md): non-monic a=2 sparse
Mumford u, deg 13..18, weight w<=6.

C19: X^2=f(y), f=1+4y+...+4y^37, g=18, computed kerDim=6
(kerDimUpper=7, isoUsed=1, GRH=1), known span 5/6 = {c:c5+c6=0}
(indices 4,5; D0,D5,D7,D14,crack20 u=y^7-y^6-1 coords [1,1,1,1,1,1]).
Closing generator <=> rational divisor class with c5+c6=1 (span 6/6
inside the possibly-deficient computed kernel; iso discharge,
saturation, Coleman, delta_class still owed; C19 cond2 row unchanged).

Search object (R2-A cell A only): primitive U=2y^m+sum_{i<m} c_i y^i,
13<=m<=18, c_i in {-2,-1,0,1,2}, c_0!=0, w=#nonzero lower coeffs
1..6, at least one lower coeff odd (primitivity/disjointness from
every monic box: all-even U=2u, u monic integer, already searched),
such that f is a square in Q[y]/(U), i.e. U | v^2-f over Q for some
v in Q[y], deg v<m.  Then u=U/2 monic, coeffs in {-1,-1/2,0,1/2,1}.
Count per (m,w): C(m-1,w-1)*(4^w-2^w); cell A total 79,488,304
(asserted).  Uncovered a=2 territory, plainly: deg<=12 cells B/C/C0
(R2-B, separate slot), deg13..18 w>=7, |c|>=3, a>=3.  Absence here
proves nothing beyond cell A.  c_0=0 excluded: coords differ from
the c_0!=0 cofactor by a multiple of D0 (in known span), so no
raising hit is lost (design sheet section 1).

Screens (design section 3, crack25/27 machinery, four adaptations):
(a) simple-bad-root screen, primes 5..101 (p=2 forbidden, asserted:
a=2 drops degree mod 2), leading term 2r^m; simple root r of U mod p
with f(r) nonzero non-residue kills U (Hensel; multiple bad roots
allowed, superset, no hit lost; v denominators irrelevant).
(b) norm screen: Norm(f mod U/2)=Res(U,f)/2^37 must be a square in Q
<=> Res(U,f)*2 square in Q; mod odd p run crack19 batch determinant
verbatim on coeffs scaled by inv2 mod p, QR-or-0, primes 101..149.
(c) exact stage: R4 square_decision per distinct irreducible factor
of U (swarm112_c19_R4.py: exact norm, local obstruction, Hensel +
rational reconstruction, exact division; UNRESOLVED never silently
killed); square factors scored separately (an lc-1 factor is a monic
divisor outside dead boxes, still a closing generator if c5+c6=1);
U itself a hit only with explicit v, exact U|v^2-f over Q verified.
(d) coords: beta=(-1)^m*a*revU(z) (times z if m odd, square-factor
reduction as mumford_gap.Slice.beta_of_u), a=lc(U); dropping the
a-factor is the named bug, mutation control asserted.  Res(u,v)
recorded on every hit (u=U/2; unit-only representative would force
|Res(u,v)|=2^m, design section 2 correction, asserted on controls).

Controls (design section 5, all asserted before RESULT): planted
2*Phi14, 2*(y^7-y^6-1), 2y survive root+norm screens, exact v,
known coords, c5+c6=0, odd-present filter excludes them; 3*Phi14
coords via a=3 formula; a-drop mutation changes coords; f+2y at
Phi11 exact norm 13573979 nonsquare; root screen vs brute and
batch determinant (inv2-scaled) vs exact norm on random in-box U;
norm identity Norm=Res(U,f)/2^37 and Res(U,f)*2 square-equivalence
on random U; resultant identity Res(u,f)=Res(u,v)^2 (hence
N(delta)=Res(u,v)^2/4^m) on D14/crack20; per-cell counts = closed
form; base span rank 5, all c5+c6=0, D14/crack20 recomputed.

Kill criterion K2a (this slot's half): cell A completes with
deferred=[] and no raising hit (U or square factor, c5+c6=1) =>
a=2 sparse |c|<=2 dead as producer at deg13..18 w<=6.  Deferred
subcell or UNRESOLVED survivor => cell NOT killed (K2b), remainder
named with counts.  Time guard 265s projected per subcell (ascending
degree, then weight; deferred tail is the expensive cells), never
silently dropped.  Labels: grh=1 isoUsed=1 kerDimUpper=7
delta_paid=0 closes=0.  Light only: numpy + exact arithmetic +
sympy factorisation/resultant on survivors; no git/Lean/GHA/Magma.

Result 2026-12-21 (two light runs, each timeout 300, EXIT:0 both;
controls asserted in both): NO HIT AT ALL.  Run 1 (193.4s, contended
screen ~0.29M/s) tested 54,538,288, deferred (18,6)=24,950,016 by
the 265s guard (projected 278s), root survivors 6,526, norm
survivors 6, exact-norm passers 0.  Run 2 standalone `18:6` (29.3s,
contention cleared) tested 24,950,016, root 3,048, norm 2,
exact-norm passers 0.  Combined cell A complete: tested
79,488,304/79,488,304, deferred=[], root_survivors=9,574,
norm_survivors=8, exact_norm_pass=0 (all 8 norm survivors killed by
exact Res(U,f)*2 nonsquare; exact factor stage reached only on
controls), hits=0, factor_hits=0, raising c5+c6=1: 0, unresolved=0,
ramified=0, span stays 5/6.  K2a half met: a=2 sparse |c|<=2 dead
as producer of the missing C19 generator at deg13..18 w<=6.
Remaining a=2: R2-B deg<=12 (B/C/C0), deg13..18 w>=7, |c|>=3, a>=3
(extension gate: no non-raising hit / populated-shape signal here,
exact-norm passer rate 0, so no extension signal from R2-A).
delta_paid=0, closes=0.

RESULT crack61 c19_R2A_a2_deg13_18_w_le6=1 cell_total=79488304 tested=79488304 deferred=[] root_survivors=9574 norm_survivors=8 exact_norm_pass=0 hits=0 factor_hits=0 raising_c5plusc6eq1=0 unresolved=0 ramified_factors=0 base_span=5/6 combined_span=5/6 kill_cellA_as_producer=1 runs=2 grh=1 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 EXIT:0

Friction footer: contention swung the screen rate ~3.4x between
runs (0.29M/s run 1 vs ~1.0M/s for the deferred subcell in run 2),
so the 265s guard deferred (18,6) in run 1 even though it later
took 25s of screen; the argv-subcell rerun (design section 4,
added after run 1 -- it should have been there from the start)
recovered the cell without breaking the light cap.  Rule: ship
argv-selectable subcells in the first version of any guarded
search, and treat a deferral under contention as a scheduling
artefact to rerun standalone, not as a repricing of the cell.
"""
import itertools
import os
import sys
import time
from fractions import Fraction
from math import comb, isqrt

import numpy as np

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
sys.path.insert(0, os.path.join(REPO, 'drafts'))

import orbit_coords as oc                    # noqa: E402
import crack19                               # noqa: E402
import swarm112_c19_R4 as R4                 # noqa: E402
from mumford_gap import (Slice, f_coeffs, remainder_mod_monic,  # noqa: E402
                         norm_in_algebra, is_square_int)
from sympy import Poly, symbols, resultant   # noqa: E402

Y = symbols('y')
T = 19
DEGREES = [13, 14, 15, 16, 17, 18]
WEIGHTS = [1, 2, 3, 4, 5, 6]
ROOT_PRIMES = [5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47,
               53, 59, 61, 67, 71, 73, 79, 83, 89, 97, 101]
NORM_PRIMES = crack19.SCREEN_PRIMES
assert 2 not in ROOT_PRIMES and 2 not in NORM_PRIMES
D14_U = crack19.D14_U                        # Phi14 [1,-1,1,-1,1,-1,1]
D14_COORDS = [1, 1, 0, 1, 0, 0]
CRACK20_U = [-1, 0, 0, 0, 0, 0, -1, 1]       # y^7 - y^6 - 1
CRACK20_COORDS = [1, 1, 1, 1, 1, 1]
D0_U = [0, 1]
D0_COORDS = [1, 0, 1, 0, 0, 0]
BATCH = 262144
CHUNK = 65536
TIME_BUDGET = 265.0


def gap(k):
    return (k[4] + k[5]) % 2                # c5+c6


def beta_of_U(U, drop_a=False):
    """delta mod squares for primitive U, lc a: (-1)^m*a*revU(z),
    times z if m odd (z^{m-1} / z^m square-factor reduction, as
    Slice.beta_of_u).  drop_a=True is the named mutation."""
    m = len(U) - 1
    fac = 1 if drop_a else U[-1]
    beta = [((-1) ** m) * fac * c for c in reversed(U)]
    if m % 2 == 1:
        beta = [0] + beta
    return beta


def res_std(A, B):
    """Standard resultant Res(A,B) (product formula).  sympy's
    resultant carries a (-1)^(degA*degB) convention (R4 header,
    asserted on controls below), corrected here."""
    def poly(C):
        return Poly(sum(Fraction(c) * Y ** i for i, c in enumerate(C)),
                    Y, domain='QQ')
    da = len(A) - 1
    while da > 0 and A[da] == 0:
        da -= 1
    db = len(B) - 1
    while db > 0 and B[db] == 0:
        db -= 1
    r = resultant(poly(A), poly(B), Y)
    r = Fraction(r)
    return -r if (da * db) % 2 else r


def is_square_frac(x):
    x = Fraction(x)
    return x >= 0 and isqrt(x.numerator) ** 2 == x.numerator and \
        isqrt(x.denominator) ** 2 == x.denominator


def verify_hit(U, v):
    """Exact U | v^2 - f over Q (U primitive integer, v Fractions)."""
    a = U[-1]
    u = [Fraction(c, a) for c in U]
    sq = [Fraction(0)] * (2 * len(v) - 1)
    for i, x in enumerate(v):
        for j, z in enumerate(v):
            sq[i + j] += Fraction(x) * Fraction(z)
    f = f_coeffs(T)
    diff = sq + [Fraction(0)] * max(0, len(f) - len(sq))
    for i, c in enumerate(f):
        diff[i] -= c
    return R4.divides_monic(u, diff)


# ---------- screens ----------
def f_mod(r, p):
    return (4 * sum(pow(r, i, p) for i in range(2 * T)) - 3) % p


def bad_residues(p):
    return [r for r in range(p)
            if (fv := f_mod(r, p)) != 0
            and pow(fv, (p - 1) // 2, p) != 1]


_SCREEN = {}


def screen_mats(m, p):
    if (m, p) not in _SCREEN:
        bad = bad_residues(p)
        powm = np.array([[pow(r, i, p) for r in bad]
                         for i in range(m + 1)], dtype=np.int32)
        dpowm = np.array([[(i * pow(r, i - 1, p)) % p if i else 0
                           for r in bad] for i in range(m + 1)],
                         dtype=np.int32)
        _SCREEN[(m, p)] = (bad, powm, dpowm)
    return _SCREEN[(m, p)]


def root_screen(m, coeffs, lead=2, primes=ROOT_PRIMES):
    """Rows (N,m) lower coeffs of U=lead*y^m+... passing the
    simple-bad-root screen at all primes.  Chunked copies out."""
    out = []
    for s in range(0, len(coeffs), CHUNK):
        part = coeffs[s:s + CHUNK]
        for p in primes:
            if len(part) == 0:
                break
            _, powm, dpowm = screen_mats(m, p)
            val = (part.astype(np.int32) @ powm[:m]
                   + lead * powm[m]) % p
            has_root = (val == 0).any(axis=1)
            if not has_root.any():
                continue
            sub = part[has_root]
            der = (sub.astype(np.int32) @ dpowm[:m]
                   + lead * dpowm[m]) % p
            has_mult = ((val[has_root] == 0) & (der == 0)).any(axis=1)
            keep = np.ones(len(part), dtype=bool)
            keep[np.nonzero(has_root)[0][~has_mult]] = False
            part = part[keep]
        if len(part):
            out.append(part.copy())
    if not out:
        return np.empty((0, m), dtype=np.int8)
    return np.concatenate(out, axis=0)


def brute_pass(row, lead, primes):
    m = len(row)
    U = list(map(int, row)) + [lead]
    for p in primes:
        has_bad = has_mult = False
        for r in bad_residues(p):
            if sum(c * pow(r, i, p) for i, c in enumerate(U)) % p == 0:
                has_bad = True
                if sum(i * c * pow(r, i - 1, p)
                       for i, c in enumerate(U) if i) % p == 0:
                    has_mult = True
        if has_bad and not has_mult:
            return False
    return True


_ASSIGN = {}


def assignments(w):
    """(4^w-2^w, w) int8: coeffs in {-2,-1,1,2}, >=1 odd (primitive
    U with lc 2; all-even excluded = monic territory)."""
    if w not in _ASSIGN:
        idx = np.arange(4 ** w, dtype=np.int64)
        out = np.empty((len(idx), w), dtype=np.int8)
        vals = np.array([-2, -1, 1, 2], dtype=np.int8)
        for i in range(w):
            out[:, i] = vals[idx % 4]
            idx //= 4
        out = out[(out % 2 != 0).any(axis=1)]
        assert len(out) == 4 ** w - 2 ** w
        _ASSIGN[w] = out
    return _ASSIGN[w]


def gen_batches(m, w):
    """Yield (N,m) int8 batches, deg m weight w, c_0!=0.
    Views into a reused buffer: consume before next."""
    A = assignments(w)
    buf = np.zeros((BATCH, m), dtype=np.int8)
    fill = 0
    for pos in itertools.combinations(range(1, m), w - 1):
        if fill + len(A) > BATCH:
            yield buf[:fill]
            fill = 0
        block = buf[fill:fill + len(A)]
        block[:] = 0
        block[:, (0,) + pos] = A
        fill += len(A)
    if fill:
        yield buf[:fill]


def norm_screen(coeffs, lead=2):
    """Batch determinant on coeffs*inv(lead) mod p (monic u=U/lead
    over F_p), QR-or-0 at NORM_PRIMES."""
    for p in NORM_PRIMES:
        if len(coeffs) == 0:
            break
        inv = pow(lead, -1, p)
        keep = np.zeros(len(coeffs), dtype=bool)
        for s in range(0, len(coeffs), 16384):
            part = (coeffs[s:s + 16384].astype(np.int64) * inv) % p
            keep[s:s + 16384] = crack19.qr_mask(
                crack19.batch_norm_mod_p(T, part, p), p)
        coeffs = coeffs[keep]
    return coeffs


def exact_v_for_U(U, fac_decisions):
    """v with U|v^2-f over Q, or None.  Hensel on U as a whole;
    single-distinct-factor fallback reuses the factor v (same ideal
    over Q up to the unit/exponent: only when exponent 1)."""
    v = R4.hensel_sqrt(U, R4.LOCAL_PRIMES)
    if v is not None and verify_hit(U, v):
        return v
    if len(fac_decisions) == 1:
        (fac, exp), (status, fv, _info) = next(iter(
            fac_decisions.items()))
        if exp == 1 and status in ('square', 'ramified'):
            fv = fv if status == 'square' else [Fraction(0)]
            if verify_hit(U, fv):
                return fv
    return None


def main():
    t0 = time.time()
    rng = np.random.default_rng(20261221)

    def box_count(m, w):
        return comb(m - 1, w - 1) * (4 ** w - 2 ** w)
    cell_total = sum(box_count(m, w) for m in DEGREES for w in WEIGHTS)
    assert cell_total == 79488304, cell_total
    # argv subcells "m:w" (deferred subcells rerunnable standalone,
    # design section 4); default = whole cell A
    if len(sys.argv) > 1:
        stages = []
        for arg in sys.argv[1:]:
            m_s, w_s = arg.split(':')
            m, w = int(m_s), int(w_s)
            assert m in DEGREES and w in WEIGHTS, arg
            stages.append((m, w))
    else:
        stages = [(m, w) for m in DEGREES for w in WEIGHTS]
    total = sum(box_count(m, w) for m, w in stages)
    print(f'price cellA_deg13_18_w_le6={cell_total} '
          f'selected_stages={stages} selected_total={total} '
          f'per_degree='
          f'{[sum(box_count(m, w) for w in WEIGHTS) for m in DEGREES]}',
          flush=True)

    # ---- base span (control 7) ----
    sl = Slice(T)
    assert sl.ker_dim == 6
    assert sl.export.get('isoUsed') == 1
    assert sl.export.get('kerDimUpper') == 7
    extras_kernel, extras_local = [], []
    for u_extra, coords in ((D14_U, D14_COORDS),
                            (CRACK20_U, CRACK20_COORDS)):
        local, kernel = sl.coords_of_beta(beta_of_U(u_extra))
        assert kernel == coords, (u_extra, kernel)
        extras_local.append(local)
        extras_kernel.append(kernel)
    base_local = [sl.d0_local] + sl.orbit_local + extras_local
    base_kernel = [sl.d0_coords] + sl.orbit_kernel + extras_kernel
    assert oc.f2_rank(base_kernel) == oc.f2_rank(base_local) == 5
    assert all(gap(c) == 0 for c in base_kernel), base_kernel
    print(f't={T} kerDim=6 base_span=5/6 span_eq_c5plusc6eq0=1 '
          f'base_coords={base_kernel} grh=1 isoUsed=1 kerDimUpper=7 '
          f'elapsed={time.time() - t0:.1f}s', flush=True)

    def score(U):
        local, kernel = sl.coords_of_beta(beta_of_U(U))
        g = None if kernel is None else gap(kernel)
        if kernel is not None:
            assert (g == 1) == (oc.f2_rank(base_kernel + [kernel]) == 6), \
                (U, kernel)
        return local, kernel, g

    # ---- controls 1-3: planted scaled knowns, a-generality, mutation
    planted = [('2Phi14', [2 * c for c in D14_U], D14_COORDS),
               ('2crack20', [2 * c for c in CRACK20_U], CRACK20_COORDS),
               ('2y', [0, 2], D0_COORDS)]
    mut_changed = 0
    for name, U, coords in planted:
        m = len(U) - 1
        row = np.array([U[:-1]], dtype=np.int8)
        assert all(c % 2 == 0 for c in U[:-1]), name   # filter excludes
        assert len(root_screen(m, row, lead=2)) == 1, name
        assert len(norm_screen(row, lead=2)) == 1, name
        _unit, facs = R4.factor_exact(U)
        dec = {(tuple(fc), e): R4.square_decision(fc) for fc, e in facs}
        assert all(s == 'square' for s, _v, _i in dec.values()), (name, dec)
        v = exact_v_for_U(U, dec)
        assert v is not None and verify_hit(U, v), (name, v)
        _local, kernel, g = score(U)
        assert kernel == coords and g == 0, (name, kernel)
        _l2, kernel_mut = sl.coords_of_beta(beta_of_U(U, drop_a=True))
        if kernel_mut != kernel:
            mut_changed += 1
        print(f'control planted {name} U={U} v={v} coords={kernel} '
              f'c5plusc6=0 odd_filter_excludes=1 '
              f'drop_a_coords={kernel_mut}', flush=True)
    assert mut_changed >= 1, 'a-drop mutation changed nothing'
    U3 = [3 * c for c in D14_U]
    _l, kernel3, g3 = score(U3)
    assert kernel3 == D14_COORDS and g3 == 0, kernel3
    # f+2y mutation at Phi11 (C19 f): exact norm nonsquare
    u11 = [1] * 11
    w_mut = remainder_mod_monic(T, u11)
    w_mut[1] += 2
    assert norm_in_algebra(w_mut, u11) == 13573979
    assert is_square_int(13573979) is None
    print('control a_generality_3Phi14=1 drop_a_mutation_changes='
          f'{mut_changed} mutation_f_plus_2y_Phi11_norm13573979=1',
          flush=True)

    # ---- control 5: resultant identity on D14 / crack20 ----
    for name, u in (('D14', D14_U), ('crack20', CRACK20_U)):
        status, v, _info = R4.square_decision(u)
        assert status == 'square' and verify_hit(u, v), name
        m = len(u) - 1
        res_uf = res_std(u, f_coeffs(T))
        res_uv = res_std(u, v)
        assert res_uf == res_uv ** 2, (name, res_uf, res_uv)
        # N(delta)=Res(u,f)/4^m=Res(u,v)^2/4^m; unit rep => |Res|=2^m
        print(f'control resultant {name} m={m} Res(u,f)={res_uf} '
              f'Res(u,v)={res_uv} identity=1', flush=True)

    # ---- control 4: screens vs brute / exact norm, random in-box ----
    primes_small = [101, 103, 107]
    for m, w in ((13, 6), (18, 6)):
        batch = next(gen_batches(m, w))
        rows = batch[rng.choice(len(batch), size=60, replace=False)]
        surv = root_screen(m, rows, lead=2, primes=primes_small)
        brute = {tuple(map(int, r)) for r in rows
                 if brute_pass(r, 2, primes_small)}
        assert {tuple(map(int, r)) for r in surv} == brute, (m, w)
        rows25 = batch[rng.choice(len(batch), size=25, replace=False)]
        for p in (101, 103):
            inv2 = pow(2, -1, p)
            scaled = (rows25.astype(np.int64) * inv2) % p
            got = crack19.batch_norm_mod_p(T, scaled, p)
            for row, gv in zip(rows25, got):
                U = list(map(int, row)) + [2]
                res = res_std(U, f_coeffs(T))
                assert res.denominator == 1
                norm = Fraction(int(res), 2 ** 37)   # Norm(f mod U/2)
                # independent: Res(u,f), u=U/2 monic rational
                u_mono = [Fraction(c, 2) for c in U]
                assert res_std(u_mono, f_coeffs(T)) == norm, U
                assert is_square_frac(norm) == \
                    (is_square_int(2 * int(res)) is not None), U
                exact_mod = (norm.numerator % p) * \
                    pow(norm.denominator % p, -1, p) % p
                assert int(gv) == exact_mod, (m, p, U, gv, exact_mod)
    print('control root_screen_vs_brute=1 batch_det_inv2_vs_exact_norm=1 '
          'norm_identity_Res_over_2pow37=1 Res_times_2_square_equiv=1 '
          f'root_primes={ROOT_PRIMES} norm_primes={NORM_PRIMES} '
          f'elapsed={time.time() - t0:.1f}s', flush=True)

    # ---- search cell A ----
    hits, factor_hits, unresolved, ramified = [], [], [], []
    seen_factor = set()
    tot = dict(tested=0, root=0, norm=0, norm_pass=0)
    executed, deferred = [], []
    search_t0 = time.time()
    for m, w in stages:
        if True:
            expect = box_count(m, w)
            if tot['tested']:
                rate = tot['tested'] / max(time.time() - search_t0, 1e-9)
                proj = (time.time() - t0) + expect / rate
                if proj > TIME_BUDGET:
                    deferred.append((m, w, expect))
                    print(f'  DEFER m={m} w={w} count={expect} '
                          f'projected_elapsed={proj:.0f}s '
                          f'budget={TIME_BUDGET:.0f}s', flush=True)
                    continue
            seen = 0
            surv_parts = []
            for batch in gen_batches(m, w):
                seen += len(batch)
                surv = root_screen(m, batch, lead=2)
                if len(surv):
                    surv_parts.append(surv)
            assert seen == expect, (m, w, seen, expect)
            executed.append((m, w))
            coeffs = (np.concatenate(surv_parts) if surv_parts
                      else np.empty((0, m), dtype=np.int8))
            root_len = len(coeffs)
            coeffs = norm_screen(coeffs, lead=2)
            tot['tested'] += seen
            tot['root'] += root_len
            tot['norm'] += len(coeffs)
            m_hits = 0
            for row in coeffs:
                U = list(map(int, row)) + [2]
                res = res_std(U, f_coeffs(T))
                assert res.denominator == 1
                if is_square_int(2 * int(res)) is None:
                    continue            # exact norm nonsquare: killed
                tot['norm_pass'] += 1
                _unit, facs = R4.factor_exact(U)
                dec = {}
                for fc, e in facs:
                    status, fv, info = R4.square_decision(fc)
                    dec[(tuple(fc), e)] = (status, fv, info)
                    if status == 'square' and tuple(fc) not in seen_factor:
                        seen_factor.add(tuple(fc))
                        _loc, kernel, g = score(fc)
                        f_mono = [Fraction(c, fc[-1]) for c in fc]
                        r_uv = res_std(f_mono, fv)
                        rec = (fc, fv, kernel, g, r_uv, U)
                        factor_hits.append(rec)
                        print(f'    factor_hit m={m} w={w} factor={fc} '
                              f'exp={e} v={fv} coords={kernel} '
                              f'c5plusc6={g} Res(u,v)={r_uv} from_U={U}',
                              flush=True)
                    elif status == 'ramified':
                        ramified.append((fc, e, U))
                        print(f'    ramified_factor m={m} w={w} '
                              f'factor={fc} exp={e} from_U={U}',
                              flush=True)
                    elif status == 'unresolved':
                        unresolved.append((fc, e, U, info))
                        print(f'    UNRESOLVED factor m={m} w={w} '
                              f'factor={fc} exp={e} from_U={U} {info}',
                              flush=True)
                if all(s in ('square', 'ramified')
                       for s, _v, _i in dec.values()):
                    v = exact_v_for_U(U, dec)
                    if v is None:
                        unresolved.append((U, 1, U,
                                           'all factors square/ramified '
                                           'but no v reconstructed'))
                        print(f'    UNRESOLVED U m={m} w={w} U={U} '
                              f'factors={facs}', flush=True)
                        continue
                    assert verify_hit(U, v), (U, v)
                    _loc, kernel, g = score(U)
                    u_mono = [Fraction(c, 2) for c in U]
                    r_uv = res_std(u_mono, v)
                    hits.append((U, v, kernel, g, r_uv, facs))
                    m_hits += 1
                    print(f'    hit m={m} w={w} U={U} u={u_mono} v={v} '
                          f'coords={kernel} c5plusc6={g} '
                          f'Res(u,v)={r_uv} factors={facs}', flush=True)
            print(f'  m={m} w={w} tested={seen} '
                  f'root_survivors={root_len} '
                  f'norm_survivors={len(coeffs)} hits={m_hits} '
                  f'elapsed={time.time() - t0:.1f}s', flush=True)

    raising_polys = {tuple(h[0]) for h in hits if h[3] == 1} | \
        {tuple(h[0]) for h in factor_hits if h[3] == 1}
    combined = oc.f2_rank(base_kernel +
                          [h[2] for h in hits + factor_hits
                           if h[2] is not None])
    deferred_count = sum(c for _m, _w, c in deferred)
    assert tot['tested'] + deferred_count == total
    kill = 1 if (not deferred and not unresolved
                 and not raising_polys) else 0
    print(f'RESULT crack61 c19_R2A_a2_deg13_18_w_le6=1 '
          f'cell_total={cell_total} selected_stages={stages} '
          f'selected_total={total} tested={tot["tested"]} '
          f'deferred={[(m, w) for m, w, _c in deferred]} '
          f'deferred_count={deferred_count} '
          f'root_survivors={tot["root"]} norm_survivors={tot["norm"]} '
          f'exact_norm_pass={tot["norm_pass"]} hits={len(hits)} '
          f'factor_hits={len(factor_hits)} '
          f'raising_c5plusc6eq1={len(raising_polys)} '
          f'raising_polys={sorted(map(list, raising_polys))} '
          f'unresolved={len(unresolved)} ramified_factors={len(ramified)} '
          f'base_span=5/6 combined_span={combined}/6 '
          f'kill_selected_as_producer={kill} '
          f'kill_cellA_as_producer={kill if total == cell_total else 0} '
          f'grh=1 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0',
          flush=True)
    print('Friction footer: R2-A is the a=2 mirror of crack25 core '
          'at identical counts (odd-present replaces |2|-present, '
          '4^w-2^w either way), but three adaptations are bug '
          'surfaces, each pinned by an asserted control before any '
          'RESULT: leading term 2r^m in the root screen (p=2 '
          'forbidden), inv2 rescale in the norm determinant '
          '(Norm=Res(U,f)/2^37, Res(U,f)*2 square), and the '
          'a-factor in beta=(-1)^m*a*revU(z) (drop-a mutation '
          'sends planted controls outside the kernel, coords '
          'None).  sympy resultant carries a (-1)^(degA*degB) '
          'sign convention vs the product formula; res_std '
          'corrects it and the identity Res(u,f)=Res(u,v)^2 is '
          'asserted on D14/crack20 -- rule: never quote a '
          'resultant/norm identity across slots without '
          're-deriving the sign and asserting it on a control.  '
          'Absence here kills only cell A (deg13..18 w<=6, '
          '|c|<=2, a=2); deg<=12 R2-B, w>=7, |c|>=3, a>=3 remain '
          'unsearched, and even a c5+c6=1 hit is iso-gated '
          '(isoUsed=1, kerDimUpper=7) before any cond2 row.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
