# Next slots after C13 GS timeout — serial order

Date: 2026-12-20 (H2 swarm63 10/10). Scope: this file only.
No Lean, no git, no CAS run by this agent; nothing
committed/pushed/submitted. Planning sheet only — it
authorises no run by itself; main owns sequencing, Lean
checks are serialized main-only (one at a time), one heavy
CAS at a time. If a newer RESULT/EXIT line contradicts a
row here, that line wins and this sheet is superseded in
place, not stacked.

Order, whole sheet in one line:

> GS redesign (kill `nfhilbert` at e=25) → control →
> C13 → φ split Lean → C19 → t8 → W1 → t15.

## 0. Predecessor state, with ceilings

- **Control retry3 PASSED.** `drafts/pari_20261220_c7_gs_control_retry3.log`:
  script sha256 `4fd8181d…`, cap600, launch avail=6275Mi
  balloon=256Mi (balloon deflated; the 2.5 GiB gate passed
  at the launch minute), 24 G1a calib calls all lhs=rhs
  (16–397 ms each), G1b `alpha0=-3 three_property_ok=1`,
  G2 rankA=7 rankAug=8 solvable=0,
  `RESULT c7_gs_shaving_control shave=0 reason=u0-not-in-span`,
  EXIT:0. Ceiling: validates the heartbeat-edited pipeline
  at C7 (deg 13, e=13) only; it never priced C13, and the
  C13 timeout below proves it could not.
- **C13 GS retry1 TIMED OUT inside the first G1a call.**
  `drafts/pari_20261220_c13_gs_shaving_retry1.log`: script
  sha256 `dd825554…` (post-re-pin bytes), cap600,
  avail=6146Mi balloon=384Mi memGate=pass, Gminus1
  iP2=1 decPinned=1 rankV=32, G0 clgpOrder=1 fu=12 at
  total_ms=1577 — then **zero `calib` lines** and EXIT:124.
  G1a prints only *after* each `nfhilbert(nf, gens[j],
  gens[k], P2)` returns (`drafts/c13_slot_gs.gp:498-510`),
  so the first call, (j,k)=(0,0), ate ~598 s without
  returning. This is the pre-registered outcome in
  `drafts/c13_gs_death_diagnosis.md` §4: a timeout naming
  the heartbeat call that ate the cap, in the
  agents.md-banned regime (`nfhilbert` at P2 banned at
  e>=13; C13 e=25; norm-image Gram mandatory). It is
  **decided**, unlike the earlier silent death: not OOM
  (6.1 GiB avail, wrapper wrote EXIT:124), not a cap
  misprice to fix by extension — one calibration call
  exceeds the whole 600 s budget, and 42 were queued.
  Chunking is therefore **not** the fallback (diagnosis
  step 7 reserves chunking for a priced per-call cost;
  here per-call cost > cap). Redesign is mandatory.
  δ_class remains **unbounded everywhere**; no shave
  value, no decided negative, no GRH label moves. Any
  eventual GS bound is quoted only with "conditional on
  unproved 2-tower finiteness" in the same sentence.
- **φ t10 Lean check OOM-killed.** `drafts/check_20261220_phi_t10_bridge.log`:
  sha256 `9d857cb2…` (the emitted, `--check`-identical
  bytes), cap600, reqFree=300Mi memGate=PASS at
  avail_kb=349824, wall_s=73.04, peak_rss_kb=6014260,
  EXIT:-9. The 300 MiB avail gate passed and the check
  still peaked at ~5.7 GiB RSS and was killed — the gate
  measures launch headroom, not the check's appetite.
  φ remains emitted ≠ checked ≠ submittable, zero
  submittable bytes; the kill decides nothing about the
  monicPoly fix, combo-form ker_trivial, or `decide
  +kernel` correctness — only that the monolithic file
  does not fit this machine as one check.
- Estimate not moved by this sheet (~85% unconditional /
  ~57% LTS-submittable judgement per
  `drafts/estimate_rejudge27_20261220.md` ~84/~57 scored;
  a rejudge scores the timeout + OOM, this sheet does not).

