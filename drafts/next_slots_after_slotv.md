# Next slots after C13 Slot V — serial order

Date: 2026-12-20 (H2 swarm56 10/10). Scope: this file only.
No Lean, no git, no CAS run by this agent; nothing
committed/pushed/submitted. Planning sheet only — it
authorises no run by itself. If a newer RESULT line
contradicts a row here, the RESULT line wins and this sheet
is superseded in place, not stacked.

## 0. Predecessors, with ceilings

- **C13 Slot V LANDED as expected:**
  `RESULT c13_valuations rankV=32 kerVdim=13 permBlock=1
  unitValsZero=1 decPinned=1`, EXIT:0
  (`drafts/pari_20261220_c13_sgen_valuations_retry4.log`).
  Dec order pinned, C13 S-unit identification discharged.
  Ceiling: diagnostic only — no δ_class bound, δ_class
  unbounded everywhere, GRH labels unmoved, σ untouched.
  Any eventual GS δ_class ≤ 8 is **conditional on unproved
  2-tower finiteness** (hypothesis in the same sentence as
  any quote), with δ_unit^hi = 0, honest slack 8,
  rank-bound only, B1/B2a provisional. Finiteness-threshold
  literature is a kill at every field (thresholds ~23 vs
  root discs 63–171; GRH version also insufficient) and
  Route B c ≥ 2 is dead (λ ≥ 2 tower property, no
  literature correction term): C13 δ_class rests on Route
  A Slot GS (conditional) or Jason-gated certify.
- **Bridge gate 1 fully discharged:** C7 verifier PASS
  ok=1 + self-test PASS + mutations M1–M4 EXIT:1
  (binding=sigmaMatrix/sigmaD0/testLabels/selmerSha256),
  header-only generator fold, bridge sha `f9bfe6b5…0d38`,
  68 theorems, Lean EXIT:0, axioms 50 none / 18 propext /
  0 other. Ceilings: C7 PASS is validation-only
  corroboration (vacuity remains the C7 proof, S1b n/a),
  C13 GRH-ambient with [269] completeness debt (do NOT
  gate on `--canonical`), Stage-1 not true-annihilator,
  promotions 0, finite layer unwired, closes nothing.
- **φ δ_unit sweep complete:** δ_unit^hi = 0 on all 11
  GRH-conditional curves, honest slack budgets t9/t12 = 2
  (tightest) … C19 = 9. Certificates are log-resident
  `CERT_JSON` rows only until transcribed (slot 6).
- **t8 basis audit PASS** (raw-dot, c ≡ 19980 mod 3¹⁰;
  shadows 49707/11880 rejected). Promotion steps 3–5
  still owed; not true-Ann, t8 not closed.
- Estimate ~85% unconditional / ~57% LTS-submittable
  (judgement, rejudge25 scored 84.5/57.0). H2 OPEN.

Serial discipline throughout: one heavy CAS at a time,
Lean checks serialized main-only, exact tool paths
(`~/miniforge3/envs/sage/bin/gp`, `~/.elan/bin/lean`),
gp stdin always `</dev/null`, `test ! -e` log guards,
missing RESULT = failure even on EXIT:0, no cap grows
without a fresh pre-registered decision, nothing
committed/pushed/submitted without Jason approval.

## 1. C7 Slot V (control precondition)

Design: `drafts/c7_slot_v_design.md`. C7 is the G5
negative control for C13 Slot GS (certified δ = 0);
this slot pins its dec order / V / S-unit identification
and tests no shave.

- Script `drafts/c7_sgen_valuations.gp` written as a
  separate scope mirroring the C13 script (embedded
  coeffs verbatim + runtime export-sha assert via
  `externstr` + `cut`, never `strsearch`/`strleft`;
  nf-only, no `bnfinit`/`bnfcertify`). Writing ≠ running.
- Main run: cap 300s, exact gp path, `</dev/null`,
  `test ! -e` log guard. Expected
  `RESULT c7_valuations rankV=11 kerVdim=7 permBlock=1
  unitValsZero=1 decPinned=1`, EXIT:0.
- Decision tree: expected ⇒ control runnable (slot 2).
  kerVdim > 7 or any shape defect ⇒ defect stop at a
  certified field, control not runnable, C13 GS blocked;
  no unrecorded switch to a t8 control. Timeout / no
  RESULT = failure; cap does not grow.
- Ceiling: clean RESULT does not predict the control
  outcome and moves no label.

## 2. Control GS (C7, must return shave=0)

Script `drafts/c13_slot_gs.gp` already written (not
run), `GS_MODE=control`. Before running, a writer fills
the control `decList`/`Vbits`/`Vmat` and `SLOTV_SHA`
verbatim from the slot-1 log — dec order/V are never
guessed; the script refuses pre-G0 until filled.

