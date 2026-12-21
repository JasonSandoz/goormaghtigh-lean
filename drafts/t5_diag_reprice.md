# t5 diag reprice — N=460/500/590 all EXIT:4, next diag N=1400 (swarm15 7/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. Sources:
`drafts/halving_t5_diag_v6_n{460,500,590}_20261220.log` (all
EXIT:4, no RESULT, no cond2 claim), `drafts/halving_t5_calib_v6_20261220.log`
(calib=1 EXIT:0), `drafts/t5_halving_queue.md` §1 (pricing +
rerun rule), `drafts/t5_disk_pin.md` (disk), t6 comparator
`drafts/halving_t6_diag_v6_n600_20261220.log` /
`halving_t6_prod_v6_n610_20261220.log` (cond2=1, depth=4, |Y|=4,
Lmax=567). Driver in all t5 logs: sha256 `82e9b5ec…e7bd`;
Selmer JSON `61e42358…54b`; preflight `t=5 s=2 kerDim=2
kerSigmaDim=0 rankSigma=2 sigmaD0_nonzero=1`, T=28.

**Verdict: one more diagnostic at N=1400, cap 900s — priced to
measure the whole tree in one rung. The queue sheet's
"max 2 diag reruns" is exhausted (460 + 500 + 590); that cap
existed to force exactly this reprice, so this sheet supersedes
it for one rung only. If N=1400 also EXIT:4s, stop and reprice
again from the extracted hidden loss (§4) — no automatic ladder.**

## 1. Per-rep / per-depth loss (t5, N=590 values)

Loss = NODE `loss_from_N`. Values at N=460 are 1 less almost
everywhere, at N=500 identical to N=590: loss at a fixed node is
N-independent (as it must be), which already rules out most
code-bug stories (§3). "Input" = depth-1 Q+D0 pairing loss (the
class actually halved); double = double(half) verification loss.

| rep | v₂ | d0 half | d0 double | d1 input | d1 half | d1 double | status at d1 |
|---|---|---|---|---|---|---|---|
| 4 | 2 | 20 | 40 | 41 | — | — | terminal (both vecs ≠ 0) |
| 12 | 2 | 20 | 40 | 46 | — | — | terminal |
| 20 | 2 | 20 | 40 | 41 | — | — | terminal |
| 28 | 2 | 20 | 40 | 58 | — | — | terminal |
| 8 | 3 | 49 | 161 | 124 | 151 | 202 | continues |
| 24 | 3 | 49 | 161 | 124 | 151 | 202 | continues |
| 16 | 4 | 80 | 283 | 214 | 287 | 499 | continues (verified only at N=590) |
| 32 | 5 | 111 | 405 | 304 | hidden | hidden ≥616 | **FAIL at N=590** |

Structure: identical zero/nonzero pattern to t6 through depth 1
(v₂=2 terminal at d1; v₂≥3 continue). Loss shape is **not**
t6-like:

- By v₂ class, d0 half loss steps ≈ +30 (20/49/80/111) and d0
  **double** loss steps ≈ +122 (40/161/283/405). The expensive
  operation is double-back verification, not halving and not
  pairing (max pairing loss seen: 304). Lmax will be a double
  loss, and the trust floor applies to it, so it must be priced
  even though the double is not consumed downstream (the half,
  loss 287 at rep16 d1, is what depth 2 inherits).
- Q→Q+D0 addition increment at d1: +21/+26/+21/+38 (v₂=2 reps),
  +75 (v₂=3), +134 (v₂=4), +193 (v₂=5). Within-class spread at
  v₂=2 (41 vs 58) shows rep identity matters beyond v₂.
- d1 double − d0 double: +41 (rep8), +216 (rep16), ≥+211
  (rep32, hidden). Half→double gap at d1: 51 (rep8), 212
  (rep16).

Failure progression (each EXIT:4 is the guard working, never a
cond2 failure; pairing vec for the failing coset is 0, i.e. the
class is divisible and this is precision exhaustion):

| N | budget N−T | fails at | NODE max | hidden loss at failing node |
|---|---|---|---|---|
| 460 | 432 | rep16 d1 halve | 404 (rep32 d0 double) | deg_w=4 leading coeff abs_prec=−23 ⇒ L=483 |
| 500 | 472 | rep16 d1 halve | 405 | double(half cand.) min_abs_prec=1 ⇒ L=499 |
| 590 | 562 | rep32 d1 halve | 499 (rep16 d1 double) | deg_w=4 leading coeff abs_prec=−26 ⇒ L≥616 |

