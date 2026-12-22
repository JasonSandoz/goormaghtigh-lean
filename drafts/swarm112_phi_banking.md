# swarm112 phi t10 split — banking audit common + row0–row9

Light lane: no git/Lean/GHA run, nothing dispatched. Question
(from `drafts/swarm112_phi_next.md` gap): are common + row0–row9
banked green at current (post-prefix-fix) shas, per repo
artefacts/logs?

## Answer: NO — 0/11 banked in repo; all 11 UNKNOWN, still owed

No artefact in the repo records a post-prefix-fix `EXIT:0` (with
RSS/head) for any of common/row0–row9 at its current sha. The
only mentions of the 11 current shas anywhere in `drafts/*.md`,
`drafts/*.log`, `*.md` are the emit table in
`drafts/swarm110_phi_prefix_fix.md` itself (grep per sha prefix:
exactly that one file each). There is no `banked_*phi*` log, no
`slot.log` for any phi split target (only `banked_t14_shard*/`),
no fold sheet with run ids, and STATUS.md still carries the
pre-split state ("Phi t10: swarm108 per-row split spec only;
Lean-unchecked"). The only phi check log,
`drafts/check_20261220_phi_t10_split.log`, is START-only at the
pre-split source sha `e98d6cac…` — no EXIT, wrong bytes.

Bank criterion (swarm108 §3 / swarm112_phi_next): slot.log
`EXIT:0` + max RSS + head sha, file at manifest sha. None of the
11 meets it on repo evidence. "Assembly only" next slot is
therefore NOT established; assembly + all 11 are owed unless main
holds run artefacts outside the repo (then fold them per below).

## Table

Current shas = `drafts/phi_t10_split/MANIFEST.sha256`, re-verified
this lane: `sha256sum -c` from repo root 12/12 OK, EXIT:0.
Evidence column = best repo evidence at that sha.

| Target | sha256 (current) | Evidence at current sha | Unknown / owed |
|---|---|---|---|
| common.lean | `cd791036c44d88f4c9a7b8210d7c0e0b2fe63b498e1acbfa024992bd37590ce7` | sha listed only in swarm110 prefix-fix table; no run id/EXIT/RSS | banked? UNKNOWN — slot owed |
| row0.lean | `3b1b9f0405506c832bd2ee5bdbafd632f908213a1b76034a33f91c8ec8512b63` | same, emit table only | UNKNOWN — slot owed |
| row1.lean | `a9dcdff08ca61b51c1dd60134f027d15adf4be8edf756dd57b121d280332e33a` | same | UNKNOWN — slot owed |
| row2.lean | `30f007c0c0d9b2e2c2d438c56e76a45f957db16f933cd425cb971bedeb9c4b67` | same | UNKNOWN — slot owed |
| row3.lean | `d775882c46831ec42f011ceebd5b8b63cc2fcbc1f48eb8e11ad759005978bcb2` | same | UNKNOWN — slot owed |
| row4.lean | `6b701ab67c85795a39264a876c3b857b847e0c9d0852bdd242e319041a5e8a5d` | same (memory-risk row, deg-17) | UNKNOWN — slot owed |
| row5.lean | `3d4ab317b8ddfe35fe5d36cd3bc42a16ab3c744cfc1275b8ced12b0282c49509` | same | UNKNOWN — slot owed |
| row6.lean | `403bb35359e1d571dd24fddd36f8d88832920e842cb12de1e22c2cf5ba4fdaae` | same | UNKNOWN — slot owed |
| row7.lean | `846ee15feddf4ce0d47d01079e9cc1d65caabb419df56f03a1d56f7db3509663` | same | UNKNOWN — slot owed |
| row8.lean | `a07773114fac5c3cac1d24aaeddd4c96dc10a35c913edbf7fe83dbc9a576d4d4` | same | UNKNOWN — slot owed |
| row9.lean | `79f1ba850fe0cb74df208f426583bef6da6d05f6481e1ee297eaab193ce74766` | same | UNKNOWN — slot owed |
| assembly.lean (context) | `ad4cde0448ac979d9c43c65a72cad9732ef35d404214e199edb45579c22d3ec1` | known-RED twice post-prefix: 50896158696 EXIT:1 maxRecDepth (pre-fix1 sha `5283f7af…`), 50897891524 syntax (fix1 sha `1e0b9483…`); fix2 sha never run | slot owed (swarm112_phi_next dispatch) |

## Indirect evidence (de-risks, does not bank)

- Pre-prefix batch: swarm110 prefix-fix records "GHA phi split
  11/12 FAILURE EXIT:1" at `common.lean:496`
  `dotF_succ_double` — i.e. pre-fix bytes failed in the shared
  prefix; no per-target run ids/EXITs folded, and pre-fix passes
  (if any) would not bank at current shas anyway.
- Post-prefix assembly run 50896158696 got past the prefix to
  `assembly.lean:593` (`rows_ok_of` maxRecDepth), so the added
  `simp` closing `dotF_succ_double` elaborated in assembly's
  copy. Common/row0–row9 share lines 1–579 byte-identically
  (verified this lane: identical sha256 of head-579,
  `243ca3a533eb2b17…`, all 11; assembly differs only from
  l.576 `set_option`). So the prefix fix itself is very likely
  sound in all 11 — but their distinct tails have never been
  machine-checked at current shas: common's
  `shape_ok`/`a0_row_ok`/`constants_ok` (`decide +kernel`) and
  each row's `row_ok_i` (`decide +kernel`, row4 deg-17 literal
  is the memory risk). Prefix-elaborates ≠ file green ≠ banked.
