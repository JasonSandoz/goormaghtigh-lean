#!/usr/bin/env python3
"""lane_next C19 gap1: (16,8)|2| c0=-1 unbanked piece (crack73 hole).

State: span 5/6, gap c5+c6=1, isoUsed=0/kerDimUpper=6
(solve121_c19iso discharged; crack36 cfg still prints stale
iso=1/upper=7, not used), GRH=1, delta_paid=0, closes=0.
Exhausted, not repeated: deg17 w7|3| 72/72 hits=0; v-first
239/241/solve121/lane123_5 unions raising=0; (16,8)|2| c0=-2
crack60 105431040 hits=0, c0>0 lane122+122b 210038400 hits=0.
Only unbanked hole in (16,8)|2| box 420076800: c0=-1,
6435 supports x 16256 = 104607360 (crack73 executed, no
RESULT/EXIT on disk, unquotable). This lane reruns exactly
that piece in two support halves a=0..3217 (52311808),
b=3218..6434 (52295552), timeout 300 each, caps frozen.
Machinery: crack36 imported unedited via lane_next_c19 pattern
(root screen, norm-QR, exact Norm+square, reconstruct_v_exact,
own u|v^2-f19 per hit, raising iff c5+c6=1). EVERY hit also
exact-verified independently: sympy rem(v^2-f19,u)==0 plus
full Slice kernel coords. Kill = raising=0 kills c0=-1 piece
only; with crack60+lane122/122b that exhausts (16,8)|2|
whole. No Lean/git/cap raise. Scope drafts/lane_next_c19.*"""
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
    'c0neg1_a': (-1, 0, 3218, 16256, 52311808),
    'c0neg1_b': (-1, 3218, 6435, 16256, 52295552),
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
    if abs(c0) == 1:
        assert per_support == 4 ** 7 - 2 ** 7 == 16256
    else:
        assert per_support == 4 ** 7 == 16384
    assert (np.abs(A1) == 2).any(axis=1).all()
    assert (A1[:, 0] == c0).all()
    # exact accounting: whole box, c0>0 half, this piece
    assert 6435 * 65280 == 420076800
    assert 52311808 + 52295552 == 104607360 == 6435 * 16256
    assert 104607360 + 105431040 + 210038400 == 420076800
    assert 3218 + 3217 == 6435
    assert len(supports) * per_support == tested_expected
    print(f'price box16_8_abs2=420076800 c0neg1_piece=104607360 '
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
    print(f'RESULT lane_next_c19 c19_deg16_w8_abs2 '
          f'piece={piece} supports={len(supports)}/6435 '
          f'support_range={lo}..{hi - 1} tested={seen} '
          f'hits={len(hits)} raising_hits={len(raising)} '
          f'root_survivors={root_len} norm_survivors={len(coeffs)} '
          f'exact_norm_pass={norm_pass} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f'kill={1 if not raising else 0} '
          f't19_span=5/6->{combined}/6 isoUsed=0 kerDimUpper=6 '
          f'delta_paid=0 closes=0 grh=1', flush=True)
    print(f'EXIT:0 elapsed={time.time()-t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
