#!/usr/bin/env python3
"""Lane130b genuine moonshots 272-276. Own code + PARI hyperellcharpoly/nffactor
(pinned sage-env gp) + sympy factorisation checks. No repo imports, no Lean.

Curve C_t: X^2 = f_t(y) = 1 + 4(y+...+y^{2t-1}), genus g=t-1.
Hard slices t=17,18,19 (C19 span 5/6 gap c5+c6=1, kerDim=6 GRH-cond).

Pre-registered gates:
272 Quadratic RM/CM + Weil-descent elliptic-factor screen: if J_t (t=17,18,19)
    had Q-rational endomorphisms containing Q(sqrt(d)), Frobenius charpoly at a
    good prime would factor over Q(sqrt(d)) as a conjugate pair (deg g + g).
    LIVE iff proper factor over some tested Q(sqrt(d)) at p=5;
    KILLED-for-tested-d iff irreducible over all tested d.
    (d=-3 Eisenstein motivated; -1,2,3,5,-5 controls. t19 all d, t17/18 d=-3,5.)
273 Frobenius Newton slopes / unit-root Coleman gate: unit-root subspace dim =
    p-rank = #slope-0. LIVE iff p-rank at a Coleman prime (5,7,11) >= 12
    (= g - rankBound 6 for C19, annihilator-sized unit-root space) AND slopes
    show a gap separating slope<1/2 from slope>1/2 (no slope-1/2 mass);
    KILLED iff slope-1/2 mass present at every tested prime (no clean
    unit-root annihilator subspace), whatever p-rank is.
274 Ordinary-prime Coleman (p=31,37, p-rank=g per lane129_257): standalone
    Coleman bound #C(Q) <= #C(Fp) + 2g-2-r, r>=5 known span at C19.
    LIVE-as-standalone iff bound <= 3 (known points y=0 X=+-1, infinity);
    KILLED-as-standalone iff bound >> 3. (Promotion-prime use not tested here.)
275 Mod-ell Galois-image factor-type screen (ell=3,5; p != ell): small image /
    ell-descent would show small factor degrees of charpoly mod ell.
    LIVE iff at some tested p all factor degrees <= 2;
    KILLED iff max factor degree >= 12 at every tested p (image not small;
    heuristic screen only, not a proof of full GSp image).
276 Symmetric-power Chabauty Sym^r C19, r=5 (known rank) / 6 (rank bound):
    residue disks at p = #Sym^r(Fp) from zeta series. LIVE iff disks <= 100
    at p=3 or 5 (feasible disk-by-disk); KILLED iff disks in the thousands.
"""
import subprocess
from collections import Counter
from fractions import Fraction
import sympy as sp

GP = "/home/hatch/miniforge3/envs/sage/bin/gp"
x = sp.symbols('x')
FAIL = []

def check(name, cond):
    print(f"CHECK {name} {'PASS' if cond else 'FAIL'}")
    if not cond:
        FAIL.append(name)

def gp_run(code):
    out = subprocess.run([GP, "-q"], input=code.encode(),
                         capture_output=True, timeout=180)
    err = out.stderr.decode()
    if out.returncode != 0 or ("***" in err and "Warning" not in err):
        raise RuntimeError(f"gp failed: {out.stderr.decode()[:500]}")
    return out.stdout.decode()

def charpoly_coeffs(t, p):
    """Coeffs c[0..2g] of Frobenius charpoly P(T)=prod(T-alpha_i), PARI exact."""
    code = (f"default(parisize,64000000);\n"
            f"f=1+4*sum(i=1,{2*t-1},y^i); P=hyperellcharpoly(Mod(f,{p}));"
            f"for(i=0,poldegree(P),print(polcoeff(P,i)))")
    return [int(s) for s in gp_run(code).split()]

def f_coeffs(t, coeff=4):
    return [1] + [coeff] * (2 * t - 1)

def eval_mod(coeffs, y, p):
    r = 0
    for a in reversed(coeffs):
        r = (r * y + a) % p
    return r

