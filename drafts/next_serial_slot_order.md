# Next serial-slot order after t12 retry1 — L1, then t14 diag, then t11 prod (swarm37 10/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. This sheet
orders the three candidate serial slots; main/Jason authorise
each launch. One heavy CAS at a time; Lean checks serialized,
main only.

## 0. State at writing (measured)

- **t12 diag retry1 running**: `drafts/halving_t12_diag_v7_n5700_retry1_20261220.log`,
  START 2026-12-20T12:07:55Z, pid 858381 (timeout 1800 wrapper),
  N=5700/5710, s=kerDim=7, T=56, reps 4..32 mod4, GRH-conditional
  diag-not-prod, memGate PASS at launch (avail 339Mi ≥ reqFree
  300Mi). Prior attempt died with parent run, no RESULT/EXIT,
  max loss seen 674 — retry1 is a fresh tree, not a resume.
  At check: still in depth-0 pairing/halve, avail **216Mi**,
  swap 343Mi used of 1.0Gi, total RAM 7.8Gi.
- **t11 prod gate cleared since pricing**: `drafts/t11_prod_price.md`
  §3 verifier patch has landed — `drafts/stoll_q_t11_diag_v7_verify2.log`
  gives `consistent=1 ok=1 VERIFY_EXIT:0` on the diag export
  (sha `cf035121…541`), and t6/t8/t10 v7 verify2 logs exist as
  controls. Prod price stands: **Np=4030/4040**, Lmax=3958, T=52,
  GRH-conditional. Remaining gate is only the main/Jason decision
  (§2: prod is claim hygiene; skipping it is legitimate, relabelling
  diag is not) plus sha-pin recheck at launch.
- **Lean L1 staged and check-ready**: `drafts/lean_L1_queue_exact.md`
  — t5+C19 bridge extension, 26→40 theorems, exact Stage 0–7
  commands, 13 sha pins, plain `lean` import-free (t6t8 precedent
  EXIT:0 in 10s). Not yet landed (ORDER still 4-curve at authoring).
- **t14 diag repriced, cond1 landed**: `drafts/cond2_remaining_queue.md`
  §3 — cond1=1, s=kerDim=6, isoUsed=0, T=64, diag **N=6680**
  (budget 6616) by `ceil10(T+1.3·(e/21)·3958)`, inside the old
  v6 ceiling 8000; the swarm26 NO-GO sheet
  (`drafts/t14_halving_diag_pricing.md`) is superseded on both its
  gates (v3 export + verifier PASS landed; t11 veto resolved by
  v7 cert). Sequential reprice rule: t14 N recomputed from t12's
  measured Lmax before launch; larger number governs.

## 1. Order

```
slot 0 (light, no CAS/Lean): t12 retry1 closeout — verify + Lmax extraction
slot 1: Lean L1 (t5+C19 bridge, main only, serialized)
slot 2: t14 diag N=6680 (or repriced-up from t12 Lmax), toy+calib first
slot 3: t11 prod N=4030/4040 + Q-verifier same slot
```

### Slot 0 — t12 closeout (immediate on retry1 exit, minutes)

Grep RESULT (missing RESULT = failure regardless of EXIT),
Q-verifier on the retry1 export to a new log, extract per-depth/
per-stage Lmax, depth, |Y|. This is light Python/grep only and
gates slot 2's price; it must not be skipped or deferred behind
a heavy slot, because slot 2's N depends on it and a censored
t12 loss flips the order (§2).

### Slot 1 — Lean L1 first

Rationale, in weight order:

1. **Cheapest slot, deterministic outcome.** Import-free `lean`
   check ~10s by t6t8 precedent; Stages 0–5 are sha checks, a
   generator patch, and a test matrix. Expected wall-clock is
   minutes, vs ~456s measured for the t11 diag tree and unknown
   (cap 1800s) for t14 at N=6680/s=6. It delays the CAS lane
   least of the three.
