# swarm116 — BDDF t14 shard0 verifier wrapper: exact contents + branch A/B/C/D

Date: 2026-12-21. Light read-only audit; this note is the only
write. No wrapper created, no git/Lean/GHA/CAS/verifier run.
Inputs: `drafts/swarm116_bddf_t14_prep.md` (producer 32/32
banked/spent, verifier owed, wrapper missing),
`drafts/swarm112_t14_gha_shard0.md` (wrapper + branches,
source of truth), `drafts/swarm112_t14_patch_impl.md`,
`drafts/bddf_t14_shards.py` on disk (sha256
`9aac97cb2eb526cff6eb05ee67f048a5c7ca69457f624d049fc8a54041d74701`,
309 lines; `verify_logs(paths,b0,progress_every=1000)` at
:176, RESULT at :216-222, `--progress-every` at :289),
`drafts/banked_t14_shard0/slot.log` (head
`8a6863179cb196c0f37ea887881f290c98a3f7b3`, RESULT shard=0
lo=0 hi=156250 paired=14165 skipped=0 B0=5000000, EXIT:0).
Labels throughout: `delta_paid=0 poitou_owed=1 grh=1
closes=0`; no margin quotable from this spec or from any
single-shard/partial calibration.

## Exact wrapper contents (main creates verbatim; NOT created here)

Path: `drafts/bddf_t14_verify_shard0.py`. 16 lines, 544
bytes incl. final newline, sha256 of the fenced block below
`a1c6ecf8461ab4bca757d4085eddc9721adf24e5842436d823d24cd87254962e`
(extracted from swarm112_t14_gha_shard0 this audit; main
checks the created file against this hash before commit).
No additions: no argparse, no env reads, no extra prints.

```python
#!/usr/bin/env python3
"""t14 BDDF verifier, shard0 only (GHA calibration, cap900).
Distinct heavy-slot target: concurrency group
heavy-slot-python-drafts/bddf_t14_verify_shard0.py.
Hardcoded shard/B0/cadence; no args. delta_paid=0 grh=1."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bddf_t14_shards as m  # noqa: E402

if __name__ == "__main__":
    m.load_export()
    sys.exit(m.verify_logs(
        [Path("drafts/banked_t14_shard0/slot.log")],
        5000000, progress_every=10))
```

Why each load-bearing choice (deviation = new spec, not a
tweak): (1) distinct target file — heavy-slot concurrency
group is kind+target with args excluded, so
`target=drafts/bddf_t14_shards.py` would serialise/queue;
the wrapper is also the branch-A template for shards 1..31.
(2) `progress_every=10`, not the patched default 1000: at
the observed loaded ~0.5-1.5 s/rec (not quotable) cadence
1000 puts the first verify PROGRESS at 500-1500s, possibly
never inside cap900 (zero-information EXIT:124 again);
cadence 10 emits every ~5-15s at that rate, and <=1416
lines total even if GHA is fast enough to complete.
(3) Hardcoded single log + B0=5000000 + no args: dispatch
must pass `args=` empty; the wrapper ignores argv, so a
non-empty args in slot.log is a branch-D mismatch, not a
parameter. (4) `load_export()` before `verify_logs`
mirrors `main()` (:295-296): asserts t14 field row
(degree 27, threshold 11, kerDimUpper 6, index 8192,
S_fin, clgp 1/[], fu 13, log|disc|) against
`drafts/t14_selmer_fast_v3.json` before any record is
scored. (5) Exit code is exactly `verify_logs`'s return:
0 iff verified==records and records non-empty, else 1;
timeout kill gives EXIT:124 from the slot, not the wrapper.
(6) Relative log path assumes slot CWD = repo root (the
heavy-slot convention); `sys.path` insert is file-relative
so the `bddf_t14_shards` import itself is CWD-independent.
Wrapper changes no semantics: same parse, (p, r mod p)
dedupe, `verify_record` (e!=0 / S_fin / p>B0 rejected
before `bddf_prime_witness.verify`), W at A=B_taper=32.5,
RESULT format byte-identical ending
`W_S_and_scorer_owed=1 delta_paid=0 grh=1`.

