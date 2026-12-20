# C7 true local rows: quad-pair / divisor beta construction (paste-ready)

Date: 2026-12-19. Scope: no Lean/git/heavy CAS. Light GP toy
only (below). Main agent applies to `drafts/c7_selmer_export.gp`
+ runs serialized. Evidence: `drafts/c7_beta_more_families.md`
(point span saturates 3/6 at v=2), `drafts/c7_rank14_audit.md`
+ `drafts/c7_row5_row13.md` (spans 6/2/2/3 via iso-completion,
M rank 14, ker 4; 5 iso rows add only 2 global rank where 5 are
needed; norm + point rows rank 12 with unique dependence
row5=row13 = reciprocity for beta0=-1/z). Nothing committed.

## 0. What this replaces and why

Iso-completed rows are betas in *some* maximal isotropic of
ker N_v, chosen within-place only. They are not proved in
Im delta_v and empirically add only 2/5 global rank. This sheet
constructs betas that are in Im delta_v **by construction**
(divisor-shaped, with a square certificate), searches them
after the point loop and before iso-completion, and accepts
greedily by **global** rank increase (norm rows + all previous
places + current rows), reserving within-place-only rows for a
logged dependent fill. Iso-completion stays as same-run
fallback; if it fires, the export flag downgrades as now and
the rows do not count as B2a witnesses.

Pre-registered expectation if dim Sel = 1 is right: v=2 quad
rows add +3 global (norm 5 -> 11 with point rows), v=3 quad
rows add +2, v=17 point rows add +1 (row13 reciprocity
dependence), v=P point rows add +3: total rank 17, depUsed
(from this search) = 0. Any other outcome is a measurement,
not an assert to force: see stop rules in section 5.

## 1. Mathematics (normalisation pinned)

Curve X^2 = f(y), f = 1 + 4*sum_{i=1}^{13} y^i, theta = 1/z,
f(theta) = 0, K = Q(theta). Point row beta = y0 - theta.
For an effective divisor D = sum P_i, P_i = (y_i, sqrt(f(y_i)))
over Q_v-bar, Galois-stable, deg D = m, with monic
P(y) = prod (y - y_i) in Q_v[y] (in practice Q[y]):

  beta_D = prod (y_i - theta) = (-1)^m P(theta).

Sign is load-bearing for odd m (m=1: -(theta-y0) = y0-theta;
m=2: P(theta)). Do not "absorb" it. A divisor containing
infinity reduces to lower m, so finite support suffices.
Repeated roots give square-class-trivial factors; require P
separable. Require Res(f,P) != 0 (no y_i a Weierstrass root;
else beta = 0 in K).

Norm identity (toy-verified m=2,3, section 6):

  N_{K/Q}(beta_D) = Norm_A(R) / 4^m,
  A = Q[y]/(P), R = f mod P,

since prod_i R(y_i) = prod_i f(y_i) and
N(beta) = prod_j prod_i (y_i - theta_j) = prod_i f(y_i)/4.
So N(beta) a Q_v-square iff Norm_A(R) is (4^m is a square).
Norm_A(R) = polresultant(P,R) for monic P.

Certificate beta_D in Im delta_v: f(y_i) a square in
Q_v(y_i) for every root, equivalently R a square in
A_v = Q_v[y]/(P) (P separable => A_v is a product of fields,
square iff componentwise). Two certifiable families:

- **Family Q (quad pairs).** P = (y-a)^2 - d*b^2, roots
  a +/- b*sqrt(d), d a nonsquare class in Q_v^*/sq, b != 0.
  R = A1*y + B0, f(a+b*sqrt(d)) = U + V*sqrt(d) with
  U = B0 + A1*a, V = A1*b. Certificate: U+V*sqrt(d) a square
  in L = Q_v(sqrt(d)), tested exactly by idealstar/ideallog
  in the quadratic field Q(sqrt(d)) at the unique prime above
  v (same machinery as coord2 at v=2, degree 2): valuation
  even + ideallog(unit part) even mod bid with modulus
  pr^(2e+1), whose kernel 1+pr^(2e+1) lies in squares.
  Cheap pre-filter: N = U^2 - d*V^2 = Norm_A(R) a Q_v-square
  (necessary; issquareQp already in exporter).