- Assembly-only redispatches after the prefix fix are consistent
  with main believing the 11 banked, but belief is not an
  artefact; nothing in-repo substantiates it.

## Consequence for main

Dispatch set is 12 targets, not 1, unless main produces the
missing artefacts: cheap-first common, row2, row3, row6, row9,
row0, row1, row7, row8, row5, row4, assembly (swarm108 §3 order;
assembly fix2 shape per swarm112_phi_next: kind=lean,
`--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`,
inner_timeout_seconds=600, timeout_minutes=30, oai=false).
If main does hold green slot.logs for the 11 from outside the
repo, fold one line per target (run id, EXIT, RSS, head sha,
file sha) into drafts/ before claiming 11/12 — that fold is
exactly the missing artefact. Claim wording until then:
"φ t10 split fix2 emitted, manifest 12/12 OK, 0/12 banked
green in repo, Lean slots owed" — never "phi split checked".
Ceiling unchanged: t10 φ finite layer only; δ_class/GRH
unmoved, closes=0.

RESULT swarm112_phi_banking banked_common_rows=0/11 unknown=11 assembly=known_red_fix2_unrun manifest_check_EXIT=0 evidence=emit_table_only_no_slotlogs next=dispatch_12_or_fold_external_artefacts lean_run=0 gha_run=0 git_run=0 closes=0 EXIT:0

## Friction footer

- Slowed by: same gap swarm112_phi_next flagged — heavy-slot
  results for phi targets were never folded into drafts/, so
  banking had to be reconstructed by sha-grep across all
  md/log (and came up empty) instead of read off one sheet.
  Rule (repeat, now with cost measured): every heavy-slot batch
  fold writes one line per target (run id, EXIT, RSS, head sha,
  file sha) into a drafts/ sheet the same turn, including
  failures — the pre-prefix "11/12 FAILURE" line has no run ids,
  so even the failure batch cannot be audited per target.
- Guessed: nothing about run outcomes; "prefix fix sound in
  the 11" is labelled inference from byte-identical head-579 +
  assembly reaching l.593, explicitly not banking.
- Rule that would help: name banked artefacts uniformly
  (`banked_<date>_<target>_<runid>.log`, as other lanes already
  do) for lean-kind slots too — phi is the lane that skipped
  it, and it is the lane now unable to prove its own state.
