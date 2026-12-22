#!/usr/bin/env python3
"""Moonshot crack60: C19 crack36 deferred (16,8), c0=-2 piece.

Context (2026-12-21): H2 open. C19 span 5/6 gap-1, missing
c5+c6=1 (indices 4,5, isoUsed=1, kerDimUpper=7, GRH whole).
crack36 executed (13,7),(14,7),(15,7) (no raising hit) and
deferred (16,7) 81,361,280, (13,8) 51,701,760, (14,8)
112,020,480, (15,8) 224,040,960, (16,8) 420,076,800;
(13,8) later executed whole (no hit), (16,7) completed by
crack48 c_0<0 + crack49 c_0>0 (both no hit), (14,8)
completed by crack51 c_0<0 + crack55 c_0>0 (both no hit),
(15,8) c_0<0 lane is crack56. This lane: (16,8) only,
monic u deg16, weight8, lower coeffs {-2,-1,0,1,2}, c_0!=0,
at least one |c_i|=2.
EXACT PARTITION (asserted in code): position sets
C(15,7)=6,435; assignments per position set 4^8-2^8=65,280;
full cell 6,435*65,280=420,076,800. By sign of c_0 (c_0!=0
always, exhaustive+disjoint): c_0<0 and c_0>0 halves of
32,640 assignments each (c_0=+-2: 4^7=16,384; c_0=+-1:
4^7-2^7=16,256), i.e. 210,038,400 + 210,038,400 =
420,076,800. By c_0 value (exhaustive+disjoint refinement):
c_0=-2: 6,435*16,384=105,431,040; c_0=-1:
6,435*16,256=104,607,360; c_0=+1: 104,607,360; c_0=+2:
105,431,040; sum 105,431,040+104,607,360+104,607,360+
105,431,040=420,076,800.
PRICE / SHRINK (stated): a full c_0-sign half (210,038,400)
does NOT fit timeout<=300 at observed rates: 300-position-set
benchmark of the c_0<0 half ran 537,543/s (projected half
390.7s), and a contended 200-position-set run ran 313,708/s
(projected 669.5s); float32 was only ~5% faster than int32
in the same bench and was rejected to keep crack36 int32
machinery verbatim. So EXECUTED here is ONE HALF OF THE
c_0<0 HALF fitting the cap: c_0=-2 piece, 105,431,040
(projected ~196s at benchmark rate). The other three pieces
c_0 in {-1,+1,+2} (314,645,760 total) are DEFERRED, named
in RESULT, NOT killed. Kill applies to c_0=-2 piece only.
Method: crack36 machinery imported verbatim (build_base,
screen_mats/ROOT_PRIMES, norm_screen, verify_hit; exact
Norm+square, separability, reconstruct_v_exact, own
u|v^2-f_19 asserted per hit; scoring vs base
D0+orbit+D14+crack20, base span 5/6 and c5+c6=0 asserted,
raising iff c5+c6=1; u+v+coords all hits). Only the sparse
enumerator is re-stated with the c_0=-2 assignment filter
(crack48/49/51/55/56 pattern).
Self-tests: partition counts/disjointness/exhaustiveness vs
full assignment array (sign halves and c_0-value pieces);
sparse vs brute random in-piece; known hits survive
screens; batch det vs exact norm; mutation norm 13573979;
tested count vs closed form.
Kill: no raising hit kills the c_0=-2 piece of (16,8) only;
proves nothing re c_0 in {-1,+1,+2} pieces, (15,8) c_0>0,
w>=9 deg>=13, |c|>=3, deg17..18. Hit still owes iso
discharge, independence, saturation, Coleman, delta_class.
delta_paid=0 closes=0 GRH whole.
Light numpy+exact; PARI only in reconstruct on passers.
No git/Lean/GHA. timeout<=300 python3 -u.
Result 2026-12-21 (EXIT:0, 219.5s): executed c_0=-2 piece
tested=105,431,040 root_survivors=10,718 norm_survivors=11
exact_norm_pass=0 hits=0 raising=0 ramified_square=0
ramified_other=0. No hit at all, so no u/v/coords to
report; C19 span 5/6->5/6. c_0 in {-1,+1,+2} pieces
(314,645,760) deferred, not killed. delta_paid=0 closes=0
grh=1.
RESULT crack60 C19_deg16_w8_abs2_present=1 piece=c0_eq_neg2
executed=[(16,8,c0_eq_neg2)]
deferred=[(16,8,c0_eq_neg1),(16,8,c0_eq_pos1),
(16,8,c0_eq_pos2)] half_c0_neg=210038400
half_c0_pos=210038400 halves_sum=420076800
full_cell=420076800 executed_count=105431040
deferred_count=314645760 piece_pm2=105431040
piece_pm1=104607360 pieces_sum=420076800 tested=105431040
root_survivors=10718 norm_survivors=11 exact_norm_pass=0
hits=0 raising_hits=0 ramified_square=0 ramified_other=0
t19_span=5/6->5/6 kill_executed_piece_as_producer=1
delta_paid=0 closes=0 grh=1
EXIT:0
Friction footer: crack36 has no argv cell/piece selector,
so crack60 imports crack36 machinery verbatim and re-states
only the sparse enumerator with the c_0=-2 filter
(crack36.py unedited, crack48/49/51/55/56 pattern); exact
partition asserted against the full assignment array (sign
halves 210,038,400+210,038,400=420,076,800; c_0-value
pieces 105,431,040+104,607,360+104,607,360+105,431,040=
420,076,800); a full c_0-sign half priced 390.7s at
537,543/s benchmark (669.5s contended) so does not fit
timeout<=300, hence executed piece is half of the c_0<0
half (c_0=-2, 105,431,040, ran 219.5s) and kill applies to
that piece only; c_0 in {-1,+1,+2} deferred not killed,
next lanes flip c_0 value; float32 only ~5% faster and
rejected; hit would owe iso/saturation/Coleman/delta_class.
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
PIECE = 'c0_eq_neg2'


def piece_assignments(w):
    """Assignments (vals in {-2,-1,1,2}^w, some |2|) with c_0=-2.

    Also asserts the exact sign-half and c_0-value partitions.
    """
    A = crack36.assignments(w)
    neg, pos = A[A[:, 0] < 0], A[A[:, 0] > 0]
    # exact sign partition: exhaustive + disjoint + equal halves
    assert len(neg) + len(pos) == len(A) == 4 ** w - 2 ** w
    assert len(neg) == len(pos) == (4 ** w - 2 ** w) // 2 == 32640
    assert (A[:, 0] != 0).all()
    # exact c_0-value refinement, closed forms per value
    by_val = {v: A[A[:, 0] == v] for v in (-2, -1, 1, 2)}
    assert len(by_val[-2]) == len(by_val[2]) == 4 ** (w - 1) == 16384
    assert len(by_val[-1]) == len(by_val[1]) == \
        4 ** (w - 1) - 2 ** (w - 1) == 16256
    assert sum(len(x) for x in by_val.values()) == len(A)
    assert len(by_val[-2]) + len(by_val[-1]) == len(neg)
    assert len(by_val[1]) + len(by_val[2]) == len(pos)
    return by_val[-2]


def sparse_survivors_piece(t, m, w, t0):
    """crack36.sparse_survivors with c_0=-2 assignment filter."""
    A8 = piece_assignments(w)
    A32 = A8.astype(np.int32)
    mats = [(p,) + crack36.screen_mats(t, m, p)
            for p in crack36.ROOT_PRIMES]
    combos = list(itertools.combinations(range(1, m), w - 1))
    assert len(combos) == comb(m - 1, w - 1)
    for ci, pos in enumerate(combos):
        idx = [0] + list(pos)
        cur, keep_idx = A32, np.arange(len(A32))
        for p, powm, dpowm in mats:
            if len(cur) == 0:
                break
            val = (cur @ powm[idx] + powm[m]) % p
            has = (val == 0).any(axis=1)
            if not has.any():
                continue
            der = (cur[has] @ dpowm[idx] + dpowm[m]) % p
            mult = ((val[has] == 0) & (der == 0)).any(axis=1)
            drop = np.zeros(len(cur), dtype=bool)
            drop[np.nonzero(has)[0][~mult]] = True
            cur, keep_idx = cur[~drop], keep_idx[~drop]
        rows = np.zeros((len(keep_idx), m), dtype=np.int8)
        if len(keep_idx):
            rows[:, idx] = A8[keep_idx]
        if (ci + 1) % 500 == 0:
            print(f'  progress pos_sets={ci + 1}/{len(combos)} '
                  f'elapsed={time.time() - t0:.1f}s', flush=True)
        yield len(A32), rows


def main():
    t0 = time.time()
    rng = np.random.default_rng(20261221)
    assert len(sys.argv) == 1, sys.argv
    t, m, w = T, M, W
    full = crack36.box_count(m, w)
    n_pos = comb(m - 1, w - 1)
    n_assign = 4 ** w - 2 ** w
    half = n_pos * (n_assign // 2)
    piece = n_pos * 4 ** (w - 1)
    piece_pm1 = n_pos * (4 ** (w - 1) - 2 ** (w - 1))
    assert (n_pos, n_assign, full) == (6435, 65280, 420076800)
    assert half == 210038400 and half + half == full
    assert piece == 105431040 and piece_pm1 == 104607360
    assert piece + piece_pm1 == half
    assert 2 * piece + 2 * piece_pm1 == full
    deferred = full - piece
    assert deferred == 314645760
    print(f'price C19 cell=(16,8) full={full} partition=c0_sign '
          f'pos_sets={n_pos} assignments={n_assign} '
          f'half_c0_neg={half} half_c0_pos={half} '
          f'halves_sum={half}+{half}={half + half} '
          f'refinement_c0_value neg2={piece} neg1={piece_pm1} '
          f'pos1={piece_pm1} pos2={piece} '
          f'pieces_sum={2 * piece + 2 * piece_pm1} '
          f'executed={PIECE} only (half of c0_neg half; full '
          f'half priced >300s) deferred_count={deferred} '
          f'deferred=[(16,8,c0_eq_neg1),(16,8,c0_eq_pos1),'
          f'(16,8,c0_eq_pos2)]', flush=True)
    cfg = crack36.SLICES[t]
    sl, base_local, base_kernel = crack36.build_base(t)

    # self-tests
    A8 = piece_assignments(w)
    assert len(A8) == 16384 and (A8[:, 0] == -2).all()
    for u, v, coords in cfg['calib']:
        if v is not None:
            assert crack36.verify_hit(t, u, v), (t, u)
        row = np.array([u[:-1]], dtype=np.int8)
        assert len(crack36.root_screen_rows(t, len(u) - 1, row)) == 1
        assert len(crack36.norm_screen(t, row)) == 1, (t, u)
    for _ in range(30):
        pos = sorted(rng.choice(np.arange(1, m), size=w - 1,
                                replace=False))
        row = np.zeros(m, dtype=np.int8)
        row[[0] + list(pos)] = A8[rng.integers(len(A8))]
        assert row[0] == -2
        expect = 1 if crack36.brute_pass(t, row,
                                         crack36.ROOT_PRIMES) else 0
        assert len(crack36.root_screen_rows(t, m, row[None, :])) == expect
    rows = np.zeros((25, m), dtype=np.int8)
    for i in range(25):
        pos = sorted(rng.choice(np.arange(1, m), size=w - 1,
                                replace=False))
        rows[i, [0] + list(pos)] = A8[rng.integers(len(A8))]
    for p in (101, 103):
        got = crack19.batch_norm_mod_p(t, rows.astype(np.int64), p)
        for row, g in zip(rows, got):
            u = list(map(int, row)) + [1]
            exact = norm_in_algebra(
                remainder_mod_monic(t, u), u) % p
            assert int(g) == exact, (t, m, p, u, g, exact)
    u11 = [1] * 11
    w_mut = remainder_mod_monic(19, u11)
    w_mut[1] += 2
    assert norm_in_algebra(w_mut, u11) == 13573979
    assert is_square_int(13573979) is None
    print('self_test partition_exact_halves_and_pieces=1 '
          'known_hits_survive=1 sparse_eq_brute=1 '
          'batch_det_vs_exact_norm=1 '
          f'mutation_norm13573979=1 elapsed={time.time() - t0:.1f}s',
          flush=True)

    seen, surv = 0, []
    for tested, r in sparse_survivors_piece(t, m, w, t0):
        seen += tested
        if len(r):
            surv.append(r)
    assert seen == piece, (seen, piece)
    coeffs = (np.concatenate(surv) if surv
              else np.empty((0, m), dtype=np.int8))
    assert (coeffs[:, 0] == -2).all() if len(coeffs) else True
    root_len = len(coeffs)
    print(f'  root_screen tested={seen} root_survivors={root_len} '
          f'elapsed={time.time() - t0:.1f}s', flush=True)
    coeffs = crack36.norm_screen(t, coeffs)
    print(f'  norm_screen norm_survivors={len(coeffs)} '
          f'elapsed={time.time() - t0:.1f}s', flush=True)

    hits, raising, ramified = [], [], []
    ramified_square = 0
    norm_pass = 0
    for row in coeffs:
        u = list(map(int, row)) + [1]
        assert u[0] == -2
        wpoly = remainder_mod_monic(t, u)
        if all(x == 0 for x in wpoly):
            ramified.append((t, u))
            continue
        nrm = norm_in_algebra(wpoly, u)
        if nrm == 0:
            ramified.append((t, u))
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
                    (t, u, kernel)
                ramified_square += 1
            else:
                ramified.append((t, u))
            continue
        for v in crack19.reconstruct_v_exact(t, u, wpoly):
            assert crack36.verify_hit(t, u, v), (t, u, v)
            local, kernel = sl.coords_of_beta(
                sl.beta_of_u([Fraction(c) for c in u]))
            new_span = oc.f2_rank(base_local + [local])
            g = None if kernel is None else cfg['gap'](kernel)
            if kernel is not None:
                assert (g == 1) == (new_span == cfg['ker']), \
                    (t, u, kernel, new_span)
            hit = (t, u, v, kernel, g, new_span)
            hits.append(hit)
            if g == 1:
                raising.append(hit)
            print(f'    hit t={t} m={m} w={w} piece={PIECE} u={u} '
                  f'v={v} kernel_coords={kernel} '
                  f'{cfg["gap_name"]}={g} '
                  f'new_span={new_span}/{cfg["ker"]}', flush=True)
    for tt, uu in ramified:
        print(f'    ramified_other t={tt} u={uu}', flush=True)

    combined = oc.f2_rank(base_kernel + [h[3] for h in hits
                                         if h[3] is not None])
    print(f'RESULT crack60 C19_deg16_w8_abs2_present=1 '
          f'piece={PIECE} '
          f'executed=[(16,8,c0_eq_neg2)] '
          f'deferred=[(16,8,c0_eq_neg1),(16,8,c0_eq_pos1),'
          f'(16,8,c0_eq_pos2)] '
          f'half_c0_neg={half} half_c0_pos={half} '
          f'halves_sum={half + half} full_cell={full} '
          f'executed_count={piece} deferred_count={deferred} '
          f'piece_pm2={piece} piece_pm1={piece_pm1} '
          f'pieces_sum={2 * piece + 2 * piece_pm1} '
          f'tested={seen} root_survivors={root_len} '
          f'norm_survivors={len(coeffs)} exact_norm_pass={norm_pass} '
          f'hits={len(hits)} raising_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f't19_span={cfg["span"]}/{cfg["ker"]}->{combined}/'
          f'{cfg["ker"]} '
          f'kill_executed_piece_as_producer='
          f'{1 if not raising else 0} '
          f'delta_paid=0 closes=0 grh=1', flush=True)
    print('Friction footer: crack36 has no argv cell/piece '
          'selector, so crack60 imports crack36 machinery '
          'verbatim and re-states only the sparse enumerator '
          'with the c_0=-2 filter (crack36.py unedited, '
          'crack48/49/51/55/56 pattern); exact partition '
          'asserted against the full assignment array '
          '(sign halves 32,640+32,640=65,280 per position '
          'set, 210,038,400+210,038,400=420,076,800; '
          'c_0-value pieces 105,431,040+104,607,360+'
          '104,607,360+105,431,040=420,076,800); a full '
          'c_0-sign half priced 390.7s at 537,543/s benchmark '
          '(669.5s contended) so does not fit timeout<=300, '
          'hence executed piece is half of the c_0<0 half '
          '(c_0=-2, 105,431,040) and kill applies to that '
          'piece only; c_0 in {-1,+1,+2} pieces deferred '
          'not killed, next lanes flip c_0 value to complete '
          '(16,8); float32 screen only ~5% faster and '
          'rejected; a hit would still owe iso discharge '
          '(isoUsed=1), independence, saturation, Coleman, '
          'delta_class.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
