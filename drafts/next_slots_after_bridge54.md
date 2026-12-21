# Next slots after bridge54 — t8 promotion → bridge t10/t11 → t15 fork

H2 swarm49 10/10. Author: **no Lean, no git, no CAS, no
commit/push/submit.** This file is the only file created. It orders
the serial slots after the landed 54-theorem bridge; it authorises
no run — main/Jason do, in a free serial slot. One heavy job (CAS
or Lean) at a time; Lean checks serialized, main only; import only
what is needed from Mathlib, never wholesale. Supersedes the slot
order in `drafts/next_slots_after_L1.md` (its slots 1–2, t11 prod
and bridge t12/t14, have landed; slots 3–4 carry forward below).

## 0. Predecessor: bridge54 landed (verify, don't assume)

Bridge54 LANDED: `drafts/h2_stoll_cond2_bridge.lean`, **54
theorems**, sha256
`c4ce01802c420cbf211972fef6c6e9719fb941d81bb0aec6246b1b4232d7bf65`,
serialized check EXIT:0 in 36s
(`drafts/check_20261220_cond2_bridge_t12t14.log`), axiom gate
EXIT:0 in 30s, **40 axiom-free / 14 propext-only**, no
`sorryAx`/`Lean.ofReduceBool`/`Classical.choice`/`Quot.sound`
(`drafts/check_20261220_cond2_t12t14_axioms.log`). Curves in
bridge: C7, C13, t6, t8, t5, C19, t12, t14. Ceilings travel with
every quote: **t12/t14 GRH-conditional Stage-1 finite layer only**
(t12 amended-gate, t14 benign-tolerance loss wording); t5 zone
slice only; C19 GRH+iso, kerDimUpper=7; C13 finite row **not
certificate-grade** (Q-verifier absent, Selmer verifier FAIL
unadjudicated); no curve closed by this landing, `curve_B`
unchanged, H2 open. If the on-disk sha/count differs at any slot
start, stop and re-queue; do not improvise around drift, and do
not let any slot below silently widen bridge54's scope. Mutation
controls for bridge54 are not in the two logs above — if main has
not run them, they are owed before bridge54 is quoted at full
L1-style integrity strength; running them is part of slot 2's
pre-flight, not a new slot.

State the slots below inherit (all labels travelling): t11 prod
LANDED GRH-conditional Stage-1 (N=4030/4040, cond2=1, EXIT:0,
verifier ok=1; `drafts/cond2_rows_landed_v7.md` §2); t10 prod
landed earlier, GRH-conditional, verifier ok=1; t10/t11 finite-Lean
rows are the only CAS-landed rows still owed a bridge section
(cond2 v7 §4 item 1, minus t12/t14 now landed). Estimate
~83%/~56% (rejudge21, judgement) prices t11 prod, not bridge54;
bridge54's pre-registered token is +~0.25 LTS only, 0
unconditional (rejudge21 §3) — do not re-price it here.

## Slot order (hard)

| # | Slot | Kind | Gate to start |
|---|------|------|---------------|
| 1 | t8 Coleman promotion | desk + serialized Lean instantiation, main only for check; no CAS by default | bridge54 EXIT recorded (§0); main pins Lean target + S1a/S1b/S1c, B1/B2/C1/C2 values |
| 2 | Bridge extension t10+t11 (54→68) | generator edit + serialized Lean check, main only | Slot 1 check EXIT recorded (either exit criterion priced, §1); queue-exact sheet for t10/t11 written |
| 3 | t15 EXIT:4 fork execution | Jason decision, then at most one CAS slot | Decision recorded pre-launch (§3) |

