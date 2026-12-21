# CAS wallclock ledger — t6/t8/t10/t11/t12 attempts, t14 prediction (swarm39 9/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS run by
author; nothing committed/pushed/submitted. Read-only extraction from
existing `drafts/*.log` (+ the t14 queue sheet for the priced N).

## 0. Method — what "measured" means here, and its limits

- **Wallclock = START-header timestamp → log mtime** (both UTC, START at
  1s resolution), unless a log carries its own `runtime_seconds=` (toy/
  calib only), in which case both are shown. This is *not* `/usr/bin/time`:
  it includes driver start-up, any verifier/export tail written to the
  same log, and — critically — any **contention or parent-death gap**
  before the last write. Treat ±2s as noise on short runs.
- **EXIT:4 halving rows are early aborts** (saturated loss / trust-floor
  failure part-way down the tree). Their wallclocks price *time-to-abort
  at that N*, never time-to-complete; they must not be averaged with
  EXIT:0 rows.
- **Killed rows (no RESULT, no EXIT) are censored**: wallclock is a lower
  bound on time-to-complete and an upper bound on nothing. The t12 diag
  is entirely in this class so far (see §2).
- Driver version matters more than curve: v6→v7 gave ~2.7× (t6 prod) and
  ~3.5× (t8 prod) but ~1.0× (t10 prod). **Only v7 rows are valid anchors
  for a v7 t14 run**; v6 rows are kept for the abort ladder / history.
- Labels travel: t10/t11/t12 (and t14) Selmer+halving inputs are
  **GRH-conditional** (certifyMode=0; t9–t12 full certify EXIT:124 @900s,
  §3); t6/t8 are unconditional (bnfcertify=1). A fast wallclock upgrades
  no label.

## 1. Halving (Stoll q / cond2) attempts — measured

### t6 (s=3, e=11, unconditional)

| attempt | N | wall START→mtime | exit | note |
|---|---:|---:|---|---|
| toy v3 / v7 | 100 | 2.2s / 0.8s | 0 | runtime 0.561s / 0.379s |
| calib v3 / v7 | 100 | 1.6s / 1.3s | 0 | runtime 1.047s / 0.341s |
| diag v3, then v6 | 260 | 15.4s, 14.7s | 4 | abort ladder ↓ |
| diag v6 | 300 / 400 / 500 | 15.8s / 20.5s / 20.1s | 4 | L grows with N |
| diag v6 | 600 | 47.7s | 0 | RESULT cond2=1 depth4 \|Y\|=4, Lmax=567 |
| prod v6 | 610 | 47.0s | 0 | RESULT cond2=1 |
| prod v7 (1st) | 610 | 2.3s | 4 | driver bug, fixed-halve_certified retry ↓ |
| **prod v7 retry** | **610** | **17.6s** | **0** | **v7 anchor** |

(Also: toy-batch pre-v3 EXIT:2/4 at 7.7s; halving v3 N=100 EXIT:4 ×3 in
78.6s — superseded driver, not anchors.)

### t8 (s=3, e=15, unconditional)

| attempt | N | wall | exit | note |
|---|---:|---:|---|---|
| toy+calib v3 | 120 | 13.0s total | 0 | runtime toy 4.244s, calib 8.296s |
| diag v6 / v6b | 600 | 52.8s / 98.4s | 4 | to_residue variant slower to abort |
| diag v6b | 800 / 1000 / 1200 | 121.6s / 135.9s / 140.3s | 4 | abort time saturates ~140s |
| diag v6b | 1400 | 298.4s | 0 | RESULT cond2=1 depth4, Lmax≈1225 |
| prod v6b | 1280 | 204.5s | 0 | RESULT cond2=1 |
| **prod v7** | **1280** | **58.4s** | **0** | **v7 anchor (3.5× v6)** |

### t10 (s=2, e=19, GRH-conditional)

| attempt | N | wall | exit | note |
|---|---:|---:|---|---|
| toy v6 / calib v6 | 140 | 3.4s / 3.4s | 0 | runtime 2.786s / 2.803s |
| diag v6 | 2000 | 166.9s | 0 | RESULT cond2=1 depth4, Lmax=1271 |
| prod v6 | 1340 | 121.3s | 0 | RESULT cond2=1 |
| **prod v7** | **1340** | **120.2s** | **0** | **v7 anchor — no v7 speedup here** |

