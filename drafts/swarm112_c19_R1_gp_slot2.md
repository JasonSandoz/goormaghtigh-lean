# swarm112 — C19 R1 gp slot spec v2 (amended per sieve sheet)

Date: 2026-12-21. SPEC ONLY — **do not dispatch** (this lane: no
git/Lean/GHA/CAS run; only file written is this sheet). Amends
`swarm112_c19_R1_gp_slot.md` per `swarm112_c19_R1_sieve.md` §1/§4/§5.
H2 OPEN. Ceilings: **GRH=1, isoUsed=1, kerDimUpper=7, delta_paid=0,
closes=0.** Calibration/prep, not math progress; no (B_max,H)
absence statement from this slot.

## What changed vs v1, and why

1. **Generator log-vector export (sieve §1 data-flow gap).** v1 timed
   `bnfisprincipal` and printed height bits only, so `log|β_a|`
   could not be assembled. v2 exports, per sampled prime ideal P,
   the 19 unweighted log-embeddings `log|σ(π_P)|` (1 real + 18
   complex places, deg 37) at ≥25 digits (script: 50-digit
   `realprecision` in export phase), plus coefficient vector for
   the calibration sample only.
2. **Root-ordering binding (new, load-bearing).** gp `polroots`
   ordering ≠ K1a's 50-digit embedding ordering a priori; log
   vectors in an unbound ordering are unusable against K1a's LLL
   basis of 2L / centre `log|α|`. v2 therefore also exports the 19
   representative roots (re,im) and the 18 fundamental-unit
   log-vectors in the *same* ordering. Downstream must either
   (a) match gp roots to K1a roots (nearest-neighbour, assert
   max match distance <1e-20, assert permutation is a bijection)
   and permute log-vectors, or (b) rebuild L from exported unit
   log-vectors in gp ordering and re-derive centre. (a) preferred:
   reuses K1a basis/QR/U unchanged. Unmatched ordering ⇒ export
   void, stop (K-sieve-bug).
3. **Sieve is Fincke–Pohst enumeration, not Babai (sieve §0,
   K-sieve-0).** Babai retained only as ranking statistic; any
   absence claim from Babai-only filtering is void. This slot
   prices enumeration (below), it does not run tiers.
4. **Timing uncontaminated.** Export phase runs *after* the timed
   sample, at raised precision, on stored generators; per-call
   `ms` remains `bnfisprincipal`-only as v1. Export cost timed
   separately (`export_ms`, per-vector mean) so tier pricing can
   add it: tier step-2 cost = π(B)·(mean_call + mean_export).
   Precision raise after `bnfinit`/timing keeps `bnfinit_ms`
   comparable to the recorded ~113 s; if raising
   `realprecision` post-`bnfinit` breaks stored bnf objects in
   practice, that is a priced failure of this spec, not an
   in-slot redesign (no local gp to pre-test; see friction).

Unchanged from v1: workflow `heavy-slot.yml kind=gp`, ref
`Goormaghtigh.goormaghtigh_conjecture.R1.H2` (mandatory), caps
`inner_timeout_seconds=1800`, `timeout_minutes=60` (frozen, no
raise without Jason), `parisize=2000000000`, one session/no
sharding, sample = 32 f=1 prime ideals, 4 bins × 8, p∈[1000,2000],
≤4 f≥2 labelled F2 never pooled, asserts `clgp[1]==1`, `#fu==18`,
`#res[1]==0`, `|N(α)|=NP` exactly, kill line mean >1.40 s/call
(T2 step 2 >2 core-hours), acceptance = artefact bundle with
RESULT+EXIT, head/sha binding, RSS from `/usr/bin/time -v`.
Target name changes: `drafts/swarm112_c19_R1_gp_calib2.gp`
(new bytes, new sha; v1 target must not be dispatched — it
discharges timing only and strands the sieve half).

## Export format (parseable lines, one per object)

