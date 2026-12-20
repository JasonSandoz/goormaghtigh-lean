\\ c13_selmer_export.gp -- Wall 1 C13 Selmer computation + JSON export.
\\ Design: drafts/wall1_c13_selmer_pipeline.md (sections cited below).
\\ Run (main agent, serialized, one heavy CAS job at a time; wait for
\\ the running bnfcertify C13 first):
\\   cd ~/workspace/goormaghtigh-lean
\\   timeout 3600 gp -q drafts/c13_selmer_export.gp \
\\     > drafts/pari_20261219_c13_selmer_export.log 2>&1; echo EXIT:$?
\\ Env overrides: C13_OUT (default drafts/c13_selmer_export.json),
\\ C13_CERTIFY_MODE 0=do not rerun certify (default; external run),
\\   1=bnfcertify(bnf,1) quotient, 2=bnfcertify(bnf) full;
\\ C13_CERTIFY_RESULT 1 if an external bnfcertify already returned 1
\\   (then kerPsiDim=0 is exported CERTIFIED; otherwise null/GRH);
\\ C13_BNFSUNIT 1=bnfsunit cross-check (default), 0=skip.
\\ Normalisation: odd-degree model X^2=f(y), f=1+4y+...+4y^25,
\\ S-unit ambient, D0 counted, torsion not subtracted (pipeline S0).
\\ Success criterion: ker dim <= 10 (Exact-3 threshold), expected 3.
\\ Nothing here is a Lean check; B1/B2a/B2b/B3 stay labelled in export.
\\ Stoll sigma stage (drafts/sigma_export_patch.md): on final variant,
\\ sigmaPairingMatrix/Aug at P2, Sigma, kerSigma, cond1, G0 pairvecs
\\ exported under stollSigma; complete:false/cond1:null does not abort
\\ the Selmer export. RESULT appends sigma_rank/cond1/g0ok.
\\
\\ Friction footer (agents.md): slowed by 269 audit design (model-bad,
\\ unramified, omitted from tasked S) and by PARI element-shape
\\ uncertainty; bnfisunit order [units...,torsion], bnfisprincipal
\\ generator possibly t_COL on integral basis, nfhilbert local symbol
\\ verified on toy field Q(sqrt2) only, not on C13. Guessed: beta
\\ pairing-row independence as span proxy (pipeline S5.1), even-y0
\\ betas span 12 at v=2, nfhilbert cost at 140841385373621.
\\ Rule that would help: pipeline briefs state S and model bad primes
\\ with omissions justified, plus a toy-field-verified PARI shape list.
\\ Sigma+parse pass 2026-12-19: canonical sigStage block inserted
\\ verbatim from drafts/sigma_export_patch.md (augmented-column rank
\\ gate; ambient-only gate unattainable), call on final variant only;
\\ parse-checked by loading definitions with main()/quit stripped and
\\ toy-run at t=3 (see report). Guessed: nfhilbert cost of up to
\\ ~126x126 candidate pairings at P2 on C13 (stage-timed in log).
\\ Deviations from canonical block, parse/toy-forced: sigJvec/
\\ sigJmat/sigJstrvec/sigJson brace-wrapped (multi-line unbraced
\\ top-level defs do not parse) and empty-vector guards (concat([])
\\ domain error at kerSigmaDim=0). Other exporters need same fix.

default(parisize, 4000000000);
default(realprecision, 38);

\\ ---------- utilities ----------
die(msg) = { print("RESULT c13_selmer status=fail msg=", msg, " exit=1"); quit; };
assert(cond, msg) = { if(!cond, die(msg)); };
stage(name) = { print("STAGE ", name, " elapsed_ms=", gettime()); };
envint(name, def) = { local(s = getenv(name)); if(s == 0 || s == "", def, eval(s)); };

OUTFILE = getenv("C13_OUT"); if(OUTFILE == 0 || OUTFILE == "", OUTFILE = "drafts/c13_selmer_export.json");
CERTIFY_MODE = envint("C13_CERTIFY_MODE", 0);
CERTIFY_RESULT = envint("C13_CERTIFY_RESULT", 0);
DO_BNFSUNIT = envint("C13_BNFSUNIT", 1);