Serial discipline throughout: exact tool paths
(`~/miniforge3/envs/sage/bin/gp`, `~/.elan/bin/lean`,
sage-env python with its PATH prepend), gp stdin always
`</dev/null`, `test ! -e` log guards (name collision =
stop and report, never `>`-overwrite), missing RESULT =
failure even on EXIT:0, no cap grows without a fresh
pre-registered decision (in particular **no cap600→larger
rerun of the current C13 script** — slot 1 replaces the
script, it does not re-budget it), main-held foreground
for every CAS/Lean slot (never `setsid`/`nohup`/`&`),
launch-minute `avail=`/`balloon=`/`swapFree=` in every
heavy START header, peak-RSS recording on every heavy
slot, nothing committed/pushed/submitted without Jason
approval.

## 1. GS redesign (writer/design scope, before any rerun)

Separate writer scope; writing ≠ running. Goal: a GS
script with **no `nfhilbert` call at e>=13 anywhere** —
not just G1a. The current script calls it in three
places: G1a gram calibration (42 calls at C13), G1b
α0=-3 three-property check (14 calls), G3 Hilbert closure
(14 calls). A redesign that fixes G1a and leaves G1b/G3
re-enters the same banned regime two stages later; the
writer greps the whole script and reports zero remaining
`nfhilbert` sites in the C13 path (control path may keep
them only if the control is meant to exercise identical
code — preferred: one code path, both modes, so control
evidence transfers).

- **G1a replacement:** norm-image Gram per the agents.md
  e>=13 rule, or α0-only calibration: calibrate the
  transcribed gram against the pairing data already
  pinned by Slot V / export (coordAll, V, dec order)
  using F2 linear algebra and valuation data, with the
  same assert strength named explicitly — what identity
  replaces `lhs == rhs` per (j,k), and what a mismatch
  would mean. If the replacement calibration is weaker
  than Hilbert-gram equality, the weakening is stated in
  the script header and in the RESULT trail, not absorbed
  silently; main adjudicates whether the weaker
  calibration still supports the shave quote before
  slot 3 launches.
- **G1b/G3 replacement:** the −3 Hilbert symbols must be
  obtained without `nfhilbert` at P2 — e.g. via norm-image
  / local-symbol-from-valuation arguments already in the
  design corpus, or proved from the α0-unit / c_e data
  the assembly actually consumes. Writer names the exact
  substitute identity per call site; "compute it another
  way in PARI" without a named function and a priced
  per-call cost at e=25 is not a design.
- **Per-call pricing at target e/deg before launch:**
  every remaining expensive call in the redesigned C13
  path gets a single-call probe price or a cited measured
  price at deg 25 / e=25 in the design note. Extrapolation
  from C7 prices is banned as pricing evidence — that
  extrapolation is exactly what retry1 falsified
  (C7 calib ≤397 ms vs C13 first call >598 s, a >1500×
  miss). Budget = call counts × measured per-call price,
  cap named up front, RESULT/EXIT line and log paths
  named up front.
- **Heartbeat discipline:** print a `start` line *before*
  every expensive call (G1b/G3 already do; G1a did not —
  see friction footer), flush, and print ms after. A
  timeout must name the call in flight from the log alone.
- Provenance pins unchanged in kind: export/slotv/control
  sha256 pins re-verified at launch; the redesign changes
  script bytes, so slot 2 (control) is re-owed on the new
  bytes and CONTROL_LOG_SHA re-pins after it, exactly as
  retry3 → retry1 did. Old logs (control retry3, C13
  retry1 timeout) are evidence — never overwritten.
- Ceiling: a redesigned script is unrun text. It evidences
  nothing about δ_class; the timeout it answers is a
  pipeline result, not a math result, and no shave/negative
  is quotable until slots 2–3 land.

## 2. Control on redesigned bytes (C7, must return shave=0)

Gated on slot 1 landing with reported script sha256 and
named substitute identities.

- Same launch discipline as retry3: cap named in the
  launch card (cap600 unless slot 1's pricing says
  otherwise, with reason), main-held foreground, signal
  trap, parisize untouched unless slot 1 reprices it with
  reason, mem gate in force enforced by the wrapper at
  the launch minute before the log is created (a refusal
  does not burn the log name), fresh `test ! -e`-guarded
  log (suggested `drafts/pari_20261220_c7_gs_control_retry4.log`;
  main names it, the name here is not a pin).
