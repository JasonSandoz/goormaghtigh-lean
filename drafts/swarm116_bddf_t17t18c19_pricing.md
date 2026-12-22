# swarm116 lane 9 — BDDF t17/t18/C19 slope/pricing (no live slot)

Date: 2026-12-21. Light audit only: read
`drafts/swarm116_next_critical.md` lane 9,
`drafts/swarm108_delta_decisions_update.md` §3,
`drafts/swarm109_t15_t16_bddf_envelope.md` (calibration method),
`drafts/bddf_plateau_actual_t17_t19.py` (header/defaults, UNRUN);
grep of drafts/ for any landed actual-margin RESULT (none — only
swarm108/116 mentions); pure-Python ceiling/slope arithmetic from
the landed exports. No git/Lean/GHA/dispatch/CAS run; the envelope
script was NOT run (GP factormod enumeration is a main-dispatched
slot, not a light audit). This file is the only write. Labels
whole: delta_class<=B OPEN all three, delta_paid=0, grh=1,
certified=0, closes=0. BDDF pricing here is not orbit-span
(t17 4/5, t18 10/11, C19 5/6 gap-1), saturation, or cond2 progress.

## Verdict: no priced live slot at any frozen B0; crossings are Jason-scale

No actual `W_all/margin/rho_needed/slope` RESULT exists for
t17/t18/C19. Below is the swarm109 t14-anchored calibration
(actual excl-S W_all=45.8967 at B0=5e6, A=B_taper=32.5, ceiling
45.9673), transferred by slope dW/dL = 4·f(L) ≈ 3.63 at
L=log(1e6), 3.55 at L=log(5e6), 3.38 at L=log(1e8). Ceilings are
exact (export log|D_K|, -r1=-1); W/margins/crossings are
estimates, ±1.5 in margin by the swarm109 band (field Mertens
shift), i.e. crossing B0 uncertain by a factor ~e^(1.5/3.5)≈1.5
each way — irrelevant at the scales below.

| | t17 | t18 | C19 |
|---|---|---|---|
| n, kerDimUpper/threshold | 33, 7/14 | 35, 11/15 | 37, 7/16 |
| honest slack B, d=2^(B+1) | 7, 256 | 4, 32 | 9, 1024 |
| rd | 149.03 | 160.12 | 171.25 |
| ceiling A=B_taper=32.5 (exact) | **62.2534** | **72.8263** | **74.5317** |
| ceiling wide A=60,B_taper=55 | 62.6608 | 76.4468 | 74.5883 |
| W_all est. at script default B0=1e6 | 40.1 ± 1.5 | 40.1 ± 1.5 | 40.1 ± 1.5 |
| margin est. excl-S at B0=1e6 | **-22.1** | **-32.7** | **-34.4** |
| rho_needed est. at B0=1e6 | 1.55 | 1.81 | 1.86 |
| margin est. excl-S at B0=5e6 (t14's B0) | -16.4 | -26.9 | -28.6 |
| margin est. excl-S at B0=1e8 | -6.0 | -16.6 | -18.3 |
| crossing B0 est. excl-S, A=B_taper=32.5 | **~6.1e8** | **~1.7e10** | **~3.0e10** |
| crossing B0 est., wide grid A=60,B_taper=55 | ~4.2e8 | ~1.7e10 (pole at d=32 eats the wider f) | ~1.0e10 |
| density B0 (grid-capped) | 1.6e7 | 3.6e8 | 6.0e8 — **density, not a price** |

Why so far: W_all is to first order field-independent at fixed
(L, f) (degree-1 ideal count averages 1/prime; density model
W_est=4∫f+4C_M+small), while the ceiling grows like
n(log rd − (gamma+log4pi)) — 62/73/75 here vs 46.0 at t14. The
density crossings sit exactly one density-residual (~12, the
swarm109 t14 figure) of margin above the actual-anchor
crossings, as expected; density was 6–300× optimistic at t9/t12
and is ~40–50× optimistic here. Even the +1.5 end of the band
leaves every margin ≤ -20 at B0=1e6 and crossings ≥ ~2.7e8.
This kills any pairing dispatch at frozen B0 for every certified
subset (W_all is the upper envelope, rho_needed>1 impossible);
it does not replace an actual slope measurement, which remains
the only falsifier of the calibration.

S gain does not rescue any of the three. In-script incl-S-odd
(S_fin ∩ (0,1e6], p=2 omitted): t17 S=[2,3,huge,huge] — only
p=3, per-degree-1-ideal weight 1.772; t18 S=[2,3,179,891571,…]
— weights 1.772/0.114/0.0001 per degree-1 ideal; C19
S=[2,3,433,467,22259,…] — 1.772/0.055/0.052/0.0017. Counts are
unknown without enumeration, but even a t14-sized gain (3.0125,
load-bearing there) moves crossings by only e^(3/3.5)≈2.4×:
t17 ~2.5e8, t18 ~7e9, C19 ~1.3e10. Exact W_S is owed before
quoting incl-S at all, and if S were ever load-bearing, Poitou
debt 3 (quotient/H_known) is on the critical path.

Campaign scale at the excl-S crossings (candidates ≈ pi(B0),
unit cost unmeasured above n=23's 37ms; 60ms column is the
swarm109 sensitivity midpoint, 600s/shard target under cap900):
t17 pi≈3.2e7 ⇒ ~1950 shards at 37ms, ~3170 at 60ms; t18
pi≈7.7e8 ⇒ ~47k–77k shards; C19 pi≈1.3e9 (32.5-grid) ⇒
~81k–132k shards, ~29k–48k even on the wide grid. These are not
slots; they are large-B0 campaigns orders of magnitude beyond
t14's 32 shards, before verifier cost (~0.57s/record pure-Python
at t12) is counted at all.

