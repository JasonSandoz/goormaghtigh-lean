\\ selmer_export_general.gp -- Wall 1 general-t Selmer matrix + JSON export.
\\ Generalises drafts/c7_selmer_export.gp (spec:
\\ drafts/wall1_c7_selmer_pipeline.md) for Branch A/B reuse at any t
\\ whose descent field K=Q[z]/(g_{2t}), g_{2t}=z^(2t-1)+4(z^(2t-2)+...+1),
\\ has signature (1,t-1), 2 totally ramified, and trivial class group
\\ (asserted; nontrivial class group fails loudly, see below).
\\ Per-t scripts c7/c13/c19_selmer_export.gp remain the pinned,
\\ already-reviewed instances; this file is for new t (Branch A
\\ t in {6,8,9,10,11,12,14,15,16,17,18,20,21}, Zone-3 t in {4,5}).
\\
\\ Run (main agent, serialized, one heavy CAS job at a time):
\\   SELMER_T=8 timeout 3600 gp -q drafts/selmer_export_general.gp \
\\     > drafts/pari_YYYYMMDD_t8_selmer.log 2>&1; echo EXIT:$?
\\ Env parameters (all optional except SELMER_T):
\\   SELMER_T            t (required, >=3; genus t-1, degree 2t-1)
\\   SELMER_BRANCH       label exported verbatim, default "unspecified"
\\                       (e.g. A, B, zone3; curve depends only on t,
\\                       branch is the y-congruence slice)
\\   SELMER_S            comma list of rational primes for S_fin.
\\                       Default: prime divisors of field discriminant
\\                       plus 3 (anchor prime). Model-bad primes
\\                       (dividing disc of f, not field disc, e.g. 269
\\                       at t=13) are NOT auto-included; they are
\\                       exported as omittedModelBadPrimes and must be
\\                       justified or added via SELMER_S (agents.md
\\                       269 rule). S must contain 2.
\\   SELMER_THRESHOLD    Exact-3 threshold, default t-3. Success
\\                       assertion: kerDim <= threshold. For t=3 the
\\                       threshold is 0 and rank>=1, so this route
\\                       cannot succeed; do not run t=3 expecting PASS.
\\   SELMER_EXPECTED_KER expected ker dim (brief fake dim), optional;
\\                       if set, asserted. Unset: ker dim is whatever
\\                       the matrix gives, exported as computed.
\\   SELMER_CERTIFY_MODE 0=none (default; class/units GRH-conditional
\\                       via bnfinit), 1=bnfcertify(bnf,1) quotient
\\                       (certifies h_K=1 given trivial computed group;
\\                       units uncertified), 2=bnfcertify(bnf) full
\\                       (class + fundamental units certified).
\\   SELMER_CERTIFY_RESULT 1 if external certify already returned 1.
\\   SELMER_BNFSUNIT     1=bnfsunit cross-check printed (default), 0=skip.
\\   SELMER_OUT          default drafts/t<T>_selmer_export.json
\\   SELMER_CAND_MAX     beta candidate search bound, default 2000.
\\
\\ Stoll sigma (always exported, drafts/sigma_export_patch.md):
\\ stollSigma block with sigmaPairingMatrix (selected gamma rows x
\\ ambient cols at P2), augmented rank certificate (rank gate
\\ 2t+1 on gamma x candidate cols, NOT ambient cols alone),
\\ sigmaMatrix, sigmaD0, G0 pairvecs, kerSigma, cond1
\\ (true/false/null; null iff gamma pool incomplete -- export
\\ still written, RESULT cond1=-1). Verifier recomputes cond1.
\\
\\ Parse structure (GP trap, sigma patch sec.5): top-level
\\ multi-line statements do not parse in gp -q file, and gp
\\ exits 0 on syntax error (missing RESULT line is the signal).
\\ All function definitions are hoisted to top level with
\\ brace bodies; the executable body is wrapped in main().
\\ Body assignments are globals (no my()) so hoisted helpers
\\ see nf/g/gens/ambientDim/etc. Do not add top-level
\\ multi-line statements or nested function definitions.
\\
\\ Normalisation (exported verbatim): odd-degree model X^2=f(y),
\\ f=1+4y+...+4y^(2t-1), S-unit ambient, D0 counted, torsion not
\\ subtracted. fakeDim/selmerDim exported only under the flag that
\\ justifies fake=true (Cl_S[2]=0): CERTIFIED if certify returned 1,
\\ GRH-CONDITIONAL if bnfinit trivial group is taken under GRH;
\\ kerPsiDim=0 has the same flag. rank is never exported as a value,
\\ only rankBound=kerDim under THEORY-BRIDGE-B3.
\\
\\ General formulas (verified against C7/C13/C19 designs):
\\   ambientDim = t + |S_K|  [= 1 + (t-1) units + |S_K| S-generators]
\\   beta target at v=2: t-1  [(2t-2)/2, 2 totally ramified]
\\   beta target at odd v: #primes above v - 1
\\   stacked M is square ambientDim x ambientDim:
\\     norm rows 1+|S_fin|, local rows sum of beta targets.
\\ Pinned generators: a0=-1, fundamental units, pi_2=z^t/2 and
\\ pi_3=-1-z are tried first and validated (valuation 1 at own prime,
\\ 0 at other S-primes, |norm|=p^f); on validation failure the prime
\\ falls back to a bnfisprincipal generator. All other S-primes use
\\ bnfisprincipal with e=0 asserted (h_K=1 consequence).
\\
\\ Friction footer:
\\ - Slowed: reconciling three per-t scripts with divergent certify /
\\   export conventions into one flag vocabulary; beta-target formula
\\   had to be re-derived from C7/C13/C19 tables (t-1 at 2,
\\   #dec-1 at odd v) rather than stated anywhere.
\\ - Guessed: getenv/eval env parsing and bnfsunit res[5] shape
\\   (printed, not parsed); beta candidate ranges at new t, esp.
\\   v=2 span t-1 from even y0 and places where 3 is ramified
\\   (3|t) -- assertions fail loudly, extend SELMER_CAND_MAX first.
\\ - Rule that would help: per-t pipeline drafts state the general
\\   formula behind every target number, not just the number.
\\ - Sigma+parse pass 2026-12-19: sigma block inserted verbatim
\\   from sigma_export_patch.md sec.2 (sigJ*/sigJson brace-
\\   wrapped: spec block itself had multiline non-brace defs);
\\   body wrapped in main()
\\   and helpers hoisted (nested defs silently break main()).
\\   Env parse fixed: getenv unset is integer 0, not "";
\\   legendre->kronecker; concat([]) domain error guarded in
\\   jvec/jmat/sigJ*; gettime() resets per call (stage timing);
\\   GP write() appends -- export uses fileopen "w" (truncate).
\\   (t=3 toy caught branch=0, Sfin=[0]).
\\   Guessed: sigStage pool spans at Branch A t; nfhilbert cost
\\   at P2 for deg up to 41 (stage timing will show).


default(parisize, 4000000000);
default(realprecision, 38);
TTOTAL = 0; gettime();
stage(name) = { my(ms=gettime()); TTOTAL += ms; print("stage ", name, " ms=", ms, " total_ms=", TTOTAL); };
fail(msg) = { print("RESULT selmer_general FAIL ", msg); error(msg); };
assert(c, msg) = if(!c, fail(msg));
envint(name, dflt) = { my(s=getenv(name)); if(type(s)=="t_INT", dflt, eval(s)); };
envstr(name, dflt) = { my(s=getenv(name)); if(type(s)=="t_INT", dflt, s); };

validGen(gen, j) = {
  my(pr = sprimes[j]);
  if(idealval(nf, gen, pr) != 1, return(0));
  for(k=1,nSK, if(k != j && idealval(nf, gen, sprimes[k]) != 0, return(0)));
  abs(norm(gen)) == pr.p^pr.f;
};
fcurve(y) = 1 + 4*sum(i=1,deg,y^i);
issquareQp(r,p) = {
  if(r==0, return(0));
  my(v=valuation(r,p));
  if(v%2!=0, return(0));
  my(u=r/p^v);
  if(p==2, return(u%8==1), return(kronecker(u,p)==1));
};
pairing(alpha,beta,prs) = prod(i=1,#prs, nfhilbert(nf,alpha,beta,prs[i]));
rowfor(beta,prs) = vector(ambientDim, j, (1-pairing(gens[j],beta,prs))/2);
rankrows(rows) = { if(#rows==0, 0,
  matrank(Mod(matrix(#rows,ambientDim,i,j,rows[i][j]),2))); };
candidates(p) = {
  my(c=[]);
  my(lim = if(p==2, min(candMax,400), candMax));
  for(k=0,lim, c=concat(c,[k]); if(k>0, c=concat(c,[-k])));
  for(k=1,60, c=concat(c,[k/p,-k/p,k/p^2,-k/p^2]));
  c;
};
f2solve(A,b) = {
  \\ solve A*z=b over F2, A nr x nc; return z (length nc) or []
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
jvec(v) = { if(#v==0, return("[]")); Str("[", concat(vector(#v,i,Str(if(i>1,",",""),v[i]))), "]"); };
jmat(Mm) = { if(matsize(Mm)[1]==0, return("[]")); Str("[", concat(vector(matsize(Mm)[1],i,
  Str(if(i>1,",",""), jvec(vector(matsize(Mm)[2],j,Mm[i,j]))))), "]"); };
coeffrow(gen) = {
  my(poly=lift(gen));
  Str("[", concat(vector(deg,i,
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
sigJvec(v) = { if(#v==0, return("[]")); Str("[", concat(vector(#v, i,
  Str(if(i>1,",",""), v[i]))), "]"); };
sigJmat(Mm) = { if(matsize(Mm)[1]==0, return("[]")); Str("[", concat(vector(matsize(Mm)[1], i,
  Str(if(i>1,",",""), sigJvec(vector(matsize(Mm)[2], j, Mm[i,j]))))), "]"); };
sigJstrvec(v) = { if(#v==0, return("[]")); Str("[", concat(vector(#v, i,
  Str(if(i>1,",",""), "\"", v[i], "\""))), "]"); };
sigBool(b) = if(b, "true", "false");
sigCoeffJson(elt) = {
  local(p, deg);
  p = lift(elt); deg = poldegree(g);
  Str("[", concat(vector(deg, i,
    Str(if(i>1,",",""), "[\"", numerator(polcoeff(p,i-1)),
        "\",\"", denominator(polcoeff(p,i-1)), "\"]"))), "]");
};
sigJson(sig) = { Str(
  "{\"prime\":2,\"localDim\":", sig[1],
  ",\"complete\":", sigBool(sig[2]),
  ",\"rankAug\":", sig[3],
  ",\"ambientCandidateRank\":", sig[4],
  ",\"testLabels\":", sigJstrvec(sig[5]),
  ",\"testCoeffs\":[", concat(vector(#sig[6], i,
    Str(if(i>1,",",""), sigCoeffJson(sig[6][i])))), "]",
  ",\"sigmaPairingMatrix\":", sigJmat(sig[7]),
  ",\"sigmaPairingMatrixAug\":", sigJmat(sig[8]),
  ",\"candLabels\":", sigJstrvec(sig[9]),
  ",\"sigmaMatrix\":", sigJmat(sig[10]),
  ",\"sigmaD0\":", sigJvec(sig[11]),
  ",\"pairVecMinusZ\":", sigJvec(sig[12]),
  ",\"pairVec4MinusTheta\":", sigJvec(sig[13]),
  ",\"g0PairVecEqual\":", sigBool(sig[14]),
  ",\"kerSigmaDim\":", sig[15],
  ",\"kerSigmaBasis\":", sigJmat(sig[16]),
  ",\"cond1\":", if(sig[17] < 0, "null", sigBool(sig[17])),
  ",\"d0Coords\":", sigJvec(sig[18]),
  ",\"nCandCols\":", sig[19],
  ",\"flags\":\"pairing THEORY-BRIDGE-B2a/Stoll-S1a; cond1 finite F2, verifier-recomputed; fake-Selmer robust (stoll sec.3)\"}"); };

main() = {
t = envint("SELMER_T", 0);
assert(t >= 3, "SELMER_T required, integer >= 3");
branch = envstr("SELMER_BRANCH", "unspecified");
threshold = envint("SELMER_THRESHOLD", t-3);
expectedKer = envint("SELMER_EXPECTED_KER", -1);
certMode = envint("SELMER_CERTIFY_MODE", 0);
certExternal = envint("SELMER_CERTIFY_RESULT", 0);
doBnfsunit = envint("SELMER_BNFSUNIT", 1);
candMax = envint("SELMER_CAND_MAX", 2000);
outPath = envstr("SELMER_OUT", Str("drafts/t", t, "_selmer_export.json"));
deg = 2*t - 1;
print("t=", t, " branch=", branch, " deg=", deg, " genus=", t-1,
      " threshold=", threshold, " expectedKer=", expectedKer,
      " certMode=", certMode, " out=", outPath);

\\ ---- field ----
g = x^deg + 4*sum(i=0,deg-1,x^i);
assert(polisirreducible(g), "g_{2t} not irreducible: descent field undefined");
nf = nfinit(g);
print("disc=", nf.disc, " index=", nf.index, " sign=", nf.sign);
assert(nf.sign == [1, t-1], "signature != (1,t-1): unit rank formula breaks");
bnf = bnfinit(g);
print("clgp=", bnf.clgp, " fu_count=", #bnf.fu, " tu=", bnf.tu);
assert(#bnf.fu == t-1, "fundamental unit count != t-1");
assert(bnf.tu[1] == 2, "torsion units != +-1");
if(bnf.clgp[1] != 1,
  fail(Str("class group nontrivial (order ", bnf.clgp[1],
           "): S-unit ambient needs Cl_S[2] presentation, ",
           "this script does not cover it; kerPsiDim not 0")));
certResult = certExternal;
if(certMode == 1, certResult = bnfcertify(bnf,1); print("bnfcertify quotient=", certResult));
if(certMode == 2, certResult = bnfcertify(bnf);   print("bnfcertify full=", certResult));
if(certMode > 0, assert(certResult == 1, "bnfcertify != 1: stop"));
certFlag = if(certResult == 1,
  if(certMode == 2, "CERTIFIED", "CERTIFIED-QUOTIENT (h_K=1; units uncertified)"),
  "GRH-CONDITIONAL (bnfinit)");
print("certFlag=", certFlag);
stage("field");

\\ ---- S set ----
\\ model-bad = primes dividing disc(f); disc(f) and disc(g) share odd
\\ part up to index factors, so compute disc(g) prime divisors:
polyBad = factor(poldisc(g))[,1]~;
sEnv = getenv("SELMER_S");
if(type(sEnv) == "t_STR",
  Sfin = eval(Str("[", sEnv, "]")),
  Sfin = Set(concat(factor(nf.disc)[,1]~, [3]));
  Sfin = Vec(Sfin);
);
\\ sort ascending, 2 first (beta target formula assumes Sfin[1]==2)
Sfin = vecsort(Sfin);
assert(Sfin[1] == 2, "S must contain 2");
for(i=1,#Sfin, assert(isprime(Sfin[i]), "S entry not prime"));
omittedBad = [p | p <- polyBad, !setsearch(Set(Sfin), p)];
print("S_fin=", Sfin, " polyBad=", polyBad, " omittedModelBad=", omittedBad);
if(#omittedBad > 0,
  print("WARNING omitted model-bad primes ", omittedBad,
        ": justify omission (269 rule) or rerun with SELMER_S including them"));
dec = vector(#Sfin, i, idealprimedec(nf, Sfin[i]));
for(i=1,#Sfin, print("dec ", Sfin[i], " types=", [[pr.e,pr.f] | pr <- dec[i]]));
assert(#dec[1] == 1 && dec[1][1].e == deg,
  "2 not totally ramified: beta target t-1 formula invalid");
SK = [];
for(i=1,#Sfin, SK = concat(SK, dec[i]));
nSK = #SK;
ambientDim = t + nSK;
print("|S_K|=", nSK, " ambientDim=", ambientDim);
if(doBnfsunit,
  su = bnfsunit(bnf, SK);
  print("bnfsunit res5 S-classgroup=", su[5]);
);
stage("S primes");

\\ ---- ambient basis: -1, units, S-generators in dec order ----
\\ sprimes[j] is the prime for gens[t+j]; dec order is pinned.
sprimes = SK;
gens = vector(ambientDim);
gens[1] = Mod(-1, g);
for(i=1,t-1, gens[1+i] = bnf.fu[i]);
\\ pinned candidates: pi_2 = z^t/2 for the prime above 2,
\\ pi_3 = -1-z for whichever prime above 3 it generates (if 3 in S).
pinned = vector(nSK); \\ 0 = use bnfisprincipal
pinned[1] = Mod(x^t/2, g);
idx3 = setsearch(Set(Sfin), 3);
if(idx3,
  my(cand = Mod(-1-x, g), hits = 0);
  for(j=1,nSK,
    if(sprimes[j].p == 3 && idealval(nf, cand, sprimes[j]) == 1, hits++));
  if(hits == 1,
    for(j=1,nSK,
      if(sprimes[j].p == 3 && idealval(nf, cand, sprimes[j]) == 1,
        pinned[j] = cand)));
);
for(j=1,nSK,
  my(gen = pinned[j]);
  if(gen == 0 || !validGen(gen, j),
    if(gen != 0, print("pinned gen invalid at p=", sprimes[j].p,
                       ", falling back to bnfisprincipal"));
    my(bp = bnfisprincipal(bnf, sprimes[j]));
    assert(#bp[1] == 0 || vecmax(abs(bp[1])) == 0,
      "bnfisprincipal e != 0: contradicts h_K=1 or prime matching wrong");
    gen = nfbasistoalg(nf, bp[2]);
  );
  assert(validGen(gen, j), "S-generator valuation/norm check failed");
  gens[t+j] = gen;
  print("S-gen a", t+j-1, " p=", sprimes[j].p, " e=", sprimes[j].e,
        " f=", sprimes[j].f, " pinned=", pinned[j] != 0);
);
stage("ambient basis");

\\ ---- D0 coordinates ----
\\ -z = uD0 * pi_2^2 with uD0 = 1/(1+z+...+z^(deg-1)) a unit.
uD0 = Mod(1/sum(i=0,deg-1,x^i), g);
assert(uD0 * gens[t+1]^2 == Mod(-x, g),
  "-z != uD0 * pi_2^2: pinned pi_2 changed, D0 formula needs redo");
exps = bnfisunit(bnf, uD0);
print("bnfisunit(uD0)=", exps);
assert(#exps == t, "bnfisunit(uD0) length != t (units + torsion)");
recon = Mod((-1)^exps[t], g);
for(i=1,t-1, recon *= bnf.fu[i]^exps[i]);
assert(recon == uD0, "unit decomposition does not reconstruct uD0");
d0 = vector(ambientDim);
d0[1] = exps[t] % 2;
for(i=1,t-1, d0[1+i] = exps[i] % 2);
print("d0=", d0);
assert(vecmax(d0) == 1, "d0 = 0: D0 anchor / unit decomposition wrong");
stage("D0");

\\ ---- norm matrix (1+|S_fin|) x ambientDim ----
nNorm = 1 + #Sfin;
normrows = matrix(nNorm, ambientDim);
for(j=1,ambientDim,
  my(n = norm(gens[j]));
  normrows[1,j] = if(n < 0, 1, 0);
  for(i=1,#Sfin, normrows[1+i,j] = valuation(n, Sfin[i]) % 2);
);
print("norm matrix rank=", matrank(Mod(normrows,2)), " rows=", nNorm);
assert(matrank(Mod(normrows,2)) == nNorm, "norm matrix rows dependent");
stage("norm matrix");

\\ ---- local conditions via Cassels pairing functionals ----
targets = vector(#Sfin, i, if(Sfin[i]==2, t-1, #dec[i]-1));
print("beta targets=", targets);
assert(nNorm + vecsum(targets) == ambientDim,
  "row count != ambientDim: beta target formula broken at this t/S");
allrows = []; witnesses = []; spandims = vector(#Sfin);
labels = ["norm_sign"];
for(i=1,#Sfin, labels = concat(labels, [Str("norm_", Sfin[i])]));
for(vi=1,#Sfin,
  my(p=Sfin[vi], prs=dec[vi], rows=[], betas=[], wits=[]);
  if(targets[vi] > 0,
    my(cands=candidates(p));
    for(ci=1,#cands,
      if(#rows >= targets[vi], break);
      my(y0=cands[ci], fy=fcurve(y0));
      if(valuation(fy,p)!=0, next);
      if(!issquareQp(fy,p), next);
      my(beta = Mod(y0,g) - Mod(1,g)/Mod(x,g));
      assert(norm(beta) == fy/4, "norm(beta) != f(y0)/4");
      my(row=rowfor(beta,prs));
      if(rankrows(concat(rows,[row])) > rankrows(rows),
        assert(pairing(beta,beta,prs)==1,
          "beta self-pairing != 1: pairing formula or beta wrong");
        for(k=1,#betas, assert(pairing(beta,betas[k],prs)==1,
          "beta isotropy fails: beta not in Im or pairing wrong"));
        rows=concat(rows,[row]); betas=concat(betas,[beta]);
        wits=concat(wits,[[p,y0,fy]]);
        print("v=",p," beta y0=",y0," span=",#rows,"/",targets[vi]);
      );
    );
  );
  assert(#rows == targets[vi],
    Str("beta span short at v=", p, ": extend SELMER_CAND_MAX / candidate families"));
  spandims[vi] = #rows;
  allrows = concat(allrows, rows);
  witnesses = concat(witnesses, wits);
  for(k=1,#rows, labels = concat(labels, [Str("loc", p, "_", k)]));
  stage(Str("local v=",p));
);

\\ ---- stacked square matrix M ----
M = matrix(ambientDim, ambientDim);
for(i=1,nNorm, for(j=1,ambientDim, M[i,j]=normrows[i,j]));
for(i=1,#allrows, for(j=1,ambientDim, M[nNorm+i,j]=allrows[i][j]));
rk = matrank(Mod(M,2));
kerDim = ambientDim - rk;
print("M rank=", rk, " kerDim=", kerDim, " threshold=", threshold);
Md0 = vector(ambientDim, i, sum(j=1,ambientDim, M[i,j]*d0[j]) % 2);
assert(vecmax(Md0)==0, "d0 not in ker M: pairing/basis/generator bug, stop");
if(expectedKer >= 0,
  assert(kerDim == expectedKer,
    Str("kerDim ", kerDim, " != expected ", expectedKer,
        " (diagnose beta span, omitted model-bad primes, Cl_S[2])")));
assert(kerDim <= threshold,
  Str("kerDim ", kerDim, " > Exact-3 threshold ", threshold,
      ": this t does not close by Exact-3 as computed"));
ker = matker(Mod(M,2));
assert(matsize(ker)[2] == kerDim, "matker dim mismatch");
B = matrix(ambientDim, kerDim, i, j, lift(ker[i,j]));
leftker = matker(Mod(M~,2));
assert(matsize(leftker)[2] == kerDim, "left ker dim != kerDim (square M)");
dep = matrix(ambientDim, kerDim, i, j, lift(leftker[i,j]));
stage("stacked matrix");

\\ ---- minimal-S cross-check (only if 3 is a removable anchor) ----
minJson = "null";
if(idx3 && valuation(nf.disc,3)==0,
  my(dropc = [t+j | j <- [1..nSK], sprimes[j].p == 3]);
  my(keepc = [j | j <- [1..ambientDim], !setsearch(Set(dropc), j)]);
  my(dropr = [1+idx3]);
  \\ local rows for v=3 start after norm rows + targets before idx3
  my(off = nNorm + sum(i=1,idx3-1,targets[i]));
  for(k=1,targets[idx3], dropr = concat(dropr, [off+k]));
  my(keepr = [i | i <- [1..ambientDim], !setsearch(Set(dropr), i)]);
  assert(#keepc == #keepr, "minimal-S not square");
  my(Mmin = matrix(#keepr,#keepc,i,j, M[keepr[i],keepc[j]]));
  my(rkmin = matrank(Mod(Mmin,2)));
  print("minimal-S size=", #keepc, " rank=", rkmin);
  assert(#keepc - rkmin == kerDim, "minimal-S ker dim != kerDim");
  my(d0min = vector(#keepc, i, d0[keepc[i]]));
  assert(vecmax(vector(#keepr,i,sum(j=1,#keepc,Mmin[i,j]*d0min[j])%2))==0,
    "minimal-S d0 not in ker");
  minJson = Str("{\"size\":", #keepc, ",\"rank\":", rkmin,
                ",\"kerDim\":", kerDim, "}");
  stage("minimal-S");
);

\\ ---- F2 solver + projection certificate ----
\\ basisLeftInv L (kerDim x ambientDim): rows solve B~ * L[i]~ = e_i
L = matrix(kerDim, ambientDim);
for(i=1,kerDim,
  my(z = f2solve(B~, vector(kerDim, j, if(i==j,1,0))));
  assert(#z == ambientDim, "basisLeftInv solve failed: B not injective");
  for(j=1,ambientDim, L[i,j] = z[j]);
);
\\ projComplement C: C*M = I + B*L, row by row via M~
C = matrix(ambientDim, ambientDim);
for(i=1,ambientDim,
  my(rhs = vector(ambientDim, k,
    (if(i==k,1,0) + sum(j=1,kerDim, B[i,j]*L[j,k])) % 2));
  my(z = f2solve(M~, rhs));
  assert(#z == ambientDim, "projComplement row solve failed");
  for(j=1,ambientDim, C[i,j] = z[j]);
);
\\ verify three identities in GP before export
for(i=1,ambientDim, for(j=1,kerDim,
  assert(sum(k=1,ambientDim, M[i,k]*B[k,j])%2 == 0, "identity1 M*B=0 fails")));
for(i=1,kerDim, for(j=1,kerDim,
  assert(sum(k=1,ambientDim, L[i,k]*B[k,j])%2 == if(i==j,1,0),
    "identity2 L*B=I fails")));
for(i=1,ambientDim, for(k=1,ambientDim,
  assert((sum(j=1,kerDim,B[i,j]*L[j,k])
          + sum(j=1,ambientDim,C[i,j]*M[j,k]))%2 == if(i==k,1,0),
    "identity3 B*L+C*M=I fails")));
\\ d0 in span of B (kernel basis may not contain d0 as a column)
d0coords = vector(kerDim, i, sum(j=1,ambientDim, L[i,j]*d0[j]) % 2);
for(i=1,ambientDim,
  assert(sum(j=1,kerDim, B[i,j]*d0coords[j])%2 == d0[i],
    "d0 not in span of kernel basis"));
stage("projComplement");
sig = sigStage(gens, ambientDim, t, dec[1][1], t+1, B, d0, d0coords);
stage("sigma pairing");

\\ ---- JSON export (generic schema v2) ----
sha = externstr("sha256sum drafts/selmer_export_general.gp")[1];
date = externstr("date -Is")[1];
witjson = Str("[", concat(vector(#witnesses,i,
  my(w=witnesses[i]);
  Str(if(i>1,",",""), "{\"v\":", w[1],
      ",\"y0\":[", numerator(w[2]), ",", denominator(w[2]), "]",
      ",\"fY0\":\"", numerator(w[3]), "/", denominator(w[3]), "\"",
      ",\"squareCertificate\":\"valuation 0 and ",
      if(w[1]==2, "unit 1 mod 8", "Legendre symbol 1"), "\"}"))), "]");
spanJson = Str("{", concat(vector(#Sfin,i,
  Str(if(i>1,",",""), "\"", Sfin[i], "\":", spandims[i]))), "}");
isoJson = Str("{", concat(vector(#Sfin,i,
  Str(if(i>1,",",""), "\"", Sfin[i], "\":true"))), "}");
json = Str(
  "{\"schemaVersion\":2",
  ",\"provenance\":{\"tool\":\"PARI/gp 2.15.4\"",
  ",\"script\":\"drafts/selmer_export_general.gp\",\"sha256\":\"", sha, "\"",
  ",\"date\":\"", date, "\"",
  ",\"certifyMode\":", certMode, ",\"certifyResult\":", certResult,
  ",\"flags\":\"field EXACT (nfinit); class/units ", certFlag,
  "; ambient by construction + valuation/norm checks; norm EXACT",
  "; beta witnesses EXACT; pairing rows THEORY-BRIDGE-B2a",
  "; fake=true/kerPsiDim=0 ", certFlag,
  " via Cl_S[2]=0, THEORY-BRIDGE-B2b; rankBound THEORY-BRIDGE-B3; sigmaPairing THEORY-BRIDGE-B2a/Stoll-S1a; cond1 verifier-recomputed\"}",
  ",\"normalisation\":\"odd-degree model X^2=f(y); S-unit ambient; D0 counted; torsion not subtracted\"",
  ",\"t\":", t, ",\"branch\":\"", branch, "\"",
  ",\"genus\":", t-1, ",\"degree\":", deg,
  ",\"threshold\":", threshold,
  ",\"expectedKerDim\":", if(expectedKer>=0, expectedKer, "null"),
  ",\"kerDim\":", kerDim,
  ",\"fakeDim\":", kerDim, ",\"kerPsiDim\":0,\"selmerDim\":", kerDim,
  ",\"rankBound\":", kerDim,
  ",\"ambientDim\":", ambientDim, ",\"localRows\":", ambientDim,
  ",\"descentPrimes\":", jvec(Sfin),
  ",\"modelBadPrimes\":", jvec(polyBad),
  ",\"omittedModelBadPrimes\":", jvec(omittedBad),
  ",\"fieldDisc\":\"", nf.disc, "\",\"index\":", nf.index,
  ",\"ambientGeneratorCoeffs\":[",
    concat(vector(ambientDim,i,Str(if(i>1,",",""),coeffrow(gens[i])))), "]",
  ",\"kernelCert\":{\"localMatrix\":", jmat(M),
  ",\"kernelBasis\":", jmat(B),
  ",\"basisLeftInv\":", jmat(L),
  ",\"projComplement\":", jmat(C),
  ",\"rowLabels\":[", concat(vector(#labels,i,
      Str(if(i>1,",",""),"\"",labels[i],"\""))), "]}",
  ",\"d0\":", jvec(d0), ",\"d0Coords\":", jvec(d0coords),
  ",\"leftKernelBasis\":", jmat(dep),
  ",\"localWitnesses\":", witjson,
  ",\"betaSpanDims\":", spanJson,
  ",\"isotropyChecks\":", isoJson,
  ",\"stollSigma\":", sigJson(sig),
  ",\"minimalS\":", minJson,
  "}");
fd = fileopen(outPath, "w"); filewrite(fd, json); fileclose(fd);
stage("export");
print("RESULT selmer_general PASS t=", t, " branch=", branch,
      " ambientDim=", ambientDim, " rank=", rk, " kerDim=", kerDim,
      " threshold=", threshold, " certFlag=", certFlag,
      " sigma_rank=", sig[3], "/", sig[1], " cond1=", sig[17],
      " g0ok=", sig[14], " out=", outPath, " total_ms=", TTOTAL);
};
main();
quit;
