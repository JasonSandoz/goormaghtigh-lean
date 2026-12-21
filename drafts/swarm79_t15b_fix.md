# swarm79 1/10 — t15 B fix: exact patch plan for swarm78 blockers (NO APPLY)

Scope: ONLY this file. NO Lean/git/heavy CAS/dispatch by author;
nothing applied, committed, pushed, or submitted. This is the
file:line patch plan that unblocks `drafts/swarm78_t15b_dispatch.md`
§1 (Blocker 1 hardcoded gp path; Blocker 2 cap/chain not
expressible). Applying it is main's, after Jason approval for the
push that carries the new file.

Labels on every t15 number below: **GRH-conditional**
(certifyMode=0/certifyResult=0, certify unattempted), cond1=1,
s=kerDim=5, kerSigmaDim=0, isoUsed=0, kerDimUpper=5, slack=7,
Stage-1/halving subset-diag reps 16,32, not true-Ann, export
DISCARD, no cond2/constancy claim. N=6200 ceiling, cap1800 frozen
(`drafts/defaults_launch.md:39-46,53`; card
`drafts/t15_b_launch_exact.md:33,153-168`). EXIT:4 = precision
exhaustion, EXIT:124 = inner-timeout wall; neither is a cond2
failure. H2 OPEN.

## 0. Patch shape: 1 new file + 1 queue edit; driver & workflow untouched

| # | File | Edit | Fixes |
|---|------|------|-------|
| 1 | `drafts/t15_b_gha_wrapper.py` | CREATE (does not exist; verified) | Blocker 1 + Blocker 2 |
| 2 | `drafts/r1h1_gha_queue.md:43-45` | REPLACE item 5 text (§4 below) | dispatch target/cap wording |
| 3 | `drafts/r1h1_gha_queue.md:16-20` | CORRECT concurrency-group claim (§4) | serial-chain discipline |
| — | `drafts/stoll_halving_v7.py` | **NO EDIT** (pin `5aacec3d…a7f9` preserved) | — |
| — | `.github/workflows/heavy-slot.yml` | **NO EDIT** (generic slot stays generic) | — |
| — | `drafts/t15_b_launch_exact.md`, `drafts/defaults_launch.md` | **NO EDIT** (local card/defaults already consistent, swarm78 §2) | — |

Rationale (swarm78 §4, concurred): patching the driver breaks its
pin and forces reprice + toy/calib rerun on a new pin
(card:75) for a diag slot; patching the workflow makes a generic
slot t15-specific. A wrapper that hardcodes the card chain is the
smallest change that makes cap/chain/gp-path enforceable on GHA.

## 1. Blocker 1 — hardcoded gp path: evidence and fix

Evidence (re-read by author, line-exact):

- `drafts/stoll_halving_v7.py:2724-2726` —
  `GpPairingOracle.__init__(..., gp_binary=str(Path.home() /
  "miniforge3/envs/sage/bin/gp"), timeout=3600)`.
- `:3551` — sole production construction
  `oracle = GpPairingOracle(selmer, helper, timeout=args.gp_timeout)`
  passes no `gp_binary`, so the default always wins.
- `:3612-3642` — `build_arg_parser()` has `--gp-helper` (:3632)
  and `--gp-timeout` (:3633) but **no `--gp-binary`**; no env
  override anywhere (`grep gp_binary` = :2725, :2729, :2755, :2760).
- `:2755` execs `[self.gp_binary, "-q", ...]`; `:2758-2760`
  `FileNotFoundError → PairingError: GP binary ... not found`.
- `.github/workflows/heavy-slot.yml:49-53` apt-installs `pari-gp`
  (→ `/usr/bin/gp`) for non-lean kinds; no miniforge tree exists
  on the runner. Direct dispatch therefore fails deterministically
  at the first GP batch.

Fix (in wrapper §3, lines ~70-95; driver untouched): before any
driver subprocess, create the exact path the driver hardcodes as
a symlink to the runner's apt gp, fail-closed:

