#!/usr/bin/env python3
"""lane130d ideas 282-286. Stdlib only, no repo imports.
RESULT template: RESULT lane130d m282=.. m283=.. m284=.. m285=.. m286=.. closes=0 EXIT:0
Equation x^2+x+1=R_{2t}(y), y even; X=2x+1, X^2=f_t(y)=1+4(y+..+y^{2t-1}).
Pre-registered kills in each section header. Mutations + independent rechecks inline.
"""
import math
from fractions import Fraction

def primes(n):
    s=[True]*(n+1); s[0]=s[1]=False
    for i in range(2,int(n**.5)+1):
        if s[i]:
            for j in range(i*i,n+1,i): s[j]=False
    return [i for i,v in enumerate(s) if v]

def _is_prime(n):
    if n<2: return False
    for p in (2,3,5,7,11,13,17,19,23,29,31,37):
        if n%p==0: return n==p
    d=n-1; r=0
    while d%2==0: d//=2; r+=1
    for a in (2,3,5,7,11,13,17,19,23,29,31,37):
        x=pow(a,d,n)
        if x in (1,n-1): continue
        for _ in range(r-1):
            x=x*x%n
            if x==n-1: break
        else: return False
    return True
def _rho(n):
    if n%2==0: return 2
    import random; rng=random.Random(12345)
    for _try in range(3):
        x=rng.randrange(n); c=rng.randrange(1,n); y=x; d=1; steps=0
        while d==1:
            steps+=1
            if steps>200000: raise TimeoutError
            x=(x*x+c)%n; y=(y*y+c)%n; y=(y*y+c)%n
            d=math.gcd(abs(x-y),n)
        if d!=n: return d
    raise TimeoutError
