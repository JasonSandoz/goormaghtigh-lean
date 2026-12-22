"""Moonshot crack90: C19 deg13 w7 coeffs -3..3, |3| present,
execute c0=+1 subcell (39,325,440) -- LAST subcell of cell.

Filename check 2026-12-21: crack90.py did not exist.
Context: H2 open, C19 span 5/6 gap-1, missing c5+c6=1
(indices 4,5, isoUsed=1, GRH whole). Cell monic u deg13,
w=7 nonzero lower coeffs, c0!=0, coeffs -3..3, some |ci|=3:
supports C(12,6)=924, assignments/support 6^7-4^7=263,552,
cell=243,522,048. Exact c0 partition (disjoint/exhaustive):
 c0=+3: 43,110,144 DONE crack71 NO HIT
 c0=-3: 43,110,144 DONE crack77 NO HIT
 c0=+2: 39,325,440 DONE crack80 NO HIT (per crack86/88)
 c0=-2: 39,325,440 DONE crack86 (per brief: last subcell
   is c0=+1; crack86 file itself carries no in-file Result
   line at check time -- flagged, not re-verified here)
 c0=-1: 39,325,440 DONE crack88 NO HIT (EXIT:0, 152.9s,
   root_survivors=4,046 norm_survivors=4 exact_norm_pass=0)
   prior_done=204,196,608
 c0=+1: 39,325,440 EXECUTED here (924*(6^6-4^6);
   c0 does not supply |3|, so |3| needed among other 6,
   filtered assignment rows 6^6-4^6=42,560)
 deferred_after=0. Sum checks asserted in code.
Disjoint from crack71/77/80/86/88 by c0; -2..2 boxes by |3|.

Method (crack33 machinery imported unedited, as crack88):
assignments(7) filtered c0=+1 (42,560 rows) -> simple-bad-root
screen primes 5..101, norm-QR 101..149, exact Norm+square,
separability, crack19.reconstruct_v_exact, verify_hit asserts
u|v^2-f19 per hit, scoring vs C19 base (raising iff c5+c6=1);
every hit printed u+v+kernel_coords, ramified classified.
Self-tests: partition vs closed forms/assignment matrix,
filtered count 42,560 and |3| presence, sparse vs brute,
known hits survive screens, tested asserted =39,325,440.
Sized vs crack88 same-size subcell 152.9s: fits timeout<=300.
Kill: no raising hit kills exactly c0=+1 subcell, completing
the whole (13,7) |3|-present cell as producer of missing
generator (modulo crack86 in-file RESULT caveat above).
Raising hit owes iso discharge, saturation, Coleman,
delta_class. delta_paid=0 closes=0 either way.
Light: timeout<=300 python3 -u. No git/Lean/GHA.
Result 2026-12-21 (EXIT:0, 163.1s): NO HIT AT ALL in
c0=+1 subcell -- span 5/6->5/6, c5+c6=1 missing, kill met
for this subcell; deferred_after=0 completes (13,7) |3|
cell modulo crack86 caveat above. tested=39,325,440
root_survivors=3,992 norm_survivors=4 exact_norm_pass=0
hits=0 raising=0 ramified=0 (no u/v/coords).
delta_paid=0 closes=0 grh=1.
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
import crack33 as c33                        # noqa: E402
from mumford_gap import (remainder_mod_monic,  # noqa: E402
                         norm_in_algebra, is_square_int)

M, W, C0 = 13, 7, 1
CELL = c33.box_count(M, W)
SUPPORTS = list(itertools.combinations(range(1, M), W - 1))
PARTITION = {c: len(SUPPORTS) * (6 ** 6 if abs(c) == 3
                                 else 6 ** 6 - 4 ** 6)
             for c in (-3, -2, -1, 1, 2, 3)}
PRIOR_DONE = 204196608  # +3,-3,+2,-2,-1 done; see docstring
DEFERRED = CELL - PRIOR_DONE - PARTITION[C0]
DEFERRED_C0 = []  # c0=+1 is last subcell


def subcell_survivors():
    """Yield (tested, dense int8 survivors) per support,
    assignments restricted c0=+1 (crack33 sparse logic).
    assignments(W) already enforces some |c_i|=3; c0=+1
    does not supply it, so filter gives 6^6-4^6 rows."""
    A7 = c33.assignments(W)
    A7 = A7[A7[:, 0] == C0]
    assert len(A7) == 6 ** 6 - 4 ** 6 == 42560
    assert (A7[:, 0] == C0).all()
    assert (np.abs(A7) == 3).any(axis=1).all()
    A32 = A7.astype(np.int32)
    mats = [(p,) + c33.screen_mats(19, M, p)
            for p in c33.ROOT_PRIMES]
    for pos in SUPPORTS:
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
            rows[:, idx] = A7[keep_idx]
        yield len(A32), rows


def main():
    t0 = time.time()
    rng = np.random.default_rng(20261221)
    assert CELL == 243522048 == comb(12, 6) * (6 ** 7 - 4 ** 7)
    assert len(SUPPORTS) == 924
    assert PARTITION == {-3: 43110144, -2: 39325440,
                         -1: 39325440, 1: 39325440,
                         2: 39325440, 3: 43110144}, PARTITION
    assert sum(PARTITION.values()) == CELL
    assert DEFERRED == 0
    assert sum(PARTITION[c] for c in DEFERRED_C0) == DEFERRED
    A7 = c33.assignments(W)
    for c, cnt in PARTITION.items():
        assert int((A7[:, 0] == c).sum()) * len(SUPPORTS) == cnt
    print(f'price cell_13_7_abs3={CELL} '
          f'partition_by_c0={PARTITION} '
          f'executing c0=+1 count={PARTITION[C0]} '
          f'prior_done={PRIOR_DONE} '
          f'deferred_after_this={DEFERRED} '
          f'deferred_subcells_c0={DEFERRED_C0}', flush=True)

    sl, base_local, base_kernel = c33.build_base(19)
    cfg = c33.SLICES[19]

    for u, v, coords in cfg['calib']:
        if v is not None:
            assert c33.verify_hit(19, u, v), u
        row = np.array([u[:-1]], dtype=np.int8)
        assert len(c33.root_screen_rows(19, len(u) - 1, row)) == 1, u
        assert len(c33.norm_screen(19, row)) == 1, u
    sub = A7[A7[:, 0] == C0]
    assert len(sub) == 42560
    for _ in range(20):
        pos = sorted(rng.choice(np.arange(1, M), size=W - 1,
                                replace=False))
        row = np.zeros(M, dtype=np.int8)
        row[[0] + list(pos)] = sub[rng.integers(len(sub))]
        expect = 1 if c33.brute_pass(19, row, c33.ROOT_PRIMES) else 0
        assert len(c33.root_screen_rows(19, M, row[None, :])) == expect
    print(f'self_test partition_exact=1 known_hits_survive=1 '
          f'sparse_eq_brute=1 elapsed={time.time() - t0:.1f}s',
          flush=True)

    seen, surv = 0, []
    for i, (tested, rows) in enumerate(subcell_survivors()):
        seen += tested
        if len(rows):
            surv.append(rows)
        if (i + 1) % 100 == 0 or i + 1 == len(SUPPORTS):
            el = time.time() - t0
            print(f'  progress supports={i + 1}/{len(SUPPORTS)} '
                  f'tested={seen} root_survivors_so_far='
                  f'{sum(len(r) for r in surv)} elapsed={el:.1f}s '
                  f'rate={seen / max(el, 1e-9):.0f}/s', flush=True)
    assert seen == PARTITION[C0] == 39325440, seen
    coeffs = (np.concatenate(surv) if surv
              else np.empty((0, M), dtype=np.int8))
    assert (coeffs[:, 0] == C0).all()
    root_len = len(coeffs)
    coeffs = c33.norm_screen(19, coeffs)

    hits, raising, ramified = [], [], []
    ramified_square = norm_pass = 0
    for row in coeffs:
        u = list(map(int, row)) + [1]
        assert u[0] == C0 and sum(1 for c in u[:-1] if c) == W
        assert any(abs(c) == 3 for c in u[:-1])
        wpoly = remainder_mod_monic(19, u)
        if all(x == 0 for x in wpoly):
            ramified.append(u)
            continue
        nrm = norm_in_algebra(wpoly, u)
        if nrm == 0:
            ramified.append(u)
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
        for v in crack19.reconstruct_v_exact(19, u, wpoly):
            assert c33.verify_hit(19, u, v), (u, v)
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
            print(f'    hit u={u} v={v} kernel_coords={kernel} '
                  f'{cfg["gap_name"]}={g} '
                  f'new_span={new_span}/{cfg["ker"]}', flush=True)

    combined = oc.f2_rank(
        base_kernel + [h[2] for h in hits if h[2] is not None])
    for u, v, kernel, g, new_span in hits:
        print(f'HIT u={u} v={v} kernel_coords={kernel} '
              f'{cfg["gap_name"]}={g} new_span={new_span}/{cfg["ker"]}')
    for u in ramified:
        print(f'RAMIFIED_OTHER u={u}')
    print(f'RESULT crack90 c19_deg13_w7_abs3_present_'
          f'subcell_c0_eq_plus1=1 cell={CELL} '
          f'partition_by_c0={PARTITION} '
          f'executed_count={seen} prior_done={PRIOR_DONE} '
          f'deferred_count={DEFERRED} '
          f'deferred_subcells_c0={DEFERRED_C0} '
          f'tested={seen} root_survivors={root_len} '
          f'norm_survivors={len(coeffs)} '
          f'exact_norm_pass={norm_pass} hits={len(hits)} '
          f'raising_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f't19_span={cfg["span"]}/{cfg["ker"]}->{combined}/{cfg["ker"]} '
          f'kill_subcell_c0_plus1_as_producer='
          f'{1 if not raising else 0} delta_paid=0 closes=0 grh=1',
          flush=True)
    print('Friction footer: crack88 template, C0 -1->+1 only; '
          'filtered rows 6^6-4^6=42,560 since c0=+1 does not '
          'supply |3| -- asserted vs assignment matrix + |3| '
          'presence; prior_done=204,196,608 (+3 crack71, -3 '
          'crack77, +2 crack80, -2 crack86, -1 crack88); '
          'caveat crack86 file has no in-file Result line, '
          'its NO HIT rests on brief (last subcell), not '
          're-verified here; deferred_after=0 so no-raising '
          'completes (13,7) |3| cell modulo that caveat. '
          'Docstring rewritten, stale-number grep clean '
          'pre-run. Raising hit still iso-gated (isoUsed=1)'
          '+saturation/Coleman/delta_class.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
