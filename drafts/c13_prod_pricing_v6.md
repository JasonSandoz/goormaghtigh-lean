# C13 halving production pricing v6 — diag/prod ladder from t6/t8 loss scaling

Date: 2026-12-20 (PST). Scope: this file only (H2 swarm13 8/10).
No Lean, no git, no heavy CAS, **no run in this slot**, nothing
committed/pushed/submitted. Sources read verbatim:
`drafts/halving_t6_diag_v6_n600_20261220.log`,
`drafts/halving_t6_prod_v6_n610_20261220.log`,
`drafts/halving_t8_diag_v6_n1400_20261220.log` (+ n600–n1200 diag
logs), `drafts/halving_t8_prod_v6_n1280_20261220.log`,
`drafts/c13_halving_runbook.md`, `drafts/c13_cond2_next.md`,
`drafts/halving_guard_repricing.md`, `drafts/halving_diag_analysis.md`,
`drafts/stoll_q_c13_20261219{,_n170}.log`, driver CLI in
`drafts/stoll_halving.py` (v6, sha256
`82e9b5ec2851432616694f10a9c9dd0a21fc7c1c411751a17dca303e3390e7bd`
at writing; re-pin at run time, §4).

## 0. Verdict: priced contingency, not a needed rerun

C13 cond2 is **already done and verified** under driver v4:
`RESULT stoll_q t=13 s=2 cond2=1 tag=q_computed depth=1 |Y|=4
N=170/180 stable=1 constancy=mod8 calib=1 GRH=1 isoUsed=0`,
`EXIT:0`, runtime 245.2 s, export
`drafts/stoll_q_c13_export.json` (sha256
`c2b3d040cc1e818aa483c22c2e8073777bcfe346b996c5ccb5e5c86275ea1aa3`),
independent Q-verifier `consistent=1 cond2=1 ok=1 EXIT:0`
(`c13_cond2_next.md` §1). Nothing in the t6/t8 v6 losses
invalidates that export: different curve, disk, reps, depth (§2).

This sheet prices the **contingency** v6 rerun, triggered only by
(a) kernel/testCoeffs changing (enlarged-S 269 run or GRH-δ work
changing the basis — `c13_cond2_next.md` §3), or (b) a main-agent
decision to revalidate under v6. If neither trigger fires, spend
no CAS slot. Pre-registered price (§3): **diag N=220 first**
(no-PASS-claim), then **prod Np = max(170, 10·ceil((75+Lmax)/10))**
from the diag-measured `Lmax`; on the v4 loss evidence
(`73 ≤ Lmax ≤ 110`) that is **Np ∈ [170, 190]**, i.e. expected
prod pair **170/180 to 190/200** — not the four-digit N a naive
t-scaling suggests (§2.3, stress bound only, not authorised).

## 1. Measured loss anchors (exact)

Loss `L = loss_from_N = max(0, N − min_abs_prec)` over NODE lines
(all stages: pairing / pairing_result / halve / double). Trust
floor `T = 2e+10`, `e = 2t−1`; prod rule observed at t6/t8:
`Np = ceil10(T + Lmax + margin)`, margin 11 (t6) / 15 (t8).

| curve | g=t−1 | e | T | s | reps (v₂) | depth | diag N | Lmax | prod N |
|---|---|---|---|---|---|---|---|---|---|
| t6 | 5 | 11 | 32 | 3 | 4..32 step4 (v₂≤5) | 4 | 600 | **567** | 610 (=32+567+11) |
| t8 | 7 | 15 | 40 | 3 | 4..32 step4 (v₂≤5) | 4 | 1400 | **1225** | 1280 (=40+1225+15) |
| C13 (v4) | 12 | 25 | 60 | 2 | 4,12,20,28 (all v₂=2) | 1 | — | **73 ≤ Lmax ≤ 110** | 170 (validated) |

Per-depth Lmax (worst rep = 32 in both v6 trees; terminal depth
is pairing-only, the binding node is the depth-3 `double`):

