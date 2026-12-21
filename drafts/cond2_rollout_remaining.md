# cond2 rollout remaining — who lacks prod, pricing order, cheapest after t10

Date: 2026-12-20, updated swarm25 10/10 (t10/t11/t12; globs scrubbed to exact logs). Disjoint scope: this file only.
No Lean, no git, no heavy CAS by author; nothing
committed/pushed/submitted. Synthesises landed logs/exports/sheets
only; computes nothing new. Inputs (exact, no globs): `drafts/halving_t5_prod_v6_n900_20261220.log`,
`drafts/halving_t6_prod_v6_n610_20261220.log`,
`drafts/halving_t8_prod_v6_n1280_20261220.log`,
`drafts/halving_c19_prod_v6_n200_20261220.log`,
`drafts/halving_t10_prod_v6_n1340_20261220.log`,
`drafts/stoll_q_t10_verify.log`, `drafts/pari_20261220_t10_selmer_v3.log`,
`drafts/t10_v3_verify.log`, `drafts/pari_20261220_t11_selmer_v3.log`,
`drafts/t11_v3_verify.log`, `drafts/halving_t11_toy_v6_20261220.log`,
`drafts/halving_t11_calib_v6_20261220.log`,
`drafts/halving_t11_diag_v6_n2100_20261220.log`,
`drafts/halving_t11_diag_v6_n4200_20261220.log` (in flight, no EXIT),
`drafts/pari_20261220_t12_selmer_v3.log`, `drafts/t12_v3_verify.log`,
`drafts/branchB_cond2_closeout.md`, `drafts/cond2_rollout_t4t5.md`,
`drafts/branchA_cond2_queue.md`, `drafts/branchA_t9t10_export_queue.md`,
`drafts/t10_export_prep_audit.md`, `drafts/next_cas_lane_order.md`,
`drafts/branchA_t6_t9_export.md`, `drafts/branchA_t10_t11_export.md`,
`drafts/branchA_t12_t14_export.md`, `drafts/branchA_t15_t16_export.md`,
`drafts/branchA_t17_t18_export.md`,
`drafts/pari_20261219_t9_selmer_fast1.log`,
`drafts/pari_20261219_t9_selmer_fast2.log`,
`drafts/pari_20261219_t10_selmer_fast1.log`,
`drafts/pari_20261219_t11_selmer_fast1.log`,
`drafts/pari_20261219_t12_selmer_fast1.log`,
`drafts/pari_20261219_t14_selmer_fast1.log`,
`drafts/pari_20261219_t15_selmer_fast1.log`,
`drafts/pari_20261219_t16_selmer_fast1.log`,
`drafts/pari_20261219_t17_selmer_fast1.log`,
`drafts/pari_20261219_t18_selmer_fast1.log`.

**"Prod cond2" defined once, used throughout:** a production
halving run (not toy/calibration, not diagnostic-pricing) with
`RESULT … cond2=1 tag=q_computed … stable=1 calib=1` + `EXIT:0`,
**and** Q-verifier `ok=1` on the production export. A diag
`cond2=1 EXIT:0` is pricing data, never a prod row. Vacuous
`im_eq_pi2Gamma` counts as cond2 settled with no halving owed.

## 0. Headline

**Nine curves still lack prod cond2: t9, t10, t11, t12, t14, t15,
t16, t17, t18 — all GRH-conditional, none with a Selmer JSON yet**
(t10's exporter `.gp` was generated at last check;
`drafts/t10_selmer_fast_v3.json` and any t10 halving log were
absent — recheck before quoting, this is the fastest-moving cell).
Curves without JSON owe full sequence; t11/t12 owe diag→prod→Q-verifier only, one heavy
CAS slot at a time:

```
v3 full-basis Selmer export (cap 1800s) → verifier PASS
  → toy/calibration + diagnostic halving (no-PASS-claim, measures
    depth + hidden Lmax)
  → prod halving at Np = ceil10(T + Lmax + 15), T = 4t+8,
    Np/Np+10 stability → Q-verifier ok=1 same slot
```

