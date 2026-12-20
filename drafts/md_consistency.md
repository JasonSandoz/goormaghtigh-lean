# Markdown consistency audit — against head `1c3418e`

Date: 2026-12-19. Scope per `agents.md` swarm rule: read-only audit of
`README.md`, `plan.md`, `STATUS.md`, `h2_plan.md`,
`submission/MANIFEST.md`, `drafts/lefttosolve/README.md`; this file is
the only edit. No Lean run, no push. Main agent owns integration into
the shared .md files.

Head: `1c3418e` "R1.H2 snapshot: hg proved (798-module closure),
unconditional spectral tail t<=22/t<=21, t=22 eliminated,
closed_small 52 checked, BHV repair (Jason commit-all 2026-12-19;
H2 not closed, leaf R1.H2.R1.H2 OPEN)". Previous commit `523a568`
"phase2 import-minimized files, spectral adapter bundle, logs, drafts"
is where the adapter/import work actually landed. In this clone the
branch tracks `origin/...R1.H2` at the same `1c3418e`, so `1c3418e`
is on origin; any "push queued / do not claim pushed" text predating
it is stale.

## Ground truth at 1c3418e (evidence)

- `hg` is discharged in-repo: `h2_spectral_hg_full.lean:2750`
  `hg_proved : Global Shape.Local`, `:2753`
  `t_le_22_unconditional`, log `h2_spectral_hg_check.log` (in repo,
  EXIT:0 recorded in `STATUS.md:17`). Spectral tail is unconditional
  on the slice `4∣y, y>2000, y%12∈{0,8}, t≥6`; `t≤21` once
  `log y ≥ 8.2`. The conditional adapter copies remain:
  `h2_spectral_adapter.lean` (2743 lines),
  `h2_spectral_adapter_v2.lean` (2776),
  `h2_spectral_bridge_full.lean` (3014),
  `h2_spectral_hg_full.lean` (2757) — four near-copies, drift risk.
- `t=22` branch A is eliminated in the finite range:
  `h2_t22_finite.lean:110` `no_t22_branchA` (`2000<y≤3640`,
  `y%12=0`), log `drafts/check_logs_overnight/t22v2.log` (`t22v2
  EXIT:0`). Branch A remainder is `t∈{6..21}`, branch B
  `t∈{7,13,19}` (`STATUS.md:20`).
- `y≤2000` is **not** one assembled theorem. Pieces exist
  (`h2_frontier_62_to_2000_rq.lean`, final log with per-base
  `h2_y2000` etc. standard axioms; Track B/pronic/square files), but
  in the bridge it is still a labelled hypothesis field:
  `h2_spectral_bridge_full.lean:2813`
  `closed_small : ∀ s : RawSol, s.y ≤ 2000 → False`, and likewise
  `closed_small_t` (:2820), `curve_A` (:2837, still stated
  `6 ≤ s.t → s.t ≤ 22`, i.e. not yet updated for the t=22 kill),
  `curve_B` (:2841), `curve_B_small` (:2848). So "all y≤2000 closed"
  is a per-file claim, not a wired dispatch; every .md that states it
  flatly overstates the assembly state.
- `closed_small_52` (`h2_closed_small_52.lean:1674`, log
  `drafts/check_logs_overnight/closed52v4.log`) kills 33 of 52 bases
  outright and reduces 19 pronic bases to `t % 2520 = 1` (hence
  `t ≥ 2521`). It does not by itself close those 19; closing them
  needs assembly against `t≤22`, which is not wired. `STATUS.md:20`
  ("closed_small 52-base gap") and `STATUS.md:21` ("CHECKED") are
  both half-true and read as contradictory.
- Pins: repo work Lean v4.34.1, Mathlib `d13f23b7`, openai/math
  `d8a83e95f278` (`agents.md` Lean check rule;
  `h2_spectral_hg_full.lean` header). Submission pin Lean v4.33.1
  appears only in `submission/MANIFEST.md:53,63` and
  `drafts/lefttosolve/README.md:57,98`. There is still no
  `h2_spectral_check.sh` in the repo (find: none), so the check
  environment is not reproducible from the repo alone.
- `OBLIGATIONS.md` is an empty table (6 lines, header only) despite
  many labelled hypotheses in Lean (BHV, BridgeInputs fields,
  Selmer/Coleman). This violates `agents.md` documentation rule and
  `OBLIGATIONS.md:6` itself. (Out of audit scope to fix; flagged
  because STATUS/plan claim obligations are tracked.)
