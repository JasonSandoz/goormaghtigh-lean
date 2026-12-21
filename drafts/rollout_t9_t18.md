# Rollout t9–t18 — Branch A cond2/assembly queue (live, 2026-12-20 ~02:37 PST)

Disjoint scope: this file only. No Lean, no git, no heavy CAS by
author; nothing committed/pushed/submitted. H2 remains **open**;
no row below closes a curve by itself. Supersedes the t9–t18
portion of `drafts/branchA_cond2_queue.md` /
`drafts/branchA_cond2_rollout.md` (their disk/N rationale and
claims discipline still stand); state source is the live sheet
`drafts/status_2217.md` (updated in place 02:35 PST, swarm26)
plus RESULT lines grepped from logs at write time. Update this
file in place when a slot lands — do not stack a successor sheet.

## 0. State per curve (quote with labels, never bare)

All t9–t18 Selmer rows are **GRH-conditional** (certifyMode=0;
certify full/quotient/diag expiries stand for t9–t12, δ≤slack is
the GRH-removal route, not longer certify). Cond2 PASS never
upgrades GRH. Finite cond2 data only — theory fields
(B2a/B2b/B3/S1a/S1b), Coleman true-Ann assembly, GRH removal and
Lean instantiation remain per curve even after cond2=1.

| t | kerDim/thr/slack | s | cond1 | cond2 | status / gate |
|---|---|---|---|---|---|
| 9 | 4/6/2, clgp order 2 | 4 | **0 genuine** (kerSigmaDim=1) | blocked | halving forbidden off v3 export |
| 10 | 2/7/5 | 2 | 1 | **1 prod N=1340/1350, verifier ok=1, GRH=1** | done at cond2 layer |
| 11 | 4/8/4 | 4 | 1 | none — diag EXIT:4 ×2 saturated | STOP, no ladder |
| 12 | 7/9/2 | 7 | 1 | none yet | cond2-ready, next halving slot |
| 14 | 6/11/5 (2026-12-19 log) | 6 | unmeasured at v3 | none | v3 export running, no RESULT |
| 15 | 5/12/7 | 5 | 1 (2026-12-19 log, s=1 void) | none | v3 export + norm-test audit owed |
| 16 | 3/13/10, isoUsed=2, kerDimUpper=5 | 3 | 1 (2026-12-19 log, s=1 void) | none | v3 export + iso justification owed |
| 17 | 5/14/9, isoUsed=2, kerDimUpper=7 | 5 | 1 (2026-12-19 log, s=1 void) | none | v3 export + iso justification owed |
| 18 | 11/15/4 | 11 | 1 (2026-12-19 log, s=1 void) | none | v3 export owed; last (2046 exclusions) |

Warnings that travel with every quote:

- **2026-12-19 cond1=1 shorthand is void wherever σ was
  ⟨d0⟩-only (s=1).** Only full-basis v3 exports
  (sigmaCols=kerDim asserted, verifier PASS) carry a quotable
  cond1: so far t9 (cond1=0), t10, t11, t12. t14–t18 cond1 must
  be read off their own v3 RESULT at s=kerDim — t9 is the
  standing warning that threshold/verifier PASS ≠ cond1-ready.
- t16/t17: quote kerDimUpper 5/7, never bare kerDim, until iso
  rows are replaced or B2a-justified (iso rows can shrink the
  kernel — dangerous direction). Iso replacement is not
  critical-path for the ker bound (slack ≥7 after kerDimUpper),
  but cond2 trust is gated on it.
- t15: norm-test audit owed (wrong least-nonsquare entries on
  record, span full) before halving trusts im σ; audit status
  carried verbatim in its export.
- EXIT:4 guard refusals and cap expiries are never cond2
  failures and never cond2 claims.

## 1. Per-curve next step

### t9 — cond1=0 genuine; two routes, no halving
Adjudicated (`drafts/t9_cond1_adjudication.md`): v=(1,0,1,1) ∈
ker σ, v ∉ {0,d0Coords}, rank Σ=3; 2026-12-19 cond1=1 tested
only σ(d0)≠0. Routes, staff as separate sheets, pick by cost:
(a) enlarge Γ by a class with δ-image v
(`drafts/t9_enlarged_gamma_plan.md`, `drafts/t9_d1_search_exec.md`
— search/exec sheets exist; a found class re-opens cond1/cond2
off a re-export, GRH label travelling, clgp order 2 inside
ambient); (b) Coleman true-Ann for t9 (p=5 multi-disk, corrected
α₀-unit/c_e polygon gate, one row gates all unknown disks).
Optional upgrade test B (light GP nfhilbert paircheck, cap 300s,
main-serialized, `drafts/t9_paircheck_sheet.md`) not yet landed.
Do NOT queue t9 halving/cond2 off the current export; do not
quote gate=PASS_threshold as a cond1/cond2 PASS. Strike stale
cond1=1 shorthand (`branchA_t9t10_export_queue.md:26`,
`lts_coleman_p5_bridge.md:24`, `lts_packaging_plan.md:29`) on
next docs fold-in.

