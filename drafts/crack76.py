#!/usr/bin/env python3
"""Moonshot crack76: C19 R3 deg21 w6 |2| unreduced sparse,
exact c0-partition, execute c0 in {-2,-1} subcells.

Filename check 2026-12-21: crack76.py did not exist.

Context (2026-12-21): H2 open. C19 span 5/6, missing
c5+c6=1 (isoUsed=1, kerDimUpper=7, GRH whole, certify=0).
deg20 w6 |2| cell 46,884,096 killed as producer
(crack67 c0 in {-2,-1,+1} 34,977,024 NO HIT 126.4s;
crack72 c0=+2 11,907,072 NO HIT 75.6s). Next R3 cell:
monic u deg21, weight6 (6 nonzero lower coeffs, c0!=0),
coeffs {-2,-1,0,1,2}, at least one |c_i|=2 (unreduced:
deg21 > genus bound, no Mumford reduction assumed).
Supports C(20,5)=15,504; assignments/support
4^6-2^6=4,032; cell=62,512,128.
Exact c0 partition (asserted disjoint+exhaustive vs
assignment array): c0=-2: 15,504*4^5=15,876,096
(c0 supplies |2|); c0=-1: 15,504*(4^5-2^5)=15,379,968
(|2| among other 5); c0=+1: 15,379,968; c0=+2:
15,876,096. Sign halves equal: 31,256,064+31,256,064.
EXECUTED: c0 in {-2,-1} negative half 31,256,064 --
sized vs crack67 34,977,024/126.4s and crack72
11,907,072/75.6s under contention, projected <300s cap;
3 subcells (46.6M) borderline, not attempted.
DEFERRED: c0 in {+1,+2} 31,256,064; then w6 deg22..28
1,300,223,232.

Method: crack67/72 filtered sparse screen verbatim
(screens/scoring imported: crack25 root/norm/verify_hit/
gap, crack19 reconstruct_v_exact, mumford_gap Slice).
Hit = separable monic u deg21, u|v^2-f_19 exact
asserted, raising iff c5+c6=1 vs base D0+orbit+D14+
crack20 (span 5/6 asserted). Every hit printed
u+v+coords. Ramified exact-norm passers classified
(squares u=g^2 asserted gap 0/None; other printed
u+factors+odd part v/coords, odd raising counted).

Self-tests: partition counts/disjoint/exhaustive vs full
assignment array; filtered sparse == dense root screen
on full (21,4) same-filter stage; root screen vs brute
random in-subcell deg21 rows; known hits survive
screens; batch det vs exact norm deg21; mutation norm
683; tested count asserted 31,256,064.

Kill: no raising hit kills c0<0 half of deg21 w6 |2|
cell as producer only; proves nothing re c0>0 half,
deg22..28, w>=7, |c|>=3, non-monic. Hit owes iso
discharge, Mumford reduction, saturation, Coleman,
delta_class. delta_paid=0 closes=0 GRH whole.
Light numpy+exact; PARI only in reconstruct on passers.
No git/Lean/GHA. timeout<=300 python3 -u.

Result 2026-12-21 (EXIT:0, 167.8s): NO HIT in
c0 in {-2,-1} half. tested=31,256,064
root_survivors=3,832 norm_survivors=2
exact_norm_pass=1 hits=0 raising=0 span 5/6.
Sole exact-norm passer ramified nonseparable:
u=[-1,0,0,0,0,0,-1,-1,0,0,0,0,0,-2,1,0,0,0,0,0,-1,1]
=(x+1)^2*(1-x+x^2-x^3+x^4-x^5+x^6)^2*
(-1-x^6+x^7); odd part [-1,0,0,0,0,0,-1,1],
odd_v=[[-29,-24,-18,-14,-10,-8,-34]] (exact
u_odd|v^2-f_19 asserted), odd_kernel_coords=
[1,1,1,1,1,1], odd c5+c6=0, not raising.
Kills c0<0 half of deg21 w6 |2| cell as producer
only. Remaining: c0 in {+1,+2} 31,256,064,
deg22..28 w6 1,300,223,232, w>=7, |c|>=3,
non-monic. delta_paid=0 closes=0 GRH whole.

RESULT crack76 c19_r3_deg21_w6_abs2_present_subcells_c0_in_m2_m1=1 cell=62512128 executed=31256064 deferred_c0_in_p1_p2=31256064 deg21_cell_complete=0 tested=31256064 root_survivors=3832 norm_survivors=2 exact_norm_pass=1 hits=0 c5plusc6eq1_hits=0 ramified_square=0 ramified_other=1 ramified_odd_raising=0 exact_no_v=0 base_span=5/6 combined_span=5/6 kill_subcells_as_producer=1 kill_deg21_w6_cell_as_producer=0 r3_w6_deg21_deferred=31256064 r3_w6_deg22_28_unsearched=1300223232 isoUsed=1 kerDimUpper=7 certify=0 delta_paid=0 closes=0 grh=1
EXIT:0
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
import crack25                               # noqa: E402
import crack45                               # noqa: E402
from mumford_gap import (Slice, remainder_mod_monic,  # noqa: E402
                         norm_in_algebra, is_square_int)

T, M, W = 19, 21, 6
C0_EXEC = (-2, -1)
SUPPORTS = comb(M - 1, W - 1)                # 11628
PARTITION = {c: SUPPORTS * (4 ** 5 if abs(c) == 2
                            else 4 ** 5 - 2 ** 5)
             for c in (-2, -1, 1, 2)}
CELL = SUPPORTS * (4 ** W - 2 ** W)
EXECUTED = sum(PARTITION[c] for c in C0_EXEC)
DEFERRED = CELL - EXECUTED  # c0 in {+1,+2}
gap = crack25.gap


def filtered_assignments(w, c0_set):
    A = crack25.assignments(w)
    return A[np.isin(A[:, 0], list(c0_set))]


def sparse_screen_sub(m, w, c0_set, target=32768):
    """crack45.sparse_screen with c0 assignment filter."""
    A = filtered_assignments(w, c0_set).astype(np.int32)
    na = len(A)
    bc = max(1, target // na)
    combos = list(itertools.combinations(range(1, m), w - 1))
    surv, seen = [], 0
    for s in range(0, len(combos), bc):
        cs = combos[s:s + bc]
        pos = np.empty((len(cs) * na, w), dtype=np.int64)
        pos[:, 0] = 0
        for j in range(w - 1):
            pos[:, j + 1] = np.repeat([c[j] for c in cs], na)
        coeffs = np.tile(A, (len(cs), 1))
        seen += len(coeffs)
        for p in crack25.ROOT_PRIMES:
            if len(coeffs) == 0:
                break
            _, powm, dpowm = crack25.screen_mats(m, p)
            val = (powm[m][None, :] + np.einsum(
                'nw,nwb->nb', coeffs, powm[pos])) % p
            has_root = (val == 0).any(axis=1)
            if not has_root.any():
                continue
            sub_p, sub_c = pos[has_root], coeffs[has_root]
            der = (dpowm[m][None, :] + np.einsum(
                'nw,nwb->nb', sub_c, dpowm[sub_p])) % p
            has_mult = ((val[has_root] == 0)
                        & (der == 0)).any(axis=1)
            keep = np.ones(len(coeffs), dtype=bool)
            keep[np.nonzero(has_root)[0][~has_mult]] = False
            pos, coeffs = pos[keep], coeffs[keep]
        if len(coeffs):
            dense = np.zeros((len(coeffs), m), dtype=np.int8)
            np.put_along_axis(dense, pos,
                              coeffs.astype(np.int8), axis=1)
            surv.append(dense)
    out = (np.concatenate(surv) if surv
           else np.empty((0, m), dtype=np.int8))
    return seen, out


def main():
    t0 = time.time()
    rng = np.random.default_rng(20261221)
    assert len(sys.argv) == 1, sys.argv
    assert (SUPPORTS, CELL, EXECUTED, DEFERRED) == \
        (15504, 62512128, 31256064, 31256064)
    assert sum(PARTITION.values()) == CELL
    assert EXECUTED + DEFERRED == CELL
    assert PARTITION[-2] + PARTITION[-1] == EXECUTED
    assert PARTITION[1] + PARTITION[2] == DEFERRED
    # partition vs assignment array: disjoint + exhaustive
    A = crack25.assignments(W)
    parts = {c: A[A[:, 0] == c] for c in (-2, -1, 1, 2)}
    assert sum(len(v) for v in parts.values()) == len(A) \
        == 4 ** W - 2 ** W
    for c, v in parts.items():
        assert len(v) * SUPPORTS == PARTITION[c], c
        assert (v[:, 0] == c).all()
    assert (A[:, 0] != 0).all()
    A_exec = filtered_assignments(W, C0_EXEC)
    assert len(A_exec) == sum(len(parts[c]) for c in C0_EXEC)
    assert set(map(int, np.unique(A_exec[:, 0]))) == set(C0_EXEC)
    print(f'price cell_deg21_w6={CELL} partition={PARTITION} '
          f'executed_c0={C0_EXEC} executed={EXECUTED} '
          f'deferred_c0=(1,2) deferred={DEFERRED} '
          f'r3_w6_deg22_28_unsearched=1300223232', flush=True)

    sl = Slice(T)
    assert sl.ker_dim == 6
    assert sl.export.get('isoUsed') == 1
    assert crack25.verify_hit(crack25.CRACK20_U,
                              crack25.CRACK20_V)
    extras_local, extras_kernel = [], []
    for u_extra, coords in ((crack25.D14_U, crack25.D14_COORDS),
                            (crack25.CRACK20_U,
                             crack25.CRACK20_COORDS)):
        local, kernel = sl.coords_of_beta(
            sl.beta_of_u([Fraction(c) for c in u_extra]))
        assert kernel == coords, (u_extra, kernel)
        extras_local.append(local)
        extras_kernel.append(kernel)
    base_local = [sl.d0_local] + sl.orbit_local + extras_local
    base_kernel = [sl.d0_coords] + sl.orbit_kernel + extras_kernel
    span = oc.f2_rank(base_kernel)
    assert span == oc.f2_rank(base_local) == 5, span
    assert all(gap(c) == 0 for c in base_kernel)
    print(f't={T} kerDim=6 base_span=5/6 base_coords={base_kernel} '
          f'isoUsed=1 kerDimUpper={sl.export.get("kerDimUpper")}',
          flush=True)

    # self-test: filtered sparse == dense, full (21,4) stage
    seen_sp, surv_sp = sparse_screen_sub(M, 4, C0_EXEC)
    dense = []
    A4 = filtered_assignments(4, C0_EXEC)
    for pos in itertools.combinations(range(1, M), 3):
        block = np.zeros((len(A4), M), dtype=np.int8)
        block[:, (0,) + pos] = A4
        dense.append(block)
    dense_rows = np.concatenate(dense)
    assert seen_sp == len(dense_rows) == comb(20, 3) * len(A4)
    surv_de = crack25.root_screen(M, dense_rows)
    assert ({tuple(map(int, r)) for r in surv_sp}
            == {tuple(map(int, r)) for r in surv_de})
    # self-test: root screen vs brute, random in-subcell rows
    batch = dense_rows[rng.choice(len(dense_rows), size=2000,
                                  replace=False)]
    # make w6 in-subcell rows directly
    rows6 = np.zeros((60, M), dtype=np.int8)
    for i in range(60):
        pos = [0] + sorted(rng.choice(range(1, M), size=5,
                                      replace=False).tolist())
        rows6[i, pos] = A_exec[rng.integers(len(A_exec))]
    assert set(map(int, rows6[:, 0])) <= set(C0_EXEC)
    primes_small = [101, 103, 107]
    surv = crack25.root_screen(M, rows6, primes_small)
    brute = {tuple(map(int, r)) for r in rows6
             if crack25.brute_pass(r, primes_small)}
    assert {tuple(map(int, r)) for r in surv} == brute
    # known hits survive; batch det vs exact norm deg21
    for u_known in (crack25.D14_U, crack25.CRACK20_U):
        row = np.array([u_known[:-1]], dtype=np.int8)
        assert len(crack25.root_screen(len(u_known) - 1, row)) == 1
        assert len(crack25.norm_screen(row)) == 1
    for p in (101, 103):
        got = crack19.batch_norm_mod_p(T, rows6[:25].astype(np.int64), p)
        for row, g in zip(rows6[:25], got):
            u = list(map(int, row)) + [1]
            exact = norm_in_algebra(remainder_mod_monic(T, u), u) % p
            assert int(g) == exact, (p, u, g, exact)
    u11 = [1] * 11
    w_mut = remainder_mod_monic(17, u11)
    w_mut[1] += 2
    assert norm_in_algebra(w_mut, u11) == 683
    assert is_square_int(683) is None
    print('self_test partition_exact=1 sparse_filtered_eq_dense=1 '
          'root_vs_brute_deg21=1 known_hits_survive=1 '
          'batch_det_vs_exact_norm_deg21=1 mutation683=1 '
          f'elapsed={time.time() - t0:.1f}s', flush=True)

    hits, raising, ramified = [], [], []
    ramified_square = ramified_odd_raising = exact_no_v = 0
    norm_pass = 0

    def classify_ramified(u, reason):
        nonlocal ramified_odd_raising
        from sympy import Poly, symbols, factor_list
        y = symbols('y')
        up = Poly(sum(c * y ** i for i, c in enumerate(u)), y)
        fac = factor_list(up.as_expr())[1]
        fac_coeffs = [([int(c) for c in
                        Poly(f, y).all_coeffs()[::-1]], e)
                      for f, e in fac]
        odd = [1]
        for fc, e in fac_coeffs:
            if e % 2 == 1:
                odd = crack45.poly_mul(odd, fc)
        odd_v, odd_kernel, odd_gap = [], None, None
        if len(odd) > 1:
            w_odd = remainder_mod_monic(T, odd)
            if not all(x == 0 for x in w_odd):
                odd_v = crack19.reconstruct_v_exact(T, odd, w_odd)
                for v_odd in odd_v:
                    assert crack25.verify_hit(odd, v_odd)
            _, odd_kernel = sl.coords_of_beta(
                sl.beta_of_u([Fraction(c) for c in odd]))
            odd_gap = None if odd_kernel is None else gap(odd_kernel)
            if odd_gap == 1 and odd_v:
                ramified_odd_raising += 1
        print(f'    ramified_other reason={reason} u={u} '
              f'factors={fac_coeffs} odd_part={odd} '
              f'odd_v={odd_v} odd_kernel_coords={odd_kernel} '
              f'odd_c5plusc6={odd_gap}', flush=True)

    seen, coeffs = sparse_screen_sub(M, W, C0_EXEC)
    assert seen == EXECUTED, (seen, EXECUTED)
    root_len = len(coeffs)
    if root_len:
        assert set(map(int, np.unique(coeffs[:, 0]))) \
            <= set(C0_EXEC)
    coeffs = crack25.norm_screen(coeffs)
    print(f'  m={M} w={W} c0={C0_EXEC} tested={seen} '
          f'root_survivors={root_len} '
          f'norm_survivors={len(coeffs)} '
          f'elapsed={time.time() - t0:.1f}s', flush=True)
    for row in coeffs:
        u = list(map(int, row)) + [1]
        assert u[0] in C0_EXEC
        wpoly = remainder_mod_monic(T, u)
        if all(x == 0 for x in wpoly):
            ramified.append(u)
            classify_ramified(u, 'f_mod_u_zero')
            continue
        nrm = norm_in_algebra(wpoly, u)
        if nrm == 0:
            ramified.append(u)
            classify_ramified(u, 'norm_zero_gcd_u_f')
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
                assert kernel is None or gap(kernel) == 0, (u, kernel)
                ramified_square += 1
                print(f'    ramified_square u={u} '
                      f'kernel_coords={kernel}', flush=True)
            else:
                ramified.append(u)
                classify_ramified(u, 'exact_norm_nonseparable')
            continue
        vs_u = crack19.reconstruct_v_exact(T, u, wpoly)
        if not vs_u:
            exact_no_v += 1
            print(f'    exact_norm_no_v u={u}', flush=True)
        for v in vs_u:
            assert crack25.verify_hit(u, v), (u, v)
            local, kernel = sl.coords_of_beta(
                sl.beta_of_u([Fraction(c) for c in u]))
            new_span = oc.f2_rank(base_local + [local])
            g = None if kernel is None else gap(kernel)
            if kernel is not None:
                assert (g == 1) == (new_span == 6), (u, kernel)
            hit = (u, v, kernel, g, new_span)
            hits.append(hit)
            if g == 1:
                raising.append(hit)
            print(f'    hit t={T} m={M} w={W} u={u} v={v} '
                  f'kernel_coords={kernel} c5plusc6={g} '
                  f'new_span={new_span}/6', flush=True)

    combined = oc.f2_rank(
        base_kernel + [h[2] for h in hits if h[2] is not None])
    kill = 1 if not raising and not ramified_odd_raising else 0
    print(f'RESULT crack76 c19_r3_deg21_w6_abs2_present_'
          f'subcells_c0_in_m2_m1=1 cell={CELL} '
          f'executed={EXECUTED} deferred_c0_in_p1_p2={DEFERRED} '
          f'deg21_cell_complete=0 '
          f'tested={seen} root_survivors={root_len} '
          f'norm_survivors={len(coeffs)} '
          f'exact_norm_pass={norm_pass} hits={len(hits)} '
          f'c5plusc6eq1_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f'ramified_odd_raising={ramified_odd_raising} '
          f'exact_no_v={exact_no_v} base_span=5/6 '
          f'combined_span={combined}/6 '
          f'kill_subcells_as_producer={kill} '
          f'kill_deg21_w6_cell_as_producer=0 '
          f'r3_w6_deg21_deferred={DEFERRED} '
          f'r3_w6_deg22_28_unsearched=1300223232 '
          f'isoUsed=1 kerDimUpper={sl.export.get("kerDimUpper")} '
          f'certify=0 delta_paid=0 closes=0 grh=1', flush=True)
    print('Friction footer: deg21 w6 cell 62,512,128 '
          'split exactly by c0 into 15,876,096/15,379,968/'
          '15,379,968/15,876,096; only negative half '
          '31,256,064 executed this lane (3-subcell '
          '46.6M judged borderline vs 300s cap at '
          'crack67/72 rates under contention), positive '
          'half deferred untouched, so no whole-cell kill '
          'is claimed. Reuses crack67/72 filtered sparse '
          'screen with C0_EXEC=(-2,-1) and re-runs '
          'partition/sparse==dense/root-vs-brute/'
          'known-hit/batch-det/mutation self-tests at '
          'deg21. Empty kills c0<0 half as producer only; '
          'c0>0 half, deg22..28 w6 (1,300,223,232), w>=7, '
          '|c|>=3, non-monic remain. Even a raising hit '
          'owes iso discharge (isoUsed=1), Mumford '
          'reduction, saturation/Coleman/delta_class '
          'before quotable.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
