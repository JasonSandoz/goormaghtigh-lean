# C7 fast exporter — complete GP code (idealstar coords + Gram)

Date: 2026-12-19. FOCUS H2 swarm 1/10, disjoint scope: this file
only. No Lean, no git, no heavy CAS. Light GP toy at t=3 run
2026-12-19 (§5) validating every construct below against direct
`nfhilbert`. Companion designs: `drafts/selmer_local_rows_fast.md`
(factorisation), `drafts/nfhilbert_speed.md` (call counts),
`drafts/idealstar_crosscheck_patch.md` (coord2). This file is the
paste-ready code for `drafts/c7_selmer_export.gp` (410 lines at
writing; anchors re-grepped, §1). Nothing committed.

## 0. What changes, what does not

Local rows and the sigma stage stop calling `nfhilbert` per
candidate. Per place `v ∈ {2,3,17,P}` the pairing factors through
`V_v = Π_{𝔭|v} K_𝔭^*/squares` (dims 15/6/6/8): coordinates once
per element, Gram matrix `G_v` once per place, rows/isotropy/span
by F₂ dot product. `nfhilbert` survives only in (a) Gram
calibration on basis representatives (~120 calls at v=2 upper
triangle, 3 per odd prime, block-diagonal assembly), (b) optional
spot-checks (3 row entries per place). Exported matrix, witnesses,
sigma bundle shape, JSON schema: unchanged, plus one additive
`"localRowsFast"` provenance block (§4). Legacy `pairing`/`rowfor`/
`sigStage` stay in the file behind `FAST=0` fallback; never mix
modes within a place.

Theory labelling unchanged: coord identification with
`K_𝔭^*/squares` and σ stays THEORY-BRIDGE-B2a/Stoll-S1a. This is a
speed change; Gram calibration anchors pairing values to PARI's
Hilbert symbol on representatives, extended by bilinearity — say
so in flags (§4).

## 1. Anchors in current `c7_selmer_export.gp`

| anchor | line | action |
|---|---|---|
| `pairing`/`rowfor` | 46–47 | keep (legacy + spot-check) |
| `sigStage` | 101 | keep (legacy fallback) |
| `sigJson` end / `main() = {` | ~180 | insert Block A before `main` |
| `nf = nfinit(g);` | 192 | insert Block B after |
| `stage("ambient basis");` | 250 | insert Block C after |
| local loop `targets = [6,2,2,3];` … `assert(#allrows == 13…)` | 288–310 | replace with Block D |
| `sig = sigStage(gens, 18, 7, …)` | 363 | replace with Block E |
| JSON chain `stollSigma` | 401 | insert Block F sibling |
| RESULT print | 406 | append tokens, Block F |

Re-grep before applying; lines drift. After applying:
definitions-load syntax check (strip `main();`/`quit;`, load,
expect clean), then serialized run, existing command, verifier
same slot.

## 2. Block A — helpers (insert before `main() = {`)

Globals used: `nf`, `g`, `gens`, `dec`, `Sfin` (all set in
`main` before use). No closures (GP closure-in-function was the
one untested construct in the crosscheck patch; avoided here).

