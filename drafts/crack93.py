"""Moonshot crack93: C19 deg18 w6 coeffs -3..3, |3| present,
exact partition, execute ONE subcell c0 = -3 only.

Filename check 2026-12-21: crack93.py did not exist
(crack92.py also absent at check; not used).
Context: H2 open, C19 span 5/6 gap-1, missing c5+c6=1
(indices 4,5, isoUsed=1, GRH whole). Monic u deg18, w=6
nonzero lower coeffs, c0!=0, coeffs -3..3, some |ci|=3.
Cell: supports C(17,5)=6,188, assignments/support
6^6-4^6=42,560, total 263,361,280. Exact c0 partition:
 c0 in {+1,+2}: 83,562,752 crack69 NO HIT
 c0=-1: 41,781,376 crack87 NO HIT
 c0=+3: 48,117,888 crack91 NO HIT (EXIT:0, 227.9s,
   root_survivors=4,797 norm_survivors=6 exact_norm_pass=0)
 c0=-2: 41,781,376 crack89 lane, no RESULT in-file at
   check, NOT counted done (crack78 union {-1,-2} EXIT:124)
 c0=-3: 48,117,888 EXECUTED here (6,188*7,776; c0 supplies
   |3|, other 5 coeffs any of 6 nonzero values)
 prior confirmed NO HIT=173,462,016; deferred/unconfirmed
 after=41,781,376 (c0=-2 only). Sum asserted in code.
Disjoint from prior subcells by c0, -2..2 boxes by |3|,
other deg/weight cells by deg18/w6. Sizing: same count as
crack91 (227.9s contended); fits timeout<=300 projected.
Method (crack91/44 machinery imported unedited, only c0
filter restated): simple-bad-root screen primes 5..101
sparse, norm-QR 101..149, exact Norm+square, separability,
crack19.reconstruct_v_exact, verify u|v^2-f19 per hit,
scoring vs C19 base (raising iff c5+c6=1); every hit
printed u+v+kernel_coords, ramified classified.
Self-tests: partition vs assignment matrix, filtered 7,776
rows, sparse vs brute, known hits survive, batch det vs
exact norm, mutation 683, tested asserted=48,117,888.
Kill: no raising hit kills exactly c0=-3 subcell as
producer of missing generator; c0=-2 unconfirmed, deg18
w>=7 |3|, |c|>=4, dense remain. Raising hit owes iso
discharge, saturation, Coleman, delta_class.
delta_paid=0 closes=0 either way. No git/Lean/GHA.
RESULT 2026-12-21 (EXIT:0, 226.9s): NO HIT AT ALL in
c0=-3 subcell -- span 5/6->5/6, c5+c6=1 missing, kill met
for this subcell only. tested=48,117,888 root_survivors=
4,534 norm_survivors=5 exact_norm_pass=0 hits=0 raising=0
ramified=0 (no u/v/coords). delta_paid=0 closes=0 grh=1.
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
import crack44                               # noqa: E402
from mumford_gap import (remainder_mod_monic,  # noqa: E402
                         norm_in_algebra, is_square_int)

T, M, W = 19, 18, 6
N_POS = 6188
N_ASSIGN = 42560
TOTAL = 263361280
EXEC_ROWS = 7776             # per support, c0=-3 supplies |3|
EXECUTED = 48117888
PRIOR = 173462016            # crack69 {+1,+2}+87 {-1}+91 {+3} NO HIT
DEFERRED = TOTAL - PRIOR - EXECUTED  # 41,781,376 c0=-2 unconfirmed


def sparse_survivors(t0, A8):
    """Yield (tested, dense int8 survivor rows) per position set."""
    A32 = A8.astype(np.int32)
    mats = [(p,) + crack44.screen_mats(T, M, p)
            for p in crack44.ROOT_PRIMES]
    combos = list(itertools.combinations(range(1, M), W - 1))
    assert len(combos) == N_POS == comb(M - 1, W - 1)
    for n, pos in enumerate(combos):
        if n and n % 1000 == 0:
            print(f'    progress supports={n}/{N_POS} '
                  f'elapsed={time.time() - t0:.1f}s', flush=True)
        idx = [0] + list(pos)
        cur, keep_idx = A32, np.arange(len(A32))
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
            cur, keep_idx = cur[~drop], keep_idx[~drop]
        rows = np.zeros((len(keep_idx), M), dtype=np.int8)
        if len(keep_idx):
            rows[:, idx] = A8[keep_idx]
        yield len(A32), rows


def main():
    t0 = time.time()
    assert len(sys.argv) == 1, sys.argv
    assert comb(17, 5) == N_POS and 6 ** 6 - 4 ** 6 == N_ASSIGN
    assert N_POS * N_ASSIGN == TOTAL == crack44.box_count(M, W)

    # exact partition vs full assignment matrix
    full = crack44.assignments(W)
    assert len(full) == N_ASSIGN
    assert (full != 0).all() and (np.abs(full) == 3).any(axis=1).all()
    pieces = {}
    for name, vals in [('c0_p1p2', (1, 2)), ('c0_m1', (-1,)),
                       ('c0_m2', (-2,)), ('c0_p3', (3,)),
                       ('c0_m3', (-3,))]:
        pieces[name] = np.isin(full[:, 0], vals)
    cover = sum(pieces.values())
    assert (cover == 1).all()          # disjoint + exhaustive
    small = 6 ** 5 - 4 ** 5
    assert pieces['c0_m1'].sum() == small == 6752
    assert pieces['c0_m2'].sum() == small
    assert pieces['c0_p1p2'].sum() == 2 * small
    assert pieces['c0_p3'].sum() == pieces['c0_m3'].sum() == EXEC_ROWS == 6 ** 5
    assert N_POS * (4 * small + 2 * EXEC_ROWS) == TOTAL
    assert EXECUTED == N_POS * EXEC_ROWS == 48117888
    assert PRIOR == 3 * N_POS * small + N_POS * EXEC_ROWS == 173462016
    assert DEFERRED == 41781376 == N_POS * small
    A8 = full[pieces['c0_m3']]
    assert len(A8) == EXEC_ROWS
    assert set(np.unique(A8[:, 0]).tolist()) == {-3}
    assert (np.abs(A8) == 3).any(axis=1).all()
    print(f'price c19_deg18_w6_abs3_present cell={TOTAL} '
          f'pos_sets={N_POS} assignments={N_ASSIGN} '
          f'partition prior_crack69_crack87_no_hit={PRIOR} '
          f'c0_m1={N_POS * small} c0_m2_not_counted={N_POS * small} '
          f'c0_p3={N_POS * 6 ** 5} c0_m3={EXECUTED} '
          f'executed=[(18,6,c0_m3)] deferred_count={DEFERRED}',
          flush=True)

    cfg = crack44.SLICES[T]
    sl, base_local, base_kernel = crack44.build_base(T)

    # self-tests (lean)
    rng = np.random.default_rng(20261221)
    for u, v, coords in cfg['calib']:
        if v is not None:
            assert crack44.verify_hit(T, u, v), (T, u)
        row = np.array([u[:-1]], dtype=np.int8)
        assert len(crack44.root_screen_rows(T, len(u) - 1, row)) == 1
        assert len(crack44.norm_screen(T, row)) == 1
    for _ in range(30):
        pos = sorted(rng.choice(np.arange(1, M), size=W - 1,
                                replace=False))
        row = np.zeros(M, dtype=np.int8)
        row[[0] + list(pos)] = A8[rng.integers(len(A8))]
        assert row[0] == -3 and (np.abs(row) == 3).any()
        assert int((row != 0).sum()) == W
        expect = 1 if crack44.brute_pass(
            T, row, crack44.ROOT_PRIMES) else 0
        assert len(crack44.root_screen_rows(
            T, M, row[None, :])) == expect
    rows = np.zeros((25, M), dtype=np.int8)
    for i in range(25):
        pos = sorted(rng.choice(np.arange(1, M), size=W - 1,
                                replace=False))
        rows[i, [0] + list(pos)] = A8[rng.integers(len(A8))]
    for p in (101, 103):
        got = crack19.batch_norm_mod_p(T, rows.astype(np.int64), p)
        for row, g in zip(rows, got):
            u = list(map(int, row)) + [1]
            exact = norm_in_algebra(remainder_mod_monic(T, u), u) % p
            assert int(g) == exact, (u, g, exact)
    u11 = [1] * 11
    w_mut = remainder_mod_monic(17, u11)
    w_mut[1] += 2
    assert norm_in_algebra(w_mut, u11) == 683
    assert is_square_int(683) is None
    print('self_test partition_exact=1 filtered_rows=1 '
          'known_hits_survive=1 sparse_eq_brute=1 '
          'batch_det_vs_exact_norm=1 mutation_norm683=1 '
          f'elapsed={time.time() - t0:.1f}s', flush=True)

    seen, surv = 0, []
    for tested, srows in sparse_survivors(t0, A8):
        seen += tested
        if len(srows):
            surv.append(srows)
    assert seen == EXECUTED, (seen, EXECUTED)
    coeffs = (np.concatenate(surv) if surv
              else np.empty((0, M), dtype=np.int8))
    root_len = len(coeffs)
    print(f'  root_screen tested={seen} root_survivors={root_len} '
          f'elapsed={time.time() - t0:.1f}s', flush=True)
    coeffs = crack44.norm_screen(T, coeffs)
    print(f'  norm_screen norm_survivors={len(coeffs)} '
          f'elapsed={time.time() - t0:.1f}s', flush=True)

    hits, raising, ramified = [], [], []
    ramified_square = 0
    norm_pass = 0
    for row in coeffs:
        u = list(map(int, row)) + [1]
        assert u[0] == -3 and any(abs(c) == 3 for c in u[:-1])
        assert sum(1 for c in u[:-1] if c) == W
        wpoly = remainder_mod_monic(T, u)
        if all(x == 0 for x in wpoly):
            ramified.append(u)
            print(f'    ramified_other u={u}', flush=True)
            continue
        nrm = norm_in_algebra(wpoly, u)
        if nrm == 0:
            ramified.append(u)
            print(f'    ramified_other u={u}', flush=True)
            continue
        if is_square_int(nrm) is None:
            continue
        norm_pass += 1
        from sympy import Poly, symbols, gcd as poly_gcd
        from sympy import factor_list
        y = symbols('y')
        up = Poly(sum(c * y ** i for i, c in enumerate(u)), y)
        if poly_gcd(up, up.diff()).degree() > 0:
            fac = factor_list(up.as_expr())[1]
            if all(e % 2 == 0 for _, e in fac):
                _, kernel = sl.coords_of_beta(
                    sl.beta_of_u([Fraction(c) for c in u]))
                assert kernel is None or cfg['gap'](kernel) == 0, \
                    (u, kernel)
                ramified_square += 1
                print(f'    ramified_square u={u} '
                      f'kernel_coords={kernel}', flush=True)
            else:
                ramified.append(u)
                print(f'    ramified_other u={u}', flush=True)
            continue
        for v in crack19.reconstruct_v_exact(T, u, wpoly):
            assert crack44.verify_hit(T, u, v), (u, v)
            local, kernel = sl.coords_of_beta(
                sl.beta_of_u([Fraction(c) for c in u]))
            new_span = oc.f2_rank(base_local + [local])
            g = None if kernel is None else cfg['gap'](kernel)
            if kernel is not None:
                assert (g == 1) == (new_span == cfg['ker']), \
                    (u, kernel, new_span)
            hit = (u, v, kernel, g, new_span)
            hits.append(hit)
            if g == 1:
                raising.append(hit)
            print(f'    hit cell=(18,6,c0_m3) u={u} v={v} '
                  f'kernel_coords={kernel} {cfg["gap_name"]}={g} '
                  f'new_span={new_span}/{cfg["ker"]}', flush=True)

    combined = oc.f2_rank(
        base_kernel + [h[2] for h in hits if h[2] is not None])
    print(f'RESULT crack93 c19_deg18_w6_abs3_present=1 '
          f'executed=[(18,6,c0_m3)] '
          f'prior_crack69=[(18,6,c0_in_1_2)] prior_crack87=[(18,6,c0_m1)] prior_crack91=[(18,6,c0_p3)] '
          f'prior_crack78_union_c0_m1_m2_timeout124_not_killed=1 '
          f'crack89_c0_m2_no_result_in_file_not_counted=1 '
          f'deferred_unconfirmed=[(18,6,c0_m2)] '
          f'cell={TOTAL} pos_sets={N_POS} '
          f'assignments={N_ASSIGN} executed_count={EXECUTED} '
          f'prior_count={PRIOR} deferred_count={DEFERRED} '
          f'tested={seen} '
          f'root_survivors={root_len} '
          f'norm_survivors={len(coeffs)} '
          f'exact_norm_pass={norm_pass} hits={len(hits)} '
          f'raising_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f't19_span=5/6->{combined}/6 '
          f'kill_executed_subcell_as_producer='
          f'{1 if not raising else 0} delta_paid=0 closes=0 grh=1',
          flush=True)
    print('Friction footer: crack78 union {-1,-2} EXIT:124 '
          'not killed; crack87 -1, crack69 {+1,+2}, crack91 '
          '+3 NO HIT confirmed; crack89 c0=-2 no RESULT '
          'in-file at check, not counted. This lane c0=-3 '
          'only (48,117,888) under asserted exact partition '
          'of 263,361,280; deferred/unconfirmed c0=-2 '
          '41,781,376 named not killed. crack44/91 machinery '
          'imported unedited, only drafts/crack93.py written. '
          'Kill=executed subcell only; hit owes iso, '
          'saturation, Coleman, delta_class.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
