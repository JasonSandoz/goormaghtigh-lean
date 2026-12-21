# cond2 rows landed v5 — t6–t12, t14, C7, C13, C19 landed; t15 diag EXIT:4 NOT landed (swarm45 8/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS run
by author; nothing committed/pushed/submitted. Supersedes
`cond2_rows_landed_v4.md` (swarm43). Material delta vs v4:
**t15 diag attempted and NOT landed** — attempt1 dead (no
RESULT/EXIT), retry1 `EXIT:4` precision-exhaustion FAIL at
depth1, no `RESULT stoll_q t=15`, no q-export, no Q-verifier,
no prod (§3); t15 toy/calib PASSes are preflight only, not a
cond2 row. All landed rows unchanged from v4. Cells traced this
turn: t15 toy/calib/diag START/RESULT/FAIL/EXIT lines quoted in
§3, absence of any `RESULT stoll_q t=15` / verifier t=15 /
t15 q-export / t15 prod log re-grepped over `drafts/`; prod
RESULT lines for t6/t8/t10/t12/t14/C13/C19 and sole t11 diag
RESULT re-grepped matching v4; t9 RESULT and C13 Q-verifier
absence re-grepped, still no hits. Remaining diag/verifier
cells carried from v4 tracing. "Landed" = a `cond2=1` RESULT
line exists at that stage; diag is never relabelled prod, an
EXIT:4 FAIL is never relabelled a cond2 failure (or a PASS),
and a cond2 PASS alone closes no curve (theory-bridge fields,
Coleman true-Ann assembly, GRH removal, Lean instantiation
remain per curve).

## 1. Table

