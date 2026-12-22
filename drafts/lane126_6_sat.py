#!/usr/bin/env python3
"""Lane126-6 saturation244 audit/extend.

Second-method recomputation of ONE claimed slice (C13, Coleman ell=3,
s=2, moonshot244/solve121_sat claim sat3=1 at p=7,19) plus extension
to the next untested full-span slice (t8, Coleman ell=3, s=3,
basis D0/D3/D5; full span ker3/span3 per mumford_gap Slice(8),
re-asserted in-script).

Independence: Jacobian arithmetic is Sage's hyperelliptic Jacobian
(targeted imports only; sage.all is broken here, missing gap binary),
NOT moonshot244's own Cantor code, which is not imported.  The test
formulation is also different: basis-free direct divisibility --
for every nonzero e in F_ell^s, check sum e_i*a_i notin ell*H at
some prime, where a_i=m*gamma_i_bar, m=#J(F_p)/ell^k, H=A_ell
certified by |H|=ell^k -- alongside coset coords/rank for comparison
with the banked rows.  Caveat, stated plainly: Sage's zeta_function
calls PARI hyperellcharpoly internally, so N=#J(F_p) is the same
engine as moonshot244's gp_N; it is cross-checked here by direct
#X(F_p) point count vs the L-polynomial coefficient and by
N*R=0 in Sage arithmetic for random R at every counted prime.

Run: ~/miniforge3/envs/sage/bin/python drafts/lane126_6_sat.py
No commit, no Lean, no Magma.  RESULT line is the acceptance token.
"""
import itertools
import random
import sys
import time

sys.path.insert(0, "drafts")

from sage.rings.finite_rings.finite_field_constructor import GF
from sage.rings.polynomial.polynomial_ring_constructor import PolynomialRing
from sage.schemes.hyperelliptic_curves.constructor import HyperellipticCurve

SEED = 1266
KCAP = 7
try:
    from sage.misc.randstate import set_random_seed
    set_random_seed(SEED)  # GF(p^2).random_element reproducibility
except Exception:
    pass


def cyclo_small(d):
    # Phi_3, Phi_5 only, written out (no import of moonshot244)
    assert d in (3, 5)
    return [1] * d


SLICES = {
    # name: (t, coleman_ell, [(gen_name, u_coeffs, v_coeffs)], primes or None=scan)
    "C13": (13, 3, [("D0", [0, 1], [1]), ("D5", cyclo_small(5), [1])], [7, 19]),
    "t8": (8, 3, [("D0", [0, 1], [1]), ("D3", cyclo_small(3), [1]),
                   ("D5", cyclo_small(5), [1])], None),
}


def exact_division_check(t, gens):
    f = [1] + [4] * (2 * t - 1)
    for name, u, v in gens:
        assert u[-1] == 1 and len(u) - 1 <= t - 1, (name, u)
        num = [0] * max(2 * len(v) - 1, len(f))
        for i, a in enumerate(v):
            for j, b in enumerate(v):
                num[i + j] += a * b
        for i, c in enumerate(f):
            num[i] -= c
        # divide num by monic u over Z
        rem = num[:]
        while len(rem) >= len(u) and any(rem):
            c = rem[-1]
            d = len(rem) - len(u)
            for j in range(len(u)):
                rem[d + j] -= c * u[j]
            while rem and rem[-1] == 0:
                rem.pop()
        assert not any(rem), (t, name, "u does not divide v^2-f over Z")
    return True


def primes_upto(n):
    sieve = [True] * (n + 1)
    out = []
    for i in range(2, n + 1):
        if sieve[i]:
            out.append(i)
            for j in range(i * i, n + 1, i):
                sieve[j] = False
    return out


