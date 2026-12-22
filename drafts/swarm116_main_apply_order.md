# swarm116 — single main apply/dispatch order (audit)

2026-12-21 ~15:36 PST. Light read-only audit; this note is the only
write. No edits to targets, no git writes, no Lean, no GHA/dispatch.
Merges `drafts/swarm116_unapplied_fixes.md` (U1–U4),
`drafts/swarm116_queue_preconditions.md` + `swarm116_dispatch_queue.md`
(Q1–Q6) into ONE order for main. H2 OPEN, closes=0, delta_paid=0;
nothing below is applied, dispatched, or banked by this lane.

Verified this lane: HEAD = local tracking
`origin/Goormaghtigh.goormaghtigh_conjecture.R1.H2` =
`850d7101c2459149b9d47b394e498366632b617b`, 0 ahead / 0 behind
(local evidence only — no fetch/`gh` in-lane, so remote head and
run-list dedupe are still main-held, step 0). All source shas still
match: C1 `fbc9321a…` (0 imports), Coleman `bea56a38…` (`rcases` at
:313, 0 imports), t8 gen `5acbd8f1…` (11 `None` at :150–164), phi
assembly `ad4cde04…` (`set_option` :576, MANIFEST 12/12 OK), Q1
source `afa12638…` untracked + scratch ABSENT, Q2 bridge
`0b7fda05…` clean, Q4 wrapper ABSENT + `bddf_t14_shards.py`
`9aac97cb…` modified-unpushed + shard0 log untracked, workflow has
no `repo_deps`. Tree broadly dirty — every commit path-scoped,
never `git add -A`, never commit `__pycache__`/crack/banked-shard
noise.

## Dedupe map (the merge — count each once)

| Merged item | Appears as | Counted as |
|---|---|---|
| phi t10 fix2, 12 targets | U4 = Q3 | ONE dispatch set of 12; fix already committed `bb66dca` — do not re-apply, do not dispatch 1+12 |
| Coleman rcases fix + interface check | U2 = Q5 | ONE fix (apply step 5), ONE interface dispatch, HELD until t8 labels flip + `emit_fused()` (step 8) |
| t8 labels adoption | U3 = Q5 gate | The gate for Coleman dispatch; not itself a GHA dispatch (light re-check only) |
| t18 81 axioms | Q1, subsumes Q6 enlarged-77 | Q1 only; Q6 RETIRED — do not dispatch `cond2_enlarged_axioms_scratch.lean`, keep as provenance |
| Assembly 8-field | Q2 (step-4 is same kind+target) | Q2 now; step 4 (8→7) gated on Q2 green fold + kill-olean venue, never stacked silently |
| BDDF t14 verifier shard0 | Q4 (producer shards spent) | Exactly ONE verifier dispatch; never re-dispatch producers; shards 1..31 gated on branch A |
| C1 import | U1 only | Distinct target from Coleman interface; no overlap |

## The order (main executes top to bottom; ∥ = parallel GHA, distinct kind+target)

0. **Preflight (main-held, before anything):** fetch, confirm remote
   head (expect `850d7101…`; STOP/re-pin shas if moved), `gh run list`
   dedupe for every target below — bridge, phi common/row0–row9/
   assembly, C1, t18 scratch, BDDF wrapper, Coleman interface —
   a running/queued same kind+target = wait, never re-dispatch.
   Caps frozen as listed; any raise / same-shape OOM retry = Jason.
   Always `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`;
   acceptance needs slot.log EXIT+RSS+head+target (kind=lean emits
   no RESULT); bank every slot.log verbatim same turn, failures too.
1. **Dispatch now at `850d7101…`, no commit needed (∥):**
   - Q2: lean → `h2_spectral_bridge_full.lean`, 3600/180, oai=true.
     No `repo_deps` piggyback (venue workflow commit still owed;
     do not block Q2 on it). Accept: target EXIT:0 + 7× OAI EXIT:0
     + RSS + head; record fields=8 against that log.
   - Q3/U4: lean → phi split 12 targets, 600/30 each, oai=false,
     cheap-first: common, row2, row3, row6, row9, row0, row1, row7,
     row8, row5, row4, assembly last. Assembly-only ONLY if main
     first folds external common+row0–row9 green artefacts
     (run id/EXIT/RSS/head/sha=manifest); else 12/12 is the set.
     Never the un-split shape (OOM EXIT:-9 precedent). Ceiling:
     t10 φ finite layer; 12/12 then owes axioms scratch + M1–M6.
   Dispatching these before step 2–5 commits keeps their head
   binding at the known `850d7101…`; later commits move head but
   not their shas.
