# swarm128 delta-WS-t16 — exact W_S for omitted S primes (cheap, RUN)

Date: 2026-12-22. Per swarm125 item 3 ("exact W_S at p=3,7,101,107
pins the incl-S scenario") + swarm127 method, extended to p=2 (the
one prime the envelope script's `incl_S_odd` actually omits,
2|index) and the big S prime 8651143. Ran inline, seconds total:
PARI/gp `nfinit`+`idealprimedec` (nfinit 0.10 s) and
`bddf_plateau.f_plateau` weights. No Lean/GHA/git/long CAS.
Only this file written. Labels whole: delta_paid=0,
poitou_owed=1, grh=1, certified=0, closes=0. Caps frozen:
BDDF B0=6e6, cap900, density params A=B_taper=32.5,
ceiling=55.7699.

## Verdict: W_S(all S, norm≤B0)=9.1606 exact — swarm125 scenario refuted, t16 at the crossing

The omitted S weight is **2–4× every priced scenario** in
swarm125 (gain 2/3/4, "even a t14-sized gain 3.0125 leaves
≈-6.2", "S does not rescue t16 at 6e6 on any priced
scenario"). Exact gain at density params is **9.1606**, driven
by p=3 splitting into 8 small-norm ideals (5.1988) plus p=2
(2.1157) — swarm125 priced only per-degree-1-ideal weights with
counts unknown, and both the degree-1 counts and the f≥2
small-norm ideals were load-bearing. Estimated incl-S margin
at frozen B0=6e6 becomes **-0.07±1.5** (band -1.57..+1.43,
sign undetermined), rho_needed est. 1.198 excl-S → **1.001
incl-S**. The swarm125 crossing estimate (~8.1e7 excl-S,
2.6e7 at gain 4, ≥186 shards) is **dead**: on this calibration
the crossing sits at ≈6e6, i.e. possibly already inside frozen
B0, possibly a modest B0 step — the envelope measurement, not
a campaign, decides. This does **not** pay delta: W_all=46.54
is still an unmeasured t14-anchored estimate, and the quotable
margin exists only from the cap900 envelope slot scored whole.
What changes: that slot is now decision-relevant (predicted
≈0 incl-S, not -9.23/-6.23), and its `incl_S_odd` RESULT
(gain 7.0449 in-script) must be folded with W_S(p=2)=2.1157
or it understates the margin by that much.

## Exact decomposition above S primes

K=Q[z]/(g32), g32=z^31+4(z^30+…+1), n=31. p=2 divides
index=32768=2^15, so Dedekind/factormod is invalid there and
decomposition is from `nfinit(g32)`+`idealprimedec` (swarm127
method); odd p∤index, factormod valid and agrees with
idealprimedec at every odd p below. Checks:
disc=-2173564357329844639464365295593288168704001206491035615968746274816
and index=32768 match `drafts/t16_selmer_fast_v3.json`,
sign=[1,15]; Σe·f=31 at each p; `idealnorm=p^f`;
`idealval(nf,p,pr)=e` per ideal. Count cross-check: ideals
above 3,7,101,107,8651143 total 8+7+6+3+5=29, so the selmer
script's asserted `rest=39` (all S ideals except the single
p=2 ideal) forces 10 ideals above the huge S prime
3093114177462977494686107993820441047204845537 (derived, not
computed; its weight is <1.4e-42, see below). Total 40 S ideals.

| p | ideals (e,f) | norms Q=p^f ≤B0 in bold count |
|---|---|---|
| 2 | (31,1) | 2 |
| 3 | (1,1),(1,2)×3,(1,4)×2,(1,8)×2 | 3, 9×3, 81×2, 6561×2 (all 8) |
| 7 | (2,1),(1,3)×2,(1,4)×2,(1,5),(1,10) | 7, 343×2, 2401×2, 16807 (6 of 7; 7^10=282475249>B0) |
| 101 | (1,1),(2,1),(1,3),(1,7),(1,8),(1,10) | 101×2, 1030301 (3 of 6) |
| 107 | (2,1),(1,12),(1,17) | 107 (1 of 3) |
| 8651143 | (2,1),(1,3),(1,4),(1,7),(1,15) | none (p>B0) |

