# swarm82 8/10 — STATUS.md as-of vs newest evidence (paircheck / t3 false-kill / VOID / new runs)

Date: 2026-12-21 ~08:55–08:57 PST. Scope ONLY this file. NO Lean/git/heavy/dispatch.
Method: STATUS.md head + grep (3322 lines, mtime 2026-12-21 16:27Z = 08:27 PST)
vs drafts/ mtimes/content through 16:56Z. Nothing here is folded by author.

## 1. STATUS.md as-of: stale by one venue-change and ~10 GHA runs

- Top fold = defaults fold, swarm76 9/10, Jason 2026-12-21 08:15 PST
  "Defaults go", picks `1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3`. Below it:
  08:14 fold (bridge69 CHECKED EXIT:0, axioms 51 none/18 propext, t4
  mutations binding, t8 finite EXIT:0, φ t10 split emitted/--check OK but
  Lean UNCHECKED no EXIT, δ_class unbounded, GRH labels unchanged).
  Estimate ~81% unconditional / ~55% LTS-submittable (judgement), H2 OPEN.
  **That headline is still consistent with every newer sheet — no sheet
  moves % or closes anything. Everything operational below it is stale.**
- Grep proof: STATUS.md contains **zero** occurrences of any GHA run id
  (`5084…`/`5085…`), `832c958`, `cabb6b7`, `heavy-slot`, `disc_ok`,
  `89424`. Its world is still: local VM, gate B (MemAvailable ≥1024 MiB +
  SwapFree ≥512 MiB), φ t10 + t9 paircheck ≥2GiB-gated locally, one heavy
  CAS at a time main-held, R4b/t15-B not yet launched, t15 N ceiling
  **still owed from Jason**, HEAD not re-measured (08:14: `d273821`).
- Propagation debt is worse than STATUS alone: plan.md/README.md/
  OBLIGATIONS.md/agents.md (all mtime 16:15Z) contain zero hits for
  "Defaults go"/run ids/paircheck PASS/`832c958`; plan.md head still
  quotes `14cc796` + uncommitted work. The 08:15 defaults fold itself
  was never propagated to the other four .md files.

## 2. Newest evidence STATUS does not know (all labels whole)

Venue/heads (build_status_fold_0855, next_gha_queue2, gate_status_fold_exec):
heavy venue is now GitHub Actions `heavy-slot.yml` (runner 15GiB/~14GiB
avail, Lean v4.34.1/Mathlib d13f23b7, apt pari-gp ≠ local Sage GP 2.17.4,
provenance in log); local balloon 6,443,824 kB, effective ~1.8GiB, gate B
routinely fails locally and is never lowered in-slot. Concurrency is
per kind+target (parallel independent slots; same target serialises) —
superseding STATUS's one-heavy-at-a-time as the GHA-lane rule, while
local Lean-serialized-main-only stands. Heads churned past STATUS:
`68807b0` → `832c958` (parallel concurrency) → `cabb6b7` (env/inner-
timeout/artifact) → `482f1c8` (gate sheet, latest). Sequencing per Jason:
one reduction at a time, R1.H2.R1 leaf H1 = Branch A (y≡0 mod 6) first,
then Branch B (y≡2 mod 18), R2, R3 held; solved leaf → package → LTS.
t15 N ceiling: delegated ("Your choice"), set by main at **6200, cap1800
frozen** — directly superseding STATUS's "still owed, must not be
invented" (delegation must be quoted in the fold, not just the number).

Runs (none in STATUS; acceptance = RESULT+EXIT+verifier same slot):
- Smoke lean `h2_valuation_kill.lean` 50845431550 EXIT:0, peak RSS 2.03GB.
- **t9 paircheck PASS-shaped** 50848701579 (gp, `t9_paircheck_ready.gp`,
  head `832c958…`, EXIT:0, 3s): `RESULT t9_cond1_paircheck v_all_plus=1
  d0_pattern_ok=1 calls=38`, vsigns all +1, dsigns −1 at j=12,13,17,19.
  Labels: v3 + GRH-conditional + kerDim 4/threshold 6/slack 2 +
  kerDimUpper=4 + s=4=kerDim + cond1=0/kerSigmaDim=1 + isoUsed=0 +
  depUsed=0 + clgp order 2 + verifier PASS. Pays σ pairing values only:
  cond1=0 genuine, no cond1→1, no GRH drop, no halving/cond2, % same.
  Earlier 50846501482 (head `68807b0`, GP syntax error, no RESULT,
  EXIT:0) = failure/void, never quoted as pass. **Not yet banked:**
  swarm81_paircheck_fold checklist open, incl. V1 main confirms `832c958`
  contains fix `1a789ab` + script sha vs pin; STATUS still says
  "paircheck ≥2GiB-gated, owed" (×5 places).
