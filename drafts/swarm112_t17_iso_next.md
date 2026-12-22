# swarm112 — t17 isoUsed=2 gate: exact next discharge step

Date: 2026-12-21. Light only: no git/Lean/GHA/CAS by author, no
dispatch. This file is the only write. Sources:
`drafts/swarm111_t17_iso_failure_diag.md`,
`drafts/swarm111_t17_diag_prep.md`,
`drafts/swarm112_t17_cond2_spec.md`.

## 0. State (diag prep landed, diag GHA running)

- Quotable whole, unchanged: t17 GRH-conditional
  (certifyMode=certifyResult=0), kerDim=5, **kerDimUpper=7**,
  isoUsed=2, depUsed=0, threshold=14, slack=9, cond1=1,
  sigma_rank=35/35, v=2 true span 14/16. Never bare kerDim=5
  as exact s. H2 open, delta_paid=0, closes=0.
- Route A already ran (GHA 50896493486) and failed to
  discharge: exactTests=63 (27 m3 + 36 m4, the full v3
  Hensel-fail pool), exactCertAccepted=0, gate=
  PASS_threshold_iso_upper, verifier PASS 4 warnings incl.
  ALGEBRAIC-B2a. exactMs=-72318 was a gettime()-reset artefact,
  not data; per-test exact cost is still unmeasured until the
  diag slot returns. Cap120 was not hit; prec40 is not
  marginal; do not rerun v4 unchanged, do not raise prec alone.
- Diag prep landed (swarm111_t17_diag_prep, preflight
  check+selftest+toy+parse EXIT:0): getwalltime fix in t17+t16
  exporters (pins d54c2749 / 12b96c51), T17V4_DIAG=1 positive
  controls on the 7 Hensel-accepted candidates (expected
  exactTests=70=63+7, cap120, no cap raise, no Jason decision
  owed), per-test rejection-reason logging (reason/comps/
  v2NormA/per-test ms), fail-closed `diag_accept()` (ok=1 =
  diag complete, NOT iso discharged). Diag slot dispatched by
  main (`--run-diag-slot`, frozen caps toy120/exporter900/
  verifier300, inner1500, timeout60) and running at authoring;
  author did not query GHA, so no run id/age is quoted here —
  main reads RESULT+EXIT from slot.log, wrong-ref = vacuous.
- Why this gate now matters more, not less: crack30 found the
  missing x4=1 generator (deg-8, coords [1,1,1,1,0]), enlarged
  span 5/5 in the computed kernel, pi2=im(sigma) 32=32
  (swarm112_t17_cond2_spec). Iso is now the *sole* blocker
  before that spec's §6 generator slot: true Selmer may be up
  to kerDimUpper=7, so span-full in the computed kernel proves
  no cond2 statement while isoUsed=2. Generator refusals
  (kerDimUpper != s, artefact isoUsed != 0) stay; pinning the
  v3 sha256 7c4f7f18...8769 or expected_iso_used=2 in an
  ENLARGED entry is a refusal-rule violation, not a shortcut.

## 1. Exact next step: branch on the diag verdict (no other move first)

Read the diag RESULT verdict token; exactly one branch fires.
No Route B dispatch, cap ask, or cond2 emit is authorised
before this read.

### Branch 1 — `genuine_routeA_closed` (expected: controls 7/7, exactCertAccepted=0)

0/63 is genuine with evidence; Route A dead at t17. Next
discharge step is Route B pool widening, and only in this
order (cheapest independent-row yield first, stop the moment
v=2 span hits 16/16 — only 2 true rows are owed):

1. Light prep slot (no CAS): verifier m5/6-at-v=2 branch
   (verify_t17_v4.py currently rejects m>4 at v=2) + exporter
   m=5/6 exact-cert enable (currently skipped) + pins updated
   in the same edit + driver acceptance unchanged in shape
   (isoUsed=0, kerDimUpper=kerDim, span 16/16 certified,
   verifier PASS with no ALGEBRAIC-B2a warning, exactMs>=0).
   Positive controls (the same 7) stay in the production run
   permanently — diag proved the pattern, keep it.
