#!/usr/bin/env python3
"""K_18 missing units + P1 principal: explicit verification.

NOTE filename: drafts/crack23.py was already taken by a parallel lane
(t17 sparse-quaternary Mumford) when this slot ran; this is the
crack23 units-K18 slot, filed as crack23_units_k18.py to avoid
clobbering.  Rule: check the crackNN namespace for collisions before
writing, parallel lanes mint numbers independently.

Context (2026-12-21): K_18 = Q[u]/(G), G = x^35 + 4*sum_{j<35} x^j
(repo g_36, t=18), signature (1,17), unit rank 17.  unit_laws.py /
saturation.py banked an explicit rank-9 unit subgroup U9 (Phi_5, Phi_7,
Phi_35 + six 3-unit ratios), q-saturated for prime q <= 31, leaving
8 missing unit directions, and ord(P1) <= 2 for P1 = (3, u-1), the
prime above 3 with (3) = P1^8 P2^9 P3^9, P2 = (3,u+1), P3 = (3,u^2+1),
(Phi_3(u)) = P1^2.  GRH bnfinit says clgp trivial, fu = 17.

Moonshot observation: the GRH discovery is already sitting in-tree.
drafts/t18_selmer_fast_v3.json ambientGeneratorCoeffs[0..17] are
-1 plus 17 explicit elements of norm +-1 (the bnf fundamental units,
exported as ambient S-unit generators), and [19] is an explicit
element of norm -3 supported only at P1.  Discovery was GRH-labelled;
VERIFICATION of explicit elements is unconditional.  This script
verifies, in exact integer arithmetic only (no CAS, no bnfinit):

1. Integrality: every coefficient denominator divides 2, and
   denominator 2 occurs only at index >= 18, i.e. each element lies in
   R2 = Z[u, pi], pi = u^18/2, pi^2 = 1 + 3*sum_{j<35} u^j (asserted
   mod G), so R2 subset O_K (u, pi integral).

2. Units: for alpha in [1..17], an explicit inverse beta in R2 with
   alpha*beta = 1 in K.  Found by CRT: A2 = 2*alpha (integer poly),
   solve A2*B = 4 (mod G), B = 2*beta modulo 8 primes near 10^6 (polynomial
   inverse mod p), CRT-reconstruct integer B, then EXACT check
   G | A2*B - 4 in Z[x] and B_j even for j < 18 (beta = B/2 in R2).
   The CRT step is search only; the exact divisibility is the proof.
   Hence 17 explicit global units, no GRH, no norm computation.

3. Independence + q-saturation: Legendre / q-th power residue
   functionals at simple roots r of G mod p (Hensel: K -> Q_p, a q-th
   power maps to a q-th power in F_p^*), p <= 5000, q prime <= 31.
   Rank 18/18 at q=2 (columns -1 + 17 units; finite primes only, no
   real-sign row needed) and 17/17 at odd q <= 31.  Full F_q rank
   forces: x^q in U := <-1, units> with x in K^* implies x in U
   (exponents 0 mod q, then (x/y)^q = 1, roots of unity are +-1 via
   the real embedding, G(-4) < 0 < G(-3) = 1).  So U is q-pure in
   K^* for every prime q <= 31, free rank 17 = full unit rank
   (Dirichlet, signature (1,17) as recorded in unit_laws.py), and
   [O_K^* : U] is finite and coprime to every prime <= 31 (a prime
   q dividing the index would give x not in U with x^q in U).
   The 8 missing directions are filled; what remains unknown is
   only an index factor >= 37.  Negative control: dropping the last
   unit drops the q=2 functional rank to 17.

4. P1 principal, unconditionally: alpha = ambientGeneratorCoeffs[19]
   is in R2, and CRT + exact check gives gamma in R2 with
   alpha*gamma = -3, so (alpha) divides (3) = P1^8 P2^9 P3^9
   (Dedekind criterion rechecked below, as in unit_laws.py).
   alpha not in P2 (alpha(-1) not 0 mod 3), alpha not in P3
   (alpha(i) != 0 in F_9), and v_{P1}(alpha) = 1 by Taylor expansion
   at u=1: alpha = sum c_k (u-1)^k, c_k in Z[1/2], v_{P1}(3) = 8,
   v_{P1}(u-1) = 1 (norm of u-1 is -141 = -3*47, support at 3 only
   P1), term valuations 8*v3(c_k)+k are 24, 1, 2, ... with unique
   minimum 1 at k=1 (c_0 = 1751841/2, v3 = 3; c_1 = 14780029,
   v3 = 0; k >= 2 terms have valuation >= 2).  Hence (alpha) = P1:
   ord(P1) = 1, not merely <= 2.  All three primes above 3 are now
   explicit principal (P2 = (u+1), P3 = (u^2+1), P1 = (alpha)).

Ceiling, whole: explicit full-rank q-saturated (q <= 31) unit group
and P1 principal are banked unconditionally, but this does NOT prove
U = O_K^* (index factor >= 37 not excluded), does NOT prove
Cl(K_18) trivial or Cl[2] = 0 (generation of the class group by
small prime ideals is the BDDF/GRH step, which breaks at t18
unconditionally), and pays no delta_class: delta_paid=0, closes=0,
B_18 slack 4 unchanged, GRH labels on the Selmer export unchanged.
What it removes: the "8 missing units" and "ord(P1) <= 2" unknowns
as explicit-element questions; any future relation/BDDF certificate
at t18 can use these 17 units + P1 generator as verified inputs.

Friction footer: the missing units were not missing -- they were
exported as ambientGeneratorCoeffs under a GRH label, and the label
attached to the DISCOVERY (bnfinit class/unit computation) was read
as attaching to the ELEMENTS.  Rule: an exported explicit element
(unit, prime generator, S-unit) is verified by integrality + exact
inverse/ideal-support checks, which are unconditional regardless of
the GRH status of the computation that found it; audit ambient
generator lists for norm-+-1 / prime-norm elements before launching
a search for "missing" units or prime generators.  CRT reconstruction
of inverses is search; only the exact divisibility check is proof,
and it must be asserted, with the R2-integrality pattern (denominator
2 only at index >= t) checked on both alpha and beta.
"""

