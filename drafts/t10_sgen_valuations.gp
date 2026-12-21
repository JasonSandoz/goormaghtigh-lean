\\ t10_sgen_valuations.gp -- t10 Slot V: valuation-parity matrix V.
\\ Spec: drafts/t10_slot_v_design.md sec.2.
\\ Writing this script is separate from running it; main agent
\\ runs it main-held foreground, serialised, per design sec.2
\\ wrapper (cap300, exact gp path, log
\\ drafts/pari_20261220_t10_sgen_valuations.log, never overwrite).
\\ nf-only: nfinit + idealprimedec + idealval only; no class-group
\\ or unit-group calls anywhere. Missing RESULT line = failure
\\ even on EXIT:0.
\\ Expected: rankV=29 kerVdim=10 permBlock=1 unitValsZero=1,
\\ i.e. ker V = span{a0..a9}, the computed units; this is the
\\ pre-registered GS-kill shape at t10 (design sec.1/sec.3:
\\ dyadic rank 10 caps s <= 1 against shave-needed 3), not a
\\ near-miss and not progress toward delta_class <= 5. Any
\\ deviation: ker V basis printed verbatim as bit strings
\\ before RESULT; stop and re-derive per design sec.3.
\\ Coefficients a0..a38 embedded below, transcribed verbatim from
\\ drafts/t10_selmer_fast_v3.json ambientGeneratorCoeffs (ascending
\\ powers of x, [num,den] pairs rendered as rationals, Python
\\ round-trip checked at writing time); export sha256 pinned
\\ in-script and re-checked at runtime via externstr.
\\ a0=-1, a1..a9 units (fuCount 9, GRH-conditional export claim,
\\ tested here only via valuations; computed clgpOrder=1 likewise
\\ provenance only, never certified), a10=x^10/2, a11..a38
\\ principal gens of rest primes. Field: t=10, deg 19, signature
\\ (1,9), thr 7, kerDim 2, kerDimUpper 2 (isoUsed=0), slack
\\ B=5, ambientDim 39, expected |S_K|=29 derived (1 above 2,
\\ 28 odd), asserted not assumed.
\\
\\ Friction footer:
\\ - Trouble: export JSON carries neither V nor dec order, GP has
\\   no JSON parser, expected kerVdim=10 is a pre-registered kill
\\   that reads like progress if quoted bare, transplanted
\\   t16/C13/C19 counts would test the wrong shape, bare gp cost
\\   an EXIT:127 at C13 Slot V, and single-backslash comments
\\   killed a C19 run.
\\ - Rule: embed coeffs verbatim with export sha256 asserted at
\\   runtime; all constants redone from t10 export/design;
\\   double-backslash comments only; dec order is whatever
\\   idealprimedec returns in S_fin order and is emitted in full;
\\   gp by exact path in the launch wrapper, echoed below.
\\ - Expected effect: RESULT scored against pre-registration;
\\   permBlock/unitValsZero discharge (or reroute) S-unit
\\   identification; kerVdim>10 is the only paying surprise and
\\   forces re-derivation before any delta_class quote.

default(parisize, 2000000000);
T0 = gettime(); TSTAGE = T0;
stage(name) = { my(t=gettime()); print("stage ", name, " ms=", t-TSTAGE, " total_ms=", t-T0); TSTAGE=t; };
heartbeat(msg) = print("heartbeat ", msg, " total_ms=", gettime()-T0);
fail(msg) = { print("stage FAIL ", msg); error(msg); };
assert(c, msg) = if(!c, fail(msg));

