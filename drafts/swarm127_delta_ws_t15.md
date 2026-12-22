# swarm127 delta-WS-t15 — exact W_S for omitted p=2,3 (cheap, RUN)

Date: 2026-12-22. Per swarm121 ("exact W_S (p=2,3) computation is
the only parallel light item that could move the incl-S number
without a cap raise") + swarm122. Ran inline, seconds total:
PARI/gp 2.17.4 `nfinit`+`idealprimedec` (nfinit 0.3–1.6 s) and
`bddf_plateau.f_plateau` weights. No Lean/GHA/git/long CAS.
Only this file written. Labels whole: delta_paid=0,
poitou_owed=1, grh=1, certified=0, closes=0. Caps frozen:
BDDF B0=3e6, cap900, density params A=B_taper=32.5,
ceiling=47.8360 (not the moot cond2 halving N6200/cap1800).

## Verdict: W_S(p=2,3)=6.0885 exact — flips the estimated incl-S sign

The omitted S weight is **large, not a correction**: at density
params it exceeds the whole estimated excl-S deficit
(-3.76±1.5, swarm121, estimate not measurement). Estimated
incl-S margin at frozen B0=3e6 becomes **+2.33±1.5** (band
+0.83..+3.83, whole band positive), rho_needed est.
1.085 excl-S → **0.954 incl-S**. This does **not** pay delta
and does not replace the envelope measurement: W_all=44.07 is
still an unmeasured t14-anchored estimate, and the quotable
margin exists only from the swarm122 cap900 slot scored whole
(B0, A, B_taper, S-inclusion, W_all, ceiling, margin,
rho_needed). What changes: that slot is now predicted to pass
incl-S at frozen B0, and its `incl_S_odd` RESULT (gain exactly
0 in-script) must be folded with this constant or it will
understate the margin by ~6.09.

## Exact decomposition above p=2,3 (both divide index=49152=2^14·3)

Dedekind/factormod is invalid at both primes, so decomposition
is from `nfinit(g30)`, g30=z^29+4(z^28+…+1), then
`idealprimedec` — exact field arithmetic, no GRH in this step
(GRH label is the clgp/delta context, unchanged). Checks:
disc=1151874665166850397284804676934979125587060634946942361665536
and index=49152, sign=[1,14] all match
`drafts/t15_selmer_fast_v3.json`; Σe·f=29 at each p;
`idealnorm=p^f`; `idealval(nf,p,pr)=e` per ideal.

| p | ideals (e,f) | norms Q=p^f |
|---|---|---|
| 2 | (29,1) | 2 |
| 3 | (2,1), (3,1), (3,4), (3,4) | 3, 3, 81, 81 |

Cross-checks: p=2 by hand — Newton polygon of g30 at 2 is the
single segment (0,2)–(29,0), slope -2/29, so totally ramified
e=29,f=1 (also `idealval(x^15/2)=1`, the selmer script's
uniformiser). Ideal counts: p=3 gives 4, big S primes
3559559/338336653/43188611737/3606249139079 give 4/5/5/4 by
factormod (valid, p∤index, Σdeg·exp=29 each), total
4+4+5+5+4=22 = the selmer script's asserted `rest=22`, plus
1 above 2 = 23 S ideals. Note factormod(g30,3) shapes
(deg,exp)=(1,3),(1,2),(4,3),(4,3) happen to match the exact
(f,e) multiset a posteriori — coincidence, **not** a
justification; quote nfinit, never factormod, at p|index.

## Weights (A=B_taper=32.5; w(Q)=Σ_m 4·logQ/(Q^m+1)·f(m·logQ))

Same formula as `bddf_plateau_actual_t15_t16.terms` /
t14 scorer; validated w(3)=1.7716783775 reproduces swarm120's
banked t14 value to 10 dp. Each distinct ideal counted once,
e does not multiply. All Q≤81≪B0=3e6, so the B0 cut is
irrelevant here.

```
w(2)=2.1156800757   w(3)=1.7716783775   w(81)=0.2147202508
W_S(p=2)   = 2.1156800757
W_S(p=3)   = 2*w(3)+2*w(81) = 3.9727972565
W_S(p=2,3) = 6.0884773323
W_S(big S primes, all ideals, unrestricted) = 1.5678e-05
W_S(all S) = 6.0884930098   [big-S part omitted under B0 cut: 0]
```

Param sensitivity (actual_opt unknown pre-envelope): W_S(p=2,3)
is 6.039 at (16,16), 6.075 at (24,24), 6.088 at (32.5,32.5),
6.092 at (48,32.5), 6.099 at (60,55) — small-Q weight is
nearly param-free; recompute w(2),w(3),w(81) at the measured
actual_opt (A,B_taper) when folding, do not fold 6.0885 blind
at other params (error ≤0.05 over the grid, but free to avoid).

## Reading vs swarm121 (estimate arithmetic, labelled)

```
margin_excl_S  est. = -3.76 ± 1.5        (W_all est. 44.07, ceil 47.8360)
margin_incl_S  est. = -3.76 + 6.0885 = +2.33 ± 1.5
rho_needed     est. = 47.8360/(44.07+6.0885) = 0.954  (was 1.085)
```

Inclusion legitimacy: L=Cl_S quotient, S classes vanish in
Cl_S (`bddf_gs_definition.py`); including all S ideals is not
an extra assumption, omission was skip-safe and lossy (t9/t12
scorer already includes p=2 by hand). S gain is load-bearing
at t15 exactly as at t14 — always quote both margins with
(A,B_taper,B0,S-inclusion). Pays nothing by itself:
delta_paid=0 until measured envelope + pairing witnesses +
Poitou formalisation; no GRH label moves, no leaf closes.

## Next step (unchanged dispatch, changed scoring)

1. Swarm122 cap900 envelope slot as specified (hardened script
   pushed first, R1.H2 ref, `--t 15 --b0-15 3000000`).
2. Score incl-S as W_all + W_S(p=2,3 at measured params) +
   in-script S_odd_gain_lb (=0 at B0=3e6) − ceiling, whole
   tuple; excl-S margin must still print negative-ish
   (construction check — a positive excl-S margin at B0=3e6
   would signal double-count/calibration failure, STOP).
3. If measured incl-S margin ≥0 (predicted +2.3±1.5): pairing
   lane priceable at frozen B0, rho_needed≈0.95 of envelope
   weight — new pricing sheet, no B0 raise needed. If measured
   W_all falls >2.3 below estimate, incl-S still fails and
   swarm121's Jason B0 decision returns. No Jason decision
   owed for the measurement or for folding W_S.

Reproduction (seconds): gp `nf=nfinit(x^29+4*sum(i=0,28,x^i))`,
`idealprimedec(nf,2)`, `idealprimedec(nf,3)` print (e,f);
python `drafts/bddf_plateau.f_plateau` weights as above.
GP is at `~/miniforge3/envs/sage/bin/gp`, not on PATH.

RESULT swarm127_delta_ws_t15 WS_p23_exact=1 dec2=[(29,1)]_Q2 dec3=[(2,1),(3,1),(3,4),(3,4)]_Q3,3,81,81 sum_ef=29,29 disc_index_sign_match_export=1 rest22_count_check=1 w2=2.1156800757 w3=1.7716783775 w81=0.2147202508 WS_p2=2.1156800757 WS_p3=3.9727972565 WS_p23=6.0884773323 WS_bigS_unrestricted=1.5678e-05 WS_allS=6.0884930098 A=B_taper=32.5 B0=3000000 ceil=47.8360 margin_excl_est=-3.76_pm1.5 margin_incl_est=+2.33_pm1.5_band_+0.83_+3.83 rho_needed_est_incl=0.954 envelope_measured=0 fold_WS_at_measured_params=owed delta_paid=0 poitou_owed=1 grh=1 certified=0 closes=0 dispatched=0
EXIT:0

## Friction footer

- Trouble: swarm121 priced t15 as predicted-dead at frozen B0
  with W_S "uncomputed, no number exists" — the uncomputed term
  (6.09) was larger than the deficit it was caveating (3.76),
  and cost ~1 s of nfinit. Rule: never price a margin sign
  while an omitted term is unbounded; bound or compute omitted
  S weight before the pricing sheet, not after.
- Trouble: envelope script's `incl_S_odd` gain is exactly 0 at
  t15 B0=3e6 by construction (p=2,3 omitted, next S prime
  >B0), so its incl-S RESULT line will read as excl-S unless
  folded. Rule: incl-S RESULTs name which S primes are in;
  a gain=0 incl-S line at a field with small omitted S primes
  is a folding trap, label it `S_included=none_effective`.
- Trouble: `gp` not on PATH (`~/miniforge3/envs/sage/bin/gp`);
  `find ~ -name gp` hangs. Rule: briefs/scripts use the
  find_gp candidate list, never bare `gp` or home-wide find.
- Measure: next t15 delta artefact is the measured envelope
  RESULT folded with W_S at measured params; 0 further pricing
  sheets (swarm121 rule, now with sign flipped).
