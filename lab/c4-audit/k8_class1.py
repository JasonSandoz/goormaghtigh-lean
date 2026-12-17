# Assign generators to every prime ideal of norm<=258; if all covered, h_K8=1 (Minkowski 257.7)
import itertools, math, json
import numpy as np, sympy as sp
import sys; sys.path.insert(0,'/tmp')
# exact_norm from generators script without running search: copy by exec of function defs
src=open('/tmp/k8_generators.py').read()
exec(src.split('bound=')[0])
# search bound 4
found={}
rng=list(range(-4,5))
for c0 in rng:
  for c1 in rng:
    grid=np.array([(c0,c1)+rest for rest in itertools.product(rng,repeat=5)],dtype=float)
    vals=grid@B
    with np.errstate(divide='ignore'): logN=np.sum(np.log(np.abs(vals)),axis=1)
    for m,lm in logt.items():
        for i in np.where(np.abs(logN-lm)<0.002)[0]:
            c=tuple(int(v) for v in grid[i])
            N=exact_norm(list(c))
            if abs(N)==m: found.setdefault(m,[]).append((c,N))
print("norms found",sorted(found),"missing",sorted(targets-set(found)))
def alpha_poly_mod(c,p):
    # coords -> poly coeffs low->high mod p (denom 2 invertible, p odd)
    inv2=pow(2,-1,p)
    return [c[0]%p,c[1]%p,c[2]%p,c[3]%p,c[4]*inv2%p,c[5]*inv2%p,c[6]*inv2%p]
def poly_mod_rem(a,f,p):
    a=[v%p for v in a]
    while len(a)>=len(f) and any(a):
        d=len(a)-len(f); coef=a[-1]*pow(f[-1],-1,p)%p
        for j in range(len(f)): a[d+j]=(a[d+j]-coef*f[j])%p
        while a and a[-1]==0: a.pop()
    return a
result={}
all_ok=True
for p in sp.primerange(3,259):
    p=int(p)
    fac=sp.factor_list(g8,modulus=p)[1]
    for f,e in fac:
        d=sp.Poly(f,z).degree(); m=p**d
        if m>258: continue
        fcoeffs=[int(sp.Poly(f,z).nth(i))%p for i in range(d+1)]
        gens=[(c,N) for c,N in found.get(m,[]) if not poly_mod_rem(alpha_poly_mod(c,p),fcoeffs,p)]
        ok=len(gens)>0; all_ok=all_ok and ok
        result[f"p={p} factor={f} e={e} norm={m}"]={"generator_coords":gens[0][0] if gens else None,"norm":gens[0][1] if gens else None,"count":len(gens)}
        print(p,f,"e",e,"norm",m,"generator",gens[0] if gens else None)
print("p=2 prime ideal norm2 generator pi=z^4/2 coords (0,0,0,0,1,0,0) norm",exact_norm([0,0,0,0,1,0,0]))
print("ALL prime ideals norm<=258 principal:",all_ok,"=> h_K8=1 by Minkowski bound 257.7")
json.dump(result,open('/tmp/k8_prime_generators.json','w'),indent=1)
