# swarm80 4/10 — exact edits a–e to t9 R4b launch card (do not apply here)

Scope: ONLY this file. NO Lean/git/heavy CAS/dispatch. This sheet
specifies edits to `drafts/t9_r4b_launch_exact.md`; it does **not**
apply them. Main applies (or explicitly rejects on-card) in the
integration turn, per `drafts/swarm79_r4b_ready.md` gate 1 / friction
rule, itself restating `drafts/swarm78_r4b_dispatch.md` §3 a–e.

## Baseline verified at writing (2026-12-21 ~08:46 PST)

- Card sha256 `0e4d253b31b9e6c120bd6e873cfe5d849fc96fb9de4ae95448a7d88e800a42b6`
  — still byte-identical to swarm78/79 audit; none of a–e applied.
  Line numbers below are this version's.
- `drafts/certify_one.gp` sha256
  `ed07a4fea721608df320d55e592ce222283a21472e1f3232ca6bb16d6fb49df8`
  (author-recomputed; matches card/swarm78/79).
- `drafts/pari_20261221_t9_certify_diag2.log` absent — fresh-name
  check (b) would pass now; re-checked in-code at launch anyway.
- Gate B at writing: MemAvailable 536,556 kB (~524 MiB) **< 1024 MiB
  ✗**; SwapFree 942,576 kB (~920 MiB) ≥ 512 MiB ✓. **Do not launch
  on this reading**; edits below do not change that — a fresh
  launch-minute pass (swarm79 gate 2) is still required after them.

## How to apply

Edits a–d all land in the one shell block (card lines 52–64) plus
two one-line prose anchors (lines 29, 48–49). Apply the
**consolidated replacement block** in §F once — do not apply a–d as
four sequential patches to overlapping lines. Edit e is prose-only
(lines 13–14 and 87–91). Nothing else on the card changes:
authorization, differing-discipline, cap600, command
`T=9 MODE=diag /usr/bin/time -v timeout 600 gp -q drafts/certify_one.gp`,
acceptance bundle, and friction footer all stand as written.

## a. Gate enforced in code (card lines 55–56, 59)

Delete: the eyeball `awk '/MemAvailable|SwapFree/{print}'` line, the
`# GATE B+D: launch only if …` comment-as-guard, and the literal
`memGate=pass(>=1024Mi,>=512Mi)` header (line 59) — pasted below
gate it launches anyway and forges the pass evidence pick 4 exists
to collect.

Replace with (in §F): one snapshot read of both values from a
single `/proc/meminfo` pass into `AVAIL_KB`/`SWAP_KB`; numeric
sanity check; `test`-equivalent abort below 1,048,576 / 524,288 kB
echoing actual readings + `memGate=fail(…)` + `verdict=ABORT-below-gate`
to stderr; on pass, the log header carries the **actual** readings,
both thresholds, and `memGate=pass` as a computed verdict, never a
literal. A below-gate abort does **not** create/consume `$LOG`
(record = the echoed line main folds; the fresh name stays usable
for the deflation-window retry — creating a fail log would make
edit (b) block every retry under that name).

## b. Fresh-log / no truncation (card lines 58–59)

Insert before any `> $LOG`: existence abort
(`if [ -e "$LOG" ]; then echo "ABORT log exists …" >&2; exit 1; fi`),
and create the header under `set -C` (noclobber) so the
check→create race also fails instead of truncating. `>>` appends
after creation are unaffected. This protects a first attempt's
expiry log from a re-paste, not just the 2026-12-19 log.

## c. Pin enforced, full sha (card lines 48–49, 54)

Prose lines 48–49: replace truncated `ed07a4fe…49df8` with the full
`ed07a4fea721608df320d55e592ce222283a21472e1f3232ca6bb16d6fb49df8`
and "(verify before launch; mismatch = stop)" with
"(snippet aborts on mismatch; mismatch = stop, do not re-pin
in-slot)".
Snippet line 54: delete eyeball `sha256sum … # must start ed07a4fe`;
replace with `PIN=…` / `ACTUAL=$(sha256sum … | awk '{print $1}')`
comparison aborting (echoing expected vs actual) on mismatch,
**before** gate read and before `$LOG` creation. Header logs
`script_sha256=$ACTUAL` so the bundle proves which script ran.