- `ROOT j=<1..19> re=<..> im=<..> mult=<1|2>` — representatives:
  the real root (mult 1) first if found, then one per conjugate
  pair (im>0, mult 2), in `polroots` return order within each
  class. Assert exactly 1 real + 18 pairs; else ABORT.
- `UNITLOG i=<1..18> v=[log|σ_j(u_i)|, j=1..19]` — fundamental
  units `bnf.fu[i]`, same ordering. Assert per i:
  `|Σ_j mult_j·v_j| < 1e-30` (unit norm ±1).
- `LOGVEC k=<..> p=<..> NP=<..> v=[log|σ_j(π_P)|]` per sampled
  call. Assert `|Σ mult_j·v_j − log NP| < 1e-20` (sieve §1) and
  `|N(π_P)|=NP` (already asserted in timing phase).
- `COEFF k=<..> p=<..> NP=<..> c=[coeffs]` — calibration sample
  only (32 vectors; validates exact reconstruction + feeds
  synthetic positives, sieve §4). **Tier rule:** log-vectors for
  all P (T2: 5133×19 numbers, trivial); coefficients *not* for
  all P in the tier slot — survivors/top-20 coefficients via a
  second small gp call (cost: one extra `bnfinit` ~113 s +
  ≤~50 calls) *or* same-slot dump if measured COEFF line size ×
  5133 stays log-manageable; decide from this slot's measured
  `gen_height_bits`/COEFF bytes, priced in the tier spec, not
  assumed here.
- Composite assembly downstream (numpy, sieve §1):
  `log|β_a| = Σ_P e_P·log|π_P|` sparse exponent matrix × log
  matrix; centre `c_a = log|α| + 2·log|β_a|` weighted, assert
  `Σ mult·c_a = 2·log B` (rel. tol 1e-18) per ideal.

## Fincke–Pohst sieve pricing (paired python spec, not this slot)

Runs locally (light) once export is banked; no CAS. Reuse K1a
code path: 50-digit embeddings, weighted L (19×18), LLL δ=0.99
basis of 2L + QR + unimodular U. Per ideal: enumerate all n with
`y=c_a+2L·n`, `‖y‖≤R_H+1.0` (R_H: 50.5/58.4/66.5/74.7/91.2 at
H=6/8/10/12/16), box-test `excess_H≤0`; survivor := excess≤0.
One pass at largest H; smaller-H survivors are subsets, `lbH`
recorded per point. Assert min |excess| over enumerated points
>1e-6 or re-run that ideal at higher precision.

Pricing measurements owed (sieve §2/§5), in order:
(i) control (iii) anchor: a=(1) centre `log|α|`, H=16 enumeration
must give 0 survivors, min excess_16>0.1 (K1a plateau ≥17 bits),
node/sol counts banked — this is the enumeration cost anchor
K1a never recorded; plus H=6/8/10 radii nodes-vs-radius.
(ii) ≥20 synthetic positives (planted β incl. B=2 instance
β=a19, r=rev(Φ₁₄) recovered at H=0; B≈29; B≥1e4 if π_P
available): required recovery 20/20 sieve+exact; record
nodes/ideal, exact sec/candidate, and Babai hit rate (predicted
≈0/20; ≥18/20 would refute sieve §0 heuristic and allow Babai
re-pricing — evidence decides).
(iii) ≥200 synthetic random cosets (Σ mult·c=2·log B, B from tier
norms): null distribution of min-lbH / nodes — the K1b-signal
comparator. Survivor count is *not* the signal (null λ(H=8)≈4e-9,
expected survivors ≈0; ≥3 at H=8 ⇒ K-sieve-anomaly: bug or α
special, exact-check before any escalation).
(iv) exact ideal counts κB at B=5e3/5e4 from step-1 DFS over
prime-ideal list (cheap, exact) printed before tier pricing —
sieve prices composite ideals κB, step 2 prices π(B).

