#!/usr/bin/env python3
"""Audit of R4B saturation claims for explicit unit subgroups, R1.H2.

Notation: G_t(x) = x^(2t-1) + 4*(x^(2t-2)+...+1) [repo g_{2t}],
K_t = Q[u]/(G_t), n = 2t-1.  Subgroups audited (from unit_laws.py):

  K_17: U = <-1, Phi_3(u), Phi_11(u), Phi_33(u)>          (d | 33)
  K_19: U = <-1, Phi_37(u)>                               (d | 37)
  K_18: U = <-1, Phi_5, Phi_7, Phi_35, Phi_3^3/Phi_9, Phi_6/Phi_2^2,
             Phi_18/Phi_2^6, Phi_12/Phi_4^2, (pi-1)/Phi_4^9,
             (pi+1)/(Phi_3^4 Phi_2^9)>,  pi = u^18/2,
        plus the enlarged group <U, Phi_3(u)> in K_18^x
        (Phi_3(u) is NOT a unit: (Phi_3(u)) = P1^2 above 3).

Verdict: claims TRUE as stated for q in {2,3,5,7}, and the same
certificate in fact extends to every prime q <= 31 (checked below).
Claimed tiny witnesses reproduce exactly.  Ceiling caveats at the end:
this is q-purity of small explicit subgroups, not saturation of the
full unit group (ranks 3/9/1 inside unit ranks 16/17/18).

Why full F_q rank of functionals proves q-saturation:
  A simple root r of G_t mod p (p > 3, G_t'(r) != 0 mod p) Hensel-lifts
  to alpha in Z_p, giving an embedding K_t -> Q_p, u |-> alpha.  No
  hypothesis on [O_K : Z[u]] is needed: the embedding is defined on
  K_t = Q[u] directly, and integral elements land in Z_p (Z_p is
  integrally closed), so O_K -> Z_p -> F_p.  For a generator whose
  value at r is nonzero mod p (denominators included -- functionals
  where a denominator vanishes mod p are skipped, which only shrinks
  the certificate), the image is a p-adic unit.  If prod g_i^{e_i} =
  x^q with x in K_t^x, then x is a p-adic unit and its reduction is a
  q-th power in F_p^x; for q | p-1 the character a |-> a^((p-1)/q)
  therefore gives sum_i e_i * row_i = 0 in F_q.  Full rank of the
  rows forces every e_i = 0 mod q.  Writing e_i = q f_i + r_i then
  shows: x^q in U implies (x / prod g_i^{f_i})^q = 1, so the ratio
  is a root of unity in K_t, hence +-1 (real embedding below), and
  -1 in U gives x in U.  That is q-saturation in K_t^x, a fortiori
  in O_K^x.  For odd q the -1 column is identically 0 ( (-1)^((p-1)/q)
  = 1 since (p-1)/q is even), matching -1 = (-1)^q in U^q; targets
  are rank = #generators (q=2) and #generators-1 (odd q).
  For q=2 the real sign row is added: (x-1) G_t(x) = x^(2t-1)(x+3)-4,
  h(x)=x^(2t-1)(x+3) decreases then increases with unique minimum
  < 0 at x=-3(2t-1)/(2t), so h(x)=4 has exactly two real solutions,
  x=1 (extraneous, G_t(1)=8t-3 != 0) and one alpha < -3.  Hence
  exactly one real embedding, roots of unity are +-1, and every
  generator except -1 is positive there: Phi_d(x) > 0 for all real x
  when d > 2 (complex-conjugate root pairs, no real roots), Phi_2
  appears only squared / to even powers, and pi +- 1 = alpha^18/2
  +- 1 > 0.  Real row = [1,0,...,0].

Units: Phi_d(u), d | 2t-1, d > 1, is integral with Phi_d | G_t - 1,
so N(Phi_d(u)) = +1 (phi(d) even), a global unit.  K_18 ratios:
numerator and denominator ideals are supported only above 3
(Phi_d | x G_t + 3 for d | 2t; pi integral since pi^2 = 1+3S mod G_t,
(pi-1)(pi+1) = -3/(u+3) with N(u+3) = -1), and the valuation table
at (3) = P1^8 P2^9 P3^9 (Dedekind, rechecked below) gives valuation
0 at all three primes, so each ratio has ideal (1): a global unit.

Ceiling whole: q-purity of the explicit subgroups for q <= 31 prime
is banked, including Phi_3(u) * v never a q-th power (v in U, q in
{2,3,5,7} as claimed; the enlarged rank check gives the same for
every exponent vector mod q, q prime <= 31).  This does NOT close
full unit saturation: U has rank 9 of 17 in K_18 (3 of 16, 1 of 18),
so [O_K^x : U] is infinite and "index drop" language only makes
sense inside U itself; q >= 37 and generators outside U are
untouched.  delta_paid=0, closes=0, GRH labels unchanged; no Selmer
membership is checked, so this pays nothing toward delta_class
directly -- it certifies these units are not q-th powers / not
q-divisible in K_t, usable wherever explicit-unit independence mod
q-th powers is consumed.

Friction footer: "saturation closed" hid the scope -- subgroup
q-purity (rank 9 inside rank 17) vs full unit-group saturation are
different statements, and the paste's "index drop from outside U"
is only meaningful once that is pinned.  Rule: saturation claims
state subgroup rank, ambient unit rank, q range, and whether the
ambient group is O_K^x or K^x, before any "closed" language.
"""

