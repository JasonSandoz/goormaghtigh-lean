# swarm117 lane75 — G1/G2 exact fold for dispatch_order_fixed

Paste-ready corrections to `drafts/swarm117_dispatch_order_fixed.md`
(lane54) per `drafts/swarm117_dispatch_fixed_review.md` (lane63)
G1/G2 only. This sheet only; no dispatch/Lean/GHA/git. Ceilings
whole: H2 OPEN, `delta_paid=0`, `closes=0`. Order
A3 → A1 → A4 → A2 → A5 → A6, all A6 literal commands, caps/B0,
and the `kind=sage` pin are **unchanged**; what changes is
Step 6's governing set + literals (G1) and §7's rationale (G2).
Main applies §A–§D below verbatim, then A5 may launch and §7
may be quoted; until then A3/A1/A4/A2 proceed as lane63 ruled.

Verified this lane (read-only, per-artefact): census now 67
`drafts/swarm117_*.md` (57 at lane63, still rising — no census
number is authority, §A); `bddf_plateau_actual_t15_t16.py:92`
`import numpy as np`, `bddf_plateau_actual_t17_t19.py` imports
stdlib + `bddf_plateau` only (lines 40–45), `bddf_plateau.py`
stdlib only (55–56) — t17 path is numpy-free; both scripts'
`gp_path()` tries `$GP`, `$GP_BIN`, `shutil.which("gp")`,
`~/miniforge3/envs/sage/bin/gp`, skipping empty/non-existent
candidates; workflow installs apt `pari-gp` only for
kind=gp/python, sets `GP_BIN="$(command -v gp || true)"` in the
outer shell (empty under kind=sage), runs sage slots via
`micromamba run -n sage-env python3 -u …`, and its own sage
version step runs `micromamba run -n sage-env gp --version`.

## A. G1 header + Action 1 (cite-or-exclude regardless of age)

Replace the lane54 **Staleness** paragraph's last two sentences
and Action 1's first clause with:

> Main re-lists before acting (Action 1). Action 1 is
> cite-or-exclude over **every** sheet on disk whose name
> matches an A-item stem (spec/review/fixes), **regardless of
> age** — not only sheets newer than this one: a co-governing
> sheet older than this sheet that this sheet missed (the
> lane50/lane54 `c19_fixes2` case, G1) is exactly what a
> newer-than check cannot catch. Anything uncited and
> unexcluded blocks dispatch of its A-item only.

Add to the staleness citation list, and to §1's local-CPU row
("internal order per pilot_spec as amended by pilot_fixes"
→ "…as amended by pilot_fixes A1–A5 **and c19_fixes2 B1–B5**"):

> **`swarm117_c19_fixes2.md` (lane50, B1–B5) — co-governing
> for A5 alongside `swarm117_c19_pilot_spec.md` and
> `swarm117_c19_pilot_fixes.md`**; B1–B5 supersede the named
> A1–A5 clauses and are folded into Step 6 below. Where
> Step 6 and fixes2 disagree, fixes2 wins and Step 6 is stale.

## B. G1 Step 6 — full replacement (B1–B5 folded)

Delete lane54 Step 6 entire (its start-window, quarter-argv,
and sampled-count literals are superseded — do not retain any
of them) and paste:

