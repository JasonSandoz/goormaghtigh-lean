\\ t12_sgen_valuations.gp -- t12 Slot V: valuation-parity matrix V.
\\ Spec: drafts/exec_delta_t12_card.md, mirroring t15 template.
\\ nf-only: nfinit + idealprimedec + idealval only; no class-group
\\ calls, no Hilbert-symbol calls. Per-row assignments only; ends quit;.
\\ Expected: rankV=27 kerVdim=12 permBlock=1 unitValsZero=1
\\ decPinned=1, ker V = span{a0..a11}. s=0 identification only:
\\ pays nothing toward delta_class; delta_class still unbounded, B=2
\\ (tightest with t9). Deviation: ker basis verbatim, stop, re-derive.
\\ Coeffs a0..a38 verbatim from t12_selmer_fast_v3.json
\\ ambientGeneratorCoeffs, Python round-trip checked; export sha256
\\ pinned in-script, re-checked at runtime. a0=-1, a1..a11 units
\\ (fuCount 11, GRH-conditional), a12=x^12/2, a13..a38 rest primes.
\\ Field t=12 deg23 sign(1,11) thr9 kerDim=7 slack B=2 ambient39.
\\ Friction: dispatch-first sheets named script before it existed;
\\ rule build+toy RESULT before dispatch, caps frozen cap300 GHA.
default(parisize, 2000000000);
T0 = gettime(); TSTAGE = T0;
stage(name) = { my(t=gettime()); print("stage ", name, " ms=", t-TSTAGE, " total_ms=", t-T0); TSTAGE=t; };
heartbeat(msg) = print("heartbeat ", msg, " total_ms=", gettime()-T0);
fail(msg) = { print("stage FAIL ", msg); error(msg); };
assert(c, msg) = if(!c, fail(msg));
main() = {
print("START t12_sgen_valuations gp_version=", version());
heartbeat("V0_start");
sha = externstr("sha256sum drafts/t12_selmer_fast_v3.json 2>/dev/null | cut -c1-64");
assert(#sha >= 1, "cannot sha256 export (run from repo root)");
print("export_sha256_line=", sha[1]);
assert(sha[1] == "b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01", "export sha256 drift vs pinned");
dat = externstr("date -Is 2>/dev/null");
print("date=", if(#dat, dat[1], "unknown"));
print("command=timeout 300 gp -q drafts/t12_sgen_valuations.gp (exact gp path per launcher)");
g = x^23 + 4*sum(i=0,22,x^i);
nf = nfinit(g);
assert(poldegree(g) == 23, "deg != 23");
assert(nf.sign == [1,11], Str("signature != (1,11): ", nf.sign));
assert(nf.disc == -2859857208793113001143831148670056952575819776, Str("fieldDisc mismatch: ", nf.disc));
assert(nf.index == 2048, Str("index != 2048: ", nf.index));
assert(nf.index == 2^11, "index != 2^11");
print("V0 disc=", nf.disc, " index=", nf.index, " sign=", nf.sign);
stage("V0_provenance");
heartbeat("V1_start");
Sfin = [2, 3, 131, 1093, 1677323, 30156950740058633];
dec = vector(#Sfin, i, idealprimedec(nf, Sfin[i]));
SK = [];
for(i=1, #Sfin, types = [[pr.e, pr.f] | pr <- dec[i]]; print("dec p=", Sfin[i], " count=", #dec[i], " types_e_f=", types); SK = concat(SK, dec[i]));
assert(#SK == 27, Str("|S_K| != 27: ", #SK));
assert(sum(i=1, #SK, SK[i].p == 2) == 1, "not exactly one prime above 2");
assert(sum(i=1, #SK, SK[i].p != 2) == 26, "not 26 odd S primes");
for(i=1, #SK, if(SK[i].p == 2, assert(SK[i].e == 23 && SK[i].f == 1, Str("prime above 2 not e=23 f=1: e=", SK[i].e, " f=", SK[i].f))); print("SK[", i, "] p=", SK[i].p, " e=", SK[i].e, " f=", SK[i].f, " norm=", idealnorm(nf, SK[i])));
stage("V1_dec");
coeffs = vector(39);
coeffs[1] = [-1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
coeffs[2] = [1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3/2, 1/2, 0, 0, 0, 0, 0, 0, 0, 0, 0];
coeffs[3] = [-3, -1, 3, 4, 1, -3, -4, -1, 3, 4, 1, -3, -4, -1, 3, 4, 1, -3, -4, -1, 3, 4, 1];
coeffs[4] = [-1, 0, -3, -4, -7, -8, -8, -8, -5, -4, -1, 0, 0, 0, -3, -4, -7, -8, -8, -8, -5, -4, -1];
coeffs[5] = [1, 0, 0, 0, 3, 4, 4, 4, 7, 8, 8, 8, 8, 8, 8, 8, 5, 4, 4, 4, 1, 0, 0];
coeffs[6] = [-9, -31, -63, -54, -30, -3, -11, -37, -62, -53, -21, -3, -27/2, -48, -119/2, -48, -31/2, -6, -18, -52, -59, -89/2, -10];
coeffs[7] = [1, -8, -6, -19, -30, -23, -35, -40, -40, -40, -34, -41, -32, -41/2, -45/2, -27/2, -17/2, -1/2, 5, 0, 17/2, 9, 2];
coeffs[8] = [23, 19, 17, 9, 27, 16, 13, 17, 18, 15, 17, 21, 13, 22, 31/2, 15, 23/2, 53/2, 25/2, 33/2, 37/2, 24, 13/2];
coeffs[9] = [23, -16, -1, 20, -8, -1, 11, -5, 7, 4, -16, 11, 1, -45/2, 5, 1, -16, -1/2, -3, -15/2, 7, -15/2, -7/2];
coeffs[10] = [1377, 1356, 55, -1208, -1057, 314, 1451, 1166, -255, -1252, -840, 595, 2969/2, 909, -991/2, -2541/2, -1135/2, 823, 2919/2, 645, -1439/2, -2403/2, -311];
coeffs[11] = [-111, -64, -373, -27, -90, -36, -195, -247, 16, -99, -22, -310, -128, -105/2, -159/2, -128, -295, -40, -155/2, -41/2, -449/2, -377/2, -75/2];
coeffs[12] = [-141, -58, -67, -123, 104, -24, -252, 22, -18, -200, 119, 12, -289, 7/2, 33/2, -158, 54, -16, -385/2, -57, -59/2, -59/2, -13/2];
coeffs[13] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1/2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
coeffs[14] = [7, -3, 6, 0, 6, 1, 4, 0, 4, 3, 2, 2, 2, 7/2, 1, 9/2, 0, 4, 0, 4, 0, 11/2, 2];
coeffs[15] = [-1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
coeffs[16] = [225, -98, 249, -80, 295, -123, 253, -99, 291, -73, 216, -70, 443/2, 25/2, 325/2, -3/2, 227/2, 87, 104, 183/2, 53/2, 137, 45];
coeffs[17] = [-22097721779, 72621790049, 84140618125, -9766646332, -11021149728, 80996576519, 72409450210, -16709743094, 1197806150, 86486803619, 59868179247, -20744026242, 27798313451/2, 89079438781, 47163964171, -43851539813/2, 26455689060, 177792884207/2, 69794991247/2, -40876752013/2, 38299216734, 86177866590, 23599113747];
coeffs[18] = [1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
coeffs[19] = [-69, 19, 83, -11, -61, 32, 70, -24, -50, 48, 59, -38, -85/2, 56, 103/2, -44, -30, 115/2, 71/2, -95/2, -13, 129/2, 21];
coeffs[20] = [11, 3, -3, 9, 9, -1, 6, 10, -2, -1, 9, 3, 0, 21/2, 8, -3/2, 5, 8, -1, 2, 10, 3, 0];
coeffs[21] = [1, -2, -5, -3, -2, -2, 1, 5, 3, 2, 2, -1, -7/2, -5/2, -2, -7/2, -1, 3/2, 1/2, 3/2, 7/2, 5/2, 1/2];
coeffs[22] = [-9, -29, -9, -4, 15, -2, -12, -23, -11, 6, 7, 0, -20, -37/2, -10, 17/2, 13/2, -5, -20, -18, -7, 19/2, 7/2];
coeffs[23] = [-354987, 7957, 316582, -71441, -332041, 75427, 286950, -134318, -296336, 133120, 245852, -186358, -501111/2, 358441/2, 392413/2, -452217/2, -197669, 212494, 140921, -252794, -140795, 464969/2, 166121/2];
coeffs[24] = [9, 17, 6, -1, 13, 9, 6, 6, 9, 16, 9, 6, 18, 41/2, 13/2, 14, 39/2, 17, 10, 25/2, 14, 17, 9/2];
coeffs[25] = [87, 60, 6, 92, 47, 14, 93, 38, 23, 92, 30, 32, 90, 25, 83/2, 86, 21, 50, 163/2, 37/2, 59, 74, 18];
coeffs[26] = [-5, -3, -8, -10, -4, -8, -4, 4, -3, 3, 3, -4, -9/2, -5/2, -11, -8, -3, -8, -1, 2, -1, 5/2, 1];
coeffs[27] = [9, 20, 3, -19, 48, -15, 7, 18, 19, -4, 0, 40, -23, 33/2, 17, 7, -3, 12, 21, -49/2, 26, 15/2, -3/2];
coeffs[28] = [-687, 437, -67, -666, 535, -256, -514, 529, -382, -346, 464, -420, -272, 482, -560, -105/2, 619/2, -1003/2, -59/2, 304, -595, 283/2, 245/2];
coeffs[29] = [281, 409, 290, 211, 169, 86, 130, 369, 446, 190, -28, 99, 663/2, 348, 485/2, 355/2, 127, 84, 215, 415, 731/2, 83, 0];
coeffs[30] = [35, 79, -24, 81, 17, 25, 91, -21, 62, 38, 10, 86, -7/2, 54, 97/2, -15/2, 163/2, 37/2, 40, 55, -6, 73, 53/2];
coeffs[31] = [14111, 20719, 6233, 1392, 16162, 19356, 4524, 2887, 17483, 17520, 3294, 4882, 37397/2, 15666, 4775/2, 13373/2, 19164, 13653, 4207/2, 8806, 38849/2, 23433/2, 4161/2];
coeffs[32] = [-408983520245, -721182436099, -287711871165, -28473548389, -480254792880, -685720590247, -221758573310, -70205915179, -540335883250, -638479140843, -168010747557, -122162227702, -1174768014409/2, -582624152357, -255867620573/2, -362176710189/2, -620312402497, -521455536876, -102239132116, -487359193815/2, -638777475436, -916486843541/2, -181828221323/2];
coeffs[33] = [-43, -61, 9, -70, -10, -26, -66, 2, -67, -26, -15, -66, 2, -99/2, -83/2, -27/2, -133/2, -19/2, -73/2, -87/2, -11/2, -123/2, -21];
coeffs[34] = [-211, -94, -100, -204, -15, -253, -16, -223, -80, -126, -167, -52, -229, -31, -212, -71, -297/2, -289/2, -75, -401/2, -50, -421/2, -143/2];
coeffs[35] = [97, 15, -65, 17, 93, 11, -65, 30, 100, -8, -58, 51, 82, -19, -83/2, 52, 137/2, -55/2, -37, 63, 55, -45, -37/2];
coeffs[36] = [499, -9, 384, 94, 361, 223, 140, 477, 21, 391, 124, 325, 305/2, 349/2, 361, -11/2, 381, 203/2, 304, 247/2, 246, 553/2, 131/2];
coeffs[37] = [1339, 1129, -521, -613, 689, 1260, 421, -479, -177, 1011, 1061, -331, -1255/2, 323, 1939/2, 839/2, -819, -1293/2, 1505/2, 1204, -39, -1645/2, -236];
coeffs[38] = [4089255, 362117, 3665423, 695873, 3504622, 897015, 3246566, 1240064, 2603917, 1939712, 2084053, 2438536, 1786008, 2527409, 3013733/2, 5540399/2, 1293166, 3108000, 2189211/2, 3200756, 960466, 6396751/2, 2153203/2];
coeffs[39] = [-10976155839, -1717391918, 8034642337, -2064659480, -10529570175, 255197413, 7387230171, -3925776691, -9697520273, 1987335785, 6388580742, -5514059244, -8550800046, 6838325897/2, 5113880049, -13557873945/2, -7168617271, 4509541615, 7290263599/2, -7689120661, -11269075013/2, 5236466756, 2066555185];

assert(#coeffs == 39, "generator count != 39");
for(j=1, 39, assert(#coeffs[j] == 23, Str("gen ", j-1, " coeff len != 23")));
assert(coeffs[1] == concat([-1], vector(22)), "a0 != -1");
a12 = vector(23); a12[13] = 1/2;
assert(coeffs[13] == a12, "a12 != x^12/2");
gens = vector(39, j, Mod(sum(i=0,22, coeffs[j][i+1]*x^i), g));
for(j=1, 39, assert(gens[j] != 0, Str("gen ", j-1, " is zero")));
heartbeat("V2_start");
Vraw = matrix(27, 39);
for(i=1, 27, for(j=1, 39, Vraw[i,j] = idealval(nf, gens[j], SK[i])); heartbeat(Str("V2_row_", i, "_of_27")));
V = matrix(27, 39, i, j, ((Vraw[i,j] % 2) + 2) % 2);
for(i=1, 27, print("Vrow ", i, " p=", SK[i].p, " bits=", strjoin(vector(39, j, Str(V[i,j])), "")));
rankV = matrank(Mod(V, 2));
kerVdim = 39 - rankV;
unitValsZero = (sum(i=1,27, sum(j=1,12, abs(Vraw[i,j]))) == 0);
permBlock = 1;
for(i=1, 27, if(sum(j=13,39, V[i,j]) != 1, permBlock = 0));
for(j=13, 39, if(sum(i=1,27, V[i,j]) != 1, permBlock = 0));
print("V2 rankV=", rankV, " kerVdim=", kerVdim, " permBlock=", permBlock, " unitValsZero=", unitValsZero);
if(kerVdim != 12 || rankV != 27 || !permBlock || !unitValsZero, print("DEVIATION from expected Slot V shape; ker V basis verbatim:"); ker = matker(Mod(V, 2)); print("kerV_basis_columns=", matsize(ker)[2]); for(k=1, matsize(ker)[2], print("kerV[", k, "] bits=", strjoin(vector(39, j, Str(lift(ker[j,k]))), ""))));
stage("V2_valuations");
print("RESULT t12_valuations rankV=", rankV, " kerVdim=", kerVdim, " permBlock=", permBlock, " unitValsZero=", unitValsZero, " decPinned=1");
};
if(getenv("T12_TOY") == "1", print("RESULT t12_valuations_toy definitions_load=1 nf_only=1"), main());
quit;
