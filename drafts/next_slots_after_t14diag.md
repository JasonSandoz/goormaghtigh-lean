# Next slots after t14 diag / prod retry1 — t15 diag N=3460 → L1 → t11 prod

H2 swarm42 8/10, 2026-12-20. Planning only; authorises no run.
No Lean/git/CAS run by this agent; nothing committed/pushed/submitted
without Jason approval. Supersedes the ordering in
`drafts/next_slots_after_t12prod.md` (swarm41 9/10): its slot 1
(t14 diag) has landed — via a capped attempt and a repriced retry,
not at the priced N — and t14 prod retry1 is the slot now running.
This sheet orders the three candidates behind it: L1 generator patch
(1.5–3 h), t11 prod, t15 diag.

## 0. State at writing (measured)

- **t14 diag landed, Lmax=2426.** Attempt1
  `drafts/halving_t14_diag_v7_n6680_20261220.log`: EXIT:124 at the
  1800s cap, first tree complete to depth4 rep32 with max
  loss_from_N=2432, second stability tree died depth1 rep8, no
  RESULT/export. Retry1
  `drafts/halving_t14_diag_v7_n2800_retry1_20261220.log`
  (N=2800 = ceil10(64+2432+304 headroom), fresh decision, not a cap
  extension): `RESULT stoll_q t=14 s=6 cond2=1 tag=q_computed
  depth=4 |Y|=4 N=2800/2810 stable=1 constancy=mod4 calib=1 GRH=1
  isoUsed=0`, EXIT:0, `LOSSCHECK per_depth={0:134, 1:1118, 2:1892,
  3:2421, 4:2426} Lmax=2426 prod_Np=ceil10(64+Lmax+15)=2510`;
  Q-verifier ok=1 VERIFY_EXIT:0
  (`drafts/stoll_q_t14_diag_v7_n2800_retry1_verify.log`).
  GRH-conditional, Stage1-not-trueAnn, diag-not-prod.
- **t14 wall anchor:** retry1 tree+export ≤694s at N=2800
  (START 13:40:37Z, verifier START 13:52:11Z bounds it;
  `drafts/cas_wallclock_ledger.md` §5). Attempt1 at N=6680 is
  censored >1800s. N ratio 2.39 bought >2.6× wall — wall is far more
  N-sensitive than the old N^1.5–2.0 assumption, and an overshot N
  cap-expires where a right-sized one lands (ledger §5 audit).
  Total diag slot burned ≈2495s (1800 capped + ≤694 + ~1 verifier).
- **t14 prod retry1 running at writing:**
  `drafts/halving_t14_prod_v7_n2510_retry1_20261220.log`,
  START 2026-12-20T13:56:41Z, N=2510/2520 pair, cap1800,
  gp-timeout600, memGate=PASS (avail=341Mi), benign-tolerance loss
  gate in START header (Lmax_prod ≤ Lmax_diag+15, minprec ≥64,
  Y equal). Attempt1 died ~34s in with no EXIT (parent-run death,
  main NOTE in `drafts/halving_t14_prod_v7_n2510_20261220.log`);
  retry1 is the same N/caps relaunched main-held foreground, caps
  not extended. No prod claim exists until retry1 lands RESULT +
  EXIT:0 + verifier ok=1.
- **Loss landscape re-anchored:** diag Lmax t11=3958, t12=1896,
  t14=2426. The t11-anchored forecasts (t14 L̂=5089, N=6680) overshot
  ~2.1×; t11 now reads as the conditioning outlier, not the trend.
  Every downstream diag price inherited from t11 (t15 N=7180/9000,
  t16 7670, t17 8170, t18 8660 in `cond2_remaining_queue.md` §3 /
  per-curve pricing sheets) is stale and, at those N, would
  cap-expire on the t14@6680 evidence before measuring anything.

## 1. Recommended order

**1. t15 diag N=3460 (§2) → 2. L1 generator patch (§3) →
3. t11 prod N=4030 (§4, optional/filler).**

