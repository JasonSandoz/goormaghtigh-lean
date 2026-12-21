# Memory-gate decision brief for Jason — pick A / B / C / D

Date: 2026-12-20 ~07:50 PST, swarm60 3/10. Scope: this file only.
No Lean/git/CAS/commit. Source: `drafts/mem_pressure_audit.md`
(swarm59 9/10, measured 15:44–15:45 UTC) + `drafts/status_2217.md`
07:44 PST state. **Nothing here changes any gate.** The 2.5 GiB
C13 GS gate and the 300 MiB W1 gate stand until you (or main on
your explicit instruction) amend them. This brief prices the pick
so it can be made in one reply: **"A", "B", "C", "D", or "B+D"**
(recommendation below).

## 1. The fact that forces a decision (30 seconds)

Idle MemAvailable is ~180–300 MiB not because work is running —
nothing heavy is — but because the **virtio balloon holds
6,443,824 kB (6.14 GiB, 79% of the 8.19 GB MemTotal)** for the
host. Effective guest RAM ≈ **1.75 GB**; all processes together
~0.55 GB. Consequences, measured not theorised:

- Even with **zero** processes, avail caps at ~1.5 GB. The
  **2.5 GiB gate is unreachable by any repo-side action** — no
  amount of quiescing, cache-dropping, or waiting-for-idle passes
  it. It needs host balloon deflation of ≳2.3 GiB from now.
- Avail history today is bimodal: normal band **300–480 MiB**,
  occasional host-deflation windows **1843 / 1957 MiB**. **No
  recorded sample has ever reached 2560 MiB** — the best window
  is ~600 MiB short. So "keep 2.5 GiB" = "wait for a host state
  never yet observed, unknown frequency," not "wait a bit."
- No cgroup cap, no kernel OOM kill this boot (`oom_kill 0`).
  The one C13 GS attempt died `cause=unknown(parent-end|OOM)`
  in the 300–480 MiB band; that ambiguity is what the gate was
  protecting against, and it is real.
- parisize (1907 MiB) is a virtual stack cap, not resident RAM;
  heavy GP work has repeatedly completed in the 300–480 MiB band
  under the old `reqFree=300Mi` convention. But no log records
  peak RSS for the C13 GS `nfhilbert` workload, so nobody can
  honestly quote its true footprint. That missing number is why
  option C is not recommended and why B carries RSS recording.

## 2. What is actually blocked behind this (the queue)

In dependency order, all currently deferred, none launched:

1. **C7 control retry3** — re-run of the C7 control under the
   heartbeat-edited GS script (sha256 4fd8181d…, per-call
   G1a/G1b/G3 prints only), then re-pin `CONTROL_LOG_SHA` from
   retry3. This is the **prerequisite gate for any GS_MODE=c13
   run**: if retry3 shave≠0 or FAILs, the experiment aborts and
   C13 GS does not launch under any memory option. It is itself
   a heavy CAS slot, so it needs a memory gate too.
2. **C13 GS rerun** (cap600, parisize 2,000,000,000, main-held
   foreground, signal trap) — first in the GS queue for
   **δ_class**, the quantity GRH removal now turns on
   (δ_unit sweep done; tightest slacks t9/t12 = 2). Until a GS
   bound lands, δ_class is unbounded everywhere, GRH labels do
   not move, and the estimate stays capped (~85%/~57% judgement).
   Any eventual GS bound is conditional on unproved 2-tower
   finiteness — that caveat rides in the same sentence regardless
   of which option you pick; the memory decision does not
   change the mathematics, only whether we get to run it.
