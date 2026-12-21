# LTS fold-in — C13 δ_unit = 0, δ_class stays null

Date: 2026-12-20 (swarm12 6/10). Scope: this file only. No Lean
check, git, or heavy CAS was run; nothing committed/pushed/submitted.
This note edits no JSON — it is the fold-in spec for the C13 object
in `drafts/lts_cond2_instance.json`, same discipline as
`drafts/lts_cond2_foldin.md` / `drafts/lts_t6t8c19_foldin.md`:
overlay with precedence, every field carries source + hash/log,
nulls keep `*Status` siblings, warnings/flags verbatim.

## 0. Headline: one half populates, the other stays null

The C13 Legendre-φ production run landed at full rank, so the
**unit half** of the GRH defect δ folds in as a value:

- `deltaUnit = 0` (units scope; §1–§2), class budget is the full
  slack 8.
- `deltaClass = null` — **remaining, unbounded on record** (§3).
  Null here means owed/unbounded, never 0 and never ≤ 8.
- Consequently `deltaTotal = null`, rank-bound closure is **not**
  established, `header.grh` in the LTS C13 object **stays `true`**,
  and `cond2 = true / cond2Tag = q_computed` is unchanged: slack
  absorption never closes the σ/Stoll route, which needs δ = 0
  total or a cond1/cond2-immunity proof
  (`drafts/grh_delta_c13_exec.md` §0).

Strongest honest quote shape, in full:

> "C13 δ_unit = 0 by φ rank 13 (units; S-unit identification
> owed), δ_class null/unbounded, slack 8, rank-bound route;
> cond2 = q_computed, GRH open, σ untouched."

