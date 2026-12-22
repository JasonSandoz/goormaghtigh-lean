# swarm123 — commit manifest to enable GHA dispatches (main executes; author did NOT commit/push)

Date: 2026-12-22. Repo `~/workspace/goormaghtigh-lean`, branch
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`, HEAD `3204691`, dirty = 366
entries (311 `??`, 50 `D`, 5 `M`) at audit time. GHA slots check out the
pushed ref, so every dispatch target below is vacuous/stale until this
commit is pushed. Dispatch afterwards with
`--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2` and require
RESULT+EXIT in slot.log (standing rule).

## Commit exactly these 22 files (+ this manifest = 23)

Total 271,711 bytes for the 22; none >5 MB; no pycache, no logs.

### Code / Lean targets (7 files, 156,238 B)

| status | bytes | path | enables |
|---|---|---|---|
| M | 26,954 | `drafts/bddf_plateau_actual_t15_t16.py` | t15 hardened (swarm122 delta_t15_harden; push-before-dispatch stated in sheet) |
| M | 6,845 | `drafts/bddf_poitou_lemma.lean` | Poitou header fix paired with PoitouLinkage |
| M | 67,875 | `drafts/generic_selmer_verifier.py` | verifier (swarm122_c19_verifier) |
| ?? | 14,319 | `drafts/PoitouLinkage.lean` | PoitouLinkage 313-line bridge (swarm122_poitou_linkage) |
| ?? | 17,639 | `drafts/crack102.py` | C19 crack102 producer (swarm122_c19_crack102) |
| ?? | 16,485 | `drafts/t12_p2_pilot.py` | t12 P2 pilot (swarm122_t12_p2) |
| ?? | 6,121 | `drafts/t18_chunk_gen.py` | t18 chunk generator (swarm122_t18_chunk_gen) — see chunk caveat below |

### swarm121 sheets (8 files, 66,305 B)

| bytes | path |
|---|---|
| 10,747 | `drafts/swarm121_c19_gap1_next.md` |
| 9,617 | `drafts/swarm121_c19_iso.md` |
| 9,238 | `drafts/swarm121_coleman_t8_labels.md` |
| 5,533 | `drafts/swarm121_delta_t15.md` |
| 6,868 | `drafts/swarm121_poitou_next.md` |
| 7,999 | `drafts/swarm121_t12_gap2_next.md` |
| 7,570 | `drafts/swarm121_t17_iso.md` |
| 8,733 | `drafts/swarm121_t18_bridge_resplit.md` |

### swarm122 sheets (7 files, 49,168 B)

| bytes | path |
|---|---|
| 5,730 | `drafts/swarm122_c19_crack102.md` |
| 4,072 | `drafts/swarm122_c19_verifier.md` |
| 6,170 | `drafts/swarm122_delta_t15_harden.md` |
| 14,969 | `drafts/swarm122_exact_square_cert_port.md` |
| 4,987 | `drafts/swarm122_poitou_linkage.md` |
| 7,198 | `drafts/swarm122_t12_p2.md` |
| 6,042 | `drafts/swarm122_t18_chunk_gen.md` |

Plus this file: `drafts/swarm123_commit_manifest.md`.

## t18 chunk caveat (only gap in the set)

The 8 chunk files do NOT exist yet — only the generator does.
`drafts/swarm122_t18_chunk{0..7}.lean` and
`drafts/swarm122_t18_chunk_manifest.json` are absent from disk/status.
If the GHA target is a chunk file (not the generator), main must first
run, locally (light Python, no Lean):

```sh
python3 drafts/t18_chunk_gen.py          # default mode emits 8 chunks + manifest
python3 drafts/t18_chunk_gen.py --check  # verify; require CHECK PASS
```

then add those 9 generated files to the same commit (sizes TBD at
generation; source monolith is 1,157,405 B tracked, so each chunk is
expected well under 5 MB — verify with `du` before adding). If instead
the slot runs the generator itself, the 22-file commit suffices as-is.
Dependencies already tracked/clean, no action: `drafts/crack97.py`,
`drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`,
`drafts/swarm111_t18_orbit_cond2_verify.json`, `drafts/PoitouBDDFCert.lean`.
Note: `drafts/swarm119_c19_crack102_construction.md` (cited by crack102
sheet) is untracked and NOT in this set — add it only if main wants the
provenance chain in-repo; not needed for dispatch.

## Exact commands for main

```sh
cd ~/workspace/goormaghtigh-lean
git add \
  drafts/bddf_plateau_actual_t15_t16.py \
  drafts/bddf_poitou_lemma.lean \
  drafts/generic_selmer_verifier.py \
  drafts/PoitouLinkage.lean \
  drafts/crack102.py \
  drafts/t12_p2_pilot.py \
  drafts/t18_chunk_gen.py \
  drafts/swarm121_c19_gap1_next.md \
  drafts/swarm121_c19_iso.md \
  drafts/swarm121_coleman_t8_labels.md \
  drafts/swarm121_delta_t15.md \
  drafts/swarm121_poitou_next.md \
  drafts/swarm121_t12_gap2_next.md \
  drafts/swarm121_t17_iso.md \
  drafts/swarm121_t18_bridge_resplit.md \
  drafts/swarm122_c19_crack102.md \
  drafts/swarm122_c19_verifier.md \
  drafts/swarm122_delta_t15_harden.md \
  drafts/swarm122_exact_square_cert_port.md \
  drafts/swarm122_poitou_linkage.md \
  drafts/swarm122_t12_p2.md \
  drafts/swarm122_t18_chunk_gen.md \
  drafts/swarm123_commit_manifest.md
