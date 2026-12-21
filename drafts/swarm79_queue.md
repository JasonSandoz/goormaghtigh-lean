# swarm79 10/10 — GHA/heavy queue order after run 50847253259 lands

Date: 2026-12-21. Scope ONLY this file. NO Lean/git/heavy CAS/dispatch
run by author; nothing committed/pushed/submitted. Sources: all ten
`drafts/swarm78_*.md` verdicts (incl. `swarm78_fold_prep.md`),
superseding `drafts/r1h1_gha_queue.md` items 1–8 where they conflict
(marked ⚠ below). This sheet orders slots; it authorizes none.

## Binding discipline (every slot, no exceptions)

- **One heavy slot at a time, across lanes**: a GHA `heavy-slot` run,
  a local heavy CAS, and a Lean check are the same lane. Never two
  live; never batch-dispatch (concurrency group `heavy-slot` drops the
  *pending* run — measured: t3 run 50846493139 cancelled). Rule:
  dispatch/launch → watch to completion → download/bank artifact+log →
  fold → re-read gate/queue → next slot. A slot finishing never
  auto-launches its successor.
- **Caps frozen, named per slot below.** Job `timeout_minutes` ≠ slot
  cap; both stated. Expiry/OOM/SIGTERM = recorded result, never
  in-slot extension, N-raise, parisize-shrink, or same-shape retry.
  Any cap/gate change is a fresh pre-registered decision (Jason where
  the slot sheet says so).
- **Local gate B** (Jason defaults 2026-12-21, pick 4 B+D):
  MemAvailable ≥1024 MiB **and** SwapFree ≥512 MiB, read fresh from
  `/proc/meminfo` at launch minute and logged; below either = record
  readings, do not launch, thresholds never lowered in-slot. Lean
  slots additionally: serialized, main-agent only, swarm quiesced.
  GHA slots: local gate B moot on the ~15 GiB runner, but the
  substitution must be recorded in the fold (not silently assumed),
  and runner provenance travels: headSha, apt pari-gp version
  (≠ Sage-env 2.17.4), cap actually in force.
- **Pushed-head rule (GHA)**: target must exist at the pushed head of
  `Goormaghtigh.goormaghtigh_conjecture.R1.H2` with its pinned sha256;
  checkout never sees local files. Every push needs Jason's fresh
  approval for that specific push ("defaults go" is not a licence).
- **Acceptance bundle per slot** = run id/URL (GHA) + banked `slot.log`
  (fresh dated name, never overwrite) with `EXIT:<ec>`, elapsed, peak
  RSS + exact RESULT/verifier in the same slot + same-turn md fold.
  Missing EXIT = interrupted, not PASS; missing RESULT = failure even
  on EXIT:0; RESULT alone is never done. Labels (GRH/Stage-1/iso/
  s=kerDim) ride every quoted number, same sentence.
- **Dispatch record at dispatch time** (fold_prep friction rule): one
  repo line per dispatch — run id, kind, target, headSha, cap — and any
  local fix to a dispatched artefact flagged in that line as "fix
  unpushed, run tests pre-fix head".

## 0. Precondition — land + fold 50847253259 (light, main, same turn)

Execute `swarm78_fold_prep.md` in full before any successor slot:

1. Identity first: run URL/id, workflow `heavy-slot.yml`, kind, target,
   inputs (timeout_minutes, parisize/env), dispatch time, conclusion,
   **headSha as reported by GHA** (expected `68807b0`, the committed
   paircheck pin). Mismatch with expectation = STOP, fold nothing,
   report mismatch. Bank `slot.log` fresh-dated; script sha256 vs pin
   `9641f542…68b54` (drift = VOID branch); record the three unrecorded
   supersessions (cap600 header vs card 300s; gate B+D vs ≥2 GiB
   sheets; ready-script vs generator+F2 path).
2. Exactly one branch: **PASS** (EXIT:0 + exact RESULT + sign patterns
   + verifier PASS same slot ⇒ σ pairing confirmed, t9 cond1=0 genuine;
   pays pairing values only — no cond1→1, no GRH drop, no
   halving/cond2, no curve, H2 OPEN, % ~81%/~55% unchanged, say so) /
   **sign failure** (finding; no constant adaptation, no hopeful
   rerun; fresh sheet) / **VOID** (EXIT:124/OOM/missing RESULT/pin
   drift/cancelled; record EXIT + last HEARTBEAT/STAGE + peak RSS;
   reprice under new sheet, no same-shape retry).
