# Memory pressure audit — why MemAvailable ≈300 MiB idle, is the 2.5 GiB gate reachable, smallest safe revision (proposal only)

Date: 2026-12-20 ~07:45 PST (15:45 UTC), swarm59 9/10. Scope: this
file only; read-only probes (`free`, `/proc/meminfo`, `ps`, cgroup
files, log grep). No Lean, no git, no CAS, nothing committed.
**This audit does not lower the gate.** The 2.5 GiB gate in
`drafts/c13_gs_death_diagnosis.md` §3 step 3 / `drafts/status_2217.md`
(C13 GS rerun deferred) stands until Jason/main explicitly amend it.
This file prices that decision.

## 0. Verdict in one paragraph

Idle MemAvailable is ~180–240 MiB (measured 15:44–15:45 UTC, three
samples 180/185/191/239 MiB — same ~0.3 GiB band as briefed) not
because anything is running, but because the **virtio balloon holds
6,443,824 kB (6.14 GiB, 79% of MemTotal 8,189,764 kB)** for the host.
Effective guest RAM is ≈1.75 GB; all processes together are ~0.55 GB
anon. **The 2.5 GiB gate is unreachable by any repo-side action and
has never been observed on this VM** (max recorded avail in drafts
logs: 1957 MiB; §3). It can pass only if the host deflates the balloon
by ≳0.9 GiB beyond the emptiest possible guest, realistically
≳2.3 GiB from now — outside our control, no ETA. Smallest safe
revision proposed in §4 (option B): `MemAvailable ≥ 1024 MiB` +
SwapFree ≥ 512 MiB + the diagnosis's existing heartbeat/trap/main-held
protocol + peak-RSS recording, parisize and cap600 unchanged. That
band *has* been observed (1843/1957 MiB today), so it is a wait-for-
window gate, not a permanent deferral; option C (≥450 MiB, launchable
~now) is priced but not recommended — it repeats the conditions under
which the C13 GS run died `cause=unknown(parent-end|OOM)`.

## 1. What eats the RAM (measured 2026-12-20 15:44–15:45 UTC)

`free -h`: total 7.8 Gi, used 7.6 Gi, free 171 Mi, buff/cache 444 Mi,
**available 175 Mi**, swap 1.0 Gi total / 398 Mi used / 625 Mi free.
`/proc/meminfo` decomposition of MemTotal 8,189,764 kB:

| consumer | kB | share | notes |
|---|---|---|---|
| **Balloon** | **6,443,824** | **79%** | virtio-balloon pages held by host; not a process, not cache |
| AnonPages | ~551,000–561,000 | ~7% | every process together |
| Cached | ~365,000–412,000 | ~5% | reclaimable file cache (already counted into MemAvailable) |
| Slab | ~240,000 | 3% | kernel; only ~87,000 reclaimable |
| Shmem | ~180,000 | 2% | inside anon/cache accounting |
| Swap used | ~406,000 | — | zswap-backed (Zswapped ~286,000–290,000 kB, Zswap ~109,000 kB) |

Processes (`ps aux --sort=-%mem`, full list is 7 rows): `hatch`
daemon RSS 404–409 MB (the only real consumer), `hatch-execd` ~20 MB,
systemd ~5 MB, journald ~4 MB, then the probe shell itself.
**No gp/sage/lean/lake/python CAS process running.** Load
0.01/0.14/0.40, 4 CPUs. So "used 7.6 GiB" is balloon accounting:
8.19 GB total − 6.44 GB balloon ≈ **1.75 GB effective**, minus
~0.55 GB anon, ~0.40 GB cache, ~0.24 GB slab leaves the observed
~0.2 GB available. Killing/restarting repo work frees ~nothing;
dropping cache (no root here anyway) would gain at most the
~0.45 GB already mostly counted as available — nowhere near 2.5 GiB.
This is the same structure `drafts/c19_toy_queue.md` §1 measured at
00:49 PST (Balloon then also exactly 6,443,824 kB, avail 324 MiB);
the balloon figure is identical ~7 h apart, i.e. a host-set target,
not guest behaviour. `balloon_inflate`/`balloon_deflate` counters
(3.99M/2.38M pages cumulative) show it does move over the VM's life,
but on the host's schedule, not ours.

