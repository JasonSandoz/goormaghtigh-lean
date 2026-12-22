# swarm130 crack102 cell5 half1

Repo HEAD 3204691, branch Goormaghtigh.goormaghtigh_conjecture.R1.H2.
Grep-confirm: `drafts/crack102.py` argv `<cell 0..35> <0|1|q0..q3>`, CELLS lex over
(-3,-2,-1,1,2,3)^2, so cell5=(-3,+3) corner/endpoint, per_support=6^5=7776,
half1=SUPPORTS[4004:] (4004 supports), expected tested=31,135,104. No prior
`drafts/crack102_cell5_half1.log` / banked cell5 RESULT found before run.

Command (once, cap frozen):
`timeout 300 python3 -u drafts/crack102.py 5 1`
Log: `drafts/crack102_cell5_half1.log`

## RESULT+EXIT (verbatim from log)

```
RESULT crack102 c19_deg17_w7_abs3 cell=5 piece=half1 c0=-3 c_top=3 tested=31135104 hits=0 raising_hits=0 root_survivors=2397 norm_survivors=3 exact_norm_pass=0 ramified_square=0 ramified_other=0 deferred=2079389312 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=87.8s
```
Wall 89s incl. start/end echo. Self-test: partition_exact=1 known_hits_survive=1 sparse_eq_brute=1.

## Interpretation

Kill=1 for exactly this piece: cell5 (-3,+3) half1 of C19 deg17 w7 |3|-present
is killed as a producer of a c5+c6=1 raising generator. Not cell5 whole (half0
separate), not deg17/w7|3| whole. Span stays 5/6, isoUsed=1, kerDimUpper=7,
delta_paid=0, closes=0, grh=1. No span/H2 progress beyond eliminating this slice.

## Friction

None. Header RESULT/EXIT still says PENDING for the original cell15-half0 lane;
banking into header is integrator's call (concurrent lanes share the file) — this
lane's RESULT is banked here + log. Corner cell5 was G4-held-out per header queue
notes; run as dispatched by parent regardless.
