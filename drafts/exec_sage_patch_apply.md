# Exec: apply Sage kind patch to heavy-slot (main only)

Scope ONLY this file. No Lean/git/heavy CAS run by author.
Pre-state re-verified at writing, head `17090ac`:
`.github/workflows/heavy-slot.yml` has no `sage` anywhere;
anchors exact — header :3 "one slot at a time", kind :9
`lean | gp | python`, PARI step `if: inputs.kind != 'lean'`,
case arms lean/gp/python, artifact copy `drafts/*.log` +
`drafts/*.json` (glob fix 482f1c8). Smoke target exists:
`drafts/coleman_t8_export_fix.py`, landed export
`drafts/coleman_t8_p3_logD0_export_v2.json` kernel_dim=13,
alpha0_hol_pass_rows=1 (author re-read). Labels whole: t8
certify-backed, Stage-1, not true-Ann, gate=alpha0-unit,
promotions=0. H2 OPEN; this lane closes no curve.

Supersession (do not apply): impl sheet's artifact-copy hunk
(`*DISCARD*` anchor + coleman globs) is dead — `drafts/*.json`
already covers exports. Applying it blind reverts 482f1c8.

## 1. Scripted apply (count-asserted; drift = STOP, no partial write)

Main runs, in repo root; every replacement must count exactly 1
or abort before writing:

```python
import pathlib
p = pathlib.Path('.github/workflows/heavy-slot.yml'); s = p.read_text()
def rep(old, new):
    global s
    assert s.count(old) == 1, old[:60]
    s = s.replace(old, new)
rep('# leaves ~1.8 GiB effective). Manual dispatch only; one slot at a time\n# via concurrency group. Pins: Lean v4.34.1, Mathlib d13f23b7.',
    '# leaves ~1.8 GiB effective). Manual dispatch only; parallel per\n# kind+target via concurrency group. Pins: Lean v4.34.1,\n# Mathlib d13f23b7, Sage 10.10 (conda-forge).')
rep('description: "lean | gp | python"',
    'description: "lean | gp | python | sage"')
rep("if: inputs.kind != 'lean'",
    "if: inputs.kind == 'gp' || inputs.kind == 'python'")
rep('''          gp --version | head -1
      - name: Run slot''',
    '''          gp --version | head -1
      - name: Install Sage (micromamba, pinned)
        if: inputs.kind == 'sage'
        uses: mamba-org/setup-micromamba@v2
        with:
          environment-name: sage-env
          create-args: >-
            sage=10.10
          cache-environment: true
          cache-environment-key: sage-10.10-${{ runner.os }}
      - name: Sage version report
        if: inputs.kind == 'sage'
        run: |
          sage --version
          gp --version | head -1
          python3 --version
      - name: Run slot''')
# sage case arm: insert before the *) arm — anchor on exact text
# re-grepped at apply minute; if count != 1, STOP and hand-merge.
rep('''            *)
              echo "unknown kind"''',
    '''            sage)
              sage --version | tee -a "$LOG"
              /usr/bin/time -v $TO sage -python "${{ inputs.target }}" ${{ inputs.args }} >>"$LOG" 2>&1
              ec=$?
              ;;
            *)
              echo "unknown kind"''')
assert 'DISCARD' not in s and 'drafts/*.json' in s
p.write_text(s); print('sage patch applied')
```

YAML gate before any push (broken default-branch workflow blocks
every lane):
`python3 -c "import yaml; yaml.safe_load(open('.github/workflows/heavy-slot.yml'))"`

## 2. Push (approval scope: GHA setup; workflow-only on R1.H1)

Commit + push R1.H2; copy identical workflow to default branch
R1.H1 (dispatch requires it there), push workflow-only. Record
both hashes in STATUS fold same turn. Nothing else rides along.

## 3. Smoke dispatch (binding; no production sage slot before PASS)

Args verbatim from landed t8 exec sheet; if they name a local
Sage path, STOP, fix sheet first (venue-portable rule).

```
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=sage -f target=drafts/coleman_t8_export_fix.py \
  -f args="<verbatim t8 args>" \
  -f inner_timeout_seconds=900 -f timeout_minutes=60
```

inner 900 frozen; timeout_minutes=60 is conda install/cache
headroom only, never an inner-cap extension.

PASS conjunctive, parsed from slot.log + artifact, never run
conclusion alone: EXIT:0 AND RESULT present (missing RESULT =
failure even EXIT:0) AND export json in artifact AND
kernel_dim=13 AND alpha0_hol_pass_rows=1 reproduced AND
sage --version = 10.10 AND gp version line (Sage-env gp via
GP_BIN, provenance) AND head sha = pushed R1.H2 head. Smoke
reproduces landed t8; it promotes nothing, true-Ann still owed.

Failure routing, one fix per smoke, evidence first:
`sage: command not found` → `micromamba run -n sage-env sage
-python` prefix in case arm, re-smoke; version ≠10.10 → re-pin,
rows incomparable to landed C7/C13/C19/t8, STOP; export absent
→ copy-glob fix same push as re-dispatch, slot wasted not a
result; install timeout → raise timeout_minutes headroom only.

## 4. After PASS / rollback

Production parallel per kind+target, Branch A leaf
R1.H2.R1.H1 first: t10 p3 → t5 p5 → t6 p5 (inner cap1800
each), then t12/t14/t11. Each: RESULT mandatory, export sha256
+ validator same slot, gate=alpha0-unit or c_e Newton polygon
never j0, GRH/Stage-1/not-true-Ann labels whole. C13/C19
promotions label-gated ([269], δ_class≤8, kerDimUpper=7), not
reruns. No Branch B sage slot until Branch A leaf closes.

Rollback: two toolchain smoke failures (not math) → revert sage
hunks both branches, keep header fix, dated STOP in STATUS;
Coleman exports stay local-balloon-gated. Never leave a
half-working sage kind dispatchable.

## Friction footer

Friction: this is the fifth sage-lane sheet (design→impl→apply→
gate→exec) with zero smoke logs — prep:gate failure in this
lane. Rule: workflow patches ship as count-asserted scripted
edits with superseded hunks named by commit; after this sheet
no further sage prep is staffed until the smoke slot.log lands,
and the smoke dispatch happens in the same turn as the push.
Measure: next sage artefact must be a gate log (smoke
slot.log), else dated STOP with reason.
