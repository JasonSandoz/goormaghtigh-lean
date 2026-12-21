# GRH δ budgets — t14–t18, C19, and t4/t5 closeout

Date 2026-12-19 ~22:53 PST. Scope: this file only. No Lean, no git,
no heavy CAS; only the light pure-Python accounting script was run.
Nothing committed/pushed. Companion to `drafts/grh_delta_c13_t9.md`
(C13, t9–t12); together they cover every GRH-labelled Selmer field.

Inputs: `drafts/grh_delta_unit.py`, `drafts/grh_removal_plan.md`
§2/§4/§5, `drafts/grh_slack_next.md`, `drafts/status_2217.md`,
certify logs `drafts/pari_20261219_t{4_certify,t4_certify2,
5_certify}.log`, Selmer logs `drafts/pari_20261219_t{4,5}_
selmer_fast1.log`. No certify log exists for t14–t18/C19
(unattempted, checked by filename glob).

## 0. Runs performed (light, this agent)

```sh
python3 drafts/grh_delta_unit.py --self-test        # PASS checks=164, EXIT:0
python3 drafts/grh_delta_unit.py --gs --ker-upper   # table + GS scenario, EXIT:0
python3 drafts/grh_delta_unit.py --what-if <F> --dclass <a> --dunit <b>
#   F in t14,t15,t16,t17,t18,C19 at (0,slack), (slack,0), (0,0),
#   plus --ker-upper (0, honest slack) for t16,t17,C19 -- all EXIT:0
python3 drafts/grh_delta_unit.py --what-if t4 ...   # EXIT:2 unknown field
```

Accounting only: no output here upgrades any GRH label. The script's
field table has no t4/t5 rows (transcribed 21:50, before their
Selmer/certify runs), so §1 accounts for them by hand from the logs;
adding rows to the script is main-agent work, not done here.

## 1. t4/t5 — now closed by certify (δ = 0, slack 0)

Both were sharp cases: slack 0, so nothing but exactness closes
them, and full certify delivered exactly that.

| field | deg | kerDim | thr | slack | certify on record | δ |
|---|---|---|---|---|---|---|
| t4 | 7 | 1 (= d0) | 1 | **0** | `t4_certify2.log`: full cert=1, clgp 1, fu 3, total 41ms | **0** |
| t5 | 9 | 2 | 2 | **0** | `t5_certify.log`: full cert=1, clgp 1, fu 4, total 151ms | **0** |

- Provenance asserts passed in both logs (clgp/#fu match the Selmer
  logs: t4 clgp trivial fu 3, σ 9/9 cond1=1; t5 clgp trivial fu 4,
  σ 11/11 cond1=1). Full `bnfcertify=1` ⇒ computed class group and
  units are exact ⇒ δ_class = δ_unit = 0 ⇒ **GRH label removable
  for both routes** (rank-bound and σ; δ = 0 is the one case where
  slack accounting also closes σ). No injection-provisional flag:
  computed ambient = true ambient.