3. **Push question to Jason before quoting the result as settling
   anything**: run tested pre-fix headSha `68807b0`; local paircheck
   fix `1a789ab` is unpushed. Main classifies the diff first.
   Cosmetic/logging-only ⇒ result stands for the mathematics, fold
   records classification+classifier. Constants/signs/template/
   acceptance ⇒ result provisional ("pre-fix headSha, superseded
   script"), and the **rerun at fixed head jumps to slot 1 below**,
   gated on Jason approving the `1a789ab` push. One-line question:
   "push local 1a789ab so GHA tests the fixed script, or hold?"
4. Docs fold order: `STATUS.md` (dated top fold, branch, run id +
   headSha + log name, labels whole, pays/does-not-pay, superseded
   "t9 paircheck gate" clause named, H2 OPEN) → `plan.md` (+
   `h2_plan.md` if live; retire local ≥2 GiB paircheck gate text,
   venue is GHA) → `README.md` (only if it quotes t9 state; sync to
   STATUS wording) → `OBLIGATIONS.md` (expected: checked, no change —
   record that) → `agents.md` (friction rule if landing exposed one)
   → drafts (`r1h1_t9_close.md` authoritative-run pointer,
   `r1h1_gha_queue.md` advanced to this sheet, fold_prep marked
   folded+branch). t9 labels whole in every quote: v3 +
   GRH-conditional + kerDim 4/threshold 6/slack 2 + kerDimUpper=4 +
   s=4=kerDim + cond1=0/kerSigmaDim=1 + isoUsed=0 + depUsed=0 +
   clgp order 2 + verifier PASS; export pin `7158fdee…21944`;
   δ_class ≤ 2 untouched by this run.

## 1. Ordered queue (one heavy slot at a time)

Rank is priority among *eligible* slots: a slot whose gate fails this
window is skipped, keeps its rank, and main proceeds to the next
eligible slot rather than idling — except where a sheet fixes relative
order (R4b before t15 B; pronic stages; Coleman steps), which skipping
never violates.

| # | slot (lane) | readiness after swarm78 | frozen cap / job timeout | gate to start | pass = |
|---|-------------|--------------------------|--------------------------|---------------|--------|
| 1 | t3 field probe requeue (GHA gp) | **READY** — only dispatch-ready slot (`swarm78_t3_dispatch.md`) | cap300s runtime / `timeout_minutes=30` | §0 folded; slot free; target at pushed head sha256 `9bc5314a…3103`; `pari_20261219_t3_field_probe1.log` still absent | EXIT:0 + `RESULT t3_field_probe`, elapsed ≤300, disc=1430784/disc_ok=1, clgp_order=1, fu_count=2, n2=1, manual zk/fu judgements written |
| 2 | R4b t9 diag (LOCAL gp, main-held) ⚠ not GHA | Local card spendable (`swarm78_r4b_dispatch.md`); GHA item-4 form NOT spendable | cap600s, no auto-escalation | Gate B pass at launch minute (fresh readings logged); 4 copy-paste hardening fixes in; differing-discipline condition stated (met) | RESULT + JSON/export + verifier PASS same slot; expiry = recorded timeout, t9 stays GRH-labelled, R4d held until R4b reports |
| 3 | φ t10 bridge re-shape (GHA lean ×2) ⚠ not identical re-dispatch | Blocked on prep (`swarm78_phi_t10_fail.md`: run 50845845193 = external SIGTERM ~228s into lean, inconclusive, not OOM/syntax) | `timeout_minutes≥60` explicit, never ~5 | Prep landed+pushed w/ Jason approval: generator-emitted per-row progress markers, workflow streams via `tee` (+`PIPESTATUS`), row_ok_4 split into own file | Cheap-rows file EXIT:0 in its slot; then row_ok_4 alone EXIT:0; only then axioms scratch + M1–M6 mutations as separate serial slots |
| 4 | δ R2 t16 Slot V (GHA python: probe, then real) ⚠ not as-is | NOT dispatchable until 3 blockers fixed (`swarm78_delta_t16_dispatch.md`) | cap300s in wrapper (+10s grace) / `timeout_minutes=30` each | Patches in same approved push: gp-path fallback (`GP_BIN`/`shutil.which`), frozen log into artifact (`BEGIN/END-FROZEN-LOG` or slot-out copy); wrapper+script+export at pushed head, frozen log absent from pushed tree; swap-floor waiver = explicit main/Jason decision, never silent | Probe: `--check-only --variant-b-jason-approved-20261221` clean (answers runner SwapFree). Real: `--main-agent-held --variant-b-…`, EXIT:0 + stages in order + 40 Vrow len-56 + exact `RESULT t16_valuations rankV=40 kerVdim=16 permBlock=1 unitValsZero=1 decPinned=1`; classify by RESULT values, never wrapper rc |
| 5 | t15 B diag (GHA python via NEW wrapper) ⚠ never direct driver | Blocked on wrapper (`swarm78_t15b_dispatch.md`); B itself settled: N=6200 ceiling, reps16,32, DISCARD | inner toy cap600 → calib cap600 → tree cap1800 (`--gp-timeout 600`) / `timeout_minutes=60` job headroom only | R4b reported (or B-first re-sequencing recorded); gate-B→GHA substitution recorded; wrapper `drafts/t15_b_gha_wrapper.py` written to §4 spec (gp symlink/path fix, pin checks, chain abort, Step-4 L16/L32 extraction into artifact), reviewed, pushed w/ Jason approval; pins at pushed head = card pins | Toy+calib (`y0=16 calib=1`) then tree RESULT/EXIT verbatim + per-rep L16/L32 + DISCARD sha, all quoted "subset-diag reps16,32 export-discarded GRH-conditional s=kerDim=5 isoUsed=0"; no cond2 row. EXIT:4 = precision exhaustion (fresh Jason decision; no N=6400), EXIT:124 = wall-censored, C1/split mandatory |
| 6 | W1 Check A (LOCAL lean, main-only) | Snippet content-complete, not landed (`swarm78_w1_complete.md`); not a GHA slot as queued ⚠ | `timeout 900 lean -j1 -s65536` | Two comment-only fixes pre-insert (delimit insert block; gate-call header), target/glue pins re-verified (`72dc569a…c39c`/`0ca38491…e47b`), gate B PASS at launch minute (failing at audit: ~178 MiB avail), swarm quiesced | Insert at :3028/:3029, EXIT:0 log `check_20261221_assembly_w1_glue.log` w/ wall+peak RSS; then Check B (field/ht6 deletion) → C (axioms scratch ⊆ {propext, Classical.choice, Quot.sound}) → D, each its own serial slot; imports added only on unknown-identifier failure, one per re-check, never wholesale |
| 7 | Pronic apply + checks 1–9 (LOCAL lean series, main-only) | Card exact (`swarm78_pronic_apply.md`); manual edits only, `git apply` forbidden (B1 corrupt) | harness timeouts stand; gate B per check | Pre-state anchors re-confirmed (drift = STOP, no stacked apply); edits may proceed below gate, checks may not | Stage order A extension → A checks → B rename → B checks → bridge copy+check (34 theorems, sha `5c124c4c…2e5`) → C BHV → BHV check → grep-clean + md fold; stop on first check failure; acceptance = RESULT+EXIT:0 log per module in order 1–9 |
| 8 | Coleman t8 promotion (LOCAL series, main-owned) | Slot NOT open (`swarm78_coleman_t8_next.md`); counts stay Stage-1 exports=4, promotions/true-Ann=0, Coleman-closed=0 | per-step; Check A serialized at new sha | §1.1 text fixes at source (verifier clause, `stage1_kernel_dim=13`, `s=3=kerDim`) → target sha `5acbd8f1…117b` re-verified (drift=STOP) → apply labels patch → regen `--check` byte-identical → Check A at NEW sha → all 11 main picks exact text (swarm must not fill) → fused emission → step-5 EXIT:0 + axiom gate + binding mutations | Only then "true-Ann-on-the-slice" quotable w/ labels whole; "curve closed" additionally needs bridge/LTS wiring |
| 9 | Assembly wire-only 6→7→4 lean check; remaining r1h1 item-8 checks | No swarm78 verdict; patch-first, dispatch-second, each separate serial slot | per sheet | Patch applied + pins + gate B / pushed head as lane requires | EXIT:0 log per artefact; closes only that artefact |

Conditional inserts (pre-registered, jump the queue only as stated):

- **Paircheck rerun** (§0.3 substantive-fix branch): slot 1, ahead of
  t3, once Jason approves pushing `1a789ab`; fresh run id vs new
  headSha; same acceptance bundle. Cosmetic branch ⇒ no rerun queued.
- **t3 PASS ⇒ G2 fast Selmer cap900** as its own serial slot after
  slot 1 folds (expected FAIL_ker_above_threshold, kerDim=1, slack=−1
  pre-registered; no Exact-3/Stoll at t3). t3 kill (hK>1, disc/basis
  mismatch, n2≠1) ⇒ no G2 on guessed amb/targets; re-examine first.
- **φ row_ok_4 alone still fails 60 min / blows memory** ⇒ sub-split
  into staged theorems (`irreducible`, `modPoly`, ten `symbolBit`)
  assembled by `simp only`; `native_decide` diagnostic only, never an
  LTS finish. A second silent 143 must at least name the stuck row.
- **δ t16 surprises**: kerVdim>16 = only paying surprise, STOP and
  re-derive before quoting; kerVdim<16/permBlock=0/unitValsZero=0 =
  ambient defect → 56-column fallback; EXIT:124 = cap300 expiry, no
  same-shape retry without new card; REFUSE rc99 pre-log = log name
  unburned, slot stays queued, deferral is correct.
- **t15 B EXIT:0 authorises nothing downstream**: leg-H/prod ceiling
  is Jason-owed *before B returns* (Np=ceil10(L32+83)>6200 iff
  L32≥6118; options hard-ceiling / B-only-ceiling / hold), cap_H/cap_L
  (1800/leg vs combined) unrecorded, assembly-certificate consumption
  owed before any split-tree leg. Put the ceiling question to Jason
  with the B fold at the latest.
- **Local-window swap 1↔2**: if gate B passes at the minute §0 folds,
  main may run R4b (slot 2, perishable local window) before t3
  (slot 1, GHA anytime) — recorded as re-sequencing in the fold, one
  heavy job either way. Defaults order "R4b first" is thereby honoured
  in substance; t3 never runs concurrently to "save time".

## 2. Light work that may proceed between heavy slots (no lane use)

- Wrapper/patch authoring for slots 3–5, 8 (generator markers + tee,
  δ patches, t15 wrapper, Coleman §1.1 fixes) — desk work only; each
  still needs Jason-approved push before its slot can start.
- Pronic manual edits (slot 7) below gate; checks wait for gate B.
- Yuan R1.H1 (`swarm78_yuan_r1h1_outline.md`): **no heavy slot**.
  Y5 audit + Y6 locate/verify in parallel (read-only; decide whether
  Le lemma Y7 is sole XL debt or XL+L), then conditional assembly
  skeleton vs `hle`-shaped Y7. Needs Yuan/He/Le texts (not in repo —
  do not reconstruct from memory); route (c) LTS leaf = Jason
  decision; confirm one-at-a-time sequencing still authorises
  diverting from H2 before staffing Y7. R1.H1 closure does not move
  H2 ~81%/~55%; no H2 queue item discharges any Y-row.
- t9 repair-input staffing (D1/enlarged Γ) only when Jason's
  one-reduction-at-a-time sequencing reaches t9 — not queued here.

## 3. Explicitly NOT queued / forbidden forms (swarm78 kills)

- R4b via GHA as r1h1 item 4 ("exact args copied" — none exist;
  workflow cannot pass `T=9 MODE=diag` or enforce cap600). GHA variant
  only via new wrapper + recorded separate decision (prices runner
  rate, edges toward unauthorised R4c).
- t15 B direct driver dispatch (hardcoded Sage gp path = guaranteed
  `PairingError`; `timeout_minutes=60` alone silently doubles cap to
  3600, `=30` under-runs it). Wrapper or nothing.
- δ t16 unpatched wrapper (gp REFUSE rc99 / swap refusal / evidence
  log dies with runner). Probe-first, always.
- φ t10 identical re-dispatch, any ~5-min job budget, buffered-output
  form. Instrumentation + split first.
- W1 as GHA snippet dispatch or combined Check A+B; pronic via
  `git apply`; Coleman slot opened on paraphrased labels or with any
  of 11 picks filled by swarm.
- Batch dispatch; dispatch of skeleton/TODO targets; OAI-dependent
  spectral bridge until OAI modules are in the workflow; any
  commit/push/submit without Jason's fresh approval for that action;
  R3 spend (held), R4c/e, R6, cap raises — all Jason decisions, none
  taken by this sheet.

## Friction footer

- Trouble: `r1h1_gha_queue.md` read dispatch-ready while 4 of its 8
  items (φ, R4b, t15, δ) were not — venue change local→GHA had
  silently changed gate, cap enforcement, binary paths, and returned
  artefacts, and one slot (φ) burned ~5 min for zero diagnostic bytes
  (buffered log, upload skipped on SIGTERM). Compounded by run
  50847253259 + fix `1a789ab` existing in briefing but in no repo .md.
- Rule: a queued slot is dispatch-ready only when its sheet carries
  the literal dispatch command for the named lane, every prose guard
  is an aborting test in that command, cap and job timeout are stated
  separately, output streams (tee) with progress markers, and the
  dispatch gets its one-line repo record (run id/kind/target/headSha/
  cap, unpushed-fix flag) at dispatch time. Cross-lane moves re-derive
  env/cap/gate/artefact mechanics or are marked blocked — as slots
  2–5, 8 above now are.
- Measure: zero cancelled/REFUSE-for-path/silent-143 slots after this
  sheet; every fold quotes run id + headSha + EXIT + cap-in-force
  without reconstruction. Any dispatch of a ⚠ form is a rule violation
  to log in agents.md.
- Guessed: nothing load-bearing; ordering 1–9 follows r1h1 rank as
  corrected by swarm78 readiness, with the recorded 1↔2 local-window
  swap as the only discretionary move, left to main at the gate
  reading. Runner SwapFree, apt gp behaviour under t15 toy/calib, and
  W1 import needs remain unmeasured until their slots run.
