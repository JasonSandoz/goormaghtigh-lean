\\ c19_exporter_port.gp -- Branch B C19 (t=19) Selmer + JSON export.
\\ Port per drafts/c19_halving_runbook.md sec.2: computation above
\\ the stacked-matrix tail is drafts/c19_selmer_fast.gp verbatim
\\ (true-row search + iso-completion preserved byte-identical;
\\ fast3 produced isoUsed=1 at v=2, true span 17/18), plus the
\\ schema-v2 JSON tail of drafts/c13_selmer_fast_json.gp adapted
\\ to C19 shapes. Only non-tail edits: this header, fail label,
\\ rectangular f2solve (kernel-cert L solve), coeffrow 13->37,
\\ fastJson keyed by prime over 7 places (copied C7 version
\\ hardcoded 4 places and would drop/mislabel C19 places), and
\\ stale-JSON removal at main() start.
\\ Schema v2 for drafts/generic_selmer_verifier.py, with honest
\\ extras: kerDimUpper (= kerDim + isoUsed; quote 7, not bare 6),
\\ kerDimNoIsoRows (exact, iso rows deleted; exporter-computed,
\\ 6 or 7, never guessed), top-level testLabels/testCoeffs
\\ echoing stollSigma verbatim (cond2 halving input, same
\\ sig[5]/sig[6] source and builders, cannot drift).
\\ Sigma is fed the FULL 52x6 kernel basis B + computed
\\ d0Coords (fast3 fed d0 alone, s=1); sigmaMatrix 39x6,
\\ sigmaD0 length 39, testCoeffs 39 rows x 37 [num,den] pairs.
\\ Run (main agent only, serialized, one heavy CAS job at a
\\ time; this file was written/parse-checked, NOT run):
\\   cd ~/workspace/goormaghtigh-lean
\\   PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 1800 \
\\     gp -q drafts/c19_exporter_port.gp \
\\     > drafts/pari_20261219_c19_selmer_fast_json.log 2>&1; echo EXIT:$?
\\ (log date = actual run date; do not backdate.)
\\ Exports drafts/c19_selmer_export.json (fileopen "w", object
\\ only; stale JSON removed at start so a failed run leaves no
\\ partial/stale export). RESULT printed only after write closes.
\\ Verify (same CAS slot):
\\   python3 drafts/generic_selmer_verifier.py \
\\     drafts/c19_selmer_export.json --expect-t 19 \
\\     --expect-primes 2,3,433,467,22259,393611657377,362510470041896853815854444840444253302767198698173
\\   Expect GRH + ALGEBRAIC-B2a iso warnings; canonical must
\\   fail (GRH, isoUsed=1). omittedModelBadPrimes=[] (index
\\   262144=2^18, odd index part 1: no 269-style audit owed;
\\   do not copy C13 [269]).
\\ Normalisation: odd-degree model X^2=f(y), S-unit ambient,
\\ S_fin=[2,3,433,467,22259,393611657377,P51], D0 counted,
\\ torsion not subtracted. Gens pinned: a0=-1, a1..a18=bnf.fu,
\\ a19=x^19/2 (piIdx 20), a20..a51 principal gens of rest
\\ primes in dec order.
\\ Expected (fast3; any drift = stop, diagnose, do not
\\ re-baseline): M 52x52 rank 46 kerDim 6, beta spans
\\ 18/2/6/4/5/5/4, sigma 39x6 kerSigmaDim 0 cond1 1, and
\\ exactly RESULT c19_selmer rank=46 kerDim=6
\\   sigma_rank=39/39 cond1=1 g0ok=1 isoUsed=1 depUsed=0 GRH=1
\\ Outcome asserts vs fast3 are reports (RESULT + verifier
\\ expectedKerDim=6), not aborts: a drifted-but-self-consistent
\\ JSON is written and judged, never silently trusted.
\\ Internal identities (M*B=0, L*B=I, B*L+C*M=I, B*d0Coords=d0,
\\ Md0=0, spans, witness counts, iso count) hard-assert pre-write.
\\ Empty-guarded JSON writers throughout (jvec/jmat/sigJ*):
\\ empty kerSigmaBasis (6x0) is the cond1 success shape.
\\
default(parisize, 4000000000);
stage(name) = { my(t=gettime()); print("stage ", name, " ms=", t-TSTAGE, " total_ms=", t-T0); TSTAGE=t; };
fail(msg) = { print("RESULT c19_selmer FAIL ", msg); error(msg); };
assert(c, msg) = if(!c, fail(msg));
fcurve(y) = 1 + 4*sum(i=1,37,y^i);
issquareQp(r,p) = {
  if(r==0, return(0));
  my(v=valuation(r,p));
  if(v%2!=0, return(0));
  my(u=r/p^v);
  if(p==2,
    return(((numerator(u)%8)*lift(Mod(denominator(u),8)^-1))%8==1),
    return(kronecker(numerator(u)*denominator(u),p)==1));
};
pairing(alpha,beta,prs) = prod(i=1,#prs, nfhilbert(nf,alpha,beta,prs[i]));
rowfor(beta,prs) = vector(52, j, (1-pairing(gens[j],beta,prs))/2);
rankrows(rows) = if(#rows==0, 0, matrank(Mod(matrix(#rows,52,i,j,rows[i][j]),2)));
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
candidates(p) = {
  my(c=[]);
  if(p==2,
    c = [0,2,4,6,8,10,-2,-4];
    for(k=1,40, c=concat(c,[2/(2*k+1), -2/(2*k+1), 2*(2*k+1), -2*(2*k+1)]));
    for(k=0,40, c=concat(c,[(8*k+5)/4, -(8*k+5)/4]));
    for(k=0,20, c=concat(c,[(8*k+1)/16, (8*k+1)/(16*3), (8*k+1)/(16*5), (8*k+1)/(16*7)]));
    for(a=0,60, for(b=1,60, c=concat(c,[a/b,-a/b,a/(4*b),-a/(4*b)])));
    return(c));
  for(k=0,2000, c=concat(c,[k]); if(k>0, c=concat(c,[-k])));
  for(k=1,60, c=concat(c,[k/p,-k/p,k/p^2,-k/p^2]));
  for(a=0,60, for(b=1,60, c=concat(c,[a/b,-a/b])));
  c;
};
f2solve(A,b) = {
  \\ solve A*z=b over F2, A nr x nc; return z (length nc) or []
  \\ (rectangular version from selmer_export_general.gp; the
  \\ copied square-only version cannot solve B~ * z = e_i)
  my(nr=matsize(A)[1], nc=matsize(A)[2],
     aug=matrix(nr,nc+1,i,j, if(j<=nc, A[i,j]%2, b[i]%2)),
     piv=vector(nc), r=1);
  for(c=1,nc,
    my(sel=0);
    for(i=r,nr, if(sel==0 && aug[i,c]==1, sel=i));
    if(sel==0, next);
    if(sel!=r, for(j=1,nc+1, my(tmp=aug[r,j]); aug[r,j]=aug[sel,j]; aug[sel,j]=tmp));
    for(i=1,nr, if(i!=r && aug[i,c]==1,
      for(j=c,nc+1, aug[i,j]=(aug[i,j]+aug[r,j])%2)));
    piv[c]=r; r++;
    if(r>nr, break);
  );
  for(i=1,nr,
    my(allzero=1);
    for(c=1,nc, if(aug[i,c]==1, allzero=0));
    if(allzero && aug[i,nc+1]==1, return([]));
  );
  my(z=vector(nc));
  for(c=1,nc, if(piv[c]>0, z[c]=aug[piv[c],nc+1]));
  z;
};
jvec(v) = if(#v==0,"[]",Str("[", concat(vector(#v,i,Str(if(i>1,",",""),v[i]))), "]"));
jmat(Mm) = if(matsize(Mm)[1]==0,"[]",Str("[", concat(vector(matsize(Mm)[1],i, Str(if(i>1,",",""), jvec(vector(matsize(Mm)[2],j,Mm[i,j]))))), "]"));
\\ coeffrow: 37 coeffs (degree 37; copied C7 version had 13)
coeffrow(gen) = {
  my(poly=lift(gen));
  Str("[", concat(vector(37,i,
    my(q=polcoeff(poly,i-1));
    Str(if(i>1,",",""), "[\"", numerator(q), "\",\"", denominator(q), "\"]"))), "]");
};
\\ ---- Stoll sigma pairing at P2 (drafts/sigma_export_patch.md) ----
\\ sigStage(gens, amb, t, P2, piIdx, Bmat, d0vec, d0coords):
\\   gens[piIdx] = uniformizer at P2; Bmat = kernelBasis (amb x s);
\\   d0vec ambient coords, d0coords coords in Bmat basis.
\\ Returns bundle, indices:
\\   1 localDim 2t+1        2 complete 0/1     3 rankAug
\\   4 ambientCandidateRank 5 testLabels       6 testElts
\\   7 pairMatAmb (sel x amb)                  8 pairMatAug (sel x ncols)
\\   9 candLabels           10 sigmaMatrix (sel x s)
\\   11 sigmaD0             12 pairVecMinusZ   13 pairVec4MinusTheta
\\   14 g0ok 0/1            15 kerSigmaDim     16 kerSigmaBasis (s x k)
\\   17 cond1 (-1 null/0/1) 18 d0coords        19 nCandCols
sigStage(gens, amb, t, P2, piIdx, Bmat, d0vec, d0coords) = {
  local(sigDim, s, extra, extraLab, cand, candLab, rows, sel,
        rnk, ambRank, ci, j, k, row, sym, newrank, pairAmb, pairAug,
        sigMat, sigmaD0, pvMinusZ, pvG0, g0ok, ker, kerDim,
        kerBasis, cond1, complete);
  sigDim = 2*t + 1;
  s = matsize(Bmat)[2];
  if(idealval(nf, gens[piIdx], P2) != 1,
     error("sigma: gens[piIdx] is not a uniformizer at P2"));
  for(j=1,amb,
    if(sum(k=1,s, Bmat[j,k]*d0coords[k]) % 2 != d0vec[j],
       error("sigma: Bmat*d0coords != d0vec")));
  extra = [Mod(-1,g), Mod(x,g), Mod(2,g)];
  extraLab = ["minus1", "z", "two"];
  for(k=1,4*t,
    extra = concat(extra, [1 + gens[piIdx]^k]);
    extraLab = concat(extraLab, [Str("one_plus_pi2_pow_", k)]));
  for(k=1,2*t,
    extra = concat(extra, [1 + Mod(x,g)^k]);
    extraLab = concat(extraLab, [Str("one_plus_z_pow_", k)]));
  cand = vector(amb + #extra, i,
    Mod(if(i <= amb, gens[i], extra[i-amb]), g));
  candLab = concat(vector(amb, i, Str("ambient_a", i-1)), extraLab);
  rows = []; sel = []; rnk = 0; ambRank = 0;
  for(ci=1,#cand,
    if(rnk >= sigDim && ci > amb, break);
    row = vector(#cand);
    for(j=1,#cand,
      sym = nfhilbert(nf, cand[ci], cand[j], P2);
      if(sym != 1 && sym != -1, error("sigma: hilbert symbol not +-1"));
      row[j] = (1 - sym)/2);
    newrank = matrank(Mod(matrix(#rows+1, #cand, i, j,
      if(i <= #rows, rows[i][j], row[j])), 2));
    if(newrank > rnk,
      rows = concat(rows, [row]);
      sel = concat(sel, [ci]);
      rnk = newrank);
    if(ci == amb, ambRank = rnk));
  if(ambRank == 0, ambRank = rnk);
  complete = if(rnk == sigDim, 1, 0);
  pairAmb = matrix(#sel, amb, i, j, rows[i][j]);
  pairAug = matrix(#sel, #cand, i, j, rows[i][j]);
  sigMat = matrix(#sel, s, i, j,
    sum(k=1,amb, pairAmb[i,k]*Bmat[k,j]) % 2);
  sigmaD0 = vector(#sel, i,
    sum(k=1,amb, pairAmb[i,k]*d0vec[k]) % 2);
  pvMinusZ = vector(#sel, i,
    (1 - nfhilbert(nf, cand[sel[i]], Mod(-x,g), P2))/2);
  if(pvMinusZ != sigmaD0,
     error("sigma: sigmaD0 != pairvec(-z): d0 construction bug"));
  pvG0 = vector(#sel, i,
    (1 - nfhilbert(nf, cand[sel[i]], 4 - 1/Mod(x,g), P2))/2);
  g0ok = if(pvG0 == pvMinusZ, 1, 0);
  ker = matker(Mod(sigMat, 2));
  kerDim = matsize(ker)[2];
  kerBasis = matrix(s, kerDim, i, j, lift(ker[i,j]));
  cond1 = -1;
  if(complete,
    cond1 = if(kerDim == 0, 1,
      if(kerDim == 1 &&
         vector(s, i, kerBasis[i,1]) == d0coords, 1, 0)));
  print("sigma rankAug=", rnk, "/", sigDim, " ambientCandRank=",
        ambRank, " sel=", #sel, " kerSigmaDim=", kerDim,
        " cond1=", cond1, " g0ok=", g0ok);
  [sigDim, complete, rnk, ambRank,
   vector(#sel, i, candLab[sel[i]]),
   vector(#sel, i, cand[sel[i]]),
   pairAmb, pairAug, candLab, sigMat, sigmaD0, pvMinusZ, pvG0,
   g0ok, kerDim, kerBasis, cond1, d0coords, #cand];
};
sigJvec(v) = if(#v==0,"[]",Str("[", concat(vector(#v, i, Str(if(i>1,",",""), v[i]))), "]"));
sigJmat(Mm) = if(matsize(Mm)[1]==0,"[]",Str("[", concat(vector(matsize(Mm)[1], i, Str(if(i>1,",",""), sigJvec(vector(matsize(Mm)[2], j, Mm[i,j]))))), "]"));
sigJstrvec(v) = if(#v==0,"[]",Str("[", concat(vector(#v, i, Str(if(i>1,",",""), "\"", v[i], "\""))), "]"));
sigBool(b) = if(b, "true", "false");
sigCoeffJson(elt) = {
  local(p, deg);
  p = lift(elt); deg = poldegree(g);
  Str("[", concat(vector(deg, i,
    Str(if(i>1,",",""), "[\"", numerator(polcoeff(p,i-1)),
        "\",\"", denominator(polcoeff(p,i-1)), "\"]"))), "]");
};
sigJson(sig) = Str( "{\"prime\":2,\"localDim\":", sig[1], ",\"complete\":", sigBool(sig[2]), ",\"rankAug\":", sig[3], ",\"ambientCandidateRank\":", sig[4], ",\"testLabels\":", sigJstrvec(sig[5]), ",\"testCoeffs\":[", concat(vector(#sig[6], i, Str(if(i>1,",",""), sigCoeffJson(sig[6][i])))), "]", ",\"sigmaPairingMatrix\":", sigJmat(sig[7]), ",\"sigmaPairingMatrixAug\":", sigJmat(sig[8]), ",\"candLabels\":", sigJstrvec(sig[9]), ",\"sigmaMatrix\":", sigJmat(sig[10]), ",\"sigmaD0\":", sigJvec(sig[11]), ",\"pairVecMinusZ\":", sigJvec(sig[12]), ",\"pairVec4MinusTheta\":", sigJvec(sig[13]), ",\"g0PairVecEqual\":", sigBool(sig[14]), ",\"kerSigmaDim\":", sig[15], ",\"kerSigmaBasis\":", sigJmat(sig[16]), ",\"cond1\":", if(sig[17] < 0, "null", sigBool(sig[17])), ",\"d0Coords\":", sigJvec(sig[18]), ",\"nCandCols\":", sig[19], ",\"flags\":\"pairing THEORY-BRIDGE-B2a/Stoll-S1a; cond1 finite F2, verifier-recomputed; fake-Selmer robust (stoll sec.3)\"}");

\\ ---- Fast local rows: coords + Gram (c7_fast_exporter_code.md) ----
\\ FAST=1: coord/Gram path. FAST=0: legacy nfhilbert everywhere.
FAST = 1;
FAST_SPOT = 1;          \\ spot-check 3 row entries/place vs legacy
FASTCALLS = 0;          \\ nfhilbert calls in Gram + spot-checks
fastDim = vector(7);    \\ [15,6,6,8]
fastG = vector(7);      \\ Gram matrices, dim x dim over F2
fastCoordGens = vector(7); \\ dim x 18 coord matrices of gens
fastMs = vector(7);
fastBetaCoords = vector(7);
bid2 = 0; pi2elt = 0; P2fast = 0;
oddPi = vector(7);      \\ oddPi[vi][k] uniformiser at dec[vi][k]

f2mat(M) = matrix(matsize(M)[1], matsize(M)[2], i, j, M[i,j] % 2);

\\ coord2: K_P2^*/squares -> F2^15, valuation parity + ideallog%2.
\\ bid2/pi2elt set by setupFastBid (Block B, early: structure cost
\\ unmeasured, no catchable GP timeout -- hang must cost ~nothing).
coord2(a) = {
  my(v = idealval(nf, a, P2fast), u = Mod(a, g) / pi2elt^v);
  if(idealval(nf, u, P2fast) != 0,
     error("coord2: unit part not a unit"));
  concat([v % 2], Vec(ideallog(nf, u, bid2) % 2));
};

\\ coordOdd: K_pr^*/squares -> F2^2 for odd pr.
\\ Legendre via residue-field norm: kronecker(lift(norm(r)), p).
\\ lift() is load-bearing (norm(r) is t_INTMOD; toy-verified).
\\ Never kronecker a Z-lift of r: wrong when f > 1.
coordOdd(a, pr, pi) = {
  my(v = idealval(nf, a, pr), u = Mod(a, g) / pi^v,
     r = nfmodpr(nf, u, pr));
  [v % 2, (1 - kronecker(lift(norm(r)), pr.p)) / 2];
};

coordFast(vi, a) = {
  if(vi == 1, return(coord2(a)));
  my(c = []);
  for(k=1, #dec[vi],
    c = concat(c, coordOdd(a, dec[vi][k], oddPi[vi][k])));
  c;
};

\\ Additive F2 pairing from coords: ca^T G_v cb.
pairCoord(vi, ca, cb) = {
  my(d = fastDim[vi], G = fastG[vi]);
  sum(i=1, d, sum(j=1, d, ca[i]*G[i,j]*cb[j])) % 2;
};
pairFast(vi, a, b) = pairCoord(vi, coordFast(vi,a), coordFast(vi,b));

\\ Row of pairings (gens[j], beta)_{v}, j=1..18, by dot product.
rowFast(vi, beta) = {
  my(c = coordFast(vi, beta), d = fastDim[vi],
     CG = fastCoordGens[vi], G = fastG[vi]);
  vector(52, j,
    sum(i=1, d, sum(k=1, d, CG[i,j]*G[i,k]*c[k])) % 2);
};

\\ Gram from representatives: C = coord matrix of reps (columns),
\\ P = pairing matrix of reps (nfhilbert, upper triangle + symmetry
\\ assert on one off-diagonal), G = C^{-T} P C^{-1} over F2.
\\ prs = primes above the place (pairing = product over prs).
gramFromReps(vi, reps, prs) = {
  my(d = #reps, C, P, Ci, G, sym);
  C = matrix(d, d, i, j, coordFast(vi, reps[j])[i]);
  if(matrank(Mod(C,2)) != d,
     error(Str("fast: reps do not span V_v, vi=", vi)));
  P = matrix(d, d);
  for(i=1, d, for(j=i, d,
    sym = prod(k=1, #prs, nfhilbert(nf, reps[i], reps[j], prs[k]));
    FASTCALLS += #prs;
    if(sym != 1 && sym != -1, error("fast: hilbert symbol not +-1"));
    P[i,j] = (1 - sym)/2; P[j,i] = P[i,j];
  ));
  if(d >= 2,
    sym = prod(k=1, #prs, nfhilbert(nf, reps[2], reps[1], prs[k]));
    FASTCALLS += #prs;
    if((1-sym)/2 != P[1,2], error("fast: pairing not symmetric")));
  Ci = lift(Mod(C,2)^-1);
  G = f2mat(Ci~ * P * Ci);
  if(G != G~, error(Str("fast: Gram not symmetric, vi=", vi)));
  G;
};

\\ Odd prime: uniformiser from pr.gen[2] (integral-basis coords;
\\ val 1 asserted -- toy-verified at every prime 3..17, t=3),
\\ nonsquare unit by search, 2x2 Gram. Returns [pi, Gpr].
oddPrimeSetup(pr) = {
  my(pi = nfbasistoalg(nf, pr.gen[2]), ns = 0, a, b, c);
  if(idealval(nf, pi, pr) != 1,
     error(Str("fast: pr.gen[2] not uniformiser, p=", pr.p)));
  for(a=0, 5, if(ns == 0, for(b=0, 5, if(ns == 0, for(c=0, 5,
    if(coordOdd(Mod(1+a*x+b*x^2+c*x^3,g), pr, pi) == [0,1],
       ns = Mod(1+a*x+b*x^2+c*x^3,g); break(3)))))));
  if(ns == 0, error(Str("fast: no nonsquare unit found, p=", pr.p)));
  \\ 2x2 Gram directly (coordFast not yet usable for this place:
  \\ oddPi[vi] is being built). C from coordOdd, P from nfhilbert.
  my(reps = [pi, ns], C, P, Ci, sym);
  C = matrix(2, 2, i, j, coordOdd(reps[j], pr, pi)[i]);
  if(matrank(Mod(C,2)) != 2, error("fast: odd reps do not span"));
  P = matrix(2, 2);
  for(i=1, 2, for(j=i, 2,
    sym = nfhilbert(nf, reps[i], reps[j], pr); FASTCALLS += 1;
    P[i,j] = (1 - sym)/2; P[j,i] = P[i,j];
  ));
  Ci = lift(Mod(C,2)^-1);
  [pi, f2mat(Ci~ * P * Ci)];
};

\\ Block-diagonal assembly for odd places: pairing is sum over
\\ prs, coords concatenate, so G_v is block-diag of per-prime G.
\\ Cross-prime blocks are exactly 0 by construction, not measured.
\\ Norm-image Gram at v=2: no nfhilbert (c13_v2_gram_fast.md).
gram2NormImage(e) = {
  my(dim = e+2, pi = pi2elt, basis, Cb, GB, Ci);
  basis = concat([pi, Mod(5,g)], vector(e, i, 1+pi^(2*i-1)));
  Cb = matrix(dim, dim, i, j, coord2(basis[j])[i]);
  if(matrank(Mod(Cb,2)) != dim,
     error("gram2: sparse basis does not span V2"));
  GB = matrix(dim, dim);
  for(idx=1, dim,
    my(ng = normGens2(idx, e, pi), C, ker, chi, t0 = getwalltime());
    C = matrix(dim, #ng, i, j, coord2(ng[j])[i]);
    if(matrank(Mod(C,2)) != dim-1,
       error(Str("gram2: norm image rank != dim-1, b idx=", idx,
                 " rank=", matrank(Mod(C,2)))));
    ker = matker(Mod(C~,2));
    if(matsize(ker)[2] != 1, error("gram2: ker dim != 1"));
    chi = vector(dim, i, lift(ker[i,1]));
    for(a=1, dim,
      GB[a,idx] = sum(i=1, dim, chi[i]*Cb[i,a]) % 2);
    print("gram2 b idx=", idx, " ng=", #ng,
          " ms=", getwalltime()-t0);
  );
  if(GB != GB~, error("gram2: GB not symmetric"));
  if(matrank(Mod(GB,2)) != dim, error("gram2: GB rank != dim"));
  Ci = lift(Mod(Cb,2)^-1);
  my(Gc = matrix(dim, dim, i, j,
       sum(a=1, dim, sum(b=1, dim, Ci[a,i]*GB[a,b]*Ci[b,j])) % 2));
  if(Gc != Gc~, error("gram2: Gcoord not symmetric"));
  Gc;
};
normGens2(idx, e, pi) = {
  my(ng);
  if(idx == 1,
    ng = concat([-pi, Mod(25,g)],
                vector(2*e, i, 1-pi^(2*i-1)));
  , idx == 2,
    ng = concat(concat([Mod(-5,g), pi^2, Mod(-79,g), Mod(-11,g),
                        Mod(-1,g)],
                vector(e, i, 1-5*pi^(2*(2*i-1)))),
         concat(vector(e, i, 1+pi^(2*i-1)-pi^(2*(2*i-1))),
                vector(e, i, 1+3*pi^(2*i-1)+pi^(2*(2*i-1)))));
  ,
    my(j = 2*(idx-2)-1, tr = -2/pi^((j-1)/2), T = vector(4*e));
    T[1] = tr; T[2] = tr^2 + 2*pi;
    for(k=3, 4*e, T[k] = tr*T[k-1] + pi*T[k-2]);
    ng = concat([-pi, Mod(25,g)],
                vector(2*e, i, 1+T[2*i-1]-pi^(2*i-1)));
  );
  ng;
};

setupFastPlaces() = {
  my(t0, reps, blk, off);
  for(vi=1, 7,
    t0 = getwalltime();
    if(vi == 1,
      fastDim[1] = poldegree(g)+2;
      fastG[1] = gram2NormImage(poldegree(g));
    ,
      oddPi[vi] = vector(#dec[vi]);
      fastDim[vi] = 2 * #dec[vi];
      fastG[vi] = matrix(fastDim[vi], fastDim[vi]);
      for(k=1, #dec[vi],
        blk = oddPrimeSetup(dec[vi][k]);
        oddPi[vi][k] = blk[1];
        off = 2*(k-1);
        for(i=1, 2, for(j=1, 2,
          fastG[vi][off+i, off+j] = blk[2][i,j]));
      );
    );
    fastCoordGens[vi] = matrix(fastDim[vi], 52, i, j,
      coordFast(vi, gens[j])[i]);
    fastMs[vi] = getwalltime() - t0;
    print("fast place v=", Sfin[vi], " dim=", fastDim[vi],
          " setup_ms=", fastMs[vi], " nfhilbert_calls=", FASTCALLS);
  );
};

\\ Sigma stage, coord version. Same bundle shape as sigStage
\\ (indices 1..19, see its header) so sigJson is untouched.
\\ Pool identical to sigStage; selection greedy on coord rank;
\\ pairAmb/pairAug by dot product; no nfhilbert at all.
sigStageFast(gens, amb, t, P2, piIdx, Bmat, d0vec, d0coords) = {
  local(sigDim, s, extra, extraLab, cand, candLab, candCoord,
        sel, rnk, ambRank, ci, newrank, pairAmb, pairAug,
        sigMat, sigmaD0, pvMinusZ, pvG0, g0ok, ker, kerDim,
        kerBasis, cond1, complete, cMZ, cG0);
  sigDim = 2*t + 1;
  s = matsize(Bmat)[2];
  if(idealval(nf, gens[piIdx], P2) != 1,
     error("sigmaFast: gens[piIdx] is not a uniformizer at P2"));
  for(j=1, amb,
    if(sum(k=1, s, Bmat[j,k]*d0coords[k]) % 2 != d0vec[j],
       error("sigmaFast: Bmat*d0coords != d0vec")));
  extra = [Mod(-1,g), Mod(x,g), Mod(2,g)];
  extraLab = ["minus1", "z", "two"];
  for(k=1, 4*t,
    extra = concat(extra, [1 + gens[piIdx]^k]);
    extraLab = concat(extraLab, [Str("one_plus_pi2_pow_", k)]));
  for(k=1, 2*t,
    extra = concat(extra, [1 + Mod(x,g)^k]);
    extraLab = concat(extraLab, [Str("one_plus_z_pow_", k)]));
  cand = vector(amb + #extra, i,
    Mod(if(i <= amb, gens[i], extra[i-amb]), g));
  candLab = concat(vector(amb, i, Str("ambient_a", i-1)), extraLab);
  candCoord = vector(#cand, i, coord2(cand[i]));
  sel = []; rnk = 0; ambRank = 0;
  for(ci=1, #cand,
    if(rnk >= sigDim && ci > amb, break);
    newrank = matrank(Mod(matrix(sigDim, #sel+1, i, j,
      if(j <= #sel, candCoord[sel[j]][i], candCoord[ci][i])), 2));
    if(newrank > rnk, sel = concat(sel, [ci]); rnk = newrank);
    if(ci == amb, ambRank = rnk));
  if(ambRank == 0, ambRank = rnk);
  complete = if(rnk == sigDim, 1, 0);
  pairAmb = matrix(#sel, amb, i, j,
    pairCoord(1, candCoord[sel[i]], coord2(gens[j])));
  pairAug = matrix(#sel, #cand, i, j,
    pairCoord(1, candCoord[sel[i]], candCoord[j]));
  sigMat = matrix(#sel, s, i, j,
    sum(k=1, amb, pairAmb[i,k]*Bmat[k,j]) % 2);
  sigmaD0 = vector(#sel, i,
    sum(k=1, amb, pairAmb[i,k]*d0vec[k]) % 2);
  cMZ = coord2(Mod(-x, g));
  pvMinusZ = vector(#sel, i, pairCoord(1, candCoord[sel[i]], cMZ));
  if(pvMinusZ != sigmaD0,
     error("sigmaFast: sigmaD0 != pairvec(-z): d0/Gram bug"));
  cG0 = coord2(4 - 1/Mod(x, g));
  pvG0 = vector(#sel, i, pairCoord(1, candCoord[sel[i]], cG0));
  g0ok = if(pvG0 == pvMinusZ, 1, 0);
  ker = matker(Mod(sigMat, 2));
  kerDim = matsize(ker)[2];
  kerBasis = matrix(s, kerDim, i, j, lift(ker[i,j]));
  cond1 = -1;
  if(complete,
    cond1 = if(kerDim == 0, 1,
      if(kerDim == 1 &&
         vector(s, i, kerBasis[i,1]) == d0coords, 1, 0)));
  print("sigmaFast rankAug=", rnk, "/", sigDim,
        " ambientCandRank=", ambRank, " sel=", #sel,
        " kerSigmaDim=", kerDim, " cond1=", cond1, " g0ok=", g0ok);
  [sigDim, complete, rnk, ambRank,
   vector(#sel, i, candLab[sel[i]]),
   vector(#sel, i, cand[sel[i]]),
   pairAmb, pairAug, candLab, sigMat, sigmaD0, pvMinusZ, pvG0,
   g0ok, kerDim, kerBasis, cond1, d0coords, #cand];
};

\\ localRowsFast, keyed by prime string: copied C7 fastJson
\\ hardcoded gram2/gram3/gram17/gramP for 4 places and would
\\ silently drop/mislabel C19's 7 places.
fastPlaceJson(vi) = { Str(
  "{\"coordDim\":", fastDim[vi],
  ",\"setupMs\":", fastMs[vi],
  ",\"gram\":", jmat(fastG[vi]),
  ",\"coordGens\":", jmat(fastCoordGens[vi]),
  ",\"betaCoords\":", jmat(fastBetaCoords[vi]), "}"); };
fastJson() = { Str(
  "{\"mode\":", FAST,
  ",\"coordDims\":", jvec(fastDim),
  ",\"setupMs\":", jvec(fastMs),
  ",\"nfhilbertCalls\":", FASTCALLS,
  ",\"places\":{", concat(vector(7, vi,
    Str(if(vi>1,",",""), "\"", Sfin[vi], "\":",
        fastPlaceJson(vi)))), "}",
  ",\"flags\":\"coords+Gram THEORY-BRIDGE-B2a; v=2 Gram ",
  "norm-image (0 nfhilbert at P2, e=37), odd places ",
  "nfhilbert-calibrated on reps extended by bilinearity; ",
  "rows verifier-recomputable from gram+coordGens+betaCoords\"}"); };

\\ ---- Patch B: maximal-isotropic completion, any place vi ----
\\ Pool = 18 ambient gens + [-1,z,2,5] + place extras.
\\ vi=1: 1+pi2^k (k=1..28) + 1+z^k (k=1..14) = 64 elements.
\\ vi>1: uniformisers oddPi[vi][k] (and 1+pi^j, c*pi twists),
\\ 1+pi2^k / 1+z^k (k=1..14), grid 1+a*x+b*x^2 and
\\ deterministic pseudo-random polys (1+pi^j alone cannot span
\\ odd places: principal units are squares there, coord 0;
\\ the polys supply the residue-unit directions).
\\ Beta class = exponent vector e in F2^npool; all conditions
\\ F2-linear in e via Pair[i,j] = (cand[i],cand[j])_v additive,
\\ pairing from coordFast(vi)/fastG[vi] dot products.
\\ Pool must span V_v: rank(Pair) = fastDim[vi] asserted.
isoUsed = 0;
depUsed = 0;
isoPair = 0; isoPoolLabels = [];
isoPairByVi = vector(7); isoLabelsByVi = vector(7);

pairC2(G, a, b) =
  sum(i=1, #a, sum(j=1, #b, a[i]*G[i,j]*b[j])) % 2;

\\ Core: pure F2. Pair npool x npool, candCoord[i] in F2^d,
\\ G Gram on coord space, normCoords = coords of a spanning set
\\ of Q_v^*/sq (per place, see isoComplete: dim 3 at v=2 with
\\ {-1,2,5}; dim 2 at odd v, nonsquare unit + uniformiser v).
\\ Orthogonality to normCoords <=> N(beta) square in Q_v^*/sq.
\\ rows0/betaCoords0 = existing point rows/coords.
\\ Ambient gens must be pool[1..18] (row_j = sum_i e_i Pair[j,i]).
\\ Returns [rows, betaCoords, expList] with #rows = target,
\\ or errors. Greedy is complete: image of nullspace under the
\\ row map is spanned by basis images, so if some combination
\\ increases row span, some basis vector does.
isoCompleteCore(Pair, candCoord, G, normCoords, rows0, betaCoords0, target) = {
  my(npool = #candCoord, rows = rows0, bcoords = betaCoords0,
     exps = []);
  my(normCons = matrix(#normCoords, npool, t, i,
       pairC2(G, candCoord[i], normCoords[t])),
     normRank = matrank(Mod(normCons, 2)));
  print("iso norm constraint rank=", normRank, "/", #normCoords);
  if(normRank != #normCoords,
     error("iso: norm constraint rows dependent (test set does not span Q_v^*/sq)"));
  while(#rows < target,
    my(cons = []);
    for(t=1, #normCoords,
      cons = concat(cons, [vector(npool, i,
        pairC2(G, candCoord[i], normCoords[t]))]));
    for(t=1, #bcoords,
      cons = concat(cons, [vector(npool, i,
        pairC2(G, bcoords[t], candCoord[i]))]));
    my(C = matrix(#cons, npool, i, j, cons[i][j]),
       ker = matker(Mod(C, 2)), found = 0);
    if(matsize(ker)[2] == 0,
       error("iso: constraint nullspace empty"));
    for(col=1, matsize(ker)[2],
      my(e = vector(npool, i, lift(ker[i,col])),
         row = vector(52, j,
           sum(i=1, npool, e[i]*Pair[j,i]) % 2));
      if(rankrows(concat(rows, [row])) > rankrows(rows),
        my(c = vector(#candCoord[1], k,
              sum(i=1, npool, e[i]*candCoord[i][k]) % 2));
        if(pairC2(G, c, c) != 0,
           error("iso: self-pairing != 0 (norm row bug)"));
        for(t=1, #bcoords,
          if(pairC2(G, c, bcoords[t]) != 0,
             error("iso: isotropy vs existing beta fails")));
        for(t=1, #normCoords,
          if(pairC2(G, c, normCoords[t]) != 0,
             error("iso: norm-orthogonality fails")));
        rows = concat(rows, [row]);
        bcoords = concat(bcoords, [c]);
        exps = concat(exps, [e]);
        found = 1; break));
    if(!found,
       error(Str("iso: no row-increasing null vector, span=",
                 #rows, "/", target))));
  [rows, bcoords, exps];
};

\\ Wrapper: build pool/Pair at place vi from exporter state
\\ (gens, coordFast(vi), fastG[vi]); gens[20] = pi_P2.
\\ Returns core result; sets isoPair/isoPoolLabels (current
\\ place, back-compat) and isoPairByVi/isoLabelsByVi[vi]
\\ globals for JSON export. Norm test set is PER PLACE
\\ (spanning Q_v^*/sq; audit drafts/c7_iso_constraints_audit.md):
\\ v=2 {-1,2,5} (dim 3); v=3 {-1,3}; v=17 {5,17};
\\ v=P {2,P} (odd v dim 2: nonsquare unit + uniformiser).
\\ Passed as coords, not pool indices, so pool is unchanged.
isoComplete(vi, rows0, betaCoords0, target) = {
  my(extra = [Mod(-1,g), Mod(x,g), Mod(2,g), Mod(5,g)],
     extraLab = ["minus1", "z", "two", "five"]);
  if(vi == 1,
    for(k=1, 28,
      extra = concat(extra, [1 + gens[20]^k]);
      extraLab = concat(extraLab, [Str("one_plus_pi2_pow_", k)]));
    for(k=1, 14,
      extra = concat(extra, [1 + Mod(x,g)^k]);
      extraLab = concat(extraLab, [Str("one_plus_z_pow_", k)]));
  ,
    \\ uniformisers at this place + twists: valuation directions
    \\ per prime above v, plus unit variation via c*pi, pi*(1+a*x)
    for(k=1, #dec[vi],
      my(pi = oddPi[vi][k]);
      extra = concat(extra, [pi]);
      extraLab = concat(extraLab, [Str("uniformiser_", vi, "_", k)]);
      for(j=1, 4,
        extra = concat(extra, [1 + pi^j]);
        extraLab = concat(extraLab,
          [Str("one_plus_uniformiser_", vi, "_", k, "_pow_", j)]));
      for(c=2, 5,
        extra = concat(extra, [Mod(c,g)*pi]);
        extraLab = concat(extraLab,
          [Str("uniformiser_", vi, "_", k, "_times_", c)]));
      for(a=1, 4,
        extra = concat(extra, [pi*(1 + a*Mod(x,g))]);
        extraLab = concat(extraLab,
          [Str("uniformiser_", vi, "_", k, "_times_1plus_", a, "z")]));
    );
    for(k=1, 14,
      extra = concat(extra, [1 + gens[20]^k]);
      extraLab = concat(extraLab, [Str("one_plus_pi2_pow_", k)]));
    for(k=1, 14,
      extra = concat(extra, [1 + Mod(x,g)^k]);
      extraLab = concat(extraLab, [Str("one_plus_z_pow_", k)]));
    \\ grid polys: residue-unit directions at odd places
    for(a=0, 4, for(b=0, 4,
      if(a + b > 0,
        extra = concat(extra, [Mod(1 + a*x + b*x^2, g)]);
        extraLab = concat(extraLab,
          [Str("grid_1plus_", a, "z_plus_", b, "z2")]))));
    \\ deterministic pseudo-random polys, coeffs in 0..4
    for(a=1, 48,
      my(poly = sum(i=0, 12,
           ((a*(i+3)^2 + (i+1)*a + i) % 5) * x^i));
      if(poly != 0,
        extra = concat(extra, [Mod(poly, g)]);
        extraLab = concat(extraLab, [Str("randpoly_", a)])));
  );
  my(cand = vector(52 + #extra, i,
       Mod(if(i <= 52, gens[i], extra[i-52]), g)),
     candCoord = vector(#cand, i, coordFast(vi, cand[i])),
     G = fastG[vi], d = fastDim[vi]);
  if(#candCoord[1] != d,
     error(Str("iso: coord length != fastDim, vi=", vi)));
  isoPoolLabels = concat(
    vector(52, i, Str("ambient_a", i-1)), extraLab);
  isoPair = matrix(#cand, #cand, i, j,
    pairC2(G, candCoord[i], candCoord[j]));
  isoPairByVi[vi] = isoPair;
  isoLabelsByVi[vi] = isoPoolLabels;
  my(prk = matrank(Mod(isoPair, 2)));
  print("iso vi=", vi, " pool rank=", prk, "/", d,
        " npool=", #cand);
  if(prk != d,
     error(Str("iso: pool does not span V_v, vi=", vi,
               " rank=", prk, "/", d, "; extend pool extras")));
  my(normTest = [[-1,2,5],[2,3],[5,433],[2,467],[2,22259],[5,393611657377],[2,362510470041896853815854444840444253302767198698173]][vi],
     normCoords = vector(#normTest, t,
       coordFast(vi, Mod(normTest[t], g))));
  print("iso vi=", vi, " norm test set=", normTest);
  isoCompleteCore(isoPair, candCoord, G, normCoords,
                  rows0, betaCoords0, target);
};

\\ Back-compat v=2 entry point.
isoComplete2(rows0, betaCoords0, target) =
  isoComplete(1, rows0, betaCoords0, target);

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
          if(attempts>20000,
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
          if(attempts>20000,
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

main() = {
T0 = gettime(); TSTAGE = T0;
\\ stale/partial JSON is worse than none: remove up front,
\\ RESULT below is printed only after a fresh write closes.
extern("rm -f drafts/c19_selmer_export.json");
print("c19_exporter_port schemaVersion=2 out=drafts/c19_selmer_export.json");




P = 362510470041896853815854444840444253302767198698173;
g = x^37 + 4*sum(i=0,36,x^i);
nf = nfinit(g);
\\ ---- fast setup, part 1: idealstar structure early ----
if(FAST,
  my(t0fast = getwalltime());
  P2fast = idealprimedec(nf, 2)[1];
  pi2elt = Mod(x^19/2, g);
  if(idealval(nf, pi2elt, P2fast) != 1,
     error("fast: x^13/2 not uniformiser at P2"));
  bid2 = idealstar(nf, idealpow(nf, P2fast, 75), 2, 2);
  if( #bid2.cyc != 38 || sum(i=1, 38, bid2.cyc[i] % 2) != 0,
     error(Str("fast: bid2.cyc shape wrong: ", bid2.cyc)));
  print("fast idealstar structure_ms=", getwalltime()-t0fast,
        " cyc=", bid2.cyc);
);

print("disc=", nf.disc, " index=", nf.index, " sign=", nf.sign);
print("disc ok");
print("index=",nf.index);
assert(nf.sign == [1,18], "sign mismatch");
bnf = bnfinit(g);
print("clgp=", bnf.clgp, " fu_count=", #bnf.fu, " tu=", bnf.tu);
assert(bnf.clgp[1] == 1, "class group not trivial");
assert(#bnf.fu == 18, "fu != 18");
print("GRH-conditional, certify skipped");
stage("field+certify");

Sfin = [2,3,433,467,22259,393611657377,P];
dec = vector(7, i, idealprimedec(nf, Sfin[i]));
for(i=1,7, print("dec ", Sfin[i], " types=", [[pr.e,pr.f] | pr <- dec[i]]));
SK = concat(concat(concat(dec[1],dec[2]),concat(dec[3],dec[4])),concat(concat(dec[5],dec[6]),dec[7]));
assert(#SK == 33, "|S_K| != 33");
\\ bnfsunit cross-check: S-class group must be trivial (printed;
\\ res[5] shape not parsed, see friction footer).
su = bnfsunit(bnf, SK);
print("bnfsunit res5 S-classgroup=", su[5]);
stage("S primes");

\\ ---- ambient basis, pinned order a0..a17 (gens[1]..gens[18]) ----
gens = vector(52);
gens[1] = Mod(-1, g);
for(i=1,18, gens[1+i] = bnf.fu[i]);
gens[20] = Mod(x^19/2, g);
rest = [];
for(vi=2,7, rest = concat(rest, dec[vi]));
assert(#rest == 32, "rest != 32");
for(k=1,32,
  my(bp = bnfisprincipal(bnf, rest[k]));
  gens[20+k] = nfbasistoalg(nf, bp[2]);
  print("principal gen a", 19+k, " prime p=", rest[k].p, " e=", rest[k].e, " f=", rest[k].f, " eexp=", bp[1]);
);
sprimes = concat([dec[1][1]], rest);
stage("ambient basis");
if(FAST, setupFastPlaces(); stage("fast places"));


\\ ---- D0 coordinates ----
uD0 = Mod(1/sum(i=0,36,x^i), g);
print("uD0 check ", uD0*gens[20]^2);
exps = bnfisunit(bnf, uD0);
print("bnfisunit(uD0)=", exps);
assert(#exps == 19, "exps len");
recon = Mod((-1)^exps[19], g);
for(i=1,18, recon *= bnf.fu[i]^exps[i]);
assert(recon == uD0, "unit decomposition does not reconstruct uD0");
d0 = vector(52);
d0[1] = exps[19] % 2;
for(i=1,18, d0[1+i] = exps[i] % 2);
print("d0=", d0);
assert(vecmax(d0) == 1, "d0 = 0: D0 anchor / unit decomposition wrong (N1/N2)");
stage("D0");

\\ ---- norm matrix 5x18 ----
normrows = matrix(8,52);
for(j=1,52,
  my(n = norm(gens[j]));
  normrows[1,j] = if(n < 0, 1, 0);
  for(i=1,7, normrows[1+i,j] = valuation(n, Sfin[i]) % 2);
);
print("norm matrix rank=", matrank(Mod(normrows,2)));
print("norm rank expected 7");
stage("norm matrix");

\\ ---- local conditions via Cassels pairing functionals ----








targets = [18,2,6,4,5,5,4];
beta0 = -1/Mod(x,g);
  print("DEBUG v3 rowFast y0=0 ", rowFast(2,beta0));
  print("DEBUG v3 rowDirect y0=0 ", rowfor(beta0, dec[2]));
  print("DEBUG v2 rowFast y0=0 ", rowFast(1,beta0));
print("DEBUG coordGens ranks ", vector(7,vi,matrank(Mod(fastCoordGens[vi],2))));
allrows = []; witnesses = []; spandims = vector(7);
for(vi=1,7,
  my(p=Sfin[vi], prs=dec[vi], rows=[], betas=[], betacoords=[],
     wits=[], spotted=0);
  my(cands=candidates(p));
  for(ci=1,#cands,
    if(#rows >= targets[vi], break);
    my(y0=cands[ci], fy=fcurve(y0));
    if(!issquareQp(fy,p), next);
    my(beta = Mod(y0,g) - Mod(1,g)/Mod(x,g));
    assert(norm(beta) == fy/4, "norm(beta) != f(y0)/4");
    my(row, cbeta);
    if(FAST,
      cbeta = coordFast(vi, beta);
      row = rowFast(vi, beta);
    ,
      row = rowfor(beta,prs);
    );
    if(rankrows(concat(rows,[row])) > rankrows(rows),
      if(FAST,
        assert(pairCoord(vi,cbeta,cbeta)==0,
          "beta self-pairing != 1: Gram/coord or beta wrong");
        for(k=1,#betas,
          assert(pairCoord(vi,cbeta,betacoords[k])==0,
            "beta isotropy fails: beta not in Im or Gram wrong"));
        if(FAST_SPOT && vi > 1 && !spotted,
          spotted = 1;
          for(j=1,3,
            my(sym = prod(k=1,#prs,
                  nfhilbert(nf, gens[j], beta, prs[k])));
            FASTCALLS += #prs;
            assert(row[j] == (1-sym)/2,
              Str("fast spot-check row mismatch v=",p," j=",j)));
          print("fast spot-check v=",p," OK calls=",FASTCALLS);
        );
      ,
        assert(pairing(beta,beta,prs)==1, "beta self-pairing != 1: pairing formula or beta wrong");
        for(k=1,#betas, assert(pairing(beta,betas[k],prs)==1, "beta isotropy fails: beta not in Im or pairing wrong"));
      );
      rows=concat(rows,[row]); betas=concat(betas,[beta]);
      if(FAST, betacoords=concat(betacoords,[cbeta]));
      wits=concat(wits,[[p,y0,fy]]);
      print("v=",p," beta y0=",y0," span=",#rows,"/",targets[vi]);
    );
  );
  if(FAST && #rows < targets[vi],
    my(normList=vector(8,i,vector(52,j,normrows[i,j])),
       tr=trueRowSearch(vi,p,rows,betas,betacoords,wits,
                        targets[vi],
                        concat(normList,allrows)));
    rows=tr[1]; betas=tr[2]; betacoords=tr[3]; wits=tr[4];
    depUsed += tr[5];
    print("true-row search v=",p," span=",#rows,"/",
          targets[vi]," depUsed=",depUsed));
  if(FAST && #rows < targets[vi],
    print("beta span point-families v=", p, " ", #rows, "/",
          targets[vi], ", iso-completing");
    my(iso = isoComplete(vi, rows, betacoords, targets[vi]));
    for(t=#rows+1, targets[vi],
      \\ snapshot this place's pool labels with the witness:
      \\ isoPoolLabels global is overwritten at later places
      wits = concat(wits,
        [[p, "iso", iso[3][t-#rows], isoLabelsByVi[vi]]]));
    isoUsed += targets[vi] - #rows;
    rows = iso[1]; betacoords = iso[2];
    print("iso-completed v=", p, " to ", #rows,
          ", isoUsed=", isoUsed));
  print("place v=",p," span=",#rows,"/",targets[vi]);
  assert(#rows == targets[vi],
    "beta span short at a place: extend candidate search (N6)");
  spandims[vi] = #rows;
  if(FAST, fastBetaCoords[vi] = matrix(fastDim[vi], #betacoords, i, j, betacoords[j][i]));
  allrows = concat(allrows, rows);
  witnesses = concat(witnesses, wits);
  stage(Str("local v=",p));
);
assert(#allrows == 44, "local rows != 44");

\\ ---- stacked matrix M 52x52 (8 norm + 44 local rows) ----
M = matrix(52,52);
for(i=1,8, for(j=1,52, M[i,j]=normrows[i,j]));
for(i=1,44, for(j=1,52, M[8+i,j]=allrows[i][j]));
rk = matrank(Mod(M,2));
kerDim = 52 - rk;
print("M rank=", rk, " kerDim=", kerDim);
print("ker=", matker(Mod(M,2)));
Md0 = vector(52,i,sum(j=1,52,M[i,j]*d0[j])%2);
print("Md0=", Md0);
print("d0=", d0);
print("M=", M);
assert(vecmax(Md0)==0,
  "d0 not in ker M: pairing/basis/generator bug, stop");
assert(spandims == targets,
  "beta spans != targets [18,2,6,4,5,5,4]");
ker = matker(Mod(M,2));
assert(matsize(ker)[2] == kerDim, "matker dim != 52-rank");
B = matrix(52, kerDim, i, j, lift(ker[i,j]));
leftker = matker(Mod(M~,2));
assert(matsize(leftker)[2] == kerDim,
  "left ker dim != kerDim (square M)");
dep = matrix(52, kerDim, i, j, lift(leftker[i,j]));
stage("stacked matrix");

\\ ---- minimal-S cross-check: drop primes above anchor 3 ----
\\ Drop the 3 S-generator cols for primes above 3
\\ (gens[20+k], rest[k], k=1..32), norm_3 row, and the 2
\\ loc3 rows: 52-3=49 square. Computed size/rank/kerDim
\\ exported as-is; a kerDim mismatch is printed and left for
\\ the verifier to error on, NOT an abort here -- losing the
\\ JSON after the full run to a cross-check would re-block
\\ cond2 (C13 precedent, assert relaxed to report).
assert(Sfin[2] == 3 && valuation(nf.disc,3) == 0,
  "3 is not an unramified anchor in S: minimalS derivation invalid");
minJson = "null";
  my(dropc = [20+k | k <- [1..32], rest[k].p == 3]);
  my(keepc = [j | j <- [1..52], !setsearch(Set(dropc), j)]);
  my(dropr = [3]);
  my(off = 8 + targets[1]);
  for(k=1,targets[2], dropr = concat(dropr, [off+k]));
  my(keepr = [i | i <- [1..52], !setsearch(Set(dropr), i)]);
  assert(#dropc == 3 && #keepc == 49 && #keepr == 49,
    "minimal-S not 49x49: dec(3)/span shape drift");
  my(Mmin = matrix(49,49,i,j, M[keepr[i],keepc[j]]));
  my(rkmin = matrank(Mod(Mmin,2)), mker = 49 - rkmin);
  my(d0min = vector(49, i, d0[keepc[i]]));
  assert(vecmax(vector(49,i,
    sum(j=1,49,Mmin[i,j]*d0min[j])%2))==0,
    "minimal-S d0 not in ker");
  print("minimal-S size=49 rank=", rkmin, " kerDim=", mker,
        " (kerDim=", kerDim, ")");
  if(mker != kerDim,
    print("WARNING minimal-S kerDim ", mker, " != kerDim ", kerDim,
          ": verifier will error; JSON still written"));
  minJson = Str("{\"size\":49,\"rank\":", rkmin,
                ",\"kerDim\":", mker,
                ",\"d0Restricted\":", jvec(d0min), "}");
stage("minimal-S");

\\ ---- kernel certificate at kerDim (expect 6; generic code) ----
\\ L rows solve B~ * L[i]~ = e_i (rectangular f2solve), so
\\ L*B = I exactly for any matker column order; C row-by-row
\\ C*M = I + B*L. All three identities asserted pre-write.
L = matrix(kerDim, 52);
for(i=1,kerDim,
  my(z = f2solve(B~, vector(kerDim, j, if(i==j,1,0))));
  assert(#z == 52, "basisLeftInv solve failed: B not injective");
  for(j=1,52, L[i,j] = z[j]);
);
C = matrix(52,52);
for(i=1,52,
  my(rhs = vector(52, k,
    (if(i==k,1,0) + sum(j=1,kerDim, B[i,j]*L[j,k])) % 2));
  my(z = f2solve(M~, rhs));
  assert(#z == 52, "projComplement row solve failed");
  for(j=1,52, C[i,j] = z[j]);
);
assert(f2mat(M*B) == matrix(52,kerDim), "identity1 M*B=0 fails");
assert(f2mat(L*B) == matrix(kerDim,kerDim,i,j,if(i==j,1,0)),
  "identity2 L*B=I fails");
assert(f2mat(B*L + C*M) == matrix(52,52,i,j,if(i==j,1,0)),
  "identity3 B*L+C*M=I fails");
d0coords = vector(kerDim, i,
  sum(j=1,52, L[i,j]*d0[j]) % 2);
assert(vector(52,i,sum(j=1,kerDim,B[i,j]*d0coords[j])%2) == d0,
  "d0 not in span of kernel basis (B*d0Coords != d0)");
print("d0Coords=", d0coords);
stage("projComplement");

\\ ---- kerDimUpper: iso-row bound + exact no-iso-row kerDim ----
\\ fast3: isoUsed=1 at v=2 (true span 17/18); kerDimUpper=7 is
\\ the quotable bound. kerDimNoIsoRows computed here (rank
\\ with iso rows deleted), never guessed: verifier requires
\\ kerDim <= kerDimNoIsoRows <= kerDimUpper.
kerDimUpper = kerDim + isoUsed;
keepRows = vector(8, i, i);
for(i=1,44,
  if(witnesses[i][2] != "iso",
    keepRows = concat(keepRows, [8+i])));
assert(44 - (#keepRows - 8) == isoUsed,
  "iso witness count != isoUsed");
kerNoIso = 52 - matrank(Mod(
  matrix(#keepRows,52,i,j, M[keepRows[i],j]), 2));
assert(kerDim <= kerNoIso && kerNoIso <= kerDimUpper,
  "kerDimNoIsoRows outside [kerDim, kerDimUpper]");
print("kerDim=", kerDim, " isoUsed=", isoUsed,
      " kerDimUpper=", kerDimUpper,
      " kerDimNoIsoRows=", kerNoIso);
witCounts = vector(7);
for(i=1,#witnesses,
  for(vi=1,7,
    if(witnesses[i][1] == Sfin[vi], witCounts[vi]++));
  if(witnesses[i][2] == "divpoly",
    for(k=1,#witnesses[i][3],
      assert(denominator(witnesses[i][3][k]) == 1,
        "divpoly coeffs not integers: jvec would emit invalid JSON"))));
assert(#witnesses == 44 && witCounts == spandims,
  "witness count per place != betaSpanDims");

\\ ---- Stoll sigma on the FULL kernel basis (s=kerDim, expect 6) ----
sig = sigStageFast(gens, 52, 19, dec[1][1], 20, B, d0, d0coords);
print("sigma rankAug=", sig[3], "/39 cond1=", sig[17],
      " g0ok=", sig[14], " kerSigmaDim=", sig[15],
      " testLabels=", #sig[5], " testCoeffs=", #sig[6]);
assert(#sig[5] == #sig[6], "testLabels/testCoeffs length mismatch");
stage("sigma pairing");

\\ ---- JSON export, schema v2 (runbook sec.2) ----
\\ modelBad = S_fin, omitted = []: index 262144 = 2^18, odd
\\ index part 1, so no 269-style model-bad unramified prime
\\ and no omitted-prime audit owed (asserted; do not copy
\\ C13 omitted=[269]).
assert(nf.index == 2^18,
  "index != 2^18: omittedModelBadPrimes re-derive");
modelBad = Sfin;
omittedBad = [];
labels = ["norm_sign"];
for(vi=1,7, labels = concat(labels, [Str("norm_", Sfin[vi])]));
for(vi=1,7,
  for(k=1,spandims[vi],
    labels = concat(labels, [Str("loc", Sfin[vi], "_", k)])));
assert(#labels == 52, "rowLabels != 52");
sha = externstr("sha256sum drafts/c19_exporter_port.gp")[1];
date = externstr("date -Is")[1];
gpver = externstr("gp --version 2>&1 | head -n 1")[1];
witjson = Str("[", concat(vector(#witnesses,i,
  my(w=witnesses[i]);
  if(w[2] == "iso",
    Str(if(i>1,",",""), "{\"v\":", w[1],
        ",\"family\":\"iso\"",
        ",\"poolExponents\":", jvec(w[3]),
        ",\"poolLabels\":", sigJstrvec(w[4]),
        ",\"squareCertificate\":\"maximal-isotropic completion, ALGEBRAIC-B2a\"}"),
  if(w[2] == "quadpair",
    Str(if(i>1,",",""), "{\"v\":", w[1],
        ",\"family\":\"quadpair\",\"d\":", w[3],
        ",\"a\":[", numerator(w[4]), ",", denominator(w[4]), "]",
        ",\"b\":[", numerator(w[5]), ",", denominator(w[5]), "]",
        ",\"squareCertificate\":\"f(a+b*sqrt(d)) square in Q_v(sqrt(d)), idealstar ideallog; exporter-asserted\"}"),
  if(w[2] == "divpoly",
    Str(if(i>1,",",""), "{\"v\":", w[1],
        ",\"family\":\"divpoly\",\"coeffs\":", jvec(w[3]),
        ",\"squareCertificate\":\"f mod P square in Q_v[y]/(P), Hensel; exporter-asserted\"}"),
    Str(if(i>1,",",""), "{\"v\":", w[1],
        ",\"family\":\"point\"",
        ",\"y0\":[", numerator(w[2]), ",", denominator(w[2]), "]",
        ",\"fY0\":\"", numerator(w[3]), "/", denominator(w[3]), "\"",
        ",\"squareCertificate\":\"",
        if(valuation(w[3],w[1]) == 0,
          if(w[1]==2, "valuation 0 and unit 1 mod 8",
                      "valuation 0 and Legendre symbol 1"),
          Str("even valuation ", valuation(w[3],w[1]),
              " and unit square class (issquareQp)")),
        "\"}")))))), "]");
spanJson = Str("{", concat(vector(7,vi,
  Str(if(vi>1,",",""), "\"", Sfin[vi], "\":", spandims[vi]))), "}");
isoJson = Str("{", concat(vector(7,vi,
  Str(if(vi>1,",",""), "\"", Sfin[vi], "\":true"))), "}");
betaWitFlag = if(isoUsed > 0,
  Str("beta witnesses EXACT (point) / EXACT-divisor (quadpair/divpoly: cert exporter-asserted, row verifier-recomputed) / ALGEBRAIC-B2a (iso rows: maximal-isotropic completion at v=2, true span 17/18 in fast3); isoUsed=", isoUsed, " so quote kerDimUpper=", kerDimUpper, ", not bare kerDim=", kerDim),
  "beta witnesses EXACT (point) / EXACT-divisor (quadpair/divpoly: cert exporter-asserted, row verifier-recomputed); isoUsed=0 so kerDimUpper=kerDim");
\\ testLabels/testCoeffs echo: verbatim top-level copy of the
\\ stollSigma fields (same sig[5]/sig[6], same builders) for
\\ cond2 halving; freeze JSON sha256 in the cond2 brief.
testLabelsEcho = sigJstrvec(sig[5]);
testCoeffsEcho = Str("[", concat(vector(#sig[6], i,
  Str(if(i>1,",",""), sigCoeffJson(sig[6][i])))), "]");
json = Str(
  "{\"schemaVersion\":2",
  ",\"provenance\":{\"tool\":\"", gpver, "\"",
  ",\"script\":\"drafts/c19_exporter_port.gp\",\"sha256\":\"", sha, "\"",
  ",\"date\":\"", date, "\"",
  ",\"certifyMode\":0,\"certifyResult\":0",
  ",\"flags\":\"field EXACT (nfinit); class/units GRH-CONDITIONAL (bnfinit; bnfcertify never run at C19, full certify at deg 37 is not a plan); ambient by construction + valuation/norm checks, GRH-CONDITIONAL; norm EXACT; ",
  betaWitFlag,
  "; pairing rows THEORY-BRIDGE-B2a; fake=true/kerPsiDim=0 GRH-CONDITIONAL via Cl_S[2]=0 (bnfsunit S-classgroup), THEORY-BRIDGE-B2b; rankBound THEORY-BRIDGE-B3; sigmaPairing THEORY-BRIDGE-B2a/Stoll-S1a; cond1 verifier-recomputed; omittedModelBadPrimes [] (index 2^18, odd index part 1, no omitted-prime audit owed); kerDimUpper=kerDim+isoUsed\"}",
  ",\"normalisation\":\"odd-degree model X^2=f(y); S-unit ambient; S_fin=[2,3,433,467,22259,393611657377,362510470041896853815854444840444253302767198698173]; D0 counted; torsion not subtracted; gens a0=-1, a1..a18=bnf.fu, a19=x^19/2 (piIdx 20), a20..a51 principal gens of rest primes in dec order\"",
  ",\"t\":19,\"branch\":\"B\",\"genus\":18,\"degree\":37",
  ",\"threshold\":16,\"expectedKerDim\":6",
  ",\"kerDim\":", kerDim,
  ",\"kerDimUpper\":", kerDimUpper,
  ",\"kerDimNoIsoRows\":", kerNoIso,
  ",\"isoUsed\":", isoUsed, ",\"depUsed\":", depUsed,
  ",\"fakeDim\":", kerDim, ",\"kerPsiDim\":0",
  ",\"selmerDim\":", kerDim, ",\"rankBound\":", kerDim,
  ",\"ambientDim\":52,\"localRows\":52",
  ",\"descentPrimes\":", jvec(Sfin),
  ",\"modelBadPrimes\":", jvec(modelBad),
  ",\"omittedModelBadPrimes\":", jvec(omittedBad),
  ",\"fieldDisc\":\"", nf.disc, "\",\"index\":", nf.index,
  ",\"ambientGeneratorCoeffs\":[",
    concat(vector(52,i,Str(if(i>1,",",""),coeffrow(gens[i])))), "]",
  ",\"kernelCert\":{\"localMatrix\":", jmat(M),
  ",\"kernelBasis\":", jmat(B),
  ",\"basisLeftInv\":", jmat(L),
  ",\"projComplement\":", jmat(C),
  ",\"rowLabels\":[", concat(vector(52,i,
      Str(if(i>1,",",""),"\"",labels[i],"\""))), "]}",
  ",\"d0\":", jvec(d0), ",\"d0Coords\":", jvec(d0coords),
  ",\"leftKernelBasis\":", jmat(dep),
  ",\"localWitnesses\":", witjson,
  ",\"betaSpanDims\":", spanJson,
  ",\"isotropyChecks\":", isoJson,
  ",\"stollSigma\":", sigJson(sig),
  ",\"testLabels\":", testLabelsEcho,
  ",\"testCoeffs\":", testCoeffsEcho,
  ",\"localRowsFast\":", if(FAST, fastJson(), "{\"mode\":0}"),
  ",\"minimalS\":", minJson,
  "}");
fd = fileopen("drafts/c19_selmer_export.json", "w");
filewrite(fd, json); fileclose(fd);
stage("export");
print("JSON_WRITTEN drafts/c19_selmer_export.json ",
      externstr("sha256sum drafts/c19_selmer_export.json")[1]);
\\ RESULT tokens exactly as fast3; printed only after JSON write.
print("RESULT c19_selmer rank=", rk, " kerDim=", kerDim, " sigma_rank=", sig[3], "/39 cond1=", sig[17], " g0ok=", sig[14], " isoUsed=", isoUsed, " depUsed=", depUsed, " GRH=1");
};
main();
quit;

\\ Friction footer (2026-12-19, swarm7 3/10, port only, NOT run):
\\ - Slowed: C19 fast script had no JSON writer, stale C7 header,
\\   coeffrow 13, fastJson hardcoded 4 places, square-only
\\   f2solve, and sigma fed d0 alone (s=1, no 39x6 sigmaMatrix);
\\   every C13 tail constant (45/38/7 norm rows/27/269/minimalS
\\   36) had to be re-derived for C19 (52/44/8/39/[]/49), not
\\   search-replaced, and C13 certify-timeout flag text must not
\\   travel (C19 bnfcertify never run).
\\ - Guessed: nothing mathematical; kerDimNoIsoRows (6 or 7),
\\   d0Coords, testLabels/testCoeffs, minimalS kerDim are all
\\   exporter-computed and verifier-judged, outcome drift is
\\   reported via RESULT not aborted. Parse-check is
\\   definitions-only: GP runtime shapes (matker order,
\\   witness family fields at deg 37) are unproven until the
\\   serialized rerun + verifier PASS in the same slot.
\\ - Rule: a Selmer RESULT is not "done" until its schema-v2
\\   JSON + verifier PASS exist in the same slot; per-t
\\   exporters carry header schema/output/expected RESULT and
\\   ship kerDimUpper + isoUsed + GRH in RESULT/flags always.
