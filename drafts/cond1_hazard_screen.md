# cond1 hazard screen — unexported curves (H2 swarm22 9/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no heavy
CAS run by author; nothing committed/pushed/submitted. Pure
synthesis of landed logs/exports + F2-dimension bookkeeping.

Sources: `drafts/t9_cond1_adjudication.md` (the one observed flip),
full-basis exports `drafts/{c13,c19}_selmer_export.json`,
`drafts/t{4,5,6,8,9,10}_selmer_fast_v3.json` (sigmaMatrix widths
checked by author), RESULT/`sigmaFast` lines in
`drafts/pari_20261219_t*_selmer_fast*.log`, caller lines
`drafts/t{t}_selmer_fast.gp:1047`, flags in
`drafts/branchA_cond2_queue.md`, `drafts/cond2_rollout_remaining.md`.

## 0. Headline

**Seven curves still have no full-basis cond1 measurement at all:
t11, t12, t14, t15, t16, t17, t18.** Their 2026-12-19
`cond1=1` RESULT lines are all the void s=1 form — every
`t{t}_selmer_fast.gp:1047` caller passes
`Bmat = matrix(amb,1,i,j,d0[i])`, `d0coords=[1]`, so σ was only
ever evaluated on ⟨d0⟩ and "cond1=1" asserts exactly σ(d0)≠0
(`kerSigmaDim=0` in those logs is ker σ inside ⟨d0⟩, nothing
more). The other s−1 kernel directions per curve have never been
paired against anything. t9 is the proof this matters: identical
M/ker/d0, s=1 `cond1=1` → s=4 export `cond1=0`,
ker Σ = ⟨(1,0,1,1)⟩, σ(d0)≠0 (`t9_cond1_adjudication.md` §0–2).

Hazard ranking (§2, highest first):
**t18 > t12 > t17 > t14 ≈ t15 > t16 > t11.**
No curve is predicted to fail — the exported base rate is 8 pass /
1 fail — but t18 and t12 carry materially more exposure than the
rest, and t16/t17 carry a different, epistemic hazard (iso rows)
that a computed-basis pass would not retire. Do not staff
halving/cond2 or generator work downstream of any of the seven
until its export RESULT carries `s=kerDim` next to cond1.

Out of scope, not screened: t3 (no Selmer data landed, kerDim
unknown — screen is free once it exists); t20/t21/t22 (closed by
height+finite/eliminated, no cond1 owed); C7/C13/C19/t4/t5/t6/t8/
t10 (full-basis σ exported, cond1 measured: all pass, §1).

## 1. Calibration cohort — what the measured curves say

Full-basis (s = kerDim) measurements on record:

| curve | s | localDim 2t+1 | cond1 | kerSigmaDim | flags |
|---|---|---|---|---|---|
| t4 | 1 | 9 | 1 | 0 | certify=1 |
| C7 | 1 | 15 | 1 | 0 | certify=1 |
| t5 | 2 | 11 | 1 | 0 | certify=1 |
| t10 | 2 | 21 | 1 | 0 | GRH, clgp trivial |
| C13 | 2 | 27 | 1 | 0 | GRH, clgp trivial |
| t6 | 3 | 13 | 1 | 0 | certify=1, depUsed=1, slack 0 |
| t8 | 3 | 17 | 1 | 0 | certify=1 |
| **t9** | **4** | **19** | **0** | **1** | **GRH, clgp order 2, slack 2** |
| C19 | 6 | 39 | 1 | 0 | GRH, isoUsed=1, clgp trivial |

Reading of the cohort (n=9, one failure — every "predictor"
below is a one-positive anecdote, weighted accordingly):

- **Failure is structural, not random-matrix.** Σ is
  (2t+1)×s with 2t+1 ≫ s everywhere; a generic F2 matrix that
  shape is injective with overwhelming probability, yet t9's Σ
  has rank 3 < 4. cond1=0 means a genuine extra Selmer class is
  a local square at 𝔓₂ (pairs trivially with the complete test
  set) — an arithmetic event (extra class / Sha-type / class-group
  contribution), not a dimension-count accident. Predictors must
  therefore proxy "is there an extra class with trivial 2-adic
  image", not merely matrix shape. Shape still orders exposure:
  more untested directions = more chances one is 2-adically
  trivial.
- **s alone does not predict.** C19 passes at s=6; t9 fails at
  s=4. But s is the exposure count: each direction beyond d0 is
  an independent-looking chance to land in ker σ, so at equal
  arithmetic health larger s is strictly more hazardous.
- **clgp 2-part is the only flag the failure actually carries.**
  t9 is the sole measured curve with nontrivial class group
  (order 2); every pass has trivial clgp. One positive, so this
  is a hypothesis, not a law — but it is the only discriminator
  the data offers, and it is mechanistically plausible (a class-
  group 2-class feeding fake Selmer is exactly the sort of extra
  direction that can be locally trivial at 2). **All seven
  unexported curves report clgp=[1,[],[]] (GRH-conditional)** —
  the t9 predictor is absent everywhere in §2, which is the main
  reason no failure is predicted. Caveat: clgp is uncertified at
  every t≥11 (GRH=1 in all RESULT lines); a GRH-fake ambient
  could hide a t9-style class. That risk is uniform across the
  seven and does not order them.