\\ ---------- F2 linear algebra on row bitmasks (bit j-1 = column j) ----------
parity(n) = { local(c = 0); while(n, c = bitxor(c, bitand(n, 1)); n = n >> 1); c; };
dotmask(a, b) = parity(bitand(a, b));
\\ xor of rows[i] over bits of mask
combo(rows, mask) = { local(a = 0, i); for(i = 1, #rows, if(bittest(mask, i - 1), a = bitxor(a, rows[i]))); a; };
\\ xor of Lrows[t] over t with bit i-1 of basis[t] set (row i of K*L)
klrow(basis, Lrows, i) = { local(a = 0, t); for(t = 1, #basis, if(bittest(basis[t], i - 1), a = bitxor(a, Lrows[t]))); a; };

\\ rref of rows (vector of masks), ncols columns.
\\ returns [pivotcols, reducedrows] with rows in pivot order.
f2_rref(rows, ncols) = {
  local(r = rows, piv = [], i, j, k, tmp);
  for(j = 1, ncols,
    k = 0;
    for(i = #piv + 1, #r, if(bittest(r[i], j - 1), k = i; break));
    if(k,
      tmp = r[#piv + 1]; r[#piv + 1] = r[k]; r[k] = tmp;
      piv = concat(piv, [j]);
      for(i = 1, #r,
        if(i != #piv && bittest(r[i], j - 1), r[i] = bitxor(r[i], r[#piv])));
    );
  );
  [piv, vector(#piv, i, r[i])];
};
f2_rank(rows, ncols) = #f2_rref(rows, ncols)[1];

\\ kernel basis masks (coordinate vectors), ordered by free columns.
\\ returns [freeCols, basisMasks]
f2_kernel(rows, ncols) = {
  local(rr = f2_rref(rows, ncols), piv = rr[1], red = rr[2],
        free = [], basis = [], i, j, f, v);
  for(j = 1, ncols, if(!vecsearch(piv, j), free = concat(free, [j])));
  for(f = 1, #free,
    v = 1 << (free[f] - 1);
    for(i = 1, #piv, if(bittest(red[i], free[f] - 1), v = bitor(v, 1 << (piv[i] - 1))));
    basis = concat(basis, [v]);
  );
  [free, basis];
};

\\ Solve p * M = rhs over F2 for each rhs row mask; M rows masks, n x n.
\\ Returns vector of p masks, or [] if some rhs not in row space.
f2_solve_rows(M, RHS, n) = {
  local(eqs, sol = [], t, i, j, rr, piv, red, p);
  \\ equations in unknowns p_i: for each column j, sum_i p_i M[i,j] = rhs[j]
  for(t = 1, #RHS,
    eqs = vector(n, j,
      sum(i = 1, n, if(bittest(M[i], j - 1), 1 << (i - 1), 0))
      + if(bittest(RHS[t], j - 1), 1 << n, 0));
    rr = f2_rref(eqs, n); piv = rr[1]; red = rr[2];
    \\ consistency: a reduced row 0 = 1 would appear as mask == 1<<n in eqs
    \\ after elimination; check via rank of augmented vs plain.
    if(f2_rank(eqs, n + 1) != #piv, return([]));
    p = 0;
    for(i = 1, #piv, if(bittest(red[i], n), p = bitor(p, 1 << (piv[i] - 1))));
    \\ free unknowns set to 0; verify
    if(bitxor(combo(M, p), RHS[t]) != 0,
       return([]));
    sol = concat(sol, [p]);
  );
  sol;
};


\\ left inverse rows L with dot(L[s],basis[t]) = delta_st, or [].
f2_left_inverse(basis, amb) = {
  local(L = [], s, t, eqs, rr, piv, red, l);
  for(s = 1, #basis,
    eqs = vector(#basis, t, bitxor(basis[t], if(t == s, 1 << amb, 0)));
    rr = f2_rref(eqs, amb); piv = rr[1]; red = rr[2];
    if(f2_rank(eqs, amb + 1) != #piv, return([]));
    l = 0;
    for(t = 1, #piv, if(bittest(red[t], amb), l = bitor(l, 1 << (piv[t] - 1))));
    L = concat(L, [l]));
  L;
};

mask_to_list(m, n) = vector(n, j, bittest(m, j - 1));
rows_to_lists(rows, n) = vector(#rows, i, mask_to_list(rows[i], n));

\\ ---------- JSON helpers ----------
jstr(s) = Str("\"", s, "\"");
jvec(v) = { Str("[", concat(vector(#v, i, Str(if(i > 1, ",", ""), v[i]))), "]"); };
jmat(rows) = { Str("[", concat(vector(#rows, i,
  Str(if(i > 1, ",", ""), jvec(rows[i])))), "]"); };
jstrvec(v) = { Str("[", concat(vector(#v, i,
  Str(if(i > 1, ",", ""), jstr(v[i])))), "]"); };

to_alg(t) = {
  if(type(t) == "t_COL", nfbasistoalg(nf, t),
  if(type(t) == "t_POLMOD" || type(t) == "t_INT" || type(t) == "t_FRAC", t,
     die(Str("unexpected element type ", type(t)))));
};

coeff_row(a) = {
  local(p = if(type(a) == "t_POLMOD", lift(a), a + 0*x));
  vector(25, i, [numerator(polcoeff(p, i - 1)), denominator(polcoeff(p, i - 1))]);
};

\\ f(y0) mod v for integer y0, odd v (pipeline S5.2: never form f(y0))
fmod(y0, v) = lift(1 + 4*sum(i = 1, 25, Mod(y0, v)^i));

\\ pairing row of beta at prime v over ambient gens: mask over gens.
\\ <gen,beta>_v = prod_{P|v} nfhilbert(nf,gen,beta,P); entry (1-sym)/2.
pairing_row(gens, beta, primes) = {
  local(m = 0, j, k, sym);
  for(j = 1, #gens,
    sym = 1;
    for(k = 1, #primes, sym *= nfhilbert(nf, gens[j], beta, primes[k]));
    assert(sym == 1 || sym == -1, "hilbert symbol not +-1");
    if(sym == -1, m = bitor(m, 1 << (j - 1))));
  m;
};
pairing_at(a, b, primes) = {
  local(sym = 1, k);
  for(k = 1, #primes, sym *= nfhilbert(nf, a, b, primes[k]));
  sym;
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
sigJvec(v) = { if(#v == 0, "[]", Str("[", concat(vector(#v, i,
  Str(if(i>1,",",""), v[i]))), "]")); };
sigJmat(Mm) = { if(matsize(Mm)[1] == 0, "[]", Str("[", concat(vector(matsize(Mm)[1], i,
  Str(if(i>1,",",""), sigJvec(vector(matsize(Mm)[2], j, Mm[i,j]))))), "]")); };
sigJstrvec(v) = { if(#v == 0, "[]", Str("[", concat(vector(#v, i,
  Str(if(i>1,",",""), "\"", v[i], "\""))), "]")) };
sigBool(b) = if(b, "true", "false");
sigJker(sig) = { if(sig[15] == 0,
  Str("[", concat(vector(#sig[18], i, Str(if(i>1,",",""), "[]"))), "]"),
  sigJmat(sig[16])); };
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
  ",\"kerSigmaBasis\":", sigJker(sig),
  ",\"cond1\":", if(sig[17] < 0, "null", sigBool(sig[17])),
  ",\"d0Coords\":", sigJvec(sig[18]),
  ",\"nCandCols\":", sig[19],
  ",\"flags\":\"pairing THEORY-BRIDGE-B2a/Stoll-S1a; cond1 finite F2, verifier-recomputed; fake-Selmer robust (stoll sec.3)\"}") };

\\ Generate betas at v until pairing rows reach target rank (S5).
\\ Returns [betas, rows, witnesses]; witnesses = [y0, certstring] pairs.
gen_betas(gens, v, primes, target) = {
  local(betas = [], rows = [], wit = [], cand = [], i, y0, beta, row, ok);
  if(v == 2,
    cand = vector(1001, i, if(i == 1, 0, if(i % 2 == 0, i, -(i - 1)))),
    cand = vector(40001, i, if(i == 1, 0, if(i % 2 == 0, i / 2, -(i - 1) / 2))));
  for(i = 1, #cand,
    if(#rows >= target, break);
    y0 = cand[i];
    if(v == 2,
      if(y0 % 2 != 0, next);
      assert(lift(Mod(1 + 4*sum(k = 1, 25, Mod(y0, 8)^k), 8)) == 1,
             "even y0 f(y0) != 1 mod 8"),
      if(kronecker(fmod(y0, v), v) != 1, next));
    beta = y0 - thetaelt;
    \\ isotropy incl. self and D0 self-pairing checks (S5.1)
    if(pairing_at(beta, beta, primes) != 1,
       die(Str("beta isotropy self fails v=", v, " y0=", y0)));
    ok = 1;
    for(k = 1, #betas,
      if(pairing_at(beta, betas[k], primes) != 1, ok = 0));
    if(!ok, die(Str("beta isotropy fails v=", v, " y0=", y0)));
    row = pairing_row(gens, beta, primes);
    if(f2_rank(concat(rows, [row]), #gens) > #rows,
      betas = concat(betas, [beta]);
      rows = concat(rows, [row]);
      wit = concat(wit, [[y0, if(v == 2, "f(y0)=1 mod 8",
        Str("legendre(f(y0) mod v)=", kronecker(fmod(y0, v), v),
            " fmod=", fmod(y0, v)))]]));
  );
  if(#rows < target,
     die(Str("beta span short v=", v, " got=", #rows, " target=", target,
             " diagnosis: widen search / infinity disk (S5.2)")));
  [betas, rows, wit];
};

\\ ---------- one S variant (pipeline S2-S6) ----------
\\ Returns bundle vector; indices documented at export.
run_variant(Sfin, label) = {
  local(SKbyP, SK, types, gens, genLabels, slots, slotLabels,
        i, j, k, p, pr, r, e, gen, pinned3, rest,
        normRows, normLabels, localRows, localLabels, witnesses,
        betaSpan, target, gb, M, d0, uD0, exps, ker, free, basis,
        leftKer, colRows, Lrows, Kcols, RHS, Prows, amb, su, t);
  print("VARIANT ", label, " Sfin=", Sfin);
  SKbyP = vector(#Sfin, i, idealprimedec(nf, Sfin[i]));
  SK = concat(SKbyP);
  types = vector(#SK, i, [SK[i].p, SK[i].e, SK[i].f]);
  print("SK types=", types, " |SK|=", #SK);
  amb = 13 + #SK;

  \\ slots: pinned P2, pinned prime above 3 (if 3 in S), then rest in
  \\ idealprimedec order (S2 pinned order for primary S).
  slots = []; slotLabels = [];
  assert(#SKbyP[1] == 1 && Sfin[1] == 2, "2 not totally ramified / not first");
  slots = concat(slots, [SKbyP[1][1]]); slotLabels = concat(slotLabels, ["P2_pinned_z13_over_2"]);
  pinned3 = 0;
  for(i = 1, #Sfin, if(Sfin[i] == 3,
    for(j = 1, #SKbyP[i],
      if(idealval(nf, -1 - zelt, SKbyP[i][j]) == 1, pinned3 = SKbyP[i][j]));
    assert(pinned3 != 0, "no prime above 3 with v(-1-z)=1");
    slots = concat(slots, [pinned3]);
    slotLabels = concat(slotLabels, ["P3_pinned_minus1_minus_z"])));
  for(i = 1, #Sfin,
    for(j = 1, #SKbyP[i],
      pr = SKbyP[i][j];
      if(pr == slots[1] || (pinned3 != 0 && pr == pinned3), next);
      slots = concat(slots, [pr]);
      slotLabels = concat(slotLabels, [Str("P_", Sfin[i], "_", j)])));
  assert(#slots == #SK, "slot count mismatch");

  gens = concat([-1], bnf.fu);
  genLabels = concat(["a0_torsion_minus1"],
                     vector(12, i, Str("a", i, "_fundamental_unit_", i)));
  for(i = 1, #slots,
    if(i == 1, gen = zelt^13 / 2,
    if(slotLabels[i] == "P3_pinned_minus1_minus_z", gen = -1 - zelt,
      r = bnfisprincipal(bnf, slots[i]);
      e = r[1];
      if(#e != 0 && norml2(e) != 0,
         die(Str("bnfisprincipal e!=0 at ", slotLabels[i],
                 " diagnosis h_K!=1 or matching bug (S10)")));
      gen = to_alg(r[2])));
    gens = concat(gens, [gen]);
    genLabels = concat(genLabels, [Str("a", 12 + i, "_", slotLabels[i])]));
  assert(#gens == amb, "ambient generator count mismatch");
  stage(Str(label, "_ambient_gens"));

  \\ valuation triangularity: S-generator i has v=1 at slot i, 0 else.
  for(i = 1, #slots,
    for(j = 1, #slots,
      assert(idealval(nf, gens[13 + i], slots[j]) == if(i == j, 1, 0),
             Str("valuation triangularity fails i=", i, " j=", j))));
  stage(Str(label, "_valuation_triangularity"));

  if(DO_BNFSUNIT,
    su = bnfsunit(bnf, SK);
    print("bnfsunit S-class=", su[5], " units=", #su[1]);
    assert(su[5][1] == 1, "bnfsunit S-class nontrivial: stop (S10)");
    stage(Str(label, "_bnfsunit_crosscheck")));

  \\ D0 coordinates (S3): uD0 = -4/z^25, decompose on units+torsion.
  uD0 = -4 / zelt^25;
  assert(norm(uD0) == 1, "N(uD0)!=1");
  exps = bnfisunit(bnf, uD0);
  assert(#exps == 13, "bnfisunit exponent length != 13");
  d0 = if(exps[13] % 2, 1, 0);
  for(i = 1, 12, if(exps[i] % 2, d0 = bitor(d0, 1 << i)));
  print("d0 exps=", exps, " d0mask=", d0);
  assert(d0 != 0, "d0=0: D0 anchor wrong (S10)");

  \\ norm matrix (S4)
  normRows = vector(1 + #Sfin, i, 0);
  normLabels = concat(["norm_sign"], vector(#Sfin, i, Str("norm_", Sfin[i])));
  for(j = 1, amb,
    local(nj = norm(gens[j]));
    assert(nj != 0, "generator norm zero");
    if(nj < 0, normRows[1] = bitor(normRows[1], 1 << (j - 1)));
    for(i = 1, #Sfin,
      if(valuation(nj, Sfin[i]) % 2,
         normRows[1 + i] = bitor(normRows[1 + i], 1 << (j - 1)))));
  print("norm rank=", f2_rank(normRows, amb), " expected=", 1 + #Sfin);
  assert(f2_rank(normRows, amb) == 1 + #Sfin, "norm rank short (S4)");
  stage(Str(label, "_norm_matrix"));

  \\ local rows (S5)
  localRows = []; localLabels = []; witnesses = []; betaSpan = [];
  for(i = 1, #Sfin,
    p = Sfin[i];
    if(p == 2, target = 12,
      assert(vecsum(vector(#SKbyP[i], j, (SKbyP[i][j].e * SKbyP[i][j].f) % 2)) > 0,
             Str("norm not surjective at v=", p, ": rows formula void"));
      target = #SKbyP[i] - 1);
    gb = gen_betas(gens, p, SKbyP[i], target);
    betaSpan = concat(betaSpan, [[p, target, #gb[1]]]);
    for(k = 1, target,
      localRows = concat(localRows, [gb[2][k]]);
      localLabels = concat(localLabels, [Str("loc", p, "_", k)]);
      witnesses = concat(witnesses, [[p, gb[3][k][1], gb[3][k][2]]]));
    print("local v=", p, " target=", target, " betas=", #gb[1]);
    stage(Str(label, "_local_", p));
  );

  M = concat(normRows, localRows);
  assert(#M == amb, Str("stacked matrix not square rows=", #M, " amb=", amb));
  for(i = 1, #M,
    assert(dotmask(M[i], d0) == 0,
           Str("d0 not in ker M row=", i, " bug stop (S10)")));
  ker = f2_kernel(M, amb); free = ker[1]; basis = ker[2];
  print("M rank=", f2_rank(M, amb), " ker_dim=", #basis,
        " free_cols=", free);
  colRows = vector(amb, j, sum(i = 1, amb, if(bittest(M[i], j - 1), 1 << (i - 1), 0)));
  leftKer = f2_kernel(colRows, amb)[2];
  print("left_ker_dim=", #leftKer);
  assert(#leftKer == #basis, "left kernel dim != kernel dim");

  \\ F2KernelCert data: K columns = basis, L = free-coordinate rows,
  \\ P solves P*M = I + K*L (S8 identities verified below).
  \\ basis exchange so d0 is a kernel basis column (S8), then L = left inverse.
  if(!vecsearch(basis, d0),
    local(t0 = 0);
    for(t = 1, #basis, if(bittest(d0, free[t] - 1), t0 = t; break));
    assert(t0 != 0, "d0 has no free coordinate but is not basis column");
    basis[t0] = d0);
  Lrows = f2_left_inverse(basis, amb);
  assert(#Lrows == #basis, "left inverse construction failed");
  RHS = vector(amb, i, bitxor(1 << (i - 1), klrow(basis, Lrows, i)));
  Prows = f2_solve_rows(M, RHS, amb);
  assert(#Prows == amb, "projComplement solve failed: RHS not in row space");
  for(t = 1, #basis,
    for(i = 1, amb, assert(dotmask(M[i], basis[t]) == 0, "M*kernelBasis!=0")));
  for(i = 1, #basis, for(j = 1, #basis,
    assert(dotmask(Lrows[i], basis[j]) == if(i == j, 1, 0), "L*K!=I")));
  for(i = 1, amb,
    assert(bitxor(klrow(basis, Lrows, i), combo(M, Prows[i]))
           == 1 << (i - 1), "K*L+P*M!=I"));
  stage(Str(label, "_kernel_cert_identities"));

  [Sfin, types, gens, genLabels, M, concat(normLabels, localLabels),
   witnesses, betaSpan, d0, basis, free, Lrows, Prows, leftKer, amb];
};

\\ ---------- main ----------
main() = {
  local(keepCols = [], keepRows = [], sub = [], d0sub, kerSub, cr, i, j, k, t, m);
print("HEADER tool=PARI/gp version=", version(),
      " script=drafts/c13_selmer_export.gp certify_mode=", CERTIFY_MODE,
      " certify_result_env=", CERTIFY_RESULT, " out=", OUTFILE);
gettime();
g = x^25 + 4*sum(i = 0, 24, x^i);
nf = nfinit(g);
print("disc=", nf.disc, " index=", nf.index, " sign=", nf.sign);
assert(nf.disc == 5131276625031220962583755683685140497929601024, "disc mismatch");
assert(nf.index == 1101824, "index mismatch");
assert(nf.sign == [1, 12], "signature mismatch");
bnf = bnfinit(g);
print("clgp=", bnf.clgp, " fu=", #bnf.fu, " reg=", bnf.reg);
assert(bnf.clgp[1] == 1, "computed class group nontrivial: stop, diagnose");
assert(#bnf.fu == 12, "fundamental unit count != 12");
stage("nfinit_bnfinit");

CERTIFIED = 0;
if(CERTIFY_MODE == 1,
  CERTIFY_RESULT = bnfcertify(bnf, 1);
  print("bnfcertify_quotient=", CERTIFY_RESULT); stage("bnfcertify_quotient"));
if(CERTIFY_MODE == 2,
  CERTIFY_RESULT = bnfcertify(bnf);
  print("bnfcertify_full=", CERTIFY_RESULT); stage("bnfcertify_full"));
if(CERTIFY_RESULT == 1, CERTIFIED = 1);
print("certified_h1=", CERTIFIED,
      " (0 means class/units GRH-CONDITIONAL, kerPsiDim exported null)");

thetaelt = 1 / Mod(x, g);
zelt = Mod(x, g);

\\ ---------- primary variant + 269 audit (S1, S1.1, S5.1, S6) ----------
S_PRIMARY = [2, 3, 538073, 1167482317, 3456875449, 140841385373621];
prim = run_variant(S_PRIMARY, "primary");
stage("primary_done");

pr269 = idealprimedec(nf, 269);
types269 = vector(#pr269, i, [269, pr269[i].e, pr269[i].f]);
print("269 types=", types269, " c=", #pr269);
\\ ambient pairing symbols at 269 (recorded either way, S5.1(iii))
sym269_nonzero = 0;
for(i = 1, prim[15], for(j = 1, prim[15],
  if(pairing_at(prim[3][i], prim[3][j], pr269) == -1, sym269_nonzero++)));
print("269 ambient pairing nontrivial entries=", sym269_nonzero,
      " of ", prim[15]^2);
stage("audit269_symbols");
\\ decisive test: local rows at 269 annihilate computed kernel?
assert(vecsum(vector(#pr269, j, (pr269[j].e * pr269[j].f) % 2)) > 0,
       "269 norm not surjective: audit unresolved, enlarged-S manual");
gb269 = gen_betas(prim[3], 269, pr269, #pr269 - 1);
kerFail269 = 0;
for(k = 1, #gb269[2], for(t = 1, #prim[10],
  if(dotmask(gb269[2][k], prim[10][t]) != 0, kerFail269 = 1)));
print("269 kernel_fail=", kerFail269, " beta_rows=", #gb269[2]);
stage("audit269_kernel_test");

final = prim; finalLabel = "primary_tasked_S";
audit269 = if(kerFail269,
  "kernel fails 269 local rows: enlarged-S variant is primary export",
  "269 local rows annihilate computed kernel: tasked S export stands");
if(kerFail269,
  final = run_variant(concat(S_PRIMARY, [269]), "enlarged269");
  finalLabel = "enlarged_S_with_269";
  stage("enlarged269_done"));

\\ minimal-S cross-check by submatrix deletion (S6), primary only.
\\ delete cols 15..23 (a14..a22), norm_3 row 3, loc3 rows 20..27.
  for(j = 1, 45, if(j < 15 || j > 23, keepCols = concat(keepCols, [j])));
  for(i = 1, 45, if(i != 3 && (i < 20 || i > 27), keepRows = concat(keepRows, [i])));
  for(i = 1, #keepRows,
    m = 0;
    for(j = 1, #keepCols,
      if(bittest(prim[5][keepRows[i]], keepCols[j] - 1), m = bitor(m, 1 << (j - 1))));
    sub = concat(sub, [m]));
  d0sub = 0;
  for(j = 1, #keepCols,
    if(bittest(prim[9], keepCols[j] - 1), d0sub = bitor(d0sub, 1 << (j - 1))));
  kerSub = f2_kernel(sub, 36);
  print("minimalS rank=", f2_rank(sub, 36), " ker_dim=", #kerSub[2]);
  assert(#kerSub[2] == #prim[10], "minimal-S ker dim disagrees (S10)");
  for(i = 1, #sub, assert(dotmask(sub[i], d0sub) == 0, "minimal-S d0 not in ker"));
  stage("minimalS_crosscheck");

\\ ---------- export JSON (S8) ----------
kerDim = #final[10];
amb = final[15];
d0col = 0;
for(t = 1, kerDim, if(final[10][t] == final[9], d0col = t));
print("final variant=", finalLabel, " ker_dim=", kerDim,
      " d0_column=", d0col, " threshold_le_10=", kerDim <= 10);
assert(d0col != 0, "d0 not a kernel basis column (basis order bug)");
Bmat13 = matrix(amb, kerDim, i, j, bittest(final[10][j], i-1));
d0coords13 = vector(kerDim, i, if(i == d0col, 1, 0));
P2_13 = idealprimedec(nf, 2)[1];
assert(P2_13.e == 25 && P2_13.f == 1, "P2 not totally ramified");
sig = sigStage(final[3], amb, 13, P2_13, 14, Bmat13, mask_to_list(final[9], amb), d0coords13);
stage("sigma_pairing");

sha = externstr("sha256sum drafts/c13_selmer_export.gp 2>/dev/null");
sha = if(#sha, sha[1], "unknown");
dat = externstr("date -Is 2>/dev/null"); dat = if(#dat, dat[1], "unknown");

fd = fileopen(OUTFILE, "w");
filewrite(fd, "{");
filewrite(fd, Str(" \"provenance\": {\"tool\": \"PARI/gp\", \"version\": ",
  jvec(version()), ", \"script\": \"drafts/c13_selmer_export.gp\", ",
  "\"script_sha256_line\": ", jstr(sha), ", \"date\": ", jstr(dat),
  ", \"certify_mode\": ", CERTIFY_MODE,
  ", \"certified_h1\": ", CERTIFIED,
  ", \"flags\": {\"field\": \"EXACT\", \"class_units\": ",
  jstr(if(CERTIFIED, "CERTIFIED", "GRH-CONDITIONAL")),
  ", \"ambient_basis\": \"by-construction valuation triangularity; principality inherits class flag\"",
  ", \"norm_matrix\": \"EXACT\", \"beta_witnesses\": \"EXACT\"",
  ", \"pairing_rows\": \"THEORY-BRIDGE-B2a\"",
  ", \"selmer_dim_eq\": \"THEORY-BRIDGE-B2b\"",
  ", \"rank_le_selmer\": \"THEORY-BRIDGE-B3\"",
  ", \"ambient_exhaustiveness\": \"THEORY-BRIDGE-B1\"",
  ", \"sigma_pairing\": \"THEORY-BRIDGE-B2a/Stoll-S1a\"},",
  " \"normalisation\": \"odd-degree model X^2=f(y) f=1+4y+...+4y^25; S-unit ambient; D0 counted; torsion not subtracted\"",
  ", \"variant\": ", jstr(finalLabel),
  ", \"audit269\": ", jstr(audit269),
  ", \"types269\": ", jmat(types269),
  ", \"ambient_pairing269_nontrivial\": ", sym269_nonzero, "},"));
filewrite(fd, Str(" \"t\": 13, \"fakeDim\": ", kerDim,
  ", \"kerPsiDim\": ", if(CERTIFIED, "0", "null"),
  ", \"selmerDim\": ", if(CERTIFIED, Str(kerDim), "null"),
  ", \"rankBound\": ", kerDim,
  ", \"ambientDim\": ", amb, ", \"localRows\": ", amb,
  ", \"threshold\": 10, \"thresholdMet\": ",
  if(kerDim <= 10, "true", "false"),
  ", \"descentPrimes\": ", jvec(final[1]), ","));
filewrite(fd, Str(" \"splittingTypes\": ", jmat(final[2]), ","));
filewrite(fd, Str(" \"ambientGeneratorLabels\": ", jstrvec(final[4]), ","));
\\ ambient coeffs: 45 rows x 25 [num,den] string pairs, power basis
filewrite(fd, " \"ambientGeneratorCoeffs\": [");
for(i = 1, amb,
  cr = coeff_row(final[3][i]);
  filewrite(fd, Str(if(i > 1, ",", ""), "[",
    concat(vector(25, j, Str(if(j > 1, ",", ""), "[\"",
      cr[j][1], "\",\"", cr[j][2], "\"]"))), "]")));
filewrite(fd, "],");
filewrite(fd, Str(" \"kernelCert\": {\"localMatrix\": ",
  jmat(rows_to_lists(final[5], amb)),
  ", \"rowLabels\": ", jstrvec(final[6]),
  ", \"kernelBasis\": ",
  jmat(vector(amb, i, vector(kerDim, t, bittest(final[10][t], i - 1)))),
  ", \"basisLeftInv\": ", jmat(rows_to_lists(final[12], amb)),
  ", \"projComplement\": ", jmat(rows_to_lists(final[13], amb)), "},"));
filewrite(fd, Str(" \"d0\": ", jvec(mask_to_list(final[9], amb)),
  ", \"d0Column\": ", d0col,
  ", \"freeCols\": ", jvec(final[11]),
  ", \"leftKernelBasis\": ",
  jmat(vector(amb, i, vector(#final[14], t, bittest(final[14][t], i - 1)))),
  ", \"betaSpanDims\": ", jmat(final[8]), ","));
filewrite(fd, " \"localWitnesses\": [");
for(i = 1, #final[7],
  filewrite(fd, Str(if(i > 1, ",", ""), "{\"v\": ", final[7][i][1],
    ", \"y0\": ", final[7][i][2], ", \"squareCert\": ",
    jstr(final[7][i][3]), "}")));
filewrite(fd, Str("], \"stollSigma\": ", sigJson(sig), "}"));
fileclose(fd);
stage("export_written");
print("RESULT c13_selmer variant=", finalLabel, " ker_dim=", kerDim,
      " threshold_le_10=", kerDim <= 10, " certified_h1=", CERTIFIED,
      " audit269_kernel_fail=", kerFail269,
      " sigma_rank=", sig[3], "/27 cond1=", sig[17], " g0ok=", sig[14],
      " out=", OUTFILE, " exit=0");
};
main();
quit;
