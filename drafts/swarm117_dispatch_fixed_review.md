# swarm117 lane63 — review of corrected dispatch order (F1–F6 + A6 pins)

Audit of `drafts/swarm117_dispatch_order_fixed.md` (lane54)
against `drafts/swarm117_dispatch_order_review.md` F1–F6, the
governing sheets it cites, the two A6 artefacts
(`drafts/bddf_plateau_actual_t15_t16.py` 506 ln sha256
`2c16f59a…`, `drafts/bddf_plateau_actual_t17_t19.py` 312 ln
`b611249c…`, `drafts/bddf_plateau.py` `1b34c350…` — all
re-measured this lane, exact), and
`.github/workflows/heavy-slot.yml` body. This sheet only; no
dispatch/Lean/GHA/git. Ceilings whole: H2 OPEN,
`delta_paid=0`, `closes=0`.

## Verdict: NOT main-ready verbatim — A3/A1/A4/A2 ready, A6 pins sound, Step 6 stale again (F1 recurrence)

Order A3 → A1 → A4 → A2 → A5 → A6 stands. F2, F4, F5, F6 are
fixed exact; F3's pin sheet is executable and its t17 `--t`
hardening is the right diff; the `kind=sage` pin itself is
correct. But F1 recurs in miniature: a co-governing A5 sheet
that predates the fixed sheet is uncited and Step 6 quotes
superseded literals from it, and §7's stated rationale for
`kind=sage` contains two false artefact claims (pin survives,
rationale does not). Neither blocks dispatching A3/A1 first;
both must be folded before Step 6 (A5) launches and before
§7 is quoted as artefact truth. Census: 57
`drafts/swarm117_*.md` at this lane (45 at lane54 start,
rising disclaimer + Action 1 re-list — acceptable as
written); post-fixed arrivals (coleman_package_fixes,
moonshot10, t12_f5_review) touch no A-item at RESULT level.

## Blocking (exact, small)

**G1 — F1 recurrence: `swarm117_c19_fixes2.md` uncited,
Step 6 literals superseded.** fixes2 (lane50, B1–B5) landed
~2 min *before* the fixed sheet (mtimes 00:55:08 vs 00:57:11
UTC) and is nowhere cited; Action 1 as written only catches
sheets *newer* than the fixed sheet, so it would not catch
this one either. Step 6 therefore states superseded rules:
start window "within 60 s / >60 s lag ⇒ inconclusive"
(fixes2 B4 tightens to **15 s** throughout, with launcher-log
validity evidence replacing sampled counts and a heavy-lane
definition), quarter mode as "`<cell> <quarter 0..3>`"
(B1: mutually exclusive argv `<cell> q<0..3>`, bare digit =
half only), and omits B2 (bankable iff G0, extended lanes
included; timed-out half replaced by its two quarters, never
counted), B3 (canonical queue order, corners held for G4),
B4 quarter concurrency (exactly 4, dropping to ≤2) and G4
batch rule (Lc batch, corner-lane verdict), B5 (censored
skew). Fix: cite fixes2 as co-governing for A5 alongside
pilot_spec + pilot_fixes, fold B1–B5 into Step 6 (15 s
window, `q<0..3>`, launcher log, canonical order), and widen
Action 1 to cite-or-exclude *every* A-item-stem sheet on
disk regardless of age, not only newer ones. The A1–A5 fold
itself (concurrency exactly 4/2, `timeout 300` follow-ons,
persistent amber = second consecutive = red, half-skew
>1.5× downgrade, `isoUsed=1 kerDimUpper=7`, deletion of
"main must number concurrency") is exact vs pilot_fixes.

