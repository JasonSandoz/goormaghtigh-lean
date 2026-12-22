# swarm127 — t17 Route B dispatch preflight (cap120 state)

Date: 2026-12-22. FAST preflight only: **no dispatch, no GHA, no
git, no Lean, no cap raise.** Cap400 remains Jason's decision.

## Verdict

**READY to dispatch the moment Jason approves cap 120→400** —
every mechanical gate below passes today. **NOT dispatchable at
cap120 as a substitute:** there is no cap120 Route B mode in the
driver (`--run-routeb-slot` hard-sets `T17V4_EXACT_CAP=400`
in-driver, single source, no env inheritance), so dispatching
Route B *is* the cap400 decision. A hypothetical cap120 run
truncates inside m5 (baseline 70 of 120 spent, ~50 left vs m5
arrivals ≈62–114) → `routeb_truncated_cap`, proves nothing
(swarm121). Do not dispatch `--run-slot`/`--run-diag-slot`
(scrub to 120) as a Route B proxy; diag semantics describe the
pre-Route-B pin.

State quotable: t17 GRH-conditional, kerDim=5, **kerDimUpper=7**
(quote upper), isoUsed=2, v=2 true span 14/16, 2 rows owed,
span computed-kernel 5/5 (crack30), cond2 emit_authorised=0,
GRH=1, delta_paid=0, closes=0. Route A genuinely closed
(diag GHA 50900521298, exactCertAccepted=0/70, control 7/7).
No Route B run on record (no `finding=routeb*` in any log/md
outside spec/prep docs; no drift since swarm121).

## Checklist (checked 2026-12-22, this lane)

- [x] Exporter `drafts/t17_selmer_fast_v4.gp` sha256
  `6bd5c297…174b046` = driver `EXPORTER_PIN`, = swarm112 impl pin.
- [x] Verifier `drafts/verify_t17_v4.py` sha256
  `39665be9…ecb4` = driver `VERIFIER_PIN`; exact-component
  branch present (18 hits).
- [x] Driver `drafts/t17_v4_dispatch.py` sha256 `6a30468c…2f220`
  = swarm112 impl pin (no drift in any of the three files).
- [x] `python3 drafts/t17_v4_dispatch.py --check` →
  `RESULT … mode=check ok=1 fail=none`, EXIT:0.
- [x] `--self-test` → `ok=1 mutations=13 gate_checked=1
  diag_fixtures=5 routeb_fixtures=9`, EXIT:0.
- [x] `--print-routeb` → prints exact dispatch command below,
  `ok=1`, EXIT:0 (printed only, NOT run).
- [x] Cap default 120 in exporter (`EXACTCAP=120`, env
  `T17V4_EXACT_CAP` digits-validated); cap400 set only inside
  `--run-routeb-slot`; other modes scrub env to 120.
- [x] Route B shape in exporter: p=2 m5/m6 exact-only
  (`routeb_m5`/`routeb_m6` tags, no Hensel there), controls +
  exactDiag logging permanent, error containment sentinel -1.
- [x] Workflow `.github/workflows/heavy-slot.yml` accepts
  kind/target/args/inner_timeout_seconds/timeout_minutes;
  concurrency per kind+target; target-exists guard on ref.
- [x] Spec/decision docs on disk: `swarm117_t17_routeb_spec.md`,
  `swarm116_cap400_decision_card.md` §1 (C19 cap400 is a
  separate decision; yes to one ≠ yes to other).
- [x] No stale output to confuse acceptance:
  `drafts/t17_selmer_fast_v4.json` absent (fresh JSON required).
- [ ] **Jason: approve one t17 Route B slot at exact cap400**,
  all other caps frozen, kill on `routeb_exhausted_lt2` only.
  ← sole substantive blocker.
- [ ] Main: commit/push head so pins above are on ref
  `Goormaghtigh.goormaghtigh_conjecture.R1.H2` (not checked
  here — git out of scope for this lane; wrong ref = vacuous).
- [ ] Main: dispatch (below), then read slot.log RESULT+EXIT.

## Dispatch (main only, after Jason yes — do not run from here)

```
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=python -f target=drafts/t17_v4_dispatch.py \
  -f args="--run-routeb-slot" \
  -f inner_timeout_seconds=1500 -f timeout_minutes=60
```

Frozen caps: exact 400 (the decision); toy120 / exporter900 /
verifier300 / inner1500s / timeout60min. Pool order: baseline
70 (63 Hensel-fail + 7 controls), m5 (972 tried) before m6
(2916), stop at 16/16. Pricing: 330 exact tests for m5+m6;
m5 ≈62–114, m6 ≈187–342 — cap400 is not a bound; projected
exact ≈104s ≪ exporter900.

## Acceptance / kill (from slot.log, correct ref only)

- Accept only `finding=routeb_discharged ok=1` **and** `EXIT:0`
  (missing RESULT = failure even at EXIT:0): isoUsed=0,
  kerDimUpper=kerDim, gate=PASS_threshold, span 16/16,
  exactCertAccepted≥1 quoted (≥2 owed), exactTests≤400,
  exactCap token 400, exactDiag lines = exactTests,
  controls=7/7, verifier PASS 0 errors, no ALGEBRAIC-B2a,
  fresh JSON, no iso keys/witnesses. Then pin re-export sha256
  in cond2-spec successor; kerDim≠5/coords moved ⇒ cond2 pins
  void, re-spec, never edit pins to fit.
- Kill only `routeb_exhausted_lt2` (capHit=0, exactErrors=0,
  controls 7/7, m5=972+m6=2916 tried, <2 accepts) → accept
  isoUsed=2/kerDimUpper=7, cond2 unstaffed, stop producer spend.
- Non-kill: `routeb_truncated_cap` (proves nothing),
  `routeb_partial1` (isoUsed=1, upper 6; re-price, no auto
  tranche), `routeb_incomplete` (finding, not evidence).
  Cap>400 / bounds / m>6 / second tranche / C19 cap400: each a
  fresh priced Jason ask.

RESULT swarm127_t17_preflight ready=1_except_jason_cap400_and_main_push_dispatch pins=exporter_6bd5c297_verifier_39665be9_driver_6a30468c_all_match_swarm112 check_ok=1 selftest_ok=1_mutations13_routeb_fixtures9 print_routeb_ok=1_not_dispatched cap_default=120 cap120_routeb_mode=none_driver_hardsets400 cap120_substitute=truncates_m5_proves_nothing_do_not_dispatch routeA=genuine_closed isoUsed=2 kerDimUpper=7 owed_rows=2 routeb_run_on_record=0 decision_owed=jason_cap120to400 GRH=1 delta_paid=0 closes=0 dispatched=0 EXIT:0

## Friction footer

- Trouble: "preflight at cap120" is ambiguous — cap120 is the
  current frozen state, but Route B has no cap120 mode, so the
  useful answer is "ready except the decision", which swarm121
  already stated; this lane adds only same-day pin/self-test
  re-verification.
- Rule: preflight briefs for a gated slot should say "re-verify
  pins+selftest, report drift only" and name the decision card;
  main should put the one-line cap400 ask to Jason or park t17.
- Expected effect: no further t17 lanes until Jason answers;
  dispatch is then a copy-paste, not another audit.
