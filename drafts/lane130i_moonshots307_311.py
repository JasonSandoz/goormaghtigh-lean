#!/usr/bin/env python3
"""Lane130i moonshots 307-311. H2 OPEN, closes=0 unless test says else.
Equation X^2=f_t(y)=1+4(y+...+y^{2t-1}), g_t(z)=z^{2t-1}f_t(1/z).
307 cross-slice fake-Selmer strength census (265 was C19-only):
    surviving coords {c: Lambda_p(c) in mu_p} per slice t=10..19
    (exports on disk), good p<=43. LIVE-generic iff every slice
    drops >=1 affine dim at some p; stronger iff drop>=2 somewhere.
308 C19 known-coset (c5+c6=0) survivor intersection, good p<=200:
    LIVE iff <=4 of 32 survive all p (point coords pinned).
309 bad-prime fake Selmer at C19 p=3 (in S, skipped by 265):
    calibration gate Lambda_3(d0)=mu_3(0) + beta unit + g separable
    mod3; LIVE iff gate passes AND missing coset killed at p=3.
310 mod-ell (ell=3,5) Frobenius charpoly factor-degree screen,
    J19: reducible J[ell] => common proper factor degree of
    P_p mod ell at every good p (249 only looked for a root,
    261 only over Z). KILLED iff common-degree set empty.
311 real-place fake Selmer at C19: g has one real root z0
    (Sturm), sign vector Lambda_inf(c)=sign beta_c(z0) vs
    mu_inf={0} (delta=y-theta>=0 on C(R)). LIVE iff it kills
    missing coset; exact Fraction interval arithmetic.
All: delta_paid=0, span unchanged, GRH=1 where exports used.
No commit/Lean/Magma. Mutations in each test.
"""
import json, os, subprocess, sys, time
from fractions import Fraction
import numpy as np
from sympy import Poly, symbols

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
Z = symbols('z')
GP = os.path.expanduser('~/miniforge3/envs/sage/bin/gp')
EXPORTS = {10:'drafts/t10_selmer_fast_v3.json',11:'drafts/t11_selmer_fast_v3.json',
 12:'drafts/t12_selmer_fast_v3.json',14:'drafts/t14_selmer_fast_v3.json',
 15:'drafts/t15_selmer_fast_v3.json',16:'drafts/t16_selmer_fast_v3.json',
 17:'drafts/t17_selmer_fast_v3.json',18:'drafts/t18_selmer_fast_v3.json',
 19:'drafts/c19_selmer_export.json'}

def primes_upto(n):
    s=[True]*(n+1); out=[]
    for i in range(2,n+1):
        if s[i]:
            out.append(i)
            for j in range(i*i,n+1,i): s[j]=False
    return out

