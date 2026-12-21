# t=3 next, exact queue — after t4/t5 (2026-12-19, swarm5 7/10)

No Lean/git/heavy CAS run for this draft; only this file created.
Base: drafts/small_t_next.md Step C–E, drafts/t3_small_curve_pipeline.md
G1–G6, drafts/status_2217.md, drafts/t45_verify_report.md.
Nothing here closes C3/H2. Rename Zone3 -> C3 in all new files.

## 0. Premise: what "t4/t5 done" does and does not give t3

- t4: kerDim=1=threshold, cert=1 (41ms). t5: kerDim=2=threshold,
  cert=1 (151ms). Both Selmer runs GRH=1; both exports are per-t
  schema-v1 and FAIL drafts/generic_selmer_verifier.py on
  `schemaVersion: expected 2` before any finite check
  (t45_verify_report.md). Lesson imported below: a t3 fast export
  is discovery only; no "unconditional/verifier-backed" wording
  until a schema-v2 export (certify recorded in-export) passes.
- t3 certify is ALREADY done, do not rerun: the toy rung was
  mode=full on the deg-5 field,
  drafts/pari_20261219_t3_certify_toy2.log:
  `RESULT t3_certify mode=full cert=1 clgp=1 fu=2 total_ms=24`
  (gp [2,17,4]). Cite toy2, never toy1 (stack warning only, no
  RESULT — same miscite trap as t4_certify.log). Caveat: certify_one
  asserts no clgp/fu at t<6 (exp=0), so basis/units/dec identity
  vs the claimed data is still owed = Step 1 probe, not certify.
- t3 route is NOT Exact-3: threshold t-3=0, expected kerDim=1
  (rank 1, genus 2). Pre-register the expected "failures" so they
  are not misread as bugs: make_exporter gate will print
  `FAIL_ker_above_threshold`, slack=-1; verifier needs
  `--allow-over-threshold` and the export is non-canonical by
  design. Closure = G3 rank=1 + G4 p=13 Coleman/MW-sieve, both
  halves together; sieve alone does not close.

Serial order (main agent; one heavy CAS at a time; Lean last,
serialized): 1 probe -> 2 fast Selmer -> 3 schema-v2+verifier ->
4 rank -> 5 Coleman probe -> 6 Coleman 16-disk -> 7 v2 structure
+ wiring. Steps 4 (light python) may run while 5 waits for the
CAS slot; nothing else parallelises.

## 1. G1 field probe (PARI, cap 300s, seconds expected)