import json
from fractions import Fraction
from math import comb

T = 18
N = 2 * T - 1  # 35
G = [4] * N + [1]  # coeffs low -> high


def trim(p):
    p = list(p)
    while len(p) > 1 and p[-1] == 0:
        p.pop()
    return p


def pmul(a, b):
    r = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                r[i + j] += x * y
    return trim(r)


def pdivmod(a, b):
    a = list(a)
    q = [0] * max(1, len(a) - len(b) + 1)
    while len(a) >= len(b) and a != [0]:
        assert a[-1] % b[-1] == 0, "inexact leading division"
        c = a[-1] // b[-1]
        k = len(a) - len(b)
        q[k] = c
        for j in range(len(b)):
            a[k + j] -= c * b[j]
        a = trim(a)
    return trim(q), trim(a)


def peval(poly, x):
    s = Fraction(0)
    for c in reversed(poly):
        s = s * x + c
    return s


with open("drafts/t18_selmer_fast_v3.json") as fh:
    export = json.load(fh)
assert export["t"] == 18 and export["fuCount"] == 17
ambient = export["ambientGeneratorCoeffs"]
assert len(ambient) == 48


def coeffs(i):
    return [Fraction(int(c[0]), int(c[1])) for c in ambient[i]]


def in_R2(v):
    return all(c.denominator in (1, 2) and (c.denominator == 1 or j >= T)
               for j, c in enumerate(v))


lhs = [0] * (2 * T + 1)
lhs[2 * T] = 1
rhs = [16] + [12] * (N - 1)  # 4*(1 + 3S), pi^2 = 1 + 3S
_pad = max(len(lhs), len(rhs))
assert pdivmod([a - b for a, b in zip(lhs + [0] * _pad, rhs + [0] * _pad)],
               G)[1] == [0]
assert peval([Fraction(c) for c in G], -4) < 0 < peval(
    [Fraction(c) for c in G], -3) == 1

units = [coeffs(i) for i in range(18)]
assert units[0][0] == -1 and all(c == 0 for c in units[0][1:])
for v in units + [coeffs(19)]:
    assert in_R2(v)
print("integrality: -1, 17 units, P1 generator all in R2 = Z[u,pi] subset O_K")

def _is_prime(p):
    return all(p % d for d in range(2, 1000))


CRT_PRIMES = []
_cand = 999983
while len(CRT_PRIMES) < 8:
    if _is_prime(_cand):
        CRT_PRIMES.append(_cand)
    _cand -= 2


def poly_mod(poly, p):
    return trim([c % p for c in poly])