- **Family C (divisor polys).** Monic integer P, deg m=3,4
  (m=5,6 only at odd v, see cap below), small coeffs + integer
  variants (shifts y+/-2, roots doubled). Certificate: Hensel
  square test for R in A_v: exists s, deg s < m, integer
  coeffs, s^2 = R mod (P, mod0), mod0 = 8 if v=2 else v, and
  s a unit in A_v/vA_v (polresultant(P,s) not divisible by v).
  Then Newton iteration converges in A_v (v=2: error valuation
  >= 3, correction e/(2s) has valuation >= 2, error squares;
  odd v: standard). Sufficient, not necessary: failure is a
  false negative, never accept on failure. Search s coeffs
  mod mod0: mod0^m trials, so m <= 4 at v=2 (8^4 = 4096),
  m <= 6 at v=3 (3^6 = 729). Half-scaled (roots/2) variants
  are excluded: P non-integral breaks the Hensel setup;
  Family Q already covers denominator-4 roots at m=2.

Certified betas are pairwise isotropic and self-isotropic
(Im delta_v isotropic); the code asserts this as a consistency
check on coord/Gram/cert, it is not a search filter. If
#rows reaches targets[vi] with all rows certified, the span
is Im delta_v provided targets[vi] = dim Im delta_v (the
pipeline dimension table; that equality is itself under audit
at v=3, where point rows are all zero).

## 2. Block T1: helpers (insert after rankrows, before candidates)

Uses only exporter state already defined there (issquareQp,
fcurve) plus g/coordFast/rowFast/pairCoord at call time.
GP traps respected: one-line signatures, no polgcd (does not
exist; unit test via polresultant), idealpow not pr^k
(pr is a prime structure, pr^k is a type error).

```gp
\\ ---- true local rows: divisor-shaped betas (Family Q/C) ----
\\ beta from monic P coeff vector c ascending (c[m+1]=1):
\\ beta = (-1)^m P(theta), theta=1/z, rev poly in x=z.
betaFromCoeffs(c) = {
  my(m=#c-1, rev=sum(i=0,m,c[i+1]*x^(m-i)));
  (-1)^m*Mod(rev,g)/Mod(x,g)^m;
};
\\ nonsquare d classes for quad pairs at place p
quadDs(p) = {
  if(p==2, return([5,-1,-5,2,10,-2,-10]));
  my(u=2);
  while(kronecker(u,p)!=-1, u++);
  [u,p,u*p];
};
\\ exact square test U+V*sqrt(d) in Q_p(sqrt(d)), d nonsquare
\\ in Q_p. Cache per (d,p): [nfL,pr,pi,bid].
quadCacheKeys=[]; quadCacheData=[];
squareInQuad(d,p,U,V) = {
  if(U==0 && V==0, return(0));
  my(idx=0);
  for(i=1,#quadCacheKeys,
    if(quadCacheKeys[i]==[d,p], idx=i; break));
  if(idx==0,
    my(nfL=nfinit(y^2-d), prs=idealprimedec(nfL,p));
    if(#prs!=1,
      error(Str("squareInQuad: d square in Qp d=",d," p=",p)));
    my(pr=prs[1], pi=nfbasistoalg(nfL,pr.gen[2]),
       bid=idealstar(nfL,idealpow(nfL,pr,2*(pr.e)+1),2,2));
    if(idealval(nfL,pi,pr)!=1,
      error("squareInQuad: pi not uniformiser"));
    quadCacheKeys=concat(quadCacheKeys,[[d,p]]);
    quadCacheData=concat(quadCacheData,[[nfL,pr,pi,bid]]);
    idx=#quadCacheKeys);
  my(dat=quadCacheData[idx], nfL=dat[1], pr=dat[2],
     pi=dat[3], bid=dat[4],
     alpha=Mod(U+V*y,y^2-d), v=idealval(nfL,alpha,pr));
  if(v%2!=0, return(0));
  my(lg=ideallog(nfL,alpha/pi^v,bid));
  vecmax(lg%2)==0;
};
\\ Hensel cert: R square in Q_p[y]/(P), P monic integer,
\\ R integer poly deg<m. Sufficient only; 0 = uncertified.
henselSquareCert(P,R,p) = {
  my(m=poldegree(P), mod0=if(p==2,8,p), total=mod0^m);
  for(code=0,total-1,
    my(s=0, tmp=code);
    for(i=0,m-1, s=s+(tmp%mod0)*y^i; tmp=tmp\mod0);
    if(polresultant(P,s)%p==0, next);
    my(diff=lift(Mod(s^2-R,P)), ok=1);
    for(i=0,m-1,
      if(polcoeff(diff,i)%mod0!=0, ok=0; break));
    if(ok, return(1)));
  0;
};
\\ classify a candidate beta: [row,cbeta,code]
\\ code 0 = within-place dependent (incl. zero row),
\\ 1 = accept (global rank increases), 2 = reserve
\\ (within-place new, global dependent). No isotropy assert
\\ here: uncertified divisor candidates must not crash it.
rowCode(vi,beta,rows,globalRows) = {
  my(cbeta=coordFast(vi,beta), row=rowFast(vi,beta));
  if(rankrows(concat(rows,[row]))==rankrows(rows),
    return([row,cbeta,0]));
  if(rankrows(concat(globalRows,[row]))>rankrows(globalRows),
    return([row,cbeta,1]));
  [row,cbeta,2];
};
\\ isotropy consistency assert for CERTIFIED betas only
assertTrueBeta(vi,cbeta,betacoords) = {
  assert(pairCoord(vi,cbeta,cbeta)==0,
    "true beta self-pairing != 0: coord/Gram/cert bug");
  for(k=1,#betacoords,
    assert(pairCoord(vi,cbeta,betacoords[k])==0,
      "true beta isotropy fails: coord/Gram/cert bug"));
};
```

