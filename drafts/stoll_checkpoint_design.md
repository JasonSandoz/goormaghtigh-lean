# Stoll halving checkpoint + resume design (per-rep / per-tree)

Status: DESIGN ONLY for `drafts/stoll_halving_v7.py` (5020 lines as read).
No code edited, no Lean/CAS/git run in this slot. Implementation is a
separate slot; §10 is its checklist.

## 0. Recommendation in one paragraph

Add an opt-in, append-only, hash-chained checkpoint journal
(`--checkpoint-dir DIR [--resume]`) written at **stage boundaries only**:
calibration done; per level, GP pairing *intent* before the batch and
pairing *result* immediately after it; then one atomic **per-rep commit**
as each representative's node pair + half/terminal decision completes;
then **per-tree completion** separately for the `N` tree and the `N+10`
stability tree; then export written. Resume replays the journal, validates
it without GP, and re-enters the existing level loop at exactly the first
uncommitted stage. Do **not** split representatives into separate GP
batches, do **not** resume across `N`, code, Selmer JSON, or GP helper,
and do **not** checkpoint inside `halve_certified` or inside a GP call —
those units are redone whole, which is safe because both are deterministic
and their inputs are checkpointed exactly.

## 1. What the code does today (facts the design must fit)

- `run_driver` (l.3472) is all-or-nothing in memory: calibration
  (`calibrate`, l.2781), `run_tree` at `N` (l.2919), then a second
  calibration + `run_tree` at `N+10` for stability, then `build_export` +
  `write_export` (l.3430) once at the very end. A kill/timeout/OOM in the
  `N+10` tree loses the finished `N` tree; a kill at depth `d` loses
  depths `0..d`. The only durable trace is `NODE`/`FAIL` stdout lines
  (`_log_node`, l.1286), which carry `rep/depth/path/deg_a/min_abs_prec/
  loss_from_N` but no coefficients and no pairing vectors.
