#!/usr/bin/env python3
"""Pronic19 orientation-pattern generator and kill classifier (H2).

Enumerates the 134 mixed prime-power orientation patterns over the 19
pronic bases y = k(k+1) (design: drafts/pronic_bridge_design.md sec.2;
sum over bases of (2^r - 2) = 134, r = #distinct prime factors of y),
groups them into 67 unordered splits {A, B}, A*B = y, gcd(A,B) = 1
(conjugate patterns share a split), and assigns each pattern a kill:

  1. k_split_general_k_stride
     {A,B} = {k,k+1} (38 patterns).  Killed by the general-k bridge
     (drafts/pronic_general_k_bridge.lean.txt) + non-Wieferich prime
     p | 2k+1 (h2_pronic_quadElt_non_wieferich).  No BHV, no Q=0 case.
  2. u_order_2adic / u_order_odd_part
     Class-group order obstruction (see below).  NEW Lean lemma
     required: the gamma ideal-factorisation class equation is not
     yet formalised; this script supplies the exact order data and
     reduced-ideal witnesses, it does not claim Lean-readiness.
  3. collapse_m_gcd
     The 4 splits surviving (2): (y,A) = (380,5), (552,8), (600,8),
     (1892,11).  Full eta0/psi0/Psi/Phi certificates are computed
     and verified here; kill = h2_ruleB_collapse_core at m = ordA/8
     (= 19, 23, 13, 43) + ruleB_gcd_kill with g = |Psi.y| > 1
     dividing Phi.y.  Certificate integers run to ~50-282 digits;
     Lean decide/norm_num cost is unmeasured (main agent, serialized).

Class equation behind (2).  Order O_y, r = 1, s = y(3y-2)/4,
disc D = 1 - 4s.  For a split A*B = y let J_A be the ideal of norm A
with root C_A = root0(y) mod A (modIdeal A C_A), c_A = [J_A], and
u = c_A / c_B.  On an H2 solution with pos orientation on A-primes
and neg on B-primes, norm + phi-divisibility + coprimality give
    (gamma) = I_{y-1} * J_A^(2t) * conj(J_B)^(2t),
so e * u^(2t) = 1 with e = [I_{y-1}].  The k-split eta0
(N = (y-1) k^4) gives e = c_k^(-4), and ord(c_k) = 8 (verified
below for all 19 bases), so e has order exactly 2.  Hence
u^(2t) = e, ord(u^(2t)) = 2.  With t odd (assembly: t % 2520 = 1)
this forces
    v2(ord u) = 2   and   odd_part(ord u) | t,
and t % 2520 = 1 forces gcd(t, 2520) = 1.  Any split violating
either condition is impossible.  Conjugate pattern: u -> u^(-1),
same order.  Only the 4 splits in (3) satisfy both, each with
ord u = 4m, m prime in {13,19,23,43}; there m | t and t/m is odd,
so collapse at that m applies directly.

Ideal-class arithmetic is exact integer arithmetic in O_y: ideals as
HNF lattices in Z^2 (coords x + y*omega), multiplication by
generators, reduction to a representative of norm = reduced-form
leading coefficient a0 <= sqrt(|D|/3).  Orders are computed against
the class number h(D) (reduced primitive forms enumerated; values
cross-checked against PARI qfbclassno / qfbpow orders 2026-12-19,
regression table EXPECTED_ORD_U below).  No CAS, no Lean, no git.

Usage:
    python3 drafts/pronic_orientation_generator.py            # table
    python3 drafts/pronic_orientation_generator.py --json     # + JSON
    python3 drafts/pronic_orientation_generator.py --certs    # + big ints
Exit 0 iff every self-check passes (134 patterns, all classified).

Friction footer:
- Slowed by: (i) reduced-form boundary condition: |b| = a or a = c
  forces b >= 0; omitting the |b| = a half inflated h(D) (100 vs 96
  at y=72) and silently broke every order (ord must divide h).
  (ii) Ideal reduction J = (v1) * I^(-1) inverts the class; the
  representative must be conjugated back or powers are wrong.
  (iii) Existing find_order_and_gen search (cap 200) cannot reach
  ordA up to 960 and its psi0 certificates would be thousands of
  digits; order data must come from form/ideal class arithmetic,
  with hensel+gauss used only at the final exponent for the 4
  collapse survivors.
- Guessed: Lean cost of the 4 collapse certificates (unmeasured);
  that the u-order class equation formalises at acceptable cost
  (gamma factorisation + ideal class group of O_y are both absent
  from the repo today -- this is the real remaining work for the
  88 u-order patterns, not certificate generation).
- Rule that would help: pattern/certificate briefs state the exact
  exponent relation the kill consumes (here u^(2t) = e, t odd,
  t % 2520 = 1) up front; without t % 2520 = 1 the odd-part kills
  and the m | t collapse step both disappear.
"""

