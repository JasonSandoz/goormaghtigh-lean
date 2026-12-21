# Control retry3 launch card — C7 GS control under heartbeat script (DO NOT LAUNCH from this card alone)

Date: 2026-12-20 ~07:50 PST, swarm60 8/10. Scope of this card:
this file only. No Lean, no git, no CAS was run to write it, and
writing it launches nothing. Main launches, main-held foreground,
only when the gate variant in force passes at the launch minute.

## 0. What this is, and what gates it

- Job: re-run the C7 negative control under the heartbeat-edited
  script, because the script bytes changed after control retry2
  (`drafts/c13_gs_death_diagnosis.md` §4 step 2;
  `drafts/next_slots_after_gsdeath.md` slot 2;
  `drafts/status_2217.md`). Control evidence and the later C13
  evidence must come from the same script bytes (modulo the
  `CONTROL_LOG`/`CONTROL_LOG_SHA` pin literals, §4 below).
- Script: `drafts/c13_slot_gs.gp`, sha256 at card-writing
  `4fd8181dfc865b931de82bb25be1935a02a61ecc64370d28e6132b5205a06ed7`
  (heartbeat edit: per-call `calib` prints in G1a/G1b/G3 only, no
  logic/assert/RESULT change). The wrapper refuses on any other
  sha: a changed script means a new control is owed under the new
  bytes and this card must be re-dated, not edited mid-flight.
- Log: `drafts/pari_20261220_c7_gs_control_retry3.log`, unused at
  card-writing, `test ! -e` guarded. Retry2 log
  (`drafts/pari_20261220_c7_gs_control_retry2.log`, RESULT
  shave=0 `reason=u0-not-in-span`, EXIT:0, ~3 s) is superseded as
  the gating control on retry3 PASS, never deleted or overwritten.
  The dead C13 log is likewise never overwritten.
- The script's internal `CONTROL_LOG`/`CONTROL_LOG_SHA` pins still
  name retry2 at retry3 launch time. That is expected and correct:
  `GS_MODE=control` does not consume those pins; they are re-pinned
  from retry3 only after retry3 PASS (§4). Do not re-pin before
  retry3 — that would change the script sha and re-owe the control.
- Ceiling: retry3 PASS validates the edited pipeline only. It is
  not δ_class evidence at any field, does not price C13 G1a
  (C7 deg 13/e=13 ≠ C13 deg 25/e=25), and does not by itself
  authorize `GS_MODE=c13`: the C13 launch re-reads the gate at its
  own launch minute (§4). Any eventual GS bound is quoted only
  with "conditional on unproved 2-tower finiteness" in the same
  sentence; δ_class is still unbounded everywhere today.

## 1. Gate variants — exactly one in force, chosen before launch

The wrapper in §2 enforces the gate itself at the launch minute
(reads `/proc/meminfo`, refuses before creating the log, so a
refusal does not burn the retry3 name). `avail=` is
`MemAvailable`, never `MemFree`/`free`'s free column.

- **Variant A (current, in force unless Jason amends):**
  `MemAvailable ≥ 2560 MiB` (2.5 GiB), logged in START as
  `memGate=pass(>=2560Mi)`. Source: diagnosis §4 step 3,
  `next_slots_after_gsdeath.md` slot 3, `status_2217.md` (GS rerun
  deferred behind this gate). Per `drafts/mem_pressure_audit.md`
  this gate has never been observed passable on this VM (balloon
  holds ~6.14 GiB of 8.19 GiB; effective RAM ≈1.75 GB; max avail
  recorded in drafts logs 1957 MiB), so variant A prices as
  indefinite deferral, not caution with an ETA. It stands until
  Jason/main explicitly amend it — this card does not amend it.