```python
gp_apt = shutil.which("gp")                      # expect /usr/bin/gp
if not gp_apt or not os.access(gp_apt, os.X_OK):
    fail(2, "GATE FAIL: apt gp not executable")
link = Path.home() / "miniforge3/envs/sage/bin/gp"   # == driver:2725
if link.is_symlink():
    if Path(os.readlink(link)).resolve() != Path(gp_apt).resolve():
        fail(2, f"GATE FAIL: {link} symlink target drift")
elif link.exists():
    fail(2, f"GATE FAIL: {link} exists and is not our symlink; refusing")
else:
    link.parent.mkdir(parents=True, exist_ok=True)
    link.symlink_to(gp_apt)
assert os.access(link, os.X_OK)
print(f"gp_link={link} -> {gp_apt}", flush=True)
run_logged([gp_apt, "--version"], head=1)  # provenance: apt PARI != Sage-env 2.17.4
```

Notes: (a) default-arg `Path.home()` is evaluated at driver import
in the subprocess, after the wrapper has created the link — order
is safe; (b) never overwrite a real file at that path (local-VM
accidental run must fail, not clobber the Sage gp — on the local
VM the path exists as a real binary, so the wrapper is GHA-only
by construction; state that in its header); (c) gp version drift
vs local runs rides every quote (queue:14-15), toy/calib RESULT
shapes are the in-chain check before tree output is quoted.

Rejected alternative (recorded, DO NOT APPLY for this slot):
driver patch = insert `--gp-binary` after
`stoll_halving_v7.py:3633`, thread it at `:3551`
(`gp_binary=args.gp_binary or <current default>`), keep `:2725`
default. Breaks pin `5aacec3d…`, triggers card:75 reprice +
toy/calib rerun; only worth it if halving-on-GHA becomes routine.

## 2. Blocker 2 — cap/chain: evidence and fix

Evidence (`.github/workflows/heavy-slot.yml`, re-read):

- `:29` job-level `timeout-minutes` is the only cap; `:52-88`
  runs exactly one command; python branch `:75-77` is
  `/usr/bin/time -v python3 -u <target> <args>` — no inner
  `timeout`, no toy→calib→tree sequence, no pin/shape/memgate
  asserts, no heartbeat.
- `:89-93` uploads only `slot-out/`; the card's DISCARD export
  path `drafts/stoll_q_..._DISCARD.json` (card:127) would not be
  in the artifact.
- Hence swarm78 §1: `timeout_minutes=60` silently doubles the
  frozen cap1800 if the driver is the target; `=30` kills the
  job at 1800s *including* checkout+apt (effective tree cap
  <1800, job-timeout kill, likely no `EXIT:` record ≠ EXIT:124).

Fix (wrapper §3): the wrapper is the single `target`; inside it,
the card chain runs with inner GNU `timeout` per step, exactly
the card caps — toy `timeout 600` (card:135), calib
`timeout 600` (card:144), tree `timeout 1800` (card:162) — so
expiry records `EXIT:124` from `timeout`, never a job kill.
`timeout_minutes=60` at dispatch is then **job headroom only**:
600+600+1800 = 3000s inner + ≤600s checkout/apt/overhead.
Never raise an inner cap to fill the job window; if overhead
eats the window and the job is killed, missing wrapper/tree
`EXIT:` = interrupted attempt (queue:26-28), not cap expiry,
not a result.

## 3. Edit 1 — CREATE `drafts/t15_b_gha_wrapper.py` (line map)

~230 lines, stdlib only, no arguments accepted. Sections in order;
main writes it to this map, reviewer checks against it.

- **L1-20 header docstring:** purpose (GHA translation of
  card §3, swarm78 §4 spec), GHA-only warning (§1 note b),
  labels (GRH-conditional, s=kerDim=5, isoUsed=0, subset-diag
  reps16,32, export DISCARD, no verifier, no cond2 claim),
  "B EXIT:0 does not authorise leg-H/prod Np>6200 or any leg
  launch" (swarm78 §5), caps frozen, exit-code contract (§3
  last bullet).
