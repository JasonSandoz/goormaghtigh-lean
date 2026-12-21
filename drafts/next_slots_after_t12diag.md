# Next slots after t12 diag — L1 → t12 prod N=1970 → t14 diag → t11 prod (swarm40 9/10)

Planning only; authorises no run. Main/Jason own the serial slot
(one heavy CAS at a time, Lean main-only serialized). Nothing
committed/pushed/submitted without Jason approval. Supersedes the
ordering in `drafts/next_serial_slot_order.md` (swarm37) only by
inserting the newly priced t12 prod; its rationale otherwise stands.

## 0. State at writing (measured)

- **t12 diag landed**: `drafts/halving_t12_diag_v7_n5700_retry3_20261220.log`
  START 2026-12-20T12:29:53Z, log mtime 12:49:48Z ⇒ **wall ≈1195s**
  (inside the 900–1300s censored estimate, `cas_wallclock_ledger.md`
  §3 — scaling anchor validated, not falsified).
  `RESULT stoll_q t=12 s=7 cond2=1 depth=4 |Y|=4 N=5700/5710
  stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0`, `EXIT:0`.
  GRH-conditional, diag-not-prod, Stage-1 not true-Ann.
- **Verifier green**: `drafts/stoll_q_t12_diag_v7_n5700_retry3_verify.log`
  — `rankSigma=7 cond2=1 claimed=1 excluded=0 consistent=1 ok=1`,
  `VERIFY_EXIT:0`.
- **Lmax = 1896** (max `loss_from_N` over 280 NODE rows; argmax
  pairing_result rep32 depth4). Far below the diag's N=5700 headroom.
  - t12 prod forecast `Np = ceil10(56 + 1896 + 15) = 1970` (pair
    1970/1980) — `t12_retry3_closeout_exact.md` §3 formula.
  - t14 diag reprice `max(6680, ceil10(64 + 1.3·(27/23)·1896))
    = max(6680, 2950) = 6680` — floor stands, no Jason-ceiling
    (>8000) decision triggered (`t14_diag_queue_exact.md` §2).
