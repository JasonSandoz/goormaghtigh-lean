#!/usr/bin/env python3
"""lane122-6b C19 (16,8)|2| c0>0 remainder, two priced pieces.

Pieces (lane122_c19.md, exact):
  c0pos1_rest: c0=+1, supports 1609..6434 (4826 supports),
               4826*16256 = 78,451,456 tested.
  c0pos2:      c0=+2, all 6435 supports,
               6435*16384 = 105,431,040 tested.
Together with lane122_c19_probe q0 (c0=+1 first 1609 supports,
26,155,904, hits=0) these complete the c0>0 half 210,038,400.
No extrapolation beyond each piece / that half.

Machinery copied from drafts/lane122_c19_probe.py (unedited):
crack36 imported unedited (root screen 5..101, norm-QR, exact
Norm+square, reconstruct_v_exact, own u|v^2-f19 asserted per
hit, scoring vs base span5/6, raising iff c5+c6=1). Raising
hits additionally verified independently via sympy exact
polynomial remainder rem(v^2-f19, u)==0. timeout 300/piece,
caps frozen, no C19 cap400.
"""
import itertools
import os
import sys
import time
from fractions import Fraction
from math import comb

import numpy as np

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
sys.path.insert(0, os.path.join(REPO, 'drafts'))

import orbit_coords as oc                    # noqa: E402
import crack19                               # noqa: E402
import crack36                               # noqa: E402
from mumford_gap import (remainder_mod_monic,  # noqa: E402
                         norm_in_algebra, is_square_int)

T, M, W = 19, 16, 8
PIECES = {
    # name: (c0, support_lo, support_hi_exclusive, per_support, tested)
    'c0pos1_rest': (1, 1609, 6435, 16256, 78451456),
    'c0pos2': (2, 0, 6435, 16384, 105431040),
    # support-half split of c0pos2, per lane122_c19.md contingency
    # ("split by support-half if a lane nears cap"): whole-piece
    # attempt timed out at 300s under contention (5600/6435
    # supports screened, no RESULT); halves rerun from scratch.
    'c0pos2_a': (2, 0, 3218, 16384, 52723712),
    'c0pos2_b': (2, 3218, 6435, 16384, 52707328),
}


def independent_verify(u, v):
    """Exact sympy check rem(v^2 - f19, u) == 0, f19=[1]+[4]*37."""
    from sympy import Poly, symbols, rem
    y = symbols('y')
    up = Poly(sum(c * y ** i for i, c in enumerate(u)), y, domain='ZZ')
    vp = Poly(sum(c * y ** i for i, c in enumerate(v)), y, domain='ZZ')
    f = [1] + [4] * (2 * T - 1)
    fp = Poly(sum(c * y ** i for i, c in enumerate(f)), y, domain='ZZ')
    return rem(vp * vp - fp, up).is_zero


