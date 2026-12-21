# Next slots after t12 prod — L1 vs t14 diag N=6680 vs t11 prod, gated on loss reconciliation

H2 swarm41 9/10, 2026-12-20. Planning only; authorises no run.
No Lean/git/CAS run by this agent; nothing committed/pushed/submitted
without Jason approval. Supersedes `drafts/next_slots_after_t12diag.md`
(swarm40 9/10) ordering — its slot 2 (t12 prod) has landed and its
slot 1 (L1 "minutes") is repriced below.

## 0. State at writing (measured)

- **t12 prod landed, claim held.** `drafts/halving_t12_prod_v7_n1970_20261220.log`:
  START 2026-12-20T12:54:32Z, mtime 13:00:09Z ⇒ wall ≈337s (inside
  swarm40's 140–410s band). `RESULT stoll_q t=12 s=7 cond2=1
  tag=q_computed depth=4 |Y|=4 N=1970/1980 stable=1 constancy=mod4
  calib=1 GRH=1 isoUsed=0`, `EXIT:0`; Q-verifier
  `drafts/stoll_q_t12_prod_v7_verify_20261220.log` ok=1 VERIFY_EXIT:0;
  `REPRO depth=4/4 Y_equal=True acceptance={...overall: True}
  excluded=[]`; `LOSSCHECK ... Lmax=1889 cert_nodes=30 cert_min=100`
  (cert gate ≥56 met).
- **Exact-loss gate NOT met** (`t12_prod_queue_exact.md` §3.2):
  prod per-depth `{0:115, 1:873, 2:1460, 3:1869, 4:1889}` vs diag
  `{0:116, 1:875, 2:1464, 3:1876, 4:1896}` (prod log NOTE line).
  Deltas: −1/−2/−4/−7/−7. All shifts ≤0 (benign direction),
  Y/depth/verifier unchanged. Main NOTE 13:00Z: prod claim wording
  held pending swarm41 reconciliation; **no t14 launch until
  reconciled**. `drafts/t12_loss_shift_reconcile.md` (7/10) still
  IN PROGRESS / verdict TBD at writing.
- **L1 not landed**: generator sha `230c9264…b8c`,
  `ORDER=["c7","c13","t6","t8"]` (L91), bridge 26 theorems
  sha `2f5b94d1…231`, no t5c19 check log. Main already deferred L1
  once: t12 prod START header carries
  `order-flip=L1-deferred-one-slot-generator-patch-not-cheap`.
- No t11 prod or t14 halving log exists yet.

## 1. The gate: loss reconciliation decides the order

The reconciliation verdict is the first slot, and it is light
(log-parse, already running in swarm41). Do not start a long
main-held slot merely to fill the wait: if L1 starts now and the
verdict lands benign mid-patch, t14 queues behind an L1 stage
boundary anyway (in-run sheet permits pausing only at stage
boundaries), converting a minutes-long wait into an hours-long
delay of the critical-path CAS. Exception: if reconciliation
stalls (>~30 min with no verdict) or main independently has a
long hold, L1 may start — it is the only candidate ungated by
the loss question (its inputs are C7/C13/t6/t8/t5/C19; t12 is not
an L1 curve).

| verdict | order |
|---|---|
| **Benign** (loss is N-dependent / shift explained, precision story intact) | **1. t14 diag N=6680 → 2. L1 → 3. t11 prod** (gate amended, §4) |
| **Break / unexplained** | **1. L1 → t14 and t11 both held** pending diagnosis; t12 prod claim stays held, quote neither t12 run as prod |
| **Inconclusive / needs a rerun** | **1. L1**, CAS lane held; rerun priced only after diagnosis, never auto-queued |

Benign-branch bookkeeping (main, same turn as verdict): t12 prod
claim wording restored only with the amended-gate note attached
(exact-loss gate was not met as written — do not retroactively
claim it was); t14 anchor uses `Lmax_t12 = max(1896 diag, 1889
prod) = 1896` (conservative), so
`N_final = max(6680, ceil10(64+1.3·(27/23)·1896)) = max(6680, 2950)
= 6680` — floor stands, no Jason-ceiling (>8000) decision
(`t14_diag_queue_exact.md` §2).

## 2. L1 repriced — realistic wall is hours, not minutes

Prior sheets priced L1 at "minutes (~10s lean check)"
(`next_slots_after_t12diag.md` §1, `next_serial_slot_order.md`
§Slot 1, the latter flagging it as guessed). That prices only
Stage 6a. L1 is the combined t5+C19(+t4 selmer-only) generator
patch, Stages 0–7 of `bridge_patch_exec_plan.md` via
`bridge_patch_staged_exec.md` / `lean_L1_queue_exact.md`,
main-only, foreground, sole writer of the 1197-line generator.
Critically, **Stages 1–3 have no literal patch**: staged-exec
gives a checklist, exec plan gives prose; the executor authors
the code. Detail:

- **Stage 1 — registry + predicates**: `ORDER` → 7 entries
  `[c7,c13,t6,t8,t5,c19,t4]`; `CERTIFY_BACKED={"t5","t6","t8"}`
  (t4 deliberately absent); three complete registry rows (t5
  zone3/localDim11/s=2, c19 B/localDim39/s=6/isoUsed=1/
  kerDimUpper=7, t4 selmer-only tag/disk=None), each with all
  three `*_note` fields + `expected_n_pair` [900,910]/[200,210]
  + certify expectations; predicate unification at ~8 shared
  sites (grh-null L307, certify L345, selmer-mandatory L1118,
  shape Nodup L604, `data_section` L530–544, `ker_theorem`
  L626–639, render cond2 paras L1041–1065 — t6/t8 para must stay
  keyed on `{"t6","t8"}` explicitly or t5 is swept into a false
  sentence — header evidence L951–973 + intro L834), all while
  keeping C7/C13/t6/t8 emitted bytes identical.
- **Stage 2 — Findings A/B/C gates**: provenance `expected_*`
  exact-int checks in `validate_selmer` (not `validate_q`, so
  selmer-only PASS cannot print on drift); `expected_n_pair`
  gate in `validate_q` (both diag exports must refuse);
  strengthened explicit-`grh=false` certify triple; load-bearing
  `--t4` refuse in `main` before selmer-mandatory/`validate_q`.
- **Stage 3 — header/render text**: dynamic gates 4 (t5) / 5
  (C19) in ORDER order (gate-3 stale fix explicitly excluded);
  `.get`-gated frozen-inputs extras; `allCoeffs` doc by max s
  present (s≤2 / s≤3 byte-identical / s≤6 only with C19).
- **Stage 4 — test matrix** (`/tmp` only): regression emit
  byte-identical `2f5b94d1…231` first; staged positives 33/7,
  33/7, combined 40/8; 3 selmer-only positives; 6 scripted
  no-mutation refusals **plus ~25 mutated-input refusals that
  are listed but not scripted** (grh/branch/iso/dep/certify
  mutations per curve, sigma/Y bit-flips, swapped Selmers,
  selmer-only drift — each needs mutated file + re-pinned
  `selmer_json_sha256` + sentinel `--out` assertion).
- **Stages 5–7**: real emit + `--check` (40 theorems,
  warnings=8, diff shape exact); Stage 6 serialized Lean —
  **six** Lean invocations (check, axioms over 40, 4 mutations
  each requiring EXIT:1), swarm quiesced, memGate 300Mi before
  each heavy step; Stage 7 docs across STATUS/plan/README/
  OBLIGATIONS/agents.md with per-curve claim ceilings.

Realistic wall (main-held elapsed, first attempt, no stage
failure): Stage 0 ~5 min; Stages 1–3 authoring 45–90 min;
Stage 4 harness+matrix 20–40 min (mutated refusals are the
long pole); Stage 5 ~5 min; Stage 6 ~10–20 min (6× ~10–30s
Lean by t6t8 precedent + setup/gates); Stage 7 ~10–20 min.
**Total ≈1.5–3 h; ~60–90 min only if Stages 1–3 land clean
first try.** Any regression churn or matrix red adds a
fix–re-emit–recheck loop inside the same slot. This is the
longest slot on the board — longer than t14 diag — and it
blocks the CAS lane for its whole duration because it is
main-held. Its value is real (banks t5+C19 into the bridge
26→40 theorems; the generator path every later curve, incl.
t11/t12/t14, must pass; pin-drift risk on 13 shas grows per
swarm), but it produces no new mathematical information and
nothing downstream waits on it this week. Hence: after t14,
before t11 — and first only when the CAS lane is gated off.

## 3. t14 diag N=6680 — first CAS slot on a benign verdict

Only candidate producing new mathematical information: its Lmax
prices t14 prod and anchors degree-scaling for t15–t18.
Queue-ready per `t14_diag_queue_exact.md`: toy+calib N=180
(~10–25s each), then one diag tree N=6680/6690, cap 1800s,
`--gp-timeout 600`, memGate 300Mi, GRH-conditional,
diag-not-prod. Wall: central ~1200–1600s, slot budget 30 min
(`cas_wallclock_ledger.md` §3); 1800s cap tail is real
(~coin-flip), cap raise is a Jason decision before launch,
never in-slot. EXIT:124 = record + reprice, no extension.
Prod priced afterwards from its own diag, never auto-queued.
It goes before L1 not because L1 matters less but because
30 min of CAS unblocks the whole remaining cond2 lane, while
L1-first would delay that by 1.5–3 h for zero CAS information.
Precondition beyond benign verdict: main can hold the full
30-min slot (detached deaths are the documented failure mode);
if main's hold is <30 min, do not start t14 — see §5 filler.

## 4. t11 prod — last, and only with an amended loss gate

N=4030/4040, ~400–456s (diag 456.0s @N=4200), cap 1800s,
queue-ready per `t11_prod_queue_exact.md`. Claim hygiene only:
diag already cond2=1 + verifier ok=1; nothing waits on the
prod export. **Its §3.2 acceptance gate has the same
exact-loss trap t12 just hit** — per-depth maxima must equal
259/2153/3377/3919/3958 exactly, "any change = precision story
broken". Launching t11 prod before the reconciliation verdict
would risk a second held claim and compound the diagnosis;
launching it after a benign verdict without amending §3.2
would repeat the trap. So: benign verdict ⇒ main amends the
t11 gate to the reconciled loss criterion (whatever 7/10
establishes: e.g. Y/depth identical + losses within the
explained shift band + cert_min ≥52 + verifier ok=1) **before**
launch, recorded in the START header. Break verdict ⇒ t11 held
with t14 (same driver, same gate family). If main/Jason judge
diag+verifier sufficient, drop t11 prod outright rather than
deferring indefinitely (swarm40 §Slot 4, unchanged).

## 5. Order flips (pre-registered)

- **Reconciliation benign + main hold ≥30 min:** t14 → L1 → t11.
- **Benign + hold <30 min but ≥~10 min:** t11 prod (amended
  gate) as filler; t14 next long hold; L1 after t14. Do not
  start L1 in a short hold — stage-boundary pausing strands a
  half-patched generator across runs.
- **Break/inconclusive:** L1 first (only ungated slot); CAS
  held; diagnosis before any reprice.
- **L1 pin drift / regression churn / matrix red:** stop at
  stage boundary, rollback generator from `/tmp` backup if
  Stages 1–4; CAS lane (if benign) not held hostage — t14/t11
  proceed, L1 re-queues.
- **t14 toy/calib red or memGate FAIL:** t11 (amended gate)
  fills; t14 re-queues at same N=6680, no silent change.
- **Any sha pin drift in any slot:** stop that slot,
  reprice/re-queue; never silent prod/diag/patch on new code.

## 6. What this does not do

No curve/Branch/H2 closure; no t12 prod claim until the
reconciliation verdict + amended-gate note; no GRH removal
(t14/t11 GRH-conditional; L1's t5 unconditional-via-certify and
C19 GRH+iso labels stay separate per exec plan Stage 7); no
Coleman true-Ann; t14 diag PASS would still leave prod +
identification + Lean wiring owed. This sheet orders slots;
it runs none of them.

## Friction

- L1 was carried as "minutes" through three ordering sheets
  because only the 10s Stage-6a Lean check was ever measured;
  Stages 1–3 are unscripted code authoring against prose, and
  ~25 of the Stage-4 refusals are listed but not scripted.
  Main's `order-flip=...generator-patch-not-cheap` header shows
  the repricing happening ad hoc at launch time. Fix: queue
  sheets price every stage, and a slot whose core step is
  "apply prose checklist" is labelled authoring, not execution.
- The exact-loss acceptance gate (§3.2 in both prod sheets)
  encoded an untested N-independence assumption as a hard
  equality; first minimal-N prod falsified it in the benign
  direction and now gates two downstream slots. Fix: prod
  gates state the invariant actually needed (Y/depth/cert/
  verifier) plus a pre-registered loss-shift tolerance, so a
  benign shift is a recorded observation, not a held claim.
- Ordering sheets keep multiplying (swarm37, swarm40, this
  one) because each landing invalidates the previous order.
  A single living queue file owned by main, updated in place
  per landing, would beat a new sheet per slot — same
  observation as swarm40, still unimplemented.
- Guessed: L1 stage walls (no measured precedent for
  generator-patch slots; bands are authoring-speed estimates),
  reconciliation stall threshold (~30 min), t11 loss shift
  behaviour under the amended gate. Measured: t12 prod wall/
  RESULT/losses, L1 unlanded state + pins, t11 diag 456s,
  t14 N arithmetic.
