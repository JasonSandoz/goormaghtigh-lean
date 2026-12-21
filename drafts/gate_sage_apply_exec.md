# Gate: Sage workflow apply — execution checklist (main only)

Scope ONLY this file. No Lean/git/heavy CAS run by author.
Sources: `drafts/impl_sage_workflow_patch.md` (verbatim hunks),
`drafts/apply_sage_workflow.md` (apply order + smoke).
Anchors re-grepped by author against current
`.github/workflows/heavy-slot.yml`: header :3 still "one slot at
a time", kind description :9 `lean | gp | python`, PARI step
:52-53 `if: inputs.kind != 'lean'`, case arms lean/gp/python
only (:75), artifact copy :98-99 now `drafts/*.log` +
`drafts/*.json` (glob fix 482f1c8 landed after impl sheet —
the impl sheet's `*DISCARD*` anchor and its two coleman copy
globs are superseded: `drafts/*.json` already covers
`coleman_*_export*.json`; do NOT re-add redundant globs, do
not revert to DISCARD-only). No `sage` anywhere in workflow:
patch unapplied, confirmed.

## 1. Pre-apply gate (all must hold, else STOP)

- [ ] Working tree workflow file matches anchors above (re-grep
      at apply minute; drift = re-derive hunks, never force).
- [ ] Smoke target exists: `drafts/coleman_t8_export_fix.py`
      and landed export `drafts/coleman_t8_p3_logD0_export_v2.json`
      with `kernel_dim: 13`, `alpha0_hol_pass_rows: 1`
      (author-verified in file). Labels whole: t8
      certify-backed, Stage-1, not true-Ann, gate=alpha0-unit,
      promotions=0.
- [ ] Exact smoke args copied verbatim from landed t8 exec
      sheet; if they name a local Sage path, STOP, fix sheet
      first (venue-portable rule).
- [ ] Jason approval scope: GHA setup approval covers workflow
      push to R1.H2 + workflow-only copy to default R1.H1;
      nothing else rides this commit.

## 2. Apply (main, serialized)

1. Apply impl-sheet hunks verbatim EXCEPT artifact-copy hunk
   (superseded, see header): kind description, PARI `if`
   narrowing to gp/python, micromamba Sage 10.10 install +
   version-report steps, `sage` case arm (`sage -python`
   under `$TO`), stale header comment fix.
2. YAML gate before any push:
   `python3 -c "import yaml; yaml.safe_load(open('.github/workflows/heavy-slot.yml'))"`
   Parse failure = STOP; a broken default-branch workflow
   blocks every lane, not just sage.
3. Commit + push R1.H2; copy identical workflow file to R1.H1
   (workflow-only), push. Record both hashes in STATUS fold
   same turn.

## 3. Smoke gate (binding; no production sage slot before PASS)

Dispatch t8 Stage-1 re-export: kind=sage,
target=`drafts/coleman_t8_export_fix.py`, args verbatim from
exec sheet, inner_timeout_seconds=900 (frozen),
timeout_minutes=60 (conda install/cache headroom only, never
an inner-cap extension).

PASS conjunctive, parse slot.log + artifact, never run
conclusion alone: EXIT:0 AND RESULT line present AND export
json in artifact AND kernel_dim=13 AND alpha0_hol_pass_rows=1
reproduced AND `sage --version`=10.10 AND gp version line in
log (Sage-env gp via GP_BIN, provenance) AND head sha =
pushed R1.H2 head. Smoke reproduces; it does not promote.

Any missing/drifted item = STOP, no new curve dispatched.
Routing (one fix per smoke, evidence first): `sage: command
not found` → `micromamba run -n sage-env sage -python` prefix;
version ≠10.10 → re-pin, rows incomparable to landed
C7/C13/C19/t8; export absent → copy-glob fix, slot wasted not
a result; install timeout → raise timeout_minutes headroom
only.

## 4. After PASS / rollback

Production, parallel per kind+target, Branch A leaf
R1.H2.R1.H1 first: t10 p3 → t5 p5 → t6 p5 (inner cap1800
each), then t12/t14/t11. Every slot: RESULT mandatory
(missing RESULT = failure even EXIT:0), export sha256 +
validator same slot, gate=alpha0-unit or c_e Newton polygon
never j0, GRH/Stage-1/not-true-Ann labels whole. C13/C19
promotions label-gated ([269], δ_class≤8, kerDimUpper=7),
not reruns. No Branch B sage slot until Branch A leaf closes.

Rollback: two toolchain smoke failures (not math) → revert
sage hunks on both branches, keep header fix, dated STOP in
STATUS; Coleman exports stay local-balloon-gated. Never leave
a half-working sage kind dispatchable.

## Friction footer

Friction: impl sheet's artifact-copy anchor went stale within
one swarm (DISCARD glob → `drafts/*.json` at 482f1c8) while
its other hunks stayed exact; applying verbatim blind would
re-add redundant globs and risk reverting the fix. Rule:
every apply/gate sheet re-greps anchors at writing and names
superseded hunks explicitly with the superseding commit;
main re-greps at apply minute, drift = STOP not force.
Measure: prep:gate ratio in this lane is design→diff→apply→
gate with zero smoke logs; next artefact must be the smoke
slot.log, and no further sage prep sheet is staffed until it
lands.
