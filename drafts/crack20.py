#!/usr/bin/env python3
"""Moonshot crack20: sparse Mumford u of degree up to genus at t17/t18/C19.

Context (repo state, 2026-12-21): H2 open, ~83/57% judgement.
Cyclotomic orbit divisors (crack4/crack13-16, orbit_coords.py) raised
the known span in the computed (GRH-conditional-ambient) 2-Selmer
kernel to

    t17 span 3/5    t18 span 9/11    C19 span 4/6 (incl. D14)

gap exactly 2 at each hard slice.  mumford_gap.py searched v-first
factor spaces and dense boxes deg<=4; crack18 small-v factorisation;
crack19 ternary u (coeffs in {-1,0,1}) of degree 5..12 exhaustive.
Not searched: sparse u of degree 13..g (g=t-1=16/17/18), and sparse
u with coefficient magnitude >1 at any degree >=5.  Orbit u are
sparse-looking (Phi_9 = y^6+y^3+1, D14's Phi_14 has 7 terms) and
t9's extra generator D1 had degree 8; moonshot: the remaining gap-2
generators are sparse Mumford u of degree up to g, which would fill
the span, make enlarged-Gamma cond2 vacuous at the hard slices (as
orbit_cond2.py found at C13/t15), and leave only delta_class
(Poitou/R6) plus Coleman true-annihilator on those rows.

Search space, exact, monic u, c_0 != 0 (c_0=0 is a D0 component,
already counted), m = deg u:
  A trinomial:    u = y^m + a y^k + b, 5<=m<=g, 1<=k<m,
                  a,b in [-8,8]\\{0}
  B quadrinomial: u = y^m + a y^k + b y^l + c, 5<=m<=g, 1<=l<k<m,
                  a,b,c in [-3,3]\\{0}
  C sparse ternary: m in 13..g, exactly 4 nonzero lower coeffs
                  (incl. c_0), each in {-1,1}
Deduped per (t,m) across A/B/C.  Necessary condition: w = f_t mod u
is a square in Q[y]/(u), hence Norm(w) is a nonnegative rational
square, hence Norm(w) mod p is a quadratic residue or 0 for every
prime p.  Screen: crack19 batch determinant of multiplication-by-w
over F_p (numpy, chunked) for 10 primes 101..149; survivors get
exact Norm(w) and square test; exact passers get v reconstructed
componentwise over the Q-factorisation of u (crack19
reconstruct_v_exact: PARI nfeltissquare + nfbasistoalg, CRT),
verified by exact division u | v^2 - f_t, then scored by
local/kernel span against the orbit (+D14 at C19) base recomputed
via mumford_gap.Slice / orbit_coords machinery.

Calibration: t18 u=Phi_9=y^6+y^3+1 (space A) must be recovered as a
hit, non-raising.  Self-test: batch norm vs exact norm on random
sparse u; mutation f_17+2y at u=Phi_11 exact norm 683 nonsquare
(crack19 regression).  Kill criterion: no span-raising hit at any
target => sparse-u (this space) does not fill the gap; span claims
state the exact space searched, never exhaustion in general.
Ceiling: coords in GRH-conditional computed kernel; independence in
J(Q)(x)Q, saturation, cond2, Coleman logs, delta_class all owed
even on a hit.  No git/heavy/Lean.

Result 2026-12-21 (EXIT:0, 80.5s): HIT at C19 -- u=y^7-y^6-1
(irreducible), v=-29-24y-18y^2-14y^3-10y^4-8y^5-34y^6, exact
u | v^2-f_19, kernel coords [1,1,1,1,1,1], span 4->5 of kerDim 6
(gap 2->1), sigma rank enlarged 5.  t17/t18: no raising hit
(t18 calibration Phi_9 recovered, 5 hits all in span).
Friction: u is ternary degree 7, inside crack19's stated space --
sparse/ternary searches must cross-check hits against sibling
search spaces before quoting novelty; exact division + coords are
the hit certificate, not the search label.
"""
import itertools
import os
import sys
import time
from fractions import Fraction

import numpy as np

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
sys.path.insert(0, os.path.join(REPO, 'drafts'))

import orbit_coords as oc                    # noqa: E402
import crack19                               # noqa: E402
from mumford_gap import (Slice, remainder_mod_monic,  # noqa: E402
                         norm_in_algebra, is_square_int)

TARGETS = [17, 18, 19]
SCREEN_PRIMES = crack19.SCREEN_PRIMES
EXPECTED_SPAN = crack19.EXPECTED_SPAN
EXPECTED_KER = crack19.EXPECTED_KER
D14_U = crack19.D14_U