- `run_tree` is **level-batched across reps**, not per-rep sequential:
  each level forms `classes = [Q, Q+D0]` for every live rep, makes **one**
  `pairing_fn(classes)` call, then halves per rep sequentially and
  advances each rep's state dict (`y, Q, depth, parent, path,
  half_verified, half_verification, cert_residual_min_abs_prec, Y, done,
  terminal_indices`). GP batches per `N`-run are therefore `depth+2`
  (calibration + one per level), as the runbooks price them. Any design
  that runs each rep as an independent tree multiplies helper
  startup/`nfhilbert` setup by the rep count and changes batch semantics;
  per-rep checkpointing must live *inside* the level barrier (§4).
- Each rep's "tree" is a chain: two coset nodes per level (`0`, `D0`),
  descend into the divisible one, terminate when both vecs are nonzero.
  State per rep is one `Mumford` plus bookkeeping — small.
- `GpPairingOracle.__call__` (l.2736) writes the GP input to a
  `TemporaryDirectory` (deleted on exit), captures stdout in memory, and
  parses it. On crash, input, raw output, and vecs are all gone. It also
  overwrites `self.newton_cert` per batch; the export carries the **last**
  batch's cert. Resume must preserve that semantics exactly.
- Determinism: no RNG in the driver path (`random` is self-test only,
  l.3696); `halve_certified` searches `deg w` upward and is deterministic
  given the input class; pairing vecs are mathematically determined by
  `pairing_mu` rows + `testCoeffs`. So exact resume equivalence is
  achievable and testable (§9), not approximate.
- Precision discipline is a hard constraint, not a preference:
  `assert_trustworthy` (l.1249) and the header/runbooks say a trust-floor
  abort means *rerun the whole tree at higher `N`* (`N += 40`, max 2),
  "never resume across N". Checkpointing must not become a back door
  around that (§6).
- `write_export` is a plain `p.write_text(...)`: non-atomic, so a kill
  mid-write leaves a truncated export that looks like a file; the
  exists-check is also racy. Fix as part of this work (§7).
- Scale: exports on disk are 71K (C7) to 1.6M (t11 diag, `N=4200`,
  `runtime_seconds=455.7`); t10 diag `N=2000` took 166s; C19 calibration
  alone 103.7s; observed depth is 1 at C7/C13/C19 but the cap is 40 and
  Branch-A `N` is already in the thousands. Checkpoint payloads (KB to a
  few MB, §3) and an `fsync` per stage are negligible against GP batches
  (tens of seconds) and large-`N` halving. The expensive thing to protect
  is GP batches and completed trees, in that order.

## 2. Checkpoint granularity: stage boundaries

Commit points, in driver order. "Commit" = one journal event appended and
`fsync`ed (§5) before the next stage starts.

| # | Event | Written when | Crash after it loses |
|---|-------|--------------|----------------------|
| 0 | `run_started` | after preflight validation, before calibration GP call | nothing |
| 1 | `calibration_done` | calibration vecs checked vs expected | nothing (tree not started) |
| 2 | `pairing_intent` | per level, after classes/`mu_rows` formed + trust checks, **before** GP call | the in-flight GP batch only |
| 3 | `pairing_result` | immediately after GP return + parse + homomorphism check, **before** any halving | nothing of this level's pairing |
| 4 | `rep_commit` | per rep, after its node pair is recorded and either terminal or half computed + `verify_half_cert` passed | later reps' halving this level only |
| 5 | `level_done` | all live reps committed (may fold into last `rep_commit`) | nothing |
| 6 | `tree_done` | per tree (`N`, then `N+10`): full `TreeResult` | nothing of that tree |
| 7 | `stability_done` | `N` vs `N+10` comparison result | nothing |
| 8 | `export_written` | after atomic export write (§7) | nothing; run is complete |
| — | `failed` | deterministic failure (§6.3), with stage + message | terminal; not resumable |

Notes:

- Calibration is itself a GP batch (3 classes) and gets the same
  intent/result treatment as a level batch (`batch_id="calibration"`,
  likewise `calibration_Nplus10`); the table folds it for brevity.
- `pairing_intent` persists the exact GP input file and a manifest
  (below) under `DIR/gp/<batch_id>.gp`, replacing the temp dir. If the
  process dies during GP, resume re-runs that one batch from the
  persisted input — the result was never consumed, so re-running is
  idempotent. There is no resume *inside* `nfhilbert`; don't pretend
  otherwise.
- Shrink the "GP returned but result not yet committed" window: the
  oracle writes raw stdout + returncode to `DIR/gp/<batch_id>.out`
  (tmp + `os.replace` + fsync) **before** parsing. On resume, an intent
  with a persisted `.out` is parsed and committed as `pairing_result`
  without recalling GP; an intent without one re-runs the batch and
  increments `attempt`. Parse failure of a persisted `.out` is a
  deterministic `failed`, not a retry loop.
- Halving is per-rep commit granularity: crash during rep *i*'s
  `halve_certified` redoes only rep *i*'s half, from the checkpointed
  exact `half_input` (§3); reps `< i` are skipped, and GP is not recalled
  because `pairing_result` is already durable. This is the per-rep win;
  it does not require per-rep GP batches.
- Node indices are allocated at `pairing_result` time, in live-rep order,
  and stored in the manifest. Today indices are assigned during the
  per-rep loop (`idx_q = len(nodes)`); under resume-mid-level that would
  renumber. Pre-allocation is a required (small) refactor of `run_tree`.

## 3. Serialized state (exact, no lossy encodings)

### 3.1 Padic / Mumford

Reuse the existing authoritative encoding: `Mumford.a_coeff_dicts()` /
`b_coeff_dicts()` (l.1088) — per coefficient `{val, unit (string), prec,
abs_prec}`. This is exact: nonzero `Padic` is `(val, unit, prec)` with
`abs_prec = val + prec`; zero-at-precision is `val=None, unit="0",
prec=0, abs_prec=abs_prec_zero`; `cap` is derivable (`ctx.cap = N+32`).
Do **not** checkpoint `mumfordA/mumfordB` scaled residues or `pairing_mu`
lifts — both are lossy above `min_abs_prec` by design and would fabricate
digits on resume.

Loader validation per coefficient (refuse, don't repair): types exact
(no bool/float); `unit` parses as int; if `val is None` then
`unit == 0 and prec == 0 and 0 <= abs_prec <= cap`; else `prec > 0`,
`unit` odd, `0 < unit < 2^prec`, `abs_prec == val + prec <= cap`.
Reconstruct via direct `Padic(val, unit, prec, cap, abs_prec_zero)` and
direct `Mumford(ctx, tuple(a), tuple(b))` — **not** `Mumford.create`,
which renormalizes (forces exact monic lc, reduces `b mod a`, strips
uncertain trailing coefficients, caps identity) and would silently mutate
the resumed class away from the checkpointed one. Then run
`check_invariant()` (non-mutating) and `assert_trustworthy` where the
stage requires it. Identity with capped precision (`a=[Padic._make(0,1,
cap_a,cap)]`, l.977) round-trips through this path; add a self-test.

### 3.2 Per-rep state (`rep_commit` payload, delta only)

```
rep_index, y, depth, path, parent_node_index,
Q: {a: [coeff dicts], b: [coeff dicts]},        # next level's class,
                                                # or terminal class