```gp
\\ ---- Fast local rows: coords + Gram (c7_fast_exporter_code.md) ----
\\ FAST=1: coord/Gram path. FAST=0: legacy nfhilbert everywhere.
FAST = 1;
FAST_SPOT = 1;          \\ spot-check 3 row entries/place vs legacy
FASTCALLS = 0;          \\ nfhilbert calls in Gram + spot-checks
fastDim = vector(4);    \\ [15,6,6,8]
fastG = vector(4);      \\ Gram matrices, dim x dim over F2
fastCoordGens = vector(4); \\ dim x 18 coord matrices of gens
fastMs = vector(4);
bid2 = 0; pi2elt = 0; P2fast = 0;
oddPi = vector(4);      \\ oddPi[vi][k] uniformiser at dec[vi][k]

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
  vector(18, j,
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
  my(pi = nfbasistoalg(nf, pr.gen[2]), ns = 0, a);
  if(idealval(nf, pi, pr) != 1,
     error(Str("fast: pr.gen[2] not uniformiser, p=", pr.p)));
  for(a=2, 200,
    if(coordOdd(Mod(a,g), pr, pi) == [0,1], ns = Mod(a,g); break));
  if(ns == 0, for(a=1, 40,
    if(coordOdd(Mod(1+a*x,g), pr, pi) == [0,1],
       ns = Mod(1+a*x,g); break)));
  if(ns == 0, for(a=1, 40,
    if(coordOdd(Mod(1+a*x^2,g), pr, pi) == [0,1],
       ns = Mod(1+a*x^2,g); break)));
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
setupFastPlaces() = {
  my(t0, reps, blk, off);
  for(vi=1, 4,
    t0 = getwalltime();
    if(vi == 1,
      reps = concat([pi2elt],
        vector(#bid2.gen, i, nfbasistoalg(nf, bid2.gen[i])));
      if(#reps != 15, error("fast: v2 reps != 15"));
      fastDim[1] = 15;
      fastG[1] = gramFromReps(1, reps, dec[1]);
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
    fastCoordGens[vi] = matrix(fastDim[vi], 18, i, j,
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

fastJson() = { Str(
  "{\"mode\":", FAST,
  ",\"coordDims\":", jvec(fastDim),
  ",\"setupMs\":", jvec(fastMs),
  ",\"nfhilbertCalls\":", FASTCALLS,
  ",\"gram2\":", jmat(fastG[1]),
  ",\"gram3\":", jmat(fastG[2]),
  ",\"gram17\":", jmat(fastG[3]),
  ",\"gramP\":", jmat(fastG[4]),
  ",\"coordGens2\":", jmat(fastCoordGens[1]),
  ",\"coordGens3\":", jmat(fastCoordGens[2]),
  ",\"coordGens17\":", jmat(fastCoordGens[3]),
  ",\"coordGensP\":", jmat(fastCoordGens[4]),
  ",\"flags\":\"coords+Gram THEORY-BRIDGE-B2a; Gram calibrated ",
  "by nfhilbert on reps, extended by bilinearity; rows ",
  "verifier-recomputable from gram+coordGens+beta coords\"}"); };
```

Notes. (a) `gramFromReps` is used only at v=2 (single prime);
odd places assemble block-diagonally in `setupFastPlaces` because
`coordFast(vi,·)` needs `oddPi[vi]` complete before it can be
called — `oddPrimeSetup` therefore builds its 2×2 Gram from
`coordOdd` directly. (b) `sigStageFast` recomputes `coord2(gens[j])`
inside `pairAmb`; that is `fastCoordGens[1]` column `j` — kept
explicit so the function does not silently depend on setup order;
cost is 18 `ideallog`, negligible. (c) `jvec`/`jmat` are the
existing helpers (lines ~84–85), reused verbatim.

## 3. Blocks B–E — call sites in `main`

Block B, immediately after `nf = nfinit(g);` (line 192). Early
placement is load-bearing: `idealstar` structure cost at modulus
norm 2²⁷ is unmeasured and GP has no catchable internal timeout
(`alarm`+`iferr` trap, crosscheck patch §0.1); a hang here costs
seconds, a hang after the beta stage costs the run.

```gp
\\ ---- fast setup, part 1: idealstar structure early ----
if(FAST,
  my(t0fast = getwalltime());
  P2fast = idealprimedec(nf, 2)[1];
  pi2elt = Mod(x^7/2, g);
  if(idealval(nf, pi2elt, P2fast) != 1,
     error("fast: x^7/2 not uniformiser at P2"));
  bid2 = idealstar(nf, idealpow(nf, P2fast, 27), 2, 2);
  if(#bid2.cyc != 14 || sum(i=1, 14, bid2.cyc[i] % 2) != 0,
     error(Str("fast: bid2.cyc shape wrong: ", bid2.cyc)));
  print("fast idealstar structure_ms=", getwalltime()-t0fast,
        " cyc=", bid2.cyc);
);
```

Exponent 27 = 2e+1, e=13, written literally: `P2fast.e` inside an
arithmetic expression is a GP parse trap (toy-verified §5; use a
separate assignment if generalising). `pi2elt = x^7/2` is `gens[8]`
(a7) before `gens` exists; equality is by construction, and
`sigStageFast` still asserts `gens[8]` is a uniformiser.