### t10 — cond2 layer done; assembly inputs only
Prod N=1340/1350 cond2=1 depth4 |Y|=4 stable mod4 GRH=1
isoUsed=0, Q-verifier ok=1 — quotable row, still GRH-conditional
(ker2, slack5). Remaining for t10: Coleman true-Ann assembly,
δ_class≤slack GRH accounting (`drafts/grh_delta_t9t10_next.md`),
Lean transcription into cond2 bridge (generator refuse-to-emit
asserts, serialized main-only check), LTS leaf data. No further
halving/export slot for t10.

### t11 — halving STOPPED (saturated loss); decision needed
v3 cond1=1 s=4 verifier PASS (0/2) GRH; toy/calib PASS. Diag
N=2100 EXIT:4 rep16/depth1 hidden loss 2073 (budget 2048);
one-rung escalation diag N=4200 EXIT:4 rep32/depth1 hidden loss
4194 (budget 4148) — second saturated loss, loss grows with N,
lower bound not measurement. Per pre-registered decision:
**stop — no automatic ladder, no second escalation, no widened
tolerance/trust floor.** Next step is a main/Jason decision, not
a slot: either (a) fresh repricing that explains why loss grows
with N (per-depth increments + remaining tree; deg_w=10
Cantor-reduction leading coefficient is the named failure site
both times), or (b) non-halving route for t11 (Coleman p=3
true-Ann; t11 is 3∤t, corrected P₀ gate). Until then quote t11
only as v3 cond1=1 GRH + diag EXIT:4 history; never cond2=0.
Do not let t11 block the queue — t12 onward proceed.

### t12 — next halving slot (cond2-ready)
v3 cond1=1 s=7=kerDim, ker7/threshold9/slack2, verifier PASS
(0/3), GRH; JSON sha256 on record in status sheet. Sequence:
toy+calibration (cap 600s) → diag pricing run
(`drafts/t12_halving_diag_pricing.md` — price N from measured
per-node loss, do not reuse the old L≈5.8t−3 fit: t10 needed
Lmax=1271, t11 saturated >4194, the fit is dead) → prod at
N=ceil₁₀(T+Lmax+15) with N+10 stability, T=4t+8=56 → Q-verifier
same turn. Caps pre-registered in brief (halving whole-run
1800s, gp-timeout 600s, depth-cap 40 FAIL cap); EXIT:4 ⇒ reprice
from logged loss, max one escalation rung, then stop like t11.
Disk X_A={y≡0 mod 4}, reps per Branch A standard settled by
t6/t8/t10 (constancy mod4); never Branch B disk/reps.

### t14 — v3 export running; fold, then halving chain
`drafts/pari_20261220_t14_selmer_v3.log` running at last fold
(cap1800, cond1 unmeasured s=6, no RESULT/EXIT/verifier). Quote
only as running; do not double-queue the heavy-CAS slot behind
it. On landing: fold RESULT+verifier (or guard/expiry) in place
here and in status sheet same turn; cond1 read off RESULT at
s=6 — if cond1=0, route like t9 (enlarge Γ / Coleman), do not
queue halving. If cond1=1: toy/calib → diag pricing → prod →
Q-verifier as t12. Export queue sheet:
`drafts/t14_export_queue.md`.