**G2 — §7 rationale false in two places; pin stands.**
(i) "both scripts … import `numpy`" / "Both A6 scripts
`import numpy` at top level" is false for t17:
`bddf_plateau_actual_t17_t19.py` imports only stdlib +
`bddf_plateau` (itself numpy-free, verified); only the
t15/t16 script imports numpy (line 92). (ii) "`GP_BIN`
exported by the workflow" misleads for kind=sage: the
workflow sets `GP_BIN="$(command -v gp || true)"` in the
outer shell, where no system gp exists for kind=sage (apt
pari-gp installs only for kind=gp/python), so `GP_BIN` is
empty; both scripts skip empty candidates and fall through
to `shutil.which("gp")` inside `micromamba run -n sage-env`,
which resolves the env's gp — the workflow's own sage
version-report step runs `micromamba run -n sage-env gp
--version`, evidencing gp on that PATH. So `kind=sage`
remains the right uniform pin (only kind covering t15/t16
numpy + gp from the workflow file; t17-first-slot risk is
retired because t15 runs first and proves the env), but
§7 must say: numpy forces sage for t15/t16, t17 is
numpy-free and sage by uniformity, gp discovery under sage
is via PATH/`which`, not `GP_BIN`. Flip-to-python condition
should likewise be scoped: banked numpy evidence flips
t15/t16; t17 could run kind=python today (apt gp, no
numpy) if main ever wants to de-risk it separately — the
never-mix rule is lane54's invention, not a concurrency
requirement (t17 target is distinct either way).

## F-by-F disposition

- **F1** — pilot_fixes co-governing + A1–A5 fold: exact.
  Census stated measured-at-writing with re-list as Action 1:
  exact. Recurrence via fixes2: G1 above (blocking for A5
  launch only).
- **F2** — A4 scope `drafts/bddf_t14_verify_shard0.py` +
  `drafts/banked_t14_shard0/slot.log` in §1 and Step 4:
  exact, both occurrences.
- **F3** — A6 labelled sequenced-not-ready until hardening;
  §7 pins literal kind/target/args per slot, single hardening
  commit, serial rule retained: fixed. Detail audit below.
- **F4** — branch B (EXIT:124 + PROGRESS, expected) stops
  t14 fold/shards, does not block t15; C/D pause A6; branch
  letter + gate reading recorded in ledger: exact vs
  t14_main_sequence §4 (B STOP scoped to shards 1..31,
  C overrides, D void) and delta_next (gate = previous
  RESULT read).
- **F5** — banking commits separate, never bundled with
  A4/A2/A6-hardening scopes, remote head re-verified after
  any banking push before next dispatch, serial download:
  exact, in §1 and banking paragraph.
- **F6** — only A3 truncation rule head-filled to `acb792a`;
  A1 manifest-pinned, head recorded per dispatch, A1-before-
  commits convenience: exact vs q3_repin precondition 2.
  Local head re-measured `acb792a` this lane (remote/in-flight
  not checked — no gh/git-write this lane; Action 1 covers).

## A6 pin audit (§7)

- **t15** `kind=sage target=drafts/bddf_plateau_actual_t15_t16.py
  args="--t 15 --b0-15 3000000"` inner900/timeout30/oai=false:
  argparse exact (`--t {15,16}` default None = both, so `--t`
  load-bearing as claimed; `--b0-15` default already 3000000,
  explicit pass correct). **t16** same kind+target,
  `args="--t 16 --b0-16 6000000"`: exact; serial-only rule
  correct (concurrency group `heavy-slot-<kind>-<target>`
  excludes args, verified in workflow body).
- **t17 as-is cannot express the slot**: argparse is
  `--b0`/`--self-test` only, `FIELDS=[17,18,19]` looped
  unconditionally — lane54's central F3 finding verified
  verbatim; do-not-dispatch-as-is stands. Pinned
  `args="--t 17 --b0 1000000"` is correct *after* hardening.
- **Hardening spec sufficient**: `--t {17,18,19}` default
  None = all (back-compat), filter FIELDS, `rows=` = selected
  count (both the per-field `_t17_summary` and final
  `_summary rows=` must reflect selection — spec says summary
  `rows=`, author should apply to the final line; acceptance
  mutation check t=17-only catches leakage); flushed
  PROGRESS start + ≥ every 60 s inside `ideals()` both
  scripts (signatures differ — `ideals(t,b0)` vs
  `ideals(fld,b0)` — spec is generic enough); RESULT formats
  byte-identical; self-test + `--help` + small-B0 smokes
  (`--t 15 --b0-15 2000`, `--t 17 --b0 2000`) + mutation
  check; one commit, exactly the two scripts, split-out
  fallback (progress-only t15, t17 blocked) stated. No
  cap/B0/RESULT-field change. One gap, non-blocking: spec
  does not state `--self-test` behaviour under `--t`
  (recommend: self-test always all-fields, `--t` ignored or
  rejected there — author picks, reviewer checks).
