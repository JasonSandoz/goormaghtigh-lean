"""Wave-12 audit of external K-structure claims. No Lean.

Run: ~/workspace/tools/pari-venv/bin/python drafts/h2_wave12_audit_kstruct.py
Definitions: t in {7,13,19}, n=2t-1,
  g_t(z) = z^n + 4*(z^(n-1)+...+1),  K = Q[z]/(g_t),
  C_t: X^2 = f_t(y), f_t(y) = 1 + 4*(y+...+y^n)  (reciprocal of g_t).
All arithmetic exact (PARI poldisc/nfdisc/factor/idealprimedec/isprime,
bnfcertify only for the small cubic counterexample).
"""
from fractions import Fraction
from math import isqrt, prod
from cypari2 import Pari

pari = Pari()


def g_of(t):
    n = 2 * t - 1
    return pari.Polrev([4] * n + [1])  # coeffs low->high


def disc_formula(t):
    """(-1)^(t-1) * 4^(n-1) * (4*(n+1)^(n+1) + 3^(n+1)*n^n) / (4n+1)^2, n=2t-1.
    I.e. (-1)^(t-1) 2^(4t-4) (4*(2t)^(2t) + 3^(2t)*(2t-1)^(2t-1)) / (8t-3)^2."""
    n = 2 * t - 1
    return Fraction((-1) ** (t - 1) * 4 ** (n - 1)
                    * (4 * (n + 1) ** (n + 1) + 3 ** (n + 1) * n ** n),
                    (4 * n + 1) ** 2)


def factor_list(m):
    F = pari.factor(abs(int(m)))
    return [(int(F[i, 0]), int(F[i, 1])) for i in range(F.nrows())]


def fmt_fac(fl):
    return " * ".join(f"{p}^{e}" if e > 1 else f"{p}" for p, e in fl)


print("== 1. disc(g_t) closed form vs PARI poldisc, t=2..30 ==")
for t in range(2, 31):
    pd = int(pari.poldisc(g_of(t)))
    cand = disc_formula(t)
    assert cand.denominator == 1 and cand == pd, t
print("formula exact for all t=2..30 (incl. sign (-1)^(t-1), denom (8t-3)^2)")

print("\n== 2. t=7,13,19: poldisc, disc_K, index [O_K:Z[z]], primality ==")
data = {}
for t in (7, 13, 19):
    g = g_of(t)
    pd = int(pari.poldisc(g))
    dk = int(pari.nfdisc(g))
    ratio = pd // dk
    idx = isqrt(ratio)
    assert idx * idx == ratio and pd == dk * ratio
    bracket = (4 * (2 * t) ** (2 * t)
               + 3 ** (2 * t) * (2 * t - 1) ** (2 * t - 1))
    assert bracket % (8 * t - 3) ** 2 == 0
    cof = bracket // (8 * t - 3) ** 2  # odd part of poldisc, t odd
    assert pd == 2 ** (4 * t - 4) * cof
    print(f"t={t}: 8t-3={8*t-3} (isprime={int(pari.isprime(8*t-3))}), "
          f"v2(poldisc)={4*t-4}, v2(disc_K)={2*t-2}")
    print(f"  poldisc = {fmt_fac(factor_list(pd))}")
    print(f"  disc_K  = {fmt_fac(factor_list(dk))}")
    print(f"  index   = {idx} = {fmt_fac(factor_list(idx))}")
    print(f"  bracket/(8t-3)^2 = {fmt_fac(factor_list(cof))}")
    for p, _e in factor_list(dk) + factor_list(idx):
        assert int(pari.isprime(p)) == 1, p
    print("  all disc_K/index prime factors PARI-isprime: True")
    data[t] = (pd, dk, idx)

assert data[13][2] == 2 ** 12 * 269
assert 269 not in [p for p, _ in factor_list(data[13][1])]
assert dict(factor_list(data[13][0]))[269] == 2
assert data[19][2] == 2 ** 18 and data[7][2] == 2 ** 6
print("C13: 269^2 || poldisc, 269 NOT | disc_K, index=2^12*269")
print("C19: index=2^18 (no odd index prime); C7: index=2^6")

