# defaults105 — commit exclusion audit (refresh)

Snapshot: 2026-12-22 ~09:45 PST, branch
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`, HEAD `3204691`
("Bank t18 bridge slot failure no artifact"). Read-only audit:
**no `git add`, no commit, no push.** Counts below are the snapshot
*before* this file was written (writing it adds 1 untracked `.md`);
the tree is live under parallel lanes and drifted 628 → 631 entries
during the audit itself, so re-run `git status --porcelain | wc -l`
immediately before any staging.

## 1. `git status` count

| class | count |
|---|---:|
| total porcelain entries | **631** |
| untracked (`??`), all under `drafts/` | 575 |
| deleted tracked (` D`), all `drafts/__pycache__/*.pyc` | 50 |
| modified tracked (` M`) | 6 |
| staged | 0 |

Modified tracked, split: 3 are `.pyc` binaries
(`bddf_plateau_actual_t15_t16`, `bddf_prime_witness`, `mumford_gap`
under `drafts/__pycache__/`); the 3 real source edits are
`drafts/bddf_plateau_actual_t15_t16.py` (+147/−…),
`drafts/bddf_poitou_lemma.lean`, `drafts/generic_selmer_verifier.py`
(diffstat total: 353 insertions, 42 deletions).

Untracked by extension (575 files, 33,689,561 B = 32.13 MiB):

| ext | n | bytes | MiB |
|---|---:|---:|---:|
| `.log` | 48 | 27,811,560 | 26.52 |
| `.md` | 427 | 2,870,376 | 2.74 |
| `.lean` | 20 | 2,157,779 | 2.06 |
| `.pyc` | 13 | 485,589 | 0.46 |
| `.py` | 16 | 209,977 | 0.20 |
| `.gp` | 50 | 152,242 | 0.15 |
| `.json` | 1 | 2,038 | 0.00 |

There is **no `.gitignore`** in the repo and
`git status --ignored` reports 0 ignored entries — nothing is
auto-excluded; every exclusion below must be explicit in the
staging pathspec.

## 2. Bulk logs > 100 KB (untracked) — EXCLUDE

Threshold >102,400 B. Exactly **6 untracked logs**, 27,721,724 B
(26.44 MiB) = 82% of all untracked bytes:

| bytes | file |
|---:|---|
| 10,469,093 | `drafts/bddf_t16_shard0.log` |
| 4,008,608 | `drafts/bddf_t15_shard0.log` |
| 3,536,078 | `drafts/bddf_t15_shard1.log` |
| 3,361,156 | `drafts/bddf_t15_shard2.log` |
| 3,273,566 | `drafts/bddf_t15_shard3.log` |
| 3,073,223 | `drafts/bddf_t15_shard4.log` |

The other 42 untracked logs are small (89,836 B total: 40
`crack102_cell*_half*.log` ≈1.7 KB each + `delta_t15_envelope.log`
8,359 B + `delta_t16_envelope.log` 12,572 B) and are committable
as evidence. No untracked file exceeds 10 MiB.

Other untracked files >100 KB are not logs: 16 t18 chunk `.lean`
files (see §5).

## 3. `__pycache__` — EXCLUDE all churn

- On disk: `drafts/__pycache__/` = 20 files, 687,887 B (only
  pycache dir in the tree, excl. `.git`/`.lake`).
- Tracked in HEAD: **57** `.pyc` files (all `drafts/__pycache__/`).
- Status churn: 50 deleted + 3 modified + 13 new untracked `.pyc`
  (485,589 B; largest `generic_selmer_verifier` 98,477 B,
  `gen_phi_bridge` 98,404 B). Only 4 tracked `.pyc` are present
  and unmodified.
- Recommendation: exclude the 13 untracked `.pyc` and the 3
  modified `.pyc` from any commit. The 50 deletions are a
  legitimate cleanup *only* as a deliberate, separate decision
  (committing them starts untracking pycache; a blanket
  `git add -A` would also sweep in the 3 modified binaries and
  13 new ones, perpetuating the churn). Adding `__pycache__/`
  to a new `.gitignore` is the durable fix but is itself a repo
  change needing approval.

## 4. Banked dirs — already tracked, NOT a pending exclusion

Correction to the usual "exclude banked logs" assumption: the
banked bulk is **already committed** at HEAD and does not appear
in `git status` at all.

| banked set | dirs/files | bytes | MiB | tracked |
|---|---:|---:|---:|---|
| `drafts/banked_t14_shard{0..31}/slot.log` | 32 dirs / 32 files | 202,397,021 | 193.02 | 32/32 |
| `drafts/banked_t14_verify_shard0/` | 1 dir / 2 files | 193,942 | 0.18 | 2/2 |
| `drafts/banked_20261221_*.log` (+1 summary `.md`) | 87 files | 15,986,080 | 15.24 | 87/87 |
| **banked total** | **33 dirs, 121 files** | **218,577,043** | **208.45** | **121/121** |

Largest banked files: `banked_t14_shard0/slot.log` 8,147,629 B,
shard1 7,301,974 B, shard2 7,045,159 B; pairing logs
`banked_20261221_t13pairing_…` 6,172,770 B, `t11pairing`
3,991,481 B, `t10pairing` 3,492,546 B, `t9pairing` 1,830,873 B.
Context: 122 tracked files >100 KB are present in the tree
(269,679,798 B, incl. `h2_t20_t21_finite.olean` 11,403,896 B);
573 tracked `.log` files exist repo-wide. Excluding *new* bulk
(§2) therefore prevents growth, but the ~193 MiB of t14 slot logs
is already in history — removing it would be a history rewrite,
not a staging decision. `drafts/` overall: 302 MB on disk
(`.git` 117 MB); other tracked subdirs: `t12_reduced/` 21 files
11.40 MiB, `phi_t10_split/` 34 files 0.47 MiB, `theories{,2}/`
25+25 files.

## 5. Borderline: t18 chunk `.lean` files — hold/choose, don't bulk-add

16 untracked files >100 KB, 2,112,686 B total: two near-duplicate
8-chunk sets, `drafts/swarm121_t18_shape_chunk{0..7}.lean`
(131,413–133,161 B each) and `drafts/swarm122_t18_chunk{0..7}.lean`
(131,112–132,644 B each). Corresponding chunks differ (sha256
prefixes all distinct), so they are variants, not copies.
Committing both sets doubles ~2 MiB of generated Lean; pick the
canonical set (with `swarm122_t18_chunk_manifest.json` /
`t18_chunk_gen.py`) or hold both pending the t18 bridge dispatch
decision. Remaining untracked `.lean`: `PoitouLinkage.lean`,
`PoitouLogSound.lean`, `swarm121_t18_cond1.lean`,
`swarm121_t18_core_span.lean` (small, committable).

## 6. Recommended staging shape (for Jason's approval; nothing staged)

Exclude exactly: the 6 bulk logs (§2) + all `__pycache__` churn
(13 untracked + 3 modified `.pyc`, §3); decide separately on the
50 `.pyc` deletions and the t18 chunk sets (§5).

- Candidate A (exclude bulk logs + untracked pyc only):
  556 untracked files, 5,482,248 B (5.23 MiB), + 3 modified
  source files.
- Candidate B (A + hold both t18 chunk sets): 540 untracked
  files, 3,369,562 B (3.21 MiB), + 3 modified source files.

Never `git add -A` / `git add drafts/` on this tree: that sweeps
in 26.44 MiB of shard logs and 16 pycache binaries. Stage by
explicit pathspec with `:(exclude)` for the 6 logs and
`drafts/__pycache__`, then verify `git diff --cached --stat`
contains no `.log` >100 KB and no `.pyc` before committing.

## Friction

- Live tree drifted 628 → 631 status entries during a ~2-minute
  read-only audit (parallel lanes landing `.md` files); any
  manifest count is stale on arrival — anchor to HEAD + timestamp
  and recount at staging time.
- No `.gitignore` exists, so pycache/logs are never auto-excluded
  and 57 `.pyc` + 573 `.log` files are already tracked; the
  exclusion burden falls entirely on staging discipline.
- "Banked = excluded" is false at HEAD: 208.45 MiB of banked logs
  is already tracked, so prior exclusion intent did not hold for
  the t14 shards; only the new t15/t16 shard logs are still
  excludable.
