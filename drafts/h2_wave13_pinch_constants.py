#!/usr/bin/env python3
"""
Wave-13 audit: C19 q=1.737 (c,d)=(19,18) surplus +0.06935, Cnet=2.735,
log y >= 39.44 killed; C13 q=1.754 slope -0.391; pinch LB variants.
Sources: drafts/h2_wave12_audit_q174.md, h2_spectral_tail_audit.md sec.2-3,
h2_spectral_adapter.lean sec.3 (gain/mActive/overhead), sec.12 (score LB),
sec.14 primeSum_lower (via q174 audit formulas).

score(q,c,c-1) = 2(K sqrt(c^2-1)-c)/(q-1), K=alpha sqrt(q),
alpha=(4/3)^(-1/8).  Write score = S c - loss(c),
S=2(K-1)/(q-1), rad=2K/(q-1), loss(c)=rad/(c+sqrt(c^2-1)) decreasing in c.
Adapter bound: loss(c) <= rad/(2c-1), then loss <= rad/(2t-1) per unit L.
Exact per-prime bound: m_p=t v_p (+2 at p=2) >= t, so
  sum_{p|y} loss(m_p) log p <= loss(t) * sum_{p|y} log p <= loss(t) L.
Hence exact denom(t,q) = score(t,t-1) - 2t/3 - 7/6
                       = (S-2/3)t - 7/6 - loss(t),
vs adapter denom = (S-2/3)t - 7/6 - rad/(2t-1).
C(q) as in q174 audit (overhead+arch+N/3 costs-p2 credit+eps).
"""
from mpmath import mp, mpf, log, sqrt, exp
mp.dps = 50
alpha = (mpf(4)/3) ** (mpf(-1)/8)

def vals(q, t):
    q = mpf(str(q)); K = alpha*sqrt(q); S = 2*(K-1)/(q-1); rad = 2*K/(q-1)
    loss = lambda m: rad/(m+sqrt(m*m-1))
    score = lambda c: 2*(K*sqrt(c*c-1)-c)/(q-1)
    budget = 2*log(q) + 2*(q/(q-1)*log(q)-log(q-1)) - mpf("4.83")
    over = log(3)/2 + max(mpf(0), log(3)+budget)
    C = (over + mpf(2)/3*log(4) + mpf(1)/1000 + mpf(2)/9000
         - 2*S*log(2) + mpf(7)/6*log(3))
    den_ad = (S-mpf(2)/3)*t - mpf(7)/6 - rad/(2*t-1)
    den_ex = score(t) - 2*mpf(t)/3 - mpf(7)/6
    # optional sharpening, branch y%36=20 (v2>=2, 3∤y):
    # odd distinct sum <= L-2log2, p=2 loss = loss(2t+2)log2 at minimum m2
    C_sharp = C - (2*loss(t)-loss(2*t+2))*log(2)
    return dict(q=q,t=t,K=K,S=S,rad=rad,loss=loss,score=score,budget=budget,
                over=over,C=C,den_ad=den_ad,den_ex=den_ex,C_sharp=C_sharp)

def f(x,n=12): return mp.nstr(x,n,strip_zeros=False)

for q,t in [("1.737",19),("1.754",13),("1.74",19),("1.75",19),("1.75",13)]:
    v = vals(q,t)
    print(f"--- q={q} t={t} ---")
    for k in ["K","S","rad","budget","over","C","C_sharp","den_ad","den_ex"]:
        print(f"  {k:8s} = {f(v[k],15)}")
    print(f"  score(t,t-1)={f(v['score'](t),15)} loss(t)={f(v['loss'](t),15)} "
          f"rad/(2t-1)={f(v['rad']/(2*t-1),15)}")
    print(f"  S*t-score(t)={f(v['S']*t-v['score'](t),15)} (=loss(t) check)")
    if v["den_ex"] > 0:
        print(f"  Lmax adapter={f(v['C']/v['den_ad'],12)} exact={f(v['C']/v['den_ex'],12)} "
              f"exact+v2sharp={f(v['C_sharp']/v['den_ex'],12)} "
              f"ymax exact={f(exp(v['C']/v['den_ex']),8)}")
    else:
        print("  denom<=0 both ways: NO finite upper bound on log y")
    print()

v19, v13 = vals("1.737",19), vals("1.754",13)
print("--- claim arithmetic ---")
print(f"their Cnet/denom = 2.735/0.06935 = {f(mpf('2.735')/mpf('0.06935'),12)} "
      f"(claim 39.44: arithmetic OK given inputs)")
print(f"their denom 0.06935 vs exact {f(v19['den_ex'],12)} "
      f"diff {f(mpf('0.06935')-v19['den_ex'],6)} (rounding)")
print(f"their C13 slope -0.391 vs exact {f(v13['den_ex'],12)} "
      f"diff {f(mpf('-0.391')-v13['den_ex'],6)} (rounding)")
print(f"adapter denom19(q=1.737)={f(v19['den_ad'],12)}; exact-adapter="
      f"{f(v19['den_ex']-v19['den_ad'],12)} = rad/37-loss(19)="
      f"{f(v19['rad']/37-v19['loss'](19),12)}")
