# swarm116 phi t10 — verify common+row0–row9 banking + assembly slot

Light audit only: read `drafts/swarm116_next_critical.md` lane 5,
`drafts/swarm112_phi_next.md`, `drafts/swarm112_phi_banking.md`,
`drafts/swarm111_phi_assembly_fix2.md`, `drafts/swarm113_dispatch_next.md`
§6, and the split files/manifest. No dispatch, no Lean, no git/GHA/CAS.
This file is the only write.

## Verdict: files/manifest intact, NOT banked (0/11 in repo)

- `sha256sum -c drafts/phi_t10_split/MANIFEST.sha256` from repo root:
  **12/12 OK, EXIT:0** (common, row0–row9, assembly). Manifest paths
  carry the `drafts/phi_t10_split/` prefix, so cwd must be repo root.
- All 12 files import-free (`grep ^import` = none), `native_decide`
  count 0 in every file. Lines: common 603, row0–row9 584 each,
  assembly 608.
- Assembly fix2 in place: `set_option maxRecDepth 8192 in` at
  assembly.lean:576, before the `/-- -/` doc comment (:577–580),
  `theorem rows_ok_of` at :581, proof body
  `unfold certRows; simp only [List.all, h0..h9, Bool.true_and]`
  verbatim from fix1. Grammar-reasoned, not machine-checked.
