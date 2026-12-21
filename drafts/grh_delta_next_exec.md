# Next GRH-removal experiment — C13 δ_unit Legendre φ, positive-only

Date 2026-12-20. Scope: this file only. No Lean, no git, no heavy
CAS run by this agent; nothing committed/pushed. Sources:
`drafts/grh_delta_c13_exec.md` (coupling, execution order),
`drafts/delta_unit_results.md` (Step-1 calibration PASS, §4 C13
spec), `drafts/grh_delta_rest.md` (t14–t18/C19 budgets, fallback
order). This sheet picks **one** next experiment and pre-registers
it; it runs nothing.

## 1. The single next experiment

**Field: C13** (deg 25, signature (1,12), t = 13, kerDim 2,
thr 10). **Experiment: Legendre-symbol φ rank on the computed
units a0..a12, positive run only**, giving
`δ_unit ≤ 13 − rank φ`. Pure Python, light, no CAS slot.

Why this one, ahead of the GS class slot and ahead of every
t14–t18/C19 field:

- Calibration is done and exact: t4 4/4, t5 5/5, C7 7/7,
  controls t−1/t−1/t−2/t/t, `Pmax=500`, ~10.3s wall
  (`delta_unit_results.md` §2). φ is validated; production is
  the gated next step, not more calibration. (t6/t8 calibration
  is still owed for plan-grade "calibration complete" wording,
  but does not gate running C13 — its kept rows are
  self-verifying evidence.)
- C13 is the first real cond2 gate and the coupling is
  decisive (§2): the designed class payoff leaves **zero
  headroom**, so this experiment's outcome determines whether
  the 600s GS slot can close anything at all. Staffing GS
  first risks proving a shave arithmetic already shows cannot
  pay.
- Every field in `grh_delta_rest.md` is larger than C13
  (log10|d_K| ≥ 55.8 vs C13 ≈ 45.7), has both δ halves
  unbounded, and GS closes none of them even conditionally
  (shortfalls −1 to −6 vs honest slack). C13 is the cheapest
  field where a δ bound can actually complete a budget.

## 2. δ bound needed vs slack

C13: **slack = (t−3) − kerDim = 10 − 2 = 8**, ambientDim 45,
computed clgp trivial, index 1101824 = 2^12·269. Rank-bound
route closes iff `δ_class^hi + δ_unit^hi ≤ 8` (provisional
until ambient injection B1/B2a; σ route needs δ = 0 total or
immunity — slack absorption never closes σ).

Class half as designed (GS + one shave, conditional on
unproved 2-tower finiteness) gives at best `δ_class ≤ 8`:
Route A shave is exactly 1 (dyadic rank-13 ⇒ at most one
candidate α), Route B target is exactly d ≤ 8. Hence:

| δ_unit^hi = 13 − rank φ | rank φ | δ_class budget | verdict vs designed GS payoff (≤ 8) |
|---|---|---|---|
| **0** | **13** | 8 | **closes rank-bound** (mod finiteness + B1/B2a) |
| 1 | 12 | 7 | 8 + 1 = 9 > 8 — does not close; not near-closure |
| ≥ 2 | ≤ 11 | ≤ 6 | does not close; needs class bound beyond GS+shave |

In general closure needs `rank φ ≥ 5 + δ_class^hi`; with only
`δ_class ≤ 8` on offer, **rank φ = 13, δ_unit = 0 exactly, is
the required bound** — δ_unit ≤ 1 does not suffice. Today both
halves are unbounded on record; this experiment bounds the
unit half, and only the unit half. No GRH label moves on it
alone.

## 3. Exact light command / cap (pre-registered)

Prerequisite, separate scope, **not** done here: loader patch
to `drafts/delta_unit_legendre.py` adding field `C13`
(t = 13, deg 25, index 1101824) and a `--positive-only` flag.
As of this sheet the script's `--fields` choices are only the
calibration fields, so the command below is exact **after**
that patch lands; do not improvise an equivalent invocation
before it. Loader spec (from `delta_unit_results.md` §4a):
coefficients `ambientGeneratorCoeffs[0..12]` from
`drafts/c13_selmer_export.json` (length-25 ascending
`[num, den]` lists, a0 = −1, a1..a12 = `bnf.fu`);
provenance asserts before any row — a0 = −1 vector, exact
norms of a0..a12 all ±1, `disc(g) = fieldDisc · index²` with
`fieldDisc = 5131276625031220962583755683685140497929601024`,
13 generators of length 25. That export has no
`fuCount`/`clgpOrder` keys — do not reuse the calibration
`provenance_asserts` unchanged; computed clgp trivial /
#fu = 12 is GRH-conditional provenance only, and the φ bound
needs neither.

```sh
timeout 300 python3 drafts/delta_unit_legendre.py \
    --fields C13 --pmax 2000 --positive-only \
    > drafts/delta_unit_legendre_c13_20261219.log 2>&1
```

- Cap **300s wall**, `Pmax = 2000`, positive run only
  (deg-25 controls scanning the full budget are the expensive
  part and are not needed to read the bound; if a C13 control
  check is wanted later it is a separate capped run, same
  Pmax — decide in the loader patch, not at run time).
- Primes ascending; exclude p = 2, p | index (p = 269),
  p ∈ S_fin = [2, 3, 538073, 1167482317, 3456875449,
  140841385373621] (within budget: p = 3), p dividing any
  coefficient denominator of a0..a12 (denominators present:
  {1, 2, 269, 538}). Greedy rank-increasing rows; stop at
  rank 13 or p > 2000.
