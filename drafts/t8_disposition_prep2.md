# t8 B1/B2 disposition prep2 — options priced + promotion steps (swarm67 9/10)

Date: 2026-12-20. Scope: this file only. No Lean/git/CAS run
by author; nothing committed/pushed/submitted. Prep only:
main picks and records the disposition; no swarm agent picks
(`t8_promotion_next_exec.md` §2 item 7). Prices below are
judgement estimates of main/swarm/Lean-slot cost, not
measurements, and move no counts: promotions / true-Ann
assemblies = 0, curves closed by Coleman = 0, H2 open,
ceiling "both halves landed, promotion owed".

Sources: `drafts/t8_b_disposition_memo.md` (swarm60,
sha256 `58f250b9…fb4` author-recomputed; options (a)/(b) ×
(i)/(ii) defined there, not restated in full),
`drafts/t8_promotion_next_exec.md` (`5e323514…c5e`, §1 pins,
§2 owed set, §3–§5 steps), `drafts/theory_fields_b1_design.md`
(`e66cfcb5…ce48`, B1 strengths/routes/acceptance),
`drafts/lts_packaging_v4.md` (`b30efd1b…8f`, B2 naming —
new since the memo's two-source scope, §1 below),
`drafts/status_2217.md` (`ec893b34…7990`, memo landed,
main pick owed, estimate unchanged).

## 1. One correction to the memo's B2 picture

The memo, restricted to its two sources, correctly reported
"no t8-specific B2 value" and refused to equate B2 with B2a.
`lts_packaging_v4.md` (canonical naming inherited from v3,
restated as still standing) supplies the missing identity:
**bare "B1/B2/C1/C2" is banned in LTS-facing text;
B2 = B2a + B2b + B3**, where B2a = exported rows are the
local conditions, B2b/B3 = `selmer_dim_eq` / `rank_le_selmer`
labelled fields. So main's B2 disposition is not one
free-text item; it decomposes, and each part prices
differently at t8:

- **B2a at t8**: isoUsed=0, depUsed=0 (Selmer v3 pin
  `24c65626…f781`, certifyMode=2/certifyResult=1). v4 §3:
  "t10/t11 isoUsed=0 add no B2a debt" — the same fact pattern
  at t8, but that sentence is about t10/t11; main records
  the t8 instance explicitly, no analogy-by-silence. Note
  B2a also covers the S1a pairing identification in
  OBLIGATIONS usage ("B2a/S1a pairing identification" on
  GRH curves) — at t8 S1a is already owed item 3, so main
  states whether B2a-at-t8 is fully absorbed by S1a or has
  a residue; that one sentence is the whole B2a cost.
- **B2b/B3 at t8**: `selmer_dim_eq` / `rank_le_selmer` are
  rank-bound-route fields (v4 §3: numeric instances are not
  the bridge, never `decide` on numerics, finite ker
  identities are not `rank_le_selmer`). The t8 promotion is
  the σ/Coleman route; whether B2b/B3 are consumed by the
  fused field at all is main's applicability call
  (`t8_promotion_exec.md`: main records which of B1/B2/C1/C2
  apply to t8, with field names, before step 4). If not
  consumed, the disposition is not-applicable *for this
  leaf* with that reason — B2b/B3 remain owed globally for
  rank-bound leaves; recording t8 N/A must not read as
  discharging them.

This decomposition makes memo option B2-(ii) (N/A with
reason) statable without inventing content, and makes
B2-(i) (name it with a row) three rows or one row naming
three parts — main's call, priced in §2.

## 2. Options priced

Cost units: main-minutes (only main can supply label text),
swarm slots (drafting/transcription prep), serialized Lean
slots (main-only, swarm quiesced, memory gate each), CAS
(none — landed row needs no re-export), and downstream debt
(label carried into assembly corollary / template / LTS).
All four pairings remain recordable; pricing is not a pick.

### B1-(a): not-owed at t8, citing design sheet + certify pin

- Main: ~15–30 min. One header paragraph naming curve t8,
  strength B1-strong, δ = 0, route full bnfcertify=1,
  S = exporter's S_fin, unconditional, S1a/S1b/S1c +
  Coleman still owed (design sheet §6 acceptance shape;
  missing strength/S/δ = ceiling-drop defect).
- Swarm: 0 slots beyond a citation-check pass folded into
  step-3 drafting. Lean: 0 extra slots. CAS: 0.
- Downstream debt: none machine-visible; conditionality
  rests on the pinned citation, same posture as S1a
  resting on isoUsed=0. Template consequence: C7/t6 (the
  other certify curves) inherit the same citation shape;
  GRH curves cannot copy it (B1-weak, δ_class unbounded,
  budgets t9/t12=2 tightest) — template must mark (a) as
  certify-curves-only or the first GRH promotion re-opens
  this decision under time pressure.
- Risk priced: if a later audit rejects citation-as-
  disposition, retrofit = B1-(b) cost paid then, plus
  re-check of any leaf already quoting t8. Reversible,
  but not free after template propagation.

### B1-(b): labelled field + OBLIGATIONS row

- Main: ~45–90 min. Field text (injection + defect as
  separate fields, delta a parameter, abstract true
  ambient, S in statement, no GRH in type; B1-strong as
  its own field, not weak-with-δ=0 — design sheet §2),
  final names pinned (sheet's `AmbientInjection`/
  `AmbientExhausts` are guessed vocabulary), OBLIGATIONS
  row drafted.
- Swarm: 1 slot to draft field/row text against §2 for
  main edit; main still owns final wording. Lean: 0 extra
  slots if field rides in the step-4 file (Check B covers
  it); +1 serialized slot only if main wants the field
  shape checked standalone before generation. CAS: 0.
- Downstream debt: leaf conditional on B1 in its statement
  until an in-Lean discharge lands (none exists; certs
  omit B1 deliberately today). Assembly corollary and any
  quotable pass sentence carry the B1 label. Template
  consequence: first B1 field instance lands at t8 instead
  of the expected φ-prototype (t10) / rank-bound leaf —
  a recorded override, and the t8 instance is B1-strong
  shaped, so the φ consumer still owes its B1-weak
  instance; (b) does not pre-pay that.
- Benefit priced: conditionality machine-visible, matches
  C1 fused-field handling, no audit-retrofit risk.

### B2-(i): name B2 at t8 with OBLIGATIONS row(s)

- Main: ~30–60 min now that §1 decomposition exists
  (was unpriceable free text in the memo). B2a sentence
  (isoUsed=0, relation to S1a) + B2b/B3 applicability +
  row(s). If B2b/B3 become carried fields: +field text
  each, leaf conditional on them, same label-travel rules
  as B1-(b); discharge is theory work, not priced here.
- Swarm: 1 drafting slot. Lean: 0 extra if text-only rows;
  fields ride Check B. CAS: 0.
- Downstream: explicit status whichever way B2 resolves;
  no silent-drop surface at LTS packaging (bare "B2"
  banned there anyway, so the decomposition is owed at
  packaging time regardless — (i) pays it now, at t8,
  where the pins are in hand).

### B2-(ii): not-applicable at t8, with reason

- Main: ~15–30 min, *if* the reason is the §1
  decomposition (B2a: no iso debt at isoUsed=0, residue
  absorbed by S1a or named; B2b/B3: not consumed by the
  σ/Coleman fused field). Bare "N/A" still fails; reason
  must name the pins it rests on so drift re-triggers.
- Swarm: 0–1 slot (citation check). Lean/CAS: 0.
- Downstream debt: B2b/B3 remain owed for rank-bound
  leaves and at LTS packaging; t8 record must scope N/A
  to this leaf. Risk: if assembly later routes t8 through
  a rank-bound consumer, B2 re-opens at (i) cost.

### Pairing totals (judgement, main-minutes / extra slots)

| pairing | main | swarm | Lean extra | label debt in leaf |
|---|---|---|---|---|
| (a)+(ii) cheapest | ~30–60 | 0–1 | 0 | none beyond S1a/S1b/S1c/C1/C2 |
| (a)+(i) | ~45–90 | 1 | 0 | B2 parts if fielded |
| (b)+(ii) | ~60–120 | 1 | 0–1 | B1 |
| (b)+(i) most conservative | ~75–150 | 1–2 | 0–1 | B1 + B2 parts if fielded |

None of the four blocks on CAS, certify re-runs, or Jason
decisions; the only scarce resource is main-minutes for
label text, which is also owed for items 1,3,4,5,6
(L1, S1a, S1b, S1c, shape pins) in the same step-3 sitting.
Batching B1/B2 into that sitting is the cheap path under
every pairing; splitting it out re-pays pin re-verification.

## 3. Promotion steps (where the disposition lands)

Per `t8_promotion_next_exec.md` §2–§5; this sheet adds only
the disposition's place in the sequence.

1. **Preflight (main, light)**: re-pin §1 sha256 table
   (bridge `f9bfe6b5…` / generator `19b01bad…` per §1.1
   adjudicated fold; quoting `dd0514a3…` is a defect);
   any further drift = STOP. No Lean/CAS running;
   MemAvailable ≥ 300Mi gate logged before any Lean slot.
2. **Step 3 — label text (main)**: items 1,3,4,5,6 +
   item 7 disposition (this sheet §2 pairing) drafted in
   one sitting; OBLIGATIONS rows drafted for every field
   carried; all pinned verbatim in the step-4 header.
   Exit criterion: nothing owed is silence. A label that
   cannot be stated exactly pauses promotion at that gate
   (finite layers remain valid finite data) — logged
   outcome, not silent deferral.
3. **Step 4 — generation**: shape decisions confirmed or
   explicitly overridden (log-cert truncation option (b),
   single-row fused cert option (a); forbidden fills as
   listed). Generator with refuse-to-emit asserts +
   `--check` byte-identical regeneration; finite layer
   transcribed by generator only; fused field
   `annihilator_vanishes_of_stoll_t8` with doc comment
   citing in §3.2 order (… shape pins, B1/B2 disposition,
   re-pinned bridge sha). Minimal imports, never wholesale
   Mathlib; importable-vs-standalone mechanism recorded.
4. **Step 5 — serialized checks (main only, swarm
   quiesced)**: Check A finite layer EXIT:0 → Check B
   full file at identical finite bytes → axiom gate
   (expected none/propext per pre-statement; sorryAx /
   ofReduceBool / unexpected choice/quot = STOP) →
   mutations 1–6 binding, per-mutation results quoted.
   Log names pre-registered; missing EXIT line = failure.
5. **Exit**: pass sentence quotable whole (exec §5 form,
   bridge sha updated) + docs updated same turn
   (STATUS/plan/README/OBLIGATIONS/agents.md, t8 rows
   superseded in place), or logged shape defect repricing
   later promotions. `curve_A` wiring is a separate last
   gate. No second promotion shape before this lands;
   % rejudge is a separate sheet. Nothing committed/
   pushed/submitted without Jason approval.

Decision form for main (fill in step-3 sitting, paste into
step-4 header): B1 = (a)/(b) + strength/S/δ sentence or
field name + row; B2a = absorbed-by-S1a / residue named;
B2b/B3 = fielded / N/A-for-this-leaf with reason; pairing
total accepted; template scope note (certify-curves-only
if (a)).

## Friction footer

- Trouble: the swarm60 memo's two-source scope made B2
  look like unstructured free text ("no t8 value in any
  source"), while `lts_packaging_v4.md` already carried
  the canonical B2 = B2a+B2b+B3 decomposition — pricing
  from the memo alone would have overpriced B2-(i) as
  unpriceable and underpriced the LTS-time repayment.
  Rule applied: prep2 widened sources to packaging v4 +
  status sheet, flagged the memo's B2 picture as
  superseded in that one respect, and priced B2 by parts.
  Expected effect: main's disposition uses LTS-legal
  names from the start; no bare-"B2" text to rename later.
- Trouble: B2a's t8 status invites analogy from v4's
  "t10/t11 isoUsed=0 add no B2a debt" sentence. Rule
  applied: fact pattern noted, t8 instance still main-
  recorded explicitly, S1a-absorption stated as main's
  sentence to write. Expected effect: no neighbour-analogy
  discharge enters the header by citation drift.
- Trouble: priced options tempt a cheapest-pairing
  recommendation that pre-picks for main. Rule applied:
  costs, debts, and retrofit risks priced per pairing,
  decision form left blank. Expected effect: main trades
  main-minutes against machine-visible conditionality
  knowingly; step-4 header records a decision.
- Guessed: all minute/slot prices (judgement, no measured
  label-drafting anchor on record). Measured by author:
  sha256 of the five sources. Inherited: options, owed
  set, steps, ceilings; stale on next landing touching
  certify pins, S, bridge sha, or B2 naming.
