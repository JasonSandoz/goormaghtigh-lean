# GRH δ budgets — C13 and t9–t12

Date 2026-12-19 ~22:28 PST. Scope: this file only. No Lean, no git,
no heavy CAS; only the light pure-Python accounting script was run.
Nothing committed/pushed. Proposed CAS below is for the main agent's
serialised slot only.

Inputs: `drafts/grh_delta_unit.py`, `drafts/grh_removal_plan.md` §2/§4,
`drafts/grh_slack_next.md`, `drafts/status_2217.md` (live sheet),
`drafts/certify_one.gp`, `drafts/certify_ladder_scripts.md` (caps),
certify logs `drafts/pari_20261219_{c13_bnfcertify,c13_quotient,
t9_certify,t9_quotient,t10_certify,t11_certify,t12_certify}.log`.

## 0. Runs performed (light, this agent)

```sh
python3 drafts/grh_delta_unit.py --self-test     # RESULT ... PASS checks=164, EXIT:0
python3 drafts/grh_delta_unit.py                 # table, EXIT:0
python3 drafts/grh_delta_unit.py --gs            # conditional GS scenario, EXIT:0
python3 drafts/grh_delta_unit.py --calibration   # toy lattice r=5,7 all ok, EXIT:0
python3 drafts/grh_delta_unit.py --what-if <F> --dclass <a> --dunit <b>
#   for F in C13,t9,t10,t11,t12 at (0,slack), (slack,0), (0,0) -- all EXIT:0
```

Accounting only: no output here upgrades any GRH label. One staleness
correction to the script's transcribed table: it says t9 quotient had
"no RESULT at last read"; `status_2217.md` supersedes — **t9 quotient
EXIT:124 @900s, no RESULT** (log has only `START t9 quotient` +
`clgp 2`). Verdict unchanged: a timeout is no bound in either
direction, both halves stay unbounded.

## 1. Slack and current δ state

δ = δ_class + δ_unit; rank-bound route closes iff δ ≤ slack,
slack = (t−3) − kerDim. σ route needs δ = 0 or a per-field
cond1-immunity proof — slack absorption alone never closes σ.
Any δ ≤ slack close is PROVISIONAL until computed-ambient injection
(bridge B1/B2a) is proved; the `--what-if` runs print exactly that.

| field | deg | log10\|d_K\| | kerDim | thr | slack | δ_class | δ_unit | certify on record |
|---|---|---|---|---|---|---|---|---|
| t9  | 17 | 30.7 | 4 | 6  | **2** | [0,∞] | [0,∞] | full EXIT:124 @900s; quotient EXIT:124 @900s; clgp order 2 (in ambient) |
| t10 | 19 | 35.5 | 2 | 7  | **5** | [0,∞] | [0,∞] | full EXIT:124 @900s; quotient unattempted |
| t11 | 21 | 40.4 | 4 | 8  | **4** | [0,∞] | [0,∞] | full EXIT:124 @900s; quotient unattempted |
| t12 | 23 | 45.5 | 7 | 9  | **2** | [0,∞] | [0,∞] | full EXIT:124 @900s; quotient unattempted |
| C13 | 25 | 45.7 | 2 | 10 | **8** | [0,∞] | [0,∞] | full + quotient EXIT:124 @3600s, pre-registered no-rerun |

All five: `OPEN-UNBOUNDED` (rank-bound) and `OPEN` (σ). Slack is
headroom, not progress: no half of δ is bounded anywhere in this set.

## 2. δ budget: class half + unit half

Closing (rank-bound) needs proved upper bounds with
**δ_class^hi + δ_unit^hi ≤ slack**. Verified by `--what-if` at both
extremes and at (0,0) for every field. The two useful extremes:

| field | slack | if quotient=1 (δ_class=0): unit budget δ_unit^hi ≤ | if unit route gives δ_unit=0: class budget δ_class^hi ≤ | (0,0) also closes |
|---|---|---|---|---|
| t9  | 2 | 2 | 2 | σ too |
| t10 | 5 | 5 | 5 | σ too |
| t11 | 4 | 4 | 4 | σ too |
| t12 | 2 | 2 | 2 | σ too |
| C13 | 8 | 8 | 8 | σ too |