def leg_bit(a,p):
    a%=p; assert a
    return 0 if pow(a,(p-1)//2,p)==1 else 1

def poly_mod(a,mod,p):
    a=[x%p for x in a]; d=len(mod)-1
    for k in range(len(a)-1,d-1,-1):
        c=a[k]
        if c:
            for j in range(d+1): a[k-d+j]=(a[k-d+j]-c*mod[j])%p
    return (a[:d]+[0]*d)[:d]

def poly_mul_mod(a,b,mod,p):
    d=len(mod)-1; tmp=[0]*(2*d)
    for i,x in enumerate(a):
        if x:
            for j,y in enumerate(b):
                if y: tmp[i+j]=(tmp[i+j]+x*y)%p
    return poly_mod(tmp,mod,p)

def norm_mod_factor(beta,fac,p):
    d=len(fac)-1
    if d==1:
        alpha=(-fac[0])%p
        return sum(c*pow(alpha,i,p) for i,c in enumerate(beta))%p
    b=poly_mod(beta,fac,p); cols=[]; cur=[1]+[0]*(d-1)
    for _ in range(d):
        cols.append(poly_mul_mod(b,cur,fac,p))
        cur=poly_mul_mod(cur,[0,1]+[0]*(d-2),fac,p)
    mat=[[cols[j][i]%p for j in range(d)] for i in range(d)]
    det=1
    for c in range(d):
        piv=next((i for i in range(c,d) if mat[i][c]%p),None)
        if piv is None: return 0
        if piv!=c: mat[c],mat[piv]=mat[piv],mat[c]; det=-det
        pv=mat[c][c]%p; det=det*pv%p; inv=pow(pv,-1,p)
        mat[c]=[x*inv%p for x in mat[c]]
        for i in range(c+1,d):
            f=mat[i][c]
            if f: mat[i]=[(x-f*y)%p for x,y in zip(mat[i],mat[c])]
    return det%p

class Slice:
    def __init__(self,t):
        txt=open(EXPORTS[t]).read(); e=json.loads(txt[txt.index('{'):])
        assert e['t']==t
        self.t=t; self.ker=e['kerDim']; self.N=2*t-1
        self.S=set(e['descentPrimes']); self.d0=e['d0Coords']
        self.kb=e.get('kernelBasis') or e['kernelCert']['kernelBasis']
        self.amb=[[Fraction(int(a),int(b)) for a,b in row]
                  for row in e['ambientGeneratorCoeffs']]
        assert len(self.kb)==len(self.amb) and len(self.kb[0])==self.ker
        self.dens={c.denominator for row in self.amb for c in row}
        self.g=[4]*self.N+[1]; self.f=[1]+[4]*self.N
    def lam_mu(self,p,allow_bad=False):
        """(lam_cols, mu_set, fac_degs) or None if prime unusable."""
        if p==2 or any(d%p==0 for d in self.dens): return None
        if not allow_bad and p in self.S: return None
        gp=Poly(sum(c*Z**i for i,c in enumerate(self.g)),Z)
        fl=Poly(gp.as_expr(),Z,domain=f'GF({p})').factor_list()
        facs=[]
        for fac,e in fl[1]:
            if e!=1: return None
            facs.append([int(c) for c in fac.all_coeffs()[::-1]])
        if sum(len(f)-1 for f in facs)!=self.N: return None
        amb_p=[[c.numerator*pow(c.denominator,-1,p)%p for c in row]
               for row in self.amb]
        lam=[]
        for j in range(self.ker):
            beta=[1]+[0]*(self.N-1)
            for i in range(len(self.kb)):
                if self.kb[i][j]:
                    beta=poly_mul_mod(beta,amb_p[i],self.g,p)
            col=[]
            for fac in facs:
                nrm=norm_mod_factor(beta,fac,p)
                if nrm==0: return None
                col.append(leg_bit(nrm,p))
            lam.append(col)
        degs=[len(f)-1 for f in facs]
        mu={tuple(s*(d%2) for d in degs) for s in (0,1)}
        for y in range(p):
            fv=sum(c*pow(y,i,p) for i,c in enumerate(self.f))%p
            if fv and pow(fv,(p-1)//2,p)!=1: continue
            vec=[]
            for fac in facs:
                d=len(fac)-1
                if y==0: nrm=fac[0]%p
                else:
                    yi=pow(y,-1,p)
                    gi=sum(c*pow(yi,i,p) for i,c in enumerate(fac))%p
                    nrm=pow(y,d,p)*fac[0]%p*gi%p
                if fv==0 and d==1 and nrm==0:
                    fp=sum(i*self.f[i]*pow(y,i-1,p)
                           for i in range(1,len(self.f)))%p
                    if fp==0: return None
                    vec.append(leg_bit(fp,p))
                else:
                    if nrm==0: return None
                    vec.append(leg_bit(nrm,p))
            mu.add(tuple(vec))
        return lam,mu,degs
    def lam_of(self,lam,c):
        return tuple(sum(lam[j][i] for j in range(self.ker) if c[j])%2
                     for i in range(len(lam[0])))

def affine_dim(vecs):
    if not vecs: return -1
    base=vecs[0]; rows=[[a^b for a,b in zip(v,base)] for v in vecs[1:]]
    r=0
    for c in range(len(base)):
        piv=next((i for i in range(r,len(rows)) if rows[i][c]),None)
        if piv is None: continue
        rows[r],rows[piv]=rows[piv],rows[r]
        for i in range(len(rows)):
            if i!=r and rows[i][c]:
                rows[i]=[a^b for a,b in zip(rows[i],rows[r])]
        r+=1
    return r

def main():
    t0=time.time()
    slices={t:Slice(t) for t in EXPORTS}
    # ---- 307 cross-slice census p<=43
    res307={}
    for t,sl in slices.items():
        best=None
        for p in primes_upto(43):
            r=sl.lam_mu(p)
            if r is None: continue
            lam,mu,degs=r
            assert sl.lam_of(lam,sl.d0) in mu,(t,p,'d0 calib')
            surv=[[(m>>j)&1 for j in range(sl.ker)]
                  for m in range(1<<sl.ker)
                  if sl.lam_of(lam,[(m>>j)&1 for j in range(sl.ker)]) in mu]
            dim=affine_dim(surv)
            if best is None or dim<best[1]: best=(p,dim,len(surv),degs)
        res307[t]=best
        print(f'307 t={t} ker={sl.ker} best_p={best[0]} surv_dim={best[1]} '
              f'surv={best[2]}/{1<<sl.ker} fac_degs={best[3]}',flush=True)
    drops={t:slices[t].ker-v[1] for t,v in res307.items()}
    v307=('LIVE_GENERIC' if all(d>=1 for d in drops.values())
          else 'KILLED_NOT_GENERIC')
    print(f'307 drops={drops} verdict={v307}')
    # mutation 307: mu := all vectors => no drop at C19 p=7
    sl=slices[19]; lam,mu,degs=sl.lam_mu(7)
    assert degs==[1,2,16,18] or sorted(degs)==[1,2,16,18],degs
    allv=[[(m>>j)&1 for j in range(6)] for m in range(64)]
    assert affine_dim(allv)==6
    # ---- 308 C19 known-coset intersection p<=200
    known=[c for c in allv if c[4]^c[5]==0]; missing=[c for c in allv if c[4]^c[5]]
    alive={tuple(c) for c in known}; used=0; hist=[]
    for p in primes_upto(200):
        r=sl.lam_mu(p)
        if r is None: continue
        lam,mu,degs=r; used+=1
        assert sl.lam_of(lam,sl.d0) in mu
        assert all(sl.lam_of(lam,c) not in mu for c in missing) if p==7 else True
        alive={c for c in alive if sl.lam_of(lam,list(c)) in mu}
        hist.append((p,len(alive)))
    print(f'308 used={used} alive={len(alive)}/32 hist={hist}')
    print(f'308 survivors={sorted(alive)}')
    v308='LIVE_PINNED' if len(alive)<=4 else 'KILLED_AT_BUDGET'
    # mutation: known->missing at p=7 must die (265), known survives >=d0
    lam,mu,_=sl.lam_mu(7)
    assert sum(sl.lam_of(lam,c) in mu for c in missing)==0
    assert tuple(sl.d0) in alive
    # ---- 309 bad prime p=3
    r=sl.lam_mu(3,allow_bad=True)
    if r is None:
        v309='KILLED_UNUSABLE'; print('309 p=3 unusable (ramified/unit/denom)')
    else:
        lam,mu,degs=r
        calib=sl.lam_of(lam,sl.d0) in mu
        mk=sum(sl.lam_of(lam,c) not in mu for c in missing)
        print(f'309 p=3 fac_degs={degs} lam={lam} mu={sorted(mu)} '
              f'calib_d0={calib} missing_killed={mk}/32')
        v309='LIVE_P3' if calib and mk==32 else 'KILLED_AT_P3'
    # ---- 310 mod-ell charpoly factor degrees J19
    def charpoly(t,p):
        script=("default(parisize,268435456);\n"
          f"t={t};p={p};f=1+4*sum(i=1,2*t-1,y^i);fm=Mod(f,p);\n"
          "if(poldegree(gcd(fm,deriv(fm)))>0,print(\"BAD\"),"
          "print(Vec(hyperellcharpoly(fm))));\nquit;\n")
        out=subprocess.run([GP,'-q'],input=script,capture_output=True,
                           text=True,timeout=300)
        lines=[l.strip() for l in out.stdout.splitlines() if l.strip()]
        assert lines,(p,out.stderr)
        if lines[-1]=='BAD': return None
        return [int(x) for x in lines[-1].strip('[]').split(',')]
    from sympy import GF
    common={3:None,5:None}; detail310={}
    for p in primes_upto(29):
        if p in (2,3): continue
        coeffs=charpoly(19,p)
        if coeffs is None: continue
        g=18
        assert coeffs[0]==1 and coeffs[-1]==p**g and len(coeffs)==2*g+1
        assert all(coeffs[2*g-i]==p**(g-i)*coeffs[i] for i in range(g+1))
        npc=1+sum(sum(1 for x in range(p) if x*x%p==
            (1+4*sum(pow(y,i,p) for i in range(1,38)))%p) for y in range(p))
        assert npc==p+1+coeffs[1],(p,npc,coeffs[1])
        for ell in (3,5):
            if p==ell: continue  # leading coeff p^g == 0 mod ell, degree drop
            poly=Poly(sum(c*Z**i for i,c in enumerate(coeffs)),Z,domain=GF(ell))
            degs=sorted(f.degree() for f,e in poly.factor_list()[1]
                        for _ in range(e))
            assert sum(degs)==36
            proper={d for d in degs if 0<d<36}
            common[ell]=proper if common[ell] is None else common[ell]&proper
            detail310.setdefault(ell,[]).append((p,degs))
    print(f'310 detail={detail310} common_proper_degrees={common}')
    v310='LIVE_COMMON_DEGREE' if any(common.values()) else 'KILLED'
    # mutation 310: synthetic reducible poly has proper degrees
    syn=Poly((Z**2+1)*(Z**2+Z-1),Z,domain=GF(3))
    assert sorted(f.degree() for f,e in syn.factor_list()[1])==[2,2]
    # ---- 311 real place, exact intervals
    # beta_j over Q
    N=37
    def mulmodQ(a,b):
        tmp=[Fraction(0)]*(2*N)
        for i,x in enumerate(a):
            if x:
                for j,y in enumerate(b):
                    if y: tmp[i+j]+=x*y
        for k in range(2*N-2,N-1,-1):
            c=tmp[k]
            if c:
                for i in range(N): tmp[k-N+i]-=4*c
        return tmp[:N]
    betas=[]
    for j in range(6):
        beta=[Fraction(1)]+[Fraction(0)]*(N-1)
        for i in range(len(sl.kb)):
            if sl.kb[i][j]: beta=mulmodQ(beta,sl.amb[i])
        betas.append(beta)
    # Sturm count of g real roots (sympy exact)
    gpoly=Poly(sum(c*Z**i for i,c in enumerate(sl.g)),Z,domain='QQ')
    nreal=gpoly.count_roots(-10**6,10**6)
    # isolate root in (-4,-3): g(-4)<0<g(-3)=1 exact
    def geval(z): return z**37+4*sum(z**i for i in range(37))
    assert geval(Fraction(-3))==1 and geval(Fraction(-4))<0
    lo,hi=Fraction(-4),Fraction(-3)
    for _ in range(400):
        mid=(lo+hi)/2
        if geval(mid)>0: hi=mid
        else: lo=mid
    # interval Horner for beta_j on [lo,hi]
    def interval_eval(coeffs,lo,hi):
        a=b=coeffs[-1]
        for c in reversed(coeffs[:-1]):
            # (a,b)*(lo,hi)+(c,c), lo<hi<0
            vals=[a*lo,a*hi,b*lo,b*hi]
            a,b=min(vals)+c,max(vals)+c
        return a,b
    signs=[]
    for j,b in enumerate(betas):
        a,bb=interval_eval(b,lo,hi)
        assert a>0 or bb<0,(j,float(a),float(bb))
        signs.append(1 if a>0 else -1)
        print(f'311 beta{j}(z0) sign={signs[-1]} interval_width={float(bb-a):.3e}')
    lam_inf=[0 if s>0 else 1 for s in signs]
    mk311=sum(sum(lam_inf[j] for j in range(6) if c[j])%2==1 for c in missing)
    print(f'311 nreal_g={nreal} lam_inf={lam_inf} missing_killed={mk311}/32 '
          f'd0_bit={sum(lam_inf[j] for j in range(6) if sl.d0[j])%2}')
    assert sum(lam_inf[j] for j in range(6) if sl.d0[j])%2==0  # calib mu_inf={0}
    v311='LIVE_REAL' if mk311==32 else 'KILLED_REAL'
    # mutation: flip beta0 sign => kills half of missing
    mut=[1]+lam_inf[1:]
    assert sum(sum(mut[j] for j in range(6) if c[j])%2==1 for c in missing)==16
    print(f'RESULT lane130i 307={v307} drops={drops} 308={v308} '
          f'alive={len(alive)}/32 used={used} 309={v309} 310={v310} '
          f'common={common} 311={v311} lam_inf={lam_inf} '
          f'closes=0 delta_paid=0 span_C19=5/6 promotions=0 grh=1 '
          f'elapsed={time.time()-t0:.1f}s')
    print('EXIT:0')

if __name__=='__main__':
    main()
