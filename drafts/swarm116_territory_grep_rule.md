# swarm116 territory grep rule — producer cells / queue dispatch

Audit/protocol note, 2026-12-21. Read-only except this note; no
execution, git, Lean, or GHA by author. Scope: deciding whether a
producer-search territory is live, dead, or unquotable before it is
queued or dispatched. This extends the discharged-kill grep in
`agents.md`: key on territory, never on crack/swarm label, and search
script headers/docstrings as first-class evidence.

## Rule in one sentence

No producer cell, half, subcell, or “deferred” remainder may be queued
or dispatched until its normalized territory key has been grepped
across all of `drafts/` — explicitly including `drafts/*.py`
docstrings/headers, not only `*.md` notes — and the queue entry carries
a dated checked-against stamp that the dispatcher re-runs at launch.

A queue-writing-time check is not a launch-time check. Parallel lanes
land RESULTs between the two; the stamp expires at launch, at the next
swarm boundary, or when any newer `drafts/` artefact touches the key,
whichever comes first.

## 1. Normalize the territory key first

Write the key before grepping, in this order:

```text
(slice/curve, shape, deg, weight, coeff-profile, piece, count)
```

For C19 monic boxes, e.g.:

```text
C19 monic deg16 w6 |3|-present c0_pos count=63903840
C19 monic deg16 w7 |2|-present c0_pos count=40680640
```

`shape` must distinguish monic/non-monic (and denominator `a=` where
relevant); `coeff-profile` must distinguish e.g. `|2|-present`,
`|3|-present`, ternary, dense, and coefficient bounds; `piece` must
name the exact partition (`c0_pos`, `c0_neg`, cell index, top-in-support
pair, quarter/eighth, etc.). A hit on `(deg,w)` alone is a lead, not a
match: same `(deg,w)` under another profile or piece is different
territory, and same territory under another crack number is the same
territory.

List spelling variants for every field before searching. Minimum
variant sets:

- degree: `(16,6)`, `(16, 6)`, `deg16`, `deg 16`, `m=16`, `degree 16`
- weight: `w6`, `w=6`, `weight6`, `weight 6`, `weight exactly 6`
- profile: `|3|`, `abs3`, `coeff-3`, `|c_i|=3`, `at least one |3|`
  (likewise `|2|`/`abs2`/`coeff-2`)
- piece: `c0_pos`, `c0>0`, `c_0>0`, `pos half`, `executed_half=pos`;
  `c0_neg`, `c0<0`, `c_0<0`, `neg half`, `executed_half=neg`
- count: exact integer with and without commas (`63903840`,
  `63,903,840`) — counts are often the fastest cross-label join key.

## 2. Grep all evidence surfaces, `.py` docstrings included

Search the whole `drafts/` tree, all text extensions. In particular a
`*.md`-only grep is a protocol violation: several banked crack RESULTs
live only in `drafts/*.py` headers/docstrings (crack47 pos, crack49,
crack60, crack99 class). Canonical form (adapt the alternations to the
key; keep `--include='*.py'` and do not restrict to `*.md`):

```sh
grep -RInE --include='*.py' --include='*.md' --include='*.log' \
  --include='*.txt' --include='*.json' --include='*.gp' \
  '\(16, ?6\)|deg ?16|m=16' drafts/ \
  | grep -E 'w ?6|weight ?6|abs3|\|3\||63903840|63,903,840'
```

Then a second, RESULT-anchored pass on the same key, because a
territory can be mentioned in planning prose long before/after it is
executed:

```sh
grep -RInE --include='*.py' --include='*.md' --include='*.log' \
  --include='*.txt' --include='*.json' \
  'RESULT|Result 20|EXIT:|tested=|hits=|raising' drafts/crack*.py drafts/swarm*.md
```

Read every candidate hit in context (header/docstring top-of-file for
`.py`; RESULT block plus verdict lines for `.md`). Do not decide from
grep lines alone: script docstrings contain both the pre-registered
plan/RESULT template *and*, after execution, an appended banked
`Result <date> (EXIT:0, …)` block. Only the latter, with concrete
`tested=/hits=/raising=` counts and `EXIT:0`, banks territory.

Also grep the complement piece and the whole cell. “Deferred half”
wording is generic script output, not evidence of liveness: a script
that prints `deferred_half=pos` when run as `neg` says nothing about
whether `pos` was already executed earlier under the same or another
label. Liveness of a piece is established only by absence of a banked
RESULT for that exact piece after the full-surface grep — never by a
sibling run's `deferred_*` field, a ledger's deferral quote, or a
queue rank.

