# swarm112 — t17 Route B prep implementation

Date: 2026-12-21. Light only: no git/Lean/GHA/CAS-heavy, no
dispatch, cap NOT raised (env default 120). Implements
`drafts/swarm112_t17_routeB_prep.md` exactly; precondition
(diag verdict `genuine_routeA_closed`) not re-asserted here —
dispatch remains the Jason/main decision. Quotable state
unchanged: t17 GRH-conditional, kerDim=5, kerDimUpper=7,
isoUsed=2, span v=2 14/16, cond2 emit_authorised=0, closes=0.

## Files changed (only these + this note)

- `drafts/t17_selmer_fast_v4.gp`
  sha256 `6bd5c2972a333101e56754bd05c7f6b4f9354a9975de603f8aa9ac775174b046`
  (was `d54c2749…`, prep pin matched before edit; no conflict)
- `drafts/verify_t17_v4.py`
  sha256 `39665be95cf2561bd7619ce4f9d17d42b327c7b666bddf18cd320ee537e6ecb4`
  (was `a4d4c2c7…`)
- `drafts/t17_v4_dispatch.py`
  sha256 `6a30468c7292a59d53ca09ed8c829aec9c1c59b150346f1ccc1205a71662f220`
  (both pins repinned in same edit; t16 untouched)

## Exporter

- p=2 m=5/6 skip removed; exact-only there, `henselSquareCert`
  never called at m5/6 (tags `routeb_m5`/`routeb_m6`); odd-p
  m5/6 Hensel untouched. `exactSquareCert` mathematics
  unchanged (factorpadic prec40 etc.).
- Error containment: body renamed `exactSquareCertInner`;
  wrapper `exactSquareCert` does exactTests++/timing/logging +
  `iferr(inner,E,-1)`. Sentinel -1 = error-reject,
  `exactErrors++`, exactDiag `reason=error` line still printed
  (partial comps preserved), exactMs accumulated in wrapper.
  All call sites test `==1`, so -1 never counts as
  accept/control pass (GP -1 is truthy).
- Controls permanent: `DIAG &&` gate dropped; every run
  exact-tests Hensel-accepted p=2 m3/m4 (expected 7); controls
  never touch certTag/exactCertAccepted/rows/JSON. A control
  skipped for cap (only possible cap<=70-ish) does not set
  exactCapHit (its row is Hensel-certified) but driver then
  fails controls 7/7 / classifies incomplete — fail-closed.
- exactDiag logging permanent (tag/m/coeffs/out/reason/comps/
  v2NormA/ms, comps collected always); DIAG now only switches
  all-components vs production first-failure break.
  Invariant exactDiag lines == exactTests (toy included).
- Cap parameterised: `EXACTCAP` from env `T17V4_EXACT_CAP`,
  default 120, digits-only validated before eval, canonical
  integer >=1 else `RESULT t17_selmer FAIL …` + `quit(1)`
  (top-level `error()` alone does not stop GP reading the
  file — caught in preflight, toy false-greened). Both literal
  `<120` guards replaced. RESULT gains `exactErrors=`,
  `exactCap=`, `exactCapHit=`. exactCapHit=1 iff cert-stage
  candidate skipped for cap while span<target; then Family C
  enumeration breaks (famCBreak through var/code/mi loops,
  per-m summary still printed) without setting `done`, so
  reserve fill + iso completion still run. Stop-at-16/16
  precedence unchanged. No reserve early-exit added.
- Header updated; toy unchanged (6 tests, `[1,0,1,0,1,1]`).
- Note: diag mode with the new exporter also enters the m5
  pool at cap120 (truncates); diag verdict semantics describe
  the pre-Route-B pin (driver header notes this).

## Verifier

- Unconditional m>4-at-2 reject replaced by explicit gate:
  v=2, m=5/6 allowed iff cert contains `exact-component
  ideallog` + `Q_v[y]/(P)` + `exporter-asserted` and not
  `Hensel`. Hensel cert there is an explicit ERROR and does
  NOT fall through to `hensel_square_cert` (no None vacuity
  at 8^6; m5 Hensel rejected too). Norm-square still
  recomputed exactly at m5/6; warnings unchanged.
- Fixtures added (coeffs constructed + norm verified in exact
  arithmetic at t=5 fixture f before pinning): m5
  `[0,1,0,0,0,1]` norm 257, m6 `[1,0,0,0,0,0,1]` norm 7769
  (both Q_2 squares, separable); m5/m6 exact accepted; m5/m6
  Hensel rejected with explicit-gate reason asserted (m6
  `hensel_square_cert is None` pinned); m5 exact missing
  exporter-asserted rejected; m6 exact claiming Hensel
  rejected. Existing fixtures unchanged.

## Driver

- Both pins repinned same edit. New `--run-routeb-slot` +
  `--print-routeb`: toy gate, exporter with driver-set
  `T17V4_EXACT_CAP=400`, verifier, acceptance. Driver is the
  single T17V4_* source: `run()` env None scrubs inherited
  keys; run-slot/diag scrub cap (=>120), toy scrubs cap/diag.
  Frozen toy120/exporter900/verifier300, inner1500,
  timeout60, ref `Goormaghtigh.goormaghtigh_conjecture.R1.H2`.
