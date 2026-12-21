# swarm81 5/10 — main apply order for swarm80 sheets (nothing applied here)

2026-12-21 ~08:52 PST. Scope ONLY this file. NO Lean/git/heavy/dispatch;
nothing below is applied by this agent. This is the order main should
follow, with a sha gate before and after every step. A gate mismatch =
STOP that step, reconcile, re-record — never force, never re-pin silently.
Nothing committed/pushed/submitted without Jason approval for that push;
applying a sheet locally is not dispatch, and no step below authorises a
launch/slot (each keeps its own gate in its source sheet).

Sheets in scope (6): delta diff, R4b card, W1 edits, Coleman Gate1,
t15B wrapper install, phi H1–H9. Out of scope (other slots/main):
pronic edits, status fold, GHA new runs, Yuan Y5/Y6 — interlocks only.

## 0. Freeze first: sha audit at writing (re-run before step 1)

Source sheets (if any differs, you are not applying the audited text):
- `swarm80_delta_patch.md`     `7d0e3e7a041daa6cf037d99cad54ac83fa2698f638d9105c3052dbd07d457d40`
- `swarm80_r4b_card_fix.md`    `854ca61808c5c6856f3a754663411d680701ab08366ec6a6b859e45355a53762`
- `swarm80_w1_edits.md`        `ef548a92027c4766f2072b497dfc91074d285f5c3ba0a860ca1466f43c04f860`
- `swarm80_coleman_gate1.md`   `3756132d73d5e8cf5f4954c65578bfc05d969f921709d4c7fe197e4b6876addc`
- `swarm80_t15b_wrapper.py`    `e7f2b92ef6734961b34d0b046f501d15ca33d5e4a8347f9c8842e093cce83e3f`
- `swarm80_phi_gen_patch.md`   `9aa812f3f3c8b6bc52e7dde62a580934d48203eb4f80d16008e916e46dea3b4e`

Targets as found 08:52 PST (two already moved — see steps 4–5):
- `drafts/t9_r4b_launch_exact.md` 104 lines `0e4d253b31b9e6c120bd6e873cfe5d849fc96fb9de4ae95448a7d88e800a42b6` ✓ = sheet baseline
- `drafts/certify_one.gp` `ed07a4fea721608df320d55e592ce222283a21472e1f3232ca6bb16d6fb49df8` ✓
- `drafts/coleman_t8_labels_fill.md` 104 lines `47f5729b7e6abb248e7f07d267d3d19e563ac7d5b4d81a970433a43c11893360`; defect present :36 ✓
- `drafts/coleman_t8_gen_labels_patch.md` 164 lines `fbfca29f2b1749599c792b546767de4855e68d84704c6327eb1d849f7ba76e1b`; defect present :39 ✓
- `drafts/gen_t8_promotion.py` 668 lines `5acbd8f167f03a347460cc616692337ed0614ffda7c101d78a8ab6c6c710117b` ✓ (must NOT change in step 2)
- `drafts/w1_checka_snippet.lean` 319 lines `c8ae53a4e33fe57290144b1643b436a2ce72c708977b2a33430fb99b55a96048` ✓
- `drafts/t15_b_gha_wrapper.py` 356 lines `e7f2b92e…e3f` — ALREADY INSTALLED, byte-identical to swarm80 draft (step 4)
- `drafts/delta_r2_t16_wrapper.py` 337 lines `f03a79460103f439fcd4d9aa29ad9040cf3853a4e187dff0554ca9434def15ea` ✗ ≠ sheet pre-patch `dc03a03a…` 336 lines (step 5, STOP)
- `drafts/gen_phi_bridge.py` 1693 lines `5d2bbc606a530b76e1d00d11ad8a68edf73c898334d5d545c8227527f64dbdf7` ✓
- `drafts/h2_phi_t10_bridge.lean` `e98d6cacc17c4861dc8fc97a39ac1d8c35e1a4db3c210a21dfa0d8224bfda053` ✓ (canonical, never hand-edit)
- `.github/workflows/heavy-slot.yml` 107 lines `08ab809f66b853b51dfda8486c1e9391fdc6aa26fcfb69dfdd4242e1bd605428` ✗ ≠ phi sheet's 93-line anchor state (step 6/H9)

