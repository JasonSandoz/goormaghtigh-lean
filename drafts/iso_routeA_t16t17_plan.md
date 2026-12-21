# Iso Route A — t16/t17 exact cert replacement plan (swarm31 7/10)

Date: 2026-12-20. Scope: exact certificate replacement for the iso
witnesses at t16 (`isoUsed=2`, v3 export in hand) and t17 (pending:
no v3 RESULT yet). No Lean/git/heavy CAS run for this note; evidence
is grep on t16/t17 iso material only. Prior decision stands
(`drafts/iso_row_replacement_plan.md`): this is **not** critical-path
— quote `kerDimUpper` meanwhile; staff Route A only for a named
exactness consumer (parity/CT/generator search needing exact `s`).

## 0. Bottom line

Route A = replace the sufficient-not-necessary Hensel square cert
with an **exact** square test in `A_2 = Q_2[y]/(P)`, retest the
already-enumerated divpoly candidates it falsely rejected
(`uncertifiedIndependent`: t16 81+39, t17 27+36), and swap the two
`family:"iso"` witnesses per curve for certified `family:"divpoly"`
witnesses. Three coordinated changes, no schema change:

1. exporter: `exactSquareCert(P,R,2)` beside `henselSquareCert`,
   called at the one divpoly gate; witness `squareCertificate`
   text distinguishes exact-cert rows;
2. verifier: accept the exact-cert text and skip its bounded Hensel
   re-search for those rows (else Route A rows fail verification
   by construction — they are exactly the Hensel failures);
3. bookkeeping: `isoUsed 2→0`, `kerDimUpper` recomputed,
   `pairingPool`/`isoPoolLabels` dropped, gate/flags de-B2a'd.

## 1. Evidence (grep t16/t17 iso only)

| | t16 | t17 |
|---|---|---|
| RESULT | `rank=53 kerDim=3 sigma_rank=33/33 cond1=1 g0ok=1 isoUsed=2 depUsed=0 GRH=1` (`pari_20261219_t16_selmer_fast1.log:211`; v3 log:210,218,223 same numbers, `threshold=13 slack=10 kerDimUpper=5 gate=PASS_threshold_iso_upper`) | `rank=26 kerDim=5 sigma_rank=35/35 cond1=1 g0ok=1 isoUsed=2 depUsed=0 GRH=1` (`pari_20261219_t17_selmer_fast1.log:143`) |
| v=2 span | true rows 13/15, iso-completed to 15 (`isoUsed=2`); pool rank 33/33, npool=102, norm test set `[-1,2,5]`, constraint rank 3/3 | true rows 14/16, iso-completed to 16 (`isoUsed=2`); pool rank 35/35, npool=77, norm test set `[-1,2,5]`, constraint rank 3/3 |
| uncertifiedIndependent (v=2 divpoly) | m3: 81 (tried 500, normpass 326, accepted 5); m4: 39 (tried 324, normpass 140, accepted 3) | m3: 27 (tried 500, normpass 308, accepted 5); m4: 36 (tried 324, normpass 140, accepted 2) |
| threshold / upper | thr 13, `kerDimUpper=5`, slack ≥8 even at upper | thr 14, `kerDimUpper=7`, slack ≥7 even at upper |
| v3 export state | **done**: `drafts/t16_selmer_fast_v3.json`, verifier log `t16_v3_verify.log` (families point=27 quadpair=9 divpoly=10 iso=2; ALGEBRAIC-B2a warning) | **pending**: `pari_20261220_t17_selmer_v3{,_retry,_retry2}.log` have START lines only, no RESULT/iso line yet (retry2 tail is still at disc/index stage); no t17 v3 JSON |

All iso rows are at v=2 only, both curves; every other place hit
span target on certified point/quadpair/divpoly rows. Quad family
saturates (certpass abundant, accepted ≤5 total) — do not widen it.

### The exact t16 witnesses to be replaced

In `t16_selmer_fast_v3.json`: `localWitnesses[13]` and `[14]`
(the last two of the 15 v=2 witnesses; `localRowPlaces[13..14]=2`,
row labels `loc2_14`,`loc2_15` after the 8 norm rows), each
`{v:2, family:"iso", poolExponents:<102 F2 entries>, poolLabels:<102>,
squareCertificate:"maximal-isotropic completion, ALGEBRAIC-B2a"}`.
Supports: `[13]` = {ambient_a4, a6, a10, a13, a14};
`[14]` = {ambient_a1, a2, a3, a4, a11, a15}. Top level also carries
`pairingPool` (102×102) + `isoPoolLabels` (102) solely for these
rows, `isoUsed=2`, `kerDimUpper=5`, `gate=PASS_threshold_iso_upper`,
and ALGEBRAIC-B2a in `provenance.flags`. For t17 the analogous two
witnesses do not exist yet — they will be the last two v=2 entries
of its v3 `localWitnesses` if/when that export lands with
`isoUsed=2`; do not pre-write their supports.

## 2. Why the current cert rejects true rows

