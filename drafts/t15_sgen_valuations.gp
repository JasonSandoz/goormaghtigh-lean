\\ t15_sgen_valuations.gp -- t15 Slot V: valuation-parity matrix V.
\\ Spec: drafts/t15_slot_v_design.md sec.2 (V0-V2), mirroring
\\ drafts/t16_sgen_valuations.gp. Writing this script is separate
\\ from running it; main agent runs it main-held foreground,
\\ serialised, one heavy CAS at a time, cap 300, log
\\ drafts/pari_20261220_t15_sgen_valuations.log (never overwrite;
\\ test ! -e guard; exact gp path pinned by launcher, echoed).
\\ nf-only: nfinit + idealprimedec + idealval only; no class-group
\\ calls anywhere. Missing RESULT line = failure even on EXIT:0.
\\ Expected: rankV=23 kerVdim=15 permBlock=1 unitValsZero=1,
\\ i.e. ker V = span{a0..a14} (S-unit identification + dec order
\\ pinned). Per design sec.3 this expected shape is NOT delta_class
\\ progress: with dyadic injection it kills the (0,2) route
\\ (s <= 1 cap); do not quote it as a green light. Any deviation:
\\ ker V basis printed verbatim as bit strings before RESULT;
\\ stop and re-derive per design sec.3.
\\ V3 dyadic rank (a0..a14 in K_{P2}^x/squares, P2 above 2, e=29,
\\ expected 15) is SPLIT in writing into its own capped slot, per
\\ design sec.2 V3 fallback: it is not measured here and is not in
\\ the RESULT line, so no s<=1 cap verdict may be quoted from this
\\ script alone. It is split, not dropped.
\\ Coefficients a0..a37 embedded below, transcribed verbatim from
\\ drafts/t15_selmer_fast_v3.json ambientGeneratorCoeffs (ascending
\\ powers of x, [num,den] pairs rendered as rationals, Python
\\ round-trip checked at writing time); export sha256 pinned
\\ in-script and re-checked at runtime via externstr.
\\ a0=-1, a1..a14 units (fuCount 14, GRH-conditional export claim,
\\ tested here only via valuations), a15=x^15/2, a16..a37 principal
\\ gens of rest primes. Field: t=15, deg 29, signature (1,14),
\\ thr 12, kerDim=kerDimUpper=5 (isoUsed=0), honest slack B=7
\\ (= export slack), ambientDim 38, expected |S_K|=23 derived
\\ (1 above 2, e=29, f=1; 22 odd; per-p counts 1,4,4,5,5,4),
\\ asserted not assumed.
\\
\\ Friction footer:
\\ - Trouble: export JSON carries neither V nor dec order, GP has
\\   no JSON parser, and the expected clean shape reads like
\\   delta_class progress when it is (with dyadic injection) a kill
\\   for the only paying (0,2) combo; transplanted t16/C13/C19
\\   counts would test the wrong shape, single-backslash comments
\\   killed a C19 run, and e=29 makes V3 the silent-drop candidate.
\\ - Rule: embed coeffs verbatim with export sha256 asserted at
\\   runtime; all constants redone from t15 export/design;
\\   double-backslash comments only; dec order is whatever
\\   idealprimedec returns in S_fin order and is emitted in full;
\\   V3 split in writing above, never silently dropped.
\\ - Expected effect: RESULT scored against pre-registration;
\\   permBlock/unitValsZero discharge (or reroute) S-unit
\\   identification; kerVdim>15 is the only paying surprise;
\\   no delta_class/GRH/cond2 claim moves on this slot alone.

default(parisize, 2000000000);
T0 = gettime(); TSTAGE = T0;
stage(name) = { my(t=gettime()); print("stage ", name, " ms=", t-TSTAGE, " total_ms=", t-T0); TSTAGE=t; };
heartbeat(msg) = print("heartbeat ", msg, " total_ms=", gettime()-T0);
fail(msg) = { print("stage FAIL ", msg); error(msg); };
assert(c, msg) = if(!c, fail(msg));

