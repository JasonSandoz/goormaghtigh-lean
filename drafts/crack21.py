#!/usr/bin/env python3
"""Moonshot crack21: exhaustive ternary Mumford u, degree 13..16.

Context (repo state, 2026-12-21): H2 open, ~83/57% judgement.
Cyclotomic orbit divisors (crack4/crack13-16, orbit_coords.py) plus
crack20's sparse hit u=y^7-y^6-1 at C19 raised the known span in the
computed (GRH-conditional-ambient) 2-Selmer kernel to

    t17 span 3/5    t18 span 9/11    C19 span 5/6 (D14 + crack20)

gap 2/2/1.  crack19 searched ternary u (coeffs in {-1,0,1})
exhaustively in degree 5..12; crack20 searched sparse u up to genus
(trinomial/quadrinomial, and ternary with exactly 4 nonzero lower
coeffs in degree >=13) and found the C19 hit above.  Not searched:
dense ternary u of degree 13..16 (any weight).  Moonshot: the
remaining gap generators are dense ternary Mumford u in that degree
range, which would fill the span (C19 needs one more), make
enlarged-Gamma cond2 vacuous at the hard slices (as orbit_cond2.py
found at C13/t15), and leave only delta_class (Poitou/R6) plus
Coleman true-annihilator on those rows.

Search space, exact and exhaustive: monic u, deg m in 13..16
(m <= g=t-1 at every target), coeffs c_0..c_{m-1} in {-1,0,1},
c_0 != 0 (c_0=0 is a D0 component, already counted).
2*3^(m-1) candidates per (t,m); 42,515,280 per t, 127,545,840 total.
Direct enumeration with the crack19 batch determinant is too slow
(~0.7s per 16384 candidates at m=16, one prime), so the first screen
is meet-in-the-middle:

Simple-bad-root screen (necessary condition).  For a prime p call
r in F_p bad if f_t(r) is a nonzero non-residue mod p.  If u is
separable and u | v^2 - f_t over Q, then u mod p has no *simple*
bad root: a simple root r lifts by Hensel to alpha in Z_p with
u(alpha)=0, alpha = r mod p; v(alpha) in Q_p has square
f_t(alpha) in Z_p, hence v(alpha) in Z_p, and reducing mod p gives
f_t(r) a square in F_p, contradiction.  (v need not have integer
coefficients in general -- e.g. u=y^3-1, v=(y^2-2y-2)/3, v^2=y mod u
-- so plain root avoidance u(r)!=0 is NOT a valid screen; the
simple-root refinement is what makes it valid.  A bad root that is
multiple mod p is allowed by the screen.)
So for each screen prime p a candidate passes iff
  (i) u(r) != 0 for every bad r, or
  (ii) some bad r has u(r) = u'(r) = 0 mod p
(condition (ii) is a superset allowance: a candidate with both a
multiple and a simple bad root passes the screen but is not a hit;
extra survivors are filtered later, no hit is lost).
Split lower coeffs into halves A (c_0..c_{h-1}, c_0!=0) and B
(c_h..c_{m-1}); u(r) and u'(r) are sums of an A-part and a B-part.
For fixed A, condition (i) forbids, per bad r, one residue class of
B-values -- precomputed as bitsets over B candidates and ANDed;
condition (ii) pairs (A,B) with u(r)=u'(r)=0 are found by matching
(value, derivative) keys.  Screen primes: 101..191 (18 primes);
pass rate ~0.6 per prime, so ~1e-4 of candidates survive.

Survivors then get the crack19 norm screen (Norm(f_t mod u) must be
a rational square, hence QR mod p; batch determinant, primes
101..149), exact Norm + square test, separability check, exact v
reconstruction (crack19.reconstruct_v_exact: PARI nfeltissquare +
nfbasistoalg per factor, CRT), verified by exact division
u | v^2 - f_t, and span scoring against the augmented base
(orbit + D14 + crack20 hit at C19) via mumford_gap.Slice /
orbit_coords machinery.

Calibration / self-tests: MITM screen vs brute-force simple-root
condition on all ternary u of degree 6 at t18 (primes 101,103,107),
including recovery of Phi_9; crack20's C19 hit u=y^7-y^6-1 must
survive the full 18-prime screen at m=7; batch determinant vs exact
norm on random ternary u of degree 13..16; mutation f_17+2y at
u=Phi_11 exact norm 683 nonsquare (crack19 regression); base spans
asserted 3/5, 9/11, 5/6 with crack20 coords [1,1,1,1,1,1].

Kill criterion (pre-registered): no span-raising ternary u of
degree 13..16 at any of t17/t18/C19 kills this as a closure route
(absence here proves nothing about degree 17..18, coefficients of
magnitude >1 in degree >=13 beyond crack20's sparse spaces, or
non-ternary u).  A raising hit still owes independence in
J(Q) (x) Q, saturation, enlarged cond2 and Coleman logs;
delta_paid=0 either way, GRH labels whole.

Light only: numpy MITM bitsets + exact integer arithmetic; PARI
only on exact-norm passers, function-wrapped, stdin closed, RESULT
asserted (inside crack19.reconstruct_v_exact).  No git, no Lean,
no heavy CAS, no nfhilbert.

Result 2026-12-21 (EXIT:0, 81.6s): HITS at t17 and t18, none at
C19.  t17: u=[1,0,-1,0,1,0,-1,0,1,1,-1,-1,1,1,-1,-1,1] (deg 16,
irreducible), v=[3,2,-2,-2,0,0,-2,-2,2,4,0,-4,0,2,-2,-4], exact
u | v^2-f_17, kernel coords [1,1,0,0,1], span 3->4 of kerDim 5
(gap 2->1), sigma rank enlarged 4.  t18: 20 hits, 2 raising
against base, combined span 9->10 of kerDim 11 (gap 2->1; both
raising hits give the same new direction mod base), sigma rank
enlarged 10; raising u deg 14
[1,1,0,1,0,0,1,-1,0,0,0,1,0,0,1] coords
[1,0,0,1,0,1,1,1,0,1,0] and deg 15
[-1,1,0,1,-1,0,0,-1,1,-1,1,0,1,1,0,1] coords
[0,1,0,0,1,0,1,0,0,0,0].  C19: no ternary hit deg 13..16, span
stays 5/6 (gap 1).  All three hard slices now have gap exactly 1.
Friction: plain root avoidance is invalid without the simple-root
refinement (see footer); exact division + coords are the hit
certificate, not the screen label.
"""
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
from mumford_gap import (Slice, f_coeffs, remainder_mod_monic,  # noqa: E402
                         norm_in_algebra, is_square_int)

