# Lean 300Mi gate audit — reachable? adequate? (proposal only, gate NOT lowered)

H2 swarm62 9/10, 2026-12-20. Scope: this file only. No Lean, no
git, no CAS, nothing committed/pushed/submitted. Read-only probes
(`/proc/meminfo`, log/sheet grep). **This audit does not lower,
raise, or reinterpret the gate.** `reqFree=300Mi` stands exactly as
pinned in `drafts/lean_L1_after_t15.md`, `drafts/assembly_w1_exec.md`
§2, `drafts/w1_preflight_audit.md` §4, `drafts/phi_emit_launch_card.md`
until main/Jason explicitly amend it. This file prices that decision.

## 0. Verdict in one paragraph

**Reachable: yes, intermittently — it is a wait-for-quiesce gate, not
a permanent deferral** (unlike the 2.5GiB C13 GS gate,
`drafts/mem_pressure_audit.md`). MemAvailable's normal band under the
current balloon is 300–480MiB, so 300Mi sits at the *bottom* of the
normal band: it passes in ordinary idle moments and fails under swarm
load (183MiB at this audit, §2). **Adequate: unproven for every Lean
class, and probably the wrong number for the Mathlib-importing class.**
No Lean log in the repo records peak RSS (§3), so 300Mi is an
exec-pinned convention borrowed from the CAS `reqFree`, not a
measurement. For the import-free generated bridges it has repeatedly
*worked* (EXIT:0 at avail 313–875MiB, §3) — that proves those runs
fit in avail+swap+reclaimable cache, not that Lean's peak RSS ≤300MiB.
For Mathlib/OAI-importing checks (W1, `h2_spectral_bridge_full.lean`)
the only evidence points the other way: ~1.3GiB available was judged
too low on 2026-12-19 (`agents.md:457`), and every successful
Mathlib-class check on record launched at avail 1.9–3.8GiB. A bare
300Mi PASS for that class would be launching on no evidence. Options
in §4; recommended is B (split the gate by file class, keep 300Mi
where it is evidenced, price the Mathlib class separately) — for
main/Jason approval, not taken here.

## 1. What the gate actually is (and is not)

`reqFree=300Mi` is a **launch-minute MemAvailable threshold**:
PASS iff `MemAvailable ≥ 307200 KiB`, computed from the same figure
logged in the START header (the swarm36 counterexample — PASS printed
over avail 277Mi — is what the computed-verdict snippet exists to
make impossible; `drafts/lean_L1_after_t15.md` memory-gates section).
It is **not** an RSS cap: there is no cgroup `memory.max` on this
session (root cgroup, `drafts/mem_pressure_audit.md` §2), nothing
stops Lean allocating past avail into swap (SwapTotal 1023MiB,
zswap-backed) or into OOM. So "gate PASS" means "at least 300MiB was
available when we started", full stop. Adequacy therefore has to be
argued as: *is 300MiB of headroom, plus whatever swap/cache reclaim
adds, enough for this file class's peak RSS plus the resident
baseline's drift during the check?* That question cannot be answered
without a peak-RSS number, and none exists (§3).

## 2. Reachability under the balloon

Measured this audit, 2026-12-20T15:59Z, swarm running:
MemTotal 8,189,764 kB; **Balloon 6,443,824 kB (79%)** — identical to
the figure in `drafts/mem_pressure_audit.md` §1 (~15:44Z) and
`drafts/c19_toy_queue.md` §1 (~00:49 PST), i.e. a host-set target, not
guest behaviour; MemAvailable **187,516 kB ≈ 183MiB → gate FAIL right
now**; SwapFree 505,868 kB ≈ 494MiB; AnonPages ~652MiB (all processes,
mostly the `hatch` daemon ~0.4GB). Effective RAM ≈ 8.19 − 6.44 ≈
**1.75GB**. Nothing repo-side moves the balloon; quiescing the swarm
returns only the swarm's own anon pages.

Observed MemAvailable history (drafts logs/sheets, today):
normal band **300–480MiB** (313, 321, 337, 339, 341, 458, 464, 470,
479), dips to 183–277MiB under swarm load (183 at the swarm59 W1
amendment, 261 at the swarm58 audit, 277 in the swarm36
counterexample), and host-deflation windows **1843MiB** (t11 prod
launch 14:38Z) and **1957MiB** (t12 diag retry3 ~12:29Z) — max ever
recorded here. Yesterday's Lean logs show avail 1.9–3.8GiB
(§3), a different balloon/cache regime; do not price today's gate
from yesterday's avail.

Consequences for reachability:

- 300Mi is **inside** the observed distribution, near its floor.
  Expected behaviour: FAIL while the swarm runs, PASS after quiesce
  in most idle moments, occasional long FAILs if avail settles in the
  180–280MiB dip band. It is a scheduling constraint (quiesce, then
  re-read at launch minute — avail moved 470→~200MiB in ~9 min before
  the swarm59 audit), not a blocker.
- Any gate in the 450–1024MiB range would convert Lean slots into
  wait-for-deflation-window slots (windows seen twice today,
  frequency unquotable). Any gate above ~1.9GiB is a permanent
  deferral/platform decision on this VM (`agents.md` gate-ceiling
  rule) and must be labelled as such.
- Reachability is therefore **not** an argument for lowering 300Mi:
  the gate already passes in the normal band. Lowering it would buy
  only the dip band (183–300MiB), which is exactly where residual
  swarm load lives — the condition every sheet already says to defer
  under. (And per instructions, it is not lowered here regardless.)

## 3. Peak-RSS history in the logs: there is none for Lean

Grep of `drafts/*.log` for RSS/resident/maxrss: the only hits are six
CAS `RSS_WRAPPER … maxrss_kb=31656–35724` lines (halving t5/C19,
stoll_q C19 toy/calib) — GP pairing-batch figures, semantics
unverified, ~31–36MiB, **not a Lean measurement and not transferable**
(different binary, different allocation shape). Every Lean check log
records at most launch-minute avail (`free -h` header or
`MemAvailable:` line), elapsed, and EXIT. `/usr/bin/time` **does not
exist on this host** (verified this audit; also the swarm16 EXIT:127
trap) — so `drafts/phi_emit_launch_card.md`'s plan to record peak RSS
via `/usr/bin/time -v` will EXIT:127 unless fixed to a python
`resource.getrusage(RUSAGE_CHILDREN)` wrapper (the CAS wrapper's
shape) with stated semantics, or RSS is recorded as unmeasured.
That fix is owed before the φ slot, whichever option in §4 is picked.

What the Lean logs do show, split by file class — the split is the
whole story:

**Class I — import-free generated bridges** (`drafts/h2_stoll_cond2_bridge.lean`,
68 theorems, no imports; φ bridge same class). Today's checks, all
EXIT:0: avail **313MiB / 10s** (`check_20261220_cond2_bridge_t6t8.log`),
483MiB / 23s (t5c19), 579MiB / 36s (t12t14), ~1.0GiB / 35s (t10t11),
MemAvailable 699,456 kB (c13gate), 875,136 kB (c7gate); axiom checks
19–30s EXIT:0. So this class has repeatedly completed starting just
above the gate, quickly, with no OOM/swap-thrash symptom on record.
That is real but weak evidence: a 10–36s run starting at 313MiB could
peak at 250MiB or at 600MiB (absorbing swap/cache) and leave the
identical log. The 313MiB precedent is also a *smaller* file than
today's 68-theorem bridge; headroom shrinks as sections accrete.

**Class M — Mathlib/OAI-importing files** (`h2_spectral_bridge_full.lean`:
13 imports incl. Mathlib tactic/analysis modules, OAI modules,
`h2_t20_t21_finite`, `h2_t22_y4096_ext`; W1 checks A–D are this
class). Successful checks on record all launched fat: bridge wiring
avail 2.7GiB / 84s EXIT:0, spectral adapter 3.6GiB / 57s, bridge-full
const202 v3 3.5GiB / 89s, t20/t21 finite v5 2.1GiB / 101s
(`drafts/check_20261219_*.log`). The two thinnest Mathlib-class
launches, gatecert3 at 518MiB and t20/t21 finite at 551MiB, both
EXIT:1 — but on elaboration errors, not OOM, so they price nothing
about memory either way. Against that, the one direct judgement on
record: "memory available was about 1.3 GiB while the swarm ran, too
low for a safe Lean check" (`agents.md:457`, 2026-12-19) — a
swarm-era judgement, possibly about drift/contention as much as peak
RSS, but it is the only Class-M data point anyone has written down,
and it sits 4× above the gate. `drafts/w1_preflight_audit.md` §4 and
`drafts/assembly_w1_exec.md` §2 already flag exactly this tension and
instruct: treat a bare 300Mi PASS under residual load as a defer.

