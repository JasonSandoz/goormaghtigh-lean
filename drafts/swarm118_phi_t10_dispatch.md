# swarm118 lane6 phi-t10 — split verified, exact GHA dispatch order (main-held)

Light lane: ls/sha/read only. No dispatch, no Lean, no GHA, no git by author.
Phi t10 remains Lean-unchecked; un-split/monolith shape OOM (EXIT:-9) —
never re-dispatch it. 12-file split spec: `drafts/swarm108_phi_t10_lean_split_spec.md`;
latest verify: `drafts/swarm116_phi_t10_verify.md` (0/12 banked in repo);
dispatch order below = swarm117 repin order.

## Verified this lane (2026-12-21 ~20:04 PST)

`sha256sum -c drafts/phi_t10_split/MANIFEST.sha256` from repo root:
**12/12 OK, EXIT:0**. Files exist:

| File | Bytes | Lines | sha256 |
|---|---:|---:|---|
| common.lean | 21405 | 603 | `cd791036c44d88f4c9a7b8210d7c0e0b2fe63b498e1acbfa024992bd37590ce7` |
| row0.lean | 20777 | 584 | `3b1b9f0405506c832bd2ee5bdbafd632f908213a1b76034a33f91c8ec8512b63` |
| row1.lean | 20777 | 584 | `a9dcdff08ca61b51c1dd60134f027d15adf4be8edf756dd57b121d280332e33a` |
| row2.lean | 20774 | 584 | `30f007c0c0d9b2e2c2d438c56e76a45f957db16f933cd425cb971bedeb9c4b67` |
| row3.lean | 20774 | 584 | `d775882c46831ec42f011ceebd5b8b63cc2fcbc1f48eb8e11ad759005978bcb2` |
| row4.lean | 20822 | 584 | `6b701ab67c85795a39264a876c3b857b847e0c9d0852bdd242e319041a5e8a5d` |
| row5.lean | 20781 | 584 | `3d4ab317b8ddfe35fe5d36cd3bc42a16ab3c744cfc1275b8ced12b0282c49509` |
| row6.lean | 20775 | 584 | `403bb35359e1d571dd24fddd36f8d88832920e842cb12de1e22c2cf5ba4fdaae` |
| row7.lean | 20777 | 584 | `846ee15feddf4ce0d47d01079e9cc1d65caabb419df56f03a1d56f7db3509663` |
| row8.lean | 20778 | 584 | `a07773114fac5c3cac1d24aaeddd4c96dc10a35c913edbf7fe83dbc9a576d4d4` |
| row9.lean | 20775 | 584 | `79f1ba850fe0cb74df208f426583bef6da6d05f6481e1ee297eaab193ce74766` |
| assembly.lean | 21975 | 608 | `ad4cde0448ac979d9c43c65a72cad9732ef35d404214e199edb45579c22d3ec1` |
| MANIFEST.sha256 | 1170 | 12 | `eae67f516f17d4e24188b3e7cf3b43ee9771872def418339ad356fb014d42a6b` |

Banked green in repo: **0/12** (swarm116; no `banked_*phi*` slot.log).
Assembly fix2 sha `ad4cde04…` unrun; prior assembly shas RED
(50896158696, 50897891524). Row4 = deg-17 memory-risk, dispatched
near-last but runs concurrently (concurrency per kind+target).

## Preconditions (main, before dispatch)

1. Split dir + MANIFEST committed/pushed on the ref below (GHA checks
   out the ref; uncommitted bytes invisible). Record pushed head sha.
2. Dedupe: `gh run list --workflow heavy-slot.yml --limit 30` — skip
   any target already in-flight/green at current sha+head; dispatch
   only the missing subset, preserving order below.
3. Caps frozen: inner 600 s/file; raise = Jason decision. On
   row4 OOM/timeout: bank other 11, no same-shape retry, no cap raise.

## Exact dispatch order (12 commands, cheap-first, assembly last)

