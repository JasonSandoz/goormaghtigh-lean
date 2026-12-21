# Next slots after φ refuse — serial order

Date: 2026-12-20 (H2 swarm61 10/10). Scope: this file only.
No Lean, no git, no CAS run by this agent; nothing
committed/pushed/submitted. Planning sheet only — it
authorises no run by itself; main owns sequencing, Lean
checks are serialized main-only (one at a time), one heavy
CAS at a time. If a newer RESULT/REFUSE line contradicts a
row here, that line wins and this sheet is superseded in
place, not stacked.

Order, whole sheet in one line:

> φ fix → emit → `--check` → Lean (gated) →
> Jason mem decision → control retry3 → C13 →
> C19 → t8 → W1 → t15.

## 0. Predecessor state, with ceilings

- **φ generator refused, correctly refusing, on a wrong
  predicate.** `drafts/gen_phi_t10_20261220.log` is one line:
  `REFUSE row 0: p=5 divides a coefficient denominator
  (out file untouched: sha256 before=None after=None)`.
  No `drafts/h2_phi_t10_bridge.lean` was emitted; φ remains
  **zero submittable bytes**. The refuse is a generator bug,
  not data: `drafts/gen_phi_bridge.py:552-555` asserts
  `all(p % den != 0 for den in denominators)`, which tests
  "den does not divide p", the converse of the message.
  With the pinned denominator set ⊆ {1, 2} (asserted
  :504-505) and p odd, p never divides a denominator, yet
  `p % 1 == 0` for every p, so row 0 refuses for *any* first
  row — the emit path was unreachable as written. This is
  a false-refuse (safe direction: nothing emitted, nothing
  false passed), and it is exactly the failure class the
  refuse-to-emit design exists to make cheap. It decides
  nothing about δ, GRH, or t10.
- **The two swarm59 audit defects are already fixed in the
  template** and are not re-opened by the refuse:
  `monicPoly` normalisation inside `gcdFuel`
  (`gen_phi_bridge.py:908-932`, vs `modFuel`'s monic-divisor
  assumption) and `ker_trivial`/`ker_trivial_rows` emitted
  in the N·M combo orientation (:1234-1254,
  `drafts/phi_ker_trivial_design.md`). Both are still
  **unmeasured**: no emit, no Lean check, no timing exists
  for either. Do not quote them as working until slot 4.
- **Memory gate state unchanged** (`drafts/status_2217.md`
  07:51 PST, `drafts/mem_pressure_audit.md`,
  `drafts/mem_gate_decision_brief.md`): virtio balloon
  holds 6.14 GiB of 8.19 GiB, effective RAM ≈1.75 GB,
  MemAvailable normal band ~300–480 MiB, deflation windows
  to 1957 MiB, the 2.5 GiB C13 GS gate never observed
  passable. No option taken, gate not lowered. δ_class
  still **unbounded everywhere**; any eventual GS bound is
  quoted only with "conditional on unproved 2-tower
  finiteness" in the same sentence. Estimate unchanged
  ~85% unconditional / ~57% LTS-submittable (judgement).
  H2 OPEN; promotions / true-Ann assemblies = 0.

Serial discipline throughout: exact tool paths
(`~/miniforge3/envs/sage/bin/gp`, `~/.elan/bin/lean`,
sage-env python with its PATH prepend), gp stdin always
`</dev/null`, `test ! -e` log guards (name collision =
stop and report, never `>`-overwrite), missing RESULT =
failure even on EXIT:0, no cap grows without a fresh
pre-registered decision, main-held foreground for every
CAS/Lean slot (never `setsid`/`nohup`/`&`), launch-minute
`avail=`/`balloon=`/`swapFree=` in every heavy START
header, nothing committed/pushed/submitted without Jason
approval.

## 1. φ fix (writer scope, before any re-emit)

Separate writer scope; writing ≠ running; no other file
touched by the writer.

