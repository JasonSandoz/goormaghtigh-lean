# swarm82 4/10 — head audit 832c958..29fb214

Date: 2026-12-21. Scope: this file only. Read-only `git log/show/diff
--stat/--name-status` + sheet heads/FOLDs. No Lean/git-write/heavy/dispatch.
HEAD at audit time had already moved past the audited tip (see §4).

## 0. Verdict

`832c958..29fb214` = 3 commits, 64 files, +10831/−4, and **zero proof
progress**: no `.lean`, STATUS/README/plan/agents.md, cert, or log changed.
The only non-drafts change is `.github/workflows/heavy-slot.yml`; the only
other modified file is `drafts/delta_r2_t16_wrapper.py`. Everything else is
62 newly added draft sheets (swarm78/79/80/81 + `next_*` + `build_*` +
t15 wrapper). So swarm80/81 sheets were not superseded by landed proof —
they were *created inside this range* and then layered over by `next_*`
(5aa1971) and `build_*` (29fb214) sheets. Drift is sheet-on-sheet, plus
two in-range workflow/wrapper changes that stale specific swarm80 pins.

## 1. What changed, per commit

### cabb6b7 08:51 "GHA wrappers…; swarm sheets" — 33 files, +6873/−4
- `heavy-slot.yml`: new `env` (KEY=VAL export) and
  `inner_timeout_seconds` inputs; `GP_BIN=$(command -v gp)` exported;
  `timeout $TO` wraps lean/gp/python; artifact now also copies
  `drafts/*.log` + `drafts/*DISCARD*.json`.
- `drafts/delta_r2_t16_wrapper.py`: GP path hardcoded sage-env →
  `$GP_BIN` / sage-env-if-exists / `shutil.which("gp")` fallback (the
  gp-fallback hunk of swarm80_delta_patch, in variant form — see §2).
- Added: all 10 swarm78, all 10 swarm79, all 10 swarm80 sheets
  (incl. `swarm80_t15b_wrapper.py`) and `drafts/t15_b_gha_wrapper.py`
  (356 lines, byte-identical to the swarm80 draft, diff clean).

### 5aa1971 08:54 "Next-step sheets…" — 20 files, +2284/−0
- Added 11 `next_*.md`: assembly_wire_apply, coleman_t10_export,
  delta_t12, gha_queue2, lts_c7_calibration, lts_c7_file, pronic_apply,
  t16_t18_cond2, t3_disc_adjudication, t8_promotion_apply,
  t9_enlarged_gamma.
- Added 9 of 10 swarm81 sheets — but `swarm81_apply_order.md` landed as a
  25-line skeleton and `swarm81_y6_locate.md` as 67 lines (in-progress
  captures, completed in next commit); `swarm81_t3_kill.md` absent here.

### 29fb214 08:55 "Build sheets…" — 13 files, +1756/−82
- Added 10 `build_*.md`: coleman_sage_gha, delta_t15_slotv,
  iso_t16_routea, oai_workflow, pronic_topo_gha, status_fold_0855,
  t18_diag_card, t3_g2_card, t8_labels_diff, t9_gen_search.
- Completed `swarm81_apply_order.md` 25→201 lines and
  `swarm81_y6_locate.md` 67→224 lines; added `swarm81_t3_kill.md` (217).
  Anyone quoting the 5aa1971 versions of those two files is quoting
  skeletons — superseded in place at 29fb214.

## 2. swarm80 sheets: superseded / drifted / live

None applied (all "not applied / do not apply here" by construction; no
target file changed in range except the two below). Status per sheet:

- **drifted — `swarm80_delta_patch.md`**: its gp-fallback hunk landed in
  cabb6b7 in variant form; target sha moved dc03a03a→f03a7946.
  `swarm81_apply_order.md` §6: STOP, do not apply as-is (hunk A
  conflicts/duplicates); main picks accept-variant vs C+B+D-on-top.
- **drifted — `swarm80_phi_gen_patch.md`**: H9 workflow anchor stale —
  sheet assumes 93-line workflow, cabb6b7 grew it to 107 lines
  (08ab809f). Re-anchor before H1–H9; full-shape byte-identity gate
  e98d6cac unchanged (apply_order §7).
