\\ c7_sgen_valuations.gp -- C7 Slot V: valuation-parity matrix V.
\\ Negative-control precondition for C13 Slot GS (G5): C7 is
\\ certified delta=0 (bnfcertify=1 on record, not re-run here);
\\ this slot tests no shave and proves no delta_class bound.
\\ Spec: drafts/c7_slot_v_design.md (numbers redone from C7's
\\ own export/logs, none transplanted from C13); template
\\ drafts/c13_sgen_valuations.gp. Writing is separate from
\\ running; main agent runs, serialised, cap 300s:
\\   test ! -e drafts/pari_20261220_c7_sgen_valuations.log && \
\\   timeout 300 ~/miniforge3/envs/sage/bin/gp -q \
\\       drafts/c7_sgen_valuations.gp < /dev/null \
\\       > drafts/pari_20261220_c7_sgen_valuations.log 2>&1; \
\\   echo EXIT:$?
\\ gp by exact path with stdin redirected (bare gp died
\\ EXIT:127 at C13 Slot V; a script error without redirected
\\ stdin hangs to the cap). No bnfinit, no bnfcertify anywhere:
\\ nfinit + idealprimedec + idealval only. Missing RESULT line
\\ = failure even on EXIT:0. Never overwrite a log.
\\ Expected: rankV=11 kerVdim=7 permBlock=1 unitValsZero=1.
\\ Any deviation: ker V basis printed verbatim; control NOT
\\ runnable, C13 Slot GS blocked; do not switch control field
\\ unrecorded, do not hand-patch coefficients.
\\ Coefficients a0..a17 embedded below, transcribed verbatim
\\ from drafts/c7_selmer_export.json ambientGeneratorCoeffs
\\ (json-prefixed older schema: no fieldDisc/index/fu/clgp
\\ keys; disc/index/sign/clgp/fu cited from C7 logs in design
\\ sheet sec.1, disc/index asserted against nfinit below).
\\ Export sha256 pinned and re-checked at runtime via
\\ externstr cut-and-compare (no strsearch/strleft: not GP
\\ functions, the C13 Slot V bug class).
\\ a0=-1, a1..a6=computed fundamental units (exporter claim,
\\ tested here only via valuations), a7=x^7/2, a8..a17
\\ principal S-gens. Dec counts/types on record 1+3+3+4=11
\\ pin counts/types only, never dec order.
\\
\\ Friction footer:
\\ - Trouble: export carries neither V nor dec order, GP has
\\   no JSON parser, and C7's older schema invites copy-pasted
\\   C13 loader asserts on absent keys; dec types half-known
\\   from the selmer log invite guessing dec order from types.
\\ - Rule: embed coeffs verbatim with export sha256 asserted
\\   at runtime; every constant redone from C7 export/logs;
\\   dec order is whatever idealprimedec returns in S_fin
\\   order and is emitted in full, pinning it for consumers.
\\ - Expected effect: GS control spec block (dec list, V
\\   bit-strings) pinned against a landed log, making the G5
\\   negative control runnable; or a plumbing/ambient defect
\\   surfaces at the certified field before it can manufacture
\\   a spurious C13 shave. No label moves on Slot V alone.

default(parisize, 2000000000);
T0 = gettime(); TSTAGE = T0;
stage(name) = { my(t=gettime()); print("stage ", name, " ms=", t-TSTAGE, " total_ms=", t-T0); TSTAGE=t; };
fail(msg) = { print("stage FAIL ", msg); error(msg); };
assert(c, msg) = if(!c, fail(msg));