2. **Apply+commit U1 C1** (commit A): insert
   `import Mathlib.Tactic.Ring` as new line 36 of
   `drafts/theory_c1_coleman.lean` (+1 line only). Paths:
   `drafts/theory_c1_coleman.lean` only.
3. **Build+commit Q1** (commit B): copy
   `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`
   (`afa12638…d7e`, STOP on mismatch) to
   `drafts/cond2_enlarged_t18_axioms_scratch.lean`, append the
   81-print block from `drafts/swarm112_axioms_harness.md` verbatim;
   preflight print count=81, diff=added lines only, name-set equal
   both ways. Paths (provenance-strong, chosen): scratch + source +
   harness — all three, since source/harness are untracked.
4. **Create+commit Q4** (commit C): create
   `drafts/bddf_t14_verify_shard0.py` verbatim from wrapper spec
   (16 lines, 544 B, sha256 `a1c6ecf8…962e`, hash-check first).
   Paths exactly: wrapper, `drafts/bddf_t14_shards.py` (patched
   `9aac97cb…4701` — dispatching at old HEAD would run unpatched
   `398aa9e8…`), `drafts/banked_t14_shard0/slot.log` (paired=14165,
   EXIT:0). NOT the other 31 `banked_t14_shard*/` dirs.
5. **Apply+commit U2 Coleman rcases, dispatch HELD** (commit D):
   pick option (a) (record choice): replace
   `drafts/ColemanTrueAnnihilator.lean:313–316` bullet proof with
   core `cases Nat.le_or_lt … with | inl h => exact c2.checked m hm h
   | inr h => exact c2.tail_beats m h` (preserves zero-import;
   (b) `import Mathlib.Tactic.RCases` only if main rejects (a);
   never wholesale Mathlib). Recompute sha, grep-update every
   `bea56a38…` quote. Paths: `drafts/ColemanTrueAnnihilator.lean`
   + each quote-bearing file main touches (name them in the commit).
   Applying now is safe; dispatching now is not — Q5 gate (step 8)
   governs dispatch, and any later byte change re-owes the check.
