# swarm112 — t17 Route B prep spec (branch 1 only)

Date: 2026-12-21. Light only: no git/Lean/GHA/CAS by author, no
dispatch, no cap raised. This file is the only write. Source:
`drafts/swarm112_t17_iso_next.md` §1 branch 1 + §2–§4; code read:
`drafts/t17_selmer_fast_v4.gp`, `drafts/verify_t17_v4.py`,
`drafts/t17_v4_dispatch.py` (current pins exporter `d54c2749…`,
verifier `a4d4c2c7…`).

## 0. Precondition and quotable state

Staff this prep ONLY if the diag RESULT verdict is
`genuine_routeA_closed` (controls 7/7, exactCertAccepted=0).
Branch 2 cancels Route B; branch 3/0 follow iso_next §1. Author
did not query GHA, so no diag verdict is asserted here.

Unchanged until a discharge run: t17 GRH-conditional
(certifyMode=certifyResult=0), kerDim=5, **kerDimUpper=7**,
isoUsed=2, depUsed=0, threshold=14, slack=9, cond1=1,
sigma_rank=35/35, v=2 true span 14/16 — exactly 2 true rows
owed. H2 open, delta_paid=0, closes=0, cond2 emit_authorised=0.
Discharge alone closes no leaf; it unblocks swarm112 cond2 §6.

## 1. Exporter design (`t17_selmer_fast_v4.gp`, one edit slot)

Current blocker, exact location: Family C loop (`m=[3,4,5,6]`)
has `if(p==2 && m>4, print skipped; next)`. Bounds already give
the pre-registered pool: Bnd=1 for m>=4, 4 variants, so
tried m5=4·3^5=972, m6=4·3^6=2916 (m3 500, m4 324 unchanged).

Changes, minimal and in this order:

1. **Remove the m>4-at-2 skip; exact-only cert there.** For
   p=2, m=5/6 do NOT call `henselSquareCert` (search space
   8^5=32768 / 8^6=262144 per candidate is the cap being
   bypassed, not a cert to reinstate). Go straight to
   `exactSquareCert(P,R,2)`; accept ⇒ `certTag="exact"`,
   `exactCertAccepted++`, witness JSON text unchanged
   (`f mod P square in Q_v[y]/(P), exact-component ideallog,
   exporter-asserted` via existing witjson branch — no schema
   change). Reject ⇒ `uncert++`, candidate dropped, as now.
   Odd p m=5/6 path untouched (Hensel, as today).
2. **`exactSquareCert` mathematics unchanged**: factorpadic
   prec40, per-component nfinit + idealprimedec (must be 1),
   uniformiser check, idealstar mod pr^(2e+1), ideallog parity,
   degree checksum = m. No prec change, no new cert type. The
   only new shapes are deg-5/6 P and component degrees summing
   to 5/6.
3. **Error containment (new, required at this volume).** Today
   any `error()` inside exactSquareCert (repeated factor,
   nonintegral prec40 lift, non-irreducible factor, pi not
   uniformiser, degree checksum) kills the whole exporter.
   Over ~330 new tests one such candidate must not void the
   slot. Wrap: rename body `exactSquareCertInner`, wrapper
   `exactSquareCert` does timing/logging and
   `iferr(inner, E, -1)`. Sentinel -1 = error-reject: candidate
   uncertified, `exactErrors++` (new RESULT token), one
   exactDiag line with `reason=error` still printed (so line
   count = exactTests invariant survives), exactMs still
   accumulated in wrapper. Controls erroring count as control
   failures, never silently. `exactErrors>0` with <2 accepts =
   incomplete pool, kill criteria (§5) NOT triggered.
4. **Controls permanent.** Drop the `DIAG &&` gate on the
   Hensel-accepted p=2 control branch: every production run
   exact-tests the Hensel-accepted m3/m4 candidates (expected
   7 = m3 5 + m4 2, deterministic, they occur before m5 so cap
   starvation is impossible at any cap >70). Controls never
   touch certTag/exactCertAccepted/rows/JSON; RESULT keeps
   `exactControlTests/exactControlAccepted`. Driver acceptance
   (§3) requires 7/7 in the discharge run AND in any finding
   run quoted as pool evidence — a finding with controls <7/7
   is branch-2 bug evidence, not Route B exhaustion.
