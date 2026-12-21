\\ smallt_t3_probe_ready.gp -- t3 G1 field probe, READY-TO-RUN, NOT RUN by author
\\ Source (single, do not fork): drafts/smallt_t3_probe_script.md sec.1
\\   (= drafts/t3_next_exact.md sec.1 verbatim core), routing/acceptance
\\   drafts/smallt_t3_exact.md sec.1-sec.2 step 1. H2 open; closes nothing.
\\ Artefacts at writing (2026-12-21, ls-verified): certify DONE, do not rerun:
\\   drafts/pari_20261219_t3_certify_toy2.log
\\   RESULT t3_certify mode=full cert=1 clgp=1 fu=2 total_ms=24 (gp [2,17,4])
\\   Cite toy2, never toy1 (no RESULT). Field-probe log ABSENT; it is the
\\   next artefact, not another sheet.
\\
\\ LAUNCH GATE B+D (Jason defaults 2026-12-21, main-held only):
\\   - one heavy CAS at a time, main agent only; cap FROZEN 300s.
\\   - MemAvailable >= 1024 MiB AND SwapFree >= 512 MiB, logged at launch
\\     minute (preflight below). Below gate = do not launch, record reading.
\\   - Expiry EXIT:124 = record as finding, never extend cap in-slot,
\\     do not rerun without a changed hypothesis.
\\   - Missing RESULT = failure even on EXIT:0 (GP can exit 0 on parse error).
\\
\\ EXACT LAUNCH (main only; no-overwrite guard is load-bearing -- the probe
\\ log must be created once; if it exists, STOP and read it, never clobber):
\\   cd ~/workspace/goormaghtigh-lean
\\   LOG=drafts/pari_20261219_t3_field_probe1.log
\\   test ! -e "$LOG" || { echo "ABORT no-overwrite: $LOG exists"; exit 1; }
\\   grep -E 'MemAvailable|SwapFree' /proc/meminfo
\\   awk '/MemAvailable/{m=$2} /SwapFree/{s=$2} END{exit !(m>=1048576 && s>=524288)}' /proc/meminfo \
\\     || { echo "ABORT gate B+D: MemAvailable<1024MiB or SwapFree<512MiB"; exit 1; }
\\   PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 300 gp -q \
\\     < drafts/smallt_t3_probe_ready.gp > "$LOG" 2>&1; echo EXIT:$?
\\   grep -E 'START|HEARTBEAT|disc=|dec |clgp=|RESULT' "$LOG"
\\
\\ ACCEPTANCE (all required before G2 Selmer; smallt_t3_probe_script.md sec.2):
\\   1. RESULT present + EXIT:0.
\\   2. disc=1430784 = 2^8*3^5*23 exactly (disc_ok=1 in RESULT).
\\   3. zk matches {1,z,z^2,z^3/2,z^4/2} up to basis change.
\\   4. clgp order 1; fu count 2, units matching u1=-3-z,
\\      u2=(-2-4z-4z^2-z^3)/2 up to RECORDED unit equivalence
\\      (write the equivalence down; do not eyeball -- fu printed verbatim).
\\   5. dec counts for p=2,3,23 with [e,f] lists; n2=1 required
\\      (G2 amb=3+n2+n3+n23 equals 4+n3+n23 iff n2=1; G2
\\      targets=[2,n3-1,n23-1]; amb/targets ONLY from this log).
\\ KILL: hK>1, disc/basis mismatch, or n2!=1 -> stop, re-examine Selmer
\\   ambient + rank-1 claim; do NOT run exporter on guessed amb/targets.
\\ PASS -> next is G2 fast Selmer cap900 (smallt_t3_exact.md sec.2 step 2);
\\   expected FAIL_ker_above_threshold, kerDim=1, slack=-1 pre-registered.
\\   No Exact-3/Stoll at t3. bnfinit default is GRH-rigorous until certify;
\\   certify=1 already in toy2 log, merged in-export only at schema-v2.
\\ Top-level GP statements only (multi-line-def trap); quit; last.
default(parisize,2000000000);
print("START t3_field_probe gp=",version());
print("HEARTBEAT stage=nfinit t_ms=",gettime());
g=x^5+4*sum(i=0,4,x^i);
nf=nfinit(g);
print("HEARTBEAT stage=nfinit_done t_ms=",gettime());
print("disc=",nf.disc," zk=",nf.zk);
dec2=idealprimedec(nf,2);
print("dec p=2 n=",#dec2," ef=",vector(#dec2,j,[dec2[j].e,dec2[j].f]));
dec3=idealprimedec(nf,3);
print("dec p=3 n=",#dec3," ef=",vector(#dec3,j,[dec3[j].e,dec3[j].f]));
dec23=idealprimedec(nf,23);
print("dec p=23 n=",#dec23," ef=",vector(#dec23,j,[dec23[j].e,dec23[j].f]));
print("HEARTBEAT stage=bnfinit t_ms=",gettime());
bnf=bnfinit(g,1);
print("HEARTBEAT stage=bnfinit_done t_ms=",gettime());
print("clgp=",bnf.clgp," fu=",bnf.fu);
print("RESULT t3_field_probe disc=",nf.disc," disc_ok=",(nf.disc==1430784)," clgp_order=",bnf.clgp[1]," fu_count=",#bnf.fu," n2=",#dec2," n3=",#dec3," n23=",#dec23," gp=",version());
quit;