class SliceP:
    """Curve/Jacobian over F_p in Sage, N, random rational divisors."""

    def __init__(self, t, p):
        self.t, self.p = t, p
        self.R = PolynomialRing(GF(p), "y")
        y = self.R.gen()
        self.y = y
        self.f = 1 + 4 * sum(y ** i for i in range(1, 2 * t))
        self.bad = self.f.gcd(self.f.derivative()).degree() > 0
        if self.bad:
            return
        self.C = HyperellipticCurve(self.f)
        self.J = self.C.jacobian()
        self.zero = self.J(0)
        L = self.C.zeta_function().numerator()  # L(T), #J(F_p)=L(1)
        self.N = int(L(1))
        # point-count cross-check: #X(F_p) = p+1 + c1, L=1+c1 T+...
        cnt = 1  # infinity (deg f odd)
        for a in range(p):
            fa = int(self.f(GF(p)(a)))
            cnt += 1 + (0 if fa == 0 else (1 if pow(fa, (p - 1) // 2, p) == 1 else -1))
        assert cnt == p + 1 + int(L[1]), (t, p, cnt, int(L[1]))
        self.npoints = cnt

    def gen_element(self, u_coeffs, v_coeffs):
        R, p = self.R, self.p
        u = sum(R(c % p) * self.y ** i for i, c in enumerate(u_coeffs))
        v = sum(R(c % p) * self.y ** i for i, c in enumerate(v_coeffs))
        if u.gcd(u.derivative()).degree() > 0:
            return None  # u nonseparable mod p: skip prime
        return self.J([u, v % u])

    def random_divisor(self, rng):
        """Rational divisor class: F_p point, or F_{p^2} conjugate pair."""
        p, R, y = self.p, self.R, self.y
        if rng.random() < 0.4:
            a = rng.randrange(p)
            fa = int(self.f(GF(p)(a)))
            roots = [b for b in range(p) if b * b % p == fa]
            if not roots:
                return None
            return self.J([y - a, R(rng.choice(roots))])
        F2 = GF(p * p, "w")
        a = F2.random_element()
        if a in GF(p):
            return None
        fa = sum(F2(4 if i else 1) * a ** i for i in range(2 * self.t))
        if not fa.is_square():
            return None
        b = fa.sqrt()
        if rng.random() < 0.5:
            b = -b
        ap, bp = a ** p, b ** p
        # u=(y-a)(y-a^p), v=alpha*y+beta through (a,b),(a^p,b^p); all in F_p
        tr, nm = a + ap, a * ap
        alpha = (b - bp) / (a - ap)
        beta = b - alpha * a
        coeffs = [nm, -tr, F2(1)]
        u = sum(R(int(c)) * y ** i for i, c in enumerate(coeffs))
        v = R(int(beta)) + R(int(alpha)) * y
        return self.J([u, v])


def sylow_and_coords(sp, ell, gen_elems, rng):
    """(k, r, coords, direct_kernel, trials) or None=skip (never counted)."""
    N, p = sp.N, sp.p
    k = 0
    while (N // ell ** k) % ell == 0:
        k += 1
    if k == 0 or k > KCAP:
        return None
    m = N // ell ** k
    a_list = [m * g for g in gen_elems]
    # calibration: N*R=0 for random R (Sage arithmetic)
    for _ in range(3):
        R = sp.random_divisor(rng)
        if R is not None:
            assert N * R == sp.zero, (sp.t, p, "N*R != 0")
    H = {sp.zero}
    trials = 0
    while len(H) < ell ** k and trials < 400:
        trials += 1
        R = sp.random_divisor(rng)
        if R is None:
            continue
        g = m * R
        if g in H:
            continue
        # adjoin g: cosets H+g, H+2g, ... until stable
        coset = {x + g for x in H}
        while not coset.issubset(H):
            H |= coset
            coset = {x + g for x in coset}
            if len(H) > ell ** k:
                break
    if len(H) != ell ** k:
        return None  # generation failure = skip, never rank evidence
    assert all(a in H for a in a_list)
    ellH = {ell * x for x in H}
    # direct kernel: e with sum e_i a_i in ell*H (basis-free)
    s = len(a_list)
    direct_kernel = []
    for e in itertools.product(range(ell), repeat=s):
        tot = sp.zero
        for ei, a in zip(e, a_list):
            tot = tot + ei * a
        if tot in ellH:
            direct_kernel.append(e)
    # coset coords in H/ellH (for rank + comparison with banked rows)
    coset_id, reps = {}, []
    for x in H:
        if x not in coset_id:
            cid = len(reps)
            reps.append(x)
            for z in ellH:
                coset_id[x + z] = cid
    r = 0
    while ell ** r < len(reps):
        r += 1
    assert ell ** r == len(reps)
    span = {coset_id[sp.zero]: (0,) * r}
    gens_used = 0
    for x in reps:
        if coset_id[x] in span or gens_used == r:
            continue
        newspan = dict(span)
        cur = sp.zero
        for e in range(1, ell):
            cur = cur + x
            for cid, vec in span.items():
                c2 = coset_id[cur + reps[cid]]
                v = list(vec)
                v[gens_used] = e
                newspan[c2] = tuple(v)
        span = newspan
        gens_used += 1
    assert len(span) == len(reps)
    coords = [span[coset_id[a]] for a in a_list]
    # controls: ell*a_0 coord 0; coord(a_0+a_1)=sum (if s>=2)
    assert span[coset_id[ell * a_list[0]]] == (0,) * r
    if s >= 2:
        assert span[coset_id[a_list[0] + a_list[1]]] == tuple(
            (coords[0][i] + coords[1][i]) % ell for i in range(r))
    return k, r, coords, direct_kernel, trials


def fell_rank(rows, ncol, ell):
    basis, rank = {}, 0
    for row in rows:
        v = [x % ell for x in row]
        for i in range(ncol):
            if v[i]:
                if i in basis:
                    fac = v[i] * pow(basis[i][i], -1, ell) % ell
                    v = [(a - fac * b) % ell for a, b in zip(v, basis[i])]
                else:
                    basis[i] = v
                    rank += 1
                    break
    return rank


def run_slice(name, rng, pmax=199):
    t, ell, gens, fixed_primes = SLICES[name]
    s = len(gens)
    assert exact_division_check(t, gens)
    print(f"stage {name} t={t} s={s} coleman_ell={ell} "
          f"gens={[g[0] for g in gens]} exact_division=1", flush=True)
    rows, kernels, used, skipped = [], [], [], []
    plist = fixed_primes or [p for p in primes_upto(pmax) if p >= 3]
    for p in plist:
        if fixed_primes is None and fell_rank(rows, s, ell) == s:
            break
        t0 = time.time()
        sp = SliceP(t, p)
        if sp.bad:
            skipped.append(f"{p}:bad")
            continue
        gen_elems = [sp.gen_element(u, v) for _, u, v in gens]
        if any(g is None for g in gen_elems):
            skipped.append(f"{p}:u_nonsep")
            continue
        out = sylow_and_coords(sp, ell, gen_elems, rng)
        if out is None:
            skipped.append(f"{p}:ell_not_div_or_kcap_or_genfail")
            continue
        k, r, coords, kernel, trials = out
        # coord rows: one row per coord component, entries per generator
        for j in range(r):
            rows.append([coords[i][j] for i in range(s)])
        kernels.append((p, kernel))
        used.append(p)
        print(f"row {name} p={p} ell={ell} k={k} r={r} trials={trials} "
              f"N={sp.N} npoints={sp.npoints} coords={coords} "
              f"rank={fell_rank(rows, s, ell)}/{s} "
              f"elapsed={time.time()-t0:.1f}s", flush=True)
    rank = fell_rank(rows, s, ell)
    # direct formulation: intersection of per-prime kernels = {0}
    inter = set(itertools.product(range(ell), repeat=s))
    for _, kernel in kernels:
        inter &= set(kernel)
    direct_sat = inter == {(0,) * s}
    print(f"stage {name} FINAL s={s} ell{ell}_rank={rank}/{s} "
          f"direct_kernel_intersection={sorted(inter)} "
          f"primes={used} skipped={skipped}", flush=True)
    assert direct_sat == (rank == s), (name, direct_sat, rank)
    return rank, rows, kernels, used


def main():
    rng = random.Random(SEED)
    # t8 span label re-asserted from exported Selmer coords (label only;
    # saturation computation below does not use it)
    from mumford_gap import Slice as GapSlice
    sl8 = GapSlice(8)
    print(f"label t8 kerDim={sl8.ker_dim} orbit_span={sl8.span_kernel} "
          f"gap={sl8.gap} d0_kernel={sl8.d0_coords} "
          f"orbit_kernel_D3_D5_D13_D15={sl8.orbit_kernel}", flush=True)
    assert (sl8.ker_dim, sl8.span_kernel, sl8.gap) == (3, 3, 0)
    # basis D0,D3,D5 kernel coords rank 3 (D3,D5 are orbit_kernel[0],[1])
    basis_coords = [sl8.d0_coords, sl8.orbit_kernel[0], sl8.orbit_kernel[1]]
    assert fell_rank(basis_coords, 3, 2) == 3, basis_coords
    print(f"label t8 basis_D0_D3_D5 kernel_coords={basis_coords} rank_f2=3",
          flush=True)

    rank_c13, rows_c13, kernels_c13, used_c13 = run_slice("C13", rng)
    # banked comparison (lane122 verify log): p=7 coords [(2,),(0,)],
    # p=19 coords [(0,1),(2,1)] -- basis-dependent, so compare the
    # basis-free kernel pattern: p=7 kernel = {e: e0=0}, p=19 kernel={0}
    # is NOT claimed; check only rank + p=7 D5-vanishing pattern.
    k7 = dict(kernels_c13)[7]
    print(f"compare C13 p7 direct_kernel={sorted(k7)} "
          f"banked_pattern_D5_coord0_D0_nonzero={sorted(k7)==[(0,0),(0,1),(0,2)]}",
          flush=True)

    rank_t8, rows_t8, kernels_t8, used_t8 = run_slice("t8", rng)

    # ---- mutations (each must be DETECTED) ----
    # M1: replace C13 D5 by 3*D5 -> e=(0,1) in every kernel, rank < 2
    t, ell, gens, _ = SLICES["C13"]
    mut_rows, mut_inter = [], set(itertools.product(range(ell), repeat=2))
    for p in used_c13:
        sp = SliceP(t, p)
        elems = [sp.gen_element(u, v) for _, u, v in gens]
        elems[1] = ell * elems[1]
        k, r, coords, kernel, _ = sylow_and_coords(sp, ell, elems, rng)
        for j in range(r):
            mut_rows.append([coords[i][j] for i in range(2)])
        mut_inter &= set(kernel)
    m1_rank = fell_rank(mut_rows, 2, ell)
    m1_detected = m1_rank < 2 and (0, 1) in mut_inter
    print(f"mutation M1 C13 D5->3*D5 rank={m1_rank}/2 "
          f"kernel_inter={sorted(mut_inter)} detected={int(m1_detected)}",
          flush=True)
    # M2: flip one coord entry in t8 rows -> predicted kernel pattern
    # must disagree with direct ellH-membership kernels
    def predicted_kernel(rows_):
        return {e for e in itertools.product(range(3), repeat=3)
                if all(sum(row[i] * e[i] for i in range(3)) % 3 == 0
                       for row in rows_)}
    direct_inter = set(itertools.product(range(3), repeat=3))
    for _, kernel in kernels_t8:
        direct_inter &= set(kernel)
    genuine_match = predicted_kernel(rows_t8) == direct_inter
    # search single-entry flips; a flip in a redundant row need not
    # change the kernel, so report how many flips are detectable
    # against the direct ellH-membership kernel and use the first.
    flips_total = flips_detectable = 0
    first_flip = None
    for i in range(len(rows_t8)):
        for j in range(3):
            for delta in (1, 2):
                mut = [row[:] for row in rows_t8]
                mut[i][j] = (mut[i][j] + delta) % 3
                flips_total += 1
                if predicted_kernel(mut) != direct_inter:
                    flips_detectable += 1
                    if first_flip is None:
                        first_flip = (i, j, delta)
    m2_detected = genuine_match and flips_detectable > 0
    print(f"mutation M2 t8 coord_flip genuine_match={int(genuine_match)} "
          f"flips_detectable={flips_detectable}/{flips_total} "
          f"first_detectable_flip(row,col,delta)={first_flip} "
          f"detected={int(m2_detected)}", flush=True)
    # M3: v mutation D5 v=1 -> v=2 breaks exact division u | v^2-f
    try:
        exact_division_check(13, [("D5mut", cyclo_small(5), [2])])
        m3_detected = False
    except AssertionError:
        m3_detected = True
    print(f"mutation M3 C13 D5 v=1->2 exact_division_fails="
          f"{int(m3_detected)} detected={int(m3_detected)}", flush=True)

    assert rank_c13 == 2 and m1_detected and m2_detected and m3_detected
    print(f"RESULT lane126_6_sat C13:s2,coleman_ell3,sat3={int(rank_c13==2)}"
          f"(rank{rank_c13}/2,primes{used_c13},sage_second_method=1) "
          f"t8:s3,coleman_ell3,sat3={int(rank_t8==3)}(rank{rank_t8}/3,"
          f"primes{used_t8},extension=1) mutations=3/3_detected "
          f"delta_paid=0 closes=0", flush=True)
    print("EXIT:0", flush=True)


if __name__ == "__main__":
    main()
