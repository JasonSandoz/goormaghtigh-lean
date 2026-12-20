# CAS queue — 2026-12-19 13:05 PST (H2 critical path)

Supersedes ordering in `cas_queue_plan.md`, `cas_queue_next.md`,
and `cas_queue_reorder_1137.md` where they conflict. Slot rules
unchanged: one heavy CAS job at a time, pre-flight `free -h`,
script sha256 + env in log, `timeout` + RESULT/EXIT recorded,
verifier inside the slot, STATUS/OBLIGATIONS same turn. No Magma.
Nothing committed/pushed (Jason: leave uncommitted until both
walls finished). H2 OPEN.

## 1. State at 13:05

- **C13 full bnfcertify EXPIRED** EXIT:124, >1h at deg 25.
  C13 GRH-CONDITIONAL. No extension/rerun; quotient certify only,
  after C13 matrix (Q4b below).
- **Q1 C7 Selmer export FAILED three ways, s=1 not computed:**
  v1 beta span 2/6 (valuation filter killed infinity-disk
  candidates — bug, diagnosed `c7_beta_span_diagnosis.md`);
  v2 killed by runtime restart mid-beta; v3 Patch A timed out
  1800 s still at span 2/6 — `nfhilbert` per candidate is the
  bottleneck (thousands of calls, wild-ramified local structure
  rebuilt per pair; `nfhilbert_speed.md`).
- **Fast local-rows design ready** (`selmer_local_rows_fast.md`):
  coordinates once per generator/candidate (idealstar/ideallog at
  v=2, explicit valuation+Legendre at odd v), Gram matrix H_v
  once per place, rows/isotropy/span by F2 dot product. Export
  shape unchanged; provenance additive so verifier recomputes
  rows in Python.
- **t=20/21 Branch A CLOSED modulo assembly wiring:**
  constA=202/100 bridge_full EXIT:0 (y<1,800,000 / y<12,800) +
  finite certificate `h2_t20_t21_finite.lean` EXIT:0 (101 s,
  19/24 survivors). Gates G1–G3 of the 11:37 reorder all met:
  **t=20 ECM C70, t=20/21 Selmer, t=21 deg-41 bnfinit/quotient,
  t=20/21 Coleman are DELETED from the queue**, not parked.
- C7 Coleman: S-centred exact valuation v3(F_alpha(P))=m clears
  endgame disk; remaining gate = one named primitive row
  A(2) mod 3 != 0 + Selmer s=1. t=13/19 per-t row empirical
  (dim Ann bound does not imply row exists).

## 2. Queue (serial, in order)