2. Cap decision (Jason/main, explicit number, before
   dispatch): exactTests cap 120 -> proposed **400**. This is
   the only decision owed in this branch. Truncating at 120
   in enumeration order is the no-decision fallback, but
   absence then proves nothing beyond truncation — do not
   quote a truncated run as pool exhaustion.
3. One GHA heavy slot, frozen caps otherwise (toy120/
   exporter900/verifier300, inner1500, timeout60), pool order
   m5 (Bnd1, 972 tried) before m6 (2916 tried); wider m3/m4
   bounds (Bnd2->3: 500->1372; Bnd1->2: 324->2500) only if
   m5/m6 yield <2 accepts, as a separately priced tranche —
   no in-slot chaining past the pre-registered pool.

### Branch 2 — `bug_localised_production_shape` (any control rejects)

Route A revives; Route B and its cap ask are cancelled until
the bug is found. Next step is a light bug-hunt brief on
exactSquareCert at production shape (m=3/4, factorpadic prec40
lifted factors, nfinit huge-coeff components), discriminated
by the diag reason/comps lines: valuation_odd on a known
square => component/alpha identification; unit_class =>
ideallog parity/prime choice. One diag-shaped rerun max to
confirm a fix (controls 7/7 required) before any production
slot; prec80 only as a discriminator inside that rerun, never
as the fix by assertion. If controls pass and a Hensel-fail
candidate then exact-accepts, that is Branch 3 handling.

### Branch 3 — `unexpected_exact_accept` (controls 7/7, >=1 Hensel-fail now accepts)

Non-determinism or shape change: quote isoUsed/kerDimUpper
from that same RESULT only, do not assume discharge. If
isoUsed=0 with span 16/16 and verifier PASS no-B2a, treat as
discharge candidate but require one confirming production
slot (deterministic rerun, same pins) before pinning any
sha256 in the cond2 spec — a result that changed without a
code change does not get pinned on one observation. If
isoUsed=1, partial only: kerDimUpper=6, gate still shut,
re-price Route B for the last row under Branch 1 rules.

### Branch 0 — diag slot fails/incomplete (no RESULT, ok=0, controls !=7, exactDiag lines != exactTests)

Finding, not evidence either way. Fix the named completeness
failure light, redispatch diag once at same caps. Two
consecutive diag incompletes = escalate to main with slot.log;
do not fall through to Route B on missing evidence.

## 2. Pricing (Route B, Branch 1 only)

- Exact-test volume: m3/m4 rates (32/500, 38/324 reaching cert
  stage) extrapolate m5+m6 (972+2916 tried) to exact tests in
  the hundreds; cap400 is sized to that, not to a bound.
  Stop-at-16/16 means realised tests may be far fewer — the
  cap is a ceiling, and hitting it with <2 accepts is a
  priced outcome (§3), not a failure to extend in-slot.
- Wall clock: unpriceable until diag returns per-test ms
  (factorpadic+nfinit per distinct P dominates; cache rarely
  hits). Dispatch gate, computed by main from diag lines
  before dispatch: projected exactMs = cap400 x diag median
  per-test ms must leave exporter900 headroom over the diag
  run's non-exact exporter time; if 400 x median > ~600s,
  either cut cap to fit (state the number, accept truncation
  semantics) or ask Jason for an exporter-cap change — do not
  dispatch a slot projected to time out and call it a test.
- Light prep cost: one verifier/exporter/driver edit slot +
  self-tests/toy/parse (swarm111 prep pattern, ~1 agent-slot).
  Heavy cost: 1 GHA slot. Decision cost: 1 cap number (400).
  No Lean, no N ceiling, no prec change, no delta/GRH movement
  is bought by any of this: discharge alone closes no leaf;
  it unblocks swarm112 cond2 §6 (generator+verifier artefact+
  mutations, then serialized Lean), with Coleman logs,
  saturation beyond span-full, and certify/delta_class still
  owed separately.

