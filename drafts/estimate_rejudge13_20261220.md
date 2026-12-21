# H2 estimate re-judge 13 — 2026-12-20 (swarm38 10/10)

Scope: this file only. No Lean, no git, no CAS; nothing
committed/pushed/submitted. Judgement estimate, not a result.
H2 remains **open**. Prior: `drafts/estimate_rejudge12_20261220.md`
at **~82% unconditional (78–87%) / ~55% LTS-submittable
(50–60%)**, scored ~82.5/~55.0, which pre-registered (§4,
Down): "a second silent death of a heavy CAS job with no
RESULT/EXIT (−~0.5, §1.2's quarter-point was priced as an
incident, a recurrence is a reliability property)". This sheet
prices exactly that landing: **t12 diag retry1 died the same
silent way as attempt 1; retry2 relaunched IN-RUN main-held**.
This is a process event, not a math event. No t12 RESULT,
t11-prod, veto, iso, GRH-removal, Coleman, theory, or assembly
landing is counted here.

## Headline

- **~82% unconditional** (range 78–86%), scored ~82.0.
- **~54% LTS-submittable** (range 50–59%), scored ~54.5.

Net −~0.5/−~0.5 on 82.5/55.0: the pre-registered recurrence
clause fires in full, no more and no less (§1). Unconditional
headline holds at 82 by rounding; LTS headline drops a point
because it sat on the integer. That asymmetry is arithmetic,
not signal — both scored values fell the same half point, for
the same operational reason. Ceiling −1/−1 (the serial-slot
envelope is now a measured reliability property, cap #2);
floor unchanged (fail-closed behaviour held again: no false
RESULT was manufacturable from either truncated log).

## 1. What moved: retry1 death (−~0.5/−~0.5, process not math)

Landed (as an event, not a result): t12 diag v7 N=5700 retry1,
START 2026-12-20T12:07:55Z, pid=858373, cap1800,
gp-timeout600, memGate=PASS at avail=339Mi, driver sha256
`5aacec3d…21a7f9`, GRH-conditional diag-not-prod
(`drafts/halving_t12_diag_v7_n5700_retry1_20261220.log`).
It reproduced attempt 1's depth-0 nodes deterministically
(same pairing vectors, same halve losses: rep4 loss 20,
rep8 loss 52, rep12 loss 20, rep16 loss 84, all ≪
loss_budget=5644, half_certs verifying at residual
min_abs_prec 5596–5680), then stopped mid-depth-0
(last node rep20 pairing_result); **no RESULT, no EXIT,
no FAIL**. Retry2's header records the verdict on both
deaths (`drafts/halving_t12_diag_v7_n5700_retry2_20261220.log`,
START 12:11:32Z): "IN-RUN main-held (detached died twice at
parent run end: attempt1 pid857206, retry1 pid858373
last_write2026-12-20T12:10:29Z no_RESULT_no_EXIT)", same
pinned shas, cap1800, gp-timeout600, avail=337Mi. Retry2 was
running (depth 0) at pricing time; nothing beyond
"relaunched main-held" is quotable from it.

Why exactly −0.5, the pre-registered price:

- **The clause's predicate is met verbatim.** Second silent
  death, no RESULT/EXIT. Rejudge12 §1.2 charged −0.25 for
  attempt 1 explicitly as an incident and armed −0.5 for a
  recurrence; discounting now would retroactively convert
  that hedge into cheap talk and break the ledger's one
  discipline (pay pre-registered prices in both directions,
  as §1.1 of rejudge12 paid the +0.5 restoration in full).
- **It is process, not math — so not more than −0.5.** Not
  EXIT:4, not saturation, not a constancy split, not a cert
  failure: the −0.75 saturated clause still does not fire,
  and retry1's partial losses (≤84 at depth 0) price no Lmax
  in either direction, exactly as attempt 1's ≤674 did not.
  Deterministic reproduction of depth 0 across three launches
  at pinned shas is, if anything, weak evidence the driver is
  stable; the failure sits entirely in job lifetime
  management (detached process reaped at parent run end).
- **Cause identified + mitigation taken caps the charge.**
  Attempt 1 was "cause=parent_run_end_or_unknown"; now the
  mechanism is named (detached dies at parent run end) and
  retry2 is held in-run by the main agent, which removes the
  specific reaping path. A third death under main-held
  execution would be a different, worse datum (§4); a death
  whose cause is known and whose launch mode has changed is
  the −0.5 already priced, not a fresh reliability repricing.
- **What the −0.5 buys in the estimate:** (a) ~11 minutes of
  the one-heavy-CAS serial slot across two dead launches
  (11:59:48Z→12:10:29Z, minus gaps) for zero measurements —
  cap #2 is volume-bound, so serial-slot waste is the binding
  currency, and the diag is not resumable; (b) every future
  heavy job (t14–t18/C13/C19 diag+prod, larger s, larger N)
  must now be budgeted as main-held/in-run, i.e. it competes
  with the main agent's own turn lifetime and cannot be
  fire-and-forget background — a real scheduling tax on the
  whole cond2 rollout, not just t12; (c) memory headroom
  remains thin (337–341Mi available, swap ~335–352Mi used of
  1.0Gi, memGate threshold 300Mi) — still not shown to be the
  killer, still a constraint on concurrent swarm + heavy CAS.
  LTS takes the same −0.5: LTS packaging inherits the same
  serial-slot and reproducibility envelope, and a submittable
  artefact needs runs that survive to EXIT.

## 2. What did not move (explicit non-moves)

