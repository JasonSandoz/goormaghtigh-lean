# swarm116 t17 Route B prep — precondition met, dispatch decision priced

Light read-only audit; this note only. No git/Lean/GHA/dispatch/execution.
Sources: `drafts/swarm116_t17_gha_audit.md`, STATUS.md t17 sections
(headline fold ~12:15 PST + t17 v3/iso rows), `drafts/t17_v4_dispatch.py`
header, `drafts/swarm112_t17_iso_next.md`,
`drafts/swarm112_t17_routeB_prep.md`, `drafts/swarm112_t17_routeB_impl.md`.

## Precondition now met (evidence)

Route B was pre-registered (swarm112) to fire **only** on diag verdict
`genuine_routeA_closed`. That verdict is now on record and quotable:

- GHA run 50900521298, heavy-slot, correct ref
  `Goormaghtigh.goormaghtigh_conjecture.R1.H2` @ `850d7101…`,
  2026-12-21T21:13:47Z–21:31:01Z, completed/success.
- `RESULT t17_v4_dispatch mode=run-diag-slot ok=1 fail=none
  verdict=genuine_routeA_closed kerDim=5 kerDimUpper=7 isoUsed=2
  exactCertAccepted=0 exactTests=70 exactMs=6888 control=7/7
  reasons={'accept': 7, 'unit_class': 63} GRH=1 closes=0` + final `EXIT:0`.
- Selmer line: rank=26, threshold=14, slack=9, kerDimUpper=7,
  gate=PASS_threshold_iso_upper, cond1=1, sigma_rank=35/35,
  certifyMode=0 certifyResult=0 (GRH-conditional), verifier PASS
  (0 errors, 4 warnings).
- Meaning: all 7 Hensel-accepted controls pass the exact-component
  test; all 63 non-control p=2 m3/m4 candidates reject `unit_class`.
  Route A exact-cert failure is genuine, not a production-shape bug.
  Branch 2 (bug hunt) and Branch 3 (unexpected accept) do not fire;
  Branch 1 (Route B pool widening) is the sole remaining iso path.

Unchanged by the diag: `isoUsed=2`, quote `kerDimUpper=7` never bare
`kerDim=5`, span gap not bought (span inside a kernel bounded above
by 7; STATUS headline t17 4/5, swarm112 5/5-in-computed-kernel —
neither is span-full in true Selmer), cond2 halving locked behind
iso discharge, `GRH=1`, `delta_paid=0`, `closes=0`. Diag is a
diagnostic finding, not an iso discharge, and does not itself
authorise Route B dispatch.

## Exact next computation (already implemented, not yet run)

Prep is landed, so no further code slot is owed first:
swarm112 Route B impl (exporter p=2 m5/6 exact-only, no Hensel there;
verifier m5/6-at-v=2 exact-only branch; driver `--run-routeb-slot`
sets exact cap 400 driver-side, no env inheritance; controls +
exactDiag logging permanent; pins repinned same edit; toy/verifier
self-test/driver check PASS, `cap_raised=0 dispatch_by_author=0`).

The one next computation is a single GHA heavy slot (main dispatches,
after commit+push of current head):

```
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=python -f target=drafts/t17_v4_dispatch.py \
  -f args="--run-routeb-slot" \
  -f inner_timeout_seconds=1500 -f timeout_minutes=60
```

(`--print-routeb` in the driver prints this line; not run here.)
Pool order load-bearing: baseline 70 exact tests (63 Hensel-fail +
7 controls), then m5 (972 tried, Bnd1) before m6 (2916 tried),
stop at v=2 span 16/16 — only 2 true rows owed. No bounds widening,
no m>6, no in-slot chaining past the pre-registered pool. Do not
re-run `--run-diag-slot` to re-derive the verdict: post-Route-B
exporter enters m5 at cap120 and truncates, so diag semantics
describe the pre-Route-B pin only.

## Caps

- Exact-test cap: **120 → 400** (the decision, see below). Default
  stays 120; `--run-slot`/`--run-diag-slot` scrub to 120;
  `--run-routeb-slot` sets `T17V4_EXACT_CAP=400` in-driver.
- Frozen otherwise: toy gp cap120, exporter gp cap900, verifier
  cap300, inner_timeout 1500s, timeout 60min, attempts classify
  cap 20000 not binding (m5+m6 tried 3888).
- Volume pricing (swarm112, m3/m4 cert-stage rates 32/500, 38/324):
  cap400 leaves 330 for m5+m6; m5 arrivals ≈62–114 (exhausts inside
  budget), m6 ≈187–342 (exhausts only at low rate; high-rate total
  ≈526 truncates inside m6). Cap400 = m5-full + m6-partial-or-full,
  not a bound. Cap120 fallback leaves 50, truncates inside m5 at
  high rate, proves nothing beyond truncation; minimum meaningful
  cap >70, m5-exhausting ≳185.
