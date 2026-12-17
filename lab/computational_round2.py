#!/usr/bin/env python3
"""Round 2 computational verification of Jay's abc-finiteness sketch.
Reconstructed missing steps are labelled as such. Exact rational arithmetic
(Fraction / big ints) wherever the sketch claims exact exponents/constants.
"""
import math, subprocess, tempfile, os, random
from fractions import Fraction
import sympy as sp

x, y, m, n, u = sp.symbols('x y m n u', positive=True)
print("=== CASE 1: n>=4 ===")
# Triple identity: a+b=c with a=y^n(x-1), b=y-x, c=x^m(y-1)
# iff (x^m-1)(y-1)=(y^n-1)(x-1). Symbolic with concrete exponents + general algebra:
for mm, nn in [(5,4),(7,4),(9,6)]:
    expr = (x**mm*(y-1) - y**nn*(x-1) - (y-x)) - ((x**mm-1)*(y-1)-(y**nn-1)*(x-1))
    assert sp.expand(expr) == 0
print("triple identity x^m(y-1)=y^n(x-1)+(y-x)  <=>  repunit equality: symbolic OK (m,n)=(5,4),(7,4),(9,6)")

# Bound chain: x^n <= x^(m-1) < R_m(x)=R_n(y) < 2 y^(n-1)  (y>=3)
# R_n(y)/y^(n-1) = sum_{i=0}^{n-1} y^{-i} < 1/(1-1/y) <= 3/2 < 2.
worst = 0.0
for yy in range(3, 200):
    for nn in range(4, 40):
        R = sum(yy**i for i in range(nn))
        assert R < 2*yy**(nn-1)
        worst = max(worst, R/yy**(nn-1))
print(f"R_n(y) < 2y^(n-1): verified y=3..199,n=4..39; max ratio R_n(y)/y^(n-1)={worst:.6f} (at y=3, ->1.5)")
print("m>n => m-1>=n => x^n <= x^(m-1) < R_m(x)=R_n(y) < 2y^(n-1)")
print("=> x < 2^(1/n) * y^(1-1/n)   [exact exponent (n-1)/n]")
for nn in [4,5,6,10]:
    print(f"  n={nn}: x < {2**(1/nn):.6f} * y^{Fraction(nn-1,nn)}")

# Radical bound: rad(a'b'c') <= [y(x-1)]*[(y-x)/g]*[x(y-1)] < x^2 y^3
#   < 2^(2/n) y^(5-2/n) < 2 y^5   (n>=4: 2^(2/n)<=sqrt2<2, y^(-2/n)<1)
def rad(k):
    k=abs(k); r=1; d=2
    while d*d<=k:
        if k%d==0:
            r*=d
            while k%d==0: k//=d
        d+=1 if d==2 else 2
    if k>1: r*=k
    return r