Rollback for every step: keep a byte copy of the pre-step target outside
the repo (or rely on the recorded pre-sha + inverse edit); a step is only
"landed" once its post-sha/verify line is recorded in the fold-in.

## 1. Apply order at a glance

1. R4b card a–e      — prose/card only; unblocks a gate-window launch.
2. Coleman Gate1 A+B — two .md sources only; generator untouched.
3. W1 edits E1–E5    — snippet comments only; no insert, no Check A.
4. t15B wrapper      — verify-only: already installed verbatim.
5. Delta diff        — BLOCKED as written: target drifted; main decision.
6. Phi H1–H9         — last, one implementer, serialized; H9 re-anchored.

Rationale: cheapest/most reversible and launch-unblocking first; the two
steps touching shared dispatch surface (delta wrapper, phi H9 workflow)
last and never bundled blindly into the same push as a probe/dispatch.
Steps 1–3 are mutually independent (disjoint files) and may be done in
any order, but record each post-sha separately — do not batch-verify.

## 2. Step 1 — R4b card (`swarm80_r4b_card_fix.md` a–e)

- Pre-gate: card sha = `0e4d253b…` above; `certify_one.gp` pin
  `ed07a4fe…`; `drafts/pari_20261221_t9_certify_diag2.log` absent.
- Apply: §F consolidated block replaces card lines 52–64 ONCE (not a–d
  as four overlapping patches), plus prose anchors c (48–49), d (29),
  e (13–14, 87–91). Nothing else: cap600, command, authorization,
  acceptance bundle unchanged.
- Verify: extract §F block, `bash -n` and `sh -n` pass; grep card for
  full pin, `memGate=fail`, `set -C`, trap line, pre-registered reading;
  confirm no literal `memGate=pass(>=1024Mi,>=512Mi)` header remains.
  Record NEW card sha in fold-in (sheet gives no post-sha — main's
  recorded sha becomes the pin; next readiness check is sha + meminfo).
- Do NOT launch in this step. Launch still needs fresh gate-B pass at
  launch minute (was failing ~524 MiB at sheet writing), exclusivity
  re-confirm, R4b before t15 B. GHA lane stays blocked.

## 3. Step 2 — Coleman Gate1 (`swarm80_coleman_gate1.md` Fix A + B)

- Pre-gate: both .md shas as §0; generator sha `5acbd8f1…`,
  `FACTUAL_LABEL_LINES` absent, 11 picks still `None` — all must remain
  so after this step (Gate1 edits source text, not the generator).
- Apply: A1–A3 to `coleman_t8_labels_fill.md`, then B1 (incl. L40/L41
  range updates 14–17→15–18, 18–22→19–23), B2 hunk headers, B3 emitted
  lines 11→12, B4 verification line (22→23 factual, max 61→65).
  Order A-then-B so B's table/diff is checked against fixed source.
- Verify: sheet's exit checklist verbatim — esp.
  `grep -rn "kerSigmaDim=0 sigmaD0_nonzero=1" drafts/coleman_t8_*.md`
  returns nothing (split citation only: verifier fields → verify log,
  preflight fields → prod log L6); `stage1_kernel_dim=13 (!= Selmer
  kerDim=3)`, `s=3=kerDim`, gate parenthetical adjacent. Record both
  new .md shas; generator sha re-checked unchanged.
- Stop: any old-string not found exactly once. Gate 2+ is a separate
  step (its exit text updated 22→23); slot does not open on Gate1.
  Counts stay Stage-1=4 / promotions=0 / Coleman-closed=0, no % bump.

## 4. Step 3 — W1 edits (`swarm80_w1_edits.md` E1–E5)

- Pre-gate: snippet sha `c8ae53a4…`, 319 lines. (Target/glue shas in
  sheet; re-verify if main is about to insert — insertion is NOT here.)
