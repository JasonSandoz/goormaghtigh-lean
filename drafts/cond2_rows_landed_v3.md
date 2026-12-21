# cond2 rows landed v3 — t6–t12, t14, C7, C13, C19 (swarm42 7/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS run
by author; nothing committed/pushed/submitted. Supersedes
`cond2_rows_landed_v2.md` (swarm41). Material deltas vs v2:
(1) t12 prod claim wording is now **ALLOWED (amended gate)** —
reconciliation landed, exact-loss gate superseded (§2);
(2) new **t14 diag retry1** row landed + Q-verifier ok=1, prod
**pending retry1** (§3). Every cell below was re-traced this turn
to a `RESULT stoll_q` / `RESULT stoll_q_verifier` line (plus
`EXIT:`/`VERIFY_EXIT:`/`LOSSCHECK`/`NOTE main` tails where quoted)
in the named log; absence cells to a grep over `drafts/*.log`
returning no such RESULT. Not copied from v2 headlines.
"Landed" = a `cond2=1` RESULT line exists at that stage; diag is
never relabelled prod, and a cond2 PASS alone closes no curve
(theory-bridge fields, Coleman true-Ann assembly, GRH removal,
Lean instantiation remain per curve).

## 1. Table

| curve | s | diag row | prod row | Q-verifier (on q-export) | GRH / labels |
|---|---|---|---|---|---|
| t6 | 3 | ✅ `halving_t6_diag_v6_n600_20261220.log`: cond2=1, depth4, \|Y\|=4, N=600/610 stable, mod4, calib=1, EXIT:0 | ✅ `halving_t6_prod_v7_n610_retry_20261220.log`: cond2=1, depth4, \|Y\|=4, N=610/620 stable, mod4, calib=1, EXIT:0 | ✅ ok=1 `stoll_q_t6_v7_verify2.log` (rankSigma=3, excluded=0, consistent=1, VERIFY_EXIT:0; earlier ok=0 was stale doubling rule) | **Unconditional** (bnfcertify=1, isoUsed=0); log field `GRH=unknown` is driver ignorance, not conditionality — do not quote it as GRH-conditional |
| t7 (=C7, Branch B) | 1 | — (no diag; see C7 row) | — | — | See C7 |
| t8 | 3 | ✅ `halving_t8_diag_v6_n1400_20261220.log`: cond2=1, depth4, \|Y\|=4, N=1400/1410 stable, mod4, calib=1, EXIT:0 | ✅ `halving_t8_prod_v7_n1280_20261220.log`: cond2=1, depth4, \|Y\|=4, N=1280/1290 stable, mod4, calib=1, EXIT:0 | ✅ ok=1 `stoll_q_t8_v7_verify2.log` (rankSigma=3, excluded=0, consistent=1, VERIFY_EXIT:0) | **Unconditional** (bnfcertify=1, isoUsed=0); `GRH=unknown` in log, same caveat as t6 |
| t9 | 4 | ❌ none — no `RESULT stoll_q t=9` in any `drafts/*.log` (grep this turn) | ❌ none | ❌ none (no q-export) | GRH-conditional Selmer; cond1=0 route, separate from this queue (`cond2_remaining_queue.md` §0); diag priced only (`t9_halving_diag_pricing.md`) |
| t10 | 2 | ✅ `halving_t10_diag_v6_n2000_20261220.log`: cond2=1, depth4, \|Y\|=4, N=2000/2010 stable, mod4, calib=1, EXIT:0 | ✅ `halving_t10_prod_v7_n1340_20261220.log`: cond2=1, depth4, \|Y\|=4, N=1340/1350 stable, mod4, calib=1, EXIT:0 | ✅ ok=1 `stoll_q_t10_v7_verify2.log` (rankSigma=2, excluded=0, consistent=1, VERIFY_EXIT:0) | **GRH-conditional** (`GRH=1`, isoUsed=0) |
| t11 | 4 | ✅ `halving_t11_diag_v7_n4200_20261220.log`: cond2=1, depth4, \|Y\|=4, N=4200/4210 stable, mod4, calib=1, EXIT:0 | ❌ owed — priced Np=4030/4040 (`t11_prod_price.md` §2), not yet run; the only `RESULT stoll_q t=11` in any log is the diag one (grep this turn); diag ≠ prod | ✅ ok=1 on diag export `stoll_q_t11_diag_v7_verify2.log` (rankSigma=4, excluded=0, consistent=1, VERIFY_EXIT:0; earlier ok=0 stale doubling rule) | **GRH-conditional** (`GRH=1`, isoUsed=0) |
| t12 | 7 | ✅ `halving_t12_diag_v7_n5700_retry3_20261220.log`: cond2=1, depth4, \|Y\|=4, N=5700/5710 stable, mod4, calib=1, EXIT:0 (retry3; retries 1–2 superseded) | ✅ **ALLOWED, amended gate** — `halving_t12_prod_v7_n1970_20261220.log`: cond2=1, depth4, \|Y\|=4, N=1970/1980 stable, mod4, calib=1, EXIT:0; `LOSSCHECK` Lmax=1889, cert_min=100, `REPRO … Y_equal=True`, acceptance overall True; tail `NOTE main 2026-12-20T13:08Z … prod claim ALLOWED … GATES result=cond2_1 loss_exact=0 loss_benign=1 verifier=ok1 claim=quotable_amended` (§2) | ✅ ok=1 on diag export `stoll_q_t12_diag_v7_n5700_retry3_verify.log` (rankSigma=7, excluded=0, consistent=1, VERIFY_EXIT:0); ✅ ok=1 on prod export `stoll_q_t12_prod_v7_verify_20261220.log` (rankSigma=7, excluded=0, consistent=1, VERIFY_EXIT:0) | **GRH-conditional** (`GRH=1`, isoUsed=0); Stage-1/halving, not true-Ann |
| t14 | 6 | ✅ **retry1** `halving_t14_diag_v7_n2800_retry1_20261220.log`: cond2=1, depth4, \|Y\|=4, N=2800/2810 stable, mod4, calib=1, EXIT:0; `LOSSCHECK per_depth={0:134, 1:1118, 2:1892, 3:2421, 4:2426} Lmax=2426 prod_Np=ceil10(64+Lmax+15)=2510` (§3) | ⏳ **pending retry1** — attempt1 `halving_t14_prod_v7_n2510_20261220.log` dead, no RESULT/EXIT (tail NOTE main 13:56Z); retry1 `halving_t14_prod_v7_n2510_retry1_20261220.log` has START 13:56:41Z N=2510 only, **no `RESULT stoll_q t=14` prod line and no EXIT** at this turn's grep (sole t=14 RESULT in any log is diag retry1); no prod claim (§3) | ✅ ok=1 on diag-retry1 export `stoll_q_t14_diag_v7_n2800_retry1_verify.log` (rankSigma=6, excluded=0, consistent=1, VERIFY_EXIT:0); prod verifier owed with prod | **GRH-conditional** (`GRH=1`, isoUsed=0, cond1=true per START lines); Stage-1-not-trueAnn; diag ≠ prod |
| C7 (t=7, Branch B) | 1 | n/a — cond2 **vacuous** (`im_eq_pi2Gamma`); halving run is validation-only | n/a (vacuity is the gate, not halving) | n/a for gate; validation run `stoll_q_c7_validation_20261219.log`: cond2=1, tag=`q_computed_validation`, depth1, \|Y\|=4, N=90/100 stable, mod8, calib=1, EXIT:0 | **Unconditional** (`GRH=0`, bnfcertify=1; RESULT field `isoUsed=unknown`); quote as `VALIDATION-ONLY-NOT-C7-GATE` for the q-run |
| C13 (t=13, Branch B) | 2 | — (went straight to prod-N) | ✅ `stoll_q_c13_20261219_n170.log`: cond2=1, tag=`q_computed`, depth1, \|Y\|=4, N=170/180 stable, mod8, calib=1, EXIT:0 | ❌ **not on record** — no `RESULT stoll_q_verifier t=13` in any `drafts/*.log` (grep this turn); exporter-asserted only; Selmer export verifier PASS does not cover the q-export (`branchB_cond2_summary.md` §5) | **GRH-conditional** (`GRH=1`, isoUsed=0), [269] audit owed |
| C19 (t=19, Branch B) | 6 | ✅ `halving_c19_diag_v6_n500_20261220.log`: cond2=1, depth1, \|Y\|=4, N=500/510 stable, mod8, calib=1, EXIT:0 | ✅ `halving_c19_prod_v6_n200_20261220.log`: cond2=1, depth1, \|Y\|=4, N=200/210 stable, mod8, calib=1, EXIT:0 | ✅ ok=1 `stoll_q_c19_verify.log` (rankSigma=6, excluded=0, consistent=1, VERIFY_EXIT:0) | **GRH-conditional** (`GRH=1`, **isoUsed=1** — kerDimUpper=7, never bare "kerDim=6" without it) |

