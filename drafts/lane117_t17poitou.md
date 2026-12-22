# lane117-1 — harvest t17 bridge/axioms + Poitou adapter slots

**Verdict first: H2 OPEN, closes=0. Poitou adapter Lean-checks
(EXIT:0, standard axioms) but pays no delta. t17 cond2/axioms buy
nothing yet: both slots were killed (step exit 143, no slot.log,
no artifact) before any Lean verdict — the brief's "success colour"
was wrong for t17; only Poitou is green.** No redispatch (below).
No git writes, no local Lean; writes only `drafts/lane117_t17poitou*`
(this sheet, `.log` evidence extract, `_extract.py`). Artifacts/logs
downloaded to `/tmp/lane117_t17poitou/` only.

Head: `b314a9f` at dispatch/harvest start, branch
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`; moved to `35a99e1`
("Moonshots230-239…") during this lane. The three target files are
byte-unchanged `b314a9f..35a99e1` (`git diff` empty) and working-tree
sha256 match lane116 pins: bridge `fb450f3f…20a9` (6146 lines),
axioms `73889201…e013` (6151), Poitou `dd6a8c14…7cd` (1097).

## 1. Slots (all completed before harvest; no polling wait needed)

| run | target | conclusion | binding evidence | EXIT |
|---|---|---|---|---|
| 51148214964 | `drafts/lane116_t17_bridge.lean` | failure | guard `target ok`, `head: b314a9f0eae…`, Lean 4.34.1, run-slot 19:25:44→19:28:10Z (~146s) | step 143, **no slot `EXIT:` line, no artifact** |
| 51148230432 | `drafts/lane116_t17_axioms.lean` | failure | guard `target ok`, same head, run-slot 19:25:28→19:27:05Z (~97s) | step 143, **no slot `EXIT:` line, no `#print axioms` output, no artifact** |
| 51148246381 | `drafts/lane116_poitou.lean` | success | artifact 17583459885 `heavy-slot-log` (10,713,069 B, zip sha256 `14b69c65c…87d` = upload digest in job log); `slot.log` (2408 B, sha256 `feff80be…6fc`) in `.log` | **EXIT:0**, elapsed 8s, maxRSS 3,492,000 KB |

No `RESULT` token in any slot.log (expected for lean kind; the
binding tokens are `target:`/`head:`/`EXIT:` — lane115/116 friction).
Full extracted lines: `drafts/lane117_t17poitou.log`.

## 2. t17: killed, not failed-on-merits, not vacuous

Both runs were correctly bound (right ref/head/target, guard passed,
inner_timeout=0 in the echoed script), produced no Lean diagnostics,
and died with step exit 143 (SIGTERM) with the `if: always()` upload
step **skipped** — i.e. the runner/step process was terminated, not a
normal Lean error exit (which would still upload `slot.log`). The two
targets are the same 6146-line monolith (axioms = bridge + 4
`#print axioms`), containing all canonical rows plus C13/t15/t17/t18
enlarged rows, 91 `decide +kernel`, incl. the t18 2048×37
enumerations whose header size-risk note says verbatim: if the check
OOMs/times out, split per-theorem/per-row — "do not retry the same
shape" (also lane116_t17 §4). Two independent runners dying the same
way at ~97s/~146s is deterministic resource kill of this shape, not
evidence of a transient infra flake, and the dispatch
`timeout_minutes` cap is not recoverable from the API, so the
"exact same target/caps" redispatch condition cannot be verified
either. **Therefore no redispatch in this lane.** Next step (main's
call): emit a t17-only / per-row split target (e.g. generator without
`--t18-enlarged-*`, lane116 §3 — t17 row itself is only 32×35), commit,
dispatch that; never re-run the 6146-line monolith as-is.

What this buys / does not buy: nothing new. t17 cond2 remains
apply-ready scope-copy, Python-gated only (lane116: regression
byte-identical, mutations 34/34, simulation span 5/5, pi2=im(sigma)=32).
Quotable ceiling unchanged, whole: t17 cond2 vacuous enlarged-route,
GRH=1 (certify 0/0), isoUsed=0 (discharged earlier, GHA 51136831968),
kerDim=kerDimUpper=5, Stage-1 not true-Ann, q_computed=0, **Lean check
still owed** — never bare "t17 cond2=1". Axioms for the four t17
theorems remain unprinted/unverified. Coleman logs of the 5 basis
generators, saturation, delta_class/GRH removal, assembly: still owed.

## 3. Poitou adapter: checked, statement-wiring only

`slot.log` EXIT:0, 7.11s wall, only two linter warnings (lines 75–76,
pre-existing prefix). Axioms, exactly as lane116 acceptance required:

- `PoitouLinkageNs.delta_class_le_of_linkage` — [propext, Classical.choice, Quot.sound]
- `Lane116Poitou.linkage_to_bddfHyp` — [propext, Classical.choice, Quot.sound]
- `Lane116Poitou.budget_of_linkage` — [propext, Classical.choice, Quot.sound]

Buys: the consumption shape is now Lean-checked — linkage →
`PoitouBDDFHyp` equivalence and `ker + deltaClass ≤ t - 3` budget
from linkage + checker hypothesis `hC` + exact row arithmetic
(kerDimUpper+B = t−3, zero slack, t10/t11/t12/C13/t14). The
`show`-unfold / ℚ→ℝ cast risks lane116 flagged did not materialise.

Does **not** buy: `delta_paid=0` (unchanged; t9 remains the only paid
slice, from before). No `PoitouLinkage` term exists, no concrete
`BDDFCertData` literal / `hC` witness exists in-repo
(`cert_literal=0`), 22 non-trivial linkage fields undischarged, m1
still gated on the BDF08 journal waiver-vs-fetch decision, no
per-slice instantiation or assembly consumption. Even when paid it is
WEAK `deltaClass ≤ B` only, never GRH removal by itself. Next
substantive step unchanged: emit one cert literal (t10 suggested) +
prove `checkBDDFMargin cert = true` in-slot.

RESULT lane117_t17poitou t17_bridge_run=51148214964 t17_bridge_EXIT=143_step_no_slotlog_no_artifact t17_axioms_run=51148230432 t17_axioms_EXIT=143_step_no_slotlog_no_artifact poitou_run=51148246381 poitou_EXIT=0 poitou_axioms=3x[propext,Classical.choice,Quot.sound] head_at_dispatch=b314a9f head_now=35a99e1 targets_unchanged=1 redispatch=0 reason=same_shape_resource_kill_2of2+lane116_do_not_retry+cap_unrecoverable t17_cond2_lean_checked=0 delta_paid=0 cert_literal=0 closes=0 git_writes=0

Friction footer: (1) Brief asserted "success colour" for all three
slots; t17 pair was already red — colour claims in briefs must be
rechecked against `gh run view` before harvest planning (done here,
cost ~1 call). (2) Killed slots upload nothing despite `if: always()`
(upload skipped on SIGTERM), so the only evidence is the job log;
rule: harvest killed slots via `gh run view --log` and record
step-exit + upload-skipped, never infer Lean diagnostics.
(3) `/tmp` was 100% full from parallel lanes (512M tmpfs); full
artifact download truncated. Workaround used: stream artifact zip
in-memory via `gh api …/artifacts/<id>/zip | python3` and extract only
exact `slot.log` (559 entries, incl. an 11MB banked log that must not
be extracted). Rule: never `gh run download` whole heavy-slot
artifacts to /tmp; extract `slot.log` only, in-memory.
Measure: main splits t17 target, slot EXIT:0 + 4× no-axioms, Poitou
cert-literal lane launched; no monolith re-run.
