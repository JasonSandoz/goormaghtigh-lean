# swarm111 — t17 v4 iso failure diagnosis (GHA 50896493486)

Date: 2026-12-21. Light only: no git/Lean/GHA/CAS run by author;
code read only. This file is the only write.

Run as reported: FAILURE, RESULT kerDim=5 kerDimUpper=7
isoUsed=2 exactTests=63 exactCertAccepted=0 exactMs=-72318
gate=PASS_threshold_iso_upper, verifier PASS 4 warnings.

## 0. Bottom line

**0/63 is most likely genuine mathematics, not a bug, and not
precision, and not the cap.** The 63 Hensel-failed candidates are
exactly the v3 uncertifiedIndependent pool (27 m3 + 36 m4,
`drafts/pari_20261220_t17_selmer_v3_retry2.log`), all retested,
none is a square in A_2 = Q_2[y]/(P). Route A as designed is
dead at t17: true certified span from this pool really is 14/16,
isoUsed=2 / kerDimUpper=7 quoting stands, cond2 gate stays shut.

Two real defects found, neither explains 0/63:
1. `exactMs` sign bug (gettime misuse, §3) — cosmetic for math,
   but it alone would fail driver acceptance even on success.
   Must fix before any rerun. Same bug in t16 v4 exporter.
2. Missing positive control (§2.4): exact test was never run on
   the 7 known-true Hensel-accepted production candidates, so
   "genuine" is inference, not yet a controlled experiment.
   Cheapest decisive check, piggybackable, priced in §4A.

Slot FAILURE itself is correct fail-closed behaviour:
`t17_v4_dispatch.py:accept()` requires isoUsed=0,
exactCertAccepted>0, kerDimUpper=kerDim,
gate=PASS_threshold, exactMs>=0, no iso-completing line,
v=2 span 16/16 on certified rows, verifier PASS with no
ALGEBRAIC-B2a warning. This run fails most of those; exporter
and verifier both did their jobs (verifier PASS 4 warnings =
v3 shape, B2a warning included, as expected while isoUsed=2).

## 1. What the numbers already prove

- exactTests=63 = 27+36 exactly the v3 pool, no span shift
  (kerDim/isoUsed/gate unchanged vs v3). Enumeration,
  norm filter, rowCode independence and call site
  (`t17_selmer_fast_v4.gp:911-914`: Hensel first, exact only
  p=2 Hensel-fail, `exactTests<120`) all executed as designed.
  Not skipped (tests>0), not truncated (63<120 cap, §4),
  not early-done (span never filled).
- Toy gate passed in-slot (driver aborts before exporter
  otherwise, and an exporter RESULT exists): 6 cases
  r=[1,0,1,0,1,1] incl. split P, alpha=0 component, non-unit
  square y^2-8y/R=1. So exactSquareCert is not identically 0,
  ideallog parity is not inverted, component AND / zero
  handling work — at toy shapes (exact small factors, deg 2).
- No assert error: repeated factor / nonintegral lift /
  #prs!=1 / degree checksum / pi-not-uniformiser all error()
  loudly in `exactSquareCert` (gp:154-191) and would kill the
  slot with no RESULT. None fired in 63 calls. Precision
  failure in the *asserted* sense did not happen.

## 2. Why 0/63 is plausibly genuine

### 2.1 Hensel mod 8 is near-necessary here, not weak

`henselSquareCert(P,R,2)` searches unit s, coeffs in [0,8),
s^2 = R mod (P,8). If R = t^2 in A_2 with t a unit in the
order Z_2[y]/(P), reducing t mod 8 gives such an s — Hensel
accepts. A Hensel-missed true square therefore needs t
non-unit (R non-unit in some component, even valuation) or
t outside the order (sqrt in the integral closure, denominators
in the y-basis; order non-maximal at 2). Route A bet that
>=2 of 63 were of those types. That was a hope, never a count:
the iso rows are abstract pairing-pool combinations completing
14/16 to 16/16; nothing said divisor-shaped m<=4 candidates
realise the missing directions. Restricted family simply may
not contain them.

### 2.2 Prior probability was never high

