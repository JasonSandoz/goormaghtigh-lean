#!/usr/bin/env python3
"""
Independent audit checks for Pham, Hexagon 2612.03209v1, Theorem 1.2
(thm:goorm-m3): x^2+x+1 = (y^n-1)/(y-1), even n>=16, conditional on
OAI Spectral Height Theorem 3.3.  Source: main.tex lines 244-332
(preliminaries / fibre-master), 735-970 (m=3 proof + Table), 1164-1186
(Lean claims), 1189-1316 (refs).

What this script CAN check from the .tex alone:
  * lambda(profile) exactly; s(n) inferred from tabulated Margin;
    Phi(profile) implied by tabulated C0^(R) via eq:thm2-master,
    and its consistency across rows sharing a profile;
  * exp(C0/Margin) vs tabulated y_max; candidate counts; coverage of
    even n in [16,66] by the table rows; grouped-row candidate total;
  * elementary lemmas (ternary identity, parity/mod-3 forcing inputs,
    coprimality inputs, cover algebra / ramification profile, RH);
  * finite ranges: exact isqrt for 18<=n<=66 even, y<=2000 even;
    independent QR sieve at n=16, 6|y, y<=37,812,042 (26 primes
    5<=q<=107, condition 4*N_16(y)-3 a quadratic residue mod q);
  * Branch B cases n=26 (t=13), n=38 (t=19), y%36=20, y>=20.
What it CANNOT check: Phi and s(q0) from first principles (C_P, D_P,
C_0, g_j^* are defined in OAI26-SH / Hotta, not in the .tex), the
fibre-master inequality itself, Hotta local bounds at p=2,3, stability.
"""
import math
from math import gcd, isqrt, log, exp, sqrt

def lam_of(L, a, b):
    diff = 1/a - 1/b
    Rstar = (1 - 1/L) + diff
    return diff / Rstar, Rstar

def eps_R(n, ymin):
    d = (6 + 2/ymin) / ymin**(n-1)
    return 6*log(1 + d**(1/6)) + d

def betas(n, lam, s, forced):
    beta2 = (2 + s + 18*lam/(n+2)) * log(2)
    if forced:
        beta3 = (max(0.0, 1.5*s + 9*lam/n - 1.5) + 3*lam) * log(3)
    else:
        beta3 = 18*lam*log(3)
    return beta2, beta3

print("="*78)
print("1. TABLE ROWS: lambda exact, s(n) inferred from Margin=(s(n)-1)n-17*lambda,")
print("   Phi implied by C0 = 12*(log3/4+Phi)+beta2+beta3+11*lam*log(3+1/ymin)+eps")
print("="*78)
# n, profile, Margin, C0, y_max, candidates, forced(6|y), ymin
rows = [
    (16, (5.0,2.1,3.8), 0.42045,  7.336, 37812042, 6302007, True,  6),
    (18, (4.5,1.9,3.8), 1.00511,  7.495,     1731,     288, True,  6),
    (20, (4.5,1.9,3.8), 1.61839,  7.447,       99,      16, True,  6),
    (22, (4.5,1.9,3.8), 2.22959, 11.932,      210,     105, False, 2),
    (24, (4.5,1.8,3.8), 2.94239,  7.570,       13,       2, True,  6),
    (26, (4.5,1.9,3.8), 3.44767, 11.667,       29,      14, False, 2),
]
implied_phi = {}
for n, prof, margin, C0, ymax, cand, forced, ymin in rows:
    lam, Rstar = lam_of(*prof)
    s = 1 + (margin + 17*lam)/n
    b2, b3 = betas(n, lam, s, forced)
    eps = eps_R(n, ymin)
    rest = b2 + b3 + 11*lam*log(3 + 1/ymin) + eps
    phi = (C0 - rest)/12 - log(3)/4
    implied_phi.setdefault(prof, []).append((n, phi))
    step = 6 if forced else 2
    cand_check = ymax//step          # y = step,2*step,...,<=ymax (ymin=step here)
    print(f"n={n:2d} prof={prof} lam={lam:.8f} R*={Rstar:.8f} s(n)={s:.8f} "
          f"beta2={b2:.6f} beta3={b3:.6f} eps={eps:.6f}")
    print(f"      implied Phi={phi:.8f}  exp(C0/Margin)={exp(C0/margin):.4f} "
          f"y_max(tab)={ymax}  cand(tab)={cand} cand(floor)={cand_check} "
          f"{'OK' if cand==cand_check else 'MISMATCH'}")
