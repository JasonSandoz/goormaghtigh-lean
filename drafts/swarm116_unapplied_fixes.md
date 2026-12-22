# swarm116 — diff-ready fixes specced but unapplied (audit)

2026-12-21 ~15:35 PST. Light read-only audit; this note is the only
write. No edits to targets, no git writes, no Lean, no GHA. Local
HEAD `850d7101c2459149b9d47b394e498366632b617b` (13:13 PST);
tracking ref `origin/Goormaghtigh.goormaghtigh_conjecture.R1.H2`
locally equals HEAD (not re-queried — no fetch/GHA this lane, so
pushed-state is local-tracking evidence only). H2 OPEN; none of
these four closes anything by itself.

## Table

| # | Fix | State verified this audit | Age | Owner | Next action (single step) |
|---|-----|---------------------------|-----|-------|---------------------------|
| 1 | C1 import | UNAPPLIED: `drafts/theory_c1_coleman.lean` 0 imports, sha256 `fbc9321a…cb5b4`, worktree=HEAD, last commit `a8ca981` 09:08 PST | Spec `drafts/swarm95_c1_fix_spec.md` 09:59 PST → **~5.6 h**; re-specced `drafts/swarm116_c1_import_fix_spec.md` 15:34 PST | main (apply+commit+push+dispatch; no lane named in swarm95, swarm116 says "for main") | Insert `import Mathlib.Tactic.Ring` as new line 36 (after `-/` line 35), +1 line only, commit/push on R1.H2 ref, redispatch heavy-slot lean inner900; accept only slot.log EXIT:0 at C2-like ~1.7 GB RSS + head binding, bank log incl. old EXIT:1 run 50854345325 |
| 2 | Coleman rcases | UNAPPLIED + UNCHECKED: `drafts/ColemanTrueAnnihilator.lean:313` still `rcases Nat.le_or_lt m (tailHorizon p V) with h \| h`, 0 imports in file, sha256 `bea56a38…5cf`, worktree=HEAD, landed `afe6554` 10:32 PST | Defect in tree since 10:32 PST (**~5.0 h**); first spec `drafts/swarm116_coleman_interface_check_prep.md` 15:33 PST (minutes old — predicted EXIT:1, not yet on record) | main (must pick option a/b/c and record before dispatch) | Pick (a) recommended: replace :313–316 bullet proof with core `cases Nat.le_or_lt … with \| inl h => exact c2.checked m hm h \| inr h => exact c2.tail_beats m h` (preserves zero-import), recompute sha + update every `bea56a38…` quote, commit/push, dispatch lean inner600/job30 oai=false; or (b) `import Mathlib.Tactic.RCases`; never wholesale Mathlib, never dispatch as-is except to bank a known EXIT:1 |
| 3 | t8 labels, incl. L1 coordinate fix | UNAPPLIED: `drafts/gen_t8_promotion.py:150–164` still 11 `None`s (6 MAIN_LABELS + 5 MAIN_DECISIONS), sha256 `5acbd8f1…117b`, worktree=HEAD; paste block `drafts/swarm110_coleman_labels_draft.md:41–214` (sha `4c4d13c7…24f0`) not pasted, so `labels_missing=11 lean_fused_ready=0` stands | Labels draft 12:44 PST → **~2.9 h**; L1 flag `drafts/swarm110_coleman_rknown.md` §2 12:48 PST; adoption prep `drafts/swarm116_coleman_t8_labels_prep.md` 15:29 PST | main (adoption is main's act; mathematical review of 11 texts is the real gate, flip is mechanical presence-only) | One commit-sized adoption: paste lines 41–214 over gen :150–164 **with the one required pre-edit** — L1 `D0 = [(0,1) - infinity]` must spell Coleman `(y,W)` centre (desk `(x,y)` form `[(0,0) − ∞]`, `[(1,0) − ∞]` for `X=2x+1`), not paste verbatim — plus OBLIGATIONS rows (none exist yet), rKnown row/adoption record (header paste deferred to lane-4 `emit_fused()`), selftest/header stale-red updated or dated-stale, re-run light check quoting `labels_missing=0` + selftest state. Ceiling: `true_ann=0`, promotions=0, t8 not closed |
| 4 | phi t10 fix2 | **APPLIED + COMMITTED, slot UNRUN/UNBANKED** (the exception — not an unapplied diff): `drafts/phi_t10_split/assembly.lean:576` `set_option maxRecDepth 8192 in` before doc comment :577–580, sha256 `ad4cde04…d3ec1`, worktree bytes = HEAD bytes (empty diff), committed `bb66dca` 13:08 PST "Phi assembly set_option reposition…", ancestor of HEAD `850d710`; MANIFEST same commit. No `banked_*phi*` log in repo; 0/12 banked green (`drafts/swarm116_phi_t10_verify.md` 15:27 PST) | Fix committed 13:08 PST → **~2.5 h** awaiting a slot; spec `drafts/swarm111_phi_assembly_fix2.md` 13:08 PST | main (dispatch + banking; caps frozen inner600, raise = Jason) | Do NOT re-apply/re-commit. Either fold external common+row0–row9 green artefacts (run id/EXIT/RSS/head/file-sha per target) then dispatch assembly-only, or on repo evidence dispatch all 12 piecewise cheap-first, each `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 kind=lean inner600 job30 oai=false`, dedupe via run list first; bank every slot.log (EXIT+RSS+head+sha), failures included. Never re-dispatch un-split shape (OOM EXIT:-9); prior assembly shas RED (50896158696, 50897891524), fix2 grammar-reasoned only |

## Reading

- 3 of 4 are true unapplied diffs (C1, Coleman rcases, t8 labels);
  phi fix2 is applied/committed and blocked only on dispatch +
  banking. Quoting all four as "fixes pending" without that split
  overstates phi and understates the other three.
- Common shape: every spec already names the exact diff, insertion
  point, acceptance evidence, and ceiling — the missing step in
  each case is a main-owned apply/commit/dispatch, not more
  analysis. A fourth audit of any of these buys nothing.
- Suggested main order (cheapest evidence first): C1 one-liner
  (slot ~1 s, statement-only), Coleman rcases option (a) (zero-
  import interface check), phi 12-target piecewise dispatch
  (parallel per-target), t8 adoption (needs main math review of
  11 texts + OBLIGATIONS, longest pole, still `true_ann=0` after).

RESULT swarm116_unapplied_fixes head=850d710 unapplied=3 applied_committed_unbanked=1 c1_import=unapplied_age5.6h_owner_main coleman_rcases=unapplied_line313_age5.0h_owner_main t8_labels=11_None_L1_coord_fix_owed_age2.9h_owner_main phi_fix2=committed_bb66dca_sha_ad4cde04_banked0of12_age2.5h_owner_main edits=0 git_writes=0 lean_run=0 gha_run=0 closes=0 H2_open EXIT:0

## Friction footer

- Trouble: specs aged 2.5–5.6 h with no applying owner named in
  the original sheet (swarm95 C1) read as done in later summaries;
  swarm116 re-issued two of them near-verbatim. Rule: fix-spec
  headline carries `owner=main next=<apply|dispatch> by=<fold>`;
  any audit re-pinning a pre-fix sha escalates "unapplied, N h"
  in the status headline instead of re-speccing. Measure: zero
  specs re-issued unchanged across swarms.
- Trouble: "unapplied" conflates phi fix2 (committed, awaiting
  slot) with genuinely unlanded diffs, so queue length is
  misread both ways. Rule: queue entries carry one of
  `specced|applied-uncommitted|committed-unrun|run-unbanked|
  banked`; measure = status fold quotes counts per state, not a
  single pending number.
- Guessed: nothing about run outcomes; pushed-state from local
  tracking ref only (no fetch/GHA per brief), rcases-absent-from-
  core and phi fix2 parse validity remain predictions from the
  source sheets, not re-verified by a Lean run here. Measured:
  shas, import/rcases/None greps, line anchors, worktree-vs-HEAD
  diffs, commit times, absence of banked phi logs.
