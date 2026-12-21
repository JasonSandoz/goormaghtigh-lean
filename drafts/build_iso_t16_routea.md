# Build: t16 iso Route A (exact square cert) — implementation sheet

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS run.
Parent plan: `drafts/iso_routeA_t16t17_plan.md` (swarm31); this sheet
is the t16-only build order against current bytes. t17 excluded
(its v3 baseline state differs; do not copy t16 supports to t17).

## 0. State quotable whole

t16 GRH-conditional (certifyMode=0/certifyResult=0), rank=53,
kerDim=3, threshold=13, slack=10, kerDimUpper=5,
gate=PASS_threshold_iso_upper, sigma_rank=33/33, cond1=1,
isoUsed=2, depUsed=0, clgp trivial
(`drafts/pari_20261219_t16_selmer_fast1.log` RESULT; v3 JSON
`drafts/t16_selmer_fast_v3.json` sha256 `dc65c5c4…bbe3a`).
True v=2 span 13/15; iso witnesses are `localWitnesses[13]`,`[14]`
(ALGEBRAIC-B2a, maximal-isotropic completion, not proved in
Im δ₂). Uncertified-independent divpoly pool at v=2: m3 81,
m4 39 — these passed separability, norm-Q₂-square, and row
independence; only the square-in-`A₂=Q₂[y]/(P)` proof is missing.
Quote `kerDimUpper=5`, never bare kerDim=3 as exact s, until
isoUsed=0. Route A is exactness work, not critical path: slack
≥8 even at the upper bound.

Pins at writing (recompute before building; drift = STOP):
- exporter `drafts/t16_selmer_fast_v3.gp` sha256 `ae95bb15…ca7f`
- export `drafts/t16_selmer_fast_v3.json` sha256 `dc65c5c4…bbe3a`
- verifier `drafts/generic_selmer_verifier.py` sha256 `b2be8b34…a69`

## 1. Build order (three files move together, one slot)

A cert is replaced only when exporter text, verifier acceptance,
and isoUsed/kerDimUpper bookkeeping land in the same change.
Exporter-only = exports that fail verification exactly where
they improved (verifier `generic_selmer_verifier.py:907-915`
re-searches Hensel and requires `"Hensel"` in cert text).

### Step 1 — toy first (standing rule, light, before t16)

Exact test on known square / non-square `R` in `Q₂[y]/(P)`,
including the non-unit-sqrt edge case Hensel misses
(`henselSquareCert`, exporter :95, searches s coeffs in [0,8),
requires s unit and s²≡R mod (P,8) — sufficient, not necessary).
Toy RESULT line required; GP exits 0 on syntax error, so missing
RESULT = failure. Generated GP: per-row assignments or
function-wrapped `main()`, never multi-line top-level literals
(paircheck lesson, 2026-12-21), `quit;` at end.

### Step 2 — exporter: `exactSquareCert(P,R)` beside `henselSquareCert`

New file, do not mutate v3 in place (baseline comparability):
`drafts/t16_selmer_fast_v4.gp` = v3 copy + :

- `exactSquareCert(P,R)`: factor P over Q₂ (`factorpadic`);
  R square in A₂ iff square in each component field; per
  component, valuation even + `ideallog` even at the prime
  above 2 (mod pr^(2e+1)), mirroring `squareInQuad` (:70).
- Call site: the one divpoly gate (:820). Hensel stays the cheap
  first pass; exact test only on Hensel failure. Budget ≤120
  exact tests (81+39), recount in-run — span state shifts as
  rows accept. Log per-candidate timing; cap the slot, report
  partial counts, never extend silently.
- Same pools/order/bounds: divpoly m=3 then m=4 at v=2, same
  coeff bounds/variants. No m=5/6, no quad widening (quad
  saturates; Route B is a separate brief/slot only if A fails).
- Witness tuple carries cert tag: extend `wit=[p,"divpoly",cv]`
  so witjson (:1165) emits per-row cert text:
  - Hensel row: existing `"f mod P square in Q_v[y]/(P), Hensel"`
  - exact row: `"f mod P square in Q_v[y]/(P), exact-component ideallog, exporter-asserted"`
    (must keep substring `Q_v[y]/(P)`, must not claim `Hensel`).
- New counter `exactCertAccepted=` in log/RESULT, distinct from
  `uncertifiedIndependent` (which should drop to the true
  non-square residue). START line names the cert change so the
  RESULT is not silently compared to v3.