Tier cost formula (sieve §5): π(B)·(call+export sec) +
κB·(enum sec/ideal) + (survivors+20)·(exact sec/candidate).
Illustrative pending anchors: 1–10 ms/ideal ⇒ T2 sieve 40–400 s
single-core (negligible vs step 2); ≥100 ms/ideal rivals step 2.
**K-sieve-cost:** extrapolated T2 enumeration >~2 core-hours, or
exact >60 s/candidate after modular top17 pre-check ⇒ do not
dispatch T2 as designed; price BKZ-on-2L redesign (venue/cost
unmeasured, no fplll/Sage locally) or stop R1. Ceilings unchanged:
T0+T1 = 1 medium slot, T2 = 1 medium sharded, then re-decision;
sieve implementation + controls ride inside T0+T1, not a new
medium slot. **Do not dispatch T1 on timing alone** — export +
controls (i)–(iii) are part of the gate.

## Controls (all must pass before any tier counts as run)

In-slot: clgp/fu, class-exp empty, exact norm per call (v1);
ROOT count 1+18; UNITLOG sum<1e-30; LOGVEC sum vs log NP<1e-20.
Downstream: root-permutation bijection match <1e-20; α centre
Σ mult·log|α|≈0; per-ideal centre sum=2·log B; control (iii)
H=16 zero survivors min excess>0.1; synthetic positives 20/20;
inherited T0 (i) planted recovery + (ii) B=2/29/43074 norm
calibration re-asserted in sieve script header. Any failure ⇒
K-sieve-bug stop: fix offline, re-run controls, no tier counts,
do not shrink H or widen sample in-slot.

## Script (verbatim; main creates target from this block, when authorised)

Delta vs v1 script: store `alpha` per call; after F2 block,
export phase at `realprecision=50`. Untested by construction
(no local gp): `polroots` on deg-37 g, `bnf.fu` element shape,
`nfbasistoalg` on units, and post-`bnfinit` precision raise are
the named syntax/semantics risks (precedent: `polrootsreal` +
`default(realprecision,..)` in landed c13/delta_class gp scripts;
complex `polroots` has no landed precedent in drafts/).

