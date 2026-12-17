#!/usr/bin/env python3
"""
Round 7 computational: H2/H3 exclusions for Goormaghtigh.
Computation is hypothesis generation / exact finite-range checking, never proof
of the infinite statement.  Where a derivation is given in the .md report
(cyclotomic-Jacobi transform, no-modulus-kills witness), this script verifies
the arithmetic instances, factorizations, densities and finite ranges.

Notation: R_n(y) = 1 + y + ... + y^(n-1).  H2: x^2+x+1 = R_{2t}(y), i.e.
(2x+1)^2 = D := 4 R_{2t}(y) - 3.  Branch A: y = 0 mod 6, t >= 3.
Branch B: y = 2 mod 18, t = 1 mod 6, t >= 7 (main R1.H2.R1 leaves).
"""
import math, time, random
from fractions import Fraction
from bisect import bisect_left

T0 = time.time()
def stamp(msg):
    print(f"[{time.time()-T0:7.2f}s] {msg}", flush=True)

def jacobi(a, n):
    """Jacobi symbol (a/n), n odd positive."""
    assert n > 0 and n % 2 == 1
    a %= n
    r = 1
    while a:
        while a % 2 == 0:
            a //= 2
            if n % 8 in (3, 5):
                r = -r
        a, n = n, a
        if a % 4 == 3 and n % 4 == 3:
            r = -r
        a %= n
    return r if n == 1 else 0

def is_square(n):
    if n < 0:
        return False
    s = math.isqrt(n)
    return s * s == n

def repunit(y, n):
    return sum(y ** i for i in range(n))

# sanity: known solutions are found by the discriminant test
assert 4 * repunit(2, 5) - 3 == 11 ** 2
assert 4 * repunit(2, 13) - 3 == 181 ** 2
stamp("sanity: (n,y)=(5,2),(13,2) discriminants are 11^2, 181^2")

# ----------------------------------------------------------------------------
stamp("=== 1. Direct exact H2 search: 4 R_{2t}(y)-3 a perfect square? ===")
def search_branch(name, ys, ts):
    """ys iterable of bases, ts sorted list of t. Incremental repunit in t."""
    pairs = 0
    hits = []
    ycount = 0
    for y in ys:
        ycount += 1
        # R_{2t} for smallest t, then step t -> t+1 adds y^{2t}+y^{2t+1}
        t_prev = ts[0]
        R = repunit(y, 2 * t_prev)
        pw = y ** (2 * t_prev)
        for t in ts:
            while t_prev < t:
                R += pw + pw * y
                pw *= y * y
                t_prev += 1
            pairs += 1
            if is_square(4 * R - 3):
                hits.append((y, t))
    print(f"{name}: y-count={ycount} t-values={ts[0]}..{ts[-1]} "
          f"({len(ts)} values) pairs={pairs} square-hits={hits}")
    return pairs, hits

search_branch("A1 y=0 mod 6, y<=1,000,000, t=3..20",
              range(6, 1_000_001, 6), list(range(3, 21)))
search_branch("A2 y=0 mod 6, y<=6,000, t=3..200",
              range(6, 6_001, 6), list(range(3, 201)))
search_branch("B1 y=2 mod 18, 20<=y<=1,000,000, t=7,13,...,49",
              range(20, 1_000_001, 18), list(range(7, 50, 6)))
search_branch("B2 y=2 mod 18, 20<=y<=5,000, t=7,13,...,199",
              range(20, 5_001, 18), list(range(7, 200, 6)))
# divisor condition in branch B (every divisor of t is 1 mod 6), for reference
def all_div_1mod6(t):
    return all(d % 6 == 1 for d in range(1, t + 1) if t % d == 0)
print("branch-B t<=61 with every divisor 1 mod 6:",
      [t for t in range(7, 62, 6) if all_div_1mod6(t)])

# ----------------------------------------------------------------------------
stamp("=== 2. Main's Jacobi residue sets: recomputation and density cut ===")
S17 = [a for a in range(17) if jacobi(4 * a + 1, 17) != -1]
S13 = [a for a in range(13) if jacobi(4 * a + 1, 13) != -1]
S7 = [a for a in range(7) if jacobi(4 * a + 1, 7) != -1]
S19 = [a for a in range(19) if jacobi(8 * a - 7, 19) != 1]
n241 = sum(1 for a in range(241) if jacobi(4 * a + 1, 241) != -1)
print("y mod 17 allowed (t odd):", S17)
print("y mod 13 allowed (t=1 mod 3):", S13)
print("y mod 7 allowed (t=1 mod 3):", S7)
print("y mod 19 allowed (t=2 mod 3, 3|y):", S19)
print(f"y mod 241 allowed count (t=1 mod 6): {n241}/241")
assert S17 == [0, 2, 3, 4, 5, 6, 8, 12, 13]
assert S13 == [0, 2, 3, 4, 6, 7, 12]
assert S7 == [0, 2, 5, 6]
assert S19 == [0, 5, 6, 8, 9, 12, 13, 14, 15, 17]
assert n241 == 121

