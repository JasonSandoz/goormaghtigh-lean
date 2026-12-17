import itertools, math, sys
from fractions import Fraction
import numpy as np, sympy as sp
sys.path.insert(0,'/tmp')
from k8_maximal import mul_coords
z=sp.symbols('z'); g8=z**7+4*z**6+4*z**5+4*z**4+4*z**3+4*z**2+4*z+4
roots=[complex(r) for r in sp.nroots(g8,n=40,maxsteps=300)]
basis=[sp.Integer(1),z,z**2,z**3,z**4/2,z**5/2,z**6/2]
B=np.array([[complex(e.subs(z,r)) for r in roots] for e in basis])
targets={2,3,9,25,7,11,121,13,19,23,29,37,41,47,53,59,83,89,97,103,109,113,127,131,149,163,191,193,197,211,223,229,233,239,241,251,257}
logt={m:math.log(m) for m in targets}
def exact_norm(c):
    # det of multiplication by c in basis coords (integers)
    cols=[]
    for i in range(7):
        e=[0]*7; e[i]=1
        col=mul_coords(c,e)
        assert all(v.denominator==1 for v in col)
        cols.append([int(v) for v in col])
    M=[[cols[j][i] for j in range(7)] for i in range(7)]
    # Bareiss
    A=[row[:] for row in M]; prev=1; sign=1
    for k in range(6):
        if A[k][k]==0:
            for i in range(k+1,7):
                if A[i][k]!=0: A[k],A[i]=A[i],A[k]; sign=-sign; break
            else: return 0
        for i in range(k+1,7):
            for j in range(k+1,7):
                A[i][j]=(A[i][j]*A[k][k]-A[i][k]*A[k][j])//prev
        prev=A[k][k]
    return sign*A[6][6]
bound=int(sys.argv[1]) if len(sys.argv)>1 else 4
found={}
rng=list(range(-bound,bound+1))
for c0 in rng:
  for c1 in rng:
    grid=np.array([(c0,c1)+rest for rest in itertools.product(rng,repeat=5)],dtype=float)
    vals=grid@B
    with np.errstate(divide='ignore'):
        logN=np.sum(np.log(np.abs(vals)),axis=1)
    for m,lm in logt.items():
        idx=np.where(np.abs(logN-lm)<0.002)[0]
        for i in idx:
            c=tuple(int(v) for v in grid[i])
            if c in found.get(m,[]): continue
            N=exact_norm(list(c))
            if abs(N)==m:
                found.setdefault(m,[]).append((c,N))
    print("c0,c1",c0,c1,"found norms",sorted(found),flush=True)
for m in sorted(targets):
    print(m, found.get(m,[] )[:8], "count",len(found.get(m,[])))
print("missing",sorted(targets-set(found)))
