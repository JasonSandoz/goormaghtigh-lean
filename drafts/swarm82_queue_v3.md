# swarm82 10/10 — heavy queue v3 (supersedes swarm81_queue_v2.md)

Date: 2026-12-21. Scope ONLY this file. NO Lean/git/heavy CAS/dispatch
run by author. Nothing committed/pushed/submitted. Sources:
`drafts/swarm81_queue_v2.md`, `drafts/swarm81_t3_kill.md`,
`drafts/next_gha_queue2.md`, `drafts/build_status_fold_0855.md`,
`drafts/swarm82_head_audit.md` (head range `832c958..29fb214`, still
DRAFT/filling at writing). Where this sheet and v2 / next_gha_queue2
conflict, this sheet wins for queue order and slot discipline; caps
and gates are unchanged unless a change is named below as already
taken by Jason/main or as a Jason decision still owed.

FOLD: queue v3 keeps ONE heavy slot across all lanes (GHA run =
local CAS = Lean check; per-target GHA concurrency is a mechanism,
not authorisation to parallelise — next_gha_queue2's "parallel is
fine" is NOT adopted); t3 kill is a false kill (bar conflated
polynomial disc 1430784 with field disc 89424), so the G2 cap900
insert deleted in v2 returns as a conditional, gated insert — not
unlocked, not a standing slot — pending a fresh corrected-bar sheet
adjudicating retroactive acceptance of run 50848709075; new head
`29fb214` and new runs 50850919084 / 50850926820 / 50850933151 are
of UNKNOWN identity to this author (no git/gh run, head audit still
draft), so no slot is treated as spent, freed, or passed on their
say-so and NO new dispatch until main identifies and folds every
live/unknown run and records a slot-free listing; H2 OPEN, %
unchanged.

## 0. Unknown-identity caveat — new head and new runs (read first)

This is the load-bearing change from v2, and it is a caveat, not a
finding:

- **New head `29fb214` is unidentified here.** The only source is
  the title line of `drafts/swarm82_head_audit.md`
  (`832c958..29fb214`, FOLD: pending). This author ran no git/gh,
  so what `29fb214` contains, whether it descends from `832c958` /
  `cabb6b7`, whether paircheck fix `1a789ab` and the workflow
  upload `if: always()` fix are in it, and by whose approval it was
  pushed are all UNKNOWN. Do not quote `29fb214` as containing any
  named fix, wrapper, or sheet until the head audit lands and main
  folds it. Every "at pushed head" gate below means "at the head
  main names in the fold", not `29fb214` by assumption.
- **New runs are claimed, not verified.** `next_gha_queue2.md` /
  `build_status_fold_0855.md` claim three runs now live in
  parallel: 50850919084 = R4b t9 diag (`kind=gp
  target=drafts/certify_one.gp env="T=9 MODE=diag"
  inner_timeout_seconds=600`), 50850926820 = t15 B
  (`kind=python target=drafts/t15_b_gha_wrapper.py timeout=60m`),
  50850933151 = δ t16 Slot V (`kind=python
  target=drafts/delta_r2_t16_wrapper.py args="--variant-b"
  inner_timeout_seconds=300`), plus φ t10 lean 50847253259 still
  running. This author verified none of: run existence/state,
  headSha, kind/target/args/env actually dispatched,
  timeout_minutes, caps in force, or dispatch records. Treat the
  claimed identities as dispatch-record debt, exactly as v2 §0.4
  required, until main produces the same-minute records (run id /
  kind / target / args / env / headSha / inner cap /
  timeout_minutes / unpushed-fix flag) and the banked `slot.log`
  artefacts. A run id in a sheet is not a dispatch record.