```sh
test ! -e drafts/pari_20261220_c7_gs_control.log && \
GS_MODE=control timeout 600 ~/miniforge3/envs/sage/bin/gp -q \
  drafts/c13_slot_gs.gp </dev/null \
  > drafts/pari_20261220_c7_gs_control.log 2>&1; echo EXIT:$?
```

- Runs **first**, cap 600s. Required outcome:
  `RESULT c7_gs_shaving_control shave=0 …`, EXIT:0.
- Control shave=1 ⇒ experiment aborted (pipeline finds
  shaves where none exist); no C13 run, diagnose before
  any rerun. Defect stop (stage FAIL, no RESULT) =
  failure, not a decided outcome. Timeout = undecided;
  no cap extension.
- Ceiling: control success validates the pipeline only;
  it is not δ_class evidence at any field.

## 3. C13 GS (Route A shave test)

Gated on slot 2 exactly: fill `CONTROL_LOG_SHA` in
`drafts/c13_slot_gs.gp` from the control log, re-pin the
script sha in the log header, then main runs cap 600s:

```sh
test ! -e drafts/pari_20261220_c13_gs_shaving.log && \
GS_MODE=c13 timeout 600 ~/miniforge3/envs/sage/bin/gp -q \
  drafts/c13_slot_gs.gp </dev/null \
  > drafts/pari_20261220_c13_gs_shaving.log 2>&1; echo EXIT:$?
```

- Success shape: `shave=1 … dclass_hi=8 finiteness=open
  dunit=0 slack=8`. Quotable only whole: **δ_class ≤ 8
  conditional on unproved 2-tower finiteness**, δ_unit^hi
  = 0, rank-bound leaf only (provisional B1/B2a), σ
  untouched, GRH label not removed, [269] debt stands.
- Decided `shave=0 reason=u0-not-in-span|sign|
  all-symbols-plus … dclass_hi=na` is a result, not a
  failure: Route A dead at C13, say so in the queue row
  the same swarm; C13 δ then rests on Jason-gated
  certify or a new method. No α₀ shopping, no rerun to
  chase shave=1.
- Defect stop / timeout: no RESULT = failure/undecided;
  cap does not grow; convention defects (gram
  calibration, φ_v consistency, α₀ three-property,
  Hilbert closure) are diagnosed, never transcribed past.
- Behind it, in order: C19 mirror
  (`drafts/gs_delta_class_c19_exec.md`, shave 1, B = 9,
  own Slot V first); t16/t15/t10 Slot V diagnostics
  (clean shape is the pre-registered GS kill there —
  record it as a kill, not a near-miss); t18/t9/t12
  GS-dead, no δ_class slot staffed.

## 4. t8 promotion steps 3–5

Protocol: `drafts/t8_promotion_exec.md` (re-pin inputs
at slot start; its bridge pin `dd0514a3…` is superseded
by `f9bfe6b5…0d38` — drift = STOP, re-pin in writing).

- Step 3: main-supplied theory labels L1/L2/L3,
  S1a/S1b/S1c, shape pins, B1/B2/C1/C2 disposition;
  OBLIGATIONS row per label; none invented by agents.
- Step 4: single-row fused cert, full length-14 row
  mandatory (vacuous/truncated log fill forbidden),
  generator-transcribed with refuse-to-emit asserts
  incl. weighted-shadow refusal (49707/11880 ⇒
  convention regression), `--check` byte-identical.
- Step 5: serialized main Lean (Checks A/B), axiom
  gate, 6 pre-registered binding mutations quoted
  per-mutation, never bare. Exit is exactly one of
  Pass (true-Ann-on-the-slice quotable whole with all
  labels; still not t8-closed, H2 open) or logged shape
  defect; anything less leaves ceiling/counts unchanged
  (promotions 0).

## 5. Assembly W1

Protocol: `drafts/assembly_w1_exec.md`. Copy dependency
closure of the three discharge lemmas into
`h2_spectral_bridge_full.lean` (do not import glue),
then delete `prime_factor` +
`exists_prime_two_mod_three` fields and the ht6 args:
BridgeInputs fields 10 → 8.

- Checks A–D serialized main-only, exact lean path,
  LEAN_PATH verbatim from the wiring log, memGate
  reqFree=300Mi verdict logged, timeout 900, four named
  non-overwriting logs, one variable per check.
- Axiom scratch: standard-three subset; `sorryAx` /
  `ofReduceBool` = FAIL. Mutations pre-registered with
  binding labels; field-resurrection control is
  non-binding in Lean and caught by field-count grep
  (`binding=field-count-grep (non-Lean)`).