6. **Push commits A–D once, record new head H1, re-run step-0
   dedupe, dispatch (∥):**
   - U1: lean → `drafts/theory_c1_coleman.lean`, inner900 per spec
     (job minutes unpinned in source — main pins + records; do not
     quote a cap the sheet didn't set). Accept EXIT:0 + head=H1 +
     ~1.7 GB RSS; bank incl. old EXIT:1 run 50854345325. Statement-
     only ceiling.
   - Q1: lean → t18 scratch, 1800/60, oai=false. Accept EXIT:0 +
     exactly 81 axiom reports, name-set equal, axioms ⊆
     {propext, Classical.choice, Quot.sound}; `sorryAx`/
     `Lean.ofReduceBool` = hard FAIL. Predicted 63 none/18 propext.
     Ceiling: `im_eq_pi2Gamma_enlarged`, GRH=1, Stage-1,
     q_computed=0 — never bare "t18 cond2=1". Parser mutations
     (10) REJECTED before quoting.
   - Q4: python → BDDF wrapper, 900/30, oai=false, args/env empty,
     exactly one. Read branch D-common/C/A/B precedence from
     slot.log; only A (pass=1 verified=14165 rejected=0) prices
     shards 1..31; B/C/D = STOP per spec, no cap raise. Bank to
     `drafts/banked_t14_verify_shard0/slot.log`. No branch moves
     delta_paid/poitou_owed/grh.
7. **Adopt U3 t8 labels** (commit E; longest pole — main math review
   of 11 texts is the gate, flip is presence-only): paste
   `drafts/swarm110_coleman_labels_draft.md:41–214` over
   `drafts/gen_t8_promotion.py:150–164` WITH the L1 pre-edit
   (`D0 = [(0,1) - infinity]` must spell Coleman `(y,W)` centre;
   desk `(x,y)` form `[(0,0) − ∞]`, `[(1,0) − ∞]` for `X=2x+1` —
   not verbatim). Add OBLIGATIONS rows (none exist), rKnown row /
   adoption record (header paste deferred to `emit_fused()`),
   selftest/header stale-red updated or dated-stale; light re-check
   quoting `labels_missing=0` + selftest state. Paths:
   `drafts/gen_t8_promotion.py`, `OBLIGATIONS.md`, + rKnown/adoption
   files as created (main names them). Ceiling: `true_ann=0`,
   promotions=0, t8 not closed.
8. **Coleman sequence, only after step 7 flip:** B implement
   `emit_fused()` + emission (FORBIDDEN-scan scope pinned, fused
   field + two package terms named) → C fused Lean slot + separate
   interface slot (own EXIT:0 each, verdicts never folded; verify
   interface sha = post-step-5 sha, not `bea56a38…`; caps: prec=10/
   guard=15 frozen, Lean inner/min main pins + records, 600/30 is
   precedent not frozen) → D axioms scratch + 10 mutations → E
   docs/ceiling same turn. No CAS re-export authorised.
9. **Fold + docs commit** (commit F): banked slot.logs + STATUS/
   plan/README/OBLIGATIONS/agents.md updates + these swarm116
   notes, path-scoped, quoting counts per state
   (specced/applied/committed-unrun/run-unbanked/banked), phi as
   n/12, enlarged as Q1-only. Then gated next steps only:
   assembly step 4 (Q2 green + venue), BDDF shards 1..31 (Q4
   branch A), phi axioms/M1–M6 (12/12). Jason flags: cap raises,
   contested t18 promotion, prec/guard raise — nothing else above
   needs Jason; label adoption and rcases option are main's.

## Path-scoped commit list (summary)

| Commit | Paths (exact) | Then |
|---|---|---|
| — (Q2, Q3/U4) | none — already on `850d7101…` | dispatch step 1 |
| A (U1) | `drafts/theory_c1_coleman.lean` | dispatch step 6 |
| B (Q1) | `drafts/cond2_enlarged_t18_axioms_scratch.lean`, `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`, `drafts/swarm112_axioms_harness.md` | dispatch step 6 |
| C (Q4) | `drafts/bddf_t14_verify_shard0.py`, `drafts/bddf_t14_shards.py`, `drafts/banked_t14_shard0/slot.log` | dispatch step 6, exactly one |
| D (U2) | `drafts/ColemanTrueAnnihilator.lean` + `bea56a38…`-quote files touched | dispatch HELD to step 8 |
| E (U3) | `drafts/gen_t8_promotion.py`, `OBLIGATIONS.md`, rKnown/adoption files as created | light re-check; unlocks step 8 |
| F (fold) | banked logs + md updates + swarm116 notes | gated next steps only |

RESULT swarm116_main_apply_order head=850d7101_local_tracking_equal merged_items=7 dedupe=phi_U4_eq_Q3_once12,coleman_U2_eq_Q5_held,t8_U3_eq_Q5_gate,Q6_retired order=0_preflight_dedupe,1_dispatch_Q2_phi12_at_850d710,2_C1_commitA,3_Q1_commitB,4_Q4_commitC,5_coleman_rcases_commitD_held,6_push_dispatch_C1_Q1_Q4,7_t8_labels_commitE,8_coleman_fused_plus_interface,9_fold_commitF commits=6_path_scoped_Q2Q3_none jason_flags=cap_raises_only_plus_contested_promotion edits=0 git_writes=0 lean_run=0 gha_run=0 closes=0 H2_open EXIT:0

## Friction footer

- Trouble: U-list and Q-list double-count phi (U4=Q3) and Coleman
  (U2=Q5), and their suggested orders conflict (unapplied sheet:
  Coleman before t8; queue: no Coleman dispatch before labels
  flip). Rule: one merged order per swarm; where sheets conflict,
  the gate sheet governs dispatch and the fix sheet governs the
  diff — apply-early/dispatch-held (step 5 vs 8) is the recorded
  resolution, not a silent pick. Measure: next dispatch batch =
  step 1 + step 6 targets only, phi banked n/12, zero Q6, zero
  pre-flip Coleman dispatches.
- Trouble: two caps remain unpinned in sources (C1 job minutes,
  Coleman Lean inner/min) while neighbours look frozen — a main
  copying the table could quote precedent as cap. Rule: order
  notes label every cap frozen|precedent|unpinned-main-pins.
  Measure: dispatched commands match this note or a recorded
  main/Jason deviation.
- Guessed: nothing about outcomes; remote head + run-list state
  unknown in-lane (no fetch/`gh`), rcases core-form and phi fix2
  validity remain source-sheet predictions. Measured: HEAD/tracking
  equality, per-file shas, anchors, absence of scratch/wrapper,
  MANIFEST 12/12, `repo_deps` absence.