At N=590 rep16 d1 verified with double loss exactly 499
(min_abs_prec=91) — the N=500 hidden number was exact, not an
artefact. deg_w<4 diagnostics are genuine inconsistency
(residual rhs val 6–25 at abs_prec ≈290), not precision: the
true half is deg_w=4=g, as at t6 (deg_w=5=g). The deg_w=3
Mumford-invariant loss 322 in the N=590 FAIL line is a
rejected-candidate quantity — never feed it to a pricing formula.

## 2. Why the formula undershot (three stacked errors)

1. **Initial price assumed genus-monotone loss.** Queue §1 priced
   Lmax(t5) ≈ 240–400 by interpolating/extrapolating t6 (567,
   g=5) and t8 (1225, g=7) down to g=4; diag N=460, budget 432.
   Actual: t5 d0 rep32 double alone is 405, and d1 rep16 double
   is 499 — a g=4 curve already near t6's whole-tree Lmax at
   depth 1. Loss is per-curve conditioning (double-back
   cancellation, Q+D0 addition), not a function of genus; s=2
   vs s=3 also bought nothing because the tree shape is the
   same. Any future first-diag price from genus scaling alone
   (cf. `c19_halving_reprice.md`, which already voided this for
   C19) is void for t5 too.
2. **Rerun formula read NODE max, but the binding loss is
   hidden.** `ceil10(Lmax+T+60)` with Lmax = max NODE loss: at
   N=460 that is 404, from a *different node* (rep32 d0) than
   the failure (rep16 d1, hidden 483–499). Gap NODE→hidden was
   95 bits; the +60 margin cannot cover it. Result N=500,
   budget 472 < 499: guaranteed to fail at the same node. The
   N=500 header did use the embedded 499 (→590) and that rung
   worked *for that node* — proof the extraction, not the
   margin, was the fix.
3. **Formula prices only the failing node, not the remaining
   tree.** N=590 cleared rep16 d1 and immediately failed at
   rep32 d1 (hidden ≥616, gap 117 over NODE max 499 — again
   > +60). Even a correct per-node price leaves depths 2–4
   (if the t6 shape holds: rep8/24 terminal d2, rep16 d3,
   rep32 d4) unpriced. A +60-margin ladder on a tree with
   ~+210/depth double-loss increments burns one heavy-CAS slot
   per node; t6 burned five diag rungs and t8 six the same way.

## 3. Compare t6 (same reps/disk, g=5, s=3, T=32, Lmax=567)

| v₂ | t6 d0 half/double | t5 d0 half/double | t6 d1 input/half/double | t5 d1 input/half/double |
|---|---|---|---|---|
| 2 | 16/18 | 20/40 | 21/—/— | 41–58/—/— |
| 3 | 30/38 | 49/161 | 48/129/193 | 124/151/202 |
| 4 | 44/60 | 80/283 | 78/190/255 | 214/287/499 |
| 5 | 58/82 | 111/405 | 108/257/333 | 304/hidden/≥616 |

t6 rep32 double by depth: 82 (d0), 333 (+251), 471 (+138),
567 (+96), terminal pairing 508 (d4). t5 exceeds t6 at every
comparable node despite smaller genus, by 5× at d0 double
(rep32: 405 vs 82); the excess is concentrated in double-back
and Q+D0 addition, not in the halve solve (d1 half: 287 vs 190
at rep16). No code issue is indicated: calib=1, vecs identical
across all three N, losses N-independent, rep16 verified at
exactly the predicted hidden loss once N allowed it, and the
driver refuses rather than returning an unverified half
(`stoll_halving.py` `_halve_squarefree`: mandatory doubling
verification at trust-floor precision, no skip flag). The one
real defect is **logging**: FAIL diagnostics emit no uniform
hidden-Lmax field — it must be reconstructed from embedded
`loss_from_N=` or `N − abs_prec` of a negative-abs_prec leading
coefficient, and rejected deg_w<g losses (322) sit in the same
line as traps. Do **not** patch the driver before the next diag
(a changed sha reprices everything and forces toy/calib reruns);
use the extraction rule in §4 and patch logging afterwards if
main wants it, as its own change.

## 4. Next diag: exact N / cap / gate

Forecast for the unmeasured tree, assuming t6 shape (depth 4;
a forecast, not a claim — depth/|Y| are measurements): rep32 d1
double ≥616, plus two remaining double increments (d2, d3)
priced at the largest observed t5 increment, +216 each with no
decay (t6 increments decayed +251→+138→+96, but t5's Q+D0
addition increment is still growing with v₂, +193 at rep32 d1,
so decay is not assumed): Lmax ≲ 616 + 2·216 = 1048. Then
N = 1048 + T 28 + ~300 headroom for addition-increment growth
at depths 2–3, rounded up: **N=1400** (budget 1372; internal
stability pair 1400/1410). Overshoot is cheap here — the three
failed rungs each ran in seconds, t6 N=600 diag ≈47s, t8 N=1400
diag ≈5min at g=7 — while undershoot costs a whole slot per
node (§2.3). Cap stays **900s outer / `--gp-timeout 300`**;
cap expiry = record + diagnose, never silently extend.

