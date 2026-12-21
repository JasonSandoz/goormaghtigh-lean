# t16 Slot V launch card — coord-0 contingency, expected s = 0

Date: 2026-12-20 ~08:38 PST, H2 swarm66 6/10. Scope of this
card: this file only. No Lean, no git, no CAS was run to write
it, and writing it launches nothing. Main launches, main-held
foreground, serialised (one heavy CAS at a time, no concurrent
Lean), only when every precondition in §0 holds at the launch
minute.

Sources: `drafts/t16_slot_v_design.md` (field numbers, stages,
expected shape — this card makes its §2 runnable and
supersedes its bare command; its (0,2)/(1,1) GS framing is
superseded, see §0), `drafts/delta_class_alternatives_after_routeA.md`
§2 R2 (coord-0 contingency, queue order t16 → t15 → t10),
`drafts/c19_slotv_launch_card.md` (wrapper/gate/defect shape).

## 0. State at card-writing, and preconditions

- **Script does not exist yet.** `drafts/t16_sgen_valuations.gp`
  is absent at card-writing; writing it (separate scope,
  mirroring `drafts/c13_sgen_valuations.gp` stage-for-stage
  with t16 constants redone from the export, none
  transplanted) is owed before any launch. The wrapper below
  refuses script-missing before creating the log, so this
  card cannot burn the log name on an absent script. Log
  name `drafts/pari_20261220_t16_sgen_valuations.log` is
  unused at card-writing, `test ! -e` guarded, never
  overwritten.
- **Pre-registered expectation (the point of this card):**
  expected ker V = span{a0..a15} (16-dim, a16..a55 block a
  40×40 permutation), and units inject dyadically
  (coordGens2 columns a0..a15 rank 16, design §1), so the
  coord-0 set {α ∈ ker V : coord_{P2}(α) = 0} = {1} and
  **s = 0**. That is the expected outcome: a landed S-unit
  identification + pinned dec order, **not a failure and not
  a near-miss**. Route A (u0 line) is dead at every t
  (adjudication, via alternatives §0); the design sheet's
  (0,2) and (1,1) combos are dead with it and are not
  staffed by this slot. The only paying surprise is
  ker V ⊋ span{a0..a15} (§4).
- Pins, re-hashed by wrapper/script, never assumed: export
  `drafts/t16_selmer_fast_v3.json` sha256
  `dc65c5c4fe9f9ca309f719a1c59afaf7f5806b2c76dac3cd864b2ff0e28bbe3a`
  (re-hashed at card-writing; script asserts it in-run,
  drift = stop). Field: t = 16, deg 31, signature (1,15),
  thr 13, kerDim 3, kerDimUpper 5 (isoUsed = 2 — quote 5,
  never bare 3), **honest slack B = 8** (export `slack = 10`
  is nominal; quoting 10 fakes two units), ambientDim 56,
  expected |S_K| = 40 derived (1 above 2, e = 31, f = 1;
  39 odd) — asserted by the slot, not assumed.
  δ_unit^hi = 0 already landed
  (`drafts/delta_unit_legendre_t16_20261220.log`); S-unit
  identification is what this slot discharges. clgpOrder 1 /
  fuCount 15 are GRH-conditional export values, asserted
  from JSON at design time only, never recomputed or quoted
  as certified here.
- Script contract the writer must meet (wrapper greps what
  it can; main confirms the rest against the fold-in before
  pasting): nf-only (`nfinit` + `idealprimedec` + `idealval`;
  no `bnfinit(`/`bnfcertify(` call anywhere — header prose
  mentioning the words is not a call); GP comments `\\`,
  zero single-backslash comment lines (the C19 first-attempt
  death); `default(parisize, 2000000000);` explicit — the
  template value, pinned here so the §1 gate arithmetic is
  against a known parisize; never shrink parisize to fit
  memory; a0..a55 coeffs embedded verbatim from export
  `ambientGeneratorCoeffs` with Python round-trip checked at
  writing time, a0 = −1 and a16 = x^16/2 asserted; stages
  V0_provenance / V1_dec / V2_valuations printing in order;
  on any deviation from expected shape, ker V basis columns
  printed verbatim as bit strings before the RESULT.
  START records the script sha256 actually run; main
  confirms it equals the writer fold-in's recorded sha
  before pasting. Mismatch = stop, re-date this card.