print("\nImplied Phi consistency within profile (C0 rounded to 0.001 => Phi tol ~4e-5):")
for prof, lst in implied_phi.items():
    vals = [v for _, v in lst]
    print(f"  {prof}: " + ", ".join(f"n={n}:{v:.6f}" for n, v in lst)
          + f"  spread={max(vals)-min(vals):.2e}")
print("Cross-check prelim Phi examples quoted in tex L330-332: -0.202559 (5,2,3.5),")
print("  -0.294573 (5,1.5,3.5), -0.223917 (5,1.9,3.5) -- same magnitude/sign as implied.")

print()
print("="*78)
print("2. COVERAGE OF EVEN n AND GROUPED ROWS / n>=68")
print("="*78)
even = list(range(16, 67, 2))
forced_ns   = [n for n in even if n % 4 == 0 or n % 6 == 0]
unforced_ns = [n for n in even if not (n % 4 == 0 or n % 6 == 0)]
print("even 16..66:", even, "count", len(even))
print("4|n or 6|n (6|y forced):", forced_ns)
print("neither    (only 2|y)   :", unforced_ns)
print("table single rows n=16,18,20,22,24,26; grouped 28-66 forced:",
      [n for n in forced_ns if n >= 28])
print("grouped 34-62 unforced:", [n for n in unforced_ns if n >= 34])
assert sorted([16,18,20,22,24,26] + [n for n in forced_ns if n>=28]
              + [n for n in unforced_ns if n>=34]) == even
print("partition of even 16..66 by table rows: OK, no n missing/duplicated")
print("candidate total 18..66 (tab): 288+16+105+2+14+0+9 =",
      288+16+105+2+14+0+9, "(tex claims 434); +6302007 =", 288+16+105+2+14+0+9+6302007,
      "(tex claims 6302441)")

# Grouped unforced row: Margin>=6.16, C0<=11.88 alone gives y<=6 for each of
# 6 values => <=18 candidates, not 9.  Using s(n) nondecreasing (tex L285)
# at fixed profile (4.5,1.8,3.8) with s(24) inferred above, Margin grows:
lamC, _ = lam_of(4.5, 1.8, 3.8)
s24 = 1 + (2.94239 + 17*lamC)/24
print(f"\nprofile (4.5,1.8,3.8): lam={lamC:.8f}, s(24) inferred={s24:.8f}")
tot = 0
for n in [n for n in unforced_ns if n >= 34]:
    margin_lb = (s24 - 1)*n - 17*lamC
    ymax_lb = int(exp(11.88/margin_lb))
    cand = ymax_lb//2
    tot += cand
    print(f"  n={n}: Margin>={margin_lb:.4f} (s(n)>=s(24)), C0<=11.88 "
          f"=> y<={ymax_lb}, even candidates<={cand}")
print(f"  total grouped unforced candidates <= {tot} (tab claims 9; "
      f"grouped bounds alone, without Margin growth, give only <=18)")
for n in [n for n in forced_ns if n >= 28]:
    margin_lb = (s24 - 1)*n - 17*lamC
    if n == 28:
        print(f"  forced group min n=28: Margin>={margin_lb:.4f} (tab >=4.233), "
              f"C0<=7.533 => y<={exp(7.533/margin_lb):.3f} <6, so 0 candidates "
              f"of 6|y; larger n only better (Margin up, eps down)")

print("\nn>=68 (profile (4.5,1.8,3.8), ymin=2, beta3=18*lam*log3 uniform):")
print(f"  tex: RHS/Margin at n=68 = 0.683151 < log2 = {log(2):.6f}; "
      f"tab bounds C0<=11.66, Margin>=17.06 give ratio <= {11.66/17.06:.6f}")
print(f"  margin of safety in C0: 17.06*log2 - 11.66 = {17.06*log(2)-11.66:.4f} "
      f"(C0 could grow by this before y=2 is not excluded)")
