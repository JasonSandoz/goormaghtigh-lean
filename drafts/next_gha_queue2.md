# Next GHA queue 2 — H2 keep-going 10/10

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS run
by author. Supersedes `drafts/r1h1_gha_queue.md` dispatch discipline
where they differ (parallel per-target concurrency landed 832c958;
env/inner-timeout inputs + artifact log copy landed cabb6b7).
Sequencing: Jason — one reduction at a time within H2, first leaf
R1.H2.R1.H1 (Branch A, y≡0 mod 6), then R1.H2.R1.H2 (Branch B),
then R2, then R3 (held). Solved leaf → package → Left to Solve.
H2 open, ~81% unconditional / ~55% LTS (judgement, unchanged).

## Landed since queue 1 (do not re-dispatch)

- Smoke lean `h2_valuation_kill.lean` EXIT:0, peak RSS 2.03 GB
  (run 50845431550). Runner 15 GiB / ~14 GiB available.
- t9 paircheck PASS (run 50848701579, fixed script 1a789ab):
  `RESULT t9_cond1_paircheck v_all_plus=1 d0_pattern_ok=1 calls=38`
  EXIT:0. Earlier run 50846501482 was GP syntax-error/no-RESULT =
  failure despite EXIT:0; missing RESULT is always failure.
- t3 probe ran (run 50848709075): clgp_order=1, fu=2, n2=1,
  `disc_ok=0`, disc=89424 vs expected 1430784 (exactly 16×).
  Adjudicate formula factor before any G2 Selmer dispatch.

## Running now (parallel, separate runners, per-target group)

1. φ t10 lean `drafts/h2_phi_t10_bridge.lean`, run 50847253259,
   timeout 120m. Prior attempt 50845845193 exit 143 SIGTERM
   (concurrency kill, inconclusive — not OOM/syntax).
2. R4b t9 certify diag `kind=gp target=drafts/certify_one.gp
   env="T=9 MODE=diag" inner_timeout_seconds=600 timeout=30m`,
   run 50850919084. Cap600 frozen; diagnostic only, GRH label
   unchanged by itself; R4d held until this reports.
3. t15 B subset diag `kind=python target=drafts/t15_b_gha_wrapper.py
   timeout=60m`, run 50850926820. N=6200 ceiling, chain
   toy600→calib600→tree1800, reps 16,32, export DISCARD,
   GRH-conditional/Stage-1 labels ride every number. EXIT:4 =
   precision exhaustion, not cond2 failure. EXIT:0 prices prod
   Np only; prod launch needs its own decision if Np>6200.
4. δ t16 Slot V `kind=python target=drafts/delta_r2_t16_wrapper.py
   args="--variant-b" inner_timeout_seconds=300 timeout=30m`,
   run 50850933151. Expected s=0 = S-unit identification landed,
   pays nothing toward δ_class; paying surprise (kerVdim>16)
   forces δ re-derivation before any quote. Honest B=8
   (kerDimUpper=5, isoUsed=2), not nominal 10.

## Queue next (dispatch as each slot frees; parallel is fine)

Order is priority, not serialisation — independent targets may run
concurrently; same kind+target serialises by concurrency group.

5. φ follow-ups (only on φ EXIT:0): axioms scratch lean slot +
   M1–M6 mutation lean slots (parallel, distinct targets), then
   φ rollout decision for other curves. On φ failure: read
   slot.log tail first; no same-shape retry without a named fix
   (progress markers/tee, split row_ok_4 per swarm78/79 notes).
6. t9 enlarged-Γ repair slot(s): paircheck PASS unblocks D1
   search → enlarged-Γ driver/halving → Coleman p5 (six disks,
   α₀-unit/c_e gate, never j0) → Lean row. Needs script/wrapper
   pushed first; cap and acceptance pre-registered in
   `drafts/r1h1_t9_close.md`. δ_class≤2 still owed after.
7. t15 prod (only after B reports + Np decision): own-Lmax prod
   wrapper, caps frozen at dispatch, C1 split-tree verify form
   only (standalone dedup UNSOUND, swarm74/77 audits).
