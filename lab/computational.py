#!/usr/bin/env python3
"""Computational exploration of Goormaghtigh conjecture.
Sanity / hypothesis generation ONLY -- bounded search is not a proof.
"""
import time, math, random, json
from collections import Counter, defaultdict

def R(x,n): return sum(x**i for i in range(n))
def R_fast(x,n): return (x**n-1)//(x-1) if x!=1 else n

out={}
t0=time.time()

# 1. Known solutions + definition sanity
checks={
 "R5(2)":R(2,5),"R3(5)":R(5,3),"R13(2)":R(2,13),"R3(90)":R(90,3),
 "R3(3)":R(3,3),"R2(12)":R(12,2),
}
assert checks["R5(2)"]==checks["R3(5)"]==31
assert checks["R13(2)"]==checks["R3(90)"]==8191
assert checks["R3(3)"]==checks["R2(12)"]==13  # excluded: length 2
# monotonicity sanity: R_n strictly increasing in each arg (x>=2,n>=3 grid)
mono=all(R(x,n)<R(x+1,n) and R(x,n)<R(x,n+1) for x in range(2,200) for n in range(3,30))
# same value+same length => same base; same base => same length (grid)
out['known']=checks; out['monotone_grid']=mono
print("1 known:",checks,"monotone grid:",mono,flush=True)

# 2a. Complete search: ALL collisions with value <= 10^18.
#  - both lengths >=4: hash every such repunit <=1e18
#  - one length =3, other >=4: discriminant test 4N-3 = (2z+1)^2 on every >=4 repunit
#  - both length 3, distinct bases: impossible, R3 strictly increasing (checked on grid;
#    algebraically x^2+x+1 strictly monotone for x>=0). No enumeration of 1e9 bases needed.
# This is complete for value<=1e18 given monotonicity of R3.
BOUND=10**18
ts=time.time()
seen={}          # value -> (base,length) for length>=4
collisions=[]    # (value, (x,m),(y,n))
count_ge4=0; count_by_len=Counter(); max_base_by_len={}
disc_hits=[]
x=2
# iterate length>=4: for each length, bases while R<=BOUND. R_n(x) > x^(n-1).
n=4
while R_fast(2,n)<=BOUND:
    # binary search max base
    lo,hi=2,int(BOUND**(1/(n-1)))+2
    while lo<hi:
        mid=(lo+hi+1)//2
        if R_fast(mid,n)<=BOUND: lo=mid
        else: hi=mid-1
    max_base_by_len[n]=lo
    for base in range(2,lo+1):
        v=R_fast(base,n); count_ge4+=1; count_by_len[n]+=1
        if v in seen and seen[v][0]!=base:
            collisions.append((v,seen[v],(base,n)))
        else:
            seen.setdefault(v,(base,n))
        # length-3 partner?
        d=4*v-3; s=math.isqrt(d)
        if s*s==d and s%2==1:
            z=(s-1)//2
            if z>=2 and z!=base and R(z,3)==v:
                disc_hits.append((v,(base,n),(z,3)))
    n+=1
t_search=time.time()-ts
# count of length-3 repunits <=BOUND (not enumerated): max base
lo3=int(math.isqrt(BOUND))+1
while R_fast(lo3,3)>BOUND: lo3-=1
while R_fast(lo3+1,3)<=BOUND: lo3+=1
out['search_1e18']={'bound':BOUND,'ge4_count':count_ge4,'by_len':dict(count_by_len),
  'max_base_by_len':max_base_by_len,'len3_count_not_enumerated':lo3-1,'len3_max_base':lo3,
  'total_repunits_le_bound':count_ge4+lo3-1,
  'collisions_ge4_ge4':collisions,'collisions_ge4_len3':disc_hits,'seconds':round(t_search,2)}
print(f"2a value<={BOUND}: ge4 enumerated={count_ge4} by_len={dict(count_by_len)} "
      f"len3 count={lo3-1} (max base {lo3}, via discriminant, not enumerated)")
print(f"   collisions ge4/ge4={collisions}  ge4/len3={disc_hits}  time={t_search:.2f}s",flush=True)

# 2b. Length extension: small bases, long lengths. Hash R_n(x), 2<=x<=100, 3<=n<=2000,
# plus discriminant (len3 partner) test on each. Values up to ~4000 digits.
ts=time.time(); seen2={}; coll2=[]; disc2=[]; cnt2=0
for base in range(2,101):
    v=R(base,3)
    for nn in range(3,2001):
        if nn>3: v=v*base+1  # R_{n}(x)=x*R_{n-1}(x)+1? check: x*(1+..+x^{n-2})+1 = 1+x+..+x^{n-1} yes
        cnt2+=1
        if v in seen2 and seen2[v][0]!=base: coll2.append((str(v)[:30],seen2[v],(base,nn)))
        else: seen2.setdefault(v,(base,nn))
        if nn>=4:
            d=4*v-3; s=math.isqrt(d)
            if s*s==d and s%2==1:
                z=(s-1)//2
                if z>=2 and z!=base: disc2.append((v if v<10**30 else str(v)[:30]+'...',(base,nn),(z,3)))
