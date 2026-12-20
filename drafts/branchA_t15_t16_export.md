# Branch A t=15/t=16 export: fast-exporter port plans

Date: 2026-12-19. FOCUS H2, disjoint scope: this file only.
No Lean, no git, no heavy CAS. Supersedes the launch mechanics
in `branchA_t15_pipeline.md` §5 and `branchA_t16_pipeline.md`
§5 (general exporter / legacy `nfhilbert` beta search); their
mathematics, S sets, targets, and outcome routing remain
authoritative. Inputs: `branchA_t14_t15_field_data.md`,
`branchA_t16_t17_field_data.md`, `branchA_next_export.md`, and
the measured runs below. Nothing committed (Jason: uncommitted
until both walls finished).

## 0. Template status and order

Measured template chain now includes a Branch A pilot:

    C7  rank17 kerDim1  sigma15/15 cond1=1 isoUsed=0 unconditional
    C13 rank43 kerDim2  sigma27/27 cond1=1 isoUsed=0 GRH=1
    C19 rank46 kerDim6  sigma39/39 cond1=1 isoUsed=1 GRH=1
    t8  rank25 kerDim3  sigma17/17 cond1=1 isoUsed=0 GRH=1
        clgp trivial (GRH), all spans met, ~70s wall

So the fast exporter (norm-image v=2 Gram, coord+Gram odd
places, true quad/divisor rows with global-rank acceptance,
iso-completion only as flagged fallback) is the base for both
curves. Do not resurrect `selmer_export_general.gp`.

Order: **t=16 first, t=15 second.** t=16 is 3-unramified and
transfers the t=8 template directly; its risks are size
(ambient 56, P46) and unknown `clgp`. t=15 is smaller but
3-ramified with decomposition of 3 still symbolic (`c3`), and
its v=3 beta treatment should be priced by whichever 3|t
curve (t=6/9/12) runs first. A cheap `nfinit` +
`idealprimedec(nf,3)` probe at t=15 may run before t=16 to
settle `c3`, but the full t=15 export waits for the ramified-3
row treatment.

Common rules, both curves:

- Ker reported, never asserted. Brief/prior dims are not
  internal-consistency asserts (C7 rank-14 lesson).
- `clgp` printed and branched on before ambient construction:
  trivial (GRH-labelled) ⇒ proceed; nontrivial with
  `Cl[2] != 0` ⇒ STOP, redesign ambient via `bnfsunit`
  presentation, record fake dim + ker-psi budget. Never
  silently enlarge S to kill `Cl_S[2]`; that voids the pinned
  dims below.
- Certify is a separate later slot, never blocking export:
  quotient `bnfcertify(bnf,1)` first if clgp trivial, capped,
  expiry leaves the GRH label standing (C13 full and quotient
  both EXIT:124 at 3600s). No silent GRH upgrade.
- v=2 Gram: `gram2NormImage(deg)` only; `nfhilbert` at P2
  banned (C13: single call >2min at e=25). Gates: basis coord
  rank = deg+2, per-b norm-image rank = deg+1, ker dim 1 per
  b, Gram symmetric full rank, per-b ms printed, first-b
  >120s = stop/redesign.
- Odd places: coordOdd + per-component 2x2 Gram (3
  `nfhilbert` calls/component), spot-checks odd-only
  (`FAST_SPOT && vi > 1`). coordOdd norm-Legendre is correct
  for even f — do not "fix". Nonsquare search defaults to the
  cubic family `1+a*x+b*x^2+c*x^3`, a,b,c in 0..5, from the
  start (C19 f=18 burned two runs on the quadratic family);
  widening ladder cubic 0..10 → quartic, probed light
  (nfinit-only) before any full rerun.
- True rows primary: point → quad/divisor, global-rank
  acceptance, reserve/depUsed logged, classify cap 20000.
  Point-span shortfall at v=2/v=3 is disk filtration, not a
  bug; do not widen point families. Iso-completion same-run
  fallback only, ALGEBRAIC-B2a flag, `isoUsed` in RESULT.
