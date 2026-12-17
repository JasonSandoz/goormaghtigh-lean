import itertools, math
from fractions import Fraction
import numpy as np, sympy as sp
z=sp.symbols('z')
g8=z**7+4*z**6+4*z**5+4*z**4+4*z**3+4*z**2+4*z+4
roots=[complex(r) for r in sp.nroots(g8,n=40,maxsteps=300)]
basis_expr=[sp.Integer(1),z,z**2,z**3,z**4/2,z**5/2,z**6/2]
B=np.array([[complex(e.subs(z,r)) for r in roots] for e in basis_expr])  # basis x root
# unit search
for bound in [2,3]:
    cand=[]
    rng=range(-bound,bound+1)
    grid=np.array(list(itertools.product(rng,repeat=7)),dtype=float)
    vals=grid@B
    logN=np.sum(np.log(np.abs(vals)),axis=1)
    idx=np.where(np.abs(logN)<0.01)[0]
    print(f"bound {bound}: {len(grid)} combos, {len(idx)} norm~1 candidates")
    for i in idx:
        c=tuple(int(v) for v in grid[i])
        if all(v==0 for v in c): continue
        cand.append(c)
    # exact norm via resultant for candidates (dedupe sign)
    seen=set(); units=[]
    for c in cand:
        if tuple(-v for v in c) in seen: continue
        seen.add(c)
        e=sum(ci*b for ci,b in zip(c,basis_expr))
        D=sp.denom(sp.expand(e)); E=sp.expand(e*D)
        N=Fraction(int(sp.resultant(g8,E,z)),int(D)**7)
        if N in (1,-1): units.append((c,int(N)))
    print(" exact units (up to sign):",units)
    # log vectors: places = real root + 3 complex pairs; identify root types
    print(" roots:",roots)
    def logvec(c):
        v=np.array(c,dtype=float)@B
        # order roots as given; take log|v| all 7 (conjugate duplicates)
        return np.log(np.abs(v))
    for c,N in units:
        print("  ",c,"N",N,"log|.|",np.round(logvec(c),4))
    if units:
        L=np.array([logvec(c) for c,_ in units])
        print("  rank of log matrix:",np.linalg.matrix_rank(L,tol=1e-6))