print("\n== 3. Splitting (e,f), ramified primes, genus parity ==")
for t in (13, 19):
    g = g_of(t)
    nf = pari.nfinit(g)
    print(f"t={t}: signature {nf[1]}, irreducible factor count "
          f"{pari.factor(g).nrows()}")
    ram = [p for p, _ in factor_list(data[t][1])]
    extra = [269] if t == 13 else []
    for p in ram + extra:
        dec = pari.idealprimedec(nf, p)
        ef = [(int(pr[2]), int(pr[3])) for pr in dec]
        assert sum(e * f for e, f in ef) == 2 * t - 1
        tag = "RAMIFIED" if p in ram else "unramified (index prime)"
        print(f"  p={p}: {tag}, (e,f)={ef}, has e-odd prime: "
              f"{any(e % 2 for e, _ in ef)}, has e=1 prime: "
              f"{any(e == 1 for e, _ in ef)}")
        if p in ram:
            assert any(e % 2 for e, _ in ef)
    print("  => every ramified p has an e-odd prime above it: rational-d "
          "genus candidates killed (kerpsi argument); this says nothing "
          "about general Cl_K[2].")
nf13 = pari.nfinit(g_of(13))
print("C13 nfsubfields degrees:", [int(pari.poldegree(s[0]))
                                   for s in pari.nfsubfields(nf13)])

print("\n== 4. Genus trivial does NOT imply Cl[2]=0: cubic counterexample ==")
pari("h = x^3+4*x^2-4*x+9")
print("h disc:", pari("nfdisc(h)"), "= factor", pari("factor(nfdisc(h))"),
      "(one ramified prime, genus trivial)")
print("h clgp:", pari("bnfinit(h).clgp"),
      " bnfcertify:", pari("bnfcertify(bnfinit(h))"),
      "=> Cl=[2,2], dim Cl[2]=2")

print("\n== 5. Palindromic / cyclotomic check ==")
for t in (7, 13, 19):
    n = 2 * t - 1
    gcoeff = [4] * n + [1]          # g_t low->high
    fcoeff = [1] + [4] * n          # f_t low->high = reciprocal of g_t
    print(f"t={t}: g coeffs low->high [4]*{n}+[1], palindromic="
          f"{gcoeff == gcoeff[::-1]}; f coeffs [1]+[4]*{n}, palindromic="
          f"{fcoeff == fcoeff[::-1]}; f = reciprocal(g): "
          f"{fcoeff == gcoeff[::-1]}")
print("(z-1)*g_t(z) = z^(2t) + 3*z^(2t-1) - 4  (trinomial, not palindromic;")
print(" signature (1,t-1) is neither totally real nor CM, so K is not a")
print(" cyclotomic subfield; g_t irreducible, no cyclotomic factorisation.)")

print("\n== 6. q = 1 mod 6t: prime divisors of Phi_t(y), Phi_2t(y) ==")
print("Unconditional part: q|Phi_t(y) or Phi_2t(y), q != t  =>  q = 1 mod 2t.")
print("Mod-3 part needs the equation q | x^2+x+1 (q=3 or q=1 mod 3);")
print("3 does not divide Phi_t(y)/Phi_2t(y) for y=2 mod 3, t=1 mod 6,")
print("so under a solution every such q != t satisfies q = 1 mod 6t.")
for t in (7, 13, 19):
    for y in (20, 56, 92, 128):
        phi_t = sum(y ** i for i in range(t))
        phi_2t = sum((-y) ** i for i in range(t))
        for name, val in (("Phi_t", phi_t), ("Phi_2t", phi_2t)):
            for q, _e in factor_list(val):
                assert q == t or q % (2 * t) == 1, (t, y, name, q)
    first = [q for q in range(2, 1000)
             if int(pari.isprime(q)) and q % (6 * t) == 1][:3]
    print(f"t={t}: checked y=20,56,92,128; first primes =1 mod {6*t}: {first}")

print("\n== 7. Sieve p<=43 ==")
def primes_upto(m):
    sieve = [True] * (m + 1)
    out = []
    for i in range(2, m + 1):
        if sieve[i]:
            out.append(i)
            for j in range(i * i, m + 1, i):
                sieve[j] = False
    return out

for t in (7, 13, 19):
    poss = [p for p in primes_upto(43) if (p - 1) % t == 0]
    dens = 1.0
    counts = []
    for p in primes_upto(43):
        if p < 5:
            continue
        cnt = 0
        for y in range(p):
            f = (1 + 4 * sum(pow(y, i, p) for i in range(1, 2 * t))) % p
            if f == 0 or pow(f, (p - 1) // 2, p) != p - 1:
                cnt += 1
        assert cnt > 0
        counts.append((p, cnt))
        dens *= cnt / p
    print(f"t={t}: p<=43 with t | p-1 (can divide Phi_t/Phi_2t, q!=t): {poss}")
    print(f"     curve local-sieve surviving density, 5<=p<=43: {dens:.3e} "
          f"({100*dens:.3f}%), counts (p,#y)={counts}")
    print("     every count > 0 => CRT classes survive all p<=43: sieve "
          "thins but cannot close.")

print("\nALL ASSERTIONS PASSED")