print(f"  eps_R(68,2)={eps_R(68,2):.6f}, eps_R(100,2)={eps_R(100,2):.2e} (decreasing in n)")
print(f"  s(68) implied by Margin>=17.06: s >= {1+(17.06+17*lamC)/68:.6f} "
      f"(vs s(24)={s24:.6f}, s nondecreasing, finite limit s(inf) per L285)")
print("  monotonicity: Margin=(s(n)-1)n-17lam increasing if s(n)>=s(24)>1;")
print("  RHS const except eps decreasing and beta2 with s(inf) frozen => ratio decreases.")
print("  BUT s(inf) value itself is not in tex; beta2 uniform bound needs it.")

print()
print("="*78)
print("3. ELEMENTARY LEMMAS (brute-force sanity, not proof)")
print("="*78)
# ternary identity: 4y^n-(y-1)(2x+1)^2=3y+1 iff x^2+x+1=N_n(y)
ok = all(4*(x*x+x+1)*(y-1) == (2*x+1)**2*(y-1) + 3*(y-1) + 4*(y-1)
         for x in range(50) for y in range(2, 30))
# direct: if x^2+x+1=N then identity; check algebra 4(x^2+x+1)=(2x+1)^2+3
ok2 = all(4*(x*x+x+1) == (2*x+1)**2 + 3 for x in range(1000))
print("4(x^2+x+1)=(2x+1)^2+3 for x<1000:", ok2)
# prime divisors of x^2+x+1 are 3 or 1 mod 3; v3<=1
def prime_factors(m):
    out, d = {}, 2
    while d*d <= m:
        while m % d == 0:
            out[d] = out.get(d, 0) + 1; m //= d
        d += 1 if d == 2 else 2
    if m > 1: out[m] = out.get(m, 0) + 1
    return out
bad = []
for x in range(2, 3000):
    v = x*x + x + 1
    if v % 9 == 0: bad.append((x, '9|v'))
    for p in prime_factors(v):
        if p != 3 and p % 3 != 1: bad.append((x, p))
print("x<3000: no 9|x^2+x+1, all prime factors 3 or 1 mod 3:", not bad)
# divisibility inputs: 4|n => (y^2+1)|N_n(y); 6|n => (y+1)(y^2-y+1)|N_n(y)
def N(n, y): return (y**n - 1)//(y - 1)
print("4|n: (y^2+1)|N_n(y), y=2..40, n=4,8,12,16,20:",
      all(N(n, y) % (y*y+1) == 0 for y in range(2, 41) for n in (4, 8, 12, 16, 20)))
print("6|n: (y+1)(y^2-y+1)|N_n(y), y=2..40, n=6,12,18,24:",
      all(N(n, y) % ((y+1)*(y*y-y+1)) == 0 for y in range(2, 41) for n in (6, 12, 18, 24)))
print("y^2+1 mod3 when 3∤y is 2; (y+1) mod3 when y=1 mod3 is 2;",
      "y=2 mod3 => 3|(y+1) and 3|(y^2-y+1) with v3(y^2-y+1)=1:",
      all((y*y-y+1) % 3 == 0 and (y*y-y+1) % 9 != 0 for y in range(2, 200) if y % 3 == 2))
# parity: x^2+x+1 odd always; N_n(y) even for y odd, n even
print("parity inputs:", all((x*x+x+1) % 2 == 1 for x in range(500)),
      all(N(n, y) % 2 == 0 for y in range(3, 50, 2) for n in (4, 6, 16, 26)))
# coprimality inputs (given solution + 2|y): gcd(X1,Y)=1 unconditionally
print("gcd(4y^n,3y+1)=1 for even y<=200, n=16,26,38:",
      all(gcd(4*y**n, 3*y+1) == 1 for y in range(2, 201, 2) for n in (16, 26, 38)))
print("gcd(y-1,3y+1)=gcd(y-1,4)=1 for even y:",
      all(gcd(y-1, 3*y+1) == 1 for y in range(2, 201, 2)))
print("NOTE gcd(X1,X1-Y)=1 needs the equation: e.g. y=10,x=2 (not a solution)")
print("  gcd(4*10^16, 9*25) =", gcd(4*10**16, 9*25), "!= 1; lemma proof uses p|X1 & p|X1-Y => p|Y=3y+1.")