- **done/verify-only — `swarm80_t15b_wrapper.py`**: installed verbatim as
  `drafts/t15_b_gha_wrapper.py` (e7f2b92e, byte-identical). Do not
  re-copy; header-comment edit would change sha everywhere quoted.
- **layered, still live**: coleman_gate1, r4b_card_fix (a–e),
  w1_edits (E1–E5), pronic_edits — apply order + sha gates now owned by
  `swarm81_apply_order.md` (R4b→Coleman→W1→t15B verify→delta STOP→phi);
  execution cards layered by `next_pronic_apply.md`,
  `next_t8_promotion_apply.md`, `next_assembly_wire_apply.md`,
  `build_t8_labels_diff.md`. Quote the apply_order FOLD, not swarm80
  writing-minute gate/memory numbers.
- **superseded as fold source — `swarm80_status_fold.md`**: still
  NOT APPLIED; `build_status_fold_0855.md` (29fb214) is the newer fold
  draft integrating it. STATUS itself unchanged in range — neither fold
  has landed.
- **superseded as queue input — `swarm80_gha_new_runs.md`**: run IDs
  50848709075/50848701579/50847253259 now folded by swarm81
  paircheck_fold / t3_kill / void_lean_slot + queue_v2; cite those.
- **live, extended**: `swarm80_yuan_y5y6.md` → split into
  `swarm81_y5_source.md` + `swarm81_y6_locate.md` (final 224-line
  version only).

## 3. swarm81 sheets: superseded / drifted / live

- **queue_v2**: supersedes swarm79_queue, but itself partially layered by
  `next_gha_queue2.md` (5aa1971), which supersedes r1h1_gha_queue
  dispatch discipline post-832c958 parallel concurrency and
  post-cabb6b7 env/inner-timeout. Two queue sheets now coexist — main
  should name one canonical.
- **r4b_next / serial_rule / mem_balloon**: live but gate-B /
  MemAvailable numbers are writing-minute snapshots (~271–401 MiB);
  build_status_fold_0855 re-reads them. Re-read at launch minute, never
  quote. serial_rule's constant-concurrency-group workflow change is
  still unapplied (workflow change in range was env/timeout only).
- **paircheck_fold / t3_kill / void_lean_slot**: live fold drafts, not
  yet in STATUS (unchanged in range). t3_kill only exists from 29fb214.
- **apply_order / y6_locate**: final versions at 29fb214 supersede their
  own 5aa1971 skeletons (see §1). No other swarm81 sheet changed after
  5aa1971 within range.

## 4. Drift beyond the audited tip (flag, not in range)

HEAD at audit time = `2dfc6e5`, two commits past 29fb214, both within a
minute: `119ffe6` "Impl skeletons: t9 search calibrate ok, t3 G2,
sage/oai workflow patches, pronic topo, t18 wrapper" (10 files, incl. a
committed `__pycache__/*.pyc`) and `2dfc6e5` "Impl delta t10 slotv + iso
t16 v4 sheets". These layer `impl_*` sheets over the `build_*` sheets
(t9_gen_search, t3_g2_card, coleman/oai, pronic_topo, t18_diag,
iso_t16_routea) — build sheets should now be read as specs, impl sheets
as current state. Any brief pinned to 29fb214 as "head" is already stale.

FOLD: 832c958..29fb214 = 3 commits/64 files/+10831−4, drafts+workflow only, zero Lean/STATUS/proof change; swarm80/81 created in-range, layered by next_*/build_*; drifted: delta_patch (variant landed, STOP), phi_gen_patch (workflow 93→107 lines, re-anchor H9), t15b wrapper installed verify-only, status_fold superseded by build_status_fold_0855, gha_new_runs folded into swarm81; swarm81 apply_order/y6 5aa1971 skeletons superseded at 29fb214, queue_v2 vs next_gha_queue2 canonical-queue decision owed; HEAD already 2dfc6e5 (impl_* layer) — 29fb214 pins stale.
Friction: head moved twice (29fb214→119ffe6→2dfc6e5) during this audit and two swarm81 sheets were committed as skeletons then completed 1 min later, so "head" briefs and per-commit sheet quotes rot within minutes. Rule: audit/apply briefs pin an explicit sha range (as this one did) and state HEAD-at-writing; never quote a sheet from a commit where it was <full length without checking the next commit. Measure: this sheet caught both skeleton captures + post-tip drift; zero stale quotes issued from it.
