# cond2 rows landed v2 — t6–t12, C7, C13, C19 (swarm41 8/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS run
by author; nothing committed/pushed/submitted. Supersedes
`cond2_rows_landed.md` (swarm40); sole material delta is the t12
prod row + its loss caveat (§2). Every cell below was re-traced this
turn to a `RESULT stoll_q` / `RESULT stoll_q_verifier` line in the
named log (absence cells to a `grep` over `drafts/*.log` returning
no such RESULT), not copied from v1 or status-sheet headlines.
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
| t11 | 4 | ✅ `halving_t11_diag_v7_n4200_20261220.log`: cond2=1, depth4, \|Y\|=4, N=4200/4210 stable, mod4, calib=1, EXIT:0 | ❌ owed — priced Np=4030/4040 (`t11_prod_price.md` §2), not yet run; the only `RESULT stoll_q t=11` in any log is the diag one (grep this turn); diag ≠ prod | ✅ ok=1 on diag export `stoll_q_t11_diag_v7_verify2.log` (rankSigma=4, consistent=1, VERIFY_EXIT:0; earlier ok=0 stale doubling rule) | **GRH-conditional** (`GRH=1`, isoUsed=0) |
| t12 | 7 | ✅ `halving_t12_diag_v7_n5700_retry3_20261220.log`: cond2=1, depth4, \|Y\|=4, N=5700/5710 stable, mod4, calib=1, EXIT:0 (retry3; retries 1–2 superseded) | ⚠️ **RESULT landed, claim wording HELD** — `halving_t12_prod_v7_n1970_20261220.log`: cond2=1, depth4, \|Y\|=4, N=1970/1980 stable, mod4, calib=1, EXIT:0; exact-loss gate NOT met, see §2 — do not quote as clean prod PASS until reconciled | ✅ ok=1 on diag export `stoll_q_t12_diag_v7_n5700_retry3_verify.log` (rankSigma=7, excluded=0, consistent=1, VERIFY_EXIT:0); ✅ ok=1 on prod export `stoll_q_t12_prod_v7_verify_20261220.log` (rankSigma=7, excluded=0, consistent=1, VERIFY_EXIT:0) | **GRH-conditional** (`GRH=1`, isoUsed=0) |
| C7 (t=7, Branch B) | 1 | n/a — cond2 **vacuous** (`im_eq_pi2Gamma`); halving run is validation-only | n/a (vacuity is the gate, not halving) | n/a for gate; validation run `stoll_q_c7_validation_20261219.log`: cond2=1, tag=`q_computed_validation`, depth1, \|Y\|=4, N=90/100 stable, mod8, calib=1, EXIT:0 | **Unconditional** (`GRH=0`, bnfcertify=1; RESULT field `isoUsed=unknown` — v1 omitted this, corrected here); quote as `VALIDATION-ONLY-NOT-C7-GATE` for the q-run |
| C13 (t=13, Branch B) | 2 | — (went straight to prod-N) | ✅ `stoll_q_c13_20261219_n170.log`: cond2=1, tag=`q_computed`, depth1, \|Y\|=4, N=170/180 stable, mod8, calib=1, EXIT:0 | ❌ **not on record** — no `RESULT stoll_q_verifier t=13` in any `drafts/*.log` (grep this turn); exporter-asserted only; Selmer export verifier PASS does not cover the q-export (`branchB_cond2_summary.md` §5) | **GRH-conditional** (`GRH=1`, isoUsed=0), [269] audit owed |
| C19 (t=19, Branch B) | 6 | ✅ `halving_c19_diag_v6_n500_20261220.log`: cond2=1, depth1, \|Y\|=4, N=500/510 stable, mod8, calib=1, EXIT:0 | ✅ `halving_c19_prod_v6_n200_20261220.log`: cond2=1, depth1, \|Y\|=4, N=200/210 stable, mod8, calib=1, EXIT:0 | ✅ ok=1 `stoll_q_c19_verify.log` (rankSigma=6, excluded=0, consistent=1, VERIFY_EXIT:0) | **GRH-conditional** (`GRH=1`, **isoUsed=1** — kerDimUpper=7, never bare "kerDim=6" without it) |

All log paths above are under `drafts/`.

## 2. t12 prod loss caveat (the v2 delta)

Prod RESULT and Q-verifier both landed (table above), and the
non-loss acceptance checks in the prod log tail pass:
`REPRO depth=4/4 Y_equal=True`, acceptance all True
(N_stability, calibration_pass, constancy_or_partition_union,
depth_lt_cap, excluded_empty, newton_cert_ok, overall),
`excluded=[]`, `cert_nodes=30`, `cert_min=100` (gate ≥56)
(`halving_t12_prod_v7_n1970_20261220.log` LOSSCHECK/REPRO lines).