# only if chunk files were generated above:
# git add drafts/swarm122_t18_chunk*.lean drafts/swarm122_t18_chunk_manifest.json
git diff --cached --stat   # expect 23 files (or 32 with chunks), ~272 KB added/modified
git commit -m "swarm121/122: t15 hardened, PoitouLinkage, crack102, t12 pilot, verifier, t18 chunk gen"
git push
```

Do NOT use `git add -A` / `git add drafts/` — see exclusions.

## Excluded (344 of 366 dirty entries stay uncommitted)

- All 60 `drafts/__pycache__/*.pyc` entries (50 deletions of tracked
  pyc, 2 modified, 8 untracked incl. `crack102`/`t12_p2_pilot`/
  `generic_selmer_verifier` pyc). Committing the deletions is a
  separate cleanup decision for main/Jason; not needed for dispatch
  and would bloat/confuse this commit.
- 284 other untracked non-pycache files: swarm116–swarm120 sheets and
  ~190 swarm117 moonshot files. None is a dispatch target in the
  swarm121/122 sheets; commit separately if archival is wanted.
- Logs >5 MB: none present among dirty files (largest dirty file is
  well under 5 MB; total dirty on-disk size 2,821,218 B over 316
  existing files). Exclusion is vacuous this round but keep the rule.

## Friction footer

- Friction: brief said "~340 dirty"; actual 366, and "t18 chunks"
  implied chunk files exist — they don't, only the generator. Manifest
  had to split the commit into 22-file base + optional 9 generated
  files. Fix for future briefs: name generator vs generated artefacts
  explicitly ("t18_chunk_gen.py, chunks not yet emitted").
- Friction: 60 tracked/untracked pycache entries pollute every status
  audit. Smallest fix: add `__pycache__/` to `.gitignore` and
  `git rm -r --cached drafts/__pycache__` in a separate cleanup commit
  (Jason/main call — not done here).
- No git commit/push, no Lean, no GHA run by author, per brief.

RESULT swarm123_commit_manifest head=3204691 dirty=366 commit_set=22files_271711B_plus_manifest code=7 swarm121=8 swarm122=7 t18_chunks_absent=generator_only_optional9_generated excluded=344_pycache60_other284 logs_gt5MB=0 committed=0 pushed=0 EXIT:0