| # | Slot | Cap | Gate / stop rule |
|---|---|---|---|
| 1 | Implement fast local rows in C7 exporter + toy t=3 three-mode check (legacy/fast/idealstar identical matrix) | light | Toy mismatch = stop, fix before any real-curve run. Legacy nfhilbert path kept behind flag. |
| 2 | **Q1' C7 Selmer export rerun + verifier** | 1800 s | PASS = spans 6/2/2/3, M rank 17, ker=1=<d0>, sigma rank 15/15, cond1=1, g0ok=1, verifier PASS. Any fail stops queue for diagnosis — C13/C19 spend does not start on uncalibrated pipeline. Spot-check >=2 rows vs legacy nfhilbert in-slot. |
| 3 | Sage log D0 + alpha gate t=13, then t=19 (`sage_logD0_t13_t19_plan.md`, prec 10, log-only) | 1800 s / 3600 s | Named gate_row with A(2) mod 3 != 0, saturation guards green; all-rows-zero + guards = definitive gate fail at that t, record + fallback. Stage-1 pass is necessary-not-sufficient until Ann intersection. |
| 4 | Q2 t4/t5 exploratory exports (fast rows), canonical only on threshold | 1800 s each | ker<=1 / ker<=2; t5 ker=1 = stop-and-diagnose (zero slack). |
| 5 | Q4 C13 export (GRH-labelled, 269 audit in-script, fast rows) + verifier | 3600 s | ker<=10 after 269 audit, d0 in ker, cond1 recorded either way. 269 audit fail = enlarged-S variant auto-runs, logged. |
| 6 | Q4b C13 quotient certify `bnfcertify(bnf,1)`, one attempt | 3600 s | =1 upgrades class-group label only (units uncertified). Expiry = GRH label indefinite; longer certify is Jason-level decision with two expiries in hand. |
| 7 | Q5 C19 export (GRH-labelled) + verifier, then Q5b quotient-first | 3600 s each | ker<=16, cond1 recorded. No full certify queued at deg 37. |
| 8 | Q6 t3 (genus 2, p=13 sieve+Coleman calibration) | 1800 s | Cheap Coleman calibration; gates G1-G6 in pipeline draft. |
| 9 | Q7 t8 Branch A pilot export + verifier | 3600 s | Zero-slack prior: ker<=5 pass, ker=6 marginal (mu-restriction/Stoll-on-Sel^A first), ker>6 stop/diagnose. Pilot outcome sets Branch A prior. |
| 10 | Branch A: t10 -> t11 -> t14 | 3600 s each | Same marginal-ker fallback ladder; exploratory export before threshold assertion. |
| 11 | **t18 first among 3|t** (worst Branch A curve: F(18)<0, no height bound, deg 35, wild-3), then t17, t16 | 3600 s each | Certify not a plan at deg>=35; labelled + Stoll. t17 root-disc hardest bnfinit — Stoll primary. |
| 12 | 3|t remainder: t6, t9, t12, t15 (p=5 Coleman; t12 Exact-3-shaped, t15 p=11 backup) | 3600 s each | Symbolic c3 resolved per curve before export. |
| 13 | Generator search only where cond1 fails (parity-aware: C13 +1 class forces r=3, C19 +4 forces r=6 but 5th still needed) | gated | No search spend where Stoll cond1 passes. |
| 14 | Coleman production per curve, Selmer-gated | gated | Named primitive row + A(2)-type gate per disk/centre; Frobenius cache per (t,p,prec,model) in one long-lived Sage process. |

## 3. Standing rules

- **Never stop:** next slot launches on integration of previous;
  swarm (10 agents, disjoint scopes) runs design/audit in
  parallel, but no agent runs Lean checks or heavy CAS.
- Lean checks serialized, main agent only, smallest first;
  import only what is needed from Mathlib.
- GRH labels never hand-upgraded; export provenance flags are
  load-bearing (fake-Selmer naming collision: repo Sel_fake !=
  Bruin-Stoll Sel_fake^(2)).
- Marginal ker=t-2 is not a pass: mu-restriction + Sigma_3 +
  Stoll on Sel^A before generator search; restricted kernel
  never quoted as Selmer dimension (does not bound rank).
- Freed t=20/21 capacity absorbs expiries + t18; do not
  backfill with deg>=35 full certify.
- Every slot outcome updates STATUS/plan/README/OBLIGATIONS
  same turn; RESULT/EXIT quoted verbatim, stage reached and
  not-computed items named.

## Friction footer

- Trouble: Q1 burned three slots (~21 min + restart + 1800 s)
  before nfhilbert call-count x per-call price at deg 13/e=13
  was budgeted; candidate-family fix (Patch A) was correct but
  irrelevant while pairing cost dominated. Repeat of the
  pre-run-gate footer class.
- Rule: exporter/CAS briefs state the finite space local rows
  factor through, call-count formula, and measured per-call
  price at target degree/ramification BEFORE launch; a slot
  whose estimate exceeds its cap is redesigned, not launched.
  Timing via getwalltime(), GP version recorded (2.15.4
  production vs 2.17.4 Sage-env discrepancy flagged).
- Expected effect: Q1' measures fast-row cost once at C7;
  C13/C19/Branch A slots inherit a priced template instead of
  rediscovering the bottleneck per curve.