Any shorter form ("C13 δ = 0", "GRH removed at C13", "C13
closed") is a spec violation.

## 1. Exact evidence (the log is the authority)

- Log: `drafts/delta_unit_legendre_c13_20261220.log`,
  sha256 `1e57287df3f380f4a51fbb892c2dec13021cd7b8f31b1116164a40ca0893e550`.
  (Pre-registered name in `drafts/grh_delta_next_exec.md` §3 was
  `…_c13_20261219.log`; cite the actual 20261220 log, do not
  rename or alias it.)
- Script: `drafts/delta_unit_legendre.py`, sha256
  `5d8c3055f6a7d31816ee904277e63b38da52d0da65ae38d136b55d83cad1d346`
  (first hash line in the log).
- Input export: `drafts/c13_selmer_export.json`, sha256
  `b7140d9146aeb5c4212e2a4f5d2faf2af98e95d38ef09ae69006192fafd5967e`
  (second hash line in the log) — identical to
  `curves.C13.header.selmer_json_sha256` already in
  `drafts/lts_cond2_instance.json`, so the φ run is on the same
  computed ambient the LTS cond2 object cites. The generator must
  assert this equality before folding (§5); a mismatch voids the
  fold-in, it does not get averaged over.
- RESULT line, verbatim, `EXIT:0`:

  ```
  RESULT delta_unit C13 rank=13 t=13 dunit_hi=0 rows=13 pmax_used=19 GRH_class=open slack=8
  ```

  This is exactly the success shape pre-registered in
  `drafts/grh_delta_next_exec.md` §4 (rank 13, `dunit_hi=0`,
  `pmax_used ≤ 2000`; actual `pmax_used=19`, far under the
  `Pmax=2000` budget, cap 300s, positive-only).
- Provenance stage line: `t=13, deg=25, index=1101824`,
  `fieldDisc=5131276625031220962583755683685140497929601024`,
  `disc_g_ok=1`, norms of a0..a12 all ±1
  (`[-1,-1,-1,-1,-1,1,-1,1,-1,-1,-1,1,-1]`),
  `S_fin=[2,3,538073,1167482317,3456875449,140841385373621]`,
  `denom_primes=[2,269]`, excluded odd primes ≤ Pmax `[3,269]`
  (p = 269 divides the index `1101824 = 2^12·269`; p = 3 ∈ S_fin).
  `fu`/`clgpOrder` are recorded `na_grh_conditional` in the log —
  the export carries no such keys and the φ bound needs neither;
  do not backfill them into the LTS object from the Selmer log.
- Certificate rows: 13 kept rows in the log as `row … p=… h=[…]
  bits=…` lines plus one `CERT_JSON` line (p ∈ {5,5,7,7,11,13,13,
  13,13,17,19,19,19}). Rows are the evidence — a verifier
  recomputes the Legendre symbols from `g` and
  `ambientGeneratorCoeffs[0..12]` alone; prime search is
  untrusted. Fold by reference to the hashed log, never
  hand-copied into the instance JSON.
- Calibration behind the method: Step-1 PASS on certified fields
  t4 4/4, t5 5/5, C7 7/7, controls exact (square/drop t−1,
  square-two t−2, cube t), `Pmax=500`
  (`drafts/delta_unit_results.md`). t6/t8 calibration (Step 2) is
  still owed, so "calibration complete / production trusted"
  plan-grade wording waits for all five fields; the C13 kept
  rows are self-verifying regardless, which is why the value
  folds in now with the calibration status attached (§2), not
  silently upgraded.

Method in one line (plan §1, `drafts/delta_unit_bound_plan.md`):
φ = Legendre symbols of a0..a12 at auxiliary prime ideals
(p odd, p ∤ index, p ∉ S_fin, p ∤ coefficient denominators);
`ker(computed → U_true/U_true²) ⊆ ker φ`, both sides dimension
t = 13 (Dirichlet + torsion {±1}), so
`δ_unit ≤ 13 − rank φ = 0`. No GRH, no certify, no CAS slot was
used; C13 full+quotient `bnfcertify` remain `EXIT:124 @3600s`,
pre-registered no-rerun, and this result does not reopen them.

## 2. Fields that populate (new `curves.C13.grhDelta` object)

Add one object; do not scatter δ fields into `header` (whose
`grh=true` is the exporter flag and must not be reinterpreted):

```json
"grhDelta": {
  "route": "rank-bound (delta <= slack); sigma/Stoll untouched",
  "t": 13, "kerDim": 2, "kerDimUpper": 2, "threshold": 10,
  "slack": 8,
  "slackStatus": "derived: threshold - kerDimUpper = 10 - 2; kerDim/kerDimUpper/threshold from drafts/c13_selmer_export.json (isoUsed=0)",
  "deltaUnit": 0,
  "deltaUnitScope": "units a0..a12 only; S-unit identification owed (see sUnitIdentification)",
  "deltaUnitMethod": "Legendre-symbol phi rank: delta_unit <= t - rank(phi) = 13 - 13",
  "deltaUnitEvidence": {
    "log": "drafts/delta_unit_legendre_c13_20261220.log",
    "logSha256": "1e57287df3f380f4a51fbb892c2dec13021cd7b8f31b1116164a40ca0893e550",
    "script": "drafts/delta_unit_legendre.py",
    "scriptSha256": "5d8c3055f6a7d31816ee904277e63b38da52d0da65ae38d136b55d83cad1d346",
    "inputExport": "drafts/c13_selmer_export.json",
    "inputExportSha256": "b7140d9146aeb5c4212e2a4f5d2faf2af98e95d38ef09ae69006192fafd5967e",
    "resultLine": "RESULT delta_unit C13 rank=13 t=13 dunit_hi=0 rows=13 pmax_used=19 GRH_class=open slack=8",
    "exit": 0, "rankPhi": 13, "dunitHi": 0, "rowsKept": 13,
    "pmaxBudget": 2000, "pmaxUsed": 19, "positiveOnly": true,
    "excludedOddPrimes": [3, 269],
    "certificateRows": null,
    "certificateRowsStatus": "by reference: row/CERT_JSON lines in the hashed log; recompute symbols from g + ambientGeneratorCoeffs[0..12], never hand-copy"
  },
  "calibration": "Step-1 PASS t4/t5/C7 exact controls (drafts/delta_unit_results.md); t6/t8 Step-2 calibration owed, plan-grade wording gated on it",
  "sUnitIdentification": null,
  "sUnitIdentificationStatus": "owed: valuation-parity matrix V (32x45) artefact not on disk; need a13..a44 block a permutation matrix + a0..a12 valuation 0 at S_K, else 45-column fallback delta_S-unit <= 45 - rank(phi_45) (drafts/grh_delta_c13_exec.md Step 2)",
  "deltaClass": null,
  "deltaClassStatus": "remaining: unbounded on record; budget is the full slack 8 now that deltaUnit=0; GS+shave would give <=8 only conditional on unproved 2-tower finiteness plus a shave, neither landed (drafts/delta_class_gs_shaving.md)",
  "deltaClassBudget": 8,
  "deltaTotal": null,
  "deltaTotalStatus": "owed: deltaUnit + deltaClass with deltaClass null; rank-bound closure not established",
  "rankBoundClosed": null,
  "rankBoundClosedStatus": "owed: needs deltaClass <= 8 proved (plus B1/B2a injection for a non-provisional close); null, not false and not true",
  "grhRemoved": null,
  "grhRemovedStatus": "owed: header.grh stays true; deltaUnit=0 alone moves no GRH label"
}
```

Notes on shape choices, load-bearing:

- `deltaUnit: 0` is a proved value, so it is **not** null — but
  its scope sibling is mandatory. Dropping `deltaUnitScope`
  upgrades a units result into an ambient S-unit result the
  evidence does not yet carry.
- `deltaClassBudget: 8` is arithmetic (slack − 0), labelled by
  position next to the null it budgets; it is not a bound on
  δ_class and must never be quoted as one.
- `rankBoundClosed`/`grhRemoved` are null-with-status, not
  `false`: the LTS null convention is "owed/unverified", and
  `false` would read as a proved negative.

## 3. What stays null / unchanged (do not collapse)

**Remaining null — the point of this fold-in:**
`deltaClass` (unbounded; GS gives d ≤ 9 conditional on unproved
2-tower finiteness at root discriminant ≈ 67.3, one over budget;
δ_class ≤ 8 needs Route A S-quotient shave ≥ 1 via statement (★)
or Route B r − d ≤ 11, `drafts/delta_class_gs_shaving.md` §0–§3 —
none landed, no GS log on disk). With δ_unit = 0 exactly, the
designed GS payoff (≤ 8) now fits the budget with zero headroom:
the GS slot is decisive rather than premature, which is the
coupling `drafts/grh_delta_c13_exec.md` §0 pre-registered. Until
it lands, δ_class null is the honest field.

**Unchanged in the existing C13 object:** `header.grh = true`;
`cond2 = true`, `cond2Tag = q_computed`, `cond2Note` (first real
gate candidate, GRH-conditional; superseded N=130 EXIT:4 attempt);
`provenanceFlags` verbatim, including "class/units
GRH-CONDITIONAL (bnfinit; full and quotient bnfcertify both
EXIT:124 at 3600s, no rerun)" and "omittedModelBadPrimes [269]
audit owed/deferred" — δ_unit = 0 discharges neither the 269
audit nor the class half of that flag, so the flag text does not
shrink. `theoryBridge = null` (S1a/S1c, S1b at C13),
`leanInstance = null`, `verifierRerun = null` (incl. the
unadjudicated C13 Selmer-verifier FAIL,
`drafts/c13_verify_report.md`), B1/B2a ambient-injection
provisional gate on any future δ ≤ 8 close: all owed exactly as
before. No other curve's fields move; δ_unit = 0 at C13 does not
transfer to C19/t9–t18 (per-field φ runs, coefficients exported
per field, coupling re-derived per field).

**Deliberate by-reference null:** `certificateRows` (§2) — the
13 (p, h, bits) rows live in the hashed log's `CERT_JSON` line.

## 4. Next steps this fold-in unlocks (ranked, not run here)

1. Shared valuation artefact V (main CAS slot, nf-only, cap 300s,
   log `drafts/pari_20261219_c13_sgen_valuations.log` per
   pre-registration; date in name to be fixed by main agent
   before running): discharges `sUnitIdentification` and supplies
   the GS α candidate space (rank V, ker V) in one artefact.
2. GS class slot (cap 600s, consuming V): u0 three-property
   verification, membership + sign(α), Legendre sweep over the
   31 odd S_K primes, C7-or-t8 negative control; in parallel the
   finiteness-threshold and Shafarevich-correction literature
   checks. Success folds in as `deltaClass: 8` **only** with
   route + finiteness status in the same object; if finiteness
   stays unproved the honest field is a conditional bound, and
   `grhRemoved` stays null.
3. t6/t8 φ calibration (Step 2) to lift the calibration-status
   qualifier on `deltaUnit`.

## 5. Merge procedure / acceptance tests

Generator asserts before folding: log sha256 = §1; script and
input-export hash lines in the log = §1 values; input-export
sha256 = existing `header.selmer_json_sha256`; RESULT line
verbatim with `rank=13, dunit_hi=0, GRH_class=open, slack=8` and
`EXIT:0` (missing RESULT = failure even on EXIT:0); CERT_JSON
bits matrix has F₂ rank 13 (recomputed, not trusted); kept rows
re-verified (h | g mod p, h irreducible, symbols recomputed from
`ambientGeneratorCoeffs[0..12]`); `deltaClass`, `deltaTotal`,
`rankBoundClosed`, `grhRemoved`, `sUnitIdentification` all null
with status siblings; `header.grh` still `true`; `cond2`/
`cond2Tag`/`provenanceFlags` byte-unchanged; no label upgrades
in transit. Status/docs fold on the main agent's md pass; this
note does not do it.

## 6. What this does not do

H2 remains open. C13 can now be cited with δ_unit = 0 (units)
and the full slack-8 budget available to δ_class — it cannot be
cited as GRH-removed, rank-bound-closed, or σ-closed: δ_class,
S-unit identification, B1/B2a, S1b, the 269 audit, verifier
adjudication, and the Lean instance are all still owed. Nothing
committed/pushed/submitted without Jason approval.

## Friction footer

- Trouble: "δ_unit = 0" is quotable-sounding and the log's own
  RESULT line ends `GRH_class=open`, yet a fold-in that records
  only the 0 invites "C13 δ = 0 / GRH removed" readings; the
  result is also units-scoped (S-unit identification artefact V
  does not exist yet) and calibration is 3-of-5 fields, both
  easy to drop in transit; and the actual log name
  (`…_20261220.log`) differs from the pre-registered
  `…_20261219.log`, so a generator globbing the registered name
  finds nothing or, worse, a future unrelated file.
- Rule: δ fold-ins populate the proved half as a value with
  mandatory scope + calibration siblings, keep the other half
  null-with-status and the budget as separate arithmetic, leave
  exporter GRH flags and provenance text byte-unchanged until
  the total δ is proved, and cite evidence by actual filename +
  sha256 with the input-export hash asserted against the hash
  the LTS object already carries.
- Expected effect: C13's remaining GRH debt is exactly one
  visible null (`deltaClass`, budget 8) plus named identification
  /theory nulls, the GS slot is now staffable at its designed
  payoff, and no consumer can read this fold-in as closure.
