# C13 GS death diagnosis — log stops after G0, no RESULT/EXIT

Date: 2026-12-20 (diagnosis ~15:33Z, read-only; no CAS/Lean/git run).
Subject log: `drafts/pari_20261220_c13_gs_shaving.log` (845 B,
sha256 `fbd5df1d36f825e3cfd14b5378e4200442cd160643e69c54f35636f66ff12f19`),
script `drafts/c13_slot_gs.gp` (sha256 in log header
`ab0a6975195347d102e17bb93519bbf17e0bd126dfd813fd99a25fddb7c0a684`,
still current on disk). Control that gated it:
`drafts/pari_20261220_c7_gs_control_retry2.log`, RESULT shave=0
`reason=u0-not-in-span`, EXIT:0, 15:23:59–15:24:02Z.

## 1. What the log proves, and where it stops

```
START c13_gs_shaving 2026-12-20T15:24:11Z cap600 control=retry2 shave=0
ab0a6975…  drafts/c13_slot_gs.gp
  ***   Warning: new stack size = 2000000000 (1907.349 Mbytes).
START c13_slot_gs gp_version=[2, 17, 4] mode=c13
…
stage provenance_pins ms=-25 total_ms=-25
Gminus1 iP2=1 decPinned=1 rankV=32
stage Gminus1_slotv ms=116 total_ms=91
G0 clgpOrder=1 fu=12
stage G0_provenance ms=1496 total_ms=1587
```

File birth 15:24:11.72Z, mtime 15:24:13.49Z. No RESULT, no
`stage FAIL`, no `***` error, no EXIT. No gp/pari/sage/lean process
alive at ~15:33Z — i.e. dead **before** the cap600 expiry
(15:34:11Z), not merely unobserved. Route A is **undecided**; this
log is evidence of nothing about shave (the `shave=0` in the wrapper
START line is the control's value, not a C13 result — do not quote
it as one).

Two header defects against standing rules, which is why this
diagnosis has to be circumstantial: START carries no `pid=`, no
`avail=<n>Mi`/`memGate` figure, and no resolved gp path; and there
is no heartbeat. The script's own `command=` line prints bare `gp`,
so even the binary used is unrecorded.

## 2. The stage after G0: a silent, known-expensive window

Immediately after `stage G0_provenance` the script (main(), after
the G0 block) does, with **no print until the whole stage ends**:

1. build `gens` (15 elements, deg-25 polys) and two F2 `matrank`
   asserts — cheap;
2. **G1a gram calibration**: `j = 1..14` (a0..a13) ×
   `k ∈ {a0, a13, a_j}` = **42 `nfhilbert(nf, gens[j], gens[k], P2)`
   calls** at the dyadic prime P2, where for C13 **e = 25, f = 1,
   deg 25** (decList[1] = [2, 25, 1, 2]). First call is
   `nfhilbert(nf, -1, -1, P2)`. Only on completion does it print
   `G1a calib_calls=42 gram_hilbert_ok=1` + stage line;
3. then G1b (F2 solves + 14 more `nfhilbert` for the −3 check),
   G2, …

So the silent window is exactly G1a, and mtime freezing at
15:24:13.49Z does **not** date the death: with no prints inside the
loop, mtime stays at the G0 flush however long G1a ran. Death time
is only bounded: after ~15:24:13Z, before ~15:33Z (no process) and
before cap expiry 15:34:11Z.

Cost prior for this window is bad, and was on record before launch:

- agents.md (2026-12-19): "C13 v=2 Gram nfhilbert 3600s EXIT:124;
  … **nfhilbert at P2 banned at e>=13**; norm-image Gram mandatory
  at e>=13." C13 has e=25. G1a as written re-enters the banned
  regime — 42 calls instead of a full gram, but the per-call price
  at e=25/deg25 was never measured (design §G1a prices it only by
  "the control run shows nfhilbert at P2 is cheap").
- The control is not a price for C13: C7 is deg 13, e=13, and its
  24 G1a calls took 1714 ms total. agents.md swarm5: "t4 pairing
  24ms vs C13 >600s; small-degree timing gave no warning" —
  calibrate at target degree/ramification. That calibration was
  skipped; G1a *was* the uncalibrated launch.
- Design §8 itself pre-registers: "a timeout inside G1a calibration
  means nfhilbert-at-P2 cost was misjudged — redesign calibration,
  do not raise the cap."