- Wall-clock gate now priceable from diag: exactMs=6888 over 70
  tests ≈98ms/test mean. Even at sensitivity k=3 for deg-5/6 tests,
  projected exact time ≈70·98ms + 330·3·98ms ≈104s, far under the
  ~600s exactMs ceiling inside exporter900 (iso_next §2). Main
  should still confirm with the diag per-test median from slot.log
  before dispatch (mean ≠ median; k unmeasured) — on the mean
  evidence the slot is not projected to time out, and no exporter
  cap change is needed.

## Acceptance / kill (pre-registered, same run)

`ok=1` only on `routeb_discharged`: RESULT+EXIT:0 in slot.log on
correct ref, isoUsed=0, kerDimUpper=kerDim, gate=PASS_threshold
(not _iso_upper), v=2 span 16/16 on certified rows,
exactCertAccepted≥1 quoted (≥2 owed rows; count stated),
exactTests≤400, exactCap token=400, exactDiag lines=exactTests,
controls 7/7, exactMs≥0, verifier PASS 0 errors no ALGEBRAIC-B2a,
fresh JSON, no iso keys/witnesses. Missing RESULT = failure even
at EXIT:0. Discharge closes no leaf, GRH/delta unchanged; only then
pin re-export sha256 in cond2 spec successor and staff its §6
generator slot. kerDim≠5 or moved coords voids cond2 pins — stop,
re-spec dated, never edit pins silently.

Other findings (`ok=0`, none auto-authorises more):
`routeb_exhausted_lt2` (capHit=0, exactErrors=0, controls 7/7,
m5 tried=972 + m6 tried=2916, <2 accepts — **only** this triggers
kill: accept isoUsed=2/kerDimUpper=7, cond2 unstaffed, t17
deprioritised, Route C still needs a named local condition);
`routeb_truncated_cap` (capHit=1, proves nothing beyond truncation,
kill not triggered); `routeb_partial1` (isoUsed=1, kerDimUpper=6,
re-price, no auto tranche); `routeb_incomplete` (exactErrors>0 /
controls≠7/7 / verifier fail — finding, not evidence).

## Jason approval vs standing defaults

Needs Jason (or explicit main decision recorded as such):
- **The cap400 dispatch itself.** Every source names it the explicit
  Jason/main decision (iso_next §1 branch 1 step 2: "the only
  decision owed in this branch"; routeB_prep §4 decision_owed=1;
  driver header: "Dispatching Route B at 400 is the explicit
  Jason/main decision; this file authorises no dispatch"). It is a
  cap raise (120→400), and standing rule is caps frozen / cap
  raises need Jason; the authorised defaults `1:R4b 2:defer 3:B+C
  4:B+D 5:hold-R3` do not name it. Precondition met ≠ authorised.
- Anything beyond one tranche: second tranche after partial1,
  cap >400, bounds widening, m>6, exporter900 change — each a fresh
  priced ask, never in-slot.
- R3 / submission: untouched, still held (default 5:hold-R3).

Within standing defaults (main, no new Jason ask):
- Dispatch mechanics once cap400 is approved: correct ref, frozen
  toy/exporter/verifier/inner/timeout caps, RESULT+EXIT audit of
  slot.log, md updates on material change, commit/push within the
  standing H2 scope.
- Reading/auditing the result against the pre-registered
  acceptance/kill classes above; quoting kerDimUpper=7 meanwhile.
- No-decision fallback exists but is not recommended: cap120
  truncation proves nothing beyond truncation and must not be
  quoted as pool exhaustion.

Recommended ask to Jason, one line: approve one t17 Route B GHA
slot at exact cap400 (all other caps frozen, kill on
routeb_exhausted_lt2 only) — yes/no; no other decision bundled.

RESULT swarm116_t17_routeB_prep precondition=genuine_routeA_closed_met run=50900521298 control=7/7 exactCertAccepted=0 exactTests=70 exactMs=6888 isoUsed=2 kerDim=5 kerDimUpper=7 next=one_gha_routeb_slot_m5_then_m6 exact_cap=120_to_400_decision_owed caps_frozen=toy120_exporter900_verifier300_inner1500_timeout60 wallclock_mean98ms_proj_k3_104s_lt600 kill=routeb_exhausted_lt2_only jason_owed=cap400_dispatch_only dispatch_by_author=0 GRH=1 delta_paid=0 closes=0 EXIT:0

Friction footer: STATUS.md headline (~12:15 PST) predates the diag
run, so t17 Route B state lives only in drafts (swarm112/116) —
main fold should add the verdict + cap400 decision to STATUS to
stop re-derivation; driver header's diag-semantics note (do not
re-run diag post-Route-B) is easy to miss and worth quoting in the
dispatch brief. Otherwise sources agreed; no git/Lean/GHA/dispatch
performed, this note only.
