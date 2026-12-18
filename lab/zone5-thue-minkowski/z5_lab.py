#!/usr/bin/env python3
"""
Zone 5 (ell = 0) Thue-Minkowski & Biquadratic Coupling Lab.

Tests on every Zone 5 survivor y in [62, 600] passing Theorems Z5-1..Z5-4:
  1. Exact ell = 0 ideal hits (ord_Cl(A) = 8*m) via binary quadratic forms
     in O_y of discriminant Delta_y = -(y - 1)(3y + 1).
  2. Thue-Minkowski decomposition q^d * Psi = +- alpha * beta^d:
     - For every divisor d | 2m (d >= 3), compute exact reduced ideal Q ~ U^(2m/d)
       and norm q = N(Q). Check min_{d|2m} log(q)/log(y) to test whether q << y^eps
       is achievable.
     - Also scan ALL powers k in [1, 2m-1] for the smallest reduced norm q_min(U^k)
       and check whether smooth-norm / multi-ideal decompositions beat q ~ y.
  3. 2-adic, y-adic, and biquadratic Q(sqrt(y-1), sqrt(-(3y+1))) coupling tests:
     - Check if U^m capitulates in L = Q(sqrt(y-1), sqrt(-(3y+1))) (i.e. whether
       U^m is in the kernel of Cl(O_y) -> Cl(O_L), which is {1, [D]} or larger).
     - Compute exact (alpha, beta, q) for sample hits and inspect 2-adic / y-adic
       valuations and congruence constraints forced by Psi.y = +-1.
"""

import math
from math import gcd, isqrt, log

# ---------------------------------------------------------------------------
# Basic number theory helpers
# ---------------------------------------------------------------------------

def factorint(n: int) -> dict[int, int]:
    res: dict[int, int] = {}
    d = 2
    while d * d <= n:
        while n % d == 0:
            res[d] = res.get(d, 0) + 1
            n //= d
        d += 1 if d == 2 else 2
    if n > 1:
        res[n] = res.get(n, 0) + 1
    return res

def is_prime_power(n: int) -> bool:
    return len(factorint(n)) == 1

def passes_z5_1_2(y: int) -> bool:
    """Check even y >= 62, not prime power, Z5-1 (y+1) and Z5-2 (3y+1)."""
    if y < 62 or y % 2 != 0 or y % 3 == 1:
        return False
    if is_prime_power(y):
        return False
    # Z5-1: 9 does not divide y+1, and every prime q | y+1 has q=3 or q%3=1
    if (y + 1) % 9 == 0:
        return False
    for q in factorint(y + 1):
        if q != 3 and q % 3 != 1:
            return False
    # Z5-2: every prime q | 3y+1 has q%3=1
    for q in factorint(3 * y + 1):
        if q % 3 != 1:
            return False
    return True

