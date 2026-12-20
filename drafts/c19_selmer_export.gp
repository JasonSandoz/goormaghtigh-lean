\\ c19_selmer_export.gp -- Wall 1 C19 Selmer matrix computation + export.
\\ Design: drafts/wall1_c19_selmer_pipeline.md (targets, assertions,
\\ diagnosis pre-registered there). Conventions from C7 pipeline.
\\ Run (main agent, serialized, one heavy CAS job):
\\   timeout 3600 gp -q drafts/c19_selmer_export.gp \
\\     > drafts/pari_20261219_c19_selmer.log 2>&1
\\ Provenance: PARI/gp 2.15.4. Field EXACT (nfinit); class/units/
\\ ambient principality GRH-CONDITIONAL (bnfinit, NO bnfcertify);
\\ norm/beta witnesses EXACT; pairing rows THEORY-BRIDGE-B2a;
\\ selmer_dim_eq B2b+GRH; rank B3. Normalisation: odd-degree model
\\ X^2=f(y), S-unit ambient, S_fin=[2,3,433,467,22259,393611657377,
\\ P51], D0 counted, torsion not subtracted.
\\ Expected: M 52x52 rank 46 ker dim 6, d0 in ker, threshold <=16.
\\ Sigma: stollSigma block per drafts/sigma_export_patch.md sec.2/3
\\ (sigmaPairingMatrix at P2, rank gate 39 augmented, cond1).
\\ Parse: body wrapped in main(); inner defs hoisted to top level
\\ (nested def swallows rest of body in GP); multi-line top-level
\\ statements do not parse in gp -q file.
default(parisize, 4000000000);
default(realprecision, 38);

fail(msg) = { print("FAIL ", msg); print("RESULT c19_selmer exit=1"); quit; };
stage(name, t0) = print("STAGE ", name, " ms=", gettime() - t0);
assert(cond, msg) = if(!cond, fail(msg));