- One-line, semantics-restoring edit to
  `drafts/gen_phi_bridge.py:553`:
  `all(p % den != 0 ...)` → `all(den % p != 0 ...)`.
  That is the whole fix. No pin, registry number, row
  sequence, assert, or emitted-template change rides
  along; in particular the denominator-set assert
  (⊆ {1, 2}) and the p-odd/p-prime asserts stay, so after
  the fix the denominator assert is implied twice over at
  t10 — keep it anyway: it is the guard that stays live
  if pins ever move to a curve whose denominators are not
  ⊆ {1, 2} (t15's {1, 2, 3, 6} is already named in the
  generator's own comments).
- Writer greps the whole generator for the same inverted
  shape before reporting: every `X % Y != 0` divisibility
  assert is read as "Y ∤ X" and checked against its
  message. Known-good neighbour: `reg["index"] % p != 0`
  ("p divides index", :548-549) is correctly oriented —
  the row-0 line is the odd one out, which is why this is
  a one-line fix and not a predicate audit. Any second
  inverted instance found stops the slot and is reported,
  not silently co-fixed.
- Writer reports the diff and the new script sha256.
  The refuse log `drafts/gen_phi_t10_20261220.log` is
  evidence — never overwritten, truncated, or deleted;
  slot 2 writes a fresh log name.
- Ceiling: the fix restores reachability of the emit
  path. It weakens no check (the corrected predicate is
  the one the message, the exec sheet, and the symbol
  recomputation `pow(c.denominator, -1, p)` at :260 all
  already assume), and it evidences nothing about the
  emitted Lean.

## 2. φ emit (main slot, light — not CAS, not Lean)

Gated on slot 1 landing with reported sha256.

- Main runs the generator once, foreground, fresh
  `test ! -e`-guarded log (suggested
  `drafts/gen_phi_t10_emit_20261220.log`; main names it in
  the launch, the name here is not a pin). Success shape:
  exit 0, `drafts/h2_phi_t10_bridge.lean` created by the
  tmp-file + `os.replace` path, emitted sha256 + line
  count + theorem count in the log. Any REFUSE is a
  result, not a retry prompt: record the named reason,
  stop the φ chain, and diagnose from the log — do not
  edit-and-rerun in the same slot.
- This slot is light python; it does not need the mem
  decision (slot 5) and must not be held hostage to it.
  It does compete for main's serial attention only.
- Ceiling: an emitted file is **uncompiled text**. Zero
  submittable bytes until slot 4 passes; no rows_ok,
  ker_trivial, δ, or GRH claim is quotable from emit
  alone, and the emitted header's own ceiling paragraph
  travels with any quote of its contents.

## 3. φ `--check` (main slot, immediately after emit)

- Main runs the generator's `--check` mode: regenerates
  and byte-compares against the emitted file, never
  writes. PASS = byte-identical regeneration from the
  pinned inputs under the slot-1 script bytes; the check
  log names script sha256, input pins, and emitted-file
  sha256 so the triple is citable without a drafts/ hunt.
- A `--check` mismatch after a clean emit means
  nondeterminism or pin drift: stop, do not re-emit to
  make it match, and treat the emitted file as unpinned
  until diagnosed. Slot 4 does not launch on a failed or
  skipped `--check`.
- Ceiling: `--check` evidences reproducibility of the
  bytes, nothing about their truth. It is the gate that
  makes slot 4's Lean result attributable to pinned
  inputs.

## 4. φ Lean check (serialized, main-only, gated)

Gated on slots 2–3 PASS. This is the first test of the
monicPoly fix, the combo-form ker_trivial, and every
guessed Lean spelling in the template (structural
recursion, equation-lemma unfolding, `decide +kernel`
timing on the deg-17 row).

- Main-only, one Lean at a time, swarm/heavy CAS
  quiesced, `PATH=$HOME/.elan/bin:$PATH` pinned and
  resolved path echoed in the log header (bare `lean` is
  not on PATH here; EXIT:0 with only a version banner is
  a header FAIL, not a measure PASS). Fresh
  `test ! -e`-guarded check log + axioms log, named in
  the launch. Launch-minute `avail=` logged; if avail is
  in the low band and a deflation window is plausibly
  near, deferring is a correct outcome, not a stall —
  but this slot does **not** wait for Jason's mem
  decision: its gate is the ordinary serialized-Lean
  discipline, not the 2.5 GiB GS gate.
- PASS shape: EXIT:0, rows_ok + ker_trivial +
  ker_trivial_rows all checked, axioms ⊆ {none, propext}
  with counts, wall time recorded. Only then may φ t10 be
  quoted as a landed finite layer — still finite-layer
  only: no δ = 0, no GRH removal, no t10 closure, σ
  untouched, and the header ceiling quoted whole.
- FAIL shapes are all informative and none is retried
  blind: fuel exhaustion / `[]` sentinel on the deg-17
  row (monicPoly fix insufficient — back to design, not
  to a bigger fuel constant without a priced reason);
  shape/spelling errors (template fix under a new writer
  scope, then slots 2–4 re-run as a chain, fresh log
  names); timeout/OOM-shaped death (record avail/balloon
  at launch from the header, re-price before any rerun —
  this is also the first φ datapoint for the mem
  discussion, reported as such).

## 5. Jason mem decision (blocks slots 6–7 only)

Per `drafts/mem_gate_decision_brief.md`: reply "A", "B",
"C", "D", or "B+D" (recommendation B+D). This sheet does
not amend any gate.

- **A** (keep 2.5 GiB): slots 6–7 stay frozen knowingly;
  queue proceeds to slots 8–11 in their own gates;
  avail still logged per slot so a surprise deflation
  window is caught.
- **B** (≥1024 MiB + SwapFree ≥512 MiB): recorded as a
  gate amendment (who/when) in the fold-in; slots 6–7
  launch at the first qualifying launch minute, with
  peak-RSS recording via a real RSS wrapper with stated
  semantics (`/usr/bin/time` does not exist on this VM —
  never paste it).
- **C** (≥450 MiB + SwapFree ≥512 MiB): only as Jason's
  explicit speed-over-decidability call, recorded as
  such; a second undecided death is reported as such.
- **D** (platform RAM/balloon): parallel ask; alone it
  prices as A until the platform answers.
- While the decision is pending, slots 1–4 and the
  writer/design parts of slots 8–11 proceed — the mem
  decision gates heavy CAS launches, not the whole queue.
  What must not happen: a silent reinterpretation of the
  2.5 GiB gate by whoever holds a slot.

## 6. Control retry3 (C7, must return shave=0)

Gated on slot 5 landing in a form that lets it launch
(B/C window, or an A/D deflation window that actually
passes 2560 MiB), per `drafts/control_retry3_launch_card.md`
— that card is the launch authority; this sheet only
places it in the order.

- Heartbeat-edited script `drafts/c13_slot_gs.gp` sha256
  `4fd8181d…` re-verified at launch; any other sha stops
  the slot (new bytes re-owe the control and a re-dated
  card). Log `drafts/pari_20261220_c7_gs_control_retry3.log`,
  `test ! -e` guarded; retry2 log and the dead C13 log
  are never overwritten. cap600, main-held foreground,
  signal trap, parisize 2,000,000,000 untouched, gate
  variant in force enforced by the wrapper at the launch
  minute before the log is created (a refusal does not
  burn the retry3 name).
- PASS = `RESULT … shave=0 reason=u0-not-in-span`,
  EXIT:0. Then, and only then, re-pin `CONTROL_LOG` /
  `CONTROL_LOG_SHA` in the script from retry3 — noting
  that the re-pin itself changes the script sha, so the
  C13 launch (slot 7) pins the post-re-pin bytes and the
  control evidence is cited by log sha, not by script
  identity. FAIL (shave≠0, stage FAIL, missing RESULT,
  timeout) aborts the GS experiment under every mem
  option: slot 7 does not launch, and the failure is
  reported as a pipeline result, not retried into a pass.
- Ceiling: retry3 PASS validates the edited pipeline
  only. It is not δ_class evidence at any field and does
  not price C13 G1a (C7 deg 13/e=13 ≠ C13 deg 25/e=25,
  `nfhilbert` at e=25 remains the banned-regime call the
  heartbeat exists to make self-describing).

## 7. C13 GS rerun (first δ_class attempt)

Gated on slot 6 PASS + re-pin, and on the gate variant in
force passing **again at its own launch minute** (a
retry3 window does not carry over). Per
`drafts/next_slots_after_gsdeath.md` slot 3 and the
diagnosis protocol: cap600, main-held foreground, signal
trap, heartbeat prints on, peak-RSS recording if slot 5
landed as B/C, fresh `test ! -e`-guarded log name (never
the dead log's name).

- Every outcome is recorded as what it is: a RESULT with
  a shave value (quoted only as "δ_class ≤ 8 conditional
  on unproved 2-tower finiteness", honest slack 8,
  δ_unit^hi = 0, rank-bound only, B1/B2a provisional —
  never as unconditional, never as σ progress); a decided
  negative (u0-not-in-span / sign / all-symbols-plus —
  Route A dead at C13, δ_class then rests on Jason-gated
  certify, and the queue re-prices before slot 8); a
  timeout naming the heartbeat call that ate the cap
  (chunk fallback is a fresh pre-registered decision, no
  silent cap growth); or a second death (with heartbeat +
  trap + RSS it must be decidable parent-end vs OOM —
  if it is not, that is reported as a protocol failure,
  not absorbed).
- Ceiling: even full success moves no GRH label by
  itself and closes no curve; it is the first δ_class
  bound attempt, conditional as above.

## 8. C19 Slot V (own valuation artefact, before any GS mirror)

Next heavy CAS slot after slot 7 resolves (or after slot
5 lands as A/D and slots 6–7 are frozen — C19 Slot V has
its own pre-registered cap and gate in
`drafts/c19_slot_v_design.md` §2 and does not inherit the
GS gate by analogy; main confirms the gate in force for
it at launch and logs avail/balloon/swapFree either way).

- Script `drafts/c19_sgen_valuations.gp` is written, not
  run. Expected shape: rankV=33, kerVdim=19, permBlock=1,
  unitValsZero=1, decPinned=1, EXIT:0, log
  `drafts/pari_20261220_c19_sgen_valuations.log`
  (`test ! -e` guarded). Numbers are C19's own (honest
  slack B = 9 = 16 − kerDimUpper 7, isoUsed = 1 — quote
  7, never bare kerDim 6; δ_unit^hi = 0 landed); none
  transplanted from C13.
- A clean expected-shape RESULT pins dec order and
  discharges (or reroutes) the S-unit identification,
  which is the precondition for a C19 GS mirror — it
  tests no shave, proves no δ_class bound, moves no GRH
  label, and does not predict the GS outcome. Any
  off-shape RESULT stops the mirror queue for C19 until
  diagnosed; the GS mirror itself is a later sheet, not
  authorised here. C19 cond2 stays GRH + iso-labelled
  regardless.

## 9. t8 B1/B2 disposition (main decision, then promotion queue)

No CAS/Lean launch in this slot; it is main's recorded
pick per `drafts/t8_b_disposition_memo.md`, placed here
because it is cheap, unblocks the t8 promotion owed-set,
and must not drift behind heavier slots.

- Main records the B1 disposition at t8 (strength named:
  B1-strong via full `bnfcertify = 1`, the only basis on
  record; B1-weak never quoted where strong is consumed)
  and the B2 disposition (named with an OBLIGATIONS row,
  or not-applicable with reason; B2 is **not** silently
  equated with B2a — if main intends that identity, the
  identification itself is recorded). Silence is not a
  disposition; no swarm agent picks.
- Ceiling: "both halves landed, promotion owed" is
  unchanged by the pick. Items 1, 3, 4, 5, 6 of the
  step-3 owed set (L1, S1a, S1b, S1c, shape pins) remain
  owed regardless; promotions / true-Ann assemblies stay
  0 until they land. The pick authorises no transcription
  or label change beyond the recorded disposition itself.

## 10. W1 Lean assembly (serialized, own gate)

Per `drafts/assembly_w1_exec.md` as amended swarm59
(Check B.5 `branchB_t_mem` in-body fix, `repunit_three`
excluded from the copy closure, BigOperators import
candidate). Glue integration into
`h2_spectral_bridge_full.lean`, BridgeInputs fields
10 → 8, ht6 arg deleted.

- Gates, all at launch minute: pins re-verified (target
  and glue sha256 exactly as exec §0; drift = STOP and
  re-grep anchors, never absorb silently), B.5 fix
  applied before Check B, `reqFree=300Mi` avail gate
  (separate from the GS gate; slot 5's outcome changes
  W1's realistic window, not its threshold), serialized
  main-only Lean with the slot-4 header discipline
  (resolved lean path echoed; banner-only EXIT:0 is a
  header FAIL). One variable per serialized check, per
  the exec sheet.
- Ceiling: W1 closes no curve, no branch, and not H2. It
  is assembly wiring; its PASS is quoted as fields 10 → 8
  with ht6 deleted and check/axioms logs named, nothing
  more. If slots 4 and 10 both want the serialized Lean
  slot in the same window, φ (slot 4) goes first — it is
  earlier in this order and its result reprices more.

## 11. t15 (Slot V diagnostic; cond2 fork stays Jason's)

Last in this order, two distinct items that must not be
conflated:

- **t15 Slot V** per `drafts/t15_slot_v_design.md`:
  valuation-parity diagnostic, expected rankV=23,
  kerVdim=15, permBlock=1, unitValsZero=1 (δ_unit^hi = 0
  landed, honest slack B = 7, kerDim = kerDimUpper = 5,
  isoUsed = depUsed = 0). The expected shape is a
  **kill** for the (0,2) shave route, not a step toward
  closure — a clean RESULT is quoted as the kill it is,
  with ker V basis printed verbatim if off-shape. Heavy
  CAS discipline as slot 8: own cap/gate from the design
  sheet, main-held, `test ! -e` log guard, missing RESULT
  = failure. It runs after C19 because C19's shave-1
  mirror precondition is worth more than t15's expected
  negative.
- **t15 cond2 halving fork** is **not** queued by this
  sheet: diag N=3460 EXIT:4 (rep32 depth1 hidden4024 >
  budget3392) stands, and worst-reps diag vs full
  N≥5190 at a raised cap remains a Jason cap decision.
  No auto-rerun, no silent cap extension, under any slot
  above. If Jason prices the fork while this queue runs,
  it inserts as a new sheet, not as an edit to this one.

## 12. What this sheet does not do

- Authorises no run, edit, transcription, label change,
  cap change, or gate amendment by itself; every slot
  launches under its own card/sheet and main's sequencing.
- Moves no estimate: ~85% / ~57% (judgement) until a
  RESULT above lands and a rejudge scores it.
- Nothing committed/pushed/submitted without Jason
  approval, at every slot, including the one-line φ fix.

## Friction footer

- Trouble: the φ refuse message named the right condition
  ("p divides a coefficient denominator") while the code
  tested its converse, so the log line read as a data
  problem at p=5 and only reading the predicate showed
  row 0 refuses for every p (`p % 1 == 0`). A refuse log
  that quotes the condition but not the predicate values
  (p, denominator set) costs a code read to classify.
- Rule: every refuse-to-emit message carries the measured
  values it refused on (here: `p=5 denominators=[1, 2]`),
  and every divisibility assert is written in the order
  it is spoken — "p divides den" is `den % p == 0` in
  code, never `p % den`. Writer slot 1 greps for the
  inverted shape repo-wide in the generator before
  reporting, so the class is closed, not the instance.
- Expected effect: the next false-refuse is classifiable
  from its log line alone, and the emit path's
  reachability is checked by reading predicates against
  messages at audit time rather than by burning an emit
  slot. Guessed: nothing load-bearing — the inverted
  predicate, denominator set, and refuse log are read
  directly; slot outcomes (emit/check/Lean, GS, Slot Vs)
  are all stated as shapes to measure, not predictions.
