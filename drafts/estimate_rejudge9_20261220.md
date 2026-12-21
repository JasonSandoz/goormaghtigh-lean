# H2 estimate re-judge 9 — 2026-12-20 (swarm32 7/10)

Scope: this file only. No Lean, no git, no CAS; nothing
committed/pushed/submitted. Judgement estimate, not a result.
H2 remains **open**. Prior: `drafts/estimate_rejudge8_20261220.md`
at **~80% unconditional (74–86%) / ~53% LTS-submittable
(47–59%)**, which priced t16 cond1=1 isoUsed=2 and the v7
driver only, and pre-registered (§4): "t17 cond1=true full
basis (small, less than +0.5 while iso stands)". This sheet
prices exactly that one landing and nothing else. No halving
tree, cond2 row, Coleman row, t9-rescue, iso discharge, or
GRH-removal landing is counted here, whether or not any is
in flight.

## Headline

- **~80% unconditional** (range 74–86%), unchanged at
  headline precision; scored +~0.25 underneath (~80.25%).
- **~53% LTS-submittable** (range 47–59%), unchanged at
  headline precision; scored +~0.25 underneath (~53.25%).

Net +0.25/+0.25, i.e. half the clean cond1 unit, exactly the
t16 tranche and inside rejudge8 §4's pre-registered
"less than +0.5 while iso stands". The headline does not
tick to 81/54 on a quarter-point, and the range does not
move: this landing removes one named residual exposure but
touches no cap's binding constraint, so neither floor nor
ceiling re-prices. A reader who rounds 80.25 up is reading
precision this sheet does not claim.

## 1. What moved

### 1.1 t17 cond1=1 at s=5, isoUsed=2 (+~0.25/+~0.25)

Landed: `RESULT t17_selmer schemaVersion=2 rank=26 kerDim=5
threshold=14 slack=9 kerDimUpper=7
gate=PASS_threshold_iso_upper Md0ok=1 kerEqD0=0 certOk=1
certifyMode=0 certifyResult=0 sigma_rank=35/35 cond1=1 g0ok=1
isoUsed=2 depUsed=0 clgp=[1, [], []]`, EXIT:0
(`drafts/pari_20261220_t17_selmer_v3_retry2.log`), verifier
PASS 0 errors / 4 warnings, VERIFY_EXIT:0, with sigmaCols=5
kerDim=5 s=5, ambientDim=31, rank(M)=26, witnesses point=12
quadpair=5 divpoly=7 iso=2 (`drafts/t17_v3_verify.log`).
Disqualifying tokens in the same sentence: **GRH-conditional**
(certifyMode=0/certifyResult=0, clgp trivial but uncertified),
**isoUsed=2 ALGEBRAIC-B2a** (the 2 iso witnesses at v=2 are
maximal-isotropic completion, not proved in Im δ₂), so the
quotable bound is **kerDimUpper=7, honest slack 7**
(threshold 14), never bare kerDim=5/slack=9 at exactness
strength; gate token is `PASS_threshold_iso_upper`, not
`PASS_threshold`; plus the standing fieldDisc-cofactor and
exporter-asserted quadpair/divpoly warnings (the 4th warning
is the iso one — expected, its absence would have been a
stop). Note also what this is not: a cond1=1 token for t17
already appeared in the 2026-12-19 fast1 log at the same
rank/kerDim/sigma_rank; the new content is the v3
full-basis reading (s=5=kerDim, kerSigmaDim=0,
sigma_rank=35/35) with a verifier-PASS export, which is what
rejudge8 §4 pre-registered and what status_2217 correctly
refused to claim while retry2 was still running. It is a
confirmation at quotable strength, not a first sighting,
and is scored as such.

Scored +0.25, half the clean unit, mirroring t16, for stated
reasons. For: this is the second and last iso curve measured
at full basis, and the with-iso kernel passes cond1 at s=5 —
a second t9-style cond1=0 did not materialise at either iso
curve; s=5 matches t15's clean s=5 precedent, so the reading
sits inside measured territory rather than extending it;
honest slack 7 (kerDimUpper 7 ≤ threshold 14) keeps the
threshold consumer safe even if both iso rows are spurious;
and the t17 v3 export now exists for Route-A replacement
planning (`drafts/iso_routeA_t16t17_plan.md` was written
with t17 pending), removing a sequencing unknown. Against
more: cond1 here is cond1 of a possibly-shrunk kernel — if
Route-A replacement lands s=6 or 7, cond1 must be re-earned
on the re-export and could in principle fail there, so the
hazard is deferred, not discharged, exactly as at t16; the
fast1 token means the outcome was the expected one, so the
information gain is smaller than a genuinely unmeasured
curve's; s=5 with iso rows standing buys no halving trust
(iso discharge and the t11 veto lift are both still owed,
and v7 still has zero trees); and GRH status is unchanged.
The remaining +0.25 to the clean unit is payable only on iso
discharge with cond1 re-earned at s∈[5,7] (or written
Route-C acceptance), per the two-tranche rule from rejudge8.
LTS moves the same +0.25, no more: a verifier-PASS v3 export
is LTS-consumable shape, but it carries the same
GRH + ALGEBRAIC-B2a tokens, so it adds a row to the finite
volume cap #5 prices rather than shrinking it.