- **Variant B (only if Jason approves the audit's option B):**
  `MemAvailable ≥ 1024 MiB` **and** `SwapFree ≥ 512 MiB` at the
  launch minute, logged as `memGate=pass(>=1024Mi+swapFree>=512Mi)`.
  Everything else unchanged: heartbeat script, control retry3
  re-pin first, main-held foreground, signal trap, cap600,
  parisize 2,000,000,000 untouched, one heavy CAS at a time, no
  concurrent Lean. Approval must be recorded as a gate amendment
  (who/when) in the fold-in; never a silent reinterpretation.
  Note: option B also carries peak-RSS recording for the C13
  retry1 run so the next gate is priced from a measurement.
  `/usr/bin/time` is absent on this VM (checked at card-writing),
  so that requirement is **not** discharged by this control card
  and must be given a real RSS wrapper (stated semantics) in the
  C13 launch scope — do not paste a `/usr/bin/time -v` command
  that cannot run, and do not drop the requirement silently.
- Gate scope note (ambiguity on record, resolved conservatively):
  `next_slots_after_gsdeath.md` states the 2.5 GiB threshold
  explicitly at slot 3 (C13) and only `avail=`/`memGate=` logging
  at slot 2 (this control), while `status_2217.md` defers the GS
  rerun — control retry3 included — behind the gate. This card
  follows status_2217: the gate in force is enforced at retry3
  launch too, so the control is not silently exempted. If
  Jason/main instead amend to "control exempt, gate binds C13
  only", that is a recorded amendment; the wrapper change is then
  exactly deleting the `REFUSE memGate` block while keeping
  `avail=`/`swapFree=`/`balloon=` in START, and §4's C13 gate
  re-check becomes the sole gate. Do not improvise a third form.
- At card-writing (~07:50 PST): MemAvailable 241,928 kB
  (≈236 MiB), SwapFree 616,540 kB (≈602 MiB), Balloon
  6,443,824 kB. Both variants FAIL on avail (B's swap leg passes;
  avail does not). Correct outcome now: defer, swarm fills with
  non-CAS work. A deferred slot is a correct outcome, not a stall.
  Avail is re-read at launch minute, never inherited from this
  card or a status sheet (it moved ~470 → ~200 MiB in ~9 min
  before the audit).

## 2. Exact wrapper command (main-held; variant A as written)

Preconditions main confirms immediately before pasting: one heavy
CAS at a time (no gp/sage/lean/lake already running), no Lean
check concurrently, remaining main run comfortably fits cap600 +
fold time, foreground held to EXIT — never `setsid`/`nohup`, never
spawn-and-close around live CAS. The `&` below is wait-held only:
the wrapper shell stays foreground and `wait`s, which is what lets
the TERM/INT trap fire while gp runs; it is not detachment.

Variant A is the command as written. **Variant B is exactly the
three assignment lines marked `VARIANT` replaced by:**

```sh
GATE_MI=1024; SWAP_REQ_MI=512; GATE_LABEL='>=1024Mi+swapFree>=512Mi'   # VARIANT B (Jason-approved only)
```

Nothing else in the command changes between variants, and START
records which label was in force, so the log self-describes the
gate it passed.

```sh
cd ~/workspace/goormaghtigh-lean || exit 99
LOG=drafts/pari_20261220_c7_gs_control_retry3.log
SCRIPT=drafts/c13_slot_gs.gp
GP="$HOME/miniforge3/envs/sage/bin/gp"
EXPECTED_SHA=4fd8181dfc865b931de82bb25be1935a02a61ecc64370d28e6132b5205a06ed7
GATE_MI=2560; SWAP_REQ_MI=0; GATE_LABEL='>=2560Mi'   # VARIANT A (current)
test ! -e "$LOG" || { echo "REFUSE log-exists $LOG (name collision; stop, never overwrite)"; exit 99; }
test -x "$GP" || { echo "REFUSE gp-not-executable $GP"; exit 99; }
ACTUAL_SHA=$(sha256sum "$SCRIPT" | awk '{print $1}')
[ "$ACTUAL_SHA" = "$EXPECTED_SHA" ] || { echo "REFUSE script-sha $ACTUAL_SHA != card $EXPECTED_SHA (re-owe control, re-date card)"; exit 99; }
[ "$(grep -c bnfcertify "$SCRIPT")" = 0 ] || { echo "REFUSE bnfcertify present in $SCRIPT"; exit 99; }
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
{ echo "START c7_gs_control_retry3 $(date -u +%FT%TZ) cap600 pid=$$ avail=${AVAIL_MI}Mi swapFree=${SWAP_MI}Mi balloon=${BALLOON_MI}Mi memGate=pass($GATE_LABEL) gp_path=$GP script=$SCRIPT script_sha256=$ACTUAL_SHA mode=control retryOf=pari_20261220_c7_gs_control_retry2.log change=heartbeat-edit-per-call-calib";
  sha256sum "$SCRIPT"; } > "$LOG" 2>&1
trap 'on_signal TERM 15' TERM
trap 'on_signal INT 2' INT
trap on_exit EXIT
GS_MODE=control timeout 600 "$GP" -q "$SCRIPT" </dev/null >> "$LOG" 2>&1 &
CHILD=$!
wait "$CHILD"; RC=$?
CHILD=""; DONE=1
echo "EXIT:$RC" >> "$LOG"
trap - TERM INT EXIT
echo "DONE rc=$RC stage=$(last_stage) log=$LOG"
grep -E '^(START|RESULT|stage FAIL|EXIT)' "$LOG"
exit "$RC"
```

Notes on the wrapper shape, so it is not "simplified" later:

- START carries `pid=` (wrapper pid), `avail=`, `swapFree=`,
  `balloon=`, `memGate=pass(<label>)`, resolved `gp_path=` (never
  bare `gp` — the script's own `command=` line still prints bare
  `gp`, which is why the wrapper line must not), script sha256,
  `cap600`. This is the header whose absence made the C13 death
  (`cause=unknown(parent-end|OOM)`) undecidable.
- Traps: TERM/INT write `EXIT:<128+sig> SIGNAL=<name>
  stage=<last stage>` and kill gp (child of `timeout`, via
  `pkill -P`) then `timeout` itself, so no orphan gp holds the
  log; the EXIT trap covers
  any other wrapper exit before `DONE=1`, so a second silent
  death is self-describing. Plain completion writes `EXIT:<rc>`.
  `EXIT:124` = cap600 timeout (wrapper survived; that is a
  priced outcome, not a silent death). No EXIT line at all after
  this wrapper = wrapper+child both killed hard (SIGKILL/OOM
  group kill) — report exactly that, do not re-date silently.
- Refusals (log-exists, sha mismatch, bnfcertify, memGate) exit
  99 **before** the log is created: retry3 name is not burned,
  no RESULT is implied, and main records the refusal line
  (avail/gate) in the fold-in instead of a log file.
- Cap stays **600**, unchanged; certify caps untouched; no
  `bnfcertify` (wrapper re-greps = 0 hits before launch).
- While held, main polls pid + log mtime at least every 60 s
  (expected total ~3 s, so this binds only if something is
  wrong): live pid + mtime stale >2 intervals = hung inside one
  `nfhilbert` call, reported with the last `calib j/k` named.

## 3. Required outcome (PASS definition)

All of: `EXIT:0`; a RESULT line
`RESULT c7_gs_shaving_control shave=0 …` (retry2's exact form was
`… shave=0 reason=u0-not-in-span dclass_hi=na finiteness=open`;
any shave=0 reason is a control PASS, the reason is quoted
verbatim); per-call heartbeat present — `grep -c '^calib j='`
on the log = 24 and `G1a calib_calls=24 gram_hilbert_ok=1`
present (their absence = the heartbeat edit was not in the run
bytes = defect stop, even on shave=0/EXIT:0); START line carries
pid/avail/memGate as in §2 with the gate label actually in force.

## 4. Decision tree

- **REFUSE memGate (either variant)** → defer; slot stays queued
  with the gate stated; swarm fills with non-CAS work. Do not
  lower the gate, shrink parisize, or launch-and-hope. Under
  variant A this is the expected state until a host deflation
  beyond anything yet observed or Jason approves B/D (platform
  RAM/balloon change); under B, re-check avail at each swarm/CAS
  slot boundary and launch in a deflation window (1843/1957 MiB
  observed 2026-12-20, so B is wait-for-window, not never).
- **REFUSE log-exists** → stop and report name collision; never
  `>`-overwrite. If retry3 already ran, this card is spent; its
  outcome is read from that log, not re-run under this card.
- **REFUSE script-sha / bnfcertify** → script changed since the
  card: control is re-owed under the new bytes; writer/main
  re-dates the card with the new sha and states what changed.
  No launch under a stale card.
- **PASS (§3 all conditions)** → writer scope re-pins
  `CONTROL_LOG`/`CONTROL_LOG_SHA` in `drafts/c13_slot_gs.gp` from
  retry3 (script sha changes again — expected), and the fold-in
  records the preimage check in the same turn: revert the two
  pin literals, sha256, compare to retry3's START
  `script_sha256=`; record "diff = pin literals only,
  hash-verified" next to both hashes
  (`drafts/gs_script_sha_diff_adjudication.md` method). Any
  mismatch = diff is NOT pin-only; adjudicate before quoting
  the control. Only then is C13 retry1 queued, under the
  diagnosis §4–§5 protocol, with the gate **re-read at the C13
  launch minute** under whichever variant is then in force
  (control PASS does not carry a stale avail forward), plus
  variant B's peak-RSS requirement if B is in force (§1).
- **RESULT shave=1** → experiment aborted; C13 is **not** run;
  convention defect hunt first (design §7). No rerun-to-pass
  without a named defect and a fresh retry number. A control
  shave=1 is never quoted as δ_class evidence.
- **`stage FAIL` / gp `***` error, with or without EXIT:0, or
  missing RESULT** → defect stop (decided shave=0 is distinct
  from defect stops; no RESULT = failure even on EXIT:0).
  Route A undecided, not dead; writer fixes the named
  convention, control re-runs under a fresh retry number, then
  C13. No α₀ shopping.
- **EXIT:124** → control itself ate cap600 (retry2 took ~3 s, so
  this is a regression/environment event, not a price): read the
  last `calib j/k` line, name the call, do not raise the cap,
  do not proceed to C13.
- **SIGNAL line / EXIT:137 / EXIT:139 / no EXIT at all** →
  second silent-death class: stop relaunching; audit launch
  discipline (held? gate logged? pid in START?) in agents.md
  same turn; chunking/checkpoint + gate re-price are
  prerequisites for any further GS slot.
- **Heartbeat absent but shave=0/EXIT:0** → defect stop per §3:
  the run bytes were not the heartbeat script; control does not
  gate C13; investigate sha/pin path before any retry.

## Friction footer

- Trouble: the gate that defers this control lives in three
  places with two scopes (diagnosis slot 3 = C13 threshold;
  status_2217 = whole GS rerun deferred; mem audit = 2.5 GiB
  never observed passable, option B proposed) and no single
  launch-ready command: the diagnosis's exact launch shape is
  written for C13 retry1 with `<availMi>` left for main to fill
  and the trap described but not spelled out, so the next main
  run would have had to re-derive the wrapper, the refusal
  semantics, and the A/B switch under time pressure — exactly
  how the dead C13 run got a START line with no pid/avail/memGate.
- Rule: every gated CAS slot gets a launch card before it is
  launchable: one exact copy-paste wrapper that reads
  avail/swapFree/balloon itself, refuses before creating the log
  (name not burned), writes pid/avail/memGate/gp_path/script-sha
  into START, traps TERM/INT/EXIT with last-stage, and carries
  both the gate in force and any Jason-pending gate variant as
  a marked one-line switch — plus the PASS definition and
  decision tree on the same page. Cards state their script sha
  and refuse on mismatch rather than going quietly stale.
- Expected effect: launch-minute work is paste + gate read, not
  wrapper authorship; a refusal, a PASS, and a second death are
  each self-describing from the log/REFUSE line alone; the A→B
  gate decision, if Jason takes it, is a one-line recorded
  amendment instead of a re-derived command.
