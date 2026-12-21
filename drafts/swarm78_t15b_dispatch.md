# swarm78 4/10 — t15 B diag dispatch audit (N=6200 cap1800 DISCARD)

Scope: ONLY this file. NO Lean/git/heavy CAS/dispatch run by author;
nothing committed/pushed/submitted. Audit of the t15 B launch
against defaults (`drafts/defaults_launch.md`), the launch card
(`drafts/t15_b_launch_exact.md`), swarm77 split-tree impl
(`drafts/swarm77_t15_splittree_impl.md`), gate queue
(`drafts/swarm77_gate_queue.md` §3), GHA queue
(`drafts/r1h1_gha_queue.md` item 5) and the actual workflow
(`.github/workflows/heavy-slot.yml`) + driver source
(`drafts/stoll_halving_v7.py`, read-only).

Labels with every t15 number: **GRH-conditional**
(certifyMode=0/certifyResult=0, certify unattempted), cond1=1 at
s=kerDim=5, kerSigmaDim=0, isoUsed=0, kerDimUpper=5, slack=7,
Stage-1/halving diag, not true-Ann; e=29, g=14, T=68, full reps
4,8,12,16,20,24,28,32 (Branch A y≡0 mod 4). Measured full tree
N=3460 EXIT:4 at 409.6s, rep32 depth1 hidden loss 4024 > budget
3392, true Lmax ≥4024 censored; no t15 cond2 claim exists.
EXIT:4 = precision exhaustion, never a cond2 failure. H2 OPEN.

## 1. Verdict: DO NOT DISPATCH AS-IS — two blockers, one decision

The **local** card is launch-exact and consistent with defaults.
The **GHA translation in `r1h1_gha_queue.md` item 5 is not**:
dispatching the driver directly through `heavy-slot.yml` will
fail deterministically, and even fixed, the workflow cannot
enforce the frozen cap1800 or the toy→calib→tree chain. A small
wrapper (new file, pushed with Jason approval) is required first.

- **Blocker 1 (fatal, measured in source): hardcoded gp path.**
  `GpPairingOracle.__init__` defaults
  `gp_binary=str(Path.home() / "miniforge3/envs/sage/bin/gp")`
  (`stoll_halving_v7.py:2725`, used at :2755); there is
  **no `--gp-binary` argument** (argparser :3612-3641). On a GHA
  runner `~/miniforge3/envs/sage/bin/gp` does not exist (workflow
  apt-installs `pari-gp`, i.e. `/usr/bin/gp`), so the first GP
  batch raises `PairingError: GP binary ... not found`
  (:2758-2760). Direct dispatch burns a serial slot for a
  guaranteed failure — and if dispatched tree-first (no toy), it
  burns it after representative-point setup at N=6200.
- **Blocker 2 (cap/chain not expressible):** workflow runs exactly
  one `python3 -u <target> <args>` under `/usr/bin/time -v`, with
  only job-level `timeout_minutes`. It has no inner
  `timeout 1800`, no toy (cap600) → calib-at-y0=16 (cap600) →
  tree sequence, no pin/shape/memgate asserts, no heartbeat, and
  uploads only `slot-out/` — the DISCARD export written to
  `drafts/..._DISCARD.json` would **not** be in the artifact.
  `timeout_minutes=60` (r1h1 queue item 5) silently doubles the
  frozen cap to 3600s; `timeout_minutes=30` kills the job at
  1800s *including* checkout+apt-install, i.e. an effective tree
  cap <1800 with likely no `EXIT:` line (job timeout ≠
  EXIT:124 record). Neither is cap1800 as authorised.
- **Decision flagged (§5): N-ceiling for leg H / prod**, not for
  B itself. B at N=6200 is settled; what B's Lmax may price
  (Np up to 6220 on a B success) is not.

## 2. Vs defaults — consistent, with the ceiling chain stated

- Defaults pick 3 (`defaults_launch.md`): B+C, reps 16,32,
  N=6200, cap1800 held, export discarded, C1 audit parallel,
  A/A′ and cap>1800 not authorised. Card matches exactly:
  reps16,32 only, `--N 6200 --guard 10` (budget 6132, stability
  pair 6200/6210 inside the driver), `timeout 1800`,
  `--gp-timeout 600`, DISCARD filename, no Q-verifier, no
  `--force`/`--allow-partition-union`. ✔
- Defaults pick 4 (gate B+D: MemAvailable ≥1024 MiB and
  SwapFree ≥512 MiB, logged, never lowered in-slot): card gate 3
  implements it and re-checks before the tree step; at card
  writing it **failed** (409216 kB avail). Gate queue §3 ranks B
  third (after R4b, phi) under the same gate. **GHA dispatch
  bypasses gate B entirely** (runner ~15 GiB): that is the point
  of GHA, but no sheet records Jason/main authorising gate-B
  retirement for this slot — defaults authorised B under gate B.
  Main must record the GHA substitution explicitly (gate B is a
  local-VM constraint, not a math constraint, so this is a
  bookkeeping authorisation, but it must not be silent).