- Queue gate: R2 order t16 first among remaining fields
  (s-needed 2; only t16/t15 surprises pay beyond C13/C19),
  in heavy-slot gaps, one heavy CAS at a time. Main confirms
  at launch that no higher-priority serial CAS slot is live
  or owed first; this slot does not leapfrog a live heavy
  CAS or a Lean check.
- Ceiling, whole: Slot V pins dec order / V / ker V and
  discharges (or reroutes) the t16 S-unit identification.
  Expected s = 0 pays nothing toward δ_class ≤ 8 and is
  recorded as such; even a paying surprise leaves any GS
  number **conditional on unproved 2-tower finiteness**
  (hypothesis in the same sentence as any quote; root disc
  ≈ 138.01). No GRH label moves, no curve closes, σ/Stoll
  untouched (t16 cond2 still owed behind the iso gate, a
  separate slot), B1/B2a provisional stands.

## 1. Memory gate — exactly one variant in force

The wrapper reads `/proc/meminfo` itself at the launch minute
and refuses **before** creating the log (log name not
burned). `avail=` is `MemAvailable`, never `MemFree`.

- **Variant A (in force unless Jason amends):**
  `MemAvailable ≥ 2560 MiB`, logged in START as
  `memGate=pass(>=2560Mi)`. Rationale: script parisize
  2,000,000,000 B (1907 MiB) untouched, so gate = parisize +
  working set + margin — same arithmetic as the C13/C19
  Slot V gates, landed on from this slot's own pinned
  parisize, not inherited by analogy. Deferral under A is a
  correct outcome, not a stall.
- **Variant B (only if Jason approves, recorded who/when in
  the fold-in):** `MemAvailable ≥ 1024 MiB` **and**
  `SwapFree ≥ 512 MiB`, logged as
  `memGate=pass(>=1024Mi+swapFree>=512Mi)`. Everything else
  unchanged. Never a silent reinterpretation.
- Avail is re-read at the launch minute, never inherited
  from this card. At card-writing avail was ~373 MiB /
  SwapFree ~877 MiB / balloon ~6293 MiB: **both variants
  would refuse** — recorded as state, not as an argument
  for lowering the gate. Swarm fills with non-CAS work
  while deferred.

## 2. Exact wrapper command (main-held; variant A as written)

Preconditions main confirms immediately before pasting: §0
script landed, script sha matches the writer fold-in, script
contract audited; one heavy CAS at a time (no gp/sage/lean/
lake already running); no Lean check concurrently; remaining
main run comfortably fits cap300 + fold time; foreground held
to EXIT — never `setsid`/`nohup`, never spawn-and-close
around live CAS. The `&` below is wait-held only: the
wrapper shell stays foreground and `wait`s so the TERM/INT
trap can fire while gp runs; it is not detachment.

Variant B is exactly the three assignment lines marked
`VARIANT` replaced by:

```sh
GATE_MI=1024; SWAP_REQ_MI=512; GATE_LABEL='>=1024Mi+swapFree>=512Mi'   # VARIANT B (Jason-approved only)
```

Nothing else changes between variants; START records the label
actually in force, so the log self-describes its gate.