All log paths above are under `drafts/`.

## 2. t12 prod: HELD (v2) → ALLOWED amended (v3)

v2 held the t12 prod claim because the exact-loss gate
(`t12_prod_queue_exact.md` §3.2: prod NODE per-depth loss maxima
identical to diag {0:116, 1:875, 2:1464, 3:1876, 4:1896},
Lmax=1896) was not met: prod measured
{0:115, 1:873, 2:1460, 3:1869, 4:1889}, Lmax=1889
(`LOSSCHECK` in `halving_t12_prod_v7_n1970_20261220.log`).

That hold is lifted. `drafts/t12_loss_shift_reconcile.md` §0
verdict: "prod claim ALLOWED; exact-loss gate superseded" — shift
benign (prod loss ≤ diag at every NODE line, sqrt-Newton
tracked-precision sawtooth, C19/t10 precedent), amended C19 §4
gate passes. Main recorded it in the prod log tail:
`NOTE main 2026-12-20T13:08Z reconciliation landed
drafts/t12_loss_shift_reconcile.md: verdict benign sqrt-Newton
tracked-precision sawtooth, prod claim ALLOWED with amended-gate
wording, exact-loss gate superseded, t14 hold LIFTED. GATES
result=cond2_1 loss_exact=0 loss_benign=1 verifier=ok1
claim=quotable_amended`.

