# swarm129 delta-WS-t17 — exact W_S for omitted S primes (cheap, RUN)

Date: 2026-12-22. Swarm127/128 method applied to t17, the next
slice whose incl-S margin was still priced with W_S uncomputed
(swarm116: "counts are unknown without enumeration", t14-sized
gain 3.0125 scenario). Ran inline: PARI/gp `nfinit` (35 s at
n=33, `parisize` raised — see friction) + `idealprimedec` at
every S prime, and `bddf_plateau.f_plateau` weights. No
Lean/GHA/git/long CAS. Only this file written. Labels whole:
delta_paid=0, poitou_owed=1, grh=1, certified=0, closes=0.
Caps frozen: script-default B0=1e6, cap900 slope slot, density
params A=B_taper=32.5, ceiling=62.2534 (B=7, d=256,
kerDimUpper=7/threshold=14 — iso ceiling whole, span 5/5 in
computed kernel does not lower it).

## Verdict: W_S(all S, norm≤B0)=3.8874 exact — S does NOT rescue t17 (unlike t15/t16)

Exact gain at density params is **3.8874**, somewhat above
swarm116's t14-sized scenario (3.0125) but nowhere near the
estimated excl-S deficit. Estimated incl-all-S margin at
default B0=1e6 is **-18.27±1.5** (band -19.77..-16.77, whole
band deeply negative), rho_needed est. 1.55 excl-S →
**1.42 incl-S** (still >1, pairing impossible at this B0 for
every certified subset). Crossing estimate moves only by the
slope factor e^(3.887/3.5)≈3.0: ~6.1e8 excl-S → **~2.0e8
incl-S**, still a Jason-scale campaign (~640 shards at the
unmeasured 37 ms unit cost, labelled estimate), not a slot.
So swarm116's qualitative verdict survives exact W_S — this
is the control case proving the swarm127/128 rule cuts both
ways: t15/t16 flipped, t17 does not, and now none of the
three is priced on an unbounded omitted term. What changes
operationally: the at-most-one cap900 slope slot's
`incl_S_odd` RESULT (predicted gain 1.7717 in-script, p=3
degree-1 ideal only) must be folded with W_S(p=2)=2.1157 at
measured params or it understates incl-S by that much; its
role remains slope/calibration falsifier only.

## Exact decomposition above S primes

K=Q[z]/(g33), g33=z^33+4(z^32+…+1), n=33.
S_fin=[2,3,3405562174779838581949267,
35742965420537345919218091786679028107] (export
`descentPrimes`). index=65536=2^16, so p=2 divides index and
Dedekind/factormod is invalid there; decomposition at **all**
S primes is from `nfinit(g33)`+`idealprimedec` (swarm127
method). Checks: disc=522804426171686496410312700728379592700970956723329740339655048035303424,
index=65536, sign=[1,16] all match
`drafts/t17_selmer_fast_v3.json`; Σe·f=33 at each p;
`idealnorm=p^f`; `idealval(nf,p,pr)=e` per ideal. Count
cross-check: ideals above 3 and the two huge primes total
3+6+4=13 = the selmer script's asserted `rest=13`, plus the
single p=2 ideal = 14 S ideals (ambient accounting
31=1+16+1+13). Odd-p cross-check: factormod(g33,3) shapes
(deg,exp)=(1,1),(16,1),(16,1) agree with exact (f,e) (valid,
3∤index).

| p | ideals (e,f) | norms Q=p^f ≤B0=1e6 |
|---|---|---|
| 2 | (33,1) | 2 |
| 3 | (1,1),(1,16)×2 | 3 (1 of 3; 3^16=43046721>B0) |
| 3405562174779838581949267 | (1,1)×2,(2,1),(1,9)×2,(1,11) | none (p>B0) |
| 35742965420537345919218091786679028107 | (2,1),(1,6),(1,8),(1,17) | none (p>B0) |

