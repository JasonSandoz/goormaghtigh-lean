\\ stoll_halving_hilbert.gp -- PARI batch helper for Stoll cond2 halving.
\\ Spec: drafts/cond2_halving_code_plan.md sections 2.3 and 4
\\ (pairing vectors via global-lift nfhilbert, implementation
\\ choice (a); calibration gates are driver-side, section 4).
\\
\\ Model pin: K = Q[z]/(g_{2t}), g_{2t} = z^(2t-1) + 4*(z^(2t-2)
\\ + ... + z + 1), genus g = t-1, curve W^2 = g_t(y) with
\\ W = 2x+1 (plan section 0). GP variable x is the mathematical
\\ z. Pairing is at the unique prime above 2, asserted totally
\\ ramified: idealprimedec(nf,2) has length 1, e = 2t-1, f = 1.
\\ Entry convention (plan section 2.3, sigma_export_patch.md
\\ section 2): vec[j] = (1 - <gamma_j, mu>_2)/2 in {0,1},
\\ gamma_j in exported testCoeffs order, length 2t+1.
\\
\\ INTERFACE (driver: stoll_halving.py pairing_vectors).
\\ This helper takes NO command-line arguments and reads NO
\\ files. The driver writes a batch input file of GP
\\ assignments and loads it BEFORE this file, e.g.
\\   timeout <s> gp -q <batch_input.gp> \
\\     drafts/stoll_halving_hilbert.gp > <log> 2>&1
\\ Batch input file defines exactly three globals:
\\   HALV_T = 7;
\\   HALV_TESTCOEFFS = [ [num/den, ...], ... ];
\\   HALV_MUS = [ [c0, c1, ...], ... ];
\\ - HALV_T: integer t >= 2.
\\ - HALV_TESTCOEFFS: the Selmer JSON stollSigma.testCoeffs,
\\   verbatim values, in order: exactly 2t+1 rows (gamma_j),
\\   each row exactly 2t-1 rational literals num/den copied
\\   from the JSON [num, den] string pairs (driver emits
\\   e.g. -1/1, 3/2; NOT quoted strings), coefficients
\\   low-to-high in the power basis 1, z, ..., z^(2t-2).
\\ - HALV_MUS: one row per mu, in batch order (output order
\\   is input order): each row exactly 2t-1 INTEGER
\\   coefficients, low-to-high in the power basis of z,
\\   the global representative lifted to Z (plan 2.2).
\\   HALV_MUS = [] is allowed (Newton-certificate-only run:
\\   START/NEWTON/RESULT still printed, no PAIRVEC lines).
\\ Every gamma row and mu row must be nonzero as a polynomial;
\\ shapes/types are asserted here and any violation is a
\\ RESULT ... FAIL line plus error(), never a silent default.
\\ Running this file without the input file first fails the
\\ same way (missing HALV_* globals).
\\
\\ OUTPUT GRAMMAR (stdout; driver parses these lines only):
\\   START stoll_halving_hilbert t=<t> nmu=<n> ntest=<2t+1> deg=<2t-1>
\\   NEWTON stoll_halving_hilbert t=<t> prime=2 nprimes=1 e=<2t-1> f=1
\\   PAIRVEC idx=<i> vec=[<b1>,...,<b_{2t+1}>]   (i 1-based, per mu)
\\   RESULT stoll_halving_hilbert t=<t> nmu=<n> ntest=<2t+1> e=<2t-1> f=1 nprimes=1 ok=1 elapsed_ms=<ms>
\\ On any asserted failure instead:
\\   RESULT stoll_halving_hilbert FAIL <msg>
\\ and error() aborts. Missing RESULT (uncaught GP error or
\\ syntax error; GP can exit 0 on the latter) = failure, per
\\ standing GP rules. Driver asserts: PAIRVEC count = nmu,
\\ idx in order 1..nmu, each vec length 2t+1 entries in
\\ {0,1}, NEWTON/RESULT e = 2t-1 (plan sections 2.3, 4.2).
\\ Driver-side calibration through this same path (plan
\\ 4.4/8.5, not asserted here, helper never sees sigmaD0):
\\ mu = 1 (row [1,0,...,0]) gives the zero vector;
\\ mu = -z (row [0,-1,0,...,0]) gives sigmaD0.
\\
\\ One heavy CAS job at a time (standing rule): this batch is
\\ the CAS slot; no concurrent Selmer/certify/Lean job.

default(parisize, 4000000000);
fail(msg) = { print("RESULT stoll_halving_hilbert FAIL ", msg); error(msg); };
assert(c, msg) = if(!c, fail(msg));
jvec(v) = if(#v==0,"[]",Str("[", concat(vector(#v,i,Str(if(i>1,",",""),v[i]))), "]"));
eltFromRow(row, g) = Mod(sum(i=1,#row,row[i]*x^(i-1)), g);
rowNonzero(row) = sum(i=1,#row,abs(numerator(row[i]))) > 0;
isRat(c) = type(c)=="t_INT" || type(c)=="t_FRAC";
hilbBit(nf, gamma, mu, P2) = { my(s=nfhilbert(nf,gamma,mu,P2)); if(s!=1 && s!=-1, fail(Str("nfhilbert symbol not +-1: ",s))); (1-s)/2; };
pairVec(nf, gammas, mu, P2) = vector(#gammas,j,hilbBit(nf,gammas[j],mu,P2));

main() = {
  my(t0=gettime(), t, mus, tests, deg, sigDim, g, nf, prs, P2,
     gammas, i, j, vec);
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
  gammas = vector(#tests,j,eltFromRow(tests[j],g));
  for(i=1,#mus,
    vec = pairVec(nf,gammas,eltFromRow(mus[i],g),P2);
    assert(#vec==sigDim,
      Str("pairing vector ",i," length ",#vec," != 2t+1=",sigDim));
    print("PAIRVEC idx=",i," vec=",jvec(vec)));
  print("RESULT stoll_halving_hilbert t=",t," nmu=",#mus,
        " ntest=",#tests," e=",P2.e," f=",P2.f,
        " nprimes=1 ok=1 elapsed_ms=",gettime()-t0);
};
main();
quit;

\\ Friction footer:
\\ - Slowed: no CAS run at all in this slot (heavy gp running),
\\   so this file is syntax-unexecuted by construction; shapes
\\   were pinned from sigCoeffJson in t10_selmer_fast.gp and
\\   the C7 export (testCoeffs 15 rows x 13 [num,den] pairs)
\\   instead of a toy run. First driver slot must definitions-
\\   load / toy-batch this (mu=1, mu=-z) before trusting it
\\   (plan section 7, GP helper failure routing).
\\ - Guessed: batch-input-file-loaded-first interface (driver
\\   stoll_halving.py does not exist yet, so the grammar above
\\   is the contract it must implement); testCoeffs emitted as
\\   num/den rational literals rather than quoted JSON string
\\   pairs, to avoid eval() parsing in GP; parisize 4GB copied
\\   from the selmer_fast convention, unmeasured for nfhilbert
\\   batches at deg 37.
\\ - Rule that would help: when driver and GP helper are built
\\   by parallel swarm agents, the brief pins the batch file
\\   grammar and START/PAIRVEC/RESULT tokens up front (as in
\\   the header above), so neither side reverse-engineers the
\\   other's interface from a plan paragraph.
