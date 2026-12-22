# swarm116 decision-card fixes — verbatim FIND/REPLACE for main

Light read-only audit; this note only. No edits/git/Lean/GHA/dispatch.
Target: `drafts/swarm116_cap400_decision_card.md`, per
`drafts/swarm116_decision_card_review.md` findings 1–9 (fix 1–4 +
conditioning 5 = decision-usable; 6–8 honesty-of-pricing; 9 minor).
Apply each pair mechanically in order: every FIND below is copied
verbatim from the card and occurs exactly once there; REPLACE is the
full substitute text (same line-wrap style). No other card text
changes. The card RESULT line is left as-is (it quotes none of the
corrected figures); main may re-issue it on apply. H2 OPEN
throughout: GRH=1, `delta_paid=0`, `closes=0`; neither yes closes
a leaf; separability and defaults-name-neither unchanged.

## Fix 1 (finding 1) — t17 `0/70` conflates controls

FIND:
```
  `verdict=genuine_routeA_closed`, controls 7/7,
  `exactCertAccepted=0/70` (63 candidates all `unit_class`) —
```

REPLACE:
```
  `verdict=genuine_routeA_closed`, controls exact-accept 7/7,
  `exactCertAccepted=0/63` non-control candidates (all
  `unit_class`; the 7 controls do exact-accept) —
```

## Fix 2 (finding 4) — t17 "ready" drops commit+push precondition

FIND:
```
## 1. t17 Route B — cap 120 → 400  [ready to dispatch on yes]
```

REPLACE:
```
## 1. t17 Route B — cap 120 → 400  [ready on yes, after commit+push]
```

## Fix 3 (findings 9+6) — t17 cost: baseline, attempts cap, wall-clock caveats

FIND:
```
- **Cost of yes:** exactly 1 GHA heavy slot, pool m5 (972 tried)
  then m6 (2916), stop at span 16/16. Other caps frozen:
  toy120 / exporter900 / verifier300 / inner1500s / timeout60.
  Cap400 leaves 330 tests for m5+m6 (m5 exhausts; m6 partial-or-
  full — not a bound). Projected exact time ~104s at k=3
  sensitivity (diag mean 98ms/test), far inside exporter900.
```

REPLACE:
```
- **Cost of yes:** exactly 1 GHA heavy slot: 70-test baseline
  (63 candidates + 7 controls), then pool m5 (972 tried) then
  m6 (2916), stop at span 16/16. Other caps frozen:
  toy120 / exporter900 / verifier300 / inner1500s / timeout60;
  attempts-classify cap20000 non-binding. Cap400−70 leaves 330
  tests for m5+m6 (m5 exhausts; m6 partial-or-full — not a
  bound). Projected exact time ~104s is judgement, not priced
  fact: k=3 sensitivity (unmeasured) charged only on the 330,
  at diag mean 98ms/test (mean≠median; main to confirm per-test
  median from slot.log before dispatch) — far inside
  exporter900 either way.
```

## Fix 4 (finding 4) — t17 ceiling: audit checklist + accept-count wobble

FIND:
```
- **Ceiling of yes:** best case `routeb_discharged`
  (isoUsed=0, kerDimUpper=kerDim, verifier PASS, no B2a) —
  unlocks staffing t17 cond2; GRH/delta/closes unchanged.
  Cap120 fallback truncates inside m5 and proves nothing.
```

REPLACE:
```
- **Ceiling of yes:** best case `routeb_discharged`
  (isoUsed=0, kerDimUpper=kerDim, verifier PASS, no B2a) —
  quotable only after the audit checklist: dispatch after
  commit+push of current head, correct ref, RESULT+EXIT in
  slot.log (missing RESULT = failure even at EXIT:0), gate
  PASS_threshold (not _iso_upper), span 16/16 certified,
  verifier PASS with no B2a, fresh JSON, no iso keys. Span
  16/16 is the real gate (sources wobble ≥1 vs ≥2 accepts).
  Unlocks staffing t17 cond2; GRH/delta/closes unchanged.
  Cap120 fallback truncates inside m5 and proves nothing.
```

## Fix 5 (finding 2) — t17 kill: exactErrors, incomplete class, pin stop