Rationale in one line each: t15 is the only candidate producing new
mathematical information and it reprices the whole t15–t18 lane for
~15–20 min of CAS; L1 is real banked value but 1.5–3 h main-held
with no new math and nothing downstream waiting on it this week, so
it takes the next long hold after the cheap CAS information is in;
t11 prod is claim hygiene only (diag + verifier ok=1 already on
record) and is the designated short-hold filler, never a reason to
delay either of the other two. This preserves swarm41's
CAS-info → L1 → t11 logic with t15 substituted for the landed t14.

Filler exception (unchanged from swarm41 §5): if after t15 diag the
main hold is <~2 h but ≥~15 min, run t11 prod as filler and start
L1 at the next long hold — do not start L1 in a short hold, since
stage-boundary pausing strands a half-patched generator across runs.
If the hold after t14 prod retry1 is <~25 min total, skip t15 too
and run t11 prod only; t15 needs its full slot (§2) main-held,
detached/parent-run death being the documented failure mode
(t14 prod attempt1, t12 deaths).

## 2. t15 diag — repriced from t14 Lmax=2426 / wall ≤694s@2800

Inputs already landed: t15 Selmer v3 export cond1=1, s=kerDim=5,
kerDimUpper=5, slack=7, isoUsed=0, verifier PASS
(`drafts/pari_20261220_t15_selmer_v3.log` RESULT + EXIT:0,
`drafts/t15_v3_verify.log` VERIFY_EXIT:0, JSON
`drafts/t15_selmer_fast_v3.json`). GRH-conditional in every claim;
norm-audit star: generation half discharged (corrected normTest in
the v3 exporter), landing discharge still to be recorded —
`cond2_remaining_queue.md` §3 requires it in the START header, and
until then "t15 norm-audit owed" travels with t15 quotes. e=29,
T=68, reps 4..32 mod-4 disk, depth 4 assumed (measurement, not
claim), exclusions 2^5−2=30.

Sequential reprice rule (`cond2_remaining_queue.md` §2, supersedes
its table row by row) off the most recent measured diag, t14:

```
N_diag(t15) = ceil10(T15 + 1.3·(e15/e14)·Lmax_t14)
            = ceil10(68 + 1.3·(29/27)·2426)
            = ceil10(68 + 3387.4) = ceil10(3455.4) = 3460
stability pair 3460/3470, loss budget 3460−68 = 3392
L̂(t15) = (29/27)·2426 ≈ 2606 ⇒ prod forecast ceil10(68+2606+15) = 2690
```

This replaces both stale prices: N=7180 (t11-anchored table) and
N=9000 (`t15_halving_diag_pricing.md`, priced off t11's censored
≥4194 under a since-lifted veto). At either N the t14 pair
(>1800s@6680, ≤694s@2800) says the run cap-expires in the second
stability tree and returns a censored loss — the exact failure
t14 attempt1 just paid 1800s for. Overshoot is not insurance; it is
the dominant wall cost.

Wall estimate at N=3460: N ratio vs t14 retry1 = 3460/2800 = 1.236;
even at the falsified-low N^1.5–2.0 scaling that is 1.37–1.53× the
≤694s anchor ⇒ ~950–1060s, plus e 27→29 degree growth, minus
s 6→5 (same 8 reps, same depth-4 tree shape expected). Central
**~950–1150s tree+export; slot budget 20 min** including toy/calib
at N=190 (~10–25s each, ladder precedent) and ~1s verifier. Cap
stays 1800s / gp-timeout 600 — ceilings, not predictions; the cap
tail is real (wall exponent is censored from below by t14
attempt1), and any cap raise is a Jason decision before launch,
recorded in the START header, never in-slot.

Risk that prices the contingency, stated plainly: budget 3392 is
1.30× the degree-scaled t14 loss but **below t11's measured
Lmax=3958**. If t15 conditioning is t11-like rather than
t12/t14-like, the diag EXIT:4s saturated. That is a diagnosis, not
a cond2 failure, and the sequential rule then prices the retry at
N ≥ ceil10(3/2·3460) = 5190 by fresh main/Jason decision — note
5190 wall-scales to ~1750–2400s off the t14 anchor, i.e. at/over
cap, so a saturated t15 is a genuine fork (cap decision vs
worst-reps-only vs structural-loss diagnosis), not an auto-retry.
Do not pre-empt this by inflating the first diag toward 4200+:
that trades a possible EXIT:4 (cheap, informative, ~minutes to
saturation on t11 precedent) for a near-certain cap-tail burn on
every outcome. The 1.3 factor is the agreed headroom; trimming or
padding it post hoc to fit a ceiling/wall was rejected in the t12
sheet and stays rejected.

