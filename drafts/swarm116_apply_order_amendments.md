# swarm116 — amended main apply order (exact replacement text)

2026-12-21 ~15:42 PST. Light read-only audit; this note is the only
write. No edits to targets/order, no git writes, no Lean, no
GHA/dispatch. Source: `drafts/swarm116_apply_order_risks.md`
(B1–B4 + 7 minimal amendments) applied to
`drafts/swarm116_main_apply_order.md` steps 0–9. HEAD re-verified
`850d7101c2459149b9d47b394e498366632b617b` (local). H2 OPEN,
closes=0, delta_paid=0. Nothing here applies/dispatches/banks.

## Amendment → step map

| # | Amendment (risks sheet) | Lands in |
|---|---|---|
| B1/1 | Step 5 `Nat.le_or_lt` invalid → `Nat.lt_or_ge`, swapped branches, 18282 B; delete/mark-unverified option (b) | step 5 |
| B2/2 | Q2 accept 6× OAI EXIT:0 + 7 sha OK in `oai.log`, bank both logs, check `slot.log` head | steps 0, 1 |
| 3 | C1 inner900/job60 pinned + RSS/wall reject envelope | step 6 |
| B3/4 | t8 paste :42–214 + py_compile preflight | step 7 |
| B4/5 | Insert 7.5/8.0 commit G + push + `ls-remote` + dedupe; same head-confirm after step-6 push | steps 6, 7.5 |
| 6 | Step 0 dispatch ledger as dedupe instrument | step 0 |
| 7 | Enumerate commit D/F paths exactly; forward-quotes only; mark superseded sheets | steps 5, 9 |

Unchanged from original order (not re-litigated): dedupe map,
steps 2/3/4 diffs and path lists, caps Q2 3600/180, phi 600/30,
Q1 1800/60, Q4 900/30, prec=10/guard=15, Jason flags (cap raises,
contested t18 promotion, prec/guard raise) plus risks-sheet
additions flagged in steps 6/9 below.

## Exact amended order text (paste over steps 0–9)