t2=time.time()-ts
out['small_base_long']={'bases':'2..100','lengths':'3..2000','count':cnt2,
  'collisions':coll2,'len3_partners':[(str(a),b,c) for a,b,c in disc2],'seconds':round(t2,2),
  'max_digits':len(str(R_fast(100,2000)))}
print(f"2b bases 2..100 lengths 3..2000: count={cnt2} collisions={coll2} len3_partners={disc2} time={t2:.2f}s",flush=True)

# 2c. Base-2 long: R_n(2)=2^n-1, n<=100000, len3 discriminant test only (fast isqrt on 30k-digit)
ts=time.time(); hits=[]
for nn in range(4,100001):
    v=(1<<nn)-1; d=4*v-3; s=math.isqrt(d)
    if s*s==d: hits.append(nn)
out['base2_len3']={'n_range':'4..100000','hits_n':hits,'seconds':round(time.time()-ts,2)}
print(f"2c R_n(2) has len3 partner for n in 4..100000: n={hits} time={time.time()-ts:.2f}s",flush=True)

# ---------- factoring: deterministic Miller-Rabin (<3.3e24 bases set) + Pollard rho ----------
def is_prime(n):
    if n<2: return False
    for p in [2,3,5,7,11,13,17,19,23,29,31,37]:
        if n%p==0: return n==p
    d=n-1; r=0
    while d%2==0: d//=2; r+=1
    for a in [2,3,5,7,11,13,17,19,23,29,31,37]:
        x=pow(a,d,n)
        if x in (1,n-1): continue
        for _ in range(r-1):
            x=x*x%n
            if x==n-1: break
        else: return False
    return True
def pollard(n):
    if n%2==0: return 2
    if n%3==0: return 3
    while True:
        c=random.randrange(1,n); x=random.randrange(0,n); y=x; d=1
        while d==1:
            x=(x*x+c)%n; y=(y*y+c)%n; y=(y*y+c)%n
            d=math.gcd(abs(x-y),n)
        if d!=n: return d
