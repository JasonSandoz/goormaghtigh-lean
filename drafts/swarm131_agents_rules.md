# swarm131 agents-rules — smallest rule additions from swarm121–130 friction

Scope: read `agents.md` friction/self-improving rules; draft only, do not edit `agents.md`.
Themes assigned: W_S precondition, measure before pricing, RESULT banking.
Verdict: three additions, all as sub-clauses of Brief-checklist item 6
(`agents.md:144-152`, beside "Missing RESULT = failure" / "Cheap screens
precede expensive slots"). Nothing else from swarm121–130 needs new law:
the rest is already covered (see §3). `agents.md` currently contains no
`W_S`, no omitted-term pricing precondition, and no shared-header banking
rule (grep 2026-12-22: `W_S|banking|licence_evidence` — no hits in the
rule sections).

## 1. Evidence

### 1a. W_S precondition — same failure three slices running
- swarm127 (`drafts/swarm127_delta_ws_t15.md:125-130`): swarm121 priced
  t15 predicted-dead with W_S "uncomputed, no number exists"; the
  uncomputed term (6.09) exceeded the deficit it caveated (3.76) and
  cost ~1 s of nfinit. Exact W_S flipped the incl-S sign.
- swarm128 (`drafts/swarm128_delta_ws_t16.md:163-171`): swarm125 priced
  t16 "S does not rescue on any priced scenario" with W_S uncomputed;
  exact W_S 9.16 ≈ whole deficit 9.23, cost ~0.1 s — "the swarm127 t15
  failure repeated one slice later, after swarm127 wrote the rule."
  The rule lived only in a friction footer, so the next pricing lane
  never saw it. That is exactly the promotion step the self-improving
  loop (`agents.md` step 4/7) exists for.
- swarm129 (`drafts/swarm129_delta_ws_t18_c19.md:144-150`): swarm116
  t14-sized S scenario 3.0125 vs exact 7.11/4.05 at t18/C19 — third
  slice; scenario gains are not bounds in either direction.
- Folding traps, same lanes: incl-S RESULTs that omit small S primes
  read as excl-S (swarm127:131-135, swarm128 envelope:109-111);
  W_S quoted without (A,B_taper,B0,truncation) invites blind folds,
  sign-flipping at t16 density incl-odd
  (`drafts/swarm130_delta_summary.md:153-156`); degree-1-only S
  scenarios understate f≥2 ideals (swarm128:172-175).

### 1b. Measure before pricing — estimate bands don't transfer
- swarm121 (`drafts/swarm121_delta_t15.md:78-82`) and swarm125
  (`drafts/swarm125_delta_t16.md:116-121`): fields priced three times
  (swarm109/116/117) with no measured RESULT; each lane had to
  re-derive the "0 further pricing sheets" rule for itself.
- swarm128 (`drafts/swarm128_delta_t15_envelope.md:101-117`): the
  ±1.5 estimate band did not contain the measurement (+3.884) —
  band priced slope error only, cross-field anchor hid an intercept;
  a 62 s local run at frozen caps replaced a predicted-dead verdict
  + pending Jason B0 decision with a measured pass. "Envelope slots
  are cheap — measure before pricing decisions, every field."
- Artefact-or-refuse (`agents.md:490`) already refuses repeat prep
  sheets, but it does not name the cheap measurement as the gate
  artefact, nor forbid sign/crossing verdicts from another field's
  curve. The addition below is that naming, not a new regime.

### 1c. RESULT banking — shared header + licence fields are the gap
Already law: missing RESULT = failure regardless of EXIT:0
(`agents.md:144`); verifier PASS without saved log is unverified;
header updated same turn on EXIT:0/RESULT (trouble log,
`agents.md:921`). What swarm121–130 shows still failing:
- Shared-script header never banked: `drafts/crack102.py:5` still
  `RESULT/EXIT: PENDING` after P1–P4 kills banked in md+log
  (`drafts/swarm125_crack102_queue.md:36-39`, "B2 same-turn rule,
  already breached"); swarm130 cell5h1 (`drafts/swarm130_crack102_cell5h1.md:30-32`)
  again defers header banking to "integrator's call (concurrent
  lanes share the file)" — so no lane owns it and it stays PENDING.
  Precedent cost: crack73 (16,8) executed-but-unbanked, outcome
  nowhere on disk, family kill unquotable
  (`drafts/swarm121_c19_gap1_next.md:109-113`).
- Batch-licence fields absent: P1–P4 notes omit
  concurrency/window/launcher log; licence audit reconstructed
  starts from log mtimes, which the rules refuse to count
  (`drafts/swarm125_crack102_queue.md:122-133`).

## 2. Proposed additions (exact text, for main-agent integration)

Insert in Brief-checklist item 6, immediately after the
"Cheap screens precede expensive slots" sentence (`agents.md:152`):

> Omitted-term precondition (swarm127–129): no margin-sign,
> crossing, or rescue verdict ships while a term it omits is
> unbounded. For BDDF/Poitou pricing that means exact W_S over
> all S primes (f≥2 ideals included, not degree-1 scenarios)
> computed in the same lane before the pricing sheet — it costs
> seconds of nfinit and was larger than the deficit at t15
> (6.09 vs 3.76) and ≈ the whole deficit at t16 (9.16 vs 9.23).
> Scenario gains are not bounds in either direction. Every
> W_S/margin quote carries (A, B_taper, B0, truncation,
> excl/incl-S basis, S primes included) in the same line; an
> incl-S RESULT whose omitted small S primes make its gain 0
> is labelled `S_included=none_effective`, never quoted as
> incl-S. Measure before pricing (swarm121/125/128): where a
> frozen-cap measurement (envelope slot, exact W_S) is cheaper
> than the decision it informs, it is the gate artefact under
> artefact-or-refuse — a field priced twice with no measured
> RESULT gets the measurement next, 0 further pricing sheets,
> and no sign verdict is quoted from another field's anchored
> curve (cross-field bands price slope only; intercept error is
> unbounded until measured).
> RESULT banking, shared files (swarm121/125/130): a run is
> banked only when RESULT+EXIT are in the log, the lane note,
> and the script header, same turn. Where concurrent lanes
> share one script header, the brief names the single banking
> owner (integrator) and every lane note states
> `header_banking=<owner|done>`; a header still reading
> PENDING at integration is a banking FAIL for that swarm,
> however quotable the md+log kills are — executed-but-unbanked
> is unquotable (crack73). Run-lane notes for any batch/licence
> claim carry launcher-log path + start/end +
> concurrent-heavy count, or `licence_evidence=none` in the
> RESULT line; mtimes never reconstruct a licence.

Measure (next two swarms): (i) 0 pricing sheets quoting a
margin sign with an unbounded omitted term or a W_S without
params; (ii) 0 fields priced a third time without a measured
RESULT in between; (iii) crack102.py header PENDING cleared
and no new PENDING header survives its swarm's integration.
Prune/merge if a later rule absorbs any clause.

## 3. What not to add (already covered — do not duplicate)
- "0 further spec/pricing sheets" per route (Poitou swarm121/130,
  delta swarm130): artefact-or-refuse (`agents.md:490`) + the
  measure-before-pricing clause above; per-route restatements in
  footers are the symptom, not new law.
- Bare `gp`/PATH, `python3 -u`, log naming, s=kerDim, superseded
  banners, discharged-kill grep: all already in Brief-checklist
  items 3/5/6/7; swarm127/128 gp footers are compliance failures,
  not rule gaps.
- Verifier (t,index) assert, toy-one-prime, integrity-vs-margin
  RESULT split (swarm130 t15 shards): script-local, already
  landed in `drafts/bddf_t15_shards.py`; promote only if the
  t16/t17 shard port repeats the trap.
- Adoption-unit citation (swarm121 t8 labels), landed-amendment
  lines (swarm121 C19 iso): real but single-instance; hold until
  a second occurrence, per smallest-rule discipline.

RESULT swarm131_agents_rules additions=3 placement=brief_item6_after_agents.md:152 themes=WS_precondition,measure_before_pricing,RESULT_banking_shared_header agents_md_edited=0 closes=0 delta_paid=0 grh=1 EXIT:0

## Friction footer
- Trouble: evidence for one rule was split across three friction
  footers (127/128/129) each restating it because the prior
  restatement never reached agents.md — footer-to-law promotion
  is the bottleneck, not rule discovery. Guessed: nothing;
  coverage checked by grep against agents.md rule sections.
- Rule that would help: integration of each swarm lists footer
  rules as promoted / already-covered / held-single-instance in
  the fold, so a rule restated twice is automatically promoted
  (this draft is that list for swarm121–130, three swarms late).
