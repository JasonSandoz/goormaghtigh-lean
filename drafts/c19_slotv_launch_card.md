# C19 Slot V launch card — retry1 after comment-syntax death (SPENT: retry1 landed, see below)

**Update 2026-12-20 ~08:19 PST, same swarm:** while this card
was being written, main landed the §0 comment fix (script
sha256 now
`80bddddf675176a95f240abd99e48b885aecf3a4d694f2990f1f314b65df7e40`)
and ran retry1:
`drafts/pari_20261220_c19_sgen_valuations_retry1.log` carries
`RESULT c19_valuations rankV=33 kerVdim=19 permBlock=1
unitValsZero=1 decPinned=1`, `EXIT:0` — the expected shape,
§4 first branch. This card is therefore spent as a launch
instrument (its retry1 log name is used; the wrapper would
REFUSE log-exists) and stands as the record of the gate/
wrapper/decision tree. Quotable only whole per §4: dec order
+ V pinned, S-unit identification discharged (GRH-conditional
ambient), GS-mirror precondition met behind the C13 chain +
G5 disposition; no shave tested, δ_class still unbounded
unconditionally (GS d ≤ 10 conditional on unproved 2-tower
finiteness, one over honest slack B = 9, kerDimUpper = 7
isoUsed = 1), δ_unit^hi = 0, GRH labels unchanged, σ
untouched. The text below is as written pre-launch.

Date: 2026-12-20 ~08:15 PST, H2 swarm63 9/10. Scope of this
card: this file only. No Lean, no git, no CAS was run to write
it, and writing it launches nothing. Main launches, main-held
foreground, serialised (one heavy CAS at a time, no concurrent
Lean), only when every precondition in §0 holds at the launch
minute.

Sources: `drafts/c19_slot_v_design.md` (spec, numbers, decision
tree — this card makes its §2 runnable and supersedes its bare
command), `drafts/control_retry3_launch_card.md` (wrapper/gate
shape), `drafts/next_slots_after_phirefuse.md` §8 (queue place:
after the C13 chain; own cap/gate, not inherited by analogy).

## 0. State at card-writing, and preconditions

- **First attempt already burned its log name and failed.**
  `drafts/pari_20261220_c19_sgen_valuations.log` (16:15 UTC)
  contains a GP help/defaults dump, syntax errors, and
  `EXIT:0` with **no RESULT line = failure** by the log
  contract. It is never overwritten or deleted; it is the
  defect evidence. Retry1 therefore uses the fresh log name
  `drafts/pari_20261220_c19_sgen_valuations_retry1.log`,
  `test ! -e` guarded, unused at card-writing.
