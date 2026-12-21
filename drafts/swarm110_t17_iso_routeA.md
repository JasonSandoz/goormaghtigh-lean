# swarm110 — t17 iso discharge Route A: producer + acceptance spec

Date: 2026-12-21. Light only: no git/Lean/heavy/GHA/CAS run by
author; grep + JSON read only. This file is the only write.

## 0. Bottom line

Route A for t17 is **already built and dispatchable in shape, not
yet run**: exporter `drafts/t17_selmer_fast_v4.gp`, verifier
`drafts/verify_t17_v4.py` (exact-component branch present), driver
`drafts/t17_v4_dispatch.py` (pins match current bytes, §3). No
`drafts/t17_selmer_fast_v4.json` exists and no v4 RESULT is in any
`drafts/*.log` — discharge is still owed, one GHA heavy slot.

Two pre-dispatch fixes recommended to main (§5): provenance
script-name/flags stale in v4 JSON emit, and dispatch acceptance
under-checks RESULT/JSON. Neither blocks the mathematics; both
block quoting the re-export cleanly. Fixing the exporter changes
its pin — update `EXPORTER_PIN` in the same edit.

Until a v4 slot returns RESULT + JSON + verifier PASS with
`isoUsed=0`: quote whole — t17 GRH-conditional
(certifyMode=0/certifyResult=0), kerDim=5, **kerDimUpper=7**,
isoUsed=2, threshold=14, slack=9, cond1=1, sigma_rank=35/35.
Never bare kerDim=5 as exact s. H2 open; `delta_paid=0`,
`closes=0`; iso discharge alone closes no leaf (span still 4/5,
one x4=1 generator owed — `drafts/swarm108_t17_enlarged_feasibility.md`).

## 1. Baseline being replaced (v3, in hand)

`drafts/pari_20261220_t17_selmer_v3_retry2.log` RESULT:
`rank=26 kerDim=5 threshold=14 slack=9 kerDimUpper=7
gate=PASS_threshold_iso_upper Md0ok=1 kerEqD0=0 certOk=1
certifyMode=0 certifyResult=0 sigma_rank=35/35 cond1=1 g0ok=1
isoUsed=2 depUsed=0`, EXIT:0.
Export `drafts/t17_selmer_fast_v3.json` sha256
`7c4f7f18f98d12ada29b63b87712fd05d5e5925baeb601dda063ae1268808769`;
verifier PASS 0 errors/4 warnings (`drafts/t17_v3_verify.log`),
incl. ALGEBRAIC-B2a iso warning.

v=2 span: true rows 14/16, iso-completed to 16. Witnesses:
26 total (point 12, quadpair 5, divpoly 7, iso 2); iso rows are
`localWitnesses[14]` (pool support index [3]) and `[15]`
(support [5,7,8,9,11,12,16]) over 77 pool labels, plus top-level
`pairingPool` (77×77) + `isoPoolLabels` (77) carried solely for
them. All other places hit span target on certified rows; iso is
v=2-only. Divpoly v=2 in v3: m3 tried=500 normpass=308
uncertifiedIndependent=27 accepted=5 span=12/16; m4 tried=324
normpass=140 uncertifiedIndependent=36 accepted=2 span=14/16;
reserve=0 both. m=5/6 skipped (Hensel cap) — Route A does not
open them (that is Route B, separate decision, no chaining).

Why rows are missing: `henselSquareCert(P,R,2)` searches unit s,
coeffs in [0,8), s²≡R mod (P,8) — sufficient, not necessary.
Every uncertifiedIndependent candidate already passed separable
P, norm-square `issquareQp(NormA,2)`, and within-place row
independence (`rowCode` code 1 accept / code 2 reserve). Only
the square-in-`A_2=Q_2[y]/(P)` proof is missing.

## 2. Exact tests owed — is it ≤63?

**63 is the expected budget, not a guaranteed bound. Hard cap in
code is 120; keep it.**

- Budget arithmetic: 27 (m3) + 36 (m4) = 63 Hensel-failed
  independent candidates in the v3 run. That is the pool Route A
  retests, same enumeration order/bounds/variants, m3 then m4,
  Hensel first pass, exact test only on Hensel failure at p=2
  (`t17_selmer_fast_v4.gp:911-914`).
