# swarm116 — C19 iso discharge pricing (step 4 of swarm116_c19_saturation_next)

Date: 2026-12-21. Light audit only: no execution/git/Lean/GHA/CAS
by author; this file is the only write. Sources:
`swarm116_c19_saturation_next.md` §3.4, `swarm108_t18_c19_enlarged_feasibility.md`,
`iso_row_replacement_plan.md`, `c19_halving_exec.md`,
`c19_exporter_port.gp`, `c19_selmer_export.json` (sha256
`af8a7938…c3286`), `c19_verify.log`,
`pari_20261219_c19_selmer_fast3.log`, `generic_selmer_verifier.py`,
`swarm112_t17_iso_next.md`, `swarm116_t17_routeB_prep.md`,
`swarm116_t17_gha_audit.md`. No Magma. H2 OPEN; `delta_paid=0`,
`closes=0`, GRH=1 throughout (bnfcertify never run at C19; deg-37
certify is not a plan and would not discharge iso anyway).

## 0. Headline price

**One light audit slot first (may reframe the problem for free),
then 1–2 light prep slots + exactly one GHA heavy slot at exact
cap 400 (Jason/main decision), kill pre-registered.** Do not buy
a standalone Route A slot: t17's diag verdict
`genuine_routeA_closed` (run 50900521298, controls 7/7,
0/63 Hensel-fail candidates exact-accept, all `unit_class`)
makes C19 Route A expected-dead; bundle its 92 candidates as the
baseline of the Route B slot, as t17 does. Total ceiling:
**3 light + 1 heavy, one cap decision, no second tranche
pre-authorised.**

## 1. State and the step-0 reframing (evidence)

- C19: kerDim=6 computed, **isoUsed=1, kerDimUpper=7** quoted,
  v=2 true-row span **17/18** (one iso completion row,
  ALGEBRAIC-B2a, norm test set {-1,2,5} rank 3/3), all other
  places span-full on certified rows; span of known generators
  5/6 in computed kernel, closing test `c5+c6=1`; cond2 landed
  via `q_computed` row (GRH=1, isoUsed=1) and must not be
  displaced. Never bare kerDim=6.
- **Under-used field: `kerDimNoIsoRows=6`** in the pinned export
  (exporter-computed rank with iso row deleted:
  `c19_exporter_port.gp` ll.1166–1184; `c19_halving_exec.md`
  confirms). But `generic_selmer_verifier.py` only range-checks
  `kerDim ≤ kerDimNoIsoRows ≤ kerDimUpper` — it does **not**
  recompute the deleted-row rank from `localMatrix`/
  `localWitnesses`. So the field is exporter-asserted, one
  verifier recomputation short of quotable.
- If verified: the iso row is globally dependent on the
  certified+norm rows, ker(no-iso rows) = ker(full M), and
  **s ≤ 6**, tightening every "potentially 5/7" ceiling
  (swarm108 §5, saturation_next §1) to **s ∈ {5,6}** (lower
  bound = known span 5). It does **not** by itself discharge
  iso: exactness s=6 vs s=5 is still open (missing true local
  row could cut the kernel to 5; `c19_halving_exec.md` §7 makes
  the same point). What it changes is the decision procedure
  and the value of the generator hunt (§3).
- Candidate pools (fast3 log, v=2): divpoly m3 tried=500
  normpass=362 **uncertifiedIndependent=81** accepted=9;
  m4 tried=324 normpass=164 **uncertifiedIndependent=11**
  accepted=3; m5/m6 skipped (Hensel cap 8^m). Quad families
  certpass-abundant but accepted 1+1+0+0+0 — saturated subspace,
  widening Amax not staffed (iso_row_replacement_plan §2).
  Exactly **1** locally independent true row is owed (17→18),
  vs 2 at t17.

## 2. Priced route (in order; each gates its successor)

### Step 0 — light audit, no CAS (1 light slot, main, no Jason ask)
Recompute from the pinned JSON bytes: rank of M with iso row
deleted, explicit F₂ dependence of the iso row on non-iso rows,
kernel basis unchanged; add the recomputation + a mutation
(flip one iso-row entry / delete a certified row) to the
verifier. Outcomes: (a) verified ⇒ quote s≤6 / s∈{5,6}
henceforth, `kerDimUpper=7` retained only as the arithmetic
field until re-export; (b) refuted ⇒ exporter bug, stop,
escalate, all §3 generator-discharge logic void, iso pricing
reverts to s∈{5,6,7}. Either way RESULT + mutation evidence
required; a range-check PASS is not this step.

