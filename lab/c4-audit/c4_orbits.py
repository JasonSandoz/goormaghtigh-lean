import sys; sys.path.insert(0,'/tmp')
from cantor_fp import FP
import sympy as sp
z,w=sp.symbols('z w')
Fcoeffs=[4096,4096,1024,256,64,16,4,1]
for p in [3,5,7]:
    C=FP(p,Fcoeffs); zero=((1,),())
    D0=((0,1),(64%p,))
    orbit=[zero]; cur=zero
    for k in range(1,2000):
        cur=C.add_div(cur,D0)
        if cur==zero: order=k; break
        orbit.append(cur)
    pts=[]
    for uu in range(p):
        rhs=sum(c*pow(uu,i,p) for i,c in enumerate(Fcoeffs))%p
        for vv in range(p):
            if vv*vv%p==rhs: pts.append((uu,vv))
    inset=[]
    for uu,vv in pts:
        D=(((-uu)%p,1),(vv,) if vv else ())
        ks=[k for k in range(order) if orbit[k]==D]
        if ks: inset.append(((uu,vv),ks))
    print(f"p={p} ord(D0)={order} #C(Fp)={len(pts)+1} pts={pts} in<D0>={inset} (+inf k=0)")
    print("   a-degrees orbit:",[len(orbit[k][0])-1 for k in range(order)])

g8=z**7+4*z**6+4*z**5+4*z**4+4*z**3+4*z**2+4*z+4
print("N(-3-z)=",sp.resultant(g8,-3-z,z))
u2=1+z+z**2+z**3+(z**4+z**5+z**6)/2
print("N(u2)=",sp.Rational(sp.resultant(g8,2*u2,z),2**7))
S=sum(z**i for i in range(7))
print("(-3-z)*S mod g8 =",sp.rem(sp.expand((-3-z)*S),g8,z))
print("(3+z)*S mod g8 =",sp.rem(sp.expand((3+z)*S),g8,z))
import math
print("disc(g8)/64=",sp.discriminant(g8,z)//64,"Minkowski=",(math.factorial(7)/7**7)*(4/math.pi)**3*math.sqrt(64*23*282809))
print("minpoly pi=z^4/2 resultant:",sp.factor(sp.resultant(g8,2*w-z**4,z)))
for p,root,leg in [(23,6,14),(282809,176753,106053)]:
    print(f"p={p} g(root)%p={int(g8.subs(z,root))%p} g'(root)%p={int(sp.diff(g8,z).subs(z,root))%p} legendre({leg})={sp.legendre_symbol(leg,p)} u1(root)={(-3-root)%p} legendre(u1)={sp.legendre_symbol((-3-root)%p,p)}")
print("factor g8 mod23:",sp.factor(g8,modulus=23))
# integral basis check: z^4/2,z^5/2,z^6/2 integral iff minpolys in Z[w]
for e in [4,5,6]:
    print(f"minpoly z^{e}/2:",sp.factor(sp.resultant(g8,2*w-z**e,z)))