def factor(n,acc=None):
    if acc is None: acc=Counter()
    if n==1: return acc
    if is_prime(n): acc[n]+=1; return acc
    d=pollard(n); factor(d,acc); factor(n//d,acc); return acc

def mult_order(x,p):
    # order of x mod p, p prime not dividing x
    phi=p-1; ord_=phi; f=factor(phi)
    for q,e in f.items():
        while ord_%q==0 and pow(x,ord_//q,p)==1: ord_//=q
    return ord_

# 3. Prime-divisor structure, n>=12 (manuscript thm:repunit: some prime with v_p in {1,2})
random.seed(1)
ts=time.time()
samples=0; thm_fail=[]; minval_counter=Counter(); three_full=[]
ord_stats=Counter(); exceptions=[]; prim_exists=0; prim_absent=[]
small_order_examples=[]
for nn in range(12,41):
    for base in range(2,61):
        v=R_fast(base,nn); fac=factor(v); samples+=1
        assert math.prod(p**e for p,e in fac.items())==v
        minv=min(fac.values()); minval_counter[minv]+=1
        if minv>=3: three_full.append((base,nn,dict(fac)))
        if not any(e in (1,2) for e in fac.values()): thm_fail.append((base,nn))
        has_prim=False
        for p,e in fac.items():
            o=mult_order(base,p)
            assert nn%o==0, (base,nn,p,o)   # order always divides n
            if o==nn:
                has_prim=True; ord_stats['ord=n (primitive)']+=1
                assert (p-1)%nn==0          # then n | p-1
            elif nn%p==0 or (p-1)%1==0:
                # non-primitive: record whether p | n (the standard exceptional case)
                if nn%p==0: ord_stats['ord<n, p|n']+=1
                else:
                    ord_stats['ord<n, p not| n']+=1
                    exceptions.append((base,nn,p,e,o))
            if o<nn and len(small_order_examples)<12:
                small_order_examples.append((base,nn,p,e,o, 'p|n' if nn%p==0 else 'p∤n'))
        if has_prim: prim_exists+=1
        else: prim_absent.append((base,nn))
t3=time.time()-ts
out['prime_structure']={'range':'n=12..40, x=2..60','samples':samples,
  'thm_repunit_failures':thm_fail,'three_full':three_full,
  'min_valuation_counter':dict(minval_counter),
  'order_stats':dict(ord_stats),'nonprimitive_p_not_div_n':exceptions[:20],
  'nonprimitive_p_not_div_n_count':len(exceptions),
  'primitive_prime_divisor_present':prim_exists,'absent':prim_absent,
  'small_order_examples':small_order_examples,'seconds':round(t3,2)}
print(f"3 n=12..40 x=2..60 samples={samples} thm_fail={thm_fail} min_vp={dict(minval_counter)}")
print(f"   order stats={dict(ord_stats)} nonprim p∤n count={len(exceptions)} ex={exceptions[:5]}")
print(f"   primitive divisor present {prim_exists}/{samples}, absent={prim_absent} time={t3:.2f}s",flush=True)

# 3b. Wider thm check: n=12..200, x=2..20 (factoring bigger numbers; cap value digits)
ts=time.time(); s2=0; fail2=[]; minv2=Counter()
for nn in range(12,201):
    for base in range(2,21):
        v=R_fast(base,nn); fac=factor(v); s2+=1
        minv2[min(fac.values())]+=1
        if min(fac.values())>=3: fail2.append((base,nn))
out['thm_wide']={'range':'n=12..200,x=2..20','samples':s2,'failures':fail2,
                 'min_vp':dict(minv2),'seconds':round(time.time()-ts,2)}
print(f"3b thm wide n=12..200 x=2..20 samples={s2} failures={fail2} min_vp={dict(minv2)} time={time.time()-ts:.2f}s",flush=True)

# 3c. Nagell-Ljunggren perfect powers sanity: known (3,5,121=11^2),(7,4,400=20^2),(18,3,343=7^3)
print("3c NL known:",R(3,5),R(7,4),R(18,3),flush=True)

# 4. Elementary lemmas: exhaustive/random verification
random.seed(42); lem={}
# L1 R_n(x) mod (x-1) = n mod (x-1); gcd(R_n(x),x-1)=gcd(n,x-1)
lem['L1_mod_gcd']=all(R_fast(x,n)%(x-1)==n%(x-1) and math.gcd(R_fast(x,n),x-1)==math.gcd(n,x-1)
    for x in range(2,300) for n in range(3,60))
# L2 d|n => R_d(x)|R_n(x); also gcd(R_m,R_n)=R_gcd(m,n) if... check formula gcd = R_d or ... 
#    Known: gcd(R_m(x),R_n(x)) = R_gcd(m,n)(x) if both m/d,n/d odd? test raw
gcd_cases=Counter()
for x in range(2,60):
    for m in range(3,40):
        for n in range(3,40):
            g=math.gcd(R_fast(x,m),R_fast(x,n)); d=math.gcd(m,n)
            gcd_cases[(g==R_fast(x,d), (m//d)%2, (n//d)%2)]+=1
lem['L2_divides']=all(R_fast(x,n)%R_fast(x,d)==0 for x in range(2,100) for d in range(2,30) for n in range(d,90,d))
lem['gcd_cases(eq_Rgcd, m/d odd?, n/d odd?)']={str(k):v for k,v in sorted(gcd_cases.items())}
# L3 parity: x even => R odd; x odd => R parity = n parity
lem['L3_parity']=all((R_fast(x,n)%2==1) if x%2==0 else (R_fast(x,n)%2==n%2)
    for x in range(2,200) for n in range(3,50))
# L4 bounds: x^(n-1) < R_n(x) < x^(n-1)*x/(x-1) <= 2x^(n-1); also (x+? ) R_n(x)<(x+1)^(n-1) for n>=3?
lem['L4_bounds']=all(x**(n-1)<R_fast(x,n)<2*x**(n-1) and R_fast(x,n)<(x+1)**(n-1)
    for x in range(2,200) for n in range(3,40))
# L5 even length: n even => (x+1)|R_n(x); n=2k: R_n = R_k(x)*(x^k+1); both even lengths => value composite with... 
lem['L5_even']=all(R_fast(x,2*k)==R_fast(x,k)*(x**k+1) and R_fast(x,2*k)%(x+1)==0
    for x in range(2,100) for k in range(2,25))
# L6 len3: 4R3(x)-3=(2x+1)^2; x^2<R3<(x+1)^2 (never square); R3(x) mod small
lem['L6_len3']=all(4*R(x,3)-3==(2*x+1)**2 and x*x<R(x,3)<(x+1)**2 for x in range(2,10000))
# L7 R_n(x) mod x =1, mod x^2 = 1+x; R_n(x) mod (x+1) = 1 if n odd, 0 if n even
lem['L7_mods']=all(R_fast(x,n)%x==1 and R_fast(x,n)%(x*x)==1+x and
    R_fast(x,n)%(x+1)==(1 if n%2 else 0) for x in range(2,200) for n in range(3,50))
# L8 if R_m(x)=R_n(y), x>y then m<n and size sandwich y^(n-1)<... check on known + near misses:
#    ratio bound: x^(m-1) < y^(n-1)*y/(y-1) etc. (statement check only)
# L9 prime divisor: p|R_n(x), p∤n => ord=n, n|p-1 (verified in §3 asserts); p|R_n(x) => p∤x
lem['L9_p_not_div_x']=all(R_fast(x,n)%p!=0 for x in range(2,100) for n in range(3,30)
    for p in factor(x))
# L10 gap: consecutive bases same length ratio; R_n(x+1)-R_n(x) grows; tube sanity:
#    For fixed n, R_n(x) strictly between x^(n-1) and (x+1)^(n-1)? (L4) => length determined by size vs base
out['lemmas']=lem
print("4 lemmas:",json.dumps(lem,indent=1),flush=True)

out['total_seconds']=round(time.time()-t0,2)
with open('output.json','w') as f: json.dump(out,f,indent=1,default=str)
print("TOTAL",out['total_seconds'],"s; wrote output.json")