def sparse_coeffs(m, g):
    """Deduped lower-coeff tuples (c_0..c_{m-1}) for spaces A/B/C."""
    seen = set()
    # A trinomial
    for k in range(1, m):
        for a in range(-8, 9):
            if a == 0:
                continue
            for b in range(-8, 9):
                if b == 0:
                    continue
                row = [0] * m
                row[0] = b
                row[k] = a
                seen.add(tuple(row))
    # B quadrinomial
    vals = [v for v in range(-3, 4) if v != 0]
    for l, k in itertools.combinations(range(1, m), 2):
        for a in vals:
            for b in vals:
                for c in vals:
                    row = [0] * m
                    row[0] = c
                    row[l] = b
                    row[k] = a
                    seen.add(tuple(row))
    # C sparse ternary, exactly 4 nonzero lower coeffs, m>=13
    if m >= 13:
        for pos in itertools.combinations(range(1, m), 3):
            for signs in itertools.product((-1, 1), repeat=4):
                row = [0] * m
                row[0] = signs[0]
                for p, s in zip(pos, signs[1:]):
                    row[p] = s
                seen.add(tuple(row))
    return np.array(sorted(seen), dtype=np.int64)


def screen(t, coeffs):
    """Rows passing Norm(w) QR screen at all SCREEN_PRIMES."""
    for p in SCREEN_PRIMES:
        keep = np.zeros(len(coeffs), dtype=bool)
        chunk = 16384
        for s in range(0, len(coeffs), chunk):
            part = coeffs[s:s + chunk]
            keep[s:s + chunk] = crack19.qr_mask(
                crack19.batch_norm_mod_p(t, part, p), p)
        coeffs = coeffs[keep]
        if len(coeffs) == 0:
            break
    return [list(map(int, row)) + [1] for row in coeffs]


def main():
    t_start = time.time()
    rng = np.random.default_rng(20261221)
    # self-test: batch determinant vs exact norm mod p, sparse rows
    for m in (6, 13, 18):
        coeffs = sparse_coeffs(m, 18)
        pick = coeffs[rng.choice(len(coeffs), 25, replace=False)]
        for p in (101, 103):
            got = crack19.batch_norm_mod_p(17, pick, p)
            for row, gg in zip(pick, got):
                u = list(map(int, row)) + [1]
                exact = norm_in_algebra(remainder_mod_monic(17, u), u) % p
                assert int(gg) == exact, (m, p, u, gg, exact)
    # mutation control (crack19 regression)
    u11 = [1] * 11
    w_mut = remainder_mod_monic(17, u11)
    w_mut[1] += 2
    assert norm_in_algebra(w_mut, u11) == 683
    assert is_square_int(683) is None
    print('self_test batch_det_vs_exact_norm_sparse=1 '
          'mutation_f_plus_2y_norm683=1 '
          f'primes={SCREEN_PRIMES}')

    summary = {}
    for t in TARGETS:
        g = t - 1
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
        print(f't={t} g={g} kerDim={sl.ker_dim} base_span={span} '
              f'gap={sl.ker_dim - span} isoUsed={sl.export.get("isoUsed")}')

        hits, raising, ramified = [], [], []
        tot_tested = tot_screen = tot_norm_pass = 0
        for m in range(5, g + 1):
            coeffs = sparse_coeffs(m, g)
            tested = len(coeffs)
            survivors = screen(t, coeffs)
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
                from sympy import Poly, symbols, gcd as poly_gcd
                y = symbols('y')
                up = Poly(sum(c * y ** i for i, c in enumerate(u)), y)
                if poly_gcd(up, up.diff()).degree() > 0:
                    ramified.append(u)
                    continue
                for v in crack19.reconstruct_v_exact(t, u, w):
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
                  f'{len(survivors)} hits={m_hits} '
                  f'elapsed={time.time() - t_start:.1f}s')
        # calibration: Phi_9 at t18 recovered, non-raising
        if t == 18:
            phi9 = [1, 0, 0, 1, 0, 0, 1]
            assert any(h[0] == phi9 for h in hits), 'Phi_9 not recovered'
            assert all(h[2] == span for h in hits if h[0] == phi9)
            print('  calibration Phi_9 recovered non-raising=1')
        combined_local = oc.f2_rank(base_local + [h[4] for h in hits])
        combined_kernel = oc.f2_rank(
            base_kernel + [h[5] for h in hits if h[5] is not None])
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
                          combined_kernel=combined_kernel,
                          sigma_rank=sigma_rank)

    total_raising = sum(s['raising'] for s in summary.values())
    print('RESULT crack20 '
          + ' '.join(f"t{t}:span{summary[t]['span']}/ker{summary[t]['ker']}"
                     f"/tested{summary[t]['tested']}"
                     f"/hits{summary[t]['hits']}"
                     f"/raising{summary[t]['raising']}"
                     f"/combined{summary[t]['combined_local']}"
                     f"/sigma_rank{summary[t]['sigma_rank']}"
                     for t in TARGETS)
          + f' total_raising={total_raising}'
          + f' kill_as_closure={1 if total_raising == 0 else 0}'
          + ' delta_paid=0 closes=0 grh=1')
    print(f'EXIT:0 elapsed={time.time() - t_start:.1f}s')


if __name__ == '__main__':
    main()
