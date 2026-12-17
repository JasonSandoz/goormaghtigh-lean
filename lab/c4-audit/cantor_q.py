# Cantor over Q with Fractions, polys low->high
from fractions import Fraction
F=[Fraction(c) for c in [4096,4096,1024,256,64,16,4,1]]
def trim(a):
    a=list(a)
    while a and a[-1]==0: a.pop()
    return a
def add(a,b):
    n=max(len(a),len(b)); return trim([(a[i] if i<len(a) else 0)+(b[i] if i<len(b) else 0) for i in range(n)])
def sub(a,b):
    n=max(len(a),len(b)); return trim([(a[i] if i<len(a) else 0)-(b[i] if i<len(b) else 0) for i in range(n)])
def mul(a,b):
    if not a or not b: return []
    r=[Fraction(0)]*(len(a)+len(b)-1)
    for i,ca in enumerate(a):
        for j,cb in enumerate(b): r[i+j]+=ca*cb
    return trim(r)
def scale(c,a): return trim([c*x for x in a])
def divmodp(a,b):
    a=trim(a[:]); b=trim(b); q=[Fraction(0)]*max(1,len(a)-len(b)+1)
    while a and len(a)>=len(b):
        d=len(a)-len(b); c=a[-1]/b[-1]; q[d]=c
        for j in range(len(b)): a[d+j]-=c*b[j]
        a=trim(a)
    return trim(q),a
def div(a,b):
    q,r=divmodp(a,b); assert not r; return q
def modp(a,b): return divmodp(a,b)[1]
def monic(a): return scale(1/a[-1],a) if a else a
def xgcd(a,b):
    old_r,r=trim(a),trim(b); old_s,s=[Fraction(1)],[]; old_t,t=[],[Fraction(1)]
    while r:
        q,rem=divmodp(old_r,r)
        old_r,r=r,rem
        old_s,s=s,sub(old_s,mul(q,s))
        old_t,t=t,sub(old_t,mul(q,t))
    if old_r:
        inv=1/old_r[-1]; old_r,old_s,old_t=scale(inv,old_r),scale(inv,old_s),scale(inv,old_t)
    return old_r,old_s,old_t
def reduce_pair(a,b):
    a=monic(a); b=modp(b,a) if len(a)>1 else []
    while len(a)-1>3:
        a=monic(div(sub(F,mul(b,b)),a))
        b=modp(scale(Fraction(-1),b),a) if len(a)>1 else []
    return (tuple(a),tuple(b))
def add_div(D1,D2):
    a1,b1=list(D1[0]),list(D1[1]); a2,b2=list(D2[0]),list(D2[1])
    d1,e1,e2=xgcd(a1,a2)
    d,c1,c2=xgcd(d1,add(b1,b2))
    s1=mul(c1,e1); s2=mul(c1,e2); s3=c2
    a=div(mul(a1,a2),mul(d,d))
    b=div(add(add(mul(mul(s1,a1),b2),mul(mul(s2,a2),b1)),mul(s3,add(mul(b1,b2),F))),d)
    b=modp(b,a) if len(a)>1 else []
    return reduce_pair(a,b)
def mul_div(n,D):
    cur=((Fraction(1),),())
    # binary method
    base=D
    while n:
        if n&1: cur=add_div(cur,base)
        n>>=1
        if n: base=add_div(base,base)
    return cur
def vp(fr,p):
    if fr==0: return 999
    n,d=abs(fr.numerator),fr.denominator; v=0
    while n%p==0: n//=p; v+=1
    while d%p==0: d//=p; v-=1
    return v
def height(D):
    return max([max(len(str(abs(c.numerator))),len(str(c.denominator))) for c in D[0]+D[1]] or [0])
if __name__=="__main__":
    import sys,time
    D0=((Fraction(0),Fraction(1)),(Fraction(64),))
    for n in [int(s) for s in sys.argv[1:]]:
        t=time.time(); D=mul_div(n,D0)
        print(f"n={n} time={time.time()-t:.1f}s height_digits={height(D)}")
        print(" a=",D[0]); print(" b=",D[1])
        for p in [3,5]:
            print(f"  v{p}(a coeffs)={[vp(c,p) for c in D[0]]} v{p}(b)={[vp(c,p) for c in D[1]]}")