Conclusion of this section: at death the process was almost
certainly inside G1a's `nfhilbert` loop (the only stage that can
consume minutes silently), quite possibly on an early call. Even
had it survived, EXIT:124 inside G1a was a live outcome.

## 3. Death modes: evidence for / against

The single most diagnostic fact: **no EXIT line**. In every sibling
log the wrapper appends `EXIT:<n>` after gp ends *however* gp ends —
control retry1 shows a gp syntax error still yielding `EXIT:0`;
retry2 and the Slot V logs show `EXIT:0`. A wrapper that survives
its gp writes EXIT. Its absence means the wrapper shell died with
(or before) gp, or never got to run the echo.

| mode | for | against | verdict |
|---|---|---|---|
| **Parent-end / process-group kill** (launching run ended, exec session torn down, SIGTERM/SIGKILL to group) | No EXIT (wrapper dead too) — the signature. Precedent ×3 on record: swarm9 C19 exporter silent death at parent end; swarm38 setsid/nohup dead 2/2 at parent run end; swarm42 t14 attempt1. Launch pattern fits: control EXIT 15:24:02Z, script re-pinned 15:24:08Z, C13 launched 15:24:11Z — a fast sequence at what looks like a run's tail, into a stage (§2) priced in minutes-to-never, i.e. exactly the "launch near run end / spawn-and-close around live CAS" shape the main-held rule bans. No pid in START, so no liveness check was possible afterwards. | No direct record of the launching run's end time in the log (that absence is itself the header defect). If main truly held foreground, parent-end requires the run itself to have been cut (cron/agent timeout, restart — swarm39 precedent). | **Most likely.** |
| **OOM kill** (kernel/cgroup) | Machine is small and saturated: MemTotal 7.8 GiB; at diagnosis MemAvailable ≈ 348 MiB, swap 361 MiB used; Slot V retry4 START logged MemAvailable 864808 kB (~0.85 GiB) at 15:17Z, same swarm load. Script sets `parisize` 2 GB (1907 MiB) — over half of total RAM as a stack ceiling — and `nfhilbert` at e=25 is precisely where PARI allocation could spike. No mem gate figure was logged, so launch-under-pressure cannot be excluded; swarm11 rule exists because this already bit. | OOM-killing gp alone leaves the wrapper alive to write `EXIT:137`; absence needs the killer to take the wrapper/group too (possible under cgroup OOM, less so for global OOM which picks the fat process). No corroboration available: `dmesg` not permitted, journal grep for oom/killed 15:20–15:35Z empty, no cgroup `memory.events` readable. Parisize is a virtual ceiling, pages touched only as used — bnfinit/G0 completed in 1.5 s, so the 2 GB was not yet resident at G0. | **Plausible second**, unprovable either way with available logs; indistinguishable from parent-end in this log, and the rerun protocol (§4) defends against both. |
| **PARI stack overflow** (`parisize` exhausted) | The 2 GB warning is in the log; G1a is the first heavy-allocation stage. | The warning is **not** an error: identical line in every successful log (control retry2, both Slot V logs). Real PARI stack exhaustion prints `*** … the PARI stack overflows …` and raises an error, after which the wrapper writes EXIT. Neither present. 2 GB is also generous for deg-25 nfhilbert inputs; if it overflowed, that is a redesign signal, not a silent death. | **Ruled out as silent cause** (would have left an error + EXIT). |
| Timeout cap600 | G1a cost prior (§2) makes 600 s expiry credible had it lived. | Dead with no process at ~15:33Z, before 15:34:11Z expiry; and `timeout` returning 124 still lets the wrapper write `EXIT:124`. | **Ruled out.** |
| Script defect / assert / gp error | — | Would print `stage FAIL …` or `***` error (retry1 pattern) + EXIT. Absent. All asserts through G0 passed. | **Ruled out.** |
| Segfault in gp | nfhilbert is deep C code. | Wrapper would write `EXIT:139`. Absent. | **Ruled out** unless wrapper died simultaneously (= mode 1/2). |
| Still running / hung | Silent G1a looks identical from the log alone. | No gp process at ~15:33Z (ps checked); cap would have expired 15:34:11Z regardless. | **Ruled out. Dead, undecided.** |

