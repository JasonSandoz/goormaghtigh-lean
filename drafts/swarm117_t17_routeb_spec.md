# swarm117 lane11 — t17 Route B exact dispatch spec (approve / do-not-dispatch)

Spec only. **Not dispatched by this lane.** No Lean, no git, no GHA.
Sources: `drafts/swarm117_t17_gap.md` (span 5/5 computed kernel,
blocker iso), `drafts/swarm116_t17_routeB_prep.md`,
`drafts/swarm116_cap400_decision_card.md` §1,
`drafts/t17_v4_dispatch.py` header/classifier (read-only grep).

## Why this slot, and what it cannot do

- t17 known span is **5/5 in the computed kernel** (crack30, two
  x4=1 closing generators, swarm112-audited). No producer search
  raises it further in present coordinates.
- Blocker is **iso discharge only**: `isoUsed=2`, quote
  **`kerDimUpper=7`, never bare `kerDim=5`**; true s may be 7.
- Precondition met: diag GHA run 50900521298, correct ref,
  `verdict=genuine_routeA_closed`, `exactCertAccepted=0/70`,
  `control=7/7`, `exactMs=6888`, RESULT+EXIT:0. Route A is
  genuinely closed; Route B (m5 then m6 exact-only pool) is the
  sole remaining iso path.
- Ceiling: best case retires the 2 owed true v=2 rows
  (span 14/16 → 16/16), `isoUsed=0`, unlocks staffing t17 cond2.
  It closes **no leaf**: `GRH=1`, `delta_paid=0`, `closes=0`
  before and after, pass or kill. Saturation, Coleman
  true-annihilator logs, sigma/pi2 recomputation, delta_class
  remain owed even on discharge.

## Decision owed (the gate)

**Exact-test cap 120 → 400 for this one slot — Jason/main.**
Caps are frozen by standing rule; authorised defaults
`1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3` do not name it.
Precondition met ≠ authorised. This spec authorises nothing.
One-line ask: *approve one t17 Route B GHA slot at exact cap400,
all other caps frozen, kill on `routeb_exhausted_lt2` only —
yes/no.* No other decision bundled (C19 cap400 is separate).

## Exact dispatch (main only, after yes + commit/push of head)

```
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=python -f target=drafts/t17_v4_dispatch.py \
  -f args="--run-routeb-slot" \
  -f inner_timeout_seconds=1500 -f timeout_minutes=60
```

- Ref is load-bearing: any other ref = vacuous run, discard.
  (`--print-routeb` in the driver prints this line.)
- Exactly **one** slot, one tranche. No in-slot chaining, no
  bounds widening, no m>6, no second tranche without a fresh
  priced ask.
- Do **not** re-run `--run-diag-slot` first: post-Route-B exporter
  enters m5 at cap120 and truncates; diag semantics describe the
  pre-Route-B pin only. Verdict is already on record.
- Pool order load-bearing: baseline 70 exact tests (63 Hensel-fail
  m3/m4 + 7 controls), then m5 (972 tried, Bnd1) before m6
  (2916 tried), stop at v=2 span 16/16 — only 2 true rows owed.
  m5/m6 are exact-only (no Hensel there).

## Caps (all frozen except the one decision)

| cap | value | note |
|---|---|---|
| exact tests | **400** (decision; default 120) | driver sets `T17V4_EXACT_CAP=400` in-driver, no env inheritance; `--run-slot`/`--run-diag-slot` scrub to 120 |
| toy gp | 120 | frozen |
| exporter gp | 900 | frozen; no change needed (see wallclock) |
| verifier | 300 | frozen |
| inner timeout | 1500s | frozen |
| slot timeout | 60min | frozen |
| attempts classify | 20000 | not binding (m5+m6 tried 3888) |

