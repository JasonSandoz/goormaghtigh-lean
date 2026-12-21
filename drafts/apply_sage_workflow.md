# Apply: Sage kind for heavy-slot workflow (main executes)

Scope ONLY this file. No Lean/git/heavy CAS run by author.
Source diff: `drafts/impl_sage_workflow_patch.md` (verbatim hunks);
design: `drafts/build_coleman_sage_gha.md`.
Anchors re-verified by author against
`.github/workflows/heavy-slot.yml` at head **2dfc6e5**: header
comment still says "one slot at a time", kind description
`lean | gp | python`, PARI step `if: inputs.kind != 'lean'`,
case arms lean/gp/python only, artifact copy globs
`drafts/*.log` + `drafts/*DISCARD*.json` only. All five hunks in
the impl sheet apply cleanly to these exact lines; no re-deriving.

## 1. Apply order (main, serialized, one push per branch)

1. Apply the five hunks verbatim from
   `impl_sage_workflow_patch.md` §1 to
   `.github/workflows/heavy-slot.yml` on R1.H2:
   kind description, PARI `if` narrowing to gp/python, new
   micromamba Sage 10.10 install + version-report steps, `sage`
   case arm (`sage -python` under `$TO` inner timeout), artifact
   copy globs for `coleman_*_export*.json` / `*_export.json`,
   stale header comment fix (parallel per kind+target).
2. YAML sanity before commit (light, local):
   `python3 -c "import yaml; yaml.safe_load(open('.github/workflows/heavy-slot.yml'))"`.
   Parse failure = STOP, do not push a broken workflow to either
   branch (dispatch requires default branch; a broken default
   workflow blocks every lane, not just sage).
3. Commit + push R1.H2. Then copy the same workflow file to
   default branch R1.H1 (workflow-only change there, per the
   established pattern 832c958/a73db07, cabb6b7/435e37a) and push.
   Jason's GHA-setup approval covers this; no other R1.H1 content.
4. Record both pushed hashes in STATUS fold same turn.

## 2. Smoke dispatch (binding, before any production sage slot)

Target: t8 Stage-1 re-export, known landed result —
`drafts/coleman_t8_p3_logD0_export_v2.json` has
`kernel_dim: 13`, `alpha0_hol_pass_rows: 1`
(gate=alpha0-unit, alpha0_hol_mod3=1 row exists). Exporter
`drafts/coleman_t8_export_fix.py` prints RESULT last on every
exit path (its own contract, line 75-76).

```
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=sage -f target=drafts/coleman_t8_export_fix.py \
  -f args="<exact args from coleman_t8_p3_exec.md>" \
  -f inner_timeout_seconds=900 -f timeout_minutes=60
```

- timeout_minutes=60 is conda install/cache headroom only;
  inner cap900 frozen, never extended in-slot.
- args copied verbatim from the landed t8 exec sheet, not
  re-derived; if that sheet's args name a local Sage path, STOP
  and fix the sheet first (venue-portable scripts rule).

Smoke PASS (conjunctive, parse slot.log + artifact, not run
conclusion): EXIT:0 AND RESULT line present AND export json in
artifact AND kernel_dim=13 AND alpha0_hol_pass_rows=1 reproduced
AND `sage --version` = 10.10 AND gp version line in log
(provenance: Sage-env gp, GP_BIN resolves to it) AND head sha
matches pushed R1.H2 head. Labels quoted whole with the result:
t8 certify-backed, Stage-1, not true-Ann, gate=alpha0-unit,
promotions still 0 — smoke reproduces, it does not promote.

Any drift/missing item = STOP: no new curve dispatched, failure
routing per impl sheet §4 (activation → `micromamba run -n
sage-env` prefix, one fix per smoke, evidence first; version
≠10.10 → re-pin, rows not comparable to landed C7/C13/C19/t8;
export absent → copy-glob fix, slot wasted not a result).

## 3. Production queue after smoke PASS only

Parallel per kind+target (different curves may run concurrently;
same curve serializes by concurrency group):
t10 p3 → t5 p5 → t6 p5 (cap1800 inner each), then t12/t14/t11.
C13/C19 are promotions gated on labels ([269], δ_class≤8,
kerDimUpper=7), not reruns. Every slot: RESULT mandatory
(missing RESULT = failure even EXIT:0), export sha256 in log,
validator same slot, gate= alpha0-unit or c_e Newton polygon
never j0, GRH/Stage-1/not-true-Ann labels travel whole.
Branch A leaf R1.H2.R1.H1 first; no Branch B sage slot until
that leaf closes (one-reduction-at-a-time).

## 4. Rollback

If smoke fails twice on toolchain (not math): revert the sage
hunks on both branches in one commit each, keep header-comment
fix, record dated STOP in STATUS; Coleman exports stay
local-balloon-gated, queue order unchanged. Do not leave a
half-working sage kind dispatchable.

## Friction footer

Friction: impl diff existed but no apply-order/smoke-target sheet
naming the exact landed t8 numbers to reproduce, so main would
re-derive anchors and acceptance at dispatch minute. Rule:
workflow/toolchain changes ship as design → verbatim diff →
apply sheet with re-verified anchors at a named head, exact
smoke target + reproduced values, conjunctive PASS, and rollback,
all before the first dispatch; anchors older than current head
are re-grepped, never trusted. Measure: gate artefacts (smoke
log) vs prep sheets — next artefact in this lane must be the
smoke slot.log, not another sheet.