- **Slack does not predict.** t6 passes at slack 0
  (kerDim = threshold t−3); t9 fails at slack 2; C19 passes with
  kerDim 6 against threshold 16. Small slack = Selmer large for
  its t, which correlates with s, already counted.
- **isoUsed/depUsed do not predict computed-basis failure**
  (C19 isoUsed=1 passes, t6 depUsed=1 passes) — but see §2:
  iso rows shrink the computed kernel, so they predict
  *unmeasured* directions, a hazard a pass cannot clear.
- **3∣t, parity of s, branch: no signal** (t6 passes with 3∣t;
  passes at both parities; the failure is Branch A but so are
  t5/t6/t8/t10 passes).
- **sigma_rank=(2t+1)/(2t+1) predicts nothing about cond1.** It
  is rankAug — completeness of the test rows — and was full at
  t9 in both the void and the genuine run. Any sheet quoting it
  as cond1 evidence is quoting the wrong rank
  (`t9_cond1_adjudication.md` §2).

## 2. The seven unexported curves, ranked

All rows: GRH=1, clgp trivial (uncertified), depUsed=0,
g0ok=1, σ(d0)≠0 the only σ fact measured, threshold t−3.
"Untested dirs" = s−1 (directions never paired); kerDimUpper =
kerDim+isoUsed where iso rows may have shrunk the kernel.

| rank | curve | s | untested dirs | localDim/s | slack | isoUsed (upper) | extra flags |
|---|---|---|---|---|---|---|---|
| 1 | **t18** | 11 | 10 | 37/11 = 3.4 | 4 | 0 | norm-test audit owed (hand-copied sets, t15/t18) |
| 2 | **t12** | 7 | 6 | 25/7 = 3.6 | 2 | 0 | — |
| 3 | **t17** | 5 | 4 (+2 iso) | 35/5 = 7.0 | 9 | 2 (7) | ambientCandRank 29/35 |
| 4= | **t14** | 6 | 5 | 29/6 = 4.8 | 5 | 0 | — |
| 4= | **t15** | 5 | 4 | 31/5 = 6.2 | 7 | 0 | norm-test audit owed (wrong least-nonsquares, span full) |
| 6 | **t16** | 3 | 2 (+2 iso) | 33/3 = 11 | 10 | 2 (5) | — |
| 7 | **t11** | 4 | 3 | 23/4 = 5.8 | 4 | 0 | ambientCandRank 22/23 |

Per-curve rationale:

1. **t18 — highest hazard, mostly by exposure.** s=11 is nearly
   double the largest measured pass (C19, s=6) and 10 directions
   are untested; lowest localDim/s ratio in the family. Nothing
   arithmetic is known against it (clgp trivial, isoUsed=0), but
   if the per-direction hazard is even ~5%, t18 is a coin-flip
   curve, and it is last in every existing queue — meaning the
   family plan currently discovers a t18 cond1 failure latest,
   after maximum downstream spend. The norm-test flag adds a
   second, independent worry: if local rows were weakened by the
   hand-copied sets, kerDim=11 may itself be inflated by
   spurious directions, and spurious directions are precisely
   ones with no reason to have nontrivial σ-image. Audit the
   norm tests *before* the export slot, or the export measures
   cond1 of the wrong kernel either way.
2. **t12 — second.** s=7, slack only 2 (Selmer large for t=12;
   compare t9 slack 2 at failure — weak signal, §1, but it is
   the only slack that small among the seven besides none).
   Clean flags otherwise. This is the cheapest of the two
   high-exposure curves to measure and the best early-warning
   slot in the family: a t12 pass at s=7 would be the strongest
   evidence yet that large-s cond1 is generically fine; a fail
   reprices t14/t18 immediately.
3. **t17 — epistemic hazard dominates.** Computed s=5 is
   mid-pack, but isoUsed=2 means the true kernel may be 7 and
   two directions are not merely untested but absent from the
   computed basis; a cond1=1 export on the shrunk basis would
   leave true cond1 unmeasured in the dangerous direction
   (iso rows can only shrink ker, `cond2_vacuity_screen.md` §2).
   Additionally ambientCandRank=29 against sel=35: six test
   elements came from outside the ambient candidate pool, the
   largest such deficit in the family (t11: 1; all others 0).
   rankAug is still complete, so this is a pairing-calibration /
   provenance risk (Gram path trusted on non-ambient reps), not
   a cond1-math risk — but it means a t17 cond1=0 would need the
   t9-style raw-nfhilbert pair-check before being believed, and
   a cond1=1 needs the iso rows replaced/justified before being
   quoted at full strength. Quote kerDimUpper=7 until then.
4. **t14 / t15 — mid.** t14 is the clean large-s case (s=6,
   no flags; C19 passed at s=6 with an iso row, so precedent is
   mildly reassuring). t15 has one fewer direction but the
   norm-test flag (wrong least-nonsquare entries at two primes,
   span reported full): same inflated-kernel worry as t18,
   smaller scale. If the t15 audit shows rows were actually
   weakened, its hazard jumps above t14; if span-full is
   confirmed entrywise, it drops below.
