# swarm126 crack102-Q4

Command: `timeout 300 python3 -u drafts/crack102.py 1 1`
Log: `drafts/crack102_cell1_half1.log`

```
RESULT crack102 c19_deg17_w7_abs3 cell=1 piece=half1 c0=-3 c_top=-2 tested=31135104 hits=0 raising_hits=0 root_survivors=2875 norm_survivors=4 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2079389312 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=89.4s
```

- tested=31135104 (as expected), hits=0, raising_hits=0; no span raise (5/6->5/6), closes=0, delta_paid=0.
- Cell: cell1=(-3,-2) piece=half1, supports=4004, per_support=7776, deferred_count=2079389312.
- self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1.

## Friction
- None: script ran clean in 89.4s under 300s timeout, log captured directly. No rule change needed.
