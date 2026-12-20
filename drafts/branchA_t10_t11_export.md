# Branch A t=10/11 export: port t=8 fast exporter

Date: 2026-12-19. FOCUS H2, disjoint scope: this file only.
No Lean, no git, no heavy CAS. Supersedes launch mechanics in
`branchA_t10_pipeline.md` / `branchA_t11_pipeline.md` (general
exporter, legacy beta search, nfhilbert sigma amendment — all
pre-fast-exporter); their math spec (normalisation/S/targets/
outcomes) remains authoritative. Inputs:
`branchA_t10_t11_field_data.md`, `branchA_next_export.md` (t=8
port plan), and measured runs:

    t8  RESULT rank=25 kerDim=3 sigma 17/17 cond1=1 isoUsed=0
        GRH=1 clgp=[1,[],[]]  (~70s wall, fast places 2.8s)
    C13 RESULT rank=43 kerDim=2 sigma 27/27 cond1=1 GRH=1
    C19 RESULT rank=46 kerDim=6 sigma 39/39 cond1=1 isoUsed=1 GRH=1

t=8 pilot PASS (ker 3 ≤ threshold 5, not marginal) opens the
3-unramified Branch A template. t=10 then t=11, in that order
(pipeline queue position); both threshold = unit bound − 1.
Nothing committed (Jason: uncommitted until both walls finish).

## 1. Pinned numbers (do not re-derive in-script)

t=10: genus 9, threshold ker≤7, unit bound 8.

    K = Q[z]/(g20), g20 = z^19 + 4(z^18+...+1), sign (1,9)
    d_K = -2^18*3253*346501*17594986063*58665747109, index 512
    S_fin = {2, 3, 3253, 346501, 17594986063, 58665747109}
    splitting (e,f): 2:(19,1)  3:(1,1),(1,2),(1,4)x4
      3253:(2,1),(1,1),(1,1),(1,15)
      346501:(2,1),5x(1,1),(1,2),(1,3),(1,7)
      17594986063:(2,1),(1,1),(1,5),(1,11)
      58665747109:(2,1),(1,1),(1,1),(1,2),(1,13)
    |S_K| = 1+6+4+9+4+5 = 29, ambient = 10+29 = 39
    norm rows 7, targets 9/5/3/8/3/4 = 32, M 39x39
    ker reported, never asserted:
      ker<=7 PASS / ker=8 MARGINAL / ker>=9 STOP-diagnose
    fast dims [21,12,8,18,8,10], sigma localDim 21 (=2t+1)
    pi2 = z^10/2; minimal-S (drop 3): 33 cols, same ker

t=11: genus 10, threshold ker≤8, unit bound 9.

    K = Q[z]/(g22), g22 = z^21 + 4(z^20+...+1), sign (1,10)
    d_K = 2^20*1933*13128136722805800971319222468217, index 1024
    S_fin = {2, 3, 1933, P29}, P29 as above (29-digit)
    splitting (e,f): 2:(21,1)  3:(1,1),(1,5)x4
      1933:(2,1),(1,1),(1,2),(1,4),(1,12)
      P29:(2,1),(1,1),(1,5),(1,13)
    |S_K| = 1+5+5+4 = 15, ambient = 11+15 = 26
    norm rows 5, targets 10/4/4/3 = 21, M 26x26
    ker reported, never asserted:
      ker<=8 PASS / ker=9 MARGINAL / ker>=10 STOP-diagnose
    fast dims [23,10,10,8], sigma localDim 23 (=2t+1)
    pi2 = z^11/2; minimal-S (drop 3): 21 cols, same ker

Both: 3 unramified, index pure 2-power, odd model-bad primes
= odd disc primes, all in S (omittedModelBadPrimes must export
empty — 269 rule; nonempty is a stop). D0 anchor −z, N(−z)=4,
N(−1−z)=3. h_K/Cl[2] unknown both — gated in §2, not assumed.

## 2. Base file and literal→formula port

