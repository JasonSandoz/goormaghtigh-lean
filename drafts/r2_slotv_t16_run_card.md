# R2 Slot V t16 — gated run card (exact, main-held launch)

Date: 2026-12-21, H2 swarm73 10/10. Scope of this card: this
file only. No Lean, no git, no CAS was run to write it, and
writing it launches nothing. Launch is main-agent only,
main-held foreground, serialised (one heavy CAS at a time, no
concurrent Lean check), only when every gate in §1 holds at
the launch minute. Nothing committed/pushed/submitted without
Jason approval.

Sources: `drafts/slotv_t16_launch_card.md` (wrapper/gate/
decision tree — this card is its post-script-landing exact
run form and pins the landed script sha), `drafts/t16_slot_v_design.md`
(field numbers/stages), `drafts/delta_class_alternatives_after_routeA.md`
§2 R2 (coord-0 contingency, queue order t16 → t15 → t10),
`drafts/t16_sgen_valuations.gp` (landed script, read not run).

Dead routes, binding on this card: Route A (u0 line) is dead
at every t, R3 immunity is dead as a weakening
(immunity ⟺ δ_class = 0), R5 is dead. Do not restaff any of
them off this slot, and do not revive the design sheet's
(0,2)/(1,1) GS combos. R2 is the only route this run serves.

## 0. Identity — script, export, log (all pinned, re-hashed)

- Script: `drafts/t16_sgen_valuations.gp`, 191 lines,
  sha256
  `ac991143332021ec9f9724f4e47bfeec78d80bf73314149e423fbc972e2abb30`
  (re-hashed at card-writing; status_2217 records the same
  `ac991143…`, WRITTEN NOT RUN). Any other sha = stop,
  re-date this card; never launch unaudited bytes.
- Export: `drafts/t16_selmer_fast_v3.json`, sha256
  `dc65c5c4fe9f9ca309f719a1c59afaf7f5806b2c76dac3cd864b2ff0e28bbe3a`,
  asserted in-script at runtime (externstr sha256sum) and by
  the wrapper before launch. Drift = stop.
- Log: `drafts/pari_20261220_t16_sgen_valuations.log` —
  name frozen as pre-registered (date in the name is the
  pre-registration date, not the run date), absent at
  card-writing, `test ! -e` guarded, never overwritten,
  never renamed to dodge a collision.
- Script contract (wrapper greps what it can; main confirms
  the rest before pasting): nf-only (`nfinit` +
  `idealprimedec` + `idealval`; zero `bnfinit(`/`bnfcertify(`
  calls); GP comments `\\`, zero single-backslash comment
  lines; `default(parisize, 2000000000);` pinned — never
  shrink parisize to fit memory; a0..a55 coeffs embedded
  verbatim from export `ambientGeneratorCoeffs`, a0 = −1 and
  a16 = x^16/2 asserted; stages `V0_provenance` / `V1_dec` /
  `V2_valuations` in order; on any deviation from expected
  shape, ker V basis columns printed verbatim as bit strings
  (`kerV[k] bits=…`) before the RESULT.
- Field pins (asserted in-script, never assumed): t = 16,
  deg 31, signature (1,15), thr 13, kerDim 3, kerDimUpper 5
  (isoUsed = 2 — quote 5, never bare 3), **honest slack
  B = 8** (export `slack = 10` is nominal; quoting 10 fakes
  two units), ambientDim 56, expected |S_K| = 40 derived
  (1 above 2, e = 31, f = 1; 39 odd). δ_unit^hi = 0 already
  landed (`drafts/delta_unit_legendre_t16_20261220.log`).
  clgpOrder 1 / fuCount 15 are GRH-conditional export
  values, never recomputed or quoted as certified here.
- Pre-registered expectation (the point of the card):
  ker V = span{a0..a15} (16-dim, a16..a55 block a 40×40
  permutation), units inject dyadically, so the coord-0 set
  {α ∈ ker V : coord_{P2}(α) = 0} = {1} and **s = 0**.
  That is the expected outcome: S-unit identification landed
  + dec order pinned, **not a failure, not a near-miss**.
  The only paying surprise is ker V ⊋ span{a0..a15} (§4).
- Ceiling, whole: this slot pins dec order / V / ker V and
  discharges (or reroutes) the t16 S-unit identification.
  Expected s = 0 pays nothing toward δ_class ≤ 8 (B = 8,
  d_GS = 10 conditional, s-needed = 2). Even a paying
  surprise leaves any GS number **conditional on unproved
  2-tower finiteness** (hypothesis in the same sentence as
  any quote; root disc ≈ 138.01). No GRH label moves, no
  curve closes, σ/Stoll untouched (t16 cond2 still owed
  behind the iso gate, a separate slot), B1/B2a provisional
  stands.