print(f"Cnet-ourC = 2.735-{f(v19['C'],12)} = {f(mpf('2.735')-v19['C'],12)}")
print(f"mixed: theirC/adapterDenom={f(mpf('2.735')/v19['den_ad'],10)} "
      f"ourC/theirDenom={f(v19['C']/mpf('0.06935'),10)}")
print()

print("--- Cnet=2.735 decomposition hunt (q=1.737, ours C above) ---")
S, over, budget = v19["S"], v19["over"], v19["budget"]
variants = {
 "ours": v19["C"],
 "no p2 credit": v19["C"]+2*S*log(2),
 "half p2 credit (-S log2 only)": v19["C"]+S*log(2),
 "arch log4 not (2/3)log4": v19["C"]+log(4)/3,
 "both p3 costs (+active loss)": v19["C"]+(mpf(3)/2*S-1)*log(3),
 "overhead |R|=3": v19["C"]+log(mpf(3)/2),
 "overhead |R|=3 + N log4": v19["C"]+log(mpf(3)/2)+mpf(2)/3*log(mpf(4)/3),
 "constUB adapter rounded": mpf("2.35"),
}
for k,x in variants.items():
    print(f"  {k:34s} {f(x,12)}  diff vs 2.735 {f(x-mpf('2.735'),8)}")
d = mpf("2.735")-v19["C"]
print(f"  implied overhead={f(over+d,12)} budget={f(budget+d,12)} "
      f"|R|={f(2*exp(log(3)+d)/3,10)} budget-const={f(mpf('4.83')-d,10)}")
print(f"  implied arch coeff of log4={f((mpf(2)/3*log(4)+d)/log(4),10)} "
      f"implied p2 credit={f(2*S*log(2)-d,12)} "
      f"= {f((2*S*log(2)-d)/(S*log(2)),10)} * S log2")
print(f"  diff/log3={f(d/log(3),10)} diff/log2={f(d/log(2),10)} exp(diff)={f(exp(d),10)}")
print()

print("--- q optimality (exact denom, t=19 Lmax; t=13 denom) ---")
best = min((vals(mpf(i)/10000,19)["C"]/vals(mpf(i)/10000,19)["den_ex"], mpf(i)/10000)
           for i in range(16000,18500))
print(f"  t19 exact Lmax min {f(best[0],12)} at q={f(best[1],8)} (claim q=1.737 near-opt)")
best13 = max((vals(mpf(i)/1000,13)["den_ex"], mpf(i)/1000) for i in range(1100,2900))
print(f"  t13 exact denom max {f(best13[0],12)} at q={f(best13[1],8)} (claim q=1.754)")
print()

print("--- pinch variants: LB=1/2 -> logy>=10.8 ; LB=1/3 -> y>=353 ---")
print(f"  log(353)={f(log(353),12)} exp(10.8)={f(exp(mpf('10.8')),8)}")
print("  (formula for LB not in named files; test natural readings)")
for label,C,den13,den19,loss19,C19 in [
    ("theirs", mpf("2.735"), mpf("-0.391"), mpf("0.06935"), v19["loss"](19), mpf("2.735")),
    ("ours exact", v13["C"], v13["den_ex"], v19["den_ex"], v19["loss"](19), v19["C"]),
    ("ours adapter q=7/4", vals("1.75",13)["C"], vals("1.75",13)["den_ad"],
     vals("1.75",19)["den_ad"], vals("1.75",19)["rad"]/37, vals("1.75",19)["C"])]:
    print(f"  [{label}] C={f(C,10)} den13={f(den13,10)} den19={f(den19,10)}")
    for LB in [mpf(1)/2, mpf(1)/3]:
        dA = den13+LB
        print(f"    A extra-gain LB={f(LB,6)}: den13+LB={f(dA,10)} "
              + (f"Lmax={f(C/dA,10)}" if dA>0 else "still <=0, no bound"))
        dB = den19+loss19-LB*loss19
        print(f"    B rad-share LB={f(LB,6)}: den19={f(dB,10)} Lmax={f(C19/dB,10)} "
              f"ymax={f(exp(C19/dB),8)}")
    print(f"    B with LB=0: Lmax={f(C19/(den19+loss19),10)} "
          f"(already >10.8 and >log353; smaller LB only lowers Lmax to this floor)")
    print(f"    C sign-flip C/|den13|={f(C/abs(den13),10)} exp={f(exp(C/abs(den13)),8)} "
          f"(direction invalid: den13<0 gives L>=C/den13<0, trivial)")
    print(f"    LB needed A for Lmax=10.8: {f(C/mpf('10.8')-den13,10)}; "
          f"for Lmax=log353: {f(C/log(353)-den13,10)}")
    print(f"    LB needed B for Lmax=10.8: {f((den19+loss19-C19/mpf('10.8'))/loss19,10)}; "
          f"for Lmax=log353: {f((den19+loss19-C19/log(353))/loss19,10)} (negative=impossible)")
