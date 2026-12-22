# swarm116 C19 (16,6) |3| c0>0 half — exact spec + STOP: already dead

Audit only 2026-12-21; this note is the only write. No
execution/git/Lean/GHA/CAS by author. Requested per
`swarm116_c19_live_queue.md` rank 3 ("(16,6) |3| present,
c0>0 half — 63,903,840, 1 lane (crack47 deferred half)").

## Verdict: DO NOT RUN — rank-3 premise is false

The c0>0 half is **not** live and was **not** the deferred
half. It was executed first, and the c0<0 half second; the
whole (16,6) cell is exhausted, hits=0. Queueing rank 3
would re-test 63,903,840 dead candidates (~222s lane) for
zero new coverage. Remove rank 3 from the live queue; the
family-completion value the queue priced (deg13..16 w5..6
|3|) is already banked/quotable.

Evidence, in order:

1. `drafts/crack47.py` docstring, "Result 2026-12-21
   (EXIT:0, 222.0s, `crack47.py pos`)": NO HIT in executed
   pos half, tested=63,903,840, root_survivors=6,844,
   norm_survivors=14, exact_norm_pass=2 (both perfect-square
   ramified, gap asserted 0), hits=0, raising=0,
   ramified_square=2, ramified_other=0, kill criterion met
   for pos half, neg half then remaining. Full RESULT line
   in docstring (fields below).
2. `drafts/swarm112_crack47_neg.md`: neg half then executed
   (`timeout 300 python3 -u drafts/crack47.py neg`),
   EXIT:0, 176.3s, tested=63,903,840, root_survivors=6,443,
   norm_survivors=4, exact_norm_pass=0, hits=0, raising=0;
   explicitly: "Combined with the previously recorded pos
   half ... the full (16,6) cell (127,807,680) is now
   exhausted with no hit". Its printed `deferred_half=pos`
   is generic script wording, not a live deferral (note
   says so itself).
3. `drafts/swarm112_status_fold.md`: "(16,6) whole =
   crack47 pos half + neg half (127,807,680) — so
   deg13–16 w5–6 coeff-3 is fully killed."

The live queue read the neg-half RESULT but missed the
pos-half RESULT recorded in the script docstring, inverting
which half was deferred. Its rank-3 line, its RESULT tail
(`rank3=(16,6)abs3_c0pos:63903840_1lane`), and its
"dispatch 1+2+3 immediately" suggestion are all superseded
by this note. Ceilings unchanged: C19 span 5/6, missing
c5+c6=1 (indices 4,5), isoUsed=1, kerDimUpper=7, GRH=1,
delta_paid=0, closes=0.

## Exact territory and counts (for the record / replication)

Cell: C19 (t=19), monic u of degree m=16, weight w=6
(exactly 6 nonzero lower coefficients c_0..c_15, leading
coeff 1), each nonzero coeff in {-3,-2,-1,1,2,3}
(c_0 != 0 automatically, c_0 always in support), at least
one |c_i|=3 ("|3| present").

- Support choices: c_0 fixed in support, choose other 5 of
  positions 1..15: C(15,5) = 3003.
- Assignments per support: 6^6 - 4^6 = 46,656 - 4,096
  = 42,560 (subtract assignments with no |c_i|=3, i.e.
  values in {-2,-1,1,2}).
- Whole cell: 3003 * 42,560 = 127,807,680.
- c0>0 half: c_0 in {1,2,3}. Assignments per support
  = 21,280, two ways: (a) sign-flip of c_0 alone is a
  bijection pos<->neg preserving weight, |3|-presence and
  c_0!=0 (asserted in script), so exactly half of 42,560;
  (b) direct: c_0=3: 6^5=7,776 (presence already met);
  c_0 in {1,2}: each needs a |3| among other five,
  6^5-4^5=7,776-1,024=6,752; total 7,776+2*6,752=21,280.
- Half count: 3003 * 21,280 = 63,903,840.
  Partition sum: 63,903,840 + 63,903,840 = 127,807,680
  (asserted in script: `HALF_COUNT`, `CELL_COUNT`,
  `3003*21280`, `crack44.box_count(16,6)`).

## Exact script and invocation (already executed; replication only)

Script: `drafts/crack47.py` (unedited crack44 machinery
imported: `crack44`, `crack19`, `orbit_coords`,
`mumford_gap`). It chdirs to repo root and inserts
`drafts/` on `sys.path` itself. Argument parsing: no arg
defaults to pos; `pos`/`neg` select half; anything else
asserts. Canonical invocation from repo root, as used for
the neg half, at the frozen cap:

```
timeout 300 python3 -u drafts/crack47.py pos
```

Do not run this as queue work. The only conceivable reason
to re-run is replication/provenance (see caveat below),
which needs an explicit decision naming it as replication,
not new coverage; expected deterministic fields if code
and inputs are unchanged: tested=63903840,
root_survivors=6844, norm_survivors=14, exact_norm_pass=2,
hits=0, raising_hits=0, ramified_square=2,
ramified_other=0, t19_span=5/6->5/6,
kill_executed_half_as_producer=1, delta_paid=0, closes=0,
grh=1, EXIT:0 (timing/rate variable; was 222.0s,
301,846/s contended, self-tests 9.9s). Any deviation in
the deterministic counts = code/input drift: investigate,
do not quote as a new result.

Method as scripted (pre-registered in docstring):
(1) simple-bad-root screen, primes 5..101
(`crack44.ROOT_PRIMES`), sparse support-only, on
c_0-sign-filtered assignments; (2) norm-QR screen,
`crack19.SCREEN_PRIMES` = 101,103,107,109,113,127,131,
137,139,149; (3) exact Norm + square test, separability,
`crack19.reconstruct_v_exact`, own exact division
u | v^2 - f_19 asserted per hit (`crack44.verify_hit`);
(4) scoring vs C19 base D0+orbit+D14+crack20, raising iff
c5+c6=1; base span/functional asserted, every hit printed
u+v+coords (non-raising too). Self-tests: partition counts
vs closed form, sign-flip bijection, sparse screen vs
brute on random in-half rows, known hits D14/crack20/
crack25 survive root+norm screens, batch determinant vs
exact norm, mutation norm 683 nonsquare.

Kill criterion (pre-registered, already met for both
halves): no raising hit kills exactly the executed half of
(16,6) as producer of the missing C19 generator; deg17..18,
w>=7, |c|>=4 and dense boxes remain open (subject to later
territory notes). A raising hit would still have owed iso
discharge (isoUsed=1), independence, saturation, Coleman,
delta_class; delta_paid=0, closes=0 either way, GRH whole.

## Provenance caveat (only gap in the pos record)

The pos run's 2 exact-norm passers were perfect-square
ramified with gap asserted 0, but their u was not printed
in that run (print added afterwards, exercised by neither
half since neg had exact_norm_pass=0). This is a record
gap, not a territory gap: the kill statement stands on
tested/hits/raising counts. Recovering those two u values
would require the replication run above; not queued here.

RESULT swarm116_c19_16_6_c0pos_spec audit_only=1 executed=0 verdict=DO_NOT_RUN_already_dead pos_half_tested=63903840 pos_hits=0 pos_raising=0 pos_EXIT=0 pos_elapsed=222.0s neg_half_tested=63903840 neg_hits=0 neg_EXIT=0 whole_cell=127807680_exhausted queue_rank3=superseded_remove script=drafts/crack47.py invocation="timeout 300 python3 -u drafts/crack47.py pos" span=5/6 delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer

- Slowed by: the live queue itself contained the same
  stale-ledger error it was written to correct — it caught
  (15,6)/a=2-lane-B/(16,6)-neg as dead but missed that
  (16,6)-pos, recorded only in crack47.py's docstring, was
  dead too, and ranked it as a live 1-lane dispatch. The
  queue's own rule (grep drafts for executed RESULT under
  any crack label, keying on (deg,w,profile,piece)) was
  applied to .md notes but not to script docstrings, where
  crack47's pos RESULT lives.
- Guessed: nothing in counts/verdict (closed form +
  three concordant records: script docstring, neg note,
  status fold). Replication-field expectations assume
  crack44/crack19/orbit inputs unchanged since 2026-12-21;
  not verified by execution (forbidden here).
- Rule that would help: territory greps must include
  `drafts/*.py` docstrings/headers, not only `*.md` —
  several crack RESULTs live only there (crack47 pos,
  crack60, crack99 per queue). And a script whose RESULT
  is recorded in its docstring should have its "deferred
  half" wording struck/updated when the other half lands,
  since generic `deferred_half=` output invites exactly
  this inversion. Measure: zero already-dead cells in the
  next live queue.