import argparse
import json
import math
import sys
from collections import Counter

PRONIC19 = [72, 132, 156, 240, 272, 380, 420, 552, 600, 756, 812,
            992, 1056, 1260, 1332, 1560, 1640, 1892, 1980]
# Non-Wieferich prime p | 2k+1 per base (design sec.4 table; re-verified
# in-script: primality, p | 2k+1, p^2 not | 2^(p-1)-1).
NON_WIEFERICH_P = {72: 17, 132: 23, 156: 5, 240: 31, 272: 11, 380: 13,
                   420: 41, 552: 47, 600: 7, 756: 11, 812: 19, 992: 7,
                   1056: 13, 1260: 71, 1332: 73, 1560: 79, 1640: 3,  # 1560: design table
                   # said 13, but 13 does not divide 2*39+1=79; corrected
                   1892: 29, 1980: 89}
# Regression: ord(u) per unordered split (A < B, masks ascending),
# cross-checked against PARI/GP qfbcomp/qfbpow 2026-12-19.
EXPECTED_ORD_U = {
    72: [4], 132: [32, 32, 4], 156: [18, 36, 4], 240: [128, 128, 4],
    272: [4], 380: [38, 76, 4], 420: [136, 136, 34, 136, 4, 34, 136],
    552: [92, 23, 4], 600: [52, 26, 4], 756: [15, 4, 60],
    812: [184, 184, 4], 992: [4], 1056: [4, 100, 50],
    1260: [480, 480, 160, 240, 160, 24, 4], 1332: [110, 220, 4],
    1560: [100, 200, 200, 25, 40, 200, 4], 1640: [14, 28, 4],
    1892: [43, 172, 4], 1980: [476, 119, 476, 476, 17, 238, 4],
}
COLLAPSE_SURVIVORS = {(380, 5), (552, 8), (600, 8), (1892, 11)}


# ---------------------------------------------------------------- arithmetic
def factorize(n):
    d, p = {}, 2
    while p * p <= n:
        while n % p == 0:
            d[p] = d.get(p, 0) + 1
            n //= p
        p += 1 if p == 2 else 2
    if n > 1:
        d[n] = 1
    return d


def is_prime(n):
    return n >= 2 and factorize(n) == {n: 1}


def v2(n):
    return (n & -n).bit_length() - 1


def s_of(y):
    assert y % 2 == 0
    return y * (3 * y - 2) // 4


def qmul(s, x, yv):
    return (x[0] * yv[0] - s * x[1] * yv[1],
            x[0] * yv[1] + x[1] * yv[0] + x[1] * yv[1])


def qconj(x):  # r = 1
    return (x[0] + x[1], -x[1])


def qnorm(s, x):
    return x[0] * x[0] + x[0] * x[1] + s * x[1] * x[1]


def qpow(s, x, n):
    res, base = (1, 0), x
    while n:
        if n & 1:
            res = qmul(s, res, base)
        base = qmul(s, base, base)
        n >>= 1
    return res


def phi(c, x):
    return x[0] + c * x[1]


