# H2 estimate re-judge 12 — 2026-12-20 (swarm37 7/10)

Scope: this file only. No Lean, no git, no CAS; nothing
committed/pushed/submitted. Judgement estimate, not a result.
H2 remains **open**. Prior: `drafts/estimate_rejudge11_20261220.md`
at **~82% unconditional (77–87%) / ~55% LTS-submittable
(49–60%)**, scored ~82.25/~54.75, which pre-registered (§4):
up "verifier §5 patch landing with all four v7 exports
re-verified ok=1 consistent=1 at pinned shas (+~0.5,
restoring §1.3)"; up "veto lift taken and t12 diag RESULT
with finite Lmax (+~0.5)"; down "verifier patch revealing a
cert residual actually failing … (−~1.5)"; down "t12+ diag
EXIT:4 saturated at priced N (−~0.75, conditioning worse
than t11 transfer assumed)". This sheet prices exactly the
two landings since: **(a) verifier ok=1 on all four v7
exports (verify2), and (b) the t12 diag first attempt dying
silently with no RESULT/EXIT, retry1 relaunched**. No
t11-prod, t9-rescue, iso discharge, GRH-removal, Coleman,
theory, or assembly landing is counted here.

## Headline

- **~82% unconditional** (range 78–87%), scored ~82.5.
- **~55% LTS-submittable** (range 50–60%), scored ~55.0.