Base: parametrise `drafts/t8_selmer_fast.gp` →
`drafts/t10_selmer_fast.gp`, then t10 → `t11_selmer_fast.gp`
(the C13→C19→t8 chain is the worked example; do not resurrect
`selmer_export_general.gp` — fast port never applied, no true
rows, and its threshold-assert-before-export would eat a
marginal ker=8/9 matrix; t8 script reports ker, never asserts).

    t10: deg 15->19, fcurve sum i=1..19, amb 28->39, NV 5->6,
      fu 7->9, pi2 z^8/2 -> z^10/2 (gens index shifts +2),
      idealstar exp 31->39 (=2e+1), cyc 16->20,
      Sfin -> [2,3,3253,346501,17594986063,58665747109],
      targets [7,5,3,3,4] -> [9,5,3,8,3,4],
      norm rows 6->7, local rows 22->32, M 28->39,
      sigma sigStageFast(gens,39,10,dec[1][1],piIdx,...,d0,[1])
        gate rankAug 21/21 reported,
      d0: uD0 = 1/sum(i=0,18,x^i), exps length 10, d0 in F2^39
    t11: deg 19->21, fcurve sum i=1..21, amb 39->26, NV 6->4,
      fu 9->10, pi2 z^10/2 -> z^11/2,
      idealstar exp 39->43, cyc 20->22,
      Sfin -> [2,3,1933,13128136722805800971319222468217],
      targets -> [10,4,4,3], norm rows 7->5, local 32->21,
      M 39->26, sigma gate rankAug 23/23 reported,
      d0: uD0 = 1/sum(i=0,20,x^i), exps length 11, d0 in F2^26

Norm test sets (iso fallback only; Legendre computed light
Python this session): v2 {−1,2,5} both; t10 v3 {−1,3},
v3253 {2,3253}, v346501 {2,346501}, v17594986063
{3,17594986063} (2 is a square there), v58665747109
{2,58665747109}; t11 v3 {2,3}, v1933 {2,1933}, vP29 {5,P29}
(2,3 squares mod P29). Constraint-rank assert 3 at v2, 2 at
odd v, per place — fixed cross-place normIdx is a review flag
(C7 odd-iso under-constraint lesson).

Two deviations carried from t=8 plan, both still live:

- **a_{3,1} pinning.** Pipelines pin −1−z as the f=1 prime
  above 3 generator (μ₃/slice + minimal-S bookkeeping name
  it). The t=8 run as executed took all non-P2 S-primes via
  bnfisprincipal without the pin and still PASSed — acceptable
  only because minimal-S deletion must then be re-derived from
  actual gens order and recorded. Decide per curve before the
  run, record in log header; never delete columns by stale
  pipeline index (t10 a12..a17 / t11 a12..a16 assume the pin).
- **h_K gate before ambient.** nfinit asserts (disc/index/
  sign) → bnfinit (clgp, fu 9/10, tu, GRH-labelled) → print
  clgp and branch: trivial ⇒ proceed, quotient certify after
  export as separate capped slot (C13 quotient EXIT:124 —
  never blocks queue, GRH label stands); Cl[2]≠0 ⇒
  bnfisprincipal e≠0 is the pre-registered STOP, switch to
  bnfsunit ambient, record fake dim + ker-psi budget
  (7−fake t10 / 8−fake t11). Do not silently enlarge S to
  kill Cl_S[2]: changes |S_K|/ambient/targets, voids §1.
  Bach bounds ~80k/104k (field draft estimates) suggest
  bnfinit routine; t8 clgp trivial in <1s, C13 deg25 in 1.1s
  — assessment, not a claim.

## 3. Local rows: budgets from measured runs

- **v=2 Gram: `gram2NormImage(19)` / `(21)` only.**
  nfhilbert at P2 banned (C13: single call >2min at e=25).
  Measured norm-image: t8 e=15 in 1.2s, C13 e=25 in 31.4s,
  C19 e=37 in 117.8s, zero nfhilbert. Budgets ≤31s both;
  gates basis rank 21/23, per-b image rank 20/22, ker dim 1
  per b, Gram symmetric full rank. Per-b ms print; first-b
  >120s = stop/redesign, not longer timeout.
- **Odd places:** coordOdd + per-prime 2x2 Gram, 3 nfhilbert
  per component: t10 components 6+4+9+4+5=28 ⇒ 84 calls,
  t11 5+5+4=14 ⇒ 42 calls, + odd-only spot-checks
  (FAST_SPOT gated vi>1). Measured t8 odd setup ≤0.6s/place
  (deg 15); C19 worst 175s at p≈3.9e11 (deg 37). t10 deg 19
  largest p≈5.9e10, t11 deg 21 p≈1.3e28: budget ≤120s total
  each, per-place ms printed, any place >120s named before
  proceeding. coordOdd norm-Legendre correct for even f —
  do not "fix" (f=15/13/12 components present both curves).
- **Nonsquare search:** cubic family `1+a*x+b*x^2+c*x^3`,
  a,b,c in 0..5, from the start (C19 burned two ~17min runs
  on quadratic at f=18; here f up to 15). Ladder cubic 0..5
  → cubic 0..10 → quartic, each logged; probe search family
  with light nfinit-only script before any full rerun.
