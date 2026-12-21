\\ stoll_halving_hilbert_fast.gp -- PARI batch helper for Stoll
\\ cond2 halving, fast pairing path. Drop-in replacement for
\\ drafts/stoll_halving_hilbert.gp: SAME batch-input interface
\\ and SAME output grammar (line tokens still read
\\ "stoll_halving_hilbert", so the existing driver parser in
\\ drafts/stoll_halving.py consumes this file unchanged via
\\ --gp-helper). Only the pairing engine changes.
\\
\\ WHY: calibration 2026-12-19 (drafts/pari_20261219_halving_
\\ gp_calib_c13.log): original helper at C13 (t=13, deg 25)
\\ printed PAIRVEC idx=1 (mu=1) then hit EXIT:124 at the
\\ 600 s cap on mu=-z, i.e. per-gamma nfhilbert(nf,gamma,mu,P2)
\\ at the totally ramified prime above 2 is the blocker
\\ (27 calls per mu, first nontrivial mu unfinished in 600 s).
\\ At t=4 the same path took 24 ms total (calib_t4 log), so
\\ this is a deg-25 nfhilbert blowup, not an interface bug.
\\ This file makes ZERO nfhilbert calls. It transplants the
\\ coord/Gram machinery already measured at C13 in
\\ drafts/c13_selmer_fast.gp (coord2, gram2NormImage,
\\ normGens2; design drafts/c13_v2_gram_fast.md): there the
\\ v=2 Gram setup at deg 25 took setup_ms=31202 with
\\ nfhilbert_calls=0 (pari_20261219_c13_selmer_fast3.log).
\\
\\ METHOD (one-time precompute + bilinear extension):
\\   V = K_P^*/(K_P^*)^2, P = unique prime above 2,
\\   K = Q[z]/(g_{2t}), g_{2t} = z^(2t-1) + 4*(z^(2t-2)+...+1),
\\   e = deg = 2t-1, pi = z^t/2 (asserted idealval(pi,P)=1).
\\   B(a,b) in F2 is the additive Hilbert pairing,
\\   (a,b)_P = (-1)^B(a,b); output bit j is B(gamma_j,mu).
\\ 1. coord2: V -> F2^(deg+2), a |-> (v_P(a) mod 2,
\\    ideallog(unit part) mod 2) against
\\    bid2 = idealstar(nf, P^(2e+1), 2, 2) (flag 2, cycmod 2:
\\    (O_K/P^(2e+1))^*/squares; asserted #cyc = deg+1, all
\\    cyc even, so reduction mod 2 is a homomorphism).
\\ 2. Sparse basis B_j of V (asserted via coord rank):
\\    [pi, 5] ++ [1+pi^i : i odd, 1<=i<=2e-1], deg+2 elts.
\\    Cb = coord matrix of the basis (columns), invertible/F2.
\\ 3. Gram GB[a,j] = B(B_a,B_j) by the norm-image annihilator
\\    (step 3 of CORRECTNESS below), no nfhilbert.
\\ 4. Gcoord = Cb^{-T} GB Cb^{-1} over F2, and the gamma
\\    functionals W = (coord gamma_j)^T Gcoord are precomputed
\\    ONCE (one coord2 per gamma). Per mu: ONE coord2(mu)
\\    (one ideallog) plus W * coord2(mu) over F2, replacing
\\    2t+1 nfhilbert calls per mu.
\\ If HALV_MUS = [] the precompute is skipped entirely
\\ (Newton-certificate-only run, as in the original helper:
\\ START/NEWTON/RESULT only, no PAIRVEC lines).
\\
\\ CORRECTNESS ARGUMENT:
\\ (i) ker(coord2) = squares. coord2 is a homomorphism
\\     (valuation parity; ideallog mod 2, cyc all even).
\\     A square maps to 0. Conversely if coord2(a)=0 then
\\     v_P(a) is even, a = pi^v u with pi^v a square and u a
\\     P-unit; ideallog(u) even says u is a square in
\\     (O_{K_P}/P^(2e+1))^*/squares (that is what idealstar
\\     with cycmod=2 computes), so u = s^2 (1+y), v_P(y)>=2e+1.
\\     1+y with v_P(y) > 2e = 2 v_P(2) is a square in K_P
\\     (Hensel on X^2-(1+y) at X=1: v(f(1)) > 2 v(f'(1))).
\\     Hence a is a square in K_P^*. So coord2 factors
\\     through V and is injective there.
\\ (ii) Basis/Gram transport. Cb invertible over F2 is
\\     asserted (matrank). For any a, alpha = Cb^{-1} coord2(a)
\\     satisfies coord2(prod_j B_j^alpha_j) = Cb alpha =
\\     coord2(a), so by (i) a = prod B_j^alpha_j mod squares.
\\     Bilinearity of B on V then gives, with beta likewise,
\\     B(a,b) = alpha^T GB beta
\\            = coord2(a)^T Gcoord coord2(b),
\\     provided GB[a,j] = B(B_a,B_j). No dimension formula
\\     for V is needed beyond the asserted shapes.
\\ (iii) GB entries via norm-image annihilator. Fix basis
\\     element b (nonsquare: coord2(b) != 0 since Cb is
\\     invertible). a |-> B(a,b) is the unique nonzero
\\     character of V whose kernel is the norm group
\\     N_{L_b/K_P}(L_b^*)/squares, L_b = K_P(sqrt b), of
\\     index exactly 2 (local class field theory / norm
\\     residue symbol). normGens2(j) lists explicit elements
\\     of K that ARE norms from L_b (formulas in
\\     c13_v2_gram_fast.md sec.2, summarised at normGens2
\\     below). Their coord2 images therefore lie in the norm
\\     group; the asserted rank = dim-1 (codimension 1)
\\     forces them to span it exactly -- no claim that the
\\     listed generators span V_{L_b} is needed. Hence
\\     chi_b := generator of ker(C^T), C = coord matrix of
\\     the norm gens (asserted ker dim 1), is exactly
\\     a |-> B(a,b) in coord2 coordinates, and
\\     GB[a,j] = chi_{B_j}(coord2(B_a)) = B(B_a,B_j).
\\     Residual trust, stated plainly: that each listed
\\     normGens2 element really is a norm is a formula-level
\\     proof obligation (c13_v2_gram_fast.md sec.2); the
\\     runtime gates (rank dim-1 per b, GB symmetric, GB
\\     rank dim, diagonal B(a,a)=B(a,-1) on the basis,
\\     coord2(1)=0) are checks that catch transcription
\\     errors, not a substitute for that containment proof.
\\     Driver-side calibration (mu=1 -> zero vector, mu=-z ->
\\     sigmaD0, plan 4.4/8.5) remains the end-to-end gate
\\     and is unchanged: it goes through this same path.
\\ (iv) Sign/entry convention unchanged: bit = (1-(gamma,mu))/2
\\     = B(gamma,mu), gamma in testCoeffs order, length 2t+1.
\\
\\ INTERFACE (identical to stoll_halving_hilbert.gp).
\\ No command-line arguments, reads no files. The driver
\\ writes a batch input file of GP assignments and loads it
\\ BEFORE this file, e.g.
\\   timeout <s> gp -q <batch_input.gp> \
\\     drafts/stoll_halving_hilbert_fast.gp > <log> 2>&1
\\ Batch input defines exactly three globals:
\\   HALV_T = 7;
\\   HALV_TESTCOEFFS = [ [num/den, ...], ... ];
\\   HALV_MUS = [ [c0, c1, ...], ... ];
\\ - HALV_T: integer t >= 2.
\\ - HALV_TESTCOEFFS: Selmer JSON stollSigma.testCoeffs
\\   verbatim, exactly 2t+1 rows (gamma_j), each exactly
\\   2t-1 rational literals num/den (not quoted strings),
\\   coefficients low-to-high in 1, z, ..., z^(2t-2).
\\ - HALV_MUS: one row per mu, batch order = output order,
\\   each exactly 2t-1 INTEGER coefficients low-to-high.
\\   HALV_MUS = [] allowed (Newton-only, precompute skipped).
\\ Every gamma/mu row nonzero; shape/type violations are a
\\ RESULT ... FAIL line plus error(), never a silent default.
\\ Running without the input file first fails the same way.
\\
\\ OUTPUT GRAMMAR (stdout; identical to the original helper,
\\ no extra lines -- Gram diagnostics are asserted, not
\\ printed, so existing parsers see exactly this grammar):
\\   START stoll_halving_hilbert t=<t> nmu=<n> ntest=<2t+1> deg=<2t-1>
\\   NEWTON stoll_halving_hilbert t=<t> prime=2 nprimes=1 e=<2t-1> f=1
\\   PAIRVEC idx=<i> vec=[<b1>,...,<b_{2t+1}>]   (i 1-based, per mu)
\\   RESULT stoll_halving_hilbert t=<t> nmu=<n> ntest=<2t+1> e=<2t-1> f=1 nprimes=1 ok=1 elapsed_ms=<ms>
\\ On any asserted failure instead:
\\   RESULT stoll_halving_hilbert FAIL <msg>
\\ and error() aborts. Missing RESULT = failure (GP can exit
\\ 0 on syntax error), per standing GP rules.
\\
\\ COST SHAPE: one-time idealstar + O(dim * 2e) coord2 calls
\\ for the Gram (dim=deg+2; ~1400 ideallog at C13, measured
\\ ~31 s there inside c13_selmer_fast.gp) + 2t+1 gamma coords;
\\ per mu one ideallog + (2t+1)*dim F2 multiply-adds. Budget
\\ the batch timeout for the precompute, not per mu. One
\\ heavy CAS job at a time (standing rule): this batch is
\\ the CAS slot; no concurrent Selmer/certify/Lean job.

default(parisize, 4000000000);
fail(msg) = { print("RESULT stoll_halving_hilbert FAIL ", msg); error(msg); };
assert(c, msg) = if(!c, fail(msg));
jvec(v) = if(#v==0,"[]",Str("[", concat(vector(#v,i,Str(if(i>1,",",""),v[i]))), "]"));
eltFromRow(row, g) = Mod(sum(i=1,#row,row[i]*x^(i-1)), g);
rowNonzero(row) = sum(i=1,#row,abs(numerator(row[i]))) > 0;
isRat(c) = type(c)=="t_INT" || type(c)=="t_FRAC";
f2mat(M) = matrix(matsize(M)[1], matsize(M)[2], i, j, M[i,j] % 2);

\\ Globals set by main() before any coord2/Gram call:
\\ nf, g, P2fast (prime above 2), pi2elt (uniformiser z^t/2),
\\ bid2 (idealstar structure), halDim (= deg+2).
nf = 0; g = 0; P2fast = 0; pi2elt = 0; bid2 = 0; halDim = 0;

\\ coord2(a): V -> F2^halDim, valuation parity + ideallog%2.
coord2(a) = {
  my(v = idealval(nf, a, P2fast), u = Mod(a, g) / pi2elt^v, c);
  assert(idealval(nf, u, P2fast) == 0, "coord2: unit part not a unit");
  c = concat([v % 2], Vec(ideallog(nf, u, bid2) % 2));
  assert(#c == halDim, Str("coord2: length ", #c, " != dim=", halDim));
  c;
};

\\ Explicit norm generators for L_b = K(sqrt b), b = basis[idx]
\\ (c13_v2_gram_fast.md sec.2; e = deg, pi = pi2elt):
\\ idx=1, b=pi: N(sqrt pi)=-pi, N(5)=25,
\\   N(1+(sqrt pi)^i)=1-pi^i, i odd <4e.
\\ idx=2, b=5 (unramified, u=(1+sqrt5)/2 in L): norms of
\\   sqrt5, pi, 1+4sqrt5, 1+4u, u, 1+c pi^i (i odd <2e;
\\   c = sqrt5, u, u^2) giving the list below.
\\ idx>=3, b=1+pi^j, j=2(idx-2)-1 odd: pi_L=(sqrt b-1)/
\\   pi^((j-1)/2) uniformiser of L, N(pi_L)=-pi, N(5)=25,
\\   N(1+pi_L^k)=1+T_k-pi^k, k odd <4e, T_k=Tr(pi_L^k) by
\\   T_1=-2/pi^((j-1)/2), T_2=T_1^2+2pi,
\\   T_k=T_1 T_{k-1}+pi T_{k-2}.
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

\\ One-time Gram precompute. Returns Gcoord (halDim x halDim
\\ over F2) with B(a,b) = coord2(a)^T Gcoord coord2(b) % 2.
gramCoord(e) = {
  my(dim = e+2, pi = pi2elt, basis, Cb, GB, Ci, Gc, aMinus1);
  assert(dim == halDim, "gram: dim != halDim");
  basis = concat([pi, Mod(5,g)], vector(e, i, 1+pi^(2*i-1)));
  assert(#basis == dim, "gram: basis length != dim");
  Cb = matrix(dim, dim, i, j, coord2(basis[j])[i]);
  assert(matrank(Mod(Cb,2)) == dim,
    "gram: sparse basis does not span V (coord rank < dim)");
  GB = matrix(dim, dim);
  for(idx=1, dim,
    my(ng = normGens2(idx, e, pi), C, ker, chi);
    C = matrix(dim, #ng, i, j, coord2(ng[j])[i]);
    assert(matrank(Mod(C,2)) == dim-1,
      Str("gram: norm image rank != dim-1, basis idx=", idx,
          " rank=", matrank(Mod(C,2))));
    ker = matker(Mod(C~,2));
    assert(matsize(ker)[2] == 1,
      Str("gram: annihilator ker dim != 1, basis idx=", idx));
    chi = vector(dim, i, lift(ker[i,1]));
    for(a=1, dim,
      GB[a,idx] = sum(i=1, dim, chi[i]*Cb[i,a]) % 2);
  );
  assert(GB == GB~, "gram: GB not symmetric");
  assert(matrank(Mod(GB,2)) == dim, "gram: GB rank != dim");
  Ci = lift(Mod(Cb,2)^-1);
  \\ Diagonal gate B(a,a) = B(a,-1) on basis elements:
  \\ alpha(-1) = Ci*coord2(-1); RHS vector is GB*alpha(-1).
  aMinus1 = vector(dim, i,
    sum(k=1, dim, Ci[i,k]*coord2(Mod(-1,g))[k]) % 2);
  for(a=1, dim,
    assert(GB[a,a] == sum(k=1, dim, GB[a,k]*aMinus1[k]) % 2,
      Str("gram: diagonal B(a,a)!=B(a,-1), basis idx=", a)));
  Gc = matrix(dim, dim, i, j,
    sum(a=1, dim, sum(b=1, dim, Ci[a,i]*GB[a,b]*Ci[b,j])) % 2);
  assert(Gc == Gc~, "gram: Gcoord not symmetric");
  assert(matrank(Mod(Gc,2)) == dim, "gram: Gcoord rank != dim");
  Gc;
};

main() = {
  my(t0=getwalltime(), t, mus, tests, deg, sigDim, prs, P2,
     Gc, CG, W, cmu, i, j, k, vec);
  t = iferr(HALV_T, E, -1);
  mus = iferr(HALV_MUS, E, -1);
  tests = iferr(HALV_TESTCOEFFS, E, -1);
  assert(type(t)=="t_INT" && t>=2,
    "HALV_T missing or not an integer >=2 (load batch input file before this helper)");
  assert(type(mus)=="t_VEC",
    "HALV_MUS missing or not a vector of mu coefficient rows");
  assert(type(tests)=="t_VEC",
    "HALV_TESTCOEFFS missing or not a vector of testCoeffs rows");
  deg = 2*t - 1;
  sigDim = 2*t + 1;
  halDim = deg + 2;
  assert(sigDim == halDim, "internal: 2t+1 != deg+2");
  assert(#tests==sigDim,
    Str("testCoeffs row count ",#tests," != 2t+1=",sigDim));
  for(j=1,#tests,
    assert(type(tests[j])=="t_VEC" && #tests[j]==deg,
      Str("testCoeffs row ",j," length != 2t-1=",deg));
    for(i=1,deg,
      assert(isRat(tests[j][i]),
        Str("testCoeffs row ",j," coeff ",i," not an integer/rational literal (emit num/den, not strings)")));
    assert(rowNonzero(tests[j]),
      Str("testCoeffs row ",j," is the zero polynomial")));
  for(i=1,#mus,
    assert(type(mus[i])=="t_VEC" && #mus[i]==deg,
      Str("mu row ",i," length != 2t-1=",deg));
    for(j=1,deg,
      assert(type(mus[i][j])=="t_INT",
        Str("mu row ",i," coeff ",j," not an integer")));
    assert(rowNonzero(mus[i]),
      Str("mu row ",i," is the zero polynomial")));
  print("START stoll_halving_hilbert t=",t," nmu=",#mus,
        " ntest=",#tests," deg=",deg);
  g = x^deg + 4*sum(i=0,deg-1,x^i);
  nf = nfinit(g);
  prs = idealprimedec(nf, 2);
  assert(#prs==1,
    Str("primes above 2: count ",#prs," != 1 (not totally ramified)"));
  P2 = prs[1];
  assert(P2.p==2 && P2.e==deg && P2.f==1,
    Str("prime above 2: p=",P2.p," e=",P2.e," f=",P2.f,
        " != p=2 e=2t-1=",deg," f=1"));
  print("NEWTON stoll_halving_hilbert t=",t,
        " prime=2 nprimes=1 e=",P2.e," f=",P2.f);
  if(#mus > 0,
    \\ One-time local precompute (skipped for Newton-only runs).
    P2fast = P2;
    pi2elt = Mod(x^t/2, g);
    assert(idealval(nf, pi2elt, P2fast) == 1,
      "pi=z^t/2 is not a uniformiser at P2");
    bid2 = idealstar(nf, idealpow(nf, P2fast, 2*deg+1), 2, 2);
    assert(#bid2.cyc == deg+1,
      Str("idealstar cyc length ", #bid2.cyc, " != deg+1=", deg+1));
    for(i=1, #bid2.cyc,
      assert(bid2.cyc[i] % 2 == 0,
        Str("idealstar cyc[", i, "]=", bid2.cyc[i],
            " odd: ideallog mod 2 not a homomorphism")));
    assert(coord2(Mod(1,g)) == vector(halDim),
      "coord2(1) != 0");
    Gc = gramCoord(deg);
    \\ Gamma coords once; W[j,] = coord2(gamma_j)^T Gc, so
    \\ vec_j(mu) = sum_k W[j,k] coord2(mu)[k] mod 2.
    CG = matrix(halDim, #tests, i, j,
      coord2(eltFromRow(tests[j], g))[i]);
    W = matrix(#tests, halDim, j, k,
      sum(i=1, halDim, CG[i,j]*Gc[i,k]) % 2);
    for(i=1,#mus,
      cmu = coord2(eltFromRow(mus[i], g));
      vec = vector(sigDim, j,
        sum(k=1, halDim, W[j,k]*cmu[k]) % 2);
      assert(#vec==sigDim,
        Str("pairing vector ",i," length ",#vec," != 2t+1=",sigDim));
      print("PAIRVEC idx=",i," vec=",jvec(vec)));
  );
  print("RESULT stoll_halving_hilbert t=",t," nmu=",#mus,
        " ntest=",#tests," e=",P2.e," f=",P2.f,
        " nprimes=1 ok=1 elapsed_ms=",getwalltime()-t0);
};
main();
quit;

\\ Friction footer:
\\ - Slowed: gp is not on PATH in this shell (found at
\\   ~/miniforge3/envs/sage/bin/gp); the original helper's
\\   header assumes bare `gp`. Also the norm-image Gram
\\   machinery existed only inside the monolithic
\\   c13_selmer_fast.gp with C13-hardcoded constants
\\   (pi=x^13/2, P2^51, cyc length 26) -- generalising to
\\   pi=x^t/2, P2^(2deg+1), cyc length deg+1 had to be
\\   re-derived from c13_v2_gram_fast.md, not copied.
\\ - Bug found by the t<=4 cross-checks: the original
\   helper's gettime() elapsed can print NEGATIVE
\   (elapsed_ms=-24 observed, both helpers), which the
\   driver RESULT regex elapsed_ms=(\d+) rejects; this
\   file uses getwalltime() instead (grammar unchanged).
\ - Guessed: nothing about the interface (copied verbatim);
\\   the one judgement call is skipping the Gram precompute
\\   when HALV_MUS=[] to preserve the original Newton-only
\\   semantics/cost -- a Newton-only RESULT ok=1 therefore
\\   does NOT certify the Gram. C13 wall time of this file
\\   is extrapolated from the selmer_fast v=2 setup_ms=
\\   31202 measurement, not measured here (heavy CAS slot
\\   discipline: only t<=4 light runs in this scope).
\\ - Rule that would help: when a swarm brief says "rewrite
\\   helper X fast", pin in the brief (a) whether output
\\   tokens keep the old name for parser compatibility and
\\   (b) the gp binary path, so neither is reverse-engineered
\\   from driver code / filesystem search mid-slot.
