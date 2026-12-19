#!/usr/bin/env python3
"""Wave12 Wall1 mode-B: first computations for new-route evaluation.
No Lean. Curves C_t: X^2=f_t(y)=1+4*(y+...+y^{2t-1}), t=13,19, g=t-1.
Sections: (1) Frobenius charpoly at p=3 via PARI hyperellpadicfrobenius
(precision from Weil bound), factorisation => simplicity/NS bound.
(2) Galois cycle types of f mod p (Dedekind) searching n-cycle+transposition.
(3) Eisenstein factorisation Phi_t, Phi_{2t} over Q(omega).
(4) Generator hunt: f-b^2 rational factorisation for small b (deg<=3,
coeffs in [-3,3], plus monomial+const deg<=12), reporting factors deg<=g.
(5) Dimension/feasibility arithmetic for QC/covering/unit-equation routes.
"""
import itertools, math
import sympy as sp

y = sp.symbols('y')

def fpoly(t):
    return 1 + 4*sum(y**i for i in range(1, 2*t))  # deg 2t-1

print("=== (0) curves ===")
for t in (13, 19):
    f = fpoly(t)
    print(f"t={t} deg f={sp.Poly(f,y).degree()} g={t-1} "
          f"disc(f) prime factors: {sp.factorint(abs(int(sp.discriminant(f,y))))}")

print("\n=== (1) Frobenius charpoly at p=5 (PARI hyperellpadicfrobenius) ===")
try:
    from cypari2 import Pari
    pari = Pari(); pari.allocatemem(1000000000)
    for t, n in [(13, 120), (19, 160)]:
        g = t-1; p = 5
        fstr = "1+4*sum(i=1,%d,y^i)" % (2*t-1)
        pari(f"M=hyperellpadicfrobenius({fstr},{p},{n})")
        pari("cp=charpoly(M)")
        coeffs = []; ok = True
        for k in range(2*g+1):
            c = pari(f"polcoef(cp,{k})")
            if str(pari(f"type({c})")) == "t_PADIC":
                prec = int(pari(f"padicprec({c},{p})"))
                v = int(pari(f"lift({c})")) % (p**prec)
                if v > p**prec//2: v -= p**prec
                bound = math.comb(2*g, 2*g-k) * p**((2*g-k)/2)
                ok = ok and (p**prec > 2*bound)
            else:
                v = int(c)
            coeffs.append(v)
        x = sp.symbols('x')
        cp = sum(coeffs[k]*x**k for k in range(2*g+1))
        print(f"t={t} g={g} p=5 precision n={n} Weil-recovery ok={ok}")
        print(f"  charpoly coeffs (low->high): {coeffs}")
        print("  reciprocal coeffs[k]==5^(g-k)*coeffs[2g-k] (k<g):",
              all(coeffs[k] == 5**(g-k)*coeffs[2*g-k] for k in range(g)))
        fac = sp.factor_list(cp, x)
        print(f"  factor degrees over Q: {[sp.Poly(g_,x).degree() for g_,e in fac[1]]}"
              f"  (irreducible => J simple over Q, no isogeny factor/quotient)")
        print(f"  trace(Frob)={-coeffs[2*g-1]}, #C(F_5)={1+5+coeffs[2*g-1]}")
except Exception as e:
    print("PARI section failed:", repr(e))

print("\n=== (2) Galois cycle types: f mod p factor degrees ===")
def prime_cycle_power(degs, ndeg):
    # exists power = single prime-length cycle + fixed points?
    for L in degs:
        if L < 2 or not sp.isprime(L) or L > ndeg-3: continue
        others = [d for d in degs if d != L]
        # remove one occurrence of L only
        others = list(degs); others.remove(L)
        k = 1
        for d in others: k = sp.ilcm(k, d)
        if math.gcd(k, L) == 1:
            return (L, int(k))
    return None
for t in (13, 19):
    f = sp.Poly(fpoly(t), y); ndeg = f.degree(); disc = int(sp.discriminant(fpoly(t), y))
    found = {}
    for p in sp.primerange(3, 20000):
        if disc % int(p) == 0: continue
        fac = sp.factor_list(f, modulus=int(p))[1]
        degs = tuple(sorted((sp.Poly(g_, y).degree() for g_, e in fac
                             for _ in range(e)), reverse=True))
        if degs == (ndeg,) and 'n-cycle' not in found: found['n-cycle'] = (int(p), degs)
        if degs == (ndeg-1, 1) and '(n-1)-cycle' not in found: found['(n-1)-cycle'] = (int(p), degs)
        pc = prime_cycle_power(degs, ndeg)
        if pc and 'prime-cycle-power' not in found:
            found['prime-cycle-power'] = (int(p), degs, pc)
        if len(found) == 3: break
    print(f"t={t} deg={ndeg}: {found}")
    print("  n-cycle=transitive; (n-1)-cycle odd + primitive (block argument);"
          " prime-cycle power + Jordan => Gal=S_n if all found")