- Neither `README.md` nor `plan.md` mentions `STATUS.md`,
  `agents.md`, or `OBLIGATIONS.md` at all (grep: no hits), contra
  `STATUS.md:3` "README/plan.md link here, never contradict it" and
  `agents.md` "Current state: see STATUS.md".

## Cross-file contradictions (fix first)

1. **hg conditional vs discharged.** `README.md:114-131`,
   `plan.md:24-38`, `drafts/lefttosolve/README.md:47-50,55-58,86-95`
   all say conditional/queued/in-progress. `STATUS.md:15-17`,
   `plan.md:94-95` say discharged. STATUS is right at `1c3418e`.
2. **t=22 open vs eliminated.** `README.md:133-136`,
   `plan.md:50-55,59`, `drafts/lefttosolve/README.md:59-62` list
   t=22 as remaining/cheapest-first. `STATUS.md:18,20`,
   `plan.md:95` say eliminated, branch A `t∈{6..21}`. The latter is
   right, with the range caveat in `no_t22_branchA` above; note the
   bridge `curve_A` field still includes t=22, so the elimination is
   proved standalone, not yet wired into dispatch.
3. **Adapter uncommitted vs committed.** `README.md:116-118`
   "not yet in this branch's commits — lives in the working tree of
   the main clone", `plan.md:24` heading "Done but uncommitted".
   False since `523a568`; four copies now in tree (above).
4. **Base commit.** `README.md:100` and `plan.md:3` say base
   `792abeb`. Head is `1c3418e`, two material commits later.
5. **Check queue.** `STATUS.md:22,25` claim a 75-file queue, all pass
   except `h2_trackB_check` + 3 lab/tree files. `h2_check_queue.md`
   still lists 23 items, several marked UNCHECKED (items 21-23), and
   no run1-run5 logs are in the repo (only
   `drafts/check_logs_overnight/{adapterv2,bridgefull,closed52v4,t22v2}.log`).
   Either the 75-run evidence lives outside the repo (then STATUS
   must say so and name the path, per claim discipline) or the claim
   must be downgraded. Also `plan.md:95` "Next: check_queue
   serialized; closed_small_52 v2 fix; BHV repair check" is stale
   against `STATUS.md:21-22` (all three done).
6. **Push queued.** `STATUS.md:23,26` "Push queued… local commits
   e28d083 (main) / 0b94b14 (R1_H2)… Do not claim pushed." Neither
   hash is in this branch's history (`git log`: 1c3418e, 523a568,
   3cca09a, 792abeb, …) and origin is at `1c3418e`. Delete/replace.
7. **Serialized checks.** `README.md:162-163` and `plan.md:88-89`
   allow upstream closure modules "3-wide". `agents.md` (Jason,
   2026-12-19) now says strictly one Lean check at a time, swarm
   agents run no Lean. README/plan must be updated to the new rule;
   the 3-wide build is history, not current permission.
8. **Zero warnings / nlinarith.** `README.md:119`, `plan.md:27`,
   `drafts/lefttosolve/README.md:47` claim adapter "zero warnings".
   The in-repo logs show a `ring` unused-tactic linter warning
   (`h2_spectral_adapter_check.log`, `drafts/check_logs_overnight/adapterv2.log`,
   `bridgefull.log` warning at `drafts/h2_bridge_full.lean:2877`).
   Adapter has 13 `nlinarith` uses, v2 has 3 (`grep -c`);
   `STATUS.md:19` "13 nlinarith replaced" is ambiguous/wrong as
   written (13 was the original count). `drafts/lefttosolve/README.md:92-93`
   still queues this cleanup as future work.
9. **Reduction numbering.** `drafts/lefttosolve/README.md:72`
   proposes "Reduction submission R1.H2.R2 (competing with
   R1.H2.R1)" — R2 already exists (@danwahl; `README.md:55-57`,
   `lab/tree/R1.H2.R2.lean`). A new H2 reduction would be R3.
   Similarly `submission/MANIFEST.md:14-16` File 1 targets
   `R1.H3.R2` "competing with R1.H3.R1", but R1.H3.R2 already exists
   on the desk (see `drafts/lefttosolve/reduction_tree_map.md`), and
   `submission/build_package.py:189,402` hardcodes that name.
   R-numbers must be re-verified against the live tree before any
   submission text is reused. `plan.md:77` "R1.H2.R2-style" is fine
   as a style reference only if reworded to avoid implying R2 is free.