### t11 (s=4, e=21, GRH-conditional)

| attempt | N | wall | exit | note |
|---|---:|---:|---|---|
| toy v6 / v7 | 150 | 5.0s / 5.4s | 0 | runtime 4.581s / 4.528s |
| calib v6 / v7 | 150 | 4.6s / 5.1s | 0 | runtime 4.427s / 4.515s |
| diag v6 | 2100 | 76.2s | 4 | hidden loss ≥2073 (censored) |
| diag v6 | 4200 | 205.2s | 4 | hidden loss ≥4194 (censored; loss grows with N) |
| **diag v7** | **4200** | **456.0s** | **0** | **RESULT cond2=1 depth4 \|Y\|=4, Lmax=3958; key v7 anchor** |

Note the inversion: the *successful* v7 tree (456s) took 2.2× the
*aborting* v6 tree at the same N (205s) — completion explores the full
depth-4 pair of stability trees; aborts stop at the binding node.
Any t14 budget built from abort rows understates by ≥2×.

### t12 (s=7, e=23, GRH-conditional) — no completed diag yet

| attempt | N | wall | exit | note |
|---|---:|---:|---|---|
| toy v7 / calib v7 | 160 | 8.0s / 9.4s | 0 | runtime 7.213s / 8.218s |
| diag v7 attempt 1 | 5700 | 410.5s | — killed | parent-run-end death, depth-1 rep32 halve input, 109 lines, no RESULT/EXIT |
| diag v7 retry1 | 5700 | 154.2s | — killed | detached parent-end death, depth-0 rep20, 52 lines |
| diag v7 retry2 | 5700 | 1041.8s | — killed | runtime restart ~12:29Z, depth-1 rep32 (250 lines, first tree done), no RESULT/EXIT |
| diag v7 retry3 | 5700 | ≥129s and counting at extraction (12:32Z) | — in flight | START 12:29:53Z, still writing depth-0 at last check; do not quote as final |

Censored-completion estimate for t12 diag (line-count linearisation,
±large): attempt 1 reached 109/~290 lines in 410s ⇒ ~1090s if linear;
retry2 reached 250/~290 lines in 1042s ⇒ ~1210s. The 2.5× wallclock
disagreement at the *same* tree position (attempt 1 vs retry2, both
depth-1 rep32) is contention/restart noise, not algorithm — **t12 diag
full-tree wallclock is plausibly ~900–1300s, unmeasured**. Nobody should
price t14 off a single one of these rows.

## 2. Selmer export + certify (secondary, for slot budgeting)

Selmer v3 export, START→mtime, all EXIT:0, GRH-conditional except t6/t8:

| curve | t6 | t8 | t10 | t11 | t12 | (t14, already landed) |
|---|---:|---:|---:|---:|---:|---:|
| wall | 39.5s | 70.7s | 146.1s | 144.3s | 230.0s | 368.4s |

(t12 v3 first attempt SIGTERM-killed at 7.3s, rerun above is the landed
one. t6 v2 export SIGTERM-killed at 13.4s, v2b rerun 38.1s EXIT:0;
t8 v2 71.2s EXIT:0. Early fast1 rows have no START header — unpriceable,
excluded rather than guessed.)

Certify: t6/t8 `bnfcertify` completed (logs carry RESULT, no START
timestamp — duration unmeasured, only success is on record).
t10/t11/t12 full certify: **EXIT:124 @900s cap each** (logs show START +
`clgp 1 fu …` only; the 900s figure is from status sheets/memory, not
the log itself — flagged as second-hand). Certify is a cliff, not a
scaling curve: do not extrapolate a t14 certify time; it is unattempted
and past the cliff.

## 3. Prediction for t14 (s=6, e=27, g=13, T=64, GRH-conditional)