Parallel lanes that consume no serial slot, starting immediately:
t8 desk audit (slot 1's steps 1–4 on paper), t10/t11 bridge
queue-exact sheet + input sha pins, t15 fork decision solicitation
+ structural/worst-reps pricing, C13 Q-verifier/adjudication desk
work (§4). Anything CAS/Lean may not parallelise. A failure in an
earlier slot does not auto-promote a later slot into its place
without re-pricing same turn; skipping a slot never extends
another slot's cap. Main may swap slots 1/2 without re-pricing
either (slot 2's check is short and generator context is fresh;
slot 1's desk work parallelises anyway) — but the swap, if taken,
is recorded, and slot 1's desk work still starts now either way.

## 1. Slot 1 — t8 promotion (authority: `drafts/t8_promotion_queue_exact.md`)

- Inputs banked, quote with labels: t8 unconditional
  (bnfcertify=1, kerDim=3), cond2 prod PASS + verifier ok=1,
  finite row now in bridge54 (`cond2_t8` etc.), Coleman Stage-1
  row on disk (`alpha0_hol_mod3=1`, prec10/guard15). Ceiling until
  this slot closes, whole: **"both halves landed, promotion
  owed"** — not true-Ann, not "t8 closed".
- Work per authority sheet: basis-factor/pivot audit → exact lift
  `α = ω₀ + c·ω₁₃`, `c ≡ 19980 (mod 3^10)` → S1a/S1b/S1c +
  B1/B2/C1/C2 theory labels (main supplies values; never invented,
  never j0 — α₀-unit/c_e polygon criterion) → single-row fused
  certificate (no vacuous log fill, no two-row rank substitution,
  generator-transcribed, no hand-edited JSON/row tables) →
  serialized Lean instantiation EXIT:0, axioms standard-only.
  No new CAS/export slot by default; any re-export is its own
  serialized CAS slot at cap 900s judgement, never silent.
- Why first: cheapest true-Ann-on-slice candidate and the template
  every later promotion copies; a shape defect found here is found
  on an unconditional curve, not a GRH one. Pre-registered token
  (rejudge21 §3): full predicate +~0.5/+~0.5; desk work alone, or
  promotion quoted without S1 labels, is not a move.
- Exit criterion (exactly one): **pass** — t8 true-Ann quotable
  with labels (unconditional, `alpha0_hol_mod3=1`, prec10/guard15),
  still owing bridge/LTS wiring before "t8 closed"; **or logged
  shape defect** repricing later promotions before any of them
  start. Anything short leaves the ceiling and counts unchanged.
- Decision points: (a) main pins Lean target/command + theory-field
  values before the check — the authority sheet deliberately does
  not guess them; (b) S1a/S1b audit defect ⇒ promotion pauses at
  that gate, finite layers stay banked, label travels, token
  −~0.25 per rejudge21; (c) enlarging Γ restates S1c +
  orthogonality target before any consumption; (d) Route B
  (generator search) staffed only on a logged Route-A failure —
  main/Jason decision, precision EXIT:4 is not that failure.

## 2. Slot 2 — bridge extension t10+t11 (54→68)

- Precondition: §0 sha/count re-verified; a t10/t11 queue-exact
  sheet exists first (pattern: `drafts/bridge_t12t14_queue_exact.md`)
  pinning frozen inputs — t10 prod export/Selmer shas (s=2,
  N=1340/1350, GRH=1, isoUsed=0, verifier ok=1), t11 prod export
  sha `e0eef35b…` + Selmer sha `dc21cc7a…` (s=4, N=4030/4040,
  GRH=1, isoUsed=0, verifier ok=1, benign-tolerance Lmax=3957 vs
  diag 3958) — any mismatch = stop, re-pin by human, never edit
  registry to match. Both curves in **one** slot: each adds 7
  theorems (shape/cond1/ker/sigmaD0/cond2/excluded/enumeration),
  combined target **68 theorems**; splitting into two slots buys
  nothing and doubles check overhead. Registry rows insert before
  `t4` (`t4` stays last); never hand-edit the generated `.lean` or
  any JSON; `--allow-synthetic` / `--allow-y-missing-pi2` banned,
  never pass `--t4-selmer`.
- **Enum-Nodup decision, pre-registered:** precedent is s≤6 →
  Nodup on (C19 s=6, t14 s=6), s=7 → off (t12). t10 s=2 and t11
  s=4 both take `enum_nodup=True`; record the branch in the slot
  report. If either enumeration blows the check cap, drop that
  curve's flag back per design, recorded — not patched in-slot
  with imports.
- Acceptance (all, same slot): staged emits/refusals per queue
  sheet (diag-export refusal, grh null/false refusal — GRH
  relaxation must not leak from `CERTIFY_BACKED={t5,t6,t8}` —
  Selmer iso/dep/kerDimUpper/certify mutations, σ/Y bit-flips),
  L1+bridge54 regression byte-identical, `--check` PASS, diff
  audit vs bridge54 (allowed: header lines, new sections; all 54
  theorems byte-identical), serialized Lean check main only,
  swarm quiesced, plain `lean` 4.34.1 on the import-free bridge
  (no Mathlib import, no `lake build`), axiom gate over all 68
  (new cond2/excluded ⊆ {propext}, rest none; red-flag axioms =
  stop), mutation controls fail EXIT:1 (including any bridge54
  mutations still owed per §0).
- Ceilings: t10/t11 rows are GRH-conditional Stage-1 finite
  layers — landing them closes neither curve nor H2, removes no
  GRH-removal/S1*/Coleman obligation. After this slot the finite
  layer covers every CAS-landed cond2 row; remaining cond2 gaps
  are t9 (cond1=0 route), t15 (fork, slot 3), t16–t18 (repriced
  lanes), C13 certificate-grade status (§4). Token (rejudge21 §3):
  +0/+0 — not the last curve completing the finite layer while
  t9/t15 are open, so no +0.25 LTS; quote it as claim hygiene.
- Decision points: (a) sha drift at start = stop/re-queue;
  (b) check over cap = enum-flag drop-back above, recorded;
  (c) slot 1 outcome does not change this slot's inputs — do not
  fold a t8-promotion section into the bridge file.

## 3. Slot 3 — t15 fork (authorities: `drafts/t15_exit4_fork.md`, `drafts/t15_worst_reps_design.md`, `drafts/t15_structural_diag.md`)

State: diag N=3460 EXIT:4 at rep32 depth1, hidden loss 4024 >
budget 3392, no RESULT/export — GRH-conditional, Stage-1,
diag-not-prod; **no t15 cond2 claim, not a cond2 failure, no
auto-rerun.** Structural diagnosis on record: same mechanism as
t11-v7 amplified ~1.9× at depth 1, loss split d0/addition/halve
≈ 9%/59%/32%; fork Lmax ≈5040–5829 vs slope-scaled ≈7000–7500
disagree by >1500 bits, and rep16 d2/d3 increments discriminate
at roughly half the rep32 price. The decision is *solicited now*,
in parallel with slots 1–2; CAS execution runs last so a cap
decision never starves slots whose N already fits cap. Token
(rejudge21 §3): fork resolved + diag EXIT:0 finite Lmax verifier
ok=1 +~0.5 (+~0.25 more inside cap via worst-reps/structural or
Lmax ≤ forecast−500); fork undecided across further swarms −~0.25,
armed — soliciting early is what disarms it.

Jason decision points (record choice pre-launch, never in-slot):

1. **Option A — full tree N≥5190:** only with an explicit cap
   raise to 2700–3600s named as such (at cap 1800 no N fits: loss
   and wall both bind; success still owes a second, prod, cap
   decision). One-shot preference must accept both.
2. **Option B — worst-reps-only diag (recommended):** reps 16,32
   at N=6200/6210, cap 1800, gp-timeout 600, diag-only, export
   discarded, no verifier step, claims nothing; measures Lmax and
   prices the unavoidable cap decision. Accept subset-diag
   semantics (constancy over reps actually run; RESULT tokens
   subset-scoped, never quoted bare) before launch.
3. **Option C — structural / park:** desk diagnosis (scaled-
   coordinate addition, per-v2-class precision allocation,
   checkpointed assembly) with zero CAS slots, and/or park t15
   behind t16–t18 repriced lanes. No cap decision needed to start;
   parking is a decision, recorded, not drift.
4. **Cap discipline under any option:** no in-slot cap extension;
   EXIT:4/124 returns to this fork with the new censored bound —
   it does not escalate N or cap automatically, and EXIT:4 at
   N=6200 does not authorise N=6400.

Default if Jason does not override: **B + C desk audit in
parallel**, executed in slot 3; A only on explicit cap-raise
approval.

## 4. Parallel light lane — C13 certificate-grade status

Desk/light work, no serial slot: run the owed C13 Q-verifier
(light Python, main-held, own log) and adjudicate the Selmer
verifier FAIL before `cond2_c13` is quoted certificate-grade or
`curve_B` shrinks (cond2 v7 §4 item 1; [269] audit owed). Until
then every C13 quote carries "finite row transcribed, not
certificate-grade, GRH-conditional". If adjudication finds a data
defect, it reprices slot 2's diff-audit assumptions same turn —
it does not silently edit the bridge.

## 5. After these slots (not ordered here)

Coleman promotions steps 2–5 copying slot 1's template (only after
its exit criterion fires), t9 ker-σ adjudication / enlarged-Γ /
pair-check before any t9 halving, t16–t18 repricing and diag
lanes, GRH removal (δ ≤ slack; certify cliff t8→t9 on record,
longer caps are Jason machine-commitment decisions), small-t
{3,4,5}, GateCert3/pronic/assembly wiring, LTS packaging
(B1/B2/C1/C2 theory fields). Each gets its own queue sheet when
its predecessor slot lands; this sheet does not pre-authorise
them. Update STATUS/plan/README/OBLIGATIONS/agents.md on any
material change above; nothing committed/pushed/submitted without
Jason approval.

## Friction footer

- Trouble: bridge54 landed while `cond2_rows_landed_v7.md` (same
  swarm cycle) still listed t12/t14 finite-Lean as owed, so the
  "owed" queue had to be recomputed by subtracting the bridge's
  curve list from v7 §4 rather than read off one sheet. Rule: a
  bridge landing and the rows-landed sheet that prices it must
  name each other's sha/count in the same turn, or the next-slots
  sheet inherits a stale owed-queue.
- Trouble: bridge54's check/axiom logs record EXIT and axiom
  split but no mutation-control results, unlike L1's fold — the
  integrity quote for 54 is one leg shorter than for 40. Rule:
  serialized-check logs carry a mutations line (count + EXITs) in
  the same log, so "landed" never needs a second source.
- Guessed: slot 1-before-2 ordering (t8 template value + token
  outweigh generator-context freshness; main may swap, §0 table);
  t10/t11 in one slot at 68 theorems with both enum-Nodup on
  (s=2/s=4 vs s≤6 precedent — queue-exact sheet confirms counts
  and warnings before launch); C13 verifier as light lane rather
  than serial slot (Python verifier, no gp — if main prices it
  heavy, it queues behind slot 2).
- Rule kept: one next-slots sheet per landed predecessor, naming
  slot order, start gates, Jason-vs-main decisions, and a
  pre-registered estimate token or explicit not-a-move for every
  row of the slot table; soliciting a decision early never moves
  its execution early.