- **L21-45 constants (hardcoded, nothing from argv/env):**
  `DRIVER=drafts/stoll_halving_v7.py`,
  `HELPER=drafts/stoll_halving_hilbert_fast.gp`,
  `SELMER=drafts/t15_selmer_fast_v3.json`; pins verbatim from
  card:70-74 — driver
  `5aacec3dc7600403d1a9bea6e8dc61b61d883af1568629fea246033e3f21a7f9`,
  helper
  `a5143aeb506c4886165052a47919d44dd38332fb78fd14fa449747c9c4e6da07`,
  Selmer
  `ab73496125d116a0eee7b9d2da5c62e952fbc0bd84cc0cb8538ac112fcbbd2c3`;
  `NORM_AUDIT_REF` verbatim card:100;
  `OUT_JSON=slot-out/stoll_q_t15_subsetdiag16_32_v7_n6200_export_DISCARD.json`
  (DISCARD name kept, moved inside `slot-out/` so yml:89-93
  uploads it — the only path deviation from card:127, and it
  must be echoed in the START line);
  step logs `slot-out/t15b_toy.log`, `slot-out/t15b_calib.log`,
  `slot-out/t15b_tree.log` (all uploaded; per-rep NODE lines
  survive even if stdout is truncated);
  caps `TOY_CAP=600, CAL_CAP=600, TREE_CAP=1800`.
- **L46-60 `main()` guard + helpers:** `if len(sys.argv) != 1:
  print(...); return 2` — dispatch `args` can never override
  N/caps/reps/output; `fail(code,msg)` prints `GATE FAIL: …`
  and raises `SystemExit(code)`; `sha256(path)`;
  `run_step(name, cap, argv, log_path)` (below).
- **L61-95 preflight (fail-closed, before any GP call):**
  print UTC timestamp, `git rev-parse HEAD` (subprocess, tolerate
  failure → print `head=unknown`, pins are the real gate),
  `free -h` equivalent (`/proc/meminfo` MemAvailable/SwapFree);
  sha256 of driver/helper/Selmer vs pins, drift → `fail(2,…)`
  (card:75: stop + reprice, no in-slot fix); Selmer shape asserts
  copied verbatim from card:104-116 (t=15, branch A, degree 29,
  cond1 true, sigmaMatrix 31×5, localDim=rankAug=31, complete,
  kerSigmaDim=0, sigmaD0 nonzero, isoUsed=depUsed=0, slack=7,
  kerDimUpper=5, threshold=12, gate=PASS_threshold, Md0ok=1,
  certifyMode=certifyResult=0) + its `GATE OK …` line; echo
  `normAudit=$NORM_AUDIT_REF`; refuse if any step log or
  `OUT_JSON` already exists (card:128-130 never-overwrite);
  gp symlink block (§1 above); memgate: assert
  MemAvailable ≥1024 MiB **and** SwapFree ≥512 MiB (card:117-123
  thresholds, not lowered) and print
  `memGateB=SUBSTITUTED-GHA avail=…Mi swapFree=…Mi req>=1024/512`
  — the substitution is recorded in-log, and the floor is still
  enforced (runner ~15 GiB passes trivially; failure = stop).
- **L96-130 `run_step`:** echo card START line for the step
  (card:133/142/155-158 wording, with `memGateB`→
  `memGateB-substituted-GHA gp=apt` and queue ref
  `drafts/swarm79_t15b_fix.md`) to stdout **and** step log;
  spawn `["timeout", str(cap), "python3", "-u", DRIVER, *args]`
  with merged stdout/stderr, line-buffered tee to stdout + log
  file (so `slot.log` via yml:75-77 carries everything live);
  heartbeat thread for the tree step only: every 60s print
  `HEARTBEAT <utc> <count> NODEs` counting `^NODE` in the tree
  log so far (card:160-161,170); on completion print
  `EXIT:<rc>` to stdout + log, return rc. Plain `timeout`
  (no `--kill-after`) to match card semantics exactly:
  expiry ⇒ rc 124.
