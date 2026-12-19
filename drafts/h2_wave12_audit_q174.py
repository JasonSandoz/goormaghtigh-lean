#!/usr/bin/env python3
"""
Audit: C19 (t=19, y % 36 = 20) claim y in [2000, 1.4e17) via spectral q=1.74,
(c,d)=(m,m-1).  Recompute adapter constants at q=1.74 vs q=7/4 exactly
(mpmath, 50 dps), following h2_spectral_tail_audit.md sec.2-3 and
h2_spectral_adapter.lean sec.3/12/14, with upstream definitions
  score(q,sigma,c,d) = 2*(exp(-sigma/2)*sqrt(q)*sqrt(d*(2c-d)) - c)/(q-1),
    sigma = weightLog hex true = log(4/3)/4, alpha = exp(-sigma/2)=(4/3)^(-1/8)
  budget(q) = 2 log q + 2*(q/(q-1) log q - log(q-1)) - 4.83
  overhead(q) = (1/2) log 3 + max(0, log 3 + budget(q))     (|R|=2, n=3)

Active class p|y, p != 3 (here 3 not | y since y%36=20):
  m = mActive = t*v_p(y) (+2 if p=2), depth = m, c=m, d=m-1, vf=0,
  gain = score(q,sigma,m,m-1) = 2/(q-1) * (K*sqrt(m^2-1) - m), K=alpha*sqrt(q)
       >= S(q)*m - rad(q)/(2m-1),
  S(q) = 2(K-1)/(q-1),  rad(q) = 2K/(q-1).
Summing over p|y (sum v_p log p = log y =: L; loss <= rad/(2t-1) per unit L;
p=2 extra +2*S*log 2), N-cost -(2/3)log N, D-cost -(1/2)log D,
p=3 off-class -(1/2)log 3, arch (2/3)tL + (2/3)log4 + 1/1000, Global overhead:
  (S - 2/3)*t*L <= (7/6 + rad/(2t-1))*L + C(q),
  C(q) = overhead(q) + (2/3)log4 + 1/1000 - 2*S(q)*log2
         + (2/3)log3 + (2/3)/3000 + (1/2)log3
       [log N <= L + log 3 + 1/3000 for y>=2000 (adapter primeSum_lower);
        log D <= L; the (2/3)/3000 and 1/1000 are the adapter epsilons].
For fixed t with denom(t,q) := (S-2/3)*t - 7/6 - rad/(2t-1) > 0:
  L <= C(q)/denom(t,q),  y <= exp(C/denom).
"""
from mpmath import mp, mpf, log, sqrt, exp, floor, ceil, findroot

mp.dps = 50

alpha = (mpf(4) / 3) ** (mpf(-1) / 8)
sigma = log(mpf(4) / 3) / 4
assert abs(exp(-sigma / 2) - alpha) < mpf(10) ** -45


def consts(q):
    K = alpha * sqrt(q)
    S = 2 * (K - 1) / (q - 1)
    rad = 2 * K / (q - 1)
    budget = 2 * log(q) + 2 * (q / (q - 1) * log(q) - log(q - 1)) - mpf("4.83")
    overhead = log(3) / 2 + max(mpf(0), log(3) + budget)
    C = (overhead + mpf(2) / 3 * log(4) + mpf(1) / 1000
         - 2 * S * log(2) + mpf(7) / 6 * log(3) + mpf(2) / 9000)
    return dict(q=q, K=K, S=S, surplus=S - mpf(2) / 3, rad=rad,
                budget=budget, overhead=overhead, C=C)


def denom(c, t):
    return c["surplus"] * t - mpf(7) / 6 - c["rad"] / (2 * t - 1)


def score(q, cc, d):
    return 2 * (alpha * sqrt(q) * sqrt(d * (2 * cc - d)) - cc) / (q - 1)


def fmt(x, n=12):
    return mp.nstr(x, n, strip_zeros=False)


