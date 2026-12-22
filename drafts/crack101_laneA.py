#!/usr/bin/env python3
"""Moonshot crack101 lane A: C19 non-monic a=2, m=13..18 w<=6.

Filename note 2026-12-21: drafts/crack101.py already exists
(parallel lane, deg14 w7 |3| c0=+1/half1, NO HIT EXIT:0), so
this slot is filed as crack101_laneA.py rather than clobbering
it (crack99_nonmonic_a2.py precedent).

Executes lane A of swarm116_c19_nonmonic_a2_spec.md, deferred
by crack99_nonmonic_a2.py lane B (banked RESULT: tested=
49,831,520, hits=0, unresolved=0, EXIT:0, kill_laneB=1,
kill_K2a_claimed=0).  Primitive U = 2y^m + sum c_i y^i,
c_i in {-2,-1,0,1,2}, c_0 != 0, at least one lower coeff odd,
m=13..18, weight w=1..6 (nonzero lower coeffs), such that
monic u = U/2 satisfies u | v^2 - f_19 over Q.  Per (m,w)
count C(m-1,w-1)*(4^w-2^w); total 79,488,304, asserted.
Uncovered after this: m=5..12 w9..12, m=13..18 w>=7, |c|>=3,
a>=3.  c_0=0 excluded modulo D0 reduction (lane B header).

Context: H2 open, C19 span 5/6, missing c5+c6=1 (indices
4,5), isoUsed=1, kerDimUpper=7, GRH labels whole.  A raising
hit is 6/6 only in the computed kernel; iso discharge +
saturation + Coleman + delta_class still owed.

Method: crack99_nonmonic_a2 machinery imported unedited
(root screen primes 5..101 p=2 excluded, norm-QR screen
101..149 on inv2-scaled coeffs, exact rational Norm square
test, separability, sqrt recognition, exact division asserted
per hit, coords via Slice.beta_of_u(u=U/2)).  Guard per
swarm116_c19_a2_laneA_verify.md sec.4: cumulative-rate
projection (armed after >=1M tested) >270s defers remaining
cells named; root survivors >100k stops and defers the rest
named.  Kill blocks on ramified_other>0, kernel-None hits,
unresolved>0, deferred nonempty.  kill_K2a = kill_laneA and
banked lane-B kill.

Controls (verify-note sec.3 gaps closed): prime lists literal;
kerDimUpper=7 asserted; 64-vector span<->gap equivalence;
planted 2*Phi_14 / 2*(y^7-y^6-1) / 2y survive screens, filter
excludes, coords reproduce, D0 coords asserted; planted exact
v recovery + verify_hit; a=3 beta literal asserted (beta of
3*Phi_14 divided by 3 equals beta_of_u(Phi_14) coefficientwise,
not the vacuous Fraction(3c,3) form); a-factor mutation
differs; Phi_11 f+2y exact-norm mutation = 13573979 nonsquare;
root screen vs brute and scaled norm vs exact norm at lane-A
extremes (13,6),(18,6); Res identities Norm(f mod u) =
Res(U,f)/2^37 and Res(u,f) = Res(u,v)^2 on planted D14.
Light only: numpy + exact + sympy on survivors.  No
git/Lean/GHA/heavy CAS/PARI.

Result 2026-12-21 (EXIT:0, 88.4s): NO HIT AT ALL -- C19 span
stays 5/6, c5+c6=1 still missing.  tested=79,488,304 (36
cells, deferred=[]), root_survivors=9,574, norm_survivors=8,
exact_norm_pass=0, hits=0, raising=0, unresolved=0,
ramified=0.  Lane A cells killed as producer; folded with
banked lane B, spec K2a claimed: a=2 sparse |c|<=2 dead
deg13..18 w<=6 + deg<=12 w<=8/dense<=4 (c_0!=0 modulo D0
reduction).  Extension gate (a>=3, w>=9, |c|>=3) gets no
signal: exact-norm passer rate 0/79.5M here, 0/49.8M lane B.

RESULT crack101_laneA c19_laneA_m13_18_w1_6=1
executed_cells=36 deferred=[] deferred_count=0
tested=79488304 root_survivors=9574 norm_survivors=8
exact_norm_pass=0 hits=0 raising_hits=0 unresolved=0
kernel_none_hits=0 ramified_square=0 ramified_other=0
t19_span=5/6->5/6 kill_laneA_cells_as_producer=1
kill_K2a_claimed=1 delta_paid=0 closes=0 grh=1
isoUsed=1 kerDimUpper=7
EXIT:0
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
import crack33                               # noqa: E402
import crack99_nonmonic_a2 as c99            # noqa: E402
from mumford_gap import remainder_mod_monic, mul_mod_monic  # noqa: E402

T = 19
TIME_BUDGET = 270.0
ROOT_SURVIVOR_CAP = 100000
LANE_B_KILL_BANKED = 1   # crack99_nonmonic_a2 header RESULT


def main():
    t0 = time.time()
    rng = np.random.default_rng(20261221)
    assert c99.ROOT_PRIMES == [5, 7, 11, 13, 17, 19, 23, 29, 31,
                               37, 41, 43, 47, 53, 59, 61, 67,
                               71, 73, 79, 83, 89, 97, 101]
    assert c99.NORM_PRIMES == [101, 103, 107, 109, 113, 127,
                               131, 137, 139, 149]
    cells = [('A', m, w, c99.box_count(m, w))
             for m in range(13, 19) for w in range(1, 7)]
    total = sum(c[3] for c in cells)
    assert total == 79488304, total
    print(f'price laneA_m13_18_w1_6={total} cells={len(cells)} '
          f'laneB_kill_banked={LANE_B_KILL_BANKED}', flush=True)

    sl, base_local, base_kernel = crack33.build_base(T)
    cfg = crack33.SLICES[T]
    assert sl.export.get('kerDimUpper') == 7, sl.export
    # 64-vector equivalence: base span == ker(gap) in F2^6
    span_set = set()
    for mask in range(1 << len(base_kernel)):
        v = [0] * 6
        for i, b in enumerate(base_kernel):
            if mask >> i & 1:
                v = [x ^ y for x, y in zip(v, b)]
        span_set.add(tuple(v))
    assert len(span_set) == 32
    for bits in itertools.product((0, 1), repeat=6):
        assert (bits in span_set) == (cfg['gap'](list(bits)) == 0), bits

    # ---- controls ----
    planted = [([2 * c for c in crack19.D14_U[:-1]], 6,
                [1, 1, 0, 1, 0, 0]),
               ([-2, 0, 0, 0, 0, 0, -2], 7, [1, 1, 1, 1, 1, 1]),
               ([0], 1, sl.d0_coords)]   # 2y = D0 shape
    mutation_differs = 0
    for lower, m, coords in planted:
        row = np.array([lower], dtype=np.int8)
        assert len(c99.root_screen_rows(m, row, lc=2)) == 1, lower
        assert len(c99.norm_screen(m, row)) == 1, lower
        assert not any(c % 2 for c in lower)   # filter excludes
        u = [Fraction(c, 2) for c in lower] + [Fraction(1)]
        local, kernel = sl.coords_of_beta(sl.beta_of_u(u))
        assert kernel == coords, (lower, kernel, coords)
        # planted exact v recovery + exact division
        wpoly = [Fraction(x) for x in remainder_mod_monic(T, u)]
        vs = c99.sqrt_numeric(u, wpoly)
        assert vs, lower
        for v in vs:
            assert crack33.verify_hit(T, u, v), (u, v)
        beta_mut = [(-1) ** m * c for c in reversed(lower + [2])]
        if m % 2 == 1:
            beta_mut = [Fraction(0)] + beta_mut
        local_mut, _ = sl.coords_of_beta(beta_mut)
        if local_mut != local:
            mutation_differs += 1
    assert mutation_differs >= 1
    # a=3 generality, non-vacuous: beta(3*Phi_14)/3 literal
    phi14 = [Fraction(c) for c in crack19.D14_U]
    beta_phi = sl.beta_of_u(phi14)
    rev3 = [3 * c for c in reversed(crack19.D14_U)]
    beta3_over3 = [Fraction((-1) ** 6 * c, 3) for c in rev3]
    assert beta3_over3 == beta_phi, (beta3_over3, beta_phi)
    _, kernel3 = sl.coords_of_beta(beta3_over3)
    assert kernel3 == [1, 1, 0, 1, 0, 0]
    # Phi_11 exact-norm mutation control
    u11 = [Fraction(1)] * 11
    w11 = [Fraction(x) for x in remainder_mod_monic(T, u11)]
    w11[1] += 2
    n11 = c99.norm_fraction(w11, u11)
    assert n11 == 13573979 and not c99.is_square_fraction(n11), n11
    # Res identities on planted D14 (U = 2*Phi_14, deg f = 37)
    from sympy import Poly, symbols, resultant
    y = symbols('y')
    fpoly = Poly(sum(c * y ** i for i, c in
                     enumerate(crack33.f_coeffs(T))), y)
    Upoly = Poly(sum(c * y ** i for i, c in
                     enumerate([2 * c for c in crack19.D14_U])), y)
    upoly = Poly(sum(c * y ** i for i, c in
                     enumerate(crack19.D14_U)), y)
    w14 = [Fraction(x) for x in remainder_mod_monic(T, phi14)]
    n14 = c99.norm_fraction(w14, phi14)
    assert n14 == Fraction(resultant(Upoly, fpoly), 2 ** 37), n14
    v14 = c99.sqrt_numeric(phi14, w14)[0]
    res_uv = c99.norm_fraction(
        v14 + [Fraction(0)] * (6 - len(v14)), phi14)
    assert n14 == res_uv ** 2, (n14, res_uv)
    assert n14 == Fraction(resultant(upoly, fpoly)), n14
    # root vs brute + scaled norm vs exact at lane-A extremes
    for m, w in ((13, 6), (18, 6)):
        A8 = c99.assignments(w)
        for _ in range(60):
            pos = sorted(rng.choice(np.arange(1, m), size=w - 1,
                                    replace=False))
            row = np.zeros(m, dtype=np.int8)
            row[[0] + list(pos)] = A8[rng.integers(len(A8))]
            expect = c99.brute_pass(row)
            got = len(c99.root_screen_rows(m, row[None, :],
                                           lc=2)) == 1
            assert expect == got, (m, w, row)
        rows = np.zeros((25, m), dtype=np.int8)
        for i in range(25):
            pos = sorted(rng.choice(np.arange(1, m), size=w - 1,
                                    replace=False))
            rows[i, [0] + list(pos)] = A8[rng.integers(len(A8))]
        for p in (101, 103):
            inv2 = pow(2, -1, p)
            scaled = (rows.astype(np.int64) * inv2) % p
            got = crack19.batch_norm_mod_p(T, scaled, p)
            for row, g in zip(rows, got):
                u = [Fraction(int(c), 2) for c in row] \
                    + [Fraction(1)]
                exact = c99.norm_fraction(
                    remainder_mod_monic(T, u), u)
                exact_mod = (exact.numerator
                             * pow(exact.denominator, -1, p)) % p
                assert int(g) == exact_mod, (m, p, row, g, exact)
    print('CONTROL prime_lists_literal=1 kerDimUpper7=1 '
          'span64_gap_equiv=1 planted_survive=1 filter_excludes=1 '
          'coords_reproduce=1 d0_coords=1 planted_exact_v=1 '
          'mutation_differs=1 a3_beta_literal=1 '
          'phi11_norm_mutation=13573979 res_identities=1 '
          'root_eq_brute_13_6_18_6=1 scaled_norm_eq_exact=1 '
          f'elapsed={time.time() - t0:.1f}s', flush=True)

    hits, raising, ramified, unresolved = [], [], [], []
    ramified_square = 0
    kernel_none_hits = 0
    tot = dict(tested=0, root=0, norm=0, norm_pass=0)
    executed, deferred = [], []
    search_t0 = time.time()
    for label, m, w, expect in cells:
        if tot['root'] > ROOT_SURVIVOR_CAP:
            deferred.append((label, m, w, expect))
            print(f'  DEFER {label} m={m} w={w} count={expect} '
                  f'root_survivors={tot["root"]}>cap', flush=True)
            continue
        if tot['tested'] >= 1000000:
            rate = tot['tested'] / max(time.time() - search_t0, 1e-9)
            proj = (time.time() - t0) + 1.15 * expect / rate
            if proj > TIME_BUDGET:
                deferred.append((label, m, w, expect))
                print(f'  DEFER {label} m={m} w={w} count={expect} '
                      f'projected={proj:.0f}s rate={rate:.0f}/s',
                      flush=True)
                continue
        seen, surv = 0, []
        for tested, rows in c99.root_screen_sparse(m, w):
            seen += tested
            if len(rows):
                surv.append(rows)
        assert seen == expect, (label, m, w, seen, expect)
        coeffs = (np.concatenate(surv) if surv
                  else np.empty((0, m), dtype=np.int8))
        root_len = len(coeffs)
        coeffs = c99.norm_screen(m, coeffs)
        tot['tested'] += seen
        tot['root'] += root_len
        tot['norm'] += len(coeffs)
        m_hits = 0
        for row in coeffs:
            lower = [int(c) for c in row]
            assert any(c % 2 for c in lower)
            u = [Fraction(c, 2) for c in lower] + [Fraction(1)]
            wpoly = [Fraction(x)
                     for x in remainder_mod_monic(T, u)]
            if all(x == 0 for x in wpoly):
                ramified.append((m, lower))
                continue
            nrm = c99.norm_fraction(wpoly, u)
            if nrm == 0:
                ramified.append((m, lower))
                continue
            if not c99.is_square_fraction(nrm):
                continue
            tot['norm_pass'] += 1
            from sympy import Poly, symbols, gcd as poly_gcd
            from sympy import factor_list
            yy = symbols('y')
            Up = Poly(sum(c * yy ** i for i, c in
                          enumerate(lower + [2])), yy)
            if poly_gcd(Up, Up.diff()).degree() > 0:
                fac = factor_list(Up.as_expr())[1]
                if all(e % 2 == 0 for _, e in fac):
                    _, kernel = sl.coords_of_beta(sl.beta_of_u(u))
                    assert kernel is None or cfg['gap'](kernel) == 0
                    ramified_square += 1
                else:
                    ramified.append((m, lower))
                continue
            vs = c99.sqrt_numeric(u, wpoly)
            if not vs:
                unresolved.append((m, lower))
                print(f'    UNRESOLVED m={m} U_lower={lower} lc=2',
                      flush=True)
                continue
            for v in vs:
                assert crack33.verify_hit(T, u, v), (u, v)
                local, kernel = sl.coords_of_beta(sl.beta_of_u(u))
                new_span = oc.f2_rank(base_local + [local])
                g = None if kernel is None else cfg['gap'](kernel)
                if kernel is not None:
                    assert (g == 1) == (new_span == cfg['ker']), \
                        (u, kernel, new_span)
                else:
                    kernel_none_hits += 1
                res_uv = c99.norm_fraction(
                    v + [Fraction(0)] * (m - len(v)), u)
                hit = (m, lower, v, kernel, g, new_span)
                hits.append(hit)
                m_hits += 1
                if g == 1:
                    raising.append(hit)
                print(f'    hit m={m} U_lower={lower} lc=2 u={u} '
                      f'v={v} kernel_coords={kernel} '
                      f'c5plusc6={g} res_uv={res_uv} '
                      f'new_span={new_span}/6', flush=True)
        executed.append((label, m, w))
        print(f'  {label} m={m} w={w} tested={seen} '
              f'root_survivors={root_len} '
              f'norm_survivors={len(coeffs)} hits={m_hits} '
              f'elapsed={time.time() - t0:.1f}s', flush=True)

    deferred_count = sum(d[3] for d in deferred)
    assert tot['tested'] + deferred_count == total
    combined = oc.f2_rank(base_kernel + [h[3] for h in hits
                                         if h[3] is not None])
    kill = 1 if (not raising and not deferred and not unresolved
                 and not ramified and kernel_none_hits == 0) else 0
    print(f'RESULT crack101_laneA c19_laneA_m13_18_w1_6=1 '
          f'executed_cells={len(executed)} deferred={deferred} '
          f'deferred_count={deferred_count} '
          f'tested={tot["tested"]} '
          f'root_survivors={tot["root"]} '
          f'norm_survivors={tot["norm"]} '
          f'exact_norm_pass={tot["norm_pass"]} hits={len(hits)} '
          f'raising_hits={len(raising)} '
          f'unresolved={len(unresolved)} '
          f'kernel_none_hits={kernel_none_hits} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f't19_span=5/6->{combined}/6 '
          f'kill_laneA_cells_as_producer={kill} '
          f'kill_K2a_claimed={kill & LANE_B_KILL_BANKED} '
          f'delta_paid=0 closes=0 grh=1 '
          f'isoUsed=1 kerDimUpper=7', flush=True)
    print('Friction footer: crack101.py namespace taken by '
          'parallel deg14 lane, filed suffixed; lane-B machinery '
          'imported unedited from crack99_nonmonic_a2.py, lane A '
          'cells/guard/controls per swarm116 laneA verify sec.3-4 '
          '(a3 beta literal, planted exact v, D0 coords, Phi11 '
          'mutation, lane-A-extreme brute/norm draws, Res '
          'identities, kerDimUpper assert, 64-vector equivalence, '
          'cumulative-rate guard, root-survivor cap, kill blocks '
          'ramified_other/kernel-None); K2a quotable only folded '
          'with banked lane B; raising hit still iso-gated '
          '(isoUsed=1)+saturation/Coleman/delta_class. Only '
          'drafts/crack101_laneA.py written; no git/Lean/GHA/heavy.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