- **L131-185 chain (args verbatim from card, only `--output`
  changed):**
  1. toy: `--toy-batch --t 15 --selmer-json $SELMER --N 190
     --gp-helper $HELPER --gp-timeout 300 --d0-a 0,1 --d0-b 1`
     (card:135-138), cap600. rc≠0 ⇒ print
     `CHAIN STOP toy EXIT:<rc> calib/tree not run`, return rc.
     Also require `pass=1` in toy RESULT (card:184-185);
     absent ⇒ return 4.
  2. calib: `--calibration-only --t 15 --selmer-json $SELMER
     --disk-mod 4 --disk-residue 0 --disk-reps 16,32 --N 190
     --guard 10 --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1
     --gp-helper $HELPER --gp-timeout 300` (card:144-149),
     cap600. rc≠0 ⇒ stop, return rc. Require regex
     `y0=16 calib=1` in calib output (card:151,185);
     absent ⇒ `CHAIN STOP calib shape`, return 4. Tree not run
     on any calib failure.
  3. re-run memgate (card:154), then tree:
     `--t 15 --selmer-json $SELMER --disk-mod 4
     --disk-residue 0 --disk-reps 16,32 --N 6200 --guard 10
     --depth-cap 40 --branch A --sqrt-sign 1 --d0-a 0,1
     --d0-b 1 --gp-helper $HELPER --gp-timeout 600
     --output $OUT_JSON` (card:162-168), cap1800.
     No `--force`, no `--allow-partition-union`, no verifier
     step (card:172). Tree rc is preserved whatever it is.
- **L186-215 extraction (runs after tree on ANY rc, card:174-181):**
  from `slot-out/t15b_tree.log`: max NODE `loss_from_N` by
  rep/stage (top 10, sorted desc — per-rep L16/L32 separation
  is a hard requirement, swarm78 §3), deepest depth per rep,
  top-3 `loss_from_N` overall; `grep -E '^(RESULT|FAIL|EXIT:)'
  | tail -5` equivalent; sha256 + size of `OUT_JSON` if present
  (else print `export_DISCARD=absent`); final line
  `CHAIN DONE <utc> treeEXIT:<rc> export_DISCARD=$OUT_JSON
  subset-diag reps16,32 export-discarded GRH-conditional
  s=kerDim=5 isoUsed=0 no-cond2-claim`.
- **L216-230 exit contract:** wrapper returns tree rc verbatim
  (0/4/124/… never masked to 0 — yml:86-88 then records the
  same `EXIT:` in `slot.log`); preflight/gate failures return 2;
  toy/calib rc propagates as-is; shape mismatches return 4.
  `if __name__ == "__main__": sys.exit(main())`.

## 4. Edits 2-3 — `drafts/r1h1_gha_queue.md` (exact replacements)

Edit 2, replace lines 43-45 (item 5) with:

```md
5. t15 B diag: `kind=python target=drafts/t15_b_gha_wrapper.py
   args="" timeout_minutes=60` per `drafts/swarm79_t15b_fix.md`
   (wrapper hardcodes toy cap600 → calib-y0=16 cap600 → tree
   N=6200 cap1800, gp symlink to apt gp, DISCARD export into
   slot-out/; timeout 60 = job headroom only, inner caps are
   the frozen caps). Direct dispatch of
   `drafts/stoll_halving_v7.py` is FORBIDDEN (hardcoded Sage gp
   path, driver:2725; no chain/cap enforcement — swarm78 §1).
   C1 verdict: split-tree/per-class-N only, decision after B.
```

