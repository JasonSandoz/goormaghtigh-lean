#!/usr/bin/env python3
"""
Second-stage Zone 5 Lab:
1. Compute exact generators Psi, alpha, beta in O_y = Z[(1 + sqrt(D))/2]
   for q^d * Psi = +- alpha * beta^d on sample Zone 5 (m >= 6) hits.
2. Check 2-adic and y-adic congruences on alpha, beta, q and test whether
   the biquadratic lift to L = Q(sqrt(y-1), sqrt(-(3y+1))) produces any
   independent relation beyond N(Psi) = (y-1)*y^(2m).
3. Test 2-ideal / smooth-norm relations in Cl(O_y) for the worst balanced hits
   (e.g. y=380, 552, 596, 600) to see if Matveev's bound can ever beat -m*log(y).
"""

import math
from math import gcd, isqrt, log
from z5_lab import (
    factorint, passes_z5_1_2, passes_z5_3, coprime_splits,
    qform_reduce, qform_compose, qform_pow, qform_order, form_for_split, divisors
)

# ---------------------------------------------------------------------------
# Exact ideal arithmetic in O_y = Z[w], w^2 - w + s = 0, s = (1 - D)/4
# An ideal I is represented by HNF basis [a, b + c*w] with c | a, c | b,
# or simply primitive ideal [a, b + w] (c = 1) with a | N(b + w).
# ---------------------------------------------------------------------------

def o_mul(x1, y1, x2, y2, s):
    # (x1 + y1*w)(x2 + y2*w) with w^2 = w - s
    return (x1 * x2 - s * y1 * y2, x1 * y2 + y1 * x2 + y1 * y2)

def o_norm(x, y, s):
    return x * x + x * y + s * y * y

def o_conj(x, y):
    return (x + y, -y)

def ideal_mul_hnf(I1, I2, s):
    """Multiply two ideals given as 2x2 Z-bases [(a1,b1), (a2,b2)] in Z[w] -> reduced 2-basis."""
    vecs = []
    for (x1, y1) in I1:
        for (x2, y2) in I2:
            vecs.append(o_mul(x1, y1, x2, y2, s))
    # Reduce 4 vectors in Z^2 to HNF [(a, 0), (b, c)] with c > 0, a > 0, 0 <= b < a
    # First get gcd of y-coords
    c = 0
    for (_, y) in vecs:
        c = gcd(c, y)
    # Use extended gcd to form a vector with y = c
    cur_x, cur_y = vecs[0]
    for (vx, vy) in vecs[1:]:
        if vy == 0:
            continue
        g = gcd(abs(cur_y), abs(vy))
        # Solve u*cur_y + v*vy = g
        # Simple iterative egcd:
        a, b = cur_y, vy
        u0, u1 = 1, 0
        v0, v1 = 0, 1
        while b != 0:
            q = a // b
            a, b = b, a - q * b
            u0, u1 = u1, u0 - q * u1
            v0, v1 = v1, v0 - q * v1
        if a < 0:
            a, u0, v0 = -a, -u0, -v0
        cur_x, cur_y = u0 * cur_x + v0 * vx, a
    assert cur_y == c
    # Now eliminate y from all vecs to get gcd of x-coords
    a_val = 0
    for (vx, vy) in vecs:
        q = vy // c
        a_val = gcd(a_val, abs(vx - q * cur_x))
    b_val = cur_x % a_val
    return ((a_val, 0), (b_val, c))