> **Step 6 — A5 (C19 pilot, 7 local lanes), overlaps GHA
> waiting.** Governing: `swarm117_c19_pilot_spec.md` **as
> amended by `swarm117_c19_pilot_fixes.md` A1–A5 and
> `swarm117_c19_fixes2.md` B1–B5** (B-items supersede the
> A-clauses they name; everything else in A1–A5 stands). §0
> re-grep + script-number claim at launch (crack102/103/104
> numbers provisional), cap `timeout 300`/lane frozen, no
> raise. Folded rules, not main's to re-decide at launch:
>
> - **Concurrency + validity (A2 as tightened by B4).**
>   Exactly 4 pilot / 2 extended; **15 s start window
>   throughout** (pilot, extended, G4 batch, first quarter
>   batch). Validity evidence is the **launcher log** — one
>   record per heavy lane (identity, exact argv, start/end
>   wall timestamps, exit code) covering the whole monitored
>   window; sampled concurrent counts are cross-check only
>   and prove nothing. A batch is valid iff the log shows
>   (i) exactly the prescribed number of heavy lanes, all
>   started within 15 s of the first start, non-empty common
>   overlap; (ii) no non-batch heavy lane overlapping
>   [first batch start, last batch end]; (iii) every batch
>   lane under `timeout 300`. Otherwise the timing verdict is
>   **inconclusive** (missing/incomplete log included, never
>   assumed valid): bankable lanes still count (B2) and are
>   never re-run, no licence issues, re-selection is the next
>   lane(s) in canonical order (B3) — re-pilot = next 2
>   interior + next 2 endpoint non-corner half-lanes at 4;
>   re-extended = next 2 half-lanes of that class at 2.
>   Green licenses ≤ the piloted number only (pilot green
>   ≤4, extended green ≤2). **Heavy lane** = any process
>   enumerating territory or checking proofs: any
>   `crack*.py`, any Pool(4) parent (R1/C1/C2 + splits), any
>   PARI/Sage/gp CAS job, any Lean check/build, anything
>   under a `timeout 300` wrapper; text editing/reading/
>   grepping is light; doubt ⇒ heavy. The pilot's
>   2-interior + 2-endpoint composition licensing 4 same-class
>   lanes rests on the pre-registered count-based (not
>   class-based) contention assumption — dispute pre-launch
>   or not at all.
> - **Follow-on command forms (A1 + B1 + B4).** Every
>   gate-created follow-on, G4, quarter, and mass-queue lane
>   carries explicit `timeout 300` in the exact forms of
>   fixes A1/B4; unwrapped/over-cap = unbankable (B2c). G3
>   quarter lanes additionally need the crack102 quarter mode
>   built + header-reviewed before launch — a G3 verdict alone
>   does not make them dispatchable. **Quarter argv (B1):**
>   crack102 takes exactly `<cell 0..35> <piece>`; `<piece>`
>   is a half, exactly `0` or `1` (4,004 supports), or a
>   quarter, exactly `q0|q1|q2|q3` (lowercase `q`, no space,
>   2,002 supports) — mutually exclusive by construction, no
>   default piece, every other second argument (`2`, `3`,
>   `q4`, `Q0`, `--quarter`, missing, third argument) rejects
>   before enumeration. Exact form:
>   `timeout 300 python3 -u drafts/crack102.py <cell> q<0..3>`.
>   Quarters are `SUPPORTS[2002*q : 2002*(q+1)]`, quarter `q`
>   inside half `q//2`; RESULT echoes
>   `piece=half0|half1|q0|q1|q2|q3` verbatim. Creating lane
>   asserts pre-RESULT: quarters pairwise disjoint, union =
>   SUPPORTS, 2,002 each, each contained in its half,
>   `tested` = 13,517,504 interior / 15,567,552 endpoint.
>   Running a quarter under half argv or inventing a second
>   quarter syntax is prohibited. Mass-queue/remaining-corner
>   form: `timeout 300 python3 -u drafts/crack102.py <cell>
>   <half>`, canonical order, batches of exactly the licensed
>   concurrency (final partial batch excepted), launcher-logged.
> - **Bankable iff G0, extended included (B2).** Any lane —
>   pilot, extended, G4 corner, quarter, mass-queue — is
>   bankable coverage (counts toward the 72 half-lanes or its
>   quarter replacement, never re-run) **iff** G0: EXIT:0,
>   RESULT present, `tested` exactly the lane count, all
>   asserts passed, launched under `timeout 300`, RESULT+EXIT
>   banked same turn. Timing verdict never confers/removes
>   bankability (red-but-bankable counts). Non-bankable,
>   exhaustive: (a) timeout 124 — half not covered, replaced
>   by exactly its two quarters `q(2h)`, `q(2h+1)` under G3,
>   partial progress discarded, **never counted as a covered
>   half**; (b) assert failure / wrong `tested` — machinery
>   bug: stop the class, diagnose, fix under header review,
>   re-lane the same half wrapped (quarter-splitting a buggy
>   lane to mask the bug prohibited); (c) unwrapped/over-cap
>   — unbankable, verdict inconclusive, re-lane same half
>   wrapped. **Persistent/extended amber = red however the
>   class entered the extended round** (amber verdict or A4
>   skew downgrade); exactly one extended round, no second
>   extended round/third pair (A3, per class).
> - **Canonical queue order (B3, no cherry-picking).**
>   Interior cells {7,8,9,10,13,14,15,16,19,20,21,22,25,26,
>   27,28} (32 half-lanes); endpoint cells {0,1,2,3,4,5,6,11,
>   12,17,18,23,24,29,30,31,32,33,34,35} (40 half-lanes),
>   corners {0,5,30,35} (8) the G4 sub-class. Within a class:
>   ascending cell, half0 before half1, skipping banked;
>   endpoint order = non-corners ascending, then corners
>   ascending — **corners held out of every queue until the
>   G4 verdict releases them**. Every selection is the first
>   lane(s) in this order at verdict time, recorded in the
>   lane note **before** launch; substituting a later lane
>   for any reason other than already-banked voids the
>   verdict (inconclusive). As banked state stands after
>   P1–P4: interior extended pair = cell7 half0, cell7 half1;
>   endpoint extended pair = cell1 half0, cell1 half1 (cell0
>   corner-held); first G4 corner lane = cell0 half0. Quarter
>   queue: same cell order, `q0,q1,q2,q3` within a cell,
>   skipping quarters of banked halves, a timed-out half's
>   two quarters inserted at that half's queue position.
>   Mass queue: same order at licensed concurrency, corners
>   immediately after the G4 batch once released, then
>   remaining non-corner lanes.
> - **Quarter + G4 concurrency/verdicts (B4).** Quarter queue:
>   **exactly 4 concurrent** (final partial batch excepted),
>   no other heavy lane beside them; first batch monitored
>   (15 s, launcher log): max ≤200 s ⇒ continue at ≤4;
>   max (200,260] s ⇒ remaining quarters at **≤2**, no
>   further pilot; any quarter >260 s or timeout 124, first
>   or any later batch ⇒ terminal for the class (stop,
>   diagnose, re-price; no eighth-split, no cap raise without
>   a new card); a later-batch quarter in (200,260] s likewise
>   drops the remainder to ≤2. G4: let Lc = endpoint licence
>   (4 green pilot / 2 green extended); G4 runs as **exactly
>   Lc concurrent** — first corner lane (cell0 half0) + next
>   Lc−1 unbanked endpoint non-corner half-lanes in canonical
>   order, 15 s window, launcher-log validity; verdict by the
>   **corner lane's wall time alone**: ≤200 s ⇒ corners green,
>   remaining 7 corner half-lanes queue as halves at ≤Lc
>   (B3 position); (200,260] s ⇒ corner amber — pause corners
>   only, exactly one corner extended lane (cell0 half1 + one
>   next non-corner endpoint filler, exactly 2 concurrent):
>   corner ≤200 s licenses corners at ≤2 within the Lc total,
>   corner >200 s quarter-splits all unbanked corner
>   half-lanes, no second corner extended lane; >260 s or
>   timeout 124 ⇒ corner red immediately, quarter-split all
>   unbanked corner half-lanes (the G4 half itself counts iff
>   bankable, quarter-replaced iff it timed out).
> - **Skew + ceilings (A4/B5, A5).** Half-skew >1.5×
>   downgrades green to amber (skew never upgrades, not
>   re-applied to the extended pair); if either piloted half
>   timed out its wall time is censored at 300 s —
>   `skew=censored`, no ratio from a killed lane, red verdict
>   stands, downgrade applies only when both halves banked
>   with max ≤200 s (B5). Ceiling fields `isoUsed=1
>   kerDimUpper=7` in every header and RESULT (A5; missing
>   either = incomplete banking, coverage not quotable until
>   fixed same-turn); spec §4's closing RESULT line takes
>   B5's exact replacement (only change: `isoUsed=1
>   kerDimUpper=7` inserted before `delta_paid=0`), and spec
>   §1 gains B5's exact cross-reference to §3 — no follow-on
>   lane launches from §1 alone.
>
> Order: R1 first **iff** an exclusive local slot is free
> before the pilot, else P1–P4 together at exactly 4
> concurrent, then R1, C1, C2 strictly sequential-exclusive,
> never concurrent with P1–P4, each other, or other local
> heavy CAS. If no exclusive slot exists, R1/C1/C2 defer
> rather than start contended. A5 script creation and §0
> checks may proceed while A1–A4 slots run; the exclusive
> lanes wait for a genuinely thin local machine, not merely
> a quiet GHA queue. Mass queue after pilot timing = Jason
> (C3). Verdict-path consequences are fixes2's table
> (entry route × outcome); Step 6 does not re-decide them.

## C. G2 §7 rationale — replacement paragraphs (pin unchanged)

Replace §7's opening artefact sentence and the whole
**Kind pin** paragraph with (literal slots, hardening, and
acceptance below them unchanged):

> Verified on disk (read-only, per-artefact): both scripts
> exist and shell out to GP (`gp_path()`: `$GP`, `$GP_BIN`,
> `shutil.which("gp")`, `~/miniforge3/envs/sage/bin/gp`,
> empty/non-existent candidates skipped), read their Selmer
> exports (`drafts/t15_selmer_fast_v3.json`, `t16_…`, `t17_…`)
> and `drafts/bddf_plateau.py`. Imports differ per target:
> **only** `bddf_plateau_actual_t15_t16.py` imports numpy
> (line 92, `import numpy as np`);
> `bddf_plateau_actual_t17_t19.py` imports stdlib +
> `bddf_plateau` only, and `bddf_plateau.py` is itself
> numpy-free — the t17 path needs no numpy. Current sha256
> (pre-hardening diff base — re-measure, do not dispatch
> against these): t15/t16 script (506 ln) `2c16f59a…`,
> t17 script (312 ln) `b611249c…`, `bddf_plateau.py`
> `1b34c350…` (not in hardening scope).
>
> **Kind pin: `kind=sage` for all three slots (uniformity
> pin; commands below unchanged).** Why, per artefact:
> kind=python installs only apt `pari-gp` and runs system
> `python3 -u <target> <args>` — nothing installs or pins
> numpy, and no banked slot.log evidences a numpy script
> succeeding under kind=python — so **numpy forces sage for
> t15/t16** (slots i, iii), which would otherwise risk
> `ModuleNotFoundError` before any RESULT. **t17 is
> numpy-free and is sage by uniformity, not necessity**: it
> could run kind=python today (apt gp present, no numpy
> needed) if main ever wants to de-risk it separately.
> kind=sage runs `micromamba run -n sage-env python3 -u
> <target> <args>` with Sage 10.10 — the only kind covering
> t15/t16's numpy + gp from the workflow file alone. GP
> discovery under sage is **via PATH/`which`, not `GP_BIN`**:
> the workflow sets `GP_BIN="$(command -v gp || true)"` in
> the outer shell, where no system gp exists for kind=sage
> (apt pari-gp installs only for kind=gp/python), so
> `GP_BIN` is empty, both scripts skip it, and
> `shutil.which("gp")` inside `micromamba run -n sage-env`
> resolves the env's gp — as the workflow's own sage
> version step evidences (`micromamba run -n sage-env gp
> --version`). Cost: env activation inside the 900 s inner
> timeout (seconds, priced in); no banked `kind: sage`
> slot.log exists yet, so sage-env numpy/gp + install time
> are first-use at slot (i) — t15-first ordering means
> t17/t16 never pay that discovery cost, and
> ModuleNotFound/no-gp at (i) is void-not-retry without
> Jason. **Flip condition, scoped:** banked evidence that
> numpy is present under kind=python flips **t15/t16** (the
> numpy slots) — record the evidence in the ledger; t17
> needs no such evidence to run kind=python. There is no
> never-mix-kinds requirement: that was a lane54 uniformity
> preference, not a concurrency constraint (t17's target is
> distinct from t15/t16's either way; the serial rule —
> one A6 slot in flight, each gated on the previous RESULT —
> is unaffected by kind choice and stands regardless).

Also correct the lane54 RESULT token
`A6_pins=kind_sage_numpy_gp` → `A6_pins=kind_sage_uniform_
numpy_forces_t15t16_t17_numpyfree_gp_via_which_not_GP_BIN`
(or drop the token); no other RESULT token changes. The
friction footer's kind=sage guess is superseded by §C and
should not be quoted as artefact truth.

## D. What does not change / launch gates after this fold

- A3/A1/A4/A2: dispatchable from lane54 verbatim after
  Action 1 **as widened in §A** (lane63).
- A5: launchable once §A+§B are pasted (governing set =
  spec + pilot_fixes A1–A5 + fixes2 B1–B5); B5's two spec
  pastes (closing RESULT line, §1 xref) are part of the fold,
  not optional follow-ups.
- A6: slot (i) still waits on the §7 hardening commit
  (unchanged); §C changes no command, kind, target, args,
  inner 900 / timeout 30 / oai=false, or acceptance rule.
- Caps/B0/retry/mass-queue raises remain Jason's; nothing
  here raises a cap, adds a lane, or moves
  span/delta/closes/GRH.

RESULT swarm117_dispatch_g1g2_fixes G1=c19_fixes2_B1B5_cogoverning_A5_action1_cite_or_exclude_all_ages_step6_replaced_15s_window_launcher_log_heavy_lane_defined_quarter_argv_q0to3_bankable_iff_G0_timedout_half_quarter_replaced_never_counted_canonical_order_corners_held_G4_quarter4to2_G4_Lc_corner_verdict_skew_censored G2=kind_sage_pin_stands_rationale_corrected_numpy_t15t16_only_t17_numpyfree_sage_by_uniformity_GP_BIN_empty_under_sage_gp_via_which_flip_scoped_t15t16_never_mix_not_a_requirement commands_unchanged=1 delta_paid=0 closes=0 dispatched=0 lean_run=0 gha_run=0 git_write=0 EXIT:0

## Friction footer

- Trouble: G1 was a 2-minute-mtime race (fixes2 landed just
  before lane54 wrote) that lane54's newer-than Action 1
  structurally could not catch; folding it required
  re-deriving Step 6 from three governing sheets, not
  patching literals. Rule (lane63's, adopted in §A):
  cite-or-exclude every A-item-stem sheet regardless of age,
  and a sequencing sheet re-lists as its last act before
  RESULT. Measure: zero order sheets whose Step literals are
  superseded by an uncited sheet of any mtime.
- Trouble: §7's pin was right, its rationale generalised
  from one artefact (numpy) and one workflow line (GP_BIN)
  without tracing shells. Rule: pin-sheet rationale is
  per-artefact — grep each target's imports, trace each env
  var to the shell that sets it and the shell that reads it.
  Measure: zero pin sheets with an import/env claim false
  for any pinned target.
- Guessed: nothing load-bearing; §B/§C are transcriptions of
  fixes2 B1–B5 / lane63 G2 with artefact lines re-measured
  this lane. Not verified: remote head / in-flight runs (no
  gh/git this lane), sage-env contents (first A6 slot is the
  proof, priced in §C).