10. **Solution-file format.** `README.md:48-52` says
    `OMA.solution : type_of% @…H2`; `drafts/lefttosolve/README.md:22-26`
    says `theorem OMA.solution : OMA.R_..._R1.H2`. One of these is
    wrong for a step (vs root) submission; main agent to verify
    against the step page and make both files agree. Do not guess.

## README.md — findings and exact replacement wording

- L99-100: base commit and LEAN-GREEN scope stale; L103-104 y≤2000
  overstates assembly (see ground truth); missing hg/t22/closed52
  from the closed list; no STATUS/agents link.
  Replace L97-112 block with:

  > ### What is closed, what is open
  >
  > Current state is tracked in `STATUS.md` (single source of truth);
  > working rules in `agents.md`; labelled hypotheses in
  > `OBLIGATIONS.md`. Head `1c3418e`, Lean v4.34.1, Mathlib
  > `d13f23b7`, openai/math `d8a83e95f278`, standard axioms only
  > where a check log is named.
  >
  > Closed/checked in this repo (per named logs): all
  > $y \equiv 2 \pmod 4$ (`h2_y_mod4_eq2_kill.lean`); the
  > $y \le 2000$ frontier pieces (`h2_frontier_62_to_2000_rq.lean`
  > + Track B/pronic/square files — not yet assembled into one
  > dispatch theorem; still a labelled `closed_small` field in
  > `h2_spectral_bridge_full.lean`); spectral tail $t\le22$, and
  > $t\le21$ once $\log y \ge 8.2$, **unconditional** on
  > $4\mid y$, $y>2000$, $y\bmod12\in\{0,8\}$, $t\ge6$
  > (`h2_spectral_hg_full.lean`, `hg_proved`,
  > `h2_spectral_hg_check.log`); branch-A $t=22$ finite range
  > (`h2_t22_finite.lean`, `drafts/check_logs_overnight/t22v2.log`);
  > `closed_small_52`: 33 bases killed, 19 pronic bases reduced to
  > $t\equiv1\pmod{2520}$ (`drafts/check_logs_overnight/closed52v4.log`).
  > Pronic $y=k(k+1)$ remains **conditional on BHV** for $\ell\ge15$
  > (labelled hypothesis, published but unformalized).
  >
  > Open remainder: branch A $y\equiv0\pmod{12}$, $t\in\{6,\dots,21\}$;
  > branch B $y\equiv8\pmod{12}$ (in fact $y\equiv20\pmod{36}$),
  > $t\in\{7,13,19\}$; Zone 3 $t\in\{3,4,5\}$ conditional on labelled
  > Selmer/Coleman hypotheses; assembly of the checked pieces into
  > one dispatch (bridge `BridgeInputs` fields). **R1.H2 is not
  > closed.**

- L114-141 spectral section: replace heading and body; delete
  "in progress, uncommitted", "not yet in this branch's commits",
  "conditional only on hg", "798-module build in progress",
  "$t\in\{6,\dots,22\}$ ($t=22$ only $y\lesssim3010$)", "zero
  warnings". Exact replacement:

  > ### Spectral tail (hg discharged at 1c3418e)
  >
  > `h2_spectral_adapter.lean` (2743 lines; copies
  > `h2_spectral_adapter_v2.lean`, `h2_spectral_bridge_full.lean`,
  > `h2_spectral_hg_full.lean`) adapts the equation to OpenAI's
  > formalized cyclic spectral inequality at $q=7/4$, all ten
  > `AdapterInputs` obligations discharged. `hg : Global Shape.Local`
  > is proved in `h2_spectral_hg_full.lean` (`hg_proved`, via
  > `global_of_spectral @Spectral.inequality localBridge`, 798-module
  > openai/math closure @ `d8a83e95f278`), giving unconditional
  > $t\le22$ on $4\mid y$, $y>2000$, $y\bmod12\in\{0,8\}$, $t\ge6$,
  > and $t\le21$ once $\log y\ge8.2$ (log
  > `h2_spectral_hg_check.log`, standard axioms; one unused-`ring`
  > linter warning in the adapter logs). It still cannot be embedded
  > in a single-file Left-to-Solve submission as-is (submission pin
  > Lean v4.33.1 vs v4.34.1 here, plus the 798-module closure), and
  > there is no committed check script yet, so the check environment
  > is not reproducible from this repo alone.
  >
  > Remaining finite landscape: branch A $t\in\{6,\dots,21\}$
  > ($t=22$ eliminated standalone, not yet wired into bridge
  > dispatch); branch B $t\in\{7,13,19\}$; Zone 3 $t\in\{3,4,5\}$
  > conditional. Composite $t$ does not pull back to lower curves.
  > See `plan.md` and `STATUS.md`.

