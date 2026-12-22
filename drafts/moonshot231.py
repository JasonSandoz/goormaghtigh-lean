#!/usr/bin/env python3
"""Moonshot231: Weil pairing / Tate module / 2-adic Galois image constraints.

Question: can Galois-image constraints on V = J_t[2] (equivalently the mod-2
reduction of the Tate module T_2 J_t, with its Weil pairing) force the
missing Selmer class at C19 (span 5/6, gap c5+c6=1) or t12 (span 5/7,
gap 2), or give a rank bound?  Span/gap numbers are inputs from the lane
brief / lane115 notes (GRH-conditional kernels; C19 isoUsed=1,
kerDimUpper=7); they are NOT recomputed here.

Pre-registered LIVE criterion (any one suffices):
  (a) Gal(f_t) is a proper subgroup of S_{2t-1} (extra image structure), or
  (b) End_{Gal}(V) strictly larger than F2 (extra invariant endomorphism /
      idempotent mod 2), or
  (c) Gal-invariant alternating forms on V of dimension > 1 (a second
      pairing beyond Weil), or H^0(Gal, V) != 0 (invariant functional), or
  (d) alternating-form (Cassels-Tate parity) constraints on the quotient
      kernel/span exclude the "missing class is Sha" model at both slices
      without extra input (delta_class / Q = 0).
Otherwise KILLED: the image is maximal and carries no constraint beyond
the Weil pairing already encoded in the descent.

Method, exact throughout:
  1. f_t(y) = 1 + 4y + ... + 4y^{2t-1} (mumford_gap.f_coeffs), degree
     n = 2t-1 (prime at t=12,19).  C_t: X^2 = f_t(y), genus g = t-1,
     branch points = n finite roots + infinity.  J_t[2] = {even subsets
     of the 2t branch points} / complementation, dim 2g = n-1, Galois
     acting by permuting the finite roots (infinity fixed); Weil pairing
     <A,B> = |A cap B| mod 2.
  2. Gal(f_t) = S_n certified by mod-p factorisation types (sympy,
     exact over GF(p); exponent 1 everywhere => p unramified, degrees =
     Frobenius cycle type) + Jordan's theorem: a primitive subgroup of
     S_n containing an ell-cycle, ell prime <= n-3, is A_n or S_n.
     Primitivity: an n-cycle with n prime.  The ell-cycle is obtained by
     powering: type [ell, k] with gcd(k,ell)=1 gives g^k an ell-cycle.
     An odd Frobenius excludes A_n.
       t12 n=23: p=17 [23]; p=13 [19,4] -> 19-cycle; p=7 [17,6] odd.
       t19 n=37: p=457 [37]; p=311 [31,6] -> 31-cycle; p=7 [18,16,2,1] odd.
  3. V as F2[S_n]-module in basis e_i = {i, infinity}, i=0..n-2
     (e_{n-1} := {n-1,inf} = sum of all e_i).  Adjacent transpositions
     s_0..s_{n-2} generate.  s_0..s_{n-3} permute the basis as S_{n-1},
     forcing any commutant element to aI + cJ and any invariant bilinear
     form to diag a / off-diag c (orbits on matrix entries); the four
     shapes are then tested against all generators exactly.
  4. Alternating forms on F2^d for d = gap (1 at C19, 2 at t12)
     enumerated: Cassels-Tate parity model check.
No Lean, no git.  Light: sympy GF factorisation at 6 primes + F2 linear
algebra on <=36-dim spaces.
"""
import math
from math import gcd

from sympy import GF, Poly, factor_list, isprime, symbols

Y = symbols("y")

# t -> (span, kernel_dim_computed, [(prime, expected factor degrees, role)])
SLICES = {
    12: (5, 7, [(17, [23], "n-cycle"), (13, [19, 4], "ell-cycle"),
                 (7, [17, 6], "odd")]),
    19: (5, 6, [(457, [37], "n-cycle"), (311, [31, 6], "ell-cycle"),
                 (7, [18, 16, 2, 1], "odd")]),
}


