# swarm112 — C19 R1 gp slot spec: bnfisprincipal timing calibration

Date: 2026-12-21. SPEC ONLY — nothing dispatched, no git/Lean/GHA/CAS
run in this lane; the only file written is this sheet. H2 OPEN.
Ceilings on every label: **GRH=1, isoUsed=1, kerDimUpper=7,
delta_paid=0, closes=0.** This slot is calibration/prep, not math
progress toward closing; it produces no (B_max,H) absence statement.

## Why this slot exists (gate state)

`drafts/swarm112_c19_R1_T0.md`: controls (i)+(ii) PASS, B≤100 census
done, but the ideal sheet's calibration gate
(`drafts/swarm112_c19_R1_ideal.md` §3) is **UNDISCHARGED** — no
`gp`/PARI or Sage on this host, so `bnfisprincipal` per-prime-ideal
cost at deg 37 is unmeasured and T1 (B_max=5·10³, ≈669 prime ideals)
is not dispatchable on current evidence. `bnfinit ≈113 s` is
recorded elsewhere, not re-measured. This spec is the exact GHA gp
slot that discharges the timing half of the gate. It does **not**
discharge the sieve half: Babai+box survivor rate at H=6/8/10,
exact-stage nodes/survivor, and control (iii) remain unmeasured
(no sieve code exists yet) and are still owed before/within T1.

## Slot definition (exact)

- Workflow: `.github/workflows/heavy-slot.yml`, `kind=gp`
  (installs `pari-gp` via apt, runs `gp -q <target>` under
  `/usr/bin/time -v`, uploads `slot-out/` incl. `slot.log`).
- Target (to be created by main from the verbatim script below,
  committed/pushed before dispatch — GHA checks out the ref, not
  the working tree): `drafts/swarm112_c19_R1_gp_calib.gp`.
- Ref (mandatory, wrong-ref runs are vacuous):
  `Goormaghtigh.goormaghtigh_conjecture.R1.H2`.
- Caps (frozen; `timeout_minutes` is headroom only, no raise
  without Jason): `inner_timeout_seconds=1800`,
  `timeout_minutes=60`. Sizing: bnfinit ~113 s recorded + 32 calls;
  the cap absorbs up to ~52 s/call before timeout, and a timeout
  with <20 completed calls is itself a pricing verdict (mean
  ≳85 s/call ⇒ T2 step 2 ≫ K1b-cost kill line, see below) — do
  not re-dispatch same shape or raise the cap on timeout.
- `parisize=2000000000` in-script (standing precedent, 50 existing
  gp scripts); never shrink it to fit. Peak RSS is read from
  `/usr/bin/time -v` in slot.log, not from virtual parisize.
- One slot, no sharding: the gate is explicitly *one* bnf session,
  and bnfinit amortisation is part of what is being measured.

## Sample design (pre-registered, do not widen in-slot)

Field: `g = x^37 + 4*sum(i=0,36,x^i)` (C19 gpoly, deg 37).
`bnf = bnfinit(g,1)` once, timed separately; assert
`bnf.clgp[1]==1` and `#bnf.fu==18`, else RESULT ABORT + escalate
(nontrivial class contradicts the recorded GRH clgp; do not
silently drop ideals — ideal sheet §2 step 2).

Enumeration pass (timed separately as `enum_ms`, step-1 cost data):
`idealprimedec(bnf,p)` for every prime `p∈[1000,2000]`. Selection,
deterministic, stratified by p to expose any p-dependence of
per-call cost across the gate range: four bins
[1000,1250), [1250,1500), [1500,1750), [1750,2000]; take the first
8 degree-1 (`f==1`, `e==1`) prime ideals encountered per bin, in
ascending-p order, **32 calls total** (gate minimum is ≥20; the
margin absorbs a bin coming up short). Only f=1 ideals are pooled
into the pricing rate: they dominate T1/T2 (≈π(B) calls), while
f≥2 at p∈[10³,2·10³] has NP≈10⁶–4·10⁶, outside T2's NP≤5·10⁴, so
pooling them would misprice the tiers. Up to 4 f≥2 ideals from the
same range are timed **after** the main sample, labelled `F2`,
reported separately, never pooled; if the cap eats them, nothing
is lost. If the main sample totals <20, RESULT FAIL and the gate
stays undischarged — widening the p-range is a new spec, not an
in-slot fix.