5. **Per-test logging permanent, early-break restored.** Print
   the exactDiag line unconditionally (tag `control` /
   `hensel_fail` for m3/m4, new tags `routeb_m5` / `routeb_m6`;
   m, coeffs, out, reason, comps, v2NormA, ms). All-components
   evaluation stays DIAG-only; production keeps first-failure
   break (reason = first failing component, as pre-diag).
   Invariant for driver: exactDiag lines == exactTests.
6. **Cap parameterised, default unchanged (prep raises
   nothing).** Replace both literal `exactTests<120` guards
   (control + hensel_fail/m5/m6) with `exactTests<EXACTCAP`,
   `EXACTCAP` from env `T17V4_EXACT_CAP`, default 120,
   validated integer, exporter errors if absent-but-set-invalid
   or <1. RESULT gains `exactCap=` and `exactCapHit=` tokens.
   `exactCapHit=1` iff a cert-stage candidate was skipped for
   cap while span<16; on cap hit at v=2 break out of Family C
   enumeration (reserve fill + iso completion still run — do
   not burn exporter900 on candidates that cannot certify, and
   do not set `done`, which would skip reserve fill semantics).
   Stop-at-16/16 (`done`) unchanged and takes precedence:
   filling span exactly at cap is `exactCapHit=0`.
7. Header comment updated: Route B pool, controls permanent,
   cap env + default 120, error containment. Toy unchanged
   (6 tests, pass vector `[1,0,1,0,1,1]`); add no toy cases
   that need CAS to validate — m5/m6 shape is covered by
   verifier fixtures (§2) + the slot itself.

Rejected optimisation, do not add: early exit when
`#rows+#reserve>=target` — reserve rows are only within-place
new vs rows-at-insertion, not mutually independent, so it can
strand span <16. Cap burn on reserve candidates is priced in
§4; `exactCertAccepted` counts acc+reserve, JSON exact rows
are the ones actually used — quote both, they may differ.

## 2. Verifier design (`verify_t17_v4.py`, same edit slot)

Current blocker: unconditional
`rep.check(not (v == 2 and m > 4), …Hensel cap m<=4)`.
Degree range 3<=m<=6, monic, separable, exact-Fraction norm
Q_v-square recomputation, and the exact-component branch
(skips Hensel re-search) already exist. Change only the gate:

- Allow v=2, m=5/6 **iff** cert text is the exact-component
  form: contains `exact-component ideallog`, `Q_v[y]/(P)`,
  `exporter-asserted`, and does NOT contain `Hensel`
  (existing exact-branch checks, reused verbatim).
- v=2, m>4 with a Hensel cert text stays an ERROR, explicitly.
  This must not fall through to `hensel_square_cert`: its
  cap=200000 returns None at 8^6=262144 and the current
  `hensel is not False` check would pass an m6 Hensel row
  vacuously. The explicit reject is the whole point of the
  branch; m5 Hensel (8^5 under cap) is rejected too — exporter
  never emits it, verifier must not accept a shape no exporter
  produces.
- Norm-square necessary condition still recomputed exactly at
  m=5/6 (resultant, Fractions — cheap, no cap issue).
  Exporter-asserted warning text unchanged; ALGEBRAIC-B2a
  warning still iff iso witnesses present.
- Header doc: ceiling line updated (m5/6 at v=2 exact-only),
  quotable state unchanged until discharge.

Self-test fixtures to add (light, exact arithmetic only;
author constructs and verifies norm-square coeffs in Python
before pinning — do not copy the deg-3 fixture coeffs into a
deg-5/6 slot unverified):
m5 exact accepted; m6 exact accepted; m5 Hensel rejected;
m6 Hensel rejected (the None-vacuity mutation — must fail for
the explicit-gate reason); m5 exact missing
`exporter-asserted` rejected; m6 exact claiming Hensel
rejected. Existing exact/Hensel/iso fixtures unchanged.

## 3. Driver design (`t17_v4_dispatch.py`, same edit slot)