- Cumrank per block + row provenance (point/quad/div/iso)
  logged as rows land; heartbeat at every stage boundary so
  any timeout returns localisation. Checkpoint ambient
  generators and fast-place Grams to file before local rows.
- JSON export with empty-vector guards + verifier
  recomputation in the same slot (t=8 printed M/ker/d0 only;
  that debt does not repeat). RESULT tokens: rank, kerDim,
  sigma_rank, cond1, g0ok, isoUsed, depUsed, GRH, clgp.
  Exploratory ker labelled exploratory until verifier passes.

## 1. t=16 (run first)

Pinned numbers (`branchA_t16_pipeline.md` §§0–3):

    K = Q[z]/(g32), g32 = z^31 + 4(z^30+...+1), sign (1,15)
    d_K = -2^30 * 7 * 101 * 107 * 8651143 * P46, index 2^15
    P46 = 3093114177462977494686107993820441047204845537
    S_fin = {2, 3, 7, 101, 107, 8651143, P46}  (+inf sign row)
    |S_K| = 1+8+7+6+3+5+10 = 40, ambient dim = 16+40 = 56
    norm rows 8, local targets 15/7/6/5/2/4/9 = 48, M 56x56
    fast dims [33,16,14,12,6,10,20], sigma localDim 33
    routing ker<=13 PASS / ker=14 MARGINAL / ker>=15 STOP
      (threshold dim Sel <= t-3 = 13; marginal is unit bound
       t-2 sharp; d0 notin ker M is a bug at any ker)