def ideal_div_int(I, k):
    (a, z), (b, c) = I
    assert a % k == 0 and b % k == 0 and c % k == 0
    return ((a // k, 0), (b // k, c // k))

def ideal_gauss_min(I, s):
    """Find shortest nonzero vector in 2D lattice I under norm x^2 + x*y + s*y^2."""
    u = I[0]
    v = I[1]
    def dot(p, q):
        # 2 * Re(p * conj(q)) = 2*p0*q0 + p0*q1 + p1*q0 + 2*s*p1*q1
        return 2 * p[0] * q[0] + p[0] * q[1] + p[1] * q[0] + 2 * s * p[1] * q[1]
    while True:
        nu = o_norm(u[0], u[1], s)
        nv = o_norm(v[0], v[1], s)
        if nv < nu:
            u, v = v, u
            nu, nv = nv, nu
        # Nearest integer to dot(u, v) / (2 * nu)
        num = dot(u, v)
        den = 2 * nu
        q = (num + den // 2) // den if num >= 0 else -((-num + den // 2) // den)
        if q == 0:
            break
        v_new = (v[0] - q * u[0], v[1] - q * u[1])
        if o_norm(v_new[0], v_new[1], s) >= nv:
            break
        v = v_new
    return u

def ideal_pow_hnf(I, e, s):
    res = ((1, 0), (0, 1))
    base = I
    while e > 0:
        if e & 1:
            res = ideal_mul_hnf(res, base, s)
        base = ideal_mul_hnf(base, base, s)
        e >>= 1
    return res

def ideal_for_qform(a, b, s):
    """Convert form (a, b, c) with b odd to ideal [a, (b-1)/2 + w] in Z[w]."""
    assert (b - 1) % 2 == 0
    return ((a, 0), (((b - 1) // 2) % a, 1))

def main():
    test_cases = [
        (66, 6, 11, 9),
        (126, 7, 18, 6),
        (132, 4, 33, 8),
        (380, 5, 76, 19),
        (596, 4, 149, 7),
        (600, 8, 75, 13),
    ]

    print("=" * 78)
    print("STAGE 2A: Exact (alpha, beta, q) in q^d * Psi = +- alpha * beta^d")
    print("=" * 78)
    for (y, A, B, m) in test_cases:
        D = -(y - 1) * (3 * y + 1)
        s = (1 - D) // 4
        D_form = qform_reduce(y - 1, y - 1, y)
        fA = form_for_split(y, A)
        fU = qform_compose(qform_compose(fA, fA, D), D_form, D)

        # Build exact ideals in Z[w]:
        # D_id = [y-1, (y-2)/2 + w]? Wait: D_form = (y-1, y-1, y), b = y-1 is odd!
        I_D = ideal_for_qform(y - 1, y - 1, s)
        # Verify N(b + w) divisible by y-1:
        assert o_norm(I_D[1][0], 1, s) % (y - 1) == 0
        # A_id = [A, y/2 + w] since (y+1 - 1)/2 = y/2
        I_A = ((A, 0), ((y // 2) % A, 1))
        assert o_norm(I_A[1][0], 1, s) % A == 0
        # B_bar_id = [B, (-y-1 - 1)/2 + w] = [B, (-y/2 - 1) + w]
        I_Bbar = ((B, 0), ((-y // 2 - 1) % B, 1))
        assert o_norm(I_Bbar[1][0], 1, s) % B == 0
        I_U = ideal_mul_hnf(I_A, I_Bbar, s)
        assert I_U[0][0] == y and I_U[1][1] == 1

        # Pick best divisor d | 2m (d >= 3)
        divs = [d for d in divisors(2 * m) if d >= 3]
        best_d, best_Q = min(((d, qform_pow(fU, (2 * m) // d, D)) for d in divs), key=lambda t: t[1][0])
        q = best_Q[0]
        I_Q = ideal_for_qform(best_Q[0], best_Q[1], s)
        I_Qbar = ideal_for_qform(best_Q[0], -best_Q[1], s)

        # Compute exact Psi (generator of D * U^(2m))
        I_Psi = ideal_mul_hnf(I_D, ideal_pow_hnf(I_U, 2 * m, s), s)
        Psi = ideal_gauss_min(I_Psi, s)
        assert o_norm(Psi[0], Psi[1], s) == (y - 1) * (y ** (2 * m))

        # Compute exact alpha (generator of D * Q^d) and beta (generator of U^(2m/d) * Qbar)
        I_alpha = ideal_mul_hnf(I_D, ideal_pow_hnf(I_Q, best_d, s), s)
        alpha = ideal_gauss_min(I_alpha, s)
        if o_norm(alpha[0], alpha[1], s) != (y - 1) * (q ** best_d):
            # Try Qbar instead of Q (sign convention of form <-> ideal)
            I_Q, I_Qbar = I_Qbar, I_Q
            I_alpha = ideal_mul_hnf(I_D, ideal_pow_hnf(I_Q, best_d, s), s)
            alpha = ideal_gauss_min(I_alpha, s)
        assert o_norm(alpha[0], alpha[1], s) == (y - 1) * (q ** best_d), f"alpha norm mismatch at y={y}"

        I_beta = ideal_mul_hnf(ideal_pow_hnf(I_U, (2 * m) // best_d, s), I_Qbar, s)
        beta = ideal_gauss_min(I_beta, s)
        assert o_norm(beta[0], beta[1], s) == q * (y ** ((2 * m) // best_d)), f"beta norm mismatch at y={y}"

        # Verify q^d * Psi == +- alpha * beta^d
        bp = (1, 0)
        for _ in range(best_d):
            bp = o_mul(bp[0], bp[1], beta[0], beta[1], s)
        rhs = o_mul(alpha[0], alpha[1], bp[0], bp[1], s)
        lhs = ((q ** best_d) * Psi[0], (q ** best_d) * Psi[1])
        assert rhs == lhs or rhs == (-lhs[0], -lhs[1]), "Decomposition identity failed!"

        # Check y-adic and 2-adic properties of alpha, beta, Psi
        # Note: in O_y, Psi = (X0 - Y0)/2 + Y0*w where X0 = 2*Psi[0] + Psi[1], Y0 = Psi[1]
        X_psi = 2 * Psi[0] + Psi[1]
        Y_psi = Psi[1]
        X_a = 2 * alpha[0] + alpha[1]
        Y_a = alpha[1]
        X_b = 2 * beta[0] + beta[1]
        Y_b = beta[1]
        print(f"y={y} ({A}*{B}), m={m}, d={best_d}, q={q} (log q/log y = {log(q)/log(y):.3f}):")
        print(f"  |Psi.y| digits = {len(str(abs(Y_psi)))}, gcd(Psi.y, y) = {gcd(abs(Y_psi), y)}, gcd(Psi.y, q) = {gcd(abs(Y_psi), q)}")
        print(f"  alpha: gcd(X_a, y-1)={gcd(abs(X_a), y-1)}, gcd(Y_a, y-1)={gcd(abs(Y_a), y-1)}, v2(Y_a)={(abs(Y_a) & -abs(Y_a)).bit_length()-1 if Y_a else -1}")
        print(f"  beta:  gcd(X_b, y)={gcd(abs(X_b), y)}, gcd(Y_b, y)={gcd(abs(Y_b), y)}, v2(Y_b)={(abs(Y_b) & -abs(Y_b)).bit_length()-1 if Y_b else -1}")

    print("\n" + "=" * 78)
    print("STAGE 2B: Testing 2-ideal smooth-norm decomposition in Cl(O_y)")
    print("=" * 78)
    # For the hardest balanced hits (y=380, 552, 596, 600), check all split primes p <= 30
    # and see if U^k is ever equal to a product p1^e1 * p2^e2 with small |e1|, |e2|.
    for (y, A, B, m) in [(126, 7, 18, 6), (380, 5, 76, 19), (552, 8, 69, 23), (596, 4, 149, 7), (600, 8, 75, 13)]:
        D = -(y - 1) * (3 * y + 1)
        D_form = qform_reduce(y - 1, y - 1, y)
        fA = form_for_split(y, A)
        fU = qform_compose(qform_compose(fA, fA, D), D_form, D)
        # Find smallest primes p < 50 that split in O_y (Kronecker(D, p) = +1)
        small_pr = []
        for p in [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47]:
            if p == 2:
                # D == 1 (mod 8) always! So 2 ALWAYS splits in O_y!
                small_pr.append((2, qform_reduce(2, 1, (1 - D) // 8)))
            elif D % p != 0 and pow(D % p, (p - 1) // 2, p) == 1:
                # find b with b^2 == D (mod 4p)
                for b in range(1, 2 * p, 2):
                    if (b * b - D) % (4 * p) == 0:
                        small_pr.append((p, qform_reduce(p, b, (b * b - D) // (4 * p))))
                        break
        # Check if the prime ideal P_2 above 2 is in <U> or generates a small-norm relation!
        fP2 = small_pr[0][1]
        ordP2 = qform_order(fP2, D)
        # Check which powers of U equal a power of P_2
        U_set = {qform_pow(fU, k, D): k for k in range(1, 4 * m)}
        p2_hits = []
        for e in range(1, min(ordP2, 20)):
            pe = qform_pow(fP2, e, D)
            if pe in U_set:
                p2_hits.append((e, U_set[pe]))
        print(f"y={y} ({A}*{B}), m={m}: split primes <= 47: {[p for p,_ in small_pr[:8]]}; ord(P_2)={ordP2}; P_2^e == U^k hits (e<20): {p2_hits[:5]}")

if __name__ == "__main__":
    main()