```gp
\\ swarm112_c19_R1_gp_calib2.gp -- C19 R1 timing + log-vector export.
\\ Spec: drafts/swarm112_c19_R1_gp_slot2.md (amends gp_slot v1 per
\\ sieve sheet). GRH=1 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0.
\\ Missing RESULT = failure even on EXIT:0.
default(parisize,2000000000);
main()={
 my(g=x^37+4*sum(i=0,36,x^i),t00=getwalltime());
 print("START swarm112_c19_R1_gp_calib2 gp=",version(),
       " parisize=",default(parisize)," sample=f1_4binsx8_p1000_2000");
 my(t0=getwalltime(),bnf=bnfinit(g,1),bnfinit_ms=getwalltime()-t0);
 print("stage bnfinit_done ms=",bnfinit_ms," clgp=",bnf.clgp[1],
       " cyc=",bnf.clgp[2]," fu=",#bnf.fu);
 if(bnf.clgp[1]!=1||#bnf.fu!=18,
   print("RESULT swarm112_c19_R1_gp_calib2 ABORT clgp=",bnf.clgp[1],
         " fu=",#bnf.fu," gate=UNDISCHARGED grh=1 delta_paid=0 closes=0");
   return);
 my(sel=List(),f2=List(),counts=vector(4),te=getwalltime());
 forprime(p=1000,2000,
   my(prs=idealprimedec(bnf,p),
      bin=if(p<1250,1,if(p<1500,2,if(p<1750,3,4))));
   for(j=1,#prs,my(pr=prs[j]);
     if(pr.f==1&&pr.e==1&&counts[bin]<8,
        counts[bin]++;listput(sel,[p,pr,bin]),
        if(pr.f>=2&&#f2<4,listput(f2,[p,pr])))));
 my(enum_ms=getwalltime()-te,n=#sel);
 print("stage enum_done ms=",enum_ms," selected=",n,
       " bins=",counts," f2_selected=",#f2);
 if(n<20,
   print("RESULT swarm112_c19_R1_gp_calib2 FAIL selected=",n,
         " gate=UNDISCHARGED grh=1 delta_paid=0 closes=0");return);
 my(times=vector(n),alphas=vector(n),first_ms=0,total_ms=0,max_ms=0);
 for(k=1,n,my(p=sel[k][1],pr=sel[k][2],bin=sel[k][3],
              np=idealnorm(bnf,pr),tc=getwalltime(),
              res=bnfisprincipal(bnf,pr,1),ms=getwalltime()-tc);
   if(#res[1]!=0,
     print("RESULT swarm112_c19_R1_gp_calib2 ABORT p=",p," NP=",np,
           " class_exp=",res[1]," gate=UNDISCHARGED grh=1",
           " delta_paid=0 closes=0");return);
   my(alpha=lift(nfbasistoalg(bnf,res[2])),
      nrm=abs(nfeltnorm(bnf,alpha)));
   if(nrm!=np,
     print("RESULT swarm112_c19_R1_gp_calib2 ABORT p=",p," NP=",np,
           " norm_alpha=",nrm," gate=UNDISCHARGED grh=1",
           " delta_paid=0 closes=0");return);
   alphas[k]=alpha;
   my(cs=if(type(alpha)=="t_POL",Vec(alpha),[alpha]),hb=0);
   for(j=1,#cs,my(c=cs[j]);
     hb=max(hb,if(numerator(c)!=0,logint(abs(numerator(c)),2)+1,0));
     hb=max(hb,if(denominator(c)>1,logint(denominator(c),2)+1,0)));
   times[k]=ms;total_ms+=ms;max_ms=max(max_ms,ms);
   if(k==1,first_ms=ms);
   print("CALL k=",k," bin=",bin," p=",p," NP=",np," ms=",ms,
         " gen_height_bits=",hb," e=0 norm_ok=1"));
 for(k=1,#f2,my(p=f2[k][1],pr=f2[k][2],np=idealnorm(bnf,pr),
                tc=getwalltime(),res=bnfisprincipal(bnf,pr,1),
                ms=getwalltime()-tc);
   print("F2 k=",k," p=",p," f=",pr.f," NP=",np," ms=",ms,
         " e_len=",#res[1]," pooled=0"));
 \\ --- export phase: precision raised only now, timing already banked
 my(tx=getwalltime());
 default(realprecision,50);
 my(roots=polroots(g),reps=List(),mults=List());
 for(j=1,#roots,my(r=roots[j]);
   if(abs(imag(r))<1e-40,listput(reps,real(r));listput(mults,1),
      if(imag(r)>0,listput(reps,r);listput(mults,2))));
 if(#reps!=19,
   print("RESULT swarm112_c19_R1_gp_calib2 ABORT reps=",#reps,
         " gate=UNDISCHARGED grh=1 delta_paid=0 closes=0");return);
 for(j=1,19,print("ROOT j=",j," re=",real(reps[j]),
       " im=",imag(reps[j])," mult=",mults[j]));
 my(logvec(a)=vector(19,j,log(abs(subst(a,x,reps[j])))));
 for(i=1,18,my(u=lift(nfbasistoalg(bnf,bnf.fu[i])),v=logvec(u),
               s=sum(j=1,19,mults[j]*v[j]));
   if(abs(s)>1e-30,
     print("RESULT swarm112_c19_R1_gp_calib2 ABORT unit=",i,
           " logsum=",s," gate=UNDISCHARGED grh=1",
           " delta_paid=0 closes=0");return);
   print("UNITLOG i=",i," v=",v));
 for(k=1,n,my(p=sel[k][1],np=idealnorm(bnf,sel[k][2]),
              v=logvec(alphas[k]),s=sum(j=1,19,mults[j]*v[j]));
   if(abs(s-log(np))>1e-20,
     print("RESULT swarm112_c19_R1_gp_calib2 ABORT logvec k=",k,
           " p=",p," logsum=",s," logNP=",log(np),
           " gate=UNDISCHARGED grh=1 delta_paid=0 closes=0");return);
   print("LOGVEC k=",k," p=",p," NP=",np," v=",v);
   print("COEFF k=",k," p=",p," NP=",np," c=",
         if(type(alphas[k])=="t_POL",Vec(alphas[k]),[alphas[k]])));
 my(export_ms=getwalltime()-tx,mean_excl=if(n>1,(total_ms-first_ms)/(n-1),0));
 print("RESULT swarm112_c19_R1_gp_calib2 n=",n," bins=",counts,
       " bnfinit_ms=",bnfinit_ms," enum_ms=",enum_ms,
       " first_ms=",first_ms," total_ms=",total_ms,
       " mean_ms_excl_first=",mean_excl," max_ms=",max_ms,
       " export_ms=",export_ms," logvecs=",n," unitlogs=18 roots=19",
       " f2_timed=",#f2," gate=DISCHARGED_timing_plus_export",
       " grh=1 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0",
       " elapsed_ms=",getwalltime()-t00)};
main();quit;
```