3. **W1 Lean assembly** (glue integration into
   `h2_spectral_bridge_full.lean`, BridgeInputs fields 10→8;
   closes no curve/branch/H2) — separate, smaller gate
   `reqFree=300Mi`, plus a one-line exec Check B.5 fix owed
   before Check B. At ~299 MiB avail (07:44 fold) W1 was just
   under its own gate. W1 does **not** need the 2.5 GiB decision
   to proceed in principle — it needs avail ≥300 MiB at launch
   minute and the B.5 fix — but in practice it competes for the
   same scarce avail and the same serialized main-only slot
   discipline (one heavy CAS at a time, no concurrent Lean), so
   whichever option you pick sets W1's realistic window too.

Everything else on the critical path (Coleman true-annihilator
assembly, t9 cond1 defect, t15–t18 cond2, certify timeouts)
prices against the same 1.75 GB ceiling for its CAS/Lean slots,
but the three items above are the ones this specific gate
decision unblocks or keeps frozen.

## 3. Options

### A — Keep 2.5 GiB indefinite
- **Gate:** unchanged. Control retry3 + C13 GS launch only if
  avail ≥2560 MiB (never observed); W1 still needs its own
  ≥300 MiB windows.
- **Unblocks:** nothing on any known timescale. δ_class stays
  unbounded; GRH labels unmoved; estimate capped.
- **Risk:** zero added OOM risk. If the host ever deflates that
  far, the rerun runs with parisize fully resident-able.
- **Pick A only if** a platform RAM/balloon change is actually
  expected (i.e. A is really "wait for D"), or if you judge a
  second undecided death worse than indefinite deferral.
  Chosen knowingly, A is legitimate; chosen by inertia, it is
  a silent permanent deferral of the GRH-removal critical path.

### B — ≥1024 MiB + SwapFree ≥512 MiB  ★ recommended
- **Gate:** `MemAvailable ≥ 1024 MiB` **and** SwapFree ≥512 MiB
  at launch minute, logged in START as
  `avail=<n>Mi memGate=pass(>=1024Mi)`. Everything else in the
  diagnosis protocol unchanged: heartbeat edit + control retry3
  re-pin first, main-held foreground, signal trap, cap600,
  parisize untouched, one heavy CAS, no concurrent Lean —
  **plus peak-RSS recording** (`/usr/bin/time -v` or RSS wrapper
  with stated semantics) so the next gate is priced from a
  measurement instead of a distribution.
- **Unblocks:** control retry3 → (if shave=0/PASS) C13 GS rerun
  → first δ_class bound attempt; W1 windows become comfortable
  rather than marginal whenever the same deflation window is
  used for Lean instead. 1024 MiB is inside the observed window
  band (1843/1957 MiB seen twice today), so B converts "never"
  into "wait for a deflation window, check avail at each
  swarm/CAS slot boundary." Expected delay unknown (two samples
  is too thin to quote), but bounded by host behaviour already
  seen.
- **Risk, plainly:** 1024 MiB is ~3× the band in which the C13
  GS run died, but it is set from the avail distribution, **not**
  from a measured peak RSS (that number does not exist). If
  `nfhilbert` calibration genuinely touches ≳1 GiB resident,
  the run can still OOM/swap-thrash — but with heartbeat + trap
  + RSS log, that death is **decidable and priced**, unlike the
  first one, and cap600 + chunk fallback bound the loss to one
  slot. If RSS comes back ≫1 GiB, B was wrong and A/D reinstate
  with evidence.

### C — ≥450 MiB + SwapFree ≥512 MiB (launchable ~now; not recommended)
- **Gate:** same protocol/RSS additions as B, threshold 450 MiB.
  Launchable at the 07:36 PST level (~470 MiB), though not at
  every minute (~200–300 MiB readings since).
- **Unblocks:** control retry3 + C13 GS essentially immediately,
  no wait for a deflation window; W1 trivially inside the same
  band.
- **Risk:** 450 MiB is within noise of the conditions of the
  undecided `unknown(parent-end|OOM)` death. A second death
  there spends the slot and still does not separate parent-end
  from OOM by margin — we would learn little beyond "died
  again." C saves only the wait for a window. If you prefer
  speed over decidability, C is the honest form of that trade,
  but it must be your explicit call, recorded as a gate
  amendment — never a silent reinterpretation of the 2.5 GiB
  gate by whoever holds the slot.

