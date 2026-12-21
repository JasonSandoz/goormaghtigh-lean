# swarm81 10/10 — heavy queue v2 (supersedes swarm79_queue.md)

Date: 2026-12-21. Scope ONLY this file. NO Lean/git/heavy CAS/dispatch
run by author. Nothing committed/pushed/submitted. Sources:
`drafts/swarm79_queue.md`, `drafts/swarm80_gha_new_runs.md` (runs
50848701579 / 50848709075 / 50847253259), swarm80 sheets 2–8/10.
Where this sheet and swarm79 conflict, this sheet wins; caps/gates
below are unchanged from swarm79 unless a change is named as a
Jason decision in §4 — none is taken here.

FOLD: queue v2 = paircheck PASS-shaped-but-unfolded (50848701579,
head-identity gate open), t3 slot spent on disc-mismatch kill branch
(50848709075, no G2), lean run 50847253259 VOID/inconclusive with
slot-free FALSE until it completes and is folded; R4b is next
eligible heavy slot once §0 folds and slot-free holds; one heavy
slot across lanes, caps frozen, Jason decisions in §4.

## 0. Preconditions before ANY next heavy slot (light work, no lane)

All four must hold; a finishing slot never auto-authorises the next.

1. **Slot-free verified, not assumed.** `gh run list` shows zero
   in_progress/queued `heavy-slot` runs at dispatch minute, and no
   local heavy CAS / Lean check is live. The pushed concurrency
   group does NOT serialize across targets (measured 2026-12-21:
   paircheck + t3 dispatched 2s apart, both concurrent with lean
   50847253259 — three heavy runs live). The slot-free listing is
   the only guard; record it in the dispatch record.
2. **VOID lean folded.** Run 50847253259 (kind=lean, headSha
   `68807b049cbd2edd718bb126345652321ff83d59`, Run slot failed
   ~277s, Upload log skipped, 0 artifacts, stuck in Complete job at
   last check) is identified from the dispatcher record
   (kind/target/headSha/cap — target is NOT recoverable from `gh`
   and must not be guessed), folded as VOID/inconclusive, never a
   same-shape retry. If its target was a swarm79 slot 3/6/7/9 lean
   check, reconcile its carded form (prep / timeout / local-only /
   gate B) explicitly in the fold. Pushed workflow lacks
   `if: always()` on Upload log (local file has it): fix rides the
   next Jason-approved push, and **no further GHA lean slot until
   the fix is in the pushed workflow** — a failed lean slot must
   return diagnostic bytes.