Net +~0.25/+~0.25 on 82.25/54.75: +~0.5 verifier restoration
(§1.1, paid in full at its pre-registered price) − ~0.25 t12
death cost (§1.2, operational, not the −0.75 saturated
clause, which does **not** fire). Headlines are unchanged at
integer precision — that is the honest read: the window
removed a named gate and simultaneously showed the next
tree can vanish without a verdict. Floor +1/+1 (the
driver-only-acceptance tail in cap #5 is gone); ceiling
unchanged (caps #1/#4 untouched, cap #2's t12 measurement
still owed, and §1.2 is evidence the rollout's wall-clock/
memory envelope, not just its mathematics, binds).

## 1. What moved

### 1.1 Verifier ok=1 restoration (+~0.5/+~0.5)

Landed, all four exports re-verified at pinned sha256,
`consistent=1 ok=1 VERIFY_EXIT:0` each:

- t6 s=3, export `6140a713…3965`
  (`drafts/stoll_q_t6_v7_verify2.log`) — unconditional
  regression, Y identical to v6.
- t8 s=3, export `1278bb95…ce0`
  (`drafts/stoll_q_t8_v7_verify2.log`) — unconditional
  regression, Y identical to v6.
- t10 s=2, export `0142848f…329`
  (`drafts/stoll_q_t10_v7_verify2.log`) — **GRH-conditional**
  prod regression; ok=1 does not change its label.
- t11 diag s=4, export `cf035121…541`
  (`drafts/stoll_q_t11_diag_v7_verify2.log`) — **diag-only,
  GRH-conditional; ok=1 does not mint a t11 cond2 row/prod/
  PASS and closes nothing.**

Verifier self-test PASS failures=0 SELFTEST_EXIT:0
(`drafts/stoll_q_verifier_selftest_v7_verify2.log`), including
fail-closed negative cases (residual/flag/method/trust-floor
tampering all `ok=False … PASS`), so this is not a verifier
that was merely loosened until it said yes: it accepts
Stoll 5.1 HalfCerts by multiplication-only residual checks
and still rejects the mutated variants. That discharges
rejudge11 §1.3's three charges in order: (a) v7 exports are
now independently verifier-PASS, ending single-implementation
trust for t6/t8/t10/t11-diag; (b) the regression ladder's
missing last rung now exists and has been run; (c) the
patch-and-rerun cycle inside cap #5 is complete, not pending.
The −1.5 "cert residual actually failing" clause does not
fire — the opposite landed at every node of all four trees.

Scored exactly +0.5/+0.5, no interest. For more: gate (3)
cross-validation is now dischargeable in substance (cert
acceptance verified wherever v6 double acceptance held, on
t6/t8) and LTS consumability of the v7 surface is real.
Against more: this restores a charge this same ledger
imposed one window ago for an interface bug — paying above
the pre-registered restoration would double-count rejudge11
§1.1/§1.2, whose credit already assumed the mathematics was
sound. No new curve closes, no label upgrades (t10/t11 stay
GRH-conditional, t11 stays diag), and the verifier has not
yet been run on any *new* curve's tree — t12's export, when
it exists, is its first prospective test. LTS takes the full
+0.5: §1.3 was LTS-shaped, so its removal is too.

### 1.2 t12 diag death: cost −~0.25/−~0.25 (not −0.75)

Landed (as an event, not a result): first t12 diag attempt
N=5700, s=7, kerDim=7, rankSigma=7, floor=56, driver sha256
`5aacec3d…21a7f9`, START 2026-12-20T11:59:48Z
GRH-conditional diag-not-prod
(`drafts/halving_t12_diag_v7_n5700_20261220.log`), after toy
N=160 pass=1 EXIT:0 and calib N=160 calib=1 EXIT:0. The log
stops at depth 1 (last write 12:06:38Z, partial
loss_max_seen=674 at rep16 depth1); **no RESULT, no EXIT,
no FAIL, process absent at 12:07Z, cause recorded as
parent_run_end_or_unknown** in the retry header
(`drafts/halving_t12_diag_v7_n5700_retry1_20261220.log`,
START 12:07:55Z, cap1800, gp-timeout600, memGate=PASS at
avail=339Mi / free=286Mi of 7.8Gi, swap 352Mi used).
Retry1 was running at pricing time; nothing beyond
"relaunched" is quotable from it.

What this is **not**: it is not EXIT:4, not saturation, not
a constancy split, not a cert failure. The partial losses
seen (depth0 ≤116, depth1 ≤674 against loss_budget=5644)
are nowhere near the budget, and a censored-at-depth-1 tree
prices no Lmax in either direction — the pre-registered
−0.75 "t12+ diag EXIT:4 saturated" clause does not fire,
and symmetrically the +0.5 "t12 diag RESULT with finite
Lmax" tranche is not earned. Anyone quoting this window as
"t12 failed" (−0.75 or worse) or as "t12 losses look small"
(partial credit toward +0.5) is mispricing a non-verdict.

What it **does** cost, −0.25/−0.25: (a) ~8 minutes of the
one-heavy-CAS slot plus a full restart from depth 0 — the
diag is not resumable, so the serial critical path paid
twice for one measurement, and cap #2 is volume-bound, so
serial-slot waste is the binding currency; (b) a demonstrated
silent-death mode — a heavy job can disappear with no
RESULT/EXIT and no recorded cause, which means every future
"running" claim needs a liveness check, not a log tail, and
longer trees (t14–t18/C19, larger s) inherit this risk at
larger N; (c) memory headroom is visibly thin at retry
(339Mi available, swap in use, memGate threshold 300Mi) —
whether or not memory killed attempt 1, the envelope for
concurrent swarm + heavy CAS is tight enough to be a
scheduling constraint, not background noise. Not −0.5 or
worse: fail-closed in effect (no false RESULT was
manufacturable from a truncated log), detected within
~1 minute of last write, retry relaunched with explicit
prior-attempt provenance, cap, and memGate in its header —
the recovery bookkeeping is exactly right and is why this
is a quarter-point operational charge rather than a
reliability repricing. LTS takes the same −0.25: LTS
packaging inherits the same serial-slot and reproducibility
envelope.

## 2. What did not move (explicit non-moves)

- t11 cond2 row / veto lift / prod run: still none; verifier
  ok=1 on the diag export licenses the decision, is not it.
  GRH label unchanged. t10 likewise still GRH-conditional.
- t12 cond2/Lmax: unmeasured. Attempt-1 partial losses
  (≤674 at depth 1) are not a bound, not a transfer input,
  and not quotable as conditioning evidence.
- Cond2 rollout t14–t18/C13/C19, t16/t17 iso discharge
  (withheld +0.25 each), t9 rescue, GRH removal past t8
  (t18 slack=4 binding), Coleman beyond t8, theory
  B1/B2/C1/C2 + S1*, assembly wiring/pronic/curve_B, C13
  [269], C19 isoUsed=1: all untouched by this window.
- v6 cond2 rows keep their labels; v7 t6/t8/t10 are now
  verifier-PASS regressions of rows already held, not new
  rows and not label upgrades.

## 3. Caps (why not higher), binding order

1. **t9 rescue execution.** Unchanged: known-blocked curve,
   priced but unexecuted rescue.
2. **Cond2 rollout completion + veto.** Mechanism confirmed
   (t11), exports verifier-consumable (§1.1); what remains is
   volume — per-curve diag → prod at t11–t18/C13/C19 — now
   with a measured operational tax: silent-death/restart
   risk and thin memory headroom on the serial slot (§1.2).
3. **Cond1 hazard.** Residual only: t16/t17 iso-replacement
   re-readings. Unchanged.
4. **GRH removal past t8.** δ≤slack at ~11 curves, t18
   slack=4 binding. Unchanged.
5. **Theory + Coleman + LTS packaging.** Verifier §5 item
   discharged (§1.1); B1/B2/C1/C2, Coleman true-annihilator
   assembly, and packaging remain. Still caps LTS hardest —
   hence ~55%, not ~82%.

## 4. Next estimate moves (pre-registered)

Up: t12 diag retry1 (or a successor at a pinned sha) RESULT
EXIT:0 with finite Lmax and verifier ok=1 on its export
(+~0.5, the tranche §1.2 withheld; +~0.25 more if Lmax
leaves ≥500 bits headroom at N=5700, i.e. conditioning
materially better than t11 transfer); t11 prod run at
repriced N EXIT:0 with verifier PASS (+~0.75–1, GRH label
attached); veto lift taken (+~0.25, decision risk retired —
smaller than rejudge11's bundled +0.5 now that t12's
measurement is priced separately above); t16/t17 iso
discharge (+0.25 each); t9 pair-check B PASS (small), D1 hit
(+~2–3); any δ≤slack GRH removal at t9+; B1/B2/C1/C2 any one
discharged. Down: t12 diag EXIT:4 saturated at N=5700
(−~0.75, clause still armed — §1.2 did not discharge it);
a second silent death of a heavy CAS job with no RESULT/EXIT
(−~0.5, §1.2's quarter-point was priced as an incident, a
recurrence is a reliability property); t11 prod EXIT:4 or
constancy split at repriced N (−~1); veto lift deferred
across further swarms (−~0.5); t16/t17 cond1=0 on re-reading
(−~2–3 each); t9 exhaustion (−~2–3); δ>slack at t18 (−~1).
Not moves: verifier ok=1 re-quoted as t11/Branch A/H2
closed or without diag/GRH tokens; t12 attempt-1 partial
losses quoted as an Lmax bound or as failure; retry1
"running" quoted as progress; regressions re-quoted as new
rows; pricing/spec sheets themselves.

## Friction footer

- Trouble: the two landings pull opposite ways at similar
  magnitude, inviting a lazy "no change, nothing happened"
  sheet. They are different kinds of thing — a discharged
  gate (floor rises) vs an operational tax on the serial
  slot (ceiling held) — and netting them silently would
  lose both pre-registrations. Scored separately, netted
  explicitly; headline integers unchanged, scored values
  and floor moved.
- Trouble: t12's death has no EXIT token, so token-keyed
  pricing either misses it entirely (no RESULT ⇒ no event)
  or over-reads it as the armed −0.75 saturated clause.
  Decisive facts are in the retry header, not the dead log:
  no_RESULT_no_EXIT, process absent, cause unknown, partial
  loss 674 ≪ budget 5644. Rule kept: price the predicate,
  not the token; a non-verdict is an operational datum,
  never a math datum in either direction.
- Trouble: verifier ok=1 on t11 diag is the quotable-token
  trap of this window (`cond2=1 … ok=1 VERIFY_EXIT:0` on a
  curve with no cond2 row). Every ok=1 quote above carries
  its disqualifying token in the same sentence
  (diag-only/GRH-conditional/regression).
- Guessed: −0.25 for the t12 death (a reader pricing pure
  wall-clock charges ~0 and headlines 83/55; a reader
  pricing silent-death as systemic charges −0.5 and
  headlines 82/55 with scored 82.25/54.75 — i.e. back to
  rejudge11; the recurrence clause in §4 is the hedge);
  floor +1/+1; splitting rejudge11's bundled veto+t12 +0.5
  into measurement +0.5 / decision +0.25.
- Rule: kept from rejudge3–11 — prior number + counted scope
  + pre-registered triggers up front, disqualifying tokens
  in-sentence, verifier-ok=1-at-pinned-sha as final ladder
  rung (now satisfied, §1.1). New: every heavy-CAS launch
  header should carry prior-attempt provenance, cap, and
  memGate as retry1's does, and "running" claims require a
  process-liveness check — a log tail showed calibration
  lines for a job that no longer existed.
