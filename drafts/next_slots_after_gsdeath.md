# Next slots after C13 GS death — serial order

Date: 2026-12-20 (H2 swarm58 10/10). Scope: this file only.
No Lean, no git, no CAS run by this agent; nothing
committed/pushed/submitted. Planning sheet only — it
authorises no run by itself; main owns sequencing, Lean
checks are serialized main-only (one at a time), one heavy
CAS at a time. If a newer RESULT line contradicts a row
here, the RESULT line wins and this sheet is superseded in
place, not stacked.

## 0. Predecessor state, with ceilings

- **C13 Slot GS died undecided.** Log
  `drafts/pari_20261220_c13_gs_shaving.log` stops after
  `stage G0_provenance` (G0 clgpOrder=1 fu=12): no RESULT,
  no `stage FAIL`, no error, no EXIT, no live process at
  diagnosis, dead before cap600 expiry. Diagnosis:
  `drafts/c13_gs_death_diagnosis.md` — cause formally
  `unknown`, parent-end/process-group kill most likely,
  OOM second; almost certainly inside G1a's silent loop of
  42 `nfhilbert(nf,·,·,P2)` calls at e=25/deg 25, a regime
  agents.md bans at e>=13 (prior C13 Gram 3600s EXIT:124)
  priced only by the deg-13/e=13 control (24 calls,
  1714 ms). Ceilings: Route A is **undecided, not dead and
  not alive**; the `shave=0` in the dead log's wrapper
  START line is the control's value, never a C13 result;
  δ_class remains unbounded unconditionally at C13, GRH
  labels unmoved, σ untouched. The dead log is evidence —
  never overwritten, truncated, or "completed" by hand.
- **Control retry2 stands, for the old script bytes:**
  `RESULT c7_gs_shaving_control shave=0
  reason=u0-not-in-span`, EXIT:0
  (`drafts/pari_20261220_c7_gs_control_retry2.log`). It
  does **not** gate a rerun under edited script bytes —
  slot 2 re-earns it.
- **Unchanged background ceilings:** C13 Slot V landed as
  expected (rankV=32 kerVdim=13 permBlock=1
  unitValsZero=1 decPinned=1, EXIT:0) — diagnostic only.
  Any eventual GS δ_class ≤ 8 at C13 is **conditional on
  unproved 2-tower finiteness** (hypothesis in the same
  sentence as any quote), δ_unit^hi = 0, honest slack 8,
  rank-bound only, B1/B2a provisional; finiteness
  literature and Route B c ≥ 2 are kills, so C13 δ_class
  rests on Route A Slot GS (conditional) or Jason-gated
  certify. Bridge 68 theorems EXIT:0, promotions 0,
  finite layer unwired. Estimate ~85% unconditional /
  ~57% LTS-submittable (judgement). H2 OPEN.

Serial discipline throughout: exact tool paths
(`~/miniforge3/envs/sage/bin/gp`, `~/.elan/bin/lean`),
gp stdin always `</dev/null`, `test ! -e` log guards
(name collision = stop and report, never `>`-overwrite),
missing RESULT = failure even on EXIT:0, no cap grows
without a fresh pre-registered decision, main-held
foreground for every CAS slot (never `setsid`/`nohup`/`&`),
nothing committed/pushed/submitted without Jason approval.

## 1. Heartbeat edit (writer scope, before any rerun)

Per `c13_gs_death_diagnosis.md` §4 step 2. Separate writer
scope; writing ≠ running; no other file touched by the
writer.

- Minimal, semantics-preserving edit to
  `drafts/c13_slot_gs.gp`: print+flush one line per G1a
  calibration call (`calib j=<j> k=<k> lhs=<0/1> rhs=<0/1>
  ms=<n>`) and per G1b −3 call. Every assert and every
  RESULT shape byte-identical; no math, constant, pin, or
  stage-order change rides along.
- Writer reports the diff and the new script sha256;
  main re-greps the edited script for `bnfcertify` = 0
  hits and confirms no other hunk crept in. Script sha
  change ⇒ all downstream START headers re-pin it, and
  control + C13 evidence must come from the same edited
  bytes (slots 2–3).
