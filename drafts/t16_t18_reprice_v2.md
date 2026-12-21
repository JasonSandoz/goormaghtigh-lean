# t16–t18 reprice v2 — after t15 EXIT:4 falsified the 1.3× anchor (swarm46 8/10)

Date: 2026-12-20. Scope: this file only. No Lean/git/CAS run by
author; generator/bridge Lean untouched; nothing
committed/pushed/submitted without Jason approval.
**Planning only; this sheet authorises no run.** Supersedes the
pricing logic (not the iso gates or labels) of
`drafts/t16_t18_reprice_after_t15.md` (v1), which was written
before the t15 diag landed. Main owns the serial slot (one heavy
CAS at a time, Lean main-only serialised); Jason owns any cap/N
increase, recorded pre-launch, never in-slot.

**Verdict: the sequential 1.3× anchor rule is dead as a pricing
instrument, not merely stale. No t16/t17/t18 diag N derived from
another curve's Lmax — by the old rule, by a bigger guessed
factor, or by resurrecting the stale table — is launchable.
Each curve must price itself: a worst-reps-only subset diag
(export discarded, no claim) at high N to measure its own Lmax,
then prod at `Np = ceil10(T + Lmax_own + 15)` under a cap
decision made with that number in hand. t16/t17 remain behind
the iso gate regardless (§4); t18 (isoUsed=0) leapfrogs them
if the gate is undis-charged at its turn. All numbers below are
scenarios for lane budgeting, not prices.**

Labels with every number, same sentence: **GRH-conditional**
(certifyMode=0/certifyResult=0 on the t15–t18 v3 exports),
Stage-1/halving diag, not true-Ann; cond1=1 only with
s=kerDim and isoUsed: t15 s=5, isoUsed=0, kerDimUpper=5,
slack=7; t16 s=3, **isoUsed=2**, kerDimUpper=5, honest
slack=8; t17 s=5, **isoUsed=2**, kerDimUpper=7, honest
slack=7; t18 s=11, isoUsed=0, kerDimUpper=11, slack=4.
EXIT:4 is precision exhaustion (trust floor working), **never a
cond2 failure**; no t15–t18 cond2 claim exists. A diag/prod
PASS upgrades none of these labels; GRH removal, Coleman
true-Ann, theory identification, Lean wiring remain owed.

## 0. What falsified what (measured)

t15 diag retry1 (`halving_t15_diag_v7_n3460_retry1_20261220.log`,
priced in `drafts/t15_exit4_fork.md` §0): N=3460, budget 3392,
cap1800, **EXIT:4 at 409.6s**, FAIL halve rep32 depth1
root/D0, hidden loss **4024 > budget 3392**, true
**Lmax_t15 ≥ 4024, censored** (depths 2–4 unmeasured; NODE max
2717 understates — never quote it as the loss). The forecast
that priced N=3460 was L̂≈2606 = (29/27)·2426 with 1.3×
headroom to 3392. Hidden loss alone is ≥1.54× forecast;
analogue post-d1 increments (t12 +1016, t14 +1308, t11 +1805)
put Lmax_t15 ≈ 5040–5829, i.e. **1.93–2.24× forecast**. The
1.3× factor failed at its first out-of-sample curve, in the
adverse direction, by a margin no plausible re-tune of the
factor fixes (§2). Conditioning is curve-specific, not
degree-monotone: measured Lmax t11=3958, t12=1889/1896,
t14=2426, t15≥4024 (est. 5040–5829) at e=21,23,27,29. There
is no anchor curve whose Lmax bounds the next curve's within
any factor the wall budget can afford.

Inputs unchanged from v1 §0: t16 e=31 T=72 g=15 thr=13;
t17 e=33 T=76 g=16 thr=14; t18 e=35 T=80 g=17 thr=15;
Branch A mod-4 disk, reps 4,8,12,16,20,24,28,32 (v₂ classes
2,3,4,5; rep32 binding on every completed curve, rep16
second); depth 4 assumed (measurement, not claim — a deeper
tree or constancy split reprices everything).

## 1. What the dead rule would now say (scenarios, NOT prices)

Plugging t15 outcomes into v1's formulas
(`N_diag(t16)=ceil10(72+1.38966·Lmax_t15)`,
branch-B `N_diag(t18)=ceil10(80+1.56897·Lmax_t15)`) purely to
show the damage:

| Lmax_t15 scenario | old-rule N_diag(t16) | old-rule N_diag(t18) direct |
|---|---|---|
| 4024 (censored floor — **not** an Lmax) | 5670 | 6400 |
| 5040 (analogue low) | 7080 | 7990 |
| 5829 (analogue high) | 8180 | 9230 |