```bash
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/phi_t10_split/common.lean -f inner_timeout_seconds=600 -f timeout_minutes=30 -f oai=false
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/phi_t10_split/row2.lean -f inner_timeout_seconds=600 -f timeout_minutes=30 -f oai=false
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/phi_t10_split/row3.lean -f inner_timeout_seconds=600 -f timeout_minutes=30 -f oai=false
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/phi_t10_split/row6.lean -f inner_timeout_seconds=600 -f timeout_minutes=30 -f oai=false
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/phi_t10_split/row9.lean -f inner_timeout_seconds=600 -f timeout_minutes=30 -f oai=false
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/phi_t10_split/row0.lean -f inner_timeout_seconds=600 -f timeout_minutes=30 -f oai=false
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/phi_t10_split/row1.lean -f inner_timeout_seconds=600 -f timeout_minutes=30 -f oai=false
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/phi_t10_split/row7.lean -f inner_timeout_seconds=600 -f timeout_minutes=30 -f oai=false
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/phi_t10_split/row8.lean -f inner_timeout_seconds=600 -f timeout_minutes=30 -f oai=false
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/phi_t10_split/row5.lean -f inner_timeout_seconds=600 -f timeout_minutes=30 -f oai=false
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/phi_t10_split/row4.lean -f inner_timeout_seconds=600 -f timeout_minutes=30 -f oai=false
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/phi_t10_split/assembly.lean -f inner_timeout_seconds=600 -f timeout_minutes=30 -f oai=false
```

`--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2` mandatory on every
command (wrong-ref runs vacuous). `oai=false` (import-free files);
`timeout_minutes=30` is job headroom, not a cap raise.

## Acceptance / banking (RESULT+EXIT required)

Per target, bank `drafts/banked_20261221_phi_t10_<target>_<runid>.log`
same turn as completion, failures included, containing:
run id, pushed head sha, file sha (= manifest sha above),
`slot.log` verbatim tail with **`EXIT:0`**, elapsed_seconds, peak RSS
(`/usr/bin/time -v` Maximum resident set size), and a main-written
**`RESULT phi_t10_<target> PASS|FAIL run=<id> head=<sha> file_sha=<sha> rss_kb=<n> EXIT:<ec>`**
line. Note honestly: kind=lean workflow emits `EXIT:` in slot.log but
no `RESULT` line (checked `.github/workflows/heavy-slot.yml` this lane:
only `EXIT:$ec` tee'd) — so RESULT+EXIT acceptance = EXIT:0 in slot.log
**and** the RESULT line in the banked log; a green run lacking either,
or lacking RSS/head/file-sha, is unbanked, not quotable. Wrong-ref run
= void regardless of EXIT.

On 12/12 banked: claim only "φ t10 finite layer checked piecewise
(12/12)"; then axioms scratch, mutations M1–M6, integrated confirmation
(swarm108 §5), docs fold. Ceiling: δ_class/GRH unmoved, closes=0.

RESULT swarm118_phi_t10_dispatch manifest_check=12of12_OK_EXIT0 files=12 banked=0/12 dispatch_order=common,row2,row3,row6,row9,row0,row1,row7,row8,row5,row4,assembly kind=lean inner_timeout_seconds=600 timeout_minutes=30 oai=false ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2 dispatched=0 lean_run=0 git_run=0 gha_run=0 closes=0 EXIT:0

## Friction footer

- Trouble: this is at least the 4th phi dispatch/verify card
  (108 spec → 112 banking → 116 verify → 117 repin → 118) with
  0/12 banked; cards are not progress. Rule: main dispatches the
  12 (or missing subset) this cycle or records why not in STATUS;
  no swarm119 phi verify lane.
- Trouble: brief said "requiring RESULT+EXIT" but kind=lean emits
  no RESULT — acceptance wording above splits slot.log EXIT from
  banked-log RESULT so main doesn't hunt for a nonexistent line or
  bank a bare green. Rule: RESULT+EXIT always names which artefact
  carries each.
- Guessed: nothing re run/commit state (no git/GHA this lane;
  commit state = precondition for main to confirm, swarm116 said
  fix2 committed bb66dca, not re-verified here).
