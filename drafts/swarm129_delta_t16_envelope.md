# swarm129 delta-t16-envelope — measured envelope at frozen B0=6e6, incl-all-S folded

Date: 2026-12-22. Read `drafts/swarm128_delta_ws_t16.md` +
`drafts/swarm128_delta_t15_envelope.md`. Ran locally exactly
`timeout 900 python3 -u drafts/bddf_plateau_actual_t15_t16.py
--t 16 --b0-16 6000000`, log `drafts/delta_t16_envelope.log`
(39 RESULT lines, gp_elapsed_s=134.3, total 139.8 s, EXIT:0).
Caps frozen B0=6e6/cap900, no raise/rerun. No Lean/GHA/git.
Labels whole: delta_paid=0, poitou_owed=1, grh=1, certified=0,
closes=0. W_all is an upper envelope (every ideal norm<=B0 as if
certified split); no prime is certified here.

## Verdict: envelope PASSES incl-all-S at frozen B0, both param sets; margin +3.04 actual

| mode | A | B_taper | W_exclS | ceil | margin excl-S | margin incl-S-odd | W_S(all) | margin incl-all-S | rho_needed incl-all-S |
|---|---|---|---|---|---|---|---|---|---|
| density_opt | 32.5 | 32.5 | 48.0891 | 55.7699 | -7.6809 | -0.6360 | 9.1605518339 | **+1.4797** | 0.9742 |
| actual_opt | 65.0 | 60.0 | 49.8466 | 55.9937 | -6.1472 | +0.9222 | 9.1879288114 | **+3.0407** | 0.9485 |

Whole tuple: t=16, n=31, B=8, d=512, rd=138.01, logD=152.747,
B0=6000000, primes=412848 (=pi(6e6)-1 odd, asserted in-script),
ideals_exclS=412627, deg1=412437, s_odd_ideals=18,
s_omitted=[2], S_odd_gain_lb=7.0694 (actual params),
slope_last=3.850 (actual params, 3e6->6e6), cross_checkpoint=
None (excl-S), tent_opt_margin=-7.7196,
plateau_gain_margin=1.5724. Checkpoints (actual params,
excl-S) W: 33.9359@1e5, 37.5205@2.5e5, 40.2113@5e5,
42.9069@1e6, 45.6079@2e6, 47.1779@3e6, 49.8466@6e6.
Incl-all-S W: 57.2497 (density) / 59.0345 (actual); incl-S-odd
W 55.1340 / 56.9160. Margins from script 4dp W/ceil plus exact
folded gains; last-digit rounding only.

W_S recomputed at measured params per swarm128 (not blind
9.1606), w(Q)=sum_m 4logQ/(Q^m+1) f(m logQ), truncated norms
Q=2; 3,9x3,81x2,6561x2; 7,343x2,2401x2,16807; 101x2,1030301;
107 (19 ideals; big-S norms >B0 contribute 0 under cut):
density W_S(odd)=7.0448717582, w(2)=2.1156800757,
W_S(all)=9.1605518339 — reproduces swarm128 exactly (formula
check). Actual (65,60): W_S(odd)=7.0694098004 (matches
in-script S_odd_gain_lb=7.0694 and s_odd_ideals=18 — the
in-script enumeration independently confirms the swarm128
odd-S norm list), w(2)=2.1185190109, W_S(all)=9.1879288114.
Note actual_opt maximised the excl-S margin; incl-all-S optimum
over f is >= +3.0407. A=65/B_taper=60 is grid edge in A
(scan capped A<=60, refinement reached 65); margin at that
fixed f is measured regardless of global optimality, and
choosing f after seeing prime data is pricing, not a certificate.

## Construction check (swarm128): excl-S ≈ -9 expected, measured -7.68 — no double-count

