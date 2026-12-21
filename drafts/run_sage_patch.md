# Run: Sage kind patch (swarm6 1/10, main executes)

Scope ONLY this file. No Lean/git/heavy CAS run by author.
Pre-state re-verified at writing, head `e23ddc6`:
`.github/workflows/heavy-slot.yml` has no `sage` (grep: kind
:8, PARI step `if: inputs.kind != 'lean'` :53, case :75,
artifact copy `drafts/*.log`+`drafts/*.json` :98-99). Smoke
target `drafts/coleman_t8_export_fix.py` exists; landed export
kernel_dim=13, alpha0_hol_pass_rows=1. Labels whole: t8
certify-backed, Stage-1, not true-Ann, gate=alpha0-unit,
promotions=0. H2 OPEN; this lane closes no curve, nothing
uploadable to Left to Solve.

This is the run card, not a sixth design sheet: execute
`drafts/exec_sage_patch_apply.md` §1-3 verbatim this turn.

## Run order (main only)

1. Scripted apply from exec sheet §1 (count-asserted, drift =
   STOP, no partial write). Do NOT apply impl sheet's dead
   artifact-copy hunk (`drafts/*.json` at 482f1c8 already
   covers exports; blind apply reverts it).
2. YAML gate before any push:
   `python3 -c "import yaml; yaml.safe_load(open('.github/workflows/heavy-slot.yml'))"`
   Broken default-branch workflow blocks every lane.
3. Commit+push R1.H2; identical workflow-only copy to default
   branch R1.H1 (dispatch requires it there). Record both
   hashes in STATUS fold same turn. Nothing else rides along.
4. Binding smoke, no production sage slot before PASS:
   `gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=sage -f target=drafts/coleman_t8_export_fix.py -f args="<verbatim t8 args>" -f inner_timeout_seconds=900 -f timeout_minutes=60`
   Inner 900 frozen; timeout_minutes=60 is conda install/cache
   headroom only, never an inner-cap extension. Args naming a
   local Sage path = STOP, fix sheet first.

## Acceptance (conjunctive, from slot.log + artifact)

EXIT:0 AND RESULT present (missing RESULT = failure even
EXIT:0) AND export JSON in artifact AND kernel_dim=13 AND
alpha0_hol_pass_rows=1 reproduced AND sage --version = 10.10
AND gp version line logged (provenance) AND head sha = pushed
R1.H2 head. Run conclusion alone never counts. PASS
reproduces landed t8 only; promotes nothing, true-Ann owed.
Production queue after PASS only: t10 p3 → t5/t6 p5 →
t12/t14/t11, Branch A (R1.H2.R1.H1) first, caps frozen,
C13/C19 label-gated.

Failure routing, one fix per smoke, evidence first:
`sage: command not found` → `micromamba run -n sage-env sage
-python` prefix, re-smoke; version ≠10.10 → re-pin, rows
incomparable to landed C7/C13/C19/t8, STOP; export absent →
copy-glob fix in same push as re-dispatch, wasted slot is not
a result; install timeout → raise timeout_minutes headroom
only. Rollback after two toolchain smoke failures; record
dated STOP in STATUS, do not staff a seventh sheet.

## Friction footer

Friction: five sage prep sheets (build/impl/apply/gate/exec),
zero smoke logs — prep:gate failure in this lane; practice
(parallel GHA) also outran the rulebook meanwhile.
Rule: this card expires after one swarm unexecuted; next sage
artefact must be the smoke slot.log (PASS or failure evidence)
or a dated STOP. A further sage prep sheet is returned
unstaffed. Measure: gate logs vs prep sheets per lane in the
next status fold; keep rule if smoke lands, prune only after
two consecutive lanes ship gate-first.
