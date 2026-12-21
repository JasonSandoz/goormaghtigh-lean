# t11 v7 diag decision — recommend YES: lift stop for exactly one diag (swarm34 9/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. This sheet
recommends; it does not itself lift the stop or authorise a run —
main/Jason do that, explicitly, for this one diag only.

## Recommendation

**YES — lift the t11 stop-and-report for exactly one v7 diagnostic
tree, in the exact sequence in §3, and for nothing else.** The
conditions that made the stop rational have now been discharged by
evidence (§1): the v7 driver passes its self-test on the fixed sha,
and — the gate that actually mattered — it reproduces both completed
unconditional curves t6 and t8 at their production N, with Y, depth
and cond2 identical to the v6 exports, cert acceptance at every
halve node, and no Cantor double anywhere in acceptance. That is
gates 1–3 of `drafts/t11_v7_diag_pricing.md` §3 / STATUS spec-§7 in
substance. What remains is precisely the measurement the stop was
protecting: t11's rep32/deeper half losses and `L_cert`, which no
amount of further t6/t8 regression can supply, and which price the
whole downstream cond2 queue (`drafts/cond2_queue_after_t18.md`
Gate T11). Refusing the diag now no longer buys safety; it only
keeps the tail unpriced.

The lift is narrow by construction: one diag at the already-priced
N=4200, diag-labelled forever, **no PASS/cond2 claim, no prod
auto-queue, no second rung on failure, no N increase in-slot**.
t11 prod, if ever, is priced afterwards from the fresh loss table
by a new sheet and a new main/Jason decision.

Labels travelling with every t11 number: **GRH-conditional** (t11
certify EXIT:124 @900s on record; v3 cond1=1 at s=kerDim=4,
kerSigmaDim=0, rankSigma=4, sigmaD0≠0, isoUsed=0), Stage-1/halving
diag, not true-Ann; T=52, e=21, g=10, reps 4,8,12,16,20,24,28,32.
No RESULT/export/cond2 claim exists for t11 today.

## 1. Evidence: t6/t8 v7 pass (what changed since the stop)

Driver: `drafts/stoll_halving_v7.py`, current sha256
`5aacec3dc7600403d1a9bea6e8dc61b61d883af1568629fea246033e3f21a7f9`
(supersedes the `93922266…a74816` sha quoted in STATUS/pricing
sheet; the fix repaired the `(half, HalfCert)` interface bug that
caused the first t6 prod EXIT:4). Every run below is on this sha —
both regression exports carry it as `header.code_hash`.

1. **Self-test on fixed sha:** `drafts/halving_v7_selftest_fix_20261220.log`
   — `RESULT self_test stoll_halving_v7 groups=17 pass=17
   halve=stoll-5.1-c4-cert-v7`, EXIT:0, including
   `halve-cert-verify-no-cantor-double`. (Gate 1.)
2. **Toy/calib:** t6 toy N=100 `pass=1` EXIT:0 and t6 calib N=100
   `calib=1` EXIT:0 (`drafts/halving_t6_toy_v7_20261220.log`,
   `drafts/halving_t6_calib_v7_20261220.log`). (Gate 2, toy/calib
   half; the tree-shape half is item 3.)
3. **t6 prod-N regression:** `drafts/halving_t6_prod_v7_n610_retry_20261220.log`
   — `RESULT stoll_q t=6 s=3 cond2=1 tag=q_computed depth=4 |Y|=4
   N=610/620 stable=1 constancy=mod4 calib=1 GRH=unknown isoUsed=0`,
   EXIT:0. Identical RESULT line to v6
   (`drafts/halving_t6_prod_v6_n610_20261220.log`); export
   `drafts/stoll_q_t6_v7_regression_export.json` has Y exactly equal
   to the v6 export `drafts/stoll_q_t6_export.json`, depth 4=4,
   cond2 true=true, acceptance overall true. 30
   `method=stoll51-cert-v1` verify nodes; no disagreement/fail lines.
4. **t8 prod-N regression:** `drafts/halving_t8_prod_v7_n1280_20261220.log`
   — `RESULT stoll_q t=8 s=3 cond2=1 tag=q_computed depth=4 |Y|=4
   N=1280/1290 stable=1 constancy=mod4 calib=1 GRH=unknown isoUsed=0`,
   EXIT:0. Identical RESULT line to v6
   (`drafts/halving_t8_prod_v6_n1280_20261220.log`); export
   `drafts/stoll_q_t8_v7_regression_export.json` has Y exactly equal
   to `drafts/stoll_q_t8_export.json`, depth 4=4, cond2 true=true,
   acceptance overall true. 30 cert-verify nodes; no
   disagreement/fail lines. (Items 3–4 = gates 2–3: cert acceptance
   held at every node where v6 double acceptance held, on two
   independent unconditional curves, not one.)