def poly_inv_mod(a, mod, p):
    r0, r1 = poly_mod(mod, p), poly_mod(a, p)
    s0, s1 = [0], [1]
    while r1 != [0]:
        r = r0[:]
        q = [0] * max(1, len(r0) - len(r1) + 1)
        inv_lead = pow(r1[-1], -1, p)
        while len(r) >= len(r1) and r != [0]:
            c = r[-1] * inv_lead % p
            k = len(r) - len(r1)
            q[k] = c
            for j in range(len(r1)):
                r[k + j] = (r[k + j] - c * r1[j]) % p
            r = trim(r)
        q = trim(q)
        r0, r1 = r1, r
        s_new = [0] * max(len(s0), len(q) + len(s1) - 1)
        for i, c in enumerate(s0):
            s_new[i] += c
        prod = pmul(q, s1)
        for i, c in enumerate(prod):
            s_new[i] -= c
        s0, s1 = s1, poly_mod(s_new, p)
    assert len(r0) == 1 and r0[0] % p != 0, "not invertible mod p"
    inv_c = pow(r0[0], -1, p)
    return poly_mod([c * inv_c for c in s0], p)


def crt_solve(alpha, target):
    """Integer B with (2*alpha)*B = 4*target (mod G), exact-checked;
    alpha * (B/2) = target, B/2 in R2."""
    A2 = [int(2 * c) for c in alpha]
    assert all(2 * c == int(2 * c) for c in alpha)
    residues, moduli = [], []
    for p in CRT_PRIMES:
        inv = poly_inv_mod(A2, G, p)
        b = poly_mod([c * (4 * target) for c in inv], p)
        b += [0] * (N - len(b))
        residues.append(b[:N])
        moduli.append(p)
    B = []
    M = 1
    for p in moduli:
        M *= p
    for j in range(N):
        x, m = 0, 1
        for b, p in zip(residues, moduli):
            t = ((b[j] - x) % p) * pow(m, -1, p) % p
            x += m * t
            m *= p
        if x > M // 2:
            x -= M
        B.append(x)
    prod = pmul(A2, B)
    prod[0] -= 4 * target
    _, rem = pdivmod(prod, G)
    assert rem == [0], "CRT candidate failed exact check"
    assert all(B[j] % 2 == 0 for j in range(T)), "B/2 not in R2"
    return B


for i in range(1, 18):
    B = crt_solve(units[i], 1)
    assert max(abs(b) for b in B) < 10**13
print("units: 17 explicit inverses in R2 exact-checked, alpha*beta = 1")
print("  max |coeff| units:", max(abs(c) for v in units[1:] for c in v))

try:
    crt_solve(coeffs(19), 1)
    control_unit = True
except AssertionError:
    control_unit = False
assert not control_unit
print("negative control: P1 generator correctly rejected as unit")


def primes_upto(n):
    sieve = [True] * (n + 1)
    out = []
    for i in range(2, n + 1):
        if sieve[i]:
            out.append(i)
            for j in range(i * i, n + 1, i):
                sieve[j] = False
    return out


def rank_fq(mat, q):
    mat = [row[:] for row in mat]
    if not mat:
        return 0
    rank = 0
    for c in range(len(mat[0])):
        piv = next((i for i in range(rank, len(mat)) if mat[i][c] % q), None)
        if piv is None:
            continue
        mat[rank], mat[piv] = mat[piv], mat[rank]
        inv = pow(mat[rank][c], -1, q)
        mat[rank] = [x * inv % q for x in mat[rank]]
        for i in range(len(mat)):
            if i != rank and mat[i][c] % q:
                f = mat[i][c]
                mat[i] = [(a - f * b) % q for a, b in zip(mat[i], mat[rank])]
        rank += 1
    return rank


def eval_mod(v, r, p):
    s = 0
    for c in reversed(v):
        s = (s * r + (c.numerator % p) * pow(c.denominator, -1, p)) % p
    return s


def simple_roots(p):
    out = []
    for r in range(p):
        if r == 1:
            if 141 % p:
                continue
            deriv = (N + 4 * sum(range(1, N))) % p
        else:
            if (pow(r, 36, p) + 3 * pow(r, 35, p) - 4) % p:
                continue
            deriv = (36 * pow(r, 35, p) + 105 * pow(r, 34, p)) \
                * pow(r - 1, -1, p) % p
        if deriv:
            out.append(r)
    return out