random.seed(1)
for _ in range(300):
    xx=random.randint(2,60); yy=random.randint(xx+1,90)
    mm=random.randint(5,12); nn=random.randint(4,mm-1)
    a=yy**nn*(xx-1); b=yy-xx; c=xx**mm*(yy-1)
    g=math.gcd(a,math.gcd(b,c))
    # rad(a/g) etc only meaningful as triple if a+b=c; test the divisor rad bounds instead:
    assert rad(a//math.gcd(a,g)) <= yy*(xx-1)
    assert rad(c//math.gcd(c,g)) <= xx*(yy-1)
print("rad divisor bounds rad(a')<=y(x-1), rad(c')<=x(y-1): 300 random samples OK")
print("rad < x^2 y^3 < 2^(2/n) y^(5-2/n) < 2y^5 : exponent 2*(1-1/n)+3 = 5-2/n exact")

# Reconstructed main inequality:
# c'/rad >= x^(m-1)/[y(x-1)(y-x)] > y^(n-3)/(2x) > 2^(-1-1/n) y^(n-4+1/n)
# abc: c'/rad <= K_eps rad^eps < K_eps (2y^5)^eps, eps=1/40
eps=Fraction(1,40)
print(f"eps={eps}, 5*eps={5*eps}")
for nn in [4,5,6,7,10,100]:
    lhs_exp = nn-4+Fraction(1,nn)
    diff = lhs_exp-5*eps
    print(f"  n={nn}: LHS y-exp n-4+1/n={lhs_exp}={float(lhs_exp):.6f}; minus 5eps -> {diff}={float(diff):.6f}"
          + ("  [=1/4-1/8=1/8]" if nn==4 else f"  [> n-33/8={nn-Fraction(33,8)}]"))
assert Fraction(1,4)-Fraction(1,8)==Fraction(1,8)
# n=4 constant: 2^(-5/4) y^(1/4) < K (2y^5)^(1/40) => y^(1/8) < 2^(1/40+5/4) K = 2^(51/40) K
assert Fraction(1,40)+Fraction(5,4)==Fraction(51,40)
C1=2**(51/40)
print(f"n=4: y^(1/8) < 2^(51/40) K_(1/40) = {C1:.6f} K  =>  y < 2^(51/5) K^8 = {2**(51/5):.4f} K^8")
print("     (constant depends on reconstructed chain; K^8 exponent is forced by sketch's 1/8)")
print("m bound (n=4): 2^(m-1) <= x^(m-1) < R_4(y)=y^3+y^2+y+1 < 2y^3 for y>=3:",
      all(yy**3+yy**2+yy+1 < 2*yy**3 for yy in range(3,10000)))

print("\n=== CASE 2: n=3, m>=6 ===")
# Identity from R_m(x)=y^2+y+1, u=2y+1: y^2+y+1=(u^2+3)/4
yy=(u-1)/2
assert sp.expand(yy**2+yy+1-(u**2+3)/4)==0
# (x^m-1)/(x-1)=(u^2+3)/4  <=> 4x^m=(x-1)u^2+3x+1, check on known sol 8191 (x=2,m=13,y=90)
assert 4*2**13 == (2-1)*181**2+3*2+1
print("y^2+y+1=(u^2+3)/4 symbolic OK; 4x^m=(x-1)u^2+(3x+1) checked at (x,m,y,u)=(2,13,90,181): 32768=32761+7")
for xx in range(2,10000):
    assert 2*xx*(xx-1)*(3*xx+1) == 6*xx**3-4*xx**2-2*xx < 6*xx**3
    assert 2*xx*(3*xx+1) <= 7*xx**2
print("2x(x-1)(3x+1)=6x^3-4x^2-2x<6x^3 (x>=2); 2x(3x+1)<=7x^2 (x>=2, equality x=2): verified x=2..9999")
# Reconstructed chain:
# rad <= 2x(x-1)(3x+1)u/g < 6x^3 u ;  c'>A/g=(x-1)u^2/g
# c'/rad > u/[2x(3x+1)] >= u/(7x^2);  abc: c'/rad <= K rad^(1/22) < K(6x^3 u)^(1/22)
# => u^(21/22) < 7*6^(1/22) K x^(47/22)
# u lower: x^m>=32x>3x+1 => (x-1)u^2=4x^m-(3x+1)>3x^m => u^2>3x^(m-1)
for xx in range(2,500):
    for mm in range(6,20):
        assert xx**mm >= 32*xx > 3*xx+1
print("x^m>=32x>3x+1 (x>=2,m>=6) verified grid; => u > sqrt(3) x^((m-1)/2)")
eps2=Fraction(1,22)
for mm in [6,7,8,9,13]:
    e = Fraction(21*(mm-1),44)-Fraction(47,22)
    assert e == Fraction(21*mm-115,44)
    print(f"  m={mm}: x-exponent (21m-115)/44 = {e} = {float(e):.6f}")
const2 = 7*6**(1/22)/3**(21/44)
print(f"constant 7*6^(1/22)/3^(21/44) = {const2:.10f} < 5")
# exact integer proof of <5: raise to 44: 7^44*6^2 < 5^44*3^21 ?
lhs, rhs = 7**44*6**2, 5**44*3**21
print(f"exact check 36*7^44 < 3^21*5^44 : {lhs<rhs}  (ratio RHS/LHS={rhs/lhs:.6f})")
assert lhs<rhs
print(f"=> x^((21m-115)/44) < {const2:.4f} K_(1/22) < 5 K_(1/22); m=6: x<(5K)^4; x>=2 bounds m")
# sanity on 8191 triple
A,B,Cc=181**2,7,4*2**13; g=math.gcd(A,B)
r=rad(A//g)*rad(B//g)*rad(Cc//g)
print(f"8191 triple A={A},B={B},C={Cc},g={g},rad={r}, c'/rad={Cc/r:.4f}, "
      f"abc would need K_(1/22)>={(Cc/r)/r**(1/22):.4f}")

print("\n=== CASE 3: (n,m)=(3,5) squeeze ===")
# (2y+1)^2 = 4R_5(x)-3 = 4x^4+4x^3+4x^2+4x+1
assert sp.expand(4*(x**4+x**3+x**2+x+1)-3-(4*x**4+4*x**3+4*x**2+4*x+1))==0
d_lo=sp.expand((4*x**4+4*x**3+4*x**2+4*x+1)-(2*x**2+x)**2)
d_hi=sp.expand((2*x**2+x+1)**2-(4*x**4+4*x**3+4*x**2+4*x+1))
print(f"(2y+1)^2-(2x^2+x)^2 = {d_lo} >0 for x>=1")
print(f"(2x^2+x+1)^2-(2y+1)^2 = {sp.factor(d_hi)}  [=x(x-2): >0 iff x>=3, =0 iff x=2]")
assert d_lo==3*x**2+4*x+1 and sp.expand(d_hi-x*(x-2))==0
sols=[]
for xx in range(2,10**6+1):
    D=4*(xx**4+xx**3+xx**2+xx+1)-3; s=math.isqrt(D)
    if s*s==D: sols.append((xx,(s-1)//2))
print(f"discriminant search x=2..10^6: solutions (x,y)={sols}  [31 only]")

print("\n=== CASE 4: (n,m)=(3,4), y^2+y=x^3+x^2+x ===")
# discriminant of (a1..a6)=(0,1,1,1,0)
a1,a2,a3,a4,a6=0,1,1,1,0
b2=a1*a1+4*a2; b4=2*a4+a1*a3; b6=a3*a3+4*a6
b8=a1*a1*a6+4*a2*a6-a1*a3*a4+a2*a3*a3-a4*a4
Delta=-b2*b2*b8-8*b4**3-27*b6**2+9*b2*b4*b6
print(f"b2={b2},b4={b4},b6={b6},b8={b8}, Delta={Delta}")
pts=[(xx,yy) for xx in range(5) for yy in range(5) if (yy*yy+yy-(xx**3+xx**2+xx))%5==0]
print(f"#E(F5) affine points={pts}, plus infinity => #E(F5)={len(pts)+1}")
# tangent at (0,0): slope from 2y+1=3x^2+2x+1 -> y=x; intersection:
print("line y=x meets E:", sp.factor(x**2+x-(x**3+x**2+x)), "= -x^3 (triple) => P=(0,0) order 3")
# large search via C/OpenMP, fallback python
XMAX=10**9
code=r'''
#include <stdio.h>
#include <math.h>
int main(){ long long hits=0;
#pragma omp parallel for reduction(+:hits) schedule(dynamic,1000000)
 for(long long x=2;x<=1000000000LL;x++){
  __int128 D=4*((__int128)x*x*x+(__int128)x*x+x)+1;
  long long r=(long long)sqrtl((long double)D);
  for(long long d=-3;d<=3;d++){ __int128 s=r+d; if(s>0&&s*s==D){printf("hit x=%lld\n",x);hits++;}}
 }
 printf("hits=%lld\n",hits); return 0;}
'''
try:
    with tempfile.TemporaryDirectory() as td:
        src=os.path.join(td,'c4.c'); exe=os.path.join(td,'c4')
        open(src,'w').write(code)
        subprocess.run(['gcc','-O3','-fopenmp',src,'-lm','-o',exe],check=True)
        import time; t=time.time()
        out=subprocess.run([exe],capture_output=True,text=True,check=True).stdout.strip()
        print(f"C/OpenMP discriminant search x=2..10^9: {out}  ({time.time()-t:.1f}s)")
except Exception as e:
    print("C search unavailable, python fallback x=2..10^7:",e)
    hits=[xx for xx in range(2,10**7+1)
          if (lambda D: math.isqrt(D)**2==D)(4*(xx**3+xx**2+xx)+1)]
    print("hits:",hits)

print("\n=== PART 4: Case 1 n=4, y-bound vs K_(1/40) ===")
for logK in [10,100,1000]:
    logy = math.log10(2**(51/5)) + 8*logK
    logx = 0.25*math.log10(2) + 0.75*logy
    mmax = 2+3*logy/math.log10(2)  # m < 2+3*log2(y)
    print(f"K=10^{logK}: y < 10^{logy:.2f} (~{10**(logy%1):.3f}e{int(logy)}), "
          f"x < 10^{logx:.2f}, m < {mmax:.1f} i.e. m <= {math.ceil(mmax)-1} (2^(m-1)<2y^3)")
print("enumeration scale: m=5 slice alone has x up to ~10^62.4 / 10^602.4 / 10^6002.4;")
print("at 10^18 checks/s that is 10^44.4 s ~ 10^36.9 yr for the smallest K. Infeasible.")
for logK in [0,1,2]:
    logy=math.log10(2**(51/5))+8*logK
    print(f"  contrast K=10^{logK}: y<10^{logy:.2f}")
print(f"K threshold for y<=10^12: K <= {(1e12/2**(51/5))**(1/8):.2f}")
print("ALL ASSERTIONS PASSED")
