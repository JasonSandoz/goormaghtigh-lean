#!/usr/bin/env python3
"""lane122-6 C19 NEW producer probe: (16,8) |2| c0=+1 support-q0.

Territory: monic u deg16, weight8, lower coeffs {-2,-1,0,1,2},
c0=+1, some |c_i|=2, supports = first 1609 of lex
C(15,7)=6435 support sets ({0}+7 of 1..15). Tested exactly
1609*16256=26,155,904 (16256=4^7-2^7 assignments/support with
c0=+1 and |2| among other 7). Disjoint from exhausted deg17
w7|3| box (degree+weight+height), from (16,8) c0=-2 dead
(crack60), c0=-1 unquotable (crack73), c0=+2 deferred.
Method: crack36 machinery imported unedited (root screen
5..101, norm-QR, exact Norm+square, reconstruct_v_exact,
own u|v^2-f19 asserted per hit, scoring vs base span5/6,
raising iff c5+c6=1). Kill: raising=0 kills exactly this
q0 piece as producer; span unchanged. timeout 300 frozen.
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

T, M, W, NQ = 19, 16, 8, 1609
TESTED = NQ * 16256


def main():
    t0 = time.time()
    assert len(sys.argv) == 1
    combos = list(itertools.combinations(range(1, M), W - 1))
    assert len(combos) == comb(15, 7) == 6435
    q0 = combos[:NQ]
    A = crack36.assignments(W)
    assert len(A) == 4 ** 8 - 2 ** 8 == 65280
    A1 = A[A[:, 0] == 1]
    assert len(A1) == 4 ** 7 - 2 ** 7 == 16256
    assert (np.abs(A1) == 2).any(axis=1).all()
    # exact accounting of whole (16,8) box
    assert 6435 * 65280 == 420076800
    assert 2 * (6435 * 16384) + 2 * (6435 * 16256) == 420076800
    assert TESTED == 26155904
    deferred_pos = 210038400 - TESTED
    print(f'price box16_8_abs2=420076800 c0pos_half=210038400 '
          f'probe=c0pos1_q0 supports={NQ}/6435 '
          f'per_support=16256 tested={TESTED} '
          f'deferred_c0pos={deferred_pos}', flush=True)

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
        pos = q0[rng.integers(len(q0))]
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
    for i, pos in enumerate(q0):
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
        if (i + 1) % 400 == 0:
            print(f'  progress supports={i+1}/{NQ} tested={seen} '
                  f'elapsed={time.time()-t0:.1f}s', flush=True)
    assert seen == TESTED, (seen, TESTED)
    coeffs = (np.concatenate(surv) if surv
              else np.empty((0, M), dtype=np.int8))
    root_len = len(coeffs)
    coeffs = crack36.norm_screen(T, coeffs)

    hits, raising, ramified = [], [], []
    ramified_square = norm_pass = 0
    for row in coeffs:
        u = list(map(int, row)) + [1]
        assert u[0] == 1 and sum(1 for c in u[:-1] if c) == W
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
            hits.append((u, v, kernel, g, new_span))
            if g == 1:
                raising.append(hits[-1])
            print(f'    hit u={u} v={v} kernel_coords={kernel} '
                  f'c5plusc6={g} new_span={new_span}/6', flush=True)
    combined = oc.f2_rank(base_kernel + [h[2] for h in hits
                                         if h[2] is not None])
    for u in ramified:
        print(f'RAMIFIED_OTHER u={u}')
    print(f'RESULT lane122_c19_probe c19_deg16_w8_abs2 '
          f'piece=c0pos1_q0 supports={NQ}/6435 tested={seen} '
          f'hits={len(hits)} raising_hits={len(raising)} '
          f'root_survivors={root_len} norm_survivors={len(coeffs)} '
          f'exact_norm_pass={norm_pass} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f'deferred_c0pos={deferred_pos} '
          f'kill={1 if not raising else 0} '
          f't19_span=5/6->{combined}/6 isoUsed=1 kerDimUpper=7 '
          f'delta_paid=0 closes=0 grh=1', flush=True)
    print(f'EXIT:0 elapsed={time.time()-t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