FIND:
```
- **Kill (pre-registered):** only `routeb_exhausted_lt2`
  (capHit=0, controls 7/7, m5+m6 fully tried, <2 accepts) kills:
  accept isoUsed=2/kerDimUpper=7, cond2 unstaffed, t17
  deprioritised. Truncation (`capHit=1`) proves nothing, kill
  not triggered; `partial1` (isoUsed=1, upper 6) re-prices,
  no auto second tranche. Cap>400 / bounds / m>6: fresh ask.
```

REPLACE:
```
- **Kill (pre-registered):** only `routeb_exhausted_lt2`
  (capHit=0, exactErrors=0, controls 7/7, m5=972+m6=2916
  tried, <2 accepts) kills: accept isoUsed=2/kerDimUpper=7,
  cond2 unstaffed, t17 deprioritised. Truncation (`capHit=1`)
  proves nothing, kill not triggered; `partial1` (isoUsed=1,
  upper 6) re-prices, no auto second tranche. Errors /
  controls≠7/7 / verifier-fail = `routeb_incomplete`: a
  finding, not evidence, and **no** pre-authorised fix-confirm
  rerun (unlike C19's ≤1) — this yes does not cover it.
  kerDim≠5 or moved coords voids cond2 pins — stop, never
  edit pins to fit. Cap>400 / bounds / m>6: fresh ask.
```

## Fix 6 (finding 8) — C19 state: upper7 arithmetic-only, step-0 caveats

FIND:
```
- **State:** kerDim=6 computed, `isoUsed=1`, `kerDimUpper=7`,
  v=2 span 17/18 — exactly 1 true row owed. Step 0 **verified**
  (`swarm116_c19_iso_step0.md`): deleting the iso row leaves
  rank 46, ker 6, kernel unchanged ⇒ quote **s ∈ {5,6}**
  (known span 5/6, missing `c5+c6=1`), not {5,6,7}. Iso not
  discharged: s=6 vs s=5 still open.
```

REPLACE:
```
- **State:** kerDim=6 computed, `isoUsed=1`,
  `kerDimUpper=7` (arithmetic-only), v=2 span 17/18 — exactly
  1 true row owed. Step 0 **verified**
  (`swarm116_c19_iso_step0.md`): deleting the iso row leaves
  rank 46, ker 6, kernel unchanged ⇒ quote **s ∈ {5,6}**
  (known span 5/6, missing `c5+c6=1`), not {5,6,7}. Caveats:
  lower bound s≥5 (known span) was quoted, not recomputed in
  step 0, and the verifier still only range-checks
  `kerDimNoIsoRows` (recomputation + sensitive-site mutations
  not yet landed) — s∈{5,6} is audit-verified, not yet
  verifier-enforced. Iso not discharged: s=6 vs s=5 open.
```

## Fix 7 (finding 5) — C19 yes before prep: drift, controls spec, re-price

FIND:
```
- **Cost of yes:** 1–2 light prep slots first (port
  `exactSquareCert` + controls/verifier from t17 v4; no C19
  exact-cert code exists yet — this is the real prep t17 has
  paid and C19 has not), then exactly 1 GHA heavy slot:
```

REPLACE:
```
- **Cost of yes:** 1–2 light prep slots first (port
  `exactSquareCert` + controls/verifier from t17 v4; no C19
  exact-cert code exists yet — this is the real prep t17 has
  paid and C19 has not; prep includes drift checks,
  testLabels/testCoeffs vs sha `af8a7938…c3286` and halving-Y
  reuse, and the 12 controls are pricing's spec, not
  precedent — the count is guessed). This yes approves the
  slot shape before prep lands: dispatch only if prep
  preflight passes with pins/drift as priced, else the
  104-baseline/12-control shape is void and re-prices. Then
  exactly 1 GHA heavy slot:
```

## Fix 8 (findings 5+6) — C19 caps 2× t17, wall-clock caveats

FIND:
```
  owed, so realised tests may be far fewer). Frozen otherwise
  per C19 precedent: toy120 / exporter1800 / verifier300 /
  inner2400 / timeout60. Projected exact time ~120s at k=3.
```