Priced shape (`drafts/t14_diag_queue_exact.md`, swarm37): toy/calib
N=180 cap600, then ONE diag tree N=6680 (pair 6680/6690) cap1800,
`--gp-timeout 600`, subject to the t12 sequential-reprice gate
(N_final = max(6680, ceil10(64+1.3·(27/23)·Lmax_t12)); >8000 needs an
explicit Jason decision) — **this ledger authorises no run and does not
lift that gate**. Selmer v3 for t14 already landed: 368.4s EXIT:0 (§2).

Anchors (v7, completed trees only): t6 prod 17.6s@N610, t8 prod
58.4s@1280, t10 prod 120.2s@1340, t11 diag 456.0s@4200; t12 diag
censored ~900–1300s@5700 (estimate, §1).

- **Toy / calib (N=180): ~10–25s each** (runtime; wall +~1s). Basis:
  toy runtime t10 2.79s → t11 4.53s → t12 7.21s is ~1.27×/e-step;
  e 23→27 ⇒ ~19s; calib tracks toy within ~15% at t10–t12 (t12 calib
  8.22s ⇒ ~21s). t8's toy/calib (4.2s/8.3s at e=15) is an outlier above
  the trend — hence the wide band. Cap 600s is not a constraint.
- **Diag tree (N=6680): central ~1200–1600s; honest range ~900–2000s.**
  Two independent scalings: (a) from t11 v7 456s@4200, N-ratio 1.59 with
  wall ∝ N^1.5–2.0 gives 915–1154s, times a degree factor (g 10→13,
  ^1–2 ⇒ 1.3–1.69) gives **1190–1950s**; (b) from censored t12
  ~900–1300s@5700 (s=7), N-ratio 1.17 and e 23→27 with s 7→6 partly
  offsetting gives **~1050–1750s**. Intersection ≈ 1200–1600s.
  **The 1800s cap is therefore at real risk** — roughly a coin-flip
  tail, not a formality — and `--gp-timeout 600` binds only if a single
  GP call, not the tree, is the long pole (no datum either way; t11's
  456s tree never approached it). If N_final reprices above 6680 from
  Lmax_t12, scale the central estimate by ~(N_final/6680)^1.75; at
  N=8000 that is ~1.38× ⇒ ~1650–2200s, i.e. cap expiry (EXIT:124, no
  Lmax, wasted slot) becomes the *likely* outcome at the current cap.
  Any cap raise is a Jason machine-commitment decision **before**
  launch, recorded in the START header — never an in-slot extension.
- **Prod tree (after diag, Np = ceil10(64+Lmax+15), forecast Np≈5170):**
  by analogy t6/t8/t10 prod/diag wall ratios were 0.99/0.69/0.73 (v6);
  expect **~700–1200s** if Lmax lands near the 5089 forecast. Priced
  only from t14's own diag, never auto-queued.
- **Slot total, toy+calib+diag:** ~1250–1650s central (~21–28 min) of
  exclusive heavy-CAS slot, plus reprice/verify overhead. Budget the
  slot as **30 min, with a pre-agreed abort/reprice decision at cap**,
  not as "under 1800s, fine".

What would falsify this: a landed t12 diag wallclock outside
900–1300s (reprice (b) linearly), depth ≠4 at t12 or t14 (tree size,
hence everything, changes), or Lmax_t12 >4335 pushing N_final >6680
(scale as above; >5200 crosses the 8000 Jason ceiling).

## 4. Friction

- **START→mtime is the only clock most logs have.** No `/usr/bin/time`,
  no end timestamp, no contention marker: attempt-1 vs retry2 t12 rows
  disagree 2.5× at identical tree positions and the logs cannot say
  why. Smallest fix: every CAS launch header/footer pair — START line
  (already convention) **plus** a footer `END <ts> wall=<s>s exit=<n>`
  written by the launching shell, and `runtime_seconds=` in RESULT for
  tree runs as toy/calib already do. One line; makes the next ledger
  extraction exact instead of forensic.
- **Killed attempts price nothing but cost slots**: t12 diag has burned
  ~1606s of wall across three deaths (410+154+1042) with no RESULT.
  Detached-launch death at parent-run-end is now a repeated, named
  failure mode (retry3 header says so) — main-held/in-run launch or a
  heartbeat line in the log would have saved two of the three.
