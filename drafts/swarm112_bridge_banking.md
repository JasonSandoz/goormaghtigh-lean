# swarm112 — Bridge banking evidence: step 6/7 (8-field) EXIT + olean venue

Date: 2026-12-21. Scope ONLY this file. No git/Lean/GHA run by
author; grep/sha256/ls of on-disk artefacts only. Per
`drafts/swarm112_assembly_next.md`. H2 OPEN (~84% unconditional /
~58% LTS judgement; wiring moves neither). Nothing
solved/uploadable. Applied ≠ discharged.

## Verdict

**No artefact evidence in the repo for any EXIT (green or red)
of the 8-field bridge** at sha256
`0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a`,
nor for the 9-field step-6 state `a529416d…`. One combined
bridge dispatch at the 8-field sha is owed (exact command
below, NOT dispatched here), unless main first finds and banks
an existing unbanked GHA bridge run. Step 4 stays gated on
that green **and** on a kill-olean venue that does not yet
exist in either venue.

## Evidence vs unknown

| # | Claim | Evidence (on disk, this slot) | Status |
|---|---|---|---|
| 1 | Bridge on disk = 8-field post-step-7 state | `sha256sum h2_spectral_bridge_full.lean` = `0b7fda05…98e25a`, exactly the out-sha predicted in `drafts/swarm110_assembly_step7_prep.md:32`; `structure BridgeInputs` :3103, 8 fields (`hg`, `closed_small_assembly`, `pronic_large_t`, `closed_mod4`, `closed_small_t`, `curve_A`, `curve_B`, `curve_B_small`); step-6 marker `theorem prime_factor_of_rawSol` :3071, step-7 markers `theorem exists_prime_two_mod_three` :3075, `theorem not_mod12_four (s : RawSol)` :3206, use sites :3210/:3381; `H.prime_factor`/`H.exists_prime_two_mod_three` count 0 | EVIDENCED (application) |
| 2 | Step 6 applied, unchecked | `drafts/swarm110_assembly_step6_applied.md`: `RESULT assembly_step6_apply fields=10->9 apply=1 in_sha256=72dc569a… out_sha256=a529416d… lean_checked=0`, `EXIT:0` (applier exit, not Lean) | EVIDENCED applied; Lean EXIT unknown |
| 3 | Step 7 applied | No applied sheet exists. Inference only: on-disk sha = prep sheet's predicted out-sha (row 1), and prep sheet itself is `apply=0 … lean_checked=0` | INFERRED applied; applier RESULT/EXIT not recorded anywhere |
| 4 | Slot.log / banked artefact for bridge target | Repo-wide grep for `0b7fda05` hits only `swarm110_assembly_step7_prep.md` + `swarm112_assembly_next.md` (predictions/audit, no log); grep for `a529416d` hits only step-6 applied sheet + step-7 prep + wire audit. All 70 `drafts/banked_20261221_*.log` headers checked: **none** has `target:` naming the bridge/spectral file. Only `slot.log` files in repo are `drafts/banked_t14_shard{0..31}/slot.log` (t14 shards). No `slot-out/` dir. STATUS/plan/README/OBLIGATIONS: no mention of step 6/7, 8 fields, or either sha | ABSENT in repo |
| 5 | A bridge GHA run exists but is unbanked | Cannot check this slot (no GHA). Step 7's prep gate required step-6 GHA-green folded before applying step 7; step 7 is applied (row 3) with no fold in drafts — either the gate was waived/stacked, or a green exists only as a GHA artifact | UNKNOWN — main must check `gh run list` for a `h2_spectral_bridge_full.lean` target before dispatching a duplicate |
| 6 | t20/t22 oleans available to GHA bridge check | On disk: `h2_t20_t21_finite.olean` (11,403,896 B, sha256 `1a689fd47101cd86b193aa83e8b94bd8a4bfb843dc37c6b12b7927ba0576c3e3`), `h2_t22_y4096_ext.olean` (312,288 B, sha256 `caec2c0b007b1d76d0de6d3f875545bf33b3edf7215e9ad5eca8100ebbd02d87`) — prefixes match prior pins (`w1_preflight_audit.md`, `swarm77_w1_checka_audit.md`). Bridge imports both (:16–17). `.github/workflows/heavy-slot.yml` lean step sets `LEAN_PATH=$GITHUB_WORKSPACE:…` and runs plain `lean -j1 -s65536 <target>` (no `-o`, no repo-dep build). `drafts/build_pronic_topo_gha.md` states these two are the **only committed oleans**, i.e. present in a fresh GHA checkout | EVIDENCED locally; committed-status rests on that draft sheet (no git this slot) — main confirms at dispatch; if uncommitted, bridge slot fails at import = venue gap, not proof failure |
| 7 | Kill olean for step 4 (`closed_mod4` 8→7) | `find` for `*.olean` repo-wide returns exactly the two oleans in row 6; `h2_y_mod4_eq2_kill.olean` absent locally, and workflow never builds repo deps (row 6), fresh runner per dispatch. Kill source itself is checked: banked `drafts/banked_20261221_assemblykill_50852376977.log`, `target: h2_y_mod4_eq2_kill.lean`, head `6034bfd868c7e051e2fa033b318bcb51946450fe`, `elapsed_seconds: 29`, `EXIT:0`, max RSS 4,151,500 KB — but that slot produced no surviving olean (no `-o`, artifact is logs only) | Kill CHECKED; kill olean exists NOWHERE. Step 4 as-is fails at `import h2_y_mod4_eq2_kill` in both venues (local also priced out: 4.15 GB RSS vs ~1.85 GiB effective host) |