- Stop rule: v=2 span 15/15 with certified rows ⇒ iso-completion
  (:1039) never fires. 1 of 2 rows ⇒ quote kerDimUpper=kerDim+1
  and stop; do not chain Route B in-slot.

Bookkeeping is then automatic and must be verified, not assumed:
isoUsed 2→0; `pairingPool`/`isoPoolLabels` dropped (emitted only
`if(isoUsed>0)`, :1284); kerDimUpper recomputed from new M
(:1066/:1268 arithmetic kerDimV+isoUsed — replacement rows may
be globally dependent, kerDim may rise above 3, bounded by 5,
still ≪13; quote recomputed value); gate
PASS_threshold_iso_upper→PASS_threshold (:1079);
provenance.flags drops the ALGEBRAIC-B2a clause; GRH flag
unchanged. No schema bump, no new JSON keys (verifier errors on
extra keys); divpoly key set stays {v,family,coeffs,squareCertificate}.

### Step 3 — verifier branch (same push as exporter)

`drafts/generic_selmer_verifier.py` divpoly branch (:896-915):
- if `"exact-component ideallog"` in cert_text: require also
  `"Q_v[y]/(P)"` and `"exporter-asserted"`; skip
  `hensel_square_cert` re-search; count in the existing
  exporter-asserted warning (extend wording at :956-957 to
  ideallog/Hensel/exact-component).
- else: unchanged. Norm-square, separability, monic, m≤4-at-2
  checks unchanged for both.
- iso bookkeeping already handles isoUsed=0; no change there.
- Self-test mutations: exact-cert witness accepted; exact-cert
  text missing `exporter-asserted` rejected. Mirror existing
  mutation style (:1117-1227).

Honesty unchanged in kind: exact-component ideallog is
exporter-asserted, like quadpair ideallog already is; verifier
recomputes shape + norm-square necessary condition only.

### Step 4 — dispatch (GHA heavy-slot, parallel-safe)

One dispatch, kind=gp, target=`drafts/t16_selmer_fast_v4.gp`,
inner timeout frozen at build time (state it in the dispatch
record; candidate budget ≤120 exact tests is the sizing input,
not a licence to raise in-slot). Acceptance bundle same slot:
RESULT + JSON export + verifier PASS on the new JSON. RESULT
alone is not done. Runner GP is apt version ≠ Sage-env 2.17.4;
version rides the log.

## 2. Acceptance / rejection

- Full success: ≥2 exact-certified independent rows, span 15/15,
  isoUsed=0, verifier PASS with no ALGEBRAIC-B2a warning,
  kerDim exact (recomputed, ≤5), cond1/sigma/clgp unchanged vs
  v3. Then bare kerDim quotable as exact s for t16 — GRH label
  still applies; isoUsed=0 does not discharge certify.
- Partial (1 row): isoUsed=1, kerDimUpper=kerDim+1, stop.
- Failure (0 rows): all uncertified candidates genuinely
  non-squares — a result, not a bug: true span really is 13/15
  for these pools; keep isoUsed=2 + kerDimUpper quoting.
- Reject run if: toy fails; isotropy/norm asserts trip
  (`assertTrueBeta`, `norm(beta)==NormA/4^m`); exact cert
  accepts a row Hensel+norm already excluded (bug signal);
  sigma/cond1/clgp drift vs v3 without explanation; pins drift.

## 3. What this does not finish

δ_class≤B (t16 honest B=8 at kerDimUpper=5; recompute if kerDim
moves), Coleman true-Ann, cond2 for t16, Lean/LTS wiring.
Exact s helps parity/CT/generator consumers only; name the
consumer before spending the slot if queue pressure returns.

## Friction

- Trouble: Route A has been planned since swarm31 as three
  coordinated changes, but the buildable unit kept being quoted
  as "replace iso rows" — exporter-only staffing self-defeats
  at the verifier's Hensel re-search, and in-place v3 mutation
  would destroy baseline comparability. Separately, GP parse
  failures exit 0 (paircheck, 2026-12-21), so a v4 exporter
  without a toy RESULT gate can burn a GHA slot silently.
- Rule: iso/cert-strengthening builds ship as one named bundle —
  new exporter file (baseline untouched), verifier branch,
  bookkeeping check — preceded by a toy RESULT, with pins
  recomputed at build time and drift = STOP.
- Expected effect: Route A becomes one dispatchable slot with a
  pre-registered acceptance bundle, and no silent-failure or
  self-defeating-verification path remains.