def main_conditions_ok(y, t):
    if t % 2 == 1 and y % 17 not in S17:
        return False
    if t % 3 == 1 and (y % 7 not in S7 or y % 13 not in S13):
        return False
    if t % 3 == 2 and y % 19 not in S19:
        return False
    if t % 6 == 1 and jacobi(4 * y + 1, 241) == -1:
        return False
    return True

# density of y (within branch A, moduli coprime to 6) passing main conditions,
# by t mod 6; exact fractions
dens = {}
for tc in range(6):
    d = Fraction(1)
    if tc % 2 == 1:
        d *= Fraction(len(S17), 17)
    if tc % 3 == 1:
        d *= Fraction(len(S7), 7) * Fraction(len(S13), 13)
    if tc % 3 == 2:
        d *= Fraction(len(S19), 19)
    if tc % 6 == 1:
        d *= Fraction(n241, 241)
    dens[tc] = d
    print(f"main-condition y-density, t={tc} mod 6: {d} = {float(d):.4f}")
print("branch B (t=1 mod 6, all conditions) density within branch:",
      f"{dens[1]} = {float(dens[1]):.4f}")

# empirical survivor counts, branch A y<=600k, one t per class mod 6
for t in range(3, 9):
    ys = range(6, 600_001, 6)
    surv = sum(1 for y in ys if main_conditions_ok(y, t))
    print(f"empirical branch A y<=600000 t={t}: survivors {surv}/100000 "
          f"= {surv/100000:.4f} (density {float(dens[t%6]):.4f})")
ys = list(range(20, 600_001, 18))
surv = sum(1 for y in ys if main_conditions_ok(y, 7))
print(f"empirical branch B y<=600000 t=7: survivors {surv}/{len(ys)} "
      f"= {surv/len(ys):.4f} (density {float(dens[1]):.4f})")

# ----------------------------------------------------------------------------
stamp("=== 3. Cyclotomic-Jacobi extension: k | 2(t-1) ===")
# If k>=2 and k | 2(t-1) then Phi_k(y) | R_{2t}(y)-R_2(y), so
# (2x+1)^2 = 4R_{2t}(y)-3 = 4y+1 (mod Phi_k(y)), hence
# J(4y+1 | Phi_k(y)) != -1.  For even y, reciprocity (see report) gives
# J(4y+1 | Phi_k(y)) = J(4y+1 | C_k), C_k = 4^{phi(k)} Phi_k(-1/4) > 0 odd.
from sympy import cyclotomic_poly, symbols, Poly, factorint
Y = symbols('y')
_phi_cache = {}
def phi_coeffs(k):
    """Coefficients of Phi_k, low to high."""
    if k not in _phi_cache:
        p = Poly(cyclotomic_poly(k, Y), Y)
        _phi_cache[k] = [int(c) for c in reversed(p.all_coeffs())]
    return _phi_cache[k]

def C_of_k(k):
    coeffs = phi_coeffs(k)
    d = len(coeffs) - 1
    C = sum(Fraction(c) * Fraction(-1, 4) ** i
            for i, c in enumerate(coeffs)) * 4 ** d
    assert C.denominator == 1
    return int(C)

def phi_eval(k, y):
    return sum(c * y ** i for i, c in enumerate(phi_coeffs(k)))

# exact verification of the transform identity on instances
checks = bad = 0
for k in range(2, 31):
    C = C_of_k(k)
    assert C > 0 and C % 2 == 1
    for y in range(6, 500, 6):
        checks += 1
        if jacobi(4 * y + 1, phi_eval(k, y)) != jacobi(4 * y + 1, C):
            bad += 1
print(f"transform J(4y+1|Phi_k(y)) = J(4y+1|C_k): {checks} instances "
      f"(k=2..30, y=6..498 step 6), mismatches={bad}")
assert bad == 0
# divisibility instance check: Phi_k(y) | R_{2t}(y)-R_2(y) when k | 2(t-1)
checks = 0
for t in range(3, 31):
    for k in range(2, 2 * (t - 1) + 1):
        if (2 * (t - 1)) % k:
            continue
        for y in (6, 12, 20, 30):
            assert (repunit(y, 2 * t) - repunit(y, 2)) % phi_eval(k, y) == 0
            checks += 1
print(f"divisibility Phi_k(y) | R_{{2t}}(y)-R_2(y): {checks} instances OK")