main() = {
print("START t10_sgen_valuations gp_version=", version());
heartbeat("V0_start");
sha = externstr("sha256sum drafts/t10_selmer_fast_v3.json 2>/dev/null | cut -c1-64");
assert(#sha >= 1, "cannot sha256 export (run from repo root)");
print("export_sha256_line=", sha[1]);
assert(sha[1] == "339fa5af1a06b6b8608247f92d487afccbc076dedcc5f070a57484aa078ccdaf", "export sha256 drift vs pinned");
dat = externstr("date -Is 2>/dev/null");
print("date=", if(#dat, dat[1], "unknown"));
print("command=timeout 300 ~/miniforge3/envs/sage/bin/gp -q drafts/t10_sgen_valuations.gp");

\\ ---- V0 provenance: nf only ----
g = x^19 + 4*sum(i=0,18,x^i);
nf = nfinit(g);
assert(poldegree(g) == 19, "deg != 19");
assert(nf.sign == [1,9], Str("signature != (1,9): ", nf.sign));
assert(nf.disc == -305001524786371789870011466344300544,
       Str("fieldDisc mismatch: ", nf.disc));
assert(nf.index == 512, Str("index != 512: ", nf.index));
assert(nf.index == 2^9, "index != 2^9");
print("V0 disc=", nf.disc, " index=", nf.index, " sign=", nf.sign);
stage("V0_provenance");

\\ ---- V1 dec: S_fin order, full list emitted (pins dec order) ----
heartbeat("V1_start");
Sfin = [2, 3, 3253, 346501, 17594986063, 58665747109];
dec = vector(#Sfin, i, idealprimedec(nf, Sfin[i]));
SK = [];
for(i=1, #Sfin,
  print("dec p=", Sfin[i], " count=", #dec[i],
        " types_e_f=", [[pr.e, pr.f] | pr <- dec[i]]);
  SK = concat(SK, dec[i]));
assert(#SK == 29, Str("|S_K| != 29: ", #SK));
assert(sum(i=1, #SK, SK[i].p == 2) == 1, "not exactly one prime above 2");
assert(sum(i=1, #SK, SK[i].p != 2) == 28, "not 28 odd S primes");
for(i=1, #SK,
  print("SK[", i, "] p=", SK[i].p, " e=", SK[i].e, " f=", SK[i].f,
        " norm=", idealnorm(nf, SK[i])));
stage("V1_dec");

\\ ---- embedded ambient generator coeffs a0..a38 (ascending) ----
coeffs = [
  [-1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [-1, -1, 0, 0, 0, 0, 0, 0, 0, 0, -3/2, -1/2, 0, 0, 0, 0, 0, 0, 0],
  [-3, -9, 2, -12, -12, -4, -17, -7, -2, -11, 1, -3, -21/2, -3, -12, -23/2, -11/2, -23/2, -7/2],
  [-71, -70, -4, -13, -73, -60, -2, -22, -76, -51, -1/2, -30, -157/2, -81/2, 3/2, -85/2, -153/2, -59/2, -3],
  [11, 0, 13, -2, 11, 3, 7, 4, 8, 4, 13/2, 5, 11/2, 9, 1, 17/2, 9/2, 8, 5/2],
  [5, 5, 13, 13, 18, 23, 21, 26, 22, 23, 39/2, 15, 14, 13/2, 7, 2, 0, 3/2, 1/2],
  [-17, 39, 6, 24, -30, 20, 5, 40, -16, 2, -7/2, 67/2, 12, 0, -9, 9, 59/2, 17/2, 0],
  [-25, -13, -32, -6, -21, -24, -4, -22, -15, -25, -9/2, -41, -5, -27, -10, -57/2, 5/2, -29, -11],
  [-35, 2, -12, -50, -1, 15, -37, -21, 5, -35, -55/2, 10, -41/2, -28, 17/2, -19, -44, 0, 4],
  [5, 8, 6, 0, -2, 5, 14, 16, 13, 12, 21/2, 1, -14, -24, -49/2, -39/2, -27/2, -15/2, -3/2],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1/2, 0, 0, 0, 0, 0, 0, 0, 0],
  [-1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [5, 3, 5, 3, 2, 8, -2, 12, -3, 5, 4, 7/2, 11/2, 9/2, -1/2, 7, 1, 7, 5/2],
  [1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [-3, -18, -4, -1, -14, -6, 4, -12, -9, 0, -23/2, -16, -5/2, -10, -31/2, -5/2, -4, -27/2, -4],
  [-1, 1, -1, 1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [-1, -1, 3, -2, -1, 0, 0, 0, 0, -3, 2, -1/2, -1/2, 0, -3/2, -1/2, 3/2, -1, -1/2],
  [3, 7, 13, 14, 14, 12, 10, 7, 6, 3, 7/2, 11/2, 21/2, 15, 35/2, 15, 19/2, 7/2, 1/2],
  [49, 176, 98, -30, 54, 170, 82, -7, 102, 180, 63, -11/2, 209/2, 291/2, 26, 5/2, 265/2, 153, 73/2],
  [1851, -5746, -8718, -5146, -2657, -2278, -2540, -5582, -8509, -4311, 1987, -3929/2, -22205/2, -17799/2, 3073/2, 1719, -8391, -10936, -2691],
  [1, -4, -4, -1, -3, 2, 1, -3, -1, -3, -1, 3/2, -5/2, -5/2, -2, -2, 5/2, 5/2, 1/2],
  [1, -7, -6, 0, -2, -7, -2, 0, -3, -7, -5, 2, -7/2, -6, -3/2, -3/2, -5, -6, -3/2],
  [11, 13, 6, -2, 2, 12, 12, 4, -1, 4, 27/2, 10, 1/2, -1/2, 6, 25/2, 19/2, -1, -1],
  [1735, 594, -946, 361, 1696, 248, -862, 686, 1571, -54, -1407/2, 1919/2, 1381, -587/2, -973/2, 2335/2, 1143, -931/2, -471/2],
  [-3, -8, -10, -8, -3, -1, 0, 3, 10, 15, 16, 29/2, 14, 31/2, 29/2, 19/2, 7/2, 1/2, 0],
  [39, 8, 25, 24, 5, 39, -2, 40, 6, 27, 19, 33/2, 51/2, 35/2, 20, 47/2, 21/2, 57/2, 9],
  [39, 102, 94, 35, -3, 41, 91, 87, 34, 15, 53, 84, 129/2, 49/2, 29, 149/2, 88, 95/2, 17/2],
  [11, -5, -7, -6, -20, -15, -15, -40, -27, -16, -33, -33/2, -16, -39/2, -1/2, 3/2, -9/2, 3/2, 1],
  [-943, -1394, -671, -20, -446, -1028, -949, -628, -403, -333, -1459/2, -1185, -1525/2, -23/2, -597/2, -2383/2, -1172, -653/2, -37/2],
  [21, 2, 0, 14, 3, 10, 23, -7, -6, 28, 8, -25/2, 23, 24, -35/2, 0, 28, 11/2, -1],
  [4773, -1089, -4983, 1228, 4217, -2213, -4297, 2233, 3422, -3091, -3411, 2972, 2464, -3687, -4803/2, 3420, 1423, -7979/2, -2697/2],
  [29481, 9518, -16869, 6721, 28564, 3172, -14601, 11705, 26245, -1354, -24675/2, 16607, 46253/2, -11775/2, -16103/2, 19881, 18657, -16433/2, -4023],
  [-108042437, 135296180, 208617256, -34559452, -78355646, 166127699, 176877672, -61908576, -43995552, 188680420, 140345474, -162332823/2, -8210401/2, 201638925, 197389181/2, -87331238, 74706841/2, 201280067, 59276714],
  [50249, 128862, 69831, 878, 67219, 125820, 53693, 5910, 82282, 118986, 79821/2, 14343, 189243/2, 109191, 29153, 50515/2, 103685, 194789/2, 43689/2],
  [1, 4, 7, 5, 3, 2, 2, 2, 2, 2, 7/2, 11/2, 15/2, 5, 5/2, 1/2, 3/2, 2, 1/2],
  [4368981, 10496107, 5454451, 137131, 5729607, 10187635, 4169359, 602716, 6920952, 9581136, 3087407, 2664701/2, 15761119/2, 8747346, 2260309, 4501025/2, 17135581/2, 15530045/2, 3435015/2],
  [449, 284, -131, 81, 458, 202, -135, 166, 445, 124, -225/2, 459/2, 847/2, 62, -147/2, 589/2, 749/2, 6, -28],
  [191792415, 2287097, 130091279, 92104416, 49936119, 129435544, 34254967, 137957145, 42588180, 119655371, 89906197, 97581721/2, 151580822, 42406941/2, 296587821/2, 126351483/2, 86840186, 123396993, 31886554]
];
assert(#coeffs == 39, "generator count != 39");
for(j=1, 39, assert(#coeffs[j] == 19, Str("gen ", j-1, " coeff len != 19")));
assert(coeffs[1] == concat([-1], vector(18)), "a0 != -1");
a10 = vector(19); a10[11] = 1/2;
assert(coeffs[11] == a10, "a10 != x^10/2");
gens = vector(39, j, Mod(sum(i=0,18, coeffs[j][i+1]*x^i), g));
for(j=1, 39, assert(gens[j] != 0, Str("gen ", j-1, " is zero")));

\\ ---- V2 valuation-parity matrix V (29 x 39) ----
\\ V[i,j] = v_{SK[i]}(a_{j-1}) mod 2, dec order x a0..a38.
heartbeat("V2_start");
Vraw = matrix(29, 39);
for(i=1, 29,
  for(j=1, 39, Vraw[i,j] = idealval(nf, gens[j], SK[i]));
  heartbeat(Str("V2_row_", i, "_of_29")));
V = matrix(29, 39, i, j, ((Vraw[i,j] % 2) + 2) % 2);
for(i=1, 29,
  print("Vrow ", i, " p=", SK[i].p, " bits=",
        strjoin(vector(39, j, Str(V[i,j])), "")));
rankV = matrank(Mod(V, 2));
kerVdim = 39 - rankV;
\\ unitValsZero: raw valuations of a0..a9 all exactly 0.
unitValsZero = (sum(i=1,29, sum(j=1,10, abs(Vraw[i,j]))) == 0);
\\ permBlock: a10..a38 block (29x29) is a permutation matrix.
permBlock = 1;
for(i=1, 29,
  if(sum(j=11,39, V[i,j]) != 1, permBlock = 0));
for(j=11, 39,
  if(sum(i=1,29, V[i,j]) != 1, permBlock = 0));
print("V2 rankV=", rankV, " kerVdim=", kerVdim,
      " permBlock=", permBlock, " unitValsZero=", unitValsZero);
if(kerVdim != 10 || rankV != 29 || !permBlock || !unitValsZero,
  print("DEVIATION from expected Slot V shape; ker V basis verbatim:");
  ker = matker(Mod(V, 2));
  print("kerV_basis_columns=", matsize(ker)[2]);
  for(k=1, matsize(ker)[2],
    print("kerV[", k, "] bits=",
          strjoin(vector(39, j, Str(lift(ker[j,k]))), ""))));
stage("V2_valuations");
print("RESULT t10_valuations rankV=", rankV, " kerVdim=", kerVdim,
      " permBlock=", permBlock, " unitValsZero=", unitValsZero,
      " decPinned=1");
};
main();