- L143-156 layout: add `STATUS.md`, `plan.md`, `agents.md`,
  `OBLIGATIONS.md`, `dead_end.md`, `drafts/` (incl.
  `drafts/check_logs_overnight/`), spectral/closed52/t22 files;
  change L154-155 to "submission packaging for H1/H3 reduction files
  (Round 9, not submitted; no H2 leaf file yet — see
  `submission/MANIFEST.md` caveats in `drafts/md_consistency.md`)".
- L160-165 conventions: replace L162-163 with "Lean checks are
  strictly serialized: one at a time, main agent only; swarm agents
  run no Lean (see `agents.md`)." Add swarm + documentation rules
  by reference to `agents.md` rather than restating divergently.
- L48-57: keep, but fix solution-format discrepancy (item 10 above)
  once verified; add "R1.H2.R1/R2 already exist; a further H2
  reduction would be R3 (max 3 reductions per problem)."

## plan.md — findings and exact replacement wording

- L3 base commit stale. Replace with: "Status: **open, main effort.**
  Head `1c3418e` (2026-12-19). Current state: `STATUS.md`; rules:
  `agents.md`. Desk notation …"
- L16-17 y≤2000: add assembly caveat as in README replacement.
- L24-48 whole "Done but uncommitted / in progress" section is
  stale: adapter committed (`523a568`), hg discharged, import
  minimization committed (`523a568` "phase2 import-minimized files"),
  bridge file exists (`h2_spectral_bridge_full.lean`, checked per
  `STATUS.md:19` / `drafts/check_logs_overnight/bridgefull.log`).
  Still genuinely open from that list: `h2_spectral_check.sh` + pin
  record in-repo; adapter header status text (hg_full header still
  says "conditional on hg… Remaining: inactive_N, light_D,
  primeSum_lower" — stale inside the .lean file, main agent to fix
  with the next serialized check); bridge dispatch still carries
  labelled `BridgeInputs` (`closed_small`, `closed_small_t`,
  `curve_A` incl. t=22, `curve_B`, `curve_B_small`, prime-factor
  fields) instead of importing the checked pieces. Replace section
  with:

  > ## Spectral tail / bridge (landed at 523a568 + 1c3418e)
  >
  > - [x] Adapter + all 10 `AdapterInputs` discharged; `hg` proved
  >   (`h2_spectral_hg_full.lean:2750`), unconditional $t\le22/21$,
  >   log `h2_spectral_hg_check.log`.
  > - [x] Import minimization committed (`523a568`); check-queue
  >   status per `STATUS.md` (evidence paths to be recorded there).
  > - [x] Bridge dispatch written and checked modulo labelled
  >   `BridgeInputs` (`h2_spectral_bridge_full.lean`).
  > - [ ] Wire checked pieces into bridge dispatch: discharge
  >   `closed_small` (y≤2000 assembly), remove t=22 from `curve_A`
  >   using `no_t22_branchA`, close the 19 `closed_small_52` pronic
  >   bases against $t\le22$.
  > - [ ] Commit `h2_spectral_check.sh` + pin record (Lean 4.34.1,
  >   Mathlib `d13f23b7`, openai/math `d8a83e95f278`) so checks are
  >   reproducible from the repo; fix stale adapter/hg_full headers
  >   at the next serialized check.
  > - [ ] De-duplicate the four spectral copies or name one canonical.

- L50-55 landscape: replace "$t\in\{6,\dots,22\}$, $t=22$ only
  $2000<y\lesssim3010$" with "$t\in\{6,\dots,21\}$ ($t=22$
  eliminated in $2000<y\le3640$, `h2_t22_finite.lean`)"; heading
  "(after tail lands)" → "(tail landed at 1c3418e)".