from math import gcd

# ---------- exact integer polynomial arithmetic (coeffs low -> high) ----------

def trim(p):
    p = list(p)
    while len(p) > 1 and p[-1] == 0:
        p.pop()
    return p

def padd(a, b):
    n = max(len(a), len(b))
    return trim([(a[i] if i < len(a) else 0) + (b[i] if i < len(b) else 0)
                 for i in range(n)])

def pmul(a, b):
    out = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            out[i + j] += x * y
    return trim(out)

def pdivmod(a, b):
    assert b[-1] in (1, -1)
    a = trim(a[:])
    q = [0] * max(1, len(a) - len(b) + 1)
    while len(a) >= len(b) and any(a):
        k = len(a) - len(b)
        c = a[-1] // b[-1]
        assert c * b[-1] == a[-1]
        q[k] = c
        for i in range(len(b)):
            a[i + k] -= c * b[i]
        a = trim(a)
    return trim(q), a

def peval(p, x):
    return sum(c * x ** i for i, c in enumerate(p))

def peval_mod(p, x, m):
    s = 0
    for c in reversed(p):
        s = (s * x + c) % m
    return s

def divisors(m):
    return [d for d in range(1, m + 1) if m % d == 0]

def phi_euler(d):
    return sum(1 for k in range(1, d + 1) if gcd(k, d) == 1)

_cyclo_cache = {1: [-1, 1]}
def cyclo(d):
    if d not in _cyclo_cache:
        num = [0] * (d + 1)
        num[0] = -1
        num[d] = 1
        for e in divisors(d):
            if e < d:
                num, r = pdivmod(num, cyclo(e))
                assert r == [0]
        _cyclo_cache[d] = num
    return _cyclo_cache[d]

def g_poly(t):
    return [4] * (2 * t - 1) + [1]

def phi_eval(d, r, p):
    return peval_mod(cyclo(d), r, p)

# ---------- generators are units (Phi_3 at t=18 excepted) ----------

for t, ds in [(17, [3, 11, 33]), (19, [37]), (18, [5, 7, 35])]:
    g = g_poly(t)
    for d in ds:
        assert (2 * t - 1) % d == 0 and d > 2 and phi_euler(d) % 2 == 0
        _, r = pdivmod(padd(g, [-1]), cyclo(d))     # Phi_d | G_t - 1
        assert r == [0], (t, d)                     # N(Phi_d(u)) = +1