## 2. What did not move (explicit non-moves)

- t17 (and t16) iso discharge: stars still open. Route A
  replacement, Route C written acceptance, and cond1
  re-earning on re-export are all still owed at both curves;
  kerDimUpper=7/honest slack 7 is the t17 quote.
- t11 cond2 / veto / v7: unchanged by this landing. Still
  STOP, still zero v7 trees, N prices still v6-stale, lift
  decision still unmade. The veto-latency clock rejudge8
  restarted is still running; this sheet neither fires nor
  resets it.
- Cond2 rollout, t9 rescue, GRH removal t9–t18/C13/C19,
  Coleman beyond t8, theory B1/B2/C1/C2 + S1*, assembly
  wiring/pronic/curve_B, C13 [269], C19 isoUsed=1: all
  untouched; t17 is GRH-conditional and changes no label.
  Honest slack 7 is δ≤slack headroom for a future argument,
  not a removal.
- Cond1 residual exposure is now: t18 s=11 (beyond
  precedent, the last genuinely unmeasured full-basis curve),
  plus the t16/t17 replacement-re-export re-readings. That
  is the whole of what this landing bought on cap #3.

## 3. Caps (why not higher), binding order

1. **t9 rescue execution.** Unchanged: known-blocked curve,
   priced but unexecuted rescue. Schedule-and-existence risk.
2. **Cond2 rollout completion + conditioning + veto.**
   Unchanged: v7 mechanism candidate, zero trees, lift
   decision unmade. t17 cond1 banks hazard evidence, not
   halving spend.
3. **Cond1 hazard at remaining full-basis GRH curves.**
   Softened again, now to its floor short of t18: residual
   is t18 s=11 plus two iso re-readings. A second genuine
   cond1=0 remains a route-level event (−~4+), with
   essentially one curve left to produce it.
4. **GRH removal past t8.** δ≤slack at ~11 curves; t17
   honest slack 7 helps that curve's arithmetic, nothing
   landed.
5. **Theory identification + Coleman promotion/assembly +
   LTS packaging volume.** Caps LTS hardest — hence ~53%,
   not ~80%. One more GRH/iso export does not shrink it.

## 4. Next estimate moves (pre-registered)

Up: t18 cond1=true at s=11 (+~1, last beyond-precedent
curve, cap #3 discharged); t16 or t17 iso discharge with
cond1 re-earned (the withheld +0.25 each, plus small if
s exact at kerDim); v7 first real tree landing RESULT with
Lmax not tracking N (+~1–1.5, per rejudge8); t9 pair-check
test B PASS (small), D1 target hit (+~2–3); t6 Coleman row
PASS; any δ≤slack GRH removal at t9+; B1/B2/C1/C2 any one
discharged. Down: t18 cond1=0 (−~4+, route-level, now the
only first-reading candidate); t16/t17 replacement landing
s=kerDimUpper with cond1=0 on re-export (−~2–3 each,
iso-shrunk cond1 was masking a t9); first v7 tree EXIT:4
saturated N-tracking (−~1.5, rejudge8's reversal clause);
t9 search exhaustion (−~2–3); δ>slack at a large-t curve;
[269] audit failing; veto lift deferred across further
swarms (−~0.5). Not moves: t17 cond1 re-quoted without
isoUsed=2/kerDimUpper=7, the fast1 cond1 token re-quoted as
new, v7 self-test re-quoted as a halving result, more
exports without an s=kerDim cond1 reading, toys/calibrations,
verifier PASSes on counted rows, pricing/spec sheets
themselves, docs fold-in.

## Friction footer

- Trouble: the t17 cond1=1 token predates this landing
  (2026-12-19 fast1 log, same rank/kerDim/sigma_rank), while
  status_2217 and rejudge8 both treated t17 cond1 as
  unmeasured — correctly, because the quotable object is the
  v3 full-basis s=5 export with verifier PASS, not the bare
  token. Pricing had to separate "first sighting" from
  "confirmation at quotable strength" or this sheet would
  have double-counted evidence the fast1 log already gave
  (and which earlier sheets had, implicitly, already seen).
  Held apart: fast1 token = prior expectation, v3 RESULT +
  PASS 0/4 = the priced landing, iso/GRH tokens attached.
- Guessed: +0.25 mirroring t16 (a reader weighting "second
  iso curve, cap #3 nearly discharged" charges ~+0.4 and
  still headlines ~80%; a reader weighting the fast1 prior
  charges ~+0.1 — all inside rejudge8's pre-registered
  "less than +0.5"); that headline and range stay put rather
  than ticking on a quarter-point; that LTS takes the same
  +0.25 rather than zero (export shape vs added volume
  roughly cancel — either choice headlines ~53%).
- Rule: kept from rejudge3–8 — prior number + what it
  counted + pre-registered triggers up front, landings
  scored against those triggers, every RESULT quoted with
  its disqualifying token in the same sentence
  (GRH-conditional, isoUsed=2, kerDimUpper=7, honest slack 7,
  PASS_threshold_iso_upper≠PASS_threshold). Kept: iso-curve
  cond1 in two tranches, withheld remainder explicit. New:
  when a token predates its quotable export, say so in the
  landing paragraph and score the confirmation, not the
  sighting — otherwise every re-export of an old number
  mints fresh estimate credit.