```sh
cd ~/workspace/goormaghtigh-lean
# pre-flight: no other heavy GP/Sage/Lean job live; output absent
free -h
export PATH="$HOME/miniforge3/envs/sage/bin:$PATH"
command -v gp   # must print .../miniforge3/envs/sage/bin/gp
test ! -e drafts/stoll_q_t5_diag_v6_n1400_export.json
{ echo "START t5 DIAGNOSTIC v6 N1400 cap900 $(date -u +%FT%TZ) reprice drafts/t5_diag_reprice.md hidden616+2x216+T28+headroom no-PASS-claim"; \
  echo "DISK-PIN drafts/t5_disk_pin.md X={y==0 mod4} reps=4,8,12,16,20,24,28,32 scope=closed_small_t slice (y>2000,4|y) only, not all-y h_zone3_t5"; \
  free -h; \
  sha256sum drafts/stoll_halving.py drafts/t5_selmer_fast_v3.json; } \
  > drafts/halving_t5_diag_v6_n1400_20261220.log
timeout 900 python3 drafts/stoll_halving.py \
  --t 5 --selmer-json drafts/t5_selmer_fast_v3.json \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 1400 --guard 10 --depth-cap 40 \
  --branch zone3 --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  --output drafts/stoll_q_t5_diag_v6_n1400_export.json \
  >> drafts/halving_t5_diag_v6_n1400_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t5_diag_v6_n1400_20261220.log
```

(If run on a later date, date the filenames accordingly; never
overwrite an existing log/export. No `--force`, no
`--allow-partition-union`. One heavy CAS at a time, main agent
only; toy/calib need not rerun — same driver/Selmer shas, calib
already EXIT:0 — but if either sha differs from §0 pins, stop:
this sheet is repriced.)

Gates:

- Preflight must read `t=5 s=2 kerDim=2 kerSigmaDim=0
  rankSigma=2 sigmaD0_nonzero=1 … N=1400 floor=28`; anything
  else = stop before tree.
- Success: RESULT `stoll_q t=5 s=2 cond2=1 tag=q_computed
  depth=<d> |Y|=<n> N=1400/1410 stable=1 constancy=mod4
  calib=1 GRH=unknown isoUsed=0` + EXIT:0. Record Lmax = max
  NODE loss over **both** stability trees; label **diag** in
  every quote, never as prod. Then prod is priced by the queue
  formula `Nprod = ceil10(Lmax + 28 + 15)` (forecast Lmax
  ~850–1050 ⇒ Nprod ~900–1100; formula, not forecast, is
  queued), fresh tree, export `drafts/stoll_q_t5_export.json`,
  Q-verifier same turn; claim wording per queue §5 (all labels
  in one sentence, unconditionality from v3 certify, second
  kernel vector still UNIDENTIFIED, cond2 alone closes nothing).
- EXIT:4: extract hidden loss as max of (embedded
  `loss_from_N=` in the deg_w=4 diagnostic, `1400 − abs_prec`
  for any negative-abs_prec leading coefficient) — **not** NODE
  max alone, **not** any deg_w<4 loss. Record failing
  rep/depth, stop, reprice from per-depth increments; no
  automatic rerun and no margin-only ladder (§2). A second
  EXIT:4 at N=1400 would falsify the t6-shape forecast itself
  (depth >4 or increments growing), which is a finding to
  report, not a cue to add 60.
- EXIT:124 / missing RESULT / constancy split: record +
  diagnose per queue §2/§5; never export truncated Y, never
  widen tolerance/trust floor.

## Friction footer

- Slowed: the binding loss at each failure is hidden inside a
  FAIL diagnostic in three different shapes (leading-coeff
  abs_prec, embedded double loss, rejected-candidate loss);
  reconstructing L per node took cross-referencing all three
  logs, and the queue formula's "read Lmax from NODE lines"
  instruction actively points at the wrong number.
- Guessed: depth-4/t6 tree shape and Lmax ≲1048 forecast
  (increments priced at max-observed with no decay, +300
  headroom); N=1400 is sized so the guess can be wrong by
  ~300 bits and still measure the tree in one rung.
- Rule: pricing formulas must consume **hidden loss**
  (max of NODE max, embedded deg_w=g loss, N−abs_prec) and
  price the **remaining tree** (failing node + per-depth
  increment × remaining depths), never NODE max + fixed margin;
  and first-diag N for any curve is set by deliberate overshoot
  from its own anchors, not genus interpolation — t5 (g=4)
  losing more than t6 (g=5) at every node is the standing
  counterexample.