- **Consequences while identity is unknown:** (i) the heavy slot
  is presumed OCCUPIED — possibly by up to four concurrent runs,
  which would breach the one-slot rule below and must be recorded
  as a breach in the fold, not normalised after the fact;
  (ii) v2 slots 1 (R4b), 3 (δ t16), 4 (t15 B) and 2 (φ) are
  neither "spent" nor "still queued" — they are *claimed in
  flight, identity pending*, and must not be re-dispatched (that
  risks a duplicate spend) nor skipped as done (that risks
  quoting an unrun slot); (iii) no number from any of these runs
  is quotable until its slot.log (EXIT + RESULT/verifier + head
  sha + elapsed + peak RSS) is banked and folded with labels
  whole; (iv) if the claimed identities are confirmed, the v2
  outcome trees for those slots apply unchanged (caps frozen,
  expiry = recorded result, no silent retry), including the
  breaches to record: t15 B dispatched before R4b reported
  (v2 intra-lane order R4b → t15 B), δ real run claimed without
  the probe `--check-only` slot first (v2 slot 3 gate), R4b spent
  via GHA env-input form rather than the carded local form
  (v2 §4.3 venue decision — confirm it was taken and recorded,
  with cap600 enforcement shown in the log, or record it as
  untaken); (v) if any claimed identity is wrong, that slot
  returns to its v2 rank/gates untouched and the mislabelled run
  is folded as VOID/unknown-target, never retro-fitted to a slot.
- **VOID lean 50847253259:** v2 §0.2 (target not recoverable from
  `gh`, must not be guessed; fold as VOID/inconclusive; no
  same-shape retry; no further GHA lean slot until upload
  `if: always()` fix is in the pushed workflow) still binds.
  next_gha_queue2's identification of it as φ t10 lean
  `drafts/h2_phi_t10_bridge.lean` timeout 120m is a claim to be
  confirmed from the dispatcher record, not a discharge of
  v2 §0.2. If confirmed as φ, reconcile against v2 slot 2's
  carded form (re-shape, cheap-rows then row_ok_4, markers/tee)
  explicitly: an un-reshaped 120m run is not slot 2 as carded,
  whatever its EXIT.

## 1. Preconditions before ANY next heavy slot (light work, no lane)

All must hold; a finishing slot never auto-authorises the next.

1. **Slot-free verified, not assumed.** Main records a listing
   showing zero in_progress/queued heavy runs (GHA `heavy-slot`
   plus any local heavy CAS / Lean check) at the dispatch minute.
   The per-target concurrency group does not serialize across
   targets (measured 2026-12-21, v2 §0.1) and is not a guard.
2. **Unknown-identity debt cleared (§0).** Head `29fb214` audit
   folded (contents, fix `1a789ab` in or out, workflow upload
   fix in or out, push approval of record); dispatch records +
   banked logs for 50850919084 / 50850926820 / 50850933151 /
   50847253259 folded, each named authoritative, superseded, or
   VOID. Until then the queue below is a priority list, not a
   dispatch list.
3. **Paircheck fold completed (PASS-shaped ≠ folded), v2 §0.3
   unchanged.** Run 50848701579 RESULT shape stands; gates:
   main states what its head contains and verifies script sha256
   vs pin or successor; acceptance bundle banked (fresh
   `slot.log`, verifier PASS same slot, same-turn md fold
   STATUS→plan→README→OBLIGATIONS→agents); 50846501482 named
   superseded/void, its EXIT:0 never quoted. Labels whole on any
   quote: v3 + GRH-conditional + kerDim 4/threshold 6/slack 2 +
   kerDimUpper=4 + s=4=kerDim + cond1=0/kerSigmaDim=1 + isoUsed=0
   + depUsed=0 + clgp order 2 + verifier PASS. Pays pairing
   values only: no cond1→1, no GRH drop, no halving/cond2.
4. **t3 corrected-bar sheet folded before any t3 slot (§2).**
   No G2 dispatch and no probe re-dispatch on the old bar.

## 2. t3 false kill — what changes, what does not

Per `drafts/swarm81_t3_kill.md` (exact arithmetic on the printed
log; no CAS by that author either):