- **Abort rows masquerade as cheap rows.** EXIT:4 wallclocks (t11 v6
  205s@4200) sit in the same directory/naming scheme as completions
  (456s); any future pricing that greps `halving_t*.log` without
  filtering EXIT will under-budget by ≥2×. This ledger's §0 rule
  (never average across EXIT class) should be quoted in the next
  pricing sheet.
- Certify durations for the two successes (t6/t8) were never recorded;
  the 900s t9–t12 figure survives only in prose. Same footer fix.

## 5. t14 actuals (swarm42 10/10, 2026-12-20) — supersedes §3 prediction

Extraction from log timestamps only (START header → mtime, §0 method;
no CAS/Lean/git run by author). All t14 rows GRH-conditional,
Stage1-not-trueAnn, diag-not-prod unless stated; no PASS claim beyond
what each log's RESULT line states.

| attempt | N | START (UTC) | wall | exit | note |
|---|---:|---|---:|---|---|
| diag v7 attempt1 | 6680 | 13:09:28Z | cap 1800s hit; START→mtime 1844.1s (mtime 13:40:12Z incl. main NOTE append) | 124 | first tree complete to depth4 rep32, max loss_from_N=2432; second stability tree died depth1 rep8 halve input; no RESULT/export. Censored: time-to-complete at N6680 is >1800s, unknown above |
| diag v7 retry1 | 2800 | 13:40:37Z | START→mtime 707.5s (mtime 13:52:24Z); tree+export ≤694s (verifier START 13:52:11Z bounds it; ~13s tail is LOSSCHECK append) | 0 | RESULT cond2=1 depth4 \|Y\|=4 stable=1; Lmax=2426, prod_Np=2510. Repriced N=ceil10(64+2432+304 headroom), fresh decision, not a cap extension |
| Q-verifier (diag retry1 export) | — | 13:52:11Z | ~1s (mtime 13:52:11.97Z) | VERIFY_EXIT:0 | RESULT ok=1 cond2=1 claimed=1 excluded=0 consistent=1 |
| prod v7 attempt1 | 2510 | 13:52:46Z | ~34s to death (log stopped 13:53:20Z per main NOTE; mtime 13:56:05Z is the NOTE append, **not** runtime) | — none | died mid depth0 rep4 halve input; no RESULT/export, no process at 13:54Z check (restart/parent-run death, cf. t12 deaths §1). Prod claim none; relaunch retry1 same N2510/caps queued in NOTE, caps not extended |

Logs: `halving_t14_diag_v7_n6680_20261220.log`,
`halving_t14_diag_v7_n2800_retry1_20261220.log`,
`stoll_q_t14_diag_v7_n2800_retry1_verify.log`,
`halving_t14_prod_v7_n2510_20261220.log`.

### Prediction audit (§3 vs actual)

- **Cap risk materialised, but for the opposite reason priced.** §3
  feared Lmax≈5089 pushing N up; actual Lmax=2426 (first tree 2432),
  so N6680 overshot need by ~2.6× — yet the tree still exceeded the
  1800s cap at that N (censored >1800s vs §3 central 1200–1600s at
  N6680: **central estimate falsified low at fixed N**). At the
  repriced N2800 the same tree completed in ≤694s. Wallclock is far
  more N-sensitive than the §3 N^1.5–2.0 scaling assumed: N ratio
  6680/2800=2.39 bought >2.6× wall (>1800/694), and the censored
  numerator means the true exponent is higher still.
- **Total t14 diag slot burned:** 1800s (cap, censored) + ≤694s
  (retry1) + ~1s verifier ≈ 2495s to a landed diag, vs §3 slot
  budget ~1250–1650s central / 30min. The overshoot-then-reprice
  path cost ~2× the central slot; pricing N from a *landed* Lmax
  (or a cheaper first tree) would have avoided the capped attempt.
