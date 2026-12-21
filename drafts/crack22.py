#!/usr/bin/env python3
"""Moonshot crack22: ternary Mumford u deg17 at t18, deg17-18 at C19.

Per drafts/swarm108_crack17_21_fold.md cheapest next: the only
unsearched ternary degrees <=g at the hard slices.  crack19 covered
ternary deg5..12, crack21 deg13..16 (t17 now exhaustive to g=16).
Bases updated with crack21 hits: t18 span 10/11 (orbit + crack21
deg14 hit adjoined, deg15 check-only; gap functional c11, i.e. every
known kernel coord vector has c11=0, a closing hit needs c11=1);
C19 span 5/6 (orbit + D14 + crack20 u=y^7-y^6-1; gap functional
c5+c6 mod2, closing hit needs c5+c6=1).  Both functionals asserted
to vanish on the adjoined bases.  Also reconstructs and prints v
for crack21's two t18 raising u (fold bookkeeping item: crack21
recorded u+coords but no v, so exact division was unverifiable).

Search space, exact and exhaustive: monic u, coeffs c_0..c_{m-1}
in {-1,0,1}, c_0 != 0; t18 m=17 (2*3^16=86,093,442 candidates),
C19 m=17,18 (86,093,442 + 258,280,326 = 344,373,768); total
430,467,210.  Screen: crack21 simple-bad-root MITM verbatim in
mathematics (18 primes 101..191; no simple bad root, multiple bad
roots allowed -- plain root avoidance is invalid since v may have
denominators), implementation chunked for memory/time: A-rows in
blocks, forbidden-bitset OR-reduce in chunks of 32 A-rows,
exception (multiple-bad-root) bitsets via sort+reduceat instead of
np.bitwise_or.at.  Survivors: crack19 norm-QR screen (primes
101..149), exact Norm + square test, separability, exact v
reconstruction (PARI via crack19.reconstruct_v_exact), exact
division u | v^2-f_t asserted inside reconstruction/scoring path,
span scoring vs updated bases via mumford_gap.Slice/orbit_coords.
Every hit printed with u AND v AND kernel coords.

Self-tests: MITM vs brute-force simple-root condition, all ternary
deg6 at t18 (primes 101,103,107) incl. Phi_9 recovery; crack21
t18 deg14 hit and crack20 C19 hit survive full 18-prime screen;
batch determinant vs exact norm, random ternary deg17/18;
mutation f_17+2y at Phi_11 norm 683 nonsquare; base spans asserted
10/11 and 5/6 with gap functionals vanishing.

Kill criterion (pre-registered): no span-raising ternary u in
these degrees kills ternary-u as a gap-1->0 closure route at
t18/C19 (t17 ternary already closed by crack21); absence proves
nothing about |coeff|>1 or non-ternary u, and is not a height
bound.  A raising hit (span 11/11 or 6/6) still owes independence
in J(Q)(x)Q, saturation, enlarged cond2, Coleman true-annihilator
and delta_class; delta_paid=0 closes=0 either way, GRH labels
whole (ambient kernel GRH-conditional).

Light only: numpy MITM bitsets + exact integer arithmetic; PARI
only on exact-norm passers plus the two crack21 t18 u, via
crack19.reconstruct_v_exact.  No git, no Lean, no heavy CAS.

Result 2026-12-21 (EXIT:0, 169.1s): NO ternary hit at all in the
searched degrees, hence no raising hit; spans unchanged t18
10/11, C19 5/6, gap 1/1, sigma ranks 10/5.  t18 m=17:
tested=86,093,442 root_survivors=29,868 norm_survivors=26
exact_norm_pass=0 hits=0.  C19 m=17: tested=86,093,442
root_survivors=17,151 norm_survivors=19 hits=0; m=18:
tested=258,280,326 root_survivors=49,971 norm_survivors=74
hits=0 (C19 total exact_norm_pass=1, ramified=1: the sole exact-
norm passer was non-separable/gcd, not a Mumford hit).
RESULT crack22 t18:span10/ker11/tested86093442/root_surv29868/
norm_surv26/hits0/raising0/combined10/sigma_rank10
t19:span5/ker6/tested344373768/root_surv67122/norm_surv93/hits0/
raising0/combined5/sigma_rank5 degrees=t18:17,C19:17-18
ternary_exhaustive=1 total_raising=0 kill_ternary_closure=1
delta_paid=0 closes=0 grh=1.  Ternary u is now exhaustive at
every degree 5..g at t17/t18/C19 (with mumford_gap boxes below
deg5): ternary closure route for the last gap is dead at all
three hard slices; next box is |coeff|=2 sparse/dense deg>=13
(fold item 3) or non-ternary u -- absence is not a height bound.
Bookkeeping: crack21 t18 v reconstructed (exact division via
reconstruct_v_exact): deg14 u=[1,1,0,1,0,0,1,-1,0,0,0,1,0,0,1]
v=[-1,0,-2,-4,0,-2,0,0,-2,0,0,0,2,-2] coords
[1,0,0,1,0,1,1,1,0,1,0] match=1; deg15
u=[-1,1,0,1,-1,0,0,-1,1,-1,1,0,1,1,0,1]
v=[-1,0,-4,0,-2,4,-2,0,-2,0,0,-2,0,-2,2] computed coords
[0,1,0,0,0,1,1,1,0,1,0] vs crack21 claimed
[0,1,0,0,1,0,1,0,0,0,0] match=0 (c11=0 either way, so in the
span-10 base = ker(c11); span claim unaffected, coords claim
for deg15 is wrong as recorded in crack21).
Friction: see footer printed by the run (u+v+coords rule;
chunked-MITM implementation change guarded by self-tests).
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
from mumford_gap import (Slice, remainder_mod_monic,  # noqa: E402
                         norm_in_algebra, is_square_int)

TARGET_DEGREES = {18: [17], 19: [17, 18]}
ROOT_PRIMES = [101, 103, 107, 109, 113, 127, 131, 137, 139, 149,
               151, 157, 163, 167, 173, 179, 181, 191]
NORM_PRIMES = crack19.SCREEN_PRIMES
D14_U = crack19.D14_U
CRACK20_U = [-1, 0, 0, 0, 0, 0, -1, 1]       # y^7 - y^6 - 1, C19
CRACK21_T18 = [                              # (u, kernel coords)
    ([1, 1, 0, 1, 0, 0, 1, -1, 0, 0, 0, 1, 0, 0, 1],
     [1, 0, 0, 1, 0, 1, 1, 1, 0, 1, 0]),
    ([-1, 1, 0, 1, -1, 0, 0, -1, 1, -1, 1, 0, 1, 1, 0, 1],
     [0, 1, 0, 0, 1, 0, 1, 0, 0, 0, 0]),
]
EXPECTED_SPAN = {18: 10, 19: 5}
EXPECTED_KER = {18: 11, 19: 6}
GAP_FUNCTIONAL = {18: lambda k: k[10],                 # c11
                  19: lambda k: (k[4] + k[5]) % 2}     # c5+c6
A_BLOCK = 2048
CHUNK = 32

assert sys.byteorder == 'little'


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
    idx = np.arange(3 ** n, dtype=np.int64)
    out = np.empty((len(idx), n), dtype=np.int64)
    for i in range(n):
        out[:, i] = idx % 3 - 1
        idx //= 3
    if c0_nonzero:
        out = out[out[:, 0] != 0]
    return out


def screen_mitm(t, m, primes):
    """Exhaustive ternary u deg m passing crack21 simple-bad-root
    screen at every prime.  Returns (tested, coeffs (S,m))."""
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
    b_word = (np.arange(len(B)) // 64).astype(np.int64)
    b_bit = np.uint64(1) << (np.arange(len(B)) % 64).astype(np.uint64)
    arangeK_cache = {}

    for p in primes:
        bad = bad_residues(t, p)
        K = len(bad)
        if K == 0:
            continue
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
        del powA, powB, dpowA, dpowB

        # forbidden B bitsets F[k, v]: B with Bval[:, k] == v
        F = np.zeros((K, p, W), dtype=np.uint64)
        for k in range(K):
            idx = Bval[:, k] * W + b_word
            order = np.argsort(idx)
            uniq, starts = np.unique(idx[order], return_index=True)
            F[k].flat[uniq] = np.bitwise_or.reduceat(b_bit[order], starts)
        # sorted (value, derivative) keys of B per bad residue
        bkey = Bval * p + Bder                       # (lenB, K)
        border = np.argsort(bkey, axis=0)
        bsorted = np.take_along_axis(bkey, border, axis=0)
        del Bval, Bder, bkey
        if K not in arangeK_cache:
            arangeK_cache[K] = np.arange(K)
        arangeK = arangeK_cache[K]
        need_all = (-Aval) % p                       # (lenA, K)
        atarget_all = need_all * p + ((-Ader) % p)
        del Aval, Ader

        for s in range(0, len(A), A_BLOCK):
            e = min(s + A_BLOCK, len(A))
            if not allowed[s:e].any():
                continue
            # exception bitsets: B with a multiple bad root, given A
            exc = np.zeros((e - s, W), dtype=np.uint64)
            exc_flat = exc.ravel()
            for k in range(K):
                atarget = atarget_all[s:e, k]
                left = np.searchsorted(bsorted[:, k], atarget)
                right = np.searchsorted(bsorted[:, k], atarget,
                                        side='right')
                counts = right - left
                if counts.sum() == 0:
                    continue
                a_match = np.repeat(np.arange(e - s), counts)
                starts = np.repeat(left - np.concatenate(
                    ([0], np.cumsum(counts)[:-1])), counts)
                pos = starts + np.arange(counts.sum())
                b_match = border[pos, k]
                idx = a_match * W + b_word[b_match]
                order = np.argsort(idx)
                uniq, ustarts = np.unique(idx[order], return_index=True)
                exc_flat[uniq] |= np.bitwise_or.reduceat(
                    b_bit[b_match][order], ustarts)
            need = need_all[s:e]
            for cs in range(0, e - s, CHUNK):
                ce = min(cs + CHUNK, e - s)
                forb = F[arangeK[None, :], need[cs:ce]]   # (chunk,K,W)
                rootavoid = full & ~np.bitwise_or.reduce(forb, axis=1)
                allowed[s + cs:s + ce] &= rootavoid | exc[cs:ce]
            del exc
        del F, border, bsorted, need_all, atarget_all

    bits = np.unpackbits(allowed.view(np.uint8), axis=1,
                         bitorder='little')[:, :len(B)]
    del allowed
    a_idx, b_idx = np.nonzero(bits)
    del bits
    coeffs = np.concatenate([A[a_idx], B[b_idx]], axis=1)
    return tested, coeffs


def brute_pass(t, coeffs_row, primes):
    m = len(coeffs_row)
    u = list(map(int, coeffs_row)) + [1]
    for p in primes:
        has_bad_root = has_multiple_bad = False
        for r in bad_residues(t, p):
            if sum(c * pow(r, i, p) for i, c in enumerate(u)) % p == 0:
                has_bad_root = True
                if sum(i * c * pow(r, i - 1, p)
                       for i, c in enumerate(u) if i) % p == 0:
                    has_multiple_bad = True
        if has_bad_root and not has_multiple_bad:
            return False
    return True


def norm_screen(t, coeffs):
    for p in NORM_PRIMES:
        keep = np.zeros(len(coeffs), dtype=bool)
        for s in range(0, len(coeffs), 8192):
            part = coeffs[s:s + 8192]
            keep[s:s + 8192] = crack19.qr_mask(
                crack19.batch_norm_mod_p(t, part, p), p)
        coeffs = coeffs[keep]
        if len(coeffs) == 0:
            break
    return coeffs


def main():
    t_start = time.time()
    rng = np.random.default_rng(20261221)

    primes_small = [101, 103, 107]
    tested6, surv6 = screen_mitm(18, 6, primes_small)
    assert tested6 == 2 * 3 ** 5
    brute = {tuple(map(int, row)) for row in crack19.ternary_coeffs(6)
             if brute_pass(18, row, primes_small)}
    mitm = set(map(lambda r: tuple(map(int, r)), surv6))
    assert mitm == brute, (len(mitm), len(brute))
    assert (1, 0, 0, 1, 0, 0) in mitm, 'Phi_9 must survive at t18'
    _, surv14 = screen_mitm(18, 14, ROOT_PRIMES)
    assert tuple(CRACK21_T18[0][0][:-1]) in set(
        map(lambda r: tuple(map(int, r)), surv14)), 'crack21 hit lost'
    del surv14
    _, surv7 = screen_mitm(19, 7, ROOT_PRIMES)
    assert tuple(CRACK20_U[:-1]) in set(
        map(lambda r: tuple(map(int, r)), surv7)), 'crack20 hit lost'
    del surv7
    for m in (17, 18):
        coeffs = rng.integers(-1, 2, size=(25, m), dtype=np.int64)
        coeffs[:, 0] = rng.choice([-1, 1], size=25)
        for p in (101, 103):
            got = crack19.batch_norm_mod_p(18, coeffs.copy(), p)
            for row, g in zip(coeffs, got):
                u = list(map(int, row)) + [1]
                exact = norm_in_algebra(remainder_mod_monic(18, u), u) % p
                assert int(g) == exact, (m, p, u, g, exact)
    u11 = [1] * 11
    w_mut = remainder_mod_monic(17, u11)
    w_mut[1] += 2
    assert norm_in_algebra(w_mut, u11) == 683
    assert is_square_int(683) is None
    print('self_test mitm_vs_brute_deg6=1 phi9_survives=1 '
          'crack21_t18_hit_survives_full_screen=1 '
          'crack20_hit_survives_full_screen=1 '
          'batch_det_vs_exact_norm_deg17_18=1 '
          'mutation_f_plus_2y_norm683=1 '
          f'root_primes={ROOT_PRIMES} norm_primes={NORM_PRIMES} '
          f'elapsed={time.time() - t_start:.1f}s', flush=True)

    summary = {}
    for t, degrees in TARGET_DEGREES.items():
        sl = Slice(t)
        base_local = [sl.d0_local] + sl.orbit_local
        base_kernel = [sl.d0_coords] + sl.orbit_kernel
        extras = (CRACK21_T18 if t == 18 else
                  [(D14_U, [1, 1, 0, 1, 0, 0]),
                   (CRACK20_U, [1, 1, 1, 1, 1, 1])])
        for i_extra, (u_extra, coords) in enumerate(extras):
            local, kernel = sl.coords_of_beta(
                sl.beta_of_u([Fraction(c) for c in u_extra]))
            if t == 18:
                # fold bookkeeping: record v for crack21 u.  deg14 hit
                # is the adjoined span-raiser (coords asserted);
                # deg15 is redundant (same direction mod base), so
                # check-only: print claimed vs computed coords, do
                # not adjoin, do not let a coords mismatch kill run.
                w = remainder_mod_monic(t, u_extra)
                vs = crack19.reconstruct_v_exact(t, u_extra, w)
                assert vs, u_extra
                print(f'crack21_base t=18 u={u_extra} v={vs[0]} '
                      f'kernel_coords={kernel} claimed_coords={coords} '
                      f'coords_match={1 if kernel == coords else 0}',
                      flush=True)
                if i_extra == 1:
                    continue
            assert kernel == coords, (t, u_extra, kernel)
            base_local.append(local)
            base_kernel.append(kernel)
        span = oc.f2_rank(base_local)
        assert span == oc.f2_rank(base_kernel) == EXPECTED_SPAN[t], t
        assert sl.ker_dim == EXPECTED_KER[t], t
        assert all(GAP_FUNCTIONAL[t](k) == 0 for k in base_kernel), t
        print(f't={t} g={t - 1} kerDim={sl.ker_dim} base_span={span} '
              f'gap={sl.ker_dim - span} '
              f'gap_functional={"c11" if t == 18 else "c5+c6"} '
              f'isoUsed={sl.export.get("isoUsed")}', flush=True)

        hits, raising, ramified = [], [], []
        tot_tested = tot_root = tot_norm = tot_norm_pass = 0
        for m in degrees:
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
                    ramified.append(u)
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
                    print(f'  hit t={t} m={m} u={u} v={v} '
                          f'new_local_span={new_local} '
                          f'new_kernel_span={new_kernel} '
                          f'kernel_coords={kernel} '
                          f'gap_functional_value='
                          f'{GAP_FUNCTIONAL[t](kernel) if kernel else None} '
                          f'raising={1 if new_local > span else 0}',
                          flush=True)
            print(f'  m={m} tested={tested} root_survivors={root_len} '
                  f'norm_survivors={len(coeffs)} hits={m_hits} '
                  f'elapsed={time.time() - t_start:.1f}s', flush=True)
        combined_local = oc.f2_rank(base_local + [h[4] for h in hits])
        combined_kernel = oc.f2_rank(
            base_kernel + [h[5] for h in hits if h[5] is not None])
        sigma_rank = oc.f2_rank(
            [oc.mat_vec(sl.sigma_mat, c) for c in base_kernel]
            + [oc.mat_vec(sl.sigma_mat, h[5])
               for h in hits if h[5] is not None])
        print(f'  t={t} combined_span_local={combined_local} '
              f'combined_span_kernel={combined_kernel} '
              f'sigma_rank_enlarged={sigma_rank} '
              f'tested={tot_tested} root_survivors={tot_root} '
              f'norm_survivors={tot_norm} '
              f'exact_norm_pass={tot_norm_pass} hits={len(hits)} '
              f'raising={len(raising)} ramified={len(ramified)} '
              f'elapsed={time.time() - t_start:.1f}s', flush=True)
        summary[t] = dict(span=span, ker=sl.ker_dim, tested=tot_tested,
                          root=tot_root, norm=tot_norm,
                          norm_pass=tot_norm_pass, hits=len(hits),
                          raising=len(raising), ramified=len(ramified),
                          combined_local=combined_local,
                          combined_kernel=combined_kernel,
                          sigma_rank=sigma_rank)

    total_raising = sum(s['raising'] for s in summary.values())
    print('RESULT crack22 '
          + ' '.join(f"t{t}:span{summary[t]['span']}/ker{summary[t]['ker']}"
                     f"/tested{summary[t]['tested']}"
                     f"/root_surv{summary[t]['root']}"
                     f"/norm_surv{summary[t]['norm']}"
                     f"/hits{summary[t]['hits']}"
                     f"/raising{summary[t]['raising']}"
                     f"/combined{summary[t]['combined_local']}"
                     f"/sigma_rank{summary[t]['sigma_rank']}"
                     for t in TARGET_DEGREES)
          + ' degrees=t18:17,C19:17-18 ternary_exhaustive=1'
          + f' total_raising={total_raising}'
          + f' kill_ternary_closure={1 if total_raising == 0 else 0}'
          + ' delta_paid=0 closes=0 grh=1')
    print('Friction footer: crack21 recorded t18 raising u+coords '
          'without v (exact division unverifiable from record); '
          'this script reconstructs/prints those v and prints '
          'u+v+coords for every hit.  Chunked MITM (A-blocks, '
          'chunk-32 forb-reduce, reduceat exceptions) is a '
          'memory/time implementation change only, guarded by '
          'MITM-vs-brute and known-hit-survival self-tests; screen '
          'mathematics unchanged from crack21.  Ternary absence '
          'at deg17/18 is not a generator-height bound; '
          '|coeff|>1 dense u remains unsearched.  Span in '
          'GRH-conditional kernel is not independence/saturation/'
          'cond2/Coleman/delta_class.')
    print(f'EXIT:0 elapsed={time.time() - t_start:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
