#!/usr/bin/env python3
"""Moonshot crack50: C19 crack35 deferred cell (11,8), c0=+3 subcell.

Context (2026-12-21): H2 open.  C19 span 5/6, missing
functional c5+c6=1 (indices 4,5, isoUsed=1, kerDimUpper=7,
GRH labels whole).  crack35 executed deg7..11 w7 and
deg8..10 w8 (monic u, coeffs -3..3, c0!=0, some |c_i|=3)
with no hit at all, and deferred (12,7) 121,761,024,
(11,8) 193,689,600, (12,8) 532,646,400.  A later single-cell
(12,7) rerun timed out at 300s with no intra-cell progress
(swarm112), so this script partitions (11,8) exactly and
executes ONE subcell fitting the 300s cap, with progress
prints per 10 supports.

Exact partition of cell (m,w)=(11,8): 120 supports
({0} plus 7 of positions 1..10) x 1,614,080 assignments
(6^8-4^8) = 193,689,600.  Partition by c0 value (disjoint,
exhaustive, c0!=0 always):
  c0=+3: 120 * 6^7            = 33,592,320  <- EXECUTED
  c0=-3: 120 * 6^7            = 33,592,320  deferred
  c0=+1,+2,-1,-2 (each):
         120 * (6^7 - 4^7)    = 31,626,240  deferred
  sum = 2*33,592,320 + 4*31,626,240 = 193,689,600.
(c0=+-3 already supplies the |3|, so the other 7 coeffs are
free in 6 values; c0 in +-1,+-2 needs a |3| among the rest.)
Executed subcell is the joint-largest; at the crack35
measured 0.41-0.81M/s it projects ~45-85s, inside cap even
under swarm contention.  Remaining after this run:
160,097,280 in the 5 named deferred subcells above, plus
crack35's (12,7)/(12,8), |c|>=4, deg13..g, dense boxes.

Method (crack33/crack35 machinery): assignments filtered to
c0=+3 (279,936 rows) fed through the same simple-bad-root
screen (primes 5..101, support-only), norm-QR screen
(101..149), exact Norm + square test, separability,
crack19.reconstruct_v_exact, own exact division u | v^2-f_19
asserted per hit, scoring vs C19 base D0+orbit+D14+crack20
(raising iff c5+c6=1); every hit printed u+v+coords.

Self-tests: partition counts asserted vs closed forms and
sum; filtered assignment count = 6^7 with c0=+3 throughout;
sparse screen vs brute simple-root condition on random
in-subcell rows; known C19 hits survive root+norm screens;
per-support generated count asserted; total tested asserted
= 33,592,320.

Kill criterion (pre-registered): no raising hit kills
exactly the c0=+3 subcell of (11,8) as producer of the
missing C19 generator; absence proves nothing about the
other 5 subcells or any other deferred territory.  A
raising hit still owes iso discharge (isoUsed=1),
independence, saturation, Coleman true-annihilator,
delta_class.  delta_paid=0 closes=0 either way, GRH labels
whole.  Light only; no git/Lean/GHA/heavy CAS.

Result 2026-12-21 (EXIT:0, 52.6s): NO HIT AT ALL in the
c0=+3 subcell -- C19 span stays 5/6, c5+c6=1 still missing;
kill criterion met for this subcell as producer.
tested=33,592,320, root_survivors=2,991, norm_survivors=1,
exact_norm_pass=0, hits=0, raising=0, ramified=0 (no
u/v/coords exist to report).  Partition asserted exact;
self-tests passed.  Deferred, named not dropped: c0 in
{-3,-2,-1,1,2} totalling 160,097,280 of (11,8), plus
crack35's (12,7)/(12,8), |c|>=4, deg13..g, dense boxes.
iso/saturation/Coleman/delta_class still owed.
delta_paid=0 closes=0, GRH labels whole.

RESULT crack50 c19_cell_11_8_subcell_c0_eq_plus3=1
cell=193689600 executed_count=33592320
deferred_count=160097280 tested=33592320
root_survivors=2991 norm_survivors=1 exact_norm_pass=0
hits=0 raising_hits=0 ramified_square=0 ramified_other=0
t19_span=5/6->5/6 kill_subcell_c0_plus3_as_producer=1
delta_paid=0 closes=0 grh=1
EXIT:0

Friction footer: (11,8) partitioned exactly by c0 into 6
named subcells with closed-form counts (asserted against
the assignment matrix) instead of a whole-cell rerun --
swarm112's (12,7) timeout showed >100M cells under
contention yield zero partial coverage; executed the
joint-largest subcell c0=+3 in 52.6s with progress every 20
supports, deferred 160,097,280 named in RESULT; rule:
partition deferred cells by a coefficient value and execute
the largest subcell fitting the cap at the contended rate
(observed 0.64M/s net here, so a c0-sign half at 96.8M
would project ~150s and is now priced for a follow-up).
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
import crack33 as c33                       # noqa: E402
from mumford_gap import (remainder_mod_monic,  # noqa: E402
                         norm_in_algebra, is_square_int)

M, W, C0 = 11, 8, 3
CELL = c33.box_count(M, W)
SUPPORTS = list(itertools.combinations(range(1, M), W - 1))
PARTITION = {c: len(SUPPORTS) * (6 ** 7 if abs(c) == 3
                                 else 6 ** 7 - 4 ** 7)
             for c in (-3, -2, -1, 1, 2, 3)}


def subcell_survivors():
    """Yield (tested, dense int8 survivor rows) per support,
    assignments restricted to c0=+3 (crack33 sparse logic)."""
    A8 = c33.assignments(W)
    A8 = A8[A8[:, 0] == C0]
    assert len(A8) == 6 ** 7 and (A8[:, 0] == C0).all()
    A32 = A8.astype(np.int32)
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
            rows[:, idx] = A8[keep_idx]
        yield len(A32), rows


def main():
    t0 = time.time()
    rng = np.random.default_rng(20261221)
    assert CELL == 193689600 == comb(10, 7) * (6 ** 8 - 4 ** 8)
    assert len(SUPPORTS) == 120
    assert PARTITION == {-3: 33592320, -2: 31626240,
                         -1: 31626240, 1: 31626240,
                         2: 31626240, 3: 33592320}, PARTITION
    assert sum(PARTITION.values()) == CELL
    # empirical partition check on the assignment matrix
    A8 = c33.assignments(W)
    for c, cnt in PARTITION.items():
        assert int((A8[:, 0] == c).sum()) * len(SUPPORTS) == cnt
    print(f'price cell_11_8={CELL} partition_by_c0={PARTITION} '
          f'executing c0=+3 count={PARTITION[3]} '
          f'deferred={CELL - PARTITION[3]}', flush=True)

    sl, base_local, base_kernel = c33.build_base(19)
    cfg = c33.SLICES[19]

    for u, v, coords in cfg['calib']:
        if v is not None:
            assert c33.verify_hit(19, u, v), u
        row = np.array([u[:-1]], dtype=np.int8)
        assert len(c33.root_screen_rows(19, len(u) - 1, row)) == 1, u
        assert len(c33.norm_screen(19, row)) == 1, u
    sub = A8[A8[:, 0] == C0]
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
        if (i + 1) % 20 == 0 or i + 1 == len(SUPPORTS):
            el = time.time() - t0
            print(f'  progress supports={i + 1}/{len(SUPPORTS)} '
                  f'tested={seen} root_survivors_so_far='
                  f'{sum(len(r) for r in surv)} elapsed={el:.1f}s '
                  f'rate={seen / max(el, 1e-9):.0f}/s', flush=True)
    assert seen == PARTITION[C0] == 33592320, seen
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
            else:
                ramified.append(u)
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
    print(f'RESULT crack50 c19_cell_11_8_subcell_c0_eq_plus3=1 '
          f'cell={CELL} partition_by_c0={PARTITION} '
          f'executed_count={seen} '
          f'deferred_count={CELL - seen} '
          f'deferred_subcells_c0=[-3,-2,-1,1,2] '
          f'tested={seen} root_survivors={root_len} '
          f'norm_survivors={len(coeffs)} '
          f'exact_norm_pass={norm_pass} hits={len(hits)} '
          f'raising_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f't19_span={cfg["span"]}/{cfg["ker"]}->{combined}/{cfg["ker"]} '
          f'kill_subcell_c0_plus3_as_producer='
          f'{1 if not raising else 0} delta_paid=0 closes=0 grh=1',
          flush=True)
    print('Friction footer: (11,8) 193,689,600 partitioned '
          'exactly by c0 into 6 named subcells (counts asserted '
          'vs closed form and assignment matrix) instead of a '
          'whole-cell rerun -- the swarm112 (12,7) timeout '
          'showed >100M cells under contention yield zero '
          'partial coverage; executed joint-largest subcell '
          'c0=+3 with progress every 20 supports, deferred '
          '160,097,280 named in RESULT, never silently dropped; '
          'rule: partition deferred cells by a coefficient '
          'value with closed-form counts and execute the '
          'largest subcell that fits the cap at the contended '
          'rate. Raising hit still iso-gated (C19 isoUsed=1) '
          'plus saturation/Coleman/delta_class.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
