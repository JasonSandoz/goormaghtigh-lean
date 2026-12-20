# Branch A t=12 + t=14 exports — port plan from t8/C13/C19 fast exporters

Date: 2026-12-19. FOCUS H2, disjoint scope: this file only.
No Lean, no git, no heavy CAS (light Legendre computation §2
only). Supersedes the launch mechanics in
`branchA_t12_pipeline.md` §6 and `branchA_t14_pipeline.md` §6
(legacy nfhilbert beta search, general exporter) — pipeline
math (normalisation, S, targets, outcomes) remains
authoritative. Inputs: both pipelines + field data,
`branchA_next_export.md` (t8 port, worked example), measured
runs C7/C13/C19/t8. Nothing committed (Jason: uncommitted
until both walls finished).

## 0. Why now, order, and what is already proved (measured)

    C7  rank17 ker1 sigma15/15 cond1=1 iso0 unconditional verifier PASS
    C13 rank43 ker2 sigma27/27 cond1=1 iso0 GRH=1
    C19 rank46 ker6 sigma39/39 cond1=1 iso1 GRH=1
    t8  rank25 ker3 sigma17/17 cond1=1 iso0 GRH=1 clgp trivial
        (70s wall; fast places 2.8s total, v2 Gram 1.2s at e=15)

t8 pilot passed with ker 3 ≤ threshold 5, so the marginal
machinery decision does not gate larger Branch A curves, and
the fast template (norm-image Gram, true quad/divisor rows,
global-rank acceptance) is calibrated at deg 13/15/25/37.

**Order: t14 before t12.** t14 (3∤t, 3 unramified) is a pure
scale-up of t8 — same shape, deg 27. t12 (3|t) has wild
ramified 3 (three e=3 primes, v3(d_K)=23): its v=3 local rows
have no Branch B/t8 template and are the structural unknown
(pipeline §2). t12 queues after t14 and, if the t6 pilot runs
first, after t6 — t6 is the cheapest evidence on ramified-3
rows. Do not let t12's cheaper Coleman side (p=5 Exact-3)
invert this: Selmer is the gate at both curves.

Thresholds (zero slack both): t12 ker≤9 PASS / =10 marginal /
≥11 stop; t14 ker≤11 / =12 / ≥13. Ker reported, never asserted.

## 1. Pinned numbers (pipelines §§2–4, do not re-derive in-script)

    t12: K=Q[z]/(g24), g24=z^23+4(z^22+...+1), sign (1,11), fu 11
      d_K=-2^22*3^23*131*1093*1677323*30156950740058633, index 2048
      S_fin={2,3,131,1093,1677323,30156950740058633}
      splitting: 2:(23,1)  3:(2,1),(3,1),(3,2)x3
        131:(2,1),(1,1),(1,2),(1,4),(1,14)
        1093:(2,1),(1,1),(1,2),(1,3),(1,7),(1,8)
        1677323:(2,1),(1,5),(1,16)
        P=30156950740058633:(2,1),(1,1)x2,(1,2),(1,3),(1,7)x2
      |S_K|=27, ambient 39, norm rows 7, targets 11/4/4/5/2/6=32
      M 39x39, fast dims [25,10,10,12,6,14], sigma localDim 25
      pi2=z^12/2 at gens[13]; rest 26 via bnfisprincipal
      no minimal-S (every S prime ramified/bad, no anchor)

    t14: K=Q[z]/(g28), g28=z^27+4(z^26+...+1), sign (1,13), fu 13
      d_K=-2^26*487*48779677*172948729*125247914016097
           *1659235422904441, index 8192, 3 unramified
      S_fin={2,3,487,48779677,172948729,125247914016097,
             1659235422904441}
      splitting: 2:(27,1)  3:(1,1),(1,2),(1,6)x4
        487:(2,1),(1,1),(1,2),(1,22)
        48779677:(2,1),(1,1),(1,3),(1,9),(1,12)
        172948729:(2,1),(1,1)x2,(1,4)x2,(1,15)
        125247914016097:(2,1),(1,2),(1,23)
        1659235422904441:(2,1),(1,1)x2,(1,2),(1,3),(1,5),(1,6),(1,7)
      |S_K|=33, ambient 47, norm rows 8, targets 13/5/3/4/5/2/7=39
      M 47x47, fast dims [29,12,8,10,12,6,16], sigma localDim 29
      pi2=z^14/2 at gens[15], pi_{3,1}=-1-z at gens[16], rest 31
      minimal-S cross-check 41x41 (drop above-3), same ker

