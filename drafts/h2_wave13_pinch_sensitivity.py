#!/usr/bin/env python3
"""Wave13 pinch sensitivity: hypothetical improvement of the p|N Inactive
loss coefficient c_N (sum_{p|N} gain*log p >= -c_N log N; currently c_N=2/3
from gain=min(0,-1+v_p(N)/3)) to 1/2 or 1/3.  Effect on C13/C19/C7
(t=13,19,7, branch B y%36=20, 3 not | y), q=7/4 vs q optimized.
Also pinch sensitivity of p|D Light coefficient c_D=1/2, p|X / three_X
constant (1/2)log3, Global overhead; finite-elimination size at the
resulting / target ranges (y<=353, log y<=10.8).  No Lean.

Model (audit_q174 sec.1, adapter sec.3/14, branch B):
  alpha=(4/3)^(-1/8), K=alpha*sqrt(q), S(q)=2(K-1)/(q-1), rad(q)=2K/(q-1)
  budget(q)=2log q+2(q/(q-1)log q-log(q-1))-4.83
  overhead(q)=1/2 log3+max(0,log3+budget(q))
  denom(t) = (S(q)-2/3)*t - (c_N+c_D) - rad(q)/(2t-1)
             [2/3 here is the ARCHIMEDEAN coefficient, t-multiplied;
              c_N=2/3 is a different 2/3, coefficient of L only.
              Baseline c_N+c_D=2/3+1/2=7/6.]
  C = overhead + (2/3)log4 + 1/1000 - 2S log2
      + c_N*(log3+1/3000)      [log N <= L+log3+1/3000]
      + three_cost             [default (1/2)log3, p=3|X]
      [c_D contributes no constant: log D <= L]
  denom>0  =>  L=log y <= C/denom,  y <= exp(C/denom).
"""
import math
from mpmath import mp, mpf, log, sqrt, exp, floor, ceil
import numpy as np

mp.dps = 50
alpha = (mpf(4) / 3) ** (mpf(-1) / 8)
LOG3 = log(3)


def consts(q, cN=mpf(2) / 3, cD=mpf(1) / 2, three=None, overhead_override=None,
           slope_shift=mpf(0), rad_override=None):
    K = alpha * sqrt(q)
    S = 2 * (K - 1) / (q - 1) + slope_shift
    rad = 2 * K / (q - 1) if rad_override is None else rad_override
    budget = 2 * log(q) + 2 * (q / (q - 1) * log(q) - log(q - 1)) - mpf("4.83")
    overhead = (LOG3 / 2 + max(mpf(0), LOG3 + budget)
                if overhead_override is None else overhead_override)
    if three is None:
        three = LOG3 / 2
    C = (overhead + mpf(2) / 3 * log(4) + mpf(1) / 1000 - 2 * S * log(2)
         + cN * (LOG3 + mpf(1) / 3000) + three)
    return dict(q=q, K=K, S=S, rad=rad, budget=budget, overhead=overhead,
                C=C, cN=cN, cD=cD, three=three)


def denom(c, t):
    return (c["S"] - mpf(2) / 3) * t - (c["cN"] + c["cD"]) - c["rad"] / (2 * t - 1)


def bound_str(c, t):
    d = denom(c, t)
    if d <= 0:
        return f"denom={float(d):+.6f}  NO bound (deficit {float(-d):.6f})"
    L = c["C"] / d
    return (f"denom={float(d):+.6f}  C={float(c['C']):.6f}  "
            f"Lmax={float(L):.4f}  ymax={float(exp(L)):.4g}")


def q_opt(t, **kw):
    """q>1 minimizing Lmax if some q gives denom>0, else maximizing denom.
    Coarse scan + golden refinement on the bracketing interval."""
    def obj(q):
        c = consts(q, **kw)
        d = denom(c, t)
        return c["C"] / d if d > 0 else None
    qs = [mpf("1.02") + i * mpf("0.002") for i in range(1490)]  # to 4.0
    vals = [(obj(q), q) for q in qs]
    good = [(v, q) for v, q in vals if v is not None]
    if good:
        v0, q0 = min(good)
        lo, hi = q0 - mpf("0.002"), q0 + mpf("0.002")
        for _ in range(80):  # ternary (locally convex near optimum)
            m1 = lo + (hi - lo) / 3
            m2 = hi - (hi - lo) / 3
            if obj(m1) < obj(m2):
                hi = m2
            else:
                lo = m1
        q = (lo + hi) / 2
        return q, consts(q, **kw)
    # no q bounds: maximize denom
    q0 = max(qs, key=lambda q: denom(consts(q, **kw), t))
    lo, hi = q0 - mpf("0.002"), q0 + mpf("0.002")
    for _ in range(80):
        m1 = lo + (hi - lo) / 3
        m2 = hi - (hi - lo) / 3
        if denom(consts(m1, **kw), t) > denom(consts(m2, **kw), t):
            hi = m2
        else:
            lo = m1
    q = (lo + hi) / 2
    return q, consts(q, **kw)