- **Prod:** §3 forecast ~700–1200s at Np≈5170 is void — actual
  Np=2510. No prod wallclock exists yet: attempt1 is a 34s censored
  death, not a measurement. Price prod retry1 off diag retry1
  (≤694s at N2800, prod N slightly lower) until it lands; do not
  quote the 34s or the 13:56Z mtime as prod cost.
- Verifier cost is negligible (~1s) — budget it as overhead, never
  as a slot.

### Friction (swarm42)

- **mtime ≠ end-of-run, twice in one slot:** diag attempt1 mtime is
  cap+44s (NOTE append) and prod attempt1 mtime is death+165s (NOTE
  append). §4's footer fix (`END <ts> wall=<s>s exit=<n>` by the
  launching shell) would have made both rows exact; the prod NOTE
  fortunately recorded the 13:53:20Z stop time in prose — that
  prose is now load-bearing, which is the friction.
- **Parent-run death recurred** (prod attempt1, ~34s in, no EXIT) —
  same named mode as t12 §1/§4 despite IN-RUN main-held headers.
  Heartbeat line or main-held foreground relaunch (as the prod NOTE
  queues) remains the smallest fix; until then every prod/diag
  budget should carry a death-retry contingency, not just cap risk.
- **Overshoot N is not free insurance:** §3 treated larger N as
  safety margin; t14 shows N itself is the dominant wallclock cost,
  so an overshot diag can cap-expire (EXIT:124, censored Lmax) where
  a right-sized one lands. Future pricing: state wallclock as a
  function of N with the t14 pair (>1800s@6680, ≤694s@2800) as the
  anchor, and prefer reprice-down retries over cap raises.

## 6. t14 prod retry1 landed (swarm43 10/10, 2026-12-20)

Supersedes the §5 prod bullet ("no prod wallclock exists yet").
GRH-conditional, Stage1-not-trueAnn; claim exactly as logged, no more.

| attempt | N | START (UTC) | wall | exit | note |
|---|---:|---|---:|---|---|
| prod v7 retry1 | 2510 | 13:56:41Z | **~681s** (main NOTE figure; see provenance ↓) | 0 | RESULT cond2=1 depth4 \|Y\|=4 stable=1, pair 2510/2520; LOSSCHECK Lmax=2425 vs diag 2426, minprec=95≥64, Y_equal=True, excluded=[]; export `stoll_q_t14_export.json` sha256 44ae5462… |
| Q-verifier (prod retry1 export) | — | 14:08:21Z | ~1s (mtime 14:08:21.67Z) | VERIFY_EXIT:0 | RESULT ok=1 cond2=1 claimed=1 excluded=0 consistent=1 rankSigma=6 |

Logs: `halving_t14_prod_v7_n2510_retry1_20261220.log`,
`stoll_q_t14_prod_v7_verify_20261220.log`.

**Wall provenance (do not quote 681s as START→mtime):** START
13:56:41Z → verifier START 14:08:21Z is 700s; START → log mtime
14:08:29.24Z is 708s, and that mtime includes the main NOTE append.
The ~681s NOTE figure implies tree end ≈14:08:02Z, leaving a ~19s
gap to verifier launch (export/LOSSCHECK/launch overhead, or timer
vs START-header skew — log cannot distinguish). Honest statement:
**prod tree+export ≤700s, main-timed ~681s**; either way inside the
1800s cap with >2.5× headroom, caps not extended.

### Forecast audit (§3/§5 vs actual)

- §3 prod forecast (~700–1200s at Np≈5170) stays **void**, not
  confirmed: actual Np=2510, and 681s landing near its floor is
  coincidence of two offsetting errors (Np 2× too high, per-N cost
  underestimated — same error that falsified the diag central
  estimate, §5). Do not cite §3 as validated by this row.
- §5's replacement rule — price prod off its own diag (≤694s at
  N2800) — **held**: prod 681s at N2510 is 0.98× diag wall despite
  N ratio 0.90. Lesson for t15+: prod ≈ diag wallclock at
  Np≈0.9·Ndiag, i.e. **budget prod = diag actual, no N discount**
  (the v6-era prod/diag ratios 0.69–0.99 in §3 are not a v7 rule;
  t14 v7 sits at the top of that range). A diag that lands near cap
  therefore implies a prod slot of similar size, not a cheap tail.
