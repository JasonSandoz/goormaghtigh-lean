# cond2 remaining queue — t12–t18 diag/prod N estimates from t11 loss (swarm36 7/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. **Estimates and
queue only — this sheet authorises no run.** Main agent owns the
serial slot (one heavy CAS at a time); Jason owns any
machine-commitment decision where a price exceeds a prior ceiling.

**Headline: applying the already-pre-registered t12 formula
`ceil10(T + 1.3·(e/21)·L_t11)`, `L_t11=3958`, uniformly gives diag
N = 5700 (t12, already launched), 6680 (t14), 7180 (t15), 7670
(t16), 8170 (t17), 8660 (t18). Central prod forecasts (degree-
scaled loss, no 1.3 factor) are 4410 / 5170 / 5550 / 5930 / 6320 /
6700 respectively — forecasts only; each prod N is priced from
that curve's own diag Lmax, never from this table. t16/t17 remain
iso-gated (isoUsed=2) and star-defer behind t18 if undis-charged.**

## 0. Anchor and labels (measured, not extrapolated)

t11 v7 diag, `drafts/halving_t11_diag_v7_n4200_20261220.log`
(driver `drafts/stoll_halving_v7.py` sha256
`5aacec3dc7600403d1a9bea6e8dc61b61d883af1568629fea246033e3f21a7f9`):

```
RESULT stoll_q t=11 s=4 cond2=1 tag=q_computed depth=4 |Y|=4 N=4200/4210 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0
EXIT:0
```

Loss by depth 259 / 2153 / 3377 / 3919 / **3958**; by stage pairing
**3958** (binding, rep32 depth4), halve 3919, verify/`L_cert` 3919
(`drafts/t11_prod_price.md` §1, `drafts/t12_v7_diag_reprice_after_t11.md`
§1). Q-verifier now `ok=1` on the diag export
(`drafts/stoll_q_t11_diag_v7_verify2.log`, VERIFY_EXIT:0; the earlier
`drafts/stoll_q_t11_diag_v7_verify.log` ok=0 was the stale
doubling rule). t11 prod is priced Np=4030/4040
(`drafts/t11_prod_price.md` §2) and is **not** in this queue; diag
is never relabelled prod.

Every number below carries: **GRH-conditional** (certifyMode=0 /
certifyResult=0 on all six v3 exports), Stage-1/halving, not
true-Ann, cond1=1 quoted only with `s=sigmaCols=kerDim` and
`isoUsed` in the same sentence (§1). A diag/prod PASS upgrades
none of these labels; GRH removal and assembly wiring remain owed
per curve after any prod row lands.

t13 is absent because C13 (=t13) already has a prod row
(`drafts/cond2_rollout_remaining.md` §1); t9 (cond1=0) is a
separate route, not this queue.

## 1. Per-curve inputs

| curve | cond1 quote (same sentence) | e=2t−1 / T=4t+8 / thr / slack(honest) | excl 2^s−2 | toy+calib N | export verifier |
|---|---|---|---|---|---|
| t12 | cond1=1, s=kerDim=7, isoUsed=0, kerDimUpper=7 | 23 / 56 / 9 / 2 | 126 | 160 | PASS `drafts/t12_v3_verify.log` |
| t14 | cond1=1, s=kerDim=6, isoUsed=0, kerDimUpper=6 | 27 / 64 / 11 / 5 | 62 | 180 | PASS `drafts/t14_v3_verify.log` |
| t15 | cond1=1, s=kerDim=5, isoUsed=0, kerDimUpper=5 | 29 / 68 / 12 / 7 | 30 | 190 | PASS `drafts/t15_v3_verify.log` |
| t16 | cond1=1, s=kerDim=3, isoUsed=2, kerDimUpper=5 | 31 / 72 / 13 / 8 | 6 nominal | 200 | PASS `drafts/t16_v3_verify.log` |
| t17 | cond1=1, s=kerDim=5, isoUsed=2, kerDimUpper=7 | 33 / 76 / 14 / 7 | 30 nominal | 210 | PASS `drafts/t17_v3_verify.log` |
| t18 | cond1=1, s=kerDim=11, isoUsed=0, kerDimUpper=11 | 35 / 80 / 15 / 4 | 2046 | 220 | PASS `drafts/t18_v3_verify.log` |