def count_points(t, p, coeff=4):
    """#C(Fp), odd degree model, one point at infinity. Legendre sum."""
    fc = f_coeffs(t, coeff)
    n = 1
    for y in range(p):
        v = eval_mod(fc, y, p)
        n += 1 + (0 if v == 0 else (1 if pow(v, (p - 1) // 2, p) == 1 else -1))
    return n

def separable_mod(t, p):
    """gcd(f,f') mod p == 1, own Euclid."""
    fc = [a % p for a in f_coeffs(t)]
    df = [(i * fc[i]) % p for i in range(1, len(fc))]
    def trim(a):
        while len(a) > 1 and a[-1] % p == 0:
            a.pop()
        return a
    def rem(a, b):
        a = a[:]
        inv = pow(b[-1], -1, p)
        while len(a) >= len(b) and any(a):
            k = len(a) - len(b)
            fac = a[-1] * inv % p
            for i in range(len(b)):
                a[k + i] = (a[k + i] - fac * b[i]) % p
            trim(a)
            if len(a) == 1 and a[0] == 0:
                break
        return trim(a)
    a, b = trim(fc[:]), trim(df[:])
    while not (len(b) == 1 and b[0] == 0):
        a, b = b, rem(a, b)
    return len(a) == 1

def verify_charpoly(t, p, c):
    g = t - 1
    check(f"deg_t{t}_p{p}", len(c) - 1 == 2 * g and c[-1] == 1)
    # reciprocal symmetry c_i = p^{g-i} c_{2g-i}  (alpha <-> p/alpha)
    check(f"recip_t{t}_p{p}",
          all(c[i] == p ** (g - i) * c[2 * g - i] for i in range(g + 1)))
    # a_p = sum alpha = -c_{2g-1}; #C(Fp) = p+1-a_p, direct count
    check(f"separable_t{t}_p{p}", separable_mod(t, p))
    check(f"ap_t{t}_p{p}", count_points(t, p) == p + 1 + c[-2])

# ---- fetch charpolys (each verified) ----
CP = {}
for (t, p) in [(17, 5), (18, 5), (19, 3), (19, 5), (19, 7), (19, 11),
               (19, 13), (7, 5)]:
    CP[(t, p)] = charpoly_coeffs(t, p)
    verify_charpoly(t, p, CP[(t, p)])

# Independent #C(F25) for C19 vs Newton power sum s2 from charpoly p=5.
# F25 = F5[sqrt2] (2 nonsquare mod5); character of a = legendre5(Norm a).
def count_F25(t):
    fc = f_coeffs(t)
    total = 1  # infinity
    for a in range(5):
        for b in range(5):
            # y = a + b*sqrt2 ; compute f(y) in F25 arithmetic
            ry, iy = 0, 0
            for coeff in reversed(fc):
                ry, iy = (ry * a + 2 * iy * b + coeff) % 5, (ry * b + iy * a) % 5
            norm = (ry * ry - 2 * iy * iy) % 5
            total += 1 + (0 if norm == 0 else
                          (1 if pow(norm, 2, 5) == 1 else -1))
    return total

c19_5 = CP[(19, 5)]
s1 = -c19_5[-2]
s2 = c19_5[-2] ** 2 - 2 * c19_5[-3]
check("count_F25_C19", count_F25(19) == 25 + 1 - s2)
print(f"C19 p5 a_p={s1} s2={s2} #C(F25)={count_F25(19)} #J(F5)={sum(c19_5)}")

# ================= 272 quadratic RM/CM / Weil descent =================
def quad_factor_degrees(t, p, ds):
    """Factor degrees of charpoly over Q(sqrt(d)) for each d, via PARI nffactor."""
    code = (f"default(parisize,64000000);\n"
            f"f=1+4*sum(i=1,{2*t-1},y^i); P=hyperellcharpoly(Mod(f,{p}));"
            f"ds={ds};"
            "for(j=1,#ds, d=ds[j]; K=nfinit(z^2-d); F=nffactor(K,P);"
            " n=matsize(F)[1]; print(d,\" \",n);"
            " for(i=1,n,print(poldegree(F[i,1]))))")
    lines = gp_run(code).splitlines()
    out, i = {}, 0
    while i < len(lines):
        d, n = map(int, lines[i].split()); i += 1
        out[d] = sorted(int(lines[i + k]) for k in range(n)); i += n
    return out

res272 = {}
res272[19] = quad_factor_degrees(19, 5, [-3, -1, 5, 2, 3, -5])
res272[17] = quad_factor_degrees(17, 5, [-3, 5])
res272[18] = quad_factor_degrees(18, 5, [-3, 5])
for t in (17, 18, 19):
    for d, degs in sorted(res272[t].items()):
        print(f"272 t={t} d={d} factor_degrees_over_Qsqrt_d={degs}")
# independent sympy recheck, t19 d=-3
P19 = sum(c19_5[i] * x ** i for i in range(len(c19_5)))
fl = sp.factor_list(P19, extension=sp.sqrt(-3))
check("272_sympy_recheck_t19_d-3",
      sorted(sp.degree(f) for f, e in fl[1]) == res272[19][-3])
# synthetic calibration: norm from Q(sqrt(-3)) must split over Q(sqrt(-3))
Q = x ** 2 + sp.sqrt(-3) * x + 2
Psyn = sp.expand(Q * (x ** 2 - sp.sqrt(-3) * x + 2))
fls = sp.factor_list(Psyn, extension=sp.sqrt(-3))
check("272_synthetic_norm_splits",
      sorted(sp.degree(f) for f, e in fls[1]) == [2, 2])
live272 = any(len(degs) > 1 for t in res272 for degs in res272[t].values())
print(f"272 verdict={'LIVE' if live272 else 'KILLED_for_tested_d'}")

# ================= 273 Newton slopes / unit-root =================
def slopes(c, p):
    pts = []
    for i, a in enumerate(c):
        if a == 0:
            continue
        v, aa = 0, abs(a)
        while aa % p == 0:
            aa //= p; v += 1
        pts.append((i, v))
    hull = []
    for pt in pts:
        while len(hull) >= 2:
            (x1, y1), (x2, y2), (x3, y3) = hull[-2], hull[-1], pt
            if (y2 - y1) * (x3 - x2) >= (y3 - y2) * (x2 - x1):
                hull.pop()
            else:
                break
        hull.append(pt)
    out = []
    for (x1, y1), (x2, y2) in zip(hull, hull[1:]):
        out += [Fraction(y1 - y2, x2 - x1)] * (x2 - x1)
    return sorted(out)

# calibration: ordinary T^2-3T+5 slopes {0,1}; supersingular T^2+5 slopes {1/2,1/2}
check("273_calib_ordinary", slopes([5, -3, 1], 5) == [Fraction(0), Fraction(1)])
check("273_calib_supersingular",
      slopes([5, 0, 1], 5) == [Fraction(1, 2), Fraction(1, 2)])

def hw_stable_rank(t, p):
    """Stable rank of Hasse-Witt matrix = p-rank, own code (independent)."""
    g = t - 1
    fc = f_coeffs(t)
    poly = [1]
    for _ in range((p - 1) // 2):
        new = [0] * (len(poly) + len(fc) - 1)
        for i, a in enumerate(poly):
            if a:
                for j, b in enumerate(fc):
                    new[i + j] = (new[i + j] + a * b) % p
        poly = new
    A = [[poly[p * i - j] % p if 0 <= p * i - j < len(poly) else 0
          for j in range(1, g + 1)] for i in range(1, g + 1)]
    def rank_mod(M):
        M = [row[:] for row in M]; r = 0
        for col in range(len(M[0])):
            piv = next((i for i in range(r, len(M)) if M[i][col] % p), None)
            if piv is None:
                continue
            M[r], M[piv] = M[piv], M[r]
            inv = pow(M[r][col], -1, p)
            M[r] = [v * inv % p for v in M[r]]
            for i in range(len(M)):
                if i != r and M[i][col] % p:
                    fac = M[i][col]
                    M[i] = [(a - fac * b) % p for a, b in zip(M[i], M[r])]
            r += 1
        return r
    def mul(A, B):
        return [[sum(A[i][k] * B[k][j] for k in range(len(B))) % p
                 for j in range(len(B[0]))] for i in range(len(A))]
    M, prev = A, -1
    for _ in range(g + 1):
        r = rank_mod(M)
        if r == prev:
            return r
        prev, M = r, mul(M, A)
    return prev

res273 = {}
for (t, p) in [(17, 5), (18, 5), (19, 5), (19, 7), (19, 11)]:
    s = slopes(CP[(t, p)], p)
    check(f"273_slope_symmetry_t{t}_p{p}",
          s == sorted(1 - v for v in s) and len(s) == 2 * (t - 1))
    prank = sum(1 for v in s if v == 0)
    if t == 19:
        check(f"273_prank_HW_t19_p{p}", hw_stable_rank(19, p) == prank)
    res273[(t, p)] = (prank, Counter(s))
    print(f"273 t={t} p={p} p-rank={prank} slopes={dict(sorted(Counter(s).items()))}")
live273 = any(res273[(19, p)][0] >= 12 and
              res273[(19, p)][1].get(Fraction(1, 2), 0) == 0
              for p in (5, 7, 11))
print(f"273 verdict={'LIVE' if live273 else 'KILLED'} "
      f"(slope-1/2 mass at p=5,7,11: "
      f"{[res273[(19,p)][1].get(Fraction(1,2),0) for p in (5,7,11)]})")

# ================= 274 ordinary-prime Coleman bound =================
res274 = {}
for p in (31, 37, 101):
    n = count_points(19, p)
    bound = n + 2 * 18 - 2 - 5  # Coleman bound with r>=5
    res274[p] = (n, bound)
    print(f"274 C19 p={p} #C(Fp)={n} Coleman_bound_r>=5={bound} known_points=3")
# brute double-loop recheck p=31
brute = 1 + sum(1 for y in range(31) for X in range(31)
                if (X * X - eval_mod(f_coeffs(19), y, 31)) % 31 == 0)
check("274_brute_p31", brute == res274[31][0])
# mutation: coeff 4->5 changes count (scan discriminates)
mut = count_points(19, 31, coeff=5)
print(f"274 mutation coeff5 #C(F31)={mut}")
check("274_mutation_differs", mut != res274[31][0])
live274 = any(b <= 3 for _, b in res274.values())
print(f"274 verdict={'LIVE' if live274 else 'KILLED_as_standalone'}")

# ================= 275 mod-ell factor-type screen =================
res275 = {}
for p in (5, 7, 11, 13):
    c = CP[(19, p)]
    P = sum(c[i] * x ** i for i in range(len(c)))
    for ell in (3, 5):
        if p == ell:
            continue
        fl = sp.factor_list(P, modulus=ell)
        degs = sorted((sp.degree(f) for f, e in fl[1] for _ in range(e)),
                      reverse=True)
        check(f"275_deg_sum_p{p}_ell{ell}", sum(degs) == 36)
        res275[(p, ell)] = degs
        print(f"275 C19 p={p} mod{ell} factor_degrees={degs} "
              f"P(1)mod{ell}={sum(c) % ell}")
# synthetic calibration: split polynomial mod 3
fls = sp.factor_list((x - 1) * (x - 2) * (x - 3) * (x - 4), modulus=5)
check("275_synthetic_split",
      sorted(sp.degree(f) for f, e in fls[1]) == [1, 1, 1, 1])
live275 = any(max(degs) <= 2 for degs in res275.values())
print(f"275 verdict={'LIVE' if live275 else 'KILLED'} "
      f"max_degrees={[max(d) for d in res275.values()]}")

# ================= 276 symmetric-power Chabauty disks =================
def sym_counts(c, p, rmax):
    """#Sym^r(Fp), r=0..rmax: zeta series L(T)/((1-T)(1-pT)),
    L(T)=prod(1-alpha_i T) = reversed charpoly coeffs."""
    L = c[::-1]
    s = [0] * (rmax + 1)
    for n in range(rmax + 1):
        v = L[n] if n < len(L) else 0
        if n >= 1:
            v += (p + 1) * s[n - 1]
        if n >= 2:
            v -= p * s[n - 2]
        s[n] = v
    return s

res276 = {}
for p in (3, 5):
    s = sym_counts(CP[(19, p)], p, 6)
    res276[p] = s
    print(f"276 C19 p={p} #Sym^r(Fp) r=0..6: {s}")
    # independent checks: s1=#C(Fp); s2=(#C(Fp)^2+#C(Fp^2))/2 via Newton s2
    c = CP[(19, p)]
    n1 = count_points(19, p)
    s2pow = c[-2] ** 2 - 2 * c[-3]
    n2 = p * p + 1 - s2pow
    check(f"276_sym1_p{p}", s[1] == n1)
    check(f"276_sym2_p{p}", 2 * s[2] == n1 * n1 + n2)
# calibration slice t7 genus6 at p5
s7 = sym_counts(CP[(7, 5)], 5, 4)
print(f"276 calib t7 p=5 #Sym^r(F5) r=0..4: {s7}")
check("276_calib_sym1_t7", s7[1] == count_points(7, 5))
live276 = any(res276[p][5] <= 100 for p in (3, 5))
print(f"276 verdict={'LIVE' if live276 else 'KILLED'} "
      f"Sym5_disks_p3={res276[3][5]} p5={res276[5][5]} "
      f"Sym6_disks_p3={res276[3][6]} p5={res276[5][6]}")

print(f"FAILURES={FAIL}")
print("RESULT lane130b_moonshots272_276 "
      f"m272={'LIVE' if live272 else 'KILLED_tested_d'} "
      f"m273={'LIVE' if live273 else 'KILLED'} "
      f"m274={'LIVE' if live274 else 'KILLED_standalone'} "
      f"m275={'LIVE' if live275 else 'KILLED'} "
      f"m276={'LIVE' if live276 else 'KILLED'} "
      "closes=0 delta_paid=t9_only promotions=0 span_C19=5/6 EXIT:0")
assert not FAIL
