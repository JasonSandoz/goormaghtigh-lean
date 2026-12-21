\\ t11_sgen_valuations.gp -- t11 Slot V: valuation-parity matrix V.
\\ Spec: Slot V queue (drafts/next_delta.md / then_delta.md),
\\ mirroring drafts/t15_sgen_valuations.gp (sha256
\\ 814e0a862aa9cab0175f26747e4d1d64d385711a1572d9f67d34932259a2b5c4).
\\ Writing this script is separate from running it; main agent
\\ runs it main-held / GHA heavy-slot, cap 300 frozen, log never
\\ overwritten (test ! -e guard; exact gp path pinned by launcher,
\\ echoed). nf-only: nfinit + idealprimedec + idealval only; no
\\ class-group calls anywhere. Missing RESULT line = failure even
\\ on EXIT:0.
\\ Expected: rankV=15 kerVdim=11 permBlock=1 unitValsZero=1,
\\ i.e. ker V = span{a0..a10} (S-unit identification + dec order
\\ pinned). This expected shape is NOT delta_class progress:
\\ s=0 identification pays nothing toward delta_class <= slack
\\ B=4; do not quote it as a green light. Any deviation: ker V
\\ basis printed verbatim as bit strings before RESULT; stop and
\\ re-derive.
\\ V3 dyadic rank (a0..a10 in K_{P2}^x/squares, P2 above 2, e=21,
\\ expected 11) is SPLIT in writing into its own capped slot: it
\\ is not measured here and is not in the RESULT line, so no
\\ dyadic-cap verdict may be quoted from this script alone. It is
\\ split, not dropped.
\\ Coefficients a0..a25 embedded below, transcribed verbatim from
\\ drafts/t11_selmer_fast_v3.json ambientGeneratorCoeffs (ascending
\\ powers of x, [num,den] pairs rendered as rationals, Python
\\ round-trip checked at writing time); export sha256 pinned
\\ in-script and re-checked at runtime via externstr.
\\ a0=-1, a1..a10 units (fuCount 10, GRH-conditional export claim,
\\ tested here only via valuations), a11=x^11/2, a12..a25 principal
\\ gens of rest primes. Field: t=11, deg 21, signature (1,10),
\\ thr 8, kerDim=kerDimUpper=4 (isoUsed=0), honest slack B=4
\\ (= export slack), ambientDim 26, expected |S_K|=15 derived
\\ (1 above 2, e=21, f=1; 14 odd; per-p counts 1,5,5,4 from
\\ drafts/pari_20261220_t11_selmer_v3.log dec lines), asserted
\\ not assumed.
\\
\\ Friction footer:
\\ - Trouble: export JSON carries neither V nor dec order, GP has
\\   no JSON parser, and the expected clean shape reads like
\\   delta_class progress when it is only S-unit identification;
\\   transplanted t15/t10 counts would test the wrong shape,
\\   single-backslash comments killed a C19 run, and e=21 makes
\\   V3 the silent-drop candidate.
\\ - Rule: embed coeffs verbatim with export sha256 asserted at
\\   runtime; all constants redone from t11 export/log;
\\   double-backslash comments only; dec order is whatever
\\   idealprimedec returns in S_fin order and is emitted in full;
\\   V3 split in writing above, never silently dropped.
\\ - Expected effect: RESULT scored against pre-registration;
\\   permBlock/unitValsZero discharge (or reroute) S-unit
\\   identification; kerVdim>11 is the only paying surprise;
\\   no delta_class/GRH/cond2 claim moves on this slot alone.

default(parisize, 2000000000);
T0 = gettime(); TSTAGE = T0;
stage(name) = { my(t=gettime()); print("stage ", name, " ms=", t-TSTAGE, " total_ms=", t-T0); TSTAGE=t; };
heartbeat(msg) = print("heartbeat ", msg, " total_ms=", gettime()-T0);
fail(msg) = { print("stage FAIL ", msg); error(msg); };
assert(c, msg) = if(!c, fail(msg));

