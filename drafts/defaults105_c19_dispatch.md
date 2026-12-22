# defaults105 — C19 crack102 cells 20/24 GHA dispatch sheet (NO dispatch)

Snapshot 2026-12-22T17:45Z. Prep only: nothing dispatched, no
git, no heavy/local run in this lane. Commands below are for
the main agent to run only under Jason's approval covering
commit/push + dispatch (defaults authorisation ≠ push approval,
agents.md heavy-slot rule).

Ceiling unchanged: C19 span **5/6, gap c5+c6=1 missing**,
isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0, GRH=1.
H2 open. This batch cannot close C19/H2 by itself: four
raising=0 banks only shrink the deg17 w7 |3| producer box;
a raising hit is a candidate needing independent
re-verification, and iso/saturation/Coleman/delta stay owed.

## Verification: cells 20/24 halves unbanked (grep, this lane)

- `ls drafts/crack102_cell{20,24}_half{0,1}.log` → all four
  **No such file or directory**.
- `grep -h "^RESULT crack102" drafts/crack102_cell*_half*.log
  | wc -l` → **40** (40 logs, cells 1–19 + 23, both halves,
  all hits=0 raising_hits=0 kill=1 EXIT:0 per
  `drafts/crack104c_c19_crack102_remaining.md`).
- Same RESULT stream `| grep -E "cell=(20|24) "` → **no match**;
  `grep -lE "cell=(20|24)( |$)" drafts/crack102_cell*_half*.log`
  → **none**. (Broad grep hits for "cell20/24" in drafts/*.md
  are crack70 deg12_w9 sheets, a different box — not crack102
  deg17 banks.)
- So 20h0, 20h1, 24h0, 24h1 are all unbanked and are the exact
  next B3 batch (2 interior + 2 endpoint, ascending per class,
  corners held): cell20 (+1,-1) interior, tested exact
  27,035,008/half; cell24 (+2,-3) endpoint, tested exact
  31,135,104/half. Batch volume 116,340,224; if all four bank
  raising=0, remaining falls 32→28 half-lanes /
  938,921,984→822,581,760, span still 5/6.
- Re-grep immediately before dispatch: concurrent lanes make
  this snapshot stale; a banked RESULT+EXIT for a lane cancels
  that lane.

## Exact GHA commands (frozen inner timeout 300)

Inner cap is `inner_timeout_seconds=300` (the frozen
`timeout 300`); `timeout_minutes=30` is job headroom only
(apt/checkout), never a cap extension. Full branch ref on
every command — a wrong-ref run is vacuous.

```bash
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=python -f target=drafts/crack102.py -f args="20 0" -f inner_timeout_seconds=300 -f timeout_minutes=30
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=python -f target=drafts/crack102.py -f args="20 1" -f inner_timeout_seconds=300 -f timeout_minutes=30
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=python -f target=drafts/crack102.py -f args="24 0" -f inner_timeout_seconds=300 -f timeout_minutes=30
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=python -f target=drafts/crack102.py -f args="24 1" -f inner_timeout_seconds=300 -f timeout_minutes=30
```

Local equivalents (for reference only, not to run beside GHA):
`timeout 300 python3 -u drafts/crack102.py 20 0` etc.

## Blockers / pre-dispatch checks (main agent)

1. **Target not on branch**: `drafts/crack102.py` is untracked
   (`??` in git status; `git ls-files` empty) at head 3204691.
   Dispatch checks out the pushed ref and the workflow's guard
   step refuses a missing target (exit 2). crack102.py (plus
   this sheet if wanted) must be committed/pushed first, under
   Jason's approval for that push. Its imports
   (orbit_coords, crack19, crack33, mumford_gap) are tracked.
2. **Same-target serialization**: concurrency group is
   `heavy-slot-${kind}-${target}` with cancel-in-progress
   false, so all four runs share group
   `heavy-slot-python-drafts/crack102.py` and **queue
   serially**, not parallel — budget ~4× lane time plus
   installs, and do not read queueing as failure. (Parallelism
   would need distinct target files, which is a different,
   unapproved change.)
3. **numpy on runner unverified**: crack102.py imports numpy;
   kind=python installs only pari-gp (GP_BIN exported for
   crack19's PARI calls). Whether ubuntu-latest system python3
   provides numpy was not verified in this lane — first run's
   slot.log settles it; an ImportError banks nothing and is a
   venue-portability fix, not a kill.
4. **Acceptance**: artefact bundle, never run colour. Download
   `heavy-slot-log`, require in `slot.log`: head sha = pushed
   head, `RESULT crack102 ... cell=<n> piece=half<h>` with
   tested exact (27035008 cell20 / 31135104 cell24), kill
   field present, and `EXIT:0`. Timeout EXIT:124 banks
   nothing, cap does not raise; quarter-split only under
   crack102 header B1/B2/G3 rules. raising_hits≥1 stops the
   queue for independent re-verification; ceiling unmoved in
   the producing lane. Wrong tested = machinery bug, never a
   kill.
5. Fold banked RESULT+EXIT into crack102.py header / bank
   sheet same turn (header snapshot is already stale at
   32/72 vs 40/72 in logs).

RESULT defaults105_c19_dispatch cells20_24_unbanked=4/4 banked_total=40/72 next_batch=20h0,20h1,24h0,24h1 tested_exact=27035008_int_31135104_end kind=python target=drafts/crack102.py inner_timeout=300_frozen ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2 target_tracked=0 same_target_serializes=1 span=5/6 gap=c5+c6=1 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1 dispatched=0 EXIT:0

## Friction footer

- Slowed by: crack102.py header snapshot stale (32/72) vs logs
  (40/72) and crack104c inventory — had to grep logs directly
  to trust unbanked status; broad cell20/24 grep also surfaces
  crack70 deg12 sheets, noise that a narrow RESULT grep avoids.
- Guessed: nothing on counts/commands; numpy-on-runner flagged
  unverified rather than asserted either way.
- Rule that would help: banking lane refreshes the crack102.py
  header count same turn (already B2; not happening), and any
  dispatch sheet must state target tracked/pushed status —
  here the exact commands are currently undispatchable until
  crack102.py is pushed.