main() = {
print("START t15_sgen_valuations gp_version=", version());
heartbeat("V0_start");
sha = externstr("sha256sum drafts/t15_selmer_fast_v3.json 2>/dev/null | cut -c1-64");
assert(#sha >= 1, "cannot sha256 export (run from repo root)");
print("export_sha256_line=", sha[1]);
assert(sha[1] == "ab73496125d116a0eee7b9d2da5c62e952fbc0bd84cc0cb8538ac112fcbbd2c3", "export sha256 drift vs pinned");
dat = externstr("date -Is 2>/dev/null");
print("date=", if(#dat, dat[1], "unknown"));
print("command=timeout 300 gp -q drafts/t15_sgen_valuations.gp (exact gp path per launcher)");

\\ ---- V0 provenance: nf only ----
g = x^29 + 4*sum(i=0,28,x^i);
nf = nfinit(g);
assert(poldegree(g) == 29, "deg != 29");
assert(nf.sign == [1,14], Str("signature != (1,14): ", nf.sign));
assert(nf.disc == 1151874665166850397284804676934979125587060634946942361665536,
       Str("fieldDisc mismatch: ", nf.disc));
assert(nf.index == 49152, Str("index != 49152: ", nf.index));
assert(nf.index == 2^14*3, "index != 2^14*3");
print("V0 disc=", nf.disc, " index=", nf.index, " sign=", nf.sign);
stage("V0_provenance");

\\ ---- V1 dec: S_fin order, full list emitted (pins dec order) ----
heartbeat("V1_start");
Sfin = [2, 3, 3559559, 338336653, 43188611737, 3606249139079];
expTypes = [ [[29,1]],
             [[2,1],[3,1],[3,4],[3,4]],
             [[2,1],[1,9],[1,9],[1,9]],
             [[1,1],[2,1],[1,1],[1,2],[1,23]],
             [[2,1],[1,2],[1,4],[1,4],[1,17]],
             [[2,1],[1,2],[1,7],[1,18]] ];
dec = vector(#Sfin, i, idealprimedec(nf, Sfin[i]));
SK = [];
for(i=1, #Sfin,
  types = [[pr.e, pr.f] | pr <- dec[i]];
  print("dec p=", Sfin[i], " count=", #dec[i], " types_e_f=", types);
  assert(types == expTypes[i],
    Str("dec types mismatch p=", Sfin[i], ": ", types));
  SK = concat(SK, dec[i]));
assert(#SK == 23, Str("|S_K| != 23: ", #SK));
assert(sum(i=1, #SK, SK[i].p == 2) == 1, "not exactly one prime above 2");
assert(sum(i=1, #SK, SK[i].p != 2) == 22, "not 22 odd S primes");
for(i=1, #SK,
  if(SK[i].p == 2,
    assert(SK[i].e == 29 && SK[i].f == 1,
      Str("prime above 2 not e=29 f=1: e=", SK[i].e, " f=", SK[i].f)));
  print("SK[", i, "] p=", SK[i].p, " e=", SK[i].e, " f=", SK[i].f,
        " norm=", idealnorm(nf, SK[i])));
stage("V1_dec");

\\ ---- embedded ambient generator coeffs a0..a37 (ascending) ----
coeffs = [
  [-1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [-1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -3/2, -1/2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [-3, -1, 3, 4, 1, -3, -4, -1, 3, 4, 1, -3, -4, -1, 3, 4, 1, -3, -4, -1, 3, 4, 1, -3, -4, -1, 3, 4, 1],
  [-1, 0, 0, 0, 0, -3, -4, -4, -4, -4, -7, -8, -8, -8, -8, -8, -8, -8, -8, -8, -5, -4, -4, -4, -4, -1, 0, 0, 0],
  [11, -1, 13, 20, -1, 10, 1, 14, 17, 1, 8, 3, 15, 14, 3, 6, 5, 16, 11, 5, 4, 7, 17, 8, 7, 2, 9, 18, 5],
  [-49/3, 7/3, 4, -19/3, -32/3, 3, 2/3, -20/3, -6, 8/3, -5/3, -5, -10/3, 16/3, -8, -5/6, 5/6, 2, -31/3, 23/6, 3/2, -23/6, -43/6, 3, 8/3, -26/3, -11/2, 19/6, 4/3],
  [-39, 2, -20, -21, -12, -18, -21, -22, 4, -45, 14, -32, -20, -5, -31, -7, -23, -7/2, -69/2, 3/2, -27, -21, -2, -59/2, -10, -15, -20, -43/2, -11/2],
  [41/3, 97/3, 40, 182/3, 82/3, 34, 2/3, -68/3, -39, -160/3, -173/3, -65, -97/3, -83/3, 2, 62/3, 269/6, 81/2, 277/6, 127/3, 9, -5/6, -95/3, -43, -187/3, -319/6, -107/2, -239/6, -26/3],
  [479/3, 664/3, 85, -127/3, 727/3, 225, -232/3, 376/3, 254, 233/3, 70/3, 127, 749/3, 151/3, -21, 812/3, 478/3, -65/2, 416/3, 1259/6, 217/2, 23/3, 833/6, 513/2, 32/3, 85/3, 258, 733/6, 83/6],
  [15, -12, 26, -12, 6, -6, -5, 10, -7, 1, -3, -3, 10, -1, 3, 15/2, -1, 37/2, -10, 5, -17/2, -4, 9, -33/2, 10, -14, 23/2, 9/2, -1/2],
  [-125/3, -91/3, 5, -92/3, -7/3, 1, -59/3, 71/3, 2, 16/3, 53/3, 0, 64/3, 41/3, 0, 89/6, -59/6, 13/2, -1/6, -76/3, -4, -151/6, -76/3, -9, -137/3, -161/6, -21, -128/3, -37/3],
  [79, 233, 183, -204, 35, 400, 17, -150, 119, 171, 158, -10, -120, 264, 275, -165, -22, 259, 263/2, 26, -45, 133/2, 619/2, 77/2, -373/2, 178, 513/2, -19/2, -23],
  [19, 151, -113, -138, -311, -187, -94, 15, 87, -56, -75, -277, -174, -200, -6, 67/2, 40, -38, -222, -449/2, -521/2, -61/2, 19, 229/2, -42, -175, -543/2, -257, -61],
  [9031/3, 10967/3, 807, 2146/3, 9911/3, 2802, 2266/3, 4994/3, 3040, 5875/3, 3554/3, 2434, 7336/3, 3884/3, 1936, 8713/3, 4886/3, 2017/2, 16943/6, 8711/3, 1679/2, 7349/6, 20677/6, 5081/2, 1177/3, 5114/3, 3672, 12233/6, 2017/6],
  [-4691/3, -6634/3, -462, -848/3, -6691/3, -1837, 304/3, -2632/3, -2461, -3446/3, -124/3, -1483, -6458/3, -1732/3, -442, -12553/6, -4702/3, -86, -6865/6, -6892/3, -1919/2, -314/3, -4855/3, -4291/2, -1532/3, -1411/3, -4025/2, -4574/3, -907/3],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1/2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [-2567/3, 1229/3, 372, -2507/3, 131/3, 555, -2108/3, -958/3, 652, -1121/3, -1684/3, 576, -161/3, -2221/3, 356, 784/3, -4331/6, 171/2, 2813/6, -3731/6, -507/2, 3113/6, -2333/6, -473, 3005/6, -250/3, -1233/2, 946/3, 979/6],
  [1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [-1, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [1, -1, 1, -1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [41/3, 169/3, 73, 113/3, 37/3, 37, 245/3, 268/3, 48, 74/3, 142/3, 79, 203/3, 64/3, 4, 199/6, 407/6, 60, 133/6, 49/3, 56, 559/6, 467/6, 33, 77/3, 178/3, 165/2, 325/6, 65/6],
  [70021/3, 324005/3, 95166, 95326/3, 194756/3, 147411, 352390/3, 19289/3, -4365, 286390/3, 403559/3, 69456, 131578/3, 312662/3, 115683, 90289/3, -21484/3, 161639/2, 928379/6, 307877/3, 60053/2, 337211/6, 311204/3, 127643/2, 38560/3, 201473/3, 151345, 366823/3, 158491/6],
  [16485, 18171, 2082, 6399, 20602, 12888, 783, 10722, 20372, 6514, -65, 16168, 17401, 1354, 5612, 19811, 12127, 1145/2, 24209/2, 19870, 5179, 2531, 36113/2, 30699/2, 1661, 15087/2, 18655, 10159, 1612],
  [437, 416, -176, -270, -1562, -1740, -2358, -2969, -2135, -2790, -1451, -1396, -639, -33, 25, 683, 376, -143/2, -801/2, -1815, -1978, -2943, -2744, -5423/2, -4339/2, -1291, -959, -153/2, 103/2],
  [-405, -270, 25, -289, -389, 4, -147, -471, -89, -47, -384, -265, 24, -336, -303, -125/2, -176, -753/2, -82, -377/2, -307, -166, -219/2, -348, -325/2, -122, -621/2, -463/2, -93/2],
  [-43/3, -50/3, -20, -58/3, 22/3, 3, 20/3, -2/3, -23, -37/3, -59/3, -4, 23/3, -2/3, 7, -52/3, -65/3, -12, -71/6, 35/6, 5, 1/6, -55/6, -22, -131/6, -47/3, -3, 8/3, 5/6],
  [479/3, 139/3, 133, 308/3, 304/3, 133, 140/3, 457/3, 14, 584/3, 40/3, 225, -28/3, 652/3, -40, 659/3, -86/3, 479/2, -34/3, 1367/6, -37/2, 1189/6, -55/6, 192, 151/6, 559/3, 47, 919/6, 160/3],
  [17, 108, 90, 95, 63, 17, 37, -48, -86, -136, -155, -117, -137, -112, -115, -66, -51/2, -93/2, -38, -175/2, -73, -77, -245/2, -124, -147, -195/2, -129/2, -87/2, -19/2],
  [-25406610287/3, -62682563893/3, -14153045413, -3122899394/3, -17988048847/3, -19558379206, -49282734671/3, -7992687484/3, -3968625202, -53086109723/3, -54551148142/3, -4724390611, -7529677250/3, -46454374840/3, -19340059232, -21155038814/3, -4982734672/3, -26142808075/2, -59581728602/3, -56975180471/6, -2941767269/2, -63878051959/6, -59210349928/3, -23736000943/2, -5672600081/3, -25069930087/3, -19025170773, -42096874049/3, -8628934759/3],
  [23, 0, 21, 4, 20, 5, 18, 5, 17, 9, 16, 10, 14, 9, 12, 12, 21/2, 29/2, 17/2, 15, 15/2, 35/2, 11/2, 18, 9/2, 35/2, 6, 18, 6],
  [179/3, 142/3, 16, 497/3, -20/3, 0, 53/3, -152/3, 71, -97/3, -413/3, -16, -154/3, 22/3, 56, -130/3, 355/3, 123, 323/3, 659/6, -71, -28/3, 29/6, -98, -323/6, -601/6, -65, 613/6, 227/6],
  [309, 1116, 2106, 3431, 4772, 5653, 6189, 6246, 5575, 4511, 3392, 2104, 919, 321, 210, 529, 2871/2, 5375/2, 7739/2, 10069/2, 11937/2, 12469/2, 11913/2, 10621/2, 4162, 5643/2, 1660, 1449/2, 126],
  [379, 688, 928, 787, 54, 143, 398, 644, 1122, 524, 144, 284, 213, 913, 970, 333, 298, 217/2, 430, 2013/2, 1537/2, 490, 331/2, 151/2, 1229/2, 872, 1553/2, 893/2, 175/2],
  [50513813/3, 26236480/3, 12316322, 36165569/3, 4525882/3, 15616746, 10999607/3, 68306356/3, 898498, 49411763/3, 1550149/3, 11338792, 43620896/3, 18195226/3, 19323735, -1282855/3, 96598805/6, 3133437/2, 110996179/6, 51461663/6, 21483831/2, 53646499/6, 16400579/6, 16038137, 24269318/3, 51396742/3, 10941107/2, 69008017/6, 11476177/3],
  [103, 13, 144, 55, 98, -14, 99, 52, 116, 61, 80, 21, 62, 69, 115, 147/2, 93/2, 73/2, 125/2, 93, 82, 179/2, 40, 46, 42, 128, 133/2, 81, 24],
  [-165, -363, -541, -478, -438, -325, -39, 137, 366, 510, 515, 553, 349, 153, -17, -585/2, -433, -508, -517, -364, -457/2, 4, 276, 383, 1071/2, 1125/2, 899/2, 324, 147/2],
  [123287/3, -714098/3, -324247, -154792/3, 181015/3, -185556, -991579/3, -307076/3, 73054, -398782/3, -981455/3, -162147, 169262/3, -269222/3, -314681, -1211207/6, 258461/6, -67265/2, -1717055/6, -1457281/6, 3599/2, -51227/6, -772193/3, -547039/2, -88963/3, 139847/6, -208081, -1748099/6, -220655/3],
  [-119851832323/3, 128820727732/3, 92969761532, 53282313893/3, -123801680618/3, 25133639776, 275845725179/3, 105868964560/3, -37927382240, 25135273127/3, 259433810779/3, 50941219741, -91329350416/3, -17766962117/3, 77272134941, 382798443457/6, -119160805759/6, -34676233483/2, 196479517760/3, 220889653423/3, -14110111289/2, -152522653259/6, 155294606524/3, 79835607509, 44528139901/6, -177822246847/6, 73808315427/2, 246252921488/3, 133927588715/6]
];
assert(#coeffs == 38, "generator count != 38");
for(j=1, 38, assert(#coeffs[j] == 29, Str("gen ", j-1, " coeff len != 29")));
assert(coeffs[1] == concat([-1], vector(28)), "a0 != -1");
a15 = vector(29); a15[16] = 1/2;
assert(coeffs[16] == a15, "a15 != x^15/2");
gens = vector(38, j, Mod(sum(i=0,28, coeffs[j][i+1]*x^i), g));
for(j=1, 38, assert(gens[j] != 0, Str("gen ", j-1, " is zero")));

\\ ---- V2 valuation-parity matrix V (23 x 38) ----
\\ V[i,j] = v_{SK[i]}(a_{j-1}) mod 2, dec order x a0..a37.
heartbeat("V2_start");
Vraw = matrix(23, 38);
for(i=1, 23,
  for(j=1, 38, Vraw[i,j] = idealval(nf, gens[j], SK[i]));
  heartbeat(Str("V2_row_", i, "_of_23")));
V = matrix(23, 38, i, j, ((Vraw[i,j] % 2) + 2) % 2);
for(i=1, 23,
  print("Vrow ", i, " p=", SK[i].p, " bits=",
        strjoin(vector(38, j, Str(V[i,j])), "")));
rankV = matrank(Mod(V, 2));
kerVdim = 38 - rankV;
\\ unitValsZero: raw valuations of a0..a14 all exactly 0.
unitValsZero = (sum(i=1,23, sum(j=1,15, abs(Vraw[i,j]))) == 0);
\\ permBlock: a15..a37 block (23x23) is a permutation matrix.
permBlock = 1;
for(i=1, 23,
  if(sum(j=16,38, V[i,j]) != 1, permBlock = 0));
for(j=16, 38,
  if(sum(i=1,23, V[i,j]) != 1, permBlock = 0));
print("V2 rankV=", rankV, " kerVdim=", kerVdim,
      " permBlock=", permBlock, " unitValsZero=", unitValsZero);
if(kerVdim != 15 || rankV != 23 || !permBlock || !unitValsZero,
  print("DEVIATION from expected Slot V shape; ker V basis verbatim:");
  ker = matker(Mod(V, 2));
  print("kerV_basis_columns=", matsize(ker)[2]);
  for(k=1, matsize(ker)[2],
    print("kerV[", k, "] bits=",
          strjoin(vector(38, j, Str(lift(ker[j,k]))), ""))));
stage("V2_valuations");
print("RESULT t15_valuations rankV=", rankV, " kerVdim=", kerVdim,
      " permBlock=", permBlock, " unitValsZero=", unitValsZero,
      " decPinned=1");
};
main();