- t12 cond2/Lmax: still unmeasured after three launches.
  Partial losses (attempt1 ≤674 depth1; retry1 ≤84 depth0)
  are not a bound, not a transfer input, not conditioning
  evidence, and not failure. The +0.5 "t12 diag RESULT with
  finite Lmax + verifier ok=1" tranche remains unearned and
  unexpired; retry2 is its current vehicle.
- Verifier ok=1 on t6/t8/t10/t11-diag exports (rejudge12
  §1.1): stands; t10/t11-diag remain GRH-conditional, t11
  remains diag-only with no cond2 row/prod/PASS. Retry1's
  death does not reopen it — the dead log's half_certs were
  verifying normally when the process was reaped.
- t11 veto lift / prod, cond2 rollout t14–t18/C13/C19,
  t16/t17 iso discharge (withheld +0.25 each), t9 rescue,
  GRH removal past t8 (t18 slack=4 binding), Coleman beyond
  t8, theory B1/B2/C1/C2 + S1*, assembly wiring/pronic/
  curve_B, C13 [269], C19 isoUsed=1: all untouched.

## 3. Caps (why not higher), binding order

1. **t9 rescue execution.** Unchanged: known-blocked curve,
   priced but unexecuted rescue.
2. **Cond2 rollout completion + veto.** Mechanism confirmed
   (t11), exports verifier-consumable; what remains is volume
   — per-curve diag → prod at t11–t18/C13/C19 — now with a
   measured, recurring operational tax: detached heavy jobs
   die at parent run end (2/2), so the rollout runs main-held
   on the serial slot under thin memory headroom (§1). This
   cap absorbed the −0.5.
3. **Cond1 hazard.** Residual only: t16/t17 iso-replacement
   re-readings. Unchanged.
4. **GRH removal past t8.** δ≤slack at ~11 curves, t18
   slack=4 binding. Unchanged.
5. **Theory + Coleman + LTS packaging.** B1/B2/C1/C2, Coleman
   true-annihilator assembly, packaging. Still caps LTS
   hardest — hence ~54%, not ~82%.

## 4. Next estimate moves (pre-registered)

Up: t12 diag retry2 (main-held, pinned sha) RESULT EXIT:0
with finite Lmax and verifier ok=1 on its export (+~0.5, the
tranche withheld since rejudge12; +~0.25 more if Lmax leaves
≥500 bits headroom at N=5700); note this would also retire
the recurrence discount's forward component — a main-held
heavy job surviving to EXIT is the mitigation working, worth
at most +~0.25 of the −0.5 back, and only counted once, here,
not again as generic reliability. t11 prod EXIT:0 verifier
PASS (+~0.75–1, GRH label attached); veto lift taken (+~0.25);
t16/t17 iso discharge (+0.25 each); t9 pair-check B PASS
(small), D1 hit (+~2–3); any δ≤slack GRH removal at t9+;
B1/B2/C1/C2 any one discharged. Down: t12 diag EXIT:4
saturated at N=5700 (−~0.75, clause still armed — neither
death discharged it); a third silent death, now under
main-held execution (−~0.75: mitigation failed, cause
unknown again, and the rollout's scheduling model breaks);
retry2 hitting cap1800/gp-timeout600 with no RESULT
(−~0.25, volume worse than priced, distinct from death);
t11 prod EXIT:4 or constancy split (−~1); veto lift deferred
across further swarms (−~0.5); t16/t17 cond1=0 on re-reading
(−~2–3 each); t9 exhaustion (−~2–3); δ>slack at t18 (−~1).
Not moves: either dead log quoted as "t12 failed" or its
partial losses quoted as an Lmax bound; retry2 "running"
quoted as progress; verifier ok=1 re-quoted without
diag/GRH tokens; pricing/spec sheets themselves.

## Friction footer

- Trouble: paying −0.5 for an event with zero math content
  feels like double-charging after rejudge12's −0.25 — same
  curve, same N, same silent signature. It is not: −0.25
  priced an incident, −0.5 prices the property (detached
  heavy jobs do not survive parent run end), and the
  property taxes every remaining curve in cap #2, not t12
  alone. Refusing to pay because "we already knew" would
  mean the pre-registration was never binding.
- Trouble: headline asymmetry (82 holds, 55→54) invites
  reading an LTS-specific deterioration. There is none;
  scored values fell identically. Stated in the headline
  paragraph so the integer drop is not quoted without it.
- Trouble: retry2's header is the only place the cause is
  recorded, and it is also a launch banner for a job still
  running — easy to either miss the diagnosis or over-read
  "main-held" as "fixed". Priced as mitigation-taken,
  not mitigation-proven; §4 makes retry2's EXIT the test
  and a third death the falsifier.
- Guessed: −0.5 exactly at pre-registered price (a reader
  crediting cause-identified + main-held as full resolution
  charges −0.25 and headlines 82/55 scored 82.25/54.75; a
  reader pricing main-held turn-lifetime competition across
  ~9 remaining curves charges −0.75, scored 81.75/54.25);
  ceiling −1/floor 0; +0.25-max clawback on retry2 EXIT:0.
- Rule: kept from rejudge3–12 — prior number + counted scope
  + pre-registered triggers up front, disqualifying tokens
  in-sentence, price the predicate not the token. New:
  heavy CAS launches are main-held/in-run only until a
  detached mode is proven to survive parent run end with a
  RESULT/EXIT on record; launch headers keep prior-attempt
  provenance, cap, memGate (retry1/retry2 format), and
  "running" claims require process-liveness, not log tail —
  two of three t12 logs now end mid-node with no token.