- Candidates priced/queued: Lean L1 (`lean_L1_queue_exact.md`,
  `lean_L1_inrun_exact.md`), t11 prod N=4030/4040
  (`t11_prod_queue_exact.md`), t14 diag N=6680/6690
  (`t14_diag_queue_exact.md`). t12 prod has a price (above) but
  **no queue sheet yet** — writing one (pins, START header,
  acceptance gates mirroring t11 prod's) is light work that must
  precede its slot, and can ride along during L1.

## 1. Order and wallclock

| slot | job | est. wall | kind |
|---|---|---|---|
| 1 | Lean L1 (t5+C19 bridge, main only) | minutes (~10s lean check by t6t8 precedent + stage overhead) | Lean, serialized |
| 2 | t12 prod N=1970/1980 + Q-verifier | **~140–410s** (see below) | heavy CAS |
| 3 | t14 diag N=6680/6690, toy+calib first | **~1250–1650s slot; budget 30 min** (ledger §3) | heavy CAS |
| 4 | t11 prod N=4030/4040 + Q-verifier | **~400–456s** (diag 456.0s @N=4200; prod N slightly smaller) | heavy CAS |

Serial total ≈ 35–45 min plus verify/closeout overhead between
slots. Estimates are planning bands, not caps; caps stay as priced
per sheet (1800s CAS, gp-timeout 600) and are never extended
in-slot.

t12 prod estimate: scaling the measured diag 1195s@5700 down to
N=1970 gives 413s (∝N), 186s (∝N^1.75), 143s (∝N²). Cross-check
from below: t10 prod 120.2s@1340 (s smaller), t11 diag 456s@4200.
Hence ~140–410s — the cheapest CAS slot on the board, roughly
half of t11 prod and a quarter of t14 diag. First prod at s=7, so
keep the band wide; a landing outside it reprices t14+ prods.

## 2. Rationale, slot by slot

### Slot 1 — L1 first (unchanged from swarm37)

Cheapest and deterministic; pin-drift risk (13 shas) grows with
every intervening swarm, while no CAS price decays; banks t5+C19
into the bridge and exercises the generator path every later curve
must pass; light interval lets the box reclaim memory after the
1195s t12 tree before the next 300Mi-gated CAS launch. Gates per
`lean_L1_queue_exact.md` verbatim. During L1, light agents write
the t12 prod queue sheet (no CAS/Lean overlap).

### Slot 2 — t12 prod N=1970 second (new; ahead of t14)

1. **Cheap insurance before the expensive slot.** t14 diag is
   21–28 min with real 1800s-cap tail risk (ledger §3). t12 prod
   costs ~3–7 min and is the only check that the Lmax=1896 anchor
   — on which the t14 floor decision and all t15+ pricing rest —
   reproduces in a fresh minimal-N tree. If prod's per-depth
   losses/depth/|Y| diverge from diag, that is a stop-and-diagnose
   signal *before* burning the t14 slot on a suspect anchor, not
   after. Delay imposed on t14 is <25% of t14's own slot.
2. **Banks the largest s so far.** s=7 is the biggest kerDim
   banked to date; a prod PASS earns the claim wording and a
   bridge-eligible export for t12 while the diag context (shas,
   reps, loss table) is fresh. Diag is never relabelled prod.
3. **Validates the overshoot lesson.** Diag N=5700 vs Lmax 1896
   means the sequential-reprice formula is now very conservative
   at t12; prod at 1970 tests whether minimal-N trees behave
   (constancy mod4, stable=1) at s=7 — directly relevant to
   whether t14's 6680 floor (also ~2.3× its repriced 2950) could
   later be trimmed, though no trim is proposed now.

Gates: queue sheet written + sha pins rechecked at launch;
memGate reqFree=300Mi PASS; GRH-conditional label in START header;
acceptance = RESULT cond2=1 stable=1 EXIT:0, depth/|Y|/loss table
reproduces diag, Q-verifier ok=1 same slot. Failure = record +
diagnose, no escalation ladder, t14 slot held (§3).

### Slot 3 — t14 diag third

Only slot producing new mathematical information: its Lmax prices
t14 prod and anchors degree-scaling for t15–t18 diag N. Head of
the remaining serial cond2 lane (t14 → t15 → …). It goes after
t12 prod not because it matters less but because it is the long,
cap-risky slot and the two slots ahead of it total <~10 min while
removing pin-drift (L1) and anchor (t12 prod) risk. Gates per
`t14_diag_queue_exact.md` §2 with N_final=6680 as computed in §0;
toy+calib EXIT:0 first; diag-not-prod labelling throughout; prod
priced afterwards from its own diag, never auto-queued. Cap expiry
(EXIT:124) = record + reprice decision, no in-slot extension.

### Slot 4 — t11 prod last (unchanged)

Claim hygiene: diag already carries cond2=1 with verifier ok=1;
nothing (price, gate, bridge slot) waits on the t11 prod export,
and unlike t12 prod it insures no downstream slot. Most
predictable CAS slot, so it is the designated filler whenever a
slot ahead is gated off. Gates per `t11_prod_queue_exact.md`.
If main/Jason judge diag+verifier sufficient, drop it outright
rather than deferring indefinitely.

## 3. Order flips (pre-registered)

- **L1 pin drift / matrix red:** L1 re-queues; t12 prod (once its
  sheet exists) takes slot 1 — CAS lane not held hostage.
- **t12 prod sheet not ready when L1 finishes:** do not idle the
  CAS lane; t14 diag takes slot 2 and t12 prod slots after it,
  ahead of t11 prod. (Sheet is light work; this should not happen.)
- **t12 prod fails/diverges:** t14 diag held pending diagnosis —
  the anchor it prices from is in question. t11 prod may fill the
  slot only if diagnosis is light reading, not a tree.
- **t14 toy/calib red or memGate FAIL:** t11 prod fills; t14
  re-queues at same N, no silent change.
- **Any slot's sha pins drift:** stop that slot, reprice/re-queue;
  never silent prod/diag on new code.

## 4. What this does not do

No curve/Branch/H2 closure; no prod claim for t12/t11 until their
trees land and verify; no GRH removal (all three CAS slots
GRH-conditional); no Coleman true-Ann; t14 diag PASS would still
leave identification + Lean wiring owed. This sheet orders slots;
it runs none of them.

## Friction

- t12 prod arrived priced-by-formula (1970) with no queue sheet,
  while t11 prod/t14 diag have full sheets — the cheapest slot is
  the least launch-ready. Fix: prod queue sheet is written in the
  same swarm that lands a diag closeout, not discovered missing at
  ordering time.
- Diag wallclock had to be reconstructed from START timestamp +
  log mtime; no end timestamp in the log (ledger §4 already flags
  this). 1195s is ±seconds, fine here, but every ordering sheet
  re-derives it. Footer `END <ts> wall=<s>` would end this.
- Three ordering sheets now exist (swarm37, retry3 closeout §4,
  this one); each supersedes partially. A single living queue file
  updated in place would beat a new sheet per landing — but only
  if main owns it, else it becomes a fourth stale copy.