3. **Paircheck fold completed (PASS-shaped ≠ folded).** Run
   50848701579 (kind=gp, target `drafts/t9_paircheck_ready.gp`,
   headSha `832c958e58fd7d58674bfa9cc044cea94506be76`, EXIT:0,
   elapsed 3s, `RESULT t9_cond1_paircheck v_all_plus=1
   d0_pattern_ok=1 calls=38`, artifact 1290 B) is the PASS branch's
   RESULT shape, but swarm79 §0 gates still open: (i) main states
   what `832c958` contains — fix `1a789ab` in or not, pushed by
   whose approval — and verifies run script sha256 vs pin
   `9641f542…68b54` or its successor (local file now
   `a479298b…bed5885`; pushed-blob equality is main's check);
   (ii) acceptance bundle banked: `slot.log` fresh-dated, verifier
   PASS same slot, same-turn md fold STATUS→plan→README→
   OBLIGATIONS→agents. Name 50848701579 authoritative and earlier
   50846501482 (head `68807b0`, gp top-level error, no RESULT)
   superseded/void; never quote the earlier EXIT:0. Labels whole
   on any quote: v3 + GRH-conditional + kerDim 4/threshold 6/
   slack 2 + kerDimUpper=4 + s=4=kerDim + cond1=0/kerSigmaDim=1 +
   isoUsed=0 + depUsed=0 + clgp order 2 + verifier PASS. Pays
   pairing values only: no cond1→1, no GRH drop, no halving/cond2,
   H2 OPEN, % unchanged. If `832c958` carries the fix, swarm79
   §0.3 push question and the conditional paircheck-rerun insert
   are discharged — do not re-dispatch. If it does not, the rerun
   insert returns as slot 1 ahead of everything, gated on Jason
   approving the fix push (§4.2).
4. **Dispatch-record debt cleared.** One repo line per dispatch
   (run id / kind / target / headSha / cap / unpushed-fix flag)
   for all three runs above, written before any of their numbers
   are quoted. Henceforth the record is written by the dispatcher
   in the same command sequence as the dispatch, never
   reconstructed.

## 1. Spent / killed slots (do not requeue as-is)

- **t3 field probe: SPENT, kill branch.** Run 50848709075 (kind=gp,
  target `drafts/smallt_t3_probe_ready.gp`, head `832c958…`,
  EXIT:0, elapsed 0s) returned `RESULT t3_field_probe disc=89424
  disc_ok=0 clgp_order=1 fu_count=2 n2=1 n3=2 n23=2 gp=[2,17,3]`
  vs pass bar disc=1430784/disc_ok=1. Ratio exactly 16 — basis/
  index factor vs wrong field/polynomial is main's judgement on a
  fresh sheet, constants are not adapted here. Consequences:
  conditional **G2 fast Selmer cap900 insert is NOT unlocked**
  (deleted from queue, not deferred); no Exact-3/Stoll at t3;
  slot not requeueable as-is. Still owed in fold: manual zk/fu
  judgements; bank log as `pari_20261219_t3_field_probe1.log`
  (absent locally at swarm80 check; never overwrite);
  timeout_minutes input from dispatcher record. Labels:
  bnfinit GRH-rigorous until certify; clgp_order=1/fu_count=2/
  n2=1 quotable only with disc_ok=0 in the same sentence. Next
  t3 step, if any, is a fresh pre-registered sheet explaining
  disc 89424 vs 1430784 before any re-dispatch; it enters the
  queue only through that sheet, at whatever rank main assigns.
- **Paircheck rerun insert: discharged iff §0.3(i) confirms fix
  in `832c958`**; otherwise returns per §0.3. Either way it is
  not a standing queue slot.
- **VOID lean 50847253259: no retry slot exists** until target is
  identified and, if it maps to a queued lean check, that check's
  own prep/gate conditions are met in its carded form (§0.2).

## 2. Ordered queue v2 (one heavy slot at a time, across lanes)

Rank is priority among *eligible* slots: a slot whose gate fails
is skipped for the next eligible slot, except where an intra-lane
order binds (R4b before t15 B; pronic stages; Coleman steps;
φ cheap-rows before row_ok_4). GHA `heavy-slot` run = local heavy
CAS = Lean check = same lane; never two live; never batch-dispatch.
Cycle per slot: dispatch → watch → bank artifact+log → fold →
re-read gate/queue → next slot. Missing EXIT = interrupted, not
PASS; missing RESULT = failure even at EXIT:0 (t3 above is the
worked example of EXIT:0 ≠ pass). Job `timeout_minutes` ≠ slot
cap; both stated per slot. Expiry/OOM/SIGTERM = recorded result,
never silent retry; any cap/gate change is a fresh pre-registered
decision (Jason where §4 says so). Local gate B (Jason defaults
2026-12-21, pick 4 B+D): MemAvailable ≥1024 MiB AND SwapFree
≥512 MiB, fresh readings at launch minute, logged; edits/desk
work may proceed below gate, checks/CAS may not. On GHA (~15 GiB
runner) gate B is moot but runner env (apt gp version ≠ Sage-env
2.17.4), cap in force, and pushed-head pins are recorded instead.
GHA checkout never sees local files: every push needs Jason's
fresh approval for that push.

| # | slot (lane) | readiness after swarm80 | frozen cap / job timeout | gate to start | pass = |
|---|---|---|---|---|---|
| 1 | R4b t9 diag (LOCAL gp, main-held) ⚠ not GHA | Authorization stands (defaults pick 1: `MODE=diag`, cap600, diagnostic only); card fixes exact (`swarm80_r4b_card_fix.md` a–e, gate enforced in code, §F snippet syntax-checked, unexecuted); gate B failing at swarm80 writing (~524 MiB avail) | cap600s, no auto-escalation | §0 folded + slot-free; 5 fixes pasted by main; fresh gate-B pass at launch minute (readings logged, computed verdict, never literal); differing-discipline condition stated | RESULT + JSON/export + verifier PASS same slot; expiry = recorded timeout, t9 stays GRH-labelled, R4d held until R4b reports. GHA form NOT spendable (workflow cannot pass `T=9 MODE=diag` or enforce cap600); GHA variant only via new wrapper + recorded separate decision (§4.3) |
| 2 | φ t10 bridge re-shape (GHA lean ×2) ⚠ not identical re-dispatch | Prep plan apply-ready (`swarm80_phi_gen_patch.md`: --shape/diag variants, staged argmax row, tee streaming; canonical bridge never hand-edited, --shape full byte-identical at sha `e98d6cac…a053`); prior run 50845845193 external SIGTERM ~228s = inconclusive, not OOM/syntax; VOID lean §0.2 may be this slot's kin — reconcile first | `timeout_minutes≥60` explicit, never ~5; per-file lean caps as carded | §0.2 upload `if: always()` fix in pushed workflow; prep landed+pushed w/ Jason approval (§4.2): per-row progress markers, workflow streams via `tee` (+`PIPESTATUS`), row_ok_4 split into own file; slot-free listing | Cheap-rows file EXIT:0 in its slot; then row_ok_4 alone EXIT:0; only then axioms scratch + M1–M6 mutations as separate serial slots |
| 3 | δ R2 t16 Slot V (GHA python: probe, then real) ⚠ not as-is | Apply-ready diff verified on scratch (`swarm80_delta_patch.md`: post-patch sha `7db27bcf…0025`, 365 lines; applied file hashing differently = STOP); wrapper file present locally, install state main's to confirm | cap300s in wrapper (+10s grace) / `timeout_minutes=30` each | Patches in same Jason-approved push (§4.2): gp-path fallback (`GP_BIN`/`shutil.which`), frozen log into artifact; wrapper+script+export at pushed head, frozen log absent from pushed tree; swap-floor waiver = explicit main/Jason decision, never silent (§4.4); honest slack B=8, never nominal 10 | Probe `--check-only --variant-b-jason-approved-20261221` clean first (answers runner SwapFree). Real: EXIT:0 + stages in order + 40 Vrow len-56 + exact `RESULT t16_valuations rankV=40 kerVdim=16 permBlock=1 unitValsZero=1 decPinned=1`; classify by RESULT values, never wrapper rc. EXIT:124 = cap300 expiry, no ambient-defect inference; defect → 56-column fallback per card |
| 4 | t15 B diag (GHA python via wrapper) ⚠ never direct driver | Wrapper authored to spec (`swarm80_t15b_wrapper.py`; `drafts/t15_b_gha_wrapper.py` present locally — main confirms byte-identity/install before dispatch); B settled: N=6200 ceiling, reps16,32, DISCARD; labels whole: GRH-conditional, cond1=1, s=kerDim=5, kerSigmaDim=0, isoUsed=0, kerDimUpper=5, slack=7, Stage-1 subset-diag, not true-Ann, export DISCARD, no cond2/constancy claim | inner toy cap600 → calib cap600 → tree cap1800 (`--gp-timeout 600`) / `timeout_minutes=60` job headroom only, never inner-cap extension | R4b reported (or B-first re-sequencing recorded); gate-B→GHA substitution recorded; wrapper reviewed + pushed w/ Jason approval (§4.2); pins at pushed head = card pins; **Jason N-ceiling decision §4.1 taken before B returns** (put the question before dispatch) | Toy+calib (`y0=16 calib=1`) then tree RESULT/EXIT verbatim + per-rep L16/L32 + DISCARD sha, quoted with labels whole; no cond2 row. EXIT:4 = precision exhaustion (fresh Jason decision; no N=6400), EXIT:124 = wall-censored, C1/split mandatory. B EXIT:0 authorises nothing downstream |
| 5 | W1 Check A (LOCAL lean, main-only) | Edits E1–E5 verified copy-ready, comment-only (`swarm80_w1_edits.md`; snippet sha `c8ae53a4…6048`, target/glue pins re-verified) | `timeout 900 lean -j1 -s65536` | E1–E5 applied verbatim; pins re-verified (`72dc569a…c39c`/`0ca38491…e47b`); gate B PASS at launch minute; swarm quiesced; slot-free | Insert at carded lines, EXIT:0 log `check_20261221_assembly_w1_glue.log` w/ wall+peak RSS; then Check B → C (axioms ⊆ {propext, Classical.choice, Quot.sound}) → D, each its own serial slot; imports added only on unknown-identifier failure, one per re-check, never wholesale |
| 6 | Pronic apply + checks 1–9 (LOCAL lean series, main-only) | Final tick-list (`swarm80_pronic_edits.md`): anchors re-verified, edits GO, checks NO-GO at writing (MemAvailable ≈539 MiB < gate); `git apply` forbidden (B1 corrupt, manual edits only) | harness timeouts stand; gate B per check | Pre-state anchors re-confirmed (drift = STOP, no stacked apply); edits may proceed below gate, checks may not; practically wait for gate then run stages uninterrupted | Stage order A extension → A checks → B rename → B checks → bridge copy+check (34 theorems) → C BHV → BHV check → grep-clean + md fold; stop on first check failure; acceptance = RESULT+EXIT:0 log per module in order 1–9 |
| 7 | Coleman t8 promotion (LOCAL series, main-owned) | Gate 1 exact source-text fixes ready, not applied (`swarm80_coleman_gate1.md`, incl. split citation: verifier fields → verify log, kerSigmaDim/sigmaD0_nonzero → prod log); ceiling "both halves landed, promotion owed", Stage-1 exports=4, promotions/true-Ann=0, Coleman-closed=0; alpha0-unit/c_e gate discharged on alpha0-unit disjunct only | per-step; Check A serialized at new sha | Gate 1 fixes at source → target sha `5acbd8f1…117b` re-verified (drift=STOP) → apply labels patch → regen `--check` byte-identical → Check A at NEW sha → all 11 main picks exact text (swarm must not fill) → fused emission → step-5 EXIT:0 + axiom gate + binding mutations | Only then "true-Ann-on-the-slice" quotable w/ labels whole; "curve closed" additionally needs bridge/LTS wiring |
| 8 | Assembly wire-only 6→7→4 lean check; remaining r1h1 item-8 checks | No swarm80 verdict; patch-first, dispatch-second, each separate serial slot | per sheet | Patch applied + pins + gate B / pushed head as lane requires; slot-free | EXIT:0 log per artefact; closes only that artefact |

Light work between heavy slots (no lane use): swarm80 apply-order
execution by main (delta diff, R4b card, W1 edits, Coleman Gate 1,
t15 wrapper install, φ H1–H9 — sha-gated, `swarm81_apply_order.md`);
pronic manual edits below gate; t3 disc-×16 fresh sheet (desk
only); Yuan R1.H1 audits Y5/Y6 (`swarm80_yuan_y5y6.md`: Y6 target
is the False-form leaf, 484-line proof file absent from this tree
— locate/port, not import; unproved list {Y7 Le, Y6-unverified}
unchanged; no heavy slot; route (c) LTS leaf = Jason decision
§4.5); t9 repair-input staffing only when Jason's route decision
lands. Desk work still needs a Jason-approved push before its
slot can start.

## 3. Forbidden / held (unchanged, restated so v2 is self-contained)

- Batch dispatch; concurrent heavy runs in any lane combination;
  identical re-dispatch of φ t10 or t3 probe; t15 B direct driver
  (hardcoded Sage gp path = guaranteed `PairingError`;
  `timeout_minutes=60` alone silently doubles cap); R4b via GHA
  as-carded; `git apply` of pronic sheet; hand-editing canonical
  φ bridge; quoting paircheck/t3 numbers before §0.3/§0.4 folds;
  quoting 50846501482 EXIT:0 or t3 clgp/fu without disc_ok=0.
- Held pending Jason: R3 spend, R4c/e, R6, any cap raise, any
  gate lowering, longer certify caps (timeouts stand: C13
  EXIT:124 @3600s; t9–t12/t9-quotient @900s), t15 halving fork
  beyond B as carded. Nothing committed/pushed/submitted without
  Jason's fresh approval for that specific action; "Defaults go"
  is not push approval.

## 4. Jason decisions owed (priced, none taken here)

1. **t15 N-ceiling — owed before B returns, ask before dispatch.**
   Leg-H/prod ceiling: Np=ceil10(L32+83)>6200 iff L32≥6118.
   Options: hard ceiling (Np capped at 6200, accept possible
   precision exhaustion) / B-only ceiling (6200 binds B diag only,
   leg-H/prod Np decided on L32 when known) / hold (no leg beyond
   B until re-decided). With it: cap_H/cap_L for any split-tree
   leg, and EXIT:4 handling (no N=6400 without fresh decision).
   Default prepared earlier: B+C (diag + split) — not taken.
2. **Push approvals, per push.** (a) Retrospective clarity on
   head `832c958`: what it contains, whether fix `1a789ab` is in,
   approval of record — determines whether paircheck rerun insert
   is discharged (§0.3). (b) Next push carrying: workflow upload
   `if: always()` fix (+ concurrency-group form if main proposes
   restoring plain `heavy-slot` serialization), φ prep, δ wrapper
   patch, t15 wrapper install. Each push is its own approval;
   no blanket licence.
3. **R4b venue if gate B stays shut locally:** wait for a local
   gate-B window (card as-is, cap600) vs commission GHA variant
   (new wrapper enforcing `T=9 MODE=diag` + cap600, recorded
   separate decision pricing runner env). Default: wait; R4b
   remains slot 1 and blocks t15 B ordering until reported or
   re-sequencing is recorded.
4. **δ t16 swap-floor waiver** if probe shows runner SwapFree
   below floor: waive explicitly (recorded) or hold slot 3.
   Never silent, never folded into wrapper defaults.
5. **Yuan R1.H1 route:** locate/port 484-line R2.H1 proof from
   main/upstream into LTS single-file shape vs route (c) LTS
   leaf; confirm one-at-a-time sequencing still authorises the
   Y5/Y6 audit order. No heavy slot either way until checked
   in-shape.
6. **Standing holds needing explicit release:** R3 spend, R4c/e,
   R6, cap raises (incl. certify caps and t15 caps), mem-gate
   lowering below B, platform RAM/balloon ask (pick 4 D) status.
   Defaults brief prepared earlier (R4b diag, R6 defer, t15 B+C,
   mem gate B+D): R4b/B+D taken, rest not.
7. **t3 disposition:** commission fresh disc-×16 sheet (basis/
   index explanation, possibly corrected polynomial/targets with
   new pre-registered pass bar) or park t3. No G2 spend either
   way until a probe passes its bar.

## Friction footer

- Trouble: swarm79 queue was overtaken within the hour by events
  it half-predicted — paircheck landed PASS-shaped at an
  unrecorded head, t3 spent itself on the kill branch, and the
  run §0 was written around turned out to be a VOID lean slot;
  all three ran concurrently against the one-at-a-time rule, and
  none had a dispatch record. A queue sheet that names expected
  run ids/headShas decays the moment dispatch diverges from it.
- Rule: queue sheets state slots, caps, gates, and branch
  consequences only; run identity lives in same-minute dispatch
  records, and every fold re-derives queue state from records +
  artifacts, not from the previous sheet's expectations. "Ready"
  is always `ready-for-<gate>` with the blocking gate named
  (swarm80 status-fold rule, adopted). Slot-free is a listing,
  not an assumption.
- Measure: next three dispatches each have same-minute repo
  record + slot-free listing; zero windows with ≥2 heavy runs
  live; §0 folds land before slot 1 starts; t15 ceiling question
  put to Jason before t15 B dispatch, not after B returns.
- Guessed: 50847253259 target (not guessed — dispatcher record
  owed); whether `832c958` contains fix `1a789ab`; disc ×16
  meaning; timeout_minutes inputs for the three runs; local
  install/byte-identity state of t15/δ wrappers at writing minute
  (files present, main confirms); gate-B readings quoted are
  swarm80 writing-minute values, re-read at every launch minute.