- PASS = `RESULT … shave=0 reason=u0-not-in-span`, EXIT:0,
  with the redesigned calibration asserts all green. Then
  re-pin CONTROL_LOG / CONTROL_LOG_SHA from this log;
  slot 3 pins the post-re-pin bytes and cites control
  evidence by log sha. FAIL (shave≠0, stage FAIL, missing
  RESULT, timeout) aborts the GS experiment: slot 3 does
  not launch, failure reported as a pipeline result, not
  retried into a pass.
- Ceiling: PASS validates the redesigned pipeline at C7
  only. It is not δ_class evidence at any field and —
  retry1 having falsified C7→C13 cost extrapolation —
  it does not price C13; slot 1's e=25 probe prices do
  that, or slot 3 does not launch.

## 3. C13 GS rerun on redesigned bytes (first δ_class attempt)

Gated on slot 2 PASS + re-pin, slot 1's per-call e=25
pricing fitting the named cap with headroom stated, and
the mem gate in force passing again at its own launch
minute (retry1's 6146Mi window does not carry over;
balloon state is logged either way).

- cap as pre-registered in slot 1 (not inherited cap600
  by habit, and never a silent extension of it), main-held
  foreground, signal trap, heartbeat start/ms lines on,
  peak-RSS recording, fresh `test ! -e`-guarded log name
  (never the retry1 timeout log's name).
- Every outcome recorded as what it is: a RESULT with a
  shave value (quoted only as "δ_class ≤ 8 conditional on
  unproved 2-tower finiteness", honest slack 8,
  δ_unit^hi = 0, rank-bound only, B1/B2a provisional —
  never unconditional, never σ progress); a decided
  negative (u0-not-in-span / sign / all-symbols-plus —
  Route A dead at C13, δ_class then rests on Jason-gated
  certify, queue re-prices before slot 5); a timeout
  naming the in-flight call from its `start` line (that
  call's slot-1 price was wrong — back to design, no cap
  growth, no chunking of an unpriced call); or a death
  (with heartbeat + trap + RSS it must be decidable
  parent-end vs OOM — if not, protocol failure, reported
  as such).
- Ceiling: even full success moves no GRH label by itself
  and closes no curve; first δ_class bound attempt,
  conditional as above.

## 4. φ split Lean (serialized, main-only, per-row)

Gated on nothing in slots 1–3 except main's serial
attention and the one-heavy-job rule: if a GS slot and a
φ check both want the machine, GS goes first (earlier in
this order, reprices more); φ split writer work (below)
proceeds in swarm time regardless.

- **Split via the generator, never hand-edit**
  (`drafts/phi_bridge_static_audit.md` §4.1): per-row
  `rows_ok`, the p=7 deg-17 row (mask 637, symbol exponent
  ≈1.16×10^14) isolated in its own file/check; the nine
  tiny rows (p^deg ≤ 1331) may stay together. Writer scope
  is `drafts/gen_phi_bridge.py` selector/emission shape
  only — no pin, registry, row-order, or assert change
  rides along; emitted split files carry the same header
  ceiling, and `--check` byte-identity is re-run per
  emitted file before any Lean launch. The monolithic
  `drafts/h2_phi_t10_bridge.lean` (sha256 `9d857cb2…`) and
  its OOM log stay as evidence, untouched.
- **Check order within the split:** tiny-rows file first
  (cheap, tests elaboration/spellings/monicPoly shape),
  deg-17 file second, ker_trivial/ker_trivial_rows/
  shape_ok last (they consume rows_ok's statement shape;
  if the split changes that shape, the combo-form
  statements are re-audited before launch, not assumed).
  Each check: serialized main-only, swarm/heavy CAS
  quiesced, `PATH=$HOME/.elan/bin:$PATH` pinned with
  resolved path echoed in the log header (banner-only
  EXIT:0 is a header FAIL), fresh `test ! -e`-guarded
  check + axioms logs, launch-minute avail/balloon logged,
  peak-RSS recorded. The 300 MiB reqFree gate is necessary
  but now known insufficient as a predictor (passed at
  349824 KiB, peaked 6014260 KiB, EXIT:-9): main states
  the avail/balloon window it is actually launching into
  and why the split piece is expected to fit it; a piece
  with no fit argument does not launch.
- PASS shape per piece: EXIT:0, named theorems checked,
  axioms ⊆ {none, propext} with counts, wall + peak RSS
  recorded. φ t10 is quotable as a landed finite layer
  only when **all** pieces pass — a passed tiny-rows file
  with the deg-17 row unchecked is quoted as exactly
  that, never as "φ checked". Still finite-layer only:
  no δ = 0, no GRH removal, no t10 closure, σ untouched,
  header ceiling quoted whole.
- FAIL shapes: a split piece still OOMs (record piece,
  avail/balloon, peak RSS; next split is finer or the
  decide shape is redesigned — no rerun of the same piece
  hoping for a bigger balloon window without a stated
  window argument); fuel/`[]` sentinel on deg-17
  (monicPoly fix insufficient — back to design, not a
  bigger fuel constant without a priced reason);
  shape/spelling errors (template fix under new writer
  scope, emit/`--check`/Lean re-run as a chain, fresh log
  names).

## 5. C19 Slot V (own valuation artefact, before any GS mirror)

Next heavy CAS slot after slot 3 resolves (or after
slot 1 stalls in design and main re-sequences — C19 Slot
V has its own pre-registered cap and gate in
`drafts/c19_slot_v_design.md` §2 and does not inherit the
GS gate or the GS redesign by analogy; if the redesigned
GS path is later mirrored to C19, it mirrors the
redesigned bytes, never the nfhilbert script).

- Script `drafts/c19_sgen_valuations.gp` is written, not
  run. Expected shape: rankV=33, kerVdim=19, permBlock=1,
  unitValsZero=1, decPinned=1, EXIT:0, log
  `drafts/pari_20261220_c19_sgen_valuations.log`
  (`test ! -e` guarded), launch avail/balloon/swapFree +
  peak RSS logged. Numbers are C19's own (honest slack
  B = 9 = 16 − kerDimUpper 7, isoUsed = 1 — quote 7,
  never bare kerDim 6; δ_unit^hi = 0 landed); none
  transplanted from C13.
