import itertools
from fractions import Fraction
# coords in basis L; poly coeffs in z: [c0,c1,c2,c3,c4/2,c5/2,c6/2]
G=[4,4,4,4,4,4,4,1]  # g8 low->high
def coords_to_poly(c): return [Fraction(c[0]),Fraction(c[1]),Fraction(c[2]),Fraction(c[3]),Fraction(c[4],2),Fraction(c[5],2),Fraction(c[6],2)]
def poly_to_coords(p):
    p=p+[Fraction(0)]*(7-len(p))
    return [p[0],p[1],p[2],p[3],2*p[4],2*p[5],2*p[6]]
def reduce_poly(p):
    p=list(p)+[Fraction(0)]*max(0,13-len(p))
    for d in range(len(p)-1,6,-1):
        if p[d]:
            c=p[d]
            for j in range(8): p[d-7+j]-=c*G[j]
    return p[:7]
def mul_coords(a,b):
    pa,pb=coords_to_poly(a),coords_to_poly(b)
    r=[Fraction(0)]*13
    for i in range(7):
        for j in range(7): r[i+j]+=pa[i]*pb[j]
    return poly_to_coords(reduce_poly(r))
# traces Tr(z^k): power sums of roots, Newton from g8 coeffs: x^7+4x^6+4x^5+4x^4+4x^3+4x^2+4x+4
e=[Fraction(1),Fraction(4),Fraction(4),Fraction(4),Fraction(4),Fraction(4),Fraction(4),Fraction(4)] # e_k with sign? poly=x^7-e1 x^6+e2... so e1=-4,e2=4,e3=-4,...
E=[Fraction(0)]+[Fraction((-1)**k)*e[k] for k in range(1,8)]
ps=[Fraction(7)]
for k in range(1,13):
    # p_k - e1 p_{k-1}+... +(-1)^k k e_k=0 for k<=7; for k>7 recurrence with e's
    val=Fraction(0)
    for i in range(1,min(k,7)+1):
        val+=Fraction((-1)**(i+1))*E[i]*ps[k-i]
    if k<=7: val+=Fraction((-1)**k)*k*E[k] if False else 0
    # Newton: p_k -E1 p_{k-1}+E2 p_{k-2}-... +(-1)^{k-1}E_{k-1}p1+(-1)^k k E_k=0
    # => p_k = sum_{i=1}^{k-1} (-1)^{i+1} E_i p_{k-i} + (-1)^{k+1} k E_k
    val=Fraction(0)
    for i in range(1,min(k,8)):
        if i<k: val+=Fraction((-1)**(i+1))*E[i]*ps[k-i]
    if k<=7: val+=Fraction((-1)**(k+1))*k*E[k]
    ps.append(val)
print("Tr(z^k) k=0..12:",ps)
def trace_coords(c):
    p=coords_to_poly(c)
    return sum(p[k]*ps[k] for k in range(7))
print("Tr(basis):",[trace_coords([1 if i==j else 0 for i in range(7)]) for j in range(7)])
# test alpha=c/2 integral via charpoly Newton from power traces
def charpoly_integral(alpha):
    # alpha coords Fractions
    powers=[]; cur=[Fraction(1)]+[Fraction(0)]*6
    powsums=[]
    for k in range(1,8):
        cur=mul_coords(cur,alpha)
        powsums.append(trace_coords(cur))
    # Newton for elementary symmetric E1..E7 of eigenvalues
    Ek=[Fraction(1)]
    for k in range(1,8):
        val=powsums[k-1]
        for i in range(1,k):
            val+=Fraction((-1)**i)*Ek[i]*powsums[k-i-1]
        Ek.append(val/k if k%2==1 else -val/k)  # sign check below with known element
    return Ek,powsums
# validate with alpha=z: charpoly should be g8: x^7+4x^6+... E1=-4,E2=4,...
print("charpoly E for z:",charpoly_integral([0,1,0,0,0,0,0])[0])
print("charpoly E for pi=z^4/2:",charpoly_integral([0,0,0,0,1,0,0])[0])
bad=[]
for c in itertools.product([0,1],repeat=7):
    if all(v==0 for v in c): continue
    alpha=[Fraction(v,2) for v in c]
    Ek,_=charpoly_integral(alpha)
    if all(e.denominator==1 for e in Ek):
        bad.append((c,Ek))
print("alpha in (1/2)L\\L integral:",bad)