Per call, in ascending-p order (as a tier shard would run):
`res = bnfisprincipal(bnf,pr,1)` timed with `getwalltime()`
around that call only (enumeration, norm check, and height
computation outside the timed region). Assert per call:
`#res[1]==0` (empty class-exponent vector) and
`|nfeltnorm(bnf,alpha)| == idealnorm(bnf,pr)` exactly, where
`alpha = lift(nfbasistoalg(bnf,res[2]))`. Any failure: print the
offending p/NP and RESULT ABORT — a norm mismatch is a bug stop,
a nontrivial class is an escalate stop; neither is a timing datum.
Print one `CALL` line per completed call (p, NP, ms, generator
coefficient height in bits — height is data for step-3/4 pricing,
the generator itself is not printed). First call reported
separately (`first_ms`): lazy-init effects, if any, must not
contaminate the rate, so pricing uses mean **excluding** first,
with mean-including-first, median, p90, max computed post-hoc
from the CALL lines (local exact arithmetic on banked log, no
second slot).

## Script (verbatim; main creates the target from this block)

```gp
\\ swarm112_c19_R1_gp_calib.gp -- C19 R1 bnfisprincipal timing gate.
\\ Spec: drafts/swarm112_c19_R1_gp_slot.md. One bnf session,
\\ 32 f=1 prime ideals, p in [1000,2000], 4 bins x 8, then <=4 f>=2
\\ labelled F2 (never pooled). GRH=1 isoUsed=1 kerDimUpper=7
\\ delta_paid=0 closes=0. Missing RESULT = failure even on EXIT:0.
default(parisize,2000000000);
main()={
 my(g=x^37+4*sum(i=0,36,x^i),t00=getwalltime());
 print("START swarm112_c19_R1_gp_calib gp=",version(),
       " parisize=",default(parisize)," sample=f1_4binsx8_p1000_2000");
 my(t0=getwalltime(),bnf=bnfinit(g,1),bnfinit_ms=getwalltime()-t0);
 print("stage bnfinit_done ms=",bnfinit_ms," clgp=",bnf.clgp[1],
       " cyc=",bnf.clgp[2]," fu=",#bnf.fu);
 if(bnf.clgp[1]!=1||#bnf.fu!=18,
   print("RESULT swarm112_c19_R1_gp_calib ABORT clgp=",bnf.clgp[1],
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
   print("RESULT swarm112_c19_R1_gp_calib FAIL selected=",n,
         " gate=UNDISCHARGED grh=1 delta_paid=0 closes=0");return);
 my(times=vector(n),first_ms=0,total_ms=0,max_ms=0);
 for(k=1,n,my(p=sel[k][1],pr=sel[k][2],bin=sel[k][3],
              np=idealnorm(bnf,pr),tc=getwalltime(),
              res=bnfisprincipal(bnf,pr,1),ms=getwalltime()-tc);
   if(#res[1]!=0,
     print("RESULT swarm112_c19_R1_gp_calib ABORT p=",p," NP=",np,
           " class_exp=",res[1]," gate=UNDISCHARGED grh=1",
           " delta_paid=0 closes=0");return);
   my(alpha=lift(nfbasistoalg(bnf,res[2])),
      nrm=abs(nfeltnorm(bnf,alpha)));
   if(nrm!=np,
     print("RESULT swarm112_c19_R1_gp_calib ABORT p=",p," NP=",np,
           " norm_alpha=",nrm," gate=UNDISCHARGED grh=1",
           " delta_paid=0 closes=0");return);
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
 my(mean_excl=if(n>1,(total_ms-first_ms)/(n-1),0));
 print("RESULT swarm112_c19_R1_gp_calib n=",n," bins=",counts,
       " bnfinit_ms=",bnfinit_ms," enum_ms=",enum_ms,
       " first_ms=",first_ms," total_ms=",total_ms,
       " mean_ms_excl_first=",mean_excl," max_ms=",max_ms,
       " f2_timed=",#f2," gate=DISCHARGED_timing_only",
       " grh=1 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0",
       " elapsed_ms=",getwalltime()-t00)};
main();quit;
```

## Dispatch command (main only, after preconditions)

Preconditions: (a) create `drafts/swarm112_c19_R1_gp_calib.gp`
byte-identical to the block above, `sha256sum` it and record the
sha in the dispatch note; (b) commit/push within Jason's standing
H2 approval scope and record the pushed head sha (slot.log prints
head/target/EXIT/elapsed/RSS, not target sha256 — the recorded
sha + head pair is what binds the run to these bytes);
(c) `gh run list` check for an existing run of this kind+target
to bank instead of duplicating (concurrency group
`heavy-slot-gp-drafts/swarm112_c19_R1_gp_calib.gp` queues, does
not cancel — a duplicate dispatch is a second paid slot).