## 3. Block T2: search (insert after isoComplete2, before main)

globalRows0 = norm rows + previous places' rows (caller);
current rows are added inside. Returns
[rows,betas,betacoords,wits,depUsed]. depUsed counts accepted
rows that did not increase global rank (reserve fill only).
Caps are logged, never silent: classifyAttempts cap 2000 per
place (coordFast at v=2 is the expensive step; point loop
already does ~2000 of them in ~14 s).

```gp
trueRowSearch(vi,p,rows0,betas0,betacoords0,wits0,target,globalRows0) = {
  my(rows=rows0, betas=betas0, betacoords=betacoords0,
     wits=wits0, globalRows=concat(globalRows0,rows0),
     reserve=[], depUsed=0, attempts=0, done=0);
  \\ ---- Family Q: quad pairs, d outer, radius shells inner
  my(ds=quadDs(p), q=if(p==2,4,if(p==3,3,1)),
     Amax=if(p==2,40,30));
  for(di=1,#ds,
    if(done, break);
    my(d=ds[di], tried=0, normpass=0, certpass=0,
       zerocoord=0, acc=0, res=0);
    for(shell=0,Amax,
      if(done, break);
      for(A=-shell,shell,
        if(done, break);
        for(B=1,shell,
          if(max(abs(A),B)!=shell, next);
          my(a=A/q, b=B/q,
             P=y^2-2*a*y+(a^2-d*b^2));
          tried++;
          my(R=lift(Mod(fcurve(y),P)),
             U=polcoeff(R,0)+polcoeff(R,1)*a,
             V=polcoeff(R,1)*b, N=U^2-d*V^2);
          if(!issquareQp(N,p), next);
          normpass++;
          if(!squareInQuad(d,p,U,V), next);
          certpass++;
          attempts++;
          if(attempts>2000,
            print("true-row classify cap hit v=",p);
            done=1; break);
          my(beta=betaFromCoeffs([a^2-d*b^2,-2*a,1]),
             rc=rowCode(vi,beta,rows,globalRows));
          if(vecmax(rc[2])==0, zerocoord++);
          if(rc[3]==0, next);
          assertTrueBeta(vi,rc[2],betacoords);
          assert(norm(beta)==N/16,
            "quad beta norm != N/16: sign/coeff bug");
          my(wit=[p,"quadpair",d,a,b]);
          if(rc[3]==1,
            rows=concat(rows,[rc[1]]);
            betas=concat(betas,[beta]);
            betacoords=concat(betacoords,[rc[2]]);
            wits=concat(wits,[wit]);
            globalRows=concat(globalRows,[rc[1]]);
            acc++;
            print("v=",p," quadpair d=",d," a=",a," b=",b,
                  " span=",#rows,"/",target);
            if(#rows>=target, done=1; break);
          ,
            reserve=concat(reserve,[[rc[1],beta,rc[2],wit]]);
            res++;
          );
        );
      );
    );
    print("v=",p," quad d=",d," tried=",tried,
          " normpass=",normpass," certpass=",certpass,
          " zerocoord=",zerocoord," accepted=",acc,
          " reserve=",res," span=",#rows,"/",target);
  );
  \\ ---- Family C: divisor polys m=3..6 (cert cap m<=4 at 2)
  if(#rows<target,
    for(mi=1,4,
      if(done, break);
      my(m=[3,4,5,6][mi]);
      if(p==2 && m>4,
        print("v=2 divisor m=",m,
              " skipped: Hensel cert cap 8^m, quad/m3/m4 first");
        next);
      my(Bnd=if(m==3,2,1), base=2*Bnd+1, total=base^m,
         tried=0, normpass=0, uncert=0, acc=0, res=0);
      for(code=0,total-1,
        if(done, break);
        my(c=vector(m+1), tmp=code);
        for(i=1,m, c[i]=(tmp%base)-Bnd; tmp=tmp\base);
        c[m+1]=1;
        \\ variants: base, shift +2, shift -2, roots doubled
        for(var=1,4,
          if(done, break);
          my(P=sum(i=0,m,c[i+1]*y^i));
          if(var==2, P=subst(P,y,y+2));
          if(var==3, P=subst(P,y,y-2));
          if(var==4,
            P=sum(i=0,m,c[i+1]*2^(m-i)*y^i));
          tried++;
          if(polresultant(P,deriv(P,y))==0, next);
          my(R=lift(Mod(fcurve(y),P)),
             NormA=polresultant(P,R));
          if(!issquareQp(NormA,p), next);
          normpass++;
          my(cv=vector(m+1,i,polcoeff(P,i-1)),
             beta=betaFromCoeffs(cv),
             rc=rowCode(vi,beta,rows,globalRows));
          attempts++;
          if(attempts>2000,
            print("true-row classify cap hit v=",p);
            done=1; break);
          if(rc[3]==0, next);
          if(!henselSquareCert(P,R,p),
            uncert++; next);
          assertTrueBeta(vi,rc[2],betacoords);
          assert(norm(beta)==NormA/4^m,
            "divpoly beta norm != NormA/4^m: sign/coeff bug");
          my(wit=[p,"divpoly",cv]);
          if(rc[3]==1,
            rows=concat(rows,[rc[1]]);
            betas=concat(betas,[beta]);
            betacoords=concat(betacoords,[rc[2]]);
            wits=concat(wits,[wit]);
            globalRows=concat(globalRows,[rc[1]]);
            acc++;
            print("v=",p," divpoly m=",m," coeffs=",cv,
                  " span=",#rows,"/",target);
            if(#rows>=target, done=1; break);
          ,
            reserve=concat(reserve,[[rc[1],beta,rc[2],wit]]);
            res++;
          );
        );
      );
      print("v=",p," divpoly m=",m," tried=",tried,
            " normpass=",normpass," uncertifiedIndependent=",
            uncert," accepted=",acc," reserve=",res,
            " span=",#rows,"/",target);
    );
  );
  \\ ---- reserve fill: certified, within-place new, global dep
  while(#rows<target && #reserve>0,
    my(r=reserve[1]);
    reserve=if(#reserve>1,
      vector(#reserve-1,i,reserve[i+1]), []);
    if(rankrows(concat(rows,[r[1]]))==rankrows(rows), next);
    assertTrueBeta(vi,r[3],betacoords);
    if(rankrows(concat(globalRows,[r[1]]))
         ==rankrows(globalRows),
      depUsed++;
      print("v=",p," reserve fill (global dependent) wit=",
            r[4]," depUsed=",depUsed));
    rows=concat(rows,[r[1]]);
    betas=concat(betas,[r[2]]);
    betacoords=concat(betacoords,[r[3]]);
    wits=concat(wits,[r[4]]);
    globalRows=concat(globalRows,[r[1]]);
  );
  [rows,betas,betacoords,wits,depUsed];
};
```