print("k, phi(k), C_k, factorization, allowed y-density J(4y+1|C_k)!=-1")
C_table = {}
for k in range(3, 37):
    C = C_of_k(k)
    fac = factorint(C)
    C_table[k] = (C, fac)
    assert not is_square(C), (k, C)
    phi_ratio = Fraction(1)
    for p in fac:
        phi_ratio *= Fraction(p - 1, p)
    allowed = 1 - phi_ratio / 2
    fac_str = "*".join(f"{p}^{e}" if e > 1 else str(p)
                        for p, e in sorted(fac.items()))
    print(f"k={k:2d} phi={len(phi_coeffs(k))-1:2d} C={C:>12d} = {fac_str:<28s} "
          f"allowed={float(allowed):.4f}")
# closed forms for prime p and 2p
for p in (3, 5, 7, 11, 13, 17, 19, 23, 29, 31):
    assert C_of_k(p) == (4 ** p + 1) // 5
    assert C_of_k(2 * p) == (4 ** p - 1) // 3
print("closed forms verified: C_p=(4^p+1)/5, C_{2p}=(4^p-1)/3, "
      "p in {3,5,7,11,13,17,19,23,29,31}")
# C_k is never a perfect square in range, and prime factors are 1 mod k or | k
sq = [k for k in range(3, 61) if is_square(C_of_k(k))]
print("k<=60 with C_k a perfect square (would give no cut):", sq)

def branch_density_moduli(Ms, branch, extra19=False):
    """Exact density, within branch A (y=0 mod 6) or B (y=2 mod 18), of y
    with J(4y+1|M)!=-1 for all odd M in Ms; optionally also main's mod-19
    condition J(8y-7|19)!=1.  CRT over prime powers, local sign-vector
    convolution.  Branch conditioning matters when 3|M."""
    Ms = sorted(set(Ms))
    facs = [factorint(M) for M in Ms]
    primes = sorted({p for f in facs for p in f} | ({19} if extra19 else set()))
    ncond = len(Ms) + (1 if extra19 else 0)
    dist = {tuple([1] * ncond): Fraction(1)}
    for p in primes:
        exps = [f.get(p, 0) for f in facs]
        local = {}
        def add(signs, w):
            key = tuple(signs)
            local[key] = local.get(key, Fraction(0)) + w
        if p == 3:
            E = max([max(exps)] + [2 if branch == 'B' else 1])
            mod = 3 ** E
            ys = [y for y in range(mod)
                  if (y % 3 == 0 if branch == 'A'
                      else (y % 9 == 2 if E >= 2 else y % 3 == 2))]
            for y in ys:
                signs = [jacobi(4 * y + 1, 3 ** e) if e else 1 for e in exps]
                if extra19:
                    signs.append(1)
                add(signs, Fraction(1, len(ys)))
        elif p == 19 and extra19:
            E = max(max(exps), 1)
            mod = 19 ** E
            for y in range(mod):
                signs = [jacobi(4 * y + 1, 19 ** e) if e else 1 for e in exps]
                signs.append(1 if jacobi(8 * y - 7, 19) != 1 else -1)
                add(signs, Fraction(1, mod))
        else:
            # p coprime to branch modulus: u=4y+1 uniform mod p^E
            add([0 if e else 1 for e in exps] + ([1] if extra19 else []),
                Fraction(1, p))
            for leg in (1, -1):
                add([(leg if e % 2 else 1) if e else 1 for e in exps]
                    + ([1] if extra19 else []),
                    Fraction(p - 1, 2 * p))
        new = {}
        for s1, w1 in dist.items():
            for s2, w2 in local.items():
                key = tuple(a * b for a, b in zip(s1, s2))
                new[key] = new.get(key, Fraction(0)) + w1 * w2
        dist = new
    return sum(w for s, w in dist.items() if all(v != -1 for v in s))

subclasses = [
    ("t=1 mod 4 (k=4,8)", [4, 8]),
    ("t=1 mod 8 (k=4,8,16)", [4, 8, 16]),
    ("t=1 mod 5 (k=5,10)", [5, 10]),
    ("t=1 mod 7 (k=7,14)", [7, 14]),
    ("t=1 mod 9 (k=3,6,9,18)", [3, 6, 9, 18]),
    ("t=1 mod 11 (k=11,22)", [11, 22]),
    ("t=1 mod 13 (k=13,26)", [13, 26]),
]
for name, ks in subclasses:
    Cs = [C_of_k(k) for k in ks]
    d = branch_density_moduli(Cs, 'A')
    print(f"subclass {name}: C={Cs} branch-A allowed y-density "
          f"{d} = {float(d):.4f} (kills {float(1-d)*100:.1f}% of branch-A y)")

# combined density per fixed t (all k|2(t-1), k>=3) + main mod-19 if t=2 mod 3
print("fixed t, branch A: ks dividing 2(t-1), exact allowed y-density "
      "(main+cyclotomic; main mod-19 included when t=2 mod 3)")