- Fallback if main refuses any script edit: external
  heartbeat only (slot 3 polling). Accepted but weaker —
  a G1a timeout then cannot name the call that ate the
  cap. The edit is strongly preferred; an identical
  silent rerun is not queued either way.
- Ceiling: observability only. The edit decides nothing,
  prices nothing by itself, and does not make
  `nfhilbert`-at-P2 at e=25 cheap, safe, or unbanned —
  it only makes the next death/timeout self-describing.

## 2. Control retry3 (C7, must return shave=0)

Gated on slot 1 landing (edited script re-pinned). Main
runs, cap600, main-held, `test ! -e` guard, log
`drafts/pari_20261220_c7_gs_control_retry3.log`. START
carries `pid=`, `avail=<n>Mi`, `memGate=`, resolved gp
path (echoed, not bare `gp`), script sha256, cap600;
wrapper traps TERM/INT/EXIT and writes
`EXIT:<128+sig> SIGNAL=<name> stage=<last stage>` on
signal, plain `EXIT:<n>` otherwise.

- Required outcome: `RESULT c7_gs_shaving_control
  shave=0 …`, EXIT:0, with per-call `calib` heartbeat
  lines present (their absence = slot-1 edit not actually
  in the run bytes = defect stop). Expected cost ~3 s;
  no excuse to skip or shorten.
- shave=1, `stage FAIL`, gp error, timeout, or missing
  RESULT ⇒ experiment aborted; C13 is **not** run;
  convention defect hunt first. No rerun-to-pass without
  a named defect and a fresh retry number.
- On PASS: update `CONTROL_LOG`/`CONTROL_LOG_SHA` pins
  in the script from retry3 (writer scope, re-pin script
  sha again) before slot 3. Retry2 is superseded as the
  gating control, not deleted.
- Ceiling: control success validates the edited pipeline
  only; it is not δ_class evidence at any field and does
  not price C13 G1a (deg 13/e=13 ≠ deg 25/e=25).

## 3. C13 GS retry1 (Route A shave test, mem-gated, cap600)

Gated on slot 2 PASS under the same script bytes, pins
updated. Protocol: `c13_gs_death_diagnosis.md` §4–§5,
which this slot executes, not re-derives.

- **Memory gate (hard):** `MemAvailable ≥ 2.5 GiB`
  (≥2560 MiB ≈ parisize 1907 MiB + working set + margin)
  read from `/proc/meminfo` immediately before launch,
  logged in START as `avail=<n>Mi memGate=pass(>=2560Mi)`.
  Below gate: **defer** — slot stays queued with the gate
  stated, swarm fills with non-CAS work (slot 4 is the
  designated filler); never launch and hope, never shrink
  parisize to fit, never run concurrently with Lean or
  another heavy CAS.
- **Run-fit + holding:** launch only when the remaining
  main run comfortably fits cap600 + fold time;
  foreground held exec to EXIT. Log
  `drafts/pari_20261220_c13_gs_shaving_retry1.log`,
  `test ! -e` guarded; START carries `pid=`, `avail=`,
  `memGate=`, resolved gp path, script sha256, cap600,
  `retryOf=pari_20261220_c13_gs_shaving.log
  cause=unknown(parent-end|OOM)
  change=main-held+memgate+per-call-heartbeat`. Signal
  trap per slot 2. Cap stays **600**, unchanged; certify
  caps untouched; no `bnfcertify`.
- **Heartbeat:** flushed per-call `calib` lines (slot 1)
  plus main polling pid + log mtime at least every 60 s.
  Live pid + mtime stale >2 intervals = hung inside one
  `nfhilbert` call, reported with the last `calib j/k`
  named — that pair is then the priced unit for redesign.
  Flushed `calib` lines are checkpoint evidence only
  under matching script/export/SlotV/control pins; never
  mix across script hashes.
