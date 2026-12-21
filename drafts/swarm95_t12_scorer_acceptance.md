# swarm95 — t12 BDDF scorer acceptance spec (main banks against this)

Scope ONLY this file. NO Lean/git/heavy/GHA dispatch/downloads by
author; no scorer run here. Sources:
`drafts/swarm95_status_fold_amended.md` (current state; supersedes
the shard-0-absence clauses of `drafts/swarm93_t12_delta_next.md`)
and `drafts/swarm93_t12_delta_next.md` (scorer mechanics/ceilings).
H2 OPEN; nothing below is a scorer RESULT — as of the fold, no
`RESULT bddf_certified_scorer t=12` exists and no t12 shard
slot.logs are banked in-tree. This spec is the exact gate main
applies when banking the scorer output; any clause failing is
STOP/HOLD with the failure named, never a silent re-price,
re-dispatch, cap/B0 escalation, or hand-sum.

## 0. Inputs that must exist before scoring counts

1. **16 banked shard slot.logs, no dispatch.** Shard 0 =
   run 50859032362; shards 1–15 = runs 50859041304, 50859100746,
   50859109588, 50859116416, 50859123149, 50859131135,
   50859137698, 50859145843, 50859153137, 50859050440,
   50859057753, 50859065622, 50859074393, 50859083047,
   50859092293 (set as listed in the amended fold; shard identity
   is proven by each log's own RESULT `shard=/lo=/hi=` fields,
   never by run-id ordering). Slot.log only per shard, sha256
   recorded per log, bundles deleted. Scoring is by slot.log
   EXIT, never workflow conclusion.
2. **Per-shard acceptance, all 16:** slot.log `EXIT:0`; exactly
   one `RESULT bddf_t12_production_gp` line with
   `delta_paid=0 grh=1` and `skipped=0`; shard intervals
   contiguous and covering `(0,2000000]` exactly once (B0=2e6,
   16 equal-width shards, no gap, no overlap, no duplicate
   shard). Shard 0 verbatim pin:
   `RESULT bddf_t12_production_gp shard=0 lo=0 hi=125000
   primes=11730 candidates=11635 reduced=11635 skipped=0
   elapsed_ms=37279 delta_paid=0 grh=1` (run 50859032362).
   Do NOT dispatch shard 0 (or any shard) again.
3. **Aggregate pins:** Σprimes=148929,
   Σcandidates=Σreduced=148992, Σskipped=0 over the 16 logs
   (equivalently shards 1–15: Σprimes=137199,
   Σcandidates=Σreduced=137357). Any mismatch = wrong/missing/
   duplicated log set; STOP before scoring. RESULT lines alone
   score 0 — the REDUCED alpha records in the slot.logs are the
   payload; `reduced=candidates` is forced under asserted/
   GRH-conditional clgp=1 and is NOT principality evidence.
4. **Scorer invocation (light, local, main only):**
   `python3 drafts/bddf_certified_scorer.py --t12-log <16 banked logs>`
   with the exact 16 banked paths recorded alongside the output.
   The scorer is the only W authority: never hand-sum REDUCED
   weights, never patch its output, never score a subset and
   extrapolate.

## 1. Alpha witness checks (every REDUCED record, exact)

The scorer exact-verifies every alpha (`bddf_prime_witness.py`
checks as recorded in swarm93). Acceptance requires each counted
record to pass ALL of:

- `p` is prime;
- `g(r)=0 mod p` for the record's root `r`;
- `p ∤ index`;
- alpha is integral;
- `alpha ∈ (p, z−r)`;
- `|N(alpha)| = p`.

Plus set-level checks: dedupe on `(p,r)` (a duplicate counted
twice is a fake-margin path), and S_fin exclusion per §2.
Clean-pass counts: `rejected=0`, `unverified=0`,
`dupes_dropped=0` (disjoint shards ⇒ any dupe means overlap or
a duplicated banked log). Any rejected/unverified/dupe > 0 is
HOLD, not a clean bank: main does not quote `closes_numeric`
until the count is explained (expected cause if large:
alpha-shape/parsing bug — some shard-1 alphas have very large
coefficients — fix witness parsing before any re-dispatch;
re-dispatch of shards is not authorised by a parse failure).
Records failing a check must contribute 0 to W; a margin that
depends on an unverified/rejected record is void.

Accounting identity main must be able to reconcile from the
scorer output + banked logs, with no unexplained residue:
148992 REDUCED records in = verified-counted + S_fin-dropped
(§2) + rejected + unverified + dupes_dropped. If the scorer
output does not expose enough counts to reconcile, that is a
banking gap to name, not a pass to assume.

## 2. S_fin prime 1677323 exclusion (double-count guard)

- The shard `.gp` excludes only {2,3,131,1093}; S_fin prime
  1677323 (shard-13 range) may sit inside that shard's reduced
  records. Its presence or absence in the records is NOT itself
  a pass/fail — the handling is.
- Required handling, scorer-only: any 1677323 record is dropped
  from W_REDUCED (it is already in W_S; double-count
  mutation-tested in the scorer) and its weight enters exactly
  once, via the scorer's W_S lower bound. Expected
  S_fin-dropped count is 0 or 1; >1 means duplication — HOLD.
- Forbidden: hand-adding its weight, hand-removing it from a
  log, scoring around the scorer to "fix" it, or quoting a
  margin from any sum that includes it in both W_REDUCED and
  W_S. A margin that only exceeds 0 via the double count is a
  failure, full stop.

## 3. RESULT line main must bank (verbatim, with provenance)

Bank the scorer's full output log (not just the RESULT line)
plus: scorer EXIT code, sha256 of the scorer log, the exact
command, and the 16 input log names + sha256s. The banked
RESULT must be the scorer's own line, transcribed verbatim —
main never rewrites field names/order/values to fit this spec;
any deviation from the required tokens below is flagged as a
deviation, not edited away. Required form (values as emitted):