print("=" * 78)
print("1. BASELINE CHECK vs audit_q174 (q=7/4, cN=2/3, cD=1/2)")
c = consts(mpf(7) / 4)
print(f"   S={float(c['S']):.10f} surplus={float(c['S']-mpf(2)/3):.10f} "
      f"rad={float(c['rad']):.8f} overhead={float(c['overhead']):.8f} "
      f"C={float(c['C']):.8f}")
for t in (7, 13, 19):
    print(f"   t={t:2d}: {bound_str(c, t)}")
# adapter rounded constants variant
d19 = (mpf(73639) / 100000 - mpf(2) / 3) * 19 - mpf(7) / 6 - mpf(34032) / 10000 / 37
print(f"   rounded adapter t=19: denom={float(d19):.6f} "
      f"Lmax={float(mpf('2.35')/d19):.4f} ymax={float(exp(mpf('2.35')/d19)):.4g}")

print()
print("=" * 78)
print("2. p|N PINCH: cN = 2/3 (now), 1/2, 1/3, 1/4, 0 ;  q=7/4 exact, then q-opt")
for t in (13, 19, 7):
    print(f"--- t={t} ---")
    for cN in [mpf(2) / 3, mpf(1) / 2, mpf(1) / 3, mpf(1) / 4, mpf(0)]:
        c = consts(mpf(7) / 4, cN=cN)
        qo, co = q_opt(t, cN=cN)
        print(f"  cN={float(cN):.4f} q=7/4: {bound_str(c, t)}")
        print(f"           q-opt={float(qo):.4f}: {bound_str(co, t)}"
              f"  (S={float(co['S']):.6f} rad={float(co['rad']):.4f} "
              f"overhead={float(co['overhead']):.4f})")

print()
print("=" * 78)
print("3. THRESHOLDS: cN* needed (cD=1/2 fixed) for denom>0 / Lmax<=L*")
print("   denom = A - cN, A=(S-2/3)t-1/2-rad/(2t-1); "
      "C = Cbase + cN*(log3+1/3000)")
print("   cN*(L*) = (A - Cbase/L*) / (1 + (log3+1/3000)/L*)")
targets = [("denom>0 (any bound)", None), ("Lmax<=10.8 (y<=49020)", mpf("10.8")),
           ("Lmax<=8.2 (y<=3641)", mpf("8.2")),
           ("Lmax<=log2000=7.6009", log(2000)),
           ("Lmax<=log353=5.8665", log(353))]
for t in (13, 19, 7):
    print(f"--- t={t} ---")
    for label, Lstar in targets:
        def cN_star(q):
            cc = consts(q, cN=mpf(0))
            A = (cc["S"] - mpf(2) / 3) * t - mpf(1) / 2 - cc["rad"] / (2 * t - 1)
            if Lstar is None:
                return A
            return (A - cc["C"] / Lstar) / (1 + (LOG3 + mpf(1) / 3000) / Lstar)
        v74 = cN_star(mpf(7) / 4)
        # q maximizing cN* (easiest threshold)
        qs = [mpf("1.02") + i * mpf("0.002") for i in range(1490)]
        qbest = max(qs, key=cN_star)
        print(f"  {label:26s} cN* q=7/4: {float(v74):+.5f}   "
              f"best-q: {float(cN_star(qbest)):+.5f} at q~{float(qbest):.3f}"
              + ("   [cN*<0: impossible even cN=0]" if v74 < 0 else ""))