- **Banking: 0/11.** No artefact in repo records a post-prefix-fix
  slot.log `EXIT:0` + RSS + head sha for common or any row at its
  current manifest sha. Re-checked this lane: each common/row sha
  prefix occurs in drafts/*.md only in
  `drafts/swarm110_phi_prefix_fix.md` (emit table) and
  `drafts/swarm112_phi_banking.md` (the audit recording the gap);
  no `banked_*phi*` log, no phi slot.log. This confirms, and does
  not supersede, swarm112_phi_banking / swarm112_status_fold /
  swarm113 §6 (`banked 0/12`). Pre-prefix passes do not bank;
  prefix-elaborates-in-assembly (run 50896158696 reaching
  `rows_ok_of`) is inference, not banking.
- Assembly itself: fix2 sha never run; prior shas known-RED
  (50896158696 EXIT:1 maxRecDepth pre-fix1, 50897891524 syntax
  fix1). Never re-dispatch the un-split shape (EXIT:-9 OOM).

## Manifest shas (current, verified above)

| Target | sha256 | Banked? |
|---|---|---|
| common.lean | `cd791036c44d88f4c9a7b8210d7c0e0b2fe63b498e1acbfa024992bd37590ce7` | NO — UNKNOWN, slot owed |
| row0.lean | `3b1b9f0405506c832bd2ee5bdbafd632f908213a1b76034a33f91c8ec8512b63` | NO — UNKNOWN, slot owed |
| row1.lean | `a9dcdff08ca61b51c1dd60134f027d15adf4be8edf756dd57b121d280332e33a` | NO — UNKNOWN, slot owed |
| row2.lean | `30f007c0c0d9b2e2c2d438c56e76a45f957db16f933cd425cb971bedeb9c4b67` | NO — UNKNOWN, slot owed |
| row3.lean | `d775882c46831ec42f011ceebd5b8b63cc2fcbc1f48eb8e11ad759005978bcb2` | NO — UNKNOWN, slot owed |
| row4.lean | `6b701ab67c85795a39264a876c3b857b847e0c9d0852bdd242e319041a5e8a5d` | NO — UNKNOWN, slot owed (memory-risk, deg-17) |
| row5.lean | `3d4ab317b8ddfe35fe5d36cd3bc42a16ab3c744cfc1275b8ced12b0282c49509` | NO — UNKNOWN, slot owed |
| row6.lean | `403bb35359e1d571dd24fddd36f8d88832920e842cb12de1e22c2cf5ba4fdaae` | NO — UNKNOWN, slot owed |
| row7.lean | `846ee15feddf4ce0d47d01079e9cc1d65caabb419df56f03a1d56f7db3509663` | NO — UNKNOWN, slot owed |
| row8.lean | `a07773114fac5c3cac1d24aaeddd4c96dc10a35c913edbf7fe83dbc9a576d4d4` | NO — UNKNOWN, slot owed |
| row9.lean | `79f1ba850fe0cb74df208f426583bef6da6d05f6481e1ee297eaab193ce74766` | NO — UNKNOWN, slot owed |
| assembly.lean | `ad4cde0448ac979d9c43c65a72cad9732ef35d404214e199edb45579c22d3ec1` | NO — fix2 unrun, slot owed |

## Exact assembly-only slot (conditional — read precondition)

Assembly-only is valid **only if** main first folds external green
artefacts for common+row0–row9 (one line per target: run id, EXIT,
RSS, head sha, file sha = manifest sha above) into drafts/. On repo
evidence alone the dispatch set is **12 targets**, cheap-first
common, row2, row3, row6, row9, row0, row1, row7, row8, row5, row4,
assembly (swarm108 §3 / swarm113 §6), each with the same shape
below substituting its target. One dispatch per target; brace form
is not a valid single target.

Preconditions (main-held, not checked here — no git in this lane):
fix2 assembly + MANIFEST committed/pushed on the ref (GHA checks
out the ref; uncommitted bytes invisible), `gh run list` dedupe
check, pushed head sha recorded. Caps frozen; raising
inner 600 = Jason decision.

```bash
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean \
  -f target=drafts/phi_t10_split/assembly.lean \
  -f inner_timeout_seconds=600 \
  -f timeout_minutes=30 \
  -f oai=false
```

- `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2` mandatory
  (wrong-ref runs vacuous). `inner_timeout_seconds=600` frozen cap;
  `timeout_minutes=30` headroom only. `oai=false` (import-free).
  `args`/`env` omitted. Concurrency per kind+target.
- Acceptance: download `heavy-slot-log`, bank slot.log; head sha =
  pushed head carrying assembly sha `ad4cde04…d3ec1`, `EXIT:0`,
  `elapsed_seconds`, peak RSS. kind=lean emits no `RESULT` line —
  acceptance triple is EXIT+RSS+head, not RESULT+EXIT.
- On EXIT:0 with other 11 banked: 12/12 piecewise green, then
  axioms scratch, mutations M1–M6, integrated confirmation, docs
  fold. Ceiling regardless: t10 φ finite layer only, δ_class/GRH
  unmoved, closes=0. Claim wording until then: "φ t10 split fix2
  emitted, manifest 12/12 OK, 0/12 banked green in repo, Lean
  slots owed" — never "phi split checked".

RESULT swarm116_phi_t10_verify manifest_check=12of12_OK_EXIT0 banked_common_rows=0/11 assembly_banked=0 assembly_sha=ad4cde0448ac979d9c43c65a72cad9732ef35d404214e199edb45579c22d3ec1 assembly_only_conditional_on_external_artefacts dispatch_set_on_repo_evidence=12 kind=lean inner_timeout_seconds=600 timeout_minutes=30 oai=false ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2 dispatched=0 lean_run=0 git_run=0 gha_run=0 closes=0 EXIT:0

## Friction footer

- Slowed by: lane 5's "verify … banked" phrasing presupposes
  banking that swarm112 already showed absent; re-audit was a
  sha-prefix grep across drafts/*.md + manifest re-check, cheap
  but still a repeat of swarm112_phi_banking because no fold
  landed since. Rule: main either folds external phi artefacts
  or dispatches the 12 — a third banking audit buys nothing.
- Guessed: nothing about run outcomes or commit state (commit
  state explicitly UNKNOWN, no git run); assembly parse validity
  remains grammar-reasoned per swarm111, fallback plain `/- -/`.
- Rule that would help: bank every heavy-slot target same-turn as
  `banked_<date>_<target>_<runid>.log` (EXIT+RSS+head+file sha),
  failures included — phi is still the lane unable to prove its
  own state, and each re-audit re-derives 0/11 from absence.