Volume pricing: cap400 leaves 330 tests for m5+m6 after the 70
baseline. m5 arrivals ≈62–114 (exhausts inside cap); m6
≈187–342 (exhausts only at low rate; high-rate total ≈526
truncates inside m6). **Cap400 = m5-full + m6-partial-or-full,
not a bound.** Cap120 fallback leaves 50, truncates inside m5
at high rate, proves nothing beyond truncation — not recommended,
must not be quoted as pool exhaustion. (Minimum meaningful
cap >70; m5-exhausting ≳185.)
Wallclock: diag mean 6888ms/70 ≈ 98ms/test; at sensitivity k=3
for deg-5/6 tests, projected exact time ≈ 70·98ms + 330·3·98ms
≈ **104s**, far under the ~600s exactMs ceiling inside
exporter900. Caveat: mean ≠ median, k unmeasured — main may
confirm diag per-test median from slot.log before dispatch;
on mean evidence no exporter cap change is needed.

## Acceptance — `routeb_discharged` only

`ok=1` **only** if all hold, read from slot.log on the correct ref:

- Final `RESULT … finding=routeb_discharged ok=1 …` **and**
  `EXIT:0`. Missing RESULT = failure even at EXIT:0.
- `isoUsed=0`, `kerDimUpper=kerDim`,
  `gate=PASS_threshold` (not `_iso_upper`).
- v=2 span 16/16 on certified rows; `exactCertAccepted≥1`
  quoted with count (≥2 owed rows).
- `exactTests≤400`, exactCap token = 400,
  exactDiag lines = exactTests, `controls=7/7`, `exactMs≥0`.
- Verifier PASS, 0 errors, no ALGEBRAIC-B2a; fresh JSON,
  no iso keys/witnesses.

On discharge: pin re-export sha256 in cond2 spec successor,
then staff its §6 generator slot. If `kerDim≠5` or coords moved,
cond2 pins are void — stop, re-spec dated, never edit pins
silently. Discharge itself closes nothing (GRH/delta unchanged).

## Kill condition — `routeb_exhausted_lt2` only

Kill fires **only** on: `finding=routeb_exhausted_lt2` with
`capHit=0`, `exactErrors=0`, `controls=7/7`, m5 tried=972 +
m6 tried=2916 fully tried, <2 accepts.
Consequence: accept `isoUsed=2` / `kerDimUpper=7` as t17's
quoted ceiling, cond2 unstaffed, t17 deprioritised, stop
producer spend on t17 (incl. the |c|=3 hedge box); Route C
still needs a named local condition before any staffing.

## Non-acceptance, non-kill outcomes (`ok=0`, none auto-authorises more)

- `routeb_truncated_cap` (`capHit=1`): proves nothing beyond
  truncation. Kill **not** triggered. Any cap>400 follow-up is
  a fresh priced Jason ask.
- `routeb_partial1` (`isoUsed=1`, `kerDimUpper=6`): progress,
  re-price; **no auto second tranche**.
- `routeb_incomplete` (`exactErrors>0` / controls≠7/7 /
  verifier fail): a finding, not evidence; fix-confirm only
  under a fresh decision, never quoted as exhaustion.

## Out of scope for this approval

Cap >400, bounds widening, m>6, exporter900 change, second
tranche after partial1/truncation, C19 cap400, R3/submission
(held, default `5:hold-R3`) — each a separate fresh ask.

RESULT swarm117_t17_routeb_spec span_computed_kernel=5/5 isoUsed=2 kerDimUpper=7 blocker=iso_discharge_only precondition=genuine_routeA_closed_run50900521298 target=drafts/t17_v4_dispatch.py args=--run-routeb-slot ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2 exact_cap=120_to_400_jason_main_decision_owed frozen=toy120_exporter900_verifier300_inner1500s_timeout60min pool=baseline70_then_m5_972_then_m6_2916_stop16of16 proj_exact_k3=104s acceptance=routeb_discharged_only_RESULT_plus_EXIT0 kill=routeb_exhausted_lt2_only dispatched=0 GRH=1 delta_paid=0 closes=0
EXIT:0

## Friction footer

- Slowed by: nothing material; gap note + swarm116 prep/decision
  card already carried every number — this lane only consolidated
  and cross-checked arg/cap/finding tokens against the driver
  source (grep, read-only).
- Guessed: nothing. All caps, pool sizes, pricing, acceptance
  and kill tokens quoted from the named artefacts/driver.
- Rule that would help: when a decision card already prices a
  slot, the dispatch spec should be a one-page consolidation
  pointing at it (as here) rather than a re-derivation — and
  briefs should name the decision card so lanes don't re-price.
