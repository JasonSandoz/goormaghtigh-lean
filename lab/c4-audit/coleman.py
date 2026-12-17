# Coleman integral L_i(D)=sum_j int_inf^{P_j} u^i du/(2v), via t=u^3/v series + trace over Q[u]/(a)
from fractions import Fraction
import sys; sys.path.insert(0,'/tmp')
from cantor_q import mul_div, vp, add, sub, mul, divmodp, xgcd, trim, scale

# series s(w), w=t^2: s = w*(1+4s+16s^2+64s^3+256s^4+1024s^5+4096s^6+4096s^7)
def series_s(M):
    s=[Fraction(0)]*(M+1)
    for _ in range(M+2):
        # compute RHS series in w
        poly=[Fraction(1),Fraction(4),Fraction(16),Fraction(64),Fraction(256),Fraction(1024),Fraction(4096),Fraction(4096)]
        acc=[Fraction(0)]*(M+1); pw=[Fraction(1)]+[Fraction(0)]*M
        for c in poly:
            for i in range(M+1): acc[i]+=c*pw[i]
            pw=[sum(pw[j]*s[i-j] for j in range(i+1)) for i in range(M+1)]
        s=[Fraction(0)]+acc[:M]
    return s
def integral_series(M):
    # S_i(t), t^1..t^{2M+1}; integrand -(t/2) s^{1-i} s'(t), s as series in w=t^2
    s=series_s(M)
    # s'(t)=2t ds/dw ; integrand = -(t/2)*s^{1-i}*2t s_w = -w * s^{1-i} * s_w  (series in w, times? dt integral: int F(w) dt, w=t^2)
    # F(w) = -w*s^{1-i}*s_w ; integral wrt t: if F=sum f_k w^k = sum f_k t^{2k}, integral=sum f_k t^{2k+1}/(2k+1)
    sw=[s[k+1]*(k+1) for k in range(M)]+[Fraction(0)]
    out={}
    for i in (0,1,2):
        if i==2:
            # s^{-1}: s=w*(unit), s^{-1}=w^{-1} * unit^{-1}; -w*s^{-1}*sw = -(unit^{-1})*sw
            unit=s[1:]+[Fraction(0)]  # s/w
            # invert unit series
            inv=[Fraction(0)]*(M+1); inv[0]=1/unit[0]
            for n in range(1,M+1):
                inv[n]=-sum(unit[k]*inv[n-k] for k in range(1,n+1))/unit[0]
            F=[-sum(inv[j]*sw[n-j] for j in range(n+1)) for n in range(M+1)]
        else:
            pw=[Fraction(1)]+[Fraction(0)]*M
            for _ in range(1-i):
                pw=[sum(pw[j]*s[n-j] for j in range(n+1)) for n in range(M+1)]
            F=[-sum(pw[j]*sw[n-1-j] for j in range(n)) if n>=1 else Fraction(0) for n in range(M+1)]
        # S_i coeffs by t-power
        S={}
        for k,f in enumerate(F):
            if f: S[2*k+1]=f/(2*k+1)
        out[i]=S
    return out

def ring_mul(a,b,mod):
    return trim(divmodp(mul(a,b),mod)[1])
def trace_elem(y,mod):
    # trace of multiplication-by-y on Q[u]/(mod), deg d
    d=len(mod)-1
    cols=[]
    basis=[[Fraction(1) if i==j else Fraction(0) for i in range(d)] for j in range(d)]
    tr=Fraction(0)
    for j in range(d):
        col=ring_mul(y,basis[j],mod)
        tr+=col[j] if j<len(col) else 0
    return tr
def coleman_L(D,p,M=25):
    a=list(D[0]); b=list(D[1])
    # inverse of b mod a
    g,s,t=xgcd(b,a); assert len(g)==1
    binv=scale(1/g[0],s)
    T=ring_mul([Fraction(0),Fraction(0),Fraction(0),Fraction(1)],binv,a)
    series=integral_series(M)
    res={}
    # powers of T
    maxn=max(max(S) for S in series.values())
    powers=[[Fraction(1)]]; cur=[Fraction(1)]
    for n in range(1,maxn+1):
        cur=ring_mul(cur,T,a); powers.append(cur)
    for i,S in series.items():
        Y=[]
        for n,c in S.items():
            Y=add(Y,scale(c,powers[n]))
        L=trace_elem(Y,a)
        res[i]=L
        print(f" i={i} L approx (trunc M={M}) vp={vp(L,p)} L={L if abs(L.numerator)<10**30 else str(L)[:60]+'...'}")
    return res
if __name__=="__main__":
    D0=((Fraction(0),Fraction(1)),(Fraction(64),))
    for spec in sys.argv[1:]:
        n,p,M=[int(v) for v in spec.split(':')]
        D=mul_div(n,D0)
        print(f"n={n} p={p} a={D[0]}")
        print(f" b={D[1]}")
        print(f" v{p}(a)={[vp(c,p) for c in D[0]]} v{p}(b)={[vp(c,p) for c in D[1]]}")
        coleman_L(D,p,M)