5. **Why this is the right evidence for t11 specifically:** the v6
   t11 failures (EXIT:4 at N=2100 and at the one authorised
   escalation N=4200, hidden losses ≥2073/≥4194 saturated) were
   precision exhaustion inside the Cantor-double amplifier —
   pairing vector 0 at the failing coset, never a cond2 failure.
   v7 deletes exactly that amplifier from acceptance and pricing
   (Prop. 5.1 certificate (u,v,w,r,s) + quotient/Bézout witnesses,
   residuals certified zero mod 2^T at abs_prec ≥ T,
   `doubling_verified=false`). t6/t8 show the replacement mechanism
   is not merely self-consistent: it reproduces known-correct trees
   bit-for-bit in Y. The residual unknown is purely quantitative —
   how large t11's non-double losses (`L_half, L_Q+D0, L_pairing,
   L_cert`) actually are — and a diag is the instrument that
   measures exactly that. Pricing inputs on record
   (`drafts/t11_v7_diag_pricing.md` §1): max measured v7-relevant
   loss 1465 (rep32 d1 input), max completed half 1374 (rep16 d1),
   half−input increments +94/+98 (v₂=3) → +377 (v₂=4) → unmeasured
   (v₂=5, rep32, censored by the v6 double).

Note on timing: at writing, a t10 v7 prod-N regression
(`drafts/halving_t10_prod_v7_n1340_20261220.log`, N=1340, cap 1800)
is in flight with no RESULT/EXIT yet. It is not a precondition for
this recommendation — t6/t8 already discharge the gates — but the
one-heavy-CAS rule means the §3 sequence must not start until that
slot is free (step 0). If t10 were to fail with a cert-vs-v6
disagreement, that would be fail-closed for v7 generally and this
recommendation should be re-read before launch; a mere t10
precision EXIT:4 would not by itself veto t11, whose N is priced
from its own loss table.

## 2. Risks (priced, not waved away)

- **It can still EXIT:4.** N=4200 is an overshoot measurement price
  (budget 4148, i.e. 2683 bits above the max measured relevant loss
  1465), not a bound. The rep32 d1 half (~2935 by ×3.9 increment
  extrapolation) is a guess; the increment could jump again, as the
  double did. `L_cert` has never been logged on any curve — t6/t8
  logs carry cert-verify nodes but no per-stage `L_cert` summary —
  so cert-witness loss at t11 scale is genuinely unknown, and depth
  past 1 at rep32 has never been observed (depth-4 is analogy from
  t6/t8). Mitigation is procedural, §3–§4: saturated-loss
  extraction, stop-and-report, no ladder. A third EXIT:4 under v7
  is still information (half-stage vs cert-stage saturation
  reprices different terms), bought at one capped slot.
- **Machine commitment.** Outer cap 1800s, `--gp-timeout 600`, one
  heavy CAS slot; v6 partial trees took ~76s (N=2100) / ~205s
  (N=4200), but a v7 tree that now runs past depth1 at rep32 has no
  measured wall-clock. Cap expiry = record + diagnose, never
  silently extend. Memory gate as in the t8/t10 START headers
  (reqFree=300Mi, memGate=PASS) before launch.
- **Misquotation risk is the largest non-technical risk.** A diag
  EXIT:0 at N=4200 will look like a cond2 landing. It is not: diag
  label, GRH-conditional, Stage-1 not true-Ann, prod unauthorised
  and unpriced until gate-4 repricing
  `N_prod ≥ ceil10(T + max(L_half, L_Q+D0, L_pairing, L_cert) +
  guard)`. Every quote carries those labels in the same sentence.
- **Cert witnesses are not exported.** Per the v7 export header,
  full cert witnesses are checked in-driver; independent residual
  recomputation is future work. So even a clean diag inherits
  driver-trust for halve acceptance — acceptable for a pricing
  diag (and already the status of the t6/t8 regressions), but it
  must not be silently upgraded to verifier-grade evidence for a
  later prod claim.
- **GRH does not move.** Whatever the diag returns, t11 remains
  GRH-conditional; GRH removal is a separate route (δ≤slack, not
  certify) and gains nothing from this run beyond loss data.
- **Sha drift voids the evidence.** If `stoll_halving_v7.py`
  changes after this sheet, items 1–4 no longer describe the driver
  being launched: toy/calib rerun mandatory, and main re-confirms
  the lift against the new sha. The START header must record the
  sha actually run.

## 3. Exact sequence (main-scheduled; one heavy CAS at a time)

Precondition: main/Jason explicitly lift the t11 stop for this one
diag, on the record. Nothing below runs on this sheet's authority.

0. **Slot + sha check.** Confirm no heavy CAS is running (in
   particular the t10 v7 regression has EXITed and been recorded).
   `sha256sum drafts/stoll_halving_v7.py` must read
   `5aacec3d…a7f9f9` (full hash in §1); Selmer input
   `drafts/t11_selmer_fast_v3.json` sha256 `dc21cc7a…bc28`
   rechecked. Any mismatch = stop, re-confirm lift. Confirm CLI
   parity (`--toy-batch`, `--calibration-only`, `--N`, `--guard 10`,
   `--depth-cap 40`, `--gp-helper`, `--gp-timeout`) against the
   driver as-is; do not invent flags. gp is
   `/home/hatch/miniforge3/envs/sage/bin/gp` (full path in every
   START header; `gp` is not on PATH).
1. **Toy, N=150.** Log `drafts/halving_t11_toy_v7_20261220.log`,
   outer cap 600s, `--gp-timeout 300`, START header with driver
   sha, GRH-conditional, no-PASS-claim, pid/heartbeat, trap-written
   EXIT in-log. Preflight must read `t=11 s=4 kerDim=4
   kerSigmaDim=0 rankSigma=4 sigmaD0_nonzero=1 cond2_tag=q_computed
   floor=52`, `trust_floor T=52`, loss_budget 98. Expected RESULT
   shape: `stoll_q_toy t=11 s=4 … newton_e=21 … pass=1`. Anything
   else (including EXIT≠0) = stop; audit/regression evidence does
   not override a failed rerun.
2. **Calibration, N=150** — only if step 1 EXIT:0. Log
   `drafts/halving_t11_calib_v7_20261220.log`, outer cap 600s,
   `--gp-timeout 300`, same header/preflight discipline. Expected:
   `stoll_q_calibration t=11 s=4 y0=4 calib=1 N=150 newton_e=21`.
   EXIT≠0 = stop.
3. **One diagnostic tree, N=4200** (stability pair 4200/4210, guard
   10, depth-cap 40) — only if step 2 EXIT:0. Log
   `drafts/halving_t11_diag_v7_n4200_20261220.log`, outer cap
   1800s, `--gp-timeout 600`, memory gate PASS in START header,
   loss_budget 4148 in preflight. This is the entire lift: one
   tree, this N, these caps. No retry, no +60 bump, no N change
   in-slot for any outcome.
4. **Record same turn (main):** RESULT/EXIT verbatim, driver +
   Selmer shas, and per-stage loss maxima (`L_half, L_Q+D0,
   L_pairing, L_cert` separately, per rep/depth where the log
   allows; double columns absent/void) into STATUS/status sheet,
   diag + GRH-conditional labels attached. Update the cond2 queue
   Gate-T11 line to match the outcome. Nothing committed/pushed
   without Jason approval (standing rule).

## 4. Outcomes — pre-registered

- **EXIT:0 with RESULT** (`stable=1 constancy=mod4 calib=1 GRH=1
  isoUsed=0`, depth/|Y| as measured, N=4200/4210): pricing data
  only. Then, and only then, prod is *priced* (gate-4 formula in
  §2) on a new sheet for a new main/Jason decision — never
  auto-queued, and the diag itself is never quoted as prod or as a
  cond2 row. Downstream queue rows reprice from this loss table.
- **EXIT:4 saturated:** extract hidden loss by the saturated rule
  (max of N−abs_prec over deg_w=g diagnostics), record failing
  rep/depth/path/stage — half-stage vs cert-stage matters, they
  reprice different terms — then stop and report. The stop
  reinstates automatically; any further rung is a fresh Jason
  machine-commitment decision (saturated rule: next
  N ≥ ceil10(3/2·N_failed) or worst reps alone), not a ladder step.
- **Constancy split / stable=0 / missing RESULT / EXIT:124 /
  cert-vs-v6 disagreement at a previously-doubled node:** record +
  diagnose; disagreement is fail-closed for v7 generally, not just
  t11, and goes back to audit before any further v7 launch
  anywhere in the queue.
- **Toy/calib failure at step 1–2:** stop before the tree; the lift
  is spent, not banked — relaunch needs re-confirmation once the
  cause is understood.

## Friction

- Friction: STATUS and the pricing sheet still quote the pre-fix
  driver sha (`93922266…a74816`) and "no v7 log / prod EXIT:4"
  state, while the fixed-sha t6/t8 regressions have already landed;
  a reader of STATUS alone would judge the gates unmet. Rule
  candidate: any driver-sha change or gate-discharging log gets a
  same-turn STATUS fold, or decision sheets must carry a
  "supersedes STATUS lines X–Y" pointer (this sheet does so
  implicitly in §1 — make it explicit next time).
- Friction: `L_cert` is still not summarised per stage in the
  t6/t8 logs, so the one quantity the t11 diag most needs priced
  in advance remains unmeasured even after two full v7 trees.
  Rule candidate: v7 log START/RESULT discipline should require a
  per-stage loss-maxima line (half/Q+D0/pairing/cert) so diag
  pricing stops being overshoot-by-analogy; until then §3 step 4
  extraction is manual.
- Friction: this recommendation had to be written while the t10
  regression was mid-flight with no EXIT, forcing a conditional
  clause (§1 note) instead of a clean gate table. Rule candidate:
  decision briefs should state whether in-flight neighbouring runs
  are preconditions or merely slot constraints, so the author does
  not have to guess which.
