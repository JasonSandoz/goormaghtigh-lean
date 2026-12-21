# Swarm77 gate queue — main-only ordered queue under gate B (HOLD)

**Status: HOLD — launch nothing below.** Brief reading
MemAvailable **284 MiB**; re-read while writing 269,280 kB
(≈263 MiB), SwapFree 732,820 kB (≈715 MiB). Either way
MemAvailable < 1024 MiB, so gate B fails. The lower/fresher
reading governs; a stale higher reading never launches a slot.
This sheet runs nothing (no Lean/git/heavy CAS); it is the
order main executes when a deflation window opens.

## Gate B — common preconditions, every slot, no exceptions

A slot is eligible only if **all** hold at its launch minute:

1. `MemAvailable >= 1024 MiB` (≥1,048,576 kB) **and**
   `SwapFree >= 512 MiB` (≥524,288 kB), read fresh from
   `/proc/meminfo` (MemAvailable, never MemFree/`free` free
   column) and logged in the slot's START/header line with
   the gate named. Below either: record readings, wait.
   Thresholds never lowered in-slot.
2. **One heavy job at a time**: no other heavy CAS or Lean
   live; Lean slots additionally swarm-quiesced, main-only,
   serialized. Main holds foreground to EXIT (no detachment).
3. Caps/N/parisize below are **frozen**. Timeout/OOM is a
   recorded result: never extend cap, raise N, shrink
   parisize to fit, or retry same shape in-slot. Any change
   is a fresh pre-registered decision (Jason where the slot
   sheet says so).
4. Pins re-verified at launch (sha256/existence per slot
   sheet); drift = stop, do not adapt silently. Fresh log
   names, never overwrite a prior log; START without EXIT
   = not run/not checked; missing RESULT = failure even on
   EXIT:0. Acceptance = RESULT + export/log + verifier in
   the same slot, never a RESULT line alone.
5. **Stricter slot gates survive gate B.** Gate B is the
   queue's floor, not a leveller: slots 2 and 4 keep their
   ≥2 GiB gates (below). Rank is priority **among eligible
   slots**: if gate B passes at 1024–2047 MiB, slots 2/4 are
   ineligible that window and main proceeds to the next
   eligible slot rather than idling the window; skipped
   slots keep their rank for the next window. A slot
   finishing never auto-launches the next — main re-reads
   the gate and the previous EXIT/log first.

## Ordered queue

### 1. R4b t9 diag — cap 600s
Card: `drafts/t9_r4b_launch_exact.md`. Preconditions: gate B;
`drafts/certify_one.gp` sha256 starts `ed07a4fe` (mismatch =
stop); Sage-env `gp`; fresh log
`drafts/pari_20261221_t9_certify_diag2.log` (never overwrite
the 2026-12-19 expiry log); `T=9 MODE=diag`, `/usr/bin/time -v`
peak RSS + heartbeat timestamps logged — the differing
discipline vs the earlier cap600 expiry (stage localisation
already known: Phase 1, last passing p≈12.5M/47.7M) is gate
readings + RSS + passing-p rate under known memory.
Acceptance: `RESULT t9_certify mode=diag … clgp=2 fu=8` with
EXIT:0, or recorded EXIT:124; log+sha+gate line is the export.
Pays no field alone, t9 stays GRH-labelled; R4d held until
this reports, longer reruns not authorized.