# ------------------------------------------------------------------- ideals
def _egcd(a, b):
    if b == 0:
        return (a, 1, 0) if a >= 0 else (-a, -1, 0)
    g, s, t = _egcd(b, a % b)
    return (g, t, s - (a // b) * t)


def hnf(gens):
    """HNF basis [(d1,0),(u,d2)], 0 <= u < d1, of the lattice generated
    by gens (full-rank in Z^2)."""
    gens = [g for g in gens if g != (0, 0)]
    coeffs, g = [0] * len(gens), 0
    for i, v in enumerate(gens):
        gg, s, t = _egcd(g, v[1])
        coeffs = [c * s for c in coeffs]
        coeffs[i] = t
        g = gg
    if g < 0:
        g, coeffs = -g, [-c for c in coeffs]
    d2 = g
    assert d2 > 0
    w_x = sum(c * v[0] for c, v in zip(coeffs, gens))
    det = 0
    for i in range(len(gens)):
        for j in range(i + 1, len(gens)):
            det = math.gcd(det, gens[i][0] * gens[j][1]
                           - gens[i][1] * gens[j][0])
    d1 = abs(det) // d2
    return [(d1, 0), (w_x % d1, d2)]


def ideal_det(basis):
    return abs(basis[0][0] * basis[1][1] - basis[0][1] * basis[1][0])


def ideal_mul(s, I, J):
    return hnf([qmul(s, a, b) for a in I for b in J])


def conj_ideal(I):
    return hnf([qconj(v) for v in I])


def reduce_ideal(s, I):
    """Representative of the SAME class as I with norm = a0, the
    reduced-form leading coefficient.  (v1)*I^(-1) has norm a0 but
    inverse class, hence the final conjugation."""
    N = ideal_det(I)
    v1, v2 = I

    def form(a1, a2):
        a = qnorm(s, a1) // N
        c = qnorm(s, a2) // N
        b = (qnorm(s, (a1[0] + a2[0], a1[1] + a2[1]))
             - qnorm(s, a1) - qnorm(s, a2)) // N
        return a, b, c

    for _ in range(10000):
        a, b, c = form(v1, v2)
        k = math.floor(-b / (2 * a) + 0.5)
        if k:
            v2 = (v2[0] + k * v1[0], v2[1] + k * v1[1])
            continue
        if a > c or (a == c and b < 0):
            v1, v2 = v2, (-v1[0], -v1[1])
            continue
        break
    a, b, c = form(v1, v2)
    gens = []
    for u in I:
        w = qmul(s, v1, qconj(u))
        assert w[0] % N == 0 and w[1] % N == 0
        gens.append((w[0] // N, w[1] // N))
    J = conj_ideal(hnf(gens))
    assert ideal_det(J) == a
    return J, (a, b, c)


def ideal_pow(s, I, e):
    R, base = [(1, 0), (0, 1)], I
    while e:
        if e & 1:
            R, _ = reduce_ideal(s, ideal_mul(s, R, base))
        e >>= 1
        if e:
            base, _ = reduce_ideal(s, ideal_mul(s, base, base))
    return R


def ideal_of_norm_A(y, A):
    """J_A: norm A, root C = root0(y) mod A."""
    C = ((y + 2) // 2) % A
    return hnf([(A, 0), (-C, 1)])


def class_number(y):
    D = 1 - 4 * s_of(y)
    h = 0
    for a in range(1, int(math.isqrt(abs(D) // 3)) + 2):
        for b in range(-a, a + 1):
            if (b * b - D) % (4 * a):
                continue
            c = (b * b - D) // (4 * a)
            if c < a or ((abs(b) == a or a == c) and b < 0):
                continue
            if math.gcd(a, math.gcd(b, c)) != 1:
                continue
            h += 1
    return h


def ideal_order(s, I, h):
    d = h
    for p in factorize(h):
        while d % p == 0 and ideal_det(ideal_pow(s, I, d // p)) == 1:
            d //= p
    assert ideal_det(ideal_pow(s, I, d)) == 1
    return d


# ------------------------------------------------- collapse certificates
def poly_a(y, c):
    return c * c - c + s_of(y)


def hensel_lift(y, A, n):
    """Root C mod A^n, C = root0(y) mod A (shape of gen_h2_trackB_certs)."""
    c, mod = ((y + 2) // 2) % A, A
    for _ in range(1, n):
        q = poly_a(y, c) // mod
        inv = pow(2 * c - 1, -1, A)
        c = (c - mod * ((q * inv) % A)) % (mod * A)
        mod *= A
    assert poly_a(y, c) % (A ** n) == 0
    return c


def gauss_reduce_full(y, N, C):
    """Reduced form of modIdeal N C; returns (a0, tau0) with
    N(tau0) = N*a0, phi(C, tau0) = 0 mod N (gen_h2_trackB_certs shape)."""
    s = s_of(y)
    val = poly_a(y, C)
    assert val % N == 0
    a0, b0, c0 = N, 1 - 2 * C, val // N
    col1, col2 = [1, 0], [0, 1]
    while True:
        if a0 > c0 or (a0 == c0 and b0 < 0):
            a0, b0, c0 = c0, -b0, a0
            col1, col2 = [-col2[0], -col2[1]], col1
        elif b0 <= -a0 or b0 > a0:
            q = (a0 - b0) // (2 * a0)
            c0 = a0 * q * q + b0 * q + c0
            b0 = b0 + 2 * a0 * q
            col2 = [col2[0] + q * col1[0], col2[1] + q * col1[1]]
        else:
            break
    tau0 = (col1[0] * N - col1[1] * C, col1[1])
    assert qnorm(s, tau0) == N * a0 and phi(C, tau0) % N == 0
    return a0, tau0


def collapse_certificate(y, A, ord_a):
    """eta0/psi0/Psi/Phi for a survivor split, all identities asserted."""
    assert ord_a % 8 == 0
    m = ord_a // 8
    s = s_of(y)
    C8m = hensel_lift(y, A, 8 * m)
    a0, psi0 = gauss_reduce_full(y, A ** (8 * m), C8m)
    assert a0 == 1 and qnorm(s, psi0) == A ** (8 * m)
    C4m = hensel_lift(y, A, 4 * m)
    M1, M2 = y - 1, A ** (4 * m)
    C_R = y // 2
    C_comb = (C_R + M1 * (((C4m - C_R) * pow(M1, -1, M2)) % M2)) % (M1 * M2)
    a0, eta0 = gauss_reduce_full(y, M1 * M2, C_comb)
    assert a0 == 1 and qnorm(s, eta0) == M1 * M2
    assert phi(C_R, eta0) % M1 == 0 and phi(C4m, eta0) % M2 == 0
    ae = (y // 2, 1)  # alphaElt y, N = y^2
    assert qnorm(s, ae) == y * y
    psi_num = qmul(s, eta0, qpow(s, ae, m))
    assert psi_num[0] % A ** (2 * m) == 0 and psi_num[1] % A ** (2 * m) == 0
    Psi = (psi_num[0] // A ** (2 * m), psi_num[1] // A ** (2 * m))
    phi_num = qmul(s, psi0, qpow(s, ae, 2 * m))
    assert phi_num[0] % A ** (4 * m) == 0 and phi_num[1] % A ** (4 * m) == 0
    Phi = (phi_num[0] // A ** (4 * m), phi_num[1] // A ** (4 * m))
    assert qnorm(s, Psi) == (y - 1) * y ** (2 * m)
    assert qnorm(s, Phi) == y ** (4 * m)
    assert abs(Psi[1]) > 1 and Phi[1] % Psi[1] == 0
    return {
        "m": m, "C4m": C4m, "C8m": C8m, "eta0": eta0, "psi0": psi0,
        "Psi": Psi, "Phi": Phi, "g": abs(Psi[1]),
        "phi_y_over_psi_y": Phi[1] // Psi[1],
        "digits": {k: len(str(abs(v[0]))) for k, v in
                   [("eta0", eta0), ("psi0", psi0), ("Psi", Psi),
                    ("Phi", Phi)]},
    }


# -------------------------------------------------------------------- main
def generate(with_certs=False):
    splits, patterns = [], []
    for y in PRONIC19:
        k = math.isqrt(y)
        assert k * (k + 1) == y
        p = NON_WIEFERICH_P[y]
        assert is_prime(p) and (2 * k + 1) % p == 0
        assert (pow(2, p - 1, p * p) - 1) % (p * p) != 0
        s = s_of(y)
        h = class_number(y)
        pp = [(q, q ** e) for q, e in sorted(factorize(y).items())]
        r = len(pp)
        ord_u_seen = []
        for mask in range(1, 2 ** r - 1):
            A = 1
            signs = []
            for i, (q, qe) in enumerate(pp):
                if mask >> i & 1:
                    A *= qe
                    signs.append("+")
                else:
                    signs.append("-")
            B = y // A
            patterns.append({"y": y, "k": k, "A_pos": A, "B_neg": B,
                             "signs": "".join(signs),
                             "prime_powers": [qe for _, qe in pp]})
            if A > B:
                continue  # conjugate of an already-recorded split
            IA, IB = ideal_of_norm_A(y, A), ideal_of_norm_A(y, B)
            U, u_form = reduce_ideal(s, ideal_mul(s, IA, conj_ideal(IB)))
            ord_a = ideal_order(s, IA, h)
            ord_b = ideal_order(s, IB, h)
            ord_u = ideal_order(s, U, h)
            ord_u_seen.append(ord_u)
            # minimality witnesses: reduced norm of u^(ord_u/p) > 1
            witnesses = {str(q): ideal_det(ideal_pow(s, U, ord_u // q))
                         for q in factorize(ord_u)}
            assert all(w > 1 for w in witnesses.values())
            rec = {"y": y, "k": k, "A": A, "B": B, "h": h,
                   "ordA": ord_a, "ordB": ord_b, "ordU": ord_u,
                   "u_reduced_norm": ideal_det(U), "u_form": u_form,
                   "ordU_minimality_witness_norms": witnesses}
            if {A, B} == {k, k + 1}:
                assert ord_a == ord_b == 8 and ord_u == 4
                rec["kill"] = "k_split_general_k_stride"
                rec["non_wieferich_p"] = p
                rec["lean_route"] = ("pronic_bridge_of_orientation + "
                                     "h2_pronic_quadElt_non_wieferich")
            elif v2(ord_u) != 2:
                rec["kill"] = "u_order_2adic"
                rec["v2_ordU"] = v2(ord_u)
                rec["lean_route"] = "NEW: gamma class equation + ordU cert"
            elif math.gcd(ord_u // 4, 2520) > 1:
                rec["kill"] = "u_order_odd_part"
                rec["odd_part_ordU"] = ord_u // 4
                rec["gcd_odd_2520"] = math.gcd(ord_u // 4, 2520)
                rec["lean_route"] = "NEW: gamma class equation + ordU cert"
            else:
                assert (y, A) in COLLAPSE_SURVIVORS, (y, A, ord_u)
                cert = collapse_certificate(y, A, ord_a)
                rec["kill"] = "collapse_m_gcd"
                rec["m"] = cert["m"]
                assert ord_u == 4 * cert["m"] and is_prime(cert["m"])
                rec["cert_digits"] = cert["digits"]
                rec["lean_route"] = ("h2_ruleB_collapse_core (m=%d) + "
                                     "ruleB_gcd_kill g=|Psi.y|" % cert["m"])
                if with_certs:
                    rec["certificate"] = {
                        kk: (list(vv) if isinstance(vv, tuple) else vv)
                        for kk, vv in cert.items() if kk != "digits"}
            splits.append(rec)
        assert ord_u_seen == EXPECTED_ORD_U[y], (y, ord_u_seen)
    # attach kill to every pattern via its unordered split
    by_split = {(r["y"], r["A"], r["B"]): r["kill"] for r in splits}
    for pat in patterns:
        A, B = pat["A_pos"], pat["B_neg"]
        pat["kill"] = by_split[(pat["y"], min(A, B), max(A, B))]
    return splits, patterns


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--json", action="store_true", help="emit JSON")
    ap.add_argument("--certs", action="store_true",
                    help="include collapse certificate integers in JSON")
    args = ap.parse_args(argv)
    splits, patterns = generate(with_certs=args.certs)
    assert len(patterns) == 134, len(patterns)
    assert len(splits) == 67, len(splits)
    pat_counts = Counter(p["kill"] for p in patterns)
    split_counts = Counter(r["kill"] for r in splits)
    assert pat_counts["k_split_general_k_stride"] == 38
    assert pat_counts["collapse_m_gcd"] == 8
    assert sum(pat_counts.values()) == 134
    if args.json or args.certs:
        print(json.dumps({"splits": splits, "patterns": patterns,
                          "pattern_counts": dict(pat_counts),
                          "split_counts": dict(split_counts)},
                         indent=1, default=str))
    else:
        for r in splits:
            extra = ""
            if r["kill"] == "k_split_general_k_stride":
                extra = "p=%d" % r["non_wieferich_p"]
            elif r["kill"] == "collapse_m_gcd":
                extra = "m=%d digits=%s" % (r["m"], r["cert_digits"])
            print("y=%-5d A=%-4d B=%-4d h=%-5d ordA=%-4d ordB=%-4d "
                  "ordU=%-4d %-28s %s"
                  % (r["y"], r["A"], r["B"], r["h"], r["ordA"],
                     r["ordB"], r["ordU"], r["kill"], extra))
    print("RESULT patterns=134 splits=67 pattern_kills=%s split_kills=%s "
          "status=PASS" % (dict(pat_counts), dict(split_counts)),
          file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