for t in range(3, 21):
    ks = [k for k in range(3, 2 * (t - 1) + 1) if (2 * (t - 1)) % k == 0]
    d = branch_density_moduli([C_of_k(k) for k in ks], 'A',
                              extra19=(t % 3 == 2))
    print(f"t={t:2d} ks={ks} branch-A density={float(d):.4f} "
          f"(main-only density {float(dens[t%6]):.4f})")
print("fixed t, branch B: main moduli {17,13,7,241} + cyclotomic ks")
for t in (7, 13, 19, 31):
    ks = [k for k in range(3, 2 * (t - 1) + 1) if (2 * (t - 1)) % k == 0]
    Ms = [17, 13, 7, 241] + [C_of_k(k) for k in ks]
    d = branch_density_moduli(Ms, 'B')
    print(f"t={t:2d} ks={ks} branch-B density={float(d):.4f} "
          f"(main-only {float(dens[1]):.4f})")

# empirical survivors under main + all cyclotomic conditions, branch A/B
def all_conditions_ok(y, t):
    if not main_conditions_ok(y, t):
        return False
    for k in range(3, 2 * (t - 1) + 1):
        if (2 * (t - 1)) % k == 0 and jacobi(4 * y + 1, C_of_k(k)) == -1:
            return False
    return True

for t in range(3, 21):
    ys = range(6, 120_001, 6)
    surv = sum(1 for y in ys if all_conditions_ok(y, t))
    print(f"empirical branch A y<=120000 t={t}: main+cyclotomic survivors "
          f"{surv}/20000 = {surv/20000:.4f}")
for t in (7, 13, 19, 31):
    ys = list(range(20, 180_001, 18))
    surv = sum(1 for y in ys if all_conditions_ok(y, t))
    print(f"empirical branch B y<=180000 t={t}: main+cyclotomic survivors "
          f"{surv}/{len(ys)} = {surv/len(ys):.4f}")

# classification: (k,r), r = 2t mod k feasible, D_{k,r} = 4 R_r(y)-3 mod Phi_k
def poly_rem(a, b):
    """a,b coeff lists low->high, b monic. Return remainder list."""
    a = a[:]
    db = len(b) - 1
    while len(a) - 1 >= db and any(a):
        coeff = a[-1]
        shift = len(a) - 1 - db
        for i in range(db + 1):
            a[shift + i] -= coeff * b[i]
        while a and a[-1] == 0:
            a.pop()
    return a or [0]

hits = []
for k in range(3, 121):
    phi = phi_coeffs(k)
    for r in range(k):
        if k % 2 == 0 and r % 2 == 1:
            continue
        if r == 0:
            D = [-3]
        else:
            D = [1] + [4] * (r - 1)  # 4 R_r - 3
            D = poly_rem(D, phi)
        deg = len(D) - 1 if any(D) else -1
        if deg <= 1:
            hits.append((k, r, tuple(D)))
from collections import Counter
print("(k,r) k<=120 feasible r, deg D_{k,r}<=1, by (r, D):",
      Counter((r, D) for _, r, D in hits))
print("exceptional hits beyond r=0,1,2:", [h for h in hits if h[1] > 2])

