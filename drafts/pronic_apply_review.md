# Pronic BHV `Q ≠ 0` repair — apply review (swarm3 9/10)

Date: 2026-12-19. Review only: no Lean, no git, no heavy CAS by
author; no `.lean` edited. Reviewed `drafts/pronic_bhv_repair_ready.md`
(apply sheet for queue step 3) and `drafts/pronic_queue_next.md`
against live anchors grep/read-verified this session in
`h2_pronic_complete_bhv.lean`, `h2_pronic_complete_bhv_check.lean`,
`h2_assembly_restatement.lean`, `h2_pronic_universal.lean`,
`h2_check.sh`.

## Verdict: GO, with anchor corrections below; low critical-path priority

The two hunks are correct and complete. This is claim hygiene
(queue step 3), **not** progress on `pronic_large_t`: it unblocks
neither queue step 1 (Hensel) nor step 2 (general-k bridge), and
the pronic route does not consume BHV before or after repair
(sequence kill `h2_pronic_universal_non_wieferich`,
`h2_pronic_universal.lean:391`, QuadElt `:474` — both verified).
Slot it only in a serialized-check gap; do not let it displace
steps 1–2. Never relabel `pronic_large_t` "BHV-conditional" on
the strength of this repair — the stale label at
`h2_assembly_restatement.lean:46-49` (verified verbatim) is the
bridge task's fix, not this patch's.

Defect confirmed live: no `Q ≠ 0` anywhere in either target file
(grep exit 1); structure at `h2_pronic_complete_bhv.lean:208-214`
is exactly as the ready sheet quotes, so `(-1, 0, 15)` still
refutes it (`lehmerOddSeq` def `:44-47`).

## Anchor audit (ready sheet vs live file)

Correct: imports `:1-8`; structure `:208-214`;
`pronic_lehmer_coprime/disc_neg/nondeg` `:68/:75/:82`;
`h2_pronic_le_14_unconditional` `:181`;
`h2_pronic_complete_all_k` `:219`, call site `:231-232`;
QuadElt `:247`, delegation `:260`; check-copy structure
`:5615-5621`, call `:5638`, QuadElt `:5654`;
`pronic19` `h2_assembly_restatement.lean:33-35`;
`badprime.lean:135` `pow_ne_zero` use.

Drifted in ready sheet (harmless, fix when citing):
namespace `:34` not `:35`; `lehmerOddSeq` `:44-47` not `:46-50`;
docstring `:205-207` (hunk header `:204-214` includes blank
`:204`); `hy2 : 2 ≤ y` derived `:226-230` not `:225-230`
(`:225` is the `ℓ ≤ 14` branch); `#print axioms` block
`:262-269` not `:264-271` (`:271` is `end`); check-copy
`#print axioms` `:5669-5676`, of which `:5675-5676` are only
the two closure theorems. Consumer census re-verified:
`BHVOddLehmerHyp`/`odd_ne_pm_one` occur in `*.lean` only in
the source file, its `_check` copy, and the assembly comment
`:46-49`. No external Lean consumer. Sole call site per file.

## Exact apply hunk (main agent; 4 edits or regen)

Source `h2_pronic_complete_bhv.lean`:

1. Replace `:205-214` (docstring + structure) with ready-sheet
   §2 Hunk A verbatim — net: docstring 3→5 lines, one inserted
   hypothesis line `Q ≠ 0 →` after `IsCoprime R Q →` (`:210`).
2. Replace `:231-232` with ready-sheet §2 Hunk B verbatim:
   insert `(pow_ne_zero 2 (by omega : y ≠ 0))` as second
   argument, matching Hunk A order. `hy2 : 2 ≤ y` is in scope
   (`:226`), so `omega` discharges `y ≠ 0`; `Q = y^2`.

Check copy `h2_pronic_complete_bhv_check.lean`: same two edits
at `:5612-5621` (docstring+structure) and `:5638-5639` (call),
or regenerate the concatenation from patched source if the
process is reproducible (preferred). Hand-patching without
regen must be noted in the new log header. Patching source
only leaves the false hypothesis in a file named "check" —
that is the single easiest way to botch this.

