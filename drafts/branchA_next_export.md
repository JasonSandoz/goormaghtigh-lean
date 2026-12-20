# Branch A next export: t=8 pilot — port plan from C13/C19 fast exporters

Date: 2026-12-19. FOCUS H2, disjoint scope: this file only.
No Lean, no git, no heavy CAS. Supersedes the launch spec in
`branchA_next_t8.md` §2 (general exporter, legacy-shaped) —
that gate is now met and the base file has changed. Inputs:
`branchA_t8_selmer_pipeline.md` (math spec, still authoritative
for normalisation/S/targets), `branchA_t8_t9_field_data.md`,
`c13_export_fast_plan.md`, `c19_export_fast_plan.md`, and the
three measured runs below. Nothing committed (Jason:
uncommitted until both walls finished).

## 0. Why now, and what the Branch B runs proved (measured)

Queue gate from `branchA_next_t8.md` §1 is satisfied:

    C7  RESULT rank=17 kerDim=1 sigma 15/15 cond1=1 isoUsed=0
        (unconditional, bnfcertify=1, verifier PASS)
    C13 RESULT rank=43 kerDim=2 sigma 27/27 cond1=1 isoUsed=0 GRH=1
    C19 RESULT rank=46 kerDim=6 sigma 39/39 cond1=1 isoUsed=1 GRH=1

t=8 is the Branch A pilot: genus 7, deg-15 field, 3 unramified,
threshold ker≤5 (=t−3), unit bound 6 (=t−2), zero-slack prior.
It is *smaller than C13 in every dimension*, so every measured
Branch B cost is an upper bound template, not an extrapolation
into the unknown. The one genuinely new unknown vs Branch B:
h_K / Cl[2] (C7 certified trivial; C13/C19 GRH-trivial; t=8
never computed, |d_K|≈8.3e25 between C7 and C13).

## 1. Pinned numbers (pipeline §§2–5, do not re-derive in-script)

    K = Q[z]/(g16), g16 = z^15 + 4(z^14+...+1), sign (1,7)
    d_K = -2^14 * 107 * 6357811 * 7446626992967, index 128
    S_fin = {2, 3, 107, 6357811, 7446626992967}  (+inf sign row)
    splitting (e,f): 2:(15,1)  3:(1,1),(1,2)x3,(1,4)x2
      107:(2,1),(1,1),(1,1),(1,11)
      6357811:(2,1),(1,1),(1,4),(1,8)
      7446626992967:(2,1),(1,1),(1,1),(1,2),(1,9)
    |S_K| = 1+6+4+4+5 = 20, ambient dim = 8+20 = 28
    norm rows 6 (sign + 5 valuations), expected rank 6
    local targets (dim Im delta_v): 7, 5, 3, 3, 4 = 22
    stacked M 28x28; ker reported, never asserted:
      ker<=5 PASS / ker=6 MARGINAL / ker>=7 STOP-diagnose
    fast dims [17,12,8,8,10], sigma localDim 17 (=2t+1)
    pi2 = z^8/2 at gens[9] (a8), pi_{3,1} = -1-z at gens[10] (a9)
    minimal-S cross-check: drop above-3 gens+rows, 22x22, same ker

## 2. Base file and literal→formula port