- **Named defect, fix owed before any launch (writer scope,
  not this card):** every comment line in
  `drafts/c19_sgen_valuations.gp` (sha256 at card-writing
  `cf281c05f9843b91323fd778b91d5dd199f768657c7f621f4634bcff9102b27b`)
  begins with a single `\` instead of GP's `\\` (72 lines;
  the landed `drafts/c13_sgen_valuations.gp` has `\\` on all
  36 of its comment lines, 0 single). GP parsed the header
  prose as code, hence the help dump and cascading syntax
  errors; no stage, dec list, or V row in that log is usable
  evidence for anything. The fix is exactly `^\ ` → `\\ `
  on comment lines and nothing else in the same edit unless
  separately audited; the fixed script's new sha256 is
  recorded in the fold-in. The wrapper below refuses the
  defective sha and any remaining single-backslash comment
  line, so retry1 cannot silently re-run the dead bytes —
  but it deliberately does not pin the post-fix sha (unknown
  at card-writing); START records the sha actually run, and
  main confirms it equals the fold-in's recorded fixed sha
  before pasting. Mismatch = stop, re-date this card.
- Queue gate: behind the C13 chain per design §0. At
  card-writing the chain has moved (control retry3 PASS
  shave=0; C13 GS retry1 `EXIT:124`, no RESULT — undecided,
  not a shave result), so main confirms at launch that no
  higher-priority serial CAS slot is live or owed first;
  C19 Slot V does not leapfrog a live heavy CAS.
- Pins unchanged, re-hashed by the wrapper/script, never
  assumed: export `drafts/c19_selmer_export.json` sha256
  `af8a79385febcfdfe73fe8e2eebe74fed14ee5752e2b0828554928c2b70c3286`
  (script asserts it in-run; drift = stop). No `bnfinit(` /
  `bnfcertify(` call anywhere in the script (nf-only:
  `nfinit` + `idealprimedec` + `idealval`; header prose
  mentioning the words is not a call — the wrapper greps for
  the call form).
- Ceiling, whole: Slot V pins dec order / V / ker V and
  discharges (or reroutes) the C19 S-unit identification. It
  tests no shave, proves no δ_class bound, moves no GRH
  label, closes no curve, does not predict the GS outcome,
  and does not discharge the GS mirror's G5 control
  disposition. Honest slack B = 9 (threshold 16 −
  kerDimUpper 7, isoUsed = 1 — quote 7, never bare kerDim 6);
  GS d ≤ 10 only conditional on unproved 2-tower finiteness,
  one over B; δ_unit^hi = 0 already landed; σ/Stoll
  untouched, C19 cond2 stays GRH + iso-labelled regardless.

## 1. Memory gate — exactly one variant in force

The wrapper reads `/proc/meminfo` itself at the launch minute
and refuses **before** creating the log (retry1 name not
burned). `avail=` is `MemAvailable`, never `MemFree`.

- **Variant A (in force unless Jason amends):**
  `MemAvailable ≥ 2560 MiB`, logged in START as
  `memGate=pass(>=2560Mi)`. Rationale: script sets
  `parisize = 2,000,000,000` (1907 MiB) untouched — never
  shrink parisize to fit — so the gate is parisize + working
  set + margin, the same arithmetic as the GS gate. This
  slot does not inherit the GS gate by analogy
  (`next_slots_after_phirefuse.md` §8); it lands on the same
  number from its own parisize. Deferral under A is a correct
  outcome, not a stall.
- **Variant B (only if Jason approves the mem-audit option
  B, recorded who/when in the fold-in):**
  `MemAvailable ≥ 1024 MiB` **and** `SwapFree ≥ 512 MiB`,
  logged as `memGate=pass(>=1024Mi+swapFree>=512Mi)`.
  Everything else unchanged. Never a silent reinterpretation.
- Avail is re-read at the launch minute, never inherited from
  this card (balloon state has swung from ~6.44 GiB held to
  deflation windows within the hour). At card-writing avail
  was ~2016 MiB / SwapFree ~544 MiB: A would refuse, B would
  pass — recorded as state, not as an argument for B.

## 2. Exact wrapper command (main-held; variant A as written)

Preconditions main confirms immediately before pasting: §0
comment fix landed and fixed-script sha matches the fold-in;
one heavy CAS at a time (no gp/sage/lean/lake already
running); no Lean check concurrently; remaining main run
comfortably fits cap300 + fold time; foreground held to EXIT
— never `setsid`/`nohup`, never spawn-and-close around live
CAS. The `&` below is wait-held only: the wrapper shell stays
foreground and `wait`s so the TERM/INT trap can fire while gp
runs; it is not detachment.

Variant B is exactly the three assignment lines marked
`VARIANT` replaced by:

```sh
GATE_MI=1024; SWAP_REQ_MI=512; GATE_LABEL='>=1024Mi+swapFree>=512Mi'   # VARIANT B (Jason-approved only)
```

Nothing else changes between variants; START records the label
actually in force, so the log self-describes its gate.

```sh
cd ~/workspace/goormaghtigh-lean || exit 99
LOG=drafts/pari_20261220_c19_sgen_valuations_retry1.log
SCRIPT=drafts/c19_sgen_valuations.gp
GP="$HOME/miniforge3/envs/sage/bin/gp"
DEFECTIVE_SHA=cf281c05f9843b91323fd778b91d5dd199f768657c7f621f4634bcff9102b27b
GATE_MI=2560; SWAP_REQ_MI=0; GATE_LABEL='>=2560Mi'   # VARIANT A (current)
test ! -e "$LOG" || { echo "REFUSE log-exists $LOG (name collision; stop, never overwrite)"; exit 99; }
test -x "$GP" || { echo "REFUSE gp-not-executable $GP"; exit 99; }
ACTUAL_SHA=$(sha256sum "$SCRIPT" | awk '{print $1}')
[ "$ACTUAL_SHA" != "$DEFECTIVE_SHA" ] || { echo "REFUSE defective-script-sha $ACTUAL_SHA (single-backslash comment fix not landed)"; exit 99; }
[ "$(grep -c '^\\[^\\]' "$SCRIPT")" = 0 ] || { echo "REFUSE single-backslash comment lines remain in $SCRIPT"; exit 99; }
[ "$(grep -cE 'bnf(certify|init)\(' "$SCRIPT")" = 0 ] || { echo "REFUSE bnfinit/bnfcertify call present in $SCRIPT (nf-only slot)"; exit 99; }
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
{ echo "START c19_sgen_valuations_retry1 $(date -u +%FT%TZ) cap300 pid=$$ avail=${AVAIL_MI}Mi swapFree=${SWAP_MI}Mi balloon=${BALLOON_MI}Mi memGate=pass($GATE_LABEL) gp_path=$GP script=$SCRIPT script_sha256=$ACTUAL_SHA retryOf=pari_20261220_c19_sgen_valuations.log change=comment-backslash-fix";
  sha256sum "$SCRIPT" drafts/c19_selmer_export.json; } > "$LOG" 2>&1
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

- Cap is **300 s**, pre-registered in design §2; it does not
  grow by queue pressure. gp by exact path with stdin from
  `/dev/null` (bare `gp` died EXIT:127 at C13 Slot V; a GP
  error without redirected stdin hangs to the cap — and the
  first C19 attempt shows GP happily exits 0 after syntax
  errors, which is why RESULT, not EXIT, is the pass signal).
- START carries wrapper `pid=`, `avail=`, `swapFree=`,
  `balloon=`, `memGate=pass(<label>)`, resolved `gp_path=`,
  script sha256, `cap300`, `retryOf=` + `change=`. The first
  attempt's log has none of this header — that absence is
  part of why this card exists.
- Traps: TERM/INT write `EXIT:<128+sig> SIGNAL=<name>
  stage=<last stage>` and kill gp (child of `timeout`, via
  `pkill -P`) then `timeout`, so no orphan gp holds the log;
  the EXIT trap covers any other wrapper exit before
  `DONE=1`. Plain completion writes `EXIT:<rc>`; `EXIT:124`
  = cap300 timeout (priced outcome, wrapper survived). No
  EXIT line at all = wrapper+child both killed hard
  (SIGKILL/OOM group kill) — report exactly that.
- All refusals (log-exists, defective sha, single-backslash
  lines, bnfinit/bnfcertify call, memGate) exit 99 **before**
  the log is created: retry1 name is not burned, no RESULT is
  implied, main records the REFUSE line in the fold-in.
- While held, main polls pid + log mtime at least every 60 s:
  live pid + mtime stale >2 intervals = hung inside one GP
  call, reported with the last stage named. Expected total
  is well under cap (C13 Slot V landed in <1 s of GP time
  once fixed; deg 37 `nfinit` + 33×52 `idealval` is bigger,
  the ≈113 s `bnfinit` on record is **not** in this slot).

## 3. Expected RESULT (PASS definition)

All of: `EXIT:0`; stages `V0_provenance`, `V1_dec`,
`V2_valuations` in order with no `stage FAIL` and no GP `***`
error; the 33-line `SK[i] p= e= f= norm=` dec list and 33
`Vrow` bit-strings (length 52) present; and the final line
exactly:

```
RESULT c19_valuations rankV=33 kerVdim=19 permBlock=1 unitValsZero=1 decPinned=1
```

Any other RESULT values are a decided off-shape outcome (§4),
not a pass; missing RESULT is failure even on EXIT:0 (the
first attempt's exact shape).

## 4. Decision tree

- **REFUSE memGate (either variant)** → defer; slot stays
  queued with the gate stated; swarm fills with non-CAS work.
  Do not lower the gate, shrink parisize, or launch-and-hope.
- **REFUSE log-exists** → stop, report name collision, never
  overwrite. If retry1 already ran, this card is spent; read
  its outcome from that log.
- **REFUSE defective-sha / single-backslash / bnf-call** →
  the §0 fix is not (fully) landed, or the script drifted:
  writer fixes/audits, fold-in records the new sha, main
  re-confirms before any launch. No launch under stale bytes.
- **Expected RESULT (§3 whole)** → dec order + V pinned,
  S-unit identification discharged (GRH-conditional ambient
  provenance unchanged), GS-mirror precondition met behind
  the C13 chain + G5 disposition (identical-pipeline citation
  or re-owed control; Slot V does not discharge G5). GS
  writer may embed the spec block pinning this log's sha
  (dec list, V bit-strings, coordUnits = coordGens columns
  a0..a18 rank 19 re-asserted from the export — never
  `testLabels`, which skips a29/a34/a37/a40/a43..a51 — gram
  39×39); mirror runs only as its own later slot, cap600,
  own log. Quotable only whole, e.g. design §4's form with
  B = 9 / kerDimUpper = 7, finiteness status, and
  GS-still-owed in the same sentence. STATUS/OBLIGATIONS +
  `delta_class_queue_v3.md` C19 row updated in the swarm
  that lands the RESULT.
- **`kerVdim > 19`** (extra ker V directions; script prints
  the basis verbatim) → stop; extra vectors are computed
  Cl[2]-dual candidates — re-derive δ_class accounting and
  candidate count before any (★)/GS quote (enumerate the
  affine candidate coset only if dimension ≤ 10, else stop
  and report; never sample). No GS on the expected-space
  script; the at-most-one-candidate arithmetic is void.
- **`permBlock=0` or `unitValsZero=0` or `|S_K| ≠ 33` or dec
  types ≠ design §1** (`stage FAIL` at V1, or off-shape
  RESULT) → ambient-shape defect. S-unit identification not
  discharged; it reroutes to the 52-column fallback
  δ_S-unit ≤ 52 − rank φ_52, quoted until resolved. The φ
  δ_unit = 0 landing is not impeached (a0..a18 only), but no
  GS consumer may use the ambient until the defect is
  diagnosed against the exporter
  (`drafts/c19_exporter_port.gp`). Do not patch coefficients
  by hand, do not patch expectations in-run.
- **`stage FAIL` / GP `***` error / missing RESULT, any
  EXIT** → defect stop, failure recorded as such (decided
  off-shape RESULT above is distinct from defect stops).
  Writer fixes the named defect, fresh retry number, this
  card re-dated with the new sha. A second comment-syntax
  death means the §0 fix audit failed — say so, don't just
  retry.
- **EXIT:124** → cap300 ate the slot: for an nf-only deg-37
  computation this is a defect/environment signal, not a
  sizing problem. Read the last stage, name the call, do not
  raise the cap silently; a larger cap is a fresh
  pre-registered decision.
- **SIGNAL line / EXIT:137 / EXIT:139 / no EXIT at all** →
  silent-death class: stop relaunching; audit launch
  discipline (held? gate logged? pid in START?) in agents.md
  same turn before any further CAS slot.

Non-authorisations: no certify run at C19 (Jason
machine-commitment decision, not a plan at deg 37); no Route
B slot (relation shave c ≥ 4, no mechanism); no GS run before
this slot lands as expected and the control disposition is
written; nothing committed/pushed/submitted without Jason
approval.

## Friction footer

- Trouble: the first C19 Slot V attempt was launched off the
  design sheet's bare command before any launch card existed,
  and died on a defect no audit caught — single-`\` comment
  lines transcribed from a template whose landed original
  uses `\\` — producing a 68 KB help dump, `EXIT:0`, no
  RESULT, no START header, and a burned log name. Every
  safeguard that would have caught it cheaply (script-sha
  refusal, comment-syntax grep, pid/avail/memGate header,
  RESULT-or-failure stated at the launch site) lived in
  other slots' cards, not in a C19 card, because the design
  sheet's §2 command looked launch-ready.
- Rule: no CAS slot launches off a design sheet's command;
  every slot gets its launch card first — one exact wrapper
  that refuses before creating the log (name unburned) on
  log-exists / defective-or-stale script sha / known defect
  greps / mem gate read at the launch minute, writes
  pid/avail/swapFree/balloon/memGate/gp_path/script-sha into
  START, traps TERM/INT/EXIT with last stage, and carries
  the expected RESULT + decision tree on the same page.
  Transcribed scripts are diffed against their landed
  template for syntax-bearing bytes (comment markers,
  continuations), not just constants.
- Expected effect: retry1 either lands the expected
  `rankV=33 kerVdim=19 permBlock=1 unitValsZero=1
  decPinned=1` against a self-describing log (GS-mirror
  precondition, no label moves), or fails as a named
  refusal/defect/off-shape outcome that cannot be misread
  as success — and no future slot repeats the
  EXIT:0-without-RESULT death under a fresh name.
