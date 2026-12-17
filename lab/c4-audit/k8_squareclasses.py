import itertools, sys
sys.path.insert(0,'/tmp')
import sympy as sp
from fractions import Fraction
# mul_coords without running maximality main: extract defs
src=open('/tmp/k8_maximal.py').read()
exec(src.split('# traces')[0])
z,w=sp.symbols('z w')
g8=z**7+4*z**6+4*z**5+4*z**4+4*z**3+4*z**2+4*z+4
basis=[sp.Integer(1),z,z**2,z**3,z**4/2,z**5/2,z**6/2]
u1=[-3,-1,0,0,0,0,0]; u2=[1,1,1,1,1,1,1]; u3=[-1,2,-2,2,-2,1,1]
for a,b,c in itertools.product([0,1],repeat=3):
    if a==b==c==0: combos=[(1,[1,0,0,0,0,0,0])]
    alpha=[Fraction(1)]+[Fraction(0)]*6
    for u,e in [(u1,a),(u2,b),(u3,c)]:
        if e: alpha=mul_coords(alpha,[Fraction(v) for v in u])
    for sign in [1,-1]:
        if a==b==c==0 and sign==1: continue
        al=[sign*v for v in alpha]
        expr=sum(ci*bb for ci,bb in zip(al,basis))
        D=sp.denom(sp.expand(expr)); E=sp.expand(expr*D)
        # w^2 = expr = E/D ; resultant_z(g8, D*w^2-E)
        R=sp.resultant(g8, D*w**2-E, z)
        fac=sp.factor_list(R)
        degs=sorted([sp.Poly(f,w).degree() for f,e in fac[1] for _ in range(e)])
        print(f"sign={sign} a={a} b={b} c={c} alpha_coords={al} resultant factor degrees={degs} square_in_K={7 in degs}")