**But the exact-loss gate (`t12_prod_queue_exact.md` §3.2) is NOT
met as written.** That gate required NODE per-depth loss maxima
identical to diag — {0:116, 1:875, 2:1464, 3:1876, 4:1896},
Lmax=1896 (loss N-independence; "any change = precision story
broken, stop, quote neither run as prod until reconciled"). Prod
measured {0:115, 1:873, 2:1460, 3:1869, 4:1889}, Lmax=1889 —
deltas −1/−2/−4/−7/−7 by depth, i.e. uniformly *less* loss than
diag, never more. Main's `NOTE … 2026-12-20T13:00Z` appended to
the prod log records exactly this and holds the prod claim wording
pending swarm41 reconciliation (benign-direction shift vs
precision-story break), with no t14 launch until reconciled.

Until that reconciliation lands, the only quotable t12 prod
wording is: "t12 prod v7 N=1970/1980 RESULT cond2=1 EXIT:0,
Q-verifier ok=1, Y_equal=True — GRH-conditional, exact-loss gate
§3.2 not met as written (Lmax 1889 vs diag 1896), claim wording
held pending reconciliation." Not "t12 cond2 PASS (v7 prod)"
unqualified, and never "t12/Branch A/H2 closed" (GRH removal,
Coleman true-Ann, theory fields, Lean instantiation remain).

## 3. Reading notes / traps

- **t7 is C7.** There is no Branch-A t7 cond2 row; the t6–t12 range
  contains t6, t8, t9, t10, t11, t12 plus C7-as-t7. Likewise C13=t13,
  C19=t19 — same driver, Branch-B disk (mod8, depth1) vs Branch-A
  disk (mod4, depth4). Do not extrapolate depth/N across branches.
- **Prod N < diag N** at t8/t10/t12/C19 is expected (diag carries
  the safety factor; prod is priced from measured Lmax), not a
  regression. At t12 prod N=1970 was priced as
  ceil10(56+1896+15) from diag Lmax=1896
  (`t12_prod_queue_exact.md` head) — which is why the §2 loss
  shift matters to the pricing story, not just to cosmetics.
- **Verifier ok=0 lines** for t6/t8/t10/t11 in older logs are the
  stale doubling rule, superseded by the `verify2` ok=1 logs. Quote
  only verify2. C13 is the one landed prod row with **no** Q-verifier
  RESULT — highest-value light task in this table.
- **GRH column is per-curve Selmer conditionality**, not a property
  of the halving arithmetic: unconditional = t6, t8, C7 only.
  Everything else (t9–t12, C13, C19) stays GRH-conditional after any
  diag/prod PASS.
- Refusal/expiry logs (EXIT:4 trust floor, EXIT:124 caps, t12
  retries 1–2) are not cond2 failures and are excluded above.

## 4. Owed, in order

1. t12 loss-shift reconciliation (swarm41, in flight) — gates the
   t12 prod claim wording and any t14 launch (§2).
2. C13 Q-verifier run on `drafts/stoll_q_c13_export.json` (light).
3. t11 prod N=4030/4040 (heavy CAS, serial, main-agent slot).
4. t9 cond2 via its cond1=0 route (separate pricing/queue).
5. GRH removal (t9–t12, C13, C19), theory fields, Coleman true-Ann,
   Lean instantiation — unchanged by anything in this table.

## Friction footer

- Slowed by: the t12 prod log's decisive caveat lives in a `NOTE
  main` tail line, invisible to a RESULT/EXIT grep — a table built
  from RESULT lines alone would have quoted a clean prod PASS and
  silently violated the §3.2 gate; also three naming generations
  (v6 diag / v7 prod / verify vs verify2) and `GRH=unknown` /
  `isoUsed=unknown` fields on unconditional rows.
- Guessed: nothing — every cell traces to a RESULT line re-grepped
  this turn, an absence grep over `drafts/*.log`, or a named doc;
  the one v1 omission found (C7 `isoUsed=unknown`) is corrected
  in place and flagged.
- Rule that would help: a prod log tail must carry a machine line
  `GATES result=… loss_exact=0|1 verifier=… claim=held|quotable`
  appended by main in the same slot, so no sheet can quote prod
  from RESULT+EXIT alone; and every halving RESULT carries
  `stage=diag|prod` with `GRH=0|1` resolved (never `unknown`).