def factor_degrees(t, p):
    f = 1 + sum(4 * Y ** i for i in range(1, 2 * t))
    fac = factor_list(Poly(f, Y, domain=GF(p)))[1]
    assert all(e == 1 for _, e in fac), (t, p, "ramified: exponent > 1")
    return sorted((q.degree() for q, _ in fac), reverse=True)


def rank_masks(cols):
    basis, r = {}, 0
    for c in cols:
        x = c
        while x:
            piv = x.bit_length() - 1
            if piv in basis:
                x ^= basis[piv]
            else:
                basis[piv] = x
                r += 1
                break
    return r


def matvec(cols, v):
    r = 0
    while v:
        b = v & -v
        r ^= cols[b.bit_length() - 1]
        v ^= b
    return r


def action_cols(perm, n):
    """Columns = images of e_i={i,inf}, i<n-1; {n-1,inf} = sum of all e_i."""
    m = n - 1
    return [((1 << m) - 1) if perm[i] == n - 1 else (1 << perm[i])
            for i in range(m)]


def pair(x, y):
    """Weil pairing in e-basis: <e_i,e_j> = 1 iff i != j.
    x^T(J+I)y = (sum x)(sum y) + x.y over F2."""
    return ((bin(x).count("1") & 1) & (bin(y).count("1") & 1)) ^ \
        (bin(x & y).count("1") & 1)


def alternating_forms(d):
    """All alternating F2-matrices on F2^d; return (total, nondegenerate)."""
    pairs = [(i, j) for i in range(d) for j in range(i + 1, d)]
    total = nondeg = 0
    for mask in range(1 << len(pairs)):
        cols = [0] * d
        for k, (i, j) in enumerate(pairs):
            if mask >> k & 1:
                cols[j] |= 1 << i
                cols[i] |= 1 << j
        total += 1
        if rank_masks(cols) == d:
            nondeg += 1
    return total, nondeg