```bash
cd ~/workspace/goormaghtigh-lean
sha256sum drafts/swarm112_c19_R1_gp_calib.gp   # record; STOP if script edited since spec
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=gp \
  -f target=drafts/swarm112_c19_R1_gp_calib.gp \
  -f inner_timeout_seconds=1800 \
  -f timeout_minutes=60 \
  -f oai=false
```

## Acceptance (artefact bundle, never run colour)

Download the `heavy-slot-log` artefact; bank `slot.log`
fresh-dated in drafts/ (e.g.
`drafts/banked_20261221_c19_R1_gp_calib_<runid>.log`). Gate
(timing half) is DISCHARGED iff all of: slot.log head sha =
recorded pushed head; `EXIT:0` and `elapsed_seconds` present;
peak RSS quoted from `/usr/bin/time -v`; gp version in START;
`bnfinit_done` with clgp=1, fu=18; ≥20 `CALL` lines each
`e=0 norm_ok=1`; final `RESULT … gate=DISCHARGED_timing_only`.
Missing RESULT = failure even on EXIT:0. Then post-hoc from CALL
lines: mean excl/incl first, median, p90, max, per-bin means
(p-dependence check), generator height-bits range; fold into
`swarm112_c19_R1_T0.md` successor note + STATUS/plan per standing
md-update rule (main).

Pricing read-off (ideal sheet §3 formula, step 2 only):
tier cost ≈ π(B)·mean_excl_first + bnfinit per shard
(shards ≥500 prime ideals). Pre-computed decision lines:
K1b-cost kill (T2 step 2 > ~2 core-hours) ⇔ mean > 7200/5133
≈ **1.40 s/call**; T1 step 2 = 669·mean (0.1 s→67 s, 0.5 s→335 s,
1 s→669 s, 1.4 s→937 s, 5 s→3345 s, each + ~113 s bnfinit/shard
as re-measured). Mean above the kill line ⇒ do not dispatch T2
as designed (redesign or stop R1, ideal sheet §4); mean below
it prices T1/T2 step 2 only — T1 dispatch still needs the sieve
half of the gate (survivor rate H=6/8/10, exact-stage
nodes/survivor, control (iii)) and the T0+T1 = 1 medium slot
ceiling accounting, unchanged by this slot.

Failure handling, pre-registered: timeout/OOM ⇒ bank partial
CALL lines, rate is a lower bound from completed calls only,
gate undischarged if <20 completed, no same-shape retry, no cap
raise without Jason; ABORT clgp/fu/class ⇒ escalate, α/target
re-derivation question (K0-adjacent), no tier runs; ABORT norm
⇒ script/field bug, fix offline against T0 controls, new spec;
FAIL selected<20 ⇒ sample-design miss, new spec (do not widen
range ad hoc). None of these outcomes moves any ceiling label.

RESULT swarm112_c19_R1_gp_slot spec=exact kind=gp target=drafts/swarm112_c19_R1_gp_calib.gp sample=f1_32_4binsx8_p1000_2000_plus_f2le4_unpooled caps=inner1800_timeout60 parisize=2e9 kill_line_mean_s=1.40 dispatched=0 git_run=0 lean_run=0 gha_run=0 cas_run=0 gate=UNDISCHARGED_until_slot grh=1 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 EXIT:0

Friction footer: this spec exists because T0 was dispatched as a
light local slot whose defining measurement needed gp the host
lacks — discovered at execution, not dispatch (T0 friction). The
fix applied here is naming the exact venue/binary/caps/sample in
advance, but two residual frictions remain: the embedded .gp
script is untested by construction (no local gp), so a syntax or
PARI-semantics slip (e.g. `res[2]` shape, `nfbasistoalg` argument
form — both copied from landed bddf_*_pairing.gp precedent, not
verified for this field) would burn the slot on a bug instead of
a measurement; and acceptance depends on main binding target
sha256 + pushed head by hand because slot.log does not print the
target hash. Rule: calibration specs embed the verbatim script
plus its precedent sources for every CAS call shape, and the
dispatch note records sha+head before dispatch, never after.
Measure: slot returns RESULT+EXIT on first dispatch with ≥20
CALL lines, or the failure is a priced outcome (timeout/kill
line), not a syntax error.