- Apply: snippet only, one edit session, suggested order E2–E5 then
  E1a, E1b, E1c, byte-exact strings from sheet §2 (incl. E1b trailing
  blank line, E1c final newline).
- Post-gate (hard): 335 lines, sha256
  `ea9865e0edb724b9b3bca9a65e6a4edfef304624b79585a60afcef50511c7663`;
  `grep -n '^-- ===== INSERT'` = 2 hits (:93, :335) — NOT the naive
  marker grep (4 hits, E1a header); decl count with sheet's corrected
  regex = 16; `grep -c 'bridge_full:'` = 0; zero
  `sorry|axiom|native_decide|admit|^import`. Sha mismatch = investigate
  (E1b blank/E1c newline first), do not just re-pin whatever resulted.
- Do NOT insert the 241-line block into `h2_spectral_bridge_full.lean`
  and do NOT run Check A here: insertion + serialized Lean check +
  memory gate are main's separate step (+243 line shift when it lands).

## 5. Step 4 — t15B wrapper install: ALREADY DONE, verify only

- Found: `drafts/t15_b_gha_wrapper.py` exists, 356 lines, sha
  `e7f2b92e…` = byte-identical to `drafts/swarm80_t15b_wrapper.py`
  (`diff` clean at writing). Do not re-copy/re-install.
- Verify: sha still `e7f2b92e…`; pins inside (driver `5aacec3d…`,
  helper `a5143aeb…`, selmer `ab734961…`) match current files before
  any dispatch; caps toy/calib/tree = 600/600/1800, N=6200, reps 16,32.
- Flag for main: installed copy still carries the draft docstring
  ("DRAFT COPY (swarm80)… Do not run this draft copy directly"). Either
  accept verbatim (sha stays the pin) or amend docstring and record a
  NEW wrapper sha everywhere it is quoted — do not amend silently.
- Never run locally (GHA-only; fails closed on real Sage gp by design).
  Dispatch is separate: Jason-approved push, then dispatch per
  swarm79 §5; B EXIT:0 authorises no leg-H/prod/leg launch.

## 6. Step 5 — Delta diff (`swarm80_delta_patch.md`): STOP, decision owed

- Pre-gate FAILS: sheet expects pre-patch 336 lines
  `dc03a03a04647d757078ee172987fec4988d61948ea7c3f6928593e72e6dcfbb`
  → post 365 lines
  `7db27bcfe77ebd3ba5d122161ee0fc239e9be377ea39e2f77dab15fb39870025`.
  Actual target: 337 lines `f03a7946…`. Someone (main, concurrent)
  already landed a variant: `import os, shutil` + one-line GP resolver
  at :66–67 (`$GP_BIN` > Sage-env gp if exists > PATH gp), `gp_path=`
  in START (:239) — but NOT in CHECK-ONLY (:221), and NO
  `BEGIN-FROZEN-LOG`/`END-FROZEN-LOG` dump (hunks C/B/D absent or
  partial). Script/export pins unchanged (`ac991143…`/`dc65c5c4…`).
- Do NOT apply the swarm80 diff as-is: hunk A will conflict/duplicate,
  and the post-sha gate `7db27bcf…` is unreachable from `f03a7946…`.
- Main picks ONE, records it in fold-in + dispatch card:
  (i) Accept `f03a7946…` as superseding: record deviation from
      swarm79/80 explicitly; acceptance evidence then relies on
      workflow's new `cp drafts/*.log slot-out/` (heavy-slot.yml,
      §0 sha) instead of BEGIN-FROZEN-LOG extraction, and probe
      acceptance must not require `gp_path=` in CHECK-ONLY (or add
      that one line and re-sha). Re-check frozen log absent from
      pushed tree; `--check-only` probe first, per sheet §2.4–5
      adapted to the accepted text.
  (ii) Apply remaining hunks C+B+D (docstring, CHECK-ONLY `gp_path=`,
      frozen-log dump) on top of `f03a7946…` as a fresh mechanically
      generated diff: new pre/post shas recorded, dry-run + compile
      on scratch first, expected line count stated before applying.
      (Preferred if BEGIN-FROZEN-LOG acceptance recipe is to stay
      the scored evidence; (i) is fine only with recipe rewritten.)