```
RESULT bddf_certified_scorer t=12 … margin=<W_cert_lb−ceil> closes_numeric=<0|1> poitou_owed=1 delta_paid=0 grh=1
```

- Missing RESULT line = failure (scorer crash/timeout/partial
  output banks as a failure artefact with its EXIT, never as a
  margin).
- `margin` is `W_cert_lb − ceil` as computed by the scorer;
  main quotes the emitted value and sign exactly, no rounding
  across the 0 boundary, no density/plateau estimate substituted
  (the ~+2.4 tent-density expectation is not the scorer margin).
- `poitou_owed=1 delta_paid=0 grh=1` must be present as emitted;
  if the scorer ever emits otherwise, STOP — that is a scorer/
  label change requiring re-derivation, not a bonus.
- Quote the margin in STATUS/reports only after this RESULT
  exists in the banked scorer log, always with run/log sha256
  and the §4 ceiling attached.

## 4. WEAK gate ceiling (what margin>0 does and does not buy)

- **margin > 0 (strictly; margin = 0 fails):** closes ONLY the
  numeric WEAK gate for `delta_class(t12) <= 2` (B=2: threshold
  9, kerDimUpper 7, slack 2; weak/rank-bound form). Still owed
  before any delta is paid: Poitou explicit-formula Lean lemma
  + quotient/H_known accounting. `delta_paid` stays 0 until
  those land; cond2 rows are NOT de-conditioned (only
  `delta_class=0` would do that); t12 remains grh=1-labelled
  in the RESULT; no curve/leaf closes; no % move beyond a
  pre-registered trigger main names with RESULT+EXIT+sha.
  Never quote as "t12 unconditional", "delta_class(t12)=0", or
  "delta paid".
- **margin <= 0:** B0=2e6 insufficient as certified. Next move
  is a priced B0-extension/shape decision for Jason/main —
  never silent cap/B0 escalation, never full bnfcertify
  re-dispatch (infeasible: run 50854910017 EXIT:124, Phase-1
  0.00053%). Bank the negative RESULT with the same provenance;
  a negative margin is a landed artefact, not a reason to
  re-run shards.
- Either sign: REDUCED alphas are principal-only witnesses
  (sufficient-not-necessary, skip-safe); the scorer margin is
  a certified lower-bound statement, not an exact W.

## 5. Failure modes (name which one; do not stack fixes)

| Failure | Signature | Required response |
|---|---|---|
| Missing/duplicate shard log | §0.2/§0.3 pins fail | STOP; bank correct log set; no dispatch |
| Shard EXIT≠0 or RESULT missing | slot.log, not workflow conclusion | That shard not landed; main re-derives, no silent re-dispatch |
| Aggregate count mismatch | Σ ≠ 148929 / 148992 / skipped≠0 | Wrong log set; STOP before scoring |
| Alpha check failures | rejected/unverified > 0 | HOLD; fix parsing/shape first; margin unquotable until explained |
| Dupes | dupes_dropped > 0 | HOLD; overlap/duplicated log; W suspect until resolved |
| S_fin double count | 1677323 in W_REDUCED and W_S, or dropped > 1 | Margin void; scorer-only re-score, never hand-adjust |
| No scorer RESULT | crash/timeout/partial | Bank as failure with EXIT+sha; no margin quoted |
| Label drift | `poitou_owed/delta_paid/grh` ≠ 1/0/1 | STOP; re-derive labels before banking |
| margin <= 0 | closes_numeric=0 | Bank negative; B0/shape decision to Jason/main |
| Ceiling breach in reporting | margin>0 quoted as delta paid / unconditional / cond2 de-conditioned | Correct same turn; §4 ceiling re-attached verbatim |

FOLD: t12 scorer acceptance is now a checkable gate, not a
vibe — 16 banked slot.logs (shard 0 = 50859032362, shards 1–15
per §0.1, all EXIT:0, Σprimes=148929, Σcandidates=Σreduced=
148992, Σskipped=0, contiguous (0,2e6]) → scorer-only scoring
with every alpha exact-verified (p prime, g(r)=0 mod p,
p∤index, integral, alpha∈(p,z−r), |N(alpha)|=p), dedupe (p,r),
S_fin 1677323 dropped from W_REDUCED and counted once via W_S,
clean counts rejected=unverified=dupes=0, accounting identity
reconciled against 148992 → bank verbatim
`RESULT bddf_certified_scorer t=12 … margin=… closes_numeric=…
poitou_owed=1 delta_paid=0 grh=1` with EXIT + sha256 + command
+ 16 input shas. margin>0 closes only the numeric WEAK gate
delta_class(t12)<=2 (Poitou Lean lemma + quotient/H_known
still owed, delta_paid=0, cond2 not de-conditioned, grh=1);
margin<=0 banks negative and goes to Jason/main as a priced
B0/shape decision. No shard dispatch, no hand-sum, no
bnfcertify rerun at any cap.

Friction footer:
- Trouble: swarm93's next-step sheet was written when shard 0
  read as missing, so its dispatch step is now actively harmful
  if followed literally (duplicate of 50859032362), while its
  scorer mechanics remain the authority — one sheet, half stale,
  half load-bearing, with the staleness only visible via the
  swarm95 amended fold.
- Smallest fixing rule: acceptance specs cite the amended fold
  for state and the older sheet only for mechanics, and state
  the supersession in their first paragraph (as §0/header here),
  so no reader can execute a superseded dispatch step out of a
  mechanics source.
- Measure: scorer banked against §0–§5 with zero shard
  re-dispatches and zero hand-sums; any HOLD names its §5 row.
