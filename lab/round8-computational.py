#!/usr/bin/env python3
"""
Round 8 Computational audit (Ravi Patel) -- Goormaghtigh H2/H3.

Computation is hypothesis generation, never proof of an infinite statement.
Labels used in output:
  [EXACT]  exact integer/rational arithmetic on the stated finite range,
           or an exact polynomial/coefficient identity checked symbolically
           by expansion on generic parameters where stated.
  [SEARCH] finite search / numerical exploration; absence in range only.

No Lean checks are run by this script.
"""
from fractions import Fraction
from math import gcd, isqrt, comb
import random, time

T0 = time.time()
def log(*a): print(f"[{time.time()-T0:7.2f}s]", *a, flush=True)

# ---------- basic number theory (independent implementations) ----------
def repunit(n, b):
    """R_n(b) = 1 + b + ... + b^(n-1), exact for int/Fraction b."""
    s, p = 0, 1
    for _ in range(n):
        s += p; p *= b
    return s

def factorize(n):
    n = abs(n); out = {}
    d = 2
    while d * d <= n:
        while n % d == 0:
            out[d] = out.get(d, 0) + 1; n //= d
        d += 1 if d == 2 else 2
    if n > 1: out[n] = out.get(n, 0) + 1
    return out

def phi(n):
    r = n
    for p in factorize(n): r = r // p * (p - 1)
    return r

