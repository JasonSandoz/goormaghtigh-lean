"""C7 bridge data tables: exact export + verification (no Lean).

Companion to drafts/h2_c7_bridge_discharge.lean.txt / .md (EXIT:0
conditional shapes; footer owed data tables).  This script computes,
from a fresh PARI bnfinit (bnfcertify NOT rerun by default; it returned
1 in ~/workspace/tools/pari/c7_selmer.out, and every generator lift
below is asserted coefficient-identical to that certified transcript):

  1. norm_table: the 15 S-unit generators
     [-1, fu1..fu6, pi_2, pi_17_1..3, pi_P_1..4] (idealfactor order),
     z-lifts (coeffs z^0..z^12), norms verified three ways
     (PARI nfeltnorm, independent Python Sylvester/Bareiss resultant
     Res(g,u)=N(u), expected factored form), S-valuation matrix,
     disc resultant Res(g,g') = 2^24*17*P.
  2. Local factors of g mod 17 and mod P (factormod order), product
     identity, Rabin irreducibility per factor (Python), mapping to
     idealfactor order, and the full residue Legendre table for all
     15 generators x each factor where the generator is a local unit
     (42 readings at 17, 56 at P; the 3+4 excluded entries are the
     pi-generators at their own prime ideal, valuation 1).
     Unit rows asserted against c7_selmer.out; every row also checked
     against prod_k legendre_k^{e_k} = (N(u)/p).
  3. vec2 witnesses.  pi = z^7/2, eis(X) = minpoly(pi) (NOTE: X^3
     coefficient is -12; bridge eisP has +12, a sign error).
     For each generator: pi-basis representative A (A(pi)=gen,
     rational coeffs, odd denominators), d = lcm of denominators,
     B = d^2 A in Z[X] (same square class; A itself is generally NOT
     in Z[X], so the bridge vec2_gens : Fin 15 -> Z[X] cannot be the
     generators on the nose), basis product P_b from the vec2 mask
     (mask recomputed by pi-adic filtration extraction and asserted
     against the corrected vec2Masks of h2_c7_selmer_cert), and
     witnesses w,u,s in Z[X] with the EXACT identity
         B = P_b * w^2 + 2^27 * u + eis * s
     verified in integer polynomial arithmetic.  w^2 = R = gen/P_b in (Z/2^27)[X]/(eis) (w = W0*W1 reduced,
     W0 from even filtration levels, W1 Hensel sqrt of R/W0^2 =
     1 mod pi^27; R itself need not be 1 mod pi^27).  This additive form replaces
     the bridge's multiplicative B = P_b*w^2*(1+2^27*t)+eis*s with
     t in Z[X]: the exact t has odd denominators > 1 (printed), so
     that form is false over Z[X] (true over Z_(2)[X]).
  4. Minkowski data: exact bound floor((4/pi)^6 * 13!/13^13 *
     sqrt|disc_K|) = 4025953 (Decimal, 50 digits), full count of
     prime ideals of norm <= bound by f (GP factormod loop over all
     p <= bound; 285405 ideals), and principal generators (integral
     basis coords + z-lift + norm + valuation verification) for all
     prime ideals of norm <= --minkowski-limit (default 1000).
     The full generator list (285405 entries, ~3 ms/ideal measured)
     is NOT exported: it is not a Lean-checkable certificate; see
     h2_c7_bridge_data.md.

Run: ~/workspace/tools/pari-venv/bin/python h2_c7_bridge_data.py \
       > h2_c7_bridge_data.out
Options: --certify (rerun bnfcertify, ~81 s), --skip-full-count,
         --minkowski-limit N.
"""
import argparse
import hashlib
import json
import time
from decimal import Decimal, getcontext
from fractions import Fraction
from math import factorial, gcd

from cypari2 import Pari

ap = argparse.ArgumentParser()
ap.add_argument("--certify", action="store_true")
ap.add_argument("--skip-full-count", action="store_true")
ap.add_argument("--minkowski-limit", type=int, default=1000)
args = ap.parse_args()

P_BIG = 30337082355658157
t_start = time.time()

# ---------------------------------------------------------------- polys
# coeff lists low -> high; Fraction or int entries.

def trim(a):
    a = list(a)
    while len(a) > 1 and a[-1] == 0:
        a.pop()
    return a

def pmul(a, b):
    r = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                if y:
                    r[i + j] += x * y
    return trim(r)

def padd(a, b, s=1):
    n = max(len(a), len(b))
    r = [0] * n
    for i in range(n):
        r[i] = (a[i] if i < len(a) else 0) + s * (b[i] if i < len(b) else 0)
    return trim(r)