- `accept(...,cap)`: exactTests<=cap, exactCap token ==cap,
  exactCapHit/exactErrors tokens, controls 7/7, exactDiag
  lines == exactTests — in every mode. Route B discharged =
  prep §3 list (isoUsed=0, kerDimUpper=kerDim,
  PASS_threshold, span 16/16, exactCertAccepted>=1 quoted,
  <=400, exactCap=400, exactMs>=0, controls 7/7, diag lines,
  verifier PASS 0 errors no ALGEBRAIC-B2a, fresh JSON, no iso
  witness/pool keys, exact witness key set + cert text;
  exactCapHit quoted, not a discharge failure).
- Finding classes in RESULT extra, ok=0 unless discharged:
  `routeb_discharged` / `routeb_exhausted_lt2` (capHit=0,
  exactErrors=0, controls 7/7, m5 tried=972 + m6 tried=2916
  lines, <2 accepts — only kill trigger) /
  `routeb_truncated_cap` (capHit=1) / `routeb_partial1`
  (isoUsed=1, kerDimUpper=6) / `routeb_incomplete`
  (exactErrors>0, controls !=7/7, diag mismatch, verifier
  fail, or unclassified). Precedence: discharged >
  incomplete > partial1 > truncated > exhausted > incomplete.
- Self-test mutations added: exactTests=401 rejected,
  exactCap=120 in routeb rejected, controls 6/7 rejected +
  incomplete, capHit=1+<2 truncated not exhausted,
  exactErrors=1 incomplete, partial1, exhausted (both tried
  lines required), plus run-slot controls/cap/diag mutations.

## Preflight (light, all run 2026-12-21)

- GP toy unset cap: `RESULT t17_v4_toy pass=1 r=[1, 0, 1, 0, 1, 1]
  tests=6 … exactTests=6` EXIT:0, no stderr syntax errors.
  Toy cap=400 same pass EXIT:0. Toy cap=`1;quit`/`abc`/`0`:
  `RESULT t17_selmer FAIL T17V4_EXACT_CAP invalid: …` EXIT:1.
- Full-file parse (/tmp copy, `main();` replaced by marker +
  light shape checks, cap=400): `PARSE_MARKER exactCap=400`,
  m5 `y^5+y,R=1` exact accept (comps deg 1+4), m6 `y^6+1,R=1`
  exact accept (comps deg 2+4), repeated factor `(y-1)^2`
  out=-1 reason=error exactErrors=1, `PARSE_DONE` EXIT:0.
  No production enumeration locally.
- Grep: `gettime()` comment only; no literal `exactTests<120`
  guards; no `DIAG && p==2` control gate.
- Verifier `--self-test`: PASS EXIT:0 (incl. 9 new routeb
  fixture lines).
- Driver `--check` ok=1 EXIT:0 (pins match), `--self-test`
  ok=1 mutations=13 diag_fixtures=5 routeb_fixtures=9 EXIT:0,
  `--print-routeb` prints heavy-slot line with
  `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`,
  args `--run-routeb-slot`, inner1500/timeout60, ok=1 EXIT:0.

Next (not done here): Jason/main cap400 dispatch decision +
wall-clock gate from diag ms (prep §4), then one GHA heavy
slot; RESULT+EXIT in slot.log or vacuous.

RESULT swarm112_t17_routeB_impl exporter=m56_exact_only_no_hensel_error_containment_controls_permanent_logging_permanent_cap_env_default120 verifier=m56_v2_exact_only_hensel_explicit_reject_no_none_vacuity_fixtures6 driver=routeb_mode_cap400_driver_set_controls7of7_finding_classes pins=both_repinned_same_edit cap_raised=0 dispatch_by_author=0 toy_pass=1 verifier_selftest=PASS driver_check=1 driver_selftest=1 parse_marker=1 exactErrors_sentinel=-1 cond2_emit_authorised=0 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: GP top-level semantics twice — multi-line `if`
  at top level silently skipped (toy false-green, cap parse
  never ran), then top-level `error()` not stopping file
  reading (invalid cap still ran toy). Both caught only
  because preflight checked stderr + invalid-cap behaviour,
  not just toy RESULT. Fixed with braced block + RESULT FAIL
  + quit(1), digits-only validation before eval.
- Guessed: control cap-skip not setting exactCapHit (row is
  Hensel-certified; driver controls-7/7 fails closed anyway);
  finding precedence incomplete > partial1 > truncated when
  classes overlap (spec lists classes, not precedence);
  exactErrors>0 allowed in a discharged run (certified rows
  stand, count quoted) per prep §1 "<2 accepts" wording.
- Rule that would help: GP preflight must include a negative
  control (invalid env / deliberate syntax probe) and stderr
  inspection — RESULT+EXIT:0 from GP proves neither parse nor
  top-level execution, as the header already warns for syntax.
