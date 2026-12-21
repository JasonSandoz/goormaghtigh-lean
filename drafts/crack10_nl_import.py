#!/usr/bin/env python3
"""crack10: does Nagell-Ljunggren / four-term S-unit actually apply to H2?

H2: R_3(x) = x^2+x+1 = R_{2t}(y) = (y^{2t}-1)/(y-1),  t<=22 spectral
    (t17/t18 no height bound, C19 log y <= M=35.45).  X=2x+1: X^2=4R_{2t}(y)-3.

PRE-REGISTERED KILL CRITERION (stated before any test below):
  NL-direct is KILLED if (i) R_3(x) is not forced to be a perfect power
  (square impossible for |x|>=1; q>=3 an extra unforced condition), and
  (ii) every elementary transform retains a shift/coefficient that NL's
  statement R_n(z)=w^q (q>=2, n>2) does not allow, and (iii) the known NL
  list intersected with {n=2t even} x {value=R_3(x)} is empty -- i.e. NL
  closes only a doubly-special slice, not H2.
  S-unit is KILLED (as priced) if every natural four-term monomial form
  forces S to contain supp(y(y-1)x) or supp(R_t(y)) (Eisenstein split),
  with |S| and log P_S unbounded / comparable to log y on the H2 branch
  (CRT construction), AND no audited statement signature (lead-unverified)
  supplies a bound B(S) beating the operating height.  Revive only on a
  signature with S fixed by t alone + explicit B(S) << spectral height.
  Mutation control must flip each detector, else the audit is vacuous.

External claims, ALL lead-unverified (no Lean evidence audited here):
  * OpenAI family 385 claimed Lean NL + signed Catalan, Dec 2026.
    https://sysnote.net/news/openai-s-openai-math-claims-beal-s-conjecture-with-lean-the-45-page-paper-rests
    (secondary report via drafts/theories2/t05.md; NL module in-tree,
     pin, licence, axioms: OWED.)
  * Alpoege corpus, claimed exact pins Lean v4.34.1 / Mathlib d13f23b7,
    four-term S-unit project-12.  https://github.com/MichaelDevine/Alpoge-Anonymous-Claude
    (licence / FourTermEquation signature / axioms: OWED.)
  * Classical NL statement R_n(z)=w^q, four known solutions, q=2 solved,
    general case OPEN classically: Bennett-Levin, https://arxiv.org/pdf/1312.4037
  * Signed-NL Dec 2026 preprint is conditional on a spectral hypothesis
    per its abstract; not a Lean import: https://hexagonmath.org/api/v1/works/2612.02888v1/source?path=main.tex
"""
from math import gcd, isqrt, log

def R(n, z): return sum(z**i for i in range(n))
def is_square(n): return n >= 0 and isqrt(n)**2 == n
def iroot(n, q):
    if q == 2:
        w = isqrt(n); return w if w*w == n and w > 1 else None
    c = max(2, int(round(n ** (1.0/q))))
    while (c+1)**q <= n: c += 1   # exact adjustment; float only seeds
    while c**q > n: c -= 1
    return c if c > 1 and c**q == n else None
def perfect_power(n):
    """(w,q) q>=2 maximal-ish, or None. n>1."""
    for q in (2,3,5,7,11,13,17,19,23,29,31,37):  # prime exponents suffice to detect
        if q > n.bit_length(): break
        w = iroot(n, q)
        if w and w > 1: return (w, q)
    return None
def supp(n):
    n, s, p = abs(n), set(), 2
    while p*p <= n:
        if n % p == 0:
            s.add(p)
            while n % p == 0: n //= p
        p += 1 if p == 2 else 2
    if n > 1: s.add(n)
    return s
def crt(pairs):
    """x = a_i mod m_i, coprime m_i -> (x, M)."""
    x, M = 0, 1
    for a, m in pairs:
        inv = pow(M, -1, m); x += M * (((a - x) * inv) % m); M *= m; x %= M
    return x, M