# K_18: (3) = P1^8 P2^9 P3^9, valuation table, ratios are units.
t = 18
g = g_poly(t)
for d in [2, 3, 4, 6, 9, 12, 18, 36]:
    assert (2 * t) % d == 0
    _, r = pdivmod(padd([0] + g, [3]), cyclo(d))    # Phi_d | x G_t + 3
    assert r == [0], d                              # ideal above 3 only
H = [1]
for factor, e in [([-1, 1], 8), ([1, 1], 9), ([1, 0, 1], 9)]:
    for _ in range(e):
        H = pmul(H, factor)
assert [c % 3 for c in H] == [c % 3 for c in g]
diff = padd(g, [-c for c in H])
assert all(c % 3 == 0 for c in diff)
M = [c // 3 for c in diff]
assert peval(M, 1) % 3 != 0 and peval(M, -1) % 3 != 0
# (u^2+1) does not divide M mod 3: evaluate M(i) in F9 = F3[i]/(i^2+1)
def eval_at_i(poly):
    a = b = 0
    for k, c in enumerate(poly):
        if k % 4 == 0: a += c
        elif k % 4 == 1: b += c
        elif k % 4 == 2: a -= c
        else: b -= c
    return (a % 3, b % 3)
assert eval_at_i(M) != (0, 0)                       # Dedekind: 3 not | index

val_table = {}
for d in [2, 3, 4, 6, 9, 12, 18, 36]:
    ph = cyclo(d)
    support = (peval(ph, 1) % 3 == 0, peval(ph, -1) % 3 == 0,
               eval_at_i(ph) == (0, 0))
    assert sum(support) == 1, (d, support)
    lognorm = 1 if d == 2 else phi_euler(d)         # |N| = 3^lognorm
    f = (1, 1, 2)
    v = tuple(lognorm // f[i] if support[i] else 0 for i in range(3))
    assert sum(f[i] * v[i] for i in range(3)) == lognorm
    val_table[d] = v
assert val_table == {2: (0, 1, 0), 3: (2, 0, 0), 4: (0, 0, 1),
                     6: (0, 2, 0), 9: (6, 0, 0), 12: (0, 0, 2),
                     18: (0, 6, 0), 36: (0, 0, 6)}
# pi = u^18/2 integral (pi^2 = 1 + 3S), (pi-1)(pi+1) = -3/(u+3);
# residues pi = 2 mod P1,P2 and pi = 1 mod P3 pin the valuations.
lhs = [0] * (2 * t + 1); lhs[2 * t] = 1
lhs = padd(lhs, [-4 * c for c in padd([1], [3] * (2 * t - 1))])
assert pdivmod(lhs, g)[1] == [0]
lhs = [0] * (2 * t + 1); lhs[0] = -4; lhs[2 * t] = 1
assert pdivmod(padd(pmul([3, 1], lhs), [12]), g)[1] == [0]
val_pi_minus, val_pi_plus = (0, 0, 9), (8, 9, 0)
assert tuple(a + b for a, b in zip(val_pi_minus, val_pi_plus)) == (8, 9, 9)

def vsub(a, b): return tuple(x - y for x, y in zip(a, b))
def vmul(k, a): return tuple(k * x for x in a)
ratios_v = [
    vsub(vmul(3, val_table[3]), val_table[9]),
    vsub(val_table[6], vmul(2, val_table[2])),
    vsub(val_table[18], vmul(6, val_table[2])),
    vsub(val_table[12], vmul(2, val_table[4])),
    vsub(val_pi_minus, vmul(9, val_table[4])),
    vsub(val_pi_plus, tuple(a + b for a, b in
                            zip(vmul(4, val_table[3]), vmul(9, val_table[2])))),
]
assert ratios_v == [(0, 0, 0)] * 6                  # ideal (1): units
print("generators: Phi_d (d|2t-1) norm +1 units; K_18 ratios ideal (1);")
print("  Phi_3(u) at t=18 has ideal P1^2, not a unit")

# ---------- functionals: simple roots mod p, character rows over F_q ----------

def elements(t, extra_phi3=False):
    if t == 17:
        els = [("-1", lambda r, p: p - 1),
               ("Phi3", lambda r, p: phi_eval(3, r, p)),
               ("Phi11", lambda r, p: phi_eval(11, r, p)),
               ("Phi33", lambda r, p: phi_eval(33, r, p))]
    elif t == 19:
        els = [("-1", lambda r, p: p - 1),
               ("Phi37", lambda r, p: phi_eval(37, r, p))]
    else:
        els = [("-1", lambda r, p: p - 1),
               ("Phi5", lambda r, p: phi_eval(5, r, p)),
               ("Phi7", lambda r, p: phi_eval(7, r, p)),
               ("Phi35", lambda r, p: phi_eval(35, r, p)),
               ("Phi3^3/Phi9", lambda r, p: pow(phi_eval(3, r, p), 3, p)
                * pow(phi_eval(9, r, p), -1, p) % p),
               ("Phi6/Phi2^2", lambda r, p: phi_eval(6, r, p)
                * pow(phi_eval(2, r, p), -2, p) % p),
               ("Phi18/Phi2^6", lambda r, p: phi_eval(18, r, p)
                * pow(phi_eval(2, r, p), -6, p) % p),
               ("Phi12/Phi4^2", lambda r, p: phi_eval(12, r, p)
                * pow(phi_eval(4, r, p), -2, p) % p),
               ("(pi-1)/Phi4^9", lambda r, p: (pow(r, 18, p) * pow(2, -1, p) - 1)
                * pow(phi_eval(4, r, p), -9, p) % p),
               ("(pi+1)/(Phi3^4Phi2^9)", lambda r, p:
                (pow(r, 18, p) * pow(2, -1, p) + 1)
                * pow(phi_eval(3, r, p), -4, p)
                * pow(phi_eval(2, r, p), -9, p) % p)]
        if extra_phi3:
            els.append(("Phi3", lambda r, p: phi_eval(3, r, p)))
    return els

def primes_upto(N):
    sieve = [True] * (N + 1)
    out = []
    for i in range(2, N + 1):
        if sieve[i]:
            out.append(i)
            for j in range(i * i, N + 1, i):
                sieve[j] = False
    return out

def primitive_root(p):
    n, fac, d = p - 1, [], 2
    while d * d <= n:
        if n % d == 0:
            fac.append(d)
            while n % d == 0:
                n //= d
        d += 1
    if n > 1:
        fac.append(n)
    for gen in range(2, p):
        if all(pow(gen, (p - 1) // q, p) != 1 for q in fac):
            return gen
    raise AssertionError(p)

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

def row_at(t, els, p, r, q):
    """Character row at simple root r of G_t mod p, or None if the
    functional is unavailable (not a simple root, q not | p-1, or a
    generator value/denominator vanishes mod p)."""
    if (p - 1) % q != 0:
        return None
    if r == 1:
        if (8 * t - 3) % p != 0:
            return None
        n = 2 * t - 1
        deriv = (n + 4 * sum(range(1, n))) % p      # G_t'(1)
    else:
        if (pow(r, 2 * t, p) + 3 * pow(r, 2 * t - 1, p) - 4) % p != 0:
            return None                             # (r-1) G_t(r) != 0
        deriv = (2 * t * pow(r, 2 * t - 1, p)
                 + 3 * (2 * t - 1) * pow(r, 2 * t - 2, p)) \
            * pow(r - 1, -1, p) % p                 # G_t'(r), N(r)=0
    if deriv == 0:
        return None                                 # not simple: no Hensel
    try:
        vals = [f(r, p) % p for _, f in els]
    except ValueError:
        return None                                 # denominator 0 mod p
    if any(v == 0 for v in vals):
        return None
    if q == 2:
        return [0 if pow(v, (p - 1) // 2, p) == 1 else 1 for v in vals]
    zeta = pow(primitive_root(p), (p - 1) // q, p)
    logs = {pow(zeta, k, p): k for k in range(q)}
    row = [logs[pow(v, (p - 1) // q, p)] for v in vals]
    assert row[0] == 0                              # -1 is an odd-q power
    return row

def saturation_rank(t, els, q, p_max=3000):
    rows, chosen = [], []
    if q == 2:
        rows.append([1] + [0] * (len(els) - 1))     # real sign row
        chosen.append(("real", None))
    want = len(els) if q == 2 else len(els) - 1
    for p in primes_upto(p_max):
        if p <= 3 or (p - 1) % q != 0:
            continue
        for r in range(p):
            row = row_at(t, els, p, r, q)
            if row is None:
                continue
            if rank_fq(rows + [row], q) > rank_fq(rows, q):
                rows.append(row)
                chosen.append((p, r))
        if rank_fq(rows, q) >= want:
            break
    return rank_fq(rows, q), want, chosen

# ---------- claimed ranks, q in {2,3,5,7}, plus extension to q <= 31 ----------

summary = {}
for t, extra, label in [(17, False, "K17"), (19, False, "K19"),
                        (18, False, "K18"), (18, True, "K18+Phi3")]:
    els = elements(t, extra)
    for q in [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31]:
        rank, want, chosen = saturation_rank(t, els, q)
        assert rank == want, (label, q, rank, want, chosen)
        summary[(label, q)] = (rank, chosen)
        if q in (2, 3, 5, 7):
            print(f"{label} q={q}: rank {rank}/{want} functionals {chosen}")

# ---------- claimed tiny witnesses, exact rows ----------

els17 = elements(17)
wit17 = [row_at(17, els17, p, r, 2) for p, r in [(19, 6), (29, 14), (31, 12)]]
assert wit17 == [[1, 0, 0, 1], [0, 1, 0, 0], [1, 0, 1, 1]], wit17
assert rank_fq([[1, 0, 0, 0]] + wit17, 2) == 4     # real + claimed three
els19 = elements(19)
assert row_at(19, els19, 11, 9, 2) == [1, 1]
assert rank_fq([[1, 0], [1, 1]], 2) == 2
for q, p, r in [(3, 79, 34), (5, 41, 5), (7, 29, 4)]:
    assert row_at(19, els19, p, r, q) == [0, 2], (q, p, r)
print("claimed witnesses exact: K17 real+(19,6)+(29,14)+(31,12) rank 4;")
print("  K19 real+(11,9) rank 2; odd-q (79,34)/(41,5)/(29,4) rows [0,2]")

# ---------- negative control: the rank test must reject a non-pure group ----------

# <-1, Phi_37(u)^2> is not 2-saturated (Phi_37(u) outside, square inside);
# its functional rows are [*, 0], rank 1 < 2.
els_bad = [("-1", lambda r, p: p - 1),
           ("Phi37^2", lambda r, p: pow(phi_eval(37, r, p), 2, p))]
rank_bad, want_bad, _ = saturation_rank(19, els_bad, 2)
assert (rank_bad, want_bad) == (1, 2), (rank_bad, want_bad)
print("negative control: <-1,Phi37^2> rank 1/2 correctly rejected")

print("RESULT saturation k18_rank_q2=10/10_q357=9/9 k18_phi3_q2=11/11_q357=10/10 "
      "k17_q2=4/4_q357=3/3 k19_q2=2/2_q357=1/1 witnesses_exact=1 "
      "extension_prime_q_le31=1 negative_control=1 "
      "subgroup_ranks=9of17,3of16,1of18 full_unit_saturation=0 "
      "delta_paid=0 closes=0 grh=1")
print("EXIT:0")