- Why not a theorem: `rowCode` independence is relative to the
  *current* row set. An exact-accepted row rotates the v=2 span
  subspace, so a candidate dependent (code 0, never counted) in
  v3 can become independent + Hensel-fail in v4 and consume a
  new exact test; conversely early span-fill (16/16 ⇒ `done`)
  or new dependencies cut tests. Reserve (code 2) exact accepts
  also count in `exactCertAccepted` without immediately filling
  span, so search continues past them.
- Code guard: `exactTests<120` before each call; past cap,
  candidates fall back to `uncert++` (iso may survive — a
  finding, not silent extension). `exactTests` counts every
  `exactSquareCert` call incl. cache hits; toy runs in a
  separate process and does not pollute the production count.
  Per-(v,m) log lines print `uncertifiedIndependent`,
  `exactCertAccepted`, `exactTests`, `exactMs`; RESULT repeats
  the totals.
- Audit rule for main: `exactTests≤63` = as budgeted.
  `63<exactTests≤120` = acceptable only with span-shift
  explanation from the per-m lines; do not reject on count
  alone, do not quote "≤63 tests" as a proved bound.
  Tightening the cap to 63 is **not** recommended: it risks a
  false partial (isoUsed=1) from legitimate span-shift tests.

Exact test itself (`exactSquareCert(P,R,p)`, v4:154-191):
`factorpadic(P,2,40)`; per component factor F (assert exponent
1, integral lift at prec 40, exactly one prime above 2,
uniformiser check, degree checksum Σdeg F = deg P = m∈{3,4});
R square in A₂ iff square in every component: alpha=0 passes
that component, else `idealval` even + `ideallog` even mod
pr^(2e+1) via `idealstar(...,2,2)`, mirroring `squareInQuad`.
Component data cached per (Vec(P),p). Any assert error
(repeated factor / nonintegral lift / npr≠1 / degree checksum)
kills the slot loudly — that is a precision/implementation
finding to price separately, never raise prec in-slot.

Toy gate owed in-slot before production (driver enforces):
`T17V4_TOY=1` runs 6 cases, expects
`RESULT t17_v4_toy pass=1 r=[1,0,1,0,1,1] tests=6 prec=40
issquareQp0=0` and no stage lines — covers split P
(y²−y: components Q₂×Q₂, alpha=0 in one), non-unit square
(y²−8y, R=1: the Hensel-missed edge), odd-valuation and
unit-class non-squares. Verifier self-test mutations (exact
accepted; missing `exporter-asserted` rejected; Hensel-claiming
exact text rejected) live in `verify_t17_v4.py` — main runs
`--self-test` light before dispatch (§4); driver does not.

## 3. Producer spec (what main runs)

Artefacts + pins (recomputed this slot; drift = STOP):

| file | sha256 |
|---|---|
| `drafts/t17_selmer_fast_v4.gp` | `9bc59063fab9dabec5567d00bed5030b4e802e20b7711a2f62408928e30e3c8a` |
| `drafts/verify_t17_v4.py` | `a4d4c2c73ddbb0ffa1f1f0f292646a2e759fc3df69248dfdbc8ec4dffee84ddb` |
| `drafts/t17_v4_dispatch.py` | `2a6b31b9bd85b5647e2bc778a7d61efbd54478b00c22e4a0239d9dff8f57d580` |
| baseline `drafts/t17_selmer_fast_v3.gp` | `2dfc778febb925c09a2ca8f4bcf812ab042e3a88acfb3570ef343c9ea335503e` |

Exporter = v3 byte copy + exactSquareCert + certTag in wit
tuple + witjson cert text by tag + RESULT counters; v3 baseline
untouched. Verifier = generic schema-v2 + exact branch: cert
text containing `exact-component ideallog` must also contain
`Q_v[y]/(P)` + `exporter-asserted`, must not claim Hensel, skips
Hensel re-search; shape/monic/separable/m≤4-at-2/norm-square
checks unchanged. Honesty unchanged in kind: exact-component
ideallog is exporter-asserted (like quadpair ideallog); verifier
recomputes shape + norm-square necessary condition only.