Y: [[bits], ...] sorted, done: bool, terminal_indices: [i, j],
half_verified, half_verification, cert_residual_min_abs_prec,
nodes_added: [node_q, node_qd]                  # full NodeRecord rows
```

`NodeRecord` row = `index, parent, coset, depth, rep_y, mumford (coeff
dicts), vec, divisible, half_verified, half_verification,
cert_residual_min_abs_prec, terminal`. (I.e. `_node_to_json` minus the
derived/verifier spellings, which `build_export` recomputes.)

`pairing_result` payload: `batch_id, tree_N, level, live_rep_indices,
classes: [{rep_index, coset, node_index, mumford coeff dicts,
mu_row_sha256}], vecs, newton_cert, gp_elapsed_ms (from RESULT line),
gp_stdout_sha256, attempt`. Storing both `Q` and `Q+D0` exactly is
required: if `vec(Q+D0)==0`, `Q+D0` is the `half_input`, and recomputing
the Cantor add on resume, while deterministic, re-spends the precision
work and risks divergence if code changed (which §6 forbids anyway —
belt and braces, storage is cheap).

`tree_done` payload: `tree_N, nodes (all rows), Y, Y_per_representative,
depth, terminal_indices, constancy` — a full snapshot so the `N+10` phase
and export assembly never replay the `N` journal. `calibration_done`:
the `calibrate` result dict verbatim. Also accumulate
`active_seconds` per event (wall time in-process since last commit) so
export `runtime_seconds` can be cumulative active time across resumes
(§7), plus `resume_count`.

### 3.3 HalfCert: deliberately not stored (v1)

`HalfCert` witnesses are large and currently not exported; `NodeRecord`
keeps only `method` + `cert_residual_min_abs_prec`. Checkpoint the same
summary plus `cert_sha256` over a canonical serialization of the cert
(for tamper/corruption evidence in the journal hash chain). Consequence,
stated plainly: resume trusts that a committed half was verified before
commit — the same trust the export already places in
`half_verified=true`, since witnesses aren't exported either. Optional
`--checkpoint-verify=deep` (§8) re-halves the chain from roots and
compares `Q` exactly, for operators who want re-derivation; it is not
the default because it re-spends the halving the checkpoint exists to
save. If a future verifier wants witnesses exported, serialize the cert
then — the journal format has room (`schema` field, §5).

## 4. Execution refactor (minimal, semantics-preserving)

- `run_tree` gains optional `checkpoint=None, resume_state=None`
  parameters. With `checkpoint=None` behavior is byte-identical to today
  (all existing callers/self-tests untouched). Internally, replace the
  state dicts with a small `RepState` dataclass mirroring §3.2, or keep
  dicts and serialize from them — implementer's choice, but the
  level loop order, batch composition (`[Q, Q+D0]` per live rep, live
  order = rep order), homomorphism check, both-cosets-zero refusal,
  depth-cap check position, and halve/verify order must not change.
- Hook points are exactly §2 events 2–6. `pairing_fn` stays a plain
  callable for synthetic-oracle tests; the GP oracle gains an optional
  `batch_sink` callback for intent/stdout persistence so `run_tree`
  doesn't learn GP file details. Calibration goes through the same sink.
- Resume entry: reconstruct `states`, `nodes`, `max_depth`, and possibly
  a pending `pairing_result` (level pairing done, some reps uncommitted)
  or pending `pairing_intent` (re-run/parse batch), then enter the loop
  at the corresponding point. A rep already `done` is never re-paired;
  a level whose reps are all committed advances without a GP call.
- Driver: `N` tree and `N+10` tree are separate checkpoint namespaces
  (`tree_N` in every event; calibration likewise). If `tree_done(N)`
  exists, skip straight to `N+10` calibration. If `stability_done`
  exists, skip to export assembly from the two `tree_done` snapshots +
  calibration + last `newton_cert`. Export assembly itself needs no GP
  and no halving — a crash there is free to redo.

## 5. Storage format and atomicity

Layout:

```
DIR/
  lock                  # flock held for process lifetime; contains pid/host/started
  journal.ndjson        # append-only events, one JSON object per line
  gp/<batch_id>.gp      # persisted GP inputs (intent)
  gp/<batch_id>.out     # persisted raw GP stdout (pre-parse)
  gp/<batch_id>.err     # stderr tail on failure, for diagnosis