Base: parametrise `drafts/c13_selmer_fast.gp` →
`drafts/t8_selmer_fast.gp` (the C13→C19 parametrisation is the
worked example; do not resurrect `selmer_export_general.gp` —
its fast port was never applied and it lacks true rows).
Legacy/general exporters untouched.

    deg 25 -> 15        fcurve sum i=1..15 (2t-1)
    amb 45 -> 28        every vector(45/matrix(...,45 -> 28
    NV 6 -> 5           vector(6)->vector(5), vi loops 1..5
    fu 12 -> 7          gens[1]=-1, gens[2..8]=bnf.fu
    piIdx 14 -> 9       gens[9]=Mod(x^8/2,g), sigStageFast piIdx 9
    rest 31 -> 18       S-primes except P2 and a9's f=1 prime /3;
                        gens[11..28] via bnfisprincipal, e=0 asserted
    idealstar exp 51 -> 31 (=2e+1), cyc length 26 -> 16
    Sfin -> [2,3,107,6357811,7446626992967]
    targets [12,8,5,5,3,5] -> [7,5,3,3,4]
    norm rows 7 -> 6, local rows 38 -> 22, M 45 -> 28
    sigma: sigStageFast(gens,28,8,dec[1][1],9,...,d0,[1]),
           gate rankAug 17/17 reported, cond1/g0ok reported
    d0: uD0 = 1/sum(i=0,14,x^i), exps length 8 (7 units+torsion),
        d0 in F2^28, d0!=0 and M*d0=0 asserted before rank report
    norm test sets (iso fallback only, computed Legendre):
      v2 {-1,2,5}, v3 {2,3}, v107 {2,107},
      v6357811 {2,6357811}, v7446626992967 {5,7446626992967}
      (2 is a square mod 7446626992967; least nonsquare unit 5)
      constraint-rank assert 3 at v2, 2 at odd v, per place

Two t=8-specific deviations from the C13/C19 template:

- **a9 pinning.** C13/C19 took all non-P2 S-primes via
  bnfisprincipal. t=8 pipeline pins a9 = -1-z (norm-3 anchor,
  f=1 prime above 3) because the μ₃/slice-restriction and
  minimal-S bookkeeping name it. Implement: identify a9's prime
  by idealval(-1-z)=1 among dec[2], exclude it from `rest`,
  assert valuation triangularity on all 20 S-gens. If this
  complicates the parametrisation, dropping the pin is acceptable
  *only* if minimal-S deletion is re-derived from the actual
  gens order and recorded — never delete columns by stale index.
- **h_K gate before ambient.** Unlike C13/C19 (clgp trivial
  GRH, eexp=[] observed), t=8 clgp is unknown. Order inside
  main(): nfinit asserts (disc/index/sign) → bnfinit (clgp, fu=7,
  tu, GRH-labelled) → *print clgp and branch*: trivial ⇒ proceed
  as template, quotient certify after export (separate slot,
  capped 3600s, C13 quotient timed out EXIT:124 — do not block
  the queue on it, GRH label stands); nontrivial with Cl[2]!=0
  ⇒ bnfisprincipal e!=0 will fire — that is the pre-registered
  STOP, switch ambient to bnfsunit presentation and record
  fake dim + ker-psi budget 5-fakeDim (pipeline §2). Do not
  silently enlarge S to kill Cl_S[2] without recording it:
  that changes |S_K|/ambient/targets and voids §1.

## 3. Local rows: fast path mandatory, budgets from measured runs

- **v=2 Gram: `gram2NormImage(15)` only.** nfhilbert at P2 is
  banned (C13 fast1: single call >2min at e=25, 378-call Gram
  EXIT:124 at 3600s). Norm-image Gram measured: C13 e=25 in
  31.4s, C19 e=37 in 117.8s, zero nfhilbert, exact match vs
  nfhilbert Gram at C7. t=8 e=15 budget ≤31s by interpolation;
  gates: basis coord rank 17, per-b norm-image rank 16, ker
  dim 1 asserted per b, Gram symmetric rank 17. Per-b ms print
  retained; first-b >120s = stop/redesign, not longer timeout.
- **Odd places:** coordOdd + per-prime 2x2 Gram, 3 nfhilbert
  calls per component: components 6+4+4+5=19 ⇒ 57 calls +
  odd-only spot-checks (FAST_SPOT gated vi>1, as C13/C19).
  Measured odd-place setup: C13 ≤9.4s/place, C19 up to 175s at
  p=393611657377 (deg 37). t=8 deg 15, largest p≈7.4e12:
  budget ≤60s total, per-place ms printed, any place >120s
  named in RESULT-adjacent log line before proceeding.
  coordOdd norm-Legendre is correct for even f — do not "fix".
- **Nonsquare search:** default to the C19 cubic family
  `1+a*x+b*x^2+c*x^3`, a,b,c in 0..5, from the start. C19
  burned two full runs (~17min each, mostly bnfinit+Gram)
  rediscovering that quadratic family fails at f=18 primes;
  t=8 has f=11 (107) and f=9 (big prime) — same trap shape.
  Widening ladder pre-registered: cubic 0..5 → cubic 0..10 →
  quartic term, each logged; never rerun whole exporter to
  test a search family (light nfinit-only probe first).
- **True rows primary** (point → quad/divisor, global-rank
  acceptance, reserve/depUsed logged): classify cap 20000
  (C7 cap 2000 stopped one row short at rank 16). Family C
  Hensel cert: m≤4 at v=2, m≤6 at v=3; at p≥107 quad-only
  (Hensel p^m trials infeasible), factorisation cert is the
  named escalation. Point-span expectations from Branch B:
  v2 point span ~3/7, v3 possibly 0/5 — that is disk
  filtration, not a bug; do not widen point families.
  Iso-completion is same-run fallback only, flag downgrade
  ALGEBRAIC-B2a, isoUsed in RESULT (C19 isoUsed=1 precedent:
  ker still quotable as bound direction per audit, not exact).
- **Logging:** cumrank per block + row provenance (point/quad/
  div/iso) as rows land; span without global-rank increment
  is not progress (C7 rank-14 lesson). Heartbeat prints at
  every stage boundary so any EXIT:124 returns localisation.

## 4. Run protocol and acceptance

Pre-flight: free memory, script sha256, sage-env GP version
(PATH=$HOME/miniforge3/envs/sage/bin:$PATH), definitions-load
check (main stripped, DEFS_OK) before the serialized slot.
One heavy CAS at a time; main agent only.

    timeout 1800 gp -q drafts/t8_selmer_fast.gp \
      > drafts/pari_20261219_t8_selmer_fast1.log 2>&1; echo EXIT:$?

Timeout 1800 (not 3600): every stage budget above sums to
well under 10min at deg 15; hitting 1800 means a stage gate
failed silently — diagnose from heartbeat, do not extend.
JSON export with empty-vector guards (C7 post-PASS concat([])
crash) + verifier recomputation same slot; RESULT line tokens:
rank, kerDim, sigma_rank=/17, cond1, g0ok, isoUsed, depUsed,
GRH flag, clgp. Exploratory ker labelled exploratory until
verifier passes; certify quotient attempt is a separate
later slot and never hand-upgrades the GRH label.

Acceptance / failure routing (pre-registered, pipeline §5):
- ker≤5, isoUsed=0, cond1=1: PASS. Next Coleman p=3 two-disk
  lead gate (3∤a0) + generator/Stoll decision from ker/cond1;
  template transfers t=10,11,14 (3-unramified Branch A).
- ker=6: MARGINAL, unit bound sharp. Marginal machinery order
  per branchA_next_t8 §3; do not repeat Selmer at larger t
  until machinery chosen — pilot's whole point.
- ker≥7 or d0∉ker or span short after true-row+iso: STOP,
  diagnose normalisation/S/pairing; rerun C7 calibration first
  if shared code changed. No conclusion quoted.
- clgp nontrivial: §2 branch; fake dim + ker budget recorded,
  ambient redesign before any rerun.

## 5. What t=8 does not test

3|t curves (6,9,12,15,18) need ramified-3 local rows — no
transfer claim. Coleman generator span (rank≤5) is untouched
by this export; Selmer ker basis is its input, export it even
if ker>1. Assembly wiring for t=20/21 and GateCert3 Lean check
remain separate queue items, not blocked by this run.

## Friction footer

- Slowed by: t=8 launch spec existed in three drafts written
  before the fast exporter landed (general-exporter env spec,
  legacy beta search, nfhilbert Gram), all now stale; reconciling
  which parts survived (pipeline math yes, launch mechanics no)
  took longer than the port table itself.
- Guessed: nothing numeric — all dims/targets from pipeline,
  norm test sets computed Legendre, budgets interpolated from
  measured C13/C19 stage timings and labelled as budgets.
  h_K/clgp genuinely unknown, gated in §2, not assumed.
- Rule: when a template exporter lands a PASS, same-turn
  supersede every queued curve's launch spec to name the new
  base file + literal→formula table (C13→C19→t8 chain), and
  carry forward measured stage budgets + known search-family
  traps (cubic nonsquare, classify cap, empty-JSON guards)
  so no run re-pays a solved failure. Stale launch specs are
  how a 3600s EXIT:124 gets scheduled twice.
