# In-run heavy CAS protocol — main-held slot vs 5-min cron (swarm38 8/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. Protocol for
main to adopt/apply; it changes no rule by itself. Canonical rules
remain `agents.md` Brief checklist item 6 (setsid background CAS,
avail-computed memGate, heartbeat, trap EXIT; swarm37) and the
Lean check rule (serialized, main only). This sheet answers the
gap those rules leave: when should heavy CAS instead be **held
in-run by main** (foreground, main waits on it), how does that
fit a 5-minute keep-working cron that can overlap itself, and
what happens when the job's cap exceeds what one run can hold?

## 0. Why in-run at all (measured failure it fixes)

- swarm37: t12 diag v7 N5700 pid=857206, START 11:59:48Z, last
  write 12:06:38Z, no RESULT, no EXIT, process absent 12:07Z —
  a backgrounded child died at parent run end; ~7 min of tree
  work lost, STATUS left claiming RUNNING (`agents.md` swarm37
  entry). Retry1 relaunched `setsid`, but its START printed no
  `sid=`, so detachment was asserted, not evidenced.
- Two failure modes, opposite signs: (a) non-detached background
  dies silently with the parent; (b) truly detached background
  survives but nobody owns it — the next 5-min cron run must
  rediscover it from logs/pids, and can duplicate it, misread
  a stale mtime as hung, or launch a second heavy job against
  ~216–339Mi avail (measured at t12 retry1, total RAM 7.8Gi;
  `drafts/next_serial_slot_order.md` §0).
- In-run holding removes both for jobs that fit: main launches,
  main waits, main greps RESULT, main integrates — same run,
  no orphan, no rediscovery, EXIT/RESULT observed directly.
  Its cost is equally real: main is blocked for the job's
  duration and the 5-min cron fires again underneath it.
  Hence: in-run is the default **only inside a priced budget**
  (§2); beyond it, setsid-detached (§5) or defer, never a
  backgrounded child and never an unpriced hold.

## 1. Definitions

- **Heavy CAS**: any gp/Sage/Python job expected >60s or
  >300Mi RSS, and every halving tree, Selmer export, certify,
  Coleman/Sage integral run regardless of estimate. Light
  work (grep, sha256, verifier on an existing export, Lmax
  extraction) is not heavy and never takes the slot.
- **Main-held in-run**: main launches the job in the foreground
  of its own run (exec with a yield/poll loop), stays the
  owner until RESULT+EXIT are in the log, and integrates or
  prices the rerun in that same run. Swarm agents never hold
  heavy CAS; they fill around the slot with disjoint light
  scopes (agents.md swarm rule).
- **Cap**: the `timeout <cap>` hard limit priced in the queue
  sheet before launch, with call count × measured per-call
  price. Cap is a commitment, not a guess to be trimmed to
  fit the run (§5).
- **Run budget**: wall-clock main can spend holding before it
  must integrate/report/launch the next swarm. Not the cron
  period: a run may outlive several 5-min ticks (§3).

## 2. Timing budget: which jobs may be held in-run

Price first, from measured per-call/per-node prices in the
queue sheet; an unpriced job is never held (and never
launched detached either — same gate).

| Class | Priced expectation | Cap | Route |
|---|---|---|---|
| A | ≤180s | ≤300s | **In-run, default.** Fits inside one cron period with integration to spare. |
| B | 180–900s | ≤1200s | **In-run, conditional** (§2.1). Spans 1–3 cron ticks; overlap protocol §3 mandatory. |
| C | >900s, or cap >1200s | any | **Not in-run.** Setsid-detached per agents.md item 6, or split (§5), or Jason decision. |
| D | unpriced / censored loss / first-of-kind | any | **Not in-run, not prod.** Toy/calib/diag rung first at class A/B size; reprice from its RESULT. |

Historical anchors: t11 diag tree ~456s measured (class B);
import-free Lean check ~10s (class A, but Lean slot, §6);
certify caps 900s/3600s with EXIT:124 expiries (class C —
correctly never held); Selmer export caps 1800s (class C as
capped, even when the expectation is shorter: the cap, not
the hope, decides the route, because main must be able to
wait out the worst case it authorised).

### 2.1 Class B conditions (all, before launch)

1. Slot token taken (§4) and memGate PASS (§4.1) in the log.
2. Next swarm already launched or explicitly queued, so the
   hold does not idle the swarm lane; swarm scopes are light
   and disjoint from the CAS log/export being written.
3. Integration reserve: main stops *starting* new holds when
   remaining run budget < cap + 180s (grep RESULT, verifier,
   STATUS fold, next-swarm launch). A hold that ends with no
   reserve produces an unintegrated RESULT — the swarm37
   stale-STATUS failure in miniature.
4. Heartbeat/stage lines flushed at least every 60s, so an
   overlapping cron run (§3) can tell progressing from hung
   without touching the job.

### 2.2 Inside the hold