- Run 50848709075 (`disc=89424 disc_ok=0 clgp_order=1 fu_count=2
  n2=1 n3=2 n23=2`, EXIT:0) tripped a self-contradictory bar:
  `1430784 = 2^8·3^5·23` is the polynomial discriminant
  `disc(g)` (Lean `discr_g`), `89424 = 2^4·3^5·23` is the field
  discriminant `d_K` that PARI `nf.disc` returns; ratio
  16 = index², index `[O_K : Z[z]] = 4`, exactly as the claimed
  basis `{1, z, z², z³/2, z⁴/2}` predicts. Not a wrong field,
  polynomial, or basis. All other G1 items pass; zk lattice =
  claimed lattice and fu = `(−u2⁻¹, u1·u2⁻¹)` exactly (manual
  judgements discharged in that sheet); amb=8, targets=[2,1,1]
  derivable. S={2,3,23} unaffected.
- **Queue consequence:** v2 §1's "G2 insert deleted, not
  deferred" is reversed in form but not in force. The G2 fast
  Selmer cap900 insert returns as a **conditional insert** in
  §3 below: it becomes eligible only after a fresh sheet (main-
  authored or main-accepted) (a) names `disc_pol=1430784` vs
  `disc_field=89424` separately and grep-fixes every sheet
  stating probe `nf.disc`=1430784 (probe script header/RESULT,
  smallt_t3_exact §2.1, probe script sheet, t3_next_exact,
  swarm77 audit, swarm78 dispatch §4.3, swarm79 t3 ready, queue
  sheets quoting the bar — but NOT Lean/OBLIGATIONS sheets
  correctly quoting 1430784 as `Polynomial.discr`), (b)
  adjudicates retroactive acceptance of 50848709075 as G1 PASS
  under the corrected bar (recommended in swarm81_t3_kill) vs a
  corrected re-dispatch (new script sha256 + re-audit, RESULT
  carrying `disc_field=`/`disc_field_ok=` and optionally
  `disc_pol=poldisc(g)`; never a silent constant swap, never a
  re-run hoping for `disc_ok=1` under the old bar), (c) restates
  the kill branch (h_K>1, n2≠1, disc_field≠89424, zk lattice ≠
  claimed, fu not unimodularly equivalent ⇒ no G2 on guessed
  amb/targets), (d) banks `pari_20261219_t3_field_probe1.log`
  (never overwrite) and closes the dispatch-record debt.
- **What does not change:** G2 is not unlocked by the false-kill
  finding itself; expected G2 outcome unchanged
  (FAIL_ker_above_threshold, kerDim=1, slack=−1 pre-registered;
  no Exact-3/Stoll at t3; rank-1 + p13 Coleman route); the run
  does not discharge Lean `discr_g`; labels ride all numbers
  (bnfinit GRH-rigorous until certify; certify=1 cite is the
  toy2 log only); clgp/fu/n2 quoted only with the disc
  correction in the same sentence until the fold lands; sibling
  probes swept for the same `nf.disc == disc(g)` conflation
  before their dispatch (bars state which discriminant, with
  index, per curve).

## 3. Ordered queue v3 (ONE heavy slot at a time, across lanes)

Rank is priority among *eligible* slots: a slot whose gate fails
is skipped for the next eligible slot, except where an intra-lane
order binds (R4b before t15 prod; pronic stages; Coleman steps;
φ cheap-rows before row_ok_4; t3 corrected sheet before G2).
GHA `heavy-slot` run = local heavy CAS = Lean check = same lane;
never two live; never batch-dispatch; independent targets do NOT
parallelise under this queue, whatever the workflow permits.
Cycle per slot: dispatch (record written same command sequence)
→ watch → bank artifact+log → fold → re-read gate/queue → next
slot. Missing EXIT = interrupted, not PASS; missing RESULT =
failure even at EXIT:0 (t3 probe and 50846501482 are the worked
examples). Job `timeout_minutes` ≠ slot cap; both stated per
slot. Expiry/OOM/SIGTERM = recorded result, never silent retry;
any cap/gate change is a fresh pre-registered decision (Jason
where §5 says so). Local gate B: MemAvailable ≥1024 MiB AND
SwapFree ≥512 MiB, fresh readings at launch minute, logged;
edits/desk work may proceed below gate, checks/CAS may not. On
GHA gate B is moot but runner env (apt gp version ≠ Sage-env
2.17.4), cap in force, and pushed-head pins are recorded
instead. GHA checkout never sees local files: every push needs
Jason's fresh approval for that push.