print("== 1. Statement-shape audit: NL R_n(z)=w^q vs H2 R_{2t}(y)=R_3(x) ==")
# (a) RHS never a square: x^2 < x^2+x+1 < (x+1)^2 for x>=1 (sym. x<=-2)
assert all(not is_square(R(3, x)) for x in range(-5000, 5001) if x not in (-1, 0))
print("R_3(x) square: impossible |x|>=1 (sandwich x^2<R_3(x)<(x+1)^2); q=2 NL never fires")
# (b) q>=3: extra condition, sparse. Exact search.
hits = [(x, perfect_power(R(3, x))) for x in range(2, 20001)]
hits = [(x, pp) for x, pp in hits if pp]
print(f"R_3(x) perfect power, 2<=x<=20000: {hits}  (x=18: 343=7^3; extra, unforced)")
assert hits == [(18, (7, 3))]
# (c) Transforms retain shift/coefficient (exact identities, random-ish grid):
for t in (2, 3, 17, 18, 19):
    for y in (12, 20, 24, 56):
        assert R(2*t, y) == R(t, y) * (y**t + 1)          # Eisenstein split factors
        assert gcd(R(t, y), y**t + 1) == 1                 # y even (t05 M5.1)
        # X^2 = 4R-3: NL would need X^2 = 4R (then (X/2)^2=R, q=2) -- shift -3 blocks
        # (y-1)R = y^{2t}-1: Catalan/NL would need (y-1)R_3(x) a pure power -- coeff blocks
        # x^3-1 = (x-1)R_{2t}(y): same, coeff (x-1) blocks unless x=2 (R_3=7, trivial)
print("transforms: X^2=4R_{2t}(y)-3 (shift -3); y^{2t}-1=(y-1)R_3(x) (coeff y-1);")
print("            x^3-1=(x-1)R_{2t}(y) (coeff x-1); R_{2t}=R_t(y)(y^t+1), gcd=1 (y even)")
print("            -> none is R_n(z)=w^q; NL factors R_t(y), y^t+1 are norms")
print("               a^2-ab+b^2, not forced perfect powers either")

print("\n== 2. Slices where NL *does* apply (exact) ==")
known_NL = [(3, 5, 11, 2), (7, 4, 20, 2), (18, 3, 7, 3), (-19, 3, 7, 3)]  # (z,n,w,q)
for z, n, w, q in known_NL: assert R(n, z) == w**q
even = [s for s in known_NL if s[1] % 2 == 0]
def is_R3(v):  # v=x^2+x+1 <=> 4v-3=(2x+1)^2
    return is_square(4*v - 3)
inter = [s for s in even if is_R3(s[2]**s[3])]
print(f"known NL list verified; n=2t even: {even}; value also =R_3(x): {inter}")
print("  (7,4): R_4(7)=400, 4*400-3=1597 not square -> t=2,y=7 is NL but NOT H2)")
assert inter == []
# Small H2 search + small NL-slice search, for contrast:
h2 = [(t, y) for t in range(1, 23) for y in range(2, 300) if is_R3(R(2*t, y))]
nl = [(t, y, perfect_power(R(2*t, y))) for t in range(2, 8) for y in range(2, 200)]
nl = [s for s in nl if s[2]]
print(f"H2 points t<=22, 2<=y<300: {h2}   (t=1: y=x^2+x pronic, NL n=2 excluded)")
print(f"NL slice R_{{2t}}(y)=w^q, t<8, y<200: {nl}  (nonempty slice, disjoint from H2 above)")
# Coefficient=1 slices: y=2 -> R=2^{2t}-1 (Ramanujan-Nagell shape X^2=2^{2t+2}-7,
# not Catalan: difference of powers is 7, not 1); branch y=0 mod12 / 20 mod36 excludes y=2.
# x=2 -> R_3=7=R_{2t}(y): only y=... R_2(6)=7 (t=1). Pronic x(x+1)=R-1=yR_{2t-1}(y):
# x(x+1) never a square (coprime factors) -> pronic19 slice is not NL q=2 either.
assert all(not is_square(x*(x+1)) for x in range(1, 5000))
print("coeff-1 slices: y=2 excluded by branch + X^2=2^{2t+2}-7 not Catalan; x=2 trivial;")
print("                pronic x(x+1) never square -> B12 pronic19 gains nothing from NL")

print("\n== 3. Four-term S-unit pricing: what is S? ==")
# Natural 4-term form: y^{2t} - (y-1)x^2 - (y-1)x - y = 0.
# Terms must be S-units (fixed coeffs aside): S >= supp(y) u supp(y-1) u supp(x).
for t, y, x in [(17, 24, 100), (19, 56, 1000)]:
    assert y**(2*t) - (y-1)*x**2 - (y-1)*x - y == (y-1)*(R(2*t, y) - R(3, x))