- **Full t14 halving slot, all-in:** diag attempt1 1800s (cap,
  censored) + diag retry1 ≤694s + prod attempt1 ~34s (death) +
  prod retry1 ~681s + verifiers ~2s ≈ **3211s (~54 min)** to a
  landed, verified prod — vs §3's ~1250–1650s central slot budget
  for toy+calib+diag alone. The two failure taxes (overshoot-N cap
  expiry, parent-run death) together cost ~1834s, more than the
  entire successful diag+prod path (≤1375s). Future slot budgets
  should price those taxes explicitly or eliminate their causes;
  the clean-path cost is no longer the dominant term.

### Friction (swarm43)

- **Three clocks, three answers, again:** 681s (NOTE timer), 700s
  (START→verifier START), 708s (START→mtime incl. NOTE). §4/§5's
  footer fix (`END <ts> wall=<s>s exit=<n>` by the launching shell)
  is still unimplemented and this row needed forensic reconciliation
  because of it. The verifier log, by contrast, is exact (~1s) —
  START header + immediate mtime, no NOTE append.
- **NOTE appends keep polluting mtime** (diag attempt1 +44s, prod
  attempt1 +165s, prod retry1 +~27s past implied tree end). If
  NOTEs must go in-log, the footer line should be written *before*
  any NOTE, or NOTEs should go to a sidecar. Until then every
  ledger row must state which clock it used — this one does.
- Positive: prod retry1 was main-held foreground at unchanged
  N/caps after the attempt1 death and landed first try — the
  §5 contingency (death-retry at same caps, no extension) worked
  as priced. Keep that as the default recovery, not cap raises.

## 7. t15 attempt1 death + retry1 EXIT:4 (swarm45 10/10, 2026-12-20)

Extraction from log timestamps only (START header → mtime, §0 method;
no CAS/Lean/git run by author). All rows GRH-conditional,
Stage1-not-trueAnn, diag-not-prod; s=kerDim=5, e=29, T=68. No diag
RESULT landed in either attempt — no cond2/Lmax/prod-Np claim exists
for t15 from these logs.

| attempt | N | START (UTC) | wall START→mtime | exit | note |
|---|---:|---|---:|---|---|
| toy v7 attempt1 | 190 | 14:11:34Z | 41.4s (runtime 40.676s) | 0 | RESULT pass=1 |
| calib v7 attempt1 | 190 | 14:12:15Z | 40.4s (runtime 39.690s) | 0 | RESULT calib=1 |
| diag v7 attempt1 | 3460 | 14:12:55Z | 108.7s to last write (mtime 14:14:43.70Z) | — none | **death**: 38 lines, no RESULT/EXIT/FAIL; last line depth0 rep8 halve input (deg_a=2, loss_from_N=1). Censored — prices nothing except the slot burned. Retry1 header names the cause `dead-no-RESULT-no-EXIT-runtime-restart` |
| toy v7 retry1 | 190 | 14:15:32Z | 40.5s (runtime 39.632s) | 0 | RESULT pass=1; repeat of landed attempt1 toy |
| calib v7 retry1 | 190 | 14:16:12Z | 40.5s (runtime 39.810s) | 0 | RESULT calib=1; repeat of landed attempt1 calib |
| diag v7 retry1 | 3460 | 14:16:52Z | **409.6s** (mtime 14:23:41.64Z) | **4** | **abort, not completion** (§0): FAIL halve rep32 depth1 path=root/D0, input min_abs_prec=743 loss_from_N=2717; deg_w=14 half candidate min_abs_prec=-564 < T=68, loss_from_N=4024 > loss_budget=3392; 114 lines, no RESULT/export. Time-to-abort at N3460 only; time-to-complete unknown and >409.6s |

Logs: `halving_t15_{toy,calib}_v7_20261220.log`,
`halving_t15_diag_v7_n3460_20261220.log`,
`halving_t15_{toy,calib}_v7_retry1_20261220.log`,
`halving_t15_diag_v7_n3460_retry1_20261220.log`
(chain: `t15_chain_retry1.sh`).