Cross-check p=2 by hand: Newton polygon of g32 at 2 is the
single segment (0,2)–(31,0), slope -2/31, totally ramified
e=31,f=1 (also `idealval(x^16/2)=16·2-31=1`, the selmer
script's uniformiser). factormod(g32,2)=(deg,exp)=(1,31)
happens to match (f,e) a posteriori — coincidence, **not** a
justification; quote nfinit, never factormod, at p|index.

## Weights (A=B_taper=32.5; w(Q)=Σ_m 4·logQ/(Q^m+1)·f(m·logQ))

Same formula as `bddf_plateau_actual_t15_t16.terms` / t14
scorer; validated w(2)=2.1156800757, w(3)=1.7716783775,
w(81)=0.2147202508 reproduce swarm127's banked values to
10 dp. Each distinct ideal counted once, e does not multiply.
Truncated = norm≤B0=6e6 (the envelope-foldable gain);
unrestricted adds the >B0 ideals.

```
w(2)=2.1156800757  w(3)=1.7716783775  w(9)=0.9957979422
w(81)=0.2147202508 w(6561)=0.0051442630
w(7)=1.1511561973  w(343)=0.0668306429  w(2401)=0.0125562353
w(16807)=0.0022034854
w(101)=0.1806456329 w(1030301)=0.0000487307  w(107)=0.1725970912

W_S(p=2)              = 2.1156800757
W_S(p=3)              = 5.1988012316   (all 8 ideals ≤B0)
W_S(p=7)   trunc      = 1.3121334390   (unrestr 1.3121336671)
W_S(p=101) trunc      = 0.3613399964   (unrestr same to 1e-10)
W_S(p=107) trunc      = 0.1725970912   (unrestr same to 1e-10)
W_S(p=8651143) trunc  = 0              (unrestr 6.4904e-06)
W_S(odd, trunc)       = 7.0448717582   [= script incl_S_odd gain]
W_S(all S, trunc)     = 9.1605518339
W_S(all S, unrestr)   = 9.1605585525 + <1.4e-42 (huge prime)
```

Param sensitivity (actual_opt unknown pre-envelope):
W_S(all S, trunc) is 9.048 at (16,16), 9.130 at (24,24),
9.161 at (32.5,32.5), 9.169 at (48,32.5), 9.186 at (60,55) —
small-Q weight is nearly param-free; recompute at the
measured actual_opt (A,B_taper) when folding, do not fold
9.1606 blind at other params (error ≤0.12 over the grid, but
free to avoid — and here 0.12 is larger than the estimated
margin, so it is not optional).

## Reading vs swarm125 (estimate arithmetic, labelled)

```
margin_excl_S      est. = -9.23 ± 1.5   (W_all est. 46.54, ceil 55.7699)
margin_incl_S_odd  est. = -9.23 + 7.0449 = -2.19 ± 1.5  (script line)
margin_incl_all_S  est. = -9.23 + 9.1606 = -0.07 ± 1.5
rho_needed         est. = 55.7699/(46.54+9.1606) = 1.001 (was 1.198)
```

Inclusion legitimacy: L=Cl_S quotient, S classes vanish in
Cl_S (`bddf_gs_definition.py`); including all S ideals is not
an extra assumption, omission was skip-safe and lossy
(swarm127, t15; t9/t12 scorer already includes p=2 by hand).
S gain is load-bearing at t16 exactly as at t14/t15 — always
quote excl-S, incl-S-odd and incl-all-S margins with
(A,B_taper,B0,S-inclusion). Pays nothing by itself:
delta_paid=0 until measured envelope + pairing witnesses +
Poitou formalisation; no GRH label moves, no leaf closes.
Note rho_needed≈1.001 means even if measured margin lands
slightly negative, pairing at frozen B0 needs ~100% of
envelope weight — the witness lane, not just the envelope,
is at its limit; a small measured deficit prices a modest
B0 step for Jason, not the swarm125 campaign.

## Next step (dispatch unchanged in shape, changed in meaning)

1. Envelope slot per swarm125 (kind=sage, R1.H2 ref,
   `args="--t 16 --b0-16 6000000"`, cap900), still serialized
   behind the t15 envelope RESULT (same kind+target). It is
   no longer slope/falsification-only: predicted incl-all-S
   margin ≈0±1.5 makes it the t16 delta decision measurement.
2. Score incl-all-S as W_all + S_odd_gain_lb (in-script,
   predicted 7.0449 at density params) + W_S(p=2 at measured
   params) − ceiling, whole tuple; excl-S margin must still
   print ≈-9 (construction check — a near-zero excl-S margin
   at B0=6e6 would signal double-count/calibration failure,
   STOP).
3. If measured incl-all-S margin ≥0: pairing lane priceable
   at frozen B0, rho_needed≈1.00 — new pricing sheet, no B0
   raise. If margin in (-2,0): reprice a modest B0 step for
   Jason from measured slope (not 8.1e7). If margin ≤-2
   (calibration refuted downward): swarm125 deferral returns.
   Jason decisions owed: none for the measurement or folding
   W_S; B0>6e6 only if measured margin <0, sized by slope.

Reproduction (seconds): gp with brace-wrapped script
`nf=nfinit(x^31+4*sum(i=0,30,x^i))`, `idealprimedec(nf,p)`
for p in [2,3,7,101,107], `factormod` cross-check incl.
8651143; python `drafts/bddf_plateau.f_plateau` weights as
above. GP is at `~/miniforge3/envs/sage/bin/gp`, not on PATH.

RESULT swarm128_delta_ws_t16 WS_exact=1 dec2=[(31,1)]_Q2 dec3=[(1,1),(1,2)x3,(1,4)x2,(1,8)x2] dec7=[(2,1),(1,3)x2,(1,4)x2,(1,5),(1,10)] dec101=[(1,1),(2,1),(1,3),(1,7),(1,8),(1,10)] dec107=[(2,1),(1,12),(1,17)] dec8651143=[(2,1),(1,3),(1,4),(1,7),(1,15)] sum_ef=31_each disc_index_sign_match_export=1 rest39_count_check=1_huge_prime_10_ideals_derived WS_p2=2.1156800757 WS_p3=5.1988012316 WS_p7_trunc=1.3121334390 WS_p101_trunc=0.3613399964 WS_p107_trunc=0.1725970912 WS_odd_trunc=7.0448717582 WS_allS_trunc=9.1605518339 WS_allS_unrestr=9.1605585525 A=B_taper=32.5 B0=6000000 ceil=55.7699 margin_excl_est=-9.23_pm1.5 margin_incl_odd_est=-2.19_pm1.5 margin_incl_allS_est=-0.07_pm1.5_band_-1.57_+1.43 rho_needed_est_incl=1.001 swarm125_gain_scenarios_2_3_4_refuted=1 crossing_8.1e7_dead=1 envelope_measured=0 fold_WS_p2_at_measured_params=owed delta_paid=0 poitou_owed=1 grh=1 certified=0 closes=0 dispatched=0
EXIT:0

## Friction footer

- Trouble: swarm125 priced t16 "predicted-dead, S does not
  rescue on any priced scenario" with W_S uncomputed — the
  uncomputed term (9.16) was 2–4× its scenarios and ≈ the
  whole deficit (9.23), and cost ~0.1 s of nfinit. This is
  the swarm127 t15 failure repeated one slice later, after
  swarm127 wrote the rule. Rule (restated, now twice-burned):
  no margin-sign or crossing pricing sheet ships while an
  omitted S term is unbounded — exact W_S is a precondition,
  computed in the same lane, not an "optional light item".
- Trouble: swarm125's scenario arithmetic used per-degree-1
  weights only; at t16 p=3 alone contributes 3.43 from f≥2
  ideals (9,81,6561 norms) vs 1.77 degree-1. Rule: S-gain
  scenarios must include f≥2 small-norm ideals or state
  themselves degree-1-only lower bounds, never "gain" plain.
- Trouble: gp script without braces fails line-by-line
  (foreach syntax error) and then waits on stdin — a 120 s
  timeout burned before the brace-wrapped rerun took 0.2 s.
  Rule: gp heredocs are brace-wrapped `{ ... }` and always
  run with `< /dev/null` + timeout.
- Measure: next t16 delta artefact is the measured envelope
  RESULT folded with W_S(p=2) at measured params; swarm125's
  crossing/shard numbers are not to be quoted again.