### Step 1 — prep port (1–2 light slots, no CAS)
Port from t17 v4 (already built, diag-proven): `exactSquareCert`
(component-field square test, prec40, error-contained),
permanent positive controls (the 12 accepted v=2 divpoly rows;
all must exact-accept), per-test reason logging, fail-closed
driver acceptance, verifier m5/6-at-v=2 exact-only branch,
pins updated in the same edit, toy/self-test/parse preflight.
C19-specific re-derivation (not search-replace): ambient 52,
witnesses 44, places 7, sigma 39×6, d0Coords `[1,0,1,0,0,0]`,
testLabels/testCoeffs drift check against sha `af8a7938…c3286`
(halving Y reusable iff unchanged — record which case holds).
No C19 exact-cert code exists today (`exactSquareCert` lives
only in t16/t17 v4 exporters); this port is the real prep cost
t17 has already paid and C19 has not.

### Step 2 — one GHA heavy slot (the only CAS spend)
Pool order load-bearing, stop the moment v=2 span hits 18/18:
baseline 92 m3/m4 uncertifiedIndependent + 12 controls = 104
exact tests, then m5 (972 tried, Bnd1) before m6 (2916 tried),
exact-cert only at m5/m6 (no Hensel 8^m search), no bounds
widening, no m>6, no in-slot chaining past the pool.
- **Exact cap 400** (leaves 296 for m5+m6; t17 cert-stage
  rates extrapolate m5 arrivals ≈58–114, m6 ≈175–342, so
  cap400 = m5-full + m6-partial-or-full, not a bound; only
  1 accept owed, so realised tests may be far fewer).
  Cap120 fallback truncates inside m5 and proves nothing
  beyond truncation — not recommended, never quote as
  exhaustion.