Frozen caps (driver): toy gp 120s, exporter gp 900s, verifier
300s, workflow inner_timeout_seconds=1500, timeout_minutes=60.
Exporter sets `default(parisize,4000000000)` — GHA slot, not
local (memory tight). Sequencing: driver header keeps
t16-before-t17 order; mathematically independent, main's call.
One heavy CAS at a time locally regardless.

## 4. Commands (main/GHA only — not run here)

Light preflight (main, before commit/push of the bundle):

```sh
cd ~/workspace/goormaghtigh-lean
python3 drafts/t17_v4_dispatch.py --check      # pins + verifier branch; RESULT ok=1
python3 drafts/t17_v4_dispatch.py --self-test  # RESULT ok=1
python3 drafts/verify_t17_v4.py --self-test    # exact-branch mutations
python3 drafts/t17_v4_dispatch.py --print      # echoes dispatch below
```

Dispatch (after bundle is on the branch; always this ref —
wrong-ref runs are vacuous):

```sh
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=python -f target=drafts/t17_v4_dispatch.py \
  -f args="--run-slot" \
  -f inner_timeout_seconds=1500 -f timeout_minutes=60
```

In-slot (`--run-slot`, driver-enforced): pin gate → toy
(`T17V4_TOY=1 gp -q drafts/t17_selmer_fast_v4.gp`, cap 120,
RESULT pass=1, no stage lines) → stale v4 JSON deleted →
exporter (`gp -q drafts/t17_selmer_fast_v4.gp`, cap 900) →
JSON sha256 printed → RESULT field check → verifier
(`python3 drafts/verify_t17_v4.py drafts/t17_selmer_fast_v4.json`,
cap 300, PASS required) → `RESULT t17_v4_dispatch mode=run-slot
ok=1 ...`. Missing RESULT = failure even at EXIT:0 (GP
false-green). Artefact to retrieve: slot.log + v4 JSON.

Local fallback (main only, serialized, only if GHA unavailable
and memory gate passes — not recommended): same three steps
with `PATH=$HOME/miniforge3/envs/sage/bin:$PATH`, timeouts
120/900/300, dated log names, RESULT+EXIT both recorded.
Never bare `gp`.

## 5. Pre-dispatch fixes recommended (main, light edits)

1. **Provenance inconsistency in v4 emit**: JSON
   `provenance.script` still says `drafts/t17_selmer_fast_v3.gp`
   (v4:1341) while `provenance.sha256` is computed from the v4
   file (v4:1291-1292), and `provenance.flags` still carries
   "iso ALGEBRAIC-B2a per family" wording (v4:1346). Verifier
   only checks script non-empty and requires the ALGEBRAIC-B2a
   flag only when isoUsed>0, so this passes verification while
   mislabelling the re-export. Fix script name; make flags
   wording conditional on isoUsed (all-EXACT-divisor when 0).
   Then update `EXPORTER_PIN` in `t17_v4_dispatch.py` and re-run
   §4 preflight. If main dispatches unfixed, record the
   correction beside the RESULT wherever quoted.
2. **Dispatch acceptance under-checks**: driver checks only
   cert tag, isoUsed=0, exactCertAccepted>0, kerDim≤7,
   gate=PASS_threshold, verifier PASS substring. Add (or check
   by hand from slot.log/JSON before quoting): cond1=1,
   Md0ok=1, certOk=1, kerDimUpper=kerDim, depUsed reported,
   exactTests + exactMs reported, no iso witnesses /
   pairingPool / isoPoolLabels in JSON, verifier 0 errors with
   no ALGEBRAIC-B2a warning. §6 is that checklist.

## 6. Acceptance — isoUsed=0 re-export

Full success = **all** of, same slot:

- Toy RESULT pass=1; exporter RESULT present, EXIT:0, with
  `cert=exact-component-v4 schemaVersion=2 isoUsed=0
  gate=PASS_threshold cond1=1 Md0ok=1 certOk=1
  certifyMode=0 certifyResult=0` (GRH label unchanged —
  isoUsed=0 does not discharge certify), `kerDimUpper=kerDim`,
  `exactTests`/`exactMs`/`exactCertAccepted` printed,
  `json=drafts/t17_selmer_fast_v4.json`; driver RESULT ok=1.