cond1 sources: `drafts/pari_20261220_t12_selmer_v3.log`,
`drafts/pari_20261220_t14_selmer_v3.log`,
`drafts/pari_20261220_t15_selmer_v3.log`,
`drafts/pari_20261220_t16_selmer_v3.log`,
`drafts/pari_20261220_t17_selmer_v3_retry2.log`,
`drafts/pari_20261220_t18_selmer_v3.log` (tabulated in
`drafts/cond2_queue_after_t18.md` §0). Nominal exclusions at
t16/t17 use bare kerDim and are **not** runnable shapes until the
iso gate (§4) fixes the true kernel; honest slack uses
kerDimUpper. t15 additionally owes the norm-audit discharge
recorded in its START header (`drafts/cond2_queue_after_t18.md` §0);
until then "t15 norm-audit owed" travels with t15 quotes.

## 2. Scaling model (one formula, no per-curve fudge)

Diag price, exactly the t12 pre-registered formula generalised
(`drafts/t12_v7_diag_reprice_after_t11.md` §2; 1.3 absorbs the
conditioning step + shape risk, degree ratio e/21 carries size):

```
N_diag(t) = ceil10( T(t) + 1.3 · (e(t)/21) · 3958 ),  T=4t+8, e=2t−1
loss budget = N_diag − T
```

Central loss forecast and central prod forecast (1.3 removed —
the diag overshoot is measurement headroom, not expected loss):

```
L_hat(t)  = (e(t)/21) · 3958
Np_hat(t) = ceil10( T(t) + L_hat(t) + 15 )     [margin 15, t5/t8/C13 precedent]
```

Prod bracket: if realised loss lands anywhere in
`[L_hat, 1.3·L_hat]`, prod lands in `[Np_hat, ≈N_diag+20]`. The
binding prod rule is unchanged and non-negotiable:
`Np = ceil10(T + Lmax_diag + 15)` from that curve's own diag,
stability pair Np/Np+10, prod-vs-diag tolerance
`Lmax_prod ≤ Lmax_diag + 15`, `min_abs_prec ≥ T`,
nodes/depth/vec/stable matching diag. This table's Np_hat is for
lane budgeting (cap/memory pre-registration) only.

Caveats, stated once: (i) loss is per-curve and was non-monotone
at t5/t6/t8 (900/610/1280 prod N), so degree scaling is a prior,
not a bound — any diag can EXIT:4 saturated, which is diagnosis,
not cond2 failure; (ii) s/exclusions do not enter the formula
(t18 s=11/2046 exclusions is the shape risk the 1.3 must absorb
there; t12 s=7 is the first test of that); (iii) depth is assumed
4 as at every Branch A prod/diag so far — a deeper tree reprices
everything downstream before the next row runs.

**Sequential reprice rule (supersedes this table row by row):**
after each diag lands, the next row's diag N is recomputed as
`ceil10(T_next + 1.3·(e_next/e_prev)·Lmax_prev)` from the most
recent measured diag, and if that exceeds the table value the
larger number governs (never trim the 1.3 post hoc to fit a
ceiling — the t12 sheet §2 rejection stands). If a diag EXIT:4s
saturated, stop-and-report; next N ≥ ceil10(3/2·N_failed) or
worst reps alone, by fresh main/Jason decision; no downstream row
inherits a number from a censored loss.

## 3. Queue table