Quotable wording (reconcile §0, verbatim substance): "t12 cond2
q_computed PASS (v7 prod), depth 4, |Y|=4, N=1970/1980 stable=1,
constancy=mod4, calib=1, EXIT:0, Q-verifier ok=1 —
GRH-conditional, Stage-1/halving not true-Ann, isoUsed=0, halve
acceptance driver-trust (cert witnesses unexported). Prod NODE
per-depth loss maxima {0:115, 1:873, 2:1460, 3:1869, 4:1889},
Lmax=1889, cert_min=100 (T=56); diag at N=5700/5710 measured
{0:116, 1:875, 2:1464, 3:1876, 4:1896}, Lmax=1896 — the −1…−7
benign-direction shift is the known sqrt-Newton tracked-precision
sawtooth (`drafts/t12_loss_shift_reconcile.md`), pairing
vectors/Y identical diag↔prod; exact-loss gate in
`t12_prod_queue_exact.md` §3.2 superseded accordingly."
Never bare "t12 cond2 PASS" without the GRH/loss/amended-gate
qualifiers, and never "t12/Branch A/H2 closed".

## 3. t14 diag retry1 landed; prod pending retry1 (new in v3)

Attempt history, all from log START/NOTE/EXIT lines:

- Diag attempt1 `halving_t14_diag_v7_n6680_20261220.log`:
  EXIT:124 (cap1800), no RESULT/export; tail NOTE main 13:40Z:
  first tree complete, max loss_from_N=2432 (censored), N=6680
  overshot; `GATES result=none exit=124 claim=none diag-not-prod`.
  A cap expiry, not a cond2 failure.
- Diag **retry1** `halving_t14_diag_v7_n2800_retry1_20261220.log`
  (START 13:40:37Z, repriced N=2800 from censored 2432):
  `RESULT stoll_q t=14 s=6 cond2=1 tag=q_computed depth=4 |Y|=4
  N=2800/2810 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0`,
  EXIT:0, `LOSSCHECK … Lmax=2426 prod_Np=ceil10(64+Lmax+15)=2510`.
  Q-verifier on the diag export ok=1 (table). Diag-not-prod: no
  PASS claim from this row alone.
