# swarm113 crack75 cell7 execute

Command (no git/Lean/GHA, script not edited):
`timeout 300 python3 -u drafts/crack75.py 7`
in `~/workspace/goormaghtigh-lean`. Wall ~34.4s.

## RESULT / EXIT

RESULT: FAIL — AssertionError before cell scan; no survivors / no RESULT line from script.
EXIT: 1

Stdout:
```
price cell_15_7_abs3=791446656 partition_cells=36 20x23351328+16x20276256 executing cell7=(-2, -2) count=20276256 deferred_cells=35 deferred_count=771170400
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
```

Stderr:
```
Traceback (most recent call last):
  File ".../drafts/crack75.py", line 291, in <module>
    sys.exit(main())
  File ".../drafts/crack75.py", line 170, in main
    assert len(sub) == executed // len(SUPPORTS) == 7776
AssertionError
```

## Diagnosis (read-only)

Cell 7 is one of the 16 smaller cells: `count=20276256`.
The hardcoded `7776` fits only the 20 larger cells:
`23351328 / 7776 = 3003` (= presumably `len(SUPPORTS)`), whereas
`20276256 / 3003 = 6752`. So `len(sub)` should be 6752 for cell 7 and the
chained assert `== 7776` cannot pass for any smaller cell. Fix (not applied,
per brief): assert against `executed // len(SUPPORTS)` only, dropping the
hardcoded `7776` (or make it cell-dependent: 7776 large / 6752 small).

No scan of cell 7 was performed; nothing here bears on the t=19 gap
(`base_span=5/6`) either way.

## Friction footer

- Friction: script's self-test assert hardcodes the large-cell sub-count,
  so all 16 small cells (incl. cell 7) crash pre-scan after ~34s of setup.
- Smallest fixing rule: parameterise expected sub-count by cell size class
  (`executed // len(SUPPORTS)`) and smoke-test one small cell before
  dispatching a cell sweep.
- Scope honoured: no git/Lean/GHA, `drafts/crack75.py` untouched, only this
  note written.