- Ceiling: a clean expected-shape RESULT pins dec order
  and discharges (or reroutes) the S-unit identification,
  the precondition for a C19 GS mirror — it tests no
  shave, proves no δ_class bound, moves no GRH label,
  does not predict the GS outcome. Off-shape RESULT stops
  the C19 mirror queue until diagnosed; the mirror itself
  is a later sheet, not authorised here. C19 cond2 stays
  GRH + iso-labelled regardless.

## 6. t8 B1/B2 disposition (main decision, then promotion queue)

No CAS/Lean launch in this slot; main's recorded pick
per `drafts/t8_b_disposition_memo.md`, placed here because
it is cheap, unblocks the t8 promotion owed-set, and must
not drift behind heavier slots. Unchanged by the C13
timeout and φ OOM — neither touches t8.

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

## 7. W1 Lean assembly (serialized, own gate)

Per `drafts/assembly_w1_exec.md` as amended swarm59
(Check B.5 `branchB_t_mem` in-body fix, `repunit_three`
excluded from the copy closure, BigOperators import
candidate). Glue integration into
`h2_spectral_bridge_full.lean`, BridgeInputs fields
10 → 8, ht6 arg deleted.

- Gates, all at launch minute: pins re-verified (target
  and glue sha256 exactly as exec §0; drift = STOP and
  re-grep anchors, never absorb silently), B.5 fix applied
  before Check B, serialized main-only Lean with the
  slot-4 header discipline (resolved lean path echoed;
  banner-only EXIT:0 is a header FAIL), launch
  avail/balloon + peak RSS logged. The φ OOM is a datapoint
  for W1's window argument too: `reqFree=300Mi` passing is
  not by itself a fit argument; main states the window.
  One variable per serialized check, per the exec sheet.
  If slots 4 and 7 both want the serialized Lean slot in
  the same window, φ split (slot 4) goes first.