- **t3 false kill** 50848709075 (gp, `smallt_t3_probe_ready.gp`, head
  `832c958…`, EXIT:0, 0s): `RESULT t3_field_probe disc=89424 disc_ok=0
  clgp_order=1 fu_count=2 n2=1 n3=2 n23=2`. Formally the pre-registered
  kill branch, but root cause identified (swarm81_t3_kill): bar conflated
  polynomial disc `1430784=2^8·3^5·23` (Lean `discr_g`) with field disc
  `d_K=89424=2^4·3^5·23` (PARI `nf.disc`); ratio 16=4² = index² for basis
  {1,z,z²,z³/2,z⁴/2} — probe printed the *expected* value; 89424 already
  on disk in user_sigma_snippet_audit. Labels: bnfinit GRH-rigorous until
  certify (certify=1 cite = pari_20261219_t3_certify_toy2.log only);
  t3 = rank-1 + p13 Coleman, not Exact-3, threshold 0, slack −1.
- **VOID lean run** 50847253259 — see contradiction §3.1, do not fold yet.
- In flight / dispatched since (build/next_gha/gate sheets): R4b t9 diag
  50850919084 (gp certify_one, `T=9 MODE=diag`, inner cap600 frozen,
  diagnostic only, R4d held, no auto-escalate); t15 B diag 50850926820
  (python wrapper, N=6200, toy/calib/tree 600/600/1800, reps 16,32,
  export DISCARD; GRH-conditional/Stage-1/s=kerDim=5/isoUsed=0; EXIT:4 =
  precision exhaustion, EXIT:0 prices prod Np only); δ t16 Slot V first
  dispatch 50850933151 refused rc99 (missing `--main-agent-held`, void,
  not gate failure).
- **δ Slot V landed** (apply_delta_results_fold, newest): t16 PASS
  50851319589 EXIT:0 0.5s `RESULT t16_valuations rankV=40 kerVdim=16
  permBlock=1 unitValsZero=1 decPinned=1` — s=0 identification exactly
  as pre-registered, pays nothing toward δ_class; t16 stays
  GRH-conditional, kerDim=3/kerDimUpper=5, isoUsed=2, δ_unit=0,
  δ_class unbounded, honest B=8. t15 Slot V 50851564083 success 35s,
  RESULT to be copied verbatim from artefact (not yet in any sheet —
  do not infer); ceiling = pre-registered (0,2)-shave kill, B=7.
  t10 Slot V 50851706711 dispatched cap300, pending, B=5.
  Assembly kill lean check also dispatched/pending (gate sheet).

## 3. Contradictions among the newest sheets — adjudicate before folding

1. **50847253259 identity/status.** swarm81_void_lean_slot (16:52Z gh
   re-check): VOID failed lean slot, Run slot failed ~277s, Upload log
   skipped, 0 artifacts, stuck "Complete job", target **unknown/not
   recoverable**, slot-free FALSE, dispatcher record owed, never
   same-shape retry. But build_status_fold_0855 + next_gha_queue2 +
   gate_status_fold_exec + apply_phi_axioms_card all call the same id
   "φ t10 lean check in flight, timeout 120m". Both cannot fold. If the
   VOID sheet's step timings are right, φ t10 is NOT running and its
   check is still owed whole (STATUS's φ-UNCHECKED line then stands,
   gate wording changes to GHA); if main dispatched it as φ, the
   dispatcher one-liner (kind/target/head/cap) must be recorded and the
   failure folded as φ-attempt-failed-inconclusive. Prior φ attempt
   50845845193 exit 143 SIGTERM (concurrency kill) is inconclusive either
   way — not OOM/syntax evidence.
2. **t3 G2 gate.** swarm81_t3_kill: G2 NOT unlocked by that sheet; main
   must fold corrected bar + adjudicate retroactive acceptance
   (recommended) vs corrected re-dispatch; no re-dispatch authorised.
   gate_status_fold_exec: "G2 unblocked, not run". next_t3_disc_
   adjudication exists (newer) — main must name which sheet is the
   adjudication of record; folding "unblocked" without the corrected-bar
   sheet breaks pre-registration discipline the kill sheet invokes.
3. **Parallelism rule.** swarm80/81 sheets: three concurrent heavy runs
   = discipline breach vs one-at-a-time; serial_rule proposes agents.md
   text + dispatch log + RECONSTRUCTED backfill for the three 50848…
   runs before quoting numbers. build/next_gha/gate sheets: parallel
   per-target is the landed, intended regime. STATUS/agents.md still
   state the old rule. Fold must state which rule governs GHA lane vs
   local lane, and whether the 16:40Z concurrency was breach or regime.
4. **Three competing fold vehicles, none applied:** swarm80_status_fold
   (swarm78+79, now itself overtaken by run results), build_status_
   fold_0855, gate_status_fold_exec (+ per-slot apply_* cards). STATUS
   mtime predates all three. Pick one vehicle, supersede the others in
   place; stacking a fourth sheet is the friction, not the fix.

## 4. Fold debt list (ordered; main only, same turn as acceptance)

1. Adjudicate §3.1–3.3 on the record (dispatcher record for 50847253259;
   t3 corrected-bar/adjudication sheet of record; GHA-vs-local serial
   rule) — folding before this bakes a contradiction into STATUS.
