"""C13 ker(psi) partial certification attempt (2026-12-19, R1.H2.R1.H2 wave 5/8).

Question: can dim ker(psi : Cl_K[2] -> Q_loc) = 0, or <= 7 with the
Coleman annihilator pattern surviving, be certified unconditionally?
dim Sel^(2) = 3 + dim ker psi (fake Selmer dim 3, local audit PASS).

Computations here (PARI/cypari2 as proposer + verifier of explicit data):
 1. bounds: Minkowski vs Bach/Grenie-Molteni (GRH) vs Belabas criterion;
 2. genus part: ramified-prime e/f lists, squarefree d candidates for a
    genus quadratic extension K(sqrt d)/K, dyadic + norm elimination;
 3. unit saturation: 2-saturation rank 13 (recomputed) and ell-saturation
    rank 12 for every odd prime ell <= 1009, hence the index
    m = [O_K^* : <-1,fu1..fu12>] is divisible by no prime <= 1009;
 4. explicit principality: every prime ideal above p <= 10000 has an
    explicit generator alpha (integral, |N alpha| = N P, v_P(alpha)=1,
    hence (alpha)=P), verified in-script; generators for N P <= 1000
    saved to h2_c13_kerpsi_gens.txt next to this script;
 5. analytic h/m: regulator R_H of the proposed units recomputed from
    roots; Euler product A(X)=prod_{p<=X}(1-1/p)prod_{P|p}(1-NP^-1)^-1
    -> Res zeta_K, giving h/m numerically (NO rigorous tail bound);
 6. annihilator dimension table in k = dim ker psi.

No Lean. No bnfcertify (Minkowski ETA ~3000 yr, do not restart).
Run: ~/workspace/tools/pari-venv/bin/python drafts/h2_c13_kerpsi.py
"""
import datetime, hashlib, math, os, time
from cypari2 import Pari

T0 = time.time()
def log(*a):
    print(f"[{time.time()-T0:7.1f}s]", *a, flush=True)

HERE = os.path.dirname(os.path.abspath(__file__))
p = Pari(); p.allocatemem(1_000_000_000)
log("start", datetime.datetime.now(datetime.timezone.utc).isoformat())
log("PARI version", p("version()"))
p("default(realprecision,50)")
p("g=z^25+4*sum(i=0,24,z^i)")
log("g =", p("g"), " irreducible:", p("polisirreducible(g)"),
    " r1:", p("polsturm(g)"))
t = time.time(); p("nf=nfinit(g)"); log("nfinit s", round(time.time()-t, 2))
disc = int(str(p("nf.disc")))
log("disc_K =", disc)
log("factor(disc_K) =", p("factor(nf.disc)"))
ld = math.log(abs(disc))
mink = (4/math.pi)**12 * math.factorial(25)/25**25 * math.sqrt(abs(disc))
log(f"log|disc|={ld:.6f} sqrt|disc|={math.sqrt(abs(disc)):.6e}")
log(f"Minkowski bound M = {mink:.6e}  sqrt(M) = {math.sqrt(mink):.6e}")
log(f"Bach GRH bound 12 log^2|disc| = {12*ld**2:.1f}; "
    f"Grenie-Molteni 4.01 log^2|disc| = {4.01*ld**2:.1f}")
log(f"M / Bach12 = {mink/(12*ld**2):.3e};  M/10000 = {mink/10000:.3e}; "
    f"sqrt(M)/10000 = {math.sqrt(mink)/10000:.1f}")
log("subfields (nfsubfields):", p("nfsubfields(nf)"))

# ---------- genus part ----------
log("=== genus: ramified primes, e/f lists ===")
ramified = [2, 538073, 1167482317, 3456875449, 140841385373621]
ef = {}
for prime in ramified:
    p(f"dec=idealprimedec(nf,{prime})")
    n = int(str(p("#dec")))
    lst = [(int(str(p(f"dec[{i}].e"))), int(str(p(f"dec[{i}].f"))))
           for i in range(1, n+1)]
    ef[prime] = lst
    assert sum(e*f for e, f in lst) == 25
    log(f"p={prime}: (e,f) list {lst}")