Block C, immediately after `stage("ambient basis");` (line 250),
i.e. once `gens`/`dec`/`Sfin` exist, before D0/norm stages:

```gp
if(FAST, setupFastPlaces(); stage("fast places"));
```

Block D, replace the local loop (lines 288–310, from
`targets = [6,2,2,3];` through `assert(#allrows == 13, …);`).
Candidate generation, square filter, norm assert, witnesses,
span targets: unchanged. Rows/isotropy: dot products; beta
coords cached per accepted beta; spot-check on first accepted
beta per place.

```gp
targets = [6,2,2,3];
allrows = []; witnesses = []; spandims = vector(4);
for(vi=1,4,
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
        if(FAST_SPOT && !spotted,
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
  assert(#rows == targets[vi], "beta span short at a place: extend candidate search (N6)");
  spandims[vi] = #rows;
  allrows = concat(allrows, rows);
  witnesses = concat(witnesses, wits);
  stage(Str("local v=",p));
);
assert(#allrows == 13, "local rows != 13");
```

Isotropy is asserted only on span-increasing candidates, exactly
as legacy (stronger every-candidate assert is free now, but
changing assert scope in the same patch as the speed change
muddying failure attribution; do it as a follow-up if wanted).

Block E, replace line 363:

```gp
sig = if(FAST,
  sigStageFast(gens, 18, 7, dec[1][1], 8, matrix(18,1,i,j,d0[i]), d0, [1]),
  sigStage(gens, 18, 7, dec[1][1], 8, matrix(18,1,i,j,d0[i]), d0, [1]));
```

## 4. Block F — JSON + RESULT + flags

In the JSON chain after `",\"stollSigma\":", sigJson(sig),`
(line 401) insert:

```gp
  ",\"localRowsFast\":", if(FAST, fastJson(), "{\"mode\":0}"),
```

Append to the provenance `flags` string (line ~390):
`; localRowsFast coords+Gram THEORY-BRIDGE-B2a, Gram nfhilbert-calibrated on reps`.
Append to RESULT print (line 406), before `total_ms`:
`" fast=", FAST, " fast_calls=", FASTCALLS, " fast_ms=", fastMs,`.
Also fix the witness `squareCertificate` text while here: current
string claims "valuation 0 and unit 1 mod 8 / Legendre symbol 1",
false for fractional infinity-disk witnesses (v₂(f) = −24/−50).
Replace with `"even valuation and unit square class (issquareQp)"`.

Verifier (same patch, `c7_selmer_export_verifier.py`): if
`localRowsFast.mode == 1`, recompute each local row from exported
Gram + coordGens + beta coords — beta coords are **not** exported
above; either export them (add `"betaCoords"` per place to
`fastJson`, needs `betacoords` lifted to a global `fastBetaCoords[vi]`
in Block D) or accept verifier checking Gram symmetry/dims/call
count only and row correctness resting on GP spot-checks + matrix
gates (rank 17, d0 ∈ ker, minimal-S). Recommend exporting beta
coords: ~13×15 bits, makes the fast path fully auditable in
Python. Exact edit: in Block A add `fastBetaCoords = vector(4);`,
in Block D after `spandims[vi] = #rows;` add
`if(FAST, fastBetaCoords[vi] = matrix(fastDim[vi], #betacoords, i, j, betacoords[j][i]));`,
in `fastJson` add the four `betaCoords*` matrices. Verifier then
asserts `row_i = coordGens^T G betaCoord_i (mod 2)` for the 13
local rows in order. Mutation test: flip one Gram entry, caught.

## 5. Toy validation (t=3, light GP, 2026-12-19)

Field `g=x⁵+4(x⁴+…+1)`, Sage-env GP. Constructs tested exactly as
pasted above (same function bodies, t=3 dimensions):

- `idealstar(nf, P2^11, 2, 2)`: `cyc=[2,2,2,2,2,2]`, all even;
  `bid.gen` = 5 `t_COL` + 1 `t_INT`, `nfbasistoalg` works on both;
  reps `[pi2] + bid.gen` coord matrix rank 7 = 2t+1 (identity up
  to the pi2 row); Gram via `C^{-T}PC^{-1}` symmetric.