Note `done` after classify cap also skips Family C: cap means
certified candidates are abundant but not independent, which
is itself the measurement (section 5); do not then burn the
divisor enumeration in the same slot.

## 4. Block T3: call site + witness JSON + bookkeeping

(a) Global init, next to `isoUsed = 0;`:

```gp
depUsed = 0;
```

(b) In the local loop, immediately after the point-candidate
loop and **before** the existing
`if(FAST && #rows < targets[vi], ... iso-completing ...)`:

```gp
  if(FAST && #rows < targets[vi],
    my(normList=vector(5,i,vector(18,j,normrows[i,j])),
       tr=trueRowSearch(vi,p,rows,betas,betacoords,wits,
                        targets[vi],
                        concat(normList,allrows)));
    rows=tr[1]; betas=tr[2]; betacoords=tr[3]; wits=tr[4];
    depUsed += tr[5];
    print("true-row search v=",p," span=",#rows,"/",
          targets[vi]," depUsed=",depUsed));
```

(c) Move the `Md0` computation/assert **before**
`assert(rk == 17, ...)` and name provenance in the message
(rank 17 is an expectation under audit, not internal
consistency; ker basis already printed):

```gp
Md0 = vector(18, i, sum(j=1,18, M[i,j]*d0[j]) % 2);
assert(vecmax(Md0)==0, "d0 not in ker M: pairing/basis/generator bug, stop");
assert(rk == 17, Str("rank M != 17: rk=",rk," isoUsed=",isoUsed," depUsed=",depUsed," (expectation under audit, see c7_true_local_rows.md)"));
```
(delete the later duplicate Md0 lines).