- Ceiling: W1 closes no curve, no branch, and not H2.
  Assembly wiring; PASS quoted as fields 10 → 8 with ht6
  deleted and check/axioms logs named, nothing more.

## 8. t15 (Slot V diagnostic; cond2 fork stays Jason's)

Last in this order, two distinct items that must not be
conflated:

- **t15 Slot V** per `drafts/t15_slot_v_design.md`:
  valuation-parity diagnostic, expected rankV=23,
  kerVdim=15, permBlock=1, unitValsZero=1 (δ_unit^hi = 0
  landed, honest slack B = 7, kerDim = kerDimUpper = 5,
  isoUsed = depUsed = 0). The expected shape is a **kill**
  for the (0,2) shave route, not a step toward closure —
  a clean RESULT is quoted as the kill it is, with ker V
  basis printed verbatim if off-shape. Heavy CAS
  discipline as slot 5: own cap/gate from the design
  sheet, main-held, `test ! -e` log guard, launch
  avail/balloon + peak RSS, missing RESULT = failure. It
  runs after C19 because C19's shave-1 mirror precondition
  is worth more than t15's expected negative. Note: if
  slot 1's redesign changes what a "shave route" costs at
  t15's e, the kill quote still stands on Slot V's own
  numbers; any t15 GS mirror is a later sheet on
  redesigned bytes only.
- **t15 cond2 halving fork** is **not** queued by this
  sheet: diag N=3460 EXIT:4 (rep32 depth1 hidden4024 >
  budget3392) stands, and worst-reps diag vs full N≥5190
  at a raised cap remains a Jason cap decision. No
  auto-rerun, no silent cap extension, under any slot
  above. If Jason prices the fork while this queue runs,
  it inserts as a new sheet, not as an edit to this one.

## 9. What this sheet does not do

- Authorises no run, edit, transcription, label change,
  cap change, or gate amendment by itself; every slot
  launches under its own card/sheet and main's sequencing.
  In particular it does not authorise a larger-cap rerun
  of the current `nfhilbert` C13 script, a monolithic φ
  recheck, or any `nfhilbert`-at-e>=13 call.
- Moves no estimate; a rejudge scores the C13 timeout,
  control PASS, and φ OOM.
- Nothing committed/pushed/submitted without Jason
  approval, at every slot.

## Friction footer

- Trouble: G1a's heartbeat prints only *after* each
  `nfhilbert` returns, so retry1's log shows zero calib
  lines and the "(j,k)=(0,0) ate ~598 s" attribution is
  an inference from loop order (`c13_slot_gs.gp:498-510`),
  not a logged fact — while G1b/G3 in the same script
  already print `start` lines before their calls. The
  one stage that most needed a start line was the one
  without it. Separately, φ's Lean gate passed
  (avail 349824 KiB ≥ 300 MiB) and the check still peaked
  at 6014260 KiB RSS and died EXIT:-9: the gate certified
  launch headroom and said nothing about fit.
- Rule: every expensive call in a CAS/Lean slot prints a
  flushed `start` line naming the call before it runs and
  ms/RSS after (slot 1 enforces this in the redesign;
  audit greps for print-after-only heartbeats). And every
  heavy launch states a fit argument — expected peak vs
  launch avail/balloon window — alongside the gate value;
  "gate PASS" alone no longer launches a check whose peak
  is unmeasured. Per-call prices used in budgets must be
  measured at target deg/e; control-field prices are
  pipeline evidence, never pricing evidence.
- Expected effect: the next timeout names its call from
  the log alone with no loop-order inference, C7→C13-style
  cost extrapolation is unquotable at design time, and
  OOM kills become predicted-or-explained rather than
  gate-passing surprises. Guessed: nothing load-bearing —
  control RESULT, C13 timeout shape, φ EXIT:-9/peak RSS,
  and script line ranges are read directly; slot outcomes
  (redesign substitutes, split-piece fit, Slot Vs) are
  stated as shapes to measure, not predictions.