## d. Heartbeat/trap (card line 29, snippet line 60)

Take the trap branch of swarm78 §3d (not the waiver branch — trap
is three lines, waiver needs a recorded main decision; trap is
strictly more evidence for the same slot):

- Prose line 29 replace
  `3. Heartbeat timestamps in the wrapper log (start/end wall clock).`
  with
  `3. Heartbeat: start/end wall clock in the log, an INT/TERM trap
     appending an interrupted-EXIT line, and the passing-p stream
     itself as progress evidence (no periodic wrapper heartbeat).`
- Snippet: after header creation, before `gp`,
  `trap 'echo "EXIT:interrupted end=$(date -Is)" >> "$LOG"; exit 130' INT TERM`;
  after `gp`, capture `RC=$?` **first**, then `trap - INT TERM`,
  then the normal `EXIT:$RC` line — so exactly one EXIT line lands
  on either path. Whole block runs in a subshell `( … )` so
  `exit`/`trap`/`set -C` cannot kill or pollute main's shell, and
  the block ends `exit "$RC"` after the grep bundle so an expiry
  (124) is not masked by a succeeding `sha256sum`.
- Honest limit, state on card if main wants it verbatim: trap does
  not survive SIGKILL/power loss; passing-p tail + absence of EXIT
  is the evidence then. Not a reason to waive the trap.

## e. cert=1 reading pre-registered (card lines 13–14, 87–91)

Reconciles card with STATUS "diagnostic only, changes no GRH label
by itself" (swarm78 §3e: "δ_class half paid" understates —
`diag` is full `bnfcertify(bnf)`, cert=1 ⇒ class+units, δ=0;
"GRH label shrinks" overstates the in-slot effect).

Replace lines 13–14
`extended/escalated in-slot. Pays no field alone (t9 slack B=2,`
`cond1/σ repair owed regardless); buys pricing evidence only.`
with
`extended/escalated in-slot. Diagnostic only: changes no GRH label`
`by itself (t9 slack B=2, cond1/σ repair owed regardless); buys`
`pricing evidence, plus the pre-registered cert=1 reading below.`

Replace lines 87–91 (the **Reading** bullet) with:

```md
- **Reading (pre-registered):** cert=1 + verifier bundle ⇒ main
  folds t9 δ=0 (class + units, full `bnfcertify`) into
  STATUS/plan/README/OBLIGATIONS/status sheet **same turn**; until
  that fold lands, t9 stays quoted GRH-labelled everywhere — the
  RESULT line alone changes no label. cond1 defect untouched
  either way. Expiry (EXIT:124) ⇒ recorded timeout, t9 stays
  GRH-conditional, rate/RSS price the next ask; no
  auto-escalation, R4d stays held until R4b reports.
```

## F. Consolidated replacement for card lines 52–64 (a–d together)

Replace the entire fenced block, fence included, with:

```sh
(
cd ~/workspace/goormaghtigh-lean || exit 1
export PATH=$HOME/miniforge3/envs/sage/bin:$PATH
LOG=drafts/pari_20261221_t9_certify_diag2.log
# (b) fresh log: never truncate an existing attempt
if [ -e "$LOG" ]; then echo "ABORT log exists: $LOG (bump name on card, do not delete)" >&2; exit 1; fi
# (c) script pin: abort on mismatch vs full sha
PIN=ed07a4fea721608df320d55e592ce222283a21472e1f3232ca6bb16d6fb49df8
ACTUAL=$(sha256sum drafts/certify_one.gp | awk '{print $1}')
if [ "$ACTUAL" != "$PIN" ]; then echo "ABORT pin mismatch expected=$PIN actual=$ACTUAL" >&2; exit 1; fi
# (a) gate B enforced: one snapshot, abort-and-record below either
read -r AVAIL_KB SWAP_KB <<EOF
$(awk '/^MemAvailable:/{a=$2} /^SwapFree:/{s=$2} END{print a, s}' /proc/meminfo)
EOF
case "$AVAIL_KB$SWAP_KB" in *[!0-9]*|'') echo "ABORT gate unreadable avail_kB=$AVAIL_KB swapFree_kB=$SWAP_KB" >&2; exit 1;; esac
if [ "$AVAIL_KB" -lt 1048576 ] || [ "$SWAP_KB" -lt 524288 ]; then
  echo "gateB avail_kB=$AVAIL_KB swapFree_kB=$SWAP_KB memGate=fail(>=1048576kB,>=524288kB) verdict=ABORT-below-gate at=$(date -Is)" >&2
  exit 1
fi
set -C
printf 'gateB avail_kB=%s swapFree_kB=%s memGate=pass(>=1048576kB,>=524288kB) script_sha256=%s start=%s\n' \
  "$AVAIL_KB" "$SWAP_KB" "$ACTUAL" "$(date -Is)" > "$LOG" || exit 1
# (d) heartbeat/trap: exactly one EXIT line on either path
trap 'echo "EXIT:interrupted end=$(date -Is)" >> "$LOG"; exit 130' INT TERM
T=9 MODE=diag /usr/bin/time -v timeout 600 gp -q drafts/certify_one.gp >> "$LOG" 2>&1
RC=$?
trap - INT TERM
echo "EXIT:$RC end=$(date -Is)" >> "$LOG"
grep -E "gateB|START|stage|PHASE|RESULT|EXIT|Maximum resident" "$LOG"
grep "passing p" "$LOG" | tail -1; grep -c "passing p" "$LOG"
sha256sum "$LOG"
exit "$RC"
)
```

Notes for main applying §F (not card text): snippet is POSIX-sh
clean except `set -C`/trap semantics are bash-and-sh both fine;
`read … <<EOF` snapshot avoids reading MemAvailable and SwapFree
seconds apart; gate-fail and pin-fail exits create no log (retry
keeps the name), log-exists exit preserves the prior attempt.
Author syntax-checked §F as extracted (`bash -n` and `sh -n` both
pass); main re-checks after pasting. This agent did not run it
(running it above gate would launch the CAS; below gate it would
still be a launch attempt, out of scope).

## After a–e: what still gates launch (unchanged, swarm79)

1. Fresh gate-B pass at launch minute (≥1024 MiB MemAvailable and
   ≥512 MiB SwapFree, logged by §F itself; thresholds never
   lowered in-slot). Failing at this writing (above).
2. Launch-minute exclusivity re-confirm: main-held, one heavy CAS
   at a time, R4b before t15 B, Sage-env `gp` via PATH (in §F).
3. Same-slot acceptance bundle as card already states (EXIT +
   log-as-export + sha + gate line + peak RSS + last passing-p;
   verifier greps + rate vs 2026-12-19 baseline 12,502,027 /
   47,685,028 = 26.22%, ~2,289s Phase-1 linear floor).
4. GHA lane unchanged: not dispatchable (no wrapper, workflow
   cannot pass env/cap600, push needs fresh Jason approval);
   queue item 4 should read blocked, per swarm79.

## Friction footer

- Trouble: third consecutive swarm (78 audit → 79 readiness → 80
  this sheet) spending agents re-deriving the same five fixes
  because the card's sha never moved; each re-derivation is cheap
  but the slot it guards (cap600, gate-contended) is not, and gate
  B has now closed again (~524 MiB) while the fixes sat unapplied.
- Rule (restated, now with a checkable trigger): main's integration
  turn that folds a dispatch audit either applies its fixes to the
  card — card sha changes, audit cited on-card — or records
  rejection on-card; if card sha equals the audited sha at next
  swarm, that swarm's only R4b output is this exact-edit sheet,
  not another readiness verdict.
- Expected effect: next readiness check is `sha256sum` + one
  `/proc/meminfo` read; launch happens at the first gate-B window
  instead of after another audit cycle.
- Guessed: nothing in pins/readings (author-measured above);
  §F snippet syntax-checked (`bash -n`/`sh -n` pass) but unexecuted
  by design; trap exit code 130 for both INT/TERM is a
  convention choice main may split (143 TERM) without affecting
  acceptance, which keys on EXIT line presence + RESULT/RSS/rate.