Both: index pure 2-power (no 269-style odd index prime, no
enlarged-S audit owed unless marginal), D0 counted, torsion
not subtracted, d0 from uD0=1/sum(i=0,2t-2,x^i) via
bnfisunit, d0≠0 and M·d0=0 asserted before rank report.

## 2. Base file and literal→formula port

Base: parametrise `drafts/t8_selmer_fast.gp` →
`drafts/t14_selmer_fast.gp`, then t14 → `drafts/t12_selmer_fast.gp`
(chain C13→C19→t8→t14→t12; do not resurrect
`selmer_export_general.gp`, fast port never applied, no true
rows). Legacy exporters untouched.

    t14: deg15->27, amb28->47, NV5->7, fu7->13, piIdx9->15,
      idealstar exp31->55 (=2e+1), cyc16->26, fcurve i=1..27,
      targets [7,5,3,3,4]->[13,5,3,4,5,2,7], norm6->8,
      local22->39, M28->47, sigma sigStageFast(gens,47,14,
      dec[1][1],15,...,d0,[1]) gate 29/29 reported
    t12: deg27->23, amb47->39, NV7->6, fu13->11, piIdx15->13,
      idealstar exp55->47, cyc26->24, fcurve i=1..23,
      targets ->[11,4,4,5,2,6], norm8->7, local39->32,
      M47->39, sigma (gens,39,12,dec[1][1],13,...) gate 25/25

Norm test sets (iso fallback only; least nonsquare unit
computed this session, light Python Legendre):

    t12: v2{-1,2,5} v3{2,3} v131{2,131} v1093{2,1093}
         v1677323{2,1677323} vP{3,P}   (2 square mod P)
    t14: v2{-1,2,5} v3{2,3} v487{3,487} v48779677{2,48779677}
         v172948729{11,172948729} v125247914016097{5,...}
         v1659235422904441{11,...}
    constraint-rank assert 3 at v2, 2 at odd v, per place

Curve-specific deviations:

- **t14 gate 0 (before Selmer spend):** deg 27 composite —
  `nfsubfields`/`polgalois` first (pipeline §1). Subfield of
  deg 3/9 ⇒ assess quotient/norm descent before paying deg-27
  bnfinit; none ⇒ record and proceed. One light serialized
  job; does not block t12 prep.
- **t14 a16 pinning:** -1-z at the f=1 prime above 3 (t8 a9
  pattern), excluded from `rest`, triangularity asserted; if
  dropped, minimal-S deletion re-derived from actual gens
  order, never stale indices.
- **t12 -1-z slot:** N(-1-z)=3, v=1 at exactly one f=1 prime
  above 3 ((2,1) or (3,1)); identify by idealval matching,
  pin or record bnfisprincipal either way (pipeline §3).
- **h_K gate before ambient (both):** clgp unknown at both
  curves. nfinit asserts (disc/index/sign/basis vs field
  draft) → bnfinit GRH-labelled, print clgp and branch:
  trivial ⇒ template proceeds, quotient certify after export
  in separate capped slot (C13 quotient EXIT:124 precedent —
  never blocks queue, GRH label stands until it returns 1);
  Cl[2]≠0 ⇒ bnfisprincipal e≠0 is the pre-registered STOP,
  switch to bnfsunit ambient, record fake dim + ker-psi
  budget (9−fake t12, 11−fake t14). Never silently enlarge S.

## 3. Local rows: fast path mandatory, budgets from measured runs

- **v=2 Gram: `gram2NormImage(2t-1)` only** (t12 e=23, t14
  e=27). nfhilbert at P2 banned (C13: single call >2min at
  e=25). Measured Gram: e=15 1.2s, e=25 31.4s, e=37 117.8s.
  Budgets: t12 ≤31s, t14 ≤60s by interpolation; gates basis
  rank 25/29, per-b image rank 24/28, ker dim 1 per b, Gram
  symmetric full rank; per-b ms printed, first-b >120s =
  stop/redesign.
- **Odd places:** coordOdd + per-prime 2x2 Gram, 3 nfhilbert
  per component: t12 components 26 ⇒ 78 calls, t14 32 ⇒ 96
  calls + odd-only spot-checks (FAST_SPOT vi>1). Measured:
  t8 ≤0.6s/place deg15, C19 up to 175s at p≈3.9e11 deg37.
  Largest p here 3.0e16 (t12) / 1.7e15 (t14) at deg 23/27 —
  per-place ms printed, any place >300s named and checkpointed
  before proceeding; do not pre-promise total. coordOdd
  norm-Legendre correct for even f — do not "fix" (f up to
  23 here).