Halving before the JSON it must echo verbatim is forbidden;
test elements are never re-selected. **t10 done; next t11** (in diag lane), then t12 (JSON ready), t9 cond1-gated (§3). Order (§2): **t11 → t12 → t9 (gate) → t14 → t15\* → t16\* → t17\* → t18** (\* = non-CAS gate first; defer behind the
next unstarred curve if unmet, never block the queue). This
deliberately re-orders the s-first tail of
`cond2_rollout_t4t5.md` §3 / `branchA_cond2_queue.md` §1 — see §2.1
for why s is the wrong pricing axis now that depth/degree data
exist. If main prefers the old information-first order, the only
cells that move are t12/t14/t16; t11/t12-first and t18-last common to both.

## 1. Already settled — do not re-staff, do not re-quote as open

| curve | cond2 state | labels that travel with every quote |
|---|---|---|
| C7 (=t7) | vacuous `im_eq_pi2Gamma`, s=1; halving validation only | unconditional, bnfcertify=1, isoUsed=0, GRH=0 |
| t4 | vacuous, verified on v3 full-basis export, s=1 | unconditional (v3 certify=1); paperwork only |
| t5 | **prod** `cond2=1 depth=4 \|Y\|=4 N=900/910 stable mod4 EXIT:0`, verifier ok=1 | driver prints `GRH=unknown` verbatim; curve unconditional (v3 certify=1, isoUsed=0); second kernel vector UNIDENTIFIED |
| t6 | **prod** `cond2=1 depth=4 \|Y\|=4 N=610/620 stable mod4 EXIT:0`, verifier ok=1 | `GRH=unknown` verbatim; unconditional (bnfcertify=1, isoUsed=0, depUsed=1) |
| t8 | **prod** `cond2=1 depth=4 \|Y\|=4 N=1280/1290 stable mod4 EXIT:0`, verifier ok=1 | `GRH=unknown` verbatim; unconditional (bnfcertify=1, isoUsed=0) |
| C13 (=t13) | **prod** (v4) `cond2=1 depth=1 \|Y\|=4 N=170/180 stable mod8 calib=1 EXIT:0`, verifier ok=1 | **GRH=1**, isoUsed=0, **[269] audit owed**, δ_unit=0 / δ_class unbounded, slack 8. v6 rerun is a priced contingency (`c13_prod_pricing_v6.md`), not owed |
| C19 (=t19) | **prod** `cond2=1 depth=1 \|Y\|=4 N=200/210 stable mod8 calib=1 EXIT:0`, verifier ok=1 (diag N=500 was pricing only) | **GRH=1**, **isoUsed=1**, kerDim=6 / **kerDimUpper=7**, thr 16; never bare "kerDim=6" at isoUsed=0 strength |
| t10 | **prod** `cond2=1 depth=4 \|Y\|=4 N=1340/1350 stable=1 constancy=mod4 calib=1 EXIT:0` (`drafts/halving_t10_prod_v6_n1340_20261220.log`), Q-verifier ok=1 (`drafts/stoll_q_t10_verify.log`), export PASS (`drafts/t10_v3_verify.log`) | **GRH=1**, isoUsed=0, s=2, slack 5; first GRH Branch A prod; depth 4 confirms shape at e=19 |
| t20/t21 | no cond2 owed (height + finite route) | — |
| t22 | eliminated, no cond2 owed | — |

Cond2 PASS alone closes no curve anywhere above: theory
identification (B1/B2/C1/C2), Coleman true-Ann assembly, GRH
removal where labelled, and Lean instantiation remain separate.

## 2. Remaining eight — pricing table and order

t14–t18: 2026-12-19 RESULTs (exact logs header) cond1=1, s inferred
pending JSON. t11 JSON-confirmed: `drafts/pari_20261220_t11_selmer_v3.log`
kerDim=4 sigma_rank=23/23 cond1=1 certifyMode=0/result=0 isoUsed=0 EXIT:0,
`drafts/t11_v3_verify.log` PASS. t12: `drafts/pari_20261220_t12_selmer_v3.log`
kerDim=7 sigma_rank=25/25 cond1=1 certifyMode=0/result=0 isoUsed=0 EXIT:0,
`drafts/t12_v3_verify.log` PASS. t9 v3 cond1=0 breaks pattern. No row is vacuous (s ≥ 2 everywhere). Threshold
`thr = t−3`, slack `= thr − kerDim` (kerDimUpper where iso rows
exist). Degree `e = 2t−1` is the GP batch degree; `T = 2e+10 =
4t+8` is the trust floor in the prod formula. `amb` is the pinned
export ambient where the export sheets fix it.