rows2mat(rows) = matrix(#rows, #rows[1], i, j, rows[i][j]);
\\ ---------- F2 linear algebra (matrices as GP Mat of 0/1) ----------
f2rank(A) = {
  my(M = A % 2, r = 0, nr = matsize(M)[1], nc = matsize(M)[2]);
  for(c = 1, nc,
    my(piv = 0);
    for(i = r + 1, nr, if(M[i,c], piv = i; break));
    if(piv,
      r++;
      if(piv != r, my(tmp = M[r,]); M[r,] = M[piv,]; M[piv,] = tmp);
      for(i = 1, nr, if(i != r && M[i,c], M[i,] = (M[i,] + M[r,]) % 2));
    );
  );
  r;
};
\\ kernel basis as columns of a matrix (nc x k), RREF based
f2ker(A) = {
  my(M = A % 2, nr = matsize(M)[1], nc = matsize(M)[2],
     pivcol = vector(nr), isfree = vector(nc, i, 1), r = 0);
  for(c = 1, nc,
    my(piv = 0);
    for(i = r + 1, nr, if(M[i,c], piv = i; break));
    if(piv,
      r++; pivcol[r] = c; isfree[c] = 0;
      if(piv != r, my(tmp = M[r,]); M[r,] = M[piv,]; M[piv,] = tmp);
      for(i = 1, nr, if(i != r && M[i,c], M[i,] = (M[i,] + M[r,]) % 2));
    );
  );
  my(free = [c | c <- [1..nc], isfree[c]], K = matrix(nc, #free));
  for(j = 1, #free,
    K[free[j], j] = 1;
    for(i = 1, r, K[pivcol[i], j] = M[i, free[j]]);
  );
  K;
};
\\ solve X*A = B over F2 (A square-ish); returns X or 0 if unsolvable
f2solve_left(A, B) = {
  \\ transpose: A~ * X~ = B~
  my(At = mattranspose(A) % 2, Bt = mattranspose(B) % 2,
     nr = matsize(At)[1], nc = matsize(At)[2], nb = matsize(Bt)[2],
     M = concat(At, Bt), pivcol = vector(nr), r = 0);
  for(c = 1, nc,
    my(piv = 0);
    for(i = r + 1, nr, if(M[i,c], piv = i; break));
    if(piv,
      r++; pivcol[r] = c;
      if(piv != r, my(tmp = M[r,]); M[r,] = M[piv,]; M[piv,] = tmp);
      for(i = 1, nr, if(i != r && M[i,c], M[i,] = (M[i,] + M[r,]) % 2));
    );
  );
  for(i = r + 1, nr,
    for(j = 1, nb, if(M[i, nc + j], return(0)));
  );
  my(Xt = matrix(nc, nb));
  for(i = 1, r, for(j = 1, nb, Xt[pivcol[i], j] = M[i, nc + j]));
  mattranspose(Xt);
};

\\\ ---- Stoll sigma pairing at P2 (drafts/sigma_export_patch.md) ----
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
sigJvec(v) = {Str("[", concat(vector(#v, i,
  Str(if(i>1,",",""), v[i]))), "]") };
sigJmat(Mm) = {Str("[", concat(vector(matsize(Mm)[1], i,
  Str(if(i>1,",",""), sigJvec(vector(matsize(Mm)[2], j, Mm[i,j]))))), "]") };
sigJstrvec(v) = {Str("[", concat(vector(#v, i,
  Str(if(i>1,",",""), "\"", v[i], "\""))), "]") };
sigBool(b) = {if(b, "true", "false") };
sigCoeffJson(elt) = {
  local(p, deg);
  p = lift(elt); deg = poldegree(g);
  Str("[", concat(vector(deg, i,
    Str(if(i>1,",",""), "[\"", numerator(polcoeff(p,i-1)),
        "\",\"", denominator(polcoeff(p,i-1)), "\"]"))), "]");
};
sigJson(sig) = {Str(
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
  ",\"flags\":\"pairing THEORY-BRIDGE-B2a/Stoll-S1a; cond1 finite F2, verifier-recomputed; fake-Selmer robust (stoll sec.3)\"}") };

\\ ---------- hoisted helpers (were inner defs; see header) ----------
fval(y0) = 1 + 4*sum(i = 1, 37, y0^i);
pairrow(beta, primes) = {
  my(row = vector(52));
  for(j = 1, 52,
    my(sym = 1);
    for(k = 1, #primes, sym *= nfhilbert(nf, gens[j], beta, primes[k]));
    row[j] = (1 - sym) / 2;
  );
  row;
};
coeffs(a) = {
  my(p = lift(a), v = Vec(p));
  \\ Vec gives highest-first; emit power basis 1,z,...,z^36
  my(c = vector(37));
  for(i = 1, #v, c[#v - i + 1] = v[i]);
  c;
};
ratpair(r) = Str("[\"", numerator(r), "\",\"", denominator(r), "\"]");
rowjson(row) = {Str("[", concat([Str(row[j], if(j < #row, ",", ""))
                                 | j <- [1..#row]]), "]") };
matjson(A) = {Str("[", concat([Str(rowjson(A[i,]),
                                 if(i < matsize(A)[1], ",", ""))
                               | i <- [1..matsize(A)[1]]]), "]") };

\\ ---------- main body (wrapped: parse discipline) ----------
main() = {
\\ ---------- field / class data (GRH-conditional) ----------
t0 = gettime();
g = x^37 + 4*sum(i = 0, 36, x^i);
nf = nfinit(g);
print("disc=", nf.disc, " index=", nf.index, " sign=", nf.sign);
assert(nf.index == 262144, "index != 2^18");
assert(nf.sign == [1, 18], "sign != [1,18]");
stage("nfinit", t0);

t0 = gettime();
bnf = bnfinit(g);   \\ ~113s observed; GRH-conditional, no certify
print("clgp=", bnf.clgp, " fu=", #bnf.fu, " reg=", bnf.reg);
assert(bnf.clgp[1] == 1, "clgp nontrivial (GRH data) - escalate");
assert(#bnf.fu == 18, "fu count != 18");
stage("bnfinit GRH-CONDITIONAL", t0);

P51 = 362510470041896853815854444840444253302767198698173;
Sfin = [2, 3, 433, 467, 22259, 393611657377, P51];
targets = [18, 2, 6, 4, 5, 5, 4];       \\ local rows per v, sec.5
expected_types = [
  [[37,1]],
  [[1,1],[1,18],[1,18]],
  [[2,1],[1,1],[1,2],[1,2],[1,3],[1,8],[1,19]],
  [[2,1],[1,3],[1,4],[1,11],[1,17]],
  [[2,1],[1,1],[1,1],[1,2],[1,3],[1,28]],
  [[2,1],[1,1],[1,2],[1,2],[1,13],[1,17]],
  [[2,1],[1,1],[1,2],[1,4],[1,28]]
];
SKbyP = vector(7); SK = [];
for(i = 1, 7,
  SKbyP[i] = idealprimedec(nf, Sfin[i]);
  my(types = vecsort([[pr.e, pr.f] | pr <- SKbyP[i]]));
  print("p=", Sfin[i], " types=", types);
  assert(types == vecsort(expected_types[i]),
         Str("splitting type mismatch p=", Sfin[i]));
  SK = concat(SK, SKbyP[i]);
);
assert(#SK == 33, "|S_K| != 33");

\\ ---------- ambient basis a0..a52 (GP 1-based gens[1..52]) ----------
t0 = gettime();
th19 = Mod(x, g);
gens = vector(52);
gens[1] = Mod(-1, g);
for(i = 1, 18, gens[1 + i] = Mod(bnf.fu[i], g));
\\ pinned: a19 = z^19/2 generates P2; a20 = -1-z generates f=1 prime/3
gens[20] = th19^19 / 2;
gens[21] = -1 - th19;
\\ identify pinned primes, fill rest by bnfisprincipal in SK order
pinned = vector(33);   \\ SK index -> gens index, 0 = unfilled
for(k = 1, 33,
  if(idealval(nf, gens[20], SK[k]) == 1 && SK[k].p == 2, pinned[k] = 20);
  if(idealval(nf, gens[21], SK[k]) == 1 && SK[k].p == 3 && SK[k].f == 1,
     pinned[k] = 21);
);
assert(sum(k = 1, 33, pinned[k] > 0) == 2, "pinned prime match failed");
nextgen = 22;
for(k = 1, 33,
  if(!pinned[k],
    my(res = bnfisprincipal(bnf, SK[k]));
    print("bnfisprincipal p=", SK[k].p, " e=", res[1]);
    assert(res[1] == 0 || res[1] == [0],
           "e != 0: contradicts GRH h_K=1 or SK mismatch - escalate");
    my(alpha = res[2]);
    if(type(alpha) == "t_VEC", alpha = nfbasistoalg(nf, alpha));
    gens[nextgen] = Mod(alpha, g);
    pinned[k] = nextgen; nextgen++;
    \\ checkpoint generator as produced (P51 cost)
    write("drafts/c19_gens_checkpoint.txt",
          Str(nextgen - 1, " ", lift(gens[nextgen - 1])));
  );
);
assert(nextgen == 53, "ambient generator count != 52");
\\ each S-generator: exactly one S-prime valuation 1, rest 0
for(k = 1, 33,
  my(vals = [idealval(nf, gens[pinned[k]], SK[j]) | j <- [1..33]]);
  assert(vals[k] == 1 && sum(j = 1, 33, abs(vals[j])) == 1,
         Str("generator valuation not triangular, SK index ", k));
);
stage("ambient basis GRH-CONDITIONAL", t0);

\\ ---------- D0 coordinates ----------
t0 = gettime();
uD0 = -4 / th19^37;              \\ = -z/a19^2 = 1/(1+...+z^36)
exps = bnfisunit(bnf, uD0);
print("bnfisunit(uD0)=", exps);
\\ shape: [unit exps (18), torsion exp] -- verify length, else stop
assert(#exps == 19, "bnfisunit shape unexpected - toy-test first");
d0 = vector(52);
d0[1] = exps[19] % 2;
for(i = 1, 18, d0[1 + i] = exps[i] % 2);
\\ S-generator coordinates are 0 by construction
print("d0=", d0);
assert(sum(i = 1, 52, d0[i]) > 0, "d0 = 0: decomposition bug, stop");
stage("D0", t0);

\\ ---------- norm matrix 8x52 ----------
normrows = matrix(8, 52);
for(j = 1, 52,
  my(N = norm(gens[j]));
  normrows[1, j] = (N < 0);
  for(i = 1, 7, normrows[1 + i, j] = valuation(N, Sfin[i]) % 2);
);
print("norm rank=", f2rank(normrows), " expect 8");
assert(f2rank(normrows) == 8, "norm rank != 8");

\\ ---------- local pairing rows via beta search ----------
\\ f(y0) for curve X^2 = f(y), f = 1 + 4y + ... + 4y^37
localrows = []; witnesses = [];
for(vi = 1, 7,
  my(v = Sfin[vi], target = targets[vi], rows = [], betas = [],
     tstart = gettime());
  \\ candidate y0 stream: v=2 even integers, then a/2^k; odd v
  \\ integers with legendre(f(y0),v)=1, avoiding double root
  \\ y0 = -38/111 mod v at bad v.
  my(cands = []);
  if(v == 2,
    cands = [2*k | k <- [0..400]];
    for(k = 1, 4, forstep(a = 1, 200, 2,
        cands = concat(cands, [a/2^k]))),
    my(bad = if(v == 3, -1, (-38 * Mod(111, v)^-1).lift));
    for(y0 = 0, 20000,
      if(#cands >= 400, break);
      if(y0 % v == bad, next);
      my(fy = fval(y0));
      if(fy % v != 0 && kronecker(fy, v) == 1, cands = concat(cands, [y0]));
    );
  );
  for(ci = 1, #cands,
    if(#rows >= target, break);
    my(y0 = cands[ci], beta = y0 - 1/th19);
    if(v == 2,
      \\ Q2-square test: valuation even, unit part 1 mod 8
      my(fy = fval(y0), vv = valuation(fy, 2));
      if(vv % 2 || (fy / 2^vv) % 8 != 1, next);
    );
    my(row = pairrow(beta, SKbyP[vi]));
    \\ accept only if it increases row span
    my(trial = if(#rows, matconcat([rows2mat(rows); rows2mat([row])]), rows2mat([row])));
    if(f2rank(trial) > #rows,
      rows = concat(rows, [row]); betas = concat(betas, [beta]);
      witnesses = concat(witnesses, [[v, numerator(y0), denominator(y0)]]);
      print("v=", v, " beta y0=", y0, " span=", #rows, "/", target);
    );
  );
  print("v=", v, " span=", #rows, " target=", target,
        " ms=", gettime() - tstart);
  assert(#rows == target,
         Str("beta span short at v=", v, " - diagnosis sec.8, stop"));
  \\ isotropy: pairing among betas identically 1
  for(a = 1, #betas, for(b = 1, #betas,
    my(sym = 1);
    for(k = 1, #SKbyP[vi],
        sym *= nfhilbert(nf, betas[a], betas[b], SKbyP[vi][k]));
    assert(sym == 1, Str("isotropy fails v=", v, " - stop, diagnose"));
  ));
  localrows = concat(localrows, rows);
);
assert(#localrows == 44, "local rows != 44");

\\ ---------- stacked matrix, kernel, acceptance ----------
M = matconcat([normrows; rows2mat(localrows)]);
assert(matsize(M) == [52, 52], "M not 52x52");
rk = f2rank(M); K = f2ker(M); kdim = matsize(K)[2];
print("M rank=", rk, " ker dim=", kdim, " expect 46/6, threshold <=16");
\\ d0 in ker (sanity, unconditional on brief)
assert(rows2mat([d0]) * mattranspose(M) % 2 == matrix(1, 52, i, j, 0),
       "d0 not in ker M: pipeline bug, stop");
assert(kdim >= 1 && kdim <= 16,
       "ker dim outside 1..16 - diagnosis sec.8, do not export");
if(kdim != 6, print("NOTE ker dim != 6: brief fake not confirmed, ",
                    "export computed dim, do not round"));
leftK = f2ker(mattranspose(M));
print("left ker dim=", matsize(leftK)[2], " expect 6");

\\ kernel basis with d0 pinned first column: extend d0 by K columns
KB = mattranspose(rows2mat([d0]));
for(j = 1, kdim,
  if(f2rank(concat(KB, K[, j])) > matsize(KB)[2],
     KB = concat(KB, K[, j]));
);
assert(matsize(KB)[2] == kdim, "kernel basis extension failed");
\\ basisLeftInv: unit rows at pivot coordinates of KB (RREF pivots)
\\ solve L*KB = I over F2 via f2solve_left(KB~, I) transposed trick:
L = f2solve_left(mattranspose(KB), matid(kdim));
assert(L != 0, "left inverse solve failed");
L = mattranspose(L);
assert((L * KB) % 2 == matid(kdim), "L*KB != I");
\\ projComplement: X*M = I + KB*L (over F2, + = -)
PC = f2solve_left(M, (matid(52) + KB * L) % 2);
assert(PC != 0, "projComplement solve failed - M/KB inconsistent");
assert((M * KB) % 2 == matrix(52, kdim), "M*KB != 0");
assert((KB * L + PC * M) % 2 == matid(52), "projection identity fails");
\\ Stoll sigma pairing at P2 (sigma_export_patch.md sec.3, C19)
t0 = gettime();
d0coords19 = vector(kdim, i, sum(j = 1, 52, L[i,j]*d0[j]) % 2);
sig = sigStage(gens, 52, 19, SKbyP[1][1], 20, KB, d0, d0coords19);
stage("sigma pairing", t0);

\\ ---------- minimal-S cross-check (drop 3) ----------
\\ columns: drop gens of primes above 3; rows: norm_3 + loc3 rows
dropcols = [pinned[k] | k <- [1..33], SK[k].p == 3];
keepcols = [j | j <- [1..52], !setsearch(Set(dropcols), j)];
keeprows = concat(concat(concat([1,2], [4..8]), [9..26]), [29..52]);
Mmin = matrix(#keeprows, #keepcols,
              i, j, M[keeprows[i], keepcols[j]]);
print("minimal-S size=", matsize(Mmin), " rank=", f2rank(Mmin),
      " ker=", matsize(f2ker(Mmin))[2], " expect 49/43/6");
assert(matsize(f2ker(Mmin))[2] == kdim,
       "minimal-S kernel dim disagrees - 3-adic rows/gens wrong");

\\ ---------- export JSON ----------
labels = concat(["norm_sign","norm_2","norm_3","norm_433","norm_467",
                 "norm_22259","norm_393611657377","norm_P51"],
  concat([[Str("loc", Sfin[vi], "_", i) | i <- [1..targets[vi]]]
          | vi <- [1..7]]));
out = "drafts/c19_selmer_export.json";
write(out, "{");
write(out, " \"provenance\": {\"tool\": \"PARI/gp 2.15.4\",",
      " \"script\": \"drafts/c19_selmer_export.gp\",",
      " \"field\": \"EXACT\", \"classUnits\": \"GRH-CONDITIONAL\",",
      " \"norm\": \"EXACT\", \"betaWitnesses\": \"EXACT\",",
      " \"pairingRows\": \"THEORY-BRIDGE-B2a\",",
      " \"selmerDimEq\": \"THEORY-BRIDGE-B2b+GRH\",",
      " \"rank\": \"THEORY-BRIDGE-B3\",",
      " \"sigmaPairing\": \"THEORY-BRIDGE-B2a/Stoll-S1a\"},");
write(out, " \"normalisation\": \"odd-degree model, S-unit ambient, ",
      "S_fin=[2,3,433,467,22259,393611657377,P51], D0 counted, ",
      "torsion not subtracted\",");
write(out, " \"t\": 19, \"fakeDim\": ", kdim, ", \"kerPsiDim\": 0,",
      " \"selmerDim\": ", kdim, ", \"ambientDim\": 52, \"localRows\": 52,");
write(out, " \"descentPrimes\": [2,3,433,467,22259,393611657377,\"",
      P51, "\"],");
write(out, " \"ambientGeneratorCoeffs\": [");
for(j = 1, 52,
  my(c = coeffs(gens[j]));
  write(out, "  [", concat([Str(ratpair(c[i]), if(i < 37, ",", ""))
                             | i <- [1..37]]), "]",
        if(j < 52, ",", ""));
);
write(out, " ],");
write(out, " \"rowLabels\": [", concat([Str("\"", labels[i], "\"",
      if(i < #labels, ",", "")) | i <- [1..#labels]]), "],");
write(out, " \"localMatrix\": ", matjson(M), ",");
write(out, " \"kernelBasis\": ", matjson(KB), ",");
write(out, " \"basisLeftInv\": ", matjson(L), ",");
write(out, " \"projComplement\": ", matjson(PC), ",");
write(out, " \"d0\": ", rowjson(d0), ",");
write(out, " \"leftKernel\": ", matjson(leftK), ",");
write(out, " \"stollSigma\": ", sigJson(sig), ",");
write(out, " \"witnesses\": [", concat([Str("[\"", witnesses[i][1],
      "\",\"", witnesses[i][2], "\",\"", witnesses[i][3], "\"]",
      if(i < #witnesses, ",", "")) | i <- [1..#witnesses]]), "]");
write(out, "}");
print("export written ", out);
print("RESULT c19_selmer exit=0 rank=", rk, " ker=", kdim,
      " fakeDim=", kdim, " GRH-CONDITIONAL",
      " sigma_rank=", sig[3], "/39 cond1=", sig[17],
      " g0ok=", sig[14]);
quit;
};
main();
\\ Friction footer: Mat(vec) is not a matrix constructor in GP
\\ (caught by light F2-helper test, rank/ker/solve verified on
\\ 3x3 toy); rows2mat helper added. bnfisunit shape, nfhilbert
\\ convention, beta span at v=2 (target 18) remain unverified
\\ until main-agent serialized run; assertions fail loudly.
\\ Rule: GP scripts ship with light helper toy-test extracted.
\\ Sigma+parse pass: canonical sigStage block inserted verbatim
\\ from sigma_export_patch.md sec.2; call/JSON/RESULT per sec.3
\\ C19. Body wrapped in main(), fval/pairrow/coeffs/json helpers
\\ hoisted (nested GP def absorbs following sequence, toy-verified
\\ light gp). Syntax-check = load definitions only (strip main();).
\\ Rule: GP exporters ship definitions-load syntax check; pairing
\\ designs state row/column spanning certificate.