### 2. phi t10 Lean check — cap 600s, gate ≥2 GiB (stricter)
Wrapper: `drafts/phi_t10_check_wrapper.py` (dry-run first, no
Lean/no log). Preconditions: gate B **and** MemAvailable
≥2 GiB (2,097,152 kB) at launch minute — gate B+D governs
heavy CAS and did **not** retire this Lean gate
(`drafts/defaults_fold_status.md`); lowering it is a Jason
decision. Split bytes pinned: `drafts/h2_phi_t10_bridge.lean`
sha256 `e98d6cac…`, generator `--check` byte-identical PASS;
drift = stop and re-pin on a new card. Serialized main-only,
swarm/CAS quiesced, `~/.elan/bin/lean -j1 -s65536` via the
wrapper (not `h2_check.sh`, inner cap 3600), fresh
`check_<date>_phi_t10_split_resume<N>.log` opened O_EXCL.
Never retry the monolith shape (OOM EXIT:-9, ~5.7–6.0 GiB
peak). EXIT:-9/124 at `row_ok_4` = inconclusive, then further
split or Jason gate decision — no same-shape retry, no cap
raise. EXIT:0 alone accepts nothing: axioms gate, then
mutations M1–M6, before any φ/t10/δ claim moves
(emitted ≠ checked until then).

### 3. t15 B worst-reps diag — cap 1800s
Card: `drafts/t15_b_launch_exact.md`. Preconditions: gate B,
re-checked before the tree step; main foreground hold ≥~35
min; reps **16,32 only** at **N=6200** (ceiling set by main
under Jason's delegation, frozen — EXIT:4 at 6200 authorises
no N=6400/rerun; abandon/structural/cap-raise is a fresh
Jason decision); A/A′ and cap >1800 not authorized. Pins:
driver `5aacec3d…`, helper `a5143aeb…`, Selmer JSON
`ab734961…` (full hashes on card; drift = stop + reprice +
toy/calib rerun); export shape asserted in-block (cond1=true,
s=kerDim=5, kerSigmaDim=0, isoUsed=0, slack=7, GRH-conditional);
norm-audit ref echoed verbatim; gp =
`/home/hatch/miniforge3/envs/sage/bin/gp`, never bare `gp`;
output names absent. Subset export discarded — yields no
cond2 row, must not wear the mod-4 constancy label; success
= measured Lmax/depth/per-rep losses pricing prod exactly.
C1 audit runs in the swarm lane alongside, no heavy CAS.

### 4. t9 paircheck — cap 300s, gate ≥2 GiB (stricter)
Sheets: `drafts/t9_paircheck_queue.md` (mechanics govern) +
`drafts/t9_paircheck_sheet.md` (mathematics/signs govern).
Preconditions: gate B **and** MemAvailable ≥2 GiB
(2,097,152 kB; parisize 1 GB + nfinit headroom — do not
shrink parisize silently); no concurrent heavy CAS/Lean;
pins abort on drift (input `drafts/t9_selmer_fast_v3.json` +
exporter/log/verify greps per queue sheet §1–2:
cond1=0, kerDim=4, threshold=6, slack=2, s=4); generator
written and sha256-recorded in-slot, stale-constant grep
before GP runs; dated log/verify names `test ! -e`-guarded.
Acceptance: `RESULT t9_cond1_paircheck v_all_plus=1
d0_pattern_ok=1 calls=38` + verifier PASS same slot.
Expiry EXIT:124 = record + diagnose + reprice, never extend.

### 5. t3 probe (G1 field probe) — cap 300s
Sheets: `drafts/smallt_t3_probe_script.md` (exact command
verbatim from `drafts/t3_next_exact.md` §1 — do not fork).
Preconditions: gate B; t3 certify already done
(`drafts/pari_20261219_t3_certify_toy2.log`, cert=1) — do not
rerun; field-probe log absent (it is the next artefact, not
another sheet); parisize 2e9 as scripted. Acceptance before
any G2 Selmer: RESULT + EXIT:0, disc=2^8·3^5·23=1430784,
zk/clgp/fu and dec at p=2,3,23 as sheeted, equivalence
written down not eyeballed; amb/targets for G2 come only
from this log. EXIT:124 at cap300 = recorded finding
(deg-5 expiry vs certify 24ms), no in-slot extension.
Expected FAIL_ker_above_threshold downstream (threshold 0,
slack −1) is the rank-1 route, not a bug.