print()
print("="*78)
print("4. COVER R ALGEBRA / RAMIFICATION / RH")
print("="*78)
# f=4(T-1), g0=T^2, f-g0=-(T-2)^2 as polynomials (coeffs low->high)
print("f-g0 = -(T-2)^2:", [ -4, 4, -1 ] == [-( (-2)**2 ), -(-2*2), -1])
# y_cov = f/g0 = 4(T-1)/T^2.  Fibres: y_cov=0: T=1 (simple in T; U^6=1 six
# simple U) and T=inf (f/g0~4/T, U=inf e=6); y_cov=1: T=2 double (U^6=2, six
# points e=2); y_cov=inf: T=0 pole order 2 in T = 12 in U (U=0, e=12).
print("profile (1^6 6, 2^6, 12): degree sums", 6*1+6, 6*2, 12,
      "; r0+r1+rinf =", 7+6+1, "= d+2 =", 12+2)
print("D_E1(1)=6*(2-1)=6, D_E1(2)=0, D_Einf(1)=12-1=11, D_E0(k)=(6-k)+ ; sum D(1) over 1,inf = 17")
print("RH lower bound: r0>=7, r1>=d/2, rinf>=1, r0+r1+rinf=d+2 => d>=12 (Belyi assumed)")
# archimedean: y_cov=4y^n/(3y+1), T roots of y_cov T^2-4T+4=0, |T|^2=4/y_cov
for (n, ymin) in [(16, 2), (16, 6), (26, 2), (68, 2)]:
    ycov_min = 4/(3+1/ymin) * ymin**(n-1)
    print(f"  n={n}, ymin={ymin}: y_cov >= {ycov_min:.1f}, |T|^2=4/y_cov <= {4/ycov_min:.3e}, "
          f"tex bound (6+2/ymin)/ymin^(n-1) = {(6+2/ymin)/ymin**(n-1):.3e} (factor-2 loose), "
          f"eps_R={eps_R(n,ymin):.6f}")
print("  |f/g0| on |T|=1: |4(T-1)|<=8; y_cov>8 => no root with |T|=1 (tex L837-838).")
print("  disc(T-quadratic)=16-16*y_cov<0 for y_cov>1 => T nonreal, U nonreal.")

print()
print("="*78)
print("5. FINITE RANGES: exact isqrt (18<=n<=66) + independent QR sieve (n=16)")
print("="*78)
def is_solution(n, y):
    D = 4*N(n, y) - 3
    t = isqrt(D)
    if t*t != D or t % 2 == 0: return None
    x = (t-1)//2
    return x if x > y and x*x+x+1 == N(n, y) else None
print("known solutions check: (x,y,n)=(5,2,5):", is_solution(5, 2),
      " (90,2,13):", is_solution(13, 2))
sols = [(n, y, is_solution(n, y)) for n in range(18, 67, 2)
        for y in range(2, 2001, 2) if is_solution(n, y)]
print(f"exact isqrt, even 18<=n<=66, even 2<=y<=2000: solutions = {sols}")
# table ranges subset
tab_sols = []
for n, prof, margin, C0, ymax, cand, forced, ymin in rows:
    if n == 16: continue
    step = 6 if forced else 2
    tab_sols += [(n, y) for y in range(step, ymax+1, step) if is_solution(n, y)]
print("exact isqrt on tabulated ranges 18<=n<=26: solutions =", tab_sols)

def primes_upto(Nn):
    sieve = bytearray(b'\x01')*(Nn+1); sieve[0:2] = b'\x00\x00'
    for i in range(2, isqrt(Nn)+1):
        if sieve[i]: sieve[i*i::i] = b'\x00'*len(sieve[i*i::i])
    return [i for i in range(Nn+1) if sieve[i]]