| depth | 0 | 1 | 2 | 3 | 4 (terminal) |
|---|---|---|---|---|---|
| t6 Lmax | 82 | 333 | 471 | **567** | 508 |
| t8 Lmax | 114 | 627 | 917 | **1225** | 1044 |
| t8−t6 increment/depth step | — | +513 (d0→d1) | +290 | +308 | — |

C13 v4 loss evidence: N=130 refused pre-pairing at depth 1,
rep y=28, `min_abs_prec=57 < T=60`, `loss_from_N=73`, `EXIT:4`
(no pairing consumed); ladder N=170 passed, so `Lmax ≤ 170−60 =
110`. The v4 log has no NODE lines, so exact C13 `Lmax` is
**unmeasured** — measuring it is the diag rung's whole job.
Provenance travelling with every C13 number: GRH-conditional
ambient (bnfcertify full+quotient `EXIT:124 @3600s`, do not rerun
without Jason machine commitment), `isoUsed=0`, `[269]`
completeness open (kernel-pass half discharged exactly),
B2a/S1a/Cor 3.2 labels. Halving copies flags, never upgrades.

## 2. Loss scaling: what transfers to C13 and what does not

### 2.1 Depth and v₂(rep) are the expensive axes — C13 is cheap on both

t6/t8 Lmax is set by rep 32 (v₂=5) at depth 3 of a depth-4 tree.
Loss is v₂-driven, not rep-magnitude-driven
(`halving_diag_analysis.md` §0.1: depth-0 half loss exactly
`15+14(v₂−2)` at t6). The v₂=2 slice (rep 4, C13-like) is tiny:
Lmax 21 (t6) / 27 (t8), tree terminal at depth 1 for that rep.
C13 reps 4,12,20,28 are **all v₂=2** (disk y≡4 mod 8, Branch B —
never Branch A reps/disk), s=2 (vs 3), observed depth 1.
So the t6/t8 headline losses price a tree C13 does not have.

### 2.2 But v₂-only scaling underpredicts C13 — its own anchor dominates

Extrapolating the v₂=2 slice in g (21→27, slope 3/g) predicts
L≈42 at g=12; C13 already measured L=73 at depth 1. Genus/deg_a
(=12), e=25, pairing length 27, and the odd part of the rep all
matter beyond v₂. **Rule: C13's own 73 ≤ Lmax ≤ 110 anchor
outranks every t6/t8-derived prediction for the depth-1 tree.**
t6/t8 scaling is used only to size escalation steps if depth
unexpectedly grows (§3.3) and as a stress bound (§2.3).

### 2.3 Stress bound (not a price, not authorised)

If C13 hypothetically had a rep-32-like v₂=5, depth-4 tree:
Lmax ratio t8/t6 = 1225/567 = 2.16 at g ratio 1.4. Linear-in-g
through (5,567),(7,1225): slope 329/g ⇒ L(g=12) ≈ 2870.
Power law `L ∝ g^2.29` ⇒ L ≈ 4208. Prod N would be ≈2945–4283
at deg 25 — a different machine commitment entirely.
**Pre-registered refusal:** do not jump to any such N. That
scenario contradicts reps/s/depth on record; if a diag ever
shows depth ≥3, stop and reprice from logged per-depth loss
with a Jason machine-commitment decision, exactly as certify
caps are handled. No rung below exceeds N=1420, and reaching
even that requires the §3.3 gates.

### 2.4 Escalation step size from t8 increments

Per extra revealed depth, t8 Lmax grew +290 (d1→d2), +308
(d2→d3). Scaled by g ratio 12/7: +497, +528. Rounded up with
margin: **one escalation step = +600 in N per newly revealed
depth**. This is deliberately coarse (diag rungs measure, prod
rung is exact); finer steps (the old +40 ladder) would burn
deg-25 GP batches re-discovering one depth at a time — t8
needed 600→800→1000→1200→1400, five diag rungs, before Lmax
was visible. C13 diag starts high enough to see the whole
expected tree in one rung instead.

## 3. Pre-registered ladder (exact; main-agent CAS slot only)