Candidates passed only: separable P, norm-square
issquareQp(NormA,2) (one F2 condition), row independence.
Squareness in A_2 is ~m+2*(#components) F2 conditions
(dim K^*/squares = [K:Q_2]+2 per component). Hensel already
harvested the easy unit squares (7 accepted: m3 5, m4 2,
reserve 0). The residue being 0/63 true squares is the
unsurprising outcome; >=2 would have been the lucky one.
Same warning applies to t16 Route A expectations.

### 2.3 Code audit of exactSquareCert — no false-negative found

- Cache key [Vec(P),p], R recomputed per call; R is a function
  of P anyway. No stale-R path.
- alpha = Mod(lift(Mod(R,F)),F) per component factor F;
  alpha=0 passes component; else idealval even + ideallog
  even mod pr^(2e+1) via idealstar(...,2,2) — identical
  pattern to squareInQuad, which certpassed hundreds of
  quadpair candidates in this same exporter family (v3 log:
  certpass 610/355/360...). Pattern is production-validated
  at degree 2.
- Call-site `if(cond, certTag="exact"; exactCertAccepted++,
  uncert++; next)` is valid GP sequence syntax; counter
  increments on any exact accept incl. reserve, so 0 means
  exactSquareCert returned 0 all 63 times, not a bookkeeping
  drop after acceptance.

### 2.4 The one gap: no production positive control

Toy positives use exact degree-2 factors. Production differs:
m=3/4, F from factorpadic(P,2,40) lifted (coeffs up to 2^40),
nfinit(F) huge-coeff field, alpha from R=f mod P. A systematic
false negative specific to that shape (e.g. component
identification wrong when F does not divide P over Q) is not
excluded by the toy. It is excluded *probabilistically* by
§2.1-2.2 + §2.5, not by experiment. Fix is cheap (§4A):
run exact on the 7 Hensel-accepted candidates — known squares
in A_2 — in the same slot shape. Accept 7/7 => genuine
confirmed. Reject any => bug localised to production shape,
Route A revives. This control should have been in v4.

### 2.5 Precision 40 is not marginal

Silent prec failure would need F (true Q_2 factor mod 2^40)
to misidentify the component or alpha's square class.
P has small coeffs (m3 Bnd2, m4 Bnd1, variants shift +-2 /
roots doubled), separable checked; v2(disc P) is bounded by
log2|disc P|, small vs 40. Component identification needs
prec > root separation (~v2 disc scale); unit square class
needs alpha correct mod pr^(2e+1), e<=4, i.e. ~9 dyadic
digits past alpha's valuation, and v2(NormA) is even and
small (|NormA| bounded by small-coeff resultant). Margin is
tens of digits. Raising prec 40->80 would also make nfinit(F)
coeffs ~2^80 and slower, for expected identical 0/63.
**Prec raise is not the route and not worth a slot alone**;
at most a piggyback cross-check in a diag slot (§4A), where
it settles the question empirically instead of by this bound.
Note prec is not a Jason cap like an N ceiling — it is a
frozen exporter parameter (toy RESULT prints prec=40);
changing it changes exporter pin + toy expectation, main's
call, but the expected value is ~0.

## 3. exactMs=-72318 — gettime sign bug, explained exactly

PARI `gettime()` returns ms elapsed *since the previous
gettime() call* and resets the clock; it is not an epoch
timestamp (repo already knows this: `selmer_export_general.gp`
header "gettime() resets per call";
`stoll_halving_hilbert_fast.gp` footer records negative
elapsed_ms from the same misuse and switches to getwalltime).

`exactSquareCert` does `t0=gettime()` (gp:155) then
`exactMs+=gettime()-t0` (gp:191). First call: t0 = ms since
last stage()/gettime in main flow (large, ~72s of setup +
quad/m3 search), second gettime() = actual exact-test ms
(small), difference large negative. Later calls: t0 = ms
since previous exact call's closing gettime (Hensel search
gap), again subtracted. Sum -72318 is exactly this artefact;
it carries no timing information — per-test exact cost is
still unmeasured, which matters for pricing Route B (§4B).

Fix: `t0=getwalltime(); ... exactMs+=getwalltime()-t0`
(pattern already used at gp:485,530). Also stage() (gp:40)
misuses gettime the same way (t-TSTAGE, t-T0 with resetting
clock), and each exact call's two gettime()s reset the stage
clock, corrupting stage ms/total_ms in v4 logs — timing
columns in this run's log are not quotable; math unaffected.
Any fix changes exporter sha256 => update EXPORTER_PIN in
t17_v4_dispatch.py in same edit, rerun --check/--self-test.
Same gettime bug at t16_selmer_fast_v4.gp:113-151 — fix
there before t16 dispatch or its acceptance fails on
exactMs>=0 even if iso discharges. Driver acceptance
exactMs>=0 (dispatch:149-150) is correct and caught this;
keep it.

## 4. Next routes, priced