```sh
cd ~/workspace/goormaghtigh-lean || exit 99
LOG=drafts/pari_20261220_t16_sgen_valuations.log
SCRIPT=drafts/t16_sgen_valuations.gp
EXPORT=drafts/t16_selmer_fast_v3.json
EXPORT_SHA=dc65c5c4fe9f9ca309f719a1c59afaf7f5806b2c76dac3cd864b2ff0e28bbe3a
GP="$HOME/miniforge3/envs/sage/bin/gp"
GATE_MI=2560; SWAP_REQ_MI=0; GATE_LABEL='>=2560Mi'   # VARIANT A (current)
test ! -e "$LOG" || { echo "REFUSE log-exists $LOG (name collision; stop, never overwrite)"; exit 99; }
test -f "$SCRIPT" || { echo "REFUSE script-missing $SCRIPT (writer scope owed; log not created)"; exit 99; }
test -x "$GP" || { echo "REFUSE gp-not-executable $GP"; exit 99; }
[ "$(sha256sum "$EXPORT" | awk '{print $1}')" = "$EXPORT_SHA" ] || { echo "REFUSE export-sha-drift $EXPORT"; exit 99; }
grep -q "$EXPORT_SHA" "$SCRIPT" || { echo "REFUSE export-sha-not-asserted-in-script $SCRIPT"; exit 99; }
[ "$(grep -c '^\\[^\\]' "$SCRIPT")" = 0 ] || { echo "REFUSE single-backslash comment lines in $SCRIPT"; exit 99; }
[ "$(grep -cE 'bnf(certify|init)\(' "$SCRIPT")" = 0 ] || { echo "REFUSE bnfinit/bnfcertify call present in $SCRIPT (nf-only slot)"; exit 99; }
grep -qE 'default\(parisize, *2000000000\)' "$SCRIPT" || { echo "REFUSE parisize-not-pinned-2e9 in $SCRIPT (gate arithmetic void)"; exit 99; }
ACTUAL_SHA=$(sha256sum "$SCRIPT" | awk '{print $1}')
AVAIL_MI=$(awk '/^MemAvailable:/{print int($2/1024)}' /proc/meminfo)
SWAP_MI=$(awk '/^SwapFree:/{print int($2/1024)}' /proc/meminfo)
BALLOON_MI=$(awk '/^Balloon:/{print int($2/1024)}' /proc/meminfo)
if [ "$AVAIL_MI" -lt "$GATE_MI" ] || [ "$SWAP_MI" -lt "$SWAP_REQ_MI" ]; then
  echo "REFUSE memGate avail=${AVAIL_MI}Mi swapFree=${SWAP_MI}Mi balloon=${BALLOON_MI}Mi gate=$GATE_LABEL driver-not-started log-not-created"
  exit 99
fi
CHILD=""; DONE=0
last_stage() { awk '/^stage /{s=$2} END{print (s=="" ? "none" : s)}' "$LOG" 2>/dev/null; }
on_signal() {
  trap - TERM INT EXIT
  [ -n "$CHILD" ] && pkill -TERM -P "$CHILD" 2>/dev/null
  [ -n "$CHILD" ] && kill -TERM "$CHILD" 2>/dev/null
  echo "EXIT:$((128 + $2)) SIGNAL=$1 stage=$(last_stage)" >> "$LOG"
  echo "SIGNAL $1 stage=$(last_stage) log=$LOG"
  exit $((128 + $2))
}
on_exit() {
  [ "$DONE" = 1 ] && return
  echo "EXIT:$? SIGNAL=wrapper-exit stage=$(last_stage)" >> "$LOG"
}
{ echo "START t16_sgen_valuations $(date -u +%FT%TZ) cap300 pid=$$ avail=${AVAIL_MI}Mi swapFree=${SWAP_MI}Mi balloon=${BALLOON_MI}Mi memGate=pass($GATE_LABEL) gp_path=$GP script=$SCRIPT script_sha256=$ACTUAL_SHA expected=kerVdim16-s0";
  sha256sum "$SCRIPT" "$EXPORT"; } > "$LOG" 2>&1
trap 'on_signal TERM 15' TERM
trap 'on_signal INT 2' INT
trap on_exit EXIT
timeout 300 "$GP" -q "$SCRIPT" </dev/null >> "$LOG" 2>&1 &
CHILD=$!
wait "$CHILD"; RC=$?
CHILD=""; DONE=1
echo "EXIT:$RC" >> "$LOG"
trap - TERM INT EXIT
echo "DONE rc=$RC stage=$(last_stage) log=$LOG"
grep -E '^(START|RESULT|stage FAIL|EXIT)' "$LOG"
exit "$RC"
```

Notes, so the shape is not "simplified" later:

- Cap is **300 s**, pre-registered (design §2, alternatives
  R2); it does not grow by queue pressure. gp by exact path
  with stdin from `/dev/null` (bare `gp` died EXIT:127 at
  C13 Slot V; a GP error without redirected stdin hangs to
  the cap; GP exits 0 after syntax errors, which is why
  RESULT, not EXIT, is the pass signal).