main() = {
print("START t11_sgen_valuations gp_version=", version());
heartbeat("V0_start");
sha = externstr("sha256sum drafts/t11_selmer_fast_v3.json 2>/dev/null | cut -c1-64");
assert(#sha >= 1, "cannot sha256 export (run from repo root)");
print("export_sha256_line=", sha[1]);
assert(sha[1] == "dc21cc7ac8979ef301b30c9f324f7c2441ebd6c2517b4b7ba121d596dc66bc28", "export sha256 drift vs pinned");
dat = externstr("date -Is 2>/dev/null");
print("date=", if(#dat, dat[1], "unknown"));
print("command=timeout 300 gp -q drafts/t11_sgen_valuations.gp (exact gp path per launcher)");

\\ ---- V0 provenance: nf only ----
g = x^21 + 4*sum(i=0,20,x^i);
nf = nfinit(g);
assert(poldegree(g) == 21, "deg != 21");
assert(nf.sign == [1,10], Str("signature != (1,10): ", nf.sign));
assert(nf.disc == 26609386295324692476130814361404399681536,
       Str("fieldDisc mismatch: ", nf.disc));
assert(nf.index == 1024, Str("index != 1024: ", nf.index));
assert(nf.index == 2^10, "index != 2^10");
print("V0 disc=", nf.disc, " index=", nf.index, " sign=", nf.sign);
stage("V0_provenance");

\\ ---- V1 dec: S_fin order, full list emitted (pins dec order) ----
heartbeat("V1_start");
Sfin = [2, 3, 1933, 13128136722805800971319222468217];
expTypes = [ [[21,1]],
             [[1,1],[1,5],[1,5],[1,5],[1,5]],
             [[2,1],[1,1],[1,2],[1,4],[1,12]],
             [[1,1],[2,1],[1,5],[1,13]] ];
dec = vector(#Sfin, i, idealprimedec(nf, Sfin[i]));
SK = [];
for(i=1, #Sfin,
  types = [[pr.e, pr.f] | pr <- dec[i]];
  print("dec p=", Sfin[i], " count=", #dec[i], " types_e_f=", types);
  assert(types == expTypes[i],
    Str("dec types mismatch p=", Sfin[i], ": ", types));
  SK = concat(SK, dec[i]));
assert(#SK == 15, Str("|S_K| != 15: ", #SK));
assert(sum(i=1, #SK, SK[i].p == 2) == 1, "not exactly one prime above 2");
assert(sum(i=1, #SK, SK[i].p != 2) == 14, "not 14 odd S primes");
for(i=1, #SK,
  if(SK[i].p == 2,
    assert(SK[i].e == 21 && SK[i].f == 1,
      Str("prime above 2 not e=21 f=1: e=", SK[i].e, " f=", SK[i].f)));
  print("SK[", i, "] p=", SK[i].p, " e=", SK[i].e, " f=", SK[i].f,
        " norm=", idealnorm(nf, SK[i])));
stage("V1_dec");

\\ ---- embedded ambient generator coeffs a0..a25 (ascending) ----
coeffs = [
  [-1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3/2, 1/2, 0, 0, 0, 0, 0, 0, 0, 0],
  [1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [3, 4, 4, 1, 0, 0, 0, 3, 4, 4, 1, 0, 0, 0, 3, 4, 4, 1, 0, 0, 0],
  [-1, 6, 1, -1, -12, -5, -1, -2, 7, 1, -2, -19/2, -6, -5/2, -1/2, 6, 1/2, -1/2, -9, -15/2, -3/2],
  [-51, 24, 16, -47, 5, 23, -32, -5, 13, -16, -5, -1, -14, 15/2, -19/2, -21, 17, -3, -67/2, 17, 9],
  [459, 471, 26, -66, 350, 523, 137, -92, 236, 524, 253, -78, 133, 975/2, 349, -55/2, 46, 428, 841/2, 95/2, -16],
  [9, 20, 1, -27, -28, -20, -12, -1, -4, -6, 12, 21, 17/2, -19/2, -29, -65/2, -25/2, -3/2, -6, -5, -1],
  [203, 290, 153, 10, 121, 243, 166, 36, 115, 272, 210, 79/2, 33, 425/2, 485/2, 114, 109/2, 381/2, 461/2, 219/2, 35/2],
  [113, 227, 163, 74, 135, 195, 116, 44, 150, 256, 152, -23/2, 56, 517/2, 260, 109/2, -20, 303/2, 276, 169, 63/2],
  [-2631, -1915, 290, -905, -2412, -927, -168, -1551, -1508, -500, -1281, -1784, -1139/2, -763, -2159, -1236, 152, -2601/2, -4743/2, -549, 28],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1/2, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [-1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [133, -137, 208, -138, 139, -17, -7, 123, -113, 176, -106, 227/2, -7/2, -11/2, 107, -86, 143, -145/2, 86, 27/2, -10],
  [-17, -22, -22, -27, -22, -5, 0, -15, -23, -21, -26, -22, -5, -3/2, -14, -45/2, -45/2, -25, -23, -7, -1/2],
  [-3, -6, 4, -4, -5, -1, -3, -1, -3, -7, 1, -2, -11/2, -3/2, -9/2, 0, -1, -8, 2, -3, -3/2],
  [3, 3, 0, -1, -2, -3, -1, 2, 2, 1, 0, -3/2, -2, -1/2, 3/2, 2, 1/2, -3/2, -2, -2, -1/2],
  [-1955, -10615, -10239, -1677, -532, -8714, -11298, -3730, 147, -6587, -11580, -5870, 93/2, -4508, -11114, -7821, -762, -2734, -20019/2, -9362, -4239/2],
  [-39, -54, -16, -70, -32, -24, -55, -4, -38, -38, -11, -113/2, -26, -34, -60, -21, -51, -75/2, -13, -44, -14],
  [-21857225, -20278956, 1430602, 3738008, -17136826, -23105621, -3699292, 5598465, -11777016, -23977962, -9109063, 5493160, -6491853, -22936276, -28211589/2, 7169285/2, -3863647/2, -20255439, -18100536, 246976, 2784141/2],
  [-167, -198, -107, -56, 3, -97, -199, -121, -52, -13, -67, -365/2, -157, -69, -5/2, -36, -329/2, -359/2, -112, -67/2, -7/2],
  [-125441, -321472, -239119, -27034, -74581, -287026, -281429, -69609, -39387, -240718, -306227, -242231/2, -45247/2, -188518, -312237, -174174, -25464, -275077/2, -299860, -222323, -45943],
  [-209841, -297154, -103304, 12961, -152690, -299775, -159918, 5690, -98768, -282644, -210288, -38601/2, -54656, -498747/2, -248550, -115637/2, -49589/2, -205563, -270747, -208081/2, -11906],
  [219, 476, 842, 1327, 1004, 608, 211, -83, 448, 901, 1169, 1152, 929/2, 251/2, 89, 633/2, 953, 2193/2, 950, 681, 303/2],
  [-889609545, -550415724, -667653986, -971273327, -255123562, -1179576075, -25674216, -1545408078, 30312742, -1631197600, 189495213, -1584499037, 150264155, -3116978977/2, 218435133/2, -2645179689/2, -643338, -1168230584, -229544029, -926711028, -333080755],
  [1224010564991538999253, -6034103914983040564485, -9258835359349226261153, -2271460973470710670727, 1478993443870804927308, -4169747628765915175822, -9277975139385973111276, -4052383043164238919662, 1630348640439076149242, -2047636848634181134184, -8502875680369553909755, -11797455992971996762579/2, 635554066747841941208, -1662946072712988440539/2, -15252299789900558065215/2, -15018679661533648277209/2, -684901348814506376813, 712102899729249284045/2, -11620468053944505464549/2, -16047105707160153163155/2, -4056766435990207636509/2]
];
assert(#coeffs == 26, "generator count != 26");
for(j=1, 26, assert(#coeffs[j] == 21, Str("gen ", j-1, " coeff len != 21")));
assert(coeffs[1] == concat([-1], vector(20)), "a0 != -1");
a11 = vector(21); a11[12] = 1/2;
assert(coeffs[12] == a11, "a11 != x^11/2");
gens = vector(26, j, Mod(sum(i=0,20, coeffs[j][i+1]*x^i), g));
for(j=1, 26, assert(gens[j] != 0, Str("gen ", j-1, " is zero")));

\\ ---- V2 valuation-parity matrix V (15 x 26) ----
\\ V[i,j] = v_{SK[i]}(a_{j-1}) mod 2, dec order x a0..a25.
heartbeat("V2_start");
Vraw = matrix(15, 26);
for(i=1, 15,
  for(j=1, 26, Vraw[i,j] = idealval(nf, gens[j], SK[i]));
  heartbeat(Str("V2_row_", i, "_of_15")));
V = matrix(15, 26, i, j, ((Vraw[i,j] % 2) + 2) % 2);
for(i=1, 15,
  print("Vrow ", i, " p=", SK[i].p, " bits=",
        strjoin(vector(26, j, Str(V[i,j])), "")));
rankV = matrank(Mod(V, 2));
kerVdim = 26 - rankV;
\\ unitValsZero: raw valuations of a0..a10 all exactly 0.
unitValsZero = (sum(i=1,15, sum(j=1,11, abs(Vraw[i,j]))) == 0);
\\ permBlock: a11..a25 block (15x15) is a permutation matrix.
permBlock = 1;
for(i=1, 15,
  if(sum(j=12,26, V[i,j]) != 1, permBlock = 0));
for(j=12, 26,
  if(sum(i=1,15, V[i,j]) != 1, permBlock = 0));
print("V2 rankV=", rankV, " kerVdim=", kerVdim,
      " permBlock=", permBlock, " unitValsZero=", unitValsZero);
if(kerVdim != 11 || rankV != 15 || !permBlock || !unitValsZero,
  print("DEVIATION from expected Slot V shape; ker V basis verbatim:");
  ker = matker(Mod(V, 2));
  print("kerV_basis_columns=", matsize(ker)[2]);
  for(k=1, matsize(ker)[2],
    print("kerV[", k, "] bits=",
          strjoin(vector(26, j, Str(lift(ker[j,k]))), ""))));
stage("V2_valuations");
print("RESULT t11_valuations rankV=", rankV, " kerVdim=", kerVdim,
      " permBlock=", permBlock, " unitValsZero=", unitValsZero,
      " decPinned=1");
};
main();