- Prod attempt1 `halving_t14_prod_v7_n2510_20261220.log`
  (START 13:52:46Z): dead — tail `NOTE main 2026-12-20T13:56Z
  attempt1 DEAD no-EXIT … no RESULT/export … prod claim none`.
- Prod **retry1** `halving_t14_prod_v7_n2510_retry1_20261220.log`
  (START 13:56:41Z, same N=2510/caps, loss-gate
  `benign-tolerance-Lmax_prod<=Lmax_diag+15-minprec>=64-Yequal`
  pre-registered in START, i.e. amended gate, not exact-loss):
  at this turn's grep the log contains no `RESULT stoll_q t=14`
  and no `EXIT:` — **pending**, snapshot only; it may land after
  this sheet. Until its RESULT + LOSSCHECK/REPRO tail +
  Q-verifier ok=1 exist, t14 quotable wording is diag-retry1
  only: "t14 diag retry1 v7 N=2800/2810 RESULT cond2=1 EXIT:0,
  Q-verifier ok=1, Lmax=2426 — GRH-conditional, diag-not-prod,
  prod retry1 N=2510 pending, no prod claim."

## 4. Reading notes / traps

- **t7 is C7; C13=t13, C19=t19** (Branch-B disk mod8/depth1 vs
  Branch-A mod4/depth4). Do not extrapolate depth/N across branches.
- **Prod N < diag N** at t8/t10/t12/t14/C19 is expected (diag
  carries headroom; prod priced from measured Lmax: t12
  ceil10(56+1896+15)=1970, t14 ceil10(64+2426+15)=2510).
- **Loss gates are now amended, not exact**, at t12 (reconciled)
  and pre-registered so at t14 prod retry1 — do not resurrect the
  §3.2 exact-loss wording for either; quote prod's own Lmax.
- **Verifier ok=0 lines** for t6/t8/t10/t11 in older logs are the
  stale doubling rule, superseded by `verify2` ok=1. C13 remains
  the one landed prod row with **no** Q-verifier RESULT.
- **GRH column is per-curve Selmer conditionality**: unconditional
  = t6, t8, C7 only. t14 joins t9–t12/C13/C19 as GRH-conditional
  after any diag/prod PASS.
- Refusal/expiry/death logs (EXIT:4, EXIT:124 incl. t14 diag
  attempt1, dead-no-EXIT incl. t14 prod attempt1, t12 retries
  1–2) are not cond2 failures and are excluded as rows above.

## 5. Owed, in order

1. t14 prod retry1 completion (RESULT/EXIT/LOSSCHECK tail) +
   Q-verifier on prod export — main-held CAS slot; then v4 row.
2. C13 Q-verifier run on `drafts/stoll_q_c13_export.json` (light).
3. t11 prod N=4030/4040 (heavy CAS, serial, main-agent slot;
   pre-register amended loss gate per reconcile §0).
4. t9 cond2 via its cond1=0 route (separate pricing/queue).
5. GRH removal (t9–t12, t14, C13, C19), theory fields, Coleman
   true-Ann, Lean instantiation — unchanged by anything here.

## Friction footer

- Slowed by: decisive state still lives in `NOTE main` log tails
  (t12 allowed, t14 prod attempt1 dead) invisible to a RESULT/EXIT
  grep; and a pending prod retry1 log is indistinguishable from a
  dead one by content alone (START + early NODE lines, no
  heartbeat/EXIT) — this sheet can only say "pending at grep".
- Guessed: nothing — every cell traces to a RESULT/EXIT/LOSSCHECK/
  NOTE line re-grepped this turn, an absence grep over
  `drafts/*.log`, or a named doc (t12 allowed wording from
  `t12_loss_shift_reconcile.md` §0).
- Rule that would help: main appends the `GATES … claim=…` line
  (already done at t12/t14-diag-attempt1 — keep it mandatory on
  every prod/diag tail, incl. dead attempts), and a running CAS
  log gets a periodic heartbeat line so "pending" vs "dead" is
  decidable from the log; every RESULT carries `stage=diag|prod`
  with `GRH=0|1` resolved (never `unknown`).
