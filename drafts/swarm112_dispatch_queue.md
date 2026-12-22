# swarm112 dispatch queue — owed GHA dispatches consolidated

Date: 2026-12-21. Light lane only: NO dispatch executed, NO git/Lean/GHA
run in this task. Sources: `drafts/swarm112_t18_enlarged_preflight.md`,
`drafts/swarm112_bridge_banking.md`, `drafts/swarm112_phi_banking.md`,
`drafts/swarm112_phi_next.md`, `drafts/swarm112_assembly_next.md`.

## Global preconditions (every item, main-held)

- **Commit state UNKNOWN for all three items.** This lane ran no git;
  whether the named bytes are committed/pushed on
  `Goormaghtigh.goormaghtigh_conjecture.R1.H2` is unverified. GHA checks
  out the ref, not the working tree — uncommitted bytes are invisible
  and a dispatch then checks stale bytes (vacuous/wrong-sha green).
  Before any dispatch: verify `sha256sum` of the target matches the sha
  pinned below, commit/push within Jason's standing H2 approval scope,
  record the pushed head sha (slot.log prints head/target/EXIT/elapsed/
  RSS, not target sha256).
- `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2` mandatory on every
  command (wrong-ref runs are vacuous). Never copy a snippet lacking it.
- Acceptance is the artefact bundle, never run colour: download
  `heavy-slot-log`, bank `slot.log` fresh-dated in drafts/, quote head
  sha (= pushed head), `EXIT:0`, `elapsed_seconds`, peak RSS. Note
  kind=lean emits no `RESULT` line of its own — record EXIT+RSS+head
  as the acceptance triple; do not claim RESULT+EXIT literally.
- Concurrency group is per kind+target: all items below parallelise
  against each other. Ordering is priority-if-slots-scarce, not a
  serialisation requirement. Caps frozen; `timeout_minutes` is headroom
  only, never a cap extension. No cap raise without Jason.

## Queue, ordered by value/cost

| # | Item | Slots | Value | Cost/risk |
|---|------|-------|-------|-----------|
| 1 | t18 enlarged cond2 bridge | 1 | Hard-slice gap-1 finite layer (span 11/11, pi2=im=2048); dispatch_ready=1 | 1.16 MB kernel `decide`, OOM/timeout risk; verifier still owed |
| 2 | Bridge 8-field (steps 6+7) | 1 | Gates step 4 (8→7) + docs 10→8; assembly critical path | oai=true, 3600 s cap; possible unbanked duplicate run |
| 3 | phi t10 split | 12 (or 1) | t10 φ finite layer only; δ_class/GRH unmoved, closes=0 | 12 slots at 600 s each; assembly known-red twice |

### 1. t18 enlarged — `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`

State: sha256
`afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e`,
5,968 lines, 81 theorems/80 defs, +4 t18 quartet
(`shape_t18_enlarged`, `span_gamma_t18_enlarged_eq_univ`,
`cond1_t18_enlarged`, `cond2_t18_im_eq_pi2Gamma_enlarged`),
imports=0, sorry/admit/axiom_decl=0, generator `--check` byte-identical
EXIT:0, basis span 11/11, |pi2|=|im|=2048, crack24 coords bound.
Tag stays `im_eq_pi2Gamma_enlarged`, GRH=1, Stage-1, delta_paid=0,
closes=0 — never bare "t18 cond2=1", not quotable as PASS.

Preconditions: (a) commit state UNKNOWN — verify sha + push (global
above); (b) independent verifier for the t18 artefact still OWED
(mutations 64 are producer-side) — dispatch may precede it, quoting
may not; (c) file has no `#print axioms` — axioms gate needs a harness/
scratch appending it for the 4 new theorems (all 81 if cheap), owed
after EXIT:0; (d) cap NOT pinned in preflight — 1800/60 below is by
enlarged-bridge precedent (`drafts/swarm110_enlarged_axioms_prep.md`),
main to confirm, not a frozen cap inherited from the sheet.
Fallback pre-registered: OOM/timeout ⇒ split per-theorem/per-row
(phi precedent), do not retry same shape, caps frozen.

```bash
cd ~/workspace/goormaghtigh-lean
sha256sum drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean
# expect afa12638…d7e, STOP otherwise; commit/push, record head
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean \
  -f target=drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean \
  -f inner_timeout_seconds=1800 \
  -f timeout_minutes=60 \
  -f oai=false
```

On EXIT:0 + axioms + verifier: status update retiring halving fork for
cond2, superseding swarm108 gap-1 headline. Until then no headline move.

### 2. Bridge 8-field — `h2_spectral_bridge_full.lean`