Port: parametrise `drafts/t8_selmer_fast.gp` →
`drafts/t16_selmer_fast.gp`.

    deg 15 -> 31        fcurve sum i=1..31 (2t-1)
    amb 28 -> 56        every vector(28/matrix(...,28 -> 56
    NV 5 -> 7           vector(5)->vector(7), vi loops 1..7
    fu 7 -> 15          gens[1]=-1, gens[2..16]=bnf.fu (expect 15)
    piIdx 9 -> 17       gens[17]=Mod(x^16/2,g), sigStageFast piIdx 17
    a9 pin -> gens[18]  -1-z, (1,1) prime above 3, identified by
                        idealval(-1-z)=1 among dec[2], excluded
                        from rest; valuation triangularity asserted
    rest 18 -> 38       remaining S-primes via bnfisprincipal,
                        gens[19..56], e=0 asserted per slot
    idealstar exp 31 -> 63 (=2e+1), cyc length 16 -> 32
    Sfin -> [2,3,7,101,107,8651143,P46]
    targets [7,5,3,3,4] -> [15,7,6,5,2,4,9]
    norm rows 6 -> 8, local rows 22 -> 48, M 28 -> 56
    sigma: sigStageFast(gens,56,16,dec[1][1],17,...,d0,[1]),
           gate rankAug 33/33 reported, cond1/g0ok reported
    d0: uD0 = 1/sum(i=0,30,x^i), exps length 16 (15 units
        + torsion), d0 in F2^56, d0!=0 and M*d0=0 asserted
        before rank report
    norm test sets (iso fallback only, Legendre computed
    this session):
      v2 {-1,2,5}, v3 {2,3}, v7 {3,7}, v101 {2,101},
      v107 {2,107}, v8651143 {3,8651143}, vP46 {5,P46}
      constraint-rank assert 3 at v2, 2 at odd v, per place

Budgets (labelled budgets, interpolated from measured runs):
`gram2NormImage(31)` between C13 e=25 (31.4s) and C19 e=37
(117.8s): budget ≤120s. Odd places: 39 components ⇒ 117 Gram
`nfhilbert` calls + spot-checks; largest prime P46≈3.1e45 is
the cost unknown (C19 odd setup peaked 175s at p≈3.9e11,
deg 37; t=8 total odd setup <2s at deg 15). Per-place ms
printed; any place >300s named in the log before proceeding,
Grams checkpointed so a P46 failure does not repay v=2.
`bnfinit` at deg 31 / root disc ~138 / unit rank 15 is the
other unknown: run nfinit + idealprimedec + bnfinit as a
checkpointed first stage with its own timeout; clgp branch
per §0 before ambient. Ambient `bnfisprincipal` slots at P46
checkpointed individually.

Minimal-S cross-check: drop above-3 gens/rows, 48x48, same
ker, d0 restricted — deletion indices re-derived from the
actual gens order in-script, never copied from t=8.

Coleman after Selmer: p=3 two-disk, lead gate some row with
3∤a0 (pipeline §4); generator/Stoll decision from ker/cond1.
56x56 Lean decide cost measured before instantiation.

Run protocol: pre-flight free memory, script sha256, sage-env
GP version, definitions-load DEFS_OK; one heavy CAS, main
agent only.

    timeout 3600 gp -q drafts/t16_selmer_fast.gp \
      > drafts/pari_20261219_t16_selmer_fast1.log 2>&1; echo EXIT:$?

3600 (not t=8's 1800) only because bnfinit + P46 stage costs
are genuinely unmeasured; stage heartbeats + checkpoints mean
expiry still returns localisation and partial data. Expiry is
diagnosed, not extended by reflex.

## 2. t=15 (gated on c3 + ramified-3 treatment)

Pinned numbers (`branchA_t15_pipeline.md` §§0–3), symbolic
in `c3` = #primes above 3 until `idealprimedec(nf,3)`:

    K = Q[z]/(g30), g30 = z^29 + 4(z^28+...+1), sign (1,14)
    d_K = 2^28 * 3^28 * 3559559 * 338336653 * 43188611737
          * 3606249139079, index 49152 = 2^14*3
    S_fin = {2, 3, 3559559, 338336653, 43188611737,
             3606249139079}  (+inf sign row; all model-bad,
             no omission, no minimal-S cross-check)
    |S_K| = 19 + c3, ambient dim = 34 + c3
    norm rows 7, local targets 14/(c3-1)/3/4/4/3 = 27+c3
    M (34+c3) x (34+c3)
    fast dims [31, 2*c3, 8, 10, 10, 8], sigma localDim 31
    routing: ker<=12 PASS / ker=13 MARGINAL / ker>=14 STOP
      (threshold t-3=12; d0 notin ker = bug at any ker)

Port: parametrise `drafts/t8_selmer_fast.gp` →
`drafts/t15_selmer_fast.gp`, after the c3 probe fixes every
symbolic dim to a literal. Do not ship a script with `c3`
still symbolic: ambient/targets/fast dims must be integers
asserted against `idealprimedec` output in-script.

    deg 15 -> 29        fcurve sum i=1..29 (2t-1)
    amb 28 -> 34+c3     NV 5 -> 6, vi loops 1..6
    fu 7 -> 14          gens[1]=-1, gens[2..15]=bnf.fu (expect 14)
    piIdx 9 -> 16       gens[16]=Mod(x^15/2,g), sigStageFast piIdx 16
    no a9 pin           -1-z NOT pinned (3 ramified, support
                        above 3 unknown until dec[2] known);
                        rest = 18+c3 S-primes except P2 via
                        bnfisprincipal, gens[17..34+c3],
                        e=0 asserted per slot
    idealstar exp 31 -> 59 (=2e+1), cyc length 16 -> 30
    Sfin -> [2,3,3559559,338336653,43188611737,3606249139079]
    targets [7,5,3,3,4] -> [14,c3-1,3,4,4,3]
    norm rows 6 -> 7, local rows 22 -> 27+c3
    sigma: sigStageFast(gens,34+c3,15,dec[1][1],16,...,d0,[1]),
           gate rankAug 31/31 reported, cond1/g0ok reported
    d0: uD0 = 1/sum(i=0,28,x^i), exps length 15 (14 units
        + torsion), d0!=0 and M*d0=0 asserted before rank
    norm test sets (iso fallback only, Legendre computed
    this session):
      v2 {-1,2,5}, v3 {2,3}, v3559559 {11,3559559},
      v338336653 {2,338336653}, v43188611737 {5,43188611737},
      v3606249139079 {11,3606249139079}
      constraint-rank assert 3 at v2, 2 at odd v, per place

Ramified-3 specifics (the reason t=15 runs second):

- coordOdd/Gram machinery is per-component and works at
  ramified odd components (dim K_pr*/sq = 2, odd residue
  char), but beta *certificates* at v=3 are the unknown:
  point square test is genuinely 3-adic, quad/divisor certs
  must be validated at ramified 3 by the first 3|t curve.
  Whatever treatment lands there is imported verbatim; if it
  needed a new idea, t=15 inherits the blocker, not a fresh
  search.
- v=3 target is c3-1 rows; if c3=1 the v=3 local block is
  empty and the script must handle a zero-row place without
  span asserts firing (empty-vector guards, C7 JSON lesson
  applied to rows too).
- Mixed integral-basis element (field draft §3): coefficient
  conversion through the PARI integral basis, round-trip
  asserted per ambient row; do not assume the half-power
  pattern.
- No minimal-S variant; enlarged-S audit only if ker=13
  marginal (pipeline §3).

Budgets: `gram2NormImage(29)` budget ≤120s as t=16. Odd
places: 18+c3 components ⇒ 3(18+c3) Gram calls; largest
p≈3.6e12. `bnfinit` deg 29 / root disc ~118 / unit rank 14
checkpointed first stage with clgp branch per §0, as t=16.

Coleman after Selmer: p=3 bad reduction; p=5 primary
(4-disk, lead gates pipeline §4), p=11 Exact-3-shaped backup
(#C(F_11)=3). Sage scaling priced by t=9/t=12 probes first.

Run protocol as t=16, timeout 3600, log
`drafts/pari_20261219_t15_selmer_fast1.log`. The c3 probe
(nfinit + idealprimedec at S_fin + bnfinit clgp print) is a
separate earlier slot with its own RESULT line; its output
fixes the literals above before the export script is written.

## 3. What these exports do not settle

Generator span / true-Ann for Coleman at either t; GRH
removal (certify league at root disc 118/138, C13 precedent
is two EXIT:124s); C19 iso-row replacement; assembly wiring.
Selmer ker basis is exported at both t even if ker>threshold,
as Coleman/Stoll input.

## Friction footer

- Slowed by: t=15 dims symbolic in c3 across every section —
  unavoidable without PARI `idealprimedec` (3 | index,
  Dedekind inapplicable), but it means the t=15 port table
  cannot be made literal in this brief; and t=16 threshold
  routing is easy to mis-state by one (ker<=13 pass vs
  marginal 14), so §1 states it against t-3/t-2 explicitly
  rather than leaving a silent off-by-one for the script.
- Guessed: nothing numeric. Norm test sets computed
  (Legendre, this session); dims/targets from pipeline
  drafts; budgets interpolated from measured C13/C19/t8
  stage timings and labelled budgets. c3, both clgp,
  bnfinit cost at deg 29/31, and P46 odd-place cost are
  gated unknowns with pre-registered branches.
- Rule: export briefs for a curve pair state run order and
  the gate between them (here: t=16 template transfer first,
  t=15 behind c3 probe + ramified-3 treatment), and write
  threshold routing as ker<=t-3 PASS / ker=t-2 MARGINAL /
  ker>=t-1 STOP in t-form before substituting numbers, so
  the off-by-one is checkable at a glance. Symbolic dims
  (c3) must be fixed by a named probe slot with its own
  RESULT line before the export script is parametrised.