Gates (all before launch): t14 prod retry1 landed clean or §5
branch taken; norm-audit discharge recorded in START header;
driver/helper shas match the v7 pins in the t14 prod START header
(`stoll_halving_v7.py` 5aacec3d…, hilbert helper a5143aeb…) or stop
and reprice; Selmer JSON sha256 recorded in START; toy+calib
N=190 EXIT:0 before the tree; memGate ≥300Mi; one heavy CAS at a
time, main-held foreground. Diag = pricing data only, no PASS
claim, never quoted as prod; prod priced afterwards from t15's own
Lmax as ceil10(68+Lmax+15), never auto-queued. A landed t15 diag
also re-anchors t16–t18 via the same sequential rule — their table
N values (7670/8170/8660) must not be launched as written.

## 3. L1 generator patch — second, next long hold, 1.5–3 h

Unchanged from swarm41 §2 repricing (not "minutes"): combined
t5+C19(+t4 selmer-only) generator patch, Stages 0–7 of
`bridge_patch_staged_exec.md` / `lean_L1_queue_exact.md`, main-only,
foreground, sole writer of the 1197-line generator; Stages 1–3 have
no literal patch (executor authors registry rows, predicate
unification at ~8 sites, Findings A/B/C gates, header/render text),
Stage 4 matrix includes ~25 listed-but-unscripted mutated-input
refusals, Stage 6 is six serialized Lean invocations (check, axioms
over 40 theorems, 4 mutations each EXIT:1) with swarm quiesced and
memGate 300Mi before each heavy step, Stage 7 docs across
STATUS/plan/README/OBLIGATIONS/agents.md. Wall: **≈1.5–3 h
main-held; 60–90 min only if Stages 1–3 land clean first try**; any
regression churn adds a fix–re-emit–recheck loop inside the slot.
It blocks the CAS lane for its whole duration.

Why second and not first: L1-first would delay t15's lane-repricing
information by 1.5–3 h for zero CAS information, and t15 is only
~20 min — the asymmetry is now larger than when swarm41 ordered
t14 (30 min) ahead of L1. Why second and not third: its value is
real (banks t5+C19 into the bridge 26→40 theorems; the generator
path every later curve incl. t11/t14/t15 must pass; pin-drift risk
on 13 shas grows per swarm, and L1 has already been deferred once
by main's `order-flip=L1-deferred-one-slot-generator-patch-not-cheap`
header) and t11 prod buys nothing that waits. Deferring L1 behind
t11 as well would make it the perpetual filler-slot loser. Gates:
start only with a ≥~2 h main hold (else §1 filler exception);
rollback from `/tmp` backup if Stages 1–4 go red, stop at stage
boundary, CAS lane not held hostage — t11/t15-prod proceed and L1
re-queues; t5 unconditional-via-certify and C19 isoUsed=1/
kerDimUpper=7 labels travel in every emitted claim sentence.

## 4. t11 prod — last / filler, ~8 min, hygiene only

N=4030/4040 = ceil10(52+3958+15), queue-ready per
`t11_prod_queue_exact.md`; wall anchor diag 456s@4200 ⇒ prod
**~400–456s, slot ~8 min** under cap1800/gp-timeout600. Diag
already cond2=1 EXIT:0 (`halving_t11_diag_v7_n4200_20261220.log`)
with Q-verifier ok=1 on the diag export
(`stoll_q_t11_diag_v7_verify2.log`); nothing waits on the prod
export, and skipping prod outright remains a legitimate main/Jason
decision — relabelling the diag as prod is not. GRH-conditional,
Stage1-not-trueAnn in every quote.