## 3. Classify: dead / live / unquotable

- **Dead (do not queue):** a banked RESULT for the exact key with
  `EXIT:0`, `tested=` equal to the piece count, and `hits=`/`raising=`
  recorded, wherever it lives (`.py` docstring, `.md` note, log).
  Cite `file:line` (or header block) plus tested/hits/EXIT in the
  queue's strike/correction line. A no-raising-hit RESULT kills only
  the executed piece as producer; it proves nothing about neighbouring
  cells, profiles, or shapes.
- **Live (queueable):** full-surface grep finds planning/deferral
  mentions only, no banked RESULT for the exact piece, and the
  complement/whole-cell check does not already cover it. The queue
  entry must still carry the stamp in §4 — “no hit found” is a dated
  claim, not a permanent fact.
- **Unquotable (bookkeeping first, do not queue as either):** evidence
  of execution without a banked RESULT/EXIT on disk (timeout then
  rerun, “see runtime output”, missing counts). Neither dead nor
  safely live; first action is to recover/land the RESULT, per the
  crack73 `(16,8) c0=-1` precedent in `swarm116_c19_live_queue.md`.
  Re-queue only if no banked RESULT exists after that check, and label
  the lane as covering unquotable territory, not new territory.

Counts must reconcile: piece counts sum to the whole-cell count, and
`tested=` equals the piece count. A mismatch means wrong key, wrong
profile, or drift — stop and resolve; do not quote either way.

## 4. Queue stamp format

Every queue note carries a header stamp, and every ranked item carries
its own one-line stamp. A queue without stamps is stale on its face.

Header (once per queue note):

```text
checked_against=drafts/** (*.py docstrings/headers + *.md + *.log + *.txt + *.json + *.gp)
as_of=2026-12-21T15:41-08:00  grep_key=(slice,shape,deg,w,profile,piece,count)
dispatcher_must_regrep_at_launch=1  stamp_expires=launch|next_swarm|newer_drafts_hit
```

Per item (one line, same line as the rank where possible):

```text
rank=N key="C19 monic deg16 w6 |3|-present c0_pos count=63903840"
  verdict=dead|live|unquotable
  grep_hits=<file:line[,file:line...]|none>
  banked="tested=63903840 hits=0 raising=0 EXIT:0 elapsed=222.0s"|none
  checked_as_of=2026-12-21T15:41-08:00 regrep_at_launch=1
```

Requirements:

- `as_of` is a full timestamp with timezone, not a bare date; parallel
  lanes land within minutes, and same-day staleness is the observed
  failure mode.
- `grep_hits` cites the decisive hits (banked RESULT first), not every
  mention; `none` must be explicit — a blank field is indistinguishable
  from “not checked”.
- `verdict=live` requires `banked=none` *and* a complement-piece check
  recorded in `grep_hits` or the item text.
- The dispatcher re-runs the §2 grep for the item's key at launch and
  updates `checked_as_of`; if the re-grep finds a banked RESULT, the
  lane does not launch, the rank is struck in place with the citation,
  and the slot goes to the next stamped-live item. Launching on the
  queue-writing stamp alone is the defect this rule exists to kill.
- When a lane lands, its RESULT goes into the script header/docstring
  or a named note before the swarm closes, and any “deferred half”
  wording for a now-executed piece is struck/updated in the same fold,
  so the next grep cannot invert which piece remains.

## 5. Worked examples: crack47 and crack49

Both were ranked live by `swarm116_c19_live_queue.md` after that queue
had itself corrected three stale ledger entries — same staleness class,
one level up. Both banked RESULTs were in `drafts/*.py` docstrings.

### crack47 — C19 `(16,6)` `|3|` c0>0 half (queue rank 3, stale)

Key: `C19 monic deg16 w6 |3|-present c0_pos count=63903840`
(whole cell `127807680`; halves `63903840 + 63903840`).

What a `*.md`-only grep found: `swarm112_crack47_neg.md` (neg half
executed, EXIT:0, tested=63,903,840, hits=0) — read as “pos is the
deferred/live half”. What it missed: `drafts/crack47.py` docstring,
“Result 2026-12-21 (EXIT:0, 222.0s, `crack47.py pos`)”, tested=
63,903,840, root_survivors=6,844, norm_survivors=14,
exact_norm_pass=2, hits=0, raising=0, with full RESULT block in the
docstring. Pos ran first, neg second; whole `(16,6)` exhausted
(`swarm116_c19_16_6_c0pos_spec.md`). The neg note's printed
`deferred_half=pos` is generic script wording, not a live deferral.