- Log contract: START / provenance / stage / `row`
  certificate lines (p, h, symbol vector) / RESULT / EXIT,
  certificate rows also as JSON beside the log. Rows are the
  evidence; bare rank is not. **Missing RESULT = failure even
  on EXIT:0.**
- **No certify anywhere in this plan, and no cap extension:**
  C13 full and quotient `bnfcertify` are EXIT:124 @3600s,
  pre-registered no-rerun. A timeout here likewise extends
  nothing — it is a failure to bound, reported as such.

## 4. Success criterion and decision rule

**Success (all required):** provenance asserts pass; kept
rows re-verified in-script (h | g mod p, h irreducible,
symbols recomputed, F₂ rank = rows kept); and exactly

```
RESULT delta_unit C13 rank=13 t=13 dunit_hi=0 rows=13 pmax_used=<p≤2000> GRH_class=open slack=8
```

with EXIT:0. Reading: **δ_unit = 0** (units), class budget is
the full 8, GS slot (Step 4 of `grh_delta_c13_exec.md`) is
now worth staffing, and C13's sole remaining GRH debt on the
rank-bound route is δ_class ≤ 8 (plus finiteness/B1/B2a
caveats, and S-unit identification, fallback 2 below). Quote
only in the full shape: "C13 δ_unit = 0 by φ rank 13,
δ_class open, slack 8, rank-bound route; σ untouched."

**Partial:** rank r < 13 at Pmax = 2000 ⇒ bound
`δ_unit ≤ 13 − r` only, never a lower bound and never
evidence δ_unit > 0 (kernel combinations are candidate
squares). Per §2, GS+shave can then no longer close, so
**pause GS-slot staffing** and go to fallback 1. Rank 12 in
particular must not be reported as near-closure.

**Failure:** any provenance assert miss, non-±1 symbol,
re-verification miss, missing RESULT, or timeout ⇒ stop,
diagnose, no δ_unit claim of any strength, no silent rerun
at a bigger cap.

Expected outcome if δ_unit is really 0: rank 13 at small p
(calibration fields finished at p ≤ 11/29/13 against a budget
of 500).

## 5. Ranked fallback

1. **If rank stalls below 13:** one pre-registered Pmax
   extension of the same positive-only run (new cap and log
   name fixed before running), then direct square tests
   `X² − a` on kernel combinations in the main CAS slot,
   cap per combination. If a proved missing unit is adjoined,
   recompute ambient/kerDim before re-quoting any budget.
   Never a certify rerun, never a silent cap extension.
2. **Shared valuation artefact V (next regardless of §4
   outcome; main CAS slot, nf-only, cap 300s, log
   `drafts/pari_20261219_c13_sgen_valuations.log`):**
   `nfinit(g)`, `idealprimedec` over S_fin, assert |S_K| = 32,
   emit the 32 × 45 valuation-parity matrix V with its dec
   order in the same log. Verdicts: (i) a13..a44 block a
   permutation matrix and a0..a12 valuations 0 — identifies
   unit δ_unit with the ambient S-unit defect (until this or
   the 45-column fallback `δ_S-unit ≤ 45 − rank φ_45` lands,
   quote "δ_unit (units) ≤ 13 − r; S-unit identification
   owed"); (ii) rank V / ker V for the GS α candidate space.
   Compute once; both halves cite this single log.
3. **GS class slot (only on §4 success):** cap 600s,
   consuming V from fallback 2 — u0 identification and
   three-property verification, membership solve, sign(α),
   Legendre sweep over the 31 odd S_K primes, C7-or-t8
   negative control; in parallel, the finiteness-threshold
   and Shafarevich-correction literature checks, which decide
   whether success removes GRH or trades it for 2-tower
   finiteness.
4. **Transfer to the rest set (only after C13 reads out):**
   φ production in `grh_delta_rest.md` order t15 (honest
   slack 7) > t14 (5, smallest) > t16 (8) > C19 (9, jumps to
   first only for a size-independent bound) > t17 (7) >
   t18 (4, last), re-deriving the §2 coupling table per field
   — slack and shave headroom differ, and GS alone closes
   none of them. Coefficients must be exported per field
   first; no certify slot in that set is authorised on spec.

Killed, do not re-staff: certify reruns/cap extensions at
C13 (or blind certify at t14–t18/C19), regulator/Minkowski/
analytic/genus bounds, `bnfsunit` saturation, Magma (no
licence).

## Friction footer

- Trouble: the production command does not exist yet — the
  script's `--fields` is calibration-only and C13's export
  drops `fuCount`/`clgpOrder`, so an agent told to "run C13
  φ" today either crashes, reuses the wrong provenance
  asserts, or improvises an unregistered invocation; and the
  coupling (GS payoff exactly 8 = slack) means a rank-12
  result looks like progress while arithmetically closing
  nothing, inviting GS-slot spend that cannot pay.
- Rule: pre-register the exact post-patch command, cap,
  exclusions, and RESULT shape in the sheet that selects the
  experiment, naming the loader patch as a separate-scope
  prerequisite; every δ_unit outcome is quoted against the
  budget the other half's designed payoff leaves (here:
  rank 13 or GS does not close), with δ_class status, slack,
  and route in the same sentence.
- Expected effect: one 300s pure-Python run either sets
  δ_unit = 0 and makes the GS slot decisive, or bounds
  δ_unit and correctly pauses GS staffing before 600s of CAS
  is spent on a shave that cannot close; no certify cap is
  extended and no label moves on a half-result.