- Log shows v=2 span reaching 16/16 on certified rows with **no**
  "iso-completing" line; per-m lines account for the pool
  (uncertifiedIndependent drops to the true non-square residue).
- JSON present, sha256 recorded; `isoUsed=0`,
  `kerDimUpper=kerDim`, no `pairingPool`/`isoPoolLabels` keys,
  zero `family:"iso"` witnesses; replaced rows are
  `family:"divpoly"`, key set exactly
  `{v,family,coeffs,squareCertificate}`, coeffs monic m∈{3,4},
  cert text `f mod P square in Q_v[y]/(P), exact-component
  ideallog, exporter-asserted` (no Hensel claim). Count exact
  rows **in the witnesses**, not just `exactCertAccepted`
  (counter includes reserve accepts that may never fill span).
- Verifier PASS, 0 errors, no ALGEBRAIC-B2a warning
  (exporter-asserted warning remains, expected).
- kerDim quoted **recomputed**, not assumed 5: replacement rows
  may be globally dependent (reserve-fill, depUsed>0) raising
  kerDim above 5, bounded by old kerDimUpper=7, still ≪
  threshold 14. Exactness is what Route A buys. If kerDim≠5:
  `expectedKerDim=5` in JSON is stale, RESULT sigma denominator
  `/35` is hard-coded (check `stollSigma` dims in JSON, not the
  RESULT string), cond1/d0Coords/orbit coords (span 4/5, x4=1
  target) must be recomputed on the new kernel before any
  cond2 staffing; halving N/exclusion shapes rechecked.
  If kerDim=5 and sigma 35/35 cond1=1 unchanged vs v3, existing
  orbit-span work carries over.
- Then, and only then: STATUS/plan may quote bare kerDim as
  exact s for t17 (GRH label still applies), iso gate in
  `cond2_remaining_queue.md` §4 opens, and t17 cond2 routes
  (x4=1 generator ⇒ vacuity, else halving repriced from t17's
  own diag) become staffable. δ_class, saturation, Coleman
  true-Ann, Lean/LTS wiring all still owed.

Partial (1 of 2 rows): isoUsed=1, quote kerDimUpper=kerDim+1,
gate stays closed, stop — no Route B chaining in-slot; Route B
(m=5/6 with exact cert) is a new brief/decision.
Failure (0 rows): all retested candidates genuinely non-square
— a result: true span really is 14/16 for these pools; keep
isoUsed=2 + kerDimUpper=7 quoting.
Reject the run if: toy fails; isotropy/norm asserts trip
(`assertTrueBeta`, `norm(beta)==NormA/4^m`); exact cert accepts
a row norm/Hensel already excluded (bug signal); sigma/cond1/
clgp drift vs v3 unexplained; pins drift; exactTests>120
attempted or cap-hit silently; RESULT missing at any EXIT.

RESULT swarm110_t17_iso_routeA built=exporter+verifier+dispatch pins_match=1 v4_json=0 v4_result=0 isoUsed=2 kerDimUpper=7 budget_expected=27+36=63 budget_guaranteed=0 hard_cap=120 toy_tests=6 prec=40 predispatch_fixes=provenance+acceptance_checklist dispatch=gh_heavy_slot_ref_R1H2_kind_python_target_t17_v4_dispatch acceptance=isoUsed0+span16of16+verifierPASS_noB2a+kerDim_recomputed GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: Route A t17 was planned (swarm31) when t17 had no
  v3 export; since then v3 landed, v4 exporter/verifier/driver
  were built in separate slots, and the "≤63 tests" budget was
  quoted in three queue docs as a bound while the code caps at
  120 — reconciling plan vs current bytes (pins, witness
  indices, cap semantics, provenance emit) took longer than the
  spec itself. The v4 header run-line still names the v3 file
  and a 2026-12-19 log, another stale-copy trap.
- Guessed: nothing numeric; §5 fix-before-dispatch vs
  dispatch-and-annotate is judgement for main (pin churn vs
  mislabelled provenance), and exactTests>63 audit rule is a
  proposed convention, not on record.
- Rule that would help: when a planned producer lands, the
  landing slot updates the plan doc's budget/status lines and
  greps the new file for predecessor filenames (v3-in-v4);
  budgets quoted from a baseline run are labelled
  `expected` vs `cap` wherever they travel.