print()
print("=" * 78)
print("4. OTHER-CLASS PINCH SCENARIOS (q=7/4 exact; one change at a time + combos)")
scen = [
    ("baseline cN=2/3 cD=1/2", {}),
    ("cN 2/3->1/2", dict(cN=mpf(1) / 2)),
    ("cN 2/3->1/3", dict(cN=mpf(1) / 3)),
    ("cN ->0", dict(cN=mpf(0))),
    ("cD 1/2->1/3", dict(cD=mpf(1) / 3)),
    ("cD 1/2->1/4", dict(cD=mpf(1) / 4)),
    ("cD ->0", dict(cD=mpf(0))),
    ("three_X (1/2)log3 ->0", dict(three=mpf(0))),
    ("overhead ->(1/2)log3=0.549", dict(overhead_override=LOG3 / 2)),
    ("overhead ->0", dict(overhead_override=mpf(0))),
    ("three+overhead ->0,0", dict(three=mpf(0), overhead_override=mpf(0))),
    ("rad ->0 (c=d, illegal)", dict(rad_override=mpf(0))),
    ("slope S +0.01 (=arch -0.01)", dict(slope_shift=mpf("0.01"))),
    ("cN=1/3 + cD=1/3", dict(cN=mpf(1) / 3, cD=mpf(1) / 3)),
    ("cN=1/2 + cD=0", dict(cN=mpf(1) / 2, cD=mpf(0))),
    ("cN=1/3 + cD=0", dict(cN=mpf(1) / 3, cD=mpf(0))),
    ("cN=0 + cD=0", dict(cN=mpf(0), cD=mpf(0))),
    ("cN=1/3+cD=1/3+three0+ovh(1/2)log3",
     dict(cN=mpf(1) / 3, cD=mpf(1) / 3, three=mpf(0),
          overhead_override=LOG3 / 2)),
]
base = consts(mpf(7) / 4)
for t in (7, 13, 19):
    d0 = denom(base, t)
    print(f"--- t={t} (baseline denom {float(d0):+.6f}) ---")
    for label, kw in scen:
        c = consts(mpf(7) / 4, **kw)
        d = denom(c, t)
        print(f"  {label:38s} dDenom={float(d-d0):+.4f} dC={float(c['C']-base['C']):+.4f}  "
              f"{bound_str(c, t)}")

print()
print("=" * 78)
print("5. DERIVATIVE LEVERAGE (per unit coefficient; Lmax=C/denom)")
print("   dDenom/d(-cN)=dDenom/d(-cD)=1 ; dDenom/dS=dDenom/d(-arch)=t ;")
print("   dDenom/d(-rad)=1/(2t-1) ; three_X/overhead: dDenom=0, dC=1 per unit")
print("   cN also dC/d(-cN)=-(log3+1/3000)=-1.0989 ; cD dC=0")
for t, kw, where in [(19, {}, "t19 baseline"),
                     (13, dict(cN=mpf(0)), "t13 at cN=0 (first bounded point)"),
                     (7, dict(cN=mpf(0), cD=mpf(0)), "t7 at cN=cD=0")]:
    c = consts(mpf(7) / 4, **kw)
    d, C, L = denom(c, t), c["C"], c["C"] / denom(c, t)
    # dLmax per -0.01 of each coefficient (finite diff via formulas)
    def dL(ddenom, dC):
        return float((C + dC) / (d + ddenom) - L)
    print(f"--- {where}: denom={float(d):.4f} C={float(C):.4f} Lmax={float(L):.4f}")
    print(f"    per -0.01 cN:      dLmax={dL(mpf('0.01'), -mpf('0.01')*(LOG3+mpf(1)/3000)):+.4f}")
    print(f"    per -0.01 cD:      dLmax={dL(mpf('0.01'), mpf(0)):+.4f}")
    print(f"    per -0.01 three/ovh const: dLmax={dL(mpf(0), -mpf('0.01')):+.4f}")
    print(f"    per +0.01 S / -0.01 arch:  dLmax={dL(mpf('0.01')*t, -2*mpf('0.01')*log(2)):+.4f}"
          f"  (dDenom={0.01*t:.2f})")
    print(f"    per -0.1 rad:      dLmax={dL(mpf('0.1')/(2*t-1), mpf(0)):+.4f}")
    print(f"    max feasible dDenom: cN->0 +{float(c['cN']):.3f}, cD->0 +{float(c['cD']):.3f}, "
          f"three->0 dC={-float(c['three']):.3f}, overhead->0 dC={-float(c['overhead']):.3f}")

# overhead floor over q
qs = [mpf("1.01") + i * mpf("0.001") for i in range(3990)]
qb = min(qs, key=lambda q: consts(q)["budget"])
cb = consts(qb)
print(f"   budget(q) min ~{float(cb['budget']):.5f} at q~{float(qb):.3f}; "
      f"overhead min ~{float(cb['overhead']):.5f} (vs 1.12405 at 7/4); "
      f"S max scan:")
qS = max(qs, key=lambda q: consts(q)["S"])
print(f"   S(q) max ~{float(consts(qS)['S']):.6f} at q~{float(qS):.3f} "
      f"(surplus {float(consts(qS)['S']-mpf(2)/3):.6f})")

print()
print("=" * 78)
print("6. FINITE ELIMINATION SIZE at target / resulting ranges (y%36=20)")

def primes_upto(n):
    sieve = bytearray(b"\x01") * (n + 1)
    sieve[0:2] = b"\x00\x00"
    for i in range(2, int(n ** .5) + 1):
        if sieve[i]:
            sieve[i * i::i] = b"\x00" * len(sieve[i * i::i])
    return [i for i in range(n + 1) if sieve[i]]


