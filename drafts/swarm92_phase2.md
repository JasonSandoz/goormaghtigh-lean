# swarm92 4/10 — Phase 2 after shard union (t9 delta)

Scope ONLY this file. NO Lean/git/heavy/dispatch. Sources:
`drafts/delta_shard_aggregate.md`, `drafts/delta_certify_shard.py:1-70`,
`drafts/banked_20261221_r4c_t9_50854840015.log`,
`drafts/delta_t9_certify_monitor.py:1-30`, `drafts/certify_one.gp:1-13`,
`drafts/swarm90_jason_bundle.md` §2.

## Verdict in one line

**Nothing computational remains for t9 `cert=1` / t9 `delta_paid`:**
the single-run diag (R4c/D1, run 50854840015) already ran Phase 1
*and* Phase 2 inside PARI and returned `cert=1`. The shard union
alone would still owe Phase 2 + equivalence gate and pays nothing;
it is now redundant corroboration / bad-prime localisation, not a
step on the t9 critical path. Remaining work is scoring/fold
bookkeeping (main-owned) and, only if the shard primitive is to be
reused at other fields, the t3 toy equivalence gate.

## 0. Two artefacts, do not conflate

| artefact | what it proves | ceiling |
|---|---|---|
| 16/16 Phase-1 shards, union [2,47685028], tested=2870111, bad=0, spot_ok=1, clgp=2, fu=8 (`delta_shard_aggregate.md`) | every tested prime ideal (norm ≤ Zimmert bound 47,685,028) has class in computed factor-base group G_FB; e∈{0,1} split 1435211/1434900 | `phase1_shards_complete=1 phase2_owed=1 delta_paid=0`; union ≠ cert=1 |
| R4c single run 50854840015, head `6076f52e…`, `certify_one.gp` sha256 `ed07a4fe…`, GP [2,17,3], cap1800 | `RESULT t9_certify mode=diag cert=1 clgp=2 fu=8 total_ms=1050520`, EXIT:0 (banked log :2994-2996) | full `bnfcertify` (diag = full + debug): class + units certified |

Phase timing inside R4c (banked log): PHASE 1 testing primes
≤47,685,028 (:105-106), last passing p=47,676,527 at elapsed 900–960s
heartbeats; PHASE 2 [UNITS/RELATIONS] testing primes ≤355,598
(:2990-2991); RESULT at total 1050.5s. So Phase 2 cost is bracketed
≈90–150s (Phase-1 end between the 900s and 960s heartbeats) — the
previously "unpriced" Phase 2 is now measured, and it is *not*
dominant: Phase 1 ≈85–90% of the run. This prices future fields:
sharding Phase 1 attacks the dominant term; a Phase-2-only slot
would be a ~2-minute tail, not the wall.

## 1. What remains for cert=1

- **t9: nothing.** Acceptance per monitor design
  (`delta_t9_certify_monitor.py`): EXIT:0 + GP `RESULT t9_certify
  cert=1` ⇒ verdict CERTIFIED. All present in banked log, with
  provenance asserts clgp=2/fu=8 matching exporter, head + script
  sha in header. No rerun, no cap decision, no Phase-2 slot.
- **Shard route alone (counterfactual / other fields):** Phase 2
  (units/relations saturation, primes ≤355,598 at t9) has **no
  designed Phase-2-only slot** (`swarm90_jason_bundle.md` §2:
  "no Phase-2-only slot is designed"). A shard union can therefore
  never be stitched into `cert=1` by bookkeeping; cert=1 requires
  either (a) a single `bnfcertify` run completing both phases
  (done at t9), or (b) a newly designed + equivalence-gated
  Phase-2 artefact whose composition with Phase-1 shards is itself
  argued. (b) is only worth building if a field's Phase 1 is
  shardable but its single-run total exceeds an authorised cap
  while Phase 2 stays ~minutes — price per field from R4c split,
  do not assume t9's ratio transfers.
- Quotient shortcut note: `bnfcertify(bnf,1)=1` would pay only the
  class half (delta_unit still owed; `certify_one.gp:3-5`). Not
  needed at t9 — full cert already landed. Do not downgrade the
  t9 claim to quotient language in folds.

## 2. Equivalence gate

- Design requirement (`delta_certify_shard.py:40-43`): before
  production trust in the custom per-prime loop
  (`idealprimedec` + `bnfisprincipal(bnf,pr,0)`) as a replacement
  for libpari-only `bnftestprimes`, run toy rung: t3 field, small
  bound, custom loop vs `bnfcertify` quotient result; plus
  calibration shard.