- **Acceptance**: header kind/target/args/head verbatim,
  summary RESULT + whole-tuple scoring, `certified=0
  delta_paid=0 grh=1`, EXIT:0, missing RESULT = failure,
  EXIT:124 + PROGRESS rate = stop/reprice, banked dirs named,
  pre-registered readings match delta_next (t15 margin ≥0
  prices pairing, crossing ~8.6e6 Jason's; t17 ~-10/-22
  readings; t16 calibration only; `poitou_owed=1`): exact.
  Minor: t15/t17 summaries alone do not carry
  (A, B_taper, W_all, ceiling) — those are on the preceding
  mode RESULT lines; acceptance should read "summary +
  mode RESULT lines scored whole" (banking is verbatim
  whole-log, so nothing is lost in practice).
- **Residual kind=sage risk, correctly priced in §7**: no
  banked `kind: sage` slot.log exists in `drafts/banked_*/`
  (32 gp only, checked this lane), so sage-env numpy/gp and
  micromamba install time inside timeout_minutes=30 (inner
  900 s wraps activation; install/cache outside inner) are
  first-use at slot (i); ModuleNotFound/no-gp there is
  void-not-retry without Jason, and t15-first ordering means
  t17/t16 never pay that discovery cost. Acceptable as
  pinned; do not flip kinds mid-sequence without the ledger
  evidence §7 requires (scoped per G2).

## What main may do now

Dispatch Actions 2–3 (A3, then A1×12) and Steps 4–5 (A4, A2)
from the fixed sheet verbatim after Action 1 (widened per
G1). A5 launch waits on the G1 fold; A6 slot (i) waits on
the §7 hardening commit + G2 rationale correction (commands
unchanged). Caps frozen; cap/B0/retry/mass-queue raises
remain Jason's, correctly not sequenced.

RESULT swarm117_dispatch_fixed_review verdict=not_main_ready_verbatim_A3A1A4A2_ready_A5_G1fold_A6_pins_sound order=A3_A1_A4_A2_A5_A6_stands census_now=57 F1=pilot_fixes_fold_exact_but_fixes2_B1B5_uncited_predates_fixed_step6_stale_60s_vs_15s_quarter_argv_vs_q0to3 F2=exact F3=pin_sheet_executable_t17_no_t_verified F4=exact F5=exact F6=exact A6_pins=t15_t16_args_exact_t17_args_correct_after_hardening kind_sage=pin_correct_rationale_G2_t17_numpy_free_GP_BIN_empty_under_sage_gp_via_which hardening=sufficient_one_commit_two_scripts delta_paid=0 closes=0 dispatched=0 lean_run=0 gha_run=0 git_write=0 EXIT:0

## Friction footer

- Trouble: F1 recurred at 2-minute scale — fixes2 landed
  between lane54's reading and writing and its Action 1
  (newer-than-sheet only) structurally cannot catch a sheet
  older than itself that it missed. Rule: Action 1
  cite-or-exclude covers every A-item-stem sheet on disk
  regardless of age, and a sequencing sheet re-lists as its
  last act before RESULT. Measure: zero order sheets whose
  Step literals are superseded by an uncited sheet with an
  earlier mtime.
- Trouble: §7's pin was right but its artefact rationale was
  written from the t15 script and generalised to t17
  (numpy) and from the workflow's export line without
  tracing which shell it runs in (GP_BIN). Rule: pin-sheet
  rationale claims are per-artefact (grep each target's
  imports; trace env vars to the shell that sets them), not
  per-family. Measure: zero pin sheets with an import/env
  claim false for any pinned target.
- Guessed: nothing load-bearing. Not verified: remote head /
  in-flight runs (no gh this lane), sage-env contents and
  install time (first A6 slot is the proof, priced in §7),
  post-fixed sheets beyond RESULT level.