Any interior split summing to ≤ slack works identically (e.g. t10
2+3, C13 4+4); neither half alone closes anything while the other is
unbounded. In class-dimension terms (computed dim Cl[2] is 1 at t9,
0 elsewhere): a bound dim Cl_S(K)[2]_true ≤ dim_computed +
(slack − δ_unit^hi) pays the class side — t9: ≤ 3 − δ_unit^hi;
t10: ≤ 5 − δ_unit^hi; t11: ≤ 4 − δ_unit^hi; t12: ≤ 2 − δ_unit^hi;
C13: ≤ 8 − δ_unit^hi.

## 3. Which route could close each field

Route semantics (do not blur): **full** `bnfcertify(bnf)` =1 ⇒ δ=0,
both routes. **Quotient** `bnfcertify(bnf,1)` =1 ⇒ δ_class=0 only,
never "field certified". **Unit routes** pay δ_unit only:
2-saturation of computed S-units ⇒ δ_unit=0; a proved unit-index
bound [U:U_computed] with v2 ≤ k ⇒ δ_unit ≤ k (odd index ⇒ 0).
Any new unit primitive must first pass the C7/t6/t8
positive/negative/odd-index toy calibration in
`grh_delta_unit.py` (toy lattice simulation passed at r=5,7 here;
that is not calibration on real bnfs). **GS class bound** closes
nothing here: conditional on unproved 2-tower finiteness, it bounds
dim Cl_K[2] not δ, leaves δ_unit untouched, and even as a class
number exceeds slack at every field in this set (script `--gs`:
t9 d≤8 vs slack 2, t10 8 vs 5, t11 8 vs 4, t12 9 vs 2, C13 9 vs 8 —
C13 off by exactly 1, the rest by 3–7). Regulator/Minkowski/analytic/
genus routes stay killed per `grh_removal_plan.md` §4–§5.

- **t10 — best target.** Slack 5 at the second-smallest size.
  Quotient is unattempted and t10 is the smallest field where that
  is true; if it ever lands =1 the unit budget δ_unit ≤ 5 is the
  most forgiving per unit size. Equally, a unit-index bound
  v2 ≤ k plus dim Cl_S[2] ≤ 5−k closes it for any k ≤ 5. But see
  §4: quotient is gated, not queued.
- **t11 — second.** Same shape, slack 4, larger (40.4). Quotient=1
  ⇒ δ_unit ≤ 4; saturation (δ_unit=0) ⇒ class budget 4.
- **C13 — biggest budget, dead certify routes.** Slack 8 means the
  weakest pair of bounds in the set would close it (e.g. δ_class ≤ 4
  and δ_unit ≤ 4), and it is the natural first consumer of any
  index-prime-divisor unit bound. But full and quotient both
  expired at 3600s with a pre-registered no-rerun, so the class half
  must come from a non-certify bound (dim Cl_S[2] ≤ 8 − δ_unit^hi);
  GS gives 9, conditional and off by 1 — an S-class shaving of ≥1
  plus tower finiteness plus a unit bound would be needed, none on
  record. Do not quote "slack 8" without "δ unbounded".
- **t9 — smallest, tightest, both certify routes expired.** Slack 2.
  Quotient=1 would have given δ_class=0 (true Cl a quotient of the
  computed C2, dim Cl[2] ≤ 1 as computed) leaving δ_unit ≤ 2; it
  expired @900s, so that path is closed under current caps. Closure
  now needs e.g. dim Cl_S[2]_true ≤ 3 with δ_unit=0 (saturation), or
  δ_class ≤ 1 with δ_unit ≤ 1, etc. Its remaining value is as the
  diagnostic field (§4), not as a closure candidate.