def main():
    live_reasons = []
    for t, (span, ker, certs) in sorted(SLICES.items()):
        n, g, m = 2 * t - 1, t - 1, 2 * t - 2
        gap = ker - span
        assert isprime(n) and m == 2 * g
        print(f"t={t} n={n} g={g} dimV={m} span={span}/{ker} gap={gap}")

        # --- 1. Galois group certificates ---
        for p, expected, role in certs:
            degs = factor_degrees(t, p)
            assert degs == expected, (t, p, degs, expected)
            assert sum(degs) == n
            print(f"  cert p={p} degs={degs} role={role}")
            if role == "ell-cycle":
                ell, k = degs
                assert isprime(ell) and ell <= n - 3 and gcd(k, ell) == 1
                print(f"    g^{k} is a {ell}-cycle (prime <= n-3={n-3})")
            if role == "odd":
                assert (n - len(degs)) % 2 == 1, "Frobenius must be odd"
        print(f"  Jordan + odd => Gal(f_{t}) = S_{n} (maximal permutation)")

        # --- 2. V as F2[S_n]-module ---
        gens = []
        for i in range(n - 1):
            perm = list(range(n))
            perm[i], perm[i + 1] = perm[i + 1], perm[i]
            gens.append(action_cols(perm, n))
        # s_0..s_{n-3} permute the e-basis (forces commutant/form shapes)
        for s in gens[:m - 1]:
            assert sorted(s) == [1 << i for i in range(m)]
        # Weil pairing invariant + nondegenerate
        for s in gens:
            for i in range(m):
                for j in range(m):
                    assert pair(matvec(s, 1 << i), matvec(s, 1 << j)) == \
                        pair(1 << i, 1 << j)
        pairing_rank = rank_masks([((1 << m) - 1) ^ (1 << i)
                                   for i in range(m)])
        assert pairing_rank == m
        # H^0(Gal, V): common fixed vectors
        rows = []
        for s in gens:
            for i in range(m):
                row = 0
                for j in range(m):
                    if s[j] >> i & 1:
                        row |= 1 << j
                rows.append(row ^ (1 << i))
        h0 = m - rank_masks(rows)
        # commutant shapes aI + cJ; invariant bilinear shapes diag a/off c
        comm, inv_bilin, inv_alt = [], [], []
        for a in (0, 1):
            for c in (0, 1):
                acols = [(a << i) ^ (c * ((1 << m) - 1)) for i in range(m)]
                if all(matvec(acols, matvec(s, 1 << i)) ==
                       matvec(s, matvec(acols, 1 << i))
                       for s in gens for i in range(m)):
                    comm.append((a, c))
                bcols = [(a << i) ^ (c * (((1 << m) - 1) ^ (1 << i)))
                         for i in range(m)]
                if all((bin(matvec(s, 1 << i) &
                             matvec(bcols, matvec(s, 1 << j))).count("1")
                        & 1) ==
                       (bin((1 << i) & matvec(bcols, 1 << j)).count("1")
                        & 1)
                       for s in gens for i in range(m) for j in range(m)):
                    inv_bilin.append((a, c))
                    if a == 0:
                        inv_alt.append((a, c))
        # faithfulness: transposition and 3-cycle act nontrivially, so
        # kernel (normal in S_n) is neither S_n nor A_n => image = S_n.
        ident = [1 << i for i in range(m)]
        cyc3 = list(range(n))
        cyc3[0], cyc3[1], cyc3[2] = 1, 2, 0
        assert gens[0] != ident and action_cols(cyc3, n) != ident
        transp_rank = rank_masks([gens[0][i] ^ (1 << i) for i in range(m)])
        sp_order = (1 << (g * g))
        for i in range(1, g + 1):
            sp_order *= (1 << (2 * i)) - 1
        print(f"  pairing_rank={pairing_rank}/{m} H0={h0} "
              f"commutant={comm} inv_bilinear={inv_bilin} "
              f"inv_alternating={inv_alt}")
        print(f"  image=S_{n} order={n}! log2={math.log2(math.factorial(n)):.1f} "
              f"vs |Sp_{m}(F2)| log2={math.log2(sp_order):.1f}; "
              f"transposition rank(S+I)={transp_rank} (a transvection)")
        assert h0 == 0 and comm == [(0, 0), (1, 0)]
        assert inv_bilin == [(0, 0), (0, 1)] and inv_alt == [(0, 0), (0, 1)]
        if len(comm) > 2 or len(inv_alt) > 2 or h0 > 0:
            live_reasons.append(f"t{t}: extra invariant structure")

        # --- 3. Cassels-Tate parity on quotient kernel/span ---
        total, nondeg = alternating_forms(gap)
        print(f"  quotient dim={gap}: alternating forms total={total} "
              f"nondegenerate={nondeg}")
        if gap == 1:
            # Only zero form: parity would force missing=point IF the
            # computed kernel were the true Selmer group (Q=0).  It is
            # not known: delta_paid=0 here, kernel GRH-conditional.
            # Model S (missing in Sha + one uncomputed Q direction,
            # quotient F2^2 symplectic) and Model P (missing is a point,
            # quotient 0) share identical image/pairing data.
            t2, nd2 = alternating_forms(2)
            print(f"    gap1 parity needs Q=0 (unpaid); with one extra Q "
                  f"direction quotient dim=2: forms={t2} nondeg={nd2} "
                  f"-> Sha model exists, point model exists: undecided")
            assert (total, nondeg) == (1, 0) and (t2, nd2) == (2, 1)
        else:
            assert gap == 2 and (total, nondeg) == (2, 1)
            print("    gap2: nondegenerate alternating form exists -> "
                  "both missing classes can be Sha; point model also "
                  "exists: undecided")

    verdict = "LIVE" if live_reasons else "KILLED"
    print(f"RESULT moonshot231 gal_t12=S23 gal_t19=S37 commutant_dim=1 "
          f"inv_alternating_dim=1 H0=0 pairing=Weil_only "
          f"c19_gap1_parity_needs_Q0=1 t12_gap2_sha_model=1 "
          f"live_reasons={live_reasons} verdict={verdict} "
          f"span_c19=5/6 span_t12=5/7 delta_paid=0 closes=0")


if __name__ == "__main__":
    main()