Edit 3, correct lines 16-20: the workflow concurrency group is
`heavy-slot-${{ inputs.kind }}-${{ inputs.target }}`
(yml:23-25, `cancel-in-progress: false`), **not** a single
`heavy-slot` group — so different targets do not serialise
against each other at all, and a same-target pending run queues
rather than being cancelled by a newer dispatch. (This also
supersedes swarm78:180-182's group description; the measured
cancellation in queue:17-18 must have another cause — main to
reconcile, not assumed here.) Replacement keeps the binding
rule unchanged and strengthens its basis: one dispatch at a
time is **main's discipline only** — dispatch → watch to
completion → download artifact → next; check no live/pending
heavy-slot run of any target before dispatching.

No other queue lines change. R4b-before-B order (queue item 4
before item 5; swarm78 §2) stands unless re-sequencing is
recorded with reason.

## 5. Apply + dispatch sequence (main only; not done by author)

1. Write wrapper to §3 map; static checks only: `python3 -m
   py_compile drafts/t15_b_gha_wrapper.py`; `grep -n
   "600\|1800\|6200\|DISCARD"` eyeball vs §3; confirm driver/
   helper/Selmer sha256 still card pins. **Do not run the
   wrapper locally** (it would launch toy CAS and, per §1
   note b, is designed to fail on the local VM anyway).
2. Apply queue edits §4. Record GHA-for-gate-B substitution +
   R4b status/re-sequencing in STATUS fold (swarm78 §2, §6).
3. Commit/push wrapper + queue edit **only with Jason approval
   for that push** ("defaults go" is not push approval);
   verify wrapper/driver/helper/Selmer present at pushed head
   with pins intact.
4. Dispatch exactly (swarm78 §4, unchanged):
   `gh workflow run heavy-slot.yml --ref
   Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=python
   -f target=drafts/t15_b_gha_wrapper.py -f args=""
   -f timeout_minutes=60`; watch to completion; download
   artifact (`slot.log` + step logs + DISCARD export) before
   any next dispatch.
5. Fold same turn per swarm78 §6 checklist, with per-rep
   L16/L32 + depths and the §5 leg-H N-ceiling decision put to
   Jason (Np∈{6210,6220} possible on B EXIT:0; B success
   authorises no leg launch). Acceptance readings are card §4
   pre-registered; nothing in this plan changes them.

## 6. What this plan does not fix (explicit non-goals)

- Leg-H/prod N-ceiling + cap_H/cap_L + assembly-certificate
  consumption: Jason-owed decisions (swarm78 §5), untouched.
- apt-PARI vs Sage-env gp version drift: logged + toy/calib
  shape-checked, not eliminated.
- Job-window overhead >600s would truncate the chain at the
  job level; recorded as interrupted, never reinterpreted as
  EXIT:124, and inner caps are not raised to compensate.
- No cond2/constancy claim is created by any EXIT value here.

## Friction footer

- Slowed by: swarm78's spec (§4) was prose; turning it into a
  line-mapped wrapper spec required re-reading driver argparser
  (no `--gp-binary` — confirmed :3612-3642), workflow upload
  scope (yml:89-93), and card chain (card:132-181) to pin every
  constant. Also found swarm78:180-182 + queue:16-20 both
  misstate the concurrency group vs yml:23-25 — two sheets
  agreeing with each other, both wrong vs source.
- Guessed: apt `gp --version` output shape on the runner
  (wrapper logs it verbatim, asserts nothing on it); 600s job
  overhead budget suffices for checkout+apt (prior runs
  suggest yes, not re-measured); heartbeat tee thread will not
  interleave-corrupt NODE lines (mitigated: heartbeat goes to
  stdout only, extraction reads the step log file).
- Rule that would help: a dispatch-audit sheet must quote the
  workflow's concurrency/upload/timeout lines verbatim (file:line)
  rather than paraphrasing them — both errors above were
  paraphrase drift; and every venue-change sheet should name
  the wrapper file + its exit-code contract before the slot is
  queued, not after.
