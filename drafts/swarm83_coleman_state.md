# swarm83 8/10 — Coleman t8 Gate1 / generator state

Scope ONLY this file. NO Lean/git/heavy/dispatch; generator not run,
nothing applied. Tree measured read-only 2026-12-21 ~09:00 PST
(sha256sum/wc/grep/sed only). No-git scope: current head sha not
re-derived here; latest sheets cite heads `6034bfd` (`now_coleman.md`)
→ `4c906cc` (`next_coleman.md`) → `a29a759` (`then_coleman.md`), all
still quoting the same t8 blocker. The verdict below is tree-measured,
so it holds whatever the head label is.

## Verdict: Gate1 NOT applied; generator/picks untouched

Ceiling unchanged: "both halves landed, promotion owed"; Stage-1
exports=4 (C7/C13/C19/t8), promotions/true-Ann=0, Coleman-closed=0,
H2 open. Gate=alpha0-unit/c_e discharged on alpha0-unit disjunct only
(`alpha0_hol_mod3=1`; c_e not computed/not needed; j0 unused/
insufficient; P0 necessary-not-sufficient). No % bump for Gate1.

Gate1 here = swarm79 Gate 1 / swarm80 Fix A+B: exact source-text
fixes to the two `.md` sources ONLY. It is not the generator labels
patch (Gate 2) and not the 11 main picks (Gate 5).

## Measured state (byte-identical to swarm81 §0/§3 pre-gate)

- `drafts/coleman_t8_labels_fill.md`: 104 lines, sha256
  `47f5729b7e6abb248e7f07d267d3d19e563ac7d5b4d81a970433a43c11893360`
  (= swarm81 pre-gate). Defect present L36:
  `kerSigmaDim=0 sigmaD0_nonzero=1` cited to the verify log.
- `drafts/coleman_t8_gen_labels_patch.md`: 164 lines, sha256
  `fbfca29f2b1749599c792b546767de4855e68d84704c6327eb1d849f7ba76e1b`
  (= swarm81 pre-gate). Same defect present L39.
- Gate1 markers absent from both sources: no `stage1_kernel_dim`,
  no `s=3=kerDim`, no `asserted by fused field`. Fix A1–A3 / B1–B4
  (`drafts/swarm80_coleman_gate1.md`, sha256
  `3756132d73d5e8cf5f4954c65578bfc05d969f921709d4c7fe197e4b6876addc`,
  unchanged) have not landed in either source.
- Generator `drafts/gen_t8_promotion.py`: 668 lines, sha256
  `5acbd8f167f03a347460cc616692337ed0614ffda7c101d78a8ab6c6c710117b`
  — exactly the swarm78/79/80/81 pin. No drift, so Gate 2 hunks
  remain applicable as issued once Gate1 lands.
- `FACTUAL_LABEL_LINES` absent from generator: Gate 2 labels patch
  NOT applied (correctly — it must not precede Gate1).
- Picks: 11/11 still `None` — MAIN_LABELS L151–156
  (L1/L3/S1a/S1b/S1c/shape) + MAIN_DECISIONS L159–163
  (b1_b2_disposition/fused_field_name_statement/p0_gate_field_name/
  build_mechanism/lead_spec_source). Fused emit refusal intact;
  `drafts/h2_coleman_t8_promotion.lean` absent. Swarm must not fill
  any pick (exact main text owed, Gate 5).
- Finite layer `drafts/h2_coleman_t8_finite.lean` sha256
  `ba005bcd598581aa12cfbada8dbb5d255eb80e398e8753b0d4661e574ce23a78`,
  EXIT:0 previously — finite-only, not promotion; self-stales on any
  header change (Gate 3 regen re-owes Check A at new sha, Gate 4).

So nothing in the t8 promotion chain has moved since swarm79's
"READY for main to start at Gate 1; NOT ready to open slot" —
swarm80 supplied exact text, swarm81 apply order (step 2, after R4b
card), swarm82 queue v3 slot 7 still "Gate 1 fixes ready, not
applied", and the tree confirms it.

## Next gate

**Gate1 itself, main-owned, one pass:** apply swarm80 A1–A3 then
B1–B4 to the two `.md` sources (generator untouched, sha pin above
must survive). Exit checklist (swarm80, verbatim in substance):
`grep -rn "kerSigmaDim=0 sigmaD0_nonzero=1" drafts/coleman_t8_*.md`
returns nothing (split citation: verifier fields → verify log,
preflight kerSigmaDim/sigmaD0_nonzero → prod log L6); emitted block
23 factual lines max 65 with `stage1_kernel_dim=13 (!= Selmer
kerDim=3)`, `s=3=kerDim`, gate parenthetical adjacent to
`gate=alpha0-unit/c_e`; record both new `.md` shas. Any old-string
not found exactly once = STOP, reconcile, never force/re-pin.

Then, strict order (swarm79, 22→23 line update from swarm80):
Gate 2 re-verify generator sha same slot (drift=STOP) → apply labels
patch (23-line `FACTUAL_LABEL_LINES`, 11 `None` unchanged) → Gate 3
regen finite layer + `--check` byte-identical, new sha recorded →
Gate 4 Check A serialized Lean EXIT:0 at NEW sha → Gate 5 land 11
main picks exact text (draftable in parallel now, landing blocked
on Gate 4) → Gate 6 fused emission → Gate 7 step-5 EXIT:0 + axioms
⊆ {propext, Classical.choice, Quot.sound} + binding mutations.
Only then "true-Ann-on-the-slice" quotable with labels whole;
"curve closed" additionally needs bridge/LTS wiring. Slot does NOT
open on Gate1/2. Parallel lane gate (separate): Sage-on-GHA t8 smoke
still unrun (`grep -c sage` workflow = 0 per `next/then_coleman.md`)
— venue proof only, does not substitute for Gate1.

Do-not: fill picks in swarm, run generator to "pre-check", apply
Gate 2 before Gate1, quote Stage-1/finite layer as promotion, j0
gate, cap/N escalation, LTS upload from Coleman alone.

FOLD: Coleman t8 Gate1 NOT applied at measured tree (both .md sources byte-identical to swarm81 pre-gate shas 47f5729b/fbfca29f, defect kerSigmaDim/sigmaD0_nonzero still at labels_fill:36 + gen_labels_patch:39, no Gate1 markers); generator gen_t8_promotion.py 668 lines sha 5acbd8f1…117b = pin, FACTUAL_LABEL_LINES absent, 11/11 picks None, promotion .lean absent, counts Stage-1=4/promotions=0/closed=0; next gate = main applies swarm80 Fix A+B (exit: split-citation grep empty, 23 lines max65, new .md shas recorded, generator sha unchanged), then Gate2 labels patch → regen --check → Check A at new sha → Gate5 picks; slot stays closed until Gate7.
Friction: t8 chain has been "ready to start Gate1" since swarm79 with exact text (swarm80) and apply order (swarm81) both landed, yet three further swarms re-staffed Coleman state/queue sheets while the two-file main apply sat unexecuted — prep:gate failure again, now measured byte-identical across swarm79→83. Rule (smallest fix, re-apply now_coleman expiry): Coleman lane returned UNSTAFFED until a gate artefact lands (Gate1 post-shas / Gate2 patched-generator sha / smoke slot.log) or dated STOP in STATUS; main-held applies get one execute-trigger, freed slots to leapfrog lanes same swarm. Measure next swarm: ≥1 Coleman gate artefact, 0 new Coleman state sheets; keep/prune rule on that count.