## What is authorised / what is Jason's

- At most, per swarm108 §3: one actual-envelope slope measurement
  per field at the script default B0=1e6 under frozen caps
  (main dispatch, R1.H2 ref; not run here, no slot in this lane).
  Its only value is falsifying the calibration offset.
  Pre-registered reading: measured incl-S margin at 1e6 above
  roughly -10 (t17) / -20 (t18) / -22 (C19) — i.e. >12 better
  than the t14 anchor — reprices the field; anything near the
  estimates above confirms deferral and feeds the R6 trigger
  discussion (delta-exhaustion at t17/t18/C19, default
  `2:defer`; R6 itself is Jason's, pre-R3 at latest). Harden
  first as in swarm109 §4(c): the script prints RESULTs only
  after full enumeration, so a cap expiry returns no slope.
- No shard generator, no pairing dispatch, no certify slot
  (deg≥33, dead as priced per swarm108 §4) for any of the three.
- **Jason decision owed before**: any large-B0 campaign at the
  crossings above (t17 ≥ ~4e8, t18/C19 ≥ ~1e10), cap>900/shard,
  or invoking R6 for these fields. Default on silence: do not
  run; caps frozen. Realistic closers today remain Poitou gate
  (pays nothing here until a numeric margin exists), a genuinely
  new method, or R6 — not BDDF at frozen B0.

Either way delta_paid=0, grh=1 until verified W > ceiling AND
the Poitou gate discharges; nothing here moves the orbit span
gap-1, saturation, Coleman, or cond2 at t17/t18/C19.

RESULT swarm116_bddf_t17t18c19_pricing actual_RESULT_owed=1 envelope_run=0 no_live_slot=1 t17_B7_d256_ceil62.2534_B0default1e6_West40.1_margin_est_exclS-22.1_rho1.55_cross_est6.1e8_wide4.2e8_shards_at_cross~2-3k t18_B4_d32_ceil72.8263_margin_est_exclS-32.7_rho1.81_cross_est1.7e10_shards~47-77k C19_B9_d1024_ceil74.5317_margin_est_exclS-34.4_rho1.86_cross_est3.0e10_wide1.0e10_shards~29-132k slope_dWdL~3.6_at_1e6 S_gain_t14sized_moves_cross_only_2.4x density_B0_1.6e7_3.6e8_6.0e8_not_a_price largeB0=Jason R6=deferred_Jason delta_paid=0 grh=1 certified=0 closes=0
EXIT:0

## Friction footer

- Trouble: lane 9 says "actual-envelope slope/crossing pricing",
  but the actual run is a GP enumeration — a main-dispatched
  slot, not light-audit work (same conflation as lane 8). A light
  lane can only price the calibration and state the gate. Rule:
  briefs must say "measure (main dispatch)" vs "audit pricing
  (light)".
- Trouble: density B0s (1.6e7/3.6e8/6.0e8) sit in the script
  header and read as merely-large slots; the actual-anchor
  crossings are 40–50× larger (up to 3e10, ~1e5 shards). Rule:
  density B0 always quoted with the actual-anchor crossing and
  shard count beside it, never alone.
- Trouble: t18's small d=32 makes the wide actual_opt grid
  counterproductive (ceiling 72.83→76.45 swamps the wider f),
  while t17/C19 gain ~1.5–3× — "wide grid helps" is field-
  dependent. Rule: quote ceiling at both grid points per field
  before claiming actual_opt headroom.
- Measure: next t17/t18/C19 delta artefact is an actual slope
  RESULT at B0=1e6, an exact W_S number, or a Jason R6/large-B0
  decision; 0 further calibration sheets until one lands.
