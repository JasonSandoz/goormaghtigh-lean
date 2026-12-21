# C19 toy queue — memory gate measurement + exact preflight + ordering

Date: 2026-12-20 ~00:49 PST (08:49 UTC). Scope: this file only; no Lean,
no git, no heavy CAS run, nothing committed. Queue source:
`drafts/c19_halving_exec.md` Steps A–B, `drafts/coleman_trueann_next.md`
§§3–4. **The toy was not run in this slot.**

## 0. Verdict: the gate as written cannot pass on this VM — do not launch, do not silently waive

Written gate (`c19_halving_exec.md` §1, `coleman_trueann_next.md` §4):
helper sets `default(parisize, 4000000000)`, therefore confirm
**free memory ≥ 4 GB** before launch.

Measured now: MemAvailable ≈ **324 MiB**. The gate fails by >12×, and
§1 shows it will keep failing for a structural reason (balloon), not
because a job is hogging RAM. Two honest options, main/Jason picks:

- **(A) Keep the literal gate:** C19 toy stays queued until the host
  deflates the balloon / VM gets more RAM. No repo-side action fixes it.
- **(B) Amend the gate (recommended, needs explicit main approval —
  it is a gate change, not a parisize shrink):** parisize stays
  4,000,000,000 untouched; replace "free ≥ 4 GB" with the measured-RSS
  preflight in §3. Rationale in §2: parisize is a virtual stack cap,
  and deg-37 GP with this exact parisize already ran to EXIT:0 on this
  VM today. The toy batch is itself the cheapest deg-37 RSS probe;
  wrap it in `/usr/bin/time -v` so its peak RSS becomes the priced
  number for calibration/tree instead of a guessed 4 GB.