- L59 order item 1 (t=22) is done: replace with "1. [x] $t=22$
  eliminated (`h2_t22_finite.lean`); wire into bridge `curve_A`."
  Renumber/reprioritize the rest against L94-95 (C6 Selmer local
  conditions, C7 Selmer go/no-go are the stated next steps, but
  order items 2-3 still say t=6 pipeline then prime-curve recon —
  make them agree, with owners per `agents.md` swarm scopes).
- L76-79: "R1.H2.R2-style, 4 leaves: tail / branch A / branch B /
  small-odd closure" → "an R3 reduction (R1/R2 already exist;
  max 3 reductions per problem), 2-4 leaves…; needs Jason approval
  before any lease/submission/desk note." Note "small-odd closure"
  is already proved in-repo (y odd / y≡2 mod 4), so as a leaf it
  would need justification as a genuine piece.
- L83 "Zone 4 effective-abc: moot once $t\le22$ lands" → "moot:
  $t\le22$ landed at 1c3418e."
- L88-92 conventions: replace 3-wide allowance with strict
  serialization + swarm rule reference to `agents.md`.
- L94-95 overnight note: keep as history but mark superseded items
  (check queue, closed52 fix, BHV repair — all done per STATUS) and
  move the still-live next steps (C6/C7) into the order of attack.
  Exact replacement: "## Overnight 2026-12-19 (history; superseded
  items struck in STATUS.md) hg discharged + t=22 eliminated +
  closed_small_52 checked + BHV repair checked. Live next steps,
  now in order of attack above: C6 Selmer local conditions (PARI,
  h_K=1 certified — evidence path to record); C7 field h=1
  certified (evidence path to record), Selmer dim go/no-go."
  The h_K=1 claims have no evidence path in-repo; per claim
  discipline they must not stand without one.

## STATUS.md — findings and exact replacement wording

STATUS is the closest to truth but is not yet usable as the single
source of truth it claims to be (L3):

- L5-10 template never filled. Replace with filled fields, e.g.:

  > - **Exact statement:** H2 as in `README.md` / `lab/tree/R1.lean`
  >   (∀ x y n, 2≤x → 2≤y → x≠y → 3≤n → Even n →
  >   repunit x 3 = repunit y n → repunit x 3 = 31 ∨ = 8191).
  > - **State:** OPEN. Spectral tail unconditional (hg proved);
  >   finite curves + assembly + Zone 3/BHV labelled hypotheses remain.
  > - **Head:** `1c3418e` on origin. Pins: Lean v4.34.1, Mathlib
  >   `d13f23b7`, openai/math `d8a83e95f278`.
  > - **Last verified checks:** `h2_spectral_hg_full.lean` EXIT:0
  >   (`h2_spectral_hg_check.log`); `h2_t22_finite.lean` EXIT:0
  >   (`drafts/check_logs_overnight/t22v2.log`);
  >   `h2_closed_small_52.lean` EXIT:0
  >   (`drafts/check_logs_overnight/closed52v4.log`); adapter v2 /
  >   bridge full EXIT:0 (`drafts/check_logs_overnight/adapterv2.log`,
  >   `bridgefull.log`). Standard axioms only per logs; adapter logs
  >   carry one unused-`ring` linter warning.
  > - **Open obligations:** see `OBLIGATIONS.md` (to be populated:
  >   BHV, BridgeInputs fields, Selmer/Coleman Zone 3, C6/C7 Selmer).
  > - **Next action:** (main agent: one concrete step, with owner)
  > - **Definition of done:** as before, plus Jason approval before
  >   push/submission per `agents.md`.

- L16 log path `~/workspace/hg_closure_build.log` is outside the
  repo; either commit the log (or a summary with module count/exit)
  or reword to "closure build log held outside repo at …; in-repo
  evidence is `h2_spectral_hg_check.log`". Same for L21/L24
  `(closed52v4.log)` → `drafts/check_logs_overnight/closed52v4.log`,
  and note its warnings (deprecated `if_neg`/`if_pos`) so "CHECKED"
  is not read as warning-free. L18 t22 log path is correct; add the
  range caveat `2000<y≤3640`.
- L19 "13 nlinarith replaced" → exact: "Adapter v2 CHECKED EXIT:0
  (nlinarith uses: adapter 13, v2 3); bridge full CHECKED EXIT:0
  modulo labelled BridgeInputs."
