# swarm81 9/10 — memory balloon evidence, gate B, platform ask (draft)

Scope: ONLY this file. NO Lean/git/heavy CAS/dispatch. No gate is
lowered, waived, or re-priced here; gate B stands exactly as picked
2026-12-21 (STATUS.md defaults pick 4, B+D).

## 1. Evidence summary

### Host shape (unchanged all day)
- `MemTotal: 8,189,768 kB` (~8.19 GB); virtio `Balloon: 6,443,824 kB`
  (~6.44 GB, 79% of MemTotal) — STATUS.md balloon audit, agents.md,
  and re-read live by this slot 2026-12-21T16:52Z (08:52 PST):
  Balloon still exactly 6,443,824 kB.
- Effective RAM ≈ MemTotal − Balloon ≈ 1.75 GB. SwapTotal only
  1,048,572 kB (~1 GiB). This is a host-balloon condition, not a
  workload condition: quiescing our processes frees at most the
  ~0.55 GB anon footprint recorded in the audit; it cannot create
  the missing GiBs while the balloon holds.
- The balloon is not immovable: 2026-12-20 it deflated to
  256 MiB / 384 MiB (avail 6275 / 6146 MiB, old 2.5 GiB gate passed,
  C13 GS launched). Deflation is host-driven, unscheduled, and has
  no ETA; it also re-inflates without notice.

### Today's MemAvailable readings (2026-12-21)
Brief for this slot quotes a 401–975 MiB band for today. Repo sheets
corroborate the top of that band and show excursions both below it
and, briefly, above gate B — the honest picture is wider and more
volatile than any single band:

| Reading (MemAvailable) | Source |
|---|---|
| ~178 MiB (182,652 kB), SwapFree ~700 MiB, Balloon 6,443,824 kB | swarm78 queue/audit sheet |
| ~263–284 MiB (269,280 kB re-read) | swarm77 writing |
| ~388 MiB; ~416 MiB (425,960 kB) | R4b card-writing / swarm78 audit of card |
| ~524 MiB (536,556 kB), SwapFree ~920 MiB | swarm80 4/10, ~08:46 PST |
| ~539 MiB (551,744 kB), SwapFree ~920 MiB | swarm80 status fold |
| ~874 MiB (895,120 kB), SwapFree ~1016 MiB | swarm79 |
| ~967 MiB (989,944 kB), SwapFree ~1023 MiB | swarm79/80 t15 sheet |
| ~975 MiB (998,904 kB) | swarm80 t15 sheet ("still fails") |
| ~1693 MiB (1,733,708 kB), SwapFree ~1024 MiB | swarm78 audit minute — gate B PASSED, then closed again |
| ~261 MiB (267,792 kB), SwapFree 857,100 kB (~837 MiB), Balloon 6,443,824 kB | this slot, live re-read 2026-12-21T16:52Z |

No repo sheet located by this slot records the brief's 401 MiB lower
endpoint verbatim; it sits inside the observed 178–975 MiB failing
range and is consistent with it, but main should fold its source
reading (time + SwapFree + Balloon) if it is to be quoted. Do not
quote "401–975" as the day's full range: 178 MiB and 1693 MiB both
occurred today, and the live reading at writing (~261 MiB) is below
the brief's floor.

Pattern: SwapFree passes its 512 MiB leg in every reading above
(700–1024 MiB). MemAvailable is the binding leg, and it swings by
>1.4 GiB within a day under nominally similar swarm load — i.e. the
swing is balloon/host-driven, not explained by our footprint.
Readings go stale in minutes (470→~200 MiB in ~9 min recorded
2026-12-20; 874→539 MiB across swarm79→80).

## 2. Gate B implications (no lowering)

Gate B (Jason defaults 2026-12-21, pick 4 B+D): heavy CAS launches
only at MemAvailable ≥1024 MiB **and** SwapFree ≥512 MiB, measured
at the launch minute and logged (avail/balloon/swapFree + computed
memGate verdict, never a literal PASS), heartbeat/trap/peak-RSS
recorded, caps unchanged. The old 2.5 GiB gate is retired by that
pick, not bypassed. Thresholds are never lowered in-slot.

Implications of today's evidence:
1. **Gate B is passable but not schedulable.** It passed at the
   swarm78 audit minute (~1693 MiB) and failed at every other
   recorded reading today, including near-misses at 967/975 MiB.
   Launch planning must be opportunistic: cards/wrappers fully
   staged and gate-enforced in code *before* a window opens, so a
   pass can be consumed in the same minute it is observed. A pass
   observed by a swarm sheet is evidence the window existed, not a
   launch licence minutes later.