- START carries wrapper `pid=`, `avail=`, `swapFree=`,
  `balloon=`, `memGate=pass(<label>)`, resolved `gp_path=`,
  script + export sha256, `cap300`, and
  `expected=kerVdim16-s0` so the log self-describes the
  pre-registration it is scored against.
- Traps: TERM/INT write `EXIT:<128+sig> SIGNAL=<name>
  stage=<last stage>` and kill gp (child of `timeout`, via
  `pkill -P`) then `timeout`, so no orphan gp holds the log;
  the EXIT trap covers any other wrapper exit before
  `DONE=1`. Plain completion writes `EXIT:<rc>`;
  `EXIT:124` = cap300 timeout (priced outcome, wrapper
  survived). No EXIT line at all = wrapper+child both
  killed hard (SIGKILL/OOM group kill) — report exactly
  that.
- All refusals (log-exists, script-missing, export drift,
  single-backslash lines, bnf call, parisize unpinned,
  memGate) exit 99 **before** the log is created: log name
  not burned, no RESULT implied, main records the REFUSE
  line in the fold-in.
- While held, main polls pid + log mtime at least every
  60 s: live pid + mtime stale >2 intervals = hung inside
  one GP call, reported with the last stage named. Expected
  total is well under cap (C13/C19 Slot V landed in seconds
  of GP time once fixed; deg 31 `nfinit` + 40×56 `idealval`
  is the same class; no `bnfinit` is in this slot).

## 3. Expected RESULT (PASS definition)

All of: `EXIT:0`; stages `V0_provenance`, `V1_dec`,
`V2_valuations` in order with no `stage FAIL` and no GP `***`
error; the 40-line `SK[i] p= e= f= norm=` dec list (1 above
2 with e = 31, f = 1; 39 odd) and 40 `Vrow` bit-strings
(length 56) present; and the final line exactly:

```
RESULT t16_valuations rankV=40 kerVdim=16 permBlock=1 unitValsZero=1 decPinned=1
```

Scored against the §0 pre-registration, that line means
coord-0 set = {1}, **s = 0 as expected** — S-unit
identification discharged, dec order pinned, nothing pays
toward δ_class, and that is a landed result, not a failure.
Any other RESULT values are a decided off-shape outcome (§4),
not a pass; missing RESULT is failure even on EXIT:0.

## 4. Decision tree — defect-stop semantics

Three outcome classes, never blurred: **REFUSE** (pre-log,
nothing ran, name unburned), **decided** (RESULT present,
scored against §0), **defect stop** (stage FAIL / GP error /
missing RESULT / timeout / silent death — failure or
undecided, never a datum about ker V or s).

- **REFUSE memGate (either variant)** → defer; slot stays
  queued with the gate stated; swarm fills with non-CAS
  work. Do not lower the gate, shrink parisize, or
  launch-and-hope.
- **REFUSE log-exists** → stop, report name collision,
  never overwrite. If the log already ran, this card is
  spent; read its outcome from that log.
- **REFUSE script-missing / export drift / single-backslash
  / bnf-call / parisize-unpinned** → writer scope not
  (fully) landed, or bytes drifted: writer fixes/audits,
  fold-in records the new sha, main re-confirms before any
  launch. No launch under stale or unaudited bytes.
- **Expected RESULT (§3 whole)** → dec order + V pinned,
  S-unit identification discharged (GRH-conditional ambient
  provenance unchanged), coord-0 s = 0 recorded in writing
  the same swarm; t16 δ_class then rests on certify/
  immunity (Jason-gated) or new mathematics — no GS slot is
  staffed off this result, and (0,2)/(1,1) stay dead.
  Quotable only whole, with honest B = 8 (kerDimUpper = 5,
  isoUsed = 2) and δ_unit^hi = 0's φ RESULT cited.
  STATUS/OBLIGATIONS + queue v3 t16 row updated in the
  swarm that lands the RESULT; R2 order advances to t15.