- Pairing by coords+Gram equals direct `nfhilbert` for all
  8×8 pairs of test elements
  `{-1, z, 2, 1+z, 3+2z, 1/z, -1-z, 5}` at v=2. **OK.**
- Odd places p=3,5,7,11,13,17, every prime above p (incl. f=5
  inert, f=4, ramified e=3): `pi = nfbasistoalg(nf, pr.gen[2])`
  has val 1 in all 12 cases; nonsquare search found `[0,1]`
  element in all cases; coord+Gram pairing equals direct
  `nfhilbert` on all 64 pairs per prime. **OK, ALL OK, EXIT:0,**
  wall time <1s total.
- Traps hit and fixed in the code above: (i) `2*P2.e+1` inside an
  expression is a GP syntax error — exponent literal/separate
  assignment only; (ii) `kronecker(norm(r),p)` type-errors,
  `lift(norm(r))` required; (iii) multi-line top-level statements
  parse-fail — everything brace-wrapped or inside `main`;
  (iv) small-polynomial uniformiser search fails at inert primes
  (p=5: no `a+bz+cz²`, |a|,|b|,|c|≤3) — `pr.gen[2]` route instead,
  asserted val 1 so a shape change fails loudly.

Block A extracted verbatim and definitions-load checked
2026-12-19: `DEFS_OK`, EXIT:0 (caught and fixed one multi-line
single-expression def, `fastJson`, now brace-wrapped).

Not toy-verified: deg-13 `idealstar` structure cost (Block B
early placement + external timeout is the gate; decision rule
from crosscheck patch §0.1: ≤60s enable C13, ≤300s C13 only,
>300s/failure `FAST=0` and log); Gram calibration call cost at
deg 13 (~120 calls v=2; if per-call ~1s, ~2min — inside timeout,
logged via `fastMs`/`FASTCALLS`); nonsquare search at primes
above P (f=5, integer search should hit since f odd; assert
fails loudly otherwise, widen search then, do not guess).

## 6. Acceptance for the C7 run

Pre-registered, all must hold: `fast idealstar structure_ms`
printed before bnfinit stage; per-place `fast place v=…` lines
with dims 15/6/6/8; spot-check OK ×4; beta spans 6/2/2/3;
M rank 17, ker dim 1, d0 ∈ ker; minimal-S rank 14;
`sigmaFast rankAug=15/15 cond1=1 g0ok=1`; RESULT PASS with
`fast=1`; verifier green incl. Gram/beta-coord row recomputation.
Any mismatch ⇒ rerun `FAST=0` for the production export, keep
fast output as diagnostic, log in STATUS same turn. Never ship a
matrix from a path that failed its spot-check.

Call budget, fast path total: Gram ~120 (v=2) + 33 (odd) +
spot ≤ 3×(1+3+3+4)=33 ⇒ **≤186 `nfhilbert` calls**, vs legacy
beta+sigma order 10³–10⁴ at deg 13. Everything else is
`ideallog`/`idealval`/`nfmodpr` per candidate.

## Friction footer

- Trouble: three design docs (crosscheck, local-rows-fast,
  nfhilbert-speed) each specified the mechanism but none carried
  paste-ready code, so the C7 reruns kept paying per-candidate
  `nfhilbert` (v3 timeout at span 2/6) while the fix sat in
  prose. Toy run also burned three iterations on GP traps
  (`P2.e` in-expression parse, `lift(norm(r))`, top-level
  multi-line) that a code-carrying spec would have caught once.
- Rule: speed/design patches for exporters ship complete
  paste-ready code blocks with anchors, validated on the t=3 toy
  against the legacy path (pairing equality on a test set, every
  place type incl. f>1 and inert), before the production run is
  queued. GP traps found in toy go in the code comments at the
  exact line, not only in the friction footer.
- Expected effect: C7 beta+sigma stages drop from timeout-scale
  to Gram-calibration-scale (~186 nfhilbert calls); C13/C19 port
  is copy-verbatim with dimension changes, gated on C7
  structure/Gram timings recorded in the log.