## 1. Gates — all read at the launch minute, none inherited

Main confirms immediately before pasting, in this order:

1. Script sha = §0 pin and export sha = §0 pin (wrapper
   re-checks both; mismatch refuses pre-log).
2. Exclusivity: no gp/sage/lean/lake already running; one
   heavy CAS at a time; no Lean check concurrently; no
   higher-priority serial CAS slot live or owed first
   (R2 order: t16 first among remaining fields; this slot
   does not leapfrog). Remaining main run comfortably fits
   cap300 + fold time, foreground held to EXIT — never
   `setsid`/`nohup`, never spawn-and-close around live CAS.
3. Memory gate, exactly one variant in force. The wrapper
   reads `/proc/meminfo` itself at the launch minute and
   refuses **before** creating the log (log name not
   burned). `avail=` is `MemAvailable`, never `MemFree`.
   - **Variant A (in force unless Jason amends):**
     `MemAvailable ≥ 2560 MiB`, logged in START as
     `memGate=pass(>=2560Mi)`. Arithmetic: parisize
     2,000,000,000 B (1907 MiB) untouched, so gate =
     parisize + working set + margin. Deferral under A is
     a correct outcome, not a stall.
   - **Variant B (only if Jason approves, recorded who/when
     in the fold-in):** `MemAvailable ≥ 1024 MiB` **and**
     `SwapFree ≥ 512 MiB`, logged as
     `memGate=pass(>=1024Mi+swapFree>=512Mi)`. Everything
     else unchanged. Never a silent reinterpretation.
   - Avail is re-read at the launch minute, never inherited
     from this card or any status snapshot. If the gate
     refuses: slot stays queued with the gate stated, swarm
     fills with non-CAS work. Do not lower the gate, shrink
     parisize, or launch-and-hope.
4. Cap frozen: **300 s**, pre-registered (R2 cap 300s each).
   It does not grow by queue pressure, by a near-miss, or
   in-run. A larger cap is a fresh pre-registered decision
   on a re-dated card, never an edit mid-flight.

## 2. Exact wrapper command (main-held; variant A as written)

Variant B is exactly the three assignment lines marked
`VARIANT` replaced by:

```sh
GATE_MI=1024; SWAP_REQ_MI=512; GATE_LABEL='>=1024Mi+swapFree>=512Mi'   # VARIANT B (Jason-approved only)
```

Nothing else changes between variants; START records the
label actually in force, so the log self-describes its gate.
The `&` below is wait-held only: the wrapper shell stays
foreground and `wait`s so the TERM/INT trap can fire while
gp runs; it is not detachment.