- **True rows primary** (point → quad/divisor, global-rank
  acceptance, reserve/depUsed logged), classify cap 20000.
  Family C Hensel: m≤4 at v=2, m≤6 at v=3; p≥1933 quad-only,
  factorisation cert named escalation. Expected point spans:
  v2 ~3/9 (t10) ~3/10 (t11), v3 possibly 0 — disk filtration,
  not a bug, do not widen point families. Largest true-row
  targets: t10 v=346501 span 8 (most components yet), t11
  v=2 span 10 — likeliest span-short sites; iso-completion
  same-run fallback only, ALGEBRAIC-B2a flag, isoUsed in
  RESULT (C19 isoUsed=1: ker quotable as bound, not exact).
- **Logging:** cumrank per block + row provenance as rows
  land; span without global-rank increment is not progress
  (C7 rank-14 lesson). Heartbeat at every stage boundary so
  any EXIT:124 returns localisation, not silence.

## 4. Run protocol and acceptance

Pre-flight: free memory, script sha256, sage-env GP
(PATH=$HOME/miniforge3/envs/sage/bin:$PATH), definitions-load
(main stripped, DEFS_OK). One heavy CAS at a time, main only,
serialized t10 before t11 (t10 outcome informs t11 purpose:
ker=8 marginal at t10 predicts marginal shape at t11).

    timeout 1800 gp -q drafts/t10_selmer_fast.gp \
      > drafts/pari_20261219_t10_selmer_fast1.log 2>&1; echo EXIT:$?
    timeout 1800 gp -q drafts/t11_selmer_fast.gp \
      > drafts/pari_20261219_t11_selmer_fast1.log 2>&1; echo EXIT:$?

1800 not 3600: stage budgets sum well under 10min each;
hitting 1800 = silent gate failure, diagnose from heartbeat.
JSON with empty-vector guards (C7 concat([]) post-PASS crash)
+ verifier recomputation same slot. RESULT tokens: rank,
kerDim, sigma_rank=/21 resp /23, cond1, g0ok, isoUsed,
depUsed, GRH flag, clgp. Ker exploratory until verifier
passes; quotient certify separate later slot, never
hand-upgrades GRH label. Minimal-S cross-check same ker,
deletion indices derived from actual gens order (§2).

Acceptance / failure routing (pre-registered, pipelines §5):
- ker≤7 (t10) / ≤8 (t11), isoUsed=0, cond1=1: PASS.
  Template transfers t=14 (next 3-unramified); Coleman p=3
  two-disk lead gate + generator/Stoll decision from
  ker/cond1. Export ker basis even if ker>1 — Coleman input.
- ker=8 / 9: MARGINAL, unit bound sharp. Marginal machinery
  order per branchA_next_t8 §3 (audit → parity/CT → Stoll →
  generator search → rank-(g−1) Coleman); do not queue
  further Selmer curves until machinery chosen.
- ker≥9 / ≥10, or d0∉ker, or span short after true-row+iso:
  STOP, diagnose normalisation/S/pairing; rerun C7/t8
  calibration first if shared code changed. Nothing quoted.
- clgp nontrivial: §2 branch; fake dim + ker budget recorded,
  ambient redesign before any rerun.

## 5. What these runs do not test

3|t curves (6,9,12,15,18) need ramified-3 local rows — no
transfer claim; t=18 remains worst Branch A curve. Coleman
generator span untouched; Selmer ker basis is its input.
GRH removal (certify timeouts at C13) and t=20/21 assembly
wiring remain separate queue items, not blocked here.

## Friction footer

- Slowed by: t10/t11 pipelines predate the fast exporter —
  general-exporter env spec, SELMER_THRESHOLD two-phase
  dance, nfhilbert sigma amendment all stale; reconciling
  surviving math vs dead launch mechanics again cost more
  than the port table. t8 run also silently dropped the
  a9 pin its own plan specified, so minimal-S indices in
  both pipelines cannot be trusted as written.
- Guessed: nothing numeric — dims/targets from pipelines,
  norm test sets computed Legendre this session, budgets
  interpolated from measured t8/C13/C19 stage timings and
  labelled budgets. h_K both curves genuinely unknown,
  gated §2.
- Rule: when a template PASS lands, same-turn supersede
  every queued curve's launch spec (base file + literal
  table + measured budgets + traps: cubic nonsquare,
  classify cap 20000, empty-JSON guards, norm test sets
  per place) — and if the executed run deviates from its
  plan (a9 pin dropped), record the deviation in the log
  header same turn, because downstream index bookkeeping
  (minimal-S deletion) inherits it silently.
