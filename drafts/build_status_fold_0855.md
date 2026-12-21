# Build status fold — 2026-12-21 08:55 PST (H2 swarm next 10/10)

Scope ONLY this file. No Lean/git/heavy CAS run by author; nothing
applied, committed, pushed, dispatched, or submitted. Main agent alone
folds this into STATUS.md / plan.md / README.md / OBLIGATIONS.md where
they quote the same state. Sources: parent transcript through
2026-12-21 08:53 PST, `drafts/next_gha_queue2.md`,
`drafts/swarm80_status_fold.md`, `drafts/r1h1_gha_queue.md`.
Labels kept whole; no result promoted beyond its source label.

## Headline

H2 OPEN. Estimate unchanged **~81% unconditional / ~55%
LTS-submittable (judgement, not measurement)**. No H2 reduction or
leaf is solved; nothing is uploadable to Left to Solve yet. Sequencing
per Jason 2026-12-21: one reduction at a time within H2 — first
R1.H2.R1, leaf H1 = Branch A (y≡0 mod 6), then leaf H2 = Branch B
(y≡2 mod 18), then R2, then R3 (held, last slot). Solved leaf →
package (checked EXIT:0, standard axioms only, LTS lint clean,
credits) → Left to Solve. Naming pin: R1.H1 (odd-n, Yuan) and
R3-internal H1 (spectral tail) are different leaves; bare "H1" is
returned unstaffed.

## Build / venue state

- Local VM: 8 GiB nominal, **virtio balloon 6,443,824 kB (~6.15 GiB)**
  held by host; effective ~1.8 GiB. Daemon ~441 MB RSS, no local
  Lean/GP/CAS process. Balloon is host-controlled
  (`virtio_balloon`); not fixable legitimately from inside — do not
  unbind the driver. Local memory gate B+D (MemAvailable ≥1024 MiB +
  SwapFree ≥512 MiB) therefore fails routinely; it remains the local
  gate, never lowered in-slot.
- Heavy venue is now GitHub Actions `heavy-slot.yml`: runner
  15 GiB / ~14 GiB available, Lean v4.34.1 + Mathlib d13f23b7 cache,
  apt `pari-gp` for CAS (version logged per run; ≠ local Sage-env
  GP 2.17.4 — provenance rides the log). Inputs: kind
  (lean|gp|python), target, args, env (KEY=VAL pairs),
  inner_timeout_seconds, timeout_minutes. Artifact `heavy-slot-log`
  (slot.log + copied drafts logs/DISCARD json) uploaded every run.
- Parallelism: concurrency group is per kind+target (832c958), so
  independent slots run concurrently on separate runners; same
  kind+target serialises. Local rule unchanged: Lean serialized
  main-only here, one heavy CAS at a time here. Earlier single-group
  discipline cancelled a pending t3 run (50846493139) and φ attempt
  50845845193 died exit 143 SIGTERM — inconclusive, not OOM/syntax.
- Heads at last parent report: R1.H2 `cabb6b7` (GHA wrappers:
  env/inner-timeout/artifact logs, t15 B wrapper, δ gp fallback,
  swarm sheets), R1.H1 `435e37a` (workflow file only — dispatch
  requires default branch; no H2 work on H1). Prior: d273821
  (2026-12-20 cond2/δ/bridge69), 1bdfe33 workflow, 68807b0
  defaults/finish sheets, 1a789ab paircheck fix, 832c958 parallel
  concurrency. Tree state after cabb6b7 not re-measured here
  (git not run by author).

## Landed since defaults fold (checked artefacts only)

- Smoke lean `h2_valuation_kill.lean` EXIT:0 on GHA
  (run 50845431550), peak RSS 2.03 GB — alone exceeds local
  effective memory; confirms balloon diagnosis.
- **t9 paircheck PASS** (run 50848701579, fixed script 1a789ab):
  `RESULT t9_cond1_paircheck v_all_plus=1 d0_pattern_ok=1 calls=38`,
  EXIT:0. Pays σ pairing values only: t9 cond1=0 genuine
  (kerSigmaDim=1, ker4/thr6/slack2, GRH-conditional), no cond1→1,
  no GRH drop, no halving/cond2 yet. Enlarged-Γ repair is next.
  Earlier run 50846501482: GP syntax errors, no RESULT = failure
  despite EXIT:0. Missing RESULT is always failure; GP exits 0 on
  syntax error; multi-line top-level literals parse-fail — generated
  GP ships per-row assignments / function-wrapped main plus a
  definitions-load toy RESULT before dispatch.
- t3 probe ran (run 50848709075): clgp_order=1, fu=2, n2=1,
  `disc_ok=0`, disc=89424 vs expected 1430784 (exactly 16×).
  Formula-factor adjudication owed before any G2 Selmer dispatch;
  t3 route is rank-1 + p13 Coleman, not Exact-3 (threshold 0,
  expected kerDim=1, slack=−1 pre-registered).
- Defaults authorised by Jason 2026-12-21 08:15 PST:
  `1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3`; t15 N ceiling delegated
  ("Your choice") and set by main at **6200, cap1800 frozen**.
  EXIT:4 at 6200 authorises no rerun/higher N. Defaults are not
  commit/push/submit approval; each push above was separately
  instructed/approved in chat.

## Running at fold time (parallel, separate runners)