print("alpha = (4/3)^(-1/8) =", fmt(alpha, 15))
print()
rows = {}
for name, q in [("q=1.74", mpf(174) / 100), ("q=7/4", mpf(7) / 4)]:
    c = consts(q)
    rows[name] = c
    print(f"--- {name} ---")
    for k in ["K", "S", "surplus", "rad", "budget", "overhead", "C"]:
        print(f"  {k:9s} = {fmt(c[k], 15)}")
    # components of C
    print(f"  C parts: overhead={fmt(c['overhead'],10)} "
          f"(2/3)log4={fmt(mpf(2)/3*log(4),10)} "
          f"-2Slog2={fmt(-2*c['S']*log(2),10)} "
          f"(7/6)log3={fmt(mpf(7)/6*log(3),10)} eps={fmt(mpf(1)/1000+mpf(2)/9000,6)}")
    print()

print("--- fixed-t y bounds: Lmax=C/denom, ymax=exp(Lmax) (denom>0 only) ---")
for t in [18, 19, 20, 21, 22, 23]:
    line = f"t={t:2d}: "
    for name, c in rows.items():
        d = denom(c, t)
        if d > 0:
            L = c["C"] / d
            line += f"[{name}] denom={fmt(d,10)} Lmax={fmt(L,10)} ymax={fmt(exp(L),8)}  "
        else:
            line += f"[{name}] denom={fmt(d,10)} <=0: NO finite y bound  "
    print(line)
print()

print("--- t bound as function of L=log y (real root of denom(t)=C/L; "
      "integer t must be <= floor, f increasing in t) ---")
for L in [log(2000), mpf("8.2"), mpf(10), mpf(20), mpf(30),
          log(mpf("1.4e17")), mpf(40)]:
    line = f"L={fmt(L,9)} (y={fmt(exp(L),6)}): "
    for name, c in rows.items():
        f = lambda t: c["surplus"] * t - mpf(7) / 6 - c["rad"] / (2 * t - 1) - c["C"] / L
        # bracket scan
        lo, hi = mpf(6), mpf(200)
        root = findroot(f, (lo, hi), solver="bisect")
        line += f"[{name}] t<={fmt(root,9)} (int {int(floor(root))})  "
    print(line)
print()

claim = mpf("1.4e17")
print(f"--- claimed bound 1.4e17: log = {fmt(log(claim),12)} ---")
for name, c in rows.items():
    d = denom(c, 19)
    Lmax = c["C"] / d
    print(f"[{name}] t=19: Lmax={fmt(Lmax,12)} ymax={fmt(exp(Lmax),10)} "
          f"claim/ymax={fmt(claim/exp(Lmax),8)} "
          f"margin denom*log(claim)-C={fmt(d*log(claim)-c['C'],10)} "
          f"C needed for claim sharp={fmt(d*log(claim),10)} "
          f"denom needed={fmt(c['C']/log(claim),10)}")
print()

print("--- variants at t=19 (what would have to change to get ~1.4e17?) ---")
c174, c175 = rows["q=1.74"], rows["q=7/4"]


def variant(label, S, rad, C):
    d = (S - mpf(2) / 3) * 19 - mpf(7) / 6 - rad / 37
    if d <= 0:
        print(f"  {label:58s} denom={fmt(d,9)} <=0 no bound")
    else:
        print(f"  {label:58s} denom={fmt(d,9)} Lmax={fmt(C/d,9)} ymax={fmt(exp(C/d),7)}")


variant("exact q=1.74", c174["S"], c174["rad"], c174["C"])
variant("exact q=7/4", c175["S"], c175["rad"], c175["C"])
variant("adapter rounded q=7/4 (slopeLB,radLossUB,constUB=2.35)",
        mpf(73639) / 100000, mpf(34032) / 10000, mpf(235) / 100)
variant("q=1.74 exact S/rad but constUB=2.35 retained",
        c174["S"], c174["rad"], mpf(235) / 100)
variant("q=1.74 S/rad, overhead frozen at q=7/4 (budget not updated)",
        c174["S"], c174["rad"], c174["C"] - c174["overhead"] + c175["overhead"])
variant("q=1.74, rad loss dropped (as if c=d=m, NOT allowed: d<=depth-1)",
        c174["S"], mpf(0), c174["C"])
