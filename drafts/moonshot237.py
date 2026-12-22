#!/usr/bin/env python3
"""Moonshot237: new test-function families / zero-sum (automorphic) input
for BDDF delta_class at t17/t18/C19.  delta_paid=0, closes=0.

Baseline (banked, swarm116/129): plateau f (A=Bt=32.5), B0=1e6,
L=log B0=13.8155, incl-all-S anchored margins
  t17 -18.27+-1.5 (ceil 62.2534, d=256,  n=33)
  t18 -25.59+-1.5 (ceil 72.8263, d=32,   n=35)
  C19 -30.35+-1.5 (ceil 74.5317, d=1024, n=37)
(W_all t14-anchored estimate 40.1 excl-S; exact W_S 3.887/7.112/4.054.
t17 iso discharge since (kerDimUpper 7->5, d 256->1024) only lowers the
pole term 4*int(f)/d further; using banked d=256 is conservative for a
kill and keeps comparability.  It does not affect the slope cap below.)

NEW families (none Hann/SoS/f_cos/plateau/tent; all even, f(0)=1,
0<=f<=1, Fourier transform >=0, f'(0)=0 except Fejer/Wendland checked
numerically):
  gauss    exp(-x^2/(2 s^2))                FT Gaussian >0
  sech     sech(x/a)                         FT sech >0
  cauchy   1/(1+(x/a)^2)                     FT exp(-a|xi|)>0
  matern32 (1+sqrt3 x/a)exp(-sqrt3 x/a)      Matern nu=3/2, PD in R^1
  matern52 (1+sqrt5 x/a+5x^2/(3a^2))exp(-sqrt5 x/a)  nu=5/2
  exppow15 exp(-(x/a)^1.5)                   Schoenberg, alpha<=2 PD
  fejer    (sin(x/(2a))/(x/(2a)))^2          FT triangular >=0
  wendland (1-x/S)^4(4x/S+1) 1_{x<S}         PD in R^3 hence R^1

Margin transfer (honest): anchored margin of a new f =
  banked plateau margin
  + [Wdens(f)-Wdens(plateau)] + [W_S(f)-W_S(plateau)]
  - [ceil(f)-ceil(plateau)],
Wdens=4 int_0^L f + 4 C_M + small(f) (bddf_plateau density model;
the field Mertens/residue shift multiplies f(0)=1, so cancels in the
difference), ceil=D0+int(1-f)H+4 int_0^inf f/d, D0 from exact
fieldDisc, W_S exact S-ideal norms (swarm129).  Scale optimised per
family per field.  Plateau re-optimised on a grid for fairness
(small(f) held at its 32.5 value there, shape-weak, labelled).

Universal cap: any admissible f has 0<=f<=1 (PD + f(0)=1), so
Wdens(f)<=Wdens(1_[0,L]) termwise-ish (small(1) computed) and
ceil(f)>=D0 (H-int>=0, pole>=0).  Hence density margin <=
Wdens(1)+W_S(1)-D0, and anchored margin is a further ~12.3 lower
(the density-vs-actual residual, = expected discarded zero sum).
Crediting the FULL expected zero sum (automorphic/explicit-formula
input) therefore at best recovers the density margin; zero-density
theorems bound zero counts from ABOVE (wrong direction for a lower
bound on the discarded sum over the unknown quotient characters chi),
so no rigorous zero-sum credit is available either.
"""
import json, math, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
from bddf_plateau import f_plateau, GAMMA  # noqa: E402

C_M = -1.3325820758007032
L = math.log(1e6)
FIELDS = [  # label, export, n, d(banked), ceil_banked, margin_banked, S norms<=1e6
    ("t17", "t17_selmer_fast_v3.json", 33, 256, 62.2534, -18.27,
     [2, 3, 3**16]),
    ("t18", "t18_selmer_fast_v3.json", 35, 32, 72.8263, -25.59,
     [2, 3, 3, 9] + [179]*4 + [891571]*5),
    ("C19", "c19_selmer_export.json", 37, 1024, 74.5317, -30.35,
     [2, 3, 433, 433, 187489, 187489, 467] + [22259]*3),
]