Gate amendment is now settled, not pending: the t12 loss-shift
reconciliation landed benign (`drafts/t12_loss_shift_reconcile.md`;
t14 prod START header already carries the benign-tolerance form),
so t11 prod launches only with that amended gate recorded in its
START header — Lmax_prod ≤ 3958+15, min_abs_prec ≥ T=52, Y/depth
equal to diag, verifier ok=1 on the prod export — never the
queue sheet's original exact per-depth loss equality
{259,2153,3377,3919,3958}, which t12 proved is not how tracked
precision behaves across N. A loss shift beyond tolerance or Y
change = stop, quote neither run as prod, diagnose before any
further CAS slot. Note for the record: t11's Lmax=3958 is now the
lane outlier (t12 1896, t14 2426); t11 prod re-measures its own
tree only and reprices nothing downstream.

## 5. Branch table — t14 prod retry1 outcome decides

| t14 prod retry1 outcome | order |
|---|---|
| **Clean**: RESULT cond2=1, EXIT:0, verifier ok=1, benign-tolerance loss gate met | **t15 diag N=3460 → L1 → t11 prod** (§1, filler exception applies) |
| **Dies again, no EXIT** (second parent-run death) | Do not auto-relaunch a third time blind: main records death mode/heartbeat fix first; meanwhile **L1 may start** if a long hold exists (ungated by CAS), else t11 prod filler; t14 prod retry2 vs t15 diag order is a fresh main decision once the death mode is addressed — two deaths at ~34s/depth0 is a harness problem, not a pricing problem |
| **EXIT:124 cap / EXIT:4 saturated / cond2≠1 / loss beyond benign tolerance / Y change** | CAS lane held pending diagnosis; **L1 first** (only ungated slot); t15 and t11 both held — a precision-story break at t14 invalidates the Lmax anchor §2 prices from and the amended gate §4 launches under; quote t14 diag only, no prod claim |
| **Clean but main hold fragments** (<25 min pieces) | t11 prod filler in the first ≥15 min piece; t15 diag at first ≥25 min hold; L1 at first ≥2 h hold; order among the three otherwise unchanged |

Bookkeeping on the clean branch (main, same turn): t14 prod claim
quoted only with GRH-conditional + Stage1-not-trueAnn + benign-gate
wording; `cond2_remaining_queue.md` §3 t15 row superseded by §2
here (N=3460, not 7180) and t16–t18 rows flagged stale pending
t15's landed Lmax; no md claim upgrades t14/t15/t11 beyond
cond2-stage (GRH removal, Coleman true-Ann, theory fields, Lean
instantiation remain per curve).

## Friction footer

- Slowed by: three generations of t15 price on disk (9000
  veto-era, 7180 t11-anchored table, 3460 sequential-rule) with no
  sheet marking the older two superseded — the t14 overshoot
  (N=6680 priced off t11, Lmax landed 2426, 1800s cap burned) is
  what stale anchors cost when launched as written; also t14 prod
  attempt1's death exists only as a prose NOTE appended to a dead
  log, and retry1 was already running before this ordering sheet
  was commissioned, so §5 must branch on an outcome not yet known.
- Guessed: t15 wall band (~950–1150s; exponent censored from below
  by t14 attempt1, degree/s factors judgement), L1 stage walls
  (carried from swarm41, still no measured precedent), t11 prod
  wall (~400–456s off diag anchor), probability t15 conditioning
  is t11-like vs t12/t14-like (unquantified — priced as the EXIT:4
  contingency, not a number). Measured: t14 diag Lmax/per-depth
  losses, ≤694s@2800 and >1800s@6680 walls, verifier ok=1, t15
  Selmer cond1/s/isoUsed, t11 diag Lmax=3958/456s.
- Rule that would help: when a diag lands, the same main turn
  appends a one-line `REPRICE next=<curve> N=<sequential-rule
  value> supersedes=<old N> in <sheet>` to the diag log tail (or
  the ledger), so no later swarm has to rediscover that table
  prices are stale; and every halving log gets the ledger §4
  `END <ts> wall=<s>s exit=<n>` footer from the launching shell,
  including on death, so ordering sheets stop branching on prose
  NOTEs and mtimes.