main() = {
print("START c7_sgen_valuations gp_version=", version());
sha = externstr("sha256sum drafts/c7_selmer_export.json 2>/dev/null | cut -c1-64");
assert(#sha >= 1, "cannot sha256 export (run from repo root)");
print("export_sha256_line=", sha[1]);
assert(sha[1] == "8f82d4382b4fd134f16378d46fcfe49f03be11dbf7b811dc24f8b131f1b0303e", "export sha256 drift vs pinned");
dat = externstr("date -Is 2>/dev/null");
print("date=", if(#dat, dat[1], "unknown"));
print("command=timeout 300 ~/miniforge3/envs/sage/bin/gp -q drafts/c7_sgen_valuations.gp < /dev/null");

\\ ---- V0 provenance: nf only ----
g = x^13 + 4*sum(i=0,12,x^i);
nf = nfinit(g);
assert(poldegree(g) == 13, "deg != 13");
assert(nf.sign == [1,6], Str("signature != (1,6): ", nf.sign));
assert(nf.disc == 2112431718589188788224,
       Str("fieldDisc mismatch: ", nf.disc));
assert(nf.index == 64, Str("index != 64: ", nf.index));
assert(nf.index == 2^6, "index != 2^6");
print("V0 disc=", nf.disc, " index=", nf.index, " sign=", nf.sign);
stage("V0_provenance");

\\ ---- V1 dec: S_fin order, full list emitted (pins dec order) ----
Sfin = [2, 3, 17, 30337082355658157];
dec = vector(#Sfin, i, idealprimedec(nf, Sfin[i]));
SK = [];
for(i=1, #Sfin,
  print("dec p=", Sfin[i], " count=", #dec[i],
        " types_e_f=", [[pr.e, pr.f] | pr <- dec[i]]);
  SK = concat(SK, dec[i]));
\\ per-p counts/types on record (design sec.1): 1/3/3/4.
assert(vector(#Sfin, i, #dec[i]) == [1,3,3,4],
       Str("dec counts != [1,3,3,4]: ", vector(#Sfin, i, #dec[i])));
assert([[pr.e, pr.f] | pr <- dec[1]] == [[13,1]], "dec 2 types mismatch");
assert([[pr.e, pr.f] | pr <- dec[2]] == [[1,1],[1,6],[1,6]],
       "dec 3 types mismatch");
assert([[pr.e, pr.f] | pr <- dec[3]] == [[1,1],[2,1],[1,10]],
       "dec 17 types mismatch");
assert([[pr.e, pr.f] | pr <- dec[4]] == [[2,1],[1,2],[1,4],[1,5]],
       "dec 30337082355658157 types mismatch");
assert(#SK == 11, Str("|S_K| != 11: ", #SK));
assert(sum(i=1, #SK, SK[i].p == 2) == 1, "not exactly one prime above 2");
assert(sum(i=1, #SK, SK[i].p != 2) == 10, "not 10 odd S primes");
for(i=1, #SK,
  print("SK[", i, "] p=", SK[i].p, " e=", SK[i].e, " f=", SK[i].f,
        " norm=", idealnorm(nf, SK[i])));
stage("V1_dec");

\\ ---- embedded ambient generator coeffs a0..a17 (ascending) ----
coeffs = [
  [-1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [1, 1, 0, 0, 0, 0, 0, 3/2, 1/2, 0, 0, 0, 0],
  [-1, 3, 1, 2, 2, -1, 1, 1/2, 3/2, 7/2, 1, 3/2, 1/2],
  [-1, 1, -1, -2, -2, -2, 1, -1, 1, -5/2, -1, -3, -1],
  [11, -2, 13, -1, 13, 2, 11, 4, 15/2, 11/2, 4, 7, 2],
  [11, 19, 5, 3, 13, 7, 4, 16, 14, 3, 15/2, 10, 5/2],
  [-17, -24, -18, -4, 6, 5, -8, -45/2, -26, -14, 7/2, 11, 3],
  [0, 0, 0, 0, 0, 0, 0, 1/2, 0, 0, 0, 0, 0],
  [-1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [1, 0, 0, 0, 0, 0, 0, 1/2, 0, 0, 0, 0, 0],
  [31, 166, 174, 44, 1, 114, 188, 199/2, 3/2, 61, 172, 146, 32],
  [-1, 0, -1, 0, 0, -1, 0, -1, -1/2, 0, 0, 0, 0],
  [1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [1, 7, -9, 6, -3, 10, -2, 4, -4, 11/2, 5/2, -9/2, -3/2],
  [19, 9, -14, -8, 11, 1, -22, -16, 3, -7, -30, -24, -5],
  [89, -213, -205, -178, 7, -273, 26, -131, 67/2, -27/2, 59, -287/2, -56],
  [-37707, -79879, -64669, 53799, 19636, 102290, -25236, 76597/2, -55534, 84895, 69169, 193955/2, 28707],
  [1303799, -1914316, -5599044, -5828557, -2511587, 696504, -308989, -2788404, -3768014, -3762211, -2806844, -2346909, -573819]
];
assert(#coeffs == 18, "generator count != 18");
for(j=1, 18, assert(#coeffs[j] == 13, Str("gen ", j-1, " coeff len != 13")));
assert(coeffs[1] == concat([-1], vector(12)), "a0 != -1");
a7 = vector(13); a7[8] = 1/2;
assert(coeffs[8] == a7, "a7 != x^7/2");
gens = vector(18, j, Mod(sum(i=0,12, coeffs[j][i+1]*x^i), g));
for(j=1, 18, assert(gens[j] != 0, Str("gen ", j-1, " is zero")));

\\ ---- V2 valuation-parity matrix V (11 x 18) ----
\\ V[i,j] = v_{SK[i]}(a_{j-1}) mod 2, dec order x a0..a17.
Vraw = matrix(11, 18, i, j, idealval(nf, gens[j], SK[i]));
V = matrix(11, 18, i, j, ((Vraw[i,j] % 2) + 2) % 2);
for(i=1, 11,
  print("Vrow ", i, " p=", SK[i].p, " bits=",
        strjoin(vector(18, j, Str(V[i,j])), "")));
rankV = matrank(Mod(V, 2));
kerVdim = 18 - rankV;
\\ unitValsZero: raw valuations of a0..a6 all exactly 0.
unitValsZero = (sum(i=1,11, sum(j=1,7, abs(Vraw[i,j]))) == 0);
\\ permBlock: a7..a17 block (11x11) is a permutation matrix.
permBlock = 1;
for(i=1, 11,
  if(sum(j=8,18, V[i,j]) != 1, permBlock = 0));
for(j=8, 18,
  if(sum(i=1,11, V[i,j]) != 1, permBlock = 0));
print("V2 rankV=", rankV, " kerVdim=", kerVdim,
      " permBlock=", permBlock, " unitValsZero=", unitValsZero);
if(kerVdim != 7 || rankV != 11 || !permBlock || !unitValsZero,
  print("DEVIATION from expected Slot V shape; ker V basis verbatim:");
  ker = matker(Mod(V, 2));
  print("kerV_basis_columns=", matsize(ker)[2]);
  for(k=1, matsize(ker)[2],
    print("kerV[", k, "] bits=",
          strjoin(vector(18, j, Str(lift(ker[j,k]))), ""))));
stage("V2_valuations");
print("RESULT c7_valuations rankV=", rankV, " kerVdim=", kerVdim,
      " permBlock=", permBlock, " unitValsZero=", unitValsZero,
      " decPinned=1");
};
main();