- Launch order: defaults + gate queue + r1h1 queue all put R4b
  (cap600) before t15 B. Dispatching B first re-sequences;
  allowed only on the record with repricing reason.
- Pins re-verified by author (read-only sha256, 2026-12-21):
  driver `5aacec3d…a7f9`, helper `a5143aeb…da07`, Selmer
  `ab734961…c3` — all match card gate 4 verbatim. DISCARD/log
  names absent locally. ✔ (Pushed-head presence NOT verified —
  no git in scope; see §4.)
- Acceptance readings pre-registered (card §4): EXIT:0 proves
  only subset Lmax/Y16=Y32/stability, prices prod
  Np=ceil10(68+Lmax+15); EXIT:4 = slope-scaled transfer
  (~7000–7500) corroborated, ceiling reached, fresh Jason
  decision; EXIT:124 = wall-censored, C1/split mandatory;
  calib fail at y0=16 stops pre-tree. Audit concurs; subset
  `cond2=1 constancy=mod4` tokens quarantined by DISCARD name +
  no verifier + scoped quoting. ✔

## 3. Vs swarm77 split-tree impl — B is its input, not its launch

- Split-tree spec authorises nothing and **requires B EXIT:0
  with per-rep L32** (not pooled 16/32 max) to define
  `Np=ceil10(L32+83)`; B EXIT:4/124 ⇒ spec does not launch
  (split saves wall, not rep32 loss). B dispatch therefore must
  preserve **per-rep** NODE losses in the returned log — the
  card's Step-4 extraction does this locally; a GHA wrapper must
  emit the same extraction into `slot.log` (or upload the full
  log) or L32/L16 separation is lost. ⚠ wrapper requirement.
- Pure C1 dedup remains UNSOUND standalone (audit verdict via
  swarm77 §6); B+C's "C" is now split-tree/per-class-N
  SOUND-WITH-VERIFY. Nothing in B's dispatch may cite C1 dedup
  as revived. Legs H [4,8,16,32]@Np / L [12,20,24,28]@1200,
  cap_H/cap_L per-leg (default 1800/1800, unconfirmed),
  assembly verifier as sole constancy/cond2 emitter — all
  post-B, none authorised by B's dispatch.
- Calib points accumulate: B exercises y0=16; leg L would need
  y0=12 (unexercised). B calib success does not pre-clear leg L.

## 4. Exact GHA args — only via wrapper; direct form shown to forbid it

**Forbidden (fails Blocker 1, violates Blocker 2):**
`kind=python target=drafts/stoll_halving_v7.py
args="--t 15 --selmer-json drafts/t15_selmer_fast_v3.json
--disk-mod 4 --disk-residue 0 --disk-reps 16,32 --N 6200
--guard 10 --depth-cap 40 --branch A --sqrt-sign 1 --d0-a 0,1
--d0-b 1 --gp-helper drafts/stoll_halving_hilbert_fast.gp
--gp-timeout 600 --output drafts/stoll_q_t15_subsetdiag16_32_v7_n6200_export_DISCARD.json"
timeout_minutes=60` — do not dispatch this.

**Required wrapper** (new desk file, e.g.
`drafts/t15_b_gha_wrapper.py`; author did not write it — scope):
main/Jason-approved push first, then one dispatch. Wrapper must,
in order, fail-closed, all output to stdout (→ `slot.log`):
1. Print head sha, `gp --version` (apt PARI ≠ Sage-env 2.17.4 —
   provenance rides the log; version drift vs local runs stated
   in every quote), sha256 of driver/helper/Selmer vs card pins
   (drift = EXIT nonzero before any GP call), norm-audit ref
   `OBLIGATIONS.md:730-row48-norm-audit-star-discharged-corrected-normTest-t15_selmer_fast_v3.gp:706-isoUsed=0`,
   export-shape asserts (card §3 python block verbatim).
2. Fix gp path **without patching the pinned driver**: create
   `~/miniforge3/envs/sage/bin/gp` as symlink to `$(command -v gp)`
   (runner-only, driver pin intact), assert `test -x` on both.
   (Alternative — driver patch for `--gp-binary`/env — breaks
   pin `5aacec3d…`, forces toy/calib reprice on new pin; not
   recommended for a diag slot.)
3. Chain with inner caps exactly as card: toy
   `--toy-batch --t 15 --N 190 --gp-timeout 300` under
   `timeout 600`; calib `--calibration-only … --disk-reps 16,32
   --N 190 --guard 10 …` under `timeout 600`, require
   `y0=16 calib=1`; tree under **`timeout 1800`** with args
   exactly as in the forbidden block above except
   `--output slot-out/stoll_q_t15_subsetdiag16_32_v7_n6200_export_DISCARD.json`
   (inside `slot-out/` so the artifact carries it; DISCARD name
   retained). Each step: echo START line (card wording, plus
   `GHA runner, gate-B substituted, gp=apt`), `EXIT:$?` after;
   any non-zero toy/calib EXIT stops the chain (tree not run).