Exact command (top-level statements only; GP multi-line-def trap):

    cd ~/workspace/goormaghtigh-lean
    PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 300 gp -q \
      > drafts/pari_20261219_t3_field_probe1.log 2>&1 <<'GP'; echo EXIT:$?
    default(parisize,2000000000);
    print("START t3_field_probe gp=",version());
    g=x^5+4*sum(i=0,4,x^i);
    nf=nfinit(g);
    print("disc=",nf.disc," zk=",nf.zk);
    for(i=1,3,my(p=[2,3,23][i],dec=idealprimedec(nf,p));print("dec p=",p," n=",#dec," ef=",vector(#dec,j,[dec[j].e,dec[j].f])));
    bnf=bnfinit(g,1);
    print("clgp=",bnf.clgp," fu=",bnf.fu);
    print("RESULT t3_field_probe disc=",nf.disc);
    quit;
    GP
    grep -E 'START|disc=|dec |clgp=|RESULT' \
      drafts/pari_20261219_t3_field_probe1.log

Acceptance, all required before Step 2: RESULT present (missing =
failure even on EXIT:0); disc=2^8*3^5*23=1430784; zk matches claimed
{1,z,z^2,z^3/2,z^4/2} up to basis change; clgp order 1, fu count 2
with units matching u1=-3-z, u2=(-2-4z-4z^2-z^3)/2 up to unit
equivalence (record the equivalence, do not eyeball); n2=1 prime
above 2 (see Step 2 — template breaks otherwise).
Kill: hK>1, disc/basis mismatch, or n2!=1 => stop; Selmer ambient
and rank-1 claim re-examined, make_exporter not run on guesses.
Expiry at 300s: record, do not extend silently (deg-5 expiry would
itself be a finding vs t3 certify 24ms / t4 41ms / t5 151ms).

## 2. G2 fast Selmer export (cap 900s, seconds expected)

Fill amb/targets ONLY from Step 1 dec counts n2,n3,n23
(S={2,3,23} = disc primes, no omitted model-bad prime):
amb = t+|S_K| = 3+n2+n3+n23, which must equal the template's
4+(n3+n23) (gens: -1, u1, u2, x^3/2, then principal gens above
odd S) — equality iff n2=1, already gated. targets=[2,n3-1,n23-1]
(v2: t-1=2; odd v: #primes above v minus 1, as t4/t5).
Norm tests fixed, least nonsquares recomputed: 3->2 is in the
[-1,3] pair shape used at t4/t5; 23->5 (squares mod23 are
1,2,3,4,6,8,9,12,13,16,18; 5 absent). Rows check before running:
normrows 4 + local (2+(n3-1)+(n23-1)) = amb, so M is square and
kernelCert is emitted iff kerDim=1 — verify this arithmetic in
the log header, do not assume it.

    python3 drafts/make_exporter.py 3 $AMB '[2,3,23]' \
      '[2,$((N3-1)),$((N23-1))]' '[[-1,2,5],[-1,3],[5,23]]' \
      drafts/t3_selmer_fast.gp
    PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 900 \
      gp -q drafts/t3_selmer_fast.gp \
      > drafts/pari_20261219_t3_selmer_fast1.log 2>&1; echo EXIT:$?
    grep -E 'dec |rest=|RESULT|gate' \
      drafts/pari_20261219_t3_selmer_fast1.log

($AMB/$N3/$N23 set by hand from Step 1 log in the same shell;
expected kerDim is reported, never asserted — exporter already
honours this, do not hand-patch the generated .gp.)

Gate: kerDim=1, kerEqD0=1, Md0ok=1, isoUsed=0 (else quote
kerDimUpper=kerDim+isoUsed), gate=FAIL_ker_above_threshold
EXPECTED (threshold 0, slack -1) => proceed; this is the rank-1
input to G4, not a failure. kerDim=0 => bug (d0 in ker, d0!=0).
kerDim>=2 => rank could be 2=genus, Chabauty dies: stop, re-scope
(MW sieve alone insufficient), do not staff Coleman.
Cond2/Stoll halving: not applicable at t3 (no Exact-3); do not
queue halve() here — C13 remains first real cond2 gate.

## 3. Schema-v2 re-export + verifier (light, no CAS slot for verifier)

Repeat the t4/t5 lesson in reverse: fast v1 JSON
(drafts/t3_selmer_fast.json, sibling file required — t5's
log-only JSON cost an extraction step) is discovery only.
Re-export schema-v2 via the general exporter with certify
recorded in-export (certifyMode=2, certifyResult=1, from Step 0
toy2 log; normalisation string mentioning S-unit/D0/torsion not
subtracted; threshold=0, expectedKerDim=1), then:

    python3 drafts/generic_selmer_verifier.py --allow-over-threshold \
      --require-no-omitted --expect-t 3 --expect-primes 2,3,23 \
      drafts/t3_selmer_v2.json; echo EXIT:$?

Require exit 0. Do NOT pass --canonical (kerDim 1 > threshold 0
is non-canonical by design; a canonical FAIL here is expected
noise, pre-registered). If the general exporter cannot emit t3
v2 yet, stop at "kerDim=1 exporter-asserted, cert=1 separate
log" — exactly the t4/t5 wording ceiling — and queue the
exporter fix; never summarise as unconditional/verifier-backed.

## 4. G3 rank exactly 1 (light python + labelled bridges)

Order: (a) reconcile jac-order tables FIRST (7,23,24,109 in
h2_n6_chabauty.lean vs 7,35,120,133,208 zones readme, different
primes) — one recomputed table with script, before either cited;
(b) D0 nontorsion via torsion-trivial (gcd of jac orders =1 +
reduction-injectivity bridge, labelled) OR -z nonsquare witness
prime (rank_lower_bound_c7.md pattern, compute p,r for t=3);
(c) rank<=selmerDim=1 labelled bridge B3. Output: rank=1,
Sha[2]=0 in D0-counted normalisation, each bridge labelled.
Kill: tables irreconcilable or D0 torsion not excluded => G4
annihilator count (g-r=1) is unfounded; stop before Sage.

## 5. G4 Coleman calibration, probe first (Sage, caps 300s/900s)

Model u=4y, v=16(2x+1), v^2=u^5+4u^4+16u^3+64u^2+256u+256;
known disks (0,3),(0,10) mod13; #C3(F13)=16; orbit green
(c3_mod13_sieve.lean). Existing general script is single-disk
slice-shaped, so probe its API surface at t3 before any 16-disk
script is written (cheapest Coleman test in the project:
genus 2, rank 1, 1 annihilator — if Sage Coleman fails here,
Branch B p=3 plan is in trouble early and cheaply):

    PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 300 \
      sage drafts/sage_coleman_general_script.py --t 3 --prime 13 \
      --disk zeroZero --probe \
      > drafts/sage_20261219_t3_coleman_probe1.log 2>&1; echo EXIT:$?
    PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 900 \
      sage drafts/sage_coleman_general_script.py --t 3 --prime 13 \
      --disk zeroZero --probe-coleman \
      > drafts/sage_20261219_t3_coleman_probe2.log 2>&1; echo EXIT:$?

Require RESULT line in each; record exact working Sage calls /
basis factor (omega_i=u^i du/(2v) vs Sage basis) in the log
summary before trusting any number. Probe failure => fix script
names, rerun probe only; never jump to production precision.

## 6. G4 production: 16-disk export (script owed, cap 1800s)

New script (drafts/sage_coleman_t3_p13.py, swarm-written,
main-run) spec, frozen before running: prec>=6 export, guard
recorded; log vector L=int_inf^(0,3)(omega0,omega1); annihilator
row a primitive mod13^prec, a.L=0 mod13^prec; c0 for all 16
residue disks; lead gate c0!=0 mod13 (or first coeff unit) off
known disks; known disks series c1 t+... with c1 unit mod13
(simple zero), tail via padic13_tail_strict shape; gate shape
stated as alpha0-unit/c_e Newton polygon (j0 sets insufficient,
Branch A audit). JSON export + independent light verifier
(parameterised, no hardcoded dims) before any Lean use.
Kill: c1=0 mod13 => subdisk mod13^2 refinement, re-queue, do
not force; a=0 mod13 => precision/generator wrong, stop.
Expiry at 1800s: record stage reached, no silent cap extension.

## 7. G5/G6 structure v2 + wiring (Lean serialized, main only)

Do NOT instantiate current ChabautyHypotheses (no membership
field, h2_n6_chabauty.lean:313-322). v2: points_exhaustive or
direct chabauty13 field over x y, C1/C2/C3 labelled subfields,
F2KernelCert from Step 2/3, per-field OBLIGATIONS rows at
creation, rows 30-35 superseded with mapping. Then, in order:
v2 instance -> no_repunit_six (all y>=2) -> h_zone3_t3
(zones master :120) -> closed_small_t split by t (t4/t5 fields
remain; t3 discharged-elsewhere noted) -> R3 H4 t<=5 still
needs t=2 (genus 1, separate leaf, scope explicitly), t4, t5
wiring. Minimal Mathlib imports only; serialized check + axiom
scratch main-agent only; STATUS.md updated same turn each log
lands, one live status sheet superseded in place.

## Acceptance / honesty rules (all steps)

RESULT line + EXIT + tool/version/GRH flag in every log; missing
RESULT = failure. kerDim quoted as computed with slack vs
threshold 0 in same line. Certify: full=1 already on disk
(toy2) — class/unit side only, merged in-export at Step 3
before any unconditional wording. Expected values (kerDim=1,
gate FAIL_ker_above_threshold, verifier non-canonical) are
pre-registered reports, never asserts and never failures.

## Friction footer
- Slowed: t3 certify already existed under a "toy" name and t4/t5
  verifier failure postdates small_t_next, so both base files
  misstate the t3 starting line; amb/targets still cannot be
  literal numbers until Step 1 dec counts land (deliberate:
  do-not-guess-amb rule), hence $AMB/$N3/$N23 with the n2=1
  template gate derived instead. General Coleman script is
  single-disk slice-shaped; 16-disk t3 script does not exist.
- Guessed: probe/Selmer seconds (extrapolated t3 certify 24ms,
  t4/t5 certify 41/151ms; caps 300/900 kept anyway); Coleman
  prec>=6 and 1800s cap (no t3 Sage timing on disk; probe
  Steps 5 measures before production); n2=1 (gated, not assumed).
- Rule: pre-register expected-failure tokens (gate/verifier/
  canonical) in the launch brief whenever threshold<expected
  kerDim, and name certify logs by mode+RESULT, never "toy",
  when the run is the real full certify.
