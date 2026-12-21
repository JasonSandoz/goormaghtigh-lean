# swarm82 9/10 — Jason decisions owed (consolidated, priced)

Date: 2026-12-21. Scope: ONLY this file. No Lean/git/heavy CAS/dispatch
run by author; nothing committed/pushed/submitted. Sources:
`drafts/swarm81_queue_v2.md` §4, `drafts/next_gha_queue2.md`,
`drafts/build_status_fold_0855.md`, `drafts/swarm81_r4b_next.md`,
`drafts/swarm81_y5_source.md`, `drafts/swarm81_y6_locate.md`,
`drafts/swarm81_serial_rule.md`, `drafts/swarm81_apply_order.md` §8.

**Read this first — half of each question is already settled.** Since
swarm81 §4 was written, main dispatched on GHA (parallel, per-target):
φ t10 lean 50847253259, R4b t9 diag 50850919084, t15 B diag
50850926820, δ t16 Slot V 50850933151; parallel concurrency landed
`832c958`, env/inner-timeout/artifact logs landed `cabb6b7`, heads
R1.H2 `cabb6b7` / R1.H1 `435e37a` (workflow only). Do not re-ask Jason
the settled halves. What is owed is the residual decision in each row.

## Summary table

| # | Decision owed (residual) | Ask by | Default if Jason silent |
|---|---|---|---|
| 1 | t15 prod N-ceiling if Np>6200; EXIT:4 handling; cap_H/cap_L | Before B (50850926820) returns / before any prod dispatch | Hold prod. B prices Np only; no N=6400, no rerun |
| 2 | δ swap-floor waiver, only if runner SwapFree <512 MiB | On a swap REFUSE, before re-dispatch | No waiver. Slot held; never silent, never in wrapper defaults |
| 3 | Accept GHA R4b as the R4b report, or also require local rerun; venue for next certify diag | When 50850919084 reports | GHA result = diagnostic only; R4d held; R4c/e unauthorised |
| 4 | Yuan R1.H1: authorise locate/port + Y5 source spend, or park behind H2 | Before any fetch/port heavy slot | Desk locate/audit only; H2 sequencing unchanged; no heavy slot |
| 5 | Keep per-target parallel concurrency, or restore plain `heavy-slot` serialisation | Before next multi-dispatch batch | Keep parallel + slot-free listing + same-minute dispatch record |
| 6 | Next push(es): approve per unit, sha-quoted | Before any GHA slot needing unpushed wrappers/scripts | Nothing pushed. Desk work continues; GHA queue stalls at unpushed artefacts |

Out of scope here, still owed elsewhere (`swarm81_queue_v2.md` §4.6–7):
standing holds (R3, R4c/e, R6, cap raises, mem-gate lowering, balloon
ask) and t3 disc-×16 disposition. Not re-priced in this sheet.

## 1. t15 N-ceiling

Settled: Jason delegated ("Your choice", defaults 2026-12-21
`1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3`); main set **B ceiling N=6200,
cap1800 frozen**, chain toy600→calib600→tree1800, reps 16,32, export
DISCARD, labels whole (GRH-conditional, cond1=1, s=kerDim=5, Stage-1,
not true-Ann). B is dispatched (50850926820, timeout 60m headroom).
B EXIT:0 authorises nothing downstream; EXIT:4 = precision
exhaustion, not cond2 failure.

Owed: leg-H/prod ceiling. Np=ceil10(L32+83) >6200 iff L32≥6118.

- **(A) Hard ceiling:** prod capped at min(Np,6200). Price: one prod
  slot (tree-scale cap, split-tree/C1 verify form only — standalone
  dedup UNSOUND) that may EXIT:4 and buy nothing; reduced margin
  stated on every number. Saves a decision round-trip.
- **(B) B-only ceiling (recommended ask):** 6200 binds B diag only;
  prod Np decided on the actual L32 when B returns, caps cap_H/cap_L
  frozen at that dispatch. Price: one Jason round-trip after B, then
  a prod slot at honest Np. No slot is spent at a knowingly-short N.
- **(C) Hold:** no leg beyond B until re-decided. Price: t15 cond2
  stalls; other curves (t18 leapfrog, t16/t17 after iso) proceed.

With any option: EXIT:4 at 6200 ⇒ no N=6400 and no rerun without a
fresh decision. Default if silent: **(C) in effect** — B returns,
Np is quoted, prod does not dispatch.

## 2. δ swap-floor waiver