- Status: calibration PASS (50857142544, [2,200000), tested=18472,
  bad=0, spot_ok=1, ~0.94ms/tested); every production shard also
  carries spot_ok=1 (flag=3 ideal-identity check at p=2 pinning
  `bnfisprincipal` semantics in-log). **t3 toy equivalence gate:
  still owed** — no artefact in drafts discharges it
  (`swarm90_jason_bundle.md`: "still owed before production trust").
- Consequence split:
  - t9 claim does **not** depend on the gate: cert=1 came from
    PARI's own `bnfcertify`, shards are corroboration only.
  - Any future field where shard union is load-bearing (e.g. t12,
    slack B=2, shards emitted `bddf_t12_prod_shard*.gp` — different
    primitive, check before conflating) must discharge t3 toy
    first, or the union is evidence-only (`delta_paid=0`).
  - Gate acceptance shape (proposed, main to ratify): same field,
    same bound, custom-loop e-vector == quotient-certify verdict,
    plus a deliberately non-member prime ideal hanging/failing
    localised (negative control), RESULT line carrying both
    verdicts; missing RESULT = fail (GP exit-0 trap).

## 3. delta_paid

- **t9: paid, conditional only on fold.** cert=1 full ⇒
  delta_class(t9)=delta_unit(t9)=0, slack B=2 paid outright, GRH
  removed **at t9 only** (monitor verdict text; bundle §settled).
  `delta_paid` flips 0→1 for t9 when main scores/folds run
  50854840015; until that fold lands in STATUS/OBLIGATIONS, quote
  as "cert=1 banked, fold owed", never from the shard aggregate
  (whose `delta_paid=0` ceiling is correct for shards alone and
  now stale as a statement about t9 overall — do not quote it as
  current t9 state).
- **Untouched by cert=1:** t9 cond1=0 defect (s=kerDim=4) and leaf
  closure; every other field's delta (t12 B=2 still open,
  delta_paid=0; C13/C19 etc. unchanged). GRH labels shrink
  field-by-field, never wholesale.
- No other `delta_paid=1` artefact exists in drafts; FB-doubling
  STABLE, BDDF reductions, shard union all remain
  `delta_paid=0 evidence_only`/Phase-1-only wherever quoted.

## 4. Ordered checklist (residual)

1. Main: score 50854840015 with monitor, fold cert=1 into
   STATUS/plan/README/OBLIGATIONS (t9 GRH label removed, B=2 paid,
   cond1 defect explicitly untouched); supersede shard-aggregate
   ceiling line so it is not quoted as current state.
2. Main/Jason: no t9 cap/Phase-2 decision remains — remove from
   decisions bundle; D2 t10 quotient pricing may now use measured
   Phase-2 ≈90–150s at deg17 as a (labelled, non-transferable)
   reference point.
3. Only if shard primitive reused load-bearing: t3 toy equivalence
   gate (incl. negative control) before dispatch; design
   Phase-2-only slot or accept single-run certify as the only
   cert=1 route per field.
4. Do not dispatch further t9 shards / Phase-2 slots; union already
   complete and redundant post-cert.

FOLD: t9 Phase 2 is DONE inside R4c single-run diag 50854840015
(PHASE 2 primes ≤355598, RESULT cert=1 clgp=2 fu=8 total_ms=1050520,
EXIT:0; Phase 2 ≈90–150s of 1050s, Phase 1 dominant) — nothing
computational remains for t9 cert=1/delta_paid (delta_class=
delta_unit=0, B=2 paid, GRH off t9 only, cond1 defect untouched),
only main scoring/fold; shard union alone (16/16, tested=2870111,
bad=0) still = phase1_complete + phase2_owed + delta_paid=0, no
Phase-2-only slot designed, and t3 toy equivalence gate (custom
loop vs bnfcertify quotient; calibration+spot_ok PASS) still owed
before shard primitive is load-bearing at any other field.
Friction: aggregate sheet's correct-but-stale ceiling
(delta_paid=0, "t9 GRH-conditional") sits beside banked cert=1 log
with no superseded marker — quotable as current state by mistake.
Rule: when a single-run cert supersedes a shard/evidence sheet,
fold adds one-line SUPERSEDED-BY run-id header to the evidence
sheet in same turn; measure = 0 status quotes citing shard ceiling
for a certified field.