Serial order t12 → t14 → t15 → t16 → t17 → t18, star-defer rule
§4. Per curve: toy (cap 600s) → calib (cap 600s, toy EXIT:0 only)
→ ONE diag tree (cap 1800s, `--gp-timeout 600`, depth-cap 40 as
FAIL cap, pair N/N+10, guard 10; pricing data, no PASS claim) →
main reprices prod from own diag → prod pair (cap 1800s each) →
Q-verifier `ok=1` on prod export in the same slot. Prod cond2 =
`RESULT … cond2=1 tag=q_computed … stable=1 calib=1` + EXIT:0 +
Q-verifier ok=1, with GRH/s/isoUsed labels in the claim sentence.

| # | curve | N_diag (budget) | L_hat | Np_hat central [bracket top] | v6 ceiling ref | status / gate |
|---|---|---|---|---|---|---|
| 1 | t12 | **5700** (5644) | 4335 | 4410 [5710] | 5000 — exceeded, Jason decision was the t12 gate | **launched**: START 2026-12-20T11:59:48Z, `drafts/halving_t12_diag_v7_n5700_20261220.log`, no RESULT/EXIT at writing |
| 2 | t14 | **6680** (6616) | 5089 | 5170 [6700] | 8000 (`drafts/t14_halving_diag_pricing.md`) — inside | reprice from t12 diag first |
| 3 | t15 | **7180** (7112) | 5466 | 5550 [7190] | 9000 (`drafts/t15_halving_diag_pricing.md`) — inside | norm-audit discharge in START header |
| 4 | t16 | **7670** (7598) | 5843 | 5930 [7690] | 10000 (`drafts/t16_halving_diag_pricing.md`) — inside | **ISO gate §4** |
| 5 | t17 | **8170** (8094) | 6220 | 6320 [8180] | 11000 (`drafts/t17_halving_diag_pricing.md`) — inside | **ISO gate §4** |
| 6 | t18 | **8660** (8580) | 6597 | 6700 [8680] | none priced (`drafts/t18_halving_diag_pricing.md`) | cap pre-registered for e=35/s=11 before staffing; leapfrogs t16/t17 if iso undis-charged |

Arithmetic check (raw → ceil10): t12 5691.44→5700 (matches the
landed t12 price exactly, validating the generalisation);
t14 6679.51→6680; t15 7173.55→7180; t16 7667.59→7670;
t17 8161.63→8170; t18 8655.67→8660. Np_hat raw: 4406.0→4410;
5167.9→5170; 5548.8→5550; 5929.8→5930; 6310.7→6320; 6691.7→6700.

Lane ceiling: 600+600+1800+1800+1800 = 6600s per curve,
≤39600s for six, plus iso slots. Caps are ceilings, not
predictions (t11 diag ≈456s at N=4200/s=4; no wall-clock datum
exists at N≥5700 or s≥7). Expiry = record + diagnose, never
silently extend. Only t12 breached its v6 ceiling; t14–t17
estimates sit inside theirs, so no new ceiling decision is
implied by this table — but the sequential reprice rule can
push a later row over its ceiling, and that row then needs its
own Jason decision before launch, recorded in its START header.
t18 has no ceiling on record: main/Jason set one when
pre-registering its cap, with 8660 as the estimate to decide on.

## 4. Iso gates (t16/t17 only; t12/t14/t15/t18 isoUsed=0, no gate)

t16 and t17 each carry 2 iso-completion rows at v=2
(isoUsed=2, kerDimUpper=5/7 vs thresholds 13/14 — not
threshold-critical, but kernel-exactness-critical: a diag on the
with-iso kernel prices a kernel that may be smaller than true
Selmer, the direction that voids cond2). **No t16/t17
toy/calib/diag/prod until one of:**

- **Route A** (preferred, `drafts/iso_routeA_t16t17_plan.md`):
  exact square cert replaces both rows; candidate budgets
  t16 81+39 (≤120 tests), t17 27+36 (≤63 tests), one CAS slot
  per curve, toy-validate the exact test first, stop at span
  target, no Route-B chaining; then re-export, verifier
  replacement patch landed (else Route A rows fail verification
  by construction), cond1 re-earned on the re-export with
  isoUsed=0 and recomputed kerDim/kerDimUpper quoted — the §1
  s=3/s=5 shapes and §3 N estimates are then rechecked against
  the recomputed kernel before staffing (N formula itself is
  degree-driven and expected to stand; exclusions/reps may move).
  Partial discharge (1 row): isoUsed=1, quote
  kerDimUpper=kerDim+1, gate remains closed.