2. **Pin-drift risk grows with delay.** L1 is pinned to 13 shas
   (generator, bridge, 10 emit inputs, refusal inputs). Every
   intervening swarm that touches `gen_cond2_bridge.py` or an
   export invalidates the sheet and forces a re-queue. Neither
   CAS slot has this decay: t11/t14 prices depend only on driver
   + Selmer shas, which no queued work edits.
3. **It banks two curves into the bridge** (t5 unconditional
   zone3 slice, C19 modulo GRH+iso row) and exercises the
   generator's t5/C19 gates — the same generator path every later
   curve (t11, t12, t14…) must pass through. A generator surprise
   is better discovered now, on known-good exports, than after
   two more CAS trees land waiting on it.
4. **Memory:** L1's Stage 0 requires no `gp|lean|lake|sage` live,
   so it cannot overlap retry1 anyway; running it first after
   retry1 gives the box a light interval to reclaim the 216Mi
   avail / swap pressure before the next 300Mi-gated CAS launch
   is even evaluated (§3).

Gates: `lean_L1_queue_exact.md` verbatim — Stage 0 pins, Stage 4
matrix green (33/7, 33/7, 40/8, diag refusals) before Stage 5
emit, Stage 6a EXIT:0 at recorded sha, 6b axioms ⊆ {propext},
4 mutations EXIT:1. Any pin drift = stop and re-queue, not
improvise. Claim ceilings per that sheet §"Claim ceilings";
docs fold-in only after Stage 6 green.

### Slot 2 — t14 diag second

Rationale:

1. **Only slot that produces new mathematical information.**
   t14's Lmax prices t14 prod and is the second anchor (after
   t12) for the degree-scaling formula that budgets t15–t18
   diag N (7180/7670/8170/8660). Every downstream CAS slot's
   price quality depends on it; t11 prod's outcome changes no
   other slot's price or gate.
2. **Critical-path position.** Serial cond2 order is
   t12 → t14 → t15 → … (`cond2_remaining_queue.md` §3); t14 is
   the head of the remaining lane. t11 is not in that lane — its
   diag already carries cond2=1 with verifier ok=1, so the lane
   is not blocked on its prod rung.
3. **Ceiling already cleared.** N=6680 sits inside the v6 8000
   ceiling, so no new Jason machine-commitment decision is
   implied unless the t12-based reprice pushes it over (§2).

Gates: slot 0 complete with t12 RESULT cond2=1, stable=1,
EXIT:0, verifier ok=1, and Lmax measured (not censored);
sequential reprice `ceil10(64 + 1.3·(27/23)·Lmax_t12)` computed
and the larger of that vs 6680 used; toy+calib EXIT:0 at the
pinned N first; START header with driver/Selmer shas, cap 1800,
`--gp-timeout 600`, depth-cap 40, memGate reqFree=300Mi PASS
checked at launch; GRH-conditional diag-not-prod label in header
and every quote. Diag landing reprices t15 before it staffs.

### Slot 3 — t11 prod third

Rationale: prod is claim hygiene (§0) — a fresh tree at priced
minimal N earning the PASS wording and a bridge-eligible export.
That is worth having, but nothing waits on it: no price, gate,
or bridge slot (L1 is t5+C19) depends on the t11 prod export,
and the diag+verifier-ok=1 evidence already supports queue
decisions. It is also the most predictable CAS slot (reproduction
of a measured tree, N=4030 < diag 4200, ~456s diag precedent),
which makes it the right filler whenever slot 2 is gated off
(§2) rather than a reason to displace slot 2.

Gates: `t11_prod_price.md` §5 all five — preflight match,
RESULT exactly as specified + EXIT:0, Lmax/per-depth table
259/2153/3377/3919/3958 reproduced, export acceptance all true
with min cert residual ≥52, Q-verifier ok=1 same slot. Driver/
Selmer sha drift from §1 pins = toy/calib rerun + reprice
decision, not a silent prod. No escalation ladder on failure.

## 2. Order flips (pre-registered)