def rho_table(t, pmax=5000):
    out = {}
    for p in primes_upto(pmax):
        if p in (2, 3):
            continue
        y = np.arange(p, dtype=np.int64)
        R = np.ones(p, dtype=np.int64)
        term = np.ones(p, dtype=np.int64)
        for _ in range(1, 2 * t):
            term = term * y % p
            R = (R + term) % p
        f = (4 * R - 3) % p
        qr = np.zeros(p, dtype=bool)
        qr[(np.arange(p, dtype=np.int64) ** 2) % p] = True
        good = int(qr[f].sum())
        out[p] = good / p
    out[9] = 4 / 9  # 3-adic component, period 9 in n (audit_finite sec.1)
    return out


effs = {}
for t in (7, 13, 19):
    tab = rho_table(t)
    eff = {p: -math.log2(r) / math.log2(p) for p, r in tab.items()}
    by_eff = sorted(tab, key=lambda p: -eff[p])
    # avg efficiency at balance log2M ~ 52 (audit_finite method), for scaling
    logM = bits = 0.0
    for p in by_eff:
        if logM + math.log2(p) > 52:
            break
        logM += math.log2(p)
        bits += -math.log2(tab[p])
    effs[t] = bits / logM
    print(f"   t={t}: greedy-by-efficiency avg eff (log2M~52) = {effs[t]:.3f}; "
          f"best components: " +
          " ".join(f"{p}:{tab[p]:.3f}" for p in by_eff[:6]))


def cand_count(ymax, ymin_excl=2000):
    ys = [y for y in range(20, int(ymax) + 1, 36) if y > ymin_excl]
    return len(ys)


for label, ymax in [("y<=353", 353), ("y<=exp(10.8)=49020", math.exp(10.8)),
                    ("t19 cN=1/2 ymax~9220", 9220), ("y<=3640 (branchB done)", 3640),
                    ("t19 baseline ymax=1.37e15", 1.37e15)]:
    n_all = int(ymax) // 36 + 1
    n_open = cand_count(ymax) if ymax < 1e7 else int(ymax / 36)
    print(f"   {label:28s} candidates y%36=20 total~{n_all:.4g}  "
          f"in (2000,ymax]~{n_open:.4g}  bits={math.log2(max(n_open,1)):.2f}")
    for t in (7, 13, 19):
        # balance-point classes ~ N^(1-eff); direct enumeration = N arms
        bal = max(n_open, 1) ** (1 - effs[t])
        print(f"        t={t:2d}: direct arms~{n_open:.4g}, "
              f"CRT balance classes ~N^(1-{effs[t]:.3f}) = {bal:.4g}")

# exact check + sieve survivors on the logy<=10.8 range
print("   exact check (integer sqrt of f_t(y)=4R_{2t}(y)-3), y%36=20:")
for t in (7, 13, 19):
    for ymax in (353, int(math.exp(10.8))):
        ys = list(range(20, ymax + 1, 36))
        sols = []
        for y in ys:
            f = 4 * (y ** (2 * t) - 1) // (y - 1) - 3 if y > 1 else 4 * 2 * t - 3
            x = math.isqrt(f)
            if x * x == f:
                sols.append(y)
        print(f"     t={t:2d} y<={ymax:6d}: {len(ys)} candidates, "
              f"exact solutions y={sols}")
    # sieve survivors in (2000, exp(10.8)] under QR mod p, primes in order
    ys = np.array([y for y in range(20, int(math.exp(10.8)) + 1, 36)
                   if y > 2000], dtype=np.int64)
    alive = np.ones(len(ys), dtype=bool)
    tab = rho_table(t, 500)
    bits = 0.0
    line = []
    for i, p in enumerate(sorted(k for k in tab if k != 9)):
        yy = ys % p
        R = np.ones(len(ys), dtype=np.int64)
        term = np.ones(len(ys), dtype=np.int64)
        for _ in range(1, 2 * t):
            term = term * yy % p
            R = (R + term) % p
        f = (4 * R - 3) % p
        qr = np.zeros(p, dtype=bool)
        qr[(np.arange(p, dtype=np.int64) ** 2) % p] = True
        alive &= qr[f]
        bits += -math.log2(tab[p])
        if i + 1 in (5, 10, 15, 20, 30):
            line.append(f"{i+1}p:{int(alive.sum())}alive"
                        f"(E={len(ys)*2**-bits:.1f})")
        if p > 200:
            break
    print(f"     t={t:2d} sieve (2000,49020] {len(ys)} cand: " + " ".join(line))