- **t12 — worst ratio.** Slack 2 at C13 size (45.5 vs 45.7), where
  both certify routes already failed at 3600s. Quotient unattempted
  but C13 precedent + t9 quotient expiry make it the last place to
  spend a certify slot; realistically closes only if a δ-bound
  method proved at t10/t11/C13 transfers with ≤2 total defect.

Priority for δ-bound research: **t10 > t11 > C13 > t9 > t12**
(slack/size, then budget size; C13's slack 8 does not outrank its
two 3600s expiries for certify, but does for bound consumption).

## 4. Pre-registered caps — `certify_one.gp` only, no extension

Only `drafts/certify_one.gp` (env `T`, `MODE=full|quotient|diag`;
bnfinit(g,1); clgp/#fu provenance asserts — clgp 2 at t9, 1
elsewhere here, #fu = t−1; START/stage/RESULT, missing RESULT =
failure) may be used for any certify slot. No per-field copies, no
cap extension, no debug-level escalation without reporting. Queued
now, in order, main-agent serialised slot only:

1. **Toy rung first** (no toy log on record): `T=3 MODE=full`,
   cap **60s**, log `drafts/pari_20261219_t3_certify_toy1.log`.
   Proves definitions load and the START/stage/RESULT path.
2. **t9 diagnostic**: `T=9 MODE=diag`, cap **600s** — smallest
   expired field; question is generation check vs unit-index
   saturation. If 600s of debug yields no stage output, that absence
   is the evidence; stop and report, do not escalate.
3. **Nothing else until the diagnostic is read.** In particular:
   no C13 full/quotient rerun (3600s expiries, no-rerun), no t9
   full/quotient rerun, and no t10–t12 quotient/full slots on spec
   (t9 quotient expiry at 30.7 kills quotient hopes at comparable
   caps for larger fields). A C13 `MODE=diag` cap 600s exists in
   the ladder sheet but is conditional on the t9 diagnostic showing
   stage structure worth comparing — not queued.

Cap-history discrepancy, flagged not resolved here: the original
ladder pre-registered full/quotient caps t9/t10 1800s, t11/t12
3600s, but the runs on record used improvised 900s caps
(`grh_slack_next.md` friction footer). Per `status_2217.md`, longer
runs are a Jason machine-commitment decision — the unused ladder
headroom is **not** spendable by default, and this sheet authorises
no run above the 60s toy + 600s t9-diag caps. Any future quotient
slot (t10 first) needs the diagnostic evidence plus that decision,
with cap and log name (`pari_<date>_t<T>_certify_<mode><attempt>.log`,
never overwrite an expiry log) registered before launch.

Acceptance for any resulting claim: log self-describes (tool/version,
command/flags, START/stage/RESULT, EXIT); clgp/#fu asserts passed;
claim states δ_class + δ_unit against slack and names the route
(rank-bound vs σ); STATUS/OBLIGATIONS updated same turn; labels
shrink field-by-field.

## Friction footer

- Trouble: `grh_delta_unit.py`'s transcribed table was already stale
  on t9 quotient (script: "no RESULT at last read"; live sheet:
  EXIT:124 @900s) — quoting the script alone would have left a
  quotient slot looking live; ladder caps (1800/3600s) and spent caps
  (900s) disagree, inviting "remaining budget" reasoning that
  `status_2217.md` forbids; C13 slack 8 and GS d≤9 sit one apart,
  inviting a conditional number to be read as near-closure although
  δ_unit is unbounded and tower finiteness unproved.
- Rule: every δ sheet re-reads the live status sheet + expiry logs
  before quoting the calculator, and names any transcription lag in
  the sheet; caps are quoted as (pre-registered, spent, authorised
  now) triples, with authorised-now defaulting to toy+diag only;
  GS numbers always travel with their finiteness condition and the
  δ_unit-unbounded caveat in the same sentence.
- Expected effect: no certify slot is staffed off a stale table or
  unspent-cap arithmetic, and the next real evidence is one 600s
  diagnostic whose result gates every larger decision.