- Decision tree (diagnosis §5, binding):
  - `RESULT shave=1` ⇒ δ_class ≤ 8 **conditional on
    unproved 2-tower finiteness** (full conditional
    sentence, design §7); main folds
    STATUS/plan/README/OBLIGATIONS + delta_class queue
    same turn. σ untouched, GRH label not removed,
    [269] debt stands.
  - `RESULT shave=0` (`u0-not-in-span` | `sign` |
    `all-symbols-plus`) ⇒ Route A decided negative at
    C13; fold same turn; no δ_class claim
    (`dclass_hi=na`); C13 δ then rests on Jason-gated
    certify or a new method. No α₀ shopping, no rerun to
    chase shave=1.
  - `stage FAIL` / gp error + EXIT ⇒ defect branch
    (design §7 table): Route A undecided, not dead;
    writer fixes convention, control re-run, then retry2.
  - EXIT:124 with a last `calib j=… k=…` line ⇒
    nfhilbert-at-P2 cost misjudged (pre-registered): do
    **not** raise cap; one chunk probe (diagnosis §4
    step 7, j=0 row first as per-call price at e=25),
    else norm-image/α0-only calibration redesign. A
    single call >~120 s ends the nfhilbert-calibration
    route.
  - EXIT:124 with no `calib` line ⇒ first call
    `nfhilbert(-1,-1,P2)` alone ate 600 s; calibration
    route dead as designed; redesign mandatory, no
    chunking.
  - SIGNAL line / EXIT:137 / again no EXIT ⇒ second
    silent death: stop relaunching; chunking + checkpoint
    and a mem-gate raise are prerequisites, launch
    discipline audited in agents.md same turn.
- Ceiling: even shave=1 closes no curve, removes no GRH
  label, and supplies no finiteness; it is a conditional
  rank-bound leaf only. A deferred (mem-gate) slot is a
  correct outcome, not a stall, and does not let later
  CAS slots leapfrog it (slot 5 waits; slot 4 fills).

## 4. φ generator prototype (t10)

Checklist: `drafts/phi_gen_prototype_exec.md` (gaps G1–G8
folded in; work top to bottom, a failed box stops the
slot at that stage). Design:
`drafts/phi_transcription_prototype_design.md`.
Non-CAS slot — the designated filler while slot 3 is
mem-gated, and in serial position here regardless.

- Pre-slot decisions recorded before writing: G1
  packaging option, G3 finite-layer-only ruling, G8
  script-pin ruling; pins re-hashed at slot start, drift
  = stop, no silent re-pin.
- Generator `drafts/gen_phi_bridge.py` sole-writer, t10
  registry row hard-coded, refuse-to-emit asserts before
  any byte is written (out-file untouched-ness verified,
  not assumed), independent recomputation (never trusts
  log bits), `--check` byte-identical. Nothing
  hand-copied; CERT_JSON order preserved.
- Serialized main Lean check EXIT:0 + axiom gate,
  mutations M1–M6 quoted per-mutation with binding
  labels, prototype cap 600s pre-registered (timeout =
  shape defect). C19 decide timing unmeasured — own
  scratch gate, no extrapolation from t10; t15
  denominator set {1,2,3,6} needs its own scale before
  any t15 transcription.
- Ceiling: t10 φ finite layer only. δ_unit^hi = 0
  conditional on the labelled inputs; δ_class open at
  t10, honest slack B = 5; σ/cond2 not de-conditioned;
  GRH label unmoved. Never δ = 0 / GRH-removed /
  t10-closed in any name, header, or report. φ is zero
  submittable bytes until acceptance passes whole;
  generalisation to other curves is a new scoped
  decision, not implied by prototype success.

## 5. C19 Slot V (own valuation artefact)

Design: `drafts/c19_slot_v_design.md`. Behind the C13
chain (slots 1–3) in the serial heavy-CAS queue; if
slot 3 is merely mem-deferred, this slot waits behind
retry1 rather than leapfrogging it. Script written as a
separate scope from the design (every constant redone
from C19's own export/logs, none transplanted from C13;
dec order never guessed); writing ≠ running.

- Main run: nf-only, cap 300s, exact gp path,
  `</dev/null`, `test ! -e` log guard, START with
  pid/avail/memGate, trap-written EXIT, heartbeat per
  standing rule. Expected:
  `RESULT c19_valuations rankV=33 kerVdim=19 permBlock=1
  unitValsZero=1 decPinned=1`, EXIT:0.