### t15 — v3 export + norm-test audit, then halving chain
Queue sheet `drafts/t15_export_queue.md`. Order: norm-test audit
(light, parallel swarm slot; wrong least-nonsquares, span full —
audit decides whether im σ from the 2026-12-19 run is trusted or
the export reruns with corrected test sets) → v3 export slot
(cap1800, mode 0 GRH, never in-script certify) → verifier PASS
with sigmaCols=5 assert → cond1 off RESULT (s=5; cond1=0 ⇒ t9
routing) → toy/calib → diag pricing → prod → Q-verifier.
Coleman backup p=11 (#C=3) if p=5 multi-disk gate fails.

### t16 — v3 export; iso gate before halving trust
Queue sheet `drafts/t16_export_queue.md`. v3 export (s=3) →
verifier → cond1 off RESULT. Halving may run for pricing, but
cond2 is not trusted/quoted until isoUsed=2 rows are replaced
with true rows or B2a-justified (exact square test route in
`drafts/iso_row_replacement_plan.md`; cert-strengthening before
pool-widening). Quote kerDimUpper=5 meanwhile. If iso gate is
not met when reached, defer t16 behind t15/t17 — do not block
the queue. Slack 10 is the largest GRH headroom in the tail;
δ accounting still owed, slack is not progress.

### t17 — v3 export; iso gate; hardest bnfinit in tail
Queue sheet `drafts/t17_export_queue.md`. Same chain as t16
(s=5, kerDimUpper=7, isoUsed=2 gate before cond2 trust).
Pre-factor disc externally, native sparse basis, pass explicit
prime lists to nfinit (degree-33 field; C19 f=18 nonsquare
lesson: cubic family from the start at f≥6). Defer behind
unstarred curves if iso gate unmet.

### t18 — last; v3 export, then halving priced from tail data
Queue sheet `drafts/t18_export_queue.md`. s=11, 2046 exclusions,
e=35, wild ramified 3 (c3=3 settled by probe), ker11/threshold15.
v3 export → verifier → cond1 off RESULT (cond1=0 ⇒ t9 routing at
s=11, enlarged-Γ search cost reprice first) → toy/calib → diag
pricing (expect t11-class loss growth; budget the diag as a
measurement, prod N from its Lmax only) → prod → Q-verifier.
Coleman p=5 four-disk with Hensel y≡1 disk is the parallel
route; Jacobi sieve is thinning only, never closure. t18 is
strategically worst (no spectral height bound, F(18)<0) — its
cond2/assembly is on the H2 critical path despite running last
in slot order; do not let tail slippage starve it.

## 2. Queue order and slot discipline

One heavy CAS job at a time machine-wide; Lean checks serialized,
main agent only, never inside a CAS slot; swarm prep (audits,
pricing sheets, enlarged-Γ search design, Coleman data) runs in
parallel disjoint scopes. RESULT line or it failed — missing
RESULT is failure even on EXIT:0. Cap expiry = record + diagnose,
never silently extend; beyond-cap runs are a Jason
machine-commitment decision.

1. **t14 v3 fold** (running) — then its halving chain if cond1=1.
2. **t12 halving chain** — first free heavy slot after t14 export
   (toy/calib → diag → prod → Q-verifier).
3. **t15** audit (light, parallel) → v3 export → halving chain.
4. **t16 / t17** v3 exports; halving trust gated on iso fix,
   deferrable without blocking.
5. **t18** v3 export → halving chain, priced from t12/t14/t15
   diag losses.
6. **t9** enlarged-Γ / Coleman route and **t11** decision —
   parallel tracks, neither blocks 1–5; both need a named owner
   sheet before taking a heavy slot.
7. Per curve as cond2 lands: Q-verifier same turn, Lean bridge
   transcription (serialized), Coleman true-Ann assembly, δ≤slack
   GRH accounting, docs fold-in (STATUS/plan/README/OBLIGATIONS/
   agents.md) same turn as the RESULT — status-sheet stacking
   vs lagging STATUS.md is the standing friction.

Stop/escalate (record, do not improvise): cond1=0 on any new v3
export; calibration failure; depth-cap hit; second saturated
EXIT:4 on one curve (t11 precedent); cap expiry with no RESULT;
disk constancy splitting finer than mod4 on any Branch A curve.

## 3. Claims discipline

- Allowed, labels in the same sentence: "t10 cond2 q_computed
  PASS prod N=1340/1350 depth4 |Y|=4 stable mod4 GRH=1 isoUsed=0
  Q-verifier ok=1 — GRH-conditional, finite cond2 data only."
  Analogous form for future rows, with iso/norm-audit/clgp labels
  where applicable.
- Forbidden: halving before JSON+verifier PASS; re-selected test
  elements; Branch B disk/reps on Branch A; bare kerDim for
  t16/t17; quoting 2026-12-19 s=1 cond1=1 for t14–t18; quoting
  EXIT:4/EXIT:124 as cond2 failures; quoting diag rows as prod;
  extrapolating C7/C13/t10 depth/N/runtime to the tail as
  measurements; silent cap extension; commit/push/submit
  wording without Jason approval.

## Friction footer

- Slowed by: this is the third Branch A cond2 queue document
  (rollout, queue, now rollout_t9_t18) and state still has to be
  re-grepped from logs because sheets lag RESULT lines; the
  s=1-void cond1 shorthand keeps resurfacing in older sheets
  (t9 stale pointers listed in §1) and has to be struck by hand.
- Guessed: t14–t18 cond1=1 at full basis (t9 proved it can fail);
  diag-priced prod N transfers within a curve (t11 loss growth
  says conditioning is curve-specific); iso replacement cost at
  t16/t17; enlarged-Γ class exists/findable for t9. Each guess
  has a named gate above so a wrong guess costs one slot or one
  routing decision, not a claim.
- Rule that would help: every RESULT fold updates this queue,
  the live status sheet, and STATUS.md in the same turn with
  s/kerSigmaDim/rankSigma/cond1/cond2-tag/GRH/iso labels in the
  RESULT line itself — a curve is "done" at a layer only with
  JSON + verifier PASS + sha256 beside the RESULT, and superseded
  queue sheets get a superseded-by pointer at the top instead of
  being left to drift.
