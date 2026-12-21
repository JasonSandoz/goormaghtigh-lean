# H2 estimate re-judge 8 — 2026-12-20 ~03:02 PST (swarm30 9/10)

Scope: this file only. No Lean, no git, no heavy CAS; nothing
committed/pushed/submitted. Judgement estimate, not a result.
H2 remains **open**. Prior: `drafts/estimate_rejudge7_20261220.md`
(~02:48 PST) at **~79% unconditional (73–85%) / ~52%
LTS-submittable (46–58%)**, which counted t15 full-basis
cond1=1 at s=5 and explicitly did not count the t16 v3 export
then in flight or any halving-driver change. This sheet prices
exactly two landings since: **t16 cond1=1 at s=3 with
isoUsed=2 standing** and the **v7 halving certificate driver,
self-test 17/17, driver only**. No halving tree, cond2 row,
Coleman row, t9-rescue, or GRH-removal landing has occurred
since rejudge7, and none is counted here.

## Headline

- **~80% unconditional** (range 74–86%), up from ~79%.
- **~53% LTS-submittable** (range 47–59%), up from ~52%.

Net +1/+1, decomposed: +~0.25 for t16 (rejudge7 §4's
pre-registered trigger was "small each, less than +0.5 while
iso rows stand" — scored at half the clean unit, §1.1) and
+~0.75 for the v7 driver (§1.2), which is the first concrete
candidate mechanism against cap #2's t11 veto rather than
another priced sheet behind it. The range floor rises with
the headline; the ceiling rises only one point, because both
landings are conditional objects — an iso-shrunk kernel and
an unrun driver — whose value is mostly in what they make
testable next, not in rows banked.

## 1. What moved

### 1.1 t16 cond1=1 at s=3, isoUsed=2 (+~0.25)

Landed: `RESULT t16_selmer schemaVersion=2 rank=53 kerDim=3
threshold=13 slack=10 kerDimUpper=5
gate=PASS_threshold_iso_upper Md0ok=1 kerEqD0=0 certOk=1
certifyMode=0 certifyResult=0 sigma_rank=33/33 cond1=1 g0ok=1
isoUsed=2 depUsed=0 clgp=[1, [], []]`, EXIT:0
(`drafts/pari_20261220_t16_selmer_v3.log`), verifier PASS
0 errors / 4 warnings, VERIFY_EXIT:0, with sigmaCols=3
kerDim=3 s=3, ambientDim=56, rank(M)=53, witnesses point=27
quadpair=9 divpoly=10 iso=2 (`drafts/t16_v3_verify.log`).
Disqualifying tokens in the same sentence: **GRH-conditional**
(certifyMode=0/certifyResult=0, clgp trivial but uncertified,
certify unattempted at t16), **isoUsed=2 ALGEBRAIC-B2a** (the
2 iso witnesses at v=2 are maximal-isotropic completion, not
proved in Im δ₂; true-row span 13/15, norm test set {-1,2,5},
constraint rank 3/3, every odd place on certified true rows),
so the quotable bound is **kerDimUpper=5, honest slack 8**,
never bare kerDim=3/slack=10 at exactness strength; gate token
is `PASS_threshold_iso_upper`, not `PASS_threshold`; plus the
standing fieldDisc-cofactor and exporter-asserted
quadpair/divpoly warnings (the 4th warning is the iso one —
its presence is expected, its absence would have been a stop).

Scored +0.25, half the clean cond1 unit, for stated reasons.
For: this is a full-basis reading (s=3=kerDim, kerSigmaDim=0,
sigma_rank=33/33), not the void s=1 form — the with-iso kernel
genuinely passes cond1, so a second t9-style cond1=0 did not
materialise at the first iso curve measured; the norm-audit
landing half is satisfied (corrected normTest, no odd-place
iso, v=2 constraint rank 3/3 as pre-registered in
`drafts/t16_halving_diag_pricing.md` §1); and honest slack 8
(kerDimUpper 5 ≤ threshold 13) leaves the threshold consumer
safe with the fattest honest margin in the family. Against
more: cond1 here is cond1 of a possibly-shrunk kernel — if
Route-A replacement lands s=4 or 5, cond1 must be re-earned
on the re-export and could in principle fail there, so the
hazard is deferred, not discharged; s=3 is deep inside
measured precedent and shrinks no beyond-precedent region
(t18 s=11 still stands alone, t17 iso still unmeasured); and
per the t16 pricing sheet, halving trust needs iso discharge
*and* the t11 veto lift, neither of which this landing
provides. The remaining +0.25 to the clean unit is payable
only on iso discharge with cond1 re-earned (or written
Route-C acceptance), per rejudge7 §4.

### 1.2 v7 halving certificate driver, self-test 17/17 (+~0.75)

Landed: `drafts/stoll_halving_v7.py`, sha256
93922266773753034bea85a93324250e67cca0a34555af997a2d126aaca74816,
self-test 17/17 (`drafts/status_2217.md` swarm29 fold).
Halves are accepted only after mandatory certificate
verification (method `stoll51-cert-v1`): Stoll Prop. 5.1
hypotheses plus quotient/Bezout witnesses rechecked by
polynomial multiplication only, residuals certified zero
modulo 2^T with residual abs_prec ≥ T (T=2e+10); no Cantor
double (`mumford_double(Q)`) in acceptance or N pricing — it
was the measured precision amplifier and survives only as a
self-test cross-check; identity/squarefree-only halves carry
their own certificates; export records half_verified/
half_verification/cert_residual_min_abs_prec and
doubling_verified=false. Disqualifying tokens in the same
sentence: **driver only, NO cond2 claim** — no toy/calib/diag/
prod tree, no RESULT/EXIT/verifier row, no cond2 or GRH
upgrade for any curve; prior v6 rows keep their labels and
are neither superseded nor re-certified; trusted construction
invariants (minimal deg_w, d_f=1, Q=Q_sq+Q_sf) are recorded,
not re-derived.

Scored +0.75, the larger of the two moves, for stated
reasons. For: cap #2 (cond2 rollout + conditioning + veto)
has been priced as partly a decision-latency risk because
the t11 loss-grows-with-N mechanism (hidden ≥2073 at N=2100
→ ≥4194 at N=4200) had no candidate explanation that a
bigger N could test; v7 names a mechanism — Cantor-double
precision amplification inside acceptance — and removes it
structurally rather than by tolerance, which converts the
veto from "diagnose an unknown" into "run one pre-registered
tree and read the loss", the cheapest kind of unblocking
there is. The certificate-verified acceptance also pays on
the LTS side: halves that re-verify by polynomial
multiplication are a smaller trusted surface than
precision-trusted halves, which is why LTS moves the full
+1 despite t16 contributing only +0.25 of gate evidence.
Against more: self-test 17/17 is not a tree — the mechanism
is unproven at t11's rep32/depth1 failure point, at any
s≥4, and at any e≥21; the veto is not lifted by this
landing (lifting still needs the documented decision the
pricing sheets specify, now with v7 as its named basis, plus
repriced N/T under the new acceptance rule — v6 N prices do
not transfer automatically); and if the first v7 tree still
saturates EXIT:4 with N-tracking loss, this +0.75 reverses
with interest, since the structural hypothesis will have
been tested and failed. Net: priced as a mechanism candidate
with a cheap decisive test queued, not as rollout resumed.

## 2. What did not move (explicit non-moves)

- t16 iso discharge: star still open. Route A replacement
  (s∈[3,5] on re-export), Route C written acceptance, and
  cond1 re-earning are all still owed; t16 halving remains
  NO-GO three ways per its pricing sheet (iso, cond1-on-
  discharged-export, veto), now with the middle gate
  half-paid. kerDimUpper=5/honest slack 8 is the quote.
- t11 cond2 / veto: still STOP after the second EXIT:4; v7
  gives the lift decision a mechanism to cite but no lift
  decision, repricing, or v7 tree has landed. Rejudge7's
  −~0.5 latency trigger still has not fired — the freeze now
  has a named exit, which resets the latency clock rather
  than charging it.
- Cond2 rollout t12/t14/t15/t16: priced trees (N=5000/8000/
  9000/10000 under v6 acceptance) still veto-frozen and now
  additionally stale-priced under v7; no diag or prod row
  landed. Cond1 passes bank hazard evidence, not spend.
- t9 rescue: pair-check test B, D1 search, driver
  generalisation still priced/specified, none landed. Still
  cap #1. (v7 does not touch t9: its block is cond1=0, not
  halving precision.)