print("4-term: y^{2t}-(y-1)x^2-(y-1)x-y=0  =>  S must contain supp(y(y-1)x)")
print("Eisenstein form: alpha*beta=x-omega, N(alpha)=R_t(y), N(beta)=y^t+1")
print("                 => S must contain supp(R_t(y)) u supp(y^t+1); gamma-gamma-bar")
print("                    form needs supp(R_{2t}(y)). No fixed-S monomial form found.")
# CRT: |S| unbounded and log P_S ~ log y on Branch A (y=0 mod 12).
primes = [5, 7, 11, 13, 17, 19, 23, 29, 31, 37]
y, M = crt([(0, 12)] + [(1, p) for p in primes])
assert y % 12 == 0 and all((y-1) % p == 0 for p in primes)
print(f"CRT Branch A: y={y} (0 mod 12), y-1 divisible by {len(primes)} prescribed primes;")
print(f"  log P_S >= {sum(log(p) for p in primes):.2f}, log y = {log(y):.2f}, "
      f"ratio = {sum(log(p) for p in primes)/log(y):.12f} -> 1 as primes added")
print("  => S not fixed by t; P_S comparable to y. Any bound B(S) growing in")
print("     s=|S| or P_S (all classical effective shapes; Alpoege signature OWED,")
print("     lead-unverified) is circular at operating height log y<=35.45 / inf.")
# CRT: supp(R_t(y)) likewise unbounded for t=17 (primes p=1 mod 17, y of order 17 mod p).
def order17_root(p):
    for g in range(2, p):
        r = pow(g, (p-1)//17, p)
        if r != 1 and pow(r, 17, p) == 1: return r
    return None
ps = [p for p in range(103, 3000) if all(p % d for d in range(2, int(p**0.5)+1))
      and (p-1) % 17 == 0][:8]
roots = [order17_root(p) for p in ps]; assert all(roots)
y2, _ = crt([(0, 12)] + list(zip(roots, ps)))
assert y2 % 12 == 0 and all(pow(y2, 17, p) == 1 and y2 % p != 1 for p in ps)
print(f"CRT t=17: primes {ps} each divide R_17(y) for Branch-A y (modular check,")
print(f"  y mod 12=0, ord_p(y)=17) => |supp R_17(y)|>=8 prescribed, unbounded in general;")
print("  S small iff R_t(y) powerful/few-prime -- exactly the NL-exceptional slice of S2.")

print("\n== 4. Mutation controls (detectors must flip) ==")
assert perfect_power(20**2) == (20, 2) and is_R3(400) is False
assert is_square(4*400) and not is_square(4*400 - 3)      # dropping -3 -> NL q=2 fires
assert R(4, 7) == 20**2 and R(4, 7) != 21**2              # mutated NL solution rejected
assert supp(24*23) - {2, 3} != set()                      # fixed S={2,3} claim rejected
assert perfect_power(R(3, 18)) == (7, 3) and perfect_power(R(3, 19)) is None
print("mutate -3->0: NL fires; mutate w 20->21: rejected; S={2,3}: rejected; x 18->19: flips")

print("\nVERDICT: NL-direct KILLED by shape (RHS not a power; shift/coeff in every")
print("transform; NL list n R_3(x) empty). NL closes only the extra-condition slice")
print("{R_3(x)=w^q} u {R_{2t}(y)=w^q}, disjoint from H2 in all known cases -- it")
print("does not touch t17/t18/C19, delta, Poitou, or Coleman. Four-term S-unit")
print("KILLED as priced: S circular (supp y(y-1)x / supp R_t(y), CRT-unbounded,")
print("log P_S~log y); revive only on audited signature with S fixed by t alone")
print("+ explicit B(S) below spectral height (signature/pin/licence OWED, lead-")
print("unverified). Signed Catalan: no difference-of-powers=1 form (coeffs y-1, x-1;")
print("y=2 gives diff 7, branch-excluded). B12 pronic19: no NL gain (pronic non-square).")
print("RESULT crack10 nl_direct=0 nl_slice_only=1 nl_intersect_H2=0 sunit_fixed_S=0 "
      "sunit_circular=1 signed_catalan=0 pronic_gain=0 mutation_ok=1 "
      "external=lead-unverified delta_paid=0 closes=0")
print("FRICTION: t05 ranked NL/S-unit as bypasses before checking RHS shape --")
print("R_3(x) is between consecutive squares, so q=2 NL can never fire on H2 and")
print("the whole import collapses to an unforced extra condition. Rule: for any")
print("imported equation, first check our side is even in its value set (square/")
print("power/radical shape) and that S/coefficients are fixed before pricing pins,")
print("closure size, or constants; shape audit precedes corpus audit.")
