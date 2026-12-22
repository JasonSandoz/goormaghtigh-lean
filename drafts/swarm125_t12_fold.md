# swarm125 t12 fold applied — dispatch spec (swarm123 B2/B7)

Date: 2026-12-22. FAST fold only: no full run/GHA/git/Lean.
H2 OPEN, span 5/7 gap 2, GRH=1, `delta_paid=0`, `closes=0`,
caps frozen. Edited `drafts/swarm117_t12_dispatch_spec.md`
sha256 `381fcb7b8ef2372ad000be9ee89736955d4fd1f85db0f81114eb72b4fb9458f1`
(was `2ab3c144…b9e1b7e5`, 383→613 lines).

## Verdict first

**Fold text applied: B2 and B7 cleared. `fold_ok` still 0**
overall — B1 main signature (incl. E1/E2 accept-or-alternate)
and B3 E1 wrapper remain, plus the swarm124 legacy-field R3
decision. Do not dispatch yet. Nothing here signs anything:
spec header + RESULT token now carry `signed=0` explicitly.

## What was applied (verbatim extraction, not retyped)

- §5 replaced wholesale with `swarm117_t12_ratify_fixed.md`
  R1–R8 exact text (so R7 always-sharded P3b, R8
  `block_size=8192`, and the corrected R1/R3/R5/R6 ride with
  it), then `swarm117_t12_f5_fixed.md` R9/R10 exact text
  appended (E1 backstop-450 / E2 peak-10 as-written forms).
- Consequential edits: R3 amendment (`elapsed_s`,`overrun_s`
  in both P1–P3 and P4 lists), §5 preamble R9–R10 clause,
  §1 item 4 exact R1–R10 sentence, §2 "(Ratified as §5 R7.)"
  + R10 verifier append, §4 start-deadline/backstop bullet,
  "(Ratified as §5 R8.)", voluntary-early-stop +
  `stop=deadline`/`stop=backstop_kill` append, §6 HIT record
  gains `candidate_ref` + R10/H1/H2 reference, §6 two-types
  unverified append, RESULT token ratification segment
  replaced + R9/R10 segments appended +
  `H1_H2_folded=1 nitsD_applied=1 signed=0`.
- **H1/H2** verbatim from sign-off package §C as §5 clauses
  after R10 (coords/e_type presence iff coords stage reached;
  verifier computational inputs `u,v,candidate_ref`,sha256
  only, rest pass-through).
- **Nits D** all four: (i) R10 `overrun_s` parenthetical now
  "normally 0 … formula governs at the boundary"; (ii)
  `wrapper_kill` field pinned `lane` (value = shard id for
  P4, no separate `shard` field; segment identity likewise);
  (iii) V2 no-spawn qualifier recorded N/A under E2, carry
  instruction if V2 chosen; (iv) §4 no-edit noted with reason.
- Canonical sign line pinned in §5 (swarm124 friction):
  `t12 sign-off: R1-R10 as written E1 backstop450 accepted E2
  peak10 accepted H1/H2 folded nits-D applied signed:<main>
  <date/time>` — placeholders deliberately in the exact form
  the pilot's substring gate refuses, so a verbatim copy
  cannot run. Decline path (pure-A/V2 text+token swaps)
  stated beside it.

Grep-verified post-fold: `**R7/**R8/**R9/**R10/**H1/**H2`
all present; `elapsed_s`/`overrun_s` in R3×2+R9+R10;
`normally 0`, `wrapper_kill`, `wrapper_unverified`,
`candidate_ref`, `also_refs`, `reject_reason`, `nits-D`,
`signed=0` present; no "300s hard cap" wording left.

## fold_ok assessment (against swarm123 B1–B7 + swarm124)

- B1 unsigned: **open, main** (gate now content-checks per
  swarm124; sign line canonical above; E1/E2 decision is the
  signature's content — declining either means pure-A/V2
  swaps before signing, not after).
- B2 dispatch fold unapplied: **cleared** (this lane).
- B3 no E1 wrapper: **open** — no t12 wrapper script exists
  (grep `wrapper_kill` in drafts/*.py/*.sh = 0); process-group
  450s kill + exact `wrapper_kill`, verifier hard-300s +
  `wrapper_unverified` still to build/dry-test on self-test.
- B4/B5/B6 pilot fields/flush/qr_mask(0): patched swarm124,
  self-test EXIT:0; new RESULT/HIT fields code-inspected
  only, first real segment still unexercised. Residual:
  legacy non-R3 RESULT fields retained
  (`skips_prefix/total,assigned_total,raw_total`) — R3
  exhaustiveness now normative in spec, so main must either
  order their removal or record a P2-alone waiver; silently
  dispatching would violate R3 as folded.
- B7 nits D absent: **cleared** (above).

`fold_ok=1` requires: main signs (E1/E2 or alternates) +
wrapper built/dry-tested + legacy-field decision + re-run
swarm123 grep audit. Until then P2 dispatch stays gated.

RESULT swarm125_t12_fold spec=drafts/swarm117_t12_dispatch_spec.md spec_sha256=381fcb7b8ef2372ad000be9ee89736955d4fd1f85db0f81114eb72b4fb9458f1 B2=cleared_R1_R8_replacement_R9_R10_appended_R3_elapsed_overrun_sec1_sec2_sec4_sec6_RESULT_token B7=cleared_nitsD_normally0_lane_pinned_V2_NA_sec4_noedit H1_H2=verbatim_sec5_candidate_ref_in_sec6_HIT sign_line=canonical_pinned_placeholder_refused_by_pilot fold_text_ok=1 fold_ok=0 blockers=B1_signature_E1E2_main,B3_no_E1_wrapper,B5residual_legacy_nonR3_fields_removal_or_waiver signed=0 dispatched=0 span=5/7 gap=2 GRH=1 delta_paid=0 closes=0 full_run=0 EXIT:0

## Friction footer

- Slowed by: fold surface still spans ratify_fixed +
  f5_fixed + sign-off package; mitigated by extracting the
  quoted §5/R9-R10 blocks programmatically instead of
  retyping 230 lines (assert-counted string edits for the
  rest), so transcription drift is near zero.
- Guessed: applying full R1–R8 replacement (sign-off §F)
  rather than R7–R10 alone onto stale R1–R6 — R9's R3
  amendment and §1 item 4 presuppose the corrected text;
  flagged here so main can see scope. H1/H2 placed in §5
  after R10 (no source pins location) + §6 cross-reference.
  Canonical sign line uses `backstop450`/`peak10` tokens
  matching sign-off §G wording; pilot only checks
  R1-R10/E1/E2/H1/H2/nits-D/signed:, so this is safe.
- Rule that would help: fold lanes extract quoted normative
  blocks by script with assert counts, never retype; and a
  spec claiming `signed=0` in its RESULT token until main
  signs prevents fold-applied being misread as ratified.