Cap status first: **exactTests cap 120 already exists in code
and driver (1..120) and was not hit (63).** No cap decision
is owed for anything that stays <=120 tests. Cap becomes a
decision only for Route B pool widening, where tests will
exceed 120 (below).

### A. Diag slot: positive controls + rejection reasons (recommended first, 1 slot)

Same frozen caps (toy120/exporter900/verifier300, inner1500,
timeout60), diag acceptance (isoUsed=2 expected; driver
accept() will FAIL by design — parse RESULT, do not quote
driver ok). Changes: getwalltime fix; exact also run on 7
Hensel-accepted m3/m4 candidates (63+7=70 <= 120 cap, no cap
raise); per-candidate log line: m, coeffs, factor degrees,
e/f per component, valuation parity, ideallog parity vector,
v2(NormA). Optional piggyback: second pass prec80 on 63+7
(another 70 tests, diag-only budget stated in brief; cost
unknown until getwalltime timing exists — drop if slot time
tight). Outcomes: controls 7/7 + rejections split
valuation-odd vs unit-class => genuine, Route A closed with
evidence, per-test ms measured for Route B pricing.
Any control reject => bug hunt in production shape, prec80
pass discriminates prec vs logic. This slot buys certainty
and timing; it does not discharge iso.

### B. Route B pool widening (new brief + cap decision, only after A)

m=5/6 at v=2 with exact cert (currently skipped gp:888-891),
and/or wider bounds (m3 Bnd2->3: tried 500->1372; m4 Bnd1->2:
324->2500; m5 Bnd1: 972 tried, m6: 2916, x4 variants incl.
in those counts as in code). Normpass+independent rates at
m3/m4 (32/500, 38/324 reaching cert stage) imply exact tests
in the hundreds — **cap120 will bind**: either Jason/main
raises exactTests cap (code guard + driver gate, stated
number, e.g. 400) or pool is truncated at first 120
independent candidates in enumeration order (absence then
proves nothing beyond truncation; stop-at-span-16/16 still
applies, only 2 rows needed). Also verifier rejects m>4 at
v=2 (verify_t17_v4.py:905) — m5/6 witnesses need verifier
branch + pin update in same bundle. Slot cost unpriceable
until A measures per-test ms (factorpadic+nfinit per distinct
P dominates; cache rarely hits). Do not dispatch B on spec.

### C. Accept isoUsed=2, route around t17 (0 slots)

Quote kerDimUpper=7, GRH-conditional, cond2 halving stays
locked per queue gate, enlarged-Gamma span 4/5 still missing
x4=1 generator (swarm108) — both gates now known-hard at t17.
Deprioritise t17 behind gap-1 slices (t17 is also gap-1 in
orbit span, but iso is an extra t17-only wall). Route C
(B2a justification) remains unstaffable without a named extra
local condition (iso_row_replacement_plan.md). No Jason
decision owed unless main wants B's cap raise.

Recommendation: A (1 slot, no cap decision) -> then B priced
with measured ms + explicit cap ask, or C. Do not rerun v4
unchanged; do not raise prec alone; do not quote exactMs or
stage timings from 50896493486.

RESULT swarm111_t17_iso_diag run=50896493486 exactTests=63 exactCertAccepted=0 verdict=genuine_most_likely hensel_near_necessary=1 cap120_hit=0 prec40_marginal=0 prec_raise_recommended=0 exactMs_bug=gettime_reset sibling_t16=1 positive_control_missing=7hensel_accepted next=diag_slot_controls_reasons_timing routeB=cap_decision+verifier_m56 isoUsed=2 kerDimUpper=7 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: exactMs=-72318 initially reads as data corruption;
  tracing it needed the gettime-reset semantics, which the repo
  had already recorded twice (selmer_export_general header,
  stoll_halving_hilbert_fast footer) but the v4 exporter author
  did not inherit — the fix pattern (getwalltime) was already
  in the same file at gp:485. Also no per-candidate rejection
  log exists, so valuation-vs-unit-class split is unknowable
  from the run; diagnosis rests on counts + code, not artefacts.
- Guessed: genuine-vs-bug is judgement (§2.4 gap stated);
  prec margin argument is a bound sketch, not a certificate;
  Route B test counts extrapolated from m3/m4 rates.
- Rule that would help: every exact/cert test ships with
  positive controls on known-true production candidates in the
  same run (not only toy shapes), per-candidate rejection
  reason logging, and getwalltime-only timing; grep new
  exporter code for gettime() before dispatch.