TARGETS = [17, 18, 19]
DEGREES = [13, 14, 15, 16]
ROOT_PRIMES = [101, 103, 107, 109, 113, 127, 131, 137, 139, 149,
               151, 157, 163, 167, 173, 179, 181, 191]
NORM_PRIMES = crack19.SCREEN_PRIMES
D14_U = crack19.D14_U
CRACK20_U = [-1, 0, 0, 0, 0, 0, -1, 1]       # y^7 - y^6 - 1, C19 hit
EXPECTED_SPAN = {17: 3, 18: 9, 19: 5}
EXPECTED_KER = {17: 5, 18: 11, 19: 6}

assert sys.byteorder == 'little'             # packbits/view trick below


def f_mod(t, r, p):
    return (4 * sum(pow(r, i, p) for i in range(2 * t)) - 3) % p


def bad_residues(t, p):
    out = []
    for r in range(p):
        fv = f_mod(t, r, p)
        if fv != 0 and pow(fv, (p - 1) // 2, p) != 1:
            out.append(r)
    return out


def ternary_half(n, c0_nonzero=False):
    """All ternary vectors of length n as (N,n) int64 array."""
    idx = np.arange(3 ** n, dtype=np.int64)
    out = np.empty((len(idx), n), dtype=np.int64)
    for i in range(n):
        out[:, i] = idx % 3 - 1
        idx //= 3
    if c0_nonzero:
        out = out[out[:, 0] != 0]
    return out


def screen_mitm(t, m, primes):
    """Exhaustive ternary u deg m passing the simple-bad-root screen
    at every prime in `primes`.  Returns (tested, coeffs (S,m))."""
    h = m // 2
    A = ternary_half(h, c0_nonzero=True)
    B = ternary_half(m - h)
    tested = len(A) * len(B)
    assert tested == 2 * 3 ** (m - 1)
    W = (len(B) + 63) // 64
    full = np.full(W, np.uint64(0xFFFFFFFFFFFFFFFF))
    if len(B) % 64:
        full[-1] = np.uint64((1 << (len(B) % 64)) - 1)
    allowed = np.tile(full, (len(A), 1))

    for p in primes:
        bad = bad_residues(t, p)
        K = len(bad)
        if K == 0:
            continue
        # value / derivative of A-part and B-part (+ leading term) at bad r
        powA = np.array([[pow(r, i, p) for r in bad] for i in range(h)])
        powB = np.array([[pow(r, h + j, p) for r in bad]
                         for j in range(m - h)])
        lead = np.array([pow(r, m, p) for r in bad])
        Aval = (A @ powA) % p
        Bval = (B @ powB + lead) % p
        dpowA = np.array([[(i * pow(r, i - 1, p)) % p if i else 0
                           for r in bad] for i in range(h)])
        dpowB = np.array([[(h + j) * pow(r, h + j - 1, p) % p
                           for r in bad] for j in range(m - h)])
        dlead = np.array([m * pow(r, m - 1, p) % p for r in bad])
        Ader = (A @ dpowA) % p
        Bder = (B @ dpowB + dlead) % p

        # forbidden B bitsets F[k, v]: B with Bval[:, k] == v
        F = np.empty((K, p, W), dtype=np.uint64)
        for k in range(K):
            H = np.zeros((len(B), p), dtype=bool)
            H[np.arange(len(B)), Bval[:, k]] = True
            packed = np.packbits(H, axis=0, bitorder='little')
            arr = np.zeros((p, W * 8), dtype=np.uint8)
            arr[:, :packed.shape[0]] = packed.T
            F[k] = arr.view(np.uint64)

        # exception bitsets exc[ai]: B with a multiple bad root, given A
        exc = np.zeros((len(A), W), dtype=np.uint64)
        for k in range(K):
            bkey = Bval[:, k] * p + Bder[:, k]
            atarget = ((-Aval[:, k]) % p) * p + ((-Ader[:, k]) % p)
            order = np.argsort(bkey)
            sb = bkey[order]
            left = np.searchsorted(sb, atarget)
            right = np.searchsorted(sb, atarget, side='right')
            counts = right - left
            if counts.sum() == 0:
                continue
            a_match = np.repeat(np.arange(len(A)), counts)
            # positions left[ai] .. right[ai]-1 in sorted order, expanded
            starts = np.repeat(left - np.concatenate(
                ([0], np.cumsum(counts)[:-1])), counts)
            pos = starts + np.arange(counts.sum())
            b_match = order[pos]
            np.bitwise_or.at(exc, (a_match, b_match // 64),
                             np.uint64(1) << (b_match % 64).astype(np.uint64))

        arangeK = np.arange(K)
        for ai in range(len(A)):
            if not allowed[ai].any():
                continue
            forb = F[arangeK, (-Aval[ai]) % p]
            rootavoid = full & ~np.bitwise_or.reduce(forb, axis=0)
            allowed[ai] &= rootavoid | exc[ai]

    bits = np.unpackbits(allowed.view(np.uint8), axis=1,
                         bitorder='little')[:, :len(B)]
    a_idx, b_idx = np.nonzero(bits)
    coeffs = np.concatenate([A[a_idx], B[b_idx]], axis=1)
    return tested, coeffs


def brute_pass(t, coeffs_row, primes):
    """Simple-bad-root screen condition, direct evaluation (self-test)."""
    m = len(coeffs_row)
    u = list(map(int, coeffs_row)) + [1]
    for p in primes:
        bad = bad_residues(t, p)
        has_bad_root = False
        has_multiple_bad = False
        for r in bad:
            val = sum(c * pow(r, i, p) for i, c in enumerate(u)) % p
            if val == 0:
                has_bad_root = True
                der = sum(i * c * pow(r, i - 1, p)
                          for i, c in enumerate(u) if i) % p
                if der == 0:
                    has_multiple_bad = True
        if has_bad_root and not has_multiple_bad:
            return False
    return True


def norm_screen(t, coeffs):
    """Rows passing Norm(f_t mod u) QR screen at all NORM_PRIMES."""
    for p in NORM_PRIMES:
        keep = np.zeros(len(coeffs), dtype=bool)
        chunk = 16384
        for s in range(0, len(coeffs), chunk):
            part = coeffs[s:s + chunk]
            keep[s:s + chunk] = crack19.qr_mask(
                crack19.batch_norm_mod_p(t, part, p), p)
        coeffs = coeffs[keep]
        if len(coeffs) == 0:
            break
    return coeffs


def main():
    t_start = time.time()
    rng = np.random.default_rng(20261221)

    # self-test 1: MITM screen vs brute force, all ternary deg 6, t18
    primes_small = [101, 103, 107]
    tested6, surv6 = screen_mitm(18, 6, primes_small)
    assert tested6 == 2 * 3 ** 5
    brute = set()
    for row in crack19.ternary_coeffs(6):
        if brute_pass(18, row, primes_small):
            brute.add(tuple(map(int, row)))
    mitm = set(map(lambda r: tuple(map(int, r)), surv6))
    assert mitm == brute, (len(mitm), len(brute))
    phi9 = (1, 0, 0, 1, 0, 0)
    assert phi9 in mitm, 'Phi_9 must survive screen at t18'
    # self-test 2: crack20 C19 hit survives full 18-prime screen, m=7
    _, surv7 = screen_mitm(19, 7, ROOT_PRIMES)
    assert tuple(CRACK20_U[:-1]) in set(
        map(lambda r: tuple(map(int, r)), surv7)), 'crack20 hit lost'
    # self-test 3: batch determinant vs exact norm, random deg 13..16
    for m in DEGREES:
        coeffs = rng.integers(-1, 2, size=(25, m), dtype=np.int64)
        coeffs[:, 0] = rng.choice([-1, 1], size=25)
        for p in (101, 103):
            got = crack19.batch_norm_mod_p(17, coeffs.copy(), p)
            for row, g in zip(coeffs, got):
                u = list(map(int, row)) + [1]
                exact = norm_in_algebra(remainder_mod_monic(17, u), u) % p
                assert int(g) == exact, (m, p, u, g, exact)
    # mutation control (crack19 regression)
    u11 = [1] * 11
    w_mut = remainder_mod_monic(17, u11)
    w_mut[1] += 2
    assert norm_in_algebra(w_mut, u11) == 683
    assert is_square_int(683) is None
    print('self_test mitm_vs_brute_deg6=1 phi9_survives=1 '
          'crack20_hit_survives_full_screen=1 '
          'batch_det_vs_exact_norm_deg13_16=1 '
          'mutation_f_plus_2y_norm683=1 '
          f'root_primes={ROOT_PRIMES} norm_primes={NORM_PRIMES}')

    summary = {}
    for t in TARGETS:
        g = t - 1
        sl = Slice(t)
        base_local = [sl.d0_local] + sl.orbit_local
        base_kernel = [sl.d0_coords] + sl.orbit_kernel
        if t == 19:                          # adjoin D14 + crack20 hit
            for u_extra, coords in ((D14_U, [1, 1, 0, 1, 0, 0]),
                                    (CRACK20_U, [1, 1, 1, 1, 1, 1])):
                local, kernel = sl.coords_of_beta(
                    sl.beta_of_u([Fraction(c) for c in u_extra]))
                assert kernel == coords, (u_extra, kernel)
                base_local.append(local)
                base_kernel.append(kernel)
        span = oc.f2_rank(base_local)
        assert span == oc.f2_rank(base_kernel) == EXPECTED_SPAN[t], t
        assert sl.ker_dim == EXPECTED_KER[t], t
        print(f't={t} g={g} kerDim={sl.ker_dim} base_span={span} '
              f'gap={sl.ker_dim - span} isoUsed={sl.export.get("isoUsed")}')

        hits, raising, ramified = [], [], []
        tot_tested = tot_root = tot_norm = tot_norm_pass = 0
        for m in DEGREES:
            tested, coeffs = screen_mitm(t, m, ROOT_PRIMES)
            tot_tested += tested
            tot_root += len(coeffs)
            root_len = len(coeffs)
            coeffs = norm_screen(t, coeffs)
            tot_norm += len(coeffs)
            m_hits = 0
            for row in coeffs:
                u = list(map(int, row)) + [1]
                w = remainder_mod_monic(t, u)
                if all(x == 0 for x in w):
                    ramified.append(u)
                    continue
                nrm = norm_in_algebra(w, u)
                if nrm == 0:
                    ramified.append(u)       # gcd(u, f_t) nontrivial
                    continue
                if is_square_int(nrm) is None:
                    continue
                tot_norm_pass += 1
                from sympy import Poly, symbols, gcd as poly_gcd
                y = symbols('y')
                up = Poly(sum(c * y ** i for i, c in enumerate(u)), y)
                if poly_gcd(up, up.diff()).degree() > 0:
                    ramified.append(u)       # non-separable, not Mumford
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
            print(f'  m={m} tested={tested} root_survivors={root_len} '
                  f'norm_survivors={len(coeffs)} hits={m_hits} '
                  f'elapsed={time.time() - t_start:.1f}s')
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
        print(f'  t={t} tested={tot_tested} root_survivors={tot_root} '
              f'norm_survivors={tot_norm} exact_norm_pass={tot_norm_pass} '
              f'hits={len(hits)} raising={len(raising)} '
              f'ramified={len(ramified)} '
              f'elapsed={time.time() - t_start:.1f}s')
        summary[t] = dict(span=span, ker=sl.ker_dim, tested=tot_tested,
                          root=tot_root, norm=tot_norm,
                          norm_pass=tot_norm_pass, hits=len(hits),
                          raising=len(raising), ramified=len(ramified),
                          combined_local=combined_local,
                          combined_kernel=combined_kernel,
                          sigma_rank=sigma_rank)

    total_raising = sum(s['raising'] for s in summary.values())
    print('RESULT crack21 '
          + ' '.join(f"t{t}:span{summary[t]['span']}/ker{summary[t]['ker']}"
                     f"/tested{summary[t]['tested']}"
                     f"/root_surv{summary[t]['root']}"
                     f"/hits{summary[t]['hits']}"
                     f"/raising{summary[t]['raising']}"
                     f"/combined{summary[t]['combined_local']}"
                     f"/sigma_rank{summary[t]['sigma_rank']}"
                     for t in TARGETS)
          + ' degrees=13..16 ternary_exhaustive=1'
          + f' total_raising={total_raising}'
          + f' kill_as_closure={1 if total_raising == 0 else 0}'
          + ' delta_paid=0 closes=0 grh=1')
    print('Friction footer: plain root avoidance u(r)!=0 mod p is not '
          'a valid Mumford screen because v need not have integer '
          'coefficients (u=y^3-1, v=(y^2-2y-2)/3); the valid form is '
          'no simple bad root, via Hensel lift + v(alpha) in Z_p, '
          'with multiple bad roots allowed -- rule recorded here: '
          'every root-avoidance screen states simple vs multiple '
          'root and the denominator/disc exception it is avoiding. '
          'Exhaustive ternary degree 13..16 absence is not a '
          'generator-height bound; degree 17..18 and |coeff|>1 dense '
          'u remain unsearched. Saturation/cond2/Coleman/delta_class '
          'remain owed before any rank-equality or closure claim.')
    print(f'EXIT:0 elapsed={time.time() - t_start:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