Chaining degree-ratio growth through t16→t17→t18 at the
analogue range gives own-Lmax scenarios t16 ≈5388–6231,
t17 ≈5735–6633, t18 ≈6083–7035, hence prod scenarios
Np ≈5480–6320 / 5830–6730 / 6180–7130. **None of these is a
price**: the chain assumes the very cross-curve transfer t15
just falsified (t12/t14 came in *under* t11; t16 could equally
be t14-like at ~2600 or worse than t15). Their only use is
lane budgeting: *if* conditioning stays t15-like, every
remaining Branch A row is a cap problem, not an N problem —
full-tree wall at N=5190 already scales ~1750–2400s against
cap1800 (`t15_exit4_fork.md` §0–1), and linear-in-N scaling
puts N=7000–9000 full trees at ~2360–4160s. There is no
full-tree N that both covers a t15-like Lmax and fits cap1800
for t16–t18 either. That, not the loss number, is the binding
constraint the reprice must respect.

## 2. Why not just raise the factor (rejected)

Covering the t15 analogue range from the t14 anchor would
have needed factor ≈1.93–2.24 instead of 1.3 — and that is
fitted to the failure it claims to predict, on one censored
observation. Applied forward it prices t16 diag at
N≈7000–8200 (table above), whose full-tree wall (~2360–3700s
scaled) busts cap1800 before loss is tested: the run then
EXIT:124s or EXIT:4s censored and prices nothing, exactly the
t14@N6680 failure mode. A factor big enough to be safe on
loss is too big to finish; a factor small enough to finish
is the one just falsified. Cross-curve anchoring is therefore
retired for diag pricing. (It survives only as the §1
budgeting scenario, labelled as such.) Never trim or inflate
a factor post hoc to fit a ceiling/cap — v1 §1 stands.

## 3. Replacement pricing: each curve measures itself

Per curve, in serial order subject to §4, two separately
decided slots (neither auto-queued from the other; each needs
its own queue sheet + main/Jason decision):

1. **Subset diag (measure Lmax_own, claim nothing).** Worst
   v₂ classes only — reps **16,32** on the Branch A disk
   (41% of NODEs on t11/t14 trees, wall share judgementally
   40–60%; rep32 binding, rep16 second, within-class losses
   identical on every measured curve) — at N high enough to
   cover the plausible own-Lmax range: budget for
   N≈6500–7500 (budget N−T ≈6430–7430, covering the §1
   t16–t18 own-Lmax scenarios with headroom; final N set in
   the queue sheet from the then-current t15 fork outcome —
   if t15's measured Lmax lands above 5829, shift the range
   up by the excess, do not reuse these numbers). At 40–60%
   wall share this is judgementally ~950–2200s: mostly inside
   cap1800, and an EXIT:4/124 failure is cheap and returns a
   deeper censored bound rather than a burnt full slot.
   **Load-bearing caveats** (from `t15_exit4_fork.md` §2):
   pre-registered diag-only, export discarded, no
   constancy/cond2 claim, no Q-verifier PASS quoted — the
   driver computes constancy over reps actually run, so a
   subset export would wear a mod-4 label it did not earn;
   START header must say subset-diag-not-prod and name reps
   run. Calibration on reps[0]=16. Lmax_own = max over both
   stability trees of per-stage maxima, recorded by stage;
   a censored EXIT:4 hidden loss is a lower bound at its
   depth, never an Lmax, and no prod N inherits it.
2. **Prod (only from own measured Lmax).**
   `Np = ceil10(T + Lmax_own + 15)`, pair Np/Np+10,
   pre-registered acceptance `Lmax_prod ≤ Lmax_diag + 15`,
   `min_abs_prec ≥ T` every node, Y/depth/vec/stable matching,
   Q-verifier ok=1 same slot. §1 scenarios put Np at
   ~5500–7100 with full-tree wall ~1900–3300s scaled — i.e.
   prod will very likely need either Jason's cap raise
   (2700–3600s, recorded pre-launch) or the structural wall
   fix (v₂-class dedup / split-tree checkpointing,
   `t15_exit4_fork.md` §3 C1, soundness audit first, t15+
   pins only). Decide that with Lmax_own measured, per curve;
   do not pre-commit the cap raise on scenario numbers.
   t18 additionally needs cap/memory pre-registered before
   staffing (e=35, s=11, 2046 exclusions, no ceiling on
   record).

Ordering: t15 fork first (its B-option subset diag is the
template and its Lmax calibrates the §3.1 N range — calibration,
not anchoring). Then t18 if iso undis-charged, else t16→t17→t18.
One heavy CAS at a time; subset diags serialise with Route A
iso slots and the t11 prod lane.

## 4. Iso gates t16/t17 (unchanged, blocking, independent of N)

t16/t17 each carry 2 iso-completion rows at v=2 (isoUsed=2;
kerDimUpper=5/7 vs thresholds 13/14 — not threshold-critical,
kernel-exactness-critical: a diag on the with-iso kernel
prices a possibly-too-small kernel, the direction that voids
cond2). **No t16/t17 toy/calib/subset-diag/prod at any N until:**