- L20 vs L21 closed_small contradiction → replace both with:
  "R1.H2 still OPEN: branch A t∈{6..21} / branch B t∈{7,13,19}
  finite curves, Zone 3 conditional, BHV labelled, and assembly
  gaps (y≤2000 dispatch, t=22 wiring, 19 closed_small_52 pronic
  bases reduced to t≡1 mod 2520, not yet closed against t≤22).
  No Left-to-Solve submission."
- L22/L25 check-queue 75 claim: record evidence or downgrade, e.g.
  "Check queue: 75-file run reported PASS except h2_trackB_check
  (retired) and 3 lab/tree external-module files; run logs held at
  <path> (not in repo); `h2_check_queue.md` (23 items) is superseded
  and to be rewritten." Until the path exists, claim discipline
  (L13) forbids the flat "All 75 pass".
- L23/L26 push-queued: delete both; replace with "Head `1c3418e`
  is on origin. Nothing further pushed/submitted without Jason
  approval."
- L21-26 duplicate L24-26 almost verbatim: deduplicate to one copy.
- Add dated update line for agents.md/swarm rule adoption and for
  this audit, so STATUS remains the chronological source of truth.

## h2_plan.md — findings and exact replacement wording

Entire file is pre-spectral-tail (README:156 already calls it stale,
but the file itself has no banner, and several sections read as
current instructions). Do not rewrite history; add a banner and
supersession pointers. Exact banner to insert after L1:

  > **STALE — historical plan, superseded by `plan.md` + `STATUS.md`
  > at head `1c3418e` (2026-12-19).** Do not follow queue order,
  > zone carve, or status claims below without checking STATUS.
  > In particular: spectral tail $t\le22/21$ is unconditional (hg
  > proved), branch-A t=22 eliminated, frontier y≤2000 pieces and
  > closed_small_52 checked, check queue largely run. Desk letters
  > here are flipped (a = small base) vs README/plan (y = small base).

Specific stale claims the banner must cover (or fix in place):
L16-17 Track B "Lean chain queued", n=6 "formalization not done";
L20-28 "Still need… in existing serial queue order (do not reorder)"
and submission target; L86 "RuleB check still running 2026-12-17";
L101-114 abc reduction "Unchecked, queue item 11" and L119-142 Witt
audit queue item 12 (both moot post-tail, cf. plan L83); L145-161
five-zone carve with Zone 5 wall `62<=y, 6<=t` unbounded above
(superseded by t≤22 + finite curves) and queue items 13/14/19/20
"unchecked" (L159,175,197,215); L216-219 status summary; L254-267
frontier "Written (UNCHECKED)… Zone 5 (y>2000, t>=6) remains open"
without the t bound. Unverified Jay/Gemini claims (L89-99,164-220,
222-252) are at least labelled unverified — keep labels, do not
promote. Credit lines are consistent with README; keep.

## submission/MANIFEST.md — findings and exact replacement wording

- Scope mismatch: this manifest is Round-9 H3/H1 reduction files,
  not H2. `README.md:154-155` pointing H2 readers here without that
  caveat is misleading (fix in README layout, above). Add banner
  after L1:

  > **Scope/currency note (2026-12-19, head 1c3418e):** this package
  > targets R1.H3 and R1.H1.R2.H2, not R1.H2. It is NOT submitted.
  > R-numbers below (R1.H3.R2, R1.H1.R2.H2.R1/R2) were assigned
  > before later desk reductions existed and must be re-verified
  > against the live reduction tree before reuse — R1.H3.R2 already
  > exists on the desk. The three .lean files and submission/check/
  > logs referenced below are not in this repo (only this manifest
  > and build_package.py are); verification claims rest on logs held
  > outside the repo at <path to record>. Submission pin Lean
  > v4.33.1; repo H2 work is v4.34.1 — do not mix pins.

- L14-16, L26, L35 file names/R-numbers: stale as above;
  `submission/build_package.py:189,207,402,446` hardcodes
  `R1.H3.R2` and `submission/check/check1.lean` paths that do not
  exist in-repo — flag for main agent, do not rename blindly.
- L52-67 verification: environment/pin statement is internally
  consistent, but logs (`submission/check/check{1,2,3}.lean`) absent
  from repo; per claim discipline add evidence path or downgrade to
  "reported checked, logs not in repo". L65-67 wall-time/memory:
  add "memory not measured" already present — keep; do not quote
  the ~3 min estimate as a CI guarantee (LTS budget 30 min / ~7 GB).