- Poll at ≥30s intervals; each poll checks only: pid alive,
  log mtime advancing, avail memory not collapsing. No
  mid-flight edits to driver/exporter/queue sheet — a driver
  edit mid-run invalidates the gate hash for the very job
  running (agents.md item 6, driver-version gates).
- On RESULT: grep RESULT first (missing RESULT = failure
  regardless of EXIT:0), then EXIT, then verifier in the
  same slot, then integrate. On EXIT:124: record expiry as
  data with exact cap wording; never silently extend or
  rerun at a bigger cap in the same run (§5).
- On pid death with no EXIT: dead, priced for rerun same
  run; PRIOR_ATTEMPT line (prior pid/log/cause) in any retry
  log. Do not relaunch blind: cause first (OOM? parent end?
  memGate arithmetic?), else the retry repeats the death.

## 3. Overlap with the 5-min cron

The cron (`h2-keep-working-5m`) fires every 5 minutes
whether or not the previous run finished. Overlap is normal
for class B and for any run integrating a swarm; it must be
boring, not racy.

1. **First act of every cron run**: read the slot token (§4)
   and the newest CAS log it names. Three cases only:
   - *No token / token released*: idle slot; proceed to
     launch next critical-path step per queue order.
   - *Token held, pid alive, heartbeat ≤120s old*: **monitor
     only** for the heavy lane. Do not launch CAS or Lean,
     do not duplicate the job, do not "help" by rerunning a
     rung. Fill with light swarm work; report nothing unless
     material (cron body: no routine no-ops to Jason).
   - *Token held, pid dead or heartbeat >120s stale*: apply
     agents.md item 6 triage — dead pid + no EXIT = dead,
     price rerun same turn; live pid + stale mtime = hung,
     report, do not assume progress and do not kill without
     recording pid/log/stage first; advancing mtime + pid
     pattern not found = alive, fix the pattern, never
     restart a duplicate.
2. **The holding run owns integration.** An overlapping run
   never integrates a RESULT it did not wait for, and never
   folds STATUS over a log whose owner may still write it.
   It may prepare the fold (draft text) but main-of-record
   (token holder) lands it, or hands off explicitly in the
   token (§4) before releasing.
3. **Swarm duplication guard**: overlapping runs launch
   swarms only into scopes disjoint from any swarm the token
   / latest status sheet shows running; when in doubt, the
   later run does read-only audit scopes. Two swarms editing
   around one CAS export is the disjoint-scope rule failing
   across runs instead of within one.
4. A run that finds itself the *third* concurrent run
   (two predecessors still active) does monitor+light work
   only and says so in its report; it launches nothing heavy
   and no new swarm. Concurrency is a symptom of a hold or
   integration overrunning its budget — surface it, don't
   compound it.

## 4. Slot token and memGate

### 4.1 memGate (unchanged rule, restated as launch gate)

- Before launch, main reads available memory once and the
  wrapper computes the verdict from that same figure:
  START line carries `avail=<n>Mi reqFree=<m>Mi
  memGate=PASS|FAIL`, PASS iff avail ≥ reqFree. A PASS
  contradicted by its own Mem table is a failed gate
  (swarm36 counterexample: `reqFree=300Mi memGate=PASS`
  with 277Mi available; retry1 `avail=339Mi memGate=PASS`
  is the correct form).
- memGate=FAIL ⇒ defer, never launch "to see". Deferral is
  recorded (avail, reqFree, what is holding memory) and the
  slot goes to light work / Lean-if-it-fits (§6) / swarm.
  Repeated FAIL across ≥3 ticks with no heavy job running
  is a blocker to report (memory held by something unnamed),
  not a reason to lower reqFree.
- reqFree is priced per job in the queue sheet (default
  300Mi for halving/export slots per current practice);
  lowering it to pass the gate requires a measured RSS from
  a prior rung of the same driver, cited in the sheet.

### 4.2 Slot token (one heavy job, across runs)

- A single token file, written by main only, e.g.
  `drafts/.heavy_slot` (exact path main's choice; one path,
  named in agents.md when adopted), containing: job name,
  log path (full `drafts/...log`, never a glob), pid, sid,
  mode (`inrun|setsid`), cap, START time, heartbeat time,
  owner run id. Taken atomically (mkdir lock or O_EXCL
  create); if creation fails, the slot is held — §3 applies,
  no retry loop.
- START line in the CAS log mirrors the token: `pid=` +
  `sid=` + `avail=` + `reqFree=` + `memGate=` + cap +
  driver sha256. For in-run mode sid need not equal pid
  (main is the parent and the owner — that is the point),
  but both are printed so an overlapping run can verify
  liveness; for setsid mode sid=pid is required, else kill
  and relaunch before computing (agents.md item 6).
