# swarm117 lane6 Q3 — phi t10 12-split re-pin at acb792a

Re-pin only. No dispatch, no Lean, no git writes (HEAD `acb792a` as
briefed; pushed-ness of that head is main-held, see preconditions).
Read-only `gh` dedupe below. This file is the only write.

## Verdict: manifest intact 12/12, banked 0/12, dispatch set = 12

- `sha256sum -c drafts/phi_t10_split/MANIFEST.sha256` from repo root:
  **12/12 OK, EXIT:0** (2026-12-22T00:41Z). Manifest paths carry the
  `drafts/phi_t10_split/` prefix, so cwd must be repo root.
  MANIFEST itself sha256
  `eae67f516f17d4e24188b3e7cf3b43ee9771872def418339ad356fb014d42a6b`
  (matches swarm116_queue_preconditions Q3 prefix `eae67f516f17d4e2…`).
- All 12 targets import-free (`grep -c '^import'` = 0 each),
  `native_decide` count 0 each. Lines: common 603, row0–row9 584
  each, assembly 608. Shas unchanged from swarm116_phi_t10_verify /
  swarm116_queue_preconditions Q3 — re-pin is a head move
  (850d710 → acb792a), not a content change.
- **Banked: 0/12 on repo evidence.** Sha-prefix grep (8 hex) for all
  12 targets across drafts/*.md|log|txt|json hits only emit/audit/
  ledger files (swarm110_phi_prefix_fix, swarm111_phi_assembly_fix2,
  swarm112_phi_banking/next, swarm113_dispatch_next,
  swarm116_phi_t10_verify/queue_preconditions/ledger_* and kin);
  no `banked_*phi*` / phi slot.log artefact, no recorded
  EXIT:0+RSS+head+file-sha line for any target at its current
  manifest sha. Pre-prefix / pre-fix2 passes do not bank.
  Claim wording until slots land: "phi t10 split fix2 emitted,
  manifest 12/12 OK, 0/12 banked green in repo, Lean slots owed" —
  never "phi split checked". Never re-dispatch the un-split shape
  (EXIT:-9 OOM).

## Manifest shas (verified on disk this lane)

| # cheap-first | Target | sha256 | Banked? |
|---|---|---|---|
| 1 | common.lean | `cd791036c44d88f4c9a7b8210d7c0e0b2fe63b498e1acbfa024992bd37590ce7` | NO |
| 2 | row2.lean | `30f007c0c0d9b2e2c2d438c56e76a45f957db16f933cd425cb971bedeb9c4b67` | NO |
| 3 | row3.lean | `d775882c46831ec42f011ceebd5b8b63cc2fcbc1f48eb8e11ad759005978bcb2` | NO |
| 4 | row6.lean | `403bb35359e1d571dd24fddd36f8d88832920e842cb12de1e22c2cf5ba4fdaae` | NO |
| 5 | row9.lean | `79f1ba850fe0cb74df208f426583bef6da6d05f6481e1ee297eaab193ce74766` | NO |
| 6 | row0.lean | `3b1b9f0405506c832bd2ee5bdbafd632f908213a1b76034a33f91c8ec8512b63` | NO |
| 7 | row1.lean | `a9dcdff08ca61b51c1dd60134f027d15adf4be8edf756dd57b121d280332e33a` | NO |
| 8 | row7.lean | `846ee15feddf4ce0d47d01079e9cc1d65caabb419df56f03a1d56f7db3509663` | NO |
| 9 | row8.lean | `a07773114fac5c3cac1d24aaeddd4c96dc10a35c913edbf7fe83dbc9a576d4d4` | NO |
| 10 | row5.lean | `3d4ab317b8ddfe35fe5d36cd3bc42a16ab3c744cfc1275b8ced12b0282c49509` | NO |
| 11 | row4.lean | `6b701ab67c85795a39264a876c3b857b847e0c9d0852bdd242e319041a5e8a5d` | NO (memory-risk, deg-17) |
| 12 | assembly.lean | `ad4cde0448ac979d9c43c65a72cad9732ef35d404214e199edb45579c22d3ec1` | NO (fix2 unrun) |

Cheap-first order per swarm108 §3 / swarm112_phi_next /
swarm113 §6 / swarm116_phi_t10_verify: common, row2, row3, row6,
row9, row0, row1, row7, row8, row5, row4, assembly.

## Dedupe (read-only gh, 2026-12-22T00:41Z snapshot)

`gh run list --workflow heavy-slot.yml --limit 100`:

- 100 runs, all `completed` (73 success / 26 failure / 1 cancelled);
  **0 active** (no queued/in_progress) — nothing to collide with.
- **0 runs at head `acb792a…`** in the last 100. Latest run
  50900521298, success, head `850d7101…`, created
  2026-12-21T21:13:47Z. So no phi target has been dispatched at the
  re-pinned head in this window; the 12 dispatches below are not
  duplicates of anything at acb792a.
- Caveat: `gh run list`/`gh run view` expose no workflow inputs and
  displayTitle is the generic `heavy-slot`, so targets cannot be
  attributed from run metadata alone — dedupe here is head+activity
  level, not per-target. Per-target dedupe remains: main checks no
  same-target run was dispatched since this snapshot (concurrency
  group `heavy-slot-lean-<target>`, cancel-in-progress=false, so a
  duplicate would queue and re-run, not cancel).
- Prior known-RED assembly shas (50896158696 maxRecDepth pre-fix1,
  50897891524 syntax fix1) are not the fix2 sha above; do not treat
  them as covering assembly.

## Preconditions (main-held)

1. `acb792a` is the pushed head on
   `Goormaghtigh.goormaghtigh_conjecture.R1.H2` carrying the 12
   files at the manifest shas above (GHA checks out the ref;
   unpushed bytes invisible). This lane ran no git, so pushed-ness
   and tracked/clean state at acb792a are NOT re-verified here —
   swarm116_queue_preconditions verified tracked/clean at 850d710
   with identical shas.
2. Fresh dedupe immediately before dispatch (snapshot above goes
   stale); record pushed head sha per dispatch.
3. Caps frozen: inner 600 / timeout_minutes 30 / oai=false each.
   Raising inner 600 = Jason decision. `args`/`env` omitted
   (workflow defaults empty). One dispatch per target; brace form
   is not a valid single target.

## Exact 12 dispatch commands (cheap-first, main runs)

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

- `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2` mandatory
  (wrong-ref runs vacuous). Field names verified against
  `.github/workflows/heavy-slot.yml` inputs (kind/target/args/env/
  inner_timeout_seconds/timeout_minutes/oai).
- Acceptance per target: download `heavy-slot-log`, bank slot.log
  same turn with run id, head sha (= pushed head carrying the
  manifest sha above), `EXIT:0`, `elapsed_seconds`, peak RSS.
  kind=lean emits no `RESULT` line — acceptance triple is
  EXIT+RSS+head, not RESULT+EXIT.
- On 12/12 EXIT:0: piecewise green, then axioms scratch, mutations
  M1–M6, integrated confirmation, docs fold. Ceiling regardless:
  t10 phi finite layer only, delta_class/GRH unmoved, closes=0.

RESULT swarm117_q3_repin head_briefed=acb792a manifest_check=12of12_OK_EXIT0 manifest_sha256=eae67f516f17d4e24188b3e7cf3b43ee9771872def418339ad356fb014d42a6b banked=0/12 dispatch_set=12 cheap_first=common,row2,row3,row6,row9,row0,row1,row7,row8,row5,row4,assembly kind=lean inner_timeout_seconds=600 timeout_minutes=30 oai=false ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2 gh_dedupe_last100_active=0 gh_runs_at_acb792a=0 latest_run=50900521298_head850d710_success dispatched=0 lean_run=0 git_write=0 closes=0 EXIT:0

## Friction footer

- Slowed by: third consecutive phi banking re-audit (swarm112,
  swarm116, now swarm117) re-deriving 0/12 from absence of
  artefacts; each head move re-triggers the same lane. Rule stands:
  main either dispatches the 12 or folds external artefacts — a
  fourth re-pin buys nothing.
- Guessed: nothing about run targets (gh metadata does not expose
  inputs — stated, not inferred) or pushed state at acb792a
  (no-git lane; explicitly main-held).
- Rule that would help: encode target in the workflow run-name
  (e.g. `run-name: heavy-slot ${{ inputs.kind }} ${{ inputs.target }}`)
  so `gh run list` dedupe is per-target instead of head-level, and
  bank every slot same-turn as
  `banked_<date>_<target>_<runid>.log` (EXIT+RSS+head+file sha),
  failures included.