Until (A) clears or (B) is approved: **toy stays queued.** Launching
under the current text, or quietly reinterpreting "free" to pass,
both violate the queue note ("do not launch into swap or shrink
parisize silently" — shrinking the *gate* silently is the same sin).

## 1. What eats the RAM (measured 2026-12-20 08:48–08:49 UTC)

`free -m`: total 7997, used 7672, free 237, buff/cache 451,
**available 324**, swap total 1023 / used 151 / free 872 (MiB).
`/proc/meminfo` decomposition of MemTotal 8,189,768 kB:

| consumer | kB | share | notes |
|---|---|---|---|
| **Balloon** | **6,443,824** | **79%** | virtio-balloon pages reclaimed by host; not any process |
| AnonPages | 624,040 | 7.6% | all processes together |
| Cached | 372,444 | 4.5% | reclaimable file cache |
| Slab | 233,380 | 2.8% | kernel (93,508 reclaimable) |
| Swap used | ~151 MiB | — | zswap-backed (Zswapped 106,732 kB) |

Top RSS: `hatch` daemon 363,092 kB, `hatch-execd` 18,932 kB, systemd
11,384 kB — nothing else above 11 MB. **No gp/sage/lean/python CAS
process was running** (`ps` grep empty). Load 0.49/0.80/1.03, 4 CPUs,
`/proc/pressure/memory` avg10/60/300 all 0.00, `vm.swappiness=1`,
`vm.overcommit_memory=0`, Committed_AS 3,564,884 kB < CommitLimit
5,143,456 kB.

So: effective RAM ≈ 8.19 GB − 6.44 GB balloon ≈ **1.75 GB**, of which
~0.62 GB anon + 0.37 GB cache + 0.23 GB slab leaves the observed
~0.32 GB available. "Used 7.5 GiB" in `free -h` is balloon accounting,
not workload. Killing/restarting repo jobs frees ~nothing; only the
host balloon target moves this number. Corollary: every other
"confirm free ≥ 4 GB / parisize headroom" line in the repo
(`c19_halving_runbook.md`, `cas_queue_plan.md`, exporter sheets) is
equally unpassable as written on this VM — they were all presumably
satisfied in practice by the §2 behaviour, unrecorded.

## 2. Why parisize ≠ resident need (evidence, not assertion)

- `drafts/stoll_halving_hilbert_fast.gp:142`:
  `default(parisize, 4000000000);` — PARI main-stack *size cap*. GP
  reserves/maps the stack; resident pages are only those touched.
  The C19 exporter log line is literally
  `Warning: new stack size = 4000000000 (3814.697 Mbytes)`.
- **Deg-37 precedent today:** `drafts/pari_20261219_c19_selmer_export2.log`
  (08:13 UTC) ran the C19 exporter (`c19_exporter_port.gp:57`, same
  parisize 4 GB, deg 37, full Selmer+σ) to `EXIT:0`,
  `JSON_WRITTEN … af8a7938…`. That is a heavier deg-37 GP workload
  than one toy pairing batch, on this same ballooned VM.
- **Same-hour precedent:** t6 diagnostic
  (`drafts/halving_t6_diag_n260_20261220.log`, start 08:47:41 UTC)
  logged `available 370Mi` at launch, ran many GP batches through
  depth 1, and ended `EXIT:4` on precision exhaustion
  (halve rep=16, loss_from_N=214) — a math stop, not OOM/killed.
- Caveat, stated plainly: neither precedent *measures* peak RSS, and
  C19 toy Gram cost is unpriced (halDim = deg+2 = 39; runbook proxy
  ~1400 ideallog at C13 scaled up). That is exactly what the toy
  measures — under option (B) it must therefore run as a *probe*:
  single batch, existing caps, `/usr/bin/time -v`, no calibration or
  tree auto-chained behind it in the same slot.

## 3. Exact preflight (light, no CAS; run same turn as any launch)

All must pass; any FAIL = toy stays queued, record which line failed.

```sh
cd ~/workspace/goormaghtigh-lean
# 1. One heavy CAS machine-wide: expect NO output
pgrep -af 'gp|sage|lean|lake|stoll_halving' | grep -v pgrep
# 2. Pins (c19_halving_exec.md §0)
sha256sum drafts/c19_selmer_export.json
#    must be af8a79385febcfdfe73fe8e2eebe74fed14ee5752e2b0828554928c2b70c3286
grep -E 'PASS|VERIFY_EXIT' drafts/c19_verify.log   # PASS, VERIFY_EXIT:0
ls drafts/stoll_q_c19_export.json drafts/stoll_q_c19_toy_*.log
#    both must be ABSENT (verified absent 08:49 UTC; hence no --force,
#    and a pre-existing toy log means someone already ran it — STOP, read it)
ls -l ~/miniforge3/envs/sage/bin/gp   # driver hardcodes this path
#    (stoll_halving.py GpPairingOracle default); PATH export is belt-and-braces
# 3. Memory snapshot into the log header (the measurement, not a vibe)
free -m; grep -E 'MemAvailable|Balloon|SwapFree' /proc/meminfo
# 4. Step A self-tests (light Python, no GP)
python3 drafts/stoll_halving.py --self-test
python3 drafts/stoll_q_verifier.py --self-test   # both exit 0
```

Gate values:
- Under (A): MemAvailable ≥ 4 GiB. **Fails now (324 MiB).**
- Under (B) if approved: MemAvailable ≥ 256 MiB **and** SwapFree
  ≥ 512 MiB **and** step-1 empty, at launch minute (not an hour
  earlier — balloon/available drifted 370→324 MiB within the hour).
  256 MiB is set below today's observed 324–370 MiB band so the gate
  tests "VM in its normal state, nothing else running", while swap
  headroom absorbs a transient; it is *not* a claim the batch needs
  <256 MiB — peak RSS is what the probe records.

Launch (only after gate decision; verbatim from `c19_halving_exec.md`
§3 plus the RSS wrapper — caps unchanged, fast helper explicit,
no disk flags / no `--output`, actual run date in filename):

```sh
timeout 900 /usr/bin/time -v python3 drafts/stoll_halving.py --toy-batch \
  --t 19 --selmer-json drafts/c19_selmer_export.json \
  --N 230 --guard 10 --branch B --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp \
  --gp-timeout 600 \
  > drafts/stoll_q_c19_toy_20261220.log 2>&1; echo "EXIT:$?" >> drafts/stoll_q_c19_toy_20261220.log
```

Acceptance: preflight line `t=19 s=6 kerSigmaDim=0 rankSigma=6
sigmaD0_nonzero=1 mode=toy_batch … N=230 floor=84 reps=[]`,
`RESULT stoll_q_toy t=19 s=6 mu1_zero=1 mu_minus_z_sigmaD0=1
newton_e=37 newton_f=1 nprimes=1 pass=1`, `EXIT:0`. Record from the
same log: wall time (>~300 s ⇒ reprice calibration/tree caps, do not
raise them) and `Maximum resident set size` — that RSS number then
replaces the 4 GB guess in every downstream C19 gate. OOM/killed
(EXIT 137 / no RESULT) = record + stop; it would falsify §2's
precedent argument and reinstate (A) pending a Jason machine decision.
Toy PASS is not cond2, not calibration, not tree — each is a fresh
serialized slot with its own preflight.

## 4. Ordering vs t6 diagnostic and Sage t8

- **t6 diagnostic: already done, no slot owed.** N=260 run finished
  EXIT:4 (precision, §2) before this sheet was written; per-node
  logging worked (rep/depth/path/deg_a/loss_from_N all present), so
  the deliverable now is light analysis/repricing off
  `halving_t6_diag_n260_20261220.log`, which needs no CAS slot and
  must not be rerun at N=260. It neither blocks nor is blocked by C19.
- **Sage t8 p3 export: ahead of C19 toy in the CAS queue.**
  `coleman_trueann_next.md` §§3/5: t8 is unconditional, first Sage
  slot, row half of a promotable curve; C19 is GRH + isoUsed=1
  (kerDimUpper=7), "least promotable of the three", and its toy PASS
  unblocks only C19 calibration. Queue order by promotability, not
  file recency: **(1) t8 Sage, (2) C19 toy, (3) C19 calibration/tree
  only after toy RSS/wall-time repricing.** Exception: if the t8 Sage
  slot is not launch-ready (script/preflight pending) and main has
  approved gate (B), the toy is a legitimate bounded filler for the
  idle slot — but that is main's explicit call, not a default jump.
- Sage gets the same treatment when its slot comes: record
  MemAvailable/Balloon + `/usr/bin/time -v` peak RSS in its log;
  full Sage startup is plausibly the largest RSS consumer in the
  queue and currently has no measured number either.
- Lean checks remain serialized main-only and are not part of this
  CAS ordering; no Lean job may overlap the toy launch minute
  (preflight step 1).

## Friction footer

- Slowed by: the queue gate ("free ≥ 4 GB") reads as a workload
  condition but is actually a host-balloon condition — `free -h`
  alone (used 7.5 GiB, top process 350 MB) looks contradictory until
  `/proc/meminfo` Balloon is checked; three docs repeat the gate
  (`c19_halving_exec.md`, `c19_halving_runbook.md`,
  `coleman_trueann_next.md`) and none records that deg-37 GP already
  ran under it today.
- Guessed: the (B) thresholds (256 MiB available / 512 MiB swap-free)
  are set from today's observed band, not from a measured C19 batch
  RSS — that number does not exist yet, which is the point of the
  probe; if peak RSS comes back ≫ available, (B) was wrong and (A)
  reinstates.
- Rule that would help: every CAS queue note states its memory gate
  as *measured peak RSS of the last comparable run + MemAvailable/
  Balloon at launch*, never as parisize; and every GP/Sage log header
  carries `free -m` + Balloon + `/usr/bin/time -v` max RSS, so the
  next gate is priced from logs instead of re-derived per slot.