print("\n=== (3) Eisenstein factorisation ===")
w = sp.symbols('w')
for t in (13, 19):
    phit = sp.cyclotomic_poly(t, y)
    phi2t = sp.cyclotomic_poly(2*t, y)
    R = sum(y**i for i in range(2*t))
    print(f"t={t}: R_2t == (y+1)*Phi_t*Phi_2t :",
          sp.expand(R - (y+1)*phit*phi2t) == 0,
          f" deg Phi_t={sp.Poly(phit,y).degree()}")
    print(f"  gcd(Phi_t(y),Phi_2t(y)) resultant={sp.resultant(phit,phi2t,y)}, "
          f"Phi_t(-1)={phit.subs(y,-1)}, Phi_2t(-1)={phi2t.subs(y,-1)}, "
          f"Phi_t(1)={phit.subs(y,1)}")
    # factor Phi_t over Q(omega), omega^2+omega+1=0
    fac = sp.factor_list(phit, y, extension=[sp.sqrt(-3)])
    print(f"  Phi_t factor degrees over Q(sqrt-3): "
          f"{[sp.Poly(g_,y,extension=[sp.sqrt(-3)]).degree() for g_,e in fac[1]]}")
    for g_, e in fac[1]:
        print(f"    factor: {sp.expand(g_)}")
    # norm-condition sieve density: primes p=1 mod t, p=2 mod 3 kill
    # residues = roots of Phi_t mod p (t-1 of them) unless p^2 | Phi_t(y)
    dens = 1.0; used = []
    for p in sp.primerange(3, 5000):
        if p % t == 1 and p % 3 == 2:
            dens *= (1 - (t-1)/p); used.append(int(p))
    print(f"  sieve primes p<5000, p=1 mod t, p=2 mod3: {len(used)} primes, "
          f"surviving residue density ~{dens:.4f} (ignoring p^2 lifts)")

print("\n=== (4) generator hunt: rational factors of f-b^2, small b ===")
from cypari2 import Pari as _Pari
_pari = _Pari()
for t in (13, 19):
    g = t-1; hits = []
    fc = [1] + [4]*(2*t-1)  # f coeffs low->high, deg 2t-1
    cand = [tuple(c) for c in itertools.product(range(-3, 4), repeat=4)]
    for k in range(13):
        for c in range(-3, 4):
            for d in range(-3, 4):
                co = [0]*13; co[k] += c; co[0] += d; cand.append(tuple(co))
    seen = set()
    for co in cand:
        # b and -b give same f-b^2; canonicalise sign
        neg = tuple(-c for c in co)
        if co in seen or neg in seen: continue
        seen.add(co)
        poly = fc[:]
        for i, ci in enumerate(co):
            for j, cj in enumerate(co):
                if i+j < len(poly): poly[i+j] -= ci*cj
        _pari(f"pp=Polrev({poly})")
        _pari("fac=factor(pp)")
        nf = int(_pari("matsize(fac)[1]"))
        for i in range(nf):
            dg = int(_pari(f"poldegree(fac[{i+1},1])"))
            if 2 <= dg <= g:  # deg1 factor y from b(0)=+-1 is trivial/D0
                hits.append((co, dg, str(_pari(f"fac[{i+1},1]"))))
    print(f"t={t}: {len(seen)} b (up to sign) tried, "
          f"factor hits 2<=deg<=g: {hits}")

print("\n=== (5) feasibility arithmetic ===")
for t, rlb, rgrh in [(13, 2, 3), (19, 3, 6)]:
    g = t-1
    print(f"t={t} g={g} r_lb={rlb} r_GRH<={rgrh} dimF={rgrh} "
          f"QC needs r<g+rho-1: rho=1 => r<={g-1} (margin vs GRH {g-1-rgrh}, "
          f"but finite-index MW unknown, subgroup rank {rlb})")
    print(f"   2-covering of C genus {2*g-1}, Prym dim {g-1}; "
          f"covering Jac rank = r + r_Prym, Chabauty needs < {2*g-1}")
    print(f"   unit eq: deg Q(zeta_3t)={2*(t-1)}, unit rank {t-2}; "
          f"Phi_t irreducible over Q(omega) deg {t-1}; S-unit eq unknowns ~ unit rank + |S|")
    print(f"   odd-l descent: dim J[l]= {2*g}, splitting field deg |GL_{2*g}(F_l)|; "
          f"l=3: log10|GL| ~ {sum(math.log10(3**(2*g)-3**i) for i in range(2*g)):.0f}")
print("DONE")