```

- Each journal line: `{schema: 1, seq, prev_hash, event, payload,
  event_hash}` where `event_hash = sha256(prev_hash || canonical_json(
  {seq, event, payload}))`, canonical = `json.dumps(sort_keys=True,
  separators=(",", ":"))`, big ints already strings (§3.1). `seq` strictly
  increasing from 0.
- Append protocol: single `write()` of the full line + `flush()` +
  `os.fsync(fd)`; fsync the directory on creation of `journal.ndjson`
  and each `gp/` file. `gp/*.out` via tmp-file + fsync + `os.replace` +
  dir fsync. No in-place rewriting of committed state anywhere.
- Torn tail: a final line that is incomplete (no trailing newline),
  unparseable, or hash-mismatched **and is the last line** is treated as
  never committed: truncate it (under lock), log `CHECKPOINT torn tail
  discarded seq=<n>`, resume from the previous event. Corruption anywhere
  earlier, a `seq` gap, or a `prev_hash` mismatch is a hard refusal —
  never guess. This is the standard journal contract; the hash chain
  makes silent mid-journal edits detectable (integrity vs corruption and
  accidents, not vs an adversary who can rewrite the whole journal —
  same trust domain as the code and export).
- Locking: `flock(LOCK_EX|LOCK_NB)` on `DIR/lock` for the whole run;
  second writer refuses immediately with the holder pid/host. The lock is
  released by the OS on death (including `kill -9`), so no stale-lock
  stealing logic. This also enforces the one-heavy-CAS-at-a-time rule for
  checkpointed runs sharing a directory; it does not replace scheduling
  discipline across different directories.
- Size: delta events only (node pair + rep state per level). Worst
  plausible case (depth 40, 4 reps, `N=4200`, genus ~10): ~320 node rows
  × ~20 coefficients × ~1300 hex-ish chars ≈ single-digit MB journal.
  No compaction needed; `tree_done` snapshots duplicate node rows once
  per tree, acceptable.

## 6. Resume validity: fingerprint and failure taxonomy

### 6.1 Config fingerprint (refuse on any mismatch)

`run_started` payload carries `fingerprint = sha256(canonical_json(cfg))`
and `cfg` itself for diffing. `cfg` includes: schema version;
`code_hash` (existing `_code_sha256()`, l.3141) and `CODE_VERSION`;
`t, N, guard, depth_cap, branch, disk_mod, disk_residue, reps_y (ordered),
sqrt_sign, d0_a, d0_b, validation_only, allow_partition_union`;
Selmer JSON `sha256` (already computed in `load_selmer_json`) — path may
differ, hash may not; GP helper path **and** its sha256; GP binary path.
Explicitly **mutable** across resume (logged, not fingerprinted):
`--gp-timeout` (raising it after a batch timeout is the legitimate
operator action — but see §6.3: it must be a conscious, logged decision,
never silent), `--output` path, `--force`. Everything else differing =
refusal listing the differing keys. In particular:

- **No resume across `N`.** The `N += 40` ladder is a new run in a new
  checkpoint dir; the old journal stays as the record of why. (The
  internal `N+10` stability tree is not "resuming across N" — it is a
  separate tree with its own events under the same fingerprint, exactly
  as today.)
- **No resume across code/helper/Selmer changes.** Strict, and it will
  bite during development of this very feature; that is correct for
  provenance (`code_hash` is already exported). No
  `--resume-allow-code-change` escape hatch in v1.

### 6.2 CLI discipline

```
--checkpoint-dir DIR     # opt-in; tree mode only in v1
--resume                 # requires --checkpoint-dir with existing journal
--checkpoint-verify {hash,deep}   # default hash; deep = §3.3 re-halve
```

- Fresh run with `--checkpoint-dir` pointing at a non-empty dir without
  `--resume`: refuse (never silently adopt or overwrite a journal).
- `--resume` with missing/empty journal: refuse.
- `--checkpoint-dir` with `--toy-batch`/`--calibration-only`/`--self-test`:
  refuse in v1 (toy/calibration-only are single batches; if their ~100s
  at large `t` ever matters, add intent/result events then — the format
  already supports it). Calibration *inside* a tree run is checkpointed.
- Resume of a run with `export_written`: print already-complete + the
  recorded RESULT line, exit 0, write nothing (even with `--force`;
  forcing a rewrite is a fresh run's business).
- Log lines (stdout, greppable, no RESULT-format change):
  `CHECKPOINT dir=<dir> seq=<n> event=<e>` per commit (or at least per
  level/tree if per-rep is too chatty — decide in implementation, keep
  `pairing_result` and `tree_done` always), and on resume
  `RESUME dir=<dir> from_seq=<n> stage=<...> resume_count=<k>
  skipped_gp_batches=<n> skipped_halves=<n>`.

### 6.3 Which failures are resumable

Resumable (journal simply ends; resume continues): process kill, OOM,
machine reboot, GP batch timeout (`PairingError` from
`TimeoutExpired`), GP binary missing, disk-full on export write.
For GP timeout specifically: resume re-runs the batch; if the operator
raises `--gp-timeout`, the change is logged in a `resume_started` event
with old/new values. Repeated timeouts at the same batch are visible in
`attempt` counts — diagnosis data, per the runbooks' "record and
diagnose, do not silently extend".

Deterministic (write `failed` event; `--resume` refuses and prints it):
trust-floor/precision exhaustion, Mumford invariant failure, calibration
mismatch, pairing homomorphism failure, both-cosets-divisible, depth-cap
hit (payload includes partial nodes + `Y_per_representative`, which
`DepthCapExceeded` already carries — this also unblocks the future
FAIL-export TODO in the header), half-certificate verification failure,
GP output parse failure / `RESULT FAIL`, constancy refusal. Rationale:
resuming identical config would deterministically re-fail at the same
node; the remedy is a new run (higher `N`, fixed config, subdivision),
and the journal is the evidence. Signal handling: `SIGINT`/`SIGTERM`
set a flag checked at stage boundaries; the process exits 130/143 after
the current commit point — but correctness must not depend on it, since
`kill -9` is handled by atomicity alone. Don't checkpoint from inside a
signal handler.

## 7. Export interaction

- `write_export` becomes atomic regardless of checkpointing: write tmp
  file in the output directory, fsync, then `os.link(tmp, dest)` when not
  `--force` (fails atomically if dest exists — preserves today's
  no-overwrite contract without the race), `os.replace` when `--force`;
  fsync dir; unlink tmp. Crash leaves either no export or a complete one.
- `runtime_seconds`: cumulative active seconds across resumes (§3.2),
  not wall-clock since first start and not last-segment-only. Document
  in the header comment when implementing; a resumed export must not
  claim a single uninterrupted runtime it didn't have, nor hide the
  segments. `resume_count` and checkpoint fingerprint: propose additive
  header keys `checkpoint_resume_count`, `checkpoint_fingerprint`
  (absent when checkpointing off) — **gate on checking
  `stoll_q_verifier.py` tolerates unknown header keys**; if it doesn't,
  v1 keeps export schema untouched and provenance lives in the journal +
  `RESUME` log lines. RESULT line unchanged either way.
- Everything else in the export is assembled from checkpointed data
  identically to an uninterrupted run (§9 test enforces this).

## 8. Resume validation (no GP, cheap, before any stage runs)

In order; any failure = refusal with the specific check named:

1. Lock acquired; journal replayed; hash chain + `seq` verified (§5);
   torn tail handled as specified.
2. Fingerprint matches current config (§6.1), diff printed on mismatch.
3. No `failed` event; stage is a resumable one (§6.3).
4. Structural coherence: node indices contiguous from 0 per tree;
   each node's `parent/depth/rep_y/coset` consistent with its rep's
   path; `divisible == (vec == 0)`; vec length `2t+1`, bits only;
   `Y` per rep recomputed from node vecs equals stored `Y`;
   `terminal` flags exactly on terminal reps' final pairs;
   `Y_per_representative`/`constancy` recomputed at `tree_done`.
5. Algebraic spot checks: every stored `Q`/`Q+D0`/node Mumford passes
   coefficient validation (§3.1) + `check_invariant()`; pending-pairing
   classes pass `assert_trustworthy`; stored vec pairs satisfy
   `vec(Q+D0) == vec(Q) XOR sigma_d0`; non-root nodes have
   `half_verified` with method in the cert-method set and
   `cert_residual_min_abs_prec >= T` (mirrors
   `half_verification_accepted`, l.2035); calibration `pass` is true
   before any tree stage resumes; `newton_cert` shape ok
   (`_newton_cert_ok`) if present.
6. Depth-0 reps: re-derive `representative_point(ctx, y, sqrt_sign)` and
   compare exactly to the checkpointed root `Q` (cheap; catches
   fingerprint/config drift the hash somehow missed). `deep` mode
   additionally re-halves every committed transition and compares `Q`
   coefficient-exactly.

## 9. Tests (implementation slot; Python only, no CAS/Lean)

Self-test additions, synthetic oracles as today:

- Round-trip: `Padic`/`Mumford` serialize→load exact, incl.
  zero-at-precision, negative-val, capped-identity cases; loader refuses
  each §3.1 violation.
- Fault injection: synthetic tree (≥2 reps, depth ≥3, one rep terminating
  early) with a hook raising a simulated kill after **each** event type
  and mid-halve/mid-GP; resume each time; final export dict identical to
  uninterrupted run except `runtime_seconds` (and checkpoint header keys
  if adopted). Count oracle calls: GP batches after `pairing_result`
  never recalled; committed reps' halves never redone; `tree_done(N)`
  never recomputed during `N+10` resume.
- Journal abuse: torn last line (truncated, bad hash) resumes from
  previous event; corrupted middle line / seq gap / fingerprint mismatch
  (each of `N`, code hash, Selmer hash, helper hash) refuses; second
  writer refused by lock; fresh run into non-empty dir refused;
  `failed` journal refuses resume; `export_written` resume is a no-op.
- Deterministic-failure journals: trust-floor abort and depth-cap hit
  write `failed` with partial state; resume refuses.
- Real-data regression (main-agent scheduled, CAS slot): one already-
  exported curve (t6 or t8 v7 regression) run checkpointed with a
  deliberate kill after `pairing_result` and after `tree_done(N)`,
  resumed, export compared to the existing regression export
  (`Y`, vecs, nodes exact; runtime excepted). This is the acceptance
  gate before checkpointing is trusted on a priced production run.

## 10. Implementation checklist (sized for one slot + review)

1. `Padic`/`Mumford`/`NodeRecord` (de)serialization + validation (§3.1)
   with round-trip self-tests. (~150 lines)
2. `CheckpointStore`: lock, journal append/replay/hash chain, torn-tail,
   fingerprint, `gp/` persistence, atomic export write (§5–7). (~300)
3. `run_tree` hooks + pre-allocated node indices + resume entry (§4);
   oracle `batch_sink`; driver calibration/`N`/`N+10`/export wiring;
   CLI flags + refusals (§6.2). (~300)
4. Self-tests §9 (fault injection is the bulk). (~300)
5. Header doc update in `stoll_halving_v7.py` (checkpoint semantics,
   no-resume-across-N restated), `CODE_VERSION` bump; verifier
   unknown-header-key check before adopting §7 keys; runbook note
   (checkpoint dir naming, e.g. `drafts/ckpt_stoll_t<t>_N<N>_<fp12>/`,
   keep journals with the run log, never delete a `failed` journal —
   it is the repricing evidence).

Explicit non-goals v1: parallel reps / parallel GP batches (one heavy
CAS at a time stands); checkpointing toy/calibration-only modes;
cross-machine journal migration; HalfCert witness storage (§3.3);
automatic subdivision or any change to trust-floor/depth-cap policy;
FAIL-export writing (unblocked by §6.3 payload, separate slot).

## Friction

- Brief said "WRITE FIRST"; the design is only correct if grounded in the
  actual level-batched loop, so reading `stoll_halving_v7.py`
  (`run_tree`/`run_driver`/oracle/serialization) had to precede writing.
  Interpreted WRITE FIRST as "deliverable is the file, no code/CAS/Lean
  detours", which held.
- No existing checkpoint/resume code or prior design doc to build on
  (grep: only "do not resume across N" prohibitions) — format, CLI, and
  failure taxonomy are new decisions, flagged as such above rather than
  presented as house convention. The two judgement calls most worth
  main-agent review: strict code-hash fingerprint (§6.1, will invalidate
  journals across any driver edit) and not storing HalfCert witnesses
  (§3.3).
- Verifier tolerance for additive export header keys (§7) could not be
  settled inside this slot's scope without reading
  `stoll_q_verifier.py` beyond the brief; left as an explicit gate.
