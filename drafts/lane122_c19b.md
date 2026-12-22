# lane122-6b — C19 (16,8)|2| c0>0 remainder

**Verdict: H2 OPEN ~86% unconditional / ~60% LTS (judgement),
closes=0, delta_paid t9 only.** Real (small, negative): both
deferred remainder pieces from lane122_c19.md are now killed
exactly; with the lane122-6 probe the whole c0>0 half of
(16,8)|2| (210,038,400) is exhausted, hits=0, raising_hits=0.
Span unchanged **5/6, gap c5+c6=1 missing**, isoUsed=1,
kerDimUpper=7, GRH=1. No extrapolation beyond the c0>0 half:
c0<0 is not touched here (c0=−2 dead crack60, c0=−1
unquotable crack73 — no sign symmetry). No cap raise; C19
cap400 not touched (Jason decision owed). Prep: none beyond
this ledger entry; next producer is a coordinator/Jason call
((17,8)|2| was queued in lane122_c19.md only on a hit here —
no hit, so not queued by that rule).

Start head `3b6c6c8`, branch
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`. Read
lane121_integration + lane122_c19 first; lane121_status.patch
STALE, not applied. Dedupe pre-run: no `lane122_c19b*`
artefacts existed. Scope ONLY `drafts/lane122_c19b*`.
Machinery: `drafts/lane122_c19b.py` copies the
lane122_c19_probe.py logic (probe unedited), crack36 imported
unedited; partition/self-tests asserted in-script
(partition_exact=1 known_hits_survive=1 sparse_eq_brute=1 in
every completed log). Raising hits would have been verified
independently in-script via sympy exact
`rem(v^2−f19, u)==0`; none occurred, so no vector to report.

## Piece 1: c0=+1 rest (supports 1609..6434)

`TMPDIR=~/workspace PYTHONDONTWRITEBYTECODE=1 timeout 300
python3 -u drafts/lane122_c19b.py c0pos1_rest`
Log `drafts/lane122_c19b_c0pos1_rest.log` sha256
`73b90f2f0f9e0e52eeac266d953cc6c7d24867488a6256894ea7d7015dd6677a`.
Verbatim:
```
RESULT lane122_c19b c19_deg16_w8_abs2 piece=c0pos1_rest supports=4826/6435 support_range=1609..6434 tested=78451456 hits=0 raising_hits=0 root_survivors=9908 norm_survivors=39 exact_norm_pass=26 ramified_square=24 ramified_other=2 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=77.8s
shell_exit=0
```
24 ramified_square (kernel coords all zero, printed in log),
2 ramified_other
(`u=[1,±2,0,0,1,0,1,0,1,0,1,0,1,0,0,∓2,1]`), no hit.
With probe q0, c0=+1 whole = 104,607,360 tested, hits=0,
raising_hits=0, span 5/6.

## Piece 2: c0=+2 whole (105,431,040) — timeout, then halves

Whole-piece attempt at frozen `timeout 300` timed out under
contention (load avg 8.13): screened 5,600/6,435 supports
(91,750,400) by 274.3s, `shell_exit=124`, no RESULT — that
partial screening is **not** counted as tested territory
(survivors were not saved). Log
`drafts/lane122_c19b_c0pos2.log` sha256
`c8fb4dd9921eeb745d358c3d9fb6b5b0224f4ddd24b13b067e7b55b85978fcfd`.
Per the contingency priced in lane122_c19.md ("split by
support-half if a lane nears cap"), reran from scratch as two
support halves, `timeout 300` each, no cap raise:

Half a, supports 0..3217, log
`drafts/lane122_c19b_c0pos2_a.log` sha256
`24dbf8351c0fa1882e884d90cb555f93a51561db12068b20944e77110b9dbc9c`:
```
RESULT lane122_c19b c19_deg16_w8_abs2 piece=c0pos2_a supports=3218/6435 support_range=0..3217 tested=52723712 hits=0 raising_hits=0 root_survivors=5974 norm_survivors=3 exact_norm_pass=0 ramified_square=0 ramified_other=0 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=169.2s
shell_exit=0
```
Half b, supports 3218..6434, log
`drafts/lane122_c19b_c0pos2_b.log` sha256
`a1e878f9ba72d2e6dd5d8b7b6524293ebb52443be7339c1a6e640479a6170323`:
```
RESULT lane122_c19b c19_deg16_w8_abs2 piece=c0pos2_b supports=3217/6435 support_range=3218..6434 tested=52707328 hits=0 raising_hits=0 root_survivors=6081 norm_survivors=3 exact_norm_pass=0 ramified_square=0 ramified_other=0 kill=1 t19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=170.3s
shell_exit=0
```
c0=+2 whole = 52,723,712 + 52,707,328 = **105,431,040**
tested, hits=0, raising_hits=0, root_survivors=12,055,
norm_survivors=6, exact_norm_pass=0, ramified 0/0, span 5/6.

## Accounting

26,155,904 (probe q0) + 78,451,456 (c0=+1 rest) +
105,431,040 (c0=+2) = 210,038,400 = c0>0 half of the
420,076,800 (16,8)|2| box, all hits=0 / raising_hits=0.
Kill applies to exactly this c0>0 half as c5+c6=1 producer;
span 5/6 unchanged, gap c5+c6=1 still missing, isoUsed=1.

Script `drafts/lane122_c19b.py` sha256
`b0e7810e1b4c62d77954c0bb37ae42d0940c2657d53f726d5360e78f44bf47fb`.

RESULT lane122_c19b c19_deg16_w8_abs2 c0pos_half=210038400 probe_q0_tested=26155904 c0pos1_rest_tested=78451456 c0pos1_rest_hits=0 c0pos1_rest_raising=0 c0pos2_tested=105431040 c0pos2_hits=0 c0pos2_raising=0 c0pos2_whole_attempt=timeout124_split_halves kill=1_c0pos_half_only span=5/6 gap=c5+c6=1 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer
- Slowed by: host contention (load avg 8.13, parallel lanes)
  cut the c0=+2 rate to ~1/3 of the probe's uncontended rate;
  whole piece hit timeout 300 at 5,600/6,435 supports and the
  support-half split had to rerun from scratch (survivors not
  checkpointed), ~340s extra.
- Guessed: nothing in the counts (exact assertions in-script);
  timing only, and it was wrong under contention.
- Rule that would help: price local lanes at contended rate
  (or split by default above ~50M tested), and checkpoint
  root survivors per support block so a timeout resumes
  instead of restarting.
