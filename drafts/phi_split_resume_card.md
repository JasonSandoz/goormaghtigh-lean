# Phi split resume card — t10 (H2 swarm73 8/10, 2026-12-21)

Executor: **main agent only**, serialized Lean, swarm/heavy CAS
quiesced, one Lean job at a time. This card's author ran no
Lean/git/CAS and committed nothing. Nothing committed/pushed/
submitted without Jason approval.

## 0. Known state (disk-verified for this card)

- Split bridge emitted: `drafts/h2_phi_t10_bridge.lean`,
  644 lines / 22781 B, sha256
  `e98d6cacc17c4861dc8fc97a39ac1d8c35e1a4db3c210a21dfa0d8224bfda053`,
  generator `--check` byte-identical PASS
  (`drafts/gen_phi_t10_split_20261220.log`: EMITTED + CHECK OK,
  same sha). Import-free; ten per-row `row_ok_i` `decide +kernel`
  cheap-first in order 2,3,6,9,0,1,7,8,5,4 (`row_ok_4`, deg-17,
  last, :606), `rows_ok` assembled by `simp only […, Bool.true_and]`
  (:609–620), no decide on `certRows.all`.
- Prior Lean attempt **interrupted, not failed, not passed**:
  `drafts/check_20261220_phi_t10_split.log` contains only
  `START phi_t10_split 2026-12-20T17:30:41Z`, the `e98d6cac…`
  sha line, and `MemAvailable: 2087820 kB` — **no EXIT line**.
  START without EXIT = not checked; zero φ claim moves.
- Note the arithmetic: 2087820 kB = 1.991 GiB, i.e. **9332 kB
  below** the ≥2 GiB gate (2097152 kB) in §1. That attempt
  therefore does not satisfy this card's gate and must not be
  cited as a ≥2 GiB data point, whatever interrupted it.
- Monolith predecessor (superseded sha `9d857cb2…`): OOM-killed
  `EXIT:-9`, wall 73.04 s, `peak_rss_kb 6014260` (≈5.7 GiB) from
  avail 349824 kB under a 300Mi PASS
  (`drafts/check_20261220_phi_t10_bridge.log`). The 300Mi gate
  is void for φ until the split's peak is measured <1 GiB.
- Ceiling, unchanged by any outcome below: t10 φ finite layer
  only; δ_unit^hi = 0 conditional on labelled inputs absent
  from the file; δ_class open at t10 (slack 5, shave 3 owed
  conditional on unproved 2-tower finiteness if GS-routed);
  σ/cond2 at t10 not de-conditioned; GRH label unmoved;
  emitted ≠ checked ≠ accepted.

## 1. Resume gate — ALL must hold at launch minute, else defer

1. **MemAvailable ≥ 2 GiB = 2097152 kB**, re-read from
   `/proc/meminfo` in the launch minute (not a sheet value,
   not minutes-old). Below gate = defer and log the deferral;
   do not lower the gate silently — lowering it, or any cap
   change, is a Jason decision. (≥2 GiB holds until a measured
   split peak <1 GiB reprices it; `drafts/lean_slot_queue.md`
   L4, `drafts/phi_lean_oom_redesign.md` §5.)
2. Swarm + heavy CAS quiesced; no other Lean/CAS job live.
3. Bytes unchanged: `sha256sum drafts/h2_phi_t10_bridge.lean`
   = `e98d6cac…da053` above, 22781 B / 644 lines. Drift =
   stop; never hand-edit the emitted file, never re-pin
   silently — regenerate via `drafts/gen_phi_bridge.py` +
   `--check` and re-issue this card at the new sha.
4. `test -x ~/.elan/bin/lean` (bare `lean` is not on PATH,
   EXIT:127 trap); resolved lean path echoed in the log header.