State: sha256 `0b7fda05…98e25a` (full
`0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a`),
`BridgeInputs` :3103, 8 fields (`hg`, `closed_small_assembly`,
`pronic_large_t`, `closed_mod4`, `closed_small_t`, `curve_A`, `curve_B`,
`curve_B_small`); steps 6+7 APPLIED, Lean EXIT unknown both;
banked bridge logs 0/70. t20/t22 oleans present locally, committed-status
per draft sheet only — if uncommitted, slot fails at import = venue
gap, not proof failure. Kill olean absent everywhere: step 4 (8→7,
out-sha `4e3ea054…17b1c4c`) additionally needs kill-olean venue and
must NOT stack before this green.

Preconditions: (a) FIRST `gh run list` check for an existing
bridge-target run to bank instead of duplicating (step-7 gate required
step-6 green folded; none in drafts — waived/stacked or unbanked
artefact, UNKNOWN); (b) commit state UNKNOWN — verify sha + push.

```bash
cd ~/workspace/goormaghtigh-lean
sha256sum h2_spectral_bridge_full.lean   # expect 0b7fda05…98e25a, STOP otherwise
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f oai=true \
  -f target=h2_spectral_bridge_full.lean \
  -f inner_timeout_seconds=3600 -f timeout_minutes=180
```

Acceptance: bank `slot.log`+`oai.log` as
`drafts/banked_20261221_bridge_<runid>.log` (+oai sibling), 7×
`OAI <m> EXIT:0`, sha256 OK ×7, target EXIT:0, elapsed/RSS/head,
fields=8 covering steps 6+7; axioms scratch for
`prime_factor_of_rawSol`/`exists_prime_two_mod_three`/`not_mod12_four`
⊆ {propext, Classical.choice, Quot.sound}; docs 10→8 same turn (main).

### 3. phi t10 split — 12 files, `drafts/phi_t10_split/`

State: 12 import-free files (common, row0–row9, assembly), manifest
12/12 OK, assembly fix2 sha256
`ad4cde0448ac979d9c43c65a72cad9732ef35d404214e199edb45579c22d3ec1`
(608 lines, never run; prior shas known-RED: GHA 50896158696 EXIT:1
maxRecDepth pre-fix1, 50897891524 syntax fix1). **Banked green in repo:
0/12** — common+rows UNKNOWN at current post-prefix shas (emit table
only, no slot.logs). Dispatch set is 12, not 1, unless main folds
external green artefacts (run id/EXIT/RSS/head/file sha per target)
into drafts/ first. Ceiling: finite layer only, closes=0.

Preconditions: (a) commit state UNKNOWN — fix2 assembly + regenerated
MANIFEST committed/pushed, sha verified; (b) external-artefact check
above decides 12 vs 1 (assembly only). Cheap-first internal order:
common, row2, row3, row6, row9, row0, row1, row7, row8, row5, row4,
assembly (row4 = memory-risk deg-17). One command per target,
`target=` substituted; assembly shown verbatim:

```bash
cd ~/workspace/goormaghtigh-lean
sha256sum -c drafts/phi_t10_split/MANIFEST.sha256   # expect 12/12 OK, STOP otherwise
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean \
  -f target=drafts/phi_t10_split/assembly.lean \
  -f inner_timeout_seconds=600 \
  -f timeout_minutes=30 \
  -f oai=false
# repeat with target=drafts/phi_t10_split/{common,row2,row3,row6,row9,row0,row1,row7,row8,row5,row4}.lean
# (one dispatch each; brace form is NOT a valid single target)
```

On 12/12 EXIT:0: axioms scratch owed (`#print axioms` incl. `row_ok_4`);
claim wording until then "φ t10 split fix2 emitted, manifest 12/12 OK,
0/12 banked green in repo, Lean slots owed" — never "phi split checked".

## Not in this queue

Step 4 bridge (8→7, kill-olean venue owed), t17 enlarged (x4=1 generator
+ iso discharge owed), C19 enlarged (index 2, infeasible), saturation/
Coleman fusion, delta_class formalisation — none dispatch-ready as a
single heavy slot today; do not pad the queue with them.

RESULT swarm112_dispatch_queue items=3 order=t18_enlarged,bridge_8field,phi_12 slots=1,1,12or1 commit_state=unknown_all duplicate_check_owed=bridge external_artefact_check_owed=phi verifier_owed=t18 cap_unpinned=t18 dispatched=0 lean_run=0 gha_run=0 git_run=0 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: three source sheets each state their own dispatch, but
  commit/push state is nowhere recorded, so every item carries the same
  UNKNOWN flag and main must re-verify three shas before any dispatch.
- Rule that would help: a sheet claiming dispatch_ready must pin its
  cap (t18 preflight didn't) and record committed head sha or
  explicitly `committed=0`; queue consolidation then copies, not flags.
- Measure: next dispatch-ready sheet carries cap + head sha; next queue
  has zero UNKNOWN commit flags.
