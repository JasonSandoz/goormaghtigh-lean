# swarm117 lane12 — t14 shard0 verifier wrapper: verbatim-extract + precondition check

HEAD `acb792abf7a683c12f85bda88d98048f481df59e`, branch
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`. Check only: no wrapper
created, no dispatch, no Lean, no git write, no verifier/CAS run.
Source: `drafts/swarm117_delta_next.md` item 1 (t14 cheapest next =
16-line wrapper from swarm116 spec + one verifier slot cap900/30) and
`drafts/swarm116_bddf_t14_verifier_wrapper_spec.md`.
Labels whole: `delta_paid=0 poitou_owed=1 grh=1 closes=0`.

## Verdict: extractable verbatim, sha exact — main can create + dispatch

- Spec contains exactly **one** ```python fence. Extracted in memory
  (regex over the spec, nothing written): **16 lines, 544 bytes incl.
  final newline, sha256
  `a1c6ecf8461ab4bca757d4085eddc9721adf24e5842436d823d24cd87254962e`**
  — byte-identical to the sha stated twice in the spec and to the
  `a1c6ecf8…962e` quoted in `swarm117_delta_next.md`. No transcription
  ambiguity: main should extract that fence programmatically (or
  hash-check after writing) rather than retype.
- In-memory `compile()` of the extracted bytes passes. Load-bearing
  tokens each occur exactly once: `progress_every=10`, `5000000`,
  `drafts/banked_t14_shard0/slot.log`, `load_export()`, `verify_logs(`.
  No argparse/env/extra prints, per spec.
- Wrapper `drafts/bddf_t14_verify_shard0.py` still **absent** on disk;
  `drafts/banked_t14_verify_shard0/` also absent (no prior calibration
  banked). Neither path is git-ignored.

## Preconditions on disk (all present; one commit gap)

| precondition | state |
|---|---|
| `drafts/bddf_t14_shards.py` (patched verifier) | present, 309 lines, sha256 `9aac97cb2eb526cff6eb05ee67f048a5c7ca69457f624d049fc8a54041d74701` = spec sha; tracked, **clean vs HEAD** (no diff). `verify_logs(paths,b0,progress_every=1000)` :176, PROGRESS at :205, RESULT :216-222 ending `W_S_and_scorer_owed=1 delta_paid=0 grh=1`, `--progress-every` :289, `A_PLAT, BT_PLAT, CEILING = 32.5, 32.5, 45.9673` :79, `load_export()` :91 |
| `drafts/bddf_plateau.py` (import :72) | present, 301 lines, sha256 `1b34c350b4e9be3c4d6830efb0421a74af7dd11b995f8bc3d70cf30049225f02`; tracked, clean vs HEAD; stdlib-only imports |
| `drafts/bddf_prime_witness.py` (import :73) | present, 294 lines, sha256 `7eddd4eda3b6bee6123cc4fd6dcddc01cee77b11a82e0f3326cdf405c15b8400`; tracked, clean vs HEAD; stdlib-only imports |
| `drafts/t14_selmer_fast_v3.json` (`EXPORT` :75, read by `load_export`) | present, 80750 bytes, sha256 `c98391f18d8e17e0efadddb762c130e90aa94416f91835960955a7a854dc022a`; tracked, clean vs HEAD |
| `drafts/banked_t14_shard0/slot.log` (hardcoded log) | present, 8147629 bytes, sha256 `f4c33b438787099789406532246c5b557a5d2125f97b5d04cf8c9bc72aeeede0`; header `kind: gp / target: drafts/bddf_t14_shard0.gp / head: 8a6863179cb196c0f37ea887881f290c98a3f7b3`; `grep -c '^PAIRED '` = **14165**; tail `RESULT bddf_t14_pairing_gp shard=0 lo=0 hi=156250 primes=14373 candidates=14165 paired=14165 skipped=0 B0=5000000 elapsed_ms=100802 delta_paid=0 grh=1` + `EXIT:0`. **Untracked** (`?? drafts/banked_t14_shard0/`) — the one gap: main must add/commit/push this log (8.1 MB) with the wrapper before dispatch, else the slot checks out a ref without the log and the run is branch-D void |
| `.github/workflows/heavy-slot.yml` | tracked, clean vs HEAD; inputs `kind/target/args/env/inner_timeout_seconds/timeout_minutes/oai` all exist; concurrency group `heavy-slot-${kind}-${target}` confirms distinct-target rationale |
| spec file itself | tracked, clean vs HEAD |