- Release: only by the owner, only after RESULT+EXIT (or
  recorded death/expiry) and integration or explicit handoff
  written into the token. A token whose owner run has ended
  and whose pid is dead is stale: next run records the death
  (PRIOR_ATTEMPT data), then clears it. A token is never
  cleared merely because it is old while its pid lives.

## 5. When cap > run (class C and surprises)

Never solve this by trimming the cap to fit the run: a
truncated cap manufactures EXIT:124 data that prices nothing
(the job was never given its priced budget) and burns the
slot. In order of preference:

1. **Split into priced rungs** that each fit class A/B:
   toy → calib → diag → prod, per-rep/per-depth probes,
   quotient-before-full (certify precedent: quotient
   `bnfcertify(bnf,1)` capped 3600s after the matrix, full
   not re-queued). Each rung logs START/stage/RESULT before
   the next starts; no rung climbed on an unlogged
   predecessor. A rung whose RESULT reprices the next rung
   into class C stops the ladder there — that is the ladder
   working, not failing.
2. **Setsid-detached** under agents.md item 6 in full:
   new session, stdin `/dev/null`, output to log, START with
   `sid=pid` + avail-computed memGate, heartbeat ≤60s, trap
   EXIT including signals, token mode=`setsid`. The
   launching run verifies sid=pid and first heartbeat
   *before* ending; subsequent cron runs monitor per §3.
   Detached is for jobs whose cap genuinely exceeds a run,
   not a convenience for avoiding a class-B hold.
3. **Defer to Jason** when the cap is a machine commitment:
   multi-hour certify, anything blocking the serial queue
   beyond ~1h, or a cap increase after an expiry. Present
   measured expiries, not momentum (C13/C19 certify
   precedent, `drafts/cas_queue_next.md` §2b). While
   deferred, the queue proceeds to the next slot that fits;
   a deferred job never blocks labelled work downstream of
   it unless the queue sheet says it gates them.
4. **Surprise overrun** (class A/B job still running at cap
   approach, heartbeat healthy): let `timeout` fire. Do not
   extend cap mid-flight, do not kill early to save the
   run, do not convert to detached mid-flight (reparenting
   is how swarm37 happened). Record EXIT:124 + last stage +
   loss/stage data, reprice, and route the retry through
   §5.1–5.3 as a new decision.

## 6. Serialization: CAS, Lean, swarm

- **One heavy slot total.** Heavy CAS and Lean checks share
  the token: never concurrent, in either order. Lean remains
  serialized, main only, one check at a time (agents.md Lean
  rule); a Lean check takes the token with mode=`inrun`
  (class A by precedent, ~10s import-free; a check priced
  >300s is treated as class B/C like any heavy job).
- Order within a run follows the serial-slot queue sheet
  (e.g. `drafts/next_serial_slot_order.md`: closeout → Lean
  L1 → t14 diag → t11 prod), cheapest/deterministic and
  pin-drift-sensitive first when the sheet so argues; this
  protocol governs *how* a slot is held, not *which* slot is
  next.
- Swarm (10 agents, disjoint scopes) runs around the slot,
  light only: no Lean, no heavy CAS, no edits to the running
  job's driver/export/log. If avail memory is below reqFree
  for the next heavy job, swarm scopes stay read-only/draft
  until memGate passes — swarm RAM pressure is part of why
  avail sits at 216–339Mi.
- Verifier for a CAS RESULT runs inside the same slot
  immediately after RESULT (light, but slot-bound so no
  second heavy job starts against an unverified export);
  verifier PASS requires its own saved log, CMD + shas
  (agents.md item 6).

## 7. Adoption checklist for main (one-time)

1. Name the token path in agents.md item 6; add class A–D
   table + §3 overlap triage as a pointer to this file
   (smallest edit; do not duplicate the protocol inline).
2. Wrapper template emits START with pid/sid/avail/reqFree/
   memGate/cap/driver-sha and trap EXIT for both modes;
   in-run mode is the same wrapper without setsid.
3. Queue sheets state class + cap + reqFree per slot;
   a sheet without a class is not launch-ready.
4. Measure next 3 swarms: zero CAS deaths at parent run end,
   zero duplicate heavy launches across overlapping cron
   runs, every START memGate arithmetically consistent,
   every class-B hold integrated same-run, STATUS never
   claiming RUNNING for a dead pid.

## Friction footer

- Trouble: brief said "WRITE FIRST" but also named five
  protocol topics needing repo state; resolved by writing
  from agents.md item 6 + swarm37 entry + serial-slot sheet
  only, no wider drafts hunt. Guess: token path left as
  main's choice (`drafts/.heavy_slot` suggested) rather than
  inventing a second convention; class thresholds (180/900/
  1200s) are priced from the t11 ~456s anchor and 5-min cron
  period, not measured run-length data — main should adjust
  if runs routinely end sooner. One rule: cap decides the
  route, never hope — if main cannot wait out the cap it
  authorised, the job is split, setsid-detached, or Jason's
  decision, and trimming the cap to fit the run is banned.