Note: `logvec` as a `my()`-bound closure and `subst(a,x,reps[j])`
for rational-coefficient `a` are the two least-precedented shapes;
if either fails, failure is a spec bug (fix offline, new spec),
not a gate verdict. `alphas[k]` stored at default precision are
exact rationals, so export-phase evaluation is exact-input.

## Dispatch / acceptance (main only, NOT authorised by this sheet)

Same as v1 with target `drafts/swarm112_c19_R1_gp_calib2.gp`:
create byte-identical, sha256 + pushed head recorded *before*
dispatch, `gh run list` dedupe check (concurrency group queues,
duplicate = second paid slot), dispatch `--ref
Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp
-f inner_timeout_seconds=1800 -f timeout_minutes=60 -f oai=false`.
Acceptance adds: 19 ROOT + 18 UNITLOG + n LOGVEC + n COEFF lines,
`export_ms` present, RESULT `gate=DISCHARGED_timing_plus_export`;
post-hoc: mean excl/incl first, median/p90/max, per-bin means,
export ms/vector, COEFF bytes/vector (tier coeff-dump decision),
root-permutation match vs K1a. Gate discharged = timing+export
only; T1 still needs sieve controls (i)–(iii) + exact κ counts.
Failure handling as v1 (timeout/OOM: bank partial CALL/LOGVEC,
no same-shape retry, no cap raise; ABORT class/norm/logsum:
escalate/stop, no tier runs; FAIL n<20: new spec).

RESULT swarm112_c19_R1_gp_slot2 amended_from=gp_slot_v1_per_sieve export=logvec19_50digit_plus_ROOT19_UNITLOG18_COEFF_sample_only ordering=root_match_bijection_lt1e-20_required sieve=FinckePohst_not_Babai_K-sieve-0 pricing=piB_call+export_plus_kappaB_enum_plus_top20_exact controls=in_slot_norm_logsum_downstream_iii_H16_synth20_null200 kill=mean1.40s_K-sieve-cost2coreh target=drafts/swarm112_c19_R1_gp_calib2.gp caps=inner1800_timeout60 dispatched=0 git_run=0 lean_run=0 gha_run=0 cas_run=0 grh=1 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 EXIT:0

Friction footer: v1 spec measured the expensive quantity
(bnfisprincipal time) and discarded the expensive object (the
generator), because the sieve sheet that needed log|β_a| was
written after the slot spec — two specs for one gate, sequenced
wrong. v2 also surfaces a second latent gap neither sheet named:
embedding ordering is part of the data, and an export without
roots/unit-logs to bind it would have burned a slot producing
unusable vectors. Rule: a calibration slot spec must list every
downstream consumer's required fields (including coordinate
ordering/basis binding) before fixing what the slot prints;
timing a computation whose output is thrown away is only valid
if re-running it is priced into the next slot. Measure: next
slot spec's RESULT line names its export fields and ordering
binding, or explicitly prices the re-run.