2. STATUS top fold: venue change local→GHA + balloon + per-target
   concurrency + apt-GP provenance + heads through `482f1c8` (re-measure,
   don't quote sheet heads as current) + Jason sequencing/naming pin
   (bare "H1" banned) + N-ceiling delegation+6200 + smoke run. Explicitly
   supersede STATUS's ≥2GiB local gates for φ/paircheck and
   one-heavy-at-a-time wording where GHA lane differs; keep local gate B.
3. Paircheck: complete swarm81 checklist (V1 head-contains-fix, script
   sha, bank slot.log fresh-dated, verifier same slot), then fold PASS
   with labels whole; strike/replace all five "paircheck owed/≥2GiB"
   lines; record 50846501482 void. Ceiling in-sentence: pairing only.
4. t3: fold false-kill root cause (1430784 vs 89424, ratio 16=index²),
   corrected acceptance bar, retroactive-accept vs re-dispatch decision,
   G2 gate state per §3.2; labels (GRH-rigorous-until-certify) ride.
5. VOID/refused/cancelled ledger in STATUS: 50847253259 (per §3.1),
   50846501482, 50846493139 (t3 cancelled, old concurrency group),
   50845845193 (φ SIGTERM), 50850933151 (rc99 refused) — none silently
   dropped, none quoted as evidence about its target.
6. In-flight table with run ids/caps/ceilings: R4b 50850919084,
   t15 B 50850926820, δ t10 50851706711, assembly kill; each with
   pre-registered outcome tree (EXIT:124/4 meanings, no cap escalation).
7. δ Slot V t16 PASS + t15 RESULT **verbatim from artefact** (fetch
   before folding t15; sheet deliberately leaves it blank) with
   pays-nothing ceilings; replace every "written not run/no log" δ line.
8. Propagate the same fold to plan.md/README.md/OBLIGATIONS.md/agents.md
   same turn (defaults picks, venue, serial rule, δ rows, plan head) —
   currently 0/4 carry even the 08:15 defaults; grep stale phrases
   (14cc796 as head, "paircheck owed", "N ceiling owed", bare "H1",
   dropped GRH/Stage-1/iso labels) and fix hits in the same edit.
9. Supersede-in-place the losing fold vehicles (§3.4) and stale queue
   sheets (swarm79_queue §0 identity assumption, r1h1_gha_queue) so only
   one live queue/status sheet remains quotable.
10. Unchanged, restate in fold so silence isn't read as movement:
    H2 OPEN, ~81%/~55% judgement, δ_class unbounded everywhere, GRH
    labels unchanged, bridge69/t8-finite checked results stand,
    promotions/true-Ann/Coleman-closed still 0, R3 held, nothing
    committed/pushed/submitted without Jason's fresh approval per action
    (pushes that landed 832c958/cabb6b7/482f1c8 need their approval
    basis named in the fold, per build sheet "separately instructed").

## Friction
- Trouble: STATUS went stale not by neglect of results but by a venue
  change (local→GHA) that invalidated its gates/rules/queue in one step,
  while fold *sheets* multiplied (3 vehicles + apply cards) and none
  landed — prep:gate ratio again, now prep:fold. Smallest fixing rule:
  a venue/gate/rule change is not in force until the STATUS top fold
  restating superseded numbers lands same turn; dispatch cards cite the
  fold date they rely on. Measure: STATUS mtime vs newest run id quoted
  in drafts — gap should never exceed one slot.
- Trouble: same run id carried opposite states (VOID-failed-unknown vs
  φ-in-flight) across sheets written minutes apart, because dispatch
  identity lived in chat, not a log. Rule (adopt swarm81_serial_rule):
  dispatcher one-liner (run id/kind/target/head/cap) recorded at
  dispatch in one named log; no sheet quotes a run's target/state
  without citing that line or gh step timings.
- Guessed: nothing. All run ids/RESULTs/labels quoted from named drafts
  sheets (swarm80_gha_new_runs, swarm81_paircheck_fold/t3_kill/void_lean_
  slot/serial_rule, build_status_fold_0855, next_gha_queue2,
  apply_delta_results_fold, gate_status_fold_exec); author ran no
  gh/git/Lean/heavy, so GHA-reported facts are as those sheets report
  them, and t15 Slot V RESULT is flagged missing rather than inferred.

FOLD: STATUS.md top (08:15 defaults, mtime 08:27 PST) is one venue-change and ~10 GHA runs stale — zero run ids/heads/paircheck/t3/VOID in STATUS, defaults unpropagated to plan/README/OBLIGATIONS/agents — while headline (H2 OPEN, ~81%/~55%, δ_class unbounded, GRH unchanged) still holds; fold debt = adjudicate 50847253259 VOID-vs-φ-in-flight + t3 G2 gate + GHA serial rule first, then one STATUS fold (venue/heads/N=6200/paircheck PASS-shaped-unbanked/t3 false-kill disc 89424≠1430784/void ledger/in-flight R4b+t15B+δt10/δ t16 PASS pays-nothing) propagated to all five .md same turn, losing fold vehicles superseded in place.
