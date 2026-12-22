# swarm116 dirty-tree triage (2026-12-21 ~15:36 PST)

Read-only audit. Branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, HEAD `850d710`.
Nothing staged. **All dirty/untracked paths are under `drafts/`** — zero dirty
tracked Lean/source/status files outside `drafts/`. Count is live-drifting
(393 → 394 → 395 during this audit) because swarm116 lanes are still writing;
re-run `git status --porcelain -uall | wc -l` immediately before any commit.

## Categories (at 394)

| Category | Count | On disk | Commit safety |
|---|---|---|---|
| Untracked drafts notes `*.md` | 208 | 1.06 MB | SAFE path-scoped, see race note |
| Untracked code/data (`.py` 90 incl. in total, `.json` 4, `.log` 3 non-banked, `.gp` 1, `.lean` 1) | 94 | 3.88 MB | SAFE path-scoped after lane done |
| Banked slot logs `drafts/banked_t14_shard{0..31}/slot.log` | 32 | **202.4 MB** | **DO NOT COMMIT raw** |
| `__pycache__/*.pyc` (52 deleted, 1 modified `mumford_gap`, 2 untracked `crack19/crack33`) | 55 | 98 KB present | Separate cleanup commit only |
| Modified tracked sources | 5 | — | Owner-lane only, do not sweep |
| **Total** | **394** | | |

Extensions: `.md` 208, `.py` 90, `.pyc` 55, `.log` 35, `.json` 4, `.gp` 1, `.lean` 1.
Untracked `.md` by swarm: swarm112 55, swarm113 20, swarm114 8, swarm115 76,
swarm116 49–50 (growing). Untracked code is mostly `crack*.py` (~71 paths
incl. notes) plus `covering.py`, `saturation.py`, `sos_ext.py`, `sos_thin.py`,
`verify_paste{1,2,3}_*.py`, swarm112 verifier `.py/.json/.log` triples.
Largest non-banked untracked: `swarm111_t18_orbit_cond2_verify.json` 1.28 MB,
`swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean` 1.16 MB — committable but
name them explicitly; they are not notes.

## Modified tracked sources (5) — in-flight lanes, never sweep

- `drafts/gen_cond2_bridge.py` +275/−26
- `drafts/t17_v4_dispatch.py` +271/−95
- `drafts/t17_selmer_fast_v4.gp` +115/−45
- `drafts/verify_t17_v4.py` +82/−8
- `drafts/bddf_t14_shards.py` +34/−7

These belong to live t17/bridge/t14 lanes. A path-scoped commit must list its
own paths and exclude these unless the owning lane declares them landed.

## Banked logs — the one real hazard

32/32 shards present, each with `RESULT bddf_t14_pairing_gp shard=N …
delta_paid=0 grh=1` and `EXIT:0` (verified by grep). But raw logs total
202,397,021 bytes (~6.3 MB/shard, max shard0 8.15 MB). `git add drafts/` or
`git add -A` would bloat history by ~202 MB permanently. Bank only the
32 RESULT/EXIT lines (plus shard ranges) into a small summary `.md`/`.json`;
leave raw `slot.log` untracked (or archive outside git).

## Pycache

57 `drafts/__pycache__/*.pyc` are tracked in HEAD and there is **no
`.gitignore`** in the repo. 52 show deleted, `mumford_gap` modified, 2 new
untracked. Committing the deletions is a legitimate cleanup but must be its
own commit (`git add -u drafts/__pycache__` + add `__pycache__/`/`*.pyc` to
`.gitignore`), never mixed into a notes/code commit, and never via `-A`.

## Safe path-scoped commit recipe

1. Never `git add -A`, `git add drafts/`, or `git commit -a` in this tree.
2. Notes: `git add drafts/swarm11{2,3,4,5}_*.md` (closed swarms) — swarm116
   `.md` only after its lanes finish, else half-written notes get banked.
3. Code/data: explicit paths or `drafts/crack*.py` glob after checking no
   crack lane is mid-write; name the two swarm111 large files explicitly.
4. Exclude always: `drafts/banked_t14_shard*/`, `drafts/__pycache__/`, and
   the 5 modified tracked sources (unless owner lane lands them).
5. Verify with `git diff --cached --stat` before committing: expect 0
   `.pyc`, 0 `slot.log`, 0 of the 5 modified sources, total size ≪ 10 MB.

Verdict: tree is commit-safe **only** path-scoped as above; the dirty state
itself is benign (all `drafts/`, nothing staged, no tracked source outside
drafts touched). No closes/progress claimed by this audit.

## Friction
- Count drifted 393→395 during a ~2-minute audit (live swarm116 writers);
  any triage numbers are a snapshot — main agent should recount at commit time.
- No `.gitignore` + 57 tracked `.pyc` guarantees recurring pycache noise in
  every status; smallest fix is the separate cleanup commit above.
- Banked-log RESULT lines are buried in 202 MB of raw log; a RESULT-only
  summary file at banking time would make future audits O(1).