### Reading

- **Slot burned, no diag landed:** attempt1 190.5s
  (41.4+40.4+108.7) + retry1 490.6s (40.5+40.5+409.6) =
  **681.1s**, of which the two diag attempts are 518.3s with zero
  RESULT. Death-to-retry gap was short (diag attempt1 last write
  14:14:43Z → retry1 toy START 14:15:32Z, 49s) — recovery latency
  is not the tax; re-running the chain is.
- **Toy/calib cost jumped an order of magnitude vs the t12 anchor:**
  ~40s each at N190/e29 vs t12 7.2s/8.2s at N160/e23 (§1) and the
  §3-style ~1.27×/e-step extrapolation (~19–21s predicted for t14).
  t15 toy+calib ≈ 81s per chain pass — no longer negligible
  overhead, and it is paid *again* on every death-retry (below).
  Cap 600s is still not a constraint; slot budgeting is.
- **EXIT:4 at depth1, 409.6s:** the aborting node is early in the
  tree (depth1 of an expected depth4, §1/§5 pattern) yet already
  cost 0.59× the full t14 diag retry1 wall (≤694s at N2800).
  Per §0/§1 (t11 inversion: completion 2.2× abort at same N), a
  completed t15 tree at N3460 would plausibly cost well over
  409.6s — do not price any t15 rerun off 409.6s as if it were a
  completion, and do not average it with EXIT:0 rows.
- **N3460 was undersized for this tree, opposite failure to t14:**
  t14 diag overshot N (6680, cap-expired, repriced down to 2800,
  §5); t15 retry1 exhausted precision at N3460 (loss 4024 vs
  budget 3392, min_abs_prec −564 vs floor 68) and the FAIL line's
  own remedy is rerun whole tree at higher N (ladder N+=40, max 2,
  no resume across N, no tolerance widening). Any higher-N rerun
  inherits §5's steep N-sensitivity on top of a >409.6s censored
  base — price it as a fresh slot decision, not a cheap retry.
  This ledger authorises no rerun and sets no N.

### Friction (swarm45)

- **Death-retry re-pays landed gates:** attempt1 toy/calib had
  already landed EXIT:0, yet retry1 re-ran both (~81s, 12% of the
  681.1s burned) because the chain script gates diag on its own
  toy/calib EXIT:0 in the same pass. At t6–t12 toy/calib prices
  (~1–9s) this was invisible; at t15's ~40s each it is a real
  tax. Smallest fix: chain accepts a prior landed toy/calib log
  (same driver/input sha256 — both attempts already record
  identical `stoll_halving_v7.py`/`t15_selmer_fast_v3.json`
  hashes) as satisfying the gate, re-running only the dead step.
- **Parent/runtime death recurred again** (diag attempt1, 108.7s
  in, no EXIT) — same named mode as t12 (§1/§4) and t14 prod
  attempt1 (§5), now also under IN-RUN main-held headers with a
  runtime restart. Three curves, same failure: the death-retry
  contingency in slot budgets (§5) is mandatory, and the
  heartbeat/footer fix (§4) is still the unimplemented remedy.
  Note attempt1 headers show 185–260Mi free / swap in use vs
  retry1's ~0.75–1.0Gi free / swap empty — logs record the
  difference but cannot attribute the death to it; do not quote
  memory pressure as cause without a heartbeat/OOM record.
- **No END footer, again:** every wall above is START→mtime
  forensics (§0/§4/§6). Retry1 diag is the clean case (EXIT:4 is
  the last line, mtime plausibly end-of-run); attempt1 diag's
  108.7s is last-write, not death time — actual death could be
  anywhere in [108.7s, 157s] (bounded by retry1 toy START).
  One footer line would have made all six rows exact.

## 8. t11 prod landed (swarm48 9/10, 2026-12-20)

Extraction from log timestamps only (§0 method; no CAS/Lean/git run by
author). GRH-conditional, Stage1-not-trueAnn; claim exactly as logged.
Supersedes §1's t11 table, which had diag only — t11 now has a prod
row and a verified export.