`henselSquareCert(P,R,p)` (`t16_selmer_fast_v3.gp:95`,
`t17_selmer_fast_v3.gp:95`): searches `s` with coefficients in
`[0,8)` (p=2), requires `resultant(P,s) % 2 != 0` (s a unit) and
`s^2 ≡ R mod (P,8)`. Sufficient, not necessary: `R = f mod P` can
be a square in `A_2` with non-unit or deeper sqrt, invisible here.
The single call site is the divpoly gate
(`t16...gp:820`, `t17...gp:811`):
`if(!henselSquareCert(P,R,p), uncert++; next)`, after the
norm-square filter (`issquareQp(NormA,p)`) and `rowCode`
independence classification. So every `uncertifiedIndependent`
candidate already passed: separable P, norm a Q_2 square,
within-place row independence. Only the square-in-`A_2` proof is
missing — that is the whole of Route A.

## 3. Route A procedure (one CAS slot per curve, pre-registered)

1. **Toy-validate first** (standing rule): exact test on known
   square / non-square `R` in `Q_2[y]/(P)`, including the non-unit-s
   edge case Hensel misses, before touching t16/t17.
2. **Exact test**: factor `P` over Q_2 (`polfactorpadic` /
   `factorpadic`); `R` is a square in `A_2` iff square in each
   component field; per component use `idealstar`/`ideallog` at
   the prime above 2 (valuation even + ideallog even mod
   `pr^(2e+1)`), as `squareInQuad` already does at degree 2.
   Name it `exactSquareCert(P,R)`; keep `henselSquareCert` as the
   fast first pass (cheap accept), exact test only on Hensel
   failure — candidate budget ≤120 (t16) / ≤63 (t17) from the log
   counts, recount in-run since span state shifts as rows accept.
3. **Same pools, same order**: divpoly m=3 then m=4 at v=2, same
   coeff bounds/variants; no m=5/6, no quad widening (Route B,
   separate slot, only if A fails). Acceptance unchanged:
   `assertTrueBeta` isotropy, `norm(beta)==NormA/4^m` assert,
   `rowCode` classification (code 1 accept / code 2 reserve fill),
   global-rank effect reported.
4. **Stop rule**: as soon as v=2 span reaches target (15 / 16)
   with certified rows, iso-completion never fires. If exact cert
   yields 1 of 2 needed rows, quote improved `kerDimUpper`
   (kerDim+1) and stop — do not chain Route B in the same slot.
5. t17 sequencing: Route A for t17 presupposes its v3 export
   baseline. Either wait for the pending v3 RESULT (expected
   `isoUsed=2`, kerDim 5, kerDimUpper 7) and then rerun with the
   exact cert, or fold the exact cert into the v3 rerun directly
   if that slot is re-staffed anyway — but then the RESULT is not
   comparable to fast1 without noting the cert change in the log
   START line. Do not run t16 and t17 heavy CAS concurrently
   (one heavy CAS at a time).

## 4. Exact cert replacement in the export (field by field)

Per replaced row, in `localWitnesses` (same index, same v=2 slot):

```json
// before (t16 [13],[14]; t17 analogue pending)
{"v":2,"family":"iso","poolExponents":[...102...],
 "poolLabels":[...102...],
 "squareCertificate":"maximal-isotropic completion, ALGEBRAIC-B2a"}
// after
{"v":2,"family":"divpoly","coeffs":[c0,c1,c2,1] /* or m=4 */,
 "squareCertificate":"f mod P square in Q_v[y]/(P), exact-component ideallog, exporter-asserted"}
```

- Key set is exactly the verifier's existing divpoly set
  `{v,family,coeffs,squareCertificate}` — **no schema bump, no new
  keys** (verifier errors loudly on extra keys). The exact-cert
  provenance lives in the `squareCertificate` string; it must keep
  the substring `Q_v[y]/(P)` and must **not** claim `Hensel`.
  Exporter emit site: the divpoly branch of witjson
  (`t16...gp:1182`, `t17...gp:1173`, currently hard-coded
  `"f mod P square in Q_v[y]/(P), Hensel"`) — needs the witness
  tuple to carry which cert accepted the row (extend
  `wit=[p,"divpoly",cv]` with a cert tag, or two witness tags);
  iso branch (`t16...gp:1167-1172`) simply never fires.
- `coeffs` = the accepted candidate's `cv` (monic, m=3 or 4 at
  v=2 — verifier cap `m<=4` at v=2 stays satisfied; Route A does
  not need m=5/6).
- Top level: `isoUsed: 2→0`; delete `pairingPool` and
  `isoPoolLabels` (emitted only `if(isoUsed>0)`,
  `t16...gp:1284` — automatic once isoUsed=0);
  `kerDimUpper: 5→kerDim` (t16) / `7→kerDim` (t17), **recomputed
  from the new M, not assumed**: two certified rows filling the
  span need not preserve rank 53/26 — if a replacement row is
  globally dependent (reserve-fill), kerDim rises above 3/5,
  bounded by the old kerDimUpper 5/7, still ≪ threshold 13/14.
  Quote the recomputed kerDim; exactness is what Route A buys,
  not the number 3/5.
