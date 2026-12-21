\\ c13_slot_gs.gp -- C13 Slot GS: Route A S-quotient shave test,
\\ with C7 negative control behind GS_MODE. Spec:
\\ drafts/c13_slot_gs_script_design.md (stages/RESULT shapes),
\\ drafts/gs_delta_class_c13_exec.md sec.2 Slot GS + sec.4,
\\ calibration per drafts/gs_g1a_redesign.md (swarm63 2/10),
\\ implemented swarm64 2/10: ZERO Hilbert-symbol calls at P2
\\ anywhere (writer gate: grep -c for the banned PARI function
\\ name in this file == 0, comments included; verified
\\ python-side at writing, re-grep before any run).
\\ Writing is separate from running; main runs, serialised,
\\ cap 600s, gp by exact path, stdin </dev/null:
\\   test ! -e drafts/pari_20261220_c7_gs_control_retry4.log && \
\\   GS_MODE=control timeout 600 ~/miniforge3/envs/sage/bin/gp -q \
\\     drafts/c13_slot_gs.gp </dev/null \
\\     > drafts/pari_20261220_c7_gs_control_retry4.log 2>&1; echo EXIT:$?
\\   (C13 only if control RESULT shave=0 on THESE bytes; then
\\    fill CONTROL_LOG_SHA below from the retry4 log and re-pin
\\    this script's sha in the log header before running:)
\\   test ! -e drafts/pari_20261220_c13_gs_shaving_retry2.log && \
\\   GS_MODE=c13 timeout 600 ~/miniforge3/envs/sage/bin/gp -q \
\\     drafts/c13_slot_gs.gp </dev/null \
\\     > drafts/pari_20261220_c13_gs_shaving_retry2.log 2>&1; echo EXIT:$?
\\
\\ STATE AT WRITING (2026-12-20, swarm64): redesigned bytes are
\\ UNRUN. Script sha changed vs control retry3 / C13 retry1
\\ (retry1 EXIT:124: first old G1a Hilbert call at e=25 did not
\\ return in ~598s), so control is re-owed on these bytes:
\\ CONTROL_LOG points at the not-yet-existing retry4 log and
\\ CONTROL_LOG_SHA="" so GS_MODE=c13 refuses pre-G0 until main
\\ runs control, gets shave=0, and re-pins. No control, no C13.
\\ ADJUDICATED (drafts/gs_sign_adjudication.md, swarm64 1/10;
\\ defect asserts added swarm65 3/10): at t odd -- both modes
\\ here, TT=13 (c13) and TT=7 (control) -- conditions
\\ (i) square ideal + (iii) coord(alpha)=u0 are inconsistent
\\ by reciprocity (pairings with -1 and with a_t), so G2
\\ solvable is DEFECT, and G3 sign(alpha)<0 is DEFECT: both
\\ defect-stop (stage FAIL + error, NO RESULT), never a
\\ shave=0 RESULT, narrow datum, or near-miss (Cl+ = Cl at
\\ r1=1). The only decided outcome is G2 unsolvable,
\\ RESULT shave=0 reason=u0-not-in-span, which is now
\\ theorem-predetermined: any run is calibration/defect
\\ audit only, not a delta_class slot, unless main directs
\\ otherwise. G3/G4 below are retained as defence-in-depth
\\ labelling only and are unreachable at t odd past the G2
\\ defect assert.
\\
\\ CALIBRATION (redesign legs 1-4, all asserted, defect stop
\\ with NO RESULT on any mismatch):
\\  leg1 fresh coord2 (idealstar P2^(2e+1) + ideallog mod 2,
\\       ported from drafts/c13_selmer_fast_json.gp) asserted
\\       equal to embedded coordAll columns for every embedded
\\       gen a0..a_{t+1} (t+2 cols: units, uniformizer, calib);
\\  leg2 fresh norm-image gram gram2NormImage(e) asserted
\\       entrywise equal to embedded gram (never substituted);
\\       per-b image-rank dim-1 / ker-dim-1 gate is the
\\       certificate; gram2 stage >120s = defect stop;
\\  leg3 independent reciprocity/sign leg: |norm|=1 units,
\\       norm(a_t)=-2, sign vector at the unique real root
\\       (precision ladder), gram pairing of coordAll columns
\\       == both-negative for ALL pairs among a0..a_t;
\\  leg4 coord2(-3)==w0 and coord2(5)==w0 (explicit
\\       unramified-line representatives) + dot-product form
\\       of the old three-property check; G3 likewise
\\       coord2(alpha)==w0 + dot closure. Heartbeat: a start
\\       line before every expensive call, ms after it.
\\ Two count slips in the redesign text corrected here and
\\ flagged to main: #bid2.cyc == e+1 (26 C13 / 14 control,
\\ exporter-asserted), not 2e; embedded gens are t+2 columns
\\ (15 C13 / 9 control), not 14/8.
\\
\\ Former binary target (now adjudicated impossible at t odd,
\\ see above): unique alpha in span{a0..a12} (C13) on the
\\ unramified dyadic line, sign>0, some odd S prime Legendre -1;
\\ it would have given delta_class<=8 CONDITIONAL on unproved
\\ 2-tower finiteness. Do not quote any solvable/sign/shave=1
\\ outcome from this script as that success: at t odd each is
\\ a defect (coord/gram/unit identification), defect-stopped
\\ with NO RESULT. Decided shave=0 reason=u0-not-in-span
\\ (RESULT, EXIT:0) is distinct from defect stops
\\ (stage FAIL + error, NO RESULT = failure even on EXIT:0).
\\ No certify call and no principal-ideal discrete log anywhere.
\\ Embedded data transcribed from exports/Slot V log by generator
\\ with round-trip check; sha pins re-asserted at runtime.
\\
\\ Friction footer:
\\ - Trouble: old G1a/G1b/G3 re-entered the banned e>=13
\\   Hilbert-at-P2 regime (70 calls priced by C7 analogy);
\\   C13 retry1 died on call 1 at cap 600. The redesign text
\\   also carried two count slips (#bid2.cyc, gen columns)
\\   that would have defect-stopped a correct run.
\\ - Rule: calibration = fresh coord2 + fresh norm-image gram
\\   equality + independent sign/reciprocity leg + explicit
\\   coord2(-3)=w0, zero banned calls (grep gate, comments
\\   included); every expensive call gets a heartbeat start
\\   line + ms; counts asserted from the objects themselves
\\   (e=P2.e, dim=e+2, #cyc=e+1), never transcribed prose;
\\   control numbers redone for C7, never transplanted; GP
\\   string surgery uses externstr+cut only.
\\ - Expected effect: G1a' ~32s at C13 (measured exporter
\\   components) vs >600s for one old call; full-gram + coord
\\   + reciprocity pinning is stronger than the 42 pairings
\\   replaced; control gram equality is cross-method (its
\\   embedded gram was Hilbert-derived at e=13).
\\ - swarm65 3/10: adjudication had landed (gs_sign_
\\   adjudication.md) but this script still treated solvable
\\   as a live gate and sign<0 as a sign-branch RESULT. Rule:
\\   when an adjudication kills a branch, grep the script for
\\   its RESULT strings and convert every killed branch to
\\   defect-stop (stage FAIL + error, NO RESULT) in the same
\\   pass, defence-in-depth past the first assert included.

default(parisize, 2000000000);
T0 = gettime(); TSTAGE = T0;
stage(name) = { my(t=gettime()); print("stage ", name, " ms=", t-TSTAGE, " total_ms=", t-T0); TSTAGE=t; };
fail(msg) = { print("stage FAIL ", msg); error(msg); };
assert(c, msg) = if(!c, fail(msg));
shaof(path) = { my(s=externstr(Str("sha256sum ", path, " 2>/dev/null | cut -c1-64")));
  if(#s < 1, "", s[1]); };
bits(v) = strjoin(vector(#v, i, Str(v[i])), "");
rows2mat(rows) = matrix(#rows, #rows[1], i, j, rows[i][j]);
\\ F2 solve A x = b (A matrix, b column vector, entries 0/1).
\\ Returns [found, x-as-column-vector-of-ints].
solve_f2(A, b) = {
  my(n=matsize(A)[2], ker=matker(Mod(concat(A, b), 2)));
  for(k=1, matsize(ker)[2],
    if(lift(ker[n+1,k]) == 1,
      return([1, vector(n, i, lift(ker[i,k]))~])));
  [0, vector(n)~];
};
legendre_powmod(nf, g, alpha, pr) = {
  my(r=nfmodpr(nf, alpha, pr), s=r^((idealnorm(nf, pr)-1)/2));
  if(s == 1, return(1));
  if(s == -1, return(-1));
  0;
};
legendre_norm(nf, alpha, pr) = {
  my(r=nfmodpr(nf, alpha, pr));
  kronecker(lift(norm(r)), pr.p);
};

\\ ---- redesign legs 1+2 machinery, ported from
\\ drafts/c13_selmer_fast_json.gp (coord2 ~l.309, gram2NormImage
\\ + normGens2 ~l.404-455), parameterised by e=DEG. Globals
\\ nf/g/P2fast/pi2elt/bid2/gram are set in main before use.
bid2 = 0; pi2elt = 0; P2fast = 0;
pairGram(ca, cb) =
  sum(i=1, #ca, sum(j=1, #cb, ca[i]*gram[i,j]*cb[j])) % 2;
\\ coord2: K_P2^*/squares -> F2^(e+2), valuation parity +
\\ ideallog mod 2 against bid2 (modulus P2^(2e+1)).
coord2(a) = {
  my(v = idealval(nf, a, P2fast), u = Mod(a, g) / pi2elt^v);
  assert(idealval(nf, u, P2fast) == 0, "coord2: unit part not a unit");
  concat([v % 2], Vec(ideallog(nf, u, bid2) % 2));
};
\\ Norm-image gram at P2 (redesign sec.2): sparse basis
\\ [pi,5]++[1+pi^i, i odd <2e]; chi_b = unique functional
\\ annihilating explicit norm coords from K(sqrt(b)); image
\\ rank dim-1 + ker dim 1 per b certifies chi_b = pairing.
gram2NormImage(e) = {
  my(dim = e+2, pi = pi2elt, basis, Cb, GB, Ci, t0);
  print("gram2 basis start dim=", dim);
  t0 = getwalltime();
  basis = concat([pi, Mod(5,g)], vector(e, i, 1+pi^(2*i-1)));
  Cb = matrix(dim, dim, i, j, coord2(basis[j])[i]);
  print("gram2 basis ms=", getwalltime()-t0);
  assert(matrank(Mod(Cb,2)) == dim,
         "gram2: sparse basis does not span V2");
  GB = matrix(dim, dim);
  for(idx=1, dim,
    print("gram2 b idx=", idx, " start");
    my(ng = normGens2(idx, e, pi), C, ker, chi, rk);
    t0 = getwalltime();
    C = matrix(dim, #ng, i, j, coord2(ng[j])[i]);
    rk = matrank(Mod(C,2));
    assert(rk == dim-1,
      Str("gram2: norm image rank != dim-1, b idx=", idx,
          " rank=", rk));
    ker = matker(Mod(C~,2));
    assert(matsize(ker)[2] == 1, "gram2: ker dim != 1");
    chi = vector(dim, i, lift(ker[i,1]));
    for(a=1, dim,
      GB[a,idx] = sum(i=1, dim, chi[i]*Cb[i,a]) % 2);
    print("gram2 b idx=", idx, " ng=", #ng,
          " ms=", getwalltime()-t0));
  assert(GB == GB~, "gram2: GB not symmetric");
  assert(matrank(Mod(GB,2)) == dim, "gram2: GB rank != dim");
  Ci = lift(Mod(Cb,2)^-1);
  my(Gc = matrix(dim, dim, i, j,
       sum(a=1, dim, sum(b=1, dim, Ci[a,i]*GB[a,b]*Ci[b,j])) % 2));
  assert(Gc == Gc~, "gram2: Gcoord not symmetric");
  Gc;
};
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

\\ Control log pin: fill from C7 control RESULT log before C13 run.
CONTROL_LOG = "drafts/pari_20261220_c7_gs_control_retry4.log";
CONTROL_LOG_SHA = ""; \ re-pin from retry4 (redesigned bytes) before c13

spec_c13() = {
  DEG=25; TT=13; NAMB=45; NSK=32; SIG2=12; SLACK=8;
  SFIN=[2, 3, 538073, 1167482317, 3456875449, 140841385373621];
  DISC=5131276625031220962583755683685140497929601024;
  INDEX=1101824;
  EXPORT="drafts/c13_selmer_export.json";
  EXPORT_SHA="b7140d9146aeb5c4212e2a4f5d2faf2af98e95d38ef09ae69006192fafd5967e";
  SLOTV="drafts/pari_20261220_c13_sgen_valuations_retry4.log";
  SLOTV_SHA="be69db06b39edfbe5c376c2a9285a10b1f57525e94c185fe77300733aa850739";
  SLOTV_RESULT="RESULT c13_valuations rankV=32 kerVdim=13 permBlock=1 unitValsZero=1 decPinned=1";
  RESULTNAME="c13_gs_shaving";
  coeffs=[
  [-1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3/2, 1/2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [3, 1, 0, 0, 0, 3, 1, 0, 0, 0, 3, 1, 0, 0, 0, 3, 1, 0, 0, 0, 3, 1, 0, 0, 0],
  [-1591/269, -1538/269, -796/269, -2244/269, -189/269, -2623/269, -653/269, -1856/269, -675/269, -1357/269, -1759/269, -393/269, -1982/269, -305/538, -5031/538, -762/269, -1499/269, -1326/269, -1325/269, -3967/538, -577/269, -1868/269, -574/269, -3921/538, -1317/538],
  [-1695/269, -1215/269, -682/269, -2097/269, -925/269, -1733/269, -1209/269, -867/269, -1459/269, -332/269, -1501/269, -1189/269, -1125/269, -1843/269, -2001/538, -3159/538, -1617/538, -2087/538, -1509/269, -494/269, -4041/538, -2667/538, -996/269, -4109/538, -599/269],
  [1587/269, 671/269, 1566/269, -430/269, 1485/269, -757/269, 1749/269, 249/269, 2114/269, -290/269, 1293/269, -486/269, 1508/269, 103/269, 1684/269, 1099/538, 1613/538, -34/269, 1953/538, 732/269, 1075/269, 1801/538, 475/269, 1141/538, 159/269],
  [-10723/269, -7246/269, -1608/269, -11715/269, -4187/269, -3705/269, -12021/269, -2284/269, -5846/269, -10791/269, -1742/269, -8211/269, -8393/269, -1526/269, -20327/538, -13083/538, -2505/269, -21377/538, -9491/538, -4530/269, -20511/538, -5975/538, -6549/269, -9604/269, -4949/538],
  [-4693/269, -2338/269, -1379/269, -4631/269, 144/269, -4022/269, -2628/269, -1942/269, -4443/269, -183/269, -3758/269, -2429/269, -1846/269, -9157/538, -1739/538, -3954/269, -2214/269, -1257/269, -8805/538, -1230/269, -3890/269, -2394/269, -1087/269, -4040/269, -1266/269],
  [1811/269, -4846/269, -6046/269, -1057/269, -1689/269, -5426/269, -1792/269, 3354/269, 78/269, -1939/269, 2641/269, 2201/269, -3421/269, -7431/538, -441/269, -6305/538, -13363/538, -4575/538, 721/269, -4435/538, -3323/538, 3029/269, 2522/269, -1886/269, -1573/538],
  [-321/269, -1587/269, -1826/269, -599/269, -99/269, -900/269, -1354/269, -1254/269, -930/269, -698/269, -678/269, -936/269, -1320/269, -2363/538, -1175/538, -476/269, -1865/538, -1540/269, -2605/538, -533/269, -251/269, -876/269, -3381/538, -1392/269, -613/538],
  [1567/269, 1447/269, -502/269, 726/269, 1509/269, 97/269, 773/269, 1360/269, 163/269, 621/269, 1115/269, 1575/269, -55/269, 249/538, 5275/538, 1395/538, -739/538, 1665/538, 4655/538, 796/269, -1747/538, 3155/538, 3457/538, 211/269, -52/269],
  [-9547/269, -18120/269, -24893/269, -25565/269, -16412/269, -5823/269, -147/269, 1845/269, -3892/269, -15615/269, -23179/269, -24703/269, -21022/269, -22097/538, -1617/538, 1730/269, -4279/538, -9641/269, -20243/269, -51933/538, -44873/538, -29961/538, -11645/538, 1743/269, 867/269],
  [-11, -1, 1, -9, -3, -9, 6, -9, -4, -6, -2, 0, -12, -1, -5, 5/2, -9, -5, -1/2, -3, -5/2, -19/2, 3/2, -3, -3/2],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1/2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [-1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
];
  coordAll=rows2mat([
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 1, 0, 1, 0, 0, 0, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 1, 1, 1, 0, 1, 0, 1, 1, 1, 0, 0, 0, 0, 1, 1, 0, 1, 1, 0, 1, 0, 1, 1, 0, 0, 0, 1, 0],
  [0, 1, 0, 0, 1, 0, 1, 0, 1, 1, 1, 0, 0, 0, 0, 0, 1, 1, 0, 1, 0, 0, 1, 0, 0, 0, 1, 1, 1, 0, 1, 1, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0],
  [0, 0, 0, 0, 1, 1, 0, 1, 1, 0, 1, 1, 1, 0, 0, 1, 1, 0, 1, 1, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0],
  [0, 0, 0, 1, 1, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 1, 1, 0, 0, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 0],
  [0, 1, 0, 0, 0, 1, 0, 0, 1, 1, 1, 1, 0, 0, 0, 1, 1, 0, 0, 0, 1, 0, 1, 0, 1, 1, 0, 0, 0, 0, 1, 1, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0],
  [0, 0, 0, 1, 0, 1, 1, 1, 1, 1, 0, 1, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 1, 1, 0, 1, 0, 0, 1, 0, 1, 1, 0, 1, 1, 1, 1, 0, 1, 0, 0, 0, 1, 1, 0],
  [0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 1, 0, 1, 1, 1, 0, 1, 0, 1, 1, 1, 0, 0, 1, 0, 1, 0, 0, 1, 1, 0, 0],
  [0, 1, 0, 0, 1, 0, 1, 1, 1, 1, 0, 1, 1, 0, 0, 0, 1, 0, 0, 1, 1, 1, 0, 1, 0, 1, 0, 1, 1, 1, 1, 0, 1, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 0, 1],
  [0, 1, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 1, 0, 1, 0, 1, 1, 1, 1, 0, 0, 1, 0, 1, 1, 0, 1, 1, 0, 0, 0, 0, 0, 1, 1, 0, 0, 1, 0],
  [0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 1, 1, 1, 0, 0, 1, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 1, 0, 0, 1, 0, 1, 1, 0, 1, 1, 0, 1, 1, 0, 1, 1, 0, 1, 1],
  [0, 1, 0, 1, 1, 0, 1, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 1, 1, 0, 1, 1, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 1, 1, 1, 0, 0, 1, 0, 1, 0, 0],
  [0, 0, 0, 1, 1, 1, 1, 1, 0, 0, 0, 1, 0, 0, 0, 1, 1, 1, 1, 0, 1, 1, 0, 0, 0, 0, 1, 0, 0, 1, 1, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0],
  [1, 0, 1, 0, 0, 1, 1, 0, 0, 0, 1, 0, 1, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 0, 1, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 1, 1, 0, 0, 1, 0, 0],
  [0, 1, 1, 0, 1, 1, 0, 0, 1, 1, 1, 1, 0, 0, 1, 1, 1, 1, 0, 1, 1, 1, 0, 0, 1, 1, 0, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 1, 1, 0, 1, 1, 1, 0, 1],
  [1, 0, 0, 1, 1, 0, 1, 0, 1, 1, 0, 0, 0, 0, 1, 1, 0, 0, 1, 0, 1, 1, 1, 1, 1, 1, 0, 1, 0, 1, 0, 1, 1, 0, 0, 1, 1, 1, 1, 0, 1, 0, 1, 0, 1],
  [1, 1, 1, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1],
  [0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 1, 0, 0, 1, 0, 0, 1, 1, 1, 0, 1, 1, 1, 0, 1, 1, 1, 0, 1, 0, 1, 0, 0, 1, 1, 1, 0, 0],
  [1, 1, 1, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 1, 1, 1, 0, 1, 0, 0, 1, 0, 1, 0, 1, 1, 1, 0, 1, 0, 0, 0, 0],
  [1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 1, 0, 1, 0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 0, 1, 0, 0, 1, 1, 1, 1],
  [1, 0, 1, 1, 0, 1, 0, 0, 1, 1, 1, 0, 1, 0, 0, 0, 0, 1, 0, 1, 0, 1, 1, 1, 0, 1, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 1, 0, 1, 1, 1, 0, 1, 0, 0],
  [0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 1, 1, 1, 1, 1, 1, 1, 0, 1, 0, 0, 1, 0, 1, 1, 0, 0, 1, 1, 0, 0, 0, 1, 0, 0, 0, 1, 1],
  [1, 1, 1, 0, 0, 0, 0, 1, 1, 1, 1, 0, 1, 0, 1, 0, 0, 0, 1, 1, 1, 0, 0, 1, 1, 0, 0, 0, 1, 1, 1, 0, 0, 1, 1, 1, 0, 1, 1, 0, 1, 0, 1, 0, 1],
  [0, 1, 1, 1, 0, 0, 1, 0, 0, 1, 0, 1, 0, 0, 1, 0, 1, 0, 1, 1, 1, 0, 1, 1, 0, 0, 1, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0],
  [1, 0, 1, 1, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 1, 0, 1, 0, 0, 0, 1, 1, 0, 0, 1, 1, 0, 1, 0, 1, 1, 1, 0, 0, 1, 0, 0, 0, 1, 1],
  [0, 1, 1, 1, 0, 1, 0, 0, 1, 1, 1, 1, 0, 0, 0, 1, 1, 0, 1, 0, 1, 1, 1, 1, 0, 1, 0, 1, 0, 1, 1, 0, 0, 1, 0, 1, 0, 1, 0, 1, 0, 0, 1, 1, 0],
  [1, 1, 0, 1, 0, 1, 0, 0, 1, 0, 1, 0, 0, 0, 0, 1, 1, 1, 0, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 0, 1, 0, 0, 1, 0, 1, 0, 1, 1, 1, 1, 1]
]);
  gram=rows2mat([
  [1, 1, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 1, 1, 1, 0, 1, 1, 0, 0, 0, 1],
  [1, 1, 0, 1, 1, 0, 0, 0, 0, 1, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 1, 1, 0, 0, 1, 0, 0],
  [0, 0, 0, 1, 0, 0, 1, 0, 1, 1, 1, 0, 0, 0, 1, 1, 1, 1, 1, 0, 1, 0, 0, 0, 1, 1, 1],
  [1, 1, 1, 1, 0, 0, 0, 1, 0, 1, 0, 1, 1, 1, 1, 0, 1, 0, 0, 1, 1, 0, 0, 0, 1, 1, 0],
  [0, 1, 0, 0, 0, 0, 1, 1, 0, 0, 1, 1, 1, 1, 0, 1, 1, 1, 0, 0, 1, 0, 1, 0, 0, 0, 1],
  [1, 0, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 1, 0, 1, 0, 1, 0, 0, 0, 0],
  [0, 0, 1, 0, 1, 0, 1, 1, 1, 1, 0, 1, 1, 0, 0, 1, 0, 1, 1, 0, 1, 0, 0, 1, 0, 0, 0],
  [0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 1, 0, 0, 0, 0, 1, 0, 1, 1, 0, 1, 1, 1, 1, 1, 0],
  [0, 0, 1, 0, 0, 0, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 0, 1, 0, 1, 0, 1, 1, 0, 1, 0, 0],
  [0, 1, 1, 1, 0, 0, 1, 0, 1, 0, 0, 0, 1, 1, 0, 0, 1, 1, 0, 1, 1, 0, 1, 1, 1, 0, 0],
  [0, 1, 1, 0, 1, 0, 0, 0, 1, 0, 0, 1, 1, 1, 0, 1, 1, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0],
  [0, 1, 0, 1, 1, 0, 1, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 1, 1, 1, 0, 0],
  [1, 0, 0, 1, 1, 1, 1, 0, 1, 1, 1, 0, 0, 0, 1, 0, 0, 1, 1, 1, 0, 0, 1, 0, 1, 1, 0],
  [0, 0, 0, 1, 1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 1, 1, 1, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 1, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 1, 0],
  [1, 1, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 1, 1, 1, 0, 0, 1, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [1, 0, 1, 0, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [1, 1, 1, 0, 0, 1, 1, 1, 0, 0, 0, 1, 1, 0, 1, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 1, 0],
  [1, 1, 0, 1, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 1, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 1, 0],
  [0, 1, 1, 1, 1, 1, 1, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 1, 0],
  [1, 1, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 1, 0],
  [1, 0, 0, 0, 1, 1, 0, 1, 1, 1, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 1, 1, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 1, 1, 1, 0, 0, 0, 1, 1, 1, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 1, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 1, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 1, 0],
  [1, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
]);
  decList=[
  [2, 25, 1, 2],
  [3, 1, 1, 3],
  [3, 1, 3, 27],
  [3, 1, 3, 27],
  [3, 1, 3, 27],
  [3, 1, 3, 27],
  [3, 1, 3, 27],
  [3, 1, 3, 27],
  [3, 1, 3, 27],
  [3, 1, 3, 27],
  [538073, 1, 1, 538073],
  [538073, 1, 1, 538073],
  [538073, 2, 1, 538073],
  [538073, 1, 1, 538073],
  [538073, 1, 5, 45103059282293971638821361593],
  [538073, 1, 15, 91752520098665779483421708475097323822985453198439765066905839172192550266998590394857],
  [1167482317, 1, 1, 1167482317],
  [1167482317, 2, 1, 1167482317],
  [1167482317, 1, 1, 1167482317],
  [1167482317, 1, 2, 1363014960507688489],
  [1167482317, 1, 3, 1591295864199179653451949013],
  [1167482317, 1, 16, 11912556722008690695157437141544058673878977841990509647180579410477772324370378904562278848769950376472561032661586062318381324956464536883490881],
  [3456875449, 2, 1, 3456875449],
  [3456875449, 1, 2, 11949987869898951601],
  [3456875449, 1, 4, 142802210090732082615344370518940463201],
  [3456875449, 1, 17, 1437551617905380796639920665669432295114538415686083123794425714687591735748919947105324593563517257069064730655111417744472927087335569255168304352200220579342649],
  [140841385373621, 1, 1, 140841385373621],
  [140841385373621, 2, 1, 140841385373621],
  [140841385373621, 1, 1, 140841385373621],
  [140841385373621, 1, 3, 2793771385936029082101188059152634453762061],
  [140841385373621, 1, 6, 7805158556874920756080380190867827624817346515436993857764717677334440737356002967721],
  [140841385373621, 1, 12, 60920500097957795587051023270390139832682009242609380125596925943957885454311045365738428961625884782241381445766157529338862939207642609558645167158335013780159367933841]
];
  Vbits=[
  "000000000000010000000000000000000000000000000",
  "000000000000001000000000000000000000000000000",
  "000000000000000100000000000000000000000000000",
  "000000000000000010000000000000000000000000000",
  "000000000000000001000000000000000000000000000",
  "000000000000000000100000000000000000000000000",
  "000000000000000000010000000000000000000000000",
  "000000000000000000001000000000000000000000000",
  "000000000000000000000100000000000000000000000",
  "000000000000000000000010000000000000000000000",
  "000000000000000000000001000000000000000000000",
  "000000000000000000000000100000000000000000000",
  "000000000000000000000000010000000000000000000",
  "000000000000000000000000001000000000000000000",
  "000000000000000000000000000100000000000000000",
  "000000000000000000000000000010000000000000000",
  "000000000000000000000000000001000000000000000",
  "000000000000000000000000000000100000000000000",
  "000000000000000000000000000000010000000000000",
  "000000000000000000000000000000001000000000000",
  "000000000000000000000000000000000100000000000",
  "000000000000000000000000000000000010000000000",
  "000000000000000000000000000000000001000000000",
  "000000000000000000000000000000000000100000000",
  "000000000000000000000000000000000000010000000",
  "000000000000000000000000000000000000001000000",
  "000000000000000000000000000000000000000100000",
  "000000000000000000000000000000000000000010000",
  "000000000000000000000000000000000000000001000",
  "000000000000000000000000000000000000000000100",
  "000000000000000000000000000000000000000000010",
  "000000000000000000000000000000000000000000001"
];
  Vmat=rows2mat([
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1]
]);
};
spec_control() = {
  \\ C7 negative control: certified delta=0 field. deg 13,
  \\ signature (1,6), units a0..a6, a7=x^7/2, ambientDim 18,
  \\ |S_K| expected 11 (18=7+11) -- assertion for its Slot V,
  \\ NOT evidenced until that log lands and dec/V are filled.
  DEG=13; TT=7; NAMB=18; NSK=11; SIG2=6; SLACK=0;
  SFIN=[2, 3, 17, 30337082355658157];
  DISC=2112431718589188788224;
  INDEX=64;
  EXPORT="drafts/c7_selmer_export.json";
  EXPORT_SHA="8f82d4382b4fd134f16378d46fcfe49f03be11dbf7b811dc24f8b131f1b0303e";
  SLOTV="drafts/pari_20261220_c7_sgen_valuations.log";
  SLOTV_SHA="b52d5727c566e48728c36d316d19b9c09323cb87473f3f01ad9d4aecd122d0ce";
  SLOTV_RESULT="RESULT c7_valuations rankV=11 kerVdim=7 permBlock=1 unitValsZero=1 decPinned=1";
  RESULTNAME="c7_gs_shaving_control";
  coeffs=[
  [-1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [1, 1, 0, 0, 0, 0, 0, 3/2, 1/2, 0, 0, 0, 0],
  [-1, 3, 1, 2, 2, -1, 1, 1/2, 3/2, 7/2, 1, 3/2, 1/2],
  [-1, 1, -1, -2, -2, -2, 1, -1, 1, -5/2, -1, -3, -1],
  [11, -2, 13, -1, 13, 2, 11, 4, 15/2, 11/2, 4, 7, 2],
  [11, 19, 5, 3, 13, 7, 4, 16, 14, 3, 15/2, 10, 5/2],
  [-17, -24, -18, -4, 6, 5, -8, -45/2, -26, -14, 7/2, 11, 3],
  [0, 0, 0, 0, 0, 0, 0, 1/2, 0, 0, 0, 0, 0],
  [-1, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
];
  coordAll=rows2mat([
  [0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 1, 1, 0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0],
  [0, 1, 1, 0, 1, 0, 1, 0, 0, 1, 0, 1, 0, 0, 0, 1, 0, 0],
  [0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 1, 0, 1, 0, 0],
  [0, 1, 0, 1, 0, 1, 0, 0, 0, 1, 1, 1, 0, 1, 0, 1, 0, 0],
  [0, 0, 1, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0],
  [0, 1, 1, 1, 1, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 1, 0, 0],
  [1, 0, 1, 1, 0, 1, 1, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 1],
  [0, 0, 0, 0, 1, 1, 1, 0, 1, 0, 0, 0, 1, 1, 0, 1, 1, 1],
  [0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 1, 1, 0, 1, 1],
  [0, 0, 1, 1, 0, 1, 1, 0, 1, 1, 0, 0, 0, 0, 0, 1, 1, 0],
  [0, 1, 0, 0, 0, 0, 1, 0, 1, 0, 1, 1, 1, 1, 0, 0, 1, 0],
  [0, 0, 1, 1, 1, 1, 0, 0, 1, 0, 0, 1, 0, 1, 0, 0, 0, 0],
  [0, 1, 1, 0, 1, 0, 1, 0, 0, 1, 0, 1, 0, 0, 1, 1, 0, 0],
  [0, 1, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1, 1, 0, 1, 0]
]);
  gram=rows2mat([
  [1, 1, 0, 1, 1, 0, 0, 1, 0, 1, 0, 0, 1, 0, 1],
  [1, 1, 0, 1, 0, 1, 0, 1, 0, 1, 1, 1, 0, 1, 0],
  [0, 0, 1, 0, 0, 0, 1, 1, 0, 0, 1, 1, 0, 1, 0],
  [1, 1, 0, 0, 1, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0],
  [1, 0, 0, 1, 1, 0, 0, 1, 0, 0, 1, 0, 1, 1, 0],
  [0, 1, 0, 1, 0, 0, 1, 0, 1, 1, 0, 1, 1, 1, 0],
  [0, 0, 1, 0, 0, 1, 1, 1, 0, 0, 0, 1, 1, 0, 0],
  [1, 1, 1, 0, 1, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0],
  [0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [1, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 1, 1, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0],
  [1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 1, 1, 0, 1, 1, 0, 1, 0, 0, 0, 0, 0, 1, 0],
  [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
]);
  decList=[
  [2, 13, 1, 2],
  [3, 1, 1, 3],
  [3, 1, 6, 729],
  [3, 1, 6, 729],
  [17, 1, 1, 17],
  [17, 2, 1, 17],
  [17, 1, 10, 2015993900449],
  [30337082355658157, 2, 1, 30337082355658157],
  [30337082355658157, 1, 2, 920338565853985472248472640636649],
  [30337082355658157, 1, 4, 847023075798170753849304453862035288785458806671605315972041949201],
  [30337082355658157, 1, 5, 25696208807631987684376879145122059035241147304017685122522197230369674661515282557]
];
  Vbits=[
  "000000010000000000",
  "000000001000000000",
  "000000000100000000",
  "000000000010000000",
  "000000000001000000",
  "000000000000100000",
  "000000000000010000",
  "000000000000001000",
  "000000000000000100",
  "000000000000000010",
  "000000000000000001"
];
  Vmat=rows2mat([
  [0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1]
]);
};

main() = {
my(MODE=getenv("GS_MODE"));
if(MODE == 0, MODE = "");
print("START c13_slot_gs gp_version=", version(), " mode=", MODE);
assert(MODE == "c13" || MODE == "control",
       "GS_MODE must be c13 or control");
dat = externstr("date -Is 2>/dev/null");
print("date=", if(#dat, dat[1], "unknown"));
print("command=GS_MODE=", MODE,
      " timeout 600 gp -q drafts/c13_slot_gs.gp");

\\ ---- spec blocks (numbers redone per field, never transplanted)
if(MODE == "c13", spec_c13(), spec_control());
CDIM = matsize(coordAll)[1];
print("spec mode=", MODE, " deg=", DEG, " t=", TT, " coordDim=", CDIM,
      " ambientDim=", NAMB, " |S_K|=", NSK);
assert(CDIM == DEG+2, "coordDim != deg+2");
assert(matsize(coordAll)[2] == NAMB, "coordAll width != ambientDim");
assert(matsize(gram) == [CDIM, CDIM], "gram shape mismatch");
\\ coeffs holds a0..a_{TT+1} (units, uniformizer a_TT, calib a_{TT+1})
assert(#coeffs == TT+2, "embedded coeff count != t+2");
for(j=1, TT+2, assert(#coeffs[j] == DEG, Str("gen ", j-1, " coeff len")));
assert(coeffs[1] == concat([-1], vector(DEG-1)), "a0 != -1");
auni = vector(DEG); auni[TT+1] = 1/2;
assert(coeffs[TT+1] == auni, "a_t != x^t/2");

\\ ---- runtime provenance pins (drift = stop, pre-G0) ----
assert(shaof(EXPORT) == EXPORT_SHA, "export sha256 drift vs pinned");
print("export_sha256=", EXPORT_SHA);
if(SLOTV_SHA == "",
  fail(Str("control Slot V not landed/pinned: fill decList/Vbits/",
           "SLOTV_SHA from ", SLOTV, " before running control")));
assert(shaof(SLOTV) == SLOTV_SHA, "Slot V log sha256 drift vs pinned");
print("slotv_sha256=", SLOTV_SHA);
grepout = externstr(Str("grep -c '^", SLOTV_RESULT, "$' ", SLOTV,
                        " 2>/dev/null"));
assert(#grepout >= 1 && grepout[1] == "1",
       "Slot V RESULT line not found verbatim in log");
if(MODE == "c13",
  if(CONTROL_LOG_SHA == "",
    fail("CONTROL_LOG_SHA unpinned: run control first, pin its log"));
  assert(shaof(CONTROL_LOG) == CONTROL_LOG_SHA,
         "control log sha256 drift vs pinned");
  grepout = externstr(Str("grep -c '^RESULT c7_gs_shaving_control ",
                          "shave=0 ' ", CONTROL_LOG, " 2>/dev/null"));
  assert(#grepout >= 1 && grepout[1] == "1",
         "control RESULT shave=0 not found verbatim; abort");
  print("control_log_sha256=", CONTROL_LOG_SHA));
stage("provenance_pins");

\\ ---- G-1: consume Slot V verbatim ----
assert(#decList == NSK, "decList length != |S_K|");
assert(#Vbits == NSK, "Vbits length != |S_K|");
iP2 = 0;
for(i=1, NSK,
  assert(#Vbits[i] == NAMB, Str("Vbits[", i, "] length != ambientDim"));
  if(decList[i][1] == 2, assert(iP2 == 0, "two primes above 2"); iP2=i));
assert(iP2 > 0, "no prime above 2 in decList");
assert(sum(i=1, NSK, decList[i][1] != 2) == NSK-1, "odd S prime count");
if(MODE == "c13",
  assert(sum(i=1, NSK, decList[i][1] == 269) == 0, "269 leaked into S_K"));
\\ p-values grouped by S_fin order
pos = 1;
for(s=1, #SFIN,
  assert(pos <= NSK && decList[pos][1] == SFIN[s],
         "decList not grouped by S_fin order");
  while(pos <= NSK && decList[pos][1] == SFIN[s], pos++));
assert(pos == NSK+1, "decList S_fin grouping incomplete");
g = x^DEG + 4*sum(i=0, DEG-1, x^i);
print("nfinit start deg=", DEG);
hb0 = getwalltime();
nf = nfinit(g);
print("nfinit ms=", getwalltime()-hb0);
assert(poldegree(g) == DEG, "deg mismatch");
assert(nf.sign == [1, SIG2], Str("signature mismatch: ", nf.sign));
assert(nf.disc == DISC, Str("fieldDisc mismatch: ", nf.disc));
assert(nf.index == INDEX, Str("index mismatch: ", nf.index));
print("idealprimedec start n=", #SFIN);
hb0 = getwalltime();
dec = vector(#SFIN, i, idealprimedec(nf, SFIN[i]));
print("idealprimedec ms=", getwalltime()-hb0);
SK = [];
for(i=1, #SFIN, SK = concat(SK, dec[i]));
assert(#SK == NSK, Str("re-derived |S_K| != ", NSK));
for(i=1, NSK,
  assert(SK[i].p == decList[i][1] && SK[i].e == decList[i][2] &&
         SK[i].f == decList[i][3] &&
         idealnorm(nf, SK[i]) == decList[i][4],
         Str("dec re-derivation mismatch at index ", i)));
P2 = SK[iP2];
\\ pure-F2 checks on embedded V
V = Vmat;
assert(matrank(Mod(V, 2)) == NSK, "rank V != |S_K|");
for(j=1, TT, assert(sum(i=1, NSK, V[i,j]) == 0, "unit column of V nonzero"));
for(i=1, NSK,
  assert(sum(j=TT+1, NAMB, V[i,j]) == 1, "permBlock row sum != 1"));
for(j=TT+1, NAMB,
  assert(sum(i=1, NSK, V[i,j]) == 1, "permBlock col sum != 1"));
print("Gminus1 iP2=", iP2, " decPinned=1 rankV=", NSK);
stage("Gminus1_slotv");

\\ ---- G0 provenance (GRH-conditional; test is explicit arithmetic)
print("bnfinit start");
hb0 = getwalltime();
bnf = bnfinit(g, 1);
print("bnfinit ms=", getwalltime()-hb0);
assert(bnf.clgp[1] == 1, Str("computed clgp order != 1: ", bnf.clgp[1]));
assert(#bnf.fu == TT-1, Str("#fu != t-1: ", #bnf.fu));
print("G0 clgpOrder=1 fu=", #bnf.fu);
stage("G0_provenance");

gens = vector(TT+2, j, Mod(sum(i=0, DEG-1, coeffs[j][i+1]*x^i), g));
for(j=1, TT+2, assert(gens[j] != 0, Str("gen ", j-1, " is zero")));
A = matrix(CDIM, TT, i, j, coordAll[i,j]);
assert(matrank(Mod(gram, 2)) == CDIM, "gram singular over F2");
assert(matrank(Mod(A, 2)) == TT, "dyadic rank of units != t");

\\ ---- G1a calibration, redesign legs 1-3 (zero Hilbert) ----
\\ leg1: fresh coord2 == embedded coordAll columns (all gens)
e = P2.e;
assert(e == DEG && P2.f == 1 && CDIM == e+2,
       "P2 e/f/dim shape mismatch");
P2fast = P2; pi2elt = gens[TT+1];
assert(idealval(nf, pi2elt, P2) == 1, "a_t not uniformizer at P2");
print("idealstar start modulus_exp=", 2*e+1);
hb0 = getwalltime();
bid2 = idealstar(nf, idealpow(nf, P2, 2*e+1), 2, 2);
print("idealstar ms=", getwalltime()-hb0, " cyc=", bid2.cyc);
assert(#bid2.cyc == e+1 && sum(i=1, e+1, bid2.cyc[i] % 2) == 0,
       Str("bid2.cyc shape wrong: ", bid2.cyc));
for(j=1, TT+2,
  print("coord2 gen j=", j-1, " start");
  hb0 = getwalltime();
  cj = coord2(gens[j]);
  print("coord2 gen j=", j-1, " ms=", getwalltime()-hb0);
  assert(#cj == CDIM, Str("coord2 len != dim at gen ", j-1));
  assert(cj == vector(CDIM, i, coordAll[i,j]),
         Str("G1a leg1 coord2 != coordAll column gen ", j-1)));
print("G1a coord_fresh_ok=1 cols=", TT+2);
stage("G1a_leg1_coord_fresh");
\\ leg2: fresh norm-image gram == embedded gram (not substituted)
print("gram2 start e=", e, " dim=", CDIM);
hb0 = getwalltime();
Gfresh = gram2NormImage(e);
gram2ms = getwalltime()-hb0;
print("gram2 ms=", gram2ms);
assert(gram2ms <= 120000,
       "gram2 stage >120s: defect/undecided stop, redesign");
assert(Gfresh == gram, "G1a leg2 fresh gram != embedded gram");
print("G1a gram_fresh_eq=1 dim=", CDIM);
stage("G1a_leg2_gram_fresh");
\\ leg3: reciprocity/sign leg over a0..a_t (units+uniformizer).
\\ Premises asserted: |norm|=1 units, norm(a_t)=-2, v_P2(a_t)=1
\\ (above), N(P2)=2, so odd places are tame +1 and the P2
\\ pairing equals the real pairing: 1 iff both negative.
for(j=1, TT,
  assert(abs(norm(gens[j])) == 1,
         Str("leg3 unit norm != +-1 at gen ", j-1)));
assert(norm(gens[TT+1]) == -2, "leg3 norm(a_t) != -2");
assert(idealnorm(nf, P2) == 2, "leg3 N(P2) != 2");
signvec = vector(TT+1);
for(pi=1, 3,
  prec = [100, 200, 400][pi];
  default(realprecision, prec);
  print("signvec polrootsreal start prec=", prec);
  hb0 = getwalltime();
  roots = polrootsreal(g);
  print("signvec polrootsreal ms=", getwalltime()-hb0);
  assert(#roots == 1, "leg3 not exactly one real root");
  sv = vector(TT+1, j, sign(subst(lift(gens[j]), x, roots[1])));
  assert(sum(j=1, TT+1, sv[j] == 0) == 0,
         "leg3 sign zero at working precision");
  if(pi == 1, signvec = sv,
     assert(sv == signvec, "leg3 sign unstable across precisions")));
print("signvec=", signvec);
pairs = 0;
for(j=1, TT+1, for(k=j, TT+1,
  lhs = pairGram(vector(CDIM, i, coordAll[i,j]),
                 vector(CDIM, i, coordAll[i,k]));
  rhs = if(signvec[j] < 0 && signvec[k] < 0, 1, 0);
  pairs++;
  assert(lhs == rhs,
    Str("G1a leg3 reciprocity mismatch j=", j-1, " k=", k-1))));
print("G1a reciprocity_ok=1 pairs=", pairs);
stage("G1a_leg3_reciprocity");

\\ ---- G1b u0 by pairing functional ----
vrow = vector(NAMB, j, V[iP2,j])~;
sol = solve_f2(coordAll~, vrow);
assert(sol[1] == 1, "phi_v inconsistent with coordAll/V");
phi = sol[2];
assert(phi != vector(CDIM)~, "phi_v = 0");
for(j=1, NAMB,
  assert(sum(a=1, CDIM, phi[a]*coordAll[a,j]) % 2 == V[iP2,j],
         Str("phi_v residual at gen ", j-1)));
sol = solve_f2(gram, phi);
assert(sol[1] == 1, "gram solve for w0 failed");
w0 = sol[2];
assert(w0 != vector(CDIM)~, "w0 = 0");
assert(sum(a=1, CDIM, phi[a]*w0[a]) % 2 == 0, "phi_v(w0) != 0");
print("u0_coords=", bits(vector(CDIM, i, w0[i])));
print("phi_v=", bits(vector(CDIM, i, phi[i])));
\\ alpha0=-3 explicit representative (redesign leg4), no shopping
assert(idealval(nf, gens[TT+1], P2) == 1, "a_t not uniformizer at P2");
assert(idealval(nf, -3, P2) % 2 == 0, "v_P2(-3) odd");
w0vec = vector(CDIM, i, w0[i]);
print("coord2 minus3 start");
hb0 = getwalltime();
cminus3 = coord2(Mod(-3, g));
print("coord2 minus3 ms=", getwalltime()-hb0, " coords=", bits(cminus3));
assert(cminus3 == w0vec, "G1b coord2(-3) != w0");
print("coord2 five start");
hb0 = getwalltime();
cfive = coord2(Mod(5, g));
print("coord2 five ms=", getwalltime()-hb0);
assert(cfive == w0vec, "G1b coord2(5) != w0");
for(j=1, TT,
  assert(pairGram(cminus3, vector(CDIM, i, coordAll[i,j])) == 0,
         Str("G1b pairing(-3,a", j-1, ") != 0")));
assert(pairGram(cminus3, vector(CDIM, i, coordAll[i,TT+1])) == 1,
       "G1b pairing(-3,a_t) != 1");
print("G1b coord_minus3_eq_w0=1 coord_five_eq_w0=1 three_property_ok=1");
stage("G1b_u0");

\\ ---- G2 membership (theorem-predetermined unsolvable at
\\ t odd, gs_sign_adjudication.md sec.2/5: solvable = DEFECT)
assert(TT % 2 == 1,
  "DEFECT-assert scope: t even mode not adjudicated in this script; recheck gs_sign_adjudication.md before reuse");
trail = if(MODE == "c13",
  " control=negative dclass_hi=na finiteness=open dunit=0 slack=8",
  " dclass_hi=na finiteness=open");
sol = solve_f2(A, w0);
print("G2 rankA=", matrank(Mod(A, 2)),
      " rankAug=", matrank(Mod(concat(A, w0), 2)),
      " solvable=", sol[1]);
if(sol[1] == 0,
  print("RESULT ", RESULTNAME, " shave=0 reason=u0-not-in-span", trail);
  stage("G2_membership");
  return);
c = sol[2];
assert(c != vector(TT)~, "c = 0");
for(i=1, CDIM,
  assert(sum(j=1, TT, A[i,j]*c[j]) % 2 == w0[i], "A c != w0 residual"));
print("c=", bits(vector(TT, i, c[i])));
\\ DEFECT assert (adjudication sec.2/5): solvable at t odd
\\ contradicts reciprocity for (i)+(iii); localises a defect
\\ in coord/gram/unit identification. NO RESULT, not a
\\ narrow datum, not a near-miss. c/rank above are the
\\ diagnostic record; alpha is not constructed from it.
fail(Str("DEFECT G2 solvable at t odd t=", TT,
         ": u0 in unit span contradicts gs_sign_adjudication.md; no RESULT"));
stage("G2_membership");

\\ ---- G3 alpha, coord closure, sign (DEFENCE-IN-DEPTH only:
\\ unreachable at t odd past the G2 defect assert above; kept
\\ labelled so a future edit removing that assert cannot
\\ resurrect a sign-branch RESULT -- sign<0 here is likewise
\\ DEFECT, adjudication sec.3, never a narrow datum) ----
alpha = Mod(1, g);
for(j=1, TT, if(c[j] == 1, alpha = alpha * gens[j]));
alphapoly = lift(alpha);
print("alpha_coeffs=",
      vector(DEG, i, polcoeff(alphapoly, i-1)));
assert(idealval(nf, alpha, P2) % 2 == 0, "v_P2(alpha) odd");
print("coord2 alpha start");
hb0 = getwalltime();
calpha = coord2(alpha);
print("coord2 alpha ms=", getwalltime()-hb0, " coords=", bits(calpha));
assert(calpha == vector(CDIM, i, w0[i]), "G3 coord2(alpha) != w0");
for(j=1, TT,
  assert(pairGram(calpha, vector(CDIM, i, coordAll[i,j])) == 0,
         Str("G3 pairing(alpha,a", j-1, ") != 0")));
assert(pairGram(calpha, vector(CDIM, i, coordAll[i,TT+1])) == 1,
       "G3 pairing(alpha,a_t) != 1");
print("G3 coord_alpha_eq_w0=1 closure_ok=1");
signs = [];
for(pi=1, 3,
  prec = [100, 200, 400][pi];
  default(realprecision, prec);
  print("sign polrootsreal start prec=", prec);
  hb0 = getwalltime();
  roots = polrootsreal(g);
  print("sign polrootsreal ms=", getwalltime()-hb0);
  assert(#roots == 1, "not exactly one real root");
  val = subst(alphapoly, x, roots[1]);
  assert(val != 0, "alpha(root) = 0 at working precision");
  signs = concat(signs, [sign(val)]);
  print("sign_check prec=", prec, " sign=", sign(val),
        if(pi == 3, Str(" value=", val), "")));
assert(signs[1] == signs[2] && signs[2] == signs[3],
       "sign unstable across precisions");
stage("G3_alpha_sign");
\\ DEFECT assert, defence-in-depth (see G3 header): sign<0
\\ with (i)+(iii) is impossible at t odd; defect-stop,
\\ NO RESULT, not a narrow datum.
if(signs[3] < 0,
  fail(Str("DEFECT G3 sign(alpha)<0 at t odd t=", TT,
           ": contradicts gs_sign_adjudication.md; no RESULT")));
\\ Likewise sign>0 reaching G4 at t odd would mean the G2
\\ defect assert was bypassed/removed: defect-stop before
\\ any shave=1 RESULT can be printed.
fail(Str("DEFECT reached G4 at t odd t=", TT,
         ": G2 solvable already defect; no RESULT"));

\\ ---- G4 Legendre sweep + G4a calibration (unreachable at
\\ t odd, retained labelled; see defect asserts above) ----
oddidx = [];
for(i=1, NSK, if(i != iP2, oddidx = concat(oddidx, [i])));
\\ calibration: first 3 odd primes, y in {alpha, x, x+1, a_{t+1}}
calibneg = 0;
for(oi=1, 3,
  i = oddidx[oi]; pr = SK[i];
  ys = [alpha, Mod(x, g), Mod(x+1, g), gens[TT+2]];
  for(yi=1, 4,
    y = ys[yi];
    if(idealval(nf, y, pr) == 0,
      print("G4a legendre start dec=", i, " y=", yi);
      hb0 = getwalltime();
      s1 = legendre_powmod(nf, g, y, pr);
      s2 = legendre_norm(nf, y, pr);
      print("G4a legendre ms=", getwalltime()-hb0);
      assert(s1 == s2 && (s1 == 1 || s1 == -1),
             Str("G4a calibration mismatch dec ", i, " y=", yi));
      if(s1 == -1, calibneg = 1))));
if(!calibneg,
  i = oddidx[1]; pr = SK[i];
  for(ee=1, 10,
    y = Mod(x, g)^ee;
    if(idealval(nf, y, pr) == 0,
      print("G4a legendre ext start ee=", ee);
      hb0 = getwalltime();
      s1 = legendre_powmod(nf, g, y, pr);
      print("G4a legendre ext ms=", getwalltime()-hb0);
      assert(s1 == legendre_norm(nf, y, pr), "G4a extension mismatch");
      if(s1 == -1, calibneg = 1))));
assert(calibneg == 1, "G4a found no -1 calibration symbol");
print("G4a legendre_calibration_ok=1");
symstr = "";
star = 0;
for(oi=1, #oddidx,
  i = oddidx[oi]; pr = SK[i];
  assert(idealval(nf, alpha, pr) == 0,
         Str("alpha not unit at dec ", i, " (bug alarm)"));
  print("symbol dec=", i, " start");
  hb0 = getwalltime();
  s = legendre_powmod(nf, g, alpha, pr);
  print("symbol dec=", i, " ms=", getwalltime()-hb0);
  assert(s == 1 || s == -1, Str("symbol not +-1 at dec ", i));
  symstr = Str(symstr, if(s == 1, "+", "-"));
  print("symbol dec=", i, " p=", pr.p, " f=", pr.f,
        " norm=", idealnorm(nf, pr), " symbol=", s);
  if(s == -1 && star == 0, star = i));
print("symbol_vector=", symstr);
stage("G4_legendre_sweep");
if(star == 0,
  print("RESULT ", RESULTNAME, " shave=0 reason=all-symbols-plus", trail);
  return);
if(MODE == "c13",
  print("RESULT c13_gs_shaving shave=1 star_prime_index=", star,
        " sign=+1 control=negative dclass_hi=8 finiteness=open",
        " dunit=0 slack=8"),
  print("RESULT c7_gs_shaving_control shave=1 star_prime_index=", star,
        " sign=+1 dclass_hi=na finiteness=open"));
};
main();