- Caps frozen otherwise, C19 precedent: toy120 / exporter1800
  (exporter relaunch cap; field stage alone ~210s in log) /
  verifier300 / inner2400 / timeout60, correct ref
  `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, RESULT+EXIT
  required in slot.log, wrong-ref = vacuous.
- Wall clock: t17 diag exactMs=6888/70 ≈ 98ms/test mean;
  400 tests at sensitivity k=3 ≈ 120s, far inside exporter1800
  (component fields deg ≤6, P deg = m only, so deg-37 ambient
  does not inflate per-test cost — stated as judgement, main
  confirms from per-test ms in slot.log).

## 3. s-decision procedure (what each outcome proves)

- **Route B accept ≥1** (span 18/18 certified): isoUsed=0,
  kerDimUpper=kerDim=6, s=6 exact (GRH-labelled). Enlarged-Γ
  emit then blocked only by the closing generator; saturation
  A/B and fusion unblocked once span 6/6 (C still UNKNOWN/R5).
- **Closing generator lands first** (`c5+c6=1`, exact
  (u,v,coords) record) **and step 0 verified**: span 6 with
  s≤6 ⇒ s=6, iso moot for enlarged vacuity/saturation —
  generator *is* the discharge. Requires a main design
  decision to amend the enlarged-emit refusal rule
  (currently isoUsed≠0 refuses, swarm105 §2) to accept
  `kerDimNoIsoRows=kerDim (verifier-recomputed) + span-full`
  as discharge criterion; flag, do not silently generalise.
  Hence iso slot and R1/R2 generator hunt run in parallel;
  neither waits on the other.
- **Route B exhausted, no closing generator**: s∈{5,6}
  unresolved (s=5 would make the closing search futile and
  span already full in true Selmer — but no artefact may
  assert that). Route C (prove iso beta ∈ Im δ₂) stays
  unstaffable: codim-1 quotient is 2-dim symplectic with 3
  isotropic lines, norm constraints do not distinguish them;
  reviving needs a named extra local condition, not compute.
  Parity/CT does not decide it on current pins (r unpinned,
  known span 5 is a lower bound only).

## 4. Acceptance / kill (pre-registered, same run)

Discharged iff all: RESULT+EXIT:0 on correct ref, isoUsed=0,
kerDimUpper=kerDim=6, v=2 span 18/18 on certified rows,
exactCertAccepted≥1 stated, exactTests≤400 with cap token,
controls 12/12, exactMs≥0, verifier PASS 0 errors with **no**
ALGEBRAIC-B2a warning, fresh JSON + sha256, sigma/testCoeffs/
d0Coords drift vs `af8a7938…c3286` explicitly reported.
kerDim≠6 or moved coords voids cond2/orbit pins — stop,
re-spec dated, never edit pins to fit. Discharge closes no
leaf; GRH/delta labels unchanged; landed q_computed cond2 row
retired only by a successor spec, never displaced in-slot.
Kill: cap400 exhausted (capHit=0, controls 12/12) with
0 accepts ⇒ m≤6 divpoly family at current bounds does not
contain the missing row; accept isoUsed=1 quoting (s≤6 if
step 0 verified), enlarged route then generator-only (§3),
no bounds widening / m>6 / second tranche without fresh
Jason/main decision. Truncated (capHit=1) proves nothing,
kill not triggered. Controls <12/12 or exactErrors>0 =
incomplete finding, not evidence; one fix-confirm rerun max.

## 5. Jason flags (nothing here is authorised by this note)

- **Exact cap400 dispatch** (new cap at C19, analogous to the
  t17 cap400 decision; standing defaults
  `1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3` do not name it):
  Jason/main explicit yes/no, one line, no bundling.
- Exporter1800/inner2400 slot shape if main treats it as a
  cap decision rather than C19 precedent; any second tranche,
  cap>400, bounds widening, m>6, prec>40: fresh ask each.
- Enlarged-emit rule amendment (step-0 + closing-gen as
  discharge): main design decision, Jason-visible.
- Not Jason asks: step 0 audit, step 1 prep port, quoting
  s≤6 after step-0 verification — main, within standing scope.
  R6 deferred, R3 held last, saturation/fusion spend still 0
  until closing gen + iso discharge by either §3 route.

RESULT swarm116_c19_iso_pricing state=isoUsed1_kerDimUpper7_v2span17of18_owed1row step0=light_audit_recompute_kerDimNoIsoRows6_exporter_asserted_only_verifier_range_checks_only_if_verified_s_in_5_6_not_5_6_7 routeA_standalone=do_not_buy_t17_genuine_routeA_closed_0of63_controls7of7 pool=92_uncertifiedIndependent_m3_81_m4_11_plus12_controls_baseline104 prep=port_exactSquareCert_from_t17v4_1to2light routeB=one_GHA_slot_m5_972_then_m6_2916_exactcap400_exporter1800_inner2400_timeout60 decision=accept1_s6_exact_or_closing_gen_plus_step0_s6_iso_moot_or_exhausted_s5_6_unresolved_routeC_unstaffable kill=cap400_exhausted_0accepts_controls12of12 jason=cap400_dispatch,second_tranche_or_widening,emit_rule_amendment_main grh=1 delta_paid=0 closes=0 dispatch_by_author=0 EXIT:0

## Friction footer

- Slowed by: three ceilings in circulation for the same slice
  (`kerDimUpper=7` arithmetic field, `kerDimNoIsoRows=6`
  exporter-asserted, "potentially 5/7" prose) with no sheet
  stating which is verifier-recomputed — the s-decision
  procedure had to be re-derived from exporter source, and
  swarm108/saturation_next ceilings are loose by one dimension
  if step 0 verifies.
- Guessed: cap400 arrival extrapolation (t17 cert-stage rates,
  not a bound); per-test cost transfer t17→C19 (98ms mean,
  k=3 sensitivity, deg-37 ambient assumed not to inflate);
  12 controls = all accepted v=2 divpoly rows (t17 used 7;
  count is this note's spec, not precedent).
- Rule that would help: verifier recomputes every quotable
  dimension field from exported rows (no range-check-only
  fields), and every iso sheet states s-interval
  [known span, tightest verified upper] at first use instead
  of kerDim+isoUsed arithmetic — measure: next iso brief
  quotes one interval, no re-derivation.