| attempt | N | START (UTC) | wall | exit | note |
|---|---:|---|---:|---|---|
| prod v7 | 4030 | 14:38:24Z | **~430s** (main-timed figure; START→export mtime 14:45:35.10Z = 431.1s; START→log mtime 14:45:46.01Z = 442.0s incl. LOSSCHECK/REPRO appends) | 0 | RESULT cond2=1 depth4 \|Y\|=4 stable=1, pair 4030/4040, constancy=mod4 calib=1 GRH=1 isoUsed=0; LOSSCHECK Lmax=3957 (diag 3958, Δ=1), cert_nodes=30 cert_min=90, depth4 min_abs_prec=83 ≥ floor 52; REPRO Y_equal=True acceptance overall=True excluded=[]; export `stoll_q_t11_export.json` sha256 e0eef35b… |
| Q-verifier (prod export) | — | — (no START header) | unmeasured (log mtime 14:45:46.12Z, 0.12s after prod log mtime — see friction) | VERIFY_EXIT:0 | RESULT ok=1 cond2=1 claimed=1 excluded=0 consistent=1 rankSigma=4 |

Logs: `halving_t11_prod_v7_n4030_20261220.log`,
`stoll_q_t11_prod_v7_verify_20261220.log`.

### Reading

- **Prod/diag wall ratio 430/456 = 0.94 at N ratio 4030/4200 = 0.96**
  (§1 diag v7 456.0s@4200). Second v7 data point for §6's rule
  (t14: prod 681s vs diag ≤694s, ratio 0.98 at N ratio 0.90):
  **budget prod = diag actual, no N discount** now holds on two
  curves. The v6-era prod/diag ratios 0.69–0.99 (§3) should not be
  used for v7 slot pricing; both v7 points sit at the top of that
  range, and neither shows the steep N-sensitivity of the t14 diag
  pair (§5) at these near-unity N ratios — that sensitivity is a
  large-N-ratio effect, not a per-unit-N discount to bank on.
- **Cap headroom:** ~430s vs cap1800/gp-timeout600 in the START
  header — landed at 0.24× cap, caps not extended, no death-retry
  needed (first prod attempt; contrast t14 prod attempt1 death §5,
  t15 diag death §7). Clean-path t11 halving total, diag+prod+
  verifiers ≈ 456+430+~2 ≈ **888s**, with the failure taxes that
  dominated t14 (§6: ~1834s) absent here.
- **Lmax reproduced:** prod 3957 vs diag 3958 — the diag-priced Np
  (4030 = diag Lmax + floor 52 + headroom, per queue sheet) was
  right-sized, neither t14-style overshoot (§5) nor t15-style
  precision exhaustion (§7). Right-sized N from a landed diag
  Lmax remains the cheapest slot discipline on record.

### Friction (swarm48)

- **Verifier log has no START header** — only input hashes, CMD,
  RESULT, VERIFY_EXIT. Its wall is therefore unmeasured; the
  0.12s gap between prod-log mtime and verifier-log mtime bounds
  verifier+append together only if the prod log's last append
  (REPRO) preceded verifier launch, which the logs do not state.
  Prior verifier rows (~1s, §5/§6) make "~1s overhead" plausible
  but this row cannot prove it. Smallest fix, same as §4: START
  header (already convention for tree logs) on verifier logs too,
  plus the still-unimplemented `END <ts> wall=<s>s exit=<n>` footer.
- **Three clocks again, smaller spread:** ~430s (main timer),
  431.1s (START→export mtime), 442.0s (START→log mtime incl.
  LOSSCHECK/REPRO appends, ~11s tail). The export-mtime clock is
  the tightest log-only bound and agrees with the main timer to
  ~1s — quote ~430s, never 442s, as prod tree cost; the 11s tail
  is append overhead, not tree. If LOSSCHECK/REPRO must live
  in-log, §6's rule applies: footer before appends, or sidecar.
- Positive: memGate=PASS header (avail=1843Mi vs reqFree=300Mi)
  and first-try landing under the death-retry contingency (§5)
  unspent — the contingency stays in budgets, but t11 shows the
  clean path is achievable when N is diag-priced and the slot is
  main-held.