- GRH removal t9–t18/C13/C19: untouched; t16 is
  GRH-conditional and changes no label. Honest slack 8 is
  δ≤slack headroom for a future argument, not a removal;
  the σ/cond2 route still needs δ=0 or missing-directions.
- Coleman beyond t8 p3 Stage-1, theory identification
  B1/B2/C1/C2 + S1a/S1b/S1c, assembly wiring/pronic/curve_B,
  C13 [269], C19 isoUsed=1/kerDimUpper=7, t17 iso rows:
  unchanged.
- Cond1 at t17–t18: still unmeasured at full basis. Residual
  cond1 exposure is now t18 s=11 (beyond precedent), t17 iso
  epistemic, and the t16 replacement-re-export re-reading.

## 3. Caps (why not higher), binding order

1. **t9 rescue execution.** Unchanged: known-blocked curve,
   priced but unexecuted rescue, D1 existence depends on
   unknown rank/image, driver generalisation unbuilt.
   Schedule-and-existence risk.
2. **Cond2 rollout completion + conditioning + veto.**
   Softened, not lifted: v7 supplies a mechanism candidate
   and certificate acceptance, but zero v7 trees have run,
   N prices are v6-stale, and the lift decision is unmade.
   The cap now prices execution of a known test, not
   diagnosis of an unknown — hence +0.75, not more.