Net: `cause=unknown` formally (swarm10: name it or say unknown),
with parent-end/process-group kill first and OOM second; both are
launch-discipline failures, not mathematics. What changes on rerun
is therefore not the cap and not the script's math — it is holding,
memory gate, heartbeat/checkpoint, and a G1a that can no longer
die silently or unboundedly.

## 4. Safe rerun protocol (main-held; cap600 unchanged)

Preconditions, in order. Nothing here is launched by a swarm child;
main launches inside its own run and that run stays open to EXIT.

1. **Do not overwrite the dead log.** It is the death evidence.
   Retry log name: `drafts/pari_20261220_c13_gs_shaving_retry1.log`,
   guarded by `test ! -e` (below). If retry1 also dies, retry2,
   same pattern; each START line names the previous log and
   `cause=unknown(parent-end|OOM)` + what changed (swarm10).
2. **G1a observability edit first (separate writer scope, then
   re-pin).** An identical rerun is not queued: as written, G1a
   can again burn the whole cap with zero output. Minimal,
   semantics-preserving edit to `c13_slot_gs.gp`: print+flush one
   line per calibration call (`calib j=<j> k=<k> lhs=<0/1>
   rhs=<0/1> ms=<n>`) and per G1b −3 call; keep every assert and
   the RESULT shapes byte-identical. Script sha changes ⇒ START
   header re-pins it, and the C7 control is re-run first under the
   edited script (`…c7_gs_control_retry3.log`, `test ! -e` guard,
   cap600) so control and C13 evidence come from the same script
   bytes; update `CONTROL_LOG`/`CONTROL_LOG_SHA` pins from retry3
   before the C13 launch. (Control cost ~3 s; no excuse to skip.)
   If main prefers zero script edits, the fallback is external
   heartbeat only (step 5) — accepted, but then a G1a timeout
   still cannot say which call ate the cap; the edit is strongly
   preferred.
3. **Memory gate (hard).** Required: `MemAvailable ≥ 2.5 GiB`
   (≈ parisize 1907 MiB + bnf/nf working set + margin) read from
   `/proc/meminfo` immediately before launch, logged in START as
   `avail=<n>Mi memGate=pass(>=2560Mi)`. Below gate: **defer**,
   swarm fills with non-CAS work; do not launch and hope (at
   diagnosis avail ≈ 348 MiB — gate would correctly refuse now).
   One heavy CAS at a time; no Lean check concurrently.
4. **Main-held, run-fit priced.** Launch only when the remaining
   run comfortably fits cap600 + verifier/fold time; foreground
   held exec, never `setsid`/`nohup`/`&` (measured dead 2/2).
   Wrapper traps TERM/INT/EXIT and writes
   `EXIT:<128+sig> SIGNAL=<name> stage=<last stage>` on signal
   (swarm10), plain `EXIT:<n>` otherwise — so a second death is
   self-describing. START line carries `pid=`, `avail=`,
   `memGate=`, resolved gp path (`~/miniforge3/envs/sage/bin/gp`,
   echoed, not bare `gp`), script sha256, `cap600`,
   `retryOf=pari_20261220_c13_gs_shaving.log cause=unknown`.
5. **Heartbeat / checkpoint.** With the step-2 edit, per-call
   `calib` lines are the heartbeat (flushed; mtime advances per
   call). Main additionally polls pid + log mtime at least every
   60 s while held: live pid + mtime stale >2 intervals = hung
   inside one `nfhilbert` call, reported as such with the last
   `calib j/k` named — that pair is then the priced unit for
   redesign. Checkpoint: the flushed `calib` lines up to (j,k)
   are resumable evidence of which pairs passed; if a second
   death/timeout occurs, chunking becomes mandatory (step 7) and
   completed (j,k) pairs are skipped on resume only if script
   sha + export/SlotV/control pins all match the checkpoint log
   (never mix across script hashes).
