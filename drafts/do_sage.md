# Do: Sage kind patch — execute now (swarm7 1/10)

Scope ONLY this file. No Lean/git/heavy CAS run by author.
Pre-state re-verified at writing, head `30202b8`:
`grep -c sage .github/workflows/heavy-slot.yml` = 0 — patch
still unapplied, smoke still unrun. The run card
(`drafts/run_sage_patch.md`) has now expired unexecuted:
six prep sheets (build/impl/apply/gate/exec/run), zero gate
logs. This sheet is the dated STOP trigger, not a seventh
design: main either executes below this turn or records the
STOP in STATUS and closes the lane to staffing.

Labels whole: t8 certify-backed, Stage-1, not true-Ann,
gate=alpha0-unit, promotions=0; landed export kernel_dim=13,
alpha0_hol_pass_rows=1. H2 OPEN; this lane closes no curve,
nothing uploadable to Left to Solve.

## Execute (main only, this turn)

1. Scripted apply per `drafts/exec_sage_patch_apply.md` §1,
   count-asserted, drift = STOP, no partial write. Exclude
   the impl sheet's dead artifact-copy hunk (`drafts/*.json`
   glob at 482f1c8 already covers exports).
2. YAML gate before any push:
   `python3 -c "import yaml; yaml.safe_load(open('.github/workflows/heavy-slot.yml'))"`
3. Commit+push R1.H2; identical workflow-only copy to
   default branch R1.H1. Record both hashes in STATUS fold
   same turn; nothing else rides along.
4. Binding smoke, no production sage slot before PASS:
   `gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=sage -f target=drafts/coleman_t8_export_fix.py -f args="<verbatim t8 args>" -f inner_timeout_seconds=900 -f timeout_minutes=60`
   Inner 900 frozen; 60 is install/cache headroom only.

## Acceptance (conjunctive, slot.log + artifact)

EXIT:0 AND RESULT present (missing RESULT = failure even at
EXIT:0) AND export JSON in artifact AND kernel_dim=13 AND
alpha0_hol_pass_rows=1 reproduced AND sage --version = 10.10
AND gp version logged AND head sha = pushed R1.H2 head.
PASS reproduces landed t8 only; promotes nothing, true-Ann
still owed. Production after PASS only: t10 p3 → t5/t6 p5 →
t12/t14/t11, Branch A (R1.H2.R1.H1) first, caps frozen,
C13/C19 label-gated.

Failure routing, one fix per smoke: `sage: command not
found` → `micromamba run -n sage-env sage -python` prefix;
version ≠10.10 → re-pin, STOP (rows incomparable); export
absent → copy-glob fix in same push as re-dispatch; install
timeout → raise timeout_minutes headroom only. Rollback
after two toolchain smoke failures.

## Friction footer

Friction: prep:gate = 6:0 in this lane; two expiry rules
(run card, exec sheet) breached by staffing this sheet
instead of executing. The friction is not missing design —
it is main-lane execution starved by sheet production.
Rule: no further sage sheet of any kind is staffed. Next
sage artefact is the smoke slot.log or the dated STOP
recorded in STATUS; a brief asking for another sheet is
returned unstaffed with this file cited. Measure at next
status fold: lanes with prep:gate > 2:0 get execution
briefs to main only, never author briefs; keep rule until
two consecutive lanes ship gate-first, then prune.