- `gate: PASS_threshold_iso_upper → PASS_threshold` (automatic:
  `t16...gp:1079-1080` branches on `isoUsed==0`).
- `provenance.flags`: drop the iso ALGEBRAIC-B2a clause
  ("beta witnesses point/quadpair/divpoly EXACT-divisor or iso
  ALGEBRAIC-B2a per family" → all-EXACT-divisor wording); GRH
  certify flag unchanged (Route A does not touch bnfinit
  certification). `expectedKerDim`/`selmerDim`/`fakeDim` follow
  recomputed kerDim.
- RESULT line must show `isoUsed=0` and the new kerDim/kerDimUpper
  (equal); log must show v=2 span reaching target before any
  "iso-completing" line, plus per-m exact-cert accept counts
  (new counter, e.g. `exactCertAccepted=`, distinct from
  `uncertifiedIndependent` which should drop to the true
  non-square residue).

## 5. Verifier replacement (required, else Route A self-defeats)

`drafts/generic_selmer_verifier.py` divpoly branch currently:
recomputes norm-square (keep), runs bounded Hensel re-search and
**errors** if it fails, and requires `"Hensel"` in cert_text.
Route A rows fail both by construction. Exact patch:

- If `"exact-component ideallog"` in cert_text: require also
  `"Q_v[y]/(P)"` and `"exporter-asserted"`; skip
  `hensel_square_cert` re-search; count the row in the existing
  exporter-asserted warning (extend its wording to
  ideallog/Hensel/exact-component). Norm-square, separability,
  monic, m≤4-at-2 checks unchanged.
- Else (Hensel rows): unchanged.
- Iso bookkeeping already handles `isoUsed=0` with no iso
  witnesses (errors if isoUsed≠0 then) and
  `kerDimUpper == kerDim+isoUsed` — no change needed there.
- Self-test: add a mutated exact-cert divpoly witness (accepted)
  and an exact-cert text missing `exporter-asserted` (rejected),
  mirroring the existing isoUsed-mismatch mutation tests.

Honesty level is unchanged in kind: exact-component ideallog is
exporter-asserted like quadpair ideallog already is; verifier
recomputes shape + norm-square necessary condition only. If
verifier-side rechecking is ever wanted, that is the sqrt-coeffs
machine-checkable cert — separate work, not Route A.

## 6. Acceptance / rejection

- **Full success**: ≥2 exact-certified independent rows per curve,
  span 15/15 (t16) / 16/16 (t17), `isoUsed=0`, verifier PASS with
  no ALGEBRAIC-B2a warning, kerDim exact (whatever recomputed
  value ≤5 / ≤7), cond1/sigma unchanged (sigma never reads M's
  local rows). Then STATUS/plan may quote bare kerDim as exact
  `s` for that curve (GRH label still applies).
- **Partial (1 row)**: `isoUsed=1`, quote `kerDimUpper=kerDim+1`,
  stop; Route B decision is a new brief.
- **Failure (0 rows)**: exact test says all uncertified candidates
  are genuinely non-squares — that itself is a result (true span
  really is 13/15, 14/16 for these pools); keep isoUsed=2 +
  kerDimUpper quoting, Route B (m=5/6 with exact cert) is the
  only remaining replacement route. Do not widen quad.
- **Reject the run** if: toy validation fails, isotropy/norm
  asserts trip, exact cert accepts a row Hensel+norm already
  excluded (bug signal), or RESULT drifts in sigma/cond1/clgp
  vs fast1/v3 baseline without explanation.

## 7. Risks

- Component-field ideallog at 2 may be slow on some candidates;
  budget is bounded (≤120/63 tests, only after norm+independence
  filters) — log per-candidate timing, cap the slot, report
  partial counts rather than extending silently.
- t17 baseline still pending: any t17 Route A numbers quoted
  before its v3 RESULT lands are fast1-based projections.
- Exactness consumers must still carry GRH label; isoUsed=0 does
  not discharge certify.

## Friction

- Trouble: brief said "t17 pending" while t16 v3 export already
  existed — the two curves are in different states (t16: concrete
  witnesses [13]/[14] to swap; t17: no v3 JSON/RESULT, supports
  unknowable yet), and a symmetric plan would have fabricated t17
  witness detail. Separately, the verifier's Hensel re-search +
  mandatory "Hensel" text silently vetoes Route A rows: replacing
  the exporter cert without the verifier branch produces exports
  that fail verification precisely where they improved.
- Rule: iso-replacement briefs state per-curve export state
  (JSON in hand vs pending) and name the verifier branch that must
  change in the same slot as any cert strengthening; a cert is
  only "replaced" when exporter text, verifier acceptance, and
  isoUsed/kerDimUpper bookkeeping move together.
- Expected effect: no fabricated pending-curve detail, and Route A
  cannot be staffed as an exporter-only change that self-defeats
  at verification.