5. **t16 — low computed hazard, real epistemic hazard.** s=3
   matches t6/t8 passes and localDim/s=11 is the family's most
   overdetermined Σ; a computed-basis cond1=0 would be
   surprising. But isoUsed=2 (kerDimUpper=5): the pass, when it
   comes, certifies cond1 only on the shrunk kernel. Ranked
   below t15 because the unmeasured-direction count (2) is
   smaller than t15's untested count (4), above t11 because
   t11's measurement will be complete.
6. **t11 — lowest hazard.** s=4 (t9's s, but without t9's clgp
   flag), clean iso/dep, slack 4. The ambientCandRank 22/23
   deficit (one non-ambient test element) is a provenance
   footnote, not a hazard driver. If any unexported curve is
   safe to leave late in the queue, it is this one — which is
   an argument for measuring it *early* as a cheap banked pass
   only if slot cost, not information, is the binding constraint.

## 3. Predictors, distilled (for the next unmeasured curve)

In decreasing order of support:

1. **Nontrivial clgp 2-part** — present in the only failure,
   absent in all passes. Strongest available predictor; still
   n=1. Any future curve with clgp even should be treated as
   cond1-suspect until exported, and its halving/cond2 spend
   gated on the export.
2. **s = kerDim (exposure)** — monotone hazard at fixed health;
   s ≥ 7 (t12, t18) is beyond all measured precedent except
   none; s ≤ 3 has three passes and no failures.
3. **isoUsed > 0** — does not predict computed cond1=0;
   predicts that computed cond1, either way, under-measures
   true cond1 by up to isoUsed directions. Hazard is in the
   quoting, not the arithmetic.
4. **Norm-test / local-row integrity flags** — weakened rows
   inflate kerDim with spurious directions whose σ-image has
   no reason to be nonzero; audit before export (t15, t18).
5. **ambientCandRank < localDim** — test set leans on
   non-ambient candidates; predicts adjudication cost if
   cond1=0 (raw pair-check needed), not cond1 itself (t17 ≫ t11).
6. **Anti-predictors (do not use):** sigma_rank full, g0ok=1,
   slack, 3∣t, s parity, depUsed. All present in passes and/or
   the failure indifferently; sigma_rank in particular has
   already laundered one void cond1 (t9) and must never be
   quoted as cond1 evidence.

Cheap pre-screen before a full export slot: none exists from
landed data — M/ker are in the logs but ambient generator coeffs
are not exported for the seven, so σ on the full basis cannot be
recomputed without rerunning the Selmer stage; the export slot
*is* the measurement. The only free checks are the flag audits
above (norm tests t15/t18, iso justification t16/t17), which
should precede their curves' slots so the measured kernel is
the right one.

## 4. Queue consequence

Existing queues order by cost/unconditional-first and put t18
last on every axis (`branchA_cond2_queue.md`,
`cond2_rollout_remaining.md`). For cond1 specifically that is
backwards: hazard is concentrated exactly where the queue is
latest. Recommendation to main (not a queue edit — disjoint
scope): pull the **t12 export forward** as the family's
large-s canary (cheapest high-exposure measurement; outcome
reprices t14/t18 and the whole cond2 rollout), and do not let
t18's cond1 remain unmeasured while cond2/Coleman spend
accumulates on the assumption it passes. Acceptance gate per
curve, unchanged from the t9 lesson: RESULT must carry
`s=<kerDim>`, `kerSigmaDim`, `rankSigma`, `sigmaD0_nonzero`
next to cond1; cond1 quoted without s=kerDim is void on sight;
a cond1=0 at any of the seven routes to enlarged-Γ (generator
with δ-image in ker Σ) or Coleman true-Ann for that curve, per
`t9_cond1_adjudication.md` §0 — it does not block the other six.

## Friction footer

- Slowed by: the seven RESULT lines all read `cond1=1
  kerSigmaDim=0` with no s token, so the unexported set had to
  be reconstructed from caller lines (`t{t}_selmer_fast.gp:1047`)
  and JSON sigmaMatrix widths, not from any status sheet — the
  same missing-token friction as the t9 adjudication, one level
  up. `cond2_vacuity_screen.md` §2 still states kerSigmaDim=0 /
  cond1=1 for all curves, now known void for nine of them.
- Guessed: per-direction hazard ~5% (illustrative only, from
  1 failure in 9 curves / 29 measured directions); clgp as
  predictor (n=1 positive); norm-test flags actually weakening
  rows (span-full reported, audit owed — hazard ranking of
  t15/t18 assumes worst case until audited). Rankings are
  exposure orderings, not probability estimates.
- Rule that would help: every Selmer RESULT line and every
  status-sheet cond1 quote carries `s=<n>` (and `isoUsed`,
  `clgp` 2-part) in the same token group; a curve whose s is
  unrecorded is listed as "cond1 unmeasured", never inherited
  as cond1=1 from an s=1 run.