1. φ t10 lean `drafts/h2_phi_t10_bridge.lean`, run 50847253259,
   timeout 120m. Split bridge emitted, `--check` PASS; Lean check
   not yet landed. On EXIT:0 → axioms scratch + M1–M6 mutations
   (parallel distinct targets), then rollout decision. On failure:
   read slot.log tail; no same-shape retry without named fix
   (progress markers/tee, split row_ok_4).
2. R4b t9 certify diag, run 50850919084: `kind=gp
   target=drafts/certify_one.gp env="T=9 MODE=diag"
   inner_timeout_seconds=600`. Cap600 frozen, diagnostic only,
   GRH label unchanged by itself, R4d held until this reports,
   R4c/e unauthorised, no auto-escalate. Acceptance = RESULT/EXIT +
   log export + peak RSS + passing-p rate recompute, same slot.
3. t15 B subset diag, run 50850926820:
   `kind=python target=drafts/t15_b_gha_wrapper.py`, N=6200
   ceiling, chain toy600→calib600→tree1800, reps 16,32, export
   DISCARD. Labels whole: GRH-conditional, cond1=1, s=kerDim=5,
   isoUsed=0, Stage-1, not true-Ann. EXIT:4 = precision
   exhaustion, not cond2 failure. EXIT:0 prices prod Np only;
   prod needs its own decision if Np>6200. C1 dedup UNSOUND
   standalone; split-tree/per-class-N verify form only.
4. δ t16 Slot V, run 50850933151:
   `kind=python target=drafts/delta_r2_t16_wrapper.py
   args="--variant-b" inner_timeout_seconds=300`. Expected s=0 =
   S-unit identification landed, pays nothing toward δ_class;
   kerVdim>16 surprise forces δ re-derivation before any quote.
   Honest B=8 (kerDimUpper=5, isoUsed=2), not nominal 10.

## Queue next (priority order; independent targets may parallelise)

5. t9 enlarged-Γ: D1 search → driver/halving → Coleman p5 six
   disks (α₀-unit/c_e gate, never j0) → Lean row; δ_class≤2 owed.
6. t15 prod after B + Np decision; t18 cond2 leapfrog (ungated,
   s=11, GRH-conditional, wrapper first); t16/t17 cond2 after iso
   discharge (isoUsed=2 each); δ R2 order t16→t15→t10.
7. Coleman t8 promotion Check B once main label picks filled
   (L1/L3/S1a–c/shape/B1/B2); template for t6 (p5, intersection
   dimension first). t6/t8 unconditional (bnfcertify=1, cond2 prod
   verified); promotions/true-Ann/Coleman-closed still 0.
8. Coleman Stage-1 exports t10 p3 → t12 p5 → t14 p3 → t11 p3
   (Sage not on runner — decide install step vs local export +
   GHA finite-layer check before dispatch).
9. W1 Checks A–D, assembly wire-only fields 6→7→4, pronic hensel
   rename + BHV Q≠0 + general-k, small-t t3 G2 after disc
   adjudication — each as its own gated slot with pre-registered
   acceptance (EXIT + RESULT/verifier + axioms where Lean).
10. δ_class ≤ slack remains the GRH debt (δ_unit=0 everywhere;
    tightest t9/t12 B=2; Route A/immunity/R1/R5 dead; live
    R2/R4b/R6-deferred). Theory fields B1/B2/C1/C2 undischarged;
    LTS packaging after leaf closure, R3 held.

## Acceptance discipline (every slot, no exceptions)

Run id/URL + banked slot.log with EXIT, elapsed, peak RSS, head
sha + exact RESULT/verifier same slot + same-turn md fold.
Missing EXIT = interrupted, not PASS. Missing RESULT = failure
even on EXIT:0. Caps/gates frozen at dispatch; never extended or
lowered in-slot. GRH/Stage-1/iso/s=kerDim labels ride every quoted
number in the same sentence. "Solved" = checked file EXIT:0 +
axioms ⊆ {propext, Classical.choice, Quot.sound} + LTS lint +
zero labelled debt; a single half (cond2 alone, Coleman alone,
finite layer alone) never counts as closure.

## Friction footer

- Trouble: pipeline repeatedly *looked* stopped to Jason (08:16,
  08:21, 08:53 PST) while agents ran — heavy lane was memory-gated
  and prep sheets accumulated over zero gate artefacts; status
  replies named queued intentions before running evidence.
  Smallest fixing rule: every status reply opens with (a) running
  artefacts by run id/agent scope with last-activity, (b) last
  landed gate artefact with EXIT/RESULT, (c) next dispatch named
  with its gate — never bare reassurance, never "queued" without
  the blocker and its reading. Apply in next swarm briefs; measure
  by whether Jason has to re-ask "are you working".
- Trouble: venue move local→GHA silently superseded disciplines
  (mem gate, cap enforcement, gp path/version, artifact contents,
  concurrency cancellation). Rule: any venue/gate change restates
  superseded numbers in one line in the dispatch card, and the
  first artefact after the change must be a gate log, not a sheet.
- Trouble: bare "H1" staffed three different leaves in one swarm.
  Rule: fully-qualified leaf path (R1.H2.R1.H1 etc.) in every
  brief; bare H1 returned unstaffed.
- Keep/revise/prune: review after next swarm; if GHA slots land
  gate artefacts at parallel rate, prune local-gate queue wording
  from cards (keep gate itself for local lane).
