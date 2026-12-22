# Lane-next moonshot — CRT forced-factorisation v-first at C19: KILLED

Verdict: **KILLED** for the pre-registered space below (exact script
embedded at end, run from `/tmp`, EXIT:0, 44.1s). Not progress: H2
OPEN, C19 span **5/6 → 5/6**, gap `c5+c6=1` still missing,
`delta_paid=0, closes=0, GRH=1`. No commit/push, no local Lean;
only this file written in-repo. (Script's `isoUsed=1` print is the
stale export label in `crack33.build_base`; STATUS lane123-1 has C19
iso DISCHARGED, kerDim=6 — nothing here depends on iso.)

## The idea (genuinely new mechanism)

Pool = known φ=0 divisor pairs `(u_i,v_i)`, `u_i | v_i²−f₁₉`,
`f₁₉=1+4y+…+4y³⁷`: D0 `(y,1)`, Φ₅, Φ₇, Φ₃₅ (all `v=1+2y`),
D14 `(Φ₁₄, 1+2y²+2y⁴)`, crack20 (deg 7). Degrees 1,4,6,24,6,7.
(C25 was dropped during scouting: `u_C25 = u_crack20·Φ₇` exactly,
so it is not coprime to the pool and adds no CRT freedom.)

For a subset S of total degree D∈[18,28] and sign choices εᵢ, CRT
over ℚ[y] gives rational `v₀`, deg<D, with `v₀ ≡ εᵢvᵢ (mod uᵢ)`.
Hence `U=∏_{i∈S}uᵢ` **forced-divides** `v₀²−f₁₉`. Lattice shifts
`v=v₀+Uq`, q ternary deg≤3, preserve the forcing. Factor `v²−f₁₉`
exactly (PARI, scaled `V²−L²f₁₉`, V=Lv): the cofactor
`(v²−f₁₉)/U` has degree ≈2deg v−D, far below 37, so it has a
genuinely elevated chance to split; every non-forced factor u
(any degree) gives a rational divisor class D_u, and φ(D_u)=1
would be the missing generator. This is not a v-coefficient box
(239–241, 245: v here is CRT-constructed, rational, large-height,
factorisation forced), not CF/infrastructure (243), not
saturation (244), not 246–249. Grep of `drafts/moonshot*.md` for
CRT/forced-factorisation: no prior lane.

Pre-registered criterion: LIVE iff some non-forced factor has
φ=c5+c6=1 — deg≤18 scored by full `Slice.coords_of_beta` kernel
coords; deg>18 inferred from `div(X−v)=0`, Σeᵢφᵢ=0 (φ(D0)=0),
validated on every trial with all factors deg≤18. KILLED for
this space iff none. Controls asserted in-run: pool `uᵢ|vᵢ²−f₁₉`
exact and φ(pool)=0; annihilator exactly `[[0,0,0,0,1,1]]`;
CRT congruences exact for every trial; mutation `v₀+1` breaks
forced divisibility; every forced uᵢ present in GP factorisation
of every trial; relation Σeᵢφᵢ=0 on all 32 all-deg≤18 trials.

## Result

8,852 distinct v. In 8,820 trials the cofactor is a single
irreducible factor of degree >18, so φ is forced to 0 by the
relation (forced factors all φ=0) — the structural weakness:
forcing D≈18–28 degrees still leaves a cofactor that almost
never splits further. Only 32 trials split fully into deg≤18
factors, yielding just **15 distinct non-forced factors**
(degrees 16×1, 17×2, 18×12; several with rational coefficients,
denominators 3,4,9,17²,43²,103² — genuine large-height divisors
outside every searched box), **all φ=0**. Raising: 0.

Ceiling: kills only this pool/subset/sign/q space. A larger pool
of φ=0 pairs (the scarce resource — scouting: v linear/quadratic/
cubic, 3,430 values, yielded only Φ₅,Φ₇ as small factors; constant
v=s odd ≤1999 yielded none) or q of larger degree/height could
revive it, but cofactor-split rate here (32/8852 fully split,
0/15 φ=1) prices that revival as poor. Span, saturation,
Coleman, delta_class debts unchanged.

```
RESULT lane_next_moonshot mechanism=CRT_forced_factorisation pool=6 subsets_D18_28_signs_qternary_deg3 trials=8852 split_trials=8852 nonforced_instances=8850 distinct_nonforced_deg_le18=15 phi1_direct=0 big_inferred=8820 relation_checked=32 raising=0 span=5/6->5/6 verdict=KILLED delta_paid=0 closes=0 grh=1 EXIT:0
EXIT:0
```

