# cond2 rows landed — t6–t12, C7, C13, C19 (swarm40 8/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS run
by author; nothing committed/pushed/submitted. Source of truth:
`RESULT stoll_q` / `RESULT stoll_q_verifier` lines in the named logs
(re-grepped this turn), not status-sheet headlines. "Landed" = a
`cond2=1` RESULT line exists at that stage; diag is never relabelled
prod, and a cond2 PASS alone closes no curve (theory-bridge fields,
Coleman true-Ann assembly, GRH removal, Lean instantiation remain
per curve).

## Table

| curve | s | diag row | prod row | Q-verifier (on q-export) | GRH / labels |
|---|---|---|---|---|---|
| t6 | 3 | ✅ `halving_t6_diag_v6_n600_20261220.log`: cond2=1, depth4, \|Y\|=4, N=600/610 stable, mod4, calib=1, EXIT:0 | ✅ `halving_t6_prod_v7_n610_retry_20261220.log`: cond2=1, depth4, \|Y\|=4, N=610/620 stable, mod4, calib=1, EXIT:0 | ✅ ok=1 `stoll_q_t6_v7_verify2.log` (rankSigma=3, excluded=0, consistent=1; earlier ok=0 was stale doubling rule) | **Unconditional** (bnfcertify=1, isoUsed=0); log field `GRH=unknown` is driver ignorance, not conditionality — do not quote it as GRH-conditional |
| t7 (=C7, Branch B) | 1 | — (no diag; see C7 row) | — | — | See C7 |
| t8 | 3 | ✅ `halving_t8_diag_v6_n1400_20261220.log`: cond2=1, depth4, \|Y\|=4, N=1400/1410 stable, mod4, calib=1 | ✅ `halving_t8_prod_v7_n1280_20261220.log`: cond2=1, depth4, \|Y\|=4, N=1280/1290 stable, mod4, calib=1, EXIT:0 | ✅ ok=1 `stoll_q_t8_v7_verify2.log` (rankSigma=3, excluded=0, consistent=1) | **Unconditional** (bnfcertify=1, isoUsed=0); `GRH=unknown` in log, same caveat as t6 |
| t9 | 4 | ❌ none — no `RESULT stoll_q t=9` in any log | ❌ none | ❌ none (no q-export) | GRH-conditional Selmer; cond1=0 route, separate from this queue (`cond2_remaining_queue.md` §0); diag priced only (`t9_halving_diag_pricing.md`) |
| t10 | 2 | ✅ `halving_t10_diag_v6_n2000_20261220.log`: cond2=1, depth4, \|Y\|=4, N=2000/2010 stable, mod4, calib=1 | ✅ `halving_t10_prod_v7_n1340_20261220.log`: cond2=1, depth4, \|Y\|=4, N=1340/1350 stable, mod4, calib=1, EXIT:0 | ✅ ok=1 `stoll_q_t10_v7_verify2.log` (rankSigma=2, excluded=0, consistent=1) | **GRH-conditional** (`GRH=1`, isoUsed=0) |
| t11 | 4 | ✅ `halving_t11_diag_v7_n4200_20261220.log`: cond2=1, depth4, \|Y\|=4, N=4200/4210 stable, mod4, calib=1, EXIT:0 | ❌ owed — priced Np=4030/4040 (`t11_prod_price.md` §2), not yet run; diag ≠ prod | ✅ ok=1 on diag export `stoll_q_t11_diag_v7_verify2.log` (rankSigma=4; earlier ok=0 stale doubling rule) | **GRH-conditional** (`GRH=1`, isoUsed=0) |
| t12 | 7 | ✅ `halving_t12_diag_v7_n5700_retry3_20261220.log`: cond2=1, depth4, \|Y\|=4, N=5700/5710 stable, mod4, calib=1, EXIT:0 (retry3; retries 1–2 superseded) | ❌ owed — forecast only, priced from own diag Lmax, not yet run | ✅ ok=1 on diag export `stoll_q_t12_diag_v7_n5700_retry3_verify.log` (rankSigma=7, excluded=0, consistent=1) | **GRH-conditional** (`GRH=1`, isoUsed=0) |
| C7 (t=7, Branch B) | 1 | n/a — cond2 **vacuous** (`im_eq_pi2Gamma`); halving run is validation-only | n/a (vacuity is the gate, not halving) | n/a for gate; validation run `stoll_q_c7_validation_20261219.log`: cond2=1, tag=`q_computed_validation`, depth1, \|Y\|=4, N=90/100 stable, mod8, calib=1, EXIT:0 | **Unconditional** (`GRH=0`, bnfcertify=1); quote as `VALIDATION-ONLY-NOT-C7-GATE` for the q-run |
| C13 (t=13, Branch B) | 2 | — (went straight to prod-N) | ✅ `stoll_q_c13_20261219_n170.log`: cond2=1, tag=`q_computed`, depth1, \|Y\|=4, N=170/180 stable, mod8, calib=1, EXIT:0 | ❌ **not on record** — exporter-asserted only; Selmer export verifier PASS does not cover the q-export (`branchB_cond2_summary.md` §5) | **GRH-conditional** (`GRH=1`, isoUsed=0), [269] audit owed |
| C19 (t=19, Branch B) | 6 | ✅ `halving_c19_diag_v6_n500_20261220.log`: cond2=1, depth1, \|Y\|=4, N=500/510 stable, mod8, calib=1, EXIT:0 | ✅ `halving_c19_prod_v6_n200_20261220.log`: cond2=1, depth1, \|Y\|=4, N=200/210 stable, mod8, calib=1, EXIT:0 | ✅ ok=1 `stoll_q_c19_verify.log` (rankSigma=6, excluded=0, consistent=1) | **GRH-conditional** (`GRH=1`, **isoUsed=1** — kerDimUpper=7, never bare "kerDim=6" without it) |

All log paths above are under `drafts/`.

## Reading notes / traps

- **t7 is C7.** There is no Branch-A t7 cond2 row; the t6–t12 range
  contains t6, t8, t9, t10, t11, t12 plus C7-as-t7. Likewise C13=t13,
  C19=t19 — same driver, Branch-B disk (mod8, depth1) vs Branch-A
  disk (mod4, depth4). Do not extrapolate depth/N across branches.
- **Prod N < diag N** at t8/t10/C19 is expected (diag carries the
  1.3× safety factor; prod is priced from measured Lmax), not a
  regression.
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

## Owed, in order

1. C13 Q-verifier run on `drafts/stoll_q_c13_export.json` (light).
2. t11 prod N=4030/4040; t12 prod priced from diag Lmax (heavy CAS,
   serial, main-agent slot).
3. t9 cond2 via its cond1=0 route (separate pricing/queue).
4. GRH removal (t9–t12, C13, C19), theory fields, Coleman true-Ann,
   Lean instantiation — unchanged by anything in this table.

## Friction footer

- Slowed by: three naming generations (v6 diag / v7 prod / verify vs
  verify2) and `GRH=unknown` on the two unconditional Branch-A rows,
  which reads as conditionality until cross-checked against
  bnfcertify records; C13's missing Q-verifier is stated only in
  prose in `branchB_cond2_summary.md`, invisible to a RESULT grep.
- Guessed: nothing — every cell traces to a RESULT line re-grepped
  this turn or a named doc; diag filenames verified by grep on N.
- Rule that would help: every halving RESULT line carries
  `stage=diag|prod` and `GRH=0|1` resolved (never `unknown`) at
  launch from the Selmer export's certify fields, so this table is
  one grep with no cross-referencing; and a prod row is not
  "landed" in any sheet until its Q-verifier RESULT exists beside it.
