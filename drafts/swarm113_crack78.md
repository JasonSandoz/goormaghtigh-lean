# swarm113 crack78 — EXECUTE light

Command (unedited, no git/Lean/GHA):
`timeout 300 python3 -u drafts/crack78.py`

Scope: C19 deg18 w6, coeffs -3..3, |3| present, subcell c0 in {-1,-2}
(cell 263,361,280; executed subcell priced 83,562,752; c0=+/-3 deferred
96,235,776).

## Output (verbatim key lines)

```
price c19_deg18_w6_abs3_present cell=263361280 pos_sets=6188 assignments=42560 partition c0_p1p2_crack69_no_hit=83562752 c0_m1m2=83562752 c0_p3=48117888 c0_m3=48117888 executed=[(18,6,c0_in_m1_m2)] deferred_count=96235776
t=19 kerDim=6 base_span=5/6 gap=c5plusc6 isoUsed=1 kerDimUpper=7 base_coords=[[1, 0, 1, 0, 0, 0], [1, 1, 0, 0, 1, 1], [0, 0, 0, 0, 1, 1], [0, 1, 1, 0, 0, 0], [1, 0, 1, 0, 0, 0], [1, 1, 0, 1, 0, 0], [1, 1, 1, 1, 1, 1]]
self_test partition_exact=1 filtered_rows=1 known_hits_survive=1 sparse_eq_brute=1 batch_det_vs_exact_norm=1 mutation_norm683=1 elapsed=20.3s
    progress supports=1000/6188 elapsed=100.9s
    progress supports=2000/6188 elapsed=151.4s
    progress supports=3000/6188 elapsed=217.2s
    progress supports=4000/6188 elapsed=261.3s
    progress supports=5000/6188 elapsed=282.6s
EXIT:124
```

## Verdict

- RESULT: none — timed out at 300s (EXIT:124) after passing
  supports=5000/6188 (282.6s), before completing the root screen;
  norm/exact stages not reached, no hit printed, so no u+v+coords.
- Subcell c0 in {-1,-2} is NOT killed and NOT exhausted; do not quote
  tested=83,562,752. Exact support count at kill is unreported
  (>5000, <6188).
- C19 span unchanged 5/6, gap c5+c6 (indices 4,5), isoUsed=1,
  kerDimUpper=7. delta_paid=0, closes=0. Deferred c0=+3/-3 pieces
  (96,235,776) untouched.
- Slower than docstring projection (~136s screen; mirror crack69
  232.9s contended): self-tests alone took 20.3s and first 1000
  supports ~80s, consistent with heavy concurrent load. A rerun
  needs either a quieter window or a further split of this subcell
  (e.g. by c0=-1 vs -2, each 41,781,376) — not authorised/executed here.

## Friction footer

- Friction: 300s cap hit under contention; progress only every 1000
  supports, so exact partial coverage is unrecoverable from output.
- Fix/rule: for ~80M-row screens, pre-split to <=~42M per run or
  print progress every 250 supports with cumulative tested count, so
  a timeout still yields a quotable partial-coverage bound.
- No files edited except this note; crack78.py unedited.