### 6. delta t16 Slot V — cap 300s
Cards: `drafts/delta_t16_slotv_exact.md` +
`drafts/r2_slotv_t16_run_card.md` §2 wrapper with variant B
(`GATE_MI=1024; SWAP_REQ_MI=512`) — if the cards disagree on
a pin, stop, launch off neither. Preconditions: gate B
logged in START as `memGate=pass(>=1024Mi+swapFree>=512Mi)`;
script `drafts/t16_sgen_valuations.gp` + export
`drafts/t16_selmer_fast_v3.json` sha256 pins re-hashed
(wrapper + in-script; drift refuses pre-log, log name
unburned, REFUSE recorded verbatim); log
`drafts/pari_20261220_t16_sgen_valuations.log` absent;
parisize 2e9 pinned, never shrunk to fit. Acceptance
conjunctive: EXIT:0 + stages V0/V1/… + RESULT line parsed
from log (missing RESULT = failure on EXIT:0; 124 = cap
timeout; 137/139 or no EXIT = silent-death class). Slot
never reported "ran" without START + EXIT both in log.

### 7. W1 checks A–D — cap 900s per check, serialized
Card: `drafts/w1_gate_call_20261221.md`. Preconditions: gate
B **as option B** (`reqFree=1024Mi` + SwapFree ≥512 MiB) —
option B needs the approval recorded in the Check A header
before launch; without it W1 is ineligible (never fall back
silently to the 300 Mi option A). Swarm/heavy CAS quiesced;
gate **re-read before each check A–D**, stop on first
non-EXIT:0, one variable per check; real margin above gate
required (avail at/near gate = defer). Preflight: target +
glue sha256 re-pinned vs card §1 (drift = STOP), Lean 4.34.1
via `~/.elan/bin/lean`, oleans present (missing/stale is a
separate pre-slot), four log names `test ! -e`-guarded
(`check_20261221_assembly_w1_{glue,fields,axioms,mutations}.log`),
`timeout 900 ~/.elan/bin/lean -j1 -s65536` with verbatim
LEAN_PATH, peak-RSS wrapper mandatory (first Class-M RSS
measurement), not `h2_check.sh` as-is. Order A glue → B
fields/ht6 deletion (EXIT:0 = landing, docs fold same turn,
never before) → C axioms → D mutations (1–3 expect
MUT_EXIT:1, 4 expects MUT_EXIT:0). Cap expiry/OOM = record +
reprice gate upward, never same-gate retry or cap raise.
W1 closes no curve/branch/H2; BridgeInputs 10 → 8 fields only.

## While HOLD lasts
Swarm lane fills with non-CAS/non-Lean work only; no slot
above is pre-launched, detached, or queued in a wrapper that
could fire under a stale reading. Next action is main's:
re-read `/proc/meminfo` at a deflation window, launch the
highest-ranked **eligible** slot, log gate + readings, hold
to EXIT, then re-gate before the next. Nothing here
authorizes commit/push/submission.

## Friction footer
- Trouble: brief reading (284 MiB) and live re-read
  (≈263 MiB) differ, and two slots (phi, paircheck) carry
  ≥2 GiB gates stricter than the queue's gate B — a flat
  "launch in order at gate B" reading would either idle a
  1024–2047 MiB window behind phi or silently lower two
  gates Jason never lowered.
- Rule: queue sheets state the floor gate, every stricter
  per-slot gate, and the skip rule (rank = priority among
  eligible; skipped slots keep rank) in the header block,
  and quote the freshest reading with the stale one named.
- Expected effect: main can spend the first deflation
  window immediately on the highest eligible slot with no
  gate reinterpretation at launch time. Measure: first
  launch log names gate B + both readings (+ stricter gate
  where applicable) and matches this order or records why
  a higher slot was ineligible.
- Guessed: skip-vs-block semantics (priority-among-eligible)
  — main may override to strict head-of-line on the record;
  all caps/gates/pins quoted from the slot sheets above.
