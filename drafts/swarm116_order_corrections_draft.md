# swarm116 — order corrections draft (exact FIND-REPLACE)

2026-12-21 ~15:46 PST. Light read-only audit; this note is the only
write. No edits to targets/order, no git, no Lean, no GHA/dispatch.
Source: `drafts/swarm116_amended_order_review.md` minimal correction
set 1–6, applied as exact FIND-REPLACE pairs against
`drafts/swarm116_apply_order_amendments.md` (the amended order).
Main applies; nothing here applies/dispatches/banks. H2 OPEN,
closes=0, delta_paid=0.

Anchors re-verified in-lane: workflow loop at
`.github/workflows/heavy-slot.yml:100` lists 7 modules
(`Cyclic/Cover Cyclic/Global Jets Cyclic/Local Jets/Valuation
Jets/Algebra Jets/Cast`), 7 sha lines `:89–95` incl.
`Cyclic/Local.lean`; labels fence `:40`, `MAIN_LABELS = {` `:41`,
`}` `:214`, fence `:215` in `drafts/swarm110_coleman_labels_draft.md`;
`emit_fused` stub `drafts/gen_t8_promotion.py:543`,
`MAIN_LABELS = {` `:150`.

## Correction 1 — step 1: 6× → 7× OAI; delete false rationale; do not touch dispatch_queue Q2

FIND (amendment map):
```
| B2/2 | Q2 accept 6× OAI EXIT:0 + 7 sha OK in `oai.log`, bank both logs, check `slot.log` head | steps 0, 1 |
```
REPLACE:
```
| B2/2 | Q2 accept 7× OAI EXIT:0 + 7 sha OK in `oai.log`, bank both logs, check `slot.log` head (B2 refuted as blocker: workflow builds 7 modules; original 7× was correct) | steps 0, 1 |
```

FIND (step 1 Q2):
```
>      oai=true. No `repo_deps` piggyback. Accept: target EXIT:0
>      in `slot.log` + **6× `OAI … EXIT:0` + 7 sha256 OK +
>      `oai_rev` pin in `oai.log`** (workflow
>      `heavy-slot.yml:100` builds 6 modules — Cyclic/Cover,
>      Global, Jets, Cyclic/Local, Jets/Valuation, Jets/Algebra,
>      Jets/Cast; 7th sha-checked file `Cyclic/Local.lean` is
>      never built standalone, so 7× OAI EXIT:0 is
>      unsatisfiable); bank BOTH logs; check `slot.log` head
```
REPLACE:
```
>      oai=true. No `repo_deps` piggyback. Accept: target EXIT:0
>      in `slot.log` + **7× `OAI … EXIT:0` + 7 sha256 OK +
>      `oai_rev` pin in `oai.log`** (workflow
>      `heavy-slot.yml:100` builds 7 modules — Cyclic/Cover,
>      Cyclic/Global, Jets, Cyclic/Local, Jets/Valuation,
>      Jets/Algebra, Jets/Cast; `Cyclic/Local` IS built
>      standalone, 4th in loop; 7 sha lines `:89–95` cover the
>      same 7 files); bank BOTH logs; check `slot.log` head
```

FIND (step 1 tail — delete, do NOT touch dispatch queue):
```
>      (Fix the same 7× error in `swarm116_dispatch_queue.md`
>      Q2, or neither sheet will be trusted.)
```
REPLACE:
```
>      (`swarm116_dispatch_queue.md` Q2 7× line is CORRECT —
>      do not edit/mark superseded.)
```

FIND (RESULT):
```
1_Q2_6OAI_7sha_oai.log
```
REPLACE:
```
1_Q2_7OAI_7sha_oai.log
```

FIND (friction footer guessed line):
```
  anchor, workflow 6-module loop, label fence :41/:215,
```
REPLACE:
```
  anchor, workflow 7-module loop, label fence :40/:215,
```

## Correction 2 — step 6: 6×1800 → 7×1800 (210 min > Q2 180-min job cap)

FIND:
```
>    OAI + inner, so Q1 1800/60, phi 600/30, Q2 3600/180 +
>    6×1800 OAI can be job-killed before the inner cap, leaving
```
REPLACE:
```
>    OAI + inner, so Q1 1800/60, phi 600/30, Q2 3600/180 +
>    7×1800 OAI (=210 min worst case, alone exceeding Q2's
>    180-min job cap before the 3600 s inner target starts;
>    truncation rule below is load-bearing, any job-minute
>    fix is Jason's) can be job-killed before the inner cap, leaving
```

## Correction 3 — step 7: paste :41–214; in-memory compile / cache cleanup