- **Nonsquare search:** cubic family `1+a*x+b*x^2+c*x^3`,
  a,b,c∈0..5 from the start (C19 f=18 trap; f=22/23 primes
  here). Ladder cubic 0..10 → quartic, logged; light
  nfinit-only probe before any whole-exporter rerun.
- **True rows primary** (point → quad/divisor, global-rank
  acceptance, depUsed logged), classify cap 20000. Family C
  Hensel: m≤4 v=2, m≤6 v=3 (t14; t12 v=3 see below); p≥131
  quad-only, factorisation cert named escalation. Point-span
  prior: v2 ~3/target, v3 possibly 0 — disk filtration, do
  not widen point families. Iso same-run fallback only,
  ALGEBRAIC-B2a flag, isoUsed in RESULT (C19 iso1 precedent).
- **t12 v=3 is the one untemplated block.** Wild ramification:
  square test on f_12(y0) genuinely 3-adic, Legendre-only is
  wrong (pipeline §3); coordOdd/Gram at e=3 primes is
  formally same code but unvalidated — require odd spot-check
  at v=3 to pass before trusting its 4 rows, and log v=3
  block cumrank separately. Span/rank short isolated to v=3
  ⇒ diagnose there first, not global normalisation.
- **Logging:** cumrank per block + row provenance; heartbeat
  every stage; span without global-rank increment is not
  progress (C7 rank-14 lesson).

## 4. Run protocol and acceptance

Pre-flight each: free memory, script sha256, sage-env GP
(`PATH=$HOME/miniforge3/envs/sage/bin:$PATH`), definitions-load
DEFS_OK. One heavy CAS at a time, main agent only.

    timeout 1800 gp -q drafts/t14_selmer_fast.gp \
      > drafts/pari_20261219_t14_selmer_fast1.log 2>&1; echo EXIT:$?
    timeout 1800 gp -q drafts/t12_selmer_fast.gp \
      > drafts/pari_20261219_t12_selmer_fast1.log 2>&1; echo EXIT:$?

1800 not 3600: stage budgets sum well under; hitting it means
silent gate failure — diagnose from heartbeat, do not extend.
JSON empty-guarded + verifier same slot; RESULT tokens rank,
kerDim, sigma_rank=/29|/25, cond1, g0ok, isoUsed, depUsed,
GRH, clgp. Exploratory until verifier passes.

Routing (pre-registered, pipelines §4):
- PASS (t14 ker≤11 / t12 ker≤9, iso0, cond1=1): Coleman next
  — t14 p=3 two-disk 3∤a0 gate, t12 p=5 Exact-3 a0 gates —
  plus generator/Stoll decision from ker/cond1. t14 PASS
  transfers template to t16/17; t12 PASS is first ramified-3
  evidence for t6/9/15/18.
- MARGINAL (ker=12 / 10): unit bound sharp; marginal order
  per pipelines (enlarged-S audit t12, rank g−1 Coleman,
  Stoll, sieve, 4-descent). Decide with data, no rerun hoping.
- STOP (ker≥13 / ≥11, d0∉ker, span short after true+iso):
  diagnose S/pairing/normalisation (t12: v=3 first); rerun C7
  calibration if shared code changed. Nothing quoted.
- clgp nontrivial: §2 branch, ambient redesign before rerun.

## 5. What these exports do not settle

Coleman generator span (rank≤11/9) untouched — ker basis is
its input, export even if ker>1. GRH removal: certify at
deg 23/27 is C13-sized or harder, separate capped slots.
t12 Coleman genus-11 BBK scaling and t14 genus-13 Frobenius
probe only after Selmer PASS. Assembly/GateCert3 separate.

## Friction footer

- Slowed by: t12/t14 launch specs predated the fast exporter
  (legacy beta search + general-exporter env spec in both
  pipeline §6s); reconciling surviving math vs stale
  mechanics, again — third occurrence (t8, now t12/t14).
- Guessed: nothing numeric — dims/targets from pipelines,
  norm test sets computed Legendre this session, budgets
  interpolated from measured e=15/25/37 Grams and labelled.
  Genuinely unknown and gated, not assumed: clgp at both
  curves, t14 subfields, t12 v=3 row behaviour, odd-place
  nfhilbert price at p~1e16/deg23.
- Rule: when a template PASS lands, same-turn supersede every
  queued curve's launch spec (base file + literal table +
  measured budgets + traps: cubic nonsquare, classify cap,
  empty-JSON guards, nfhilbert-at-P2 ban). Pipeline §6s that
  still name legacy mechanics are how a solved EXIT:124 gets
  scheduled twice; export plan per curve-pair, written before
  the slot, is the fix.