3. **Cond1 hazard at remaining full-basis GRH curves.**
   Softened again by t16 s=3 (with-iso): residual is t18
   s=11, t17 iso, and t16-on-replacement. A second genuine
   cond1=0 remains a route-level event (−~4+), with fewer
   curves left to produce it.
4. **GRH removal past t8.** δ≤slack at ~11 curves where
   certify timed out; t16 honest slack 8 helps that curve's
   arithmetic, nothing landed.
5. **Theory identification (B1/B2/C1/C2, S1*) + Coleman
   promotion/assembly + LTS packaging volume.** Finite rows
   still not consumed by the main proof; caps LTS hardest —
   hence ~53%, not ~80%. v7's certificate surface helps at
   the margin only.

## 4. Next estimate moves (pre-registered)

Up: v7 first real tree (t11 diag re-run or t12 diag, as
main prices it) landing RESULT with measured Lmax not
tracking N (+~1–1.5, mechanism confirmed, veto liftable on
evidence; prod cond2=1 + Q-verifier ok under v7 a further
small-to-+1, first s≥4 prod row); t16 iso discharge with
cond1 re-earned at s∈[3,5] (the withheld +0.25, plus small
if s=3 exact); t17 cond1=true full basis (small, less than
+0.5 while iso stands); cond1=true at t18 s=11 (+~1, last
beyond-precedent curve); t9 pair-check test B PASS (small);
t9 D1 target hit (+~2–3) or off-target class + executable
finite-index route (+~1–2); t6 Coleman row PASS; any
δ≤slack GRH removal at t9+; B1/B2/C1/C2 any one discharged.
Down: first v7 tree EXIT:4 saturated with N-tracking hidden
loss (−~1.5, mechanism falsified, this sheet's +0.75
reverses and cap #2 re-hardens to unknown-diagnosis); v7
repricing showing cert acceptance needs N beyond caps at
e≥27 (−~0.5–1); t16 replacement landing s=5 with cond1=0
on re-export (−~2–3, iso-shrunk cond1 was masking a t9);
t9 search exhaustion with no class at searched height
(−~2–3); cond1=0 at a second curve (−~4+, route-level;
t18 likeliest remaining candidate); δ>slack at a large-t
curve; [269] audit failing; pair-check test B failure (−~2);
veto lift decision deferred across further swarms now that
v7 gives it a basis (−~0.5, latency clock restarted here).
Not moves: t16 cond1 re-quoted without isoUsed=2/
kerDimUpper=5, v7 self-test re-quoted as a halving result,
v6 diag quoted as prod, more exports without an s=kerDim
cond1 reading, toys/calibrations, verifier PASSes on counted
rows, pricing/spec/diagnosis sheets themselves beyond what
§1 already credits, docs fold-in.

## Friction footer

- Trouble: status_2217's swarm29 fold deliberately folded
  no t16 claim ("RESULT since landed, unverified/unfolded")
  while the verifier log landed in the same window, so this
  sheet had to verify RESULT + verifier together from the
  logs rather than quote the status sheet — the
  in-flight/landed/counted tangle again, now with the status
  sheet honestly behind the logs. Held apart: t16 counted
  (RESULT + PASS 0/4 together, iso tokens attached), v7
  counted as driver-only, no tree inferred from either.
- Guessed: +0.25 for t16 (half the clean unit — a reader
  weighting honest slack 8 and the discharged norm-audit
  landing half charges +0.5 and lands at ~80.25%; a reader
  weighting re-earn risk charges ~0); +0.75 for v7 (the
  judgement call of this sheet: mechanism-named-and-testable
  vs self-test-only; range ceiling +1 only, on the reversal
  clause in §4); that LTS takes the full +1 via v7's
  certificate surface rather than lockstepping at +0.75;
  that v7 resets rather than fires the veto-latency trigger.
- Rule: kept from rejudge3–7 — prior number + what it
  counted + pre-registered triggers stated up front,
  landings scored against those triggers before inventing
  new ones, every RESULT quoted with its disqualifying
  token in the same sentence (GRH-conditional, isoUsed=2,
  kerDimUpper=5, driver-only/self-test≠tree, STOP≠failure).
  New: when a landing's value is a mechanism candidate
  rather than a row, price the candidate and pre-register
  its falsification charge in the same sheet (here v7
  +0.75 against −~1.5 if the first tree saturates
  N-tracking) — otherwise driver/spec landings accumulate
  credit that no single failure ever claws back, and the
  estimate drifts up on untested fixes. Iso-curve cond1 is
  scored in two tranches (with-iso reading now, discharge
  re-reading later) so the withheld remainder is explicit.