> 0. **Preflight + dispatch ledger (main-held, before anything):**
>    fetch, confirm remote head (expect `850d7101…`; STOP/re-pin
>    shas if moved — main owns re-pinning, sha set = every sha
>    quoted in this order). Dedupe instrument is a dispatch ledger,
>    NOT `gh run list` alone (list does not expose
>    workflow_dispatch inputs): one row per dispatch — run id,
>    kind, target, head, inner/job caps, all inputs (incl. oai).
>    Seed it from per-run inspection (`gh run list --workflow
>    heavy-slot.yml --limit 50` + inspect candidates) for every
>    target below — bridge, phi common/row0–row9/assembly, C1,
>    t18 scratch, BDDF wrapper, Coleman interface. A
>    running/queued same kind+target = wait, never re-dispatch
>    (concurrency `cancel-in-progress: false` queues a sequential
>    duplicate, it does not cancel). Caps frozen as listed; any
>    raise / same-shape OOM retry = Jason. Always
>    `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`;
>    acceptance needs slot.log EXIT+RSS+head+target (kind=lean
>    emits no RESULT); bank every slot.log verbatim same turn,
>    failures too, plus `oai.log` when oai=true; record dispatch
>    inputs next to each banked log (slot.log alone does not bind
>    inner timeout/job minutes/oai, so cannot prove cap
>    compliance). Tree census/path lists from any sheet are stale
>    on arrival (porcelain count moved 405→408 during the risks
>    audit) — re-derive at execution time, never quote.
> 1. **Dispatch now at `850d7101…`, no commit needed (∥):**
>    - Q2: lean → `h2_spectral_bridge_full.lean`, 3600/180,
>      oai=true. No `repo_deps` piggyback. Accept: target EXIT:0
>      in `slot.log` + **6× `OAI … EXIT:0` + 7 sha256 OK +
>      `oai_rev` pin in `oai.log`** (workflow
>      `heavy-slot.yml:100` builds 6 modules — Cyclic/Cover,
>      Global, Jets, Cyclic/Local, Jets/Valuation, Jets/Algebra,
>      Jets/Cast; 7th sha-checked file `Cyclic/Local.lean` is
>      never built standalone, so 7× OAI EXIT:0 is
>      unsatisfiable); bank BOTH logs; check `slot.log` head
>      explicitly — expect `850d7101…`; if head=H1 instead, Q2/phi
>      file shas are unchanged so the run is still valid (record,
>      do not re-dispatch). Record fields=8 against that log.
>      (Fix the same 7× error in `swarm116_dispatch_queue.md`
>      Q2, or neither sheet will be trusted.)
>    - Q3/U4: lean → phi split 12 targets, 600/30 each,
>      oai=false, cheap-first: common, row2, row3, row6, row9,
>      row0, row1, row7, row8, row5, row4, assembly last.
>      Dispatch in waves (common+rows, bank, then assembly) or
>      record that order is dispatch-order only — 13 parallel
>      dispatches fired at once void the cheap-first attribution.
>      Bind run id → target in the ledger BEFORE downloading the
>      13 same-named `heavy-slot-log` artifacts. Assembly-only
>      ONLY if main first folds external common+row0–row9 green
>      artefacts (run id/EXIT/RSS/head/sha=manifest); else 12/12
>      is the set. Never the un-split shape. Ceiling: t10 φ
>      finite layer; 12/12 then owes axioms scratch + M1–M6.
> 2. **Apply+commit U1 C1** (commit A): unchanged — insert
>    `import Mathlib.Tactic.Ring` as new line 36 of
>    `drafts/theory_c1_coleman.lean` (+1 line only). Paths:
>    `drafts/theory_c1_coleman.lean` only.
> 3. **Build+commit Q1** (commit B): unchanged paths (scratch +
>    source + harness), plus: echo target
>    `cond2_enlarged_t18_axioms_scratch.lean` + expected 81
>    prints in the ledger (retired Q6
>    `cond2_enlarged_axioms_scratch.lean` differs by one infix;
>    a typo runs the retired 77-layer and kind+target dedupe
>    will not catch it); extraction by section with count=81 +
>    name-set equality as the gate (harness grep = 85 hits incl.
>    prose/mutations, not eyeball); commit adds ~2.3 MB
>    (1.15 MB source + scratch copy) — intended.
> 4. **Create+commit Q4** (commit C): unchanged exact paths
>    (wrapper, `drafts/bddf_t14_shards.py`,
>    `drafts/banked_t14_shard0/slot.log`; NOT the other 31
>    `banked_t14_shard*/` dirs — no wildcards). Before step-6
>    dispatch, re-check Q4's pushed imports
>    (`bddf_plateau.py`, `bddf_prime_witness.py`,
>    `t14_selmer_fast_v3.json`) at H1, not only at `850d7101…`.
> 5. **Apply+commit U2 Coleman, dispatch HELD** (commit D) —
>    REPLACES original step 5 (option (a) `Nat.le_or_lt` is
>    INVALID: also non-core in pinned Lean v4.34.1 `Init/`,
>    `swarm116_rcases_fix_spec.md` `prep_fix_a_invalid=1`;
>    option (b) `import Mathlib.Tactic.RCases` is UNVERIFIED to
>    supply the lemma — deleted, do not use without a check).
>    Replace exactly `drafts/ColemanTrueAnnihilator.lean`
>    lines 313–315 only (not 313–316):
>    ```lean
>      rcases Nat.le_or_lt m (tailHorizon p V) with h | h
>      · exact c2.checked m hm h
>      · exact c2.tail_beats m h
>    ```
>    with exactly:
>    ```lean
>      cases Nat.lt_or_ge (tailHorizon p V) m with
>      | inl h => exact c2.tail_beats m h
>      | inr h => exact c2.checked m hm h
>    ```
>    Swapped argument AND branch order; boundary `m = H` routes
>    to `checked`; do not "tidy" back. 428 lines, 18273 → 18282
>    B, zero imports preserved, nothing else byte-changes.
>    Recompute sha. Sha-quote updates: FORWARD dispatch-facing
>    quotes only, files named exactly in commit D; historical
>    audit sheets keep `bea56a38…` as written (provenance).
>    Paths: `drafts/ColemanTrueAnnihilator.lean` + the named
>    forward-quote files, enumerated in the commit message —
>    no open-ended "each file main touches". Applying now is
>    safe; dispatching now is not — step 8 gate governs, any
>    later byte change re-owes the check.
> 6. **Push commits A–D once, record new head H1, confirm
>    `ls-remote` shows H1 as ref head, re-run step-0 dedupe
>    (ledger), then dispatch (∥).** Do not dispatch against a
>    not-yet-visible/old head (targets absent there = EXIT:2 +
>    polluted dedupe). If push is non-fast-forward (another lane
>    pushed since step 0): STOP, rebase, H1 changes, re-owe
>    dedupe + quote-file conflict checks before dispatch.
>    Job-cap arithmetic: `timeout_minutes` covers installs +
>    OAI + inner, so Q1 1800/60, phi 600/30, Q2 3600/180 +
>    6×1800 OAI can be job-killed before the inner cap, leaving
>    truncated `slot.log` with no EXIT line — record the
>    truncation rule BEFORE dispatch (bank truncated log, mark
>    ledger row job-killed, same-shape retry = Jason decision,
>    never silent re-dispatch).
>    - U1: lean → `drafts/theory_c1_coleman.lean`,
>      **inner900 / timeout_minutes=60** (pinned in
>      `swarm116_c1_import_fix_spec.md`, not unpinned). Accept
>      EXIT:0 + head=H1 + sanity envelope wall ~1 s, RSS
>      ~1.7 GB; REJECT fast EXIT:0 at ~0.24 s / ~492 MB
>      (wrong head/target, import not loaded). Bank incl. old
>      EXIT:1 run 50854345325. Statement-only ceiling.
>    - Q1: unchanged (1800/60, oai=false, 81 reports, name-set
>      equal, axioms ⊆ {propext, Classical.choice, Quot.sound},
>      `sorryAx`/`Lean.ofReduceBool` = hard FAIL, predicted
>      63 none/18 propext, ceiling `im_eq_pi2Gamma_enlarged`
>      GRH=1 Stage-1 q_computed=0, 10 parser mutations REJECTED
>      before quoting).
>    - Q4: unchanged (python wrapper, 900/30, oai=false,
>      exactly one, branch precedence D-common/C/A/B, only A
>      prices shards 1..31, bank to
>      `drafts/banked_t14_verify_shard0/slot.log`).
> 7. **Adopt U3 t8 labels** (commit E): paste
>    `drafts/swarm110_coleman_labels_draft.md:42–214` (NOT
>    41–214 — :41 is the ```python fence, closing fence :215;
>    literal 41–214 = Python syntax error) over
>    `drafts/gen_t8_promotion.py:150–164` WITH the L1 pre-edit
>    (unchanged wording); check the L1 coordinate pre-edit
>    against EVERY label referencing D0's centre, not just L1;
>    `labels_missing=0` is presence-only (empty/truncated
>    strings flip it) — main math review of the 11 texts is
>    the gate. Preflight before commit E: `python3 -m
>    py_compile drafts/gen_t8_promotion.py` (main-held) +
>    light re-check quoting `labels_missing=0` + selftest
>    state. Paths enumerated exactly at commit time:
>    `drafts/gen_t8_promotion.py`, `OBLIGATIONS.md` (shared
>    file — rebase/conflict-check against parallel lanes), +
>    rKnown/adoption files NAMED, no "as created". Ceiling:
>    `true_ann=0`, promotions=0, t8 not closed.
> 7.5. **Commit G + push + head-confirm + dedupe (NEW — B4):**
>    implement step-8 B first (replace the existing
>    `emit_fused()` refusal stub at `gen_t8_promotion.py:543`
>    — replace-stub, not create; FORBIDDEN-scan scope pinned
>    naming which export artefacts are inputs at which shas,
>    fused field + two package terms named), commit G with
>    exact paths (fused emission + any interface byte change),
>    push, record head H2, confirm `ls-remote` = H2, re-run
>    step-0 ledger dedupe. NO step-8 dispatch before this
>    completes — GHA checks the pushed ref, not the tree;
>    dispatching pre-push runs stale bytes (labels still `None`
>    on ref, fused file absent → guard EXIT:2). Pin Coleman
>    Lean inner/job caps here (600/30 is precedent, not
>    frozen) before dispatch, not at dispatch.
> 8. **Coleman sequence, only after 7 + 7.5:** C fused Lean
>    slot + separate interface slot at H2 (own EXIT:0 each,
>    verdicts never folded; interface sha = post-step-5 sha,
>    not `bea56a38…`; if standalone-copy is the build
>    mechanism, require sha-equality or recorded diff between
>    fused copy and interface file at dispatch — interface
>    EXIT:0 must bind the bytes the fused slot consumed;
>    prec=10/guard=15 frozen) → D axioms scratch + 10
>    mutations → E docs/ceiling same turn. No CAS re-export
>    authorised (label text changes + no re-export = fused
>    emission may embed stale row semantics; FORBIDDEN-scan
>    pin from 7.5 governs).
> 9. **Fold + docs commit** (commit F): paths ENUMERATED at
>    fold time — banked slot.logs (+ `oai.log`) by exact path,
>    STATUS/plan/README/OBLIGATIONS/agents.md, and swarm116
>    notes by exact path with superseded sheets MARKED
>    superseded (incl. original apply order step 5, dispatch
>    queue Q2 7× line) — never sweep 60+ untracked notes
>    wholesale, that canonises stale instructions. Quote state
>    counts (specced/applied/committed-unrun/run-unbanked/
>    banked) from the step-0 ledger, not memory of 18
>    dispatches (13 + 3 + 2). Then gated next steps only:
>    assembly step 4 (Q2 green + venue; never dispatch step-4
>    before Q2 banks — same kind+target serialises but
>    attribution is lost), BDDF shards 1..31 (Q4 branch A),
>    phi axioms/M1–M6 (12/12). Jason flags: cap raises,
>    contested t18 promotion, prec/guard raise, job-minute
>    arithmetic fixes, any same-shape retry after job-kill
>    truncation, `repo_deps` workflow commit if main wants
>    step-4 venue unblocked in the same push train.

## Amended commit list (delta only)

| Commit | Change vs original |
|---|---|
| D | Coleman diff = `Nat.lt_or_ge` block above; paths = target + named forward-quote files only |
| E | paste :42–214; py_compile preflight; paths named exactly |
| G (new) | `emit_fused()` replace-stub + fused emission + interface byte change, exact paths; push + H2 + dedupe gate before step 8 |
| F | enumerated paths only; superseded sheets marked; counts from ledger |

RESULT swarm116_apply_order_amendments head=850d7101 blockers_fixed=4 amendments=7 amended_steps=0_ledger,1_Q2_6OAI_7sha_oai.log,5_Nat.lt_or_ge_18282B,6_C1_900_60_reject_envelope_lsremote,7_paste42_214_pycompile,7.5_commitG_push_H2_dedupe,9_enumerated_F_ledger_counts unchanged=steps2_3_4_diffs_caps_dedupe_map edits=0 git_writes=0 lean_run=0 gha_run=0 closes=0 H2_open EXIT:0

## Friction footer

- Trouble: original order's step 5/6/7 errors were all
  copy-from-prose (option (a), "unpinned", :41) where the
  emitting source (rcases spec, C1 spec, fence line) said
  otherwise. Rule: amended text cites the source sheet/line for
  every corrected number, as above; main spot-checks citations,
  not prose. Measure: zero acceptance/diff numbers in dispatch
  orders without a source citation.
- Trouble: B4's missing push step is the kind of gap that only
  surfaces at dispatch time under pressure. Rule: every
  dispatch step in an order names its head (H1/H2) and the
  `ls-remote` confirmation preceding it. Measure: dispatches
  against unconfirmed heads = 0.
- Guessed: nothing new — all corrections taken from risks
  sheet; re-measured in-lane: HEAD `850d7101…`, rcases
  replacement block + 18282 B, C1 900/60 + 492 MB reject
  anchor, workflow 6-module loop, label fence :41/:215,
  `emit_fused` stub :543, Coleman :313–315 current bytes.
  Not verified: compilation of replacement, checkout-sha
  pinning, remote head/run state (main-held step 0).