Correct stamp would have read:

```text
rank=3 key="C19 monic deg16 w6 |3|-present c0_pos count=63903840"
  verdict=dead grep_hits=drafts/crack47.py:46(docstring Result),drafts/swarm112_crack47_neg.md:14
  banked="tested=63903840 hits=0 raising=0 EXIT:0 elapsed=222.0s"
  checked_as_of=<queue-writing time> regrep_at_launch=1
```

Cost of the miss if dispatched: one ~222s lane re-testing 63,903,840
dead candidates for zero new coverage.

### crack49 — C19 `(16,7)` `|2|` c0>0 half (queue rank 2, stale)

Key: `C19 monic deg16 w7 |2|-present c0_pos count=40680640`
(whole cell `81361280`; halves `40680640 + 40680640`, crack48 = c0<0).

Queue premise: “crack48 deferred half; c0<0 dead”, cheapest live lane,
completes deg13..16 w7 `|2|`. Reality: `drafts/crack49.py` header
already banked `RESULT crack49 C19_deg16_w7_abs2_present=1
half=c0_pos … tested=40680640 … hits=0 raising_hits=0 …
kill_executed_half_as_producer=1 delta_paid=0 closes=0 grh=1 EXIT:0`
(127.3s, 2026-12-21); with crack48 the `(16,7)` cell and the family
completion were already banked (`swarm116_c19_16_7_c0pos_spec.md`).
Note the RESULT's own spelling — `deg16_w7_abs2_present`, `half=c0_pos`
— which is why §1 variant lists (`abs2`, `c0_pos`, exact count) are
mandatory: grepping only `(16,7)` / `c0>0` prose can miss the banked
line even inside the right file.

Correct stamp would have read:

```text
rank=2 key="C19 monic deg16 w7 |2|-present c0_pos count=40680640"
  verdict=dead grep_hits=drafts/crack49.py:45(docstring RESULT)
  banked="tested=40680640 hits=0 raising=0 EXIT:0 elapsed=127.3s"
  checked_as_of=<queue-writing time> regrep_at_launch=1
```

Cost of the miss if dispatched: one lane re-testing 40,680,640 dead
candidates. Ceilings unchanged either way: C19 span 5/6, missing
c5+c6=1, isoUsed=1, kerDimUpper=7, GRH=1, delta_paid=0, closes=0; a
raising hit would still have owed iso + saturation + Coleman +
delta_class.

## 6. Measure

Zero already-dead or unquotable pieces dispatched as live lanes from
the next live queue; every ranked item carries a §4 stamp; every
dispatch records its launch-time re-grep. Any duplicate lane is a
protocol failure to be logged with the missed `file:line`, not
absorbed as “replication” unless replication was explicitly authorised
and named as such before launch.

RESULT swarm116_territory_grep_rule audit_only=1 executed=0 rule=grep_drafts_all_surfaces_incl_py_docstrings_keyed_on_(slice,shape,deg,w,profile,piece,count) queue_stamp=checked_against+as_of_tz+per_item_verdict/hits/banked+regrep_at_launch examples=crack47_(16,6)abs3_c0pos_dead_docstring_only,crack49_(16,7)abs2_c0pos_dead_header_only span_C19=5/6 delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer

- Slowed by: the decisive evidence for both examples sat in `.py`
  docstrings while the queue's own discharged-kill rule was applied to
  `.md` notes; label-keyed and prose-spelling-keyed greps (`(16,7)`,
  `c0>0`) miss banked RESULT spellings (`deg16_w7_abs2_present`,
  `half=c0_pos`), so variant lists and exact-count joins had to be
  spelled out rather than assumed.
- Guessed: nothing in the crack47/crack49 verdicts (docstring RESULTs
  plus concordant audit notes, counts reconciled); the stamp field
  names and expiry triggers are proposed protocol, not yet observed in
  a queue note — first use should confirm they survive contact with a
  real dispatch.
- Rule that would help: this note itself, adopted into `agents.md` by
  integration (author had no edit scope beyond this file) so briefs
  cite it by name; until then, queue briefs should paste the §4 stamp
  format verbatim. Measure: zero duplicate lanes from stale queue
  ranks at next ledger/queue audit.