| curve | s | diag row | prod row | Q-verifier (on q-export) | GRH / labels |
|---|---|---|---|---|---|
| t6 | 3 | ✅ `halving_t6_diag_v6_n600_20261220.log`: cond2=1, depth4, \|Y\|=4, N=600/610 stable, mod4, calib=1, EXIT:0 | ✅ `halving_t6_prod_v7_n610_retry_20261220.log`: cond2=1, depth4, \|Y\|=4, N=610/620 stable, mod4, calib=1, EXIT:0 | ✅ ok=1 `stoll_q_t6_v7_verify2.log` (rankSigma=3, excluded=0, consistent=1, VERIFY_EXIT:0; earlier ok=0 was stale doubling rule) | **Unconditional** (bnfcertify=1, isoUsed=0); log field `GRH=unknown` is driver ignorance, not conditionality — do not quote it as GRH-conditional |
| t7 (=C7, Branch B) | 1 | — (no diag; see C7 row) | — | — | See C7 |
| t8 | 3 | ✅ `halving_t8_diag_v6_n1400_20261220.log`: cond2=1, depth4, \|Y\|=4, N=1400/1410 stable, mod4, calib=1, EXIT:0 | ✅ `halving_t8_prod_v7_n1280_20261220.log`: cond2=1, depth4, \|Y\|=4, N=1280/1290 stable, mod4, calib=1, EXIT:0 | ✅ ok=1 `stoll_q_t8_v7_verify2.log` (rankSigma=3, excluded=0, consistent=1, VERIFY_EXIT:0) | **Unconditional** (bnfcertify=1, isoUsed=0); `GRH=unknown` in log, same caveat as t6 |
| t9 | 4 | ❌ none — no `RESULT stoll_q t=9` in any `drafts/*.log` (re-grep this turn) | ❌ none | ❌ none (no q-export) | GRH-conditional Selmer; cond1=0 route, separate from this queue (`cond2_remaining_queue.md` §0); diag priced only (`t9_halving_diag_pricing.md`) |
| t10 | 2 | ✅ `halving_t10_diag_v6_n2000_20261220.log`: cond2=1, depth4, \|Y\|=4, N=2000/2010 stable, mod4, calib=1, EXIT:0 | ✅ `halving_t10_prod_v7_n1340_20261220.log`: cond2=1, depth4, \|Y\|=4, N=1340/1350 stable, mod4, calib=1, EXIT:0 | ✅ ok=1 `stoll_q_t10_v7_verify2.log` (rankSigma=2, excluded=0, consistent=1, VERIFY_EXIT:0) | **GRH-conditional** (`GRH=1`, isoUsed=0) |
| t11 | 4 | ✅ `halving_t11_diag_v7_n4200_20261220.log`: cond2=1, depth4, \|Y\|=4, N=4200/4210 stable, mod4, calib=1, EXIT:0 | ❌ owed — priced Np=4030/4040 (`t11_prod_price.md` §2), not yet run; the only `RESULT stoll_q t=11` in any log is the diag one (re-grep this turn); diag ≠ prod | ✅ ok=1 on diag export `stoll_q_t11_diag_v7_verify2.log` (rankSigma=4, excluded=0, consistent=1, VERIFY_EXIT:0; earlier ok=0 stale doubling rule) | **GRH-conditional** (`GRH=1`, isoUsed=0) |
| t12 | 7 | ✅ `halving_t12_diag_v7_n5700_retry3_20261220.log`: cond2=1, depth4, \|Y\|=4, N=5700/5710 stable, mod4, calib=1, EXIT:0 (retry3; retries 1–2 superseded) | ✅ **ALLOWED, amended gate** — `halving_t12_prod_v7_n1970_20261220.log`: cond2=1, depth4, \|Y\|=4, N=1970/1980 stable, mod4, calib=1, EXIT:0; `LOSSCHECK` Lmax=1889, cert_min=100, `REPRO … Y_equal=True`, acceptance overall True; tail `NOTE main 2026-12-20T13:08Z … prod claim ALLOWED … GATES result=cond2_1 loss_exact=0 loss_benign=1 verifier=ok1 claim=quotable_amended` (§2) | ✅ ok=1 on diag export `stoll_q_t12_diag_v7_n5700_retry3_verify.log` (rankSigma=7, excluded=0, consistent=1, VERIFY_EXIT:0); ✅ ok=1 on prod export `stoll_q_t12_prod_v7_verify_20261220.log` (rankSigma=7, excluded=0, consistent=1, VERIFY_EXIT:0) | **GRH-conditional** (`GRH=1`, isoUsed=0); Stage-1/halving, not true-Ann |
| t14 | 6 | ✅ **retry1** `halving_t14_diag_v7_n2800_retry1_20261220.log`: cond2=1, depth4, \|Y\|=4, N=2800/2810 stable, mod4, calib=1, EXIT:0; `LOSSCHECK per_depth={0:134, 1:1118, 2:1892, 3:2421, 4:2426} Lmax=2426 prod_Np=ceil10(64+Lmax+15)=2510` (§4) | ✅ **LANDED retry1, quotable benign-tolerance** — `halving_t14_prod_v7_n2510_retry1_20261220.log`: `RESULT stoll_q t=14 s=6 cond2=1 tag=q_computed depth=4 \|Y\|=4 N=2510/2520 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0`, EXIT:0; tail `NOTE main 2026-12-20T14:08Z prod retry1 LANDED wall~681s … LOSSCHECK per_depth={0:134,1:1117,2:1891,3:2420,4:2425} Lmax=2425 vs diag 2426, minprec=95>=64, Y_equal=True acceptance overall True excluded=[] GATES result=cond2_1 loss_benign=1 verifier=ok1 claim=quotable_benign_tolerance GRH=1 Stage1-not-trueAnn H2-open` (§4) | ✅ ok=1 on diag-retry1 export `stoll_q_t14_diag_v7_n2800_retry1_verify.log` (rankSigma=6, excluded=0, consistent=1, VERIFY_EXIT:0); ✅ ok=1 on prod export `stoll_q_t14_prod_v7_verify_20261220.log`: `RESULT stoll_q_verifier t=14 s=6 rankSigma=6 cond2=1 claimed=1 excluded=0 consistent=1 ok=1`, VERIFY_EXIT:0, export `stoll_q_t14_export.json` sha256 `44ae54628ee412b43aa3d2c1ca1ec646fa4209c4d85b1519a830968c244f1362` | **GRH-conditional** (`GRH=1`, isoUsed=0, cond1=true per START lines); Stage-1-not-trueAnn; H2 open |
| t15 | 5 | ❌ **NOT LANDED, EXIT:4** — attempt1 `halving_t15_diag_v7_n3460_20261220.log` dead, no RESULT/EXIT; **retry1** `halving_t15_diag_v7_n3460_retry1_20261220.log`: FAIL halve rep=32 depth1 path=root/D0, precision exhaustion (min_abs_prec=743, loss_from_N=2717; deg_w=14 candidate min_abs_prec=-564 < T=68, loss 4024), `EXIT:4`, no RESULT/export (§3). Toy/calib PASS (both attempts, N=190) are preflight only | ❌ none — no prod log; prod N unpriced (no diag Lmax measured) | ❌ none (no q-export; no `RESULT stoll_q_verifier t=15` in any log) | **GRH-conditional** (START: `GRH-conditional cond1=true s=kerDim=5 isoUsed=0 kerDimUpper=5 slack=7 Stage1-not-trueAnn`); EXIT:4 is precision exhaustion at N=3460, **not** cond2=0 and not a PASS |
| C7 (t=7, Branch B) | 1 | n/a — cond2 **vacuous** (`im_eq_pi2Gamma`); halving run is validation-only | n/a (vacuity is the gate, not halving) | n/a for gate; validation run `stoll_q_c7_validation_20261219.log`: cond2=1, tag=`q_computed_validation`, depth1, \|Y\|=4, N=90/100 stable, mod8, calib=1, EXIT:0 | **Unconditional** (`GRH=0`, bnfcertify=1; RESULT field `isoUsed=unknown`); quote as `VALIDATION-ONLY-NOT-C7-GATE` for the q-run |
| C13 (t=13, Branch B) | 2 | — (went straight to prod-N) | ✅ `stoll_q_c13_20261219_n170.log`: cond2=1, tag=`q_computed`, depth1, \|Y\|=4, N=170/180 stable, mod8, calib=1, EXIT:0 | ❌ **not on record** — no `RESULT stoll_q_verifier t=13` in any `drafts/*.log` (re-grep this turn); exporter-asserted only; Selmer export verifier PASS does not cover the q-export (`branchB_cond2_summary.md` §5) | **GRH-conditional** (`GRH=1`, isoUsed=0), [269] audit owed |
| C19 (t=19, Branch B) | 6 | ✅ `halving_c19_diag_v6_n500_20261220.log`: cond2=1, depth1, \|Y\|=4, N=500/510 stable, mod8, calib=1, EXIT:0 | ✅ `halving_c19_prod_v6_n200_20261220.log`: cond2=1, depth1, \|Y\|=4, N=200/210 stable, mod8, calib=1, EXIT:0 | ✅ ok=1 `stoll_q_c19_verify.log` (rankSigma=6, excluded=0, consistent=1, VERIFY_EXIT:0) | **GRH-conditional** (`GRH=1`, **isoUsed=1** — kerDimUpper=7, never bare "kerDim=6" without it) |