Settled: gate B+D (Jason defaults pick 4): MemAvailable ≥1024 MiB AND
SwapFree ≥512 MiB, launch-minute, logged, never lowered in-slot.
δ t16 Slot V dispatched on GHA (50850933151, `--variant-b`,
inner cap300, timeout 30m); expected s=0 = S-unit identification,
pays nothing toward δ_class; honest slack B=8, never nominal 10.
On a ~15 GiB runner the avail leg is moot; SwapFree is the unknown
the `--check-only` probe was designed to answer.

Owed only on evidence: if the run/probe shows runner SwapFree below
the 512 MiB floor (swap REFUSE):

- **Waive explicitly (recorded):** price is a second Jason-approved
  push (waiver in code, never a wrapper default) + re-probe, saving
  indefinite slot delay; risk is swap-thrash/OOM mid-run producing
  no RESULT and burning the cap300 slot, for a slot that pays
  identification only, not δ_class.
- **Hold slot 3 (default):** price is δ R2 order (t16→t15→t10 Slot V)
  slipping until a runner/floor change; δ_class route is not on this
  slot's critical path today, so the delay is cheap.

Same waiver question recurs for t15/t10 Slot V repeats — a waiver, if
granted, should say whether it is t16-only or Slot-V-wide. Default if
silent: **hold; waiver is never inferred from `--variant-b`.**

## 3. R4b venue

Settled, and changed since swarm81: local R4b was authorised
(defaults pick 1, `MODE=diag`, cap600, diagnostic only) but gate B
was failing locally (~265–401 MiB MemAvailable vs 1024 MiB floor;
balloon 6,443,824 kB, effective ~1.8 GiB). The GHA blockers swarm81
named — workflow cannot pass `T=9 MODE=diag` or enforce cap600 — are
gone: env + inner-timeout landed (`cabb6b7`) and R4b is dispatched
on GHA (50850919084, `env="T=9 MODE=diag"`, inner 600, timeout 30m).

Owed: what the GHA result counts as, and venue for the next certify
diag (R4d is held until R4b reports; R4c/e unauthorised either way).

- **Accept GHA as the R4b report:** price is provenance caveats
  riding the result forever — apt pari-gp on runner ≠ local Sage-env
  GP 2.17.4, and a runner rate does not answer the card's
  local-contention question. Buys: R4d unblocks on report, no wait
  for a local gate-B window that may not open for hours.
- **GHA diag + local confirmation rerun:** price is a second cap600
  slot plus indefinite balloon wait; buys local-provenance numbers.
  Only worth it if a downstream claim quotes the rate, not just the
  diagnostic verdict.
- **Local-only (discard GHA form):** price is the full balloon wait
  and a wasted dispatched slot; no longer justified by workflow
  limits, since env/cap enforcement now exists.

Default if silent: **GHA result stands as diagnostic only, GRH label
unchanged by itself, R4d held until it reports** — acceptance =
RESULT/EXIT + log export + peak RSS + passing-p recompute, same slot.

## 4. Yuan route (R1.H1)

Settled: sequencing is Jason's — one reduction at a time within H2
(R1.H2.R1 leaf H1 Branch A, then leaf H2 Branch B, then R2, R3 held);
Yuan R1.H1 (odd-n) is a different leaf from R3-internal H1 and from
H2's leaves. Unproved-hypothesis list for R1.H1: {Y7 Le lemma,
Y6b-unported}. Desk plans exist: Y5 source acquisition
(`swarm81_y5_source.md` — He 2009 Lemma 4 after Le; no text of
Le/He/Yuan in repo) and Y6 locate (`swarm81_y6_locate.md` — upstream
`proofs/R1.H1.R2.H1.lean`, 484 lines, @mjkang-estrella, plus
`reductions/R1.H1.R2.lean`, 98 lines; both absent from this tree).

Owed: spend authorisation and route.

- **Locate/port route:** fetch both files, port 484-line proof into
  LTS single-file shape, Y5 audit against a text in hand. Price:
  desk fetch/audit (cheap, parallel-safe) + at least one GHA lean
  check slot in-shape; risk is importability (`OMAReductions` not
  checkable locally — check must be GHA or vendored) and shape drift
  (statement def must arrive verbatim with the proof). Banwait RN
  port is a duplicate route for Y6 — budget 0, do not staff.
- **Route (c) LTS leaf:** carry Y6b/Y7 as explicit leaf hypotheses
  in LTS shape instead of porting. Price: no port slot, but R1.H1
  ships with named unproved leaves — weaker artefact, and the port
  debt remains if LTS later requires discharge.
- **Park behind H2 (default):** desk locate/audit only, no fetch
  heavy slot, no port. Price: R1.H1 stays open while H2 leaves go
  first, per Jason's own sequencing; nothing is lost, plans are
  written and executable by whoever holds fetch access.