def sieve(n):
    bs = bytearray(b"\x01")*(n+1); bs[0:2] = b"\x00\x00"
    for i in range(2, int(n**.5)+1):
        if bs[i]:
            bs[i*i::i] = b"\x00"*(((n-i*i)//i)+1)
    return [i for i in range(n+1) if bs[i]]
PRIMES = sieve(200000)
LOGP = [math.log(p) for p in PRIMES]

def simpson(g, a, b, N=400):
    h = (b-a)/N
    s = g(a)+g(b)
    for i in range(1, N):
        s += (4 if i % 2 else 2)*g(a+i*h)
    return s*h/3

_SMALL_BINS={}
def small(f, n):
    """bddf_plateau small(f); coefficients binned on 0.02 grid (err<1e-3,
    same bins for every f so differences are cleaner), primes<=2e5."""
    if n not in _SMALL_BINS:
        bins={}
        def add(x,c):
            if x<80: bins[round(x/0.02)]=bins.get(round(x/0.02),0.0)+c
        for p,lp in zip(PRIMES,LOGP): add(lp,-4*lp/(p*(p+1)))
        for k in range(2,41):
            tau=sum(1 for dd in range(1,min(n,k)+1) if k%dd==0)
            for p,lp in zip(PRIMES,LOGP):
                if k*lp>80: break
                add(k*lp,tau*4*lp/(p**k+1))
            if k>12 and 2.0**k>1e12: break
        _SMALL_BINS[n]=sorted(bins.items())
    return sum(c*f(i*0.02) for i,c in _SMALL_BINS[n])

def metrics(f, n, d, D0, s_norms):
    intL = simpson(f, 0, L, 400)
    intinf = simpson(f, 0, 60, 1200) + simpson(f, 60, 400, 400)
    hint = simpson(lambda x: 0.0 if x == 0 else
                   (1-f(x))*(n/math.sinh(x)+1/(1+math.cosh(x))), 0, 8, 800) \
         + simpson(lambda x: (1-f(x))*(n/math.sinh(x)+1/(1+math.cosh(x))),
                   8, 60, 400)
    ceil = D0 + hint + 4*intinf/d
    wdens = 4*intL + 4*C_M + small(f, n)
    ws = 0.0
    for Q in s_norms:
        if Q > 10**6: continue
        lq, m = math.log(Q), 1
        while m*lq < 400:
            ws += 4*lq/(Q**m+1)*f(m*lq); m += 1
            if Q**m > 1e18: break
    return dict(intL=intL, intinf=intinf, hint=hint, ceil=ceil,
                wdens=wdens, ws=ws, dens_margin=wdens+ws-ceil)

FAMILIES = {
    "gauss":    lambda a: (lambda x: math.exp(-x*x/(2*a*a))),
    "sech":     lambda a: (lambda x: 1/math.cosh(x/a)),
    "cauchy":   lambda a: (lambda x: 1/(1+(x/a)**2)),
    "matern32": lambda a: (lambda x: (1+math.sqrt(3)*x/a)
                           * math.exp(-math.sqrt(3)*x/a)),
    "matern52": lambda a: (lambda x: (1+math.sqrt(5)*x/a+5*x*x/(3*a*a))
                           * math.exp(-math.sqrt(5)*x/a)),
    "exppow15": lambda a: (lambda x: math.exp(-(x/a)**1.5)),
    "fejer":    lambda a: (lambda x: 1.0 if x == 0 else
                           (math.sin(x/(2*a))/(x/(2*a)))**2),
    "wendland": lambda a: (lambda x: (1-x/a)**4*(4*x/a+1) if x < a else 0.0),
}

def main():
    results = {}
    for label, fname, n, d, ceil_b, marg_b, s_norms in FIELDS:
        e = json.loads((ROOT/"drafts"/fname).read_text())
        assert e["degree"] == n
        logD = math.log(abs(int(e["fieldDisc"])))
        D0 = logD - n*(GAMMA+math.log(4*math.pi)) - 1
        base = metrics(lambda x: f_plateau(x, 32.5, 32.5), n, d, D0, s_norms)
        assert abs(base["ceil"]-ceil_b) < 0.01, (label, base["ceil"], ceil_b)
        residual = base["dens_margin"] - marg_b   # density optimism ~12.3
        print(f"{label} n={n} d={d} D0={D0:.4f} ceil_plateau={base['ceil']:.4f} "
              f"(banked {ceil_b}) Wdens={base['wdens']:.4f} WS={base['ws']:.4f} "
              f"dens_margin={base['dens_margin']:.4f} anchored={marg_b} "
              f"residual={residual:.4f} ceil-D0={base['ceil']-D0:.4f}")
        best = (marg_b, "plateau32.5", 32.5)
        for name, mk in FAMILIES.items():
            bb = None
            a = 2.0
            while a <= 200:                      # coarse log grid + refine
                m = metrics(mk(a), n, d, D0, s_norms)
                anch = marg_b + (m["dens_margin"]-base["dens_margin"])
                if bb is None or anch > bb[0]: bb = (anch, a, m)
                a *= 1.25
            for _ in range(2):
                for a in [bb[1]*r for r in (0.9, 0.95, 1.05, 1.1)]:
                    m = metrics(mk(a), n, d, D0, s_norms)
                    anch = marg_b + (m["dens_margin"]-base["dens_margin"])
                    if anch > bb[0]: bb = (anch, a, m)
            anch, a, m = bb
            print(f"  {name:9s} a*={a:7.2f} anchored_margin={anch:8.4f} "
                  f"gain_vs_plateau={anch-marg_b:+.4f} ceil={m['ceil']:.4f} "
                  f"intL={m['intL']:.4f} dens_margin={m['dens_margin']:.4f}")
            if anch > best[0]: best = (anch, name, a)
        # plateau re-optimised (small held fixed: shape-weak, labelled)
        pb = (marg_b, 32.5, 32.5)
        for A in [0, 8, 16, 24, 32.5, 48, 64, 96]:
            for Bt in [8, 16, 24, 32.5, 48, 64, 96]:
                f = lambda x, A=A, Bt=Bt: f_plateau(x, A, Bt)
                intL = simpson(f, 0, L, 200)
                intinf = (A+Bt)**2/(2*(A+2*Bt/3))
                hint = simpson(lambda x: 0.0 if x == 0 else (1-f(x))*
                               (n/math.sinh(x)+1/(1+math.cosh(x))), 0, 8, 400)
                ws = sum(4*math.log(Q)/(Q**m+1)*f(m*math.log(Q))
                         for Q in s_norms if Q <= 10**6
                         for m in range(1, 60) if m*math.log(Q) < A+2*Bt)
                dm = (4*intL+4*C_M+small(f, n) if False else
                      4*intL + (base["wdens"]-4*base["intL"]) + ws
                      - (D0+hint+4*intinf/d))
                anch = marg_b + (dm-base["dens_margin"])
                if anch > pb[0]: pb = (anch, A, Bt)
        print(f"  plateau_reopt anchored={pb[0]:.4f} at A={pb[1]} Bt={pb[2]} "
              f"(small held fixed)")
        if pb[0] > best[0]: best = (pb[0], "plateau_reopt", pb[1])
        # universal ideal-f cap (density, then anchored)
        ideal = metrics(lambda x: 1.0, n, d, D0, s_norms)  # ceil invalid; use parts
        cap_dens = ideal["wdens"] + ideal["ws"] - D0
        print(f"  IDEAL f=1 cap: dens_margin<={cap_dens:.4f} "
              f"anchored<={cap_dens-residual:.4f} "
              f"(Wdens1={ideal['wdens']:.4f} WS1={ideal['ws']:.4f} D0={D0:.4f})")
        results[label] = (best, cap_dens, cap_dens-residual, residual)
        assert best[0] < -10 and cap_dens < 0, (label, best, cap_dens)
    print("RESULT moonshot237 " + " ".join(
        f"{k}_best={v[0][1]}@{v[0][2]:.1f}_anchored{v[0][0]:.2f}"
        f"_idealcap_dens{v[1]:.2f}_anchored{v[2]:.2f}_residual{v[3]:.2f}"
        for k, v in results.items())
        + " zero_sum_credit_max=density_margin_still_negative"
          " verdict=KILLED delta_paid=0 closes=0 EXIT:0")
    return 0

if __name__ == "__main__":
    sys.exit(main())