- Either way: swap REFUSE ⇒ stop; §2.2 waiver is a separate explicit
  decision + second approved push + re-probe. No workflow/gate/cap edit
  bundled into this step.

## 7. Step 6 — Phi H1–H9 (`swarm80_phi_gen_patch.md`): last, serialized

- Pre-gate: generator `5d2bbc60…` 1693 lines ✓, canonical
  `e98d6cac…` ✓ — re-record both immediately before applying (sheet
  instruction). Workflow anchor STALE: sheet assumes 93 lines
  (lean/gp/python at ll.72/76/80); actual 107 lines `08ab809f…` with
  env/`GP_BIN` export/inner-timeout/`cp drafts/*.log` already added,
  branches still `>>"$LOG" 2>&1; ec=$?` (H9 tee NOT applied).
  Re-anchor H9 to current branch lines before editing; H1–H8 anchors
  are generator-internal and unaffected.
- Apply: ONE implementer, main-serialized, hunks strictly H1→H9
  (H5 segment refactor is the risky one; move text verbatim, keep
  f-strings/brace doubling). Canonical `.lean` never hand-edited.
- Hard gate mid-apply (ladder step 1): after H1–H8, regenerate
  `--shape full` to a temp path; sha MUST equal canonical `e98d6cac…`
  (or re-recorded pre-sha). Mismatch = segment-join drift: fix
  segments, never regenerate canonical to match, do not proceed to
  H9/slots. Then ladder steps 2–4 (other shapes + `--check`, negative
  tests on temp copies only, staged-text audit).
- H9 last within the step, as its own recorded change: tee streaming
  + `ec=${PIPESTATUS[0]}` on lean/gp/python branches, nothing else in
  workflow. Note H9 changes log behaviour for ALL kinds (delta/t15
  probes included) — land it either before their dispatches (and
  re-state their acceptance against streamed logs) or after, not
  mid-flight between probe and slot.
- No slot authorised by applying H1–H9: diag-cheap then
  diag-row4staged are main-only serialized slots, timeout ≥60,
  head + target sha logged (ladder step 5). Diag/cheap/staged passes
  do not substitute for canonical full-shape acceptance.

## 8. Push/dispatch sequencing (after applies, Jason approval each)

Suggested units, each separately approved and sha-quoted in fold-in:
(a) steps 1–3 (.md/snippet only, no dispatch surface);
(b) step 4 verify + step 5 decision text (wrapper shas quoted);
(c) phi H1–H8 (+ generated diag files), H9 workflow separate if
    delta/t15 dispatches are imminent. Probes before slots, always:
    delta `--check-only` probe, then slot; R4b/t15 launches only on
    fresh gate-B/exclusivity, R4b before t15 B, one heavy CAS at a time.

FOLD: apply order R4b card → Coleman Gate1 → W1 E1–E5 → t15B verify-only (already installed e7f2b92e) → delta STOP (target drifted dc03a03a→f03a7946, main picks accept-variant vs C+B+D-on-top) → phi H1–H9 last (full-shape byte-identity gate e98d6cac, H9 re-anchor: workflow 93→107 lines 08ab809f); every step sha-gated, nothing applied by swarm81 5/10, no launch/dispatch authorised.
Friction: two of six targets moved between swarm80 writing (~08:47–08:50) and this sheet (~08:52) — t15 wrapper installed verbatim and delta wrapper variant-landed, workflow also grew — so an apply order written from the sheets alone would have instructed a duplicate install and a conflicting patch. Rule: every apply-order/integration sheet re-shas ALL targets at writing and states found-vs-expected per step, with already-done = verify-only and drifted = STOP+decision, never apply-as-written. Measure: steps 4–5 above; zero duplicate/conflicting applies attempted by main from this sheet.