8. t18 cond2 diag/prod (ungated, s=11, GRH-conditional): leapfrog
   ahead of t16/t17 iso discharge per `drafts/r1h1_t15_t18_close.md`.
   Needs GHA wrapper (gp path symlink pattern from
   `drafts/t15_b_gha_wrapper.py`), pushed before dispatch.
9. t16/t17 cond2 after iso discharge (isoUsed=2 each); δ R2 order
   t16→t15→t10 for Slot V identification slots.
10. Coleman t8 promotion Check B (lean slot) once main picks
    labels L1/L3/S1a–c/shape/B1/B2 are filled
    (`drafts/coleman_t8_labels_fill.md`); then axioms + mutations
    1–6. Template for t6 Stage-1 export (p5, intersection
    dimension first) → t6 promotion. Both t6/t8 unconditional
    (bnfcertify=1, cond2 prod verified).
11. Coleman Stage-1 exports t10 p3 → t12 p5 → t14 p3 → t11 p3
    (Sage not on runner: needs Sage install step in workflow or
    local export + GHA Lean check of emitted finite layer only —
    decide before dispatch, do not burn a slot discovering it).
12. W1 Check A–D lean slots; assembly wire-only fields 6→7→4
    patch then lean check (glue RawSol type mismatch + kill olean
    build first, `drafts/assembly_wire_only_exact.md`).
13. Pronic: hensel rename + quad import + qadic edits + BHV Q≠0
    patch (manual-edit, not git-apply), then lean checks in topo
    order, general-k bridge check after rename lands.
14. t3 G2 Selmer (only after disc factor adjudicated; amb/targets
    from probe dec counts, non-Exact-3 route, threshold 0).
15. Branch B (only after Branch A leaf closes, per sequencing):
    C13/C19 Coleman promotion, δ_class C13≤8, C19 ortho re-export.
    Assets preserved, not staffed as critical path until then.

## Blocked / decision-gated (never dispatch around these)

- R3 spend/submit: held (defaults pick 5). LTS upload only for a
  solved leaf: checked EXIT:0 + axioms ⊆ {propext,
  Classical.choice, Quot.sound} + LTS lint + credits.
- Certify past cliff / longer caps / R4c/e: not authorised.
  R4d only after R4b reports.
- R6 GRH fallback: deferred to δ-exhaustion / pre-R3 trigger.
- OAI-module targets (spectral bridge): not in workflow; local
  only until OAI closure is vendored into the workflow.
- Any target not at pushed head on R1.H2 branch: push first,
  with Jason approval for that push (defaults-go ≠ push licence;
  commit-everything instruction 2026-12-21 covered that push).

## Acceptance discipline (every slot)

- Artifact `slot.log` must carry kind/target/args/env, head sha,
  EXIT:<ec>, elapsed, peak RSS. Missing EXIT or missing RESULT
  (gp/python) = failure/interrupted, never PASS. GP exits 0 on
  syntax error — RESULT line is the gate.
- Caps frozen at dispatch (inner_timeout_seconds is the cap;
  timeout_minutes is job headroom only). Expiry = record, route
  per pre-registered outcome tree, never extend in-slot.
- Labels travel whole: GRH-conditional / Stage-1 / isoUsed /
  kerDimUpper / certify status in every quoted number. Runner
  GP is apt version (logged), ≠ Sage-env 2.17.4.
- Fold result into STATUS/plan/OBLIGATIONS same turn; one live
  queue sheet superseded in place (this file supersedes queue 1).

## Friction footer

- Friction: queue 1's "one dispatch at a time" discipline went
  stale within hours (parallel per-target landed, then env/
  inner-timeout), and two slots were burned learning it
  (t3 cancelled, φ SIGTERM). Rule: queue sheets carry a dated
  "landed since" section and name the concurrency/cap mechanism
  in force at writing; any workflow change supersedes the live
  queue sheet same turn, before the next dispatch.
- Friction: GP EXIT:0 on syntax error + missing RESULT read as
  success in run list. Rule: acceptance grep is RESULT+EXIT in
  slot.log, never the run-list conclusion alone.
- Friction: name collisions (R1.H1 odd/Yuan vs R1.H2.R1.H1
  Branch A vs R3.H1 spectral) mis-staffed two swarm sheets.
  Rule: fully-qualified leaf path in every brief/queue item;
  bare "H1" returned unstaffed.
