# Next slots after L1 — t11 prod → bridge t12/t14 → t8 promotion → t15 fork

H2 swarm47 10/10. Author: **no Lean, no git, no CAS, no commit/push/
submit; no t11 prod log read.** This file is the only file created.
It orders the serial slots after the landed L1 bridge; it authorises
no run — main/Jason do, in a free serial slot. One heavy job (CAS or
Lean) at a time; Lean checks serialized, main only; import only what
is needed from Mathlib, never wholesale.

## 0. Predecessor: L1 landed (verify, don't assume)

L1 bridge LANDED: 40 theorems, sha256
`bfa2782d386a9eb171c285093629e5e46380a6987595397ef5d6460ea8a42f13`,
check EXIT:0 in 23s (`drafts/check_20261220_cond2_bridge_t5c19.log`),
axioms 30 none / 10 propext, mutations 4× EXIT:1
(`drafts/status_2217.md`, swarm47 head). Ceilings travel with every
quote: **t5 zone slice only; C19 GRH+iso, kerDimUpper=7** — neither
t5 nor C19 closed, H2 open. If the on-disk sha/count differs at slot
start, stop and re-queue; do not improvise around drift, and do not
let any slot below silently widen L1's scope.

## Slot order (hard)

| # | Slot | Kind | Gate to start |
|---|------|------|---------------|
| 1 | t11 prod N=4030/4040 | CAS, main-held | L1 EXIT recorded, no heavy job live |
| 2 | Bridge extension t12/t14 | generator edit + serialized Lean check, main only | Slot 1 EXIT recorded (any outcome priced, §1) |
| 3 | t8 Coleman promotion | desk/Lean instantiation, main only for check | Slot 2 check EXIT recorded |
| 4 | t15 EXIT:4 fork | Jason decision, then at most one CAS slot | Decision recorded pre-launch (§4) |

Desk work that consumes no serial slot (t15 structural diagnosis,
t8 gate audits S1a/S1b/S1c on paper, fork pricing) may run in swarm
in parallel with slots 1–3. Anything CAS/Lean may not. A failure in
an earlier slot does not auto-promote a later slot into its place
without re-pricing same turn; skipping a slot never extends another
slot's cap.

## 1. Slot 1 — t11 prod (authority: `drafts/t11_prod_queue_v2.md`)

- Exact launch per that sheet: N=4030/4040, outer `timeout 1800`,
  `--gp-timeout 600`, `--depth-cap 40`, foreground main-held, sha
  pins + verifier gate in preflight, memGate refusal = EXIT:99
  (a refusal, not a failed prod; re-date, never overwrite a real log).
- **GRH-conditional** (certify EXIT:124 @900s on record); GRH label
  travels with any quote. Stage-1/halving row only — not true-Ann,
  not t11 closed.
- Acceptance (all, same slot): RESULT exactly
  `RESULT stoll_q t=11 s=4 cond2=1 tag=q_computed depth=4 |Y|=4
  N=4030/4040 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0`,
  EXIT:0, Q-verifier ok=1 in its own new log. Missing RESULT =
  failure regardless of EXIT; `GRH≠1` = stop and adjudicate.
- Decision points: (a) launch minute / main-hold coverage is main's
  call — an ~8 min slot is never detached/backgrounded; (b) no-EXIT
  death = harness event, retry is a fresh main decision at the same
  caps, never an in-slot cap extension; (c) EXIT:4 / EXIT:124 prices
  a fork sheet like t15's before any rerun — no auto-rerun, no
  silent N or cap raise (machine commitment = Jason decision).

## 2. Slot 2 — bridge t12/t14 (authority: `drafts/bridge_t12t14_gen_design.md`)

- Precondition §0 of that sheet: confirm L1 landed as audited
  (sha/count above) before any generator edit. Registry rows insert
  before `t4` (`t4` stays last); predicate-site fixes and the
  `{t12,t14}` key-set extension happen in this slot, not absorbed
  silently later.
- **Nodup decision, pre-registered:** L1's serialized check passed
  within cap with C19 enumeration Nodup, so per design §3 flip
  **t14 only**; record which branch fired in the slot report.
  Statement-shape uniformity across curves is not a reason to flip
  t12 as well.
- Emit/counts per design §4 (combined 54/10; any report quoting
  40/8 or pre-L1 26+14 is stale). Canonical generator command +
  `--check` drift gate; never hand-edit the generated `.lean` or
  any JSON; `--allow-synthetic` / `--allow-y-missing-pi2` banned,
  never pass `--t4-selmer`.
- Serialized Lean check main only, swarm quiesced, plain `lean`
  4.34.1 on the import-free bridge (no Mathlib import, no
  `lake build`); axiom scratch standard-only; mutation controls
  re-run. Ceilings: t12/t14 rows are GRH-conditional Stage-1 finite
  layers — landing them closes neither curve nor H2.