- Expected shape ⇒ dec order / V / S-unit identification
  pinned against a landed log; the shave-1 GS mirror
  (B = 9 honest slack, kerDimUpper = 7 — never bare
  kerDim 6) becomes admissible behind the C13 chain,
  still owing/citing the negative control per
  `gs_delta_class_c19_exec.md` §2 G5. Slot V landing
  does not discharge G5, and the GS mirror itself is not
  staffed by this sheet.
- Deviation (rankV ≠ 33, permBlock/unitValsZero ≠ 1,
  stage FAIL, timeout, missing RESULT) ⇒ stop, report as
  defect / candidate-count re-derivation; do not proceed
  to Slot GS on the expected-space script, never patch
  in-run, cap does not grow.
- Ceiling: diagnostic only. Clean Slot V moves no GRH
  label, closes no curve, does not predict the GS
  outcome (decided negatives all live), leaves δ_class
  unbounded unconditionally (≤ 10 only conditional on
  unproved 2-tower finiteness, one over B = 9 — never
  quote nominal slack 10 as closure). Root disc ≈ 171.25
  makes the finiteness hypothesis weaker than at C13;
  never inherit C13's framing by analogy. σ/Stoll route
  untouched.

## 6. t8 labels (promotion step 3 only)

Protocol: `drafts/t8_promotion_exec.md` §2 (content home)
+ `drafts/t8_promotion_next_exec.md` §1–§2 (re-pinned
inputs, owed set). This slot is the label gate; steps
4–5 (fused cert, serialized Lean) remain behind it and
are not silently included.

- Preflight: §1 sha256 pins match (bridge `f9bfe6b5…0d38`
  / generator `19b01bad…` adjudicated drift only; any
  further drift = STOP-and-repin), no Lean/CAS running,
  memGate logged before any later Lean slot.
- Main supplies the label text — **invented by no agent**:
  L1, L3 (L2 is audited code fact, cited not owed as
  text), S1a, S1b, S1c, shape pins, and B1/B2/C1/C2
  disposition (B1: main records (a) not-owed citing
  `theory_fields_b1_design.md` + certify pin, or (b) a
  B1 field with OBLIGATIONS row — silence is not a
  disposition; B2: named with row, or not-applicable
  with reason). Each label gets an OBLIGATIONS row
  drafted and is cited by name where it will be used;
  labels travel in the same sentence as any claim they
  support; none is discharged by a finite check,
  verifier ok=1, or a neighbour.
- Exit: label text + OBLIGATIONS rows drafted and pinned
  verbatim for the step-4 header, or a named label that
  cannot be stated exactly pausing promotion at that
  gate (finite layers remain valid as finite data).
- Ceiling: counts unchanged until steps 4–5 land whole —
  Coleman Stage-1 exports = 4, promotions/true-Ann
  assemblies = 0, curves closed by Coleman = 0, "both
  halves landed, promotion owed", H2 open. A design-sheet
  record ("B1-strong discharged at t8") is not a
  disposition and authorises no label change by citation.

## 7. Assembly W1

Protocol: `drafts/assembly_w1_exec.md`. Copy dependency
closure of the three discharge lemmas into
`h2_spectral_bridge_full.lean` (do not import glue; do
not copy the three unused glue declarations), then delete
`prime_factor` + `exists_prime_two_mod_three` fields and
the ht6 args (incl. `branchB_t_mem`): BridgeInputs fields
10 → 8.

- Preflight re-pin: target/glue sha256 and symbol anchors
  re-grepped; drift = STOP + re-grep, never absorb
  silently. Imports added only as checks prove missing,
  one per re-check, never wholesale Mathlib.
- Checks A–D serialized main-only, exact lean path,
  LEAN_PATH verbatim from the wiring log, memGate
  reqFree=300Mi verdict logged, timeout 900, four named
  non-overwriting logs, one variable per check. Axiom
  scratch: standard-three subset; `sorryAx` /
  `ofReduceBool` = FAIL. Mutations pre-registered with
  binding labels; field-resurrection control is
  non-binding in Lean and caught by field-count grep
  (`binding=field-count-grep (non-Lean)`).
