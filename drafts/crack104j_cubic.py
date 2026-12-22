#!/usr/bin/env python3
"""Moonshot226 test: Branch-B cubic reciprocity lock.

Hypothetical H2 solution, Branch B: y even, y=2 mod 9 (so y=2 mod 18),
t odd, 3 not | t (prime divisors of t are 1 mod 6).
alpha = x - omega in Z[omega], omega^2+omega+1=0, N(alpha)=R_{2t}(y),
v3(N)=1, alpha = lambda * alpha1' , lambda=1-omega,
alpha1' = ((2x+1)+(x-1)omega)/3, x=1 mod 3.
alpha1 = u * alpha1' primary associate (u unit, determined by x mod 9).
Claim: (y/alpha1)_3 = 1  [each prime pi|alpha1: ord_p(y) | 2t, 3∤2t,
  so y is a cube mod pi], hence by cubic reciprocity (both primary,
  coprime, coprime to 3) (alpha1/y)_3 = 1.
RHS depends only on y, x mod 9 (unit u), and for each prime power
q^e||y the bit x=0 or x=-1 mod q^e (forced: x(x+1)=0 mod y, coprime).
Enumerate y=2 mod 18, patterns, x9 in {1,4,7}; compute (alpha1/y)_3
exactly in Eisenstein arithmetic; count y with NO admissible pattern.
"""
from itertools import product
from math import gcd

# Eisenstein a+b*omega, omega^2 = -1-omega
def emul(A,B):
    a,b=A; c,d=B
    return (a*c-b*d, a*d+b*c-b*d)
def epow(A,n,mod=None):
    R=(1,0)
    while n:
        if n&1: R=emul(R,A)
        A=emul(A,A); n>>=1
        if mod: R=(R[0]%mod,R[1]%mod); A=(A[0]%mod,A[1]%mod)
    return R
UNITS=[(1,0),(-1,0),(0,1),(0,-1),(-1,-1),(1,1)]  # 1,-1,w,-w,w^2,-w^2

def primary_unit(x9):
    a=(2*x9+1)//3; b=(x9-1)//3
    for u in UNITS:
        A,B=emul(u,(a,b))
        if A%3==2 and B%3==0:
            return u
    raise AssertionError

def factorize(n):
    f={}; d=2
    while d*d<=n:
        while n%d==0: f[d]=f.get(d,0)+1; n//=d
        d+=1 if d==2 else 2
    if n>1: f[n]=f.get(n,0)+1
    return f

def symbol_alpha1_over_y(y, bits, x9):
    """Return exponent s in Z/3 with (alpha1/y)_3 = omega^s.
    bits: dict q->0/1, x = 0 or -1 mod q^e."""
    u=primary_unit(x9)
    s=0
    for q,e in factorize(y).items():
        xq = 0 if bits[q]==0 else q-1  # x mod q
        # alpha1 mod q = u*((2x+1)+(x-1)omega)/3  in (Z/q)[omega]
        inv3=pow(3,-1,q)
        A=((2*xq+1)*inv3)%q; B=((xq-1)*inv3)%q
        alpha1=emul(u,(A,B)); alpha1=(alpha1[0]%q,alpha1[1]%q)
        if q%3==2:
            # inert: prime element q, Norm=q^2; symbol^e
            val=epow(alpha1,(q*q-1)//3,mod=q)
            # val must be 1, omega, or omega^2=(-1,-1)
            table={(1,0):0,(0,1):1,(q-1,q-1):2}
            assert val in table, (y,q,val)
            s=(s+e*table[val])%3
        elif q%3==1:
            # split: two primes above q; maps omega->r, omega->r^2=-1-r
            r=next(r for r in range(q) if (r*r+r+1)%q==0)
            for rr in (r, (-1-r)%q):
                aval=(alpha1[0]+alpha1[1]*rr)%q
                val=pow(aval,(q-1)//3,q)
                table={1:0, rr:1, (rr*rr)%q:2}
                assert val in table, (y,q,val)
                s=(s+e*table[val])%3
        else:
            raise AssertionError("3|y in Branch B")
    return s

def main():
    YMAX=5000
    total=0; eliminated=[]; restricted=0; examples=[]
    pat_total=0; pat_admissible=0
    for y in range(2,YMAX+1):
        if y%18!=2: continue
        total+=1
        qs=sorted(factorize(y))
        admissible=[]
        for bits_tuple in product([0,1],repeat=len(qs)):
            bits=dict(zip(qs,bits_tuple))
            for x9 in (1,4,7):
                pat_total+=1
                if symbol_alpha1_over_y(y,bits,x9)==0:
                    pat_admissible+=1
                    admissible.append((bits_tuple,x9))
        if not admissible:
            eliminated.append(y)
        elif len(admissible)<3*2**len(qs):
            restricted+=1
            if len(examples)<8:
                examples.append((y,qs,admissible))
    print(f"y=2 mod 18, y<={YMAX}: total={total}")
    print(f"patterns (bits,x9) total={pat_total} admissible(symbol=1)={pat_admissible}")
    print(f"y eliminated (no admissible pattern): {len(eliminated)} {eliminated[:30]}")
    print(f"y with some but not all patterns admissible: {restricted}")
    for y,qs,adm in examples:
        print(f"  y={y} prime factors={qs} admissible={adm}")
    # sanity: symbol values distribution for first y
    from collections import Counter
    c=Counter()
    for y in range(2,2000):
        if y%18!=2: continue
        qs=sorted(factorize(y))
        for bt in product([0,1],repeat=len(qs)):
            for x9 in (1,4,7):
                c[symbol_alpha1_over_y(y,dict(zip(qs,bt)),x9)]+=1
    print("symbol exponent distribution y<2000:",dict(c))
    # Combined with mod-27: t=1 mod 6 => t mod 18 in {1,7,13};
    # R_{2t}(y) mod 27 (y-1 invertible mod 27) forces x mod 9 or is impossible.
    tot=mod27dead=cubic_extra=both_live=0
    for y in range(2,YMAX+1):
        if y%18!=2: continue
        qs=sorted(factorize(y)); adm_x9=set()
        for bt in product([0,1],repeat=len(qs)):
            for x9 in (1,4,7):
                if symbol_alpha1_over_y(y,dict(zip(qs,bt)),x9)==0:
                    adm_x9.add(x9)
        for tc in (1,7,13):
            tot+=1
            R=((pow(y,2*tc,27)-1)*pow(y-1,-1,27))%27
            xs={x%9 for x in range(27) if (x*x+x+1)%27==R}
            if not xs: mod27dead+=1
            elif not (xs & adm_x9): cubic_extra+=1
            else: both_live+=1
    print(f"(y,t mod 18) combos={tot} mod27-dead={mod27dead} "
          f"cubic-extra-dead={cubic_extra} live={both_live}")

if __name__=="__main__":
    main()