| order | curve | s (upper) | excl. 2^s−2 | e / T | amb | slack | GRH / flags |
|---|---|---|---|---|---|---|---|
| 3 | **t9** | 4 | 14 | 17 / 44 | 32 | 2 | **GRH**, clgp order 2, isoUsed=0; JSON exists, v3 cond1=0 (`drafts/pari_20261220_t9_selmer_v3.log`) — resolve before halving; no halving log |
| 1 | t11 | 4 | 14 | 21 / 52 | 26 | 4 | **GRH**, isoUsed=0 clean; JSON+verifier PASS, toy/calib EXIT:0; diag N=2100 EXIT:4 (`drafts/halving_t11_diag_v6_n2100_20261220.log`), diag N=4200 in flight no EXIT (`drafts/halving_t11_diag_v6_n4200_20261220.log`) — no prod claim |
| 2 | t12 | 7 | 126 | 23 / 56 | 39 | 2 | **GRH**, isoUsed=0 clean; JSON+verifier PASS (`drafts/t12_selmer_fast_v3.json`, `drafts/t12_v3_verify.log`); no halving log — diag after t11 lane |
| 4 | t14 | 6 | 62 | 27 / 64 | 47 | 5 | **GRH** (clgp trivial is GRH); isoUsed=0, clean |
| 5 | t15\* | 5 | 30 | 29 / 68 | — | 7 | **GRH**; isoUsed=0; \***norm-test audit owed** (wrong least-nonsquare entries, span full) before halving trusts im σ |
| 6 | t16\* | 3 (**5**) | 6 | 31 / 72 | 56 | 10 (8) | **GRH**; \***isoUsed=2** — quote kerDimUpper=5, never bare s; iso rows replaced/justified before halving is trusted |
| 7 | t17\* | 5 (**7**) | 30 | 33 / 76 | 31 | 9 (7) | **GRH**; \***isoUsed=2** — kerDimUpper=7; same iso gate; largest disc of the clean-amb rows |
| 8 | t18 | 11 | 2046 | 35 / 80 | — | 4 | **GRH**; isoUsed=0; norm-test flag (t15/t18 hand-copied sets) to audit at export; last on every axis |

GRH discipline, all eight, no exceptions: the export prints
`certifyMode=0 certifyResult=0 certFlag=GRH-CONDITIONAL` (no
`GRH=1` token exists in the v2/v3 RESULT shape — do not expect
one, and do not read its absence as an upgrade); verifier PASS
and halving PASS never upgrade the label; "GRH-conditional" goes
in the same sentence as every claim for these curves, with
isoUsed/kerDimUpper (t16/t17), clgp order 2 (t9), and norm-audit
status (t15/t18) attached. GRH removal is the δ≤slack route, not
bigger certify caps — longer certify runs are a Jason
machine-commitment decision, never a silent cap extension.
Slack is quoted for that route only; slack absorption never by
itself closes σ/cond2.

### 2.1 Why this order (repricing, supersedes s-first tail)

- **Exclusion count is not a cost.** Once Y and `sigmaMatrix`
  share coordinates, excluding `2^s−2` elements is trivial F₂
  bookkeeping. The old order priced t16 (s=3) ahead of t12/t14
  and t12 (s=7) near-last on that axis; that was a pre-data
  heuristic.
- **Measured cost axes are degree, depth, and loss.** Branch A
  prod rows are all depth 4 (t5 N=900/Lmax 854, t6 N=610/567,
  t8 N=1280/1225 — note non-monotone in t: loss is per-curve
  conditioning, genus interpolation is void, t5 falsified it).
  Branch B depth-1 rows are not transferable prices (C19 deg-37
  prod still took 700.3s elapsed at N=200). GP batch degree
  `e=2t−1` and export ambient/disc grow with t, so — gates
  aside — cheapest-first is roughly t-ascending. Hence t12
  (e=23, clean) before t14–t17 despite s=7, and t16 (e=31,
  amb=56, iso gate) down at 7 despite s=3.
