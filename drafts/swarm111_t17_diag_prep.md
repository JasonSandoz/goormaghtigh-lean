# swarm111 — t17 diag slot prep (route A applied)

Date: 2026-12-21. Light only: no git/Lean/GHA dispatch/CAS-heavy
by author (GP toy + parse check + driver self-tests only).
Source: `drafts/swarm111_t17_iso_failure_diag.md` route A
(GHA 50896493486: isoUsed=2, exact 0/63, exactMs=-72318).

## Dispatch (main, after commit+push)

```
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=python -f target=drafts/t17_v4_dispatch.py \
  -f args="--run-diag-slot" \
  -f inner_timeout_seconds=1500 -f timeout_minutes=60
```

Caps unchanged/frozen: toy120 / exporter900 / verifier300,
inner1500, timeout60, exactTests cap120 (63 Hensel-fail +
7 controls = 70, no cap raise, no Jason decision owed).
`python3 drafts/t17_v4_dispatch.py --print-diag` prints this.

## What changed (only these files)

- `drafts/t17_selmer_fast_v4.gp`
  sha256 `d54c274906f47c57b9205fa7c9f7ece5d20340107bbdfc283fbd7ac18605a1d6`
  - getwalltime fix everywhere: `stage()`, `T0`, `exactSquareCert`
    (was gettime() reset-per-call misuse; exactMs and stage
    timings now quotable, exactMs>=0).
  - `T17V4_DIAG=1` (env-gated; production path unchanged):
    exact test also run on Hensel-accepted p=2 divpoly
    candidates (positive controls, expected 7 = m3 5 + m4 2).
    Controls never touch certTag/exactCertAccepted/rows/JSON;
    they count in exactTests/exactMs and new RESULT fields
    `exactControlTests`/`exactControlAccepted` (0/0 production).
  - Rejection-reason logging (diag only): one line per exact
    test, all components evaluated (no early break in diag):
    `exactDiag tag=control|hensel_fail m= coeffs=[ascending,
    matches divpoly cv=] out= reason=accept|valuation_odd|
    unit_class comps=[[deg,e,f,v|"zero",ideallog-parity],...]
    v2NormA= ms=` (per-test ms prices route B).
  - prec40 unchanged; optional prec80 piggyback dropped
    (diag doc: drop if slot time tight; per-test cost was
    unmeasured, that is what this slot measures).
- `drafts/t17_v4_dispatch.py`: EXPORTER_PIN repinned to above
  (verifier pin unchanged `a4d4c2c7...`); new `--run-diag-slot`
  + `--print-diag`; `diag_accept()` completeness gate +
  verdict; self-test diag fixtures. Production `--run-slot`
  acceptance (`accept()`) untouched.
- `drafts/t16_selmer_fast_v4.gp`: same gettime bug fixed
  (`stage()`/`T0`/`exactSquareCert`, 4 lines, timing only, no
  diag controls). New sha256
  `12b96c51fded234827f7a5f938520cd17f774a63c04f0504847f0c708c037979`.
- `drafts/t16_v4_dispatch.py`: exporter pin in `PINS` updated
  to the t16 hash above (verifier/v3-json pins unchanged), so
  t16 preflight does not refuse on drift.
- This file.

## Diag acceptance (driver, fail-closed)

`ok=1` = diag complete, NOT iso discharged: toy pass=1,
exporter RESULT present, JSON t=17, verifier PASS 0 errors
(ALGEBRAIC-B2a warning allowed, isoUsed=2 expected),
exactMs>=0, exactTests<=120, exactControlTests=7,
exactDiag lines == exactTests (7 tag=control), every diag
line carries reason/comps/v2NormA. Verdict in RESULT:
- `genuine_routeA_closed`: controls 7/7, exactCertAccepted=0
  => 0/63 genuine, route A dead at t17 with evidence; reason
  split + per-test ms price route B (cap decision + verifier
  m5/6 branch, separate brief).
- `bug_localised_production_shape`: any control rejects =>
  exactSquareCert false-negative at production shape, route A
  revives, bug hunt (prec vs logic) next.
- `unexpected_exact_accept`: controls 7/7 but a Hensel-fail
  candidate now exact-accepts (non-determinism/shape change;
  quote isoUsed from same RESULT, do not assume discharge).

## Preflight (author, light, 2026-12-21)

- `t17_v4_dispatch.py --check` ok=1 (both pins match);
  `--self-test` ok=1 mutations=10 diag_fixtures=5;
  `--print-diag` ok=1. All EXIT:0.
- `t16_v4_dispatch.py --self-test` ok=1 fixtures=8 EXIT:0
  (pins incl. new t16 exporter hash match).
- GP toy (sage-env gp, timeout120): t17 `T17V4_TOY=1
  T17V4_DIAG=1` pass=1 r=[1,0,1,0,1,1], 6 exactDiag lines
  with correct reason/comps/v2NormA (incl. zero-component
  v2NormA=inf case), EXIT:0; t16 toy pass=1 EXIT:0.
- Full-file GP parse check (definitions only, main/quit
  stripped in /tmp scratch): PARSE_OK t17 + t16, EXIT:0 —
  call-site control branch syntax covered; production
  enumeration itself not run locally (slot does that).
- No v4 JSON in tree for t17/t16 (slot JSON provably fresh).

RESULT swarm111_t17_diag_prep diag_ready=1 controls=7 expected_exactTests=70 cap120_hit=0 getwalltime_fix=t17+t16 t17_pin=d54c2749 t16_pin=12b96c51 preflight=check+selftest+toy+parse EXIT:0 dispatch=main_run_diag_slot isoUsed=2 kerDimUpper=7 GRH=1 delta_paid=0 closes=0

## Friction footer

- Slowed by: gp not on PATH (sage-env path needed, header
  knew); first parse check was vacuous (`quit;` before marker,
  GP exits 0 on syntax error anyway) — redone with marker
  printed. Driver print-block edit failed once on backslash
  escaping in a heredoc; earlier edits had already landed, so
  state had to be re-read before continuing.
- Guessed: control count 7 assumes enumeration/rowCode order
  reproduces 50896493486 exactly (deterministic code, same
  caps; driver fails closed if !=7 rather than assuming).
  Diag all-components evaluation adds ideallog calls after
  first failure — cost unmeasured, bounded by 70 tests.
- Rule that would help: syntax/parse checks must print a
  marker after the checked code (EXIT:0 proves nothing in
  GP); grep new exporter code for `gettime()` before dispatch
  (only the explanatory comment remains in t17, none in t16).