- **Route C**: B2a justification accepted by main in writing,
  recorded in the START header; quotes keep kerDimUpper=5/7
  forever, never bare kerDim.

**Star-defer:** if iso is undis-charged when t16's turn comes,
t18 (isoUsed=0, critical-path, no spectral height bound) leapfrogs
both stars and they rejoin behind it — never block the lane on a
star, and never staff Route A under time pressure to unblock it.
Route A slots themselves are CAS and serialise with the halving
lane (one heavy CAS at a time); cheapest scheduling is Route A
t16/t17 during t14/t15 prod-verifier/Lean gaps only if main
confirms no resource competition, else after t15 diag.

## 5. Launch checklist (every slot, no exceptions)

- START header: UTC, cap, `free -m` head, required free memory
  (300Mi per recent headers) checked before launch, pid +
  heartbeat ≥ every 60s, EXIT by trap; dead pid + no EXIT =
  dead, priced for rerun same turn; live pid + stale mtime =
  hung, reported not assumed progressing.
- gp is `/home/hatch/miniforge3/envs/sage/bin/gp`, never bare
  `gp`; `PATH=$HOME/miniforge3/envs/sage/bin:$PATH` pinned before
  any sage-env python; every wrapper binary `test -x`-checked
  before the queue entry is written (no `/usr/bin/time` here —
  python RSS wrapper, named in the command).
- Driver + Selmer JSON sha256 pinned in header and matching the
  gate-cleared sha; mismatch = stop. Any driver edit changes the
  hash and invalidates prior gate logs (self-test/toy/calib/tree
  smoke rerun at the new hash before a prod-N slot). Test
  elements echoed verbatim from the JSON, never re-selected.
- In-driver preflight asserts `s = sigmaCols = kerDim`,
  kerSigmaDim=0, sigmaD0≠0, isoUsed as in §1 (2 only under
  written Route-C acceptance), `trust_floor T` and `loss_budget`
  matching §3; mismatch = stop. Wrapper greps RESULT, not exit
  code; missing RESULT = failure regardless of EXIT:0.
- New dated log/export names, never overwrite; verifier log saved
  for every export. Diag landing records per-stage Lmax
  (halve/verify/pairing), depth, |Y|, shas into the status sheet
  same turn, and reprices the next row per §2 before it staffs.
- Labels in every START header and claim sentence:
  GRH-conditional, s/kerDim/isoUsed/kerDimUpper, diag-vs-prod,
  Stage-1 not true-Ann.

## 6. What this queue does not do

No t11 prod (priced 4030, separate decision), no t9, no Branch B,
no GRH removal, no Coleman/true-Ann assembly, no Lean, no
commit/push/submit. Supersedes the diag-N column of
`drafts/cond2_queue_after_t18.md` §2 (vetoed v6 ceilings retained
here as reference only); its gates, order, star-defer rule, and
checklist are carried forward, not redone.

## Friction footer
- Trouble: the t12 diag launched (START 11:59:48Z) while this
  sheet was being written, so row 1 flipped from "estimate" to
  "in flight, no RESULT" mid-draft; also three sheet generations
  (v6 ceilings, queue-after-t18, t12 reprice) each carry a
  different diag-N status for the same curves and had to be
  reconciled against RESULT lines, not headlines.
- Guess: that the 1.3 factor and degree ratio, pre-registered
  only for t11→t12, extrapolate unchanged to e=35/s=11 (t18);
  and that depth stays 4. Both are priors the sequential reprice
  rule is designed to replace with measurements row by row.
- One rule: every diag price sheet states its formula and anchor
  Lmax in the headline table (not only in prose), so the next
  sheet reprices by substitution instead of re-deriving the model
  from three predecessors.