Cross-check p=2 by hand: Newton polygon of g33 at 2 is the
single segment (0,2)–(33,0), slope -2/33, totally ramified
e=33,f=1 (also `idealval(x^17/2)=17·2-33=1`, verified in-run,
the selmer script's uniformiser). Note the p=3 shape is the
opposite of t16's p=3: one degree-1 ideal and two f=16
ideals whose norms sit above B0, so there is no f≥2
small-norm contribution to miss here — the whole gain is the
two degree-1 ideals above 2 and 3.

## Weights (A=B_taper=32.5; w(Q)=Σ_m 4·logQ/(Q^m+1)·f(m·logQ))

Same formula as `bddf_plateau_actual_t17_t19` terms / t14
scorer; validated w(2)=2.1156800757, w(3)=1.7716783775,
w(81)=0.2147202508 reproduce swarm127/128 banked values to
10 dp. Each distinct ideal counted once, e does not multiply.
Truncated = norm≤B0=1e6 (the envelope-foldable gain);
unrestricted adds the >B0 ideals (weights via log-norm form,
no float overflow at f=17).

```
w(2)=2.1156800757  w(3)=1.7716783775  w(3^16)=1.398373e-06

W_S(p=2)              = 2.1156800757   [omitted by script]
W_S(p=3)   trunc      = 1.7716783775   (unrestr 1.7716811742)
W_S(huge S primes)    = 0 trunc, 3.93e-23 unrestr
W_S(odd, trunc)       = 1.7716783775   [= script incl_S_odd gain]
W_S(all S, trunc)     = 3.8873584532
W_S(all S, unrestr)   = 3.8873612500
```

Param sensitivity (actual_opt unknown pre-envelope):
W_S(all S, trunc) is 3.864 at (16,16), 3.881 at (24,24),
3.887 at (32.5,32.5), 3.889 at (48,32.5), 3.893 at (60,55) —
nearly param-free; still recompute w(2) at the measured
actual_opt (A,B_taper) when folding (free to avoid, swarm128
rule), though here the ≤0.03 spread is immaterial against an
18-point deficit.

## Reading vs swarm116 (estimate arithmetic, labelled)

```
margin_excl_S      est. = -22.15 ± 1.5  (W_all est. 40.1, ceil 62.2534)
margin_incl_S_odd  est. = -22.15 + 1.7717 = -20.38 ± 1.5  (script line)
margin_incl_all_S  est. = -22.15 + 3.8874 = -18.27 ± 1.5
rho_needed         est. = 62.2534/(40.1+3.8874) = 1.415 (was 1.553)
crossing           est. = ~6.1e8 / e^(3.8874/3.5) ≈ 2.0e8 incl-S
```

Inclusion legitimacy: L=Cl_S quotient, S classes vanish in
Cl_S (`bddf_gs_definition.py`); including all S ideals is not
an extra assumption, omission was skip-safe and lossy
(swarm127). Always quote excl-S, incl-S-odd and incl-all-S
margins with (A,B_taper,B0,S-inclusion). Pays nothing by
itself: delta_paid=0 until measured envelope + pairing
witnesses + Poitou formalisation; no GRH label moves, the
iso ceiling (kerDimUpper=7) is untouched, no leaf closes.
Unlike t15 (gain 6.09 > deficit 3.76) and t16 (gain 9.16 ≈
deficit 9.23), t17's deficit is ~5.7× its exact S gain — no
folding or param choice changes the sign, and the delta lane
at t17 stays deferred behind t15/t16 envelope RESULTs and a
Jason large-B0 decision that this sheet does not price as a
slot.

## Next step (unchanged dispatch, changed scoring)

1. At most one cap900 slope slot per swarm116/117 (kind=sage,
   R1.H2 ref, t17 selector + `--b0 1000000` after script
   hardening — as-is it runs t17/t18/C19, do not dispatch),
   sequenced behind the t15/t16 envelope RESULTs. Role:
   slope/calibration falsifier only; predicted incl-all-S
   margin ≈-18.3±1.5, so a measured margin above ~-10 would
   refute the t14-anchored calibration upward and reprice.
2. Score incl-all-S as W_all + S_odd_gain_lb (in-script,
   predicted 1.7717 at density params) + W_S(p=2 at measured
   params) − ceiling, whole tuple; excl-S margin must still
   print ≈-22 (construction check — a near-zero excl-S margin
   at B0=1e6 would signal double-count/calibration failure,
   STOP).
3. No Jason decision owed for the measurement or folding
   W_S. B0≫1e6 (crossing est. ~2.0e8 incl-S) remains Jason's
   campaign decision, not authorised by this sheet; t18/C19
   exact-W_S sheets are the same cheap precondition before
   any incl-S quote there (their S sets have more small
   primes: t18 179/891571, C19 433/467/22259 per swarm116).

Reproduction (~40 s): gp brace-wrapped, `default(parisize,
268435456)` first (default stack overflows at n=33),
`nf=nfinit(x^33+4*sum(i=0,32,x^i))`, `idealprimedec(nf,p)`
for p in S_fin, `factormod` cross-check at p=3; python
`drafts/bddf_plateau.f_plateau` weights as above. GP is at
`~/miniforge3/envs/sage/bin/gp`, not on PATH.

RESULT swarm129_delta_ws_t17 WS_exact=1 dec2=[(33,1)]_Q2 dec3=[(1,1),(1,16)x2] dec3405562174779838581949267=[(1,1)x2,(2,1),(1,9)x2,(1,11)] dec35742965420537345919218091786679028107=[(2,1),(1,6),(1,8),(1,17)] sum_ef=33_each disc_index_sign_match_export=1 rest13_count_check=1 WS_p2=2.1156800757 WS_p3_trunc=1.7716783775 WS_odd_trunc=1.7716783775 WS_allS_trunc=3.8873584532 WS_allS_unrestr=3.8873612500 A=B_taper=32.5 B0=1000000 ceil=62.2534 margin_excl_est=-22.15_pm1.5 margin_incl_odd_est=-20.38_pm1.5 margin_incl_allS_est=-18.27_pm1.5_band_-19.77_-16.77 rho_needed_est_incl=1.415 crossing_est_incl=2.0e8 S_rescue=0 swarm116_verdict_confirmed=1 envelope_measured=0 fold_WS_p2_at_measured_params=owed delta_paid=0 poitou_owed=1 grh=1 certified=0 closes=0 dispatched=0
EXIT:0

## Friction footer

- Trouble: first gp run died on PARI stack overflow
  (default 8 MB) at nfinit n=33 and burned ~45 s before the
  parisize-raised rerun (35 s nfinit). t15/t16 briefs said
  "seconds, nfinit 0.1–1.6 s" — that does not scale to n=33.
  Rule: gp briefs for n≥33 state `default(parisize,...)`
  up front (selmer script uses 4 GB) and budget ~1 min, not
  seconds; brace-wrap + `< /dev/null` + timeout per swarm128.
- Trouble: weight loop overflowed float on Q=p^17 for the
  huge S prime (Q>1e308) in the print path. Rule: weights
  computed from log-norm (f·log p) throughout, never
  materialise Q as float for huge S primes.
- Measure: t17 incl-S is now exact-W_S priced and still
  dead at default B0; next t17 delta artefact is the slope
  slot RESULT folded with W_S(p=2), or a Jason B0 decision —
  no further t17 pricing sheets. t18/C19 exact W_S owed
  before any incl-S quote there.
