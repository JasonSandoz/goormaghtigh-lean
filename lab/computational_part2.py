#!/usr/bin/env python3
"""Part 2: prime-divisor structure + elementary lemmas.
Factoring is budget-bounded: trial division to 10^6, then Miller-Rabin on residual.
Samples whose residual is composite with no small factor are marked INCOMPLETE
(excluded from full-factorization stats) rather than hanging in Pollard rho.
For thm:repunit (some p with v_p in {1,2}) a single small prime divisor with
valuation 1 or 2 already verifies the sample -- full factorization not needed.
"""
import time, math, json
from collections import Counter
from sympy import primerange, isprime

def R(x,n): return (x**n-1)//(x-1)
PRIMES=list(primerange(2,10**6))
out={}

def trial_factor(v):
    fac=Counter(); r=v
    for p in PRIMES:
        if p*p>r: break
        while r%p==0: fac[p]+=1; r//=p
        if r==1: break
    return fac,r

def mult_order(x,p):
    # factor p-1 by trial division (p may be large prime ~1e30; p-1 smooth part only)
    phi=p-1; ord_=phi; r=phi; fac=Counter()
    for q in PRIMES:
        if q*q>r: break
        while r%q==0: fac[q]+=1; r//=q
    if r>1:
        if isprime(r): fac[r]+=1
        else: return None  # cannot certify order cheaply
    for q in fac:
        while ord_%q==0 and pow(x,ord_//q,p)==1: ord_//=q
    return ord_

# 3. n=12..40, x=2..60
ts=time.time(); samples=0; thm_verified=0; thm_unresolved=[]; thm_fail=[]
complete=0; incomplete=[]
ord_stats=Counter(); nonprim_ex=[]; prim_present=0; prim_absent_complete=[]
minv_complete=Counter(); small_order=[]
for nn in range(12,41):
    for base in range(2,61):
        v=R(base,nn); samples+=1
        fac,r=trial_factor(v)
        # thm check via any found prime valuation 1/2 (residual prime counts too)
        vals=list(fac.values())
        residual_prime = (r>1 and isprime(r))
        if residual_prime: vals.append(1)
        if any(e in (1,2) for e in vals): thm_verified+=1
        elif r==1: thm_fail.append((base,nn,dict(fac)))   # fully factored, all v>=3: counterexample
        else: thm_unresolved.append((base,nn))
        # complete factorization?
        if r==1 or residual_prime:
            complete+=1
            full=dict(fac)
            if residual_prime: full[r]=full.get(r,0)+1
            assert math.prod(p**e for p,e in full.items())==v
            minv_complete[min(full.values())]+=1
            has_prim=False; ord_unknown=False
            for p,e in full.items():
                o=mult_order(base,p)
                if o is None: ord_stats['order unknown (p-1 hard)']+=1; ord_unknown=True; continue
                assert nn%o==0,(base,nn,p,o)
                if o==nn:
                    has_prim=True; ord_stats['ord=n primitive']+=1
                    assert (p-1)%nn==0
                elif nn%p==0: ord_stats['ord<n, p|n']+=1
                else:
                    ord_stats['ord<n, p∤n']+=1; nonprim_ex.append((base,nn,p,e,o))
                if o<nn and len(small_order)<15:
                    small_order.append((base,nn,p,e,o,'p|n' if nn%p==0 else 'p∤n'))
            if has_prim: prim_present+=1
            elif not ord_unknown: prim_absent_complete.append((base,nn,full))
        else:
            incomplete.append((base,nn,len(str(r))))
t3=time.time()-ts
out['prime_structure']={'range':'n=12..40,x=2..60','samples':samples,
 'thm_verified_by_small_factor':thm_verified,'thm_failures':thm_fail,'thm_unresolved':thm_unresolved,
 'complete_factorization':complete,'incomplete_count':len(incomplete),'incomplete_examples':incomplete[:10],
 'min_vp_complete':dict(minv_complete),'order_stats_complete_only':dict(ord_stats),
 'nonprimitive_p_not_div_n':nonprim_ex,'primitive_present_complete':prim_present,
 'primitive_absent_complete':[(a,b) for a,b,_ in prim_absent_complete],
 'small_order_examples':small_order,'seconds':round(t3,2)}
print(f"3 samples={samples} thm_verified={thm_verified} fail={thm_fail} unresolved={thm_unresolved}")
print(f"  complete={complete} incomplete={len(incomplete)} min_vp={dict(minv_complete)}")
print(f"  orders={dict(ord_stats)} nonprim_p∤n={nonprim_ex}")
print(f"  primitive present {prim_present}/{complete} absent={[(a,b) for a,b,_ in prim_absent_complete]} time={t3:.1f}s",flush=True)

# 3b wide thm: n=12..200 x=2..20, small-factor verification only
ts=time.time(); s2=0; ver2=0; fail2=[]; unres2=[]
for nn in range(12,201):
    for base in range(2,21):
        v=R(base,nn); s2+=1
        fac,r=trial_factor(v); vals=list(fac.values())
        if r>1 and isprime(r): vals.append(1)
        if any(e in (1,2) for e in vals): ver2+=1
        elif r==1: fail2.append((base,nn))
        else: unres2.append((base,nn))
out['thm_wide']={'range':'n=12..200,x=2..20','samples':s2,'verified':ver2,
 'failures':fail2,'unresolved':unres2,'seconds':round(time.time()-ts,2)}
print(f"3b samples={s2} verified={ver2} fail={fail2} unresolved={unres2} time={time.time()-ts:.1f}s",flush=True)

# 3c: how often is R_n(x) 3-full for small n<12 (contrast; NL solutions are 3-full/squares)
for nn in range(3,12):
    tf=[]
    for base in range(2,201):
        v=R(base,nn); fac,r=trial_factor(v)
        if (r==1 or isprime(r)) and all(e>=2 for e in list(fac.values())+([1] if r>1 else [])) and r==1:
            tf.append(base)
    print(f"3c n={nn}: fully-factored all-v>=2 (square-ish) bases<=200: {tf}",flush=True)
print("3c NL known R3(18),R4(7),R5(3) =",R(18,3),R(7,4),R(3,5),flush=True)

# 4 elementary lemmas
lem={}
lem['L1_mod_gcd']=all(R(x,n)%(x-1)==n%(x-1) and math.gcd(R(x,n),x-1)==math.gcd(n,x-1)
    for x in range(2,300) for n in range(3,60))
lem['L2_dvd']=all(R(x,n)%R(x,d)==0 for x in range(2,100) for d in range(2,30) for n in range(d,90,d))
gcd_cases=Counter()
for x in range(2,60):
    for m in range(3,40):
        for nn in range(3,40):
            g=math.gcd(R(x,m),R(x,nn)); d=math.gcd(m,nn)
            # candidate: g = R_d(x) if m/d,n/d both odd else gcd(R_d,?) -- record g/R_d or g
            gcd_cases[(g==R(x,d), g==math.gcd(R(x,d),2) if False else None,(m//d)%2,(nn//d)%2)]+=1
lem['gcd_eq_Rgcd_by_parity']={str(k):v for k,v in sorted(gcd_cases.items(),key=str)}
# refined gcd formula test: gcd(R_m,R_n)= R_d if both quotients odd; = gcd(R_d, x+1?) hmm test = 1 or 2 cases
ref=Counter()
for x in range(2,80):
    for m in range(3,50):
        for nn in range(3,50):
            g=math.gcd(R(x,m),R(x,nn)); d=math.gcd(m,nn)
            if (m//d)%2 and (nn//d)%2: ref[('both odd',g==R(x,d))]+=1
            else: ref[('else',g, x%2)]+=1
lem['gcd_refined']={str(k):v for k,v in sorted(ref.items(),key=str)}
lem['L3_parity']=all((R(x,n)%2==1) if x%2==0 else (R(x,n)%2==n%2)
    for x in range(2,200) for n in range(3,50))
lem['L4_bounds']=all(x**(n-1)<R(x,n)<2*x**(n-1) and R(x,n)<(x+1)**(n-1)
    for x in range(2,200) for n in range(3,40))
lem['L5_even']=all(R(x,2*k)==R(x,k)*(x**k+1) and R(x,2*k)%(x+1)==0
    for x in range(2,100) for k in range(2,25))
lem['L6_len3']=all(4*R(x,3)-3==(2*x+1)**2 and x*x<R(x,3)<(x+1)**2 for x in range(2,10000))
lem['L7_mods']=all(R(x,n)%x==1 and R(x,n)%(x*x)==1+x and R(x,n)%(x+1)==(1 if n%2 else 0)
    for x in range(2,200) for n in range(3,50))
lem['L8_recurrence']=all(R(x,n+1)==x*R(x,n)+1==R(x,n)+x**n for x in range(2,100) for n in range(3,40))
lem['L9_mul_formula']=all((x-1)*R(x,n)==x**n-1 for x in range(2,200) for n in range(3,40))
# both lengths even: R_{2a}(x)=R_a(x)(x^a+1), each factor >1 => composite; value mod 4 cases
mod4=Counter((x%4,(2*k)%4,R(x,2*k)%4) for x in range(2,200) for k in range(2,20))
lem['even_len_mod4']={str(k):v for k,v in sorted(mod4.items())}
out['lemmas']=lem
print("4 lemmas:",json.dumps(lem,indent=1))
with open('output_part2.json','w') as f: json.dump(out,f,indent=1,default=str)
print("wrote output_part2.json")