5. **New log name, never overwrite.** First choice:
   `drafts/check_20261221_phi_t10_split_resume1.log`
   (absent at card-writing time). Guard with `test ! -e` on the
   exact name before launch; if it exists, increment the
   `resume<N>` suffix (and the date if the run date differs)
   and record the actual name in the header. In particular
   never overwrite `check_20261220_phi_t10_split.log` (the
   interrupted attempt) or `check_20261220_phi_t10_bridge.log`
   (the monolith OOM log). Same rule for every axioms/mutation
   log in §3.
6. Cap and wrapper pre-registered as in §2 before launch;
   no mid-run extension.

## 2. Exact run shape — cap600 + peak-RSS wrapper

- **Cap: 600 s** (`timeout 600` semantics), unchanged. Do not
  raise it on a timeout/OOM — see §4.
- **Peak RSS wrapper: python
  `resource.getrusage(RUSAGE_CHILDREN).ru_maxrss`** (KiB on
  Linux; semantics = max RSS of the largest waited-for child,
  stated in the log). `/usr/bin/time` does not exist on this
  host (EXIT:127 precedent) — never prescribe `/usr/bin/time -v`.
- Do **not** invoke bare `./h2_check.sh` for this slot: as
  written it carries an inner `timeout 3600`, writes its log
  via `tee` (overwrites), and records no peak RSS — all three
  violate this card. Either run the import-free file directly
  under the wrapper below, or first amend the harness so the
  effective cap is 600, the log is opened no-overwrite, and
  peak RSS is recorded, and say so in the header.
- Header (computed, not asserted): START timestamp, step,
  `cap=600`, launch-minute `avail_kb=`/`swapFree_kb=`/
  `balloon_kb=` from `/proc/meminfo`, `reqFree_kb=2097152`,
  `memGate=PASS/FAIL` computed from that avail (FAIL = defer,
  stop), sha256 of exact bytes checked, resolved `lean_path=`,
  `mutations_pre_registered=` (§3). Footer, mandatory:
  `wall_s=`, `peak_rss_kb=`, `EXIT:<n>`. Missing EXIT line =
  failure/interrupted even if the process exits 0; EXIT:0 with
  only a version banner / no resolved-path token = header
  FAIL, not a PASS.
- Lean invocation shape: `~/.elan/bin/lean -j1 -s65536
  drafts/h2_phi_t10_bridge.lean` (import-free, so no LEAN_PATH
  closure is needed; if main routes through the harness
  instead, record the LEAN_PATH used). No `native_decide`
  anywhere; no hand edits.
- One attempt per gate window. Stop on first non-EXIT:0;
  one variable per check.

## 3. Owed after EXIT:0 — axioms, then mutations (in this order)

An EXIT:0 alone accepts nothing. Before any claim moves:

1. **Axioms gate** (serialized, same gate/wrapper/new-log
   discipline; suggested first name
   `drafts/check_20261221_phi_t10_split_axioms1.log`,
   `test ! -e` guarded): scratch check, no `#print axioms`
   added to the emitted file; expectation pre-stated in the
   header before the run — standard axioms only
   (`propext`, `Classical.choice`, `Quot.sound`); anything
   else (e.g. `sorryAx`, native-decide trust) = red flag,
   stop and report, do not fold docs.
