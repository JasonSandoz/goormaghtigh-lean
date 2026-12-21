# t12 diag-vs-prod NODE loss shift reconcile (swarm41 7/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; python log/export parsing only; nothing
committed/pushed/submitted.

Sources: `drafts/halving_t12_diag_v7_n5700_retry3_20261220.log`
(diag, N=5700/5710), `drafts/halving_t12_prod_v7_n1970_20261220.log`
(prod, N=1970/1980, incl. main's LOSSCHECK/REPRO/NOTE tail),
exports `stoll_q_t12_diag_v7_n5700_retry3_export.json` /
`stoll_q_t12_export.json`, verify logs
`stoll_q_t12_diag_v7_n5700_retry3_verify.log` /
`stoll_q_t12_prod_v7_verify_20261220.log`, driver
`drafts/stoll_halving_v7.py`, gate sheet
`drafts/t12_prod_queue_exact.md` §3, precedent
`drafts/c19_lmax_discrepancy.md`, `drafts/v7_loss_columns_t6t8.md`,
t6/t8/t10/t11 halving logs in `drafts/`.

## 0. Verdict: prod claim ALLOWED; exact-loss gate superseded

**The shift is systematic and benign: prod loss ≤ diag loss at
every one of the 280 NODE lines, never above.** It is the same
K₂-sqrt Newton-termination sawtooth already mechanism-proven at
C19 (`c19_lmax_discrepancy.md` §2) and already accepted in
production at t10 (diag N=2000 → prod N=1340, per-depth maxima
shifted −1/−2/−3/−4/−4, prod claimed). The t12 queue sheet §3.2
gate as written ("NODE Lmax = 1896 … any change = precision
story broken, stop, quote neither run as prod until reconciled")
is **not met as written and should be superseded** by the
C19 §4 gate (per-run `min_abs_prec ≥ T`, pairing-vector/Y/depth
identity, verifier ok=1, prod Lmax recorded verbatim) — every
element of which passes here with margin. This note is the
reconciliation main's prod-log NOTE held the claim for; no
rerun, no reprice, no N change is needed, and the t14 launch
hold in that NOTE can lift on main's call.

Exact claim wording allowed (queue-sheet wording + loss
sentence; quote prod losses for prod, diag 1896 is pricing
only, never prod's number):

> "t12 cond2 q_computed PASS (v7 prod), depth 4, |Y|=4,
> N=1970/1980 stable=1, constancy=mod4, calib=1, EXIT:0,
> Q-verifier ok=1 — GRH-conditional, Stage-1/halving not
> true-Ann, isoUsed=0, halve acceptance driver-trust (cert
> witnesses unexported). Prod NODE per-depth loss maxima
> {0:115, 1:873, 2:1460, 3:1869, 4:1889}, Lmax=1889,
> cert_min=100 (T=56); diag at N=5700/5710 measured
> {0:116, 1:875, 2:1464, 3:1876, 4:1896}, Lmax=1896 —
> the −1…−7 benign-direction shift is the known sqrt-Newton
> tracked-precision sawtooth (C19/t10 precedent,
> `drafts/t12_loss_shift_reconcile.md`), pairing vectors/Y
> identical diag↔prod; exact-loss gate in
> `t12_prod_queue_exact.md` §3.2 superseded accordingly."

Never "t12/Branch A/H2 closed" (queue sheet, unchanged): GRH
removal, Coleman true-Ann, theory-bridge, Lean wiring remain
separate gates.

## 1. Node-by-node comparison (both logs, parsed)

Both logs: 280 NODE lines (140 per stability tree; pairing 98,
pairing_result 92, halve 60, verify 30), same driver/helper/
Selmer sha256 in both heads (`5aacec3d…`, `a5143aeb…`,
`b5efe3fd…`; export headers agree, `code_hash` identical,
guard=10, T=56, reps [4,8,12,16,20,24,28,32]; only N, runtime
1194.5s→287.7s, and python patch version 3.12.3→3.12.16 differ
— exact-integer arithmetic, no bearing). RESULT identical
except N (`cond2=1 tag=q_computed depth=4 |Y|=4 stable=1
constancy=mod4 calib=1 GRH=1 isoUsed=0`), `EXIT:0` both,
Q-verifier `ok=1 VERIFY_EXIT:0` both.

Aligned by sequence position, the key sequence
(stage, rep, depth, path, coset, role, deg_a) is **identical**
in both logs, and all 92 `pairing_result` vectors are
**identical**. Δ = prod loss − diag loss over the 280 lines:

```
Δ histogram:  0:86   −1:104   −2:28   −3:24   −4:26   −7:12   (never > 0)
by stage:     pairing        0:38 −1:32 −2:8  −3:8  −4:8  −7:4
              pairing_result 0:32 −1:32 −2:8  −3:8  −4:8  −7:4
              halve          0:16 −1:24 −2:8  −3:4  −4:6  −7:2
              verify         −1:16 −2:4 −3:4 −4:4 −7:2   (no zeros)
by depth:     0: 0:86 −1:32        max 116→115 (−1)
              1: −1:72 −2:8 −3:8   max 875→873 (−2)
              2: −2:20 −3:16 −4:8  max 1464→1460 (−4)
              3: −4:18 −7:4        max 1876→1869 (−7)
              4: −7:8              max 1896→1889 (−7)
by rep (max): 4:36→35  8:491→488  12:54→53  16:1107→1103
              20:36→35  24:481→478  28:42→41  32:1896→1889
```

Paths are only `calibration`, `root`, `root/D0`,
`root/D0/D0`, `root/D0/D0/D0`, `root/D0/D0/D0/D0`. Within each
log the N and N+10 stability trees have identical keys and
identical losses (`min_abs_prec` shifts by exactly +10 at all
140 lines): loss is locally N-stable, it drifts only over the
3730-bit diag→prod gap. The 86 Δ=0 lines are exactly the
depth-0 pre-halve lines (calibration, root pairing/
pairing_result, halve inputs); every line downstream of a
halve is shifted.

**Origin: the shift is created inside `halve`, nowhere else.**
Δ changes value only at `stage=halve role=half` lines (and
resets when the log moves to a shallower rep/path). All 15
halves of tree 1 (tree 2 identical):

| rep | depth | path | input loss diag→prod | half loss diag→prod | Δ half | new Δ at this halve |
|---|---|---|---|---|---|---|
| 4/12/20/28 | 0 | root | 1→1 | 20→19 | −1 | −1 |
| 8/24 | 0 | root | 1→1 | 52→51 | −1 | −1 |
| 16 | 0 | root | 1→1 | 84→83 | −1 | −1 |
| 32 | 0 | root | 1→1 | 116→115 | −1 | −1 |
| 8/24 | 1 | root/D0 | 95→94 | 466→463 | −3 | −2 |
| 16 | 1 | root/D0 | 161→160 | 674→672 | −2 | −1 |
| 32 | 1 | root/D0 | 227→226 | 875→873 | −2 | −1 |
| 16 | 2 | root/D0/D0 | 716→714 | 1087→1083 | −4 | −2 |
| 32 | 2 | root/D0/D0 | 951→949 | 1464→1460 | −4 | −2 |
| 32 | 3 | root/D0/D0/D0 | 1506→1502 | 1876→1869 | −7 | −3 |

Every halve at the lower N books 1–3 bits *less* tracked loss
than the same halve at diag N, and everything downstream
(pairing Q, Q+D0, verify) merely inherits the accumulated Δ:
e.g. the Q→Q+D0 loss increment is bit-identical diag vs prod
at all 23 pairing nodes (range 1…111), and verify
residual/witness losses shift by the same Δ as their half
(worst residual loss 1877→1870, worst witness 1644→1637;
prod `cert_min=100` vs the queue sheet's 1:1-shift prediction
≈93 — the +7 is this same benign shift, gate was ≥56).

Export-level cross-check (46 tree nodes each): Y,
Y_per_representative, cond2/tag, depth, sigma, calibration,
acceptance (all true), terminal indices, per-node
rep/depth/coset/parent/divisible/terminal/pairing_vec/
half_verification all identical; tree-node loss Δ ∈
{0:16, −1:16, −2:4, −3:4, −4:4, −7:2}; all 754 exported
Mumford coefficients have identical lengths and identical
valuations diag vs prod, with per-coefficient loss shift
(diag−prod) ∈ {0:79, 1:360, 2:90, 3:90, 4:90, 7:45} — never
negative. Same classes, same bits; only tracked precision
bookkeeping differs, by a few bits, in prod's favour.

Safety margins at prod N=1970, T=56: worst consumed node
`min_abs_prec=81` (depth-4 rep32 pairing, tree 1; by depth
1855/1097/510/101/81), i.e. T+25, driver-asserted in-run
before pairing consumption. Even under the distrustful
reading "true loss is the diag 1896 at every N, prod
overclaims 7 bits", worst node sits at 1970−1896=74 = T+18
and cert residual at 1970−1877=93 ≥ T+37; pairing vectors
already agree with the diag computation at 3804 trustworthy
bits. The +15 pricing margin (`Np=ceil10(56+1896+15)=1970`)
absorbed the sawtooth exactly as C19 §4 said it would. What
would have been a stop — prod Lmax *above* diag eating the
margin toward T, a vector flip, depth/|Y| change — none
occurred; the §3.2 proxy fired, the underlying quantities
are all green.

## 2. Driver definition: why lower N books lower loss

`loss_from_N` (`stoll_halving_v7.py:1041-1050`):
`max(0, N − min_abs_prec)`, where `min_abs_prec` is the min
tracked absolute precision over the Mumford a/b coefficients
(Padic `abs_prec = val + prec`, zero-at-precision carried
explicitly). It is a *certified-precision* accounting number,
not a measured error: the trust criterion is the absolute
`min_abs_prec ≥ T=2e+10` asserted pre-pairing
(`assert_trustworthy`, :1253ff), and loss only prices N via
`N ≥ T + L`.

Inside `halve`, the half is built from `s = sqrt(alpha)` in
K₂ (`_sqrt_in_K2`, :1473ff): Newton steps `s -= err/(2s)`
until the error valuation reaches
`target_v = e*(alpha_abs+2) + 2k`, then `s` is returned
**without** a further delta. The tracked precision of the
returned `s` is whatever the last applied delta conferred,
which depends on where the quadratically-doubling
error-valuation sequence lands relative to `target_v` — a
sawtooth function of N (alpha_abs ≈ N). At larger N the
landing can leave `s` a few bits further below alpha_abs;
that scalar cap then propagates through the (5.1) solve and
every downstream node until the next halve adds its own
1–3-bit landing difference. Hence: Δ created only at
halves, accumulating with depth, locally constant under
N→N+10 (same landing bucket), drifting a few bits over
thousands of bits of N, and — in every observed pair —
non-increasing as N decreases. This is precisely the
mechanism isolated by replay at C19 (v6, same sqrt code;
v7 changed halve *acceptance* to the 5.1 certificate, and
`v7_loss_columns_t6t8.md` §2 shows v7 L_half/L_Q+D0/
L_pairing bit-identical to v6 at fixed N, so the v6
mechanism carries over; no t12-specific sqrt replay was run
for this note — attribution is by signature + precedent,
§3).

Not guard rounding: `guard=10` in both runs, `zero_thresh =
N−guard` and `cap = N+32` shift exactly 1:1 with N, and no
degree decision differs — deg_a identical at all 280 lines,
coefficient lengths/valuations identical in the exports —
so the `pp_trim`/`_pp_strip_uncertain_trailing` guard-scale
machinery is not implicated. The driver header's "measured
Cantor loss is N-independent" (:57) and repricing §1.2's
"Loss is N-independent" are false as stated for halve-
descended nodes (they were measured on point sums / small
N gaps); correct statement: loss is locally N-stable and
drifts by a few bits (sawtooth) over large N gaps, observed
monotone non-decreasing in N.

## 3. Precedent: t6/t8/t10/t11 (and C19/t5)

Node-aligned Δ = (lower-N run) − (higher-N run) from the logs
on disk; v6 pairs are the same halve arithmetic as v7 at
fixed N (above), t12 is the first v7 diag→prod pair.

| pair | N gap | result |
|---|---|---|
| **t10 v6 diag→prod** (`halving_t10_diag_v6_n2000` → `halving_t10_prod_v6_n1340`) | 2000→1340 | 280/280 keys+vectors identical; Δ hist {0:86, −1:104, −2:52, −3:26, −4:12}, never >0; per-depth max 145/746/1082/1271/1093 → 144/744/1079/1267/1089. **Same signature as t12, prod claimed** (RESULT cond2=1 depth4 \|Y\|=4 EXIT:0). Direct precedent. |
| C19 v6 diag→prod (`c19_lmax_discrepancy.md`) | 500→200 | Lmax 93→91, uniform −2 from the single halve; mechanism replay-proven; claim discharged at full strength, §4 rule fix written. |
| t5 diag→prod (cited in C19 §2) | 1400→900 | LMAX 854→851, Δ=−3, same direction. |
| t8 v6 diag→prod (`halving_t8_diag_v6_n1400` → `halving_t8_prod_v6_n1280`) | 1400→1280 | Δ=0 at all 280 common nodes; per-depth max identical {114,627,917,1225,1044}. Small gap, same landing bucket — the equality that misled the sheets. |
| t6 v6 diag→prod (`halving_t6_diag_v6_n600` → `halving_t6_prod_v6_n610`) | 600→610 | Δ=0 at 274/280, **+1 at 6 deepest nodes** (N *up* 10, loss up 1): upward steps exist as N grows, consistent with monotone sawtooth; per-depth Lmax 567 both. |
| t6 v6 diag ladder 400→500 | +100 | Δ ∈ {0:95, +1:28}, never negative (partial trees, common nodes). |
| t8 v6 diag ladder 1000→1200→1400 | +200 steps | 1000→1200: Δ ∈ {0:43, +1:71, +2:20}; 1200→1400 common 134: {0:114, +1:20}. Never negative. |
| t11: **no prod yet** — diag only. v6 diag 2100→4200 (partial, EXIT:4 both) | ×2 | common 87 nodes Δ ∈ {0:43, +1:42, +2:2}, never negative. v7 diag N=4200/4210 complete (Lmax 3958); its future prod should *expect* a benign −few shift and pre-register the C19 §4 gate, not exact loss. |
| t6/t8/t10 v7 prod regressions | same N as v6 prod | No v7 diag exists for these; v7-vs-v6 loss drop is the deleted Cantor double, not an N shift (`v7_loss_columns_t6t8.md`). Not diag-vs-prod evidence either way. |

In every comparable pair on disk, loss is a non-decreasing
step function of N: lowering N never raised any node's loss,
raising N never lowered it. t12's −1…−7 over ΔN=−3730 (four
halve generations on the binding rep32 path: −1,−1,−2,−3)
sits inside the observed envelope (t10: −4 over −660 with
the same depth structure; C19: −2 in one halve over −300).

## 4. Gate amendment (apply to t11 prod / t14 sheets)

Replace "NODE Lmax at prod equals diag Lmax (loss
N-independence; any change = precision story broken)" with
the C19 §4 gate, verbatim in substance:

- Gate on: prod `min_abs_prec ≥ T` at every consumed node
  (in-run asserted), pairing vectors/Y/depth identical
  diag↔prod↔prod+10, verifier ok=1, RESULT/EXIT exact.
- Record prod per-depth losses/Lmax verbatim; expect
  Lmax_prod − Lmax_diag ∈ [−10, 0] typically (observed
  0, −2, −3, −4, −7); investigate only if it is positive
  enough to eat the pricing margin (worst-node
  `min_abs_prec` approaching T) or vectors/depth move.
- Keep the +15 in `Np = ceil10(T + Lmax_diag + 15)`; diag
  Lmax is a conservative (observed upper-bound) price for
  prod, not an equality prediction. Do not cite driver
  header :57 / repricing §1.2 N-independence without the
  locally-stable/sawtooth qualifier.

## Friction footer

- Slowed: the C19 §4 rule fix was already written on
  2026-12-20, yet the exact-loss gate was re-encoded
  afterwards in `t11_prod_queue_exact.md:165`,
  `t12_prod_queue_exact.md:178` (and echoed in cond2 row
  sheets), so t12 prod landed into a held claim and needed
  this reconciliation + main's NOTE + a t14 launch hold.
  Smallest fixing rule: grep every new queue/pricing sheet
  for "any change = precision story broken" / "Lmax ="
  before launch and replace with §4 above; measure by
  whether t11 prod passes its gates without a supersession
  note. (Same friction C19 logged; it recurred because the
  fix lived in a discrepancy note, not in the sheet
  template.)
- Slowed: NODE lines don't tag which stability tree (N vs
  N+10) they belong to, so residual/witness losses computed
  against the wrong tree N are off by exactly 10, and
  alignment must split the log in halves positionally.
  Rule: log `ctxN=` (or tree index) on every NODE line at
  the next driver bump, alongside the `s` min_abs_prec line
  inside `halve()` that C19 already requested — together
  they make the next reconciliation a pure log-read.
- Guessed: t12 mechanism attribution (§2) is by signature
  (Δ created only at halves, 1–3 bits each, monotone,
  vector/valuation identity) + C19 replay + t10 precedent;
  no isolated `_sqrt_in_K2` replay at N=1970/5700 was run
  (out of scope: no CAS). If main wants belt-and-braces, a
  ~10s/N replay from the exported root-D0 `a` coefficients,
  C19-style, would close it — but the claim does not need
  it: margins hold even charging diag losses throughout.