def passes_z5_3(y: int, t: int) -> bool:
    """Check Theorem Z5-3 when y % 3 == 2."""
    if y % 3 != 2:
        return True
    if t % 2 == 0 or y % 9 == 8 or t % 3 == 0:
        return False
    return (((y + 1) // 3) * t) % 3 == 1

def coprime_splits(y: int) -> list[tuple[int, int]]:
    """Return all nontrivial coprime splits y = A * B with 1 < A < B."""
    primes = sorted(factorint(y).items())
    k = len(primes)
    splits = []
    for mask in range(1, (1 << k) - 1):
        A = 1
        for i in range(k):
            if (mask >> i) & 1:
                A *= primes[i][0] ** primes[i][1]
        B = y // A
        if A < B:
            splits.append((A, B))
    return splits

# ---------------------------------------------------------------------------
# Exact binary quadratic form arithmetic (negative discriminant D < 0)
# ---------------------------------------------------------------------------

def qform_reduce(a: int, b: int, c: int) -> tuple[int, int, int]:
    """Gauss reduction of positive definite binary quadratic form (a, b, c)."""
    while True:
        if a > c or (a == c and b < 0):
            a, b, c = c, -b, a
        if -a < b <= a:
            break
        # q = round(-b / (2a)) with tie breaking so -a < b' <= a
        q = (-b + a) // (2 * a)
        b_new = b + 2 * a * q
        c_new = a * q * q + b * q + c
        b, c = b_new, c_new
        if b_new == -a:
            b = a
    return (a, b, c)

def egcd(a: int, b: int) -> tuple[int, int, int]:
    if b == 0:
        return (abs(a), 1 if a >= 0 else -1, 0)
    g, x1, y1 = egcd(b, a % b)
    return (g, y1, x1 - (a // b) * y1)

def qform_compose(f1: tuple[int, int, int], f2: tuple[int, int, int], D: int) -> tuple[int, int, int]:
    """NUCOMP-free exact Dirichlet/Gauss composition of primitive forms of disc D."""
    a1, b1, c1 = f1
    a2, b2, c2 = f2
    s = (b1 + b2) // 2
    n = (b1 - b2) // 2
    g1, u1, v1 = egcd(a1, a2)
    # g1 = u1*a1 + v1*a2
    g, u2, v2 = egcd(g1, s)
    # g = u2*g1 + v2*s = u2*u1*a1 + u2*v1*a2 + v2*s
    # Need B congruent to b1 (mod 2 a1/g), b2 (mod 2 a2/g), and (b1*b2 + D)/2 ...
    # Standard Buell / Cohen Algorithm 5.4.7:
    # d = g, w = v2, y1 = u2*u1, y2 = u2*v1
    # A3 = (a1 * a2) // (g * g)
    # B3 = b2 + 2 * (a2 // g) * (u2 * v1 * n - v2 * c2)  -- wait, let's verify!
    # Check using exact CRT formula:
    # We have u1*a1 + v1*a2 = g1, and u2*g1 + v2*s = g.
    # Let mu = u2*u1*n - v2*c1? Let's derive cleanly:
    # We want B3 = b1 - 2*(a1//g)*k  such that:
    #   (1) B3 == b2 (mod 2*a2/g)  <=>  (a1/g)*k == n (mod a2/g)
    #   (2) B3^2 == D (mod 4*a1*a2/g^2)
    # Note: (b1 - 2*(a1/g)*k)^2 - D = 4*a1*c1 - 4*(a1/g)*b1*k + 4*(a1/g)^2*k^2
    # Dividing by 4*a1/g: g*c1 - b1*k + (a1/g)*k^2 == 0 (mod a2/g)
    # Wait: since (a1/g)*k == n (mod a2/g), substitute (a1/g)*k = n + t*(a2/g):
    # g*c1 - b1*k + n*k == g*c1 - (b1 - n)*k == g*c1 - s*k (mod a2/g)? No: b1 - n = s!
    # YES! b1 - n = (b1 + b2)/2 = s!
    # So we need simultaneously:
    #   (a1/g) * k == n (mod a2/g)
    #   s * k      == g * c1 (mod a2/g)  -- wait: g*c1 - s*k == 0 (mod a2/g)?
    # Check: (a1/g)*k == n (mod a2/g) => multiply by u2*u1:
    #   u2*u1*(a1/g)*k == u2*u1*n (mod a2/g)
    # And s*k == g*c1 (mod a2/g)? Wait: (4*a1*c1 - 4*(a1/g)*b1*k + 4*(a1/g)^2*k^2) / (4*a1/g)
    #   = g*c1 - b1*k + (a1/g)*k^2
    # Wait: s*k == c1*g (mod a2/g) only needs to hold mod a2/g!
    # Wait: u2*(u1*a1 + v1*a2) + v2*s = g => u2*u1*(a1/g) + v2*(s/g) == 1 (mod a2/g)!
    # Multiply by k: k == u2*u1*n + v2*c1 (mod a2/g)!!
    a1g = a1 // g
    a2g = a2 // g
    k = (u2 * u1 * n + v2 * c1) % a2g
    A3 = a1g * a2g
    B3 = b1 - 2 * a1g * k
    C3 = (B3 * B3 - D) // (4 * A3)
    assert (B3 * B3 - D) == 4 * A3 * C3, f"Composition failed: {f1}, {f2}, D={D}"
    return qform_reduce(A3, B3, C3)

def qform_pow(f: tuple[int, int, int], e: int, D: int) -> tuple[int, int, int]:
    id_form = qform_reduce(1, 1, (1 - D) // 4)
    if e < 0:
        f = qform_reduce(f[0], -f[1], f[2])
        e = -e
    res = id_form
    base = f
    while e > 0:
        if e & 1:
            res = qform_compose(res, base, D)
        base = qform_compose(base, base, D)
        e >>= 1
    return res

def qform_order(f: tuple[int, int, int], D: int, max_ord: int = 50000) -> int:
    id_form = qform_reduce(1, 1, (1 - D) // 4)
    cur = id_form
    for k in range(1, max_ord + 1):
        cur = qform_compose(cur, f, D)
        if cur == id_form:
            return k
    return -1

def form_for_split(y: int, A: int) -> tuple[int, int, int]:
    """
    Ideal above A dividing y in O_y (disc D = -(y-1)(3y+1)).
    Since (y+1)^2 - D = 4*y^2 and A | y, b = y+1 satisfies b^2 == D (mod 4*A),
    and gcd(A, y+1, y^2/A) = 1.
    """
    D = -(y - 1) * (3 * y + 1)
    b = y + 1
    c = (b * b - D) // (4 * A)
    assert (b * b - D) == 4 * A * c
    return qform_reduce(A, b, c)

def divisors(n: int) -> list[int]:
    divs = []
    d = 1
    while d * d <= n:
        if n % d == 0:
            divs.append(d)
            if d * d != n:
                divs.append(n // d)
        d += 1
    return sorted(divs)

# ---------------------------------------------------------------------------
# Main Zone 5 Lab
# ---------------------------------------------------------------------------

def main():
    Y_MAX = 600
    survivors = [y for y in range(62, Y_MAX + 1) if passes_z5_1_2(y)]
    print(f"Zone 5 base survivors in [62, {Y_MAX}] after Z5-1 & Z5-2: {len(survivors)} / {(Y_MAX - 62)//2 + 1} even bases")

    hits = []
    for y in survivors:
        D = -(y - 1) * (3 * y + 1)
        id_form = qform_reduce(1, 1, (1 - D) // 4)
        D_form = qform_reduce(y - 1, y - 1, y)
        # Verify Z5-4: Y ~ D
        Y_form = form_for_split(y, y)
        assert Y_form == D_form, f"Z5-4 check failed at y={y}: Y={Y_form}, D={D_form}"
        assert qform_compose(D_form, D_form, D) == id_form

        for A, B in coprime_splits(y):
            fA = form_for_split(y, A)
            ordA = qform_order(fA, D)
            assert ordA > 0
            if ordA % 8 != 0:
                continue
            m = ordA // 8
            # Check if A^(4m) == D_form (the actual H2 class-group hit!)
            if qform_pow(fA, 4 * m, D) != D_form:
                continue
            if not passes_z5_3(y, m):
                continue
            # U = A * B^{-1} = A^2 * Y^{-1} = A^2 * D
            fU = qform_compose(qform_compose(fA, fA, D), D_form, D)
            # Check D * U^(2m) == 1
            assert qform_compose(D_form, qform_pow(fU, 2 * m, D), D) == id_form
            # Check whether U^m has order 4 (always true since U^(2m) = D has order 2!)
            hits.append((y, A, B, m, D, fA, fU, D_form))

    print(f"Total ell=0 hits (passing Z5-1..Z5-4, all m >= 1): {len(hits)}")
    z5_hits = [h for h in hits if h[3] >= 6]
    print(f"Zone 5 ell=0 hits (m >= 6): {len(z5_hits)}\n")

    # -----------------------------------------------------------------------
    # TEST 1: Thue-Minkowski norm q = N(Q) for Q ~ U^(2m/d) over d | 2m (d >= 3)
    # -----------------------------------------------------------------------
    print("=" * 78)
    print("TEST 1: Thue-Minkowski q = N(Q) for Q ~ U^(2m/d), d | 2m, d >= 3 (m >= 6)")
    print("=" * 78)
    min_ratio_d = 999.0
    min_ratio_d_info = None
    min_ratio_all_k = 999.0
    min_ratio_all_k_info = None
    best_per_hit_ratios = []
    all_k_best_ratios = []

    print(f"{'y':>4} {'A':>4} {'B':>4} {'m':>3} | {'best_d':>6} {'q(d)':>6} {'logq/logy':>9} | {'best_k':>6} {'q_min':>6} {'logq_min/logy':>13} | {'ord(U)':>6}")
    print("-" * 78)
    for (y, A, B, m, D, fA, fU, D_form) in z5_hits:
        divs = [d for d in divisors(2 * m) if d >= 3]
        best_d, best_q = None, None
        for d in divs:
            Q = qform_pow(fU, (2 * m) // d, D)
            q = Q[0]
            if best_q is None or q < best_q:
                best_q = q
                best_d = d
        ratio_d = log(best_q) / log(y)
        best_per_hit_ratios.append(ratio_d)
        if ratio_d < min_ratio_d:
            min_ratio_d = ratio_d
            min_ratio_d_info = (y, A, B, m, best_d, best_q)

        # Now scan ALL k in [1, 4m-1] (excluding k = 0, 2m where q = 1, y-1)
        best_k, best_qk = None, None
        for k in range(1, 2 * m):
            Q = qform_pow(fU, k, D)
            q = Q[0]
            if best_qk is None or q < best_qk:
                best_qk = q
                best_k = k
        ratio_k = log(best_qk) / log(y)
        all_k_best_ratios.append(ratio_k)
        if ratio_k < min_ratio_all_k:
            min_ratio_all_k = ratio_k
            min_ratio_all_k_info = (y, A, B, m, best_k, best_qk)

        ordU = qform_order(fU, D)
        if len(z5_hits) <= 45 or y <= 300:
            print(f"{y:>4} {A:>4} {B:>4} {m:>3} | {best_d:>6} {best_q:>6} {ratio_d:>9.4f} | {best_k:>6} {best_qk:>6} {ratio_k:>13.4f} | {ordU:>6}")

    print("-" * 78)
    print(f"Summary across {len(z5_hits)} Zone 5 (m >= 6) hits in [62, {Y_MAX}]:")
    print(f"  Divisor d | 2m (d >= 3):  min(log q / log y) = {min_ratio_d:.4f} at {min_ratio_d_info}")
    print(f"                            median             = {sorted(best_per_hit_ratios)[len(best_per_hit_ratios)//2]:.4f}")
    print(f"                            max                = {max(best_per_hit_ratios):.4f}")
    print(f"  All powers k in [1,2m-1]: min(log q / log y) = {min_ratio_all_k:.4f} at {min_ratio_all_k_info}")
    print(f"                            median             = {sorted(all_k_best_ratios)[len(all_k_best_ratios)//2]:.4f}")
    print(f"                            max                = {max(all_k_best_ratios):.4f}")

    # Check specifically the largest-divisor choice d = 2m (Q ~ U) and d = m (Q ~ U^2)
    print("\nBreakdown by divisor type across Zone 5 hits:")
    q_U_ratios = []
    q_U2_ratios = []
    for (y, A, B, m, D, fA, fU, D_form) in z5_hits:
        q_U = fU[0]
        q_U2 = qform_compose(fU, fU, D)[0]
        q_U_ratios.append(log(q_U) / log(y))
        q_U2_ratios.append(log(q_U2) / log(y))
    print(f"  d = 2m (Q ~ U):   min = {min(q_U_ratios):.4f}, median = {sorted(q_U_ratios)[len(q_U_ratios)//2]:.4f}, max = {max(q_U_ratios):.4f}")
    print(f"  d = m  (Q ~ U^2): min = {min(q_U2_ratios):.4f}, median = {sorted(q_U2_ratios)[len(q_U2_ratios)//2]:.4f}, max = {max(q_U2_ratios):.4f}")

    # -----------------------------------------------------------------------
    # TEST 2: Check smooth-norm / prime-factorization of q = N(Q) for Q ~ U^k
    #         AND check whether q = N(Q) is ever O(1) or forced by A, B!
    # -----------------------------------------------------------------------
    print("\n" + "=" * 78)
    print("TEST 2: Why is q = N(U^k) small for some k? Checking A, B, and smooth norms")
    print("=" * 78)
    small_q_cases = []
    for (y, A, B, m, D, fA, fU, D_form) in z5_hits:
        # Note: U = A * B^{-1}, so A | y and B | y are ALREADY ideals of norm A, B!
        # Wait: A^2 ~ U * D, so norm(A) = A <= sqrt(y) ALWAYS!
        # Check if best_q is just A^2, A, B, or a genuine small prime!
        divs = [d for d in divisors(2 * m) if d >= 3]
        for d in divs:
            Q = qform_pow(fU, (2 * m) // d, D)
            q = Q[0]
            if log(q) / log(y) < 0.45:
                small_q_cases.append((y, A, B, m, d, q, factorint(q)))
    print(f"Divisor cases with log(q)/log(y) < 0.45: {len(small_q_cases)} / {sum(len([d for d in divisors(2*h[3]) if d>=3]) for h in z5_hits)}")
    for c in small_q_cases[:15]:
        print(" ", c)

    # Check A itself! Remember U^(2m) = A^(4m) = D!
    # So we can ALSO decompose using A instead of U:
    # A^(4m) = D => for d | 4m, Q_A ~ A^(4m/d) has norm q_A!
    # In particular for d = 4m, Q_A = A has norm A <= sqrt(y) ALWAYS!!
    print("\n" + "=" * 78)
    print("TEST 2B: Using A^(4m) = D directly (d = 4m => Q = A has norm A < sqrt(y)!)")
    print("=" * 78)
    print("WAIT: For A < B with A*B = y, N(A) = A < y^(1/2) ALWAYS!")
    print("Check N(Q) for Q ~ A^(4m/d) vs Q ~ U^(2m/d):")
    a_ratios = [log(h[1]) / log(h[0]) for h in z5_hits]
    print(f"  At d = 4m (Q = A): min(log A / log y) = {min(a_ratios):.4f}, median = {sorted(a_ratios)[len(a_ratios)//2]:.4f}, max = {max(a_ratios):.4f}")
    # Check what happens in Matveev when Q = A (norm A, d = 4m):
    # alpha generates D * A^(4m) = (Psi)!! Wait: that's the TRIVIAL decomposition (beta = 1)!
    # What if d = 2m (Q = A^2 ~ U * D)? Norm <= A^2!
    # What if d = 4 (Q = A^m)? Norm q <= y.

    # -----------------------------------------------------------------------
    # TEST 3: Biquadratic field L = Q(sqrt(y-1), sqrt(-(3y+1))) coupling
    # -----------------------------------------------------------------------
    print("\n" + "=" * 78)
    print("TEST 3: Biquadratic Q(sqrt(y-1), sqrt(-(3y+1))) & Genus/Capitulation Test")
    print("=" * 78)
    # In O_y, the genus characters correspond to primes dividing D = -(y-1)(3y+1).
    # Note: y-1 and 3y+1 are coprime (gcd(y-1, 3y+1) = gcd(y-1, 4) = 1 since y even).
    # In L = Q(sqrt(y-1), sqrt(-(3y+1))), the ideal D (norm y-1) capitulates: D*O_L = (sqrt(y-1)).
    # Since [L : K] = 2 and K = Q(sqrt(-(y-1)(3y+1))), by Hilbert 94 / genus theory,
    # the capitulation kernel ker(Cl(O_y) -> Cl(O_L)) has size 2 (generated by [D])
    # when the fundamental unit eps_+ of Q(sqrt(y-1)) has norm +1 (which is ALWAYS true
    # for y even >= 62 since y - 1 == 1 or 3 mod 4; wait: y even => y-1 odd!).
    # Wait: check whether N(eps_+) = +1 or -1 for Q(sqrt(y-1)) on our Zone 5 survivors!
    def pell_neg_solvable(d_val: int) -> tuple[bool, int]:
        """Continued fraction period length of sqrt(d_val). Odd period <=> x^2 - d*y^2 = -1 solvable."""
        a0 = isqrt(d_val)
        if a0 * a0 == d_val:
            return (False, 0)
        m, d, a = 0, 1, a0
        period = 0
        while True:
            m = d * a - m
            d = (d_val - m * m) // d
            a = (a0 + m) // d
            period += 1
            if a == 2 * a0:
                break
        return (period % 2 == 1, period)

    neg_pell_yes = 0
    neg_pell_no = 0
    seen_y = set()
    for (y, A, B, m, D, fA, fU, D_form) in z5_hits:
        if y in seen_y:
            continue
        seen_y.add(y)
        solv, per = pell_neg_solvable(y - 1)
        if solv:
            neg_pell_yes += 1
        else:
            neg_pell_no += 1
    print(f"Distinct Zone 5 bases with hits (y <= {Y_MAX}): {len(seen_y)}")
    print(f"  N(eps_+) = -1 in Q(sqrt(y-1)) (odd CF period):  {neg_pell_yes}")
    print(f"  N(eps_+) = +1 in Q(sqrt(y-1)) (even CF period): {neg_pell_no}")

    # Check genus character of Q = U^(2m/d) with respect to (y-1) and (3y+1)!
    # Since Q^d ~ D * U^(2m) = 1? No, D * Q^d = (alpha), so N(alpha) = (y-1) * q^d.
    # For odd d, [Q]^d = [D], so for EVERY genus character chi of Cl(O_y):
    #   chi(Q) = chi(Q)^d = chi(D)!
    # For even d, [Q]^d = [D] forces chi(D) = chi(Q)^d = +1 for ALL genus characters chi!
    # WAIT A SECOND!! CHECK THAT!!
    # Is chi(D) = +1 for all genus characters chi of Cl(O_y)??
    # Let's compute the Kronecker symbol chi_p(D) for primes p | (3y+1) and p | (y-1)!
    even_m_hits = [h for h in z5_hits if h[3] % 2 == 0]
    odd_m_hits = [h for h in z5_hits if h[3] % 2 == 1]
    print(f"\nParity of m among Zone 5 hits: even m = {len(even_m_hits)}, odd m = {len(odd_m_hits)}")
    print("Note: D = A^(4m) is ALWAYS a 4th power in Cl(O_y), so chi(D) = +1 for ALL genus")
    print("characters chi of Cl(O_y)! Let's verify what genus condition chi_p(D) = +1 forces on y!")
    # For any odd prime p | (3y+1): D_form = (y-1, y-1, y), so it represents y-1!
    # Thus chi_p(D) = ((y-1)/p) = ((-4/3)/p) = (-3/p)!!
    # And (-3/p) = +1 <=> p == 1 (mod 3), WHICH IS LITERALLY THEOREM Z5-2!!
    # What about odd primes p | (y-1)??
    # D_form = (y-1, y-1, y) represents y!
    # So for any odd prime p | (y-1), chi_p(D) = (y/p) = (1/p) = +1 AUTOMATICALLY!
    # What about 2-adic genus character? D_y = -(y-1)(3y+1) == 1 (mod 8), so no 2-adic genus character!
    print("  -> For p | (3y+1): chi_p(D) = ((y-1)/p) = (-3/p) = +1  <=>  p == 1 (mod 3) [Theorem Z5-2!]")
    print("  -> For p | (y-1):  chi_p(D) = (y/p) = (1/p) = +1 always.")
    print("  -> Wait: what about 4-rank / Redei symbol? Since D = A^(4m), [D] is a 4th power,")
    print("     so for EVERY prime p | (3y+1), NOT ONLY is (-3/p) = +1, wait: does A^(2m) have")
    print("     chi_p(A^(2m)) = +1, and what about chi_p(A)?")
    # Check chi_p(A) for p | (y-1) and p | (3y+1) across our hits!
    chi_A_triv = 0
    chi_A_nontriv = 0
    for (y, A, B, m, D, fA, fU, D_form) in z5_hits:
        # Check if (A/p) = +1 for all odd p | (y-1) and (3y+1)
        all_plus = True
        for p in set(factorint(y - 1)) | set(factorint(3 * y + 1)):
            if p == 2:
                continue
            if pow(A % p, (p - 1) // 2, p) != 1:
                all_plus = False
                break
        if all_plus:
            chi_A_triv += 1
        else:
            chi_A_nontriv += 1
    print(f"  Among {len(z5_hits)} Zone 5 hits: A in principal genus = {chi_A_triv}, A outside principal genus = {chi_A_nontriv}")

if __name__ == "__main__":
    main()