### D — Platform RAM / balloon change
- **Gate:** ask the platform for more VM RAM or a lower balloon
  target. The only option under which 2.5 GiB (and the 4 GiB
  parisize gates elsewhere in drafts) becomes routinely
  passable.
- **Unblocks:** potentially everything, including future
  certify/Coleman slots that all price against the 1.75 GB
  ceiling — but on unknown lead time, outside repo control,
  and possibly not at all.
- **Risk:** none technical; purely schedule/dependency risk if
  treated as the plan rather than a parallel ask.
- **Recommendation:** worth one question to the platform
  **regardless** of A/B/C — hence "B+D" as a combined reply:
  run under B now, pursue D in parallel, reinstate stricter
  gates if D lands.

## 4. Recommendation and what happens on each reply

**Recommended: B (plus D as a parallel platform ask).** It is
the smallest revision that (i) has actually been observed
passable, (ii) keeps ~3× margin over the death band, and
(iii) makes even a failure informative via heartbeat/trap/RSS.

On your reply, main will, without further prompting:
- **"B" / "B+D":** record the gate amendment in the diagnosis/
  status sheets; at each CAS slot boundary check launch-minute
  avail/balloon/swapFree; on first ≥1024/≥512 window, launch
  control retry3 main-held (cap600, trap, RSS recording);
  re-pin `CONTROL_LOG_SHA` from retry3; if shave=0/PASS, queue
  C13 GS next heavy slot; if retry3 FAILs, abort GS and report.
  W1 proceeds in ≥300 MiB windows after the B.5 fix, serialized
  against CAS as now. If "B+D", also file the platform RAM ask.
- **"A":** record that 2.5 GiB stands knowingly; GS queue stays
  frozen; swarm effort redirects to non-GS critical path
  (Coleman assembly prep, t9 cond1, cond2 t15–t18 prep, W1 in
  300 MiB windows); avail still logged per slot so a surprise
  deflation window is caught.
- **"C":** record the amendment as your explicit speed-over-
  decidability call; launch control retry3 at next ≥450/≥512
  minute under the full protocol; a second undecided death is
  reported as such, not re-litigated as a surprise.
- **"D" alone:** treat as A until the platform answers; same
  redirect as A, plus the platform ask filed immediately.

Whichever you pick, two zero-cost disciplines ride along (from
the audit): every CAS START header logs `avail=`, `balloon=`,
`swapFree=` re-read at launch minute (avail moved 470 → ~200 MiB
in ~9 minutes before the audit — inherited readings are stale);
every heavy-CAS log ends with peak RSS.

## Friction footer
- Slowed by: the decision-relevant facts were split across three
  files (balloon arithmetic in `mem_pressure_audit.md`, queue
  state in `status_2217.md`, W1 gate in `w1_preflight_audit.md`)
  and the 2.5 GiB gate's unreachability was not visible from any
  status sheet — it read as caution with an ETA until the audit
  priced it as indefinite deferral. This brief is the join.
- Guessed: nothing load-bearing beyond the audit's own stated
  guess (B's 1024 MiB from avail distribution, not measured RSS;
  window frequency too thin for an expected wait). W1's
  interaction is stated as slot competition, not a shared gate,
  because its 300 MiB gate is formally separate.
- Rule that would help: (audit's, endorsed) agents.md carries
  one line — "effective RAM ≈1.75 GB (balloon 6.44 GB of
  8.19 GB); MemAvailable normal band 300–480 MiB, deflation
  windows to ~1.9 GiB; never set a mem gate above 1.9 GiB
  without a platform change; gates priced from measured peak
  RSS + launch-minute avail/balloon/swapFree in the START
  header" — plus: any gate that has never been observed
  passable gets flagged in the status sheet as a Jason decision
  within one swarm, not carried as a routine deferral.