def pdeg(a):
    a = trim(a)
    return len(a) - 1 if any(a) else -1

def fmt(cs):
    return "[" + ", ".join(str(c) for c in cs) + "]"

def sha(obj):
    return hashlib.sha256(json.dumps(obj, sort_keys=True).encode()).hexdigest()

# resultant Res(f,g), f monic deg13, via Sylvester + Bareiss
def resultant_monic13(f, u):
    du = pdeg(u)
    if du <= 0:
        return int(u[0]) ** 13
    m, n = 13, du
    size = m + n
    fh = [int(f[m - i]) for i in range(m + 1)]          # high -> low
    uh = [int(u[n - i]) if i <= n else 0 for i in range(n + 1)]
    # u coeffs may be half-integers: scale by 2
    scale = 1
    if any(Fraction(c).denominator != 1 for c in u):
        scale = 2
        uh = [int(2 * Fraction(u[n - i])) for i in range(n + 1)]
    mat = [[0] * size for _ in range(size)]
    for r in range(n):                                   # n rows of f
        for j, c in enumerate(fh):
            mat[r][r + j] = c
    for r in range(m):                                   # m rows of u
        for j, c in enumerate(uh):
            mat[n + r][r + j] = c
    # Bareiss
    sign = 1
    prev = 1
    for k in range(size - 1):
        if mat[k][k] == 0:
            piv = next(i for i in range(k + 1, size) if mat[i][k] != 0)
            mat[k], mat[piv] = mat[piv], mat[k]
            sign = -sign
        for i in range(k + 1, size):
            for j in range(k + 1, size):
                mat[i][j] = (mat[i][j] * mat[k][k] - mat[i][k] * mat[k][j]) // prev
            mat[i][k] = 0
        prev = mat[k][k]
    det = sign * mat[size - 1][size - 1]
    assert det % scale ** 13 == 0
    return det // scale ** 13

# mod-p polys (coeffs in 0..p-1)
def mp_trim(a, p):
    a = [c % p for c in a]
    while len(a) > 1 and a[-1] == 0:
        a.pop()
    return a

def mp_mod(a, h, p):
    a = mp_trim(a, p)
    hinv = pow(h[-1], -1, p)
    while len(a) >= len(h) and any(a):
        d = len(a) - len(h)
        c = a[-1] * hinv % p
        for i in range(len(h)):
            a[d + i] = (a[d + i] - c * h[i]) % p
        a = mp_trim(a, p)
    return a

def mp_mulmod(a, b, h, p):
    r = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                if y:
                    r[i + j] = (r[i + j] + x * y) % p
    return mp_mod(r, h, p)

def mp_powmod(a, e, h, p):
    r = [1]
    a = mp_mod(a, h, p)
    while e:
        if e & 1:
            r = mp_mulmod(r, a, h, p)
        a = mp_mulmod(a, a, h, p)
        e >>= 1
    return r

def mp_gcd(a, b, p):
    a, b = mp_trim(a, p), mp_trim(b, p)
    while any(b):
        a, b = b, mp_mod(a, b, p)
    return a