All log paths above are under `drafts/`.

## 2. t12 prod: ALLOWED amended (unchanged from v4)

v2 held the t12 prod claim because the exact-loss gate
(`t12_prod_queue_exact.md` §3.2: prod NODE per-depth loss maxima
identical to diag {0:116, 1:875, 2:1464, 3:1876, 4:1896},
Lmax=1896) was not met: prod measured
{0:115, 1:873, 2:1460, 3:1869, 4:1889}, Lmax=1889
(`LOSSCHECK` in `halving_t12_prod_v7_n1970_20261220.log`,
re-grepped this turn).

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

## 3. t15 diag EXIT:4 — row NOT landed (new in v5)

Attempt history, all from log START/RESULT/FAIL/EXIT lines:

- Preflight PASS, both attempts (not cond2): toy
  `halving_t15_toy_v7_20261220.log` / `..._retry1_...log`:
  `RESULT stoll_q_toy t=15 s=5 mu1_zero=1
  mu_minus_z_sigmaD0=1 newton_e=29 newton_f=1 nprimes=1 pass=1`,
  EXIT:0 (N=190); calib `halving_t15_calib_v7_20261220.log` /
  `..._retry1_...log`: `RESULT stoll_q_calibration t=15 s=5
  y0=4 calib=1 N=190 newton_e=29 newton_f=1 nprimes=1`, EXIT:0.
  These license launching diag; they are not a diag/prod row.
- Diag attempt1 `halving_t15_diag_v7_n3460_20261220.log`
  (START 2026-12-20T14:12:55Z, N=3460 cap1800, repriced
  `N3460=ceil10(68+1.3*29/27*2426)` anchored on t14 diag
  Lmax=2426, floor T=68, loss_budget=3392): dead mid-tree
  (38 lines, depth0 only), no RESULT, no EXIT, no export.
  Retry1's START records it verbatim:
  `PRIOR_ATTEMPT=...-dead-no-RESULT-no-EXIT-runtime-restart`.
  Not a cond2 failure.