FIND (amendment map):
```
| B3/4 | t8 paste :42–214 + py_compile preflight | step 7 |
```
REPLACE:
```
| B3/4 | t8 paste :41–214 + py_compile preflight (B3 refuted as blocker: fence :40/:215; :42–214 drops `MAIN_LABELS = {` → IndentationError) | step 7 |
```

FIND (step 7):
```
> 7. **Adopt U3 t8 labels** (commit E): paste
>    `drafts/swarm110_coleman_labels_draft.md:42–214` (NOT
>    41–214 — :41 is the ```python fence, closing fence :215;
>    literal 41–214 = Python syntax error) over
```
REPLACE:
```
> 7. **Adopt U3 t8 labels** (commit E): paste
>    `drafts/swarm110_coleman_labels_draft.md:41–214` (fence
>    :40, `MAIN_LABELS = {` :41, `}` :214, closing fence :215;
>    :42–214 drops the dict head = IndentationError) over
```

FIND (step 7 preflight):
```
>    the gate. Preflight before commit E: `python3 -m
>    py_compile drafts/gen_t8_promotion.py` (main-held) +
```
REPLACE:
```
>    the gate. Preflight before commit E: in-memory
>    `compile()`/`ast.parse` of `drafts/gen_t8_promotion.py`
>    (main-held; if `python3 -m py_compile` is used instead,
>    delete the `__pycache__` it writes before staging —
>    never commit it) +
```

FIND (commit table E):
```
| E | paste :42–214; py_compile preflight; paths named exactly |
```
REPLACE:
```
| E | paste :41–214; in-memory compile preflight (or py_compile + cache cleanup); paths named exactly |
```

FIND (RESULT):
```
7_paste42_214_pycompile
```
REPLACE:
```
7_paste41_214_compile
```

## Correction 4 — step 7.5: name gen file + fused/interface paths in G; verify E labels at H2

FIND (step 7.5):
```
>    fused field + two package terms named), commit G with
>    exact paths (fused emission + any interface byte change),
>    push, record head H2, confirm `ls-remote` = H2, re-run
>    step-0 ledger dedupe. NO step-8 dispatch before this
```
REPLACE:
```
>    fused field + two package terms named), commit G with
>    exact paths NAMED before commit: `drafts/gen_t8_promotion.py`
>    itself (contains the replace-stub implementation — omitting
>    it pushes a fused artefact whose generator on-ref is still
>    the stub), the fused emission file by exact path, and any
>    interface byte-change file by exact path (no deferred
>    "fused emission + any interface byte change"). G stacks on
>    E (E pushed only as G's ancestor): after push, verify E's
>    labels present at H2 (not just `ls-remote` = H2). Push,
>    record head H2, confirm `ls-remote` = H2, re-run
>    step-0 ledger dedupe. NO step-8 dispatch before this
```

FIND (commit table G):
```
| G (new) | `emit_fused()` replace-stub + fused emission + interface byte change, exact paths; push + H2 + dedupe gate before step 8 |
```
REPLACE:
```
| G (new) | `emit_fused()` replace-stub in `drafts/gen_t8_promotion.py` (named) + fused emission file (named) + interface byte change (named); stacks on E, verify E labels at H2; push + H2 + dedupe gate before step 8 |
```

## Correction 5 — step 9: superseded = original step 5 + risks/amendments B2/B3 claims; NOT dispatch-queue Q2

FIND (step 9):
```
>    notes by exact path with superseded sheets MARKED
>    superseded (incl. original apply order step 5, dispatch
>    queue Q2 7× line) — never sweep 60+ untracked notes
```
REPLACE:
```
>    notes by exact path with superseded sheets MARKED
>    superseded (incl. original apply order step 5, and the
>    risks/amendments B2/B3 claims themselves — 6× OAI /
>    paste :42–214; NOT dispatch queue Q2 7× line, which is
>    correct) — never sweep 60+ untracked notes
```

## Correction 6 — keep everything else (no FIND; explicit keep-list)

No replacement. Keep verbatim: B1 `Nat.lt_or_ge` replacement +
428 lines / 18273→18282 B pin (main checks byte count, not eyeball —
blockquote indent is ambiguous on copy; compilation unverified,
dispatch held to step 8); step-0 dispatch ledger (residual:
`--limit 50` seed can miss an older queued same-target run;
per-run inspection fields main-held); `oai.log` banking + `oai_rev`
pin + `slot.log` head check + head=H1-still-valid rule; C1
inner900/job60 + wall ~1 s/RSS ~1.7 GB accept, 0.24 s/492 MB reject
envelope; step 6/7.5 head-confirms (`ls-remote` H1/H2); enumerated
commit F; Jason flags (cap raises incl. job-minute arithmetic,
truncation same-shape retry, `repo_deps`, contested t18 promotion,
prec/guard raise). Residual from review amendment 7: forward-quote
file set for `bea56a38…` still unnamed — main classifies forward vs
historical explicitly at commit D (live quote files:
`swarm116_coleman_fix_decision.md`, `swarm116_coleman_fused_prep.md`,
`swarm116_coleman_interface_check_prep.md`,
`swarm116_dispatch_queue.md`, `swarm116_nat_le_or_lt_adjudicate.md`,
`swarm116_unapplied_fixes.md`).

Also fix RESULT honesty (review friction rule): FIND
```
blockers_fixed=4
```
REPLACE
```
blockers_fixed=2_B1_B4 blockers_refuted=2_B2_B3
```

RESULT swarm116_order_corrections_draft corrections=6 find_replace_pairs=15_all_FIND_verified_verbatim keep_list=correction6 anchors_reverified=workflow_loop7_sha7_fence40_41_214_215_emit_fused543 edits=0 git=0 lean_run=0 gha_run=0 closes=0 H2_open EXIT:0

## Friction footer

- Trouble: two of four "blockers" were miscounts copied sheet-to-sheet
  (7 names called 6; fence one line late), and the amendments' own
  friction footer claimed re-measurement of the wrong numbers. Rule:
  any count/range in an order cites a counted artefact (loop token
  count, `grep -n` fence lines); reviewer recounts from the file,
  never from the sheet. Measure: acceptance counts matching emitting
  code = 100%.
- Trouble: `blockers_fixed=4` was quotable before blocker existence
  was checked. Rule: RESULT lines distinguish blocker-fixed from
  blocker-refuted; refuted restores original text. Measure: zero
  amendments sourced only from an unverified risk claim.
- Guessed: nothing load-bearing. Measured in-lane: workflow loop
  tokens=7 + sha lines=7, fence :40/`MAIN_LABELS` :41/`}` :214/
  fence :215, `emit_fused` :543, `MAIN_LABELS` :150 in gen file.
  Not verified: B1 replacement compilation, remote head/run state
  (main-held step 0), fused/interface exact paths (main names at G).
