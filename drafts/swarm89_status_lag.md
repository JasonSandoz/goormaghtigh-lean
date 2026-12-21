# swarm89 10/10 — STATUS headline vs current evidence, fold debt, % audit

Checked 2026-12-21 ~09:26 PST. No Lean/git/heavy/dispatch (heads below are
as-labelled in drafts, not git-verified here). Scope only: STATUS headline
lag, fold debt top 5, % audit.

## Headline as written

- `STATUS.md` top fold: **~09:11 PST, head `78f404a` pushed, H2 OPEN
  ~81% unconditional / ~55% LTS-submittable (judgement, unchanged),
  nothing solved/uploadable** (`STATUS.md:10-15`, mtime 17:12Z).
  Next folds below it: 09:09 (`625ad80`), 09:02 (`c35d450`) — stacked
  superseding headlines, reader must take top only.
- `README.md` delta is **09:05 PST**, `plan.md` execution fold **09:06
  PST** (both mtime ~17:07Z): already behind STATUS 09:11, and both
  still say Coleman "Stage-1 exports 4, promotions 0". `OBLIGATIONS.md`
  / `agents.md` mtime ~17:02-17:03Z, pre-09:11 fold.
- So STATUS is the freshest of the five md files but is itself
  **~15 min / at least 4 labelled heads stale** at check time: drafts
  since 17:12Z cite heads `10b5dbc`, `983bfd9`, `6f1106bd`, `2501fa6`,
  `bdb2b27` (swarm86-88, `delta_gha_0925.md`). "Head 78f404a" and its
  in-flight list must not be quoted as current.

## What current evidence (swarm85-88 + 09:20-09:25 extracts) does to it

Still true, quote-safe: H2 OPEN; nothing solved/uploadable; promotions /
true-Ann / Coleman-closed = 0; delta_class unbounded everywhere, GRH
labels unmoved, tightest B=2 (t9/t12); cond2 t15 EXIT:4 ceiling decision,
t16/t17 iso, t18 diag, t9 cond1=0 enlarged-Gamma all still open;
assembly fields 6->7->4, LTS B1/B2/C1/C2, R3 held.

Stale / superseded in headline or its in-flight list:

1. Coleman Stage-1 count **4 is dead**: 4 (C7/C13/C19/t8) -> 5 (t10
   50855146595 full bundle, GRH=1, true_ann=0) -> 8 (t12 50855166975,
   t5 50856229496 + t6 50856235692 polygon-v1, GRH=0) -> t11 prec12
   50856548133 PASS also landed (swarm88_latest3). Ceiling whole:
   exporter-only except t10 (validator/mutation/JSON landing owed),
   polygon-gate soundness unaudited, t6 RESULT lacks GRH field.
   Breadth, not depth: promotions still 0.
2. Sage smoke is no longer "redispatched/in flight": PASS banked
   50854685859 @ `1e3aa30` (not 10b5dbc), Gate 0 discharged,
   production already ran (swarm86_sage_pass).
3. t9 box: stage B EXHAUSTED, survivors=2 target_hits=2 exact=1
   (50855564578, duplicate of 50854715969) — but survivor records lost
   to a `.jsonl` copy-glob miss, and swarm88_t9_witness: no landed
   `t9_d1_bind pass=1` RESULT triple, registry still says T1
   unwitnessed. Headline "no production box ran" is superseded;
   "cond1 repaired" would be false. Both misquotes are live risks.
4. Pronic topo moved 0/9 -> 4/9 (50856563133 EXIT:1 ok=4/9
   fail=h2_free_kills; swarm89_pronic_path). Headline only has the
   linear_combination import fix + redispatch.
5. Delta: Slot V t10-t18 complete 8/8 (s=0, pays nothing; t17 B=7
   honest not 9); t12 certify diag 50854910017 EXIT:124 timeout600,
   no cert; t9 FB-doubling STABLE delta_paid=0 (50856883906) + shard
   calibration PASS pays nothing (50857142544, delta_gha_0925).
   Headline's "Route 1 execution per Jason 09:11" has no landed
   certify result behind it yet in these sheets.
6. In-flight list (09:11) is largely resolved/replaced; unresolved
   unknowns remain 50856555637 (sage @6f1106bd) and 50854840015
   (gp/python @6076f52e, >12 min at swarm88 check), targets unknown —
   fold nothing. Theory B1/B2/C1/C2, phi t10, C7 calibration, t16 v4,
   t18 diag outcomes are not in swarm85-88 sheets: still owed folds,
   not silently assumed landed.

## Fold debt — top 5 (in fold order)

