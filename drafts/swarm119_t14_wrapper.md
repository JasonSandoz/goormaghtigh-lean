# swarm119 lane8 — t14 shard0 verifier wrapper: exact content for main to create

Date: 2026-12-21. Sheet only; wrapper NOT created here, no
Lean/GHA/git/CAS. Source: `drafts/swarm118_bddf_t14.md`
(wrapper absent, sha `a1c6ecf8…`) + verbatim fence in
`drafts/swarm116_bddf_t14_verifier_wrapper_spec.md`.
Re-checked this lane: `drafts/bddf_t14_verify_shard0.py`
absent, `drafts/banked_t14_verify_shard0/` absent,
`drafts/banked_t14_shard0/slot.log` present (8,147,629 B).
Hash re-verified this lane by extracting the single
```python fence from swarm116 spec: 16 lines, 544 bytes,
sha256 below. Labels: `delta_paid=0 poitou_owed=1 grh=1
closes=0`. Caps frozen cap900/`timeout_minutes=30`/B0=5e6;
producer 32/32 banked, never re-dispatch.

## 1. Main creates `drafts/bddf_t14_verify_shard0.py` verbatim

Exactly these 16 lines / 544 bytes incl. final newline,
no additions (no argparse, env reads, extra prints):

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

Load-bearing: distinct target (concurrency group
kind+target, args excluded; branch-A template for shards
1..31); `progress_every=10` not default 1000 (first
PROGRESS ~5–15s at loaded rate vs possibly never in
cap900); hardcoded shard0 log + B0=5000000, no args
(non-empty args in slot.log = branch D); `load_export()`
before `verify_logs` mirrors `main()`; exit = verify_logs
return (0 iff verified==records≠0 else 1; timeout = slot
EXIT:124); relative log path assumes slot CWD = repo root.

## 2. Hash-check before commit (must match exactly)

Expected: 16 lines, 544 bytes, sha256
`a1c6ecf8461ab4bca757d4085eddc9721adf24e5842436d823d24cd87254962e`

```sh
wc -lc drafts/bddf_t14_verify_shard0.py   # 16 544
sha256sum drafts/bddf_t14_verify_shard0.py
# a1c6ecf8461ab4bca757d4085eddc9721adf24e5842436d823d24cd87254962e
```

Any mismatch = transcription drift; do not commit/dispatch,
re-extract from swarm116 spec fence. Also confirm on ref:
patched `drafts/bddf_t14_shards.py` (sha256
`9aac97cb2eb526cff6eb05ee67f048a5c7ca69457f624d049fc8a54041d74701`),
imports `bddf_plateau.py`/`bddf_prime_witness.py`,
`t14_selmer_fast_v3.json`, shard0 slot.log (paired=14165,
EXIT:0). Commit + push wrapper + shard0 slot.log on
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`; record head
(slot.log `head:` must equal it).

## 3. Exactly one dispatch (caps frozen, no retry in-lane)

```sh
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=python \
  -f target=drafts/bddf_t14_verify_shard0.py \
  -f args= -f env= \
  -f inner_timeout_seconds=900 \
  -f timeout_minutes=30 \
  -f oai=false
```

Records=14165; completion needs ≤63.5 ms/rec (branch B
timeout expected = successful calibration if PROGRESS
lands). Bank artifact verbatim to
`drafts/banked_t14_verify_shard0/slot.log`; branch read
from slot.log only, precedence D-common, C, A, B:
**A** EXIT:0 pass=1 verified=14165 rejected=0 ⇒ price
shards 1..31 distinct wrappers, each predicted ≤720s,
then W_S scorer. **B** EXIT:124 + PROGRESS rate,
rejected=unverified=0 ⇒ stop, reprice (optimise /
sub-shard chunk / Jason cap decision), no cap raise, no
partial W. **C** rejected/unverified >0 (overrides A/B,
incl. pre-timeout) ⇒ stop, diagnose that record.
**D** head/target/args mismatch, records≠14165, or no
verify PROGRESS ⇒ void, discard. No branch moves
`delta_paid/poitou_owed/grh`; shards 1..31 not dispatched
until branch read; cap>900/B0>5e6 = Jason decision.

RESULT swarm119_t14_wrapper wrapper_absent_rechecked=1 verify_banked_absent=1 shard0_log_bytes=8147629 wrapper_path=drafts/bddf_t14_verify_shard0.py wrapper_lines=16 wrapper_bytes=544 wrapper_sha256=a1c6ecf8461ab4bca757d4085eddc9721adf24e5842436d823d24cd87254962e hash_reverified_from_swarm116_fence=1 hashcheck=wc-lc_plus_sha256sum_before_commit dispatch=exactly1_kind_python_inner900_min30_oai_false_ref_R1H2 records=14165 complete_needs_ms_per_rec_le63.5 branch_precedence=Dcommon_C_A_B delta_paid=0 poitou_owed=1 grh=1 closes=0 created=0 dispatched=0
EXIT:0

## Friction footer
- Trouble: this is the 4th sheet (112→116→117/118→119)
  carrying the same 16-line wrapper spec while the file
  itself stays uncreated; each re-spec costs a lane and
  risks drift, buying only a negative re-check.
  Rule: a spec'd-but-uncreated file older than one swarm
  goes on main's create-now list (create + hash-check +
  commit in the integrating turn); swarm lanes get it
  only if main records why creation is blocked.
- Measure: next t14 artefact = wrapper file at sha
  `a1c6ecf8…962e` committed + one banked shard0
  calibration slot.log with branch A/B/C/D; 0 further
  t14 wrapper/spec sheets until it lands.