REPLACE:
```
  owed, so realised tests may be far fewer). Frozen otherwise:
  toy120 / exporter1800 / verifier300 / inner2400 / timeout60
  — note exporter1800/inner2400 are 2× t17's exporter900/
  inner1500 (a possible cap decision vs precedent, justified
  only by the ~210s field stage in the log; this ask includes
  the shape). Projected exact time ~120s is judgement: k=3
  sensitivity (unmeasured) charged on all 400 at diag mean
  98ms/test (mean≠median), assuming deg-37 ambient does not
  inflate per-test cost — margin to exporter1800 is large.
```

## Fix 9 (findings 9+8) — C19 ceiling: baseline cheap-win, s=5 futility

FIND:
```
  then blocked only by the closing generator. Note the free
  alternative ceiling: closing generator (`c5+c6=1`) landing
  first + step-0 verification ⇒ s=6, iso moot — but needs a
  main design decision to amend the enlarged-emit refusal rule
  (Jason-visible, separate from this cap). Generator hunt and
  iso slot can run in parallel; neither waits on the other.
```

REPLACE:
```
  then blocked only by the closing generator. Cheap-win
  branch: a baseline (92-candidate) accept discharges without
  touching m5/m6. Note the free alternative ceiling: closing
  generator (`c5+c6=1`) landing first + step-0 verification
  ⇒ s=6, iso moot — but needs a main design decision to amend
  the enlarged-emit refusal rule (Jason-visible, separate
  from this cap), and if s=5 the closing generator does not
  exist and the generator hunt is futile. Generator hunt and
  iso slot can run in parallel; neither waits on the other.
```

## Fix 10 (findings 3+8) — C19 kill: tried-counts, exactErrors, s=5

FIND:
```
- **Kill (pre-registered):** cap400 exhausted (capHit=0,
  controls 12/12) with 0 accepts ⇒ m≤6 divpoly at current
  bounds lacks the row; accept isoUsed=1 quoting s∈{5,6},
  enlarged route becomes generator-only. Truncation proves
```

REPLACE:
```
- **Kill (pre-registered):** cap400 exhausted (capHit=0,
  exactErrors=0, controls 12/12, m5=972/m6=2916 pool actually
  scanned — exact tests only hit arrivals, so capHit=0 alone
  does not state pool exhaustion) with 0 accepts ⇒ m≤6
  divpoly at current bounds lacks the row; accept isoUsed=1
  quoting s∈{5,6}, enlarged route becomes generator-only —
  which, if s=5, may be chasing a generator that does not
  exist. Truncation proves
```

## Fix 11 (findings 7+5) — recommendation: truncation odds, 2-vs-1 accepts

FIND:
```
t17 yes is the cheaper, ready-now decision (prep paid, diag
verdict in). C19 yes can wait for prep to land without losing
anything, and its value drops if the closing generator lands
first — but approving now removes a future stall. Either no
leaves that slice at its quoted ceiling (t17 upper 7, C19
s∈{5,6}) with no other work blocked.
```

REPLACE:
```
t17 yes is the readier decision (prep paid, diag verdict in),
not clearly the cheaper or likelier: both are exactly 1 heavy
slot (C19's extra is 1–2 light prep slots), t17 needs **2**
accepts where C19 needs **1** — on hit-probability C19 is the
easier discharge, t17 only the readier. Either cap400 can
truncate inside m6 (arrival extrapolations, not bounds: total
exact tests t17 ≈319–526, C19 ≈337–560); truncation proves
nothing, no second tranche is pre-authorised, so a yes may
buy exactly that. C19 yes can wait for prep to land without
losing anything, and its value drops if the closing generator
lands first (and is futile-hunt territory if s=5) — approving
now removes a future stall only if prep preflight passes with
pins/drift as priced, else it re-prices. Either no leaves
that slice at its quoted ceiling (t17 upper 7, C19 s∈{5,6})
with no other work blocked.
```

RESULT swarm116_decision_card_fixes fixes=11 findings_covered=1-9 apply=verbatim_find_replace_each_once card_edited=0 RESULT_line_left_to_main GRH=1 delta_paid=0 closes=0 dispatch_by_author=0 EXIT:0

Friction footer: review findings were omission-asymmetry between
the card halves, so fixes 5/10 deliberately mirror the kill
clauses (exactErrors/tried/incomplete/pin-stop) across slices;
main cost was re-wrapping REPLACE blocks to card width without
dropping a clause — a shared kill/ceiling template per slice
(review's suggestion) would make the next card born-mirrored.
No git/Lean/GHA/dispatch performed; this note only.