- Diag **retry1** `halving_t15_diag_v7_n3460_retry1_20261220.log`
  (START 2026-12-20T14:16:52Z, same N=3460/caps/gates):
  progressed through depth0 into depth1 (114 lines), then
  `FAIL: FAIL stage=halve rep=32 depth=1 path=root/D0 deg_a=14
  min_abs_prec=743 loss_from_N=2717 :: halve: no minimal monic
  w in deg 0..14 produced a certificate-verified half
  (deg a=14, N=3460, T=68)` — deg_w=0..12 inconsistent rows
  (residual rhs val 31–65 at abs_prec ~774–784), deg_w=13
  PrecisionExhaustedError (Mumford invariant unverifiable,
  min_abs_prec=639, loss_from_N=2821), deg_w=14
  PrecisionExhaustedError (trust floor violated:
  min_abs_prec=-564 < T=68, loss_from_N=4024); driver text:
  "rerun at higher N, do not widen tolerance … abort and rerun
  the whole tree at higher N (repricing ladder N += 40, max 2
  reruns), do not resume across N … an unverified half is
  never returned." Then `EXIT:4`. No `RESULT stoll_q t=15`
  in any `drafts/*.log`, no t15 q-export, no Q-verifier, no
  prod log (all re-grepped this turn).

Reading: N=3460 was undersized for t15's actual loss — a
single depth1 node already consumed loss 2717 (candidate
4024 > budget 3392), vs the 1.3×-scaled t14 anchor. This is
precision exhaustion, **not** evidence cond2 fails, and
equally not a PASS: no Y, no depth-4 tree, no Lmax, so prod
cannot be priced from this attempt. Quotable wording, if
needed: "t15 cond2 diag NOT landed: v7 diag retry1 at
N=3460 EXIT:4, precision-exhaustion FAIL at depth1
(rep=32 root/D0 halve, loss_from_N=2717, candidate loss
4024 vs budget 3392, T=68) — GRH-conditional, s=5,
isoUsed=0, Stage-1-not-trueAnn; toy/calib preflight PASS;
rerun whole tree at higher N per driver ladder, no
tolerance widening, no resume across N." Never "t15 cond2
PASS/FAIL", never a t15 prod N derived from this log.

## 4. t14 prod retry1 LANDED (unchanged from v4)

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
  Q-verifier on the diag export ok=1 (table).
- Prod attempt1 `halving_t14_prod_v7_n2510_20261220.log`
  (START 13:52:46Z): dead — tail `NOTE main 2026-12-20T13:56Z
  attempt1 DEAD no-EXIT … no RESULT/export … prod claim none`.
  Superseded by retry1; not a cond2 failure.
- Prod **retry1 LANDED**
  `halving_t14_prod_v7_n2510_retry1_20261220.log`
  (START 13:56:41Z, same N=2510/caps, loss-gate
  `benign-tolerance-Lmax_prod<=Lmax_diag+15-minprec>=64-Yequal`
  pre-registered in START, i.e. amended gate, not exact-loss):
  `RESULT stoll_q t=14 s=6 cond2=1 tag=q_computed depth=4 |Y|=4
  N=2510/2520 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0`,
  EXIT:0. Tail (sole LOSSCHECK/GATES carrier — no standalone
  `LOSSCHECK`/`REPRO` line in this log, unlike t12):
  `NOTE main 2026-12-20T14:08Z prod retry1 LANDED wall~681s
  RESULT cond2=1 EXIT:0 verifier ok=1
  (drafts/stoll_q_t14_prod_v7_verify_20261220.log) export
  drafts/stoll_q_t14_export.json sha256 44ae5462... LOSSCHECK
  per_depth={0:134,1:1117,2:1891,3:2420,4:2425} Lmax=2425 vs
  diag 2426, minprec=95>=64, Y_equal=True acceptance overall
  True excluded=[] GATES result=cond2_1 loss_benign=1
  verifier=ok1 claim=quotable_benign_tolerance GRH=1
  Stage1-not-trueAnn H2-open
  next=t15-diag-repriced-N3460-per-drafts/next_slots_after_t14diag.md`.
  Loss shift vs diag {0:134, 1:1118, 2:1892, 3:2421, 4:2426} is
  0/−1/−1/−1/−1 — benign direction, inside the pre-registered
  tolerance; no reconciliation doc needed (contrast t12).