## 2. cgroup limits: none — this is not a cgroup cap

`/proc/self/cgroup` = `0::/` (root cgroup). `/sys/fs/cgroup/` has
controllers/pressure files but **no `memory.max`, `memory.high`, or
`memory.current`** — no cgroup memory limit is imposed on this
session. `/proc/pressure/memory`: some avg10=0.44, full avg10=0.29
(low; total stall ~19 s over the VM's 1.5 h uptime). `oom_kill 0`
in `/proc/vmstat` — no kernel OOM kill has fired in this boot, which
weakly disfavours (does not exclude: zswap/swap absorption and
parent-end kills leave no such trace) the OOM arm of the C13 GS
`unknown(parent-end|OOM)` diagnosis. `vm.swappiness=1`,
`vm.overcommit_memory=0`, Committed_AS 3,482,148 kB < CommitLimit
5,143,452 kB: virtual commitments (incl. a 2 GB parisize stack
reservation) are not the binding constraint; resident pages are.

## 3. Is MemAvailable ≥ 2.5 GiB ever reachable here?

Arithmetic ceiling with the balloon at its current target: even with
**zero** processes, avail ≲ MemTotal − Balloon − minimal kernel
≈ 8,190 − 6,444 − ~250 ≈ **1.5 GB < 2.5 GiB**. The gate therefore
requires host balloon deflation of ≥ ~1.0 GiB in the best case and
≥ ~2.3 GiB from the current idle state (2560 − ~200 MiB). Nothing
in the guest — quiescing swarm, killing hatch (not ours to kill),
dropping cache, swap tuning — can produce that.

Observed avail history in drafts logs today (grep of `avail=` /
`available` headers): 277, 313, 321, 337, 339, 341, 458, 464, 470,
479, 892, **1843** (t11 prod launch 14:38 UTC), **1957 MiB** (t12
diag retry3 launch ~12:29 UTC), and ~470 MiB at 07:36 PST / ~200 MiB
now. Two facts: (i) avail is bimodal — a ~300–480 MiB normal band
(balloon at 6.44 GB) and occasional ~1.8–2.0 GiB windows (balloon
temporarily deflated by ~1.5 GB, presumably host-side); (ii) **no
recorded sample reaches 2560 MiB** — the best window seen is still
~600 MiB short. So the 2.5 GiB gate is not "wait a bit": it is
"wait for a host state never yet observed, of unknown frequency",
while δ_class (the GRH-removal critical path, C13 first in the GS
queue) sits behind it. Keeping it unchanged is a legitimate choice
(option A), but it should be chosen knowing it prices as indefinite
deferral, not as caution with an ETA. Note the gate's rationale
(diagnosis §3: "parisize 1907 MiB + bnf/nf working set + margin")
prices parisize as if resident; `c19_toy_queue.md` §2 already
established parisize is a virtual stack cap — resident pages are
only those touched — and heavy GP work has repeatedly completed in
the 300–480 MiB band under the older `reqFree=300Mi memGate=PASS`
convention (17 such headers in drafts), including deg-37 C19 work.
That precedent does **not** clear the C13 GS rerun by itself: the
one C13 GS attempt died undecided in exactly that band, and no log
records peak RSS for an `nfhilbert`-calibration workload (the
`RSS_WRAPPER maxrss_kb≈32,000–36,000` lines in halving/C19 logs are
wrapper/child figures for pairing batches, semantics unverified,
not a C13 GS measurement). Hence option B below keeps a real margin
over the death band instead of reverting to 300 MiB.

## 4. Options priced for Jason/main (none taken here)

- **(A) Keep 2.5 GiB.** Cost: C13 GS rerun deferred indefinitely
  (gate never observed passable; §3); δ_class stays unbounded,
  GRH labels unmoved, estimate capped. Benefit: zero added OOM risk;
  if the host ever deflates that far, the rerun runs with parisize
  fully resident-able. Choose only if a bigger-RAM/balloon change is
  actually expected from the platform side.
- **(B) Smallest safe revision — recommended for approval:**
  `MemAvailable ≥ 1024 MiB` **and** SwapFree ≥ 512 MiB at launch
  minute, logged in START as `avail=<n>Mi memGate=pass(>=1024Mi)`;
  everything else in the diagnosis protocol unchanged (G1a per-call
  heartbeat edit + control retry3 re-pin first, main-held foreground,
  signal trap, cap600, parisize 2,000,000,000 untouched, one heavy
  CAS, no concurrent Lean), **plus** peak-RSS recording
  (`/usr/bin/time -v` or RSS wrapper with stated semantics) so the
  next gate is priced from a measurement. Pricing: 1024 MiB is
  ~2.2× the 07:36 PST avail and ~3× the band in which the C13 GS
  run died, yet inside the observed window band (1843/1957 MiB), so
  it converts "never" into "wait for a deflation window, check
  avail at each swarm/CAS slot boundary" — expected delay unknown
  but bounded by host behaviour already seen twice today. Residual
  risk, stated plainly: if `nfhilbert` calibration genuinely touches
  ≳1 GiB resident, the run can still OOM/swap-thrash — but with
  heartbeat + trap + RSS log, that death is decidable and priced,
  unlike the first one; cap600 and chunk fallback (diagnosis step 7)
  bound the loss to one slot.
- **(C) `MemAvailable ≥ 450 MiB` + SwapFree ≥ 512 MiB** (same
  protocol/RSS additions): launchable at the 07:36 PST level
  (~470 MiB), though not at this minute's ~200 MiB. Priced but
  **not recommended**: it is within noise of the conditions of the
  undecided death, so a second undecided/OOM death would spend the
  slot and still not separate parent-end from OOM by margin; it
  saves only the wait for a deflation window. If Jason prefers
  speed over decidability, this is the honest form of that trade —
  it must be his/main's explicit call, recorded as a gate amendment,
  never a silent reinterpretation (same rule as `c19_toy_queue.md`
  §0).
- **(D) Platform fix:** ask for more VM RAM / lower balloon target.
  The only option under which 2.5 GiB (or the 4 GiB parisize gates
  elsewhere in drafts) becomes routinely passable; outside repo
  control, unknown lead time. Worth one question to the platform
  regardless of A/B/C, since every future certify/Coleman slot
  prices against the same 1.75 GB effective ceiling.

Whichever option is picked, two cheap disciplines should ride along
(they cost nothing and prevent re-deriving this audit per slot):
every CAS START header logs `avail=`, `balloon=`, `swapFree=`; every
heavy-CAS log ends with peak RSS. And the avail check should be
re-read at launch minute, not inherited from an earlier status sheet
(avail moved 470 → ~200 MiB in the ~9 min before this audit).

## Friction footer

- Slowed by: the 2.5 GiB gate reads as a workload condition
  ("quiesce and retry") but is a host-balloon condition; `free -h`
  alone (used 7.6 GiB, top process 0.4 GB, nothing running) looks
  contradictory until `/proc/meminfo` Balloon is checked — the same
  trap `c19_toy_queue.md` documented for the 4 GiB gate, re-created
  by the diagnosis gate seven hours later because the balloon fact
  lives in a queue sheet, not in agents.md/STATUS.
- Guessed: option B's 1024 MiB is set from the observed avail
  distribution (death band ≤~480, windows 1843/1957) plus margin,
  **not** from a measured C13 GS peak RSS — that number does not
  exist; if the B-gated rerun's RSS comes back ≫1 GiB, B was wrong
  and A/D reinstate. Window frequency (2 samples today) is too
  thin to quote an expected wait.
- Rule that would help: agents.md carries one line — "effective RAM
  ≈1.75 GB (balloon 6.44 GB of 8.19 GB); MemAvailable normal band
  300–480 MiB, deflation windows to ~1.9 GiB; never set a mem gate
  above 1.9 GiB without a platform change; gates priced from
  measured peak RSS + launch-minute avail/balloon/swapFree in the
  START header" — so the next gate is written against the machine
  that exists.