# squarefree part of D_{k,r} of degree <=1 (would give a linear Jacobi
# condition after removing a square factor), k<=36, r>=4, phi(k)>2
sqfree_hits = []
for k in range(3, 37):
    phi = Poly(cyclotomic_poly(k, Y), Y)
    if phi.degree() <= 2:
        continue
    for r in range(4, k):
        if k % 2 == 0 and r % 2 == 1:
            continue
        D = Poly(4 * sum(Y ** i for i in range(r)) - 3, Y).rem(phi)
        g = D.gcd(D.diff())
        if (D // g).degree() <= 1:
            sqfree_hits.append((k, r, str(D.as_expr())))
print("squarefree-part-degree<=1 hits (k<=36, r>=4, phi(k)>2):", sqfree_hits)

# ----------------------------------------------------------------------------
stamp("=== 4. Plain prime / prime-power QR sieve; no modulus kills a branch ===")
def primes_upto(n):
    sieve = [True] * (n + 1)
    sieve[0:2] = [False, False]
    for i in range(2, int(n ** 0.5) + 1):
        if sieve[i]:
            sieve[i*i::i] = [False] * len(sieve[i*i::i])
    return [i for i, v in enumerate(sieve) if v]

def allowed_prop_mod(mod, t):
    """Proportion of y mod mod with 4R_{2t}(y)-3 a square mod mod."""
    squares = {(s * s) % mod for s in range(mod)}
    ok = 0
    for y in range(mod):
        R = 0
        pw = 1
        for _ in range(2 * t):
            R = (R + pw) % mod
            pw = pw * y % mod
        if (4 * R - 3) % mod in squares:
            ok += 1
    return Fraction(ok, mod)

props = []
for p in primes_upto(199):
    for t in range(3, 33):
        props.append((allowed_prop_mod(p, t), p, t))
vals = [float(a) for a, _, _ in props]
print(f"primes p<=199, t=3..32: allowed y-proportion mod p "
      f"min={min(vals):.4f} mean={sum(vals)/len(vals):.4f} max={max(vals):.4f}; "
      f"zero cases={sum(1 for v in vals if v == 0)}")
print("smallest allowed proportions:", sorted(props)[:5])
# best single prime on average over t in each class mod 6
for tc in range(6):
    best = min(primes_upto(199),
               key=lambda p: sum(allowed_prop_mod(p, t)
                                 for t in range(3, 33) if t % 6 == tc))
    avg = sum(allowed_prop_mod(best, t)
              for t in range(3, 33) if t % 6 == tc) / 5
    print(f"t={tc} mod 6: best prime p={best}, mean allowed={float(avg):.4f}")

# prime powers <= 1000, t representatives
pp = []
for p in primes_upto(1000):
    q = p
    while q <= 1000:
        pp.append(q)
        if q > 1000 // p:
            break
        q *= p
zero_pp = []
min_pp = (Fraction(1), None, None)
for q in sorted(set(pp)):
    for t in (3, 4, 5, 7):
        a = allowed_prop_mod(q, t)
        if a == 0:
            zero_pp.append((q, t))
        if a < min_pp[0]:
            min_pp = (a, q, t)
print(f"prime powers q<=1000, t in (3,4,5,7): zero-allowed cases={zero_pp}, "
      f"min allowed={min_pp[0]}={float(min_pp[0]):.4f} at q={min_pp[1]},t={min_pp[2]}")

# per-t best prime sieve (fast geometric-series form, verified vs slow form)
def allowed_prop_fast(p, t):
    squares = {(s * s) % p for s in range(p)}
    ok = 0
    for y in range(p):
        if y == 1:
            R = (2 * t) % p
        else:
            R = (pow(y, 2 * t, p) - 1) * pow(y - 1, -1, p) % p
        if (4 * R - 3) % p in squares:
            ok += 1
    return Fraction(ok, p)

for p in primes_upto(100):
    for t in (3, 5, 7, 11):
        assert allowed_prop_fast(p, t) == allowed_prop_mod(p, t)
print("fast allowed-proportion formula verified vs direct, p<=100")
print("per-t best prime p<=1000 (allowed y-proportion mod p; "
      "same within branch A when p not dividing 6, by CRT)")
for t in range(3, 33):
    best = min((allowed_prop_fast(p, t), p) for p in primes_upto(1000))
    print(f"t={t:2d}: best p={best[1]} allowed={best[0]}={float(best[0]):.4f}")
# p = 2t+1 prime mechanism
print("t<=100, p=2t+1 prime, p=2 mod 3: allowed y mod p "
      "(y!=0,1 => R=0, D=-3 non-residue; y=0 => D=1; y=1 => D=-7 mod p)")
for t in range(3, 101):
    p = 2 * t + 1
    if p % 3 == 2 and all(p % q for q in range(2, int(p ** 0.5) + 1)):
        allowed = [y for y in range(p)
                   if (4 * (2 * t if y == 1 else
                            (pow(y, 2 * t, p) - 1) * pow(y - 1, -1, p) % p)
                       - 3) % p in {(s * s) % p for s in range(p)}]
        print(f"t={t} p={p}: allowed y mod p = {allowed}")

# general mechanism: p=2 mod 3 prime, p-1 | 2t => y mod p in {0,1}
print("t<=100, p=2 mod 3 prime with p-1 | 2t: allowed y mod p subset {0,1}")
for t in range(3, 101):
    for p in primes_upto(2 * t + 1):
        if p % 3 == 2 and (2 * t) % (p - 1) == 0:
            allowed = [y for y in range(p)
                       if (4 * (2 * t if y == 1 else
                                (pow(y, 2 * t, p) - 1)
                                * pow(y - 1, -1, p) % p) - 3) % p
                       in {(s * s) % p for s in range(p)}]
            assert set(allowed) <= {0, 1}, (t, p, allowed)
            if t <= 32:
                print(f"t={t} p={p}: allowed y mod p = {allowed}")
# combined branch-A density: cyclotomic+main, times best-prime factor
# (exact when best prime is coprime to branch modulus and all Jacobi moduli)
print("combined branch-A density with best prime p<=1000 added (CRT factor)")
for t in range(3, 21):
    ks = [k for k in range(3, 2 * (t - 1) + 1) if (2 * (t - 1)) % k == 0]
    Ms = [C_of_k(k) for k in ks]
    d = branch_density_moduli(Ms, 'A', extra19=(t % 3 == 2))
    best = min((allowed_prop_fast(p, t), p) for p in primes_upto(1000))
    coprime = all(math.gcd(best[1], M) == 1 for M in Ms) \
        and math.gcd(best[1], 6) == 1 and best[1] != 19
    print(f"t={t:2d}: cyclotomic+main density={float(d):.4f}, best prime "
          f"p={best[1]} factor={float(best[0]):.4f}, coprime={coprime}, "
          f"combined={float(d * best[0]) if coprime else float('nan'):.4f}")

# branch B 3-adic table: y=2 mod 18, t=1 mod 6 (t mod 18 matters)
print("branch B mod 3^e: allowed y-residues (y=2 mod 18) by t mod 18")
for e in range(1, 9):
    mod = 3 ** e
    squares = {(s * s) % mod for s in range(mod)}
    L = math.lcm(18, mod)
    residues = sorted({yy % mod for yy in range(L) if yy % 18 == 2})
    row = []
    for t in (7, 13, 19):
        ok = []
        for yy in residues:
            R = sum(pow(yy, i, mod) for i in range(2 * t)) % mod
            if (4 * R - 3) % mod in squares:
                ok.append(yy)
        row.append(f"t={t}: {len(ok)}/{len(residues)}")
    print(f"e={e} mod={mod}: " + ", ".join(row))
# D mod 27 values for the three lifts, by t mod 18
for t in (7, 13, 19):
    vals27 = {yy: (4 * sum(pow(yy, i, 27) for i in range(2 * t)) - 3) % 27
              for yy in (2, 11, 20)}
    print(f"t={t} (={t%18} mod 18): D mod 27 by y mod 27: {vals27}")

# witness construction: no modulus kills branch A (y=0 mod M => D=1 mod M);
# branch B via CRT (y=0 mod M with 3s removed, Hensel-compatible 3-part).
def crt_pair(a1, m1, a2, m2):
    g = math.gcd(m1, m2)
    assert (a1 - a2) % g == 0
    lcm = m1 // g * m2
    # solve a1 + m1 x = a2 (mod m2)
    p, q = m1 // g, m2 // g
    x = ((a2 - a1) // g * pow(p, -1, q)) % q
    return (a1 + m1 * x) % lcm, lcm

random.seed(20261216)
test_moduli = sorted(set(pp)) + [random.randint(2, 10 ** 6) for _ in range(50)]
for M in test_moduli:
    y = math.lcm(6, M)
    assert (4 * repunit(y, 14) - 3) % M == 1 % M
print(f"branch A witness y=lcm(6,M), D=1 mod M verified for "
      f"{len(test_moduli)} moduli (prime powers<=1000 + 50 random <=10^6)")
# branch B witness for moduli with 3-part <= 3^6, t in (7,13,19)
wit = 0
for M in [m for m in test_moduli if m <= 5000]:
    e = 0
    m3 = M
    while m3 % 3 == 0:
        m3 //= 3
        e += 1
    if e > 6:
        continue
    for t in (7, 13, 19):
        # choose y0 mod 3^e, y0=2 mod 9 (if e>=2), D a square mod 3^e
        mod3 = 3 ** e
        squares3 = {(s * s) % mod3 for s in range(mod3)} if e else {0}
        y0 = None
        for cand in range(mod3):
            if e >= 2 and cand % 9 != 2:
                continue
            if e == 1 and cand % 3 != 2:
                continue
            R = sum(pow(cand, i, mod3) for i in range(2 * t)) % mod3 if e else 0
            if e == 0 or (4 * R - 3) % mod3 in squares3:
                y0 = cand
                break
        assert y0 is not None, (M, t)
        y, L = crt_pair(2, 18, 0, m3)
        if e:
            y, L = crt_pair(y, L, y0, mod3)
        assert y % 18 == 2
        # D square mod each prime-power factor of M
        D = 4 * repunit(y, 2 * t) - 3
        fac = factorint(M)
        for p, ee in fac.items():
            q = p ** ee
            assert D % q in {(s * s) % q for s in range(q)}, (M, t, y, p, ee)
        wit += 1
print(f"branch B CRT witnesses constructed and verified: {wit} "
      f"(moduli<=5000 from test set, t=7,13,19)")

# ----------------------------------------------------------------------------
stamp("=== 5. Fixed even n=6,8,10: search to y<=10^7; decide ceilings ===")
import numpy as np
def best_sieve_primes(n, count=8):
    scored = []
    for p in primes_upto(200):
        a = allowed_prop_mod(p, n // 2)
        if a < 1:
            scored.append((a, p))
    scored.sort()
    return [p for _, p in scored[:count]], [float(a) for a, _ in scored[:count]]

def fixed_n_search(n, ymax):
    primes, props_ = best_sieve_primes(n)
    print(f"n={n}: sieve primes {primes} allowed-props "
          f"{[round(x,3) for x in props_]}")
    survivors = []
    stage_counts = [0] * len(primes)
    chunk = 500_000
    for lo in range(2, ymax + 1, chunk):
        hi = min(ymax, lo + chunk - 1)
        ys = np.arange(lo, hi + 1, dtype=np.int64)
        mask = np.ones(len(ys), dtype=bool)
        for j, p in enumerate(primes):
            r = ys % p
            R = np.zeros(len(ys), dtype=np.int64)
            for _ in range(n):
                R = (R * r + 1) % p
            D = (4 * R - 3) % p
            allowed = np.zeros(p, dtype=bool)
            for s in range(p):
                allowed[(s * s) % p] = True
            mask &= allowed[D]
            stage_counts[j] += int(mask.sum())
            if not mask.any():
                break
        survivors.extend(int(y) for y in ys[mask])
    hits = [y for y in survivors if is_square(4 * repunit(y, n) - 3)]
    print(f"n={n}: y=2..{ymax} stage survivor counts {stage_counts}; "
          f"exact isqrt on {len(survivors)} survivors; square hits={hits}")
    return hits

# sieve correctness vs direct on a small range first
for n in (6, 8, 10):
    direct = [y for y in range(2, 200_001)
              if is_square(4 * repunit(y, n) - 3)]
    print(f"n={n}: direct y<=200000 hits={direct}")
for n in (6, 8, 10):
    fixed_n_search(n, 10_000_000)

# decide ceilings: bench13 datum 510 values, ~12 s kernel, mean discr 93.7 bits
print("hypothetical decide ceilings (bench13: 23.5 ms/value at 93.7 mean bits)")
for n in (6, 8, 10):
    for Y0 in (512, 2048, 10000, 50000, 100000):
        count = Y0 // 6  # branch A density only (t=3,4,5 not 1 mod 6)
        mean_bits = (n - 1) * (math.log2(Y0) - 1 / math.log(2)) + 2
        t_count = count * 0.0235
        t_bits = t_count * mean_bits / 93.7
        print(f"n={n} Y0={Y0:6d} branch-A values~{count:6d} mean-bits~"
              f"{mean_bits:6.1f} kernel est count-model {t_count:8.1f}s "
              f"bits-model {t_bits:8.1f}s")
    # ceiling for 1800 s under bits model, branch-A values
    lo, hi = 100, 10 ** 9
    for _ in range(80):
        mid = (lo + hi) // 2
        mean_bits = (n - 1) * (math.log2(mid) - 1 / math.log(2)) + 2
        est = (mid // 6) * 0.0235 * mean_bits / 93.7
        if est < 1800:
            lo = mid
        else:
            hi = mid
    print(f"n={n}: bits-model 30-min ceiling Y0 ~ {lo} (branch-A values "
          f"~{lo//6}); count-model ceiling Y0 ~ {int(1800/0.0235*6)}")

# ----------------------------------------------------------------------------
stamp("=== 6. H3: near misses, gap-two, Zsigmondy ===")
# repunit values <= 10^15, lengths >=4
cap = 10 ** 15
entries = []
b = 2
while True:
    # smallest length 4 value grows as b^3; stop when R_4(b) > cap
    if repunit(b, 4) > cap:
        break
    R = repunit(b, 4)
    pw = b ** 4
    m = 4
    while R <= cap:
        entries.append((R, b, m))
        R += pw
        pw *= b
        m += 1
    b += 1
entries.sort()
print(f"H3 value table: {len(entries)} entries (base>=2, length>=4, "
      f"value<=10^15), max base {b-1}")
exact = [(entries[i], entries[i+1]) for i in range(len(entries) - 1)
         if entries[i][0] == entries[i+1][0]
         and entries[i][1] != entries[i+1][1]]
print("exact collisions distinct bases:", exact)
near = []
for i in range(len(entries) - 1):
    (v1, b1, m1), (v2, b2, m2) = entries[i], entries[i + 1]
    if b1 == b2:
        continue
    near.append(((v2 - v1) / v1, v1, b1, m1, v2, b2, m2))
near.sort()
print("closest near-misses (relative gap, v1,b1,m1, v2,b2,m2):")
for row in near[:10]:
    print(f"  rel={row[0]:.3e} R_{row[3]}({row[2]})={row[1]} "
          f"vs R_{row[6]}({row[5]})={row[4]} diff={row[4]-row[1]}")
# parity branches among near misses with rel gap < 1e-6
sub = [r for r in near if r[0] < 1e-6]
print(f"near-misses rel<1e-6: {len(sub)}")

# gap-two: bases y, y+2; lengths >=4
best = []
eq = 0
pairs_checked = 0
for y in range(2, 20_001):
    x = y + 2
    # R_n(y), n=4..60
    vals_y = []
    R = repunit(y, 4)
    pw = y ** 4
    for n in range(4, 61):
        vals_y.append(R)
        R += pw
        pw *= y
    R = repunit(x, 4)
    pw = x ** 4
    for m in range(4, 31):
        pairs_checked += 1
        j = bisect_left(vals_y, R)
        for jj in (j - 1, j):
            if 0 <= jj < len(vals_y):
                v = vals_y[jj]
                if v == R:
                    eq += 1
                rel = abs(R - v) / min(R, v)
                best.append((rel, y, x, m, jj + 4, R, v))
        R += pw
        pw *= x
best.sort(key=lambda r: r[0])
print(f"gap-two y=2..20000, m=4..30 (n matched in 4..60): "
      f"{pairs_checked} (y,m) pairs, equalities={eq}")
print("closest gap-two near-misses (rel, y, x=y+2, m, n):")
for rel, y, x, m, n, R, v in best[:10]:
    print(f"  rel={rel:.3e} y={y} x={x} m={m} n={n} diff={abs(R-v)}")
even_best = [r for r in best if r[3] % 2 == 0 and r[4] % 2 == 0]
print(f"gap-two even-even closest: rel={even_best[0][0]:.3e} "
      f"y={even_best[0][1]} m={even_best[0][3]} n={even_best[0][4]}")
# descent identity instance check
for _ in range(1000):
    tt = random.randint(1, 50)
    a = random.randint(1, 10)
    c = random.randint(1, 10)
    y = 2 * tt + 1
    x = y + 2
    U, V = x ** a, y ** c
    lhs = tt * (U * U - 1) - (tt + 1) * (V * V - 1)
    rhs = 2 * tt * (tt + 1) * (repunit(x, 2 * a) - repunit(y, 2 * c))
    assert lhs == rhs
print("gap-two descent identity t(U^2-1)-(t+1)(V^2-1) = "
      "2t(t+1)(R_{2a}(x)-R_{2c}(y)): 1000 random instances OK")

# Zsigmondy primitive prime divisors
def primitive_primes(a, n):
    """Prime divisors p of Phi_n(a) with multiplicative order of a mod p = n."""
    val = phi_eval(n, a) if n >= 2 else a - 1
    out = []
    for p in factorint(abs(val)):
        if math.gcd(a, p) != 1:
            continue
        if pow(a, n, p) != 1:
            continue
        if all(pow(a, d, p) != 1 for d in range(1, n) if n % d == 0):
            out.append(p)
    return out

print("Zsigmondy exceptions in small range (a=2..12, n=2..16, "
      "no primitive prime):",
      [(a, n) for a in range(2, 13) for n in range(2, 17)
       if not primitive_primes(a, n)])
# H2 parameters
h2_rows = []
for y in (6, 12, 18, 20, 24, 30, 36, 38, 42, 48, 54, 56):
    for t in range(3, 16):
        pp_ = primitive_primes(y, 2 * t)
        assert pp_, (y, t)
        p = min(pp_)
        assert p % (2 * t) == 1 or (2 * t) % p == 0
        h2_rows.append((y, t, p, p % 3, tuple(pp_)))
print(f"H2 Zsigmondy: {len(h2_rows)} (y,t) pairs, primitive prime always "
      f"exists; p mod 3 distribution: "
      f"{Counter(r[3] for r in h2_rows)}; "
      f"p=1 mod lcm(2t,3) in {sum(1 for y,t,p,_,_pp in h2_rows if p % math.lcm(2*t,3) == 1)}"
      f"/{len(h2_rows)} cases (rest p=3 or p|2t or p=2 mod 3 cases listed)")
print("H2 cases where smallest primitive p is not 1 mod 3:",
      [r[:4] for r in h2_rows if r[3] != 1][:20])
all1 = [r for r in h2_rows if all(p % 3 == 1 for p in r[4])]
print(f"H2 pairs where EVERY primitive prime is 1 mod 3 (necessary in "
      f"branch A; any primitive p=2 mod 3 kills that (y,t) pair outright): "
      f"{len(all1)}/{len(h2_rows)}")
# H3: single primitive prime obstruction rate
tot = obs = 0
for x in range(2, 31):
    for m in range(4, 17):
        pp_ = primitive_primes(x, m)
        if not pp_:
            continue
        p = min(pp_)
        for y in range(x + 1, x + 21):
            for n in range(4, 17):
                tot += 1
                if repunit(y, n) % p != 0:
                    obs += 1
print(f"H3 primitive-prime obstruction: x=2..30,m=4..16,y=x+1..x+20,"
      f"n=4..16: {obs}/{tot} = {obs/tot:.4f} of tuples already obstructed "
      f"by smallest primitive prime divisor of x^m-1 (p | R_m(x) would "
      f"force p | R_n(y))")

stamp("ALL ASSERTIONS PASSED")
print(f"total wall time {time.time()-T0:.2f}s")