(d) witjson: add quadpair/divpoly branches **before** the
point branch (point branch does numerator(w[2]), which crashes
on a string tag — same trap as iso):

```gp
witjson = Str("[", concat(vector(#witnesses,i,
  my(w=witnesses[i]);
  if(w[2] == "iso",
    Str(if(i>1,",",""), "{\"v\":", w[1],
        ",\"family\":\"iso\"",
        ",\"poolExponents\":", jvec(w[3]),
        ",\"poolLabels\":", sigJstrvec(w[4]), "}"),
  if(w[2] == "quadpair",
    Str(if(i>1,",",""), "{\"v\":", w[1],
        ",\"family\":\"quadpair\",\"d\":", w[3],
        ",\"a\":[", numerator(w[4]), ",", denominator(w[4]), "]",
        ",\"b\":[", numerator(w[5]), ",", denominator(w[5]), "]",
        ",\"squareCertificate\":\"f(a+b*sqrt(d)) square in Q_v(sqrt(d)), idealstar ideallog\"}"),
  if(w[2] == "divpoly",
    Str(if(i>1,",",""), "{\"v\":", w[1],
        ",\"family\":\"divpoly\",\"coeffs\":", jvec(w[3]),
        ",\"squareCertificate\":\"f mod P square in Q_v[y]/(P), Hensel\"}"),
    Str(if(i>1,",",""), "{\"v\":", w[1],
        ",\"y0\":[", numerator(w[2]), ",", denominator(w[2]), "]",
        ",\"fY0\":\"", numerator(w[3]), "/", denominator(w[3]), "\"",
        ",\"squareCertificate\":\"even valuation and unit square class (issquareQp)\"}"))))), "]");
```

(e) Flag + RESULT: betaWitFlag text when isoUsed==0 becomes
`"beta witnesses EXACT (point) / EXACT-divisor (quadpair/divpoly: cert exporter-asserted, row verifier-recomputed)"`;
append `" depUsed=", depUsed` to the RESULT print.
Verifier update in the same edit, before the run: recompute
beta from witness (quadpair: coeffs [a^2-d*b^2,-2a,1];
divpoly: coeffs as exported) via betaFromCoeffs formula,
coord/row from localRowsFast Gram+coordGens, check row equals
the corresponding M row, isotropy vs other betaCoords, and
norm(beta) square class at v. The square certificate itself
is exporter-asserted (idealstar/Hensel), not verifier-
recomputed: flag says so, do not upgrade silently.

## 5. Acceptance, budget, stop rules

Acceptance unchanged in shape, provenance now explicit:
spans 6/2/2/3, every local row point/quadpair/divpoly
certified (isoUsed=0), M rank 17, ker <d0>, sigma 15/15,
cond1=1, g0ok=1, RESULT/EXIT + verifier PASS same slot.
depUsed=0 predicted (section 0); depUsed>0 with isoUsed=0 is
a genuine measurement that true local rows are more dependent
than reciprocity budgets — report rank/ker as measured, do
not re-choose rows to force 17.