def primitive_root(p):
    n, fac, m, d = p - 1, [], p - 1, 2
    while d * d <= m:
        if m % d == 0:
            fac.append(d)
            while m % d == 0:
                m //= d
        d += 1
    if m > 1:
        fac.append(m)
    for g in range(2, p):
        if all(pow(g, n // q, p) != 1 for q in fac):
            return g
    raise AssertionError(p)


def functional_rank(els, q, p_max=5000):
    rows, chosen = [], []
    want = len(els) if q == 2 else len(els) - 1
    for p in primes_upto(p_max):
        if p <= 3 or (p - 1) % q:
            continue
        if q > 2:
            zeta = pow(primitive_root(p), (p - 1) // q, p)
            logs = {pow(zeta, k, p): k for k in range(q)}
        for r in simple_roots(p):
            vals = [eval_mod(v, r, p) for v in els]
            if any(v == 0 for v in vals):
                continue
            if q == 2:
                row = [0 if pow(v, (p - 1) // 2, p) == 1 else 1 for v in vals]
            else:
                row = [logs[pow(v, (p - 1) // q, p)] for v in vals]
                assert row[0] == 0
            if rank_fq(rows + [row], q) > rank_fq(rows, q):
                rows.append(row)
                chosen.append((p, r))
            if rank_fq(rows, q) >= want:
                return rank_fq(rows, q), want, chosen
    return rank_fq(rows, q), want, chosen


for q in [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31]:
    rank, want, chosen = functional_rank(units, q)
    assert rank == want, (q, rank, want)
    print(f"q={q}: functional rank {rank}/{want} witnesses {chosen}")

rank_drop, _, _ = functional_rank(units[:-1], 2)
assert rank_drop == 17
print("negative control: dropping last unit, q=2 rank 17/18")

H = [1]
for factor, e in [([-1, 1], 8), ([1, 1], 9), ([1, 0, 1], 9)]:
    for _ in range(e):
        H = pmul(H, factor)
assert [c % 3 for c in H] == [c % 3 for c in G]
diff = [g - h for g, h in zip(G, H + [0] * (len(G) - len(H)))]
assert all(c % 3 == 0 for c in diff)
Mpoly = [c // 3 for c in diff]
assert peval([Fraction(c) for c in Mpoly], 1) % 3 != 0
assert peval([Fraction(c) for c in Mpoly], -1) % 3 != 0


def eval_at_i(v):
    a = b = Fraction(0)
    for j, c in enumerate(v):
        if j % 4 == 0:
            a += c
        elif j % 4 == 1:
            b += c
        elif j % 4 == 2:
            a -= c
        else:
            b -= c
    return a, b


assert tuple(x % 3 for x in eval_at_i(
    [Fraction(c) for c in Mpoly])) != (0, 0)

alpha = coeffs(19)
crt_solve(alpha, -3)
print("P1 generator: alpha*gamma = -3 exact, gamma in R2, so (alpha) | (3)")

assert peval(alpha, -1) % 3 != 0, "alpha in P2?"
ai = eval_at_i(alpha)
assert tuple(x % 3 for x in ai) != (0, 0), "alpha in P3?"
print(f"  alpha(-1) = {peval(alpha, -1)} (not 0 mod 3), "
      f"alpha(i) mod 3 = {tuple(x % 3 for x in ai)} (nonzero in F9)")

assert peval([Fraction(c) for c in G], 1) == 141


def v3(fr):
    if fr == 0:
        return 999
    n, dn, e = abs(fr.numerator), fr.denominator, 0
    while n % 3 == 0:
        n //= 3
        e += 1
    while dn % 3 == 0:
        dn //= 3
        e -= 1
    return e


taylor = [sum(alpha[j] * comb(j, k) for j in range(k, N)) for k in range(N)]
term_vals = [8 * v3(c) + k for k, c in enumerate(taylor)]
assert taylor[0] == Fraction(1751841, 2) and v3(taylor[0]) == 3
assert taylor[1] == 14780029 and v3(taylor[1]) == 0
assert term_vals[1] == 1 and all(term_vals[k] > 1 for k in range(N) if k != 1)
print(f"  Taylor at 1: c0={taylor[0]} v3=3, c1={taylor[1]} v3=0, "
      f"term valuations min unique = 1 at k=1, so v_P1(alpha) = 1")
print("  hence (alpha) = P1: P1 principal unconditionally, ord(P1) = 1")

print("RESULT crack23_units_k18 units_explicit=17 unit_inverses_exact=17 "
      "rank_q2=18/18 rank_odd_q_le31=17/17 q_saturated_le31=1 "
      "index_coprime_to_primorial31=1 missing_directions_filled=8 "
      "P1_principal=1 ord_P1=1 primes_above3_all_principal=1 "
      "full_unit_group_proved=0 class_group_proved=0 "
      "delta_paid=0 closes=0 grh_discovery=1 grh_verification=0")
print("EXIT:0")