def main():
    t0 = time.time()
    assert len(sys.argv) == 2 and sys.argv[1] in PIECES, sys.argv
    piece = sys.argv[1]
    c0, lo, hi, per_support, tested_expected = PIECES[piece]
    combos = list(itertools.combinations(range(1, M), W - 1))
    assert len(combos) == comb(15, 7) == 6435
    supports = combos[lo:hi]
    assert len(supports) == hi - lo
    A = crack36.assignments(W)
    assert len(A) == 4 ** 8 - 2 ** 8 == 65280
    A1 = A[A[:, 0] == c0]
    assert len(A1) == per_support, (len(A1), per_support)
    if c0 == 1:
        assert per_support == 4 ** 7 - 2 ** 7 == 16256
    else:
        assert per_support == 4 ** 7 == 16384
    assert (np.abs(A1) == 2).any(axis=1).all()
    assert (A1[:, 0] == c0).all()
    # exact accounting: whole box, c0>0 half, this piece
    assert 6435 * 65280 == 420076800
    assert 26155904 + 78451456 + 105431040 == 210038400
    assert 52723712 + 52707328 == 105431040
    assert 3218 + 3217 == 6435
    assert len(supports) * per_support == tested_expected
    print(f'price box16_8_abs2=420076800 c0pos_half=210038400 '
          f'piece={piece} c0={c0:+d} supports={lo}..{hi - 1} '
          f'nsupports={len(supports)}/6435 per_support={per_support} '
          f'tested={tested_expected}', flush=True)

    cfg = crack36.SLICES[T]
    sl, base_local, base_kernel = crack36.build_base(T)
    assert cfg['span'] == 5 and cfg['ker'] == 6
    rng = np.random.default_rng(20261222)
    for u, v, coords in cfg['calib']:
        if v is not None:
            assert crack36.verify_hit(T, u, v), u
        row = np.array([u[:-1]], dtype=np.int8)
        assert len(crack36.root_screen_rows(T, len(u) - 1, row)) == 1
        assert len(crack36.norm_screen(T, row)) == 1, u
    for _ in range(20):
        pos = supports[rng.integers(len(supports))]
        row = np.zeros(M, dtype=np.int8)
        row[[0] + list(pos)] = A1[rng.integers(len(A1))]
        expect = 1 if crack36.brute_pass(T, row,
                                         crack36.ROOT_PRIMES) else 0
        assert len(crack36.root_screen_rows(T, M, row[None, :])) == expect
    print(f'self_test partition_exact=1 known_hits_survive=1 '
          f'sparse_eq_brute=1 elapsed={time.time()-t0:.1f}s', flush=True)

    A32 = A1.astype(np.int32)
    mats = [(p,) + crack36.screen_mats(T, M, p)
            for p in crack36.ROOT_PRIMES]
    seen, surv = 0, []
    for i, pos in enumerate(supports):
        idx = [0] + list(pos)
        cur, keep = A32, np.arange(len(A32))
        for p, powm, dpowm in mats:
            if len(cur) == 0:
                break
            val = (cur @ powm[idx] + powm[M]) % p
            has = (val == 0).any(axis=1)
            if not has.any():
                continue
            der = (cur[has] @ dpowm[idx] + dpowm[M]) % p
            mult = ((val[has] == 0) & (der == 0)).any(axis=1)
            drop = np.zeros(len(cur), dtype=bool)
            drop[np.nonzero(has)[0][~mult]] = True
            cur, keep = cur[~drop], keep[~drop]
        seen += len(A32)
        if len(keep):
            rows = np.zeros((len(keep), M), dtype=np.int8)
            rows[:, idx] = A1[keep]
            surv.append(rows)
        if (i + 1) % 800 == 0:
            print(f'  progress supports={i+1}/{len(supports)} '
                  f'tested={seen} elapsed={time.time()-t0:.1f}s',
                  flush=True)
    assert seen == tested_expected, (seen, tested_expected)
    coeffs = (np.concatenate(surv) if surv
              else np.empty((0, M), dtype=np.int8))
    root_len = len(coeffs)
    coeffs = crack36.norm_screen(T, coeffs)

    hits, raising, ramified = [], [], []
    ramified_square = norm_pass = 0
    for row in coeffs:
        u = list(map(int, row)) + [1]
        assert u[0] == c0 and sum(1 for c in u[:-1] if c) == W
        assert any(abs(c) == 2 for c in u[:-1])
        wpoly = remainder_mod_monic(T, u)
        if all(x == 0 for x in wpoly):
            ramified.append(u); continue
        nrm = norm_in_algebra(wpoly, u)
        if nrm == 0:
            ramified.append(u); continue
        if is_square_int(nrm) is None:
            continue
        norm_pass += 1
        from sympy import Poly, symbols, gcd as poly_gcd, factor_list
        y = symbols('y')
        up = Poly(sum(c * y ** i for i, c in enumerate(u)), y)
        if poly_gcd(up, up.diff()).degree() > 0:
            fac = factor_list(up.as_expr())[1]
            if all(e % 2 == 0 for _, e in fac):
                _, kernel = sl.coords_of_beta(
                    sl.beta_of_u([Fraction(c) for c in u]))
                assert kernel is None or cfg['gap'](kernel) == 0
                ramified_square += 1
                print(f'    ramified_square u={u} kernel={kernel}',
                      flush=True)
            else:
                ramified.append(u)
                print(f'    ramified_other u={u}', flush=True)
            continue
        for v in crack19.reconstruct_v_exact(T, u, wpoly):
            assert crack36.verify_hit(T, u, v), (u, v)
            local, kernel = sl.coords_of_beta(
                sl.beta_of_u([Fraction(c) for c in u]))
            new_span = oc.f2_rank(base_local + [local])
            g = None if kernel is None else cfg['gap'](kernel)
            if kernel is not None:
                assert (g == 1) == (new_span == cfg['ker'])
            indep = None
            if g == 1:
                indep = independent_verify(u, v)
                assert indep, (u, v)
            hits.append((u, v, kernel, g, new_span))
            if g == 1:
                raising.append(hits[-1])
            print(f'    hit u={u} v={v} kernel_coords={kernel} '
                  f'c5plusc6={g} new_span={new_span}/6 '
                  f'independent_verify={indep}', flush=True)
    combined = oc.f2_rank(base_kernel + [h[2] for h in hits
                                         if h[2] is not None])
    for u in ramified:
        print(f'RAMIFIED_OTHER u={u}')
    print(f'RESULT lane122_c19b c19_deg16_w8_abs2 '
          f'piece={piece} supports={len(supports)}/6435 '
          f'support_range={lo}..{hi - 1} tested={seen} '
          f'hits={len(hits)} raising_hits={len(raising)} '
          f'root_survivors={root_len} norm_survivors={len(coeffs)} '
          f'exact_norm_pass={norm_pass} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f'kill={1 if not raising else 0} '
          f't19_span=5/6->{combined}/6 isoUsed=1 kerDimUpper=7 '
          f'delta_paid=0 closes=0 grh=1', flush=True)
    print(f'EXIT:0 elapsed={time.time()-t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