- Repin BOTH exporter and verifier sha256 in the same edit
  (gate() refuses drift; a prep that lands code without pins
  self-defeats). t16 files/pins untouched — do not copy m5/6
  to t16 in this slot, disjoint scope.
- New mode `--run-routeb-slot` (+ `--print-routeb`): toy gate,
  then exporter with env `T17V4_EXACT_CAP=400` set by driver
  (single source; no env inheritance from workflow args),
  verifier, acceptance. Frozen otherwise: toy120/exporter900/
  verifier300, inner1500, timeout60, ref
  `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, RESULT+EXIT in
  slot.log or vacuous. `--run-slot` unchanged in shape: cap
  env unset ⇒ 120, accept() exactTests<=120 — but accept()
  gains controls 7/7 + exactDiag-lines==exactTests +
  exactCap/exactCapHit token presence, since controls/logging
  are now permanent.
- Route B acceptance = iso_next §4, all same run: isoUsed=0,
  kerDimUpper=kerDim, gate=PASS_threshold (not _iso_upper),
  `place v=2 span=16/16`, exactCertAccepted>=1 with count
  quoted (>=2 expected; 1 + span filled stated is acceptable
  per §4 wording — do not hard-fail a certified discharge on
  the count), exactTests<=400, exactCap token ==400,
  exactMs>=0, controls 7/7, exactDiag lines == exactTests,
  verifier PASS 0 errors no ALGEBRAIC-B2a, JSON fresh in-slot,
  no iso witness/pool keys, exact witness key set + cert text
  exact (existing checks). exactCapHit quoted, not a failure
  if discharged (rows used are certified either way).
- Finding classification in RESULT extra (ok=0 unless
  discharged): `routeb_discharged` / `routeb_exhausted_lt2`
  (capHit=0, exactErrors=0, controls 7/7, m5 tried=972 and
  m6 tried=2916 lines present, <2 accepts — only this
  triggers §5 kill) / `routeb_truncated_cap` (capHit=1:
  proves nothing beyond truncation, never quote as
  exhaustion) / `routeb_partial1` (isoUsed=1,
  kerDimUpper=6: re-price as new ask, no auto second tranche)
  / `routeb_incomplete` (exactErrors>0 or controls !=7/7 or
  diag-line mismatch: branch-2/incomplete handling).
- Driver self-test mutations add: exactTests=401 rejected;
  exactCap token 120 in routeb mode rejected; controls 6/7
  rejected; capHit=1 + <2 accepts classified truncated not
  exhausted; exactErrors=1 classified incomplete.

Preflight for the prep slot (light, swarm111 pattern):
driver `--check` + `--self-test`, verifier `--self-test`,
GP toy + full-file parse with marker printed after checked
code (EXIT:0 alone proves nothing in GP), grep exporter for
`gettime()` (comment only) and for literal `<120` exact guards
(none left). No production enumeration locally.

## 4. Cap400 pricing (decision owed — NOT raised here)

This prep does not raise the cap: default stays 120, Route B
mode exists but dispatching it at 400 is the explicit
Jason/main decision iso_next §1 branch 1 step 2 names. No
dispatch is authorised by this file.

Volume, from measured m3/m4 cert-stage arrival rates
(32/500 m3, 38/324 m4, post normpass+rowCode filter — the
correct denominator, since m5/m6 arrivals all go exact):

- Baseline already spent before m5: 63 Hensel-fail + 7
  controls = 70 exact tests. Cap400 leaves **330** for m5+m6.
- m5 arrivals: 972 × (6.4%..11.7%) ≈ **62..114** — m5 pool
  exhausts inside budget at either rate.
- m6 arrivals: 2916 × (6.4%..11.7%) ≈ **187..342** — m6
  exhausts only at the low rate; at the m4 rate total demand
  ≈ 70+114+342 = 526 > 400 and the run truncates inside m6
  (capHit=1, `routeb_truncated_cap`, kill not triggered).
  Cap400 is sized to m5-full + m6-partial-or-full, not to a
  bound; stop-at-16/16 (only 2 accepts owed) means realised
  tests may be far fewer. Enumeration order m5 before m6 is
  therefore load-bearing, not cosmetic.
- No-decision fallback (cap120): leaves 50 tests, truncates
  inside m5 at the high rate — a finding then proves nothing
  beyond truncation. Minimum viable cap for a meaningful
  Route B test is >70 (baseline) and, to exhaust m5, ≳185.

Wall clock: unpriceable by author (diag per-test ms not read;
no GHA query permitted). Dispatch gate for main, computed from
diag slot.log before dispatch: projected exactMs ≈
70·median_diag_ms + 330·k·median_diag_ms with k>1 for deg-5/6
factorpadic/nfinit/idealstar (k unmeasured; price k=1.5 and
k=3 as sensitivity, do not dispatch on k=1). Require
projected exactMs + diag non-exact exporter time to leave
headroom inside exporter900 (iso_next threshold: 400-test
exactMs ≲600s). If it does not fit: cut cap to the fitted
number and state it (truncation semantics accepted in
advance) or ask Jason for an exporter-cap change — do not
dispatch a slot projected to time out and call it a test.
Other caps frozen; attempts classify cap 20000 not binding
(m5+m6 tried 3888, attempts increments only on normpass).

Cost summary: 1 light prep slot (exporter+verifier+driver+
fixtures+pins+preflight), 1 cap decision (the number 400, or
a fitted smaller number), 1 GHA heavy slot. Buys no Lean, no
prec/N change, no delta/GRH movement.

## 5. Kill / acceptance (pre-registered, from iso_next §3–§4)

- Kill Route B only on `routeb_exhausted_lt2` as classified
  in §3. Truncated/incomplete/partial outcomes do not kill
  and do not auto-authorise more: each re-prices as a new ask
  with observed yield stated. No bounds widening (Bnd), no
  m>6, no second cap raise without new named idea + fresh
  Jason/main decision.
- On kill: accept isoUsed=2 / kerDimUpper=7 quoting, cond2
  spec stays unstaffed, t17 deprioritised. Route C still needs
  a named extra local condition, not compute.
- Any discharge with kerDim != 5 or moved d0Coords/coords
  voids swarm112 cond2 pins as written: stop, re-spec dated,
  never edit pins silently. GRH label, delta_paid=0 unchanged
  by discharge; only then pin re-export sha256 in cond2 spec
  successor and staff its §6 generator slot.

RESULT swarm112_t17_routeB_prep precondition=genuine_routeA_closed_only isoUsed=2 kerDim=5 kerDimUpper=7 span_v2=14/16 owed_rows=2 exporter=m56_exact_only_no_hensel_error_containment_controls_permanent_logging_permanent_cap_env_default120 verifier=m56_v2_exact_only_hensel_explicit_reject_no_none_vacuity driver=routeb_mode_cap400_token_controls7of7_finding_classes pins=both_repinned_same_edit cap400=priced_baseline70_m5_62to114_m6_187to342_total319to526 decision_owed=1 cap_raised=0 dispatch_by_author=0 kill=routeb_exhausted_lt2_only cond2_emit_authorised=0 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: cap decision sits between prep and dispatch in
  iso_next ordering, so the prep had to be designed
  cap-agnostic (env parameterisation + driver-set 400) rather
  than the simpler literal edit — a literal `<400` in prep
  would have pre-empted Jason's decision. Diag per-test ms
  and verdict are not in any draft artefact and GHA queries
  were forbidden, so wall-clock pricing is a formula + gate
  for main, not a number.
- Guessed: m5/m6 cert-stage arrival rates extrapolated from
  m3/m4 (no m>=5 data at v=2 exists — pool was skipped);
  per-test cost multiplier k=1.5..3 for deg-5/6 (unmeasured);
  controls stay exactly 7 (deterministic enumeration, driver
  fails closed if not); error containment via iferr wrapper
  assumed GP-semantics-safe at call sites (prep slot must
  toy/parse-verify, incl. exactTests/exactMs accounting on
  the error path).
- Rule that would help: prep specs for a capped tranche state
  the budget decomposition (baseline vs new pool) and the
  truncation-vs-exhaustion classification up front, as here —
  "cap400" alone hides that 70 is pre-spent and that a
  truncated finding must not trigger kill criteria.