- Prod Q-verifier `stoll_q_t14_prod_v7_verify_20261220.log`
  (START 14:08:21Z): `RESULT stoll_q_verifier t=14 s=6
  rankSigma=6 cond2=1 claimed=1 excluded=0 consistent=1 ok=1`,
  VERIFY_EXIT:0, on export sha256
  `44ae54628ee412b43aa3d2c1ca1ec646fa4209c4d85b1519a830968c244f1362`
  (matches the NOTE tail's `44ae5462...`).

Quotable wording: "t14 cond2 q_computed PASS (v7 prod retry1),
depth 4, |Y|=4, N=2510/2520 stable=1, constancy=mod4, calib=1,
EXIT:0, Q-verifier ok=1 — GRH-conditional, Stage-1/halving not
true-Ann, isoUsed=0, halve acceptance driver-trust (cert
witnesses unexported). Prod per-depth loss maxima
{0:134, 1:1117, 2:1891, 3:2420, 4:2425}, Lmax=2425,
minprec=95≥64; diag retry1 at N=2800/2810 measured
{0:134, 1:1118, 2:1892, 3:2421, 4:2426}, Lmax=2426 — benign
0…−1 shift inside the pre-registered benign-tolerance gate,
Y_equal=True, `GATES … claim=quotable_benign_tolerance`."
Never bare "t14 cond2 PASS" without the GRH/Stage-1 qualifiers,
and never "t14/Branch A/H2 closed" (tail itself says H2-open).

## 5. Reading notes / traps

- **t7 is C7; C13=t13, C19=t19** (Branch-B disk mod8/depth1 vs
  Branch-A mod4/depth4). Do not extrapolate depth/N across branches.
- **Prod N < diag N** at t8/t10/t12/t14/C19 is expected (diag
  carries headroom; prod priced from measured Lmax: t12
  ceil10(56+1896+15)=1970, t14 ceil10(64+2426+15)=2510).
- **Loss gates are amended, not exact**, at t12 (reconciled) and
  t14 (pre-registered benign-tolerance, now satisfied) — do not
  resurrect exact-loss wording for either; quote prod's own Lmax
  (t12 1889, t14 2425).
- **Verifier ok=0 lines** for t6/t8/t10/t11 in older logs are the
  stale doubling rule, superseded by `verify2` ok=1. C13 remains
  the one landed prod row with **no** Q-verifier RESULT.
- **GRH column is per-curve Selmer conditionality**: unconditional
  = t6, t8, C7 only. t14 remains GRH-conditional after its prod
  PASS, like t9–t12/C13/C19.
- Refusal/expiry/death logs (EXIT:4 incl. **t15 diag retry1**,
  EXIT:124 incl. t14 diag attempt1, dead-no-EXIT incl. t14
  prod attempt1 and t15 diag attempt1, t12 retries 1–2) are
  not cond2 failures; t15 is shown as an explicit NOT-landed
  row (§3) precisely so its toy/calib PASSes are not mistaken
  for a landed diag row.
- **t15 loss >> t14-scaled anchor**: do not reprice t15 (or
  t16–t18 by analogy) from the 1.3×29/27 factor that gave
  3460; the observed depth1 loss alone busts that budget.

## 6. Owed, in order

1. t15 diag rerun at higher N (whole tree, driver ladder
   N += 40 max 2 reruns is the driver's floor suggestion —
   main to reprice from observed loss 2717@depth1/4024
   candidate vs budget 3392 before spending the slot;
   main-held CAS slot, one heavy CAS at a time).
2. C13 Q-verifier run on `drafts/stoll_q_c13_export.json` (light).
3. t11 prod N=4030/4040 (heavy CAS, serial, main-agent slot;
   pre-register amended loss gate per reconcile §0).
4. t9 cond2 via its cond1=0 route (separate pricing/queue).
5. GRH removal (t9–t12, t14, t15, C13, C19), theory fields,
   Coleman true-Ann, Lean instantiation — unchanged here.

## Friction footer

- Slowed by: t15 retry1's FAIL is one very long line packing
  all deg_w=0..14 diagnostics; extracting the quotable numbers
  (743/2717, 639/2821, -564/4024, T=68) meant parsing that line
  by eye, and neither t15 diag log carries a `NOTE main …
  GATES … claim=none` tail (unlike t14 attempt1/prod), so
  "not landed" had to be established by absence greps
  (RESULT/verifier/export/prod) rather than a gates line.
- Guessed: nothing — t15 cells trace to START/RESULT/FAIL/
  EXIT lines quoted in §3; landed prod RESULTs and absence
  cells re-grepped this turn; other cells carried from v4,
  flagged in header. No t15 prod N invented from a failed diag.
- Rule that would help: driver/main appends a short
  `GATES result=none exit=4 claim=none diag-not-prod
  fail_stage=halve fail_depth=1 loss_from_N=… budget=…` tail
  on every EXIT:4/dead attempt (t14 shape), and FAIL diagnostics
  get a one-line summary before the long line; landed-row
  sheets then trace non-landings without absence archaeology.
