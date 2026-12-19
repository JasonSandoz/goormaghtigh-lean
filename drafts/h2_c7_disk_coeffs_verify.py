from math import comb
from fractions import Fraction

# sPowCoeff recursion exactly as Lean draft
def sPow(k,m):
    if k==0:
        return 1 if m==0 else 0
    return sum(sPow(k-1,m-(j+1)) if j+1<=m else 0 for j in range(13))
# memoize via lru for speed in checks
from functools import lru_cache
sPow=lru_cache(maxsize=None)(sPow)
def h(m):
    return sum((-1)**k*comb(2*k,k)*sPow(k,m) for k in range(m+1))

N=60
hv=[h(m) for m in range(N)]
print("h[0:15]=",hv[:15])
assert hv[:5]==[1,-2,4,-10,26], hv[:5]
assert all(v%2==0 for v in hv[1:]), "h_m even m>=1"
# truncation completeness: sPow(k,m)=0 for m<k
assert all(sPow(k,m)==0 for k in range(30) for m in range(k))
# independent check: formal power series sqrt: H=sqrt(1+4S), g=1/H via Newton/rational series
# S coeffs
S=[0]*N
for j in range(1,14): S[j]=1
A=[Fraction(0)]*N; A[0]=1
for j in range(1,14): A[j]=4  # 1+4S
# g = A^(-1/2): solve (A * g^2)=1 coeffwise recursively: coeff m>=1:
# (g^2)_m + sum_{j>=1} A_j (g^2)_{m-j}=0, (g^2)_m=2 g_m+sum_{i=1}^{m-1}g_i g_{m-i}
g=[Fraction(0)]*N; g[0]=1
def gsq(m, upto):
    return sum(g[i]*g[m-i] for i in range(m+1) if i<=upto and m-i<=upto)
for m in range(1,N):
    # known part of (g^2)_m excluding 2g_m
    known=sum(g[i]*g[m-i] for i in range(1,m))
    rest=sum(A[j]*sum(g[i]*g[m-j-i] for i in range(m-j+1)) for j in range(1,min(13,m)+1))
    g[m]=-(known+rest)/Fraction(2)
assert all(g[m]==hv[m] for m in range(N)), [(m,g[m],hv[m]) for m in range(N) if g[m]!=hv[m]]
print("g == h to order",N-1,"OK; (1+4S)g^2=1 coeffwise check implicit")
# d_m for sample a4 values (odd/unit and integral), d = h + a4*shift4 h + shift5 h
for a4 in [169,1,-1,3,0,2]:
    d=[hv[m]+(a4*hv[m-4] if m>=4 else 0)+(hv[m-5] if m>=5 else 0) for m in range(N)]
    assert d[0]==1 and d[1]==-2
    assert all(isinstance(v,int) for v in d)
    print(f"a4={a4}: d[0:10]={d[:10]}")
# symbolic in a4: d_m = p_m + a4*q_m
print("d_m = p + a4 q, m=0..9:", [(hv[m]+(hv[m-5] if m>=5 else 0), hv[m-4] if m>=4 else 0) for m in range(10)])
print("ALL OK")