def mp_irreducible(h, p):
    """Rabin: x^(p^d)=x mod h; gcd(h, x^(p^(d/q))-x)=1 for q|d prime."""
    d = len(h) - 1
    if d == 1:
        return True
    x = [0, 1]
    if mp_powmod(x, p ** d, h, p) != x:
        return False
    dd, primes = d, set()
    q = 2
    while q * q <= dd:
        while dd % q == 0:
            primes.add(q)
            dd //= q
        q += 1
    if dd > 1:
        primes.add(dd)
    for q in primes:
        t = mp_powmod(x, p ** (d // q), h, p)
        t = mp_trim(padd(t, x, -1), p)
        if len(mp_gcd(h, t, p)) > 1:
            return False
    return True

def legendre_residue(elem, h, p):
    """+1/-1 if elem is a unit mod h, 0 if divisible by h."""
    e = mp_mod(elem, h, p)
    if not any(e):
        return 0
    q = p ** (len(h) - 1)
    r = mp_powmod(e, (q - 1) // 2, h, p)
    if r == [1]:
        return 1
    if r == [p - 1]:
        return -1
    raise AssertionError(f"Legendre not +-1: {r}")

# ---------------------------------------------------------------- PARI
p = Pari()
p.allocatemem(1_000_000_000)
print("PARI version", p("version()"))
p("g=z^13+4*sum(i=0,12,z^i)")
t0 = time.time()
p("bnf=bnfinit(g,1); nf=bnf.nf")
print(f"bnfinit s {time.time()-t0:.2f}")
print("bnf.disc", p("bnf.disc"), "factor", p("factor(bnf.disc)"))
print("bnf.r1", p("bnf.r1"), "bnf.r2", p("bnf.r2"),
      "bnf.clgp", p("bnf.clgp"), "bnf.reg", p("bnf.reg"),
      "bnf.tu", p("bnf.tu"), "#bnf.fu", p("#bnf.fu"))
print("nf.zk (integral basis) =", p("nf.zk"))
if args.certify:
    t0 = time.time()
    cert = p("bnfcertify(bnf)")
    print(f"bnfcertify = {cert}  s {time.time()-t0:.2f}")
    assert str(cert) == "1"
else:
    print("bnfcertify NOT rerun (=1 in c7_selmer.out; lifts asserted "
          "identical to that transcript below)")

G = [Fraction(4)] * 13 + [Fraction(1)]
NAMES = ["-1", "fu1", "fu2", "fu3", "fu4", "fu5", "fu6",
         "pi_2", "pi_17_1", "pi_17_2", "pi_17_3",
         "pi_P_1", "pi_P_2", "pi_P_3", "pi_P_4"]
# lifts printed in c7_selmer.out, coeffs z^0..z^12
F = Fraction
EXPECTED_LIFTS = [
    [F(-1)] + [F(0)] * 12,
    [1, 1, 0, 0, 0, 0, 0, F(3, 2), F(1, 2), 0, 0, 0, 0],
    [-1, 3, 1, 2, 2, -1, 1, F(1, 2), F(3, 2), F(7, 2), 1, F(3, 2), F(1, 2)],
    [-1, 1, -1, -2, -2, -2, 1, -1, 1, F(-5, 2), -1, -3, -1],
    [11, -2, 13, -1, 13, 2, 11, 4, F(15, 2), F(11, 2), 4, 7, 2],
    [11, 19, 5, 3, 13, 7, 4, 16, 14, 3, F(15, 2), 10, F(5, 2)],
    [-17, -24, -18, -4, 6, 5, -8, F(-45, 2), -26, -14, F(7, 2), 11, 3],
    [0, 0, 0, 0, 0, 0, 0, F(3, 2), F(1, 2), 0, 0, 0, 0],
    [-1, 0, -1, 0, 0, -1, 0, -1, F(-1, 2), 0, 0, 0, 0],
    [1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    [1, 7, -9, 6, -3, 10, -2, 4, -4, F(11, 2), F(5, 2), F(-9, 2), F(-3, 2)],
    [19, 9, -14, -8, 11, 1, -22, -16, 3, -7, -30, -24, -5],
    [89, -213, -205, -178, 7, -273, 26, -131, F(67, 2), F(-27, 2),
     59, F(-287, 2), -56],
    [-37707, -79879, -64669, 53799, 19636, 102290, -25236, F(76597, 2),
     -55534, 84895, 69169, F(193955, 2), 28707],
    [1303799, -1914316, -5599044, -5828557, -2511587, 696504, -308989,
     -2788404, -3768014, -3762211, -2806844, -2346909, -573819],
]
EXPECTED_LIFTS = [[F(c) for c in row] for row in EXPECTED_LIFTS]
EXPECTED_NORMS = [-1, -1, -1, -1, -1, -1, 1, 2, -17, 17, -17 ** 10,
                  -P_BIG, P_BIG ** 2, -P_BIG ** 4, -P_BIG ** 5]
NORM_FORM = ["-1", "-1", "-1", "-1", "-1", "-1", "1", "2", "-17", "17",
             "-17^10", "-P", "P^2", "-P^4", "-P^5"]

p("U=concat([Mod(-1,g)],bnf.fu)")
gen_expr = [f"U[{i}]" for i in range(1, 8)]
s_primes = []          # (label, prime, idealfactor index)
for prime in [2, 17, P_BIG]:
    p(f"fa_{prime}=idealfactor(nf,{prime})")
    n = int(str(p(f"matsize(fa_{prime})[1]")))
    print(f"prime {prime}: s={n} (e,f)=",
          [(int(str(p(f"fa_{prime}[{i},1].e"))),
            int(str(p(f"fa_{prime}[{i},1].f")))) for i in range(1, n + 1)])
    for i in range(1, n + 1):
        var = f"gen_{prime}_{i}"
        p(f"{var}=nfbasistoalg(nf,bnfisprincipal(bnf,fa_{prime}[{i},1])[2])")
        gen_expr.append(var)
        s_primes.append((NAMES[6 + len(s_primes) + 1], prime, i))
assert len(gen_expr) == 15

def lift_coeffs(expr, n=13):
    return [Fraction(str(p(f"polcoeff(lift({expr}),{j})"))) for j in range(n)]

lifts = [lift_coeffs(e) for e in gen_expr]
for nm, lift, exp in zip(NAMES, lifts, EXPECTED_LIFTS):
    assert lift == exp, (nm, lift, exp)
print("all 15 lifts coefficient-identical to c7_selmer.out transcript")

# ---------------------------------------------------------- 1. norm table
print("\n=== 1. norm_table (15 lifts, coeffs z^0..z^12) ===")
norms = []
for nm, expr, lift, exp_norm, form in zip(
        NAMES, gen_expr, lifts, EXPECTED_NORMS, NORM_FORM):
    n_pari = int(str(p(f"nfeltnorm(nf,{expr})")))
    n_res = resultant_monic13(G, lift)
    assert n_pari == n_res == exp_norm, (nm, n_pari, n_res, exp_norm)
    norms.append(n_pari)
    print(f"{nm}: lift={fmt(lift)} norm={n_pari} (= {form}) "
          f"[nfeltnorm = resultant(g,lift) = expected]")
disc_res = resultant_monic13(G, [Fraction(4 * (i + 1)) if i < 12 else Fraction(13)
                                 for i in range(13)])
assert disc_res == 2 ** 24 * 17 * P_BIG, disc_res
print(f"resultant(g,g') = {disc_res} = 2^24*17*P  [Python Bareiss]")
print("poldisc(g) factor =", p("factor(poldisc(g))"),
      " disc_K = 2^12*17*P, index [O:Z[z]] = 64")
print("norm_table sha256", sha([[str(c) for c in l] for l in lifts] + norms))

print("\nvaluation matrix (generators x S prime ideals, idealfactor order "
      "[2; 17_1,17_2,17_3; P_1..P_4]):")
val_matrix = []
for nm, expr in zip(NAMES, gen_expr):
    row = []
    for prime in [2, 17, P_BIG]:
        n = int(str(p(f"matsize(fa_{prime})[1]")))
        for i in range(1, n + 1):
            row.append(int(str(p(f"nfeltval(nf,{expr},fa_{prime}[{i},1])"))))
    val_matrix.append(row)
    print(f"  {nm}: {row}")
assert val_matrix[:7] == [[0] * 8] * 7
assert val_matrix[7:] == [[1 if i == j else 0 for i in range(8)]
                          for j in range(8)]

# ------------------------------------------- 2. factors + Legendre tables
EXPECTED_FACTORS = {
    17: [([4, 1], 2), ([14, 1], 1),
         ([7, 3, 9, 1, 5, 10, 8, 10, 0, 16, 1], 1)],
    P_BIG: [([10834672269877916, 1], 2),
            ([1466007346845110, 6603061861840306, 1], 1),
            ([7557597912793864, 18419103009262977, 26898302809395411,
              27871518014919446, 1], 1),
            ([288582705278375, 28065914531553609, 19745991205897273,
              16283576872494670, 4530240294800734, 1], 1)],
}
# unit Legendre rows from c7_selmer.out, factormod order, 0 = +1, 1 = -1
EXPECTED_UNIT_LEG = {
    17: [[0, 0, 0], [1, 1, 1], [1, 0, 0], [1, 0, 0], [0, 0, 0],
         [1, 1, 1], [0, 1, 1]],
    P_BIG: [[0, 0, 0, 0], [0, 0, 1, 1], [0, 1, 0, 1], [1, 1, 1, 0],
            [1, 1, 1, 0], [1, 1, 1, 0], [1, 1, 0, 1]],
}

def factormod(prime):
    p(f"fm=factormod(g,{prime})")
    n = int(str(p("matsize(fm)[1]")))
    out = []
    for i in range(1, n + 1):
        coeffs = [int(str(p(f"polcoeff(lift(fm[{i},1]),{j})")))
                  for j in range(14)]
        out.append((trim(coeffs), int(str(p(f"fm[{i},2]")))))
    return out

legendre_tables = {}
for prime in [17, P_BIG]:
    factors = factormod(prime)
    assert factors == EXPECTED_FACTORS[prime], (prime, factors)
    # product identity mod prime
    prod = [1]
    for h, e in factors:
        for _ in range(e):
            prod = pmul(prod, h)
    gmod = [4] * 13 + [1]
    assert mp_trim(prod, prime) == gmod
    print(f"\n=== 2. g mod {prime}: factormod order ===")
    for k, (h, e) in enumerate(factors):
        irr = mp_irreducible(h, prime)
        assert irr
        print(f"  factor[{k}] deg={len(h)-1} exp={e} coeffs={fmt(h)} "
              f"irreducible(Rabin, Python)={irr}")
    print("  product of factor^exp = g mod p  [verified]")
    # mapping: which factor does each pi-generator above prime vanish mod?
    own = [i for i, nm in enumerate(NAMES)
           if nm.startswith(f"pi_{prime}_") or
           (prime == P_BIG and nm.startswith("pi_P_"))]
    for i in own:
        elem = [int(c.numerator * pow(c.denominator, -1, prime) % prime)
                for c in lifts[i]]
        zeros = [k for k, (h, e) in enumerate(factors)
                 if not any(mp_mod(elem, h, prime))]
        print(f"  {NAMES[i]} vanishes mod factor(s) {zeros} "
              f"(its prime ideal in factormod order)")
        assert len(zeros) == 1
    # full Legendre table
    table = []
    for i, nm in enumerate(NAMES):
        elem = [int(c.numerator * pow(c.denominator, -1, prime) % prime)
                for c in lifts[i]]
        row = [legendre_residue(elem, h, prime) for h, e in factors]
        table.append(row)
        # check prod legendre^e = (N(u)/p) when u is a unit at prime
        if all(v != 0 for v in row):
            lhs = 1
            for v, (h, e) in zip(row, factors):
                lhs *= v ** e
            rhs = pow(norms[i] % prime, (prime - 1) // 2, prime)
            rhs = 1 if rhs == 1 else -1
            assert lhs == rhs, (prime, nm, row, lhs, rhs)
    legendre_tables[prime] = table
    n_read = sum(1 for row in table for v in row if v != 0)
    print(f"  Legendre table at {prime} (+1/-1; 0 = valuation>0, excluded): "
          f"{n_read} readings")
    for nm, row in zip(NAMES, table):
        print(f"    {nm}: {row}")
    for i in range(7):
        got = [0 if v == 1 else 1 for v in table[i]]
        assert got == EXPECTED_UNIT_LEG[prime][i], (prime, NAMES[i], got)
    print("  unit rows identical to c7_selmer.out; "
          "prod legendre^e = (N(u)/p) verified for all unit rows")
    print(f"  legendre_table[{prime}] sha256", sha(table))

# ---------------------------------------------------------- 3. vec2 data
print("\n=== 3. vec2 witnesses (pi = z^7/2) ===")
p("pi=Mod(z^7/2,g)")
print("minpoly(pi) =", p("minpoly(pi)"))
EIS = [2, 4, -6, -12, 18, 36, 2, 4, 78, 156, 270, 540, 1094, 1]
print("eis coeffs (X^0..X^13) =", fmt(EIS),
      " [X^3 coeff -12; bridge eisP has +12: SIGN ERROR]")
# verify eis(pi)=0 in K via PARI element arithmetic
eis_expr = "+".join(f"({c})*pi^{j}" for j, c in enumerate(EIS) if c)
assert str(p(f"lift({eis_expr})")) == "0"
print("eis(pi) = 0 verified in K")
REL = [-c for c in EIS[:13]]           # pi^13 = sum REL[i] pi^i
assert REL == [-2, -4, 6, 12, -18, -36, -2, -4, -78, -156, -270, -540, -1094]

VEC2_MASKS = [384, 6402, 7330, 7000, 12324, 8912, 10962, 4225,
              25804, 1280, 17512, 21632, 12940, 12806, 24960]
LEVELS = [None] + [2 * k - 1 for k in range(1, 14)] + [26]  # coord -> level

# pi-adic filtration extraction (as c7_selmer.py, pi-basis coeffs mod 8)
def reduce_ring8(r):
    r = r[:] + [0] * max(0, 27 - len(r))
    rel8 = [c % 8 for c in REL]
    for d in range(len(r) - 1, 12, -1):
        c = r[d] % 8
        if c:
            for j in range(13):
                r[j + d - 13] = (r[j + d - 13] + c * rel8[j]) % 8
            r[d] = 0
    return r[:13]

def mul_ring8(a, b):
    r = [0] * 25
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            r[i + j] = (r[i + j] + x * y) % 8
    return reduce_ring8(r)

def inv_one_plus_pi_pow8(i):
    poly = [0] * 27
    k = 0
    while k * i < 27:
        poly[k * i] = (poly[k * i] + (-1) ** k) % 8
        k += 1
    return reduce_ring8(poly)

def extract_level(w, i):
    if i < 13:
        return w[i] & 1
    if i < 26:
        j = i - 13
        coeff = (w[0] - 1) % 8 if j == 0 else w[j]
        return (coeff >> 1) & 1
    return ((w[0] - 1) % 8 >> 2) & 1

def vec2_mask(unit_coeffs_mod8, v):
    w = unit_coeffs_mod8[:]
    coords = [v & 1]
    even_bits = {}
    for i in range(1, 27):
        a = extract_level(w, i)
        if i % 2 == 1 or i == 26:
            coords.append(a)
            if a:
                w = mul_ring8(w, inv_one_plus_pi_pow8(i))
        else:
            even_bits[i] = a
            if a:
                inv = inv_one_plus_pi_pow8(i // 2)
                w = mul_ring8(w, mul_ring8(inv, inv))
    assert not any(extract_level(w, i) for i in range(1, 27))
    return sum(c << k for k, c in enumerate(coords)), coords, even_bits

# pi-basis conversion matrix (columns pi^j in z-basis), PARI matsolve
p("Mpi=matrix(13,13,i,j,nfalgtobasis(nf,pi^(j-1))[i])")
print("det(pi-basis / z-basis) =", p("matdet(Mpi)"))

def pi_basis(expr):
    """Coeffs c_j (Fraction) with sum c_j pi^j = expr in K."""
    return [Fraction(str(p(f"matsolve(Mpi,nfalgtobasis(nf,{expr}))[{j}]")))
            for j in range(1, 14)]

def frac_mod(c, mod):
    assert gcd(c.denominator, mod) == 1
    return c.numerator * pow(c.denominator, -1, mod) % mod

# ring S_m = (Z/2^m)[X]/(eis)
def eis_mulmod(a, b, mod):
    r = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                if y:
                    r[i + j] += x * y
    for k in range(len(r) - 1, 12, -1):
        c = r[k] % mod
        if c:
            for j in range(13):
                r[j + k - 13] -= c * EIS[j]
            r[k] = 0
    return [c % mod for c in r[:13]] + [0] * max(0, 13 - len(r[:13]))

def eis_inverse(w, mod):
    """Inverse of unit w in S_m by Newton doubling from mod 2."""
    assert w[0] % 2 == 1
    inv, bits = [1] + [0] * 12, 1
    while (1 << bits) < mod:
        bits *= 2
        m2 = min(mod, 1 << bits)
        t = eis_mulmod(w, inv, m2)
        t = [(2 - t[0]) % m2] + [(-c) % m2 for c in t[1:]]
        inv = eis_mulmod(inv, t, m2)
    assert eis_mulmod(w, inv, mod) == [1] + [0] * 12
    return inv

def hensel_sqrt(Rcoeffs):
    """W in Z[X] deg<13, W^2 = R in (Z/2^27)[X]/(eis); R = 1 mod pi^27."""
    mod = 1 << 50
    R = [frac_mod(c, mod) for c in Rcoeffs]
    w = [1] + [0] * 12
    for _ in range(12):
        D = [(a - b) % mod for a, b in zip(eis_mulmod(w, w, mod), R)]
        assert all(c % 2 == 0 for c in D), "w^2-R not in 2*O"
        delta = eis_mulmod([c // 2 for c in D], eis_inverse(w, mod // 2),
                           mod // 2)
        w = [(a - b) % mod for a, b in zip(w, delta)]
    mod27 = 1 << 27
    W = [c % mod27 for c in w]
    W = [c - mod27 if c >= mod27 // 2 else c for c in W]   # centered
    R27 = [frac_mod(c, mod27) for c in Rcoeffs]
    assert eis_mulmod([c % mod27 for c in W], [c % mod27 for c in W],
                      mod27) == R27
    return W

vec2_data = []
for idx, (nm, expr) in enumerate(zip(NAMES, gen_expr)):
    v = int(str(p(f"nfeltval(nf,{expr},fa_2[1,1])")))
    unit_expr = f"({expr})/pi^{v}" if v >= 0 else f"({expr})*pi^{-v}"
    unit_pi = pi_basis(unit_expr)
    mask, coords, _ = vec2_mask([frac_mod(c, 8) for c in unit_pi], v)
    assert mask == VEC2_MASKS[idx], (nm, mask, VEC2_MASKS[idx])
    levels = [LEVELS[k] for k in range(1, 15) if coords[k]]
    # basis product P_b in Z[X] and as GP element
    Pb = [1]
    pb_factors = []
    if coords[0]:
        Pb = pmul(Pb, [0, 1])
        pb_factors.append("pi")
    for lev in levels:
        f = [0] * (lev + 1)
        f[0] = f[lev] = 1
        Pb = pmul(Pb, f)
        pb_factors.append(f"(1+pi^{lev})")
    pb_expr = "*".join(pb_factors) if pb_factors else "Mod(1,g)"
    # A(pi) = gen; d = lcm denominators; B = d^2 A
    A = pi_basis(expr)
    d = 1
    for c in A:
        d = d * c.denominator // gcd(d, c.denominator)
    B = [int(d * d * c) for c in A]
    # R = gen / P_b(pi) is a square in K_2 but NOT necessarily
    # 1 mod pi^27 ([squares : 1+pi^27 O] = 2^12).  Extraction even
    # levels give W0 = prod_j (1+pi^j)^{a_{2j}} with R/W0^2 = 1
    # mod pi^27; Hensel sqrt then applies to R' = R/W0^2.
    R = pi_basis(f"({expr})/({pb_expr})")
    rmask, rcoords, even_bits = vec2_mask([frac_mod(c, 8) for c in R], 0)
    assert rmask == 0, (nm, rmask)
    w0_levels = [j for j in range(1, 14) if even_bits.get(2 * j)]
    W0 = [1]
    w0_factors = []
    for lev in w0_levels:
        f = [0] * (lev + 1)
        f[0] = f[lev] = 1
        W0 = pmul(W0, f)
        w0_factors.append(f"(1+pi^{lev})")
    w0_expr = "*".join(w0_factors) if w0_factors else "Mod(1,g)"
    Rp = pi_basis(f"({expr})/({pb_expr})/({w0_expr})^2")
    # R'-1 in pi^27 O = 4*pi*O: coeff0 = 0 mod 8, other coeffs 0 mod 4
    assert frac_mod(Rp[0], 8) == 1 and all(frac_mod(c, 4) == 0 for c in Rp[1:])
    W1 = hensel_sqrt(Rp)
    mod27 = 1 << 27
    W = eis_mulmod([c % mod27 for c in W0], [c % mod27 for c in W1], mod27)
    W = [c - mod27 if c >= mod27 // 2 else c for c in W]
    assert eis_mulmod([c % mod27 for c in W], [c % mod27 for c in W],
                      mod27) == [frac_mod(c, mod27) for c in R]
    w = [d * c for c in W]                       # exported witness
    # exact identity B = Pb*w^2 + 2^27*u + eis*s, small s via
    # long division reducing quotient coeffs mod 2^27
    D = padd(B, pmul(Pb, pmul(w, w)), -1)
    degD = pdeg(D)
    s = [0] * max(1, degD - 12)
    u = [0] * (degD + 1)
    mod27 = 1 << 27
    for k in range(degD, -1, -1):
        if k >= 13:
            c = D[k] % mod27
            if c >= mod27 // 2:
                c -= mod27
            s[k - 13] = c
            for j in range(14):
                D[j + k - 13] -= c * EIS[j]
        assert D[k] % mod27 == 0
        u[k] = D[k] // mod27
        D[k] = 0
    s, u = trim(s), trim(u)  # noqa
    assert padd(padd(pmul(Pb, pmul(w, w)), [mod27 * c for c in u]),
                pmul(EIS, s)) == trim(B)
    # exact t in multiplicative form: t = (R/W(pi)^2 - 1)/2^27
    W_expr = "+".join(f"({c})*pi^{j}" for j, c in enumerate(W) if c) or "0"
    t_coeffs = pi_basis(f"(({expr})/({pb_expr})/({W_expr})^2-1)/{mod27}")
    t_denoms = sorted({c.denominator for c in t_coeffs})
    rec = dict(name=nm, mask=mask, coords=coords, levels=levels, d=d,
               A=[str(c) for c in A], B=B, Pb_deg=pdeg(Pb), w=w, u=u, s=s,
               t_denoms=t_denoms)
    vec2_data.append(rec)
    print(f"{nm}: vec2 mask={mask} coords={coords} levels={levels} "
          f"v2={v} d={d}")
    print(f"  A(pi)=gen coeffs={fmt(A)}")
    print(f"  B=d^2*A coeffs={fmt(B)}  deg(P_b)={pdeg(Pb)}")
    print(f"  w coeffs={fmt(w)}")
    print(f"  u deg={pdeg(u)} max|coeff| digits="
          f"{max(len(str(abs(c))) for c in u)} sha256={sha(u)}")
    print(f"  s deg={pdeg(s)} max|coeff| digits="
          f"{max(len(str(abs(c))) for c in s)} sha256={sha(s)}")
    print(f"  u coeffs={fmt(u)}")
    print(f"  s coeffs={fmt(s)}")
    print(f"  exact t denominators (multiplicative form): "
          f"{len(t_denoms)} distinct, max digits="
          f"{max(len(str(x)) for x in t_denoms)} [>1 => t not in Z[X]]")
    print(f"  W0 levels={w0_levels}; identity B = P_b*w^2 + 2^27*u + "
          f"eis*s verified exactly; R/W0^2 = 1 mod pi^27 verified; "
          f"mask recomputed = vec2Masks")
print("vec2 witnesses sha256",
      sha([[r["name"], r["mask"], r["d"], r["B"], r["w"], r["u"], r["s"]]
           for r in vec2_data]))

# ------------------------------------------------------- 4. Minkowski
print("\n=== 4. Minkowski bound + prime ideals + generators ===")
getcontext().prec = 60
disc_K = 2 ** 12 * 17 * P_BIG
pi_dec = Decimal("3.141592653589793238462643383279502884197169399375105820974944592307816406286")
M_dec = (Decimal(4) / pi_dec) ** 6 * (
    Decimal(factorial(13)) / Decimal(13 ** 13) * Decimal(disc_K).sqrt())
M_floor = int(M_dec)
print(f"disc_K = {disc_K} = 2^12*17*P, signature (r1,r2)=(1,6)")
print(f"M = (4/pi)^6 * 13!/13^13 * sqrt|disc_K| = {M_dec}")
print(f"floor(M) = {M_floor}  [Mathlib exists_ideal_in_class_of_norm_le "
      f"bound; isPrincipalIdealRing_of_isPrincipal_of_pow_le_... criterion]")
assert M_floor == 4025953

if not args.skip_full_count:
    t0 = time.time()
    p("cntf=vector(13); nprimes=0")
    p(f"forprime(q=2,{M_floor}, nprimes=nprimes+1; fa=factormod(g,q); "
      f"for(i=1,matsize(fa)[1], dd=poldegree(fa[i,1]); "
      f"if(q^dd<={M_floor}, cntf[dd]=cntf[dd]+1)))")
    cntf = [int(str(p(f"cntf[{i}]"))) for i in range(1, 14)]
    print(f"rational primes p <= floor(M): {p('nprimes')}")
    print(f"prime ideals norm<=floor(M) by f=1..13: {cntf} "
          f"total={sum(cntf)}  [GP factormod loop {time.time()-t0:.1f} s]")

# principal generators for prime ideals of norm <= limit
lim = args.minkowski_limit
sieve = [True] * (lim + 1)
primes = []
for i in range(2, lim + 1):
    if sieve[i]:
        primes.append(i)
        for j in range(i * i, lim + 1, i):
            sieve[j] = False
print(f"principal generators for prime ideals of norm <= {lim}:")
mink_gens = []
t0 = time.time()
for prime in primes:
    p(f"fa=idealfactor(nf,{prime})")
    n = int(str(p("matsize(fa)[1]")))
    for i in range(1, n + 1):
        e = int(str(p(f"fa[{i},1].e")))
        f = int(str(p(f"fa[{i},1].f")))
        if prime ** f > lim:
            continue
        p(f"pr=bnfisprincipal(bnf,fa[{i},1]); gen=nfbasistoalg(nf,pr[2])")
        coords = [int(str(p(f"pr[2][{j}]"))) for j in range(1, 14)]
        lift = lift_coeffs("gen")
        norm = int(str(p("nfeltnorm(nf,gen)")))
        vals = [int(str(p(f"nfeltval(nf,gen,fa[{j},1])")))
                for j in range(1, n + 1)]
        assert abs(norm) == prime ** f, (prime, i, norm)
        assert vals == [1 if j == i else 0 for j in range(1, n + 1)], \
            (prime, i, vals)
        mink_gens.append([prime, i, e, f, norm, coords,
                          [str(c) for c in lift]])
        print(f"  p={prime} ideal[{i}] e={e} f={f} norm={norm} "
              f"zk_coords={fmt(coords)} lift={fmt(lift)}")
dt = time.time() - t0
print(f"{len(mink_gens)} generators (norm<={lim}) in {dt:.2f} s "
      f"({1000*dt/max(1,len(mink_gens)):.1f} ms/ideal incl. idealfactor; "
      f"full 285405-ideal list extrapolates to "
      f"~{285405*dt/max(1,len(mink_gens))/60:.0f} min and tens of MB, "
      f"not Lean-checkable)")
print("minkowski threshold generators sha256", sha(mink_gens))
print(f"\nALL CHECKS PASSED  total s {time.time()-t_start:.1f}")