- **No honest diag/prod N exists before that curve's diag.**
  Staff each halving as diag → prod-at-measured-N (formula in
  §0, hidden loss extracted per `t5_diag_reprice.md` §4: max of
  NODE max, embedded deg_w=g loss, `N − abs_prec`; never a
  rejected-candidate loss) → N+10 stability. One escalation rung
  max, then stop and reprice; EXIT:4 is guard-success/diagnosis,
  never a cond2 failure, and never answered by widening
  tolerance or an automatic +60 ladder.
- **Caps are ceilings, not predictions.** Export cap 1800s/curve
  (landed stages were minutes-scale; expiry = record + diagnose).
  Halving caps pre-registered per curve in its brief by main —
  expect at least t8 scale for t ≥ 9, and note C19's deg-37
  depth-1 prod needed a 3600s cap / 700s elapsed, so Branch A
  depth-4 caps at e ≥ 27 deserve explicit main-agent pricing
  rather than inheriting the queue's 1200/1800s defaults
  unexamined. Anything beyond a pre-registered cap is a Jason
  decision.
- **Disk/reps:** Branch A mod-4 constancy is measured at
  t5/t6/t8 (8-rep set); reuse until a curve splits, then
  partition-union/stop per queue — never Branch B mod-8 reps.
  Each curve's brief pins its disk explicitly; do not inherit
  another branch's disk by analogy.
- **Starred gates are trust gates, not slot blockers.** Iso rows
  can shrink the exported kernel below true Selmer — the
  direction that voids cond2 — so t16/t17 halving *results* are
  not trusted until rows are replaced or B2a-justified, even
  though kerDimUpper is far under threshold. Same shape for the
  t15 norm-test audit. If a gate is unmet when its turn comes,
  defer that curve behind the next unstarred one; do the gate
  work in parallel swarm scope, not in the CAS lane.

## 3. Next after t10: t11 in flight, t12 queued, t9 gated

t10 prod depth=4 N=1340/1350 GRH=1 (§1), no repricing trigger.
**t11 live lane:** export PASS, toy/calib EXIT:0, diag N=2100
EXIT:4 (precision exhaustion = diagnosis, not cond2 failure),
diag N=4200 in flight no EXIT at check — quote nothing until log
closes; prod N from measured Lmax (§0), one heavy CAS at a time.
**t12 next:** JSON+verifier PASS, no halving; toy/calib+diag when
t11 clears. **t9 behind t12:** JSON landed but cond1=0 voids
cheapest-degree claim until resolved; never halve on cond1=0.
Prod-only claim wording, GRH attached, diag numbers excluded.

## 4. What would change this sheet

- t11 diag N=4200 EXIT + prod (EXIT:4 again = reprice, never widen tolerance).
- t12 diag/prod; t9 cond1=0 resolution.
- Iso-row replacement (t16/t17) or norm-test audit (t15/t18)
  landing — unstars those rows; order among unstarred rows is
  then pure degree order.
- Any δ/GRH-removal result at t9–t18 — changes labels, not
  cond2 staffing order; cond2 rows stay quotable only with the
  labels current at quote time.

## Friction footer

- Slowed by: cond2 state is spread over four generations of
  sheets (vacuity screen → rollout/queue → t4t5 rollout → lane
  order) whose orders disagree in the tail, plus prod/diag logs
  with near-identical RESULT lines; the only reliable state
  source was grepping RESULT/EXIT/verifier tails and checking
  which JSONs exist on disk. t10's `.gp`-exists/JSON-absent
  state changed during drafting.
- Guessed: that degree/depth/loss pricing (t-ascending tail)
  beats the inherited s-first order — depth at t ≥ 9 is
  unmeasured and loss was non-monotone at t5/t6/t8, so t12
  before t14/t16 is an expected-cost judgement, not a measured
  price; t9-cheapest assumes its clgp-2 export shape either
  generates cleanly or hand-ports within swarm scope.
- Rule that would help: one live cond2 ledger (curve ×
  JSON/verifier/diag/prod/Q-verifier, RESULT line + sha + labels
  per cell) updated in the turn each slot lands, and every
  pricing sheet states which axis it prices (s, degree, depth,
  amb) — s-first and degree-first orders coexisting unlabelled
  is what made this reconciliation necessary.
- swarm25: glob citations hid exact quoted log and let t10 stale
  state persist post-prod; scrubbed to exact filenames. Rule:
  cite exact log + EXIT line, never a glob, in state sheets.