Note vs `swarm117_delta_next.md` wording ("commits/pushes with patched
`bddf_t14_shards.py` + banked shard0 log"): the patched verifier is
already committed at HEAD `acb792a` — only the wrapper (new) and
`banked_t14_shard0/slot.log` (untracked) need adding. The other 31
`banked_t14_shard*/` dirs are also untracked but are **not** needed for
the shard0 calibration; adding them is a branch-A decision, not a
precondition here.

## Exact next step for main (not done here)

1. Create `drafts/bddf_t14_verify_shard0.py` from the spec's single
   python fence; verify 16 lines / 544 bytes / sha256 `a1c6ecf8…962e`
   before commit.
2. Commit + push wrapper + `drafts/banked_t14_shard0/slot.log` on
   `Goormaghtigh.goormaghtigh_conjecture.R1.H2`; record dispatched head.
3. Exactly one dispatch, caps frozen: `gh workflow run heavy-slot.yml
   --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=python
   -f target=drafts/bddf_t14_verify_shard0.py -f args= -f env=
   -f inner_timeout_seconds=900 -f timeout_minutes=30 -f oai=false`.
4. Bank artifact slot.log verbatim (suggested
   `drafts/banked_t14_verify_shard0/slot.log`); read branch A/B/C/D per
   swarm116 spec precedence (D-common, C, A, B), never from gh status
   alone. Completion needs ≤63.5 ms/rec over 14165 records; branch B
   (EXIT:124 + PROGRESS rate, rejected=unverified=0) is the expected,
   successful calibration. No cap raise, no retry in-lane, no shards
   1..31 until branch read; producer shards never re-dispatched.

RESULT swarm117_t14_wrapper_check head=acb792a spec=drafts/swarm116_bddf_t14_verifier_wrapper_spec.md python_fences=1 wrapper_lines=16 wrapper_bytes=544 wrapper_sha256=a1c6ecf8461ab4bca757d4085eddc9721adf24e5842436d823d24cd87254962e sha_match=1 compile_ok=1 wrapper_on_disk=0 verify_banked=0 verifier_sha256=9aac97cb2eb526cff6eb05ee67f048a5c7ca69457f624d049fc8a54041d74701 verifier_tracked_clean=1 imports_plateau_witness_tracked_clean=1 export_json_tracked_clean=1 shard0_log_present=1 shard0_log_bytes=8147629 shard0_paired=14165 shard0_EXIT0=1 shard0_log_tracked=0 commit_gap=wrapper_plus_shard0_log_only next=main_create_hashcheck_commit_push_1_dispatch_kind_python_cap900_min30_oai_false delta_paid=0 poitou_owed=1 grh=1 closes=0 wrapper_created=0 dispatched=0
EXIT:0

## Friction footer

- Trouble: `swarm117_delta_next.md` says commit "patched
  `bddf_t14_shards.py` + banked shard0 log", but the patched verifier
  is already tracked-clean at HEAD while the 8.1 MB shard0 log is
  untracked — the phrasing hides which file is actually the gap, and
  dispatching without it yields a void branch-D slot that burns the
  one calibration. Rule: dispatch cards state per-precondition
  tracked/clean vs untracked/absent (as in the table above), not a
  prose bundle.
- Trouble: this lane re-verified a spec whose sha/lines/bytes were
  already exact in swarm116; the only new facts are the in-memory
  fence extraction matching and the tracked-status split. Rule:
  wrapper-check lanes are one-shot — next t14 artefact is the wrapper
  file at sha `a1c6ecf8…962e` + one banked calibration slot.log with
  branch letter; 0 further wrapper/spec/check sheets until it lands.
- Measure: extraction was programmatic (single fence, sha recomputed),
  so main creating the wrapper the same way removes the transcription
  risk swarm116 flagged; if main retypes instead, the pre-commit
  hash-check is the only guard.