Preconditions on the dispatched ref (main, before the one
dispatch): wrapper above (hash-checked), patched
`drafts/bddf_t14_shards.py` (sha above; `--progress-every`
present), its imports `drafts/bddf_plateau.py` +
`drafts/bddf_prime_witness.py`,
`drafts/t14_selmer_fast_v3.json`, and
`drafts/banked_t14_shard0/slot.log` (producer RESULT
paired=14165, EXIT:0). Record dispatched head; slot.log
`head:` must equal it. Exactly one dispatch, caps frozen
(inner 900 / timeout_minutes 30, B0=5000000, A=B_taper=32.5,
ceiling=45.9673), no retry in-lane, no shards 1..31 until
the branch is read:

```
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=python \
  -f target=drafts/bddf_t14_verify_shard0.py \
  -f args= -f env= \
  -f inner_timeout_seconds=900 \
  -f timeout_minutes=30 \
  -f oai=false
```

Bank the artifact slot.log verbatim (suggested
`drafts/banked_t14_verify_shard0/slot.log`, currently
absent — confirmed this audit, as is the wrapper). Branch
is read from that slot.log, never from gh run status alone.
Pre-registered expectation: completion needs
<=900000/14165 = 63.5 ms/rec vs loaded local 2202-5044
ms/rec observed; branch B (timeout, priced) is the likely
outcome and is a successful calibration if PROGRESS lands.
Do not raise the cap to chase completion.

## Branch criteria A/B/C/D (read in precedence D-common, C, A, B)

Common gate (all branches; any failure = D): slot.log
header `kind: python`, `target:
drafts/bddf_t14_verify_shard0.py`, `args:` empty,
`head: <dispatched head>`, then
`PROGRESS parse file=1/1 recs_so_far=14165 elapsed_s=<t>`
and `PROGRESS verify_start logs=1 records=14165
dupes_dropped=0`. (14165/0 are forced: shard0 paired=14165
and within-shard (p,r) dupes would already break the
producer count.)

- **A. Complete pass.** Common gate + `EXIT:0` + exactly
  one verifier RESULT, field-exact except `<w>`:
  `RESULT bddf_t14_shards_verify logs=1 records=14165
  dupes_dropped=0 verified=14165 rejected=0 unverified=0
  W_paired_plateau=<w> A=32.5 B_taper=32.5 ceiling=45.9673
  B0=5000000 pass=1 W_S_and_scorer_owed=1 delta_paid=0
  grh=1`. Rate = last `PROGRESS verify` `ms_per_rec`
  (done=14160 at cadence 10; verify-phase only),
  cross-checked vs slot `elapsed_seconds`/14165 (incl.
  parse, upper bound). Only then price shards 1..31:
  distinct wrappers `drafts/bddf_t14_verify_shard<K>.py`
  (template above, only shardK in docstring + log path
  changed), each kind=python cap900/30min, parallel;
  predicted wall_K = records_K x ms_per_rec (records_K
  from producer RESULTs, <=14165, sum over 32 = 348145)
  must be <=720s (80% of cap) for every K, else
  chunk/reprice instead of dispatching. Fold acceptance
  unchanged: 32/32 pass=1 rejected=0, then W_S scorer;
  shard0 W alone is not a margin, delta_paid stays 0.
- **B. Timeout, priced (expected).** Common gate +
  `EXIT:124`, no verifier RESULT, >=1 `PROGRESS verify
  done=<d>/14165 verified=<v> rejected=<r> unverified=<u>
  elapsed_s=<t> ms_per_rec=<x> eta_s=<y>` with v+r+u=d
  and r=u=0 on every line. Calibration succeeds as
  pricing: exact GHA rate x ms/rec (last line), shard0
  needs 14165*x/1000 s, fold aggregate 348145*x/1000 s
  CPU. STOP: dispatch nothing further, raise no cap;
  main reprices — verifier optimisation (deg-27 norm
  path, new code) vs sub-shard chunking (chunk <=
  floor(720000/x) records per distinct-target cap900
  slot, slots = ceil(348145/chunk)) vs Jason cap
  decision. No partial W exists (W only in final
  RESULT): no margin, no verified-fraction claim beyond
  the count v/d.