variant("q=1.74, p=2 extra +2Slog2 dropped (m=t*v2, no +2)",
        c174["S"], c174["rad"], c174["C"] + 2 * c174["S"] * log(2))
variant("q=1.74, both p=3 costs added (active loss + off-class; wrong branch)",
        c174["S"], c174["rad"],
        c174["C"] + (mpf(3) / 2 * c174["S"] - 1) * log(3))
variant("q=1.74, arch log4 instead of (2/3)log4",
        c174["S"], c174["rad"], c174["C"] + log(4) / 3)
# plausible Lean-style roundings at q=1.74
slope_lb = floor(c174["S"] * 100000) / 100000
rad_ub = ceil(c174["rad"] * 10000) / 10000
over_ub = ceil(c174["overhead"] * 100) / 100
Cmin = (over_ub + mpf(2) / 3 * log(4) + mpf(1) / 1000
        - 2 * slope_lb * log(2) + mpf(7) / 6 * log(3) + mpf(2) / 9000)
const_ub = ceil(Cmin * 100) / 100
print(f"  proposed q=1.74 roundings: slopeLB={fmt(slope_lb,8)} "
      f"radLossUB={fmt(rad_ub,8)} overhead<={fmt(over_ub,6)} "
      f"Cmin={fmt(Cmin,10)} constUB={fmt(const_ub,6)}")
variant("q=1.74 Lean-style rounded (above)", slope_lb, rad_ub, const_ub)
print()

print("--- score(c,c-1) vs S*c - rad/(2c-1) at q=1.74; c=d comparison ---")
for cc in [19, 38, 40, 76]:
    sc = score(c174["q"], cc, cc - 1)
    lb = c174["S"] * cc - c174["rad"] / (2 * cc - 1)
    print(f"  c={cc:3d}: score(m,m-1)={fmt(sc,12)} lower={fmt(lb,12)} "
          f"gap={fmt(sc-lb,6)} score(m,m)={fmt(score(c174['q'],cc,cc),12)} "
          f"(=S*m={fmt(c174['S']*cc,12)})")
print()

print("--- optimising q for t=19 (minimise Lmax(q)=C(q)/denom(19,q)) ---")
best = None
q = mpf("1.05")
while q < mpf("3.0"):
    c = consts(q)
    d = denom(c, 19)
    if d > 0:
        L = c["C"] / d
        if best is None or L < best[1]:
            best = (q, L)
    q += mpf("0.0005")
print(f"  scan optimum q~{fmt(best[0],6)} Lmax~{fmt(best[1],10)} "
      f"ymax~{fmt(exp(best[1]),8)}")
for qq in [mpf("1.6"), mpf("1.65"), mpf("1.7"), mpf("1.74"), mpf(7) / 4,
           mpf("1.8"), mpf("1.9"), mpf(2)]:
    c = consts(qq)
    d = denom(c, 19)
    print(f"  q={fmt(qq,6)}: S={fmt(c['S'],10)} rad={fmt(c['rad'],9)} "
          f"budget={fmt(c['budget'],9)} overhead={fmt(c['overhead'],9)} "
          f"C={fmt(c['C'],9)} denom19={fmt(d,9)} "
          + (f"Lmax={fmt(c['C']/d,9)} ymax={fmt(exp(c['C']/d),7)}" if d > 0
             else "no bound"))
# slope-only optimum
bestS = max(((consts(mpf("1.05") + i * mpf("0.0005"))["S"],
              mpf("1.05") + i * mpf("0.0005")) for i in range(3900)))
print(f"  slope S(q) max ~{fmt(bestS[0],10)} at q~{fmt(bestS[1],6)}")
print()

print("--- branch arithmetic y%36=20 ---")
for y in [20, 56, 92, 2000, 2036]:
    print(f"  y={y}: y%36={y%36} y%12={y%12} 4|y={y%4==0} 3|y={y%3==0} "
          f"v2>={2 if y%4==0 else 0} (y/4={y//4})")
print("  y%36=20 => y%12=8, 4|y, 3 not | y, v2(y)>=2; "
      "p=3 is off-class (-1/2 log3), never Active.")