- Ceiling: closes no curve/branch/H2; remaining 8 fields
  labelled; no estimate bump from wiring alone; "field
  discharged" only for the two named fields + ht6, only
  after Check B EXIT:0; banned: "assembly closed", "H2
  modulo 8 fields" without the field list, any
  LTS-submittable claim from W1. Glue marked superseded,
  not deleted. Docs fold same turn as Check B EXIT:0.
  W2 only if import cost is priced, not staffed here.

## 8. t15 decision (Jason's; solicited now, executed last)

Brief: `drafts/t15_decision_brief.md`. Machine-commitment
decision; no agent slot staffs it before Jason answers,
and soliciting it only at execution time would idle the
heavy slot — the ask goes out with this sheet.

- Options: A full diag N=5190/cap1800 (<50%), A′ full
  N≥5900 + cap raise 2700–3600s, B worst-reps (16,32)
  diag N=6200 cap1800 with export discarded, C structural
  audit, D park. Recommendation on record: B+C, hold
  cap1800.
- Jason's calls: cap hold vs raise; subset diag B
  accept; C1 audit authorisation (driver patch on new
  pins, t15+ only, if it passes); ordering vs
  t11-prod / t16–t18 reprice; N ceiling above which t15
  halving is abandoned. Open tension to resolve:
  structural sheet's rep16-only T1-first vs worst-reps
  16+32 ordering.
- Until decided: no auto-rerun, no cap raise, no
  tolerance/trust-floor widening, no +60 ladder, no
  full-tree diag at stale Ns; t16–t18 iso gates remain
  blocking and their table Ns stay stale-adverse.
- Ceiling: EXIT:4 at t15 was precision exhaustion, never
  a cond2 failure; no t15 cond2 claim exists; GRH-conditional
  labels on every t15 number; subset-diag export, if B is
  chosen, is discarded — no constancy claim or verifier
  quote from it.

## Non-authorisations

No certify run queued anywhere (longer certify,
GRH-conditional submission vs waiting, Hecke/KASH are
Jason decisions); no identical silent GS rerun; no cap
raise for G1a, Slot V, φ, W1, or t15 by queue pressure;
no GS-dead-field δ_class slots; no C19 GS mirror, t8
steps 4–5, or W2 staffed by this sheet; no hand-edited
bridge header (generator only, Lean + axiom re-owe on
any byte change); no hand-copied φ rows; no invented t8
labels; nothing committed/pushed/submitted without Jason
approval.

## Friction footer

- Trouble: the GS death was undecidable-by-construction —
  silent G1a loop, START header missing
  pid/avail/memGate/gp-path, launch apparently at a run's
  tail — the exact limbo swarm9/10/11 rules exist to
  prevent; and G1a re-entered the banned
  nfhilbert-at-P2 e>=13 regime priced by a
  smaller-degree control. A queue sheet written now also
  tempts two failure modes: treating retry1 as "just
  rerun it" (identical bytes, identical silence), and
  letting cheap later CAS (C19 Slot V) leapfrog a
  mem-deferred retry1, recreating launch-under-pressure.
- Rule: observability edit first, control re-earned under
  the edited bytes, then retry1 only through the hard
  mem ≥ 2.5 GiB gate, main-held with run-fit margin,
  signal trap, and per-call heartbeat, cap600 unchanged;
  a deferred heavy slot is filled with non-CAS work (φ
  gen), never leapfrogged by another CAS; every GS
  number travels with "conditional on unproved 2-tower
  finiteness" in the same sentence; Jason's t15 decision
  is solicited at sheet-writing time and executed last.
- Expected effect: retry1 either decides Route A at C13
  (shave=1 conditional bound or decided shave=0 kill,
  folded same turn) or fails self-describingly — named
  signal, stage, and last completed (j,k) — pricing the
  chunk/redesign branch; φ, C19 Slot V, t8 labels, and
  W1 proceed in serial position without competing for the
  heavy slot or inheriting ceilings they have not earned.