```sh
cd ~/workspace/goormaghtigh-lean || exit 99
LOG=drafts/pari_20261220_t16_sgen_valuations.log
SCRIPT=drafts/t16_sgen_valuations.gp
SCRIPT_SHA=ac991143332021ec9f9724f4e47bfeec78d80bf73314149e423fbc972e2abb30
EXPORT=drafts/t16_selmer_fast_v3.json
EXPORT_SHA=dc65c5c4fe9f9ca309f719a1c59afaf7f5806b2c76dac3cd864b2ff0e28bbe3a
GP="$HOME/miniforge3/envs/sage/bin/gp"
GATE_MI=2560; SWAP_REQ_MI=0; GATE_LABEL='>=2560Mi'   # VARIANT A (current)
test ! -e "$LOG" || { echo "REFUSE log-exists $LOG (name collision; stop, never overwrite)"; exit 99; }
test -f "$SCRIPT" || { echo "REFUSE script-missing $SCRIPT (log not created)"; exit 99; }
test -x "$GP" || { echo "REFUSE gp-not-executable $GP"; exit 99; }
[ "$(sha256sum "$SCRIPT" | awk '{print $1}')" = "$SCRIPT_SHA" ] || { echo "REFUSE script-sha-drift $SCRIPT (stop, re-date card)"; exit 99; }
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

Shape notes, so it is not "simplified" later:

- gp by exact path with stdin from `/dev/null` (bare `gp`
  died EXIT:127 at C13 Slot V; a GP error without redirected
  stdin hangs to the cap; GP exits 0 after syntax errors,
  which is why RESULT, not EXIT, is the pass signal).
- START carries wrapper `pid=`, `avail=`, `swapFree=`,
  `balloon=`, `memGate=pass(<label>)`, resolved `gp_path=`,
  script + export sha256, `cap300`, and
  `expected=kerVdim16-s0`, so the log self-describes the
  pre-registration it is scored against. The script also
  prints its own `START t16_sgen_valuations gp_version=…`
  line; both START lines are expected, wrapper first.
- Heartbeat: the script prints `heartbeat V0_start`,
  `heartbeat V1_start`, `heartbeat V2_start`, then
  `heartbeat V2_row_<i>_of_40` per valuation row, each with
  `total_ms=`; stages print `stage <name> ms=… total_ms=…`.
  While held, main polls pid + log mtime at least every
  60 s: live pid + mtime stale >2 intervals = hung inside
  one GP call, reported with the last stage/heartbeat named.
  Expected total is well under cap (C13/C19 Slot V landed in
  seconds of GP time once fixed; deg 31 `nfinit` + 40×56
  `idealval` is the same class; no `bnfinit` in this slot).
- Traps: TERM/INT write `EXIT:<128+sig> SIGNAL=<name>
  stage=<last stage>` and kill gp (child of `timeout`, via
  `pkill -P`) then `timeout`, so no orphan gp holds the log;
  the EXIT trap covers any other wrapper exit before
  `DONE=1`. Plain completion writes `EXIT:<rc>`;
  `EXIT:124` = cap300 timeout (priced outcome, wrapper
  survived). No EXIT line at all = wrapper+child both
  killed hard (SIGKILL/OOM group kill) — report exactly
  that.
- All refusals exit 99 **before** the log is created: log
  name not burned, no RESULT implied, main records the
  REFUSE line verbatim in the fold-in.

## 3. RESULT / EXIT parsing — PASS definition

Parse from the log, never from the wrapper's exit code alone:

```sh
grep -E '^(START|RESULT|stage FAIL|EXIT)' drafts/pari_20261220_t16_sgen_valuations.log
grep -c '^SK\[' drafts/pari_20261220_t16_sgen_valuations.log   # expect 40
grep -c '^Vrow ' drafts/pari_20261220_t16_sgen_valuations.log  # expect 40
grep -c '^\*\*\*' drafts/pari_20261220_t16_sgen_valuations.log # expect 0
```

PASS is all of: `EXIT:0`; stages `V0_provenance`, `V1_dec`,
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
Any other RESULT values are a decided off-shape outcome
(§4), not a pass; missing RESULT is failure even on EXIT:0.
EXIT codes: 99 = REFUSE (pre-log, nothing ran); 0 + exact
RESULT above = pass; 0 without RESULT = defect stop;
124 = cap300 timeout; 128+sig with `SIGNAL=` = trapped
signal; 137/139 or no EXIT line = silent-death class.

## 4. What pass / fail proves re δ_class coord-0

Three outcome classes, never blurred: **REFUSE** (pre-log,
nothing ran, name unburned), **decided** (RESULT present,
scored against §0), **defect stop** (stage FAIL / GP error /
missing RESULT / timeout / silent death — failure or
undecided, never a datum about ker V, s, or δ_class).

- **Expected RESULT (§3 whole)** → proves: dec order + V
  pinned as artefacts; ker V = span{a0..a15} exactly
  (rankV = 40, permBlock = 1, unitValsZero = 1), so the
  coord-0 set is {1} and the R2 coord-0 shave at t16 is
  **s = 0, decided** — no coord-0 witness exists in the
  computed ambient, and none can be exhibited from it.
  S-unit identification discharged (GRH-conditional ambient
  provenance unchanged), so δ_unit^hi = 0 and any future
  δ_class half may be summed in one claim. It does **not**
  prove δ_class ≤ 8, does not move d_GS = 10 (conditional
  on unproved 2-tower finiteness) toward B = 8, does not
  de-condition σ, and does not move any GRH label. t16
  δ_class then rests on certify (Jason-gated, R4) or new
  mathematics (R6); no GS slot is staffed off this result.
  Quotable only whole, with honest B = 8 (kerDimUpper = 5,
  isoUsed = 2) and δ_unit^hi = 0's φ RESULT cited.
- **`kerVdim > 16`** (ker V ⊋ units — the only paying
  surprise; script prints the basis verbatim) → decided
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
  V1, or off-shape RESULT) → ambient-shape defect: proves
  nothing about coord-0 or δ_class. S-unit identification
  not discharged; it reroutes to the 56-column fallback
  δ_S-unit ≤ 56 − rank φ_56, quoted until resolved. The φ
  δ_unit = 0 landing is not impeached (a0..a15 only), but
  no consumer may use the ambient until the defect is
  diagnosed against the exporter. Do not patch coefficients
  by hand, do not patch expectations in-run.
- **REFUSE / defect stop / timeout / silent death** →
  proves nothing about ker V, s, or δ_class; §5 governs.

## 5. Stop conditions — no retry, no cap extension, in-run

- **REFUSE memGate (either variant)** → defer; slot stays
  queued with the gate stated. Do not lower the gate,
  shrink parisize, or launch-and-hope.
- **REFUSE log-exists** → stop, report name collision, never
  overwrite or rename around it. If the log already ran,
  this card is spent; read its outcome from that log.
- **REFUSE script-sha-drift / script-missing / export drift
  / single-backslash / bnf-call / parisize-unpinned** →
  bytes drifted or contract broken: writer fixes/audits,
  fold-in records the new sha, this card is re-dated with
  it, main re-confirms before any launch. No launch under
  stale or unaudited bytes.
- **`stage FAIL` / GP `***` error / missing RESULT, any
  EXIT** → defect stop, failure recorded as such. Writer
  fixes the named defect, fresh retry number, card re-dated
  with the new sha. A comment-syntax death means the §0
  audit failed — say so, don't just retry. No same-bytes
  rerun: a rerun needs a named changed input or it is not
  staffed.
- **EXIT:124** → cap300 ate the slot: for an nf-only deg-31
  computation this is a defect/environment signal, not a
  sizing problem. Read the last stage/heartbeat, name the
  call, do not raise the cap silently; a larger cap is a
  fresh pre-registered decision (Jason machine-commitment
  class), never queue pressure.
- **SIGNAL line / EXIT:137 / EXIT:139 / no EXIT at all** →
  silent-death class: stop relaunching; audit launch
  discipline (held? gate logged? pid in START?) in
  agents.md same turn before any further CAS slot.
- Non-authorisations, whole: no certify run at t16 (Jason
  decision, R4); no GS run off the expected s = 0 result;
  no Route A / R3 / R5 revival and no (0,2)/(1,1) revival
  without kerVdim > 16 evidence plus re-derived accounting;
  no coord-0 enumeration inside this slot (separate slot,
  §4); nothing committed/pushed/submitted without Jason
  approval.

## 6. Post-run bookkeeping (same swarm that lands the RESULT)

- Quote the RESULT line and EXIT line verbatim, with the
  log path, script sha from START, gate variant + avail
  from START, and wall time. Decided s = 0 is recorded in
  writing as identification landed, not as a near-miss.
- Update STATUS/OBLIGATIONS + queue v3 t16 row; R2 order
  advances to t15 (its own card/script, constants redone,
  none transplanted). GRH labels unchanged; honest B = 8
  wherever t16 slack is quoted.
- Any REFUSE/defect outcome is folded in with its verbatim
  line and named next owner (writer fix / gate deferral /
  Jason decision); the slot is never reported as "ran"
  unless START + EXIT are both in the log.

## Friction footer

- Trouble: t16 Slot V has been "next" since swarm54, its
  script landed written-not-run under a launch card written
  before the script existed, and its expected outcome
  (s = 0) reads like failure if not pre-registered — the
  exact shape that invites a launch off a design sheet, a
  burned log name, EXIT:0 with no RESULT, a quiet gate trim
  under memory pressure, or a same-bytes rerun to "get" a
  paying shave that the pre-registration says is not there.
  Route A/R3/R5 deaths compound it: a disappointed s = 0
  invites restaffing a dead route to keep moving.
- Rule: one exact run card per slot, written after the
  script lands, pinning script path + full sha256 + export
  sha + frozen log name; one wrapper that refuses pre-log
  (name unburned) on log-exists / sha drift / known defect
  greps / unpinned parisize / mem gate read at the launch
  minute; cap frozen in the card; START self-describes
  pid/avail/swapFree/balloon/memGate/gp_path/shas/expected;
  heartbeat + stage lines named so a hang is localised;
  RESULT/EXIT parsing and the REFUSE/decided/defect-stop
  decision tree on the same page, with what pass/fail
  proves about δ_class coord-0 stated before the run.
- Expected effect: the slot either lands
  `rankV=40 kerVdim=16 permBlock=1 unitValsZero=1
  decPinned=1` against a self-describing log (S-unit
  identification + dec order pinned, coord-0 s = 0 decided
  in writing, R2 advances to t15), or evidences ker V ⊋
  units and forces the accounting re-derivation before any
  coord-0 design, or fails as a named refusal/defect that
  cannot be misread as success or as δ_class evidence — and
  no memory state, queue pressure, or dead route talks the
  gate, cap, or pre-registration down.