Post-patch sanity greps (before spending the check slot):
`grep -c "Q ≠ 0"` = 3 per file (2 docstring + 1 structure);
`grep -c "pow_ne_zero"` = 1 per file; diff contains no new
`sorry`/`admit`/`axiom`/`native_decide`. Expected line shift:
`#print axioms` moves `:262-269` → `:266-273` in source
(+2 docstring, +1 structure, +1 call site).

## Check command for main (serialized, one Lean at a time)

Pre-flight: quiesce swarm, confirm no other Lean/heavy CAS.

```bash
cd ~/workspace/goormaghtigh-lean
./h2_check.sh h2_pronic_complete_bhv_check.lean \
  drafts/check_20261219_h2_pronic_complete_bhv_qrepair.log
```

(`h2_check.sh` verified: usage `<file.lean> [logfile]`, Lean
v4.34.1 / Mathlib d13f23b7 pins, `timeout 3600 lean -j1`,
writes `EXIT:$ec` to log. Log name above does not yet exist;
pre-repair logs are root `h2_pronic_complete_bhv_check{1..4}.log`,
only `check4` citable, superseded by the new log.)

Acceptance: `EXIT:0`; `#print axioms` for
`h2_pronic_complete_all_k` and `h2_pronic_quadElt_complete_all_k`
only `[propext, Classical.choice, Quot.sound]`, no `sorryAx`.

## Risks / gaps

1. **Check copy ≠ source validation (main gap in ready sheet
   §5).** The command above elaborates only the concatenated
   `_check` file, whose import block (`:1-18+`, incl.
   `Mathlib.Tactic.Positivity`) is strictly broader than the
   source's `:1-8`. A green check therefore does **not** prove
   `pow_ne_zero` resolves through the source file's own import
   closure (`import h2_pronic_universal` at `:8`, no root
   `.olean`s assumed). Either additionally check the source
   file if its dependency oleans exist, or record explicitly
   in the log/commit note that source-file elaboration remains
   unverified. Do not claim both files checked on one log.
2. **`pow_ne_zero` name/shape** in source closure unverified
   (no Lean by author). Pre-registered fallback stands:
   `(by intro h; exact absurd (pow_eq_zero h) (by omega : y ≠ 0))`;
   if that also fails, stop and report — at most one targeted
   module import may be added (minimal-imports rule), named in
   the log. Note the fallback is likelier to be needed in the
   source file than the check copy (risk 1), so a green check
   copy does not retire it.
3. **Argument-order slip**: Hunk B must insert after
   coprimality, before disc/nondeg; inserting elsewhere
   elaborates against wrong hypothesis types and wastes the
   slot. The post-patch greps above catch count errors, not
   order — eyeball the two-line diff.
4. **Scope creep**: doc updates (OBLIGATIONS row 24,
   `dead_end.md:8`, plan/README/STATUS wording) land same turn
   the check passes, per ready sheet §6 / patch doc §5; the
   `pronic_large_t` label fix at assembly `:46-49` does **not**
   ride along. Nothing committed/pushed/submitted without
   Jason approval.
5. **What green proves**: only that the strengthened, now-true
   labelled hypothesis is consumed at the sole call site with
   standard axioms. It does not prove BHV, instantiate
   `BHVOddLehmerHyp`, or advance `pronic_large_t` (bridge +
   unconditional sequence kill, queue steps 2/4–8).

## Friction footer

- Trouble: ready sheet's line anchors drifted by 1–3 lines in
  five places (namespace, def, docstring, `hy2`, `#print`
  block) despite claiming grep-verification — plausibly copied
  from the earlier patch doc rather than re-grepped. Rule:
  apply sheets quote anchors from a fresh `grep -n` in the
  same session, and reviewers re-grep rather than trust the
  sheet's claim; drifted anchors in a hunk header risk patching
  the wrong block in files with duplicated copies.
- Trouble: "check the `_check` copy" silently became "the
  repair is checked", masking that source and check copy have
  different import closures. Rule: every check command in a
  ready sheet states which file(s) it elaborates and which
  patched files it does not, in the same breath as the command.
- Guessed: none load-bearing; `omega` seeing `hy2` and
  `pow_ne_zero`'s signature are standard but unverified by
  author (no Lean), hence the pre-registered fallback.