4. After tree (any EXIT): Step-4 extraction verbatim (max NODE
   loss by rep/stage, deepest depth per rep) into stdout, so
   per-rep L16/L32 survive even if export is DISCARDed.
   No verifier step. Wrapper exit code = tree EXIT (124/4
   preserved, never masked to 0).

**Dispatch (main only, after wrapper+inputs verified at pushed
head, R4b done or re-sequencing recorded, no other heavy-slot
run live — one at a time, watch to completion, download
artifact before next dispatch):**

```sh
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=python \
  -f target=drafts/t15_b_gha_wrapper.py \
  -f args="" \
  -f timeout_minutes=60
# timeout_minutes=60 is JOB headroom only (checkout+apt+toy600
# +calib600+tree1800 = 3000s + overhead); the frozen cap1800 is
# enforced by the wrapper's inner timeout, recorded as EXIT:124.
# Never raise inner cap to fill the job window.
```

Pre-dispatch checks main must log: wrapper/driver/helper/Selmer
present at pushed head with card pins (commit/push only with
Jason approval for that push — "defaults go" is not push
approval); no live/pending heavy-slot run (concurrency group
`heavy-slot`, `cancel-in-progress: false` in yml — pending runs
queue, and r1h1 queue records a pending run cancelled by a newer
dispatch, so serial discipline is main's, not the workflow's);
GHA-for-gate-B substitution recorded (§2).

## 5. N-ceiling decision — flagged, split in two

- **B's ceiling: settled.** Defaults left it owed; card records
  Jason delegating ("Your choice") and main setting **N ceiling
  6200, cap1800 frozen**; EXIT:4 at 6200 authorises no N=6400,
  no rerun — abandon/structural/cap-raise is a fresh Jason
  decision. Dispatch at 6200 needs no further ceiling input. ✔
- **Leg-H/prod ceiling: Jason-owed, decide before B returns**
  (swarm77 §6, arithmetic): `Np=ceil10(L32+83) > 6200` iff
  `L32 ≥ 6118`, while B EXIT:0 allows `L32 ≤ 6132` — a B success
  can price Np ∈ {6210, 6220}, the +15 margin crossing the
  ceiling. Options: (A) hard ceiling — leg H at min(Np,6200)
  with reduced margin stated, or no launch; (B) B-only ceiling
  — leg H at formula Np, leg L 1200/1210, cap_H/cap_L confirmed
  (1800/leg vs 1800 combined also unrecorded); (C) hold for
  O1-patch/cap-raise comparison. **B EXIT:0 must not be read as
  authorising Np>6200 or any leg launch**; wrapper/STATUS fold
  must carry that sentence with the Lmax quote.
- Also owed with it: assembly-certificate downstream consumption
  (Q-verifier/Lean bridge) before any split-tree leg (swarm77
  §6(3)) — not a B-dispatch blocker, a leg-launch blocker.

## 6. Launch checklist (main)

- [ ] R4b reported, or B-first re-sequencing recorded.
- [ ] GHA substitution for gate B recorded; serial slot free.
- [ ] Wrapper written to §4 spec, reviewed, pushed with Jason
      approval; pins at pushed head = card pins.
- [ ] Dispatch exactly §4 block; watch; download artifact.
- [ ] Fold same turn: gate/substitution line, gp version, pins,
      toy/calib RESULTs, tree RESULT/EXIT verbatim, per-rep
      L16/L32 + depths, peak RSS/elapsed, DISCARD export sha —
      all with "subset-diag reps16,32 export-discarded
      GRH-conditional s=kerDim=5 isoUsed=0" scope; no cond2 row.
- [ ] N-ceiling (leg H) put to Jason before/with B fold (§5).

## Friction footer

- Slowed by: the GHA queue sheet priced B as "halving driver per
  card, timeout 60" without checking the driver against the
  runner — the hardcoded Sage gp path and the cap/chain mismatch
  were only visible by reading driver source + workflow together.
  Three sheets (defaults/card/gate-queue) agree locally; the
  fourth (GHA queue) silently changed venue, gate, and cap.
- Guessed: symlink fix preserves driver behaviour under apt PARI
  (version differs from Sage-env gp — toy/calib in-chain are the
  check, and their RESULTs must be compared to local shapes
  before tree output is quoted); job overhead fits the 60-min
  window alongside 3000s of inner caps (apt install measured in
  prior runs, not re-measured here).
- Rule that would help: any queue sheet moving a slot to a new
  venue (local→GHA) must re-verify, in the sheet, (i) every
  hardcoded binary path in the target, (ii) cap enforcement
  mechanism at the new venue, (iii) which artefacts the venue
  actually returns — venue change = launch-card rewrite, not a
  timeout number.