- L72-76 Phase A gap2odd status "in final report" — dangling
  reference, no final report in repo; replace with actual status or
  "status unknown at 1c3418e; gap2odd.lean present, check log
  <path/none>".
- L78-89 submission steps: still directionally right (sync,
  re-verify R-numbers/PRs, lease, Jason approval) but must add
  agents.md constraints: single self-contained file, forbidden
  tokens incl. double-quote character, serialized checks main-agent
  only, credits Gemini/OpenAI/Tariolle where derived. L87 credit
  "@JasonSandoz in headers" alone is insufficient vs README L12-16.

## drafts/lefttosolve/README.md — findings and exact replacement wording

- L3 date 2026-12-18 vs L7 "fetched 2026-12-19T06:34Z": reconcile
  to one date; add "superseded in part at 1c3418e — see STATUS.md"
  banner. L9-10 points/agents-on-it are fetch-time data; label as
  such or delete.
- L20-21 example wrong for H2: 31 = R_3(5) = R_5(2) has odd n=5 and
  is not an H2 instance. Replace with: "i.e. even length n=2t,
  x²+x+1 = R_{2t}(y); H2 asserts no solutions at all (both known
  Goormaghtigh numbers have odd n); 31/8191 disjunction kept for
  uniformity."
- L22-26 solution format conflicts with README L48-52 (item 10
  above); make agree after verification. Add LTS forbidden-token
  list (sorry/admit/axiom/native_decide/macro/syntax/elab/
  attribute/#-commands/double-quote) — currently only sorry/#-commands
  mentioned.
- L45-52 "Have": replace hg-conditional bullet with discharged
  wording (README replacement above); y≤2000 add assembly caveat;
  adapter line count 2743 correct for adapter but four copies exist.
- L54-67 "Missing": item 1 hg discharge in-file is no longer the
  blocker in-repo (hg proved); the remaining blocker is single-file
  embedding at v4.33.1 pin — reword to that. Item 2 branch A
  t∈{6,…,22}/t=22 cheapest: stale, t=22 done, range {6..21}.
  Item 4 glue: bridge now exists checked modulo BridgeInputs;
  missing is discharging/wiring its fields, not writing the bridge.
- L71-89 options: (a) R-number wrong (R2 exists → R3, item 9);
  "leaves absorb y≡2mod4, y≤2000, t≥23" — t≥23 is now proved
  in-repo (unconditional tail), so the honesty/genuineness analysis
  changes: a reduction whose main proves t≤22 by embedding the
  spectral closure is the infeasible part, not the leaf shape.
  Rewrite option (a) accordingly or mark superseded by plan.md
  final-assembly item. (b) desk note: still needs Jason approval —
  keep. L86-89 "after hg closure build" → "hg closure built
  (1c3418e); remaining: finite curves + assembly + single-file/pin
  embedding."
- L91-100 checks list: items 1,2,3,5 done/superseded (adapter v2
  checked, hg built, bridge full checked, import-minimized queue
  run per STATUS). Replace with current serialized queue owned by
  main agent, e.g.: "1. Bridge wiring checks (closed_small assembly,
  curve_A t≤21). 2. Adapter header fix + canonical-copy decision.
  3. Any R3 draft check at submission pin v4.33.1 + lint, only with
  Jason approval. 4. C6/C7 Selmer certificate checks as data lands."
  Keep L37-41 join.txt caution; it is still the right posture.

## Priority order for main-agent integration

1. STATUS.md: fill template, dedupe, delete push-queued, fix log
   paths, evidence-or-downgrade the 75-file queue claim.
2. README.md + plan.md: hg/t22/base-commit/assembly-caveat
   replacements above; add STATUS/agents/OBLIGATIONS links; strict
   serialization rule.
3. Populate OBLIGATIONS.md (BHV, BridgeInputs fields, Zone 3
   Selmer/Coleman, C6/C7) — without it STATUS L8 cannot be filled
   honestly.
4. Banners on h2_plan.md, submission/MANIFEST.md,
   drafts/lefttosolve/README.md; R-number re-verification before
   any reuse of submission text.
5. Record check-environment reproducibility gap
   (`h2_spectral_check.sh` absent) in plan/STATUS until closed.