- **t12 retry1 EXIT:4 / censored loss / stable=0 / no RESULT:**
  slot 2 is cancelled as priced — no downstream N inherits from
  a censored loss (`cond2_remaining_queue.md` §2). Order becomes
  L1 → t11 prod → t14 reprice decision (fresh main/Jason call:
  N ≥ ceil10(3/2·5700) or worst-reps, per that sheet). L1 is
  unaffected and stays first; t12 diagnosis is light reading and
  rides along, it does not take a serial slot.
- **t12 Lmax reprices t14 above 8000:** t14 needs its own Jason
  ceiling decision recorded in its START header before launch;
  until then t11 prod takes slot 2 and t14 waits — never trim
  the 1.3 factor to fit the ceiling.
- **L1 Stage 0 pin drift / Stage 4 matrix red:** L1 stops and
  re-queues; do not hold the CAS lane hostage — t14 diag (if
  slot-0 gates pass) takes the next slot while L1 is re-pinned.
  Generator fixes are sole-writer light work, not a CAS slot.
- **Main/Jason judge diag+verifier sufficient for t11:** slot 3
  is dropped, not deferred; record the decision so the prod
  price sheet stops being re-queued as pending.

## 3. Memory discipline

Box: 7.8Gi total, avail 339Mi at retry1 launch, 216Mi mid-run,
swap already 343Mi used — the 300Mi reqFree gate is doing real
work, not ceremony. Rules for slots 2–3:

- MemGate is evaluated at launch from a fresh `free -h` in the
  START header; avail < 300Mi = do not launch, full stop.
  t11 prod at N=4030 is **not** a workaround for a failed gate
  at t14's N=6680 — the gate is on free memory, not on N, and
  bypassing it by swapping in a smaller tree still launches a
  heavy CAS into a pressured box.
- If the gate fails after L1: diagnose what is holding memory
  (concurrent swarm agents are the usual suspect — quiesce or
  let them finish), recheck, then launch. No cap extension, no
  gate widening, no concurrent heavy CAS to "use the wait".
- t12 retry1 is the first memory/wall-clock datum at N≥5700,
  s≥7; record its peak behaviour (avail at exit, swap delta)
  in slot 0 closeout — it is the only evidence for whether
  t14 N=6680/s=6 fits the same envelope. Absent that datum,
  t14's memory fit is a guess and must be quoted as one.

## 4. What this order does not do

No slot here closes a curve, Branch A/B, or H2. L1 lands finite
bridge rows for t5/C19 under their label ceilings; t14 diag is
pricing data; t11 prod is a GRH-conditional Stage-1/halving PASS
row. GRH removal, Coleman true-Ann assembly, theory-bridge
fields, and Lean instantiation remain separate gates per curve.
Nothing committed/pushed/submitted without Jason approval.

## Friction

- Friction: three queue sheets each argued their own slot was
  next (t11 prod price, L1 queue, cond2 remaining queue) and
  none ranked against the others; the t11 sheet's blocking gate
  (verifier patch) cleared after it was written, so its "do not
  launch yet" verdict is now stale in the opposite direction.
  Rule candidate: when a gate named in a pricing/queue sheet
  clears, the clearing slot appends a one-line "gate cleared,
  see <log>" to that sheet the same turn, so order sheets never
  have to re-derive gate state from log archaeology.
- Friction: avail memory (216Mi mid-run) is below the 300Mi
  launch gate while a legitimately gated run is in flight, so a
  naive "gate check" during retry1 reads as failure. Rule
  candidate: memGate is a launch-time check only; mid-run avail
  is recorded as envelope data (§3), never quoted as a gate
  violation.
- Guessed: L1 wall-clock "minutes" (only the 10s lean check is
  measured; Stages 1–5 human/agent time is not); t14 memory fit
  at N=6680 (no datum above N=5700 until slot 0); t11 prod
  wall-clock ≈ diag's 456s. Order itself rests on measured
  gates/prices above, not on these guesses — §2 flips cover the
  cases where the guesses break.