So: **adequacy is class-dependent and currently unmeasured in both
classes.** 300Mi is a plausible, precedent-backed floor for Class I
and an unevidenced, probably-too-low floor for Class M. One number
governing both slots (the L1 sheet's stated convenience) is precisely
what makes it wrong for one of them.

## 4. Options priced for main/Jason (none taken; gate unchanged)

- **(A) Keep single 300Mi gate as-is.** Cost: Class M slots (W1 A–D
  next) can legally launch at 301MiB avail on zero RSS evidence,
  against the 1.3GiB anecdote; a swap-thrash/OOM death there is
  undecidable (no RSS log) and burns the serialized slot. Benefit:
  no sheet churn; Class I unaffected. The existing "bare PASS under
  residual load = defer" rider is doing all the safety work, as
  prose, per-slot, at main's discretion.
- **(B) Split by class — recommended for approval.** Class I
  (import-free generated bridges, φ included): keep `reqFree=300Mi`
  exactly. Class M (any Mathlib/OAI import): `reqFree=1024Mi` +
  SwapFree ≥512MiB at launch minute, swarm quiesced, logged as
  `avail=<n>Mi swapFree=<n>Mi balloon=<n>Mi memGate=pass(>=1024Mi)`.
  Pricing: 1024MiB is below the 1.3GiB anecdote (that figure bundled
  swarm contention, which quiesce removes) yet ~3.4× the current
  floor and inside the observed deflation windows (1843/1957MiB), so
  Class M becomes wait-for-window rather than never; expected delay
  unquotable (two windows today). This *raises* the Class M gate; it
  lowers nothing. Residual risk stated plainly: if Class M peak RSS
  is ≳1GiB, a B-gated check can still thrash — but with (C)'s RSS
  recording that death is decidable and reprices the gate from
  measurement.
- **(C) Keep 300Mi, add measurement (rides along with A or B, ~free).**
  Every Lean log ends with peak RSS via python
  `resource.getrusage(RUSAGE_CHILDREN).ru_maxrss` wrapper (stated
  semantics: max RSS of the largest waited-for child; `/usr/bin/time`
  is absent — fix `drafts/phi_emit_launch_card.md` before its slot),
  plus launch-minute `avail=`/`balloon=`/`swapFree=` in START, same
  discipline agents.md already imposes on heavy CAS. After 2–3
  measured checks per class, the gate is repriced as
  `peak RSS + margin` instead of convention. Cost: one wrapper
  snippet pasted into each exec sheet; first measured run still
  launches on the old evidence.
- **(D) Platform fix:** more VM RAM / lower balloon target. The only
  option making Class M routinely launchable without window-waiting
  and making yesterday's 2–3.8GiB avail regime normal again.
  Outside repo control; worth one ask regardless (same conclusion as
  `drafts/mem_pressure_audit.md` option D).

Not priced, deliberately: lowering 300Mi to fit the dip band. It
buys launchability exactly when avail is lowest and swarm contention
highest, against every precedent above; reachability (§2) does not
need it. If main/Jason ever want it, it must be an explicit recorded
amendment with a measured Class I peak RSS under it — never a silent
reinterpretation.

## 5. What to do at the next Lean slot, gate unchanged

1. Quiesce swarm/CAS, re-read MemAvailable at launch minute, compute
   PASS/FAIL from the logged figure; FAIL = defer, do not lower.
2. Class M: a PASS in the 300Mi–1.3GiB band is a defer unless main
   explicitly accepts the unevidenced launch in the log header
   (existing w1/assembly rider — keep it until B is decided).
3. Record peak RSS (option C wrapper) and `avail/balloon/swapFree`
   in every Lean log from the next slot on, so this audit never has
   to be re-derived from avail headers again.
4. Fix the φ card's `/usr/bin/time -v` before that slot (absent
   binary, EXIT:127, no Lean run, burned log name).

## Friction footer

- Slowed by: "the 300Mi Lean gate" is three different things in the
  sheets — a CAS-borrowed convention (L1), an exec-pinned floor with
  a prose rider (W1), and a to-be-measured placeholder (φ card) —
  and the peak-RSS history the brief asked for does not exist for
  Lean at all; the only RSS lines in drafts logs are CAS GP figures
  that look quotable and are not. Also `/usr/bin/time` absence is
  recorded in agents.md yet still prescribed in the φ card.
- Guessed: option B's 1024MiB is set from the avail distribution
  (normal band ≤480, windows 1843/1957) and the 1.3GiB anecdote
  discounted for swarm contention — **not** from a measured Class M
  peak RSS, which does not exist; if the first RSS-measured Class M
  check peaks ≫1GiB, B was too low and D is the honest route.
  Class I adequacy at 300Mi is inferred from EXIT:0-at-313MiB
  precedent, which bounds nothing about peak RSS. Window frequency
  (two samples) is too thin to quote a Class M wait.
- Rule that would help: agents.md carries the class split in one
  line — "Lean gate by class: import-free generated bridge
  reqFree=300Mi; Mathlib/OAI-importing reqFree=<priced>Mi +
  SwapFree≥512Mi, quiesced; every Lean log ends with peak RSS
  (python getrusage wrapper, `/usr/bin/time` absent) and START logs
  avail/balloon/swapFree" — so the next exec sheet cites a class
  instead of re-litigating one number against two workloads.