Budget (worst case, stop-at-span expected much earlier):
v=2 quad tried <= 7*81*40 = 22680 remainder+norm filters,
squareInQuad only on norm-pass, coordFast only on cert-pass,
classify cap 2000. v=3 quad tried <= 3*61*30 = 5490.
Divisor tried <= 4*(125+81+243+729) = 4712, Hensel only on
independent norm-pass candidates. One serialized slot,
timeout 1800, log per-d/per-m lines are the span evidence.

Stop rules:
- Quad exhausted (all d, Amax reached) span<target: Family C
  runs same slot; both exhausted: iso fallback same slot,
  flag downgrades, **no second widening slot** (Amax/q/Bnd)
  without a dimension argument for where the missing
  directions live.
- Classify cap hit with certpass abundant but code 0/reserve
  only: Im delta_v restriction to ambient has rank < target
  (at v=3 possibly 0, as point rows suggest). Restate
  target/expected rank before any assert is reset; iso rows
  filling such a place are phantom conditions.
- assertTrueBeta or norm assert fires: stop, coord/Gram/cert
  bug, do not relax to a filter.

## 6. Toy validation (light GP, EXIT:0, <1 s)

Toy curve t=3 (f=1+4(y+y^2+y^3), g reciprocal), p=2:
squareInQuad correct on 10 known cases across
d=5,-1,2,-3 (squares (3+sqrt5)^2, (1+i)^2, (1+sqrt2)^2,
(2+sqrt-3)^2 accepted; norm-nonsquare and odd-valuation
rejected; bid.cyc all entries in {1,2} for every d at p=2,3).
henselSquareCert: positive y^2 mod (y^3-2y+1) at p=2 and
(y+1)^2 at p=3 accepted, R=y at p=2 rejected. (First toy
choices (y+1)^2 at p=2, (y+2)^2 at p=3 correctly rejected:
s not a unit mod p, polresultant(P,s) divisible by p — the
unit condition is load-bearing, not decorative.)
Norm identity: m=2 P=y^2+2y+3, norm(beta)=169/16=NormA/16;
m=3 P=y^3-2y+1, norm(beta)=-923/64=NormA/64 with the
(-1)^m sign in betaFromCoeffs. Quad search on toy at p=2,
a,b half-integers |A|,B<=8: tried=952, normpass=528,
certified=234 — certified quad betas are abundant, so at C7
the binding constraint should be row independence, not
existence; if C7 certpass is instead near zero, that itself
localises the bug (remainder/U/V or squareInQuad cache key).

Blocks T1+T2 extracted verbatim: definitions-load DEFS_OK
with stubbed exporter state (g/fcurve/issquareQp/rankrows/
coordFast/rowFast/pairCoord), quadDs(2)=[5,-1,-5,2,10,-2,-10],
quadDs(3)=[2,3,6] (same classes as [-1,3,-3]), and a stub
smoke run of trueRowSearch at v=2, target 1, accepted
quadpair d=5, a=-1, b=1 after tried=25, normpass=3,
certpass=1, with the norm(beta)=N/16 assert green on the
real C7 f. Not toy-validated: trueRowSearch against real
coordFast/rowFast/Gram (needs exporter state; the serialized
run is the test), witjson string assembly, verifier branches.

## Friction footer

- Trouble: iso-completion met every within-place span target
  while adding only 2/5 global rank, because "maximal
  isotropic + within-place independent" was silently treated
  as "in Im delta_v + globally independent". The earlier
  Family Q/C design (c7_beta_more_families.md) also had the
  beta sign "absorbed" (wrong for odd m), norm filter stated
  as Res(f,P) square (sign (-1)^m missing), and an L-square
  criterion via (U+sqrt(N))/2 that is not rational and cannot
  be fed to issquareQp.
- Rule: a local row counts only with (i) beta proved in
  Im delta_v by a named certificate (point / quadpair
  idealstar / divpoly Hensel), (ii) sign and norm identity
  stated with (-1)^m and asserted in code on accepted rows,
  (iii) acceptance measured by global rank increase against
  norm + all previous places, with dependent fills logged
  and budgeted against the one reciprocity dependence.
  Certificate tests must be implementable in the exporter's
  own arithmetic (idealstar/ideallog, Hensel mod 8/p), toy-
  validated on known square/non-square pairs including the
  unit-condition edge cases, before they gate a CAS slot.
- Expected effect: span targets can no longer be met by
  phantom rows; either rank 17 is reached with witness-backed
  rows, or the deficit is measured on true rows and the
  dim-Sel expectation is revised on evidence.