- Ceiling: closes no curve/branch/H2; remaining 8 fields
  labelled; no estimate bump; W2 only if import cost is
  priced, not staffed here. Glue marked superseded, not
  deleted. Docs fold same turn as Check B EXIT:0.

## 6. φ transcription prototype (t10)

Design: `drafts/phi_transcription_prototype_design.md`.
Certificates move log-resident → generator-emitted →
Lean-checked; name the transcription state in every
RESULT sentence.

- Generator `gen_phi_bridge.py` sole-writer, t10
  registry row hard-coded for the prototype,
  refuse-to-emit asserts (sha pins, exactly one
  CERT_JSON/RESULT, honest slack recomputed as
  thr − kerDimUpper), independent Python recomputation
  of h∣g / irreducibility / symbols / rank (never trusts
  log bits), F₂ inverse witness, `--check`
  byte-identical, forbidden-token assert incl. no
  double-quote in emitted Lean.
- Lean shape import-free; `rowOk` re-verifies excluded
  primes, h∣g mod p, irreducibility with fuel sentinel
  that fails rather than passes, symbol mask recomputed;
  rank via inverse-witness decide, no rank algorithm.
  Labelled `PhiT10Inputs` layer carries the ceiling:
  δ_unit^hi = 0 with δ_class open (budget 5),
  rank-bound provisional B1/B2a, σ needs δ = 0 or
  immunity; never δ = 0 / GRH-removed / t10-closed.
- Serialized main Lean EXIT:0 + axiom gate, mutations
  M1–M6 with binding labels, prototype cap 600s
  pre-registered (timeout = shape defect). C19 decide
  timing unmeasured — gated by its own scratch check
  (~120s split threshold), no extrapolation from t10.
  t15 denominator set {1,2,3,6} needs its own scale
  before any t15 transcription.

## 7. t15 decision (Jason's; solicited now, executed last)

Brief: `drafts/t15_decision_brief.md`. This is a Jason
machine-commitment decision; no agent slot staffs it
before he answers.

- Options: A full diag N=5190/cap1800 (<50%),
  A′ full N≥5900 + cap raise 2700–3600s, B worst-reps
  (16,32) diag N=6200 with export discarded, C structural
  audit, D park. Recommendation on record: B+C, hold
  cap 1800.
- Open tension Jason must resolve: structural sheet
  recommends rep16-only T1 first vs worst-reps 16+32
  ordering. Also his: cap hold vs raise, N ceiling,
  ordering/park.
- Until decided: no auto-rerun, no cap raise, no
  tolerance widening, no full-tree diag at stale Ns;
  t16–t18 iso gates remain blocking and their table Ns
  stay stale-adverse. EXIT:4 at t15 was precision
  exhaustion, never a cond2 failure; no t15 cond2 claim
  exists.
- Light lane meanwhile: t9 paircheck cap 300s gated on
  MemAvailable ≥ 2GiB logged in START (recheck at slot
  boundary; defer below gate, never shrink parisize,
  never concurrent with heavy CAS/Lean;
  pairing-values-only ceiling, t9 cond1=0 defect is
  separate σ-repair work, not δ work).

## Non-authorisations

No certify run queued anywhere (longer certify,
GRH-conditional submission vs waiting, Hecke/KASH are
Jason decisions); no GS-dead-field δ_class slots; no
hand-edited bridge header (generator only, Lean + axiom
re-owe on any byte change); no hand-copied φ rows; no
cap grows by queue pressure; nothing
committed/pushed/submitted without Jason approval.

## Friction footer

- Trouble: Slot V's clean RESULT and gate-1 closure
  invite "δ_class next is routine / bridge complete"
  readings, when slots 1–3 are a three-deep gate chain
  (C7 Slot V → control shave=0 → C13 GS) where each
  stage can legitimately kill the next; the GS script
  already exists, which invites running it before its
  control precondition is filled; t15 sits last in
  execution order but its decision latency is Jason's,
  so soliciting it last would idle the heavy slot.
- Rule: order by gate dependency, not by script
  existence — a script with empty fill-ins refuses, and
  that refusal is the protocol working; every GS number
  travels with "conditional on unproved 2-tower
  finiteness" in the same sentence; Jason decisions are
  solicited at sheet-writing time and executed last;
  decided shave=0 / clean-Slot-V-kill outcomes are
  recorded as results in the same swarm they land.
- Expected effect: the control chain either produces a
  finiteness-conditional δ_class ≤ 8 at C13 with a
  recomputable certificate or kills Route A in writing,
  with no stage's failure silently absorbed by the next;
  t8 promotion, W1, and φ prototype proceed in the
  serial gaps without competing for the heavy slot.