## 3. Kill criteria (pre-registered)

- Kill Route B after one cap400 tranche (or the fitted-cap
  tranche) yielding <2 exact accepts with controls 7/7:
  m<=6 divpoly family at current bounds does not contain the
  missing directions. Do not widen bounds, raise cap again,
  or open m>6 without a new named idea + fresh Jason/main
  decision. Partial 1 accept (isoUsed=1, kerDimUpper=6) does
  not auto-authorise a second tranche; it re-prices as a new
  ask with the observed yield rate stated.
- Kill the t17 iso lane entirely on that outcome: accept
  isoUsed=2 / kerDimUpper=7 quoting, cond2 spec stays
  unstaffed (emit_authorised=0), t17 deprioritised behind
  slices whose gates can move. Route C (B2a justification)
  remains unstaffable without a named extra local condition
  (iso_row_replacement_plan.md); reviving it needs that
  condition named, not more compute.
- Kill Branch 2 after one fix-confirm diag rerun if controls
  still reject and reason lines do not localise further:
  escalate as implementation-unknown, do not spend production
  slots guessing; isoUsed=2 quoting stands meanwhile.
- Any discharge landing kerDim != 5 or moved d0Coords/coords
  voids swarm112 cond2 pins as written: stop, re-spec dated,
  never edit pins silently to fit (cond2 spec §0).

## 4. Acceptance for "discharged" (all required, same run)

RESULT + EXIT:0 in slot.log on ref
Goormaghtigh.goormaghtigh_conjecture.R1.H2; isoUsed=0,
kerDimUpper=kerDim, gate=PASS_threshold (not _iso_upper),
v=2 span 16/16 on certified rows, exactCertAccepted>=2 (or
span filled by certified rows with the count stated),
exactMs>=0, controls 7/7, verifier PASS 0 errors with no
ALGEBRAIC-B2a warning, JSON fresh in-slot. Then, and only
then: pin re-export sha256 in cond2 spec §0 successor,
staff §6 generator slot. GRH label and delta_paid=0 unchanged
by discharge.

RESULT swarm112_t17_iso_next state=diag_prep_landed_diag_gha_running isoUsed=2 kerDim=5 kerDimUpper=7 routeA=dead_pending_controls controls=7 cap120_hit=0 next=branch_on_diag_verdict branch1_routeB=m5_then_m6_cap400_decision_owed_verifier_m56_prep branch2=bug_hunt_no_routeB branch3=confirm_rerun_before_pin kill=one_cap400_tranche_lt2_accepts_then_accept_isoUsed2 cond2_emit_authorised=0 GRH=1 delta_paid=0 closes=0 dispatch_by_author=0 EXIT:0

## Friction footer

- Slowed by: "running GHA" state is not in any draft artefact
  (dispatch queue draft is a stub; diag prep says dispatch is
  main's), and this task forbids GHA queries — so run id/age
  cannot be quoted and the sheet is written verdict-branching
  instead of verdict-specific. Also three swarm112 t17 files
  (cond2 spec, enlarged recompute, crack30 audit) changed the
  gate's meaning mid-flight (span 4/5 -> 5/5); older swarm110
  "one x4=1 generator owed" framing is stale and had to be
  superseded explicitly.
- Guessed: cap400 sizing (extrapolated cert-stage rates, not a
  bound); ~600s exactMs headroom threshold inside exporter900
  (diag non-exact time unmeasured until slot returns); m5
  before m6 yield ordering (tried-counts only, no accept-rate
  data at m>=5).
- Rule that would help: whoever dispatches a slot appends
  run id + dispatch time + verdict-token name to the prep
  draft in the same turn, so light follow-ups can quote the
  running state without a GHA query; and every gate sheet
  restates which sibling specs it supersedes, since parallel
  swarm files silently stale each other's framing.