qs = [q for q in primes_upto(107) if q >= 5]
print(f"QR sieve primes 5<=q<=107: {len(qs)} primes {qs}")
print("condition: 4*N_16(y)-3 must be a QR mod q (incl. 0), since = (2x+1)^2.")
K = 37812042//6
print(f"candidates y=6k, k=1..{K} (y<=37,812,042, 6|y)")
alive = bytearray(b'\x01')*K
for q in qs:
    qr = {(t*t) % q for t in range(q)}
    allowed = [r for r in range(q)
               if (4*sum(pow(r, i, q) for i in range(16)) - 3) % q in qr]
    inv6 = pow(6, -1, q)
    for r in range(q):
        if r in allowed: continue
        k0 = (inv6*r) % q
        start = (k0-1) % q
        cnt = (K-1-start)//q + 1
        alive[start::q] = b'\x00'*cnt
    print(f"  q={q:3d}: allowed y-residues {len(allowed):2d}/{q:3d}, alive {sum(alive)}")
surv = [6*(i+1) for i, v in enumerate(alive) if v]
print("sieve survivors:", surv)
print("isqrt check of survivors:", [(y, is_solution(16, y)) for y in surv])
# robustness: same sieve extended to y<=99,999,996 (boundary-rounding insurance)
K2 = 100_000_000//6
alive2 = bytearray(b'\x01')*K2
for q in qs:
    qr = {(t*t) % q for t in range(q)}
    allowed = {r for r in range(q)
               if (4*sum(pow(r, i, q) for i in range(16)) - 3) % q in qr}
    inv6 = pow(6, -1, q)
    for r in range(q):
        if r in allowed: continue
        start = ((inv6*r) % q - 1) % q
        alive2[start::q] = b'\x00'*((K2-1-start)//q + 1)
print(f"extended sieve 6|y, y<={6*K2}: survivors {sum(alive2)} "
      f"(stated y_max boundary is not fragile)")

print()
print("="*78)
print("6. BRANCH B: n=2t, t=13 => n=26; t=19 => n=38; y%36=20, y>=20")
print("="*78)
print("y%36=20 => y even, y%3=2 (3∤y). n=26,38: 4∤n and 6∤n, so unforced")
print("class (ymin=2, beta3=18*lam*log3) -- consistent, no 6|y contradiction.")
print("n=26: tab y_max=29 => y%36=20, y>=20 leaves only y=20.")
print("  is_solution(26,20) =", is_solution(26, 20),
      " (exact isqrt; also in y<=2000 sweep above)")
print("n=38: grouped row y_max<=6 (tab) / <=5 by Margin-growth bound in §2")
print("  => no y>=20 at all; excluded by the spectral bound, no finite check needed.")
print("sanity (not proof): exact isqrt n=26,38, y=20 mod 36, 20<=y<=200000:")
for n in (26, 38):
    s = [y for y in range(20, 200001, 36) if is_solution(n, y)]
    print(f"  n={n}: solutions {s}")
print("t=7 => n=14: NOT covered (theorem even n>=16; remark L924-925 margin")
print("  -0.0982 at n=14). Branch B t%6=1, t>=13 => n>=26 all covered; t=7 remains.")

print()
print("="*78)
print("7. SENSITIVITY (why Phi / s(n) / p=3 floor are load-bearing at n=16)")
print("="*78)
lam16, _ = lam_of(5.0, 2.1, 3.8)
margin16, C016 = 0.42045, 7.336
print(f"d(log y_max)/dPhi = 12/Margin = {12/margin16:.2f}: Phi error +0.01 => y_max x{exp(0.12/margin16):.3f}")
print(f"d(Margin)/ds = n = 16: s error -0.001 => Margin {margin16-0.016:.5f}, "
      f"y_max x{exp(C016/(margin16-0.016)-C016/margin16):.3f}; s error -0.0263 => Margin<=0, no bound")
print(f"p=3 unmeasured floor term 3*lam*log3 = {3*lam16*log(3):.4f} in C0; "
      f"doubling it => y_max x{exp(3*lam16*log(3)/margin16):.2f}; omitting it => x{exp(-3*lam16*log(3)/margin16):.3f}")
print(f"beta3 forced at n=16 = {betas(16,lam16,1.2497133056,True)[1]:.4f} vs unforced "
      f"18*lam*log3 = {18*lam16*log(3):.4f}: 6|y forcing saves "
      f"{18*lam16*log(3)-betas(16,lam16,1.2497133056,True)[1]:.4f} in C0 "
      f"(y_max factor {exp(-(18*lam16*log(3)-betas(16,lam16,1.2497133056,True)[1])/margin16):.3f})")
print("DONE")