(`split_trials` in the RESULT counts trials with any non-forced
factor, i.e. all of them; the informative split count is
`relation_checked=32` fully-split vs `big_inferred=8820`
single-big-cofactor, as above.)

## Exact script (as run from /tmp; imports repo drafts machinery)

```python
#!/usr/bin/env python3
"""Lane-next moonshot: CRT forced-factorisation v-first at C19.

Idea (new): pool = known phi=0 divisor pairs (u_i,v_i), u_i|v_i^2-f19.
For a subset S (total degree D in [18,28]) and sign choices eps_i,
CRT gives rational v0, deg<D, v0 = eps_i v_i (mod u_i) for all i in S.
Then U=prod u_i divides v0^2-f19 exactly (forced factorisation).
Lattice shifts v = v0 + U q, q ternary deg<=3, preserve forcing.
Factor v^2-f19 exactly (GP, scaled to integers); every non-forced
factor u gives a rational divisor class D_u.  LIVE iff some factor
has phi=c5+c6=1 (deg<=18 scored directly via moonshot239 functional;
deg>18 inferred from div(X-v)=0 relation sum e_i phi_i=0, validated
on all-deg<=18 trials).  KILLED for this space iff none.
Distinct from v-first coefficient boxes 239-241/245 (v here is
CRT-constructed, rational, large-height, factorisation forced),
243 CF, 244 saturation, 246-249.  No commit, no Lean.
"""
import itertools, os, subprocess, sys, tempfile, time
from fractions import Fraction
from math import gcd
REPO='/home/hatch/workspace/goormaghtigh-lean'
sys.path.insert(0, REPO+'/drafts')
import moonshot239 as m, crack33 as c33, orbit_coords as oc
GP=os.path.expanduser('~/miniforge3/envs/sage/bin/gp')
T0=time.time()
def log(s): print(f'[{time.time()-T0:7.1f}s] {s}',flush=True)

# ---- rational poly arithmetic (coeffs low->high, trimmed) ----
def trim(a):
    a=list(a)
    while len(a)>1 and a[-1]==0: a.pop()
    return a
def padd(a,b):
    n=max(len(a),len(b)); return trim([(a[i] if i<len(a) else Fraction(0))+(b[i] if i<len(b) else Fraction(0)) for i in range(n)])
def psub(a,b): return padd(a,[-x for x in b])
def pmul(a,b):
    r=[Fraction(0)]*(len(a)+len(b)-1)
    for i,x in enumerate(a):
        if x:
            for j,y in enumerate(b): r[i+j]+=x*y
    return trim(r)
def pdivmod(a,b):
    a=trim(a[:]); q=[Fraction(0)]*max(1,len(a)-len(b)+1)
    while len(a)>=len(b) and any(a):
        c=a[-1]/b[-1]; k=len(a)-len(b); q[k]=c
        for i in range(len(b)): a[k+i]-=c*b[i]
        a=trim(a)
        if len(a)<len(b): break
    return trim(q),a
def pinv_mod(a,mod):
    # inverse of a modulo mod over Q via extended Euclid
    r0,r1=trim(mod),pdivmod(a,mod)[1]; s0,s1=[Fraction(0)],[Fraction(1)]
    while any(r1) and len(r1)>1:
        q,r=pdivmod(r0,r1); r0,r1=r1,r; s0,s1=s1,psub(s0,pmul(q,s1))
    assert any(r1), 'not coprime'
    inv=[x/r1[0] for x in s1]
    return pdivmod(inv,mod)[1]
def crt(pairs):
    # pairs (u_i, r_i) integer polys; returns (U, v0) rational v0
    U=[Fraction(1)]; v=[Fraction(0)]
    for u,r in pairs:
        uf=[Fraction(c) for c in u]; rf=[Fraction(c) for c in r]
        diff=pdivmod(psub(rf,v),uf)[1]
        t=pdivmod(pmul(diff,pinv_mod(U,uf)),uf)[1]
        v=padd(v,pmul(U,t)); U=pmul(U,uf)
    return U,trim(v)

# ---- pool of known phi=0 pairs ----
pool=[('D0',[0,1],[1]),
      ('Phi5',oc.cyclo(5),[1,2]),
      ('Phi7',oc.cyclo(7),[1,2]),
      ('Phi35',oc.cyclo(35),[1,2]),
      ('D14',list(c33.D14[0]),[1,0,2,0,2]),
      ('crack20',list(c33.CRACK20[0]),list(c33.CRACK20[1]))]  # C25 excluded: u_C25=u_crack20*Phi7, not coprime
for name,u,v in pool:
    assert u[-1]==1 and m.divides(u,v,19), name
log('pool '+str([(n,len(u)-1) for n,u,v in pool]))

sl,bl,bk=c33.build_base(19)
assert m.annihilator(bk,sl.ker_dim)==[[0,0,0,0,1,1]]
a=m.functional_of_phi(sl,[0,0,0,0,1,1]); fast=m.FastLocal(sl)
def phi(u):
    # u monic (int or Fraction coeffs); full Slice coords, phi=c5+c6
    local,kernel=sl.coords_of_beta(sl.beta_of_u([Fraction(c) for c in u]))
    assert kernel is not None, u
    return (kernel[4]+kernel[5])%2
for name,u,v in pool: assert phi(u)==0, name
log('pool phi all 0; annihilator c5+c6 validated')

# ---- trials: subsets D in [18,28], signs, q ternary deg<=3 ----
trials={}   # v tuple(Fraction) -> forced tuple of pool indices
for r in range(1,len(pool)+1):
    for S in itertools.combinations(range(len(pool)),r):
        D=sum(len(pool[i][1])-1 for i in S)
        if not (18<=D<=28): continue
        for signs in itertools.product((1,-1),repeat=r):
            pairs=[(pool[i][1],[s*c for c in pool[i][2]]) for i,s in zip(S,signs)]
            U,v0=crt(pairs)
            # exact CRT check
            for (u,rv) in pairs:
                assert pdivmod(psub(v0,[Fraction(c) for c in rv]),
                               [Fraction(c) for c in u])[1]==[Fraction(0)]
            for q in itertools.product((-1,0,1),repeat=4):
                v=padd(v0,pmul(U,[Fraction(c) for c in q]))
                trials.setdefault(tuple(v),S)
log(f'trials distinct v={len(trials)}')
vs=list(trials)
# mutation control: v+1 breaks forced divisibility for first trial
v0=list(vs[0]); S0=trials[vs[0]]; u0=pool[S0[0]][1]
f=[Fraction(1)]+[Fraction(4)]*37
def remainder_v2mf(v,u):
    return pdivmod(psub(pmul(v,v),f),[Fraction(c) for c in u])[1]
assert remainder_v2mf(v0,u0)==[Fraction(0)]
assert remainder_v2mf(padd(v0,[Fraction(1)]),u0)!=[Fraction(0)]
log('controls: CRT exact, mutation breaks divisibility')

# scale to integers: V=L v, factor V^2-L^2 f in GP batches
scaled=[]
for v in vs:
    L=1
    for c in v: L=L*c.denominator//gcd(L,c.denominator)
    scaled.append(([int(c*L) for c in v],L))
groups={}
for s in range(0,len(scaled),2000):
    chunk=scaled[s:s+2000]
    vecs=',\n'.join('['+','.join(map(str,V))+']' for V,L in chunk)
    Ls=','.join(str(L) for V,L in chunk)
    script=f'''default(parisize,"200M");
main() = {{
 f=1+4*sum(i=1,37,y^i);
 V=[{vecs}]; Ls=[{Ls}];
 for(idx=1,#V, vc=V[idx]; v=sum(i=1,#vc,vc[i]*y^(i-1));
  fac=factor(v^2-Ls[idx]^2*f);
  print("GRP|",{s}+idx-1);
  for(i=1,matsize(fac)[1],
   print("FAC|",{s}+idx-1,"|",fac[i,2],"|",Vecrev(fac[i,1]))));
 print("RESULTGP done");
}}
main(); quit;
'''
    with tempfile.NamedTemporaryFile('w',suffix='.gp',delete=False) as fh:
        fh.write(script); path=fh.name
    try:
        p=subprocess.run([GP,'-q',path],capture_output=True,text=True,
                         stdin=subprocess.DEVNULL,timeout=280)
    finally: os.unlink(path)
    assert 'RESULTGP done' in p.stdout, p.stdout[-1000:]+p.stderr[-500:]
    for line in p.stdout.splitlines():
        parts=line.split('|')
        if parts[0]=='GRP': groups[int(parts[1])]=[]
        elif parts[0]=='FAC':
            coeffs=[int(x) for x in parts[3].strip('[]').split(',') if x.strip()]
            groups[int(parts[1])].append((coeffs,int(parts[2])))
    log(f'gp chunk {s} done groups={len(groups)}')
assert len(groups)==len(vs)

forced_us={tuple(Fraction(c) for c in pool[i][1]) for i in range(len(pool))}
distinct={}; raising=[]; big_inferred=0; relation_checked=0
split_trials=0; nonforced_factor_instances=0
for idx,facs in groups.items():
    # forced factors present (monic normalisation: GP factor may
    # return non-monic associate; normalise by leading coeff if +-1)
    norm=[]
    for u,e in facs:
        norm.append((tuple(Fraction(c,u[-1]) for c in u),e))  # monic
    present={u for u,e in norm}
    assert all(tuple(Fraction(c) for c in pool[i][1]) in present for i in trials[vs[idx]]), idx
    phis=[]; big=[]
    for u,e in norm:
        if u in forced_us: phis.append((u,e,0)); continue
        nonforced_factor_instances+=1
        if len(u)-1<=18:
            if u not in distinct: distinct[u]=phi(list(u))
            phis.append((u,e,distinct[u]))
            if distinct[u]==1: raising.append((idx,u,e,'direct'))
        else:
            big.append((u,e))
    if len(norm)>len(trials[vs[idx]]): split_trials+=1
    if not big:
        assert sum(e*p for u,e,p in phis)%2==0, (idx,norm)
        relation_checked+=1
    else:
        assert len(big)<=1
        p_big=sum(e*p for u,e,p in phis)%2
        big_inferred+=1
        if p_big==1: raising.append((idx,big[0][0],big[0][1],'inferred'))
from collections import Counter
log('nonforced_deg_counter='+str(Counter(len(u)-1 for u in distinct)))
for u in sorted(distinct,key=lambda u:(len(u),u)): log(f'  nonforced u={list(u)} phi={distinct[u]}')
log(f'distinct nonforced deg<=18 factors={len(distinct)} '
    f'phi1={sum(distinct.values())} split_trials={split_trials} '
    f'relation_checked={relation_checked} big_inferred={big_inferred}')
# exact-verify any raising hit + full kernel coords
hits=[]
for idx,u,e,kind in raising:
    assert remainder_v2mf(list(vs[idx]),list(u))==[Fraction(0)]
    local,kernel=sl.coords_of_beta(sl.beta_of_u([Fraction(c) for c in u]))
    assert kernel is not None and (kernel[4]+kernel[5])%2==1
    hits.append((u,kernel,kind))
    log(f'HIT u={list(u)} kernel={kernel} kind={kind}')
verdict='LIVE' if hits else 'KILLED'
print(f'RESULT lane_next_moonshot mechanism=CRT_forced_factorisation '
      f'pool=6 subsets_D18_28_signs_qternary_deg3 trials={len(vs)} '
      f'split_trials={split_trials} nonforced_instances={nonforced_factor_instances} '
      f'distinct_nonforced_deg_le18={len(distinct)} phi1_direct={sum(distinct.values())} '
      f'big_inferred={big_inferred} relation_checked={relation_checked} '
      f'raising={len(hits)} span=5/6->{"6/6" if hits else "5/6"} '
      f'verdict={verdict} delta_paid=0 closes=0 grh=1 EXIT:0')
```

## Friction footer

- Slowed by: pool coprimality (C25 = crack20·Φ₇, found only when
  CRT inverse failed); GP function-definition syntax (`main() = {`,
  not `main(){` as in moonshot239's embedded form); GP factors of
  scaled `V²−L²f` are non-monic associates, so φ-scoring needed
  monic-rational normalisation + full Slice coords instead of the
  fast integer local log.
- Guessed: nothing load-bearing; CRT, forcing, φ, relation and
  mutation are all asserted exact in-run. GP exit code not
  trusted (`RESULTGP done` asserted, chunks of 2,000).
- Rule that would help: producer-pool lanes must factor pool u's
  and assert pairwise coprimality before CRT; any scaled-v
  factorisation lane must normalise factors to monic over ℚ
  before scoring/comparing.