# squarefree d, prime factors subset of ramified primes, sign +-:
# K(sqrt d)/K unramified at odd P|p requires v_P(d)=e_P*v_p(d) even.
cands = []
odd_ram = ramified[1:]
for mask in range(32):
    d = 1
    primes_used = [2] + odd_ram
    for i, q in enumerate(primes_used):
        if mask >> i & 1:
            d *= q
    for sgn in (1, -1):
        dd = sgn*d
        ok = True
        for q in odd_ram:
            vq = 1 if (mask >> (1+odd_ram.index(q))) & 1 else 0
            if any((e*vq) % 2 for e, f in ef[q]):
                ok = False
        if ok:
            cands.append(dd)
log("genus candidates after odd ramified primes (d squarefree):", cands)
assert cands == [1, -1, 2, -2] or sorted(cands) == [-2, -1, 1, 2]
# dyadic: v_P2(2)=25 (e=25,f=1) odd => d=+-2 ramified at P2.
# d=-1: vec2(-1) from local-audit cert (basis pi,1+pi^i i odd<=49,1+pi^50);
# unramified quadratic classes at P2 are {0, e_50} (residue field F2).
vec2_minus1 = "000000000000011110000000000"
support = [i for i, c in enumerate(vec2_minus1) if c == "1"]
log("vec2(-1) support positions", support,
    "(levels 25,27,29,31); unramified classes are 0 and position 26 only",
    "=> K(sqrt(-1))/K ramified at P2")
assert support not in ([], [26])
log("genus conclusion: no nontrivial K(sqrt d)/K unramified at all finite "
    "primes; independently ker-psi norm condition N(d)=d^25 square forces "
    "d a rational square. Genus part of ker psi = 0. This bounds only the "
    "rational-d subspace of Cl_K[2], not Cl_K[2] itself.")

# ---------- units, regulator, saturation ----------
log("=== units (bnfinit proposals, verified) + saturation ===")
t = time.time(); p("bnf=bnfinit(g,1)")
log("bnfinit s", round(time.time()-t, 2), "GRH-proposed clgp", p("bnf.clgp"))
p("U=bnf.fu; UL=apply(u->lift(u),U)")
norms = [int(str(p(f"nfeltnorm(nf,U[{i}])"))) for i in range(1, 13)]
denoms = [str(p(f"denominator(nfalgtobasis(nf,U[{i}]))")) for i in range(1, 13)]
log("fu norms", norms, "integral-basis denoms", denoms)
assert all(n in (1, -1) for n in norms) and all(d == "1" for d in denoms)
reg_roots = p("""
roots=polroots(g); sel=[];
for(i=1,25, if(imag(roots[i])>0, sel=concat(sel,[roots[i]])));
Mreg=matrix(12,12,i,j, 2*log(abs(subst(lift(bnf.fu[j]),z,sel[i]))));
abs(matdet(Mreg))""")
R_H = float(str(reg_roots))
log(f"R_H (regulator of proposed units, from roots) = {R_H:.10e}")
log("bnf.reg =", p("bnf.reg"))

def rank_f2(rows):
    mat = [list(r) for r in rows if any(r)]; rk = 0
    if not mat:
        return 0
    for c in range(len(mat[0])):
        piv = next((i for i in range(rk, len(mat)) if mat[i][c]), None)
        if piv is None:
            continue
        mat[rk], mat[piv] = mat[piv], mat[rk]
        for i in range(len(mat)):
            if i != rk and mat[i][c]:
                mat[i] = [x ^ y for x, y in zip(mat[i], mat[rk])]
        rk += 1
    return rk