Swarm128: excl-S margin must print ≈-9, near-zero would signal
double-count/calibration failure, STOP. Measured density
excl-S -7.6809 (W=48.0891 vs anchor estimate 46.54, intercept
+1.549, just outside the ±1.5 band; same direction as t15's
+3.884 anchor failure, smaller). Not near zero, s_omitted=[2]
and S_odd gain matches exact W_S to 4dp, so no S leaking into
excl-S; deg1/primes=0.9990 (expected ~1, no root double-count),
ideals_exclS-deg1=190. Density slope 3e6->6e6 is
(48.0891-45.6357)/log2=3.539, no jump. Residual caveat: W/ceiling
formulas are the same script family as the t14 scorer; this run
does not independently re-derive them. certified=0 stands.
Incl-all-S estimate was -0.07±1.5 (swarm128); measured +1.4797
density — at the top edge of the band, the +1.549 intercept
miss being the whole story. rho_needed incl-all-S 1.001 est.
-> 0.9742 density / 0.9485 actual.

## What this buys / does not buy

Buys: t16 pairing/witness lane is priceable at frozen B0=6e6
with no B0 raise and no Jason cap decision — witnesses must
capture rho_needed=0.9485 of incl-all-S envelope weight at
(65,60) (0.9742 at density params). S weight is load-bearing
for the sign excl-S (-6.15) and p=2 is load-bearing at density
params (incl-odd -0.6360 -> incl-all +1.4797) but not at
actual_opt (incl-odd already +0.9222); quote all three margins
with (A,B_taper,B0,S-inclusion). The swarm125 crossing
(~8.1e7, >=186 shards) and any modest-B0-step pricing are both
moot. Does not buy: delta payment. delta_paid=0 until certified
subset/pairing witnesses capturing >=94.9% of envelope weight
+ Poitou formalisation; grh=1, poitou_owed=1, closes=0. The
witness lane is tight (rho 0.9485, vs t15's 0.8689) — that,
not the envelope, is now the t16 delta constraint. Next:
pairing-lane pricing sheet at frozen B0 (main dispatch); no
Jason decision owed for that pricing.

RESULT swarm129_delta_t16_envelope measured=1 B0=6000000 cap900_used139.8s primes=412848 ideals_exclS=412627 deg1=412437 s_odd_ideals=18 s_omitted=[2] density_A32.5_Bt32.5_W48.0891_ceil55.7699_margin_excl-7.6809_WSodd7.0448717582_margin_incl_odd-0.6360_w2_2.1156800757_WSall9.1605518339_Wincl57.2497_margin_incl_all+1.4797_rho_incl0.9742 actual_A65_Bt60_W49.8466_ceil55.9937_margin_excl-6.1472_rho_excl1.1233 S_odd_gain7.0694098004_margin_incl_odd+0.9222_rho_incl_odd0.9838 w2=2.1185190109 WSall9.1879288114 Wincl59.0345 margin_incl_all+3.0407 rho_needed_incl0.9485 slope_last3.850 tent_margin-7.7196 construction_check_excl_near_minus9=pass_intercept+1.549_vs_anchor_deg1_per_prime0.9990 B0_raise_moot=1 pairing_priceable_frozen_B0=1 delta_paid=0 poitou_owed=1 grh=1 certified=0 closes=0 log=drafts/delta_t16_envelope.log
EXIT:0

## Friction footer

- Trouble: none in execution — 140 s local run, first try,
  EXIT:0, in-script S_odd gain matched exact W_S(odd) to 4dp.
  The estimate band again missed on intercept (+1.549 vs ±1.5
  band, t15 +3.884): cross-field anchor bands must carry a
  separate intercept term >=2 or not quote sign at all.
  Rule from swarm128 stands, now 2/2 fields.
- Trouble: actual_opt A=65 sits past the wide-grid edge
  (A<=60 scan + refinement); margin is valid at fixed f but
  "actual_opt" is a grid artefact label. Rule: quote (A,B_taper)
  with every margin (done above), never "optimum" bare.
- Measure: t15+t16 envelopes both pass incl-S at frozen B0
  (rho 0.8689/0.9485); envelope measurement is cheap (~1-2 min
  local) — remaining delta slices should be measured before
  any crossing/shard pricing, per swarm128 rule.