Default if silent: **park** — Y5/Y6 desk work may continue, no heavy
slot, H2 priority unchanged. Ask Jason only when a fetch/port slot
is actually next in queue.

## 5. Workflow concurrency

Settled: per-target parallel landed `832c958`
(`concurrency.group: heavy-slot-${kind}-${target}`,
`cancel-in-progress: false`); four independent runs are live in
parallel now. Local rule unchanged: Lean serialised main-only here,
one heavy CAS at a time here; parallelism is GHA-only. History both
ways: single-group discipline cancelled a pending t3 run
(50846493139) and φ attempt 50845845193 died exit 143 SIGTERM
(inconclusive); per-target group then allowed three heavy runs live
at once at an unrecorded head (50847253259 + 50848701579 +
50848709075), which swarm81 flagged as a one-heavy-slot breach.

Owed: is parallel-per-target the standing discipline, or restore
plain `group: heavy-slot` serialisation?

- **Keep parallel (default, recommended):** price is dispatcher
  discipline — slot-free listing + same-minute dispatch record
  (run id/kind/target/headSha/cap) are the only guards, acceptance
  by artefact/RESULT, never by rc. Buys ~4× heavy throughput on
  separate 15 GiB runners while the local balloon blocks everything.
- **Restore plain `heavy-slot`:** price is throughput collapse to
  one GHA heavy run at a time, plus GitHub keeps at most one running
  + one pending per group — a third dispatch can silently displace
  the pending run, converting accidental parallelism into a silently
  dropped slot. Also a pushed-workflow change needing its own
  Jason-approved push (§6), landed before/after in-flight batches,
  never mid-flight between probe and slot.

Default if silent: **keep parallel**; the breach is closed by
dispatch records, not by re-serialising. Jason need only speak if he
wants one-heavy-ever as a hard rule despite the price.

## 6. Pushes

Settled: nothing committed/pushed/submitted without Jason approval
for that push; defaults are not push approval; no blanket licence.
`build_status_fold_0855.md` records each push to `cabb6b7`/`435e37a`
as separately instructed/approved in chat — the swarm81 §4.2(a)
retrospective question on `832c958`/`1a789ab` is therefore main's to
confirm closed in the fold, not to re-ask Jason. GHA checkout never
sees local files: every dispatchable artefact must be pushed first,
workflow file on both R1.H2 and default branch R1.H1 (workflow-only
there, never work product).

Owed: approval, per unit, sha-quoted, for the next batch. Candidate
units (`swarm81_apply_order.md` §8 + `next_gha_queue2.md` queue):

- **(a) md/snippet-only fold** (STATUS/plan/README/OBLIGATIONS,
  agents.md rule): no dispatch surface. Cheapest approval; do first.
- **(b) Wrapper/script installs:** t9 enlarged-Γ script, t18 cond2
  wrapper, δ/t15 follow-ups. Each unblocks exactly its GHA slot;
  probe (`--check-only`) before slot, always.
- **(c) φ H1–H9 + generated diag files; H9 workflow tee/`if: always()`
  upload fix separate** if δ/t15 dispatches are imminent — H9 changes
  log behaviour for all kinds, so land it before a batch or after,
  never mid-flight between probe and slot. Full-shape byte-identity
  gate (`e98d6cac…`) rides this unit.

Pricing the bundling choice: one bundled push = one approval,
fastest unblock, largest blast radius and H9-mid-flight risk;
split (a)/(b)/(c) = three approvals, each sha-gated and reversible
in review, queue unblocks incrementally. Default if silent:
**nothing pushed** — desk/audit/swarm work continues below gate,
GHA queue stalls exactly at artefacts not yet in the pushed tree,
and no slot is dispatched from local files.

FOLD: six residual decisions priced with silent-defaults (t15 prod ceiling hold-until-L32, δ swap waiver hold, R4b GHA-diagnostic-only, Yuan park-behind-H2 desk-only, keep per-target parallel, per-unit push approvals) — settled halves (B N=6200, gate B+D, R4b/δ/t15/φ dispatched, parallel+cabb6b7 landed) not re-asked; ask Jason only items 1 and 6 proactively, 2–5 on their triggers.
Friction: swarm81 §4 decisions were overtaken within the hour by dispatches they were written to gate (R4b venue, δ variant-b, t15 B, parallel concurrency all landed/dispatched before the sheet was folded), so a decisions sheet that doesn't separate settled-half from residual-half makes Jason re-decide done work. Rule: every decisions sheet re-derives each item against the latest queue/status fold at writing, marks settled halves with run ids/head shas, and prices only the residual with an ask-by trigger and a silent-default. Measure: zero Jason questions in next fold that a run id or head sha already answers; each residual either decided or explicitly defaulted by its trigger.