- **Route A** (preferred, `drafts/iso_routeA_t16t17_plan.md`):
  exact square cert replaces both rows (budgets t16 ≤120,
  t17 ≤63 tests, one CAS slot per curve, toy-validate first,
  stop at span target, no Route-B chaining); re-export,
  verifier replacement patch landed, cond1 re-earned with
  isoUsed=0 and recomputed kerDim/kerDimUpper quoted; s,
  exclusions (nominal 6/30) and toy N (200/210) rechecked
  against the recomputed kernel before staffing. Partial
  discharge (1 row): isoUsed=1, kerDimUpper=kerDim+1, gate
  stays closed.
- **Route C**: B2a justification accepted by main in writing,
  recorded in START header; kerDimUpper=5/7 and isoUsed=2
  travel in every claim sentence forever, never bare kerDim.

**Star-defer:** iso undis-charged at t16's turn ⇒ t18
(isoUsed=0, critical-path) leapfrogs both stars; never block
the lane on a star, never staff Route A under time pressure.
Note the interaction with §3: subset-diag pricing does not
soften this gate — measuring Lmax on the wrong kernel still
measures the wrong kernel's tree shape/reps, so the gate
covers subset diags too.

## 5. Stale-N warnings (do not launch, do not quote as prices)

| stale N | curve | source | why void — v2 update |
|---|---|---|---|
| 7670 | t16 diag | `cond2_remaining_queue.md` §3 | t11-anchored; **now coincidentally inside the §1 scenario range (7080–8180) — this makes it more dangerous, not valid**: right magnitude, wrong derivation, no wall/cap analysis, iso gate unaddressed |
| 8170 | t17 diag | same | same; scenario chain 7540–8700 brackets it by accident |
| 8660 | t18 diag | same | same; direct scenario 7990–9230; still no cap/memory pre-registration |
| 10000 / 11000 | t16 / t17 | `t16/t17_halving_diag_pricing.md` | veto-era ceilings, reference only; full-tree wall at these N is multiples of cap |
| 5930 / 6320 / 6700 | t16/t17/t18 prod | `cond2_remaining_queue.md` §3 Np̂ | t11-anchored forecasts; prod priced from own subset-diag only (§3.2). Coincidentally near §1 prod scenarios — same warning as 7670 |
| 3460-derived 5190 | t15 retry | `t15_diag_queue_exact.md` §4 | t15's own fork floor, not a t16–t18 anchor; `t15_exit4_fork.md` shows it doubly marginal even for t15 |
| any 1.3× formula value | t16–t18 | v1 §2 | rule falsified at t15 (§0); §1 table is damage illustration, not a price list |

Any sheet/status cell/START header carrying these for t16–t18
is stale; main's fold-ins should flag t16–t18 cells "stale —
self-measure per reprice v2" in the same pass. The skim-launch
risk is now specifically *confirmation by coincidence*: a
stale N that looks vindicated by §1 scenarios invites launch
without the subset-diag, iso, or cap decisions that are the
actual gates.

## 6. Launch checklist pointer (per row, when its turn comes)

Queue sheet must pin: driver/helper/Q-verifier + Selmer JSON
sha256 (drift = stop + reprice; toy/calib rerun on new driver
sha), subset-diag-not-prod + reps-run in START header (diag)
or own-Lmax + formula (prod), iso discharge ref (t16/t17) or
isoUsed=0 (t18), GRH-conditional + s/kerDim/isoUsed/
kerDimUpper + diag-not-prod + Stage1-not-trueAnn labels,
cap decision recorded pre-launch, reqFree checked, main-held
foreground, stop at first nonzero EXIT, new dated log/export
names never overwriting. Test elements echoed verbatim from
JSON, never re-selected; never hand-edit cond1. Full
checklist: `cond2_remaining_queue.md` §5.

## Friction footer

- Slowed by: v1's conditional formulas had to be re-run against
  a censored floor + analogue range rather than a measured
  Lmax_t15 (fork undecided), and three generations of N
  (veto ceilings, t11 table, 1.3× rule) plus now-coincidental
  scenario overlap all had to be disentangled per number.
- Guessed: analogue Lmax_t15 5040–5829 and everything chained
  from it (§1), subset wall share 40–60%, linear-in-N wall
  scaling, §3.1 N≈6500–7500 range — judgement, labelled;
  measured facts are §0 only. Own-Lmax could land t14-like
  (~2600) and make §3 look overcautious; that is the cheap
  direction to be wrong.
- Rule that would help: retire cross-curve anchors in the
  queue template itself — every diag queue sheet states
  "anchor: own subset-diag Lmax=<value> reps=<list>" or
  "subset-diag, export discarded", and fold-ins flag any
  cell whose N derivation names another curve; plus driver
  RESULT lines record reps-actually-run so subset exports
  can never wear full-disk constancy labels (carried from
  `t15_exit4_fork.md` friction, still unimplemented).