- Discarded evidence, flagged so nobody quotes it: the first
  `t4_certify.log` contains only a stack-size warning and `EXIT:0`
  — no START, no RESULT. Per standing rule that is a failure, not a
  certify; `t4_certify2.log` is the sole t4 record. `status_2217.md`
  predates both runs ("certify_one treatment still owed", "t5
  exporter written, unrun") and is superseded on t4/t5 by the logs.
- Side benefit: t4/t5 join C7/t6/t8 as known-δ=0 fields, and at
  slack 0 they are sharp calibration cases like t6 for any future
  δ_unit primitive (toy-calibration spec in `grh_delta_unit.py`),
  at fu 3/4 the cheapest such fields. Calibration set expansion is
  a main-agent call; the accounting here does not depend on it.

Unconditional-by-certify set is now **t4, t5, t6, C7, t8**. Every
field from t9 up (plus C13/C19) remains GRH-labelled.

## 2. t14–t18, C19 — slack and current δ state

δ = δ_class + δ_unit; rank-bound route closes iff δ ≤ slack,
slack = (t−3) − kerDim. σ route needs δ = 0 or a per-field
cond1-immunity proof — slack absorption alone never closes σ.
Any δ ≤ slack close is PROVISIONAL until computed-ambient injection
(bridge B1/B2a) is proved; the `--what-if` runs print exactly that.
"Honest slack" quotes kerDimUpper (iso-completion rows deleted);
iso rows are a separate debt and neither debt pays the other.

| field | deg | log10\|d_K\| | kerDim (upper) | thr | slack (honest) | δ_class | δ_unit | certify |
|---|---|---|---|---|---|---|---|---|
| t14 | 27 | 55.8 | 6 (6) | 11 | **5** (5) | [0,∞] | [0,∞] | unattempted |
| t15 | 29 | 60.1 | 5 (5) | 12 | **7** (7) | [0,∞] | [0,∞] | unattempted |
| t16 | 31 | 66.3 | 3 (5) | 13 | **10** (8) | [0,∞] | [0,∞] | unattempted; 2 iso rows owed |
| t17 | 33 | 71.7 | 5 (7) | 14 | **9** (7) | [0,∞] | [0,∞] | unattempted; 2 iso rows owed |
| t18 | 35 | 77.2 | 11 (11) | 15 | **4** (4) | [0,∞] | [0,∞] | unattempted |
| C19 (=t19) | 37 | 82.6 | 6 (7) | 16 | **10** (9) | [0,∞] | [0,∞] | unattempted; 1 iso row owed |

All six: `OPEN-UNBOUNDED` (rank-bound) and `OPEN` (σ). Computed
clgp trivial everywhere here, so dim Cl[2]_computed = 0 and a class
bound reads directly as δ_class ≤ dim Cl_S(K)[2]_true bound.
Slack is headroom, not progress: no half of δ is bounded anywhere
in this set, and these are the largest fields in the problem —
every one sits past the certify cliff (t9 quotient expired @900s
at log10|d_K| 30.7; C13 full+quotient expired @3600s at 45.7;
this set starts at 55.8).

## 3. δ budgets: class half + unit half

Closing (rank-bound) needs proved upper bounds with
**δ_class^hi + δ_unit^hi ≤ slack** (honest slack until iso rows
land). Verified by `--what-if` at both extremes and at (0,0):

| field | honest slack | if quotient=1 (δ_class=0): δ_unit^hi ≤ | if saturation/index gives δ_unit=0: δ_class^hi ≤ | nominal-slack budget (iso rows landed) |
|---|---|---|---|---|
| t14 | 5 | 5 | 5 | 5 |
| t15 | 7 | 7 | 7 | 7 |
| t16 | 8 | 8 | 8 | 10 |
| t17 | 7 | 7 | 7 | 9 |
| t18 | 4 | 4 | 4 | 4 |
| C19 | 9 | 9 | 9 | 10 |

Any interior split summing to ≤ honest slack works identically
(e.g. t15 3+4, C19 4+5); neither half alone closes anything while
the other is unbounded. (0,0) additionally closes σ. In
class-dimension terms: dim Cl_S(K)[2]_true ≤ honest-slack −
δ_unit^hi pays the class side (computed dim is 0 here).

Route semantics (do not blur): **full** `bnfcertify(bnf)` =1 ⇒
δ=0, both routes. **Quotient** `bnfcertify(bnf,1)` =1 ⇒
δ_class=0 only, never "field certified". **Unit routes** pay
δ_unit only: 2-saturation ⇒ δ_unit=0; proved unit index with
v2 ≤ k ⇒ δ_unit ≤ k (odd index ⇒ 0). Any new unit primitive must
first pass the C7/t6/t8 (now also t4/t5, §1) positive/negative/
odd-index toy calibration before a large-field claim.

**GS scenario closes nothing here.** Conditional on unproved
2-tower finiteness, GS bounds dim Cl_K[2] (not δ) and leaves
δ_unit untouched; script `--gs` values vs honest slack:
t14 d≤9 vs 5 (−4), t15 9 vs 7 (−2), t16 10 vs 8 (−2; nominal
10 vs 10 is exact only if iso rows land *and* δ_unit=0 *and*
tower finiteness holds), t17 10 vs 7 (−3), t18 10 vs 4 (−6),
C19 10 vs 9 (−1; nominal exact, same triple caveat). Never quote
a GS number without the finiteness condition and the
δ_unit-unbounded caveat in the same sentence. Regulator/Minkowski/
analytic/genus routes stay killed per `grh_removal_plan.md` §4–§5.

## 4. Cheapest GRH-removal order for this set

No certify slot in this set is cheap evidence: all six fields are
larger than C13, where full and quotient both expired at 3600s
with a no-rerun, and larger than t9, where quotient expired at
900s. Queuing full/quotient certify here on spec would repeat a
blind expiry at bigger size; per `grh_delta_c13_t9.md` §4 the
only authorised certify spend is toy + t9 diagnostic, and any
slot here needs that diagnostic plus a Jason machine-commitment
decision, cap and log name pre-registered, `certify_one.gp` only.
So "cheapest" below orders **consumption of a future δ-bound
method** (2-saturation / index-prime-divisor / class-dim bound,
developed and calibrated at smaller fields first — t10/t11 per
the companion sheet), not certify attempts.

**Order: t15 > t14 > t16 > C19 > t17 > t18.**

- **t15 first.** Best budget-per-size in the set: honest slack 7
  at log10|d_K| 60.1, no iso debt. A method proving total
  δ ≤ 7 closes it; either half alone at ≤7 with the other at 0.
- **t14 second.** Smallest field (55.8), no iso debt, but slack
  only 5. If the method is compute-bound (cost grows with field
  size) rather than bound-bound, t14 jumps to first — it is the
  cheapest place to *run* anything new in this set.
- **t16 third.** Honest slack 8 is the second-largest budget,
  but at 66.3 with 2 iso rows owed; nominal 10 must not be
  quoted until those rows land.
- **C19 fourth, with a queue-jump condition.** Largest field
  (82.6) but honest slack 9 and one closure pays for t19 too
  (same field reused). If the δ bound is size-independent theory
  (uniform δ ≤ k), C19 jumps to first: it tolerates the weakest
  bound and discharges two leaves. If the method is computational,
  it stays fourth.
- **t17 fifth.** Dominated by t15: same honest slack 7, larger
  (71.7), plus 2 iso rows. Closes when t15's method transfers.
- **t18 last.** Worst ratio in the set: slack 4 at 77.2. Needs a
  near-exact bound (total δ ≤ 4) at near-maximal size; realistically
  closes only if a method proved elsewhere transfers with ≤4
  total defect, or via δ=0 evidence.

Uniform-bound reading, for when a method lands with a proved
total δ ≤ k: fields close in honest-slack order C19 (9) > t16
(8) > t15 = t17 (7) > t14 (5) > t18 (4) — note this is *not*
the research order above, which prices in field size. Either
way t18 is last and no field here closes on slack alone.

Acceptance for any resulting claim: log self-describes (tool/
version, command/flags, START/stage/RESULT, EXIT; missing RESULT
= failure even on EXIT:0, cf. the discarded t4 log); clgp/#fu
asserts passed; claim states δ_class + δ_unit against honest
slack and names the route (rank-bound vs σ); STATUS/OBLIGATIONS
updated same turn; labels shrink field-by-field.

## Friction footer

- Trouble: the accounting script's table silently lacks t4/t5
  (`--what-if t4` exits 2) because it was transcribed before they
  ran, so the two newest closures are invisible to the tool meant
  to prevent stale GRH labels; `status_2217.md` likewise still
  lists t4 certify as owed and t5 as unrun; nominal slacks
  (t16/C19 10) and nominal-exact GS numbers invite quoting budgets
  that iso debt and δ_unit already spent; a no-RESULT `EXIT:0`
  certify log (first t4 attempt) looks like success to a glob.
- Rule: every δ sheet re-reads certify/Selmer logs directly and
  names transcription lag in the sheet (as §0–§1 do); budgets are
  quoted on honest (kerDimUpper) slack with nominal in parentheses
  only; GS numbers travel with finiteness + δ_unit caveats; a
  certify claim cites a RESULT line, never a filename or EXIT:0.
- Expected effect: t4/t5 closures are on record with their
  discarded-log caveat, no budget in this set is overstated by
  iso debt, and the next δ-bound method is aimed at t15/t14
  (or C19, if uniform) instead of a blind certify expiry.