2. **Mutations M1–M6** per `drafts/phi_m1_m6_mutation_card.md`,
   binding-labelled, `/tmp` copies only, exactly one
   replacement each (count 1; M1/M2 row literals count 3),
   `diff` shown in each log, emitted sha `e98d6cac…`
   re-hashed at mutation-slot start and recorded in every
   header. Order per that card: M6 first if not already run
   in the launch slot (cite its existing log, don't rerun),
   then M1–M5 only after Lean + axioms are green — a mutation
   against a non-green unmutated check proves nothing.
   Non-binding mutation = flag, not claim.
3. Only after 1+2 pass whole: docs fold same turn
   (STATUS/plan/README/OBLIGATIONS/status sheet), stating
   exactly what φ proves (t10 δ_unit finite layer) and the
   §0 ceiling it does not move; record measured peak RSS so
   the ≥2 GiB gate can be repriced as peak + margin; rollout
   to other t only after this t10 template passes end-to-end,
   per-t parameters + measured peak recorded before launch.
   No estimate bump from the finite layer alone.

## 4. If OOM / killed / timeout again — localisation is the deliverable, not a retry

`EXIT:-9` (OOM/SIGKILL) or `EXIT:124` (cap600) on the split
bytes is **inconclusive, not a math failure** — and the
deliverable of that slot is the localisation package below,
**not** a same-shape retry. Specifically forbidden as the
next step: rerunning the identical file/gate/cap hoping for
a different window, re-monolithing `rows_ok`, raising cap600,
or lowering/raising the gate without Jason.

Localisation package to write into the log's companion note /
status fold that same turn:

- Header facts: gate avail at launch, sha, cap, wrapper
  semantics; footer facts: wall_s, peak_rss_kb, EXIT/signal,
  avail at end if the wrapper survived to record it.
- Comparison line vs monolith: 73.04 s / peak 6014260 kB /
  avail 349824 kB / EXIT:-9 — did the split move wall or peak
  at all, and by how much?
- Location read, labelled **inference, not measurement** (a
  whole-file Lean run emits no per-theorem progress, so the
  log alone does not name the dying theorem): cheap-first
  order 2,3,6,9,0,1,7,8,5,4 means a late/high-peak death is
  *consistent with* `row_ok_4` (deg-17, symbolMask over ten
  unitCoeffs2) still OOMing alone — split worked as
  localisation, next step is redesign 3A/3C or a further
  split of row 4 (`drafts/phi_lean_oom_redesign.md` §§2–3),
  priced as a new pre-registered slot; an error/hang at
  `rows_ok` *after* `row_ok_4` is instead the assembly-defeq /
  `Bool.true_and` failure (`drafts/phi_split_static_audit.md`
  §§2–3) — fix assembly only, never misread as "split didn't
  help"; an early cheap-`row_ok_i` failure is a template/row
  defect. Do not assert which occurred beyond what wall/peak/
  any error text actually show.
- If theorem-level localisation is still needed, it is a
  **new** pre-registered diagnostic (e.g. prefix-file
  bisection or a verified per-command profiler flag), new log
  names, same gate/cap discipline — proposed and priced
  first, never folded into a blind retry.
- Ceiling restated in the report: still zero checked φ bytes,
  δ_class/GRH unmoved, and the Jason-decision fork named
  plainly (further row-4 split vs mem-gate/platform change).

## Friction footer

- Trouble: the interrupted attempt's 2087820 kB reads as
  "≈2 GiB, gate basically met" in prose, but it is 9332 kB
  *under* 2097152 kB; combined with the START-only log it
  invites both "already checked" and "gate satisfied"
  misreads. Rule: gate stated in kB (2097152) next to every
  GiB mention, avail compared numerically in the header
  (`memGate=` computed), and START-without-EXIT always
  reported as interrupted/not-checked. Measure: φ claims
  citing a sha + EXIT line = 100%.
- Trouble: the standing harness (`h2_check.sh`: inner
  timeout 3600, `tee` overwrite, no RSS) silently contradicts
  this slot's cap600 / no-overwrite / peak-RSS requirements —
  invoking it bare would produce a log that looks compliant
  and is not. Rule: every resume card names the harness
  deltas it overrides, or amends the harness first; never
  assume the default wrapper matches the pre-registered cap.
- Guessed: resume/axioms log names above are proposals for
  main to pin (`test ! -e` guarded), not sheeted facts;
  that a ≥2 GiB window recurs on a usable timescale
  (deflation windows are host-timed per agents.md — if it
  does not, the fork in §4 is Jason's, not a silent gate cut).
  Not guessed: sha/bytes/lines, prior log contents, gate
  arithmetic, monolith wall/peak, harness contents (all read
  directly this card).