- **C. Rejection/failure (overrides A/B).** Any of:
  `EXIT:1` with pass=0 RESULT, rejected>0 or
  unverified>0 in RESULT or any PROGRESS line, or any
  `REJECTED p=...` / `UNVERIFIED p=...` line — including
  on an EXIT:124 run (rejection seen before timeout is C,
  not B). STOP, no fold dispatch, diagnose that record
  first; rate quoted only with the rejection attached.
  (Bare EXIT:1 with no RESULT/PROGRESS evidence, e.g.
  traceback in load_export/import, is not C — it is D:
  nothing was verified or rejected.)
- **D. Void dispatch.** Common-gate failure (head/target/
  args mismatch, missing parse or verify_start PROGRESS,
  records!=14165 or dupes_dropped!=0), `EXIT:2`/REFUSE,
  EXIT:124 with zero verify PROGRESS lines (parse ate the
  cap or cadence override lost), EXIT:0 without the exact
  branch-A RESULT, or traceback before verify_start.
  Calibration inconclusive: discard as evidence (not a
  rate, not a pass, not a rejection); fix ref/wrapper,
  main decides on a fresh single dispatch.

No branch moves delta_paid/poitou_owed/grh, closes any
curve/leaf, or makes anything uploadable; W_S scorer +
labelled margins stay gated on 32/32 verified pass=1
rejected=0. Producer shards are never re-dispatched
(32/32 banked, swarm116 prep); cap>900 / B0>5e6 / re-shard
= named Jason decision.

RESULT swarm116_bddf_t14_verifier_wrapper_spec spec_only=1 wrapper_created=0 wrapper_path=drafts/bddf_t14_verify_shard0.py wrapper_lines=16 wrapper_bytes=544 wrapper_sha256=a1c6ecf8461ab4bca757d4085eddc9721adf24e5842436d823d24cd87254962e progress_every=10_hardcoded_log_shard0_B0_5000000_no_args verifier_sha256=9aac97cb2eb526cff6eb05ee67f048a5c7ca69457f624d049fc8a54041d74701 records=14165 complete_needs_ms_per_rec_le63.5 dispatch=exactly1_kind_python_inner900_min30_oai_false_ref_R1H2 branch_A=EXIT0_pass1_verified14165_rejected0_then_31_distinct_wrappers_pred_le720s branch_B=EXIT124_PROGRESS_rate_r_u_0_stop_reprice_no_cap_raise branch_C=rejected_or_unverified_gt0_overrides_AB_stop_diagnose branch_D=common_gate_fail_or_no_progress_void delta_paid=0 poitou_owed=1 grh=1 closes=0 dispatched=0
EXIT:0

## Friction footer
- Trouble: the wrapper spec lived only inside
  swarm112_t14_gha_shard0 prose while two later sheets
  (swarm113, swarm116 lane 7) referred to it as merely
  "missing" — main creating it must re-extract from a
  130-line sheet and any transcription drift (cadence,
  log path, B0) silently changes the calibration.
  Rule: a to-be-created file gets its exact bytes +
  sha256 + line/byte count in the spec note, and the
  creating lane hash-checks before commit; "create
  verbatim from <sheet>" alone is not a spec.
- Trouble: branch C vs D overlap on bare EXIT:1
  (verify_logs returns 1 on pass=0, but an unhandled
  traceback also exits 1) and B vs C overlap on
  EXIT:124-after-rejection were implicit in swarm112.
  Rule: dispatch cards state branch precedence and
  classify by slot.log evidence lines, never by EXIT
  code alone.
- Measure: next t14 artefact = wrapper file at the
  sha above + one banked shard0 calibration slot.log
  with branch letter A/B/C/D and exact GHA ms/rec;
  0 further t14 prep/spec sheets and 0 producer
  re-dispatch until it lands.
