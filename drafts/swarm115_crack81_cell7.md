# swarm115 crack81 cell7

Command (no git/Lean/GHA, script not edited):
`timeout 300 python3 -u drafts/crack81.py 7`

## RESULT
RESULT: FAIL — no completed cell-7 enumeration/result produced; script aborted on a hardcoded assertion before execution of the cell sweep.

Stdout:
```
price cell_16_7_abs3=1319077760 partition_cells=36 20x38918880+16x33793760 executing cell7=(-2, -2) count=33793760 deferred_cells=35 deferred_count=1285284000
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
```

Stderr:
```
Traceback (most recent call last):
  File "/home/hatch/workspace/goormaghtigh-lean/drafts/crack81.py", line 286, in <module>
    sys.exit(main())
  File "/home/hatch/workspace/goormaghtigh-lean/drafts/crack81.py", line 165, in main
    assert len(sub) == executed // len(SUPPORTS) == 7776
AssertionError
```

EXIT:1
Duration: ~25.7s (well under 300s timeout; not a timeout).

## Diagnosis (read-only check, no edit made)
Cell 7 is one of the smaller partition cells: `executed=33793760`, and `len(SUPPORTS)=5005`, so `executed // len(SUPPORTS) = 6752`, not `7776`. The value `7776 = 38918880 // 5005` corresponds to the larger cells (`20x38918880`). Line 165 hardcodes the large-cell expectation; a further hardcoded `assert seen == executed == 38918880` at line 188 would also block a small cell. So `crack81.py` as-is only runs large cells; cell 7 needs those constants parameterised by `executed` (e.g. `7776 -> executed // len(SUPPORTS)`, `38918880 -> executed`) — not done here per no-edit instruction.

## Friction footer
- Friction: script accepts a cell index argument but hardcodes large-cell counts (lines 165, 188), so 16/36 small cells (incl. cell 7) fail fast after ~26s of setup rather than at argument validation.
- Smallest fixing rule: derive every per-cell expected count from `PARTITION[cell]`; add a preflight assert/print of `executed // len(SUPPORTS)` before expensive setup, and smoke-test one large + one small cell index whenever partition code changes.
- Scope compliance: no git, no Lean, no GHA, script unedited; only this note written.