Standing caps discipline: one heavy CAS job at a time, no
concurrent Selmer/certify/Lean; Lean serialized main-only (not
in this slot); missing RESULT line = failure regardless of
EXIT; cap expiry = record + diagnose, never silently extend
(beyond-cap = Jason decision); whole tree rerun per rung, no
resume across N, never widen tolerance/trust floor. Log free
memory + sha256 of driver/helper/Selmer JSON in each START
header (t6/t8 prod ran at ~390 Mi available; no numeric memory
gate is invented here — main agent defers if another heavy job
holds the machine). Helper is the **fast** helper
`drafts/stoll_halving_hilbert_fast.gp` (zero nfhilbert; the
non-fast helper already blew the 600 s cap at C13 deg 25,
`pari_20261219_halving_gp_calib_c13.log` — do not inherit the
runbook's non-fast default). GP binary is pinned inside the
driver (`~/miniforge3/envs/sage/bin/gp`); never bare `gp`.
Filenames below carry the writing date; if the run date
differs, use the actual date and record it, do not backdate.
No `--force`, no `--allow-partition-union`, no
`--validation-only` (C7-only tag) on any C13 rung; the v4
export is never overwritten.

### 3.0 Gate G0 — pins + toy + calibration (before any tree)

Pins (STOP if any differs; a changed Selmer sha voids §1):
Selmer `drafts/c13_selmer_export.json` sha256
`b7140d9146aeb5c4212e2a4f5d2faf2af98e95d38ef09ae69006192fafd5967e`
(s=2, kerDim=2, kerSigmaDim=0, rankSigma=2, sigmaD0_nonzero=1,
cond1=1; if trigger (a) changed the kernel, re-pin the new
JSON and re-derive excluded col0/col1 before G0 — this sheet's
vectors are then void). Driver/helper sha256 recorded, not
asserted stale. Output/log files absent.

```sh
timeout 600 python3 drafts/stoll_halving.py --toy-batch --t 13 \
  --selmer-json drafts/c13_selmer_export.json --N 220 --guard 10 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  --d0-a 0,1 --d0-b 1
timeout 600 python3 drafts/stoll_halving.py --calibration-only --t 13 \
  --selmer-json drafts/c13_selmer_export.json \
  --disk-mod 8 --disk-residue 4 --disk-reps 4,12,20,28 \
  --N 220 --guard 10 --depth-cap 40 --branch B --sqrt-sign 1 \
  --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300
```

Gates: toy `RESULT … mu1_zero=1 mu_minus_z_sigmaD0=1 pass=1`
+ EXIT:0; calibration `calib=1` (vec(i(P₄))=vec(D0)=σ(d0),
vec(i(P₄)+D0)=0, length 27) + EXIT:0. Either failure = stop
curve, diagnose normalisation/helper; no tree, no N change
fixes a calibration failure. Record wall times (they are the
deg-25 per-batch price; v4 full run was 245.2 s at N=170/180).

### 3.1 Rung D1 — diagnostic N=220 (no-PASS-claim)

N=220 ⇒ loss budget 160 = 1.45× the v4 upper bound Lmax≤110,
so the full depth-1 tree's Lmax is measured with headroom in
one rung; internal stability pair 220/230. Whole-run cap
1800 s, per-batch `--gp-timeout 600` (v4 precedent; hang-guard,
not a budget to spend).

```sh
timeout 1800 python3 drafts/stoll_halving.py \
  --t 13 --selmer-json drafts/c13_selmer_export.json \
  --disk-mod 8 --disk-residue 4 --disk-reps 4,12,20,28 \
  --N 220 --guard 10 --depth-cap 40 \
  --branch B --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 600 \
  --output drafts/stoll_q_c13_diag_v6_n220_export.json \
  > drafts/halving_c13_diag_v6_n220_20261220.log 2>&1; \
  echo "EXIT:$?" >> drafts/halving_c13_diag_v6_n220_20261220.log
```

START header (written before launch, same log): `START C13
DIAGNOSTIC v6 N220 cap1800 gp-timeout600 <UTC> L73-110@v4
depth1 no-PASS-claim` + free memory + sha256 pins.
Expected preflight: `t=13 s=2 kerDim=2 kerSigmaDim=0
rankSigma=2 sigmaD0_nonzero=1 mode=tree cond2_tag=q_computed
N=220 floor=60 reps=[4, 12, 20, 28]`, trust floor `T=60
loss_budget=160`. Any preflight mismatch = stop before tree.

D1 success gate (all): RESULT line present, EXIT:0,
`cond2=1 depth=1 |Y|=4 N=220/230 stable=1 constancy=mod8
calib=1 GRH=1 isoUsed=0` (`GRH=unknown` = provenance break,
stop — unlike t6/t8, C13 must print GRH=1); excluded col0/col1
absent from Y; if Selmer unchanged, Y identical to the v4 Y
(`0`, σ(d0), v, v+σ(d0) in `c13_cond2_next.md` §1) — a
different Y on identical inputs is a finding, stop and
diagnose, do not prod. Then compute `Lmax` = max NODE
`loss_from_N` over the whole log (incl. `double` stage) and
per-depth Lmax; record both in the log tail / status sheet.
Diag export is labelled diag in all quoting (pre-registered
no-PASS-claim), even though the driver tag reads q_computed —
same convention as t8 diag N=1400.

### 3.2 Rung P1 — production at priced Np

```
Np = max(170, 10·ceil((75 + Lmax)/10))     # T=60 + margin 15, ceil10
```

(75 = T + 15, the t8 margin; floor 170 because 170/180 is
already validated — pricing below it saves nothing and
re-opens the N=130 refusal regime.) Worked: Lmax=73⇒Np=170;
95⇒170; 96⇒180; 110⇒190; 145⇒220. If formula gives Np>220,
D1's budget was too tight to trust the margin — do not prod;
go to §3.3 reprice instead. Same command as D1 with `--N <Np>`,
output `drafts/stoll_q_c13_prod_v6_export.json`, log
`drafts/halving_c13_prod_v6_n<Np>_20261220.log`, START header
`START C13 PRODUCTION halving v6 N<Np> cap1800 Lmax<Lmax>@220diag
T60`, same caps (1800/600), depth-cap 40 (FAIL cap, never
raised to force a pass).

P1 success gate (all): RESULT + EXIT:0 with `cond2=1 depth=1
|Y|=4 N=<Np>/<Np+10> stable=1 constancy=mod8 calib=1 GRH=1
isoUsed=0`; NODE Lmax at prod equals diag Lmax (loss is
N-independent — t6: 567 at both 600 and 610; t8: 1225 at both
1400 and 1280; a changed Lmax = stop, precision story broken);
then verifier in the same slot:

```sh
python3 drafts/stoll_q_verifier.py \
  drafts/stoll_q_c13_prod_v6_export.json drafts/c13_selmer_export.json \
  > drafts/stoll_q_c13_prod_v6_verify.log 2>&1; \
  echo "VERIFY_EXIT:$?" >> drafts/stoll_q_c13_prod_v6_verify.log
```

Gate: `RESULT stoll_q_verifier t=13 s=2 rankSigma=2 cond2=1
claimed=1 excluded=0 consistent=1 ok=1`, VERIFY_EXIT:0.
Acceptance bundle = verifier PASS + calib + N/N+10 stability;
no single leg suffices. Claim allowed then, and only then:
"C13 cond2 q_computed PASS (v6 prod), depth 1, |Y|=4,
N=<Np>/<Np+10> stable, verifier ok=1 — GRH-conditional, [269]
completeness open, B2a/S1a/Cor 3.2 labels stand." Never
"C13/Branch B/H2 closed" from this rung.

### 3.3 Escalation (only on precision/depth surprise; max 2 rungs)

Trigger: D1 (or P1) EXIT:4 trust-floor / PrecisionExhausted /
halve-no-verified-half with pairing vector 0, **or** RESULT
depth ≥2. (Calibration FAIL, constancy FAIL exit 3, cond2=0
inclusion, GP-helper FAIL, instability N vs N+10 are *not*
escalation triggers: stop and diagnose / route per
`c13_halving_runbook.md` §6 — inclusion cond2=0 is a genuine
outcome: recheck calib + precision once at N+20, then Route B
generator search; constancy FAIL needs a briefed subdivision
decision, never same-slot `--allow-partition-union`.)

- **E1: N=820** (=220+600, §2.4), diag labelling, same
  command/caps/output pattern (`…_diag_v6_n820_…`). Gate to
  climb: E1 log must show the tree advanced ≥1 depth past the
  D1 abort node and per-depth Lmax recorded. If E1 completes:
  prod from its Lmax by the §3.2 formula (floor 170 dropped —
  Np will exceed it), same P1 gates, Lmax-equality check
  against E1.
- **E2: N=1420** (=820+600) only if E1 aborted on precision
  at a strictly deeper depth than D1 **and** the observed
  L increment per depth ≤600 (scaling model holding). If E1
  aborted at the same depth/node, or increment >600, or depth
  ≥3 appears: **stop, no E2** — reprice from logged per-depth
  loss; anything beyond N=1420 (incl. the §2.3 stress range)
  is a Jason machine-commitment decision, not a ladder rung.
- Hard stops at every rung: depth-cap 40 hit (record partial
  path, Y never truncated/reconstructed by hand); cap expiry
  1800 s or gp-timeout 600 s (record + diagnose, no silent
  extend, no rerun at same N without a named cause — cf. t8
  prod truncation/restart, which was logged as RESTART with
  cause); both-cosets-divisible / half-not-doubling /
  pairing-homomorphism FAIL (code/declaration bug until proven
  otherwise, N does not fix it).

Worst-case authorised spend: G0 ≤1200 s + D1 1800 s + P1
1800 s (+ verifier, light); escalation path adds ≤3600 s.
Expected spend on v4 evidence: G0 + D1 + P1 only, each rung
≈ v4's 245 s scale, well under caps.

## 4. Run-time unknowns (none may be guessed)

1. Exact C13 Lmax under v6 (73–110 bracket from v4; D1 measures).
2. Whether v6 tree depth/Y reproduce v4 exactly on unchanged
   Selmer (expected; mismatch = finding, §3.1 gate).
3. Deg-25 GP per-batch price at N=220+ (G0 wall times measure;
   caps are precedent-based hang-guards until then).
4. If trigger (a) fired: new Selmer sha, s, excluded vectors,
   depth — all re-pinned before G0; §1/§3 numbers void until then.
5. Driver/helper sha at run time (record in START; this sheet's
   driver sha is writing-time only).

## Friction footer

- Trouble: three incompatible-looking C13 prices coexist —
  runbook formula (N=130/170/220 by unmeasured C7 loss, now
  historical), v4 measured bracket (73≤Lmax≤110, depth 1), and
  t6/t8 v6 headline losses (567/1225) that naively scale to
  N≈3000–4300 at g=12. The reconciliation is that loss prices
  (v₂, depth, g) jointly and C13 is minimal on the first two;
  quoting any one number without its (reps, depth) is how the
  next agent re-derives a four-digit N or re-runs a finished
  curve. Also: v4 C13 log has no NODE lines, so its exact Lmax
  — the one number prod pricing needs — was never recorded.
- Guessed: margin 15 (t8's, over t6's 11) and escalation step
  +600 (t8 increments ×12/7, rounded up) are judgement, stated
  as such; diag N=220 is 1.45× the v4 Lmax upper bound, not a
  derived optimum. No other numbers guessed; unknowns in §4.
- Rule: every halving log, diag or prod, records NODE Lmax +
  per-depth Lmax in its tail (driver already emits NODE lines
  in v6 — the main agent greps and appends the summary before
  quoting the run), and every pricing sheet states (reps v₂,
  depth, s) next to any loss it transfers across curves.
  Expected effect: prod N is one formula substitution, never a
  re-derivation; finished curves are not re-priced as open.