- **`kerVdim > 16`** (ker V ⊋ units — the paying-surprise
  branch; script prints the basis verbatim) → decided
  off-shape, stop before quoting anything: extra vectors
  are computed Cl[2]-dual candidates; re-derive the
  δ_class accounting and candidate count first (the
  "δ_class ≤ d" coupling must be rechecked against them).
  Only after that re-derivation may a coord-0 enumeration
  {α ∈ ker V : coord_{P2}(α) = 0, α > 0} with Legendre
  sweep over the 39 odd 𝔭 ∈ S_K be designed as its own
  slot — exhaustive only if the affine dimension ≤ 10,
  else stop and report, never sample. Each independent
  coord-0 α with a Legendre −1 gives s += 1 toward
  s-needed 2; s = 1 alone leaves δ_class ≤ 9 > B = 8 and
  closes nothing — never quoted as half-closure. Any
  resulting bound is still conditional on unproved 2-tower
  finiteness, in the same sentence. A "solvable u0" or
  sign(α) < 0 outcome anywhere in that follow-on is a
  coord/gram defect-stop, never a shave.
- **`kerVdim < 16` or `permBlock=0` or `unitValsZero=0` or
  `|S_K| ≠ 40` or dec types ≠ design §2** (`stage FAIL` at
  V1, or off-shape RESULT) → ambient-shape defect. S-unit
  identification not discharged; it reroutes to the
  56-column fallback δ_S-unit ≤ 56 − rank φ_56, quoted
  until resolved. The φ δ_unit = 0 landing is not impeached
  (a0..a15 only), but no consumer may use the ambient
  until the defect is diagnosed against the exporter. Do
  not patch coefficients by hand, do not patch expectations
  in-run.
- **`stage FAIL` / GP `***` error / missing RESULT, any
  EXIT** → defect stop, failure recorded as such (decided
  off-shape RESULT above is distinct). Writer fixes the
  named defect, fresh retry number, this card re-dated with
  the new sha. A comment-syntax death means the §0 audit
  failed — say so, don't just retry.
- **EXIT:124** → cap300 ate the slot: for an nf-only deg-31
  computation this is a defect/environment signal, not a
  sizing problem. Read the last stage, name the call, do
  not raise the cap silently; a larger cap is a fresh
  pre-registered decision.
- **SIGNAL line / EXIT:137 / EXIT:139 / no EXIT at all** →
  silent-death class: stop relaunching; audit launch
  discipline (held? gate logged? pid in START?) in
  agents.md same turn before any further CAS slot.

Non-authorisations: no certify run at t16 (Jason
machine-commitment decision); no GS run off the expected
s = 0 result; no (0,2)/(1,1) revival without kerVdim > 16
evidence plus re-derived accounting; nothing
committed/pushed/submitted without Jason approval.

## Friction footer

- Trouble: t16 Slot V has been "next" since swarm54 under a
  design sheet whose bare command looks launch-ready and
  whose (0,2)/(1,1) framing was killed a swarm later —
  exactly the C19 failure shape (launch off a design sheet,
  die on an unaudited byte, burn the log name, EXIT:0 with
  no RESULT), compounded here by the script not existing
  yet and by an expected outcome (s = 0) that reads like
  failure if it is not pre-registered before the run.
  Current memory (~373 MiB available, balloon ~6.1 GiB)
  would refuse both gate variants, inviting a quiet gate
  trim to "keep moving".
- Rule: every slot gets its launch card before its script
  is even written — one exact wrapper that refuses before
  creating the log (name unburned) on log-exists /
  script-missing / export drift / known defect greps /
  unpinned parisize / mem gate read at the launch minute,
  writes pid/avail/swapFree/balloon/memGate/gp_path/shas
  and the pre-registered expectation into START, traps
  TERM/INT/EXIT with last stage, and carries the expected
  RESULT + REFUSE/decided/defect-stop decision tree on the
  same page. Expected s = 0 is written down before the run
  so the landed result is scored as identification landed,
  not as a near-miss to re-run.
- Expected effect: the slot either lands
  `rankV=40 kerVdim=16 permBlock=1 unitValsZero=1
  decPinned=1` against a self-describing log (S-unit
  identification + dec order pinned, s = 0 in writing, R2
  advances to t15), or evidences ker V ⊋ units and forces
  the accounting re-derivation before any coord-0 design,
  or fails as a named refusal/defect that cannot be misread
  as success — and no memory state, however tight, talks
  the gate down.