2. **Near-misses are not passes.** 975 MiB is 49 MiB short; launching
   there by "rounding" would be exactly the silent lowering pick 4
   forbids, and would destroy the peak-RSS evidence base the gate
   exists to collect. Record and wait.
3. **The 1024 MiB floor is already tight against job appetite**
   (e.g. parisize 2 GB ≈1907 MiB on the t15 diag sheet; 1 GB ≈954 MiB
   leaves ~70 MiB headroom). Lowering the floor would not make
   launches safer or more informative — it would convert gate
   failures into OOM/swap-thrash failures mid-run, which cost caps
   and produce no RESULT. Peak-RSS from the first genuine B-gated
   runs reprices the gate for later slots: reported to Jason, never
   self-applied.
4. **Gate B ≠ every gate.** It governs heavy CAS launches; the
   φ t10 serialized Lean check keeps its ≥2 GiB gate until main
   supersedes it in writing (STATUS.md pick 4). Today's readings
   fail that gate by a wide margin; nothing here changes it.
5. **Below-gate work continues**: edits, audits, wrapper/card
   preparation, GHA-substituted slots where already authorized.
   Only launches wait. Every deferral re-logs fresh
   avail/balloon/swapFree so the evidence series stays continuous.

## 3. Platform ask draft (D leg — for Jason/main to send, not sent here)

> Subject: VM memory balloon holding 6.44 GB of 8.19 GB — request
> deflation / larger effective RAM
>
> Our VM reports MemTotal 8,189,768 kB, but the virtio balloon is
> holding 6,443,824 kB (79%), leaving ~1.75 GB effective RAM and
> typically 180–980 MiB MemAvailable (live sample 2026-12-21
> 16:52Z: MemAvailable 267,792 kB, SwapFree 857,100 kB of 1 GiB
> swap). Our workload is a formal-proof project whose CAS jobs
> (PARI/gp) and Lean checks need ≥1–2 GiB available at launch; we
> gate launches on MemAvailable ≥1024 MiB and most days that gate
> is unreachable for hours at a time, while on 2026-12-20 the
> balloon briefly deflated to 256–384 MiB (avail ~6.1–6.3 GiB)
> and the same jobs ran immediately.
>
> Ask, in order of preference:
> 1. Deflate / cap the balloon so effective RAM is ≥4 GiB
>    (balloon ≤ ~4.2 GB), ideally ≥6 GiB effective; or
> 2. Move the VM to a larger memory tier (16 GiB would remove the
>    constraint entirely); or
> 3. If ballooning is load-driven and unavoidable, tell us the
>    policy (target, triggers, expected windows) so we can schedule
>    heavy jobs into deflation windows instead of polling.
>
> What we need to know either way: is the current 6.44 GB balloon
> expected/intended for this VM size, and is there a supported way
> to request more resident memory? Happy to provide timestamped
> /proc/meminfo samples.

Notes for main before sending: attach 3–5 timestamped meminfo
samples spanning a failing stretch and, if one occurs, a deflation
window (avail/balloon/swapFree triplets from launch logs already
have this shape); state the ask as effective RAM, not MemTotal,
since MemTotal already reads 8.19 GB; do not promise gate changes
contingent on the answer — B-gated work proceeds regardless (D does
not block B, per pick 4).

## Friction
- Trouble: brief's "401–975 MiB today" band does not match repo
  sheets (178 MiB low, 1693 MiB pass, live ~261 MiB at writing) and
  its 401 endpoint has no located source; quoting it as the day's
  range would understate volatility in both directions.
- Fix/rule: memory briefs carry each endpoint's source (sheet/log +
  time + SwapFree + Balloon), or label the band as parent-observed
  with its observation window; slot re-reads /proc/meminfo live and
  reports divergence instead of echoing the band.
- Guessed: nothing — all figures above are from named sheets,
  STATUS.md, or this slot's live /proc/meminfo read; the 401 MiB
  endpoint is flagged unsourced rather than corroborated.

FOLD: drafts/swarm81_mem_balloon.md — balloon still 6,443,824 kB live (~261 MiB avail 16:52Z, below brief's 401 floor; repo today 178–975 MiB failing + one 1693 MiB gate-B pass); gate B unchanged/unlowered, launches opportunistic on launch-minute pass; platform ask drafted (deflate to ≥4 GiB effective / 16 GiB tier / disclose policy), not sent.