6. **Exact launch shape** (main fills `<availMi>`; guard first):

   ```sh
   cd ~/workspace/goormaghtigh-lean
   test ! -e drafts/pari_20261220_c13_gs_shaving_retry1.log && \
   { echo "START c13_gs_shaving_retry1 $(date -u +%FT%TZ) cap600 pid=$$ avail=<availMi>Mi memGate=pass(>=2560Mi) gp_path=$HOME/miniforge3/envs/sage/bin/gp retryOf=pari_20261220_c13_gs_shaving.log cause=unknown(parent-end|OOM) change=main-held+memgate+per-call-heartbeat";
     sha256sum drafts/c13_slot_gs.gp;
     GS_MODE=c13 timeout 600 ~/miniforge3/envs/sage/bin/gp -q \
       drafts/c13_slot_gs.gp </dev/null;
     echo "EXIT:$?"; } > drafts/pari_20261220_c13_gs_shaving_retry1.log 2>&1
   ```

   (Signal trap per step 4 wraps the same body; `test ! -e` failure
   = stop and report name collision, never `>`-overwrite.)
   Cap stays **600**, unchanged; certify caps untouched; no
   `bnfcertify` (main re-greps script = 0 hits before launch).
7. **Chunk fallback (only if retry1 dies/times out in G1a).**
   Split G1a by j-row into chunks (writer scope: `GS_CHUNK=<j>`
   env selecting one row's 3 calls, same asserts), each chunk
   main-held, own `…_retry1_chunk<j>.log` with `test ! -e` guard,
   each cap600 but cumulative wall reported against the original
   600 s budget; first chunk is j=0 alone as the per-call price
   probe at e=25. A single call exceeding ~120 s ends the
   nfhilbert-calibration route: redesign G1a to a norm-image /
   α0-only calibration (agents.md e>=13 rule) instead of chunking
   further or raising any cap.

## 5. Decision tree on retry1 outcome

- **RESULT shave=1** → δ_class ≤ 8 conditional on unproved
  2-tower finiteness (full conditional sentence, design §7);
  main folds STATUS/plan/README/OBLIGATIONS + delta_class queue
  same turn. Star prime / c / alpha / symbol vector from log.
- **RESULT shave=0** (`u0-not-in-span` | `sign` |
  `all-symbols-plus`) → Route A decided negative for C13; fold
  same turn; no δ_class claim (`dclass_hi=na`).
- **`stage FAIL` / gp error + EXIT** → defect branch per design §7
  table (gram mismatch / φ_v / −3 / G3 closure …): Route A
  undecided, not dead; writer scope fixes convention, control
  re-run, then retry2. No α0 shopping.
- **EXIT:124, last line `calib j=… k=…`** → nfhilbert-at-P2 cost
  misjudged (design §8 pre-registered): do **not** raise cap;
  go to step-7 chunk probe once, else norm-image redesign.
- **EXIT:124, no calib line yet** → first call
  `nfhilbert(-1,-1,P2)` alone ate 600 s: calibration route dead
  as designed; redesign mandatory, no chunking.
- **SIGNAL line / EXIT:137 / again no EXIT** → second silent
  death: stop relaunching; chunking + checkpoint (step 7) and a
  mem-gate raise are prerequisites, and the launch discipline
  (held? gate logged? pid?) is audited in agents.md same turn.
- **Mem gate fails at launch time** → defer; slot stays queued
  with gate stated; swarm fills around it. A deferred slot is a
  correct outcome, not a stall.
- **Control retry3 shave≠0 or FAIL** → abort experiment; C13 not
  run (design §7); convention defect hunt first.

## Friction footer

- Trouble: a cap600 CAS job died silently inside a stage with no
  internal prints, launched (apparently) at a run's tail, with a
  START header missing pid/avail/memGate/gp-path — so parent-end
  vs OOM is undecidable from the log, the exact limbo swarm9/10/11
  rules were written to prevent; and G1a itself re-entered the
  agents.md-banned `nfhilbert`-at-P2 e>=13 regime (C13 e=25,
  prior 3600 s EXIT:124) priced only by the deg-13/e=13 control
  (24 calls, 1.7 s), against the swarm5 target-degree calibration
  rule.
- Rule: no heavy CAS launch without pid+avail+memGate in START,
  main-held with run-fit margin and signal trap, and no silent
  stage longer than ~60 s — per-call flushed heartbeat lines in
  any loop over degree-sensitive calls; a calibration subset that
  uses a banned-at-this-ramification call needs a measured
  per-call price at target e/deg (single-call probe chunk) before
  the full slot, control timing never substitutes.
- Expected effect: next death, if any, names its signal, stage,
  and last completed (j,k) in-log; G1a cost at e=25 becomes a
  measured number instead of a cap-sized gamble; retry1 either
  decides Route A or produces the priced unit for redesign —
  never another undecidable limbo log.
