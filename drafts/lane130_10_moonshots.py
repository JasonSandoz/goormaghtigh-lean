#!/usr/bin/env python3
"""lane130-10 genuine moonshots 267-269. Own code only, stdlib only.

267 prime-power local-obstruction depth scan (original equation).
268 norm-form near-miss census / Baker-separation gate.
269 Galois group of C19 stem polynomial f19 via Dedekind cycle types.
Each: pre-registered kill criterion, mutation, independent recomputation.
"""
from math import isqrt, gcd
from collections import Counter

def primes_upto(n):
    sieve=[True]*(n+1); out=[]
    for i in range(2,n+1):
        if sieve[i]:
            out.append(i)
            for j in range(i*i,n+1,i): sieve[j]=False
    return out

# ---------- 267: local prime-power obstruction ----------
def local_scan(shift=0):
    """Return (tested, empty_list). Equation x^2+x+1 = R_{2t}(y)+shift mod p^k,
    t=3..22, p<=43, p^k<=20000. y even imposed only at p=2 (CRT: mod odd
    prime power every residue is realised by an even y)."""
    tested=0; empty=[]
    for p in primes_upto(43):
        m=p
        while m<=20000:
            # freq of LHS values, and of R_{2t}(y) for all t simultaneously
            lhs=Counter((x*x+x+1)%m for x in range(m))
            rhs={t:Counter() for t in range(3,23)}
            ys=range(0,m,2) if p==2 else range(m)
            for y in ys:
                pw=1; s=0
                # s_i = R_i(y); record even i=2t, t=3..22 -> i=6..44
                for i in range(1,45):
                    s=(s+pw)%m; pw=pw*y%m
                    if i>=6 and i%2==0:
                        rhs[i//2][(s+shift)%m]+=1
            for t in range(3,23):
                tested+=1
                pairs=sum(lhs[v]*c for v,c in rhs[t].items() if v in lhs)
                if pairs==0: empty.append((t,p,m))
            if m>20000//p: break
            m*=p
    return tested, empty

def local_bruteforce_check():
    # independent direct double loop, small moduli, all t
    for m in (27,49,32,125):
        for t in range(3,23):
            cnt=0
            for y in range(m):
                if m==32 and y%2: continue
                r=sum(pow(y,i,m) for i in range(2*t))%m
                for x in range(m):
                    if (x*x+x+1)%m==r: cnt+=1
            assert cnt>0,(m,t)
    return True

# ---------- 268: norm near-miss census ----------
def near_miss(dshift=0, ymax=1000):
    """(2y^t)^2-(y-1)X^2=3y+1, X odd. Near miss: |D X^2-4y^{2t}|<=3y+1
    with value != -(3y+1) (exact solution), y>=100."""
    hits=[]; exact=[]; best=None
    for y in range(2,ymax+1,2):
        D=y-1+dshift; N=3*y+1
        for t in range(3,23):
            target=4*y**(2*t)
            x0=isqrt(target//D)
            for X in range(x0-3,x0+4):
                if X<=0 or X%2==0: continue
                val=D*X*X-target
                ratio=abs(val)/N
                if best is None or ratio<best[0]: best=(ratio,y,t,X,val)
                if val==-N: exact.append((y,t,X))
                elif abs(val)<=N and y>=100: hits.append((y,t,X,val))
    return hits,exact,best

def near_miss_bruteforce_check():
    # independent streaming brute X scan, small y,t only
    for y in range(2,22,2):
        D,N=y-1,3*y+1
        for t in range(3,7):
            target=4*y**(2*t); xlim=isqrt(target//D)+3
            mn=min(abs(D*X*X-target) for X in range(1,xlim+1,2))
            assert mn>N,(y,t,mn,N)
    return True

# ---------- 269: Galois group of f19 ----------
# f19(y)=1+4(y+...+y^37), degree 37 (prime). Dedekind: factor degrees mod p
# (p not dividing disc) = cycle type of Frobenius in Gal(f19/Q) <= S37.
def trim(a):
    a=list(a)
    while len(a)>1 and a[-1]==0: a.pop()
    return a
def pmul(a,b,p):
    r=[0]*(len(a)+len(b)-1)
    for i,ca in enumerate(a):
        if ca:
            for j,cb in enumerate(b): r[i+j]=(r[i+j]+ca*cb)%p
    return trim(r)
def pmod(a,f,p):
    a=[c%p for c in a]; inv=pow(f[-1],-1,p)
    while len(a)>=len(f) and not (len(a)==1 and a[0]==0):
        k=len(a)-len(f); c=a[-1]*inv%p
        for j in range(len(f)): a[k+j]=(a[k+j]-c*f[j])%p
        a=trim(a)
    return a
def ppowmod(a,e,f,p):
    r=[1]; a=pmod(a,f,p)
    while e:
        if e&1: r=pmod(pmul(r,a,p),f,p)
        a=pmod(pmul(a,a,p),f,p); e>>=1
    return r
def psub(a,b,p):
    n=max(len(a),len(b)); r=[0]*n
    for i in range(n):
        r[i]=((a[i] if i<len(a) else 0)-(b[i] if i<len(b) else 0))%p
    return trim(r)
def pgcd(a,b,p):
    a,b=trim([c%p for c in a]),trim([c%p for c in b])
    while not (len(b)==1 and b[0]==0):
        a,b=b,pmod(a,b,p)
    inv=pow(a[-1],-1,p)
    return trim([c*inv%p for c in a])
def pdiv_exact(a,b,p):
    # quotient, assuming b | a
    a=[c%p for c in a]; inv=pow(b[-1],-1,p); q=[0]*max(1,len(a)-len(b)+1)
    while len(a)>=len(b) and not (len(a)==1 and a[0]==0):
        k=len(a)-len(b); c=a[-1]*inv%p; q[k]=c
        for j in range(len(b)): a[k+j]=(a[k+j]-c*b[j])%p
        a=trim(a)
    assert len(a)==1 and a[0]==0, "not exact division"
    return trim(q)
def factor_degrees(f,p):
    """Distinct-degree factorisation; assumes f squarefree mod p.
    Returns sorted list of irreducible factor degrees."""
    # squarefree check
    df=trim([(i*f[i])%p for i in range(1,len(f))])
    if len(pgcd(f,df,p))>1: return None
    degs=[]; rem=f; x=[0,1]; h=x  # h = x^{p^d} mod rem, updated below
    d=0
    while len(rem)>1:
        d+=1
        if 2*d>len(rem)-1:
            degs.append(len(rem)-1); break
        h=ppowmod(h,p,rem,p) if d>1 else ppowmod(x,p,rem,p)
        g=pgcd(rem,psub(h,x,p),p)
        if len(g)>1:
            cnt=(len(g)-1)//d
            assert cnt*d==len(g)-1
            degs += [d]*cnt
            rem=pdiv_exact(rem,g,p)
            if len(rem)>1: h=pmod(h,rem,p)
    assert sum(degs)==len(f)-1,(degs,len(f)-1)
    return sorted(degs)

def galois_scan(coeff=4,pmax=3000):
    f=[1]+[coeff]*37
    witnesses={}
    for p in primes_upto(pmax):
        if p==2 or coeff%p==0: continue
        degs=factor_degrees(f,p)
        if degs is None: continue
        if degs==[37] and 'cycle37' not in witnesses: witnesses['cycle37']=(p,degs)
        # transposition obtainable by powering: exactly one 2-cycle,
        # all other cycles odd length
        if degs.count(2)==1 and all(d%2==1 for d in degs if d!=2) \
           and 'transp' not in witnesses:
            witnesses['transp']=(p,degs)
        if len(witnesses)==2: break
    return witnesses

def galois_recheck(p,coeff=4):
    """Independent: degrees from gcd(f, x^{p^d}-x) computed mod f directly
    (no remainder reduction), d=1..18; leftover degree is one factor or
    product of equal-degree factors >18 (only possible: irreducible 37)."""
    f=[1]+[coeff]*37; x=[0,1]; degs=[]; seen=0
    h=x
    for d in range(1,19):
        h=ppowmod(h,p,f,p)
        g=pgcd(f,psub(h,x,p),p)
        # factors of degree dividing d; subtract those already counted
        total=len(g)-1
        already=sum(dd for dd in degs if d%dd==0)
        newdeg=total-already
        assert newdeg%d==0,(p,d,total,already)
        degs += [d]*(newdeg//d); seen+=newdeg
    leftover=37-seen
    if leftover: degs.append(leftover)
    return sorted(degs),'direct-frobenius-gcd'

import os
PART=os.environ.get('PART','all')
if __name__=='__main__':
    if PART in ('all','267'):
     pass
    # 267
    tested,empty=local_scan()
    tested_m,empty_m=local_scan(shift=1)
    assert local_bruteforce_check()
    print(f"267 tested={tested} empty={empty} mutation_shift1_empty={len(empty_m)} "
          f"bruteforce_check=PASS verdict={'LIVE' if empty else 'KILLED'}")
    # 268
    hits,exact,best=near_miss()
    hits_m,exact_m,best_m=near_miss(dshift=2)
    assert near_miss_bruteforce_check()
    print(f"268 near_misses_y>=100={hits} exact_solutions={exact} "
          f"best_ratio={best[0]:.3f} at y={best[1]} t={best[2]} val={best[4]} "
          f"mutation_D+2_hits={len(hits_m)} bruteforce_check=PASS "
          f"verdict={'KILLED' if hits else 'SURVIVES_CENSUS_BLOCKED'}")
    # 269
    w=galois_scan()
    print(f"269 witnesses={w}")
    for k,(p,degs) in w.items():
        degs2,how=galois_recheck(p)
        assert degs2==degs,(k,p,degs,degs2)
        print(f"269 recheck {k} p={p} degs={degs} via={how} MATCH")
    wm=galois_scan(coeff=5,pmax=300)
    print(f"269 mutation_coeff5_witnesses={wm}")
    verdict269='LIVE_S37' if len(w)==2 else 'INCONCLUSIVE'
    print(f"269 verdict={verdict269}")
    print(f"RESULT lane130_10_moonshots m267={'LIVE' if empty else 'KILLED'} "
          f"m268={'KILLED' if hits else 'SURVIVES_CENSUS_BLOCKED'} "
          f"m269={verdict269} closes=0 delta_paid=t9_only promotions=0 EXIT:0")