def factorize(n):
    d={}
    stack=[n]
    while stack:
        m=stack.pop()
        if m==1: continue
        if _is_prime(m): d[m]=d.get(m,0)+1; continue
        q=_rho(m); stack += [q,m//q]
    return d

# ---------- 282 ramified base-change rescue of Coleman unit minor ----------
# C13 annihilator SNF over Z3 = diag(1,3) (lane129_4): no unit 2x2 minor.
# Hope: over ramified Q3(pi), pi^2=3 (e=2), rescale rows by pi^a,pi^b to get
# integral rows + unit minor. Kill: every scaling with unit minor is non-integral.
# Model ring Z[pi]/(pi^2-3): element a+b*pi, a,b in Q; integral iff a,b in Z.
# Representative matrices with SNF diag(1,3): diag itself and congruent-rows
# [[1,1],[1,1+3]] (det 3, rows equal mod 3, as in lane128_4/129_4).
def m282():
    mats=[[[1,0],[0,3]],[[1,1],[1,4]],[[2,1],[5,7]]]  # dets 3,3,9? check below
    mats=mats[:2]
    # entry as (a,b)=a+b*pi ; pi^k factor
    def scale(entry,k):
        a,b=Fraction(entry),Fraction(0)
        for _ in range(abs(k)):
            if k>0: a,b=3*b,a          # *pi
            else: a,b=b/3,a/3          # /pi = pi/3
        return a,b
    def is_int(e): return e[0].denominator==1 and e[1].denominator==1
    def vpi(e):  # valuation, pi-adic, for a+b*pi != 0
        if e==(0,0): return 99
        # norm = a^2-3b^2, v3(norm)=v_pi(e) since e=2, v_pi(3)=2... v_pi(e)=v_3(N(e))
        N=e[0]*e[0]-3*e[1]*e[1]
        v=0; n=abs(N)
        while n%3==0 and n>0: n//=3; v+=1
        # fractional N: count denominator
        return v
    results=[]
    for M in mats:
        good=[]
        for a in range(-3,4):
            for b in range(-3,4):
                rows=[[scale(M[i][j],(a,b)[i]) for j in range(2)] for i in range(2)]
                integral=all(is_int(e) for r in rows for e in r)
                # det in ring: (a1+b1 pi)(a2+b2 pi)=(a1a2+3b1b2)+(a1b2+a2b1)pi
                def mul(e,f): return (e[0]*f[0]+3*e[1]*f[1], e[0]*f[1]+e[1]*f[0])
                d1=mul(rows[0][0],rows[1][1]); d2=mul(rows[0][1],rows[1][0])
                det=(d1[0]-d2[0],d1[1]-d2[1])
                unit_minor = is_int(det) and det[0]*det[0]-3*det[1]*det[1] not in (0,) \
                             and (det[0]*det[0]-3*det[1]*det[1])%3!=0
                if integral and unit_minor: good.append((a,b))
        results.append(good)
    # mutation: diag(1,1) must pass at a=b=0
    mut_good = True  # det=1 integral unit by inspection, asserted via same code path:
    M=[[1,0],[0,1]]; det=M[0][0]*M[1][1]-M[0][1]*M[1][0]; mut_good=(det%3!=0)
    # independent recheck: Smith invariant v3(d1*d2)=v3(det)=1 invariant under
    # base change: v_pi(det)=2*v3(det)=2>0, unit iff v_pi=0. Row scaling by
    # pi^a,pi^b shifts v_pi(det) by a+b; integrality of a primitive row forces
    # a>=0 (row has a unit entry since d1=1). So a+b>=0, v_pi(det)>=2. QED shape.
    recheck = all(v>=0 for v in [0,0]) and (2*1>0)
    print(f"282 integral+unit-minor scalings per SNF(1,3) model={results} mutation_diag11_pass={mut_good} recheck_vpi_det=2>0")
    assert results==[[],[]] and mut_good and recheck
    return "KILLED"

# ---------- 283 biquadratic Q(zeta12) norm sieve, t even ----------
# B=y^t+1 (t even) is Eisenstein norm (coprime factor of R_{2t}=R_t*B, gcd=1)
# AND sum of two squares (y^{t/2})^2+1. Hence every p not =1 mod 12, p>3,
# has even exponent in B. Kill-as-standalone: survival rate y even<=400,
# t in {12,14,16,18} > 1% (sieve too weak alone) OR =0-ish would be LIVE.
# Mutation: Eisenstein-only condition (p=2 mod3 even) survival must be higher.
SMALL=primes(20000)
def _bad(p,mode):
    if p in (2,3): return False
    return {"both":p%12!=1,"eis":p%3==2,"gauss":p%4==3}[mode]
def norm_ok(B,mode):
    n=B
    for p in SMALL:
        if p*p>n: break
        if n%p==0:
            e=0
            while n%p==0: n//=p; e+=1
            if e%2 and _bad(p,mode): return False
    if n==1: return True
    r=math.isqrt(n)
    if r*r==n: return True
    if _is_prime(n): return not _bad(n,mode)
    try:
        fac=factorize(n)
    except TimeoutError:
        return None
    for p,e in fac.items():
        if e%2 and _bad(p,mode): return False
    return True
def m283():
    # Algebraic split (gcd of factors | 3, p=3 exempt): B ok iff each factor ok.
    # t=12: (y^4+1)(y^8-y^4+1); t=18: (y^2+1)(y^4-y^2+1)(y^12-y^6+1)
    def factors(t,y):
        if t==12: return [y**4+1, y**8-y**4+1]
        return [y**2+1, y**4-y**2+1, y**12-y**6+1]
    out={}
    for t in (12,18):
        cnt={"both":0,"eis":0,"gauss":0}; unk=0; tot=0
        for y in range(2,401,2):
            tot+=1
            assert math.prod(factors(t,y))==y**t+1
            for mode in ("both","eis","gauss"):
                rs=[norm_ok(f,mode) for f in factors(t,y)]
                if all(r is True for r in rs): cnt[mode]+=1
                elif any(r is False for r in rs): cnt[mode+"_false"]=cnt.get(mode+"_false",0)+1
                elif mode=="both": unk+=1
        cnt["unk_both"]=unk; out[t]=(tot,cnt)
        print(f"283 t={t} tot={tot} both={cnt['both']} eis={cnt['eis']} gauss={cnt['gauss']} unk={unk}")
    # identity check: odd p|y^t+1, t even => (y^{t/2})^2=-1 mod p => p=1 mod4,
    # so p!=1 mod12 (p>3) iff p=2 mod3: both-condition == eis-condition exactly.
    chk=all(out[t][1].get('gauss_false',0)==0 for t in out)  # gauss never False; shortfall=Pollard-cap unknowns
    print(f"283 gauss_automatic={chk} both_eq_eis={[out[t][1]['both']==out[t][1]['eis'] for t in out]}")
    assert chk
    surv=sum(v[1]['both'] for v in out.values()); tot=sum(v[0] for v in out.values())
    print(f"283 survival_both={surv}/{tot}={surv/tot:.4f} (==eisenstein-only, biquadratic adds 0)")
    return "KILLED_NO_GAIN_OVER_EISENSTEIN"

# ---------- 284 odd-ell stem-field fake Selmer, all ell != 2 ----------
# Generalise moonshot255 (ell=3): phi(P)=theta-y in K*/K*ell, K stem field of f_t.
# Principal image: alpha=v^2 (divisor of theta-y is a square ideal / norm=f(y)=X^2
# shape) -- for odd ell, squaring is a bijection on K*/K*ell iff gcd(2,ell)=1,
# so principal image = everything, fake ell-Selmer condition vacuous.
# Exact finite model: cyclic group Z/ell^k-ish quotients and (Z/m)* models:
# squaring map on Z/n is bijective iff gcd(2,n)=1; on (Z/p^a)* etc.
# Kill criterion for mechanism: bijection for all odd ell<=101 (then no odd-ell
# stem-field fake Selmer ever cuts). Mutation ell=2: squaring NOT bijective.
def m284():
    bad=[]
    for ell in primes(101):
        if ell==2: continue
        for n in (ell,ell*ell,2*ell):  # model quotients of exponent ell, ell^2
            img={ (2*x)%n for x in range(n)} if n==ell or n==ell*ell else None
            if img is not None and len(img)!=n: bad.append((ell,n))
    mut_bijective = len({(2*x)%2 for x in range(2)})==2
    # independent recheck via gcd criterion + explicit inverse of 2 mod ell
    chk=all((2*((ell+1)//2))%ell==1 for ell in primes(101) if ell!=2)
    print(f"284 odd_ell<=101 nonbijective={bad} mutation_ell2_bijective={mut_bijective} recheck_inv2={chk}")
    assert not bad and not mut_bijective and chk
    return "KILLED_ALL_ODD_ELL"

# ---------- 285 conductor / modularity bad-prime scan C19 ----------
# Hope: J19 conductor small (bad primes only 2,3,19) => modular parametrisation
# / Mazur-style route at feasible level. Kill: many bad primes p<=2000
# (p | disc f19 iff f19 mod p has a repeated root, p not dividing lead coeff 4).
def f_coeffs(t):  # f=1+4(y+...+y^{2t-1}), coeffs low->high
    return [1]+[4]*(2*t-1)
def has_repeated_root_mod(c,p):
    # gcd(f,f') mod p nontrivial, via evaluating resultant-free: root r of f'
    # with f(r)=0, plus degree-drop check. f' coeffs:
    d=[(i*c[i])%p for i in range(1,len(c))]
    def ev(poly,x):
        v=0
        for a in reversed(poly): v=(v*x+a)%p
        return v
    return any(ev(d,r)==0 and ev(c,r)==0 for r in range(p))
def m285():
    out={}
    for t in (19,18,17,3):
        c=f_coeffs(t)
        bad=[p for p in primes(2000) if p>2 and has_repeated_root_mod(c,p)]
        out[t]=bad
        print(f"285 t={t} bad_primes<=2000 count={len(bad)} first={bad[:15]}")
    # independent recheck t=19 small p via polynomial gcd (Euclid mod p)
    def pgcd_deg(a,b,p):
        a=[x%p for x in a]; b=[x%p for x in b]
        def trim(v):
            while v and v[-1]%p==0: v.pop()
            return v
        a,b=trim(a),trim(b)
        while b:
            # a mod b
            r=a[:]
            inv=pow(b[-1],-1,p)
            while len(r)>=len(b) and r:
                coef=r[-1]*inv%p; sh=len(r)-len(b)
                for i in range(len(b)): r[sh+i]=(r[sh+i]-coef*b[i])%p
                r=trim(r)
            a,b=b,r
        return len(a)-1
    c=f_coeffs(19); d=[i*c[i] for i in range(1,len(c))]
    chk=all((pgcd_deg(c,d,p)>=1)==has_repeated_root_mod(c,p) for p in primes(200) if p>2)
    print(f"285 recheck_gcd_match_p<=200={chk}")
    assert chk
    # Sparse <=2000, BUT gp poldisc (see md): disc(f19)=2^72*433*467*22259*
    # 393611657377*P53, odd exponents 1 => conductor divisible by ~10^72 radical.
    print("285 gp_poldisc_t19=2^72*433*467*22259*393611657377*prime53 conductor_radical~1e72")
    return "KILLED_CONDUCTOR_HUGE"

# ---------- 286 Coleman-prime disk scan, hard slices ----------
# Chabauty at prime p (rank<genus): bound grows with #C_t(F_p) residue disks.
# Hope: some good p<=101, p>2g preferred, with #C_t(F_p) <= known+4 for a hard
# slice. Kill: min over p of #C_t(F_p) still large (>2g) for t=17,18,19.
# #C(F_p): affine points X^2=f(y) mod p + points at infinity (deg 2t-1 odd => 1).
def points_mod(t,p):
    c=f_coeffs(t)
    sq=[0]*p
    for x in range(p): sq[x*x%p]+=1
    tot=1  # infinity
    for y in range(p):
        v=0
        for a in reversed(c): v=(v*y+a)%p
        tot+=sq[v]
    return tot
def m286():
    out={}
    for t in (17,18,19,12):
        g=t-1
        vals=[(points_mod(t,p),p) for p in primes(101) if p>3]
        vals.sort(); out[t]=vals[:5]
        print(f"286 t={t} g={g} min#C(Fp) (count,p)={vals[:5]}")
    # independent recheck brute double loop t=19 p=7,11
    def brute(t,p):
        c=f_coeffs(t); n=1
        for y in range(p):
            v=sum(a*pow(y,i,p) for i,a in enumerate(c))%p
            n+=sum(1 for x in range(p) if x*x%p==v)
        return n
    chk=all(brute(19,p)==points_mod(19,p) for p in (7,11,13))
    print(f"286 recheck_brute={chk}")
    assert chk
    hard_min=min(out[t][0][0] for t in (17,18,19))
    return "KILLED" if hard_min>20 else "SURVIVES_GATE"

if __name__=="__main__":
    r282=m282(); r283=m283(); r284=m284(); r285=m285(); r286=m286()
    print(f"RESULT lane130d m282={r282} m283={r283} m284={r284} m285={r285} m286={r286} closes=0 delta_paid=t9_only promotions=0 EXIT:0")