# 2-saturation via degree-1 prime ideals (p != 2,269 so Dedekind applies;
# prime ideal (p, z-a), a a root of g mod p; unit lifts have integer coeffs)
p(r"""
deg1root(pp) = {
  my(fa=factormod(g,pp));
  for(i=1,#fa[,1], if(poldegree(fa[i,1])==1,
    return(lift(-polcoeff(fa[i,1],0)))));
  return(-1);
}
""")
p("unitresidues(pp,a) = vector(12,j, lift(subst(UL[j],z,Mod(a,pp))))")
rows2, used2 = [], []
pp = 3
while rank_f2(rows2) < 13 and pp < 100000:
    if str(p(f"isprime({pp})")) == "1" and pp != 269:
        a = int(str(p(f"deg1root({pp})")))
        if a >= 0:
            res = [int(str(x)) for x in p(f"unitresidues({pp},{a})")]
            row = [0 if pow(-1 % pp, (pp-1)//2, pp) == 1 else 1]
            row += [0 if pow(x, (pp-1)//2, pp) == 1 else 1 for x in res]
            if rank_f2(rows2 + [row]) > rank_f2(rows2):
                rows2.append(row); used2.append((pp, a))
    pp += 2
log(f"2-saturation: Legendre rank {rank_f2(rows2)}/13 on (-1,fu1..fu12), "
    f"degree-1 primes used (p,a)={used2}")
assert rank_f2(rows2) == 13

# ell-saturation, odd ell <= 1009: symbol matrix rank 12 over F_ell.
# If ell | [O_K^*:H], some nontrivial combo prod fu_i^{e_i} (e mod ell != 0)
# is an ell-th power in K^*, so all its residue symbols at degree-1 primes
# p = 1 mod ell are trivial; rank 12 excludes this.
p(r"""
sat(ell, pcap) = {
  my(rows=[], tried=0, used=0, maxp=0, rk=0);
  for(k=1, pcap\ell,
    my(pp=k*ell+1);
    if(!isprime(pp), next);
    if(pp==269, next);
    tried++;
    my(a=deg1root(pp));
    if(a<0, next);
    my(zeta=lift(znprimroot(pp)^((pp-1)/ell)));
    my(tab=vector(ell,j,Mod(zeta,pp)^(j-1)));
    my(res=unitresidues(pp,a));
    my(row=vector(12));
    for(j=1,12,
      my(s=Mod(res[j],pp)^((pp-1)/ell));
      row[j]=-1;
      for(tt=1,ell, if(tab[tt]==s, row[j]=tt-1; break));
      if(row[j]<0, error("dlog fail"));
    );
    rows=concat(rows,[row]); used++; maxp=pp;
    rk=matrank(matrix(#rows,12,i,j,Mod(rows[i][j],ell)));
    if(rk>=12, break);
  );
  [ell,rk,used,tried,maxp,rows]
}
""")
def primes_upto(n):
    sieve = [True]*(n+1); out = []
    for i in range(2, n+1):
        if sieve[i]:
            out.append(i)
            for j in range(i*i, n+1, i):
                sieve[j] = False
    return out

t = time.time()
sat_summary = []
for ell in [q for q in primes_upto(1009) if q % 2 == 1]:
    r = p(f"sat({ell},20000000)")
    ell_r, rk, used, tried, maxp = (int(str(r[i])) for i in range(5))
    rows_repr = str(r[5])
    h = hashlib.sha256(rows_repr.encode()).hexdigest()[:16]
    assert rk == 12, (ell, rk)
    sat_summary.append((ell, used, tried, maxp))
    log(f"ell={ell} rank={rk}/12 rows={used} primes_tried={tried} "
        f"max_p={maxp} rows_sha256[:16]={h}")
log(f"ell-saturation: all {len(sat_summary)} odd primes ell<=1009 rank 12/12 "
    f"in {time.time()-t:.1f}s; max rows used "
    f"{max(s[1] for s in sat_summary)}, max p used "
    f"{max(s[3] for s in sat_summary)}")
log("=> index m=[O_K^*:H] divisible by no prime <=1009 (2-saturation gives "
    "m odd). Hence m=1 or m>=1013 (next prime), in fact every prime factor "
    "of m exceeds 1009. No upper bound on m is obtained here.")

# ---------- factor base principality + partial Minkowski sweep ----------
log("=== explicit principality: prime ideals above p<=10000 ===")
t = time.time()
sweep = p("""
cnt=0; fail=0;
forprime(pp=2,10000,
  dec=idealprimedec(nf,pp);
  for(i=1,#dec, pr=dec[i]; cnt++;
    alpha=nfbasistoalg(nf,bnfisprincipal(bnf,pr)[2]);
    if(denominator(nfalgtobasis(nf,alpha))!=1, fail++);
    if(abs(nfeltnorm(nf,alpha))!=idealnorm(nf,pr), fail++);
    if(nfeltval(nf,alpha,pr)!=1, fail++);
  )
);
[cnt,fail]""")
cnt, fail = int(str(sweep[0])), int(str(sweep[1]))
log(f"sweep p<=10000: {cnt} prime ideals, verification failures {fail}, "
    f"{time.time()-t:.1f}s ({cnt/(time.time()-t):.1f} ideals/s)")
assert fail == 0
log("each verified alpha is integral, |N alpha|=N P, v_P(alpha)=1, "
    "hence (alpha)=P exactly: all these prime ideals are principal, "
    "unconditionally (bnfisprincipal only proposes alpha).")
log(f"structural consequence: a Minkowski representative a (N a<=M) of any "
    f"class factors as (principal part above p<=10000) x (at most 3 prime "
    f"factors above p>10000, counting multiplicity, since 10000^4=1e16>M). "
    f"For ker psi this still allows [P], [PQ], [PQR] with large primes; "
    f"no dimension bound follows.")

# Belabas-Diaz y Diaz-Friedman GRH generation criterion at B=667,1000
for B in (667, 1000):
    r = p(f"""
    cnt=0; norms=[];
    forprime(pp=2,{B}, dec=idealprimedec(nf,pp);
      for(i=1,#dec, nn=idealnorm(nf,dec[i]);
        if(nn<={B}, cnt++; norms=concat(norms,[nn]))));
    [cnt,norms]""")
    norms_b = [int(str(x)) for x in r[1]]
    lhs = sum(math.log(nn)/nn**(m/2)*(1-m*math.log(nn)/math.log(B))
              for nn in norms_b for m in range(1, 30) if nn**m <= B)
    rhs = 0.5*ld - 1.9*25 - 0.785 + (2.468*25+1.832)/math.log(B)
    log(f"factor base N P<={B}: {len(norms_b)} prime ideals (all principal "
        f"by sweep); Belabas GRH criterion LHS={lhs:.4f} RHS={rhs:.4f} "
        f"holds={lhs>rhs}")

# save explicit generators for N P <= 1000 as a checkable certificate file
gens_path = os.path.join(HERE, "h2_c13_kerpsi_gens.txt")
ngens = 0
with open(gens_path, "w") as fh:
    fh.write("# C13 explicit generators alpha with (alpha)=P for prime ideals "
             "P, N P<=1000\n# g=z^25+4*sum(i=0,24,z^i); alpha=lift in z; "
             "verified integral, |N alpha|=N P, v_P(alpha)=1 in "
             "h2_c13_kerpsi.py\n")
    for prime in primes_upto(1000):
        p(f"dec=idealprimedec(nf,{prime})")
        n = int(str(p("#dec")))
        for i in range(1, n+1):
            nn = int(str(p(f"idealnorm(nf,dec[{i}])")))
            if nn > 1000:
                continue
            p(f"alpha=nfbasistoalg(nf,bnfisprincipal(bnf,dec[{i}])[2])")
            assert str(p("denominator(nfalgtobasis(nf,alpha))")) == "1"
            assert abs(int(str(p("nfeltnorm(nf,alpha)")))) == nn
            assert int(str(p(f"nfeltval(nf,alpha,dec[{i}])"))) == 1
            fh.write(f"p={prime} ideal_index={i} norm={nn} "
                     f"e={p(f'dec[{i}].e')} f={p(f'dec[{i}].f')} "
                     f"alpha={p('lift(alpha)')}\n")
            ngens += 1
gh = hashlib.sha256(open(gens_path, "rb").read()).hexdigest()
log(f"saved {ngens} explicit generators (N P<=1000) to {gens_path} "
    f"sha256={gh}")

# ---------- analytic h/m (numeric only) ----------
log("=== analytic h/m via Euler product (numeric, no tail bound) ===")
p(r"""
euler(X)={
  my(s=0.0, cnt=0);
  forprime(pp=2,X,
    cnt++;
    if(pp==2 || pp==269 || pp==538073 || pp==1167482317,
      my(dec=idealprimedec(nf,pp));
      s += log(1-1/pp);
      for(i=1,#dec, s -= log(1-pp^(-dec[i].f)));
    ,
      my(fa=factormod(g,pp));
      s += log(1-1/pp);
      for(i=1,#fa[,1], s -= fa[i,2]*log(1-pp^(-poldegree(fa[i,1]))));
    );
  );
  [cnt, exp(s)]
}
""")
# Res zeta_K = (2pi)^12 h R_K / sqrt|disc|  (r1=1,r2=12,w=2)
# R_H = m R_K  =>  h/m = Res * sqrt|disc| / ((2pi)^12 R_H)
pred_res_if_h_eq_m = (2*math.pi)**12 * R_H / math.sqrt(abs(disc))
log(f"predicted Res if h=m: {pred_res_if_h_eq_m:.10f}")
for X in (1000, 10000, 100000, 1000000):
    t = time.time(); r = p(f"euler({X})")
    A = float(str(r[1]))
    log(f"X={X}: primes={r[0]} A(X)={A:.10f} "
        f"h/m estimate={A/pred_res_if_h_eq_m:.6f} ({time.time()-t:.1f}s)")
log("numeric reading: h/m ~ 1.000, consistent with h=m=1 (GRH bnfinit). "
    "Combined with ell-saturation: either m=1, or m>=1013 with all prime "
    "factors >1009 and (numerically) h~m>=1013. The Euler tail is NOT "
    "rigorously bounded here; unconditional explicit Chebotarev/Linnik "
    "bounds (least nonprincipal prime ideal) are of size |disc|^A, "
    "A>=2 in current explicit forms, i.e. >> 10000, so the sweep + "
    "saturation do not exclude the large-m alternative.")

# ---------- annihilator table ----------
log("=== annihilator pattern vs k=dim ker psi ===")
log("k: dimSel=3+k rank<=3+k dimVann>=9-k  pattern?")
for k in range(8):
    pat = ("W=U_F (dim9), explicit c in W: YES" if k == 0 else
           "W subset U_F, dim W>=%d, c may pair nontrivially with "
           "Phi(extra): NOT implied" % (9-k))
    log(f"k={k}: dimSel={3+k} rank<={3+k} dimVann>={9-k}  {pat}")
log("threshold dimSel<=10 needs k<=7; pattern needs k=0 or Phi(extra "
    "classes) computed / multi-differential argument. Rank bound alone "
    "does not give the pattern (W could be {c in U_F : c0=0}, dim 8).")

log("VERDICT: NO-GO for unconditional ker psi=0, dim ker psi<=7, or "
    "annihilator pattern from relation-matrix/saturation/genus/partial "
    "Minkowski data at feasible bounds. Partial certificates above are "
    "unconditional; the missing input is exactly a generation bound for "
    "Cl_K (Minkowski 2.27e14 unconditional vs Bach 1.33e5 GRH) or an "
    "equivalent global bound on Cl_K[2]/ker psi.")
log("end", datetime.datetime.now(datetime.timezone.utc).isoformat(),
    f"total {time.time()-T0:.1f}s")