1. **New STATUS headline fold** (supersedes 09:11): current head,
   Coleman Stage-1 8 (+t11 prec12, tiers/ceilings whole, promotions 0),
   Sage Gate 0 PASS, t9 survivors-lost + bind triple owed, pronic 4/9,
   delta Slot V 8/8 + t12 diag EXIT:124 + FB/shard pays-nothing,
   live-run list with IDs. Without this every 5-min status quotes a
   dead count and a dead head.
2. **README 09:05 + plan 09:06 sync** to that fold (both still
   Stage-1=4, Sage "smoke dispatched", Slot V partial). STATUS says
   README/plan "never contradict it" — currently they lag it by two
   folds and evidence by three.
3. **t9 D1 witness triple**: distinct-survivor transcript + bound
   record + landed `t9_d1_bind pass=1` RESULT log, and fix the stale
   "T1 unwitnessed" registry clause (swarm88_t9_witness). Highest
   misquote risk per line in the repo right now.
4. **Coleman validator tier**: t5/t6/t11/t12 exporter-only -> validator
   + mutation + JSON landing (only t10 full bundle); unify RESULT
   schema (t6 missing GRH field); audit polygon-v1 gate soundness
   before any promotion language. Fold into OBLIGATIONS labels.
5. **Dispatch ledger** (run-id -> target+env+rerun_of/what-changed at
   dispatch time): 4th consecutive sweep with in-progress targets
   unidentifiable (50856555637, 50854840015) and EXIT flips
   (t5/t6/t11) attributable only by cross-sweep archaeology
   (swarm88_latest3 friction). Also bank unbanked Slot V logs
   t11/t17 (swarm86_delta_all).

## % audit — 81 / 55

- Source: rejudge30, 2026-12-20 (`drafts/estimate_rejudge30_20261220.md`):
  scored 81.25 (range 72-87) / 55.0 (46-60), judgement not measurement.
  Every fold since (09:02/09:09/09:11, README, plan) repeats
  "unchanged" — correctly, on the evidence above: **no field, curve,
  label, or leaf has been paid since**. Delta unbounded, promotions 0,
  cond2 t15-t18 + t9 repair open, assembly/LTS open. Stage-1 breadth
  4->8(+t11), Slot V completion, Sage Gate 0, pronic 4/9 are
  venue/prep progress of exactly the kind rejudge30 prices at +0
  ("emitted != checked != submittable; prep priced +0").
- Audit verdict: **81/55 stands; do not move it on swarm85-89
  evidence, and do not let the stale Stage-1=4 count argue it down
  either** — the count was never the priced predicate (promotions /
  true-Ann is, still 0). Quote only as "rejudge30 ~81% unconditional /
  ~55% LTS-submittable (judgement)", with ranges if pressed.
- Rejudge triggers to pre-register in next fold (not yet met): first
  Coleman promotion/true-Ann, delta_class<=B at any curve (or STRONG
  =0), t9 bind triple landed, cond2 t15-t18 any one closed, assembly
  fields discharged, theory B1/B2/C1/C2 checked. Any one of those
  without a rejudge = % debt; none has happened.

FOLD: STATUS headline is 09:11/head 78f404a and ~15min/4+ heads stale;
H2 OPEN, nothing solved/uploadable, promotions/true-Ann=0, delta_class
unbounded/GRH unmoved, cond2/assembly/LTS debts all still stand, but
Coleman Stage-1 4->8 (+t11 prec12, exporter-only except t10), Sage Gate 0
PASS 50854685859, t9 stage-B survivors=2 records lost/bind triple owed
(cond1 NOT repaired), pronic topo 4/9, delta Slot V 8/8 pays nothing +
t12 diag EXIT:124. Fold debt top5: (1) new STATUS headline, (2) README/
plan sync, (3) t9 witness triple + registry fix, (4) Coleman validator
tier + RESULT schema, (5) dispatch ledger. % audit: rejudge30 81/55
(scored 81.25/55.0, ranges 72-87/46-60) stands unchanged — no priced
predicate paid; prep/breadth priced +0; rejudge owed only on first
promotion, delta<=B, t9 bind, cond2 close, assembly discharge, or
theory check.

Friction: FOLD: (1) Stacked superseding headlines (09:02/09:09/09:11 in
one file, README/plan two folds behind) make the quotable state
position-dependent — smallest rule: fold replaces headline block in
place and bumps README/plan delta lines in the same fold, or explicitly
marks them stale-as-of; measure: next status quote needs no "top only"
caveat. (2) This audit had to reconstruct "current" from 9 swarm sheets
+ 3 extracts because no single fold since 09:11 exists — the 5-min
status cadence is generating evidence faster than folds absorb it;
rule: one named fold owner per swarm integrating FOLD lines before the
next swarm launches. (3) Git forbidden in this slot, so head currency
(78f404a vs 2501fa6/bdb2b27) is as-labelled in drafts, unverified here
— fold owner must verify head before quoting.
