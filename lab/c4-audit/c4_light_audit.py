import itertools
from fractions import Fraction
import sympy as sp

# ---------- models ----------
y,x,u,z=sp.symbols('y x u z')
F8=u**7+4*u**6+16*u**5+64*u**4+256*u**3+1024*u**2+4096*u+4096
print("F8(4y)/4096 - (4*sum y^i i=1..7 +1) =", sp.expand(F8.subs(u,4*y)/4096-(4*sum(y**i for i in range(1,8))+1)))
print("disc(F8) =", sp.factorint(int(sp.discriminant(F8,u))))
f8=4*sum(y**i for i in range(0,8))-3  # 4R8(y)-3
print("disc(4R8-3) =", sp.factorint(int(sp.discriminant(f8,y))))
g8=z**7+4*z**6+4*z**5+4*z**4+4*z**3+4*z**2+4*z+4
print("disc(g8) =", sp.factorint(int(sp.discriminant(g8,z))))
print("g8 factor over Q:", sp.factor(g8))
# signature: real roots
print("real roots g8:", len(sp.nroots(g8, n=50, maxsteps=200)), [complex(r) for r in sp.nroots(g8) if abs(complex(r).imag)<1e-8])

# ---------- point counts ----------
def count_xmodel(p):
    # x^2+x = y^7+...+y over Fp, plus infinity (odd degree-ish: one pt at inf? genus3 hyperelliptic odd deg in Y^2 model)
    cnt=1
    for yy in range(p):
        rhs=sum(pow(yy,i,p) for i in range(1,8))%p
        for xx in range(p):
            if (xx*xx+xx)%p==rhs: cnt+=1
    return cnt

# finite fields Fp^k via irreducible poly search (small)
def poly_mod_mul(a,b,mod,p):
    r=[0]*(len(a)+len(b)-1)
    for i,ca in enumerate(a):
        for j,cb in enumerate(b): r[i+j]=(r[i+j]+ca*cb)%p
    # reduce deg >= k
    k=len(mod)-1
    for d in range(len(r)-1,k-1,-1):
        if r[d]:
            c=r[d]  # mod monic
            for j in range(k+1):
                r[d-k+j]=(r[d-k+j]-c*mod[j])%p
    return tuple(r[:k])
def find_irred(p,k):
    if k==1: return (0,1)
    for coeffs in itertools.product(range(p),repeat=k):
        mod=list(coeffs)+[1]
        # test no root / factor: brute check irreducible by trial division by monic polys deg<=k/2
        ok=True
        for d in range(1,k//2+1):
            for cc in itertools.product(range(p),repeat=d):
                div=list(cc)+[1]
                # polynomial long division mod p
                r=mod[:]
                while len(r)>=len(div) and any(r):
                    deg=len(r)-1
                    while deg>0 and r[deg]==0: deg-=1
                    if deg<len(div)-1: break
                    c=r[deg]; shift=deg-(len(div)-1)
                    for j in range(len(div)): r[shift+j]=(r[shift+j]-c*div[j])%p
                if all(v==0 for v in r): ok=False;break
            if not ok: break
        if ok: return tuple(mod)
    raise Exception("no irred")

def count_Fpk(p,k):
    # v^2=F8(u) over Fp^k, +1 infinity. Count via squares histogram.
    mod=find_irred(p,k)
    elems=list(itertools.product(range(p),repeat=k))
    def add(a,b): return tuple((a[i]+b[i])%p for i in range(k))
    def mul(a,b): return poly_mod_mul(list(a),list(b),list(mod),p)
    def const(c):
        r=[0]*k; r[0]=c%p; return tuple(r)
    sq={}
    for v in elems:
        s=mul(v,v); sq[s]=sq.get(s,0)+1
    coeffs=[4096,4096,1024,256,64,16,4,1]  # low to high
    total=1
    for uu in elems:
        acc=const(0); pw=const(1)
        for c in coeffs:
            acc=add(acc,mul(const(c),pw)); pw=mul(pw,uu)
        total+=sq.get(acc,0)
    return total

for p in [2,3,5,7,11,13]:
    print(f"p={p} #C(Fp) x-model={count_xmodel(p)}", end="")
    if p%2==1:
        Ns=[count_Fpk(p,k) for k in (1,2,3)]
        # s_k = N_k-(1+p^k); power sums of Frobenius eigenvalues alpha_i: sum alpha_i^k = -s_k? 
        # N_k = 1+p^k - sum alpha_i^k  => P_k:=sum alpha_i^k = 1+p^k-N_k
        P=[1+p**k-Ns[k-1] for k in (1,2,3)]
        # Newton: e1=P1; e2=(e1 P1-P2)/2; e3=(e2 P1-e1 P2+P3)/3 ; L(T)=1-e1 T+e2 T^2-e3 T^3+...
        e1=P[0]; e2=(e1*P[0]-P[1])//2; e3=(e2*P[0]-e1*P[1]+P[2])//3
        # #J(Fp)=L(1)=1-e1+e2-e3 + p e2? wait functional eq: coeff T^4 = p e2? For g=3: L=1-e1T+e2T^2-e3T^3+p e2 T^4-p^2 e1 T^5+p^3 T^6? check sign conventions below via known
        # Standard: L_p(T)=prod(1-alpha_i T)(1-beta_i T), alpha beta=p. e1=sum all 6 roots.
        # Newton above gives elementary symmetric of all 6? P_k sum over 6 roots, but we only have k=1..3, e1,e2,e3 of 6 roots.
        # Pairing: e4=p e2, e5=p^2 e1, e6=p^3.
        L1=1-e1+e2-e3+p*e2-p**2*e1+p**3
        print(f"  v-model N1,N2,N3={Ns} P={P} e=({e1},{e2},{e3}) #J={L1} factor={sp.factorint(abs(L1))}")
    else:
        # p=2 genus3: need N1,N2,N3 via x-model over F_{2^k}: x^2+x=rhs Artin-Schreier: 0 or 2 sols iff Tr(rhs)=0
        print()