Attribution consequence of rows 3–5: separate step-6 / step-7
greens are no longer obtainable from the current tree (step 7
already stacked on step 6). Unless row 5 turns up a bankable
step-6 run at `a529416d…`, the owed dispatch below is a single
combined check and its fold must explicitly record **both**
deletions (10→9 `prime_factor`, 9→8
`exists_prime_two_mod_three`) against that one EXIT:0 — do not
silently claim per-step attribution.

## Exact next dispatch (owed; main only, NOT dispatched here)

Preconditions, in order: (a) `gh run list` check for an
existing bridge-target run to bank instead (row 5); (b) bridge
at `0b7fda05…98e25a` committed/pushed on the R1.H2 ref
(dispatch checks the ref, not the working tree — verify
`sha256sum` before push and record the head sha, since
slot.log prints head/target/EXIT/elapsed/RSS but not the
target file's sha256).

```bash
cd ~/workspace/goormaghtigh-lean
sha256sum h2_spectral_bridge_full.lean   # expect 0b7fda05…98e25a, STOP otherwise
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f oai=true \
  -f target=h2_spectral_bridge_full.lean \
  -f inner_timeout_seconds=3600 -f timeout_minutes=180
```

Acceptance (conjunctive): bank `slot.log` + `oai.log`
fresh-dated under `drafts/banked_20261221_bridge_<runid>.log`
(+ oai sibling), 7× `OAI <m> EXIT:0`, sha256 `OK` ×7, target
`EXIT:0`, elapsed + peak RSS + head sha in log, fields=8
recorded against that log covering steps 6+7 both (above);
axioms scratch (byte copy + `#print axioms`, scratch only)
for `prime_factor_of_rawSol` / `exists_prime_two_mod_three` /
`not_mod12_four` ⊆ {propext, Classical.choice, Quot.sound},
sorryAx = FAIL; docs (STATUS/plan/README/OBLIGATIONS) 10→8
same turn as EXIT:0, by main. Import failure on t20/t22 =
row-6 committed-status was wrong: venue gap, edits stay
applied-unchecked, fix is committing those two oleans or a
repo-deps build step — not a proof failure, not "discharged".

Only after that green: step 4, which additionally needs the
kill-olean venue (row 7) — workflow repo-deps step building
`h2_y_mod4_eq2_kill.lean` with `-o` into workspace root in the
same job before the bridge target (kill fits a GHA slot:
29 s / 4.15 GB banked), or equivalent wrapper kind; then
apply step 4 to out-sha `4e3ea054…17b1c4c` per
`swarm112_assembly_next.md` and dispatch the same command
shape. Do not stack step 4 before the 8-field green.

```
RESULT swarm112_bridge_banking bridge_sha=0b7fda05 fields=8 step6_exit=unknown step7_exit=unknown banked_bridge_logs=0/70 t20_t22_olean=present_locally_committed_per_draft kill_olean=absent_everywhere dispatch_owed=1 dispatched=0
EXIT:0
```

## Friction footer

- Trouble: step 7 was applied with no applied sheet and (as
  far as drafts show) ahead of its own step-6-green gate, so
  per-step attribution is already lost and this slot had to
  reconstruct state from sha-matching + negative grep over 70
  banked logs. The banking system works (kill log is exemplary)
  but the bridge lane never entered it.
- Rule: applying an assembly step and banking its check are
  one obligation — applied sheet (in/out sha, RESULT) in the
  apply turn, slot.log fold before the next step is applied,
  not merely briefed; a prep sheet's predicted out-sha matching
  disk is evidence of application, never of discharge.
- Measure: next assembly artefact is the banked bridge
  slot.log at `0b7fda05…` (or a banked pre-existing run from
  row 5); another prep/audit sheet without it = lane
  unstaffed, spend the slot on curve/δ/Coleman debts.