- Decision points: (a) sha drift at start = stop/re-queue;
  (b) check over cap or Nodup blow-up = drop back per design §3,
  recorded, not patched in-slot with imports; (c) t11 outcome does
  not change this slot's inputs — do not fold a t11 section in.

## 3. Slot 3 — t8 promotion (authority: `drafts/coleman_promotion_next.md`)

- Inputs already banked, quote with labels: t8 prod cond2 DONE
  (N=1280, verifier ok=1), t8 p3 Stage-1 row DONE
  (`PASS_ALPHA0_UNIT`, `FULL_STAGE1_EXPORT`, α₀-unit/c_e polygon,
  never j0). Promotion = exact-lift + membership argument
  (steps 1–5 of that sheet: Gate-0 pins, S1a/S1b/S1c, exact lift,
  shape on both disks), **not** "Stage-1 + cond2 ⇒ true-Ann" as a
  slogan.
- Why here: t8 is unconditional (bnfcertify=1, kerDim=3) with both
  halves landed, so it is the cheapest true-Ann-on-slice candidate
  and the template for t6/C7-class promotions; it needs no CAS slot,
  only desk work plus one serialized Lean instantiation check.
- Acceptance: steps 1–5 written with labels, Lean instantiation
  EXIT:0 main-serialized, axiom scratch standard-only, docs updated
  same turn. Anything less is quoted as "t8 Stage-1 D0 row + cond2
  finite layer; promotion gates open" — never "t8 closed", never
  unqualified "true-Ann", no % bump from desk work alone.
- Decision points: (a) S1a/S1b audit defect ⇒ promotion pauses at
  that gate, finite layers stay banked, label travels; (b) enlarging
  Γ restates S1c + orthogonality target before any consumption;
  (c) Route B (generator search) is not staffed unless Route A
  fails on the record — that switch is a main/Jason decision.

## 4. Slot 4 — t15 fork (authority: `drafts/t15_exit4_fork.md`)

State: diag N=3460 EXIT:4 at rep32 depth1, hidden loss 4024 >
budget 3392, no RESULT/export — GRH-conditional, Stage-1,
diag-not-prod; **no t15 cond2 claim, not a cond2 failure, no
auto-rerun.** The decision can be *solicited* now, in parallel with
slots 1–3; the CAS execution, if any, runs last so a cap decision
never starves slots whose N already fits cap.

Jason decision points (record choice pre-launch, never in-slot):

1. **Option A — full tree N≥5190:** only with an explicit cap raise
   to 2700–3600s named as such (at cap 1800 there is no N that
   fits: loss and wall both bind; success still owes a second,
   prod, cap decision). One-shot preference must accept both.
2. **Option B — worst-reps-only diag (recommended):** reps 16,32 at
   N=6000–6200, cap 1800, diag-only, claims nothing; measures Lmax
   and prices the unavoidable cap decision. Accept subset-diag
   semantics (reps-actually-run in RESULT) before launch.
3. **Option C — structural / park:** desk diagnosis (wall vs loss,
   checkpointed assembly) with zero CAS slots, and/or park t15
   behind t16–t18 repriced lanes. No cap decision needed to start;
   parking is a decision, recorded, not drift.
4. **Cap discipline under any option:** no in-slot cap extension;
   EXIT:4/124 on the chosen option returns to this fork with the
   new censored bound, it does not escalate N or cap automatically.

Default if Jason does not override: **B + C desk audit in parallel**,
executed in slot 4; A only on explicit cap-raise approval.

## 5. After these slots (not ordered here)

t16–t18 repricing, GRH removal (δ ≤ slack; certify cliff t8→t9 on
record, longer caps are Jason machine-commitment decisions), t9
ker-σ adjudication before any t9 halving, small-t {3,4,5},
GateCert3/pronic/assembly wiring, LTS packaging. Each gets its own
queue sheet when its predecessor slot lands; this sheet does not
pre-authorise them. Update STATUS/plan/README/OBLIGATIONS/agents.md
on any material change above; nothing committed/pushed/submitted
without Jason approval.

## Friction footer

- Trouble: four live lanes (t11, bridge, t8, t15) each had an
  authority sheet but no single ordering, so "next" was re-derived
  per swarm and t15's cap fork could starve cap-fitting slots.
- Rule: one next-slots sheet per landed predecessor, naming slot
  order, start gates, and which decisions are Jason's vs main's;
  soliciting a decision early never moves its execution early.
- Expected effect: serial slot is never idle awaiting a decision
  that could have been asked in parallel, and no cap raise happens
  by queue drift.
- Guessed: slot 2-before-3 ordering (bridge check is short and
  unblocks t12/t14 finite layers; t8 desk work parallelises anyway)
  — main may swap 2/3 without re-pricing either.