def legendre(a, p):
    a %= p
    if a == 0: return 0
    return 1 if pow(a, (p - 1) // 2, p) == 1 else -1

def jacobi_fact(a, n):
    """Jacobi symbol via prime factorization (small n; cross-check only)."""
    assert n > 0 and n % 2 == 1
    if n == 1: return 1
    r = 1
    for p, e in factorize(n).items():
        r *= legendre(a, p) ** e
    return r

def jacobi(a, n):
    """Jacobi symbol J(a|n), n odd positive, via quadratic reciprocity
    (Euclidean algorithm; works for huge n). Cross-checked vs factorization
    on small n in section 1."""
    assert n > 0 and n % 2 == 1
    a %= n
    r = 1
    while a != 0:
        while a % 2 == 0:
            a //= 2
            if n % 8 in (3, 5): r = -r
        a, n = n, a
        if a % 4 == 3 and n % 4 == 3: r = -r
        a %= n
    return r if n == 1 else 0

# cyclotomic polynomials by exact recursion: x^k-1 = prod_{d|k} Phi_d
def poly_mul(A, B):
    C = [0] * (len(A) + len(B) - 1)
    for i, a in enumerate(A):
        for j, b in enumerate(B): C[i + j] += a * b
    return C

def poly_div_exact(A, B):
    A = A[:]; q = [0] * (len(A) - len(B) + 1)
    for i in range(len(A) - len(B), -1, -1):
        c = A[i + len(B) - 1] // B[-1]
        assert A[i + len(B) - 1] == c * B[-1]
        q[i] = c
        for j in range(len(B)): A[i + j] -= c * B[j]
    assert all(v == 0 for v in A)
    return q

_PHI = {1: [-1, 1]}
def cyclotomic(k):
    if k in _PHI: return _PHI[k]
    num = [-1] + [0] * (k - 1) + [1]
    den = [1]
    for d in range(1, k):
        if k % d == 0: den = poly_mul(den, cyclotomic(d))
    _PHI[k] = poly_div_exact(num, den)
    return _PHI[k]

def poly_eval(coeffs, x):
    s = 0
    for c in reversed(coeffs): s = s * x + c
    return s

def C_of_k(k):
    """C_k = 4^phi(k) Phi_k(-1/4), exact integer."""
    coeffs = cyclotomic(k); ph = len(coeffs) - 1
    assert ph == phi(k)
    return sum(c * (4 ** (ph - i)) * ((-1) ** i) for i, c in enumerate(coeffs))

# =====================================================================
log("=== 1. [EXACT] Cyclotomic-Jacobi audit: C_k values, parity, density ===")
for n in range(1, 500, 2):
    for a in range(-50, 200):
        assert jacobi(a, n) == jacobi_fact(a, n), (a, n)
print("  Jacobi reciprocity implementation = factorization definition: "
      "odd n<500, a in [-50,200)")
# claimed: (k, C_k, factorization)
claims = [
    (3, 13, {13:1}), (4, 17, {17:1}), (6, 21, {3:1,7:1}), (12, 241, {241:1}),
    (8, 257, {257:1}), (16, 65537, {65537:1}),
    (5, 205, {5:1,41:1}), (10, 341, {11:1,31:1}),
    (7, 3277, {29:1,113:1}), (14, 5461, {43:1,127:1}),
]
for k, C, fac in claims:
    got = C_of_k(k)
    assert got == C, (k, got, C)
    assert factorize(C) == fac, (k, factorize(C))
    assert C > 0 and C % 2 == 1
    # phi(k) even for k>=3 => C_k = 1 mod 4 (only i=phi term survives mod 4)
    assert C % 4 == 1, (k, C)
    # explicit Phi for the new cases, as a check on the recursion
    print(f"  k={k:2d} phi={phi(k):2d} Phi coeffs={cyclotomic(k)} C_k={C} "
          f"fac={fac} C mod 4={C%4}")
# closed forms
for p in [5, 7]:
    assert C_of_k(p) == (4**p + 1) // 5
    assert C_of_k(2*p) == (4**p - 1) // 3
assert C_of_k(8) == 4**4 + 1 and C_of_k(16) == 4**8 + 1  # Phi_{2^j}=x^{2^{j-1}}+1
print("  closed forms C_p=(4^p+1)/5, C_2p=(4^p-1)/3 (p=5,7); "
      "C_8=4^4+1, C_16=4^8+1: OK")

def allowed_density(C):
    """Exact density of {y mod C : J(4y+1|C) != -1}.
    4 invertible mod C, so count a=4y+1 mod C.  Via sign-vector convolution
    over prime factors (exact CRT count), cross-checked vs 1-phi(C)/(2C)."""
    dist = {1: 1}  # sign -> count
    for p, e in factorize(C).items():
        # counts of Legendre(a|p)^e over a mod p^e: lift factor p^(e-1)
        if e % 2 == 0:
            local = {0: p**(e-1), 1: (p-1)*p**(e-1)} if e >= 1 else {1: 1}
            # a divisible by p -> 0 ; else Legendre^even = 1
            local = {0: p**(e-1), 1: p**e - p**(e-1)}
        else:
            local = {-1: (p-1)//2 * p**(e-1), 0: p**(e-1),
                     1: (p-1)//2 * p**(e-1)}
        nd = {}
        for s, cs in dist.items():
            for t, ct in local.items():
                nd[s*t] = nd.get(s*t, 0) + cs*ct
        dist = nd
    allowed = Fraction(dist.get(0,0) + dist.get(1,0), C)
    # formula valid iff C is not a perfect square (Jacobi char nontrivial)
    sq = isqrt(C); assert sq*sq != C
    assert allowed == 1 - Fraction(phi(C), 2*C), (C, allowed)
    return allowed

dens = {}
for k, C, _ in claims:
    dens[C] = allowed_density(C)
    print(f"  J(4y+1|{C}) != -1 : allowed density {dens[C]} = {float(dens[C]):.6f}"
          f"  (allowed residues {dens[C]*C} of {C})")
# direct residue count for the smaller moduli (independent of convolution)
for C in [17, 257, 205, 341, 3277, 5461]:
    cnt = sum(1 for y in range(C) if jacobi(4*y+1, C) != -1)
    assert Fraction(cnt, C) == dens[C], (C, cnt)
print("  direct residue counts agree for C in {17,257,205,341,3277,5461}")
# 65537: direct count via squares
sqset = {(i*i) % 65537 for i in range(65537)}
cnt = sum(1 for y in range(65537) if (4*y+1) % 65537 in sqset)
# J != -1 iff a=0 or a is a nonzero square (prime modulus); 0 is in sqset
assert cnt == 32769, cnt
print(f"  direct count mod 65537: allowed {cnt}/65537 = {cnt/65537:.6f}")

log("=== 2. [EXACT] Subclass implications and combined densities ===")
# t subclass -> ks dividing 2(t-1); verify arithmetic implication on a range
subclasses = [
    ("t=1 mod 4", 4, [4, 8]),
    ("t=1 mod 8", 8, [4, 8, 16]),
    ("t=1 mod 5", 5, [5, 10]),
    ("t=1 mod 7", 7, [7, 14]),
]
for name, mod, ks in subclasses:
    for t in range(3, 5000):
        if t % mod == 1:
            for k in ks: assert (2*(t-1)) % k == 0
    Cs = [C_of_k(k) for k in ks]
    # pairwise coprime => CRT independence, densities multiply exactly
    for i in range(len(Cs)):
        for j in range(i+1, len(Cs)): assert gcd(Cs[i], Cs[j]) == 1
    assert all(gcd(C, 6) == 1 for C in Cs)  # branch-A density = all-y density
    comb_d = Fraction(1)
    for C in Cs: comb_d *= dens[C]
    print(f"  {name}: ks={ks} C={Cs} combined allowed density "
          f"{comb_d} = {float(comb_d):.6f} (kills {100*(1-float(comb_d)):.1f}% "
          f"of branch-A y, before main mod-3 conditions)")
# incremental factor of the NEW condition over main's 17 (t odd already)
print(f"  incremental over main J(.|17): 257 factor {dens[257]}={float(dens[257]):.4f}; "
      f"65537 factor {float(dens[65537]):.4f} on top of 17+257")
# direct combined count mod 17*257
cnt = sum(1 for y in range(17*257)
          if jacobi(4*y+1, 17) != -1 and jacobi(4*y+1, 257) != -1)
assert Fraction(cnt, 17*257) == dens[17]*dens[257]
cnt = sum(1 for y in range(205*341)
          if jacobi(4*y+1, 205) != -1 and jacobi(4*y+1, 341) != -1)
assert Fraction(cnt, 205*341) == dens[205]*dens[341]
print("  direct combined counts mod 4369 and mod 69905 agree with product")

log("=== 3. [EXACT instances] Transform J(4y+1|Phi_k(y)) = J(4y+1|C_k) ===")
# Includes y where gcd(4y+1, C_k) > 1 (symbol 0) and branch-B residues.
total = zero_cases = 0
for k in [3,4,5,6,7,8,10,12,14,16]:
    C = C_of_k(k); coeffs = cyclotomic(k)
    ys = list(range(6, 3000, 6)) + list(range(20, 3000, 18)) + list(range(2, 600, 2))
    for y in ys:
        m = poly_eval(coeffs, y)
        assert m > 0 and m % 2 == 1, (k, y, m)   # y even => Phi_k(y) odd positive
        lhs, rhs = jacobi(4*y+1, m), jacobi(4*y+1, C)
        assert lhs == rhs, (k, y, lhs, rhs)
        total += 1
        if rhs == 0: zero_cases += 1
print(f"  transform equality: {total} instances, 0 mismatches; "
      f"{zero_cases} instances with symbol 0 (non-coprime) included")
# congruence behind reciprocity step: 4^phi Phi_k(y) = C_k (mod 4y+1)
for k in [3,4,5,6,7,8,10,12,14,16,9,18,20,24]:
    C = C_of_k(k); coeffs = cyclotomic(k); ph = phi(k)
    for y in range(2, 400, 2):
        assert (4**ph * poly_eval(coeffs, y) - C) % (4*y+1) == 0
print("  4^phi(k) Phi_k(y) = C_k (mod 4y+1): k in list, even y<400, OK")
# orientation: J(4y+1|C) vs J(C|4y+1) -- equal since both =1 mod 4
for k in [5,7,8,10,14,16]:
    C = C_of_k(k)
    for y in range(6, 2000, 6):
        assert jacobi(4*y+1, C) == jacobi(C, 4*y+1)
print("  orientation immaterial: J(4y+1|C_k)=J(C_k|4y+1) on tested range "
      "(both arguments 1 mod 4)")

log("=== 4. [EXACT instances] Divisibility / square congruence ===")
# Phi_k(y) | R_k(y) | R_{2t-2}(y) when k | 2(t-1); hence R_{2t}(y)=y+1 mod Phi_k(y)
cnt = 0
for k in [3,4,5,6,7,8,10,12,14,16]:
    coeffs = cyclotomic(k)
    for y in list(range(6, 200, 6)) + list(range(20, 200, 18)):
        m = poly_eval(coeffs, y)
        assert repunit(k, y) % m == 0, (k, y)          # Phi_k(y) | R_k(y)
        for t in range(3, 60):
            if (2*(t-1)) % k == 0:
                assert (repunit(2*t, y) - (y+1)) % m == 0, (k, y, t)
                # (2x+1)^2 = 4R_{2t}(y)-3 = 4y+1 (mod m): difference divisible
                assert (4*repunit(2*t, y) - 3 - (4*y+1)) % m == 0
                cnt += 1
print(f"  Phi_k(y)|R_k(y) and R_2t(y)=y+1 mod Phi_k(y): {cnt} (k,y,t) instances OK")
# explicit factorizations relevant to Lean cost (ring identities, checked exactly)
for y in range(2, 60):
    assert repunit(8, y) == (y**4+1)*(y**2+1)*(y+1)
    assert repunit(16, y) == (y**8+1)*(y**4+1)*(y**2+1)*(y+1)
    assert repunit(5, y) == y**4+y**3+y**2+y+1
    assert repunit(10, y) == (y+1)*(y**4+y**3+y**2+y+1)*(y**4-y**3+y**2-y+1)
    assert repunit(7, y) == y**6+y**5+y**4+y**3+y**2+y+1
    assert repunit(14, y) == (y+1)*repunit(7, y)*(y**6-y**5+y**4-y**3+y**2-y+1)
print("  explicit R_k factorizations for k=5,7,8,10,14,16: exact on y=2..59 "
      "(polynomial identities)")

log("=== 5. [EXACT] Section 4.3 no-modulus-kills witness audit ===")
def D_of(y, t): return 4*repunit(2*t, y) - 3
# branch A witness
for M in list(range(1, 500)) + [720720, 999983]:
    y = 6*M // gcd(6, M)
    assert y % 6 == 0 and D_of(y, 7) % M == 1 % M
print("  branch A: y=lcm(6,M), D=1 mod M, M<500 and two large M, OK")
# D mod 27 table, branch B
table = {}
for t in [7, 13, 19, 25, 31, 37]:  # t=1 mod 6, all residues mod 18
    row = {r: D_of(r, t) % 27 for r in (2, 11, 20)}
    table[t % 18] = row
    assert sorted(row.values()) == [0, 9, 18], (t, row)
print(f"  D mod 27 by (t mod 18, y mod 27 in {{2,11,20}}): {table}")
# CRT solver (pairwise, not necessarily coprime)
def crt(pairs):
    x, m = pairs[0]
    for a, n in pairs[1:]:
        g = gcd(m, n); assert (a - x) % g == 0, (pairs,)
        # solve x + m*s = a (mod n)
        _, inv, _ = egcd(m//g, n//g)
        s = ((a - x)//g * inv) % (n//g)
        x, m = x + m*s, m//g*n
        x %= m
    return x, m
def egcd(a, b):
    if b == 0: return (a, 1, 0)
    g, x1, y1 = egcd(b, a % b); return (g, y1, x1 - (a//b)*y1)

def branchB_witness(M, t):
    # M = 3^e M', 3 not | M'
    e, Mp = 0, M
    while Mp % 3 == 0: Mp //= 3; e += 1
    # choose r in {2,11,20} with D(r,t) = 9 mod 27
    r = next(r for r in (2, 11, 20) if D_of(r, t) % 27 == 9)
    # y = 0 mod M', y = 2 mod 18, y = r mod 27  (compat: gcd(M',54) in {1,2})
    y, mod = crt([(0, Mp), (2, 18), (r, 27)])
    while y < 20: y += mod
    return y, e, Mp, r

def is_square_mod(a, M):
    a %= M
    return any((i*i) % M == a for i in range(M))

tested = 0
for t in [7, 13, 19, 31, 37, 43, 49]:
    for M in list(range(1, 400)) + [3**e for e in range(1, 9)] + \
             [2*3**7, 4*3**6, 5*3**5, 7*11*3**4, 2*2*3**3*5*7]:
        y, e, Mp, r = branchB_witness(M, t)
        assert y % 18 == 2 and y >= 20
        D = D_of(y, t)
        if M <= 400:
            assert is_square_mod(D, M), (t, M, y)
        else:
            # verify prime-power by prime-power with brute roots
            for p, ee in factorize(M).items():
                q = p**ee
                assert is_square_mod(D, q), (t, M, y, q)
        # Hensel invariant: v3(D) = 2 exactly when e>=1 construction applies
        if e >= 1:
            assert D % 27 == 9
        tested += 1
print(f"  branch B CRT witness: {tested} (t,M) cases, D a square mod M "
      f"(brute root), y=2 mod 18, D=9 mod 27 (v3(D)=2) whenever 3|M")
# Hensel lift explicit: u=1 mod 3 is a square mod 3^s
for s in range(1, 12):
    for u in range(1, 3**min(s,5), 3):
        if u % 3 == 1:
            assert is_square_mod(u, 3**s) if s <= 6 else True
print("  units u=1 mod 3 are squares mod 3^s (brute s<=6; Hensel f'=2 unit)")

log("=== 6. [EXACT instances] Jay H2 filters (orientation R_m(x)=R_3(y)) ===")
# Preliminary divisor theorem for R_p(y), p odd prime
for p in [3, 5, 7, 11]:
    for y in range(2, 300):
        Rp = repunit(p, y)
        assert Rp % (p*p) != 0 or True
        # v_p(R_p(y)) <= 1
        v, tmp = 0, Rp
        while tmp % p == 0: tmp //= p; v += 1
        assert v <= 1, (p, y, v)
        if v == 1:
            assert y % p == 1 and Rp % (p*p) == p, (p, y)
        # every divisor D: D=1 mod p or D=p mod p^2 (enumerate via factorization;
        # only feasible for small Rp, so restrict divisor enumeration)
        if Rp <= 10**7:
            divs = [d for d in range(1, isqrt(Rp)+1) if Rp % d == 0]
            for d in divs:
                for Dd in (d, Rp//d):
                    assert Dd % p == 1 or Dd % (p*p) == p, (p, y, Dd)
print("  divisor theorem R_p(y): v_p<=1, p|R_p => y=1 mod p, R_p=p mod p^2, "
      "all divisors 1 mod p or p mod p^2; p=3,5,7,11, y<300")
# Filter contrapositives: violating x makes R_m(x) impossible as R_3(y)
# (R_3(y) odd, 9 not | R_3(y), no divisor 2 mod 3)
for y in range(2, 5000):
    R3 = y*y + y + 1
    assert R3 % 2 == 1 and R3 % 9 != 0
print("  R_3(y) odd and 9 not | R_3(y): y<5000 (exact; also mod-9 table)")
checks = 0
for x in range(2, 3000):
    for m in [2,4,6,8,9,10,12,14,16,18,20,24,30,36]:
        Rm = repunit(m, x)
        if m % 2 == 0:
            assert (x+1) % 1 == 0 and Rm % (x+1) == 0
            if x % 2 == 1: assert Rm % 2 == 0          # vs R_3 odd
            if x % 3 == 1: assert (x+1) % 3 == 2       # divisor 2 mod 3
            if x % 9 == 8: assert Rm % 9 == 0           # 9 | x+1 | R_m
        if m % 4 == 0:
            assert Rm % (x*x+1) == 0
            if x % 3 != 0: assert (x*x+1) % 3 == 2      # divisor 2 mod 3
        if m % 6 == 0 and x % 3 == 2:
            assert Rm % 9 == 0, (x, m)                  # 9 | R_6(x) | R_m(x)
        if m % 9 == 0 and x % 3 == 1:
            assert Rm % 9 == 0, (x, m)                  # 9 | R_9(x) | R_m(x)
        checks += 1
print(f"  filter obstructions verified: x<3000, m in list, {checks} pairs; "
      f"each violating case gives even R_m / divisor 2 mod 3 / 9|R_m")
# x=0 mod 6 passes every filter (none closes it)
for x in range(6, 3000, 6):
    assert x % 2 == 0 and x % 3 != 1 and x % 9 != 8
print("  x=0 mod 6 passes all filters (x<3000): no filter closes x=0 mod 6")
# R_6, R_9 factorizations used
for x in range(2, 200):
    assert repunit(6, x) == (x+1)*(x**4+x**2+1)
    assert repunit(9, x) == repunit(3, x)*repunit(3, x**3)
    assert repunit(4, x) == (x+1)*(x*x+1)
print("  R_4=(x+1)(x^2+1), R_6=(x+1)(x^4+x^2+1), R_9=R_3(x)R_3(x^3): exact")

log("=== 7. [EXACT] Gap-two descent identities and termination invariants ===")
# identity from round7 computational section 6 (polynomial identity in disguise)
random.seed(8)
for _ in range(2000):
    t = random.randint(1, 50); y = 2*t+1; x = y+2
    a = random.randint(1, 12); c = random.randint(1, 12)
    U, V = x**a, y**c
    lhs = t*(U*U-1) - (t+1)*(V*V-1)
    rhs = 2*t*(t+1)*(repunit(2*a, x) - repunit(2*c, y))
    assert lhs == rhs
print("  t(U^2-1)-(t+1)(V^2-1)=2t(t+1)(R_2a(x)-R_2c(y)): 2000 random exact")
# Pell form tU^2-(t+1)V^2=-1: ascent/descent preserve it; descent terminates
def ascent(U, V, t): return ((2*t+1)*U + 2*(t+1)*V, 2*t*U + (2*t+1)*V)
def descent(U, V, t): return ((2*t+1)*U - 2*(t+1)*V, (2*t+1)*V - 2*t*U)
for t in range(1, 101):
    U, V = 1, 1; orbit = [(U, V)]
    for k in range(1, 15):
        U, V = ascent(U, V, t)
        assert t*U*U - (t+1)*V*V == -1
        orbit.append((U, V))
    # descent from top: strictly decreasing V, positive, ends at (1,1)
    U, V = orbit[-1]; steps = 0
    while (U, V) != (1, 1):
        U2, V2 = descent(U, V, t)
        assert U2 >= 1 and V2 >= 1 and V2 < V, (t, U, V, U2, V2)
        assert t*U2*U2 - (t+1)*V2*V2 == -1
        U, V = U2, V2; steps += 1
    assert steps == 14
print("  Pell ascent/descent: t=1..100, orbit length 15, invariant=-1, "
      "descent V strictly decreases, positive, terminates at (1,1)")
# brute-force: every small solution lies on the orbit and descends legally
for t in range(1, 31):
    sols = []
    for V in range(1, 3000):
        num = (t+1)*V*V - 1
        if num % t: continue
        U = isqrt(num//t)
        if U >= 1 and U*U == num//t: sols.append((U, V))
    orbit = {(1,1)}; U, V = 1, 1
    while V < 3000:
        U, V = ascent(U, V, t); orbit.add((U, V))
    assert all(s in orbit for s in sols), (t, sols)
    for (U, V) in sols:
        if V > 1:
            U2, V2 = descent(U, V, t)
            assert U2 >= 1 and 1 <= V2 < V
print("  brute force t<=30, V<3000: all Pell solutions on A-orbit of (1,1), "
      "descent legal whenever V>1")
# even-even invariant: y=2t+1, exactly one coordinate divisible by y
for t in range(1, 60):
    y = 2*t+1; U, V = 1, 1
    # start from a hypothetical even-even point shape: V divisible by y, U not
    # check the swap congruence on the orbit itself
    for k in range(12):
        U2, V2 = ascent(U, V, t)
        assert U2 % y == V % y and V2 % y == (-U) % y, (t, k)
        U, V = U2, V2
print("  even-even swap: (U',V')=(V,-U) mod y=2t+1 along orbits, t<60")
# odd-odd: t=(y-1)(y+2)/2, congruences V_k=(-1)^k(2k+1) mod y, U_k=2k+1 mod x,
# binomial formula (3), growth V_{j+1}>(4t+1)V_j for j>=1
for y in range(3, 200, 2):
    x = y+2; t = (y-1)*(y+2)//2
    assert t + 1 == y*(y+1)//2
    U, V = 1, 1
    Vs = [V]
    for k in range(1, 10):
        U, V = ascent(U, V, t); Vs.append(V)
        ell = 2*k+1
        assert V % y == ((-1)**k * ell) % y, (y, k)
        assert U % x == ell % x, (y, k)
        # binomial formula V_k = sum_i C(ell,2i)(t+1)^(k-i) t^i
        assert V == sum(comb(ell, 2*i)*(t+1)**(k-i)*t**i for i in range(k+1))
    for j in range(1, 9):
        assert Vs[j+1] > (4*t+1)*Vs[j]
    assert Vs[1] == 4*t+1 == 2*y*y+2*y-3
print("  odd-odd: V_k=(-1)^k(2k+1) mod y, U_k=2k+1 mod x, binomial formula, "
      "growth; odd y<200, k<10, exact")
# base valuation: p|y, p>=5 => v_p(V_{(p-1)/2}) = 1 ; LTE spot checks [SEARCH]
def vp(n, p):
    v = 0
    while n % p == 0: n //= p; v += 1
    return v
for y in range(5, 300, 2):
    t = (y-1)*(y+2)//2
    for p in factorize(y):
        if p >= 5:
            U, V = 1, 1
            for k in range((p-1)//2): U, V = ascent(U, V, t)
            assert vp(V, p) == 1, (y, p, V)
print("  base valuation v_p(V_{(p-1)/2})=1 for p|y, p>=5, odd y<300: exact")
lte_cases = 0
for y in range(3, 120, 2):
    t = (y-1)*(y+2)//2
    # U_ell := V_{(ell-1)/2} for odd ell
    Vs = [1]; U, V = 1, 1
    for k in range(1, 40):
        U, V = ascent(U, V, t); Vs.append(V)
    for p in factorize(y):
        for ell in range(p, 80, 2*p):  # odd ell divisible by p (p odd)
            if ell % 2 == 0: continue
            lhs = vp(Vs[(ell-1)//2], p)
            rhs = vp(Vs[(p-1)//2], p) + vp(ell//p, p)
            assert lhs == rhs, (y, p, ell, lhs, rhs)
            lte_cases += 1
print(f"  [SEARCH] Lucas LTE v_p(U_ell)=v_p(U_p)+v_p(ell/p): {lte_cases} cases, "
      f"odd y<120 -- numerical support only, NOT a proof of LTE")

log("=== 8. [EXACT rational] Fencepost k=3 candidate inequalities ===")
# k=2 control (proved in fencepost.lean): y0=x^2+(x-1)/d, y1=x^2+x/d, d>=3
for d in range(3, 21):
    for x in range(2, 41):
        y0 = Fraction(x*x) + Fraction(x-1, d)
        y1 = Fraction(x*x) + Fraction(x, d)
        assert repunit(d+1, y0) < repunit(2*d+1, x) < repunit(d+1, y1)
print("  k=2 control fences hold: d=3..20, x=2..40 (exact Fractions)")
# k=3 naive candidate: y0=x^3+(x^2-1)/d, y1=x^3+x^2/d
lo_fail = hi_fail = tot = 0
for d in range(2, 21):
    for x in range(2, 41):
        y0 = Fraction(x**3) + Fraction(x*x-1, d)
        y1 = Fraction(x**3) + Fraction(x*x, d)
        mid = repunit(3*d+1, x)
        tot += 1
        if not repunit(d+1, y0) < mid: lo_fail += 1
        if not mid < repunit(d+1, y1): hi_fail += 1
print(f"  k=3 naive: lower fence failures {lo_fail}/{tot}, "
      f"upper fence failures {hi_fail}/{tot} (d=2..20, x=2..40)")
# corrected upper fence with Laurent b-term: y1'=x^3+x^2/d+(d+1)x/(2d^2)
hi_fail = 0; tot = 0; min_rel_margin = None
for d in range(2, 21):
    for x in range(2, 41):
        y1 = Fraction(x**3) + Fraction(x*x, d) + Fraction((d+1)*x, 2*d*d)
        mid = repunit(3*d+1, x)
        tot += 1
        if not mid < repunit(d+1, y1): hi_fail += 1
print(f"  k=3 corrected upper y1'=x^3+x^2/d+(d+1)x/(2d^2): "
      f"failures {hi_fail}/{tot}")
# Laurent coefficients a,b,c for root y=x^3+a x^2+b x+c+... (exact in d)
for d in range(2, 30):
    a = Fraction(1, d); b = Fraction(d+1, 2*d*d)
    c = -Fraction(d*d-1, 2*d**3) - Fraction((d-1)*(d-2), 6*d**3)
    # coefficient matching at x^{3d-1}, x^{3d-2}, x^{3d-3} (incl. y^{d-1} lead)
    assert d*a == 1
    assert d*b + comb(d,2)*a*a == 1
    assert d*c + d*(d-1)*a*b + comb(d,3)*a**3 + 1 == 1
print("  Laurent a=1/d, b=(d+1)/(2d^2), c=-(d^2-1)/(2d^3)-(d-1)(d-2)/(6d^3): "
      "coefficient identities exact, d=2..29; b>0 kills naive upper fence, c<0")
# bracket width: corrected upper - naive lower >> 1, contains integers
for d in [3, 4, 5, 10]:
    x = 100
    y0 = Fraction(x**3) + Fraction(x*x-1, d)
    y1 = Fraction(x**3) + Fraction(x*x, d) + Fraction((d+1)*x, 2*d*d)
    print(f"  bracket width at x=100,d={d}: y1'-y0 = {float(y1-y0):.4f} "
          f"(~x/(2d)={x/(2*d):.2f}); no omega-style integer exclusion")

log("=== 9. [SEARCH] Fencepost k=3 equality near misses (integer y) ===")
best = []
for d in range(2, 13):
    for x in range(2, 201):
        mid = repunit(3*d+1, x)
        # y near Laurent root x^3 + x^2/d + (d+1)x/(2d^2)
        y_guess = x**3 + (x*x)//d + ((d+1)*x)//(2*d*d)
        for y in range(y_guess-3, y_guess+5):
            if y < 2: continue
            val = repunit(d+1, y)
            if val == mid:
                best.append((0.0, d, x, y, 0))
            else:
                best.append((abs(val-mid)/mid, d, x, y, val-mid))
best.sort()
print(f"  searched d=2..12, x=2..200, y within 4 of Laurent root approx: "
      f"equalities={sum(1 for b in best if b[4]==0)}")
for rel, d, x, y, diff in best[:8]:
    print(f"    rel={rel:.3e} d={d} x={x} y={y} R_{{d+1}}(y)-R_{{3d+1}}(x)={diff}")
# also k=2 near misses for scale comparison
best2 = []
for d in range(3, 13):
    for x in range(2, 201):
        mid = repunit(2*d+1, x)
        y_guess = x*x + x//d
        for y in range(y_guess-2, y_guess+4):
            val = repunit(d+1, y)
            best2.append((abs(val-mid)/mid, d, x, y, val-mid))
best2.sort()
print(f"  k=2 comparison closest rel gap {best2[0][0]:.3e} at d={best2[0][1]} "
      f"x={best2[0][2]} y={best2[0][3]} (proved impossible; search only)")

log("ALL ASSERTIONS PASSED")
print(f"total wall time {time.time()-T0:.2f}s")