Slots 1–4 are the claimed-in-flight set (§0): their v2 cards are
restated so the fold has a bar to judge them against; they are
dispatchable only if §0 shows the claimed run was not that slot.

| # | slot (lane) | state at v3 writing | frozen cap / job timeout | gate to start (or to accept claimed run) | pass = |
|---|---|---|---|---|---|
| 1 | R4b t9 diag ⚠ claimed in flight as 50850919084 (GHA gp, env form) | v2 card: local, cap600, diagnostic only, 5 card fixes, gate B. Claimed form differs (GHA, `certify_one.gp`, env `T=9 MODE=diag`, inner 600) — identity + venue decision + cap enforcement all to confirm (§0) | cap600s, no auto-escalation | §1 folded + slot-free; if re-dispatch needed: card fixes pasted by main, fresh gate-B pass (local) or recorded GHA-variant decision with wrapper enforcing `T=9 MODE=diag` + cap600 | RESULT + JSON/export + verifier PASS same slot; expiry = recorded timeout, t9 stays GRH-labelled, R4d held until R4b reports |
| 2 | φ t10 bridge re-shape (GHA lean ×2) ⚠ claimed kin 50847253259, identity pending | Prep apply-ready (v2 slot 2); prior 50845845193 SIGTERM ~228s inconclusive. Claimed 120m un-reshaped run, if that is 50847253259, is NOT this slot as carded | `timeout_minutes≥60` explicit, never ~5; per-file lean caps as carded | §0/§1 folds; workflow upload `if: always()` fix confirmed in pushed workflow; prep landed+pushed w/ Jason approval: per-row markers, `tee` streaming, row_ok_4 own file; slot-free listing | Cheap-rows EXIT:0 in its slot; then row_ok_4 alone EXIT:0; only then axioms scratch + M1–M6 mutations as separate serial slots (not parallel) |
| 3 | δ R2 t16 Slot V ⚠ claimed in flight as 50850933151 (real form, probe claimed skipped) | v2 card: probe `--check-only` first, then real; apply-ready diff, post-patch sha `7db27bcf…0025` (different hash = STOP). Claimed args `--variant-b`, inner 300 — confirm probe/waiver state (§0) | cap300s (+10s grace) / `timeout_minutes=30` each | Patches in Jason-approved push (gp-path fallback, frozen log into artifact); wrapper+script+export at folded head, frozen log absent from pushed tree; swap-floor waiver explicit if needed (§5.2); honest slack B=8, never nominal 10 | Probe clean first (or waiver recorded). Real: EXIT:0 + stages in order + 40 Vrow len-56 + exact `RESULT t16_valuations rankV=40 kerVdim=16 permBlock=1 unitValsZero=1 decPinned=1`; classify by RESULT, never wrapper rc. EXIT:124 = cap300 expiry; defect → 56-column fallback |
| 4 | t15 B diag ⚠ claimed in flight as 50850926820, before R4b reported | Wrapper form as v2 slot 4; labels whole: GRH-conditional, cond1=1, s=kerDim=5, kerSigmaDim=0, isoUsed=0, kerDimUpper=5, slack=7, Stage-1 subset-diag, not true-Ann, export DISCARD. N ceiling now taken: 6200, cap1800 frozen (delegated, main-set; EXIT:4 authorises no higher N) | inner toy600 → calib600 → tree1800 (`--gp-timeout 600`) / `timeout_minutes=60` headroom only | R4b reported or B-first re-sequencing recorded as breach/decision (§0); wrapper byte-identity + pins at folded head confirmed; never direct driver | Toy+calib (`y0=16 calib=1`) then tree RESULT/EXIT verbatim + per-rep L16/L32 + DISCARD sha, labels whole; no cond2 row. EXIT:4 = precision exhaustion (fresh Jason decision; no N=6400), EXIT:124 = wall-censored, C1/split mandatory. B EXIT:0 authorises nothing downstream; prod needs Np decision if Np>6200 |
| 5 | W1 Check A (LOCAL lean, main-only) | Edits E1–E5 copy-ready, comment-only (v2 slot 5) | `timeout 900 lean -j1 -s65536` | E1–E5 verbatim; pins re-verified; gate B PASS at launch minute; swarm quiesced; slot-free | EXIT:0 log w/ wall+peak RSS; then Check B → C (axioms ⊆ {propext, Classical.choice, Quot.sound}) → D, each its own serial slot; imports only on unknown-identifier failure, one per re-check |
| 6 | Pronic apply + checks 1–9 (LOCAL lean series, main-only) | Tick-list final (v2 slot 6); `git apply` forbidden, manual edits only | harness timeouts stand; gate B per check | Anchors re-confirmed (drift = STOP); edits below gate OK, checks not | Stage order per v2 slot 6; stop on first check failure; RESULT+EXIT:0 log per module in order 1–9 |
| 7 | Coleman t8 promotion (LOCAL series, main-owned) | Gate 1 fixes ready, not applied; ceiling "both halves landed, promotion owed", promotions/true-Ann/Coleman-closed = 0 (v2 slot 7) | per-step; Check A serialized at new sha | Gate 1 at source → target sha re-verified (drift=STOP) → labels patch → regen `--check` byte-identical → Check A at NEW sha → 11 main picks exact text → fused emission → step-5 EXIT:0 + axiom gate + binding mutations | Only then "true-Ann-on-the-slice" quotable w/ labels whole; "curve closed" additionally needs bridge/LTS wiring |
| 8 | Assembly wire-only 6→7→4 lean check; remaining r1h1 item-8 checks | Patch-first, dispatch-second, each separate serial slot (v2 slot 8) | per sheet | Patch + pins + gate B / folded head as lane requires; slot-free | EXIT:0 log per artefact; closes only that artefact |
| C1 | **Conditional insert: t3 G2 fast Selmer** (lane per corrected sheet) | Restored by §2; NOT eligible until corrected-bar sheet folds. amb=8, targets=[2,1,1] from 50848709075 if retroactively accepted | cap900 (as pre-registered in v2's deleted insert; re-state in corrected sheet) | §2 items (a)–(d) folded; slot-free; does not leapfrog slots 1–4 outcome folds | Per corrected sheet's pre-registered bar; expected FAIL_ker_above_threshold kerDim=1 slack=−1 is a recorded result, not a failure of discipline; no Exact-3/Stoll at t3 either way |

Light work between heavy slots (no lane use): §0/§1 folds and
head audit completion; t3 corrected-bar sheet + sibling-probe
disc-type sweep (desk only); swarm81 apply-order execution by
main (sha-gated); pronic manual edits below gate; Yuan R1.H1
audits Y5/Y6 (no heavy slot; route (c) LTS leaf = Jason decision
§5.4); t9 enlarged-Γ staffing after paircheck fold. Desk work
still needs a Jason-approved push before its slot can start.

## 4. Forbidden / held (unchanged from v2, restated)

- Batch dispatch; concurrent heavy runs in any lane combination
  (including "independent targets in parallel" — if §0 confirms
  four live runs, that was a breach to record, not a precedent);
  identical re-dispatch of φ t10 or t3 probe; re-dispatch of any
  slot claimed in flight before §0 identity fold; t15 B direct
  driver; R4b via GHA without the recorded venue decision;
  `git apply` of pronic sheet; hand-editing canonical φ bridge;
  quoting paircheck/t3/new-run numbers before their folds;
  quoting 50846501482 EXIT:0 or t3 clgp/fu without the disc
  correction; quoting `29fb214` contents before head-audit fold.
- Held pending Jason: R3 spend, R4c/e, R6, any cap raise, any
  gate lowering, longer certify caps (timeouts stand: C13
  EXIT:124 @3600s; t9–t12/t9-quotient @900s), t15 halving fork
  beyond B as carded, t15 prod if Np>6200. Nothing
  committed/pushed/submitted without Jason's fresh approval for
  that specific action; "Defaults go" is not push approval.

## 5. Jason decisions owed (priced, none taken here)

Taken since v2 (recorded, not re-asked): defaults
`1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3`; t15 N ceiling delegated
and set at 6200 / cap1800 frozen — v2 §4.1 is discharged for B;
prod Np>6200 remains a fresh decision (§4).

1. **Push approvals, per push.** (a) Retrospective clarity on
   heads `832c958` and `29fb214`: contents, fix `1a789ab` and
   workflow upload fix in or out, approval of record — determines
   paircheck-rerun discharge and whether any GHA lean slot may
   start. (b) Next push carrying φ prep, δ wrapper patch, t15
   wrapper install, t3 corrected-bar fixes, concurrency-group
   form if main proposes restoring plain `heavy-slot`
   serialization. Each push its own approval; no blanket licence.
2. **δ t16 swap-floor waiver** if probe/runner SwapFree is below
   floor, and retroactive recording if the claimed real run
   skipped the probe: waive explicitly (recorded) or hold slot 3
   outcome unquoted until probe lands. Never silent.
3. **R4b venue record:** if 50850919084 is confirmed as GHA-form
   R4b, confirm the venue decision was Jason/main-taken and
   cap600 was enforced in-slot; if not, record the deviation and
   whether the diag result is accepted or the carded local slot
   still owed. Default if identity unconfirmable: slot 1 remains
   owed as carded.
4. **Yuan R1.H1 route:** locate/port 484-line R2.H1 proof vs
   route (c) LTS leaf; one-at-a-time sequencing confirmation.
   No heavy slot either way until checked in-shape.
5. **t3 disposition:** accept retroactive G1 PASS + queue C1 G2
   cap900 (recommended, §2) vs corrected re-dispatch vs park t3.
   No G2 spend until the corrected sheet folds either way.
6. **Standing holds needing explicit release:** R3 spend, R4c/e,
   R6, cap raises (incl. certify and t15 caps), mem-gate
   lowering below B, platform RAM/balloon ask status, and any
   move from one-heavy-slot to parallel dispatch — that last is
   a Jason decision, not a workflow property.

## Friction footer

- Trouble: v2 was overtaken the same way v1 was — within the
  hour, three slots v2 held behind gates were claimed dispatched
  in parallel at an unaudited head, and the t3 "kill" v2
  enshrined turned out to be a false kill from a constant-type
  conflation. Queue sheets keep describing the discipline while
  dispatch happens elsewhere; each new sheet then risks either
  ratifying the breach or re-queueing spent slots.
- Rule: (i) a claimed run with no dispatch record + banked log
  changes nothing in the queue — slots stay at their rank,
  marked claimed-in-flight, until the fold; (ii) one heavy slot
  is restated in every queue sheet with the parallel-dispatch
  alternative named as a Jason decision, so workflow capability
  never silently becomes policy; (iii) every acceptance constant
  carries type/source + index (disc_pol vs disc_field) and is
  cross-checked against prior computed values in drafts/, per
  swarm81_t3_kill — a bar whose items jointly contradict
  (index 1 ∧ basis halves) fails audit before dispatch.
- Measure: §0 folds (head audit + 4 dispatch records + slot-free
  listing) land before the next dispatch; zero further windows
  with ≥2 heavy runs live unless Jason takes §5.6; t3 corrected
  sheet exists before any G2/probe dispatch; next three
  dispatches each have same-minute record naming headSha that
  the head audit has already identified.
- Guessed: identity/state/headSha/caps of 50850919084,
  50850926820, 50850933151 and target of 50847253259 (all
  claimed in next_gha_queue2/build_status, none verified here —
  no git/gh by author); contents/ancestry/approval of head
  `29fb214`; whether R4b venue, δ probe-skip, and t15 B-first
  order were decided or merely happened; gate-B readings (none
  taken here, re-read at every launch minute).
