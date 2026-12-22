# swarm129 delta-WS-t18-C19 — exact W_S, omitted S primes (cheap, RUN)

Date: 2026-12-22. Extends swarm127 (t15) / swarm128 (t16) exact-W_S
method to the last two slices swarm116 priced with W_S uncomputed
("counts unknown", t14-sized gain 3.0125 scenario). Ran inline,
seconds: PARI/gp `nfinit`+`idealprimedec` re-verification of all
small S primes + `bddf_plateau.f_plateau` weights; huge-prime
decompositions taken from banked selmer logs (exact `idealprimedec`
output, Σe·f checked). No Lean/GHA/git/long CAS. Only this file
written. Labels whole: delta_paid=0, poitou_owed=1, grh=1,
certified=0, closes=0. Caps frozen: envelope script default
B0=1e6 (`bddf_plateau_actual_t17_t19.py`, UNRUN), density params
A=B_taper=32.5, ceilings t18 72.8263 / C19 74.5317 (reproduced
exactly from exports via the script's `ceiling`).

## Verdict: W_S exact t18=7.1120, C19=4.0545 — no rescue, unlike t15/t16

The omitted/in-script S weight is again 1.3–2.4× swarm116's
t14-sized scenario (t18 p=3 alone contributes 4.5392: two degree-1
ideals + one norm-9), but here the estimated excl-S deficits at
B0=1e6 are −32.7/−34.4, so incl-all-S margins stay ≈ **−25.6
(t18) / −30.3 (C19)** ±1.5 — sign nowhere near flipping, rho_needed
est. 1.54/1.69, crossings est. shrink only by e^(−W_S/3.5):
t18 ~1.7e10 → ~2.2e9, C19 ~3.0e10 → ~9.4e9 (A=B_taper=32.5,
slope≈3.5). swarm116's verdict stands whole: no live slot at frozen
B0, crossings Jason-scale, R6/large-B0 is Jason's. What this pins:
the envelope script's `incl_S_odd` gain at density params must read
**4.9963 (t18) / 1.9388 (C19)**, and folding the omitted p=2 term
adds exactly **2.1156800757** at those params (recompute at measured
actual_opt) — without the fold the incl-S line understates by that
much, immaterial to the sign here but required for a quotable tuple.
Pays nothing: W_all is still an unmeasured t14-anchored estimate
(40.1±1.5 at 1e6); delta_paid=0 until measured envelope + pairing
witnesses + Poitou formalisation.

## Exact decomposition above S primes

K_t=Q[z]/(g_{2t}), g=x^(2t−1)+4(x^(2t−2)+…+1); t18 n=35,
index=131072=2^17, sign=[1,17]; C19 n=37, index=262144=2^18,
sign=[1,18]. disc/index match `t18_selmer_fast_v3.json` /
`c19_selmer_export.json`. p=2 divides index, so decomposition there
is `nfinit`+`idealprimedec` only (hand check: Newton polygon single
segment (0,2)–(n,0), slope −2/n, totally ramified e=n,f=1 both
fields). Odd p∤index (index a 2-power), factormod valid and agrees
with idealprimedec at every small odd p re-run here. Checks per
ideal: Σe·f=n, `idealnorm=p^f`, `idealval(nf,p,pr)=e`. Huge-prime
(e,f) from banked logs `pari_20261220_t18_selmer_v3.log` /
`pari_20261219_c19_selmer_export.log` (Σe·f=n verified); odd-ideal
counts rest=29 (t18) / 32 (C19) match the selmer scripts' asserts,
totals 30/33 S ideals.

t18 S=[2,3,179,891571,246392311046971547,12692574480911494768673177]

| p | ideals (e,f) | norms Q=p^f ≤1e6 |
|---|---|---|
| 2 | (35,1) | 2 |
| 3 | (8,1),(9,1),(9,2) | 3,3,9 (all 3) |
| 179 | (1,1),(2,1),(1,1),(1,1),(1,10),(1,20) | 179×4 (4 of 6) |
| 891571 | (2,1),(1,1)×4,(1,2)×2,(1,3),(1,4),(1,18) | 891571×5 (5 of 10) |
| 246392311046971547 | (2,1),(1,1),(1,16)×2 | none |
| 12692574480911494768673177 | (1,1)×3,(2,1),(1,12),(1,18) | none |

C19 S=[2,3,433,467,22259,393611657377,362510470041896853815854444840444253302767198698173]

| p | ideals (e,f) | norms Q=p^f ≤1e6 |
|---|---|---|
| 2 | (37,1) | 2 |
| 3 | (1,1),(1,18)×2 | 3 (1 of 3) |
| 433 | (2,1),(1,1),(1,2)×2,(1,3),(1,8),(1,19) | 433×2, 187489×2 (4 of 7) |
| 467 | (2,1),(1,3),(1,4),(1,11),(1,17) | 467 (1 of 5) |
| 22259 | (1,1),(2,1),(1,1),(1,2),(1,3),(1,28) | 22259×3 (3 of 6) |
| 393611657377 | (2,1),(1,1),(1,2)×2,(1,13),(1,17) | none |
| 362510470041896853815854444840444253302767198698173 | (1,1),(2,1),(1,2),(1,4),(1,28) | none |

## Weights (A=B_taper=32.5; w(Q)=Σ_m 4·logQ/(Q^m+1)·f(m·logQ))

Same formula as t14 scorer / swarm127/128; validated
w(2)=2.1156800757, w(3)=1.7716783775, w(81)=0.2147202508 reproduce
banked values to 10 dp. Each distinct ideal once, e does not
multiply. Truncated = norm≤B0=1e6 (identical at B0=5e6, checked —
next S norms are ≥187489²/891571²/huge); unrestricted adds >B0
ideals (log-form weights, no big-int overflow).

```
t18: w(3)=1.7716783775 w(9)=0.9957979422 w(179)=0.1142223486
     w(891571)=0.0000558346
  W_S(p=2)=2.1156800757  W_S(p=3)=4.5391546972
  W_S(p=179) trunc=0.4568893945   W_S(p=891571) trunc=0.0002791732
  W_S(huge) trunc=0 (unrestr 6.0e-16 + 1.3e-23)
  W_S(odd, trunc)=4.9963232648   [= script incl_S_odd gain]
  W_S(all S, trunc)=7.1120033406
  W_S(all S, unrestr)=7.1120033407  (diff 1.9e-10)
C19: w(433)=0.0549733764 w(467)=0.0515809544 w(22259)=0.0017070148
  W_S(p=2)=2.1156800757  W_S(p=3) trunc=1.7716783775
  W_S(p=433) trunc=0.1104268390  W_S(p=467) trunc=0.0515809544
  W_S(p=22259) trunc=0.0051210445
  W_S(huge) trunc=0 (unrestr 3.8e-10 + ~0)
  W_S(odd, trunc)=1.9388072155   [= script incl_S_odd gain]
  W_S(all S, trunc)=4.0544872912
  W_S(all S, unrestr)=4.0544891322  (diff 1.8e-06)
```

Param sensitivity of W_S(all,trunc): t18 7.046/7.094/7.112/7.117/
7.127 and C19 4.021/4.045/4.054/4.057/4.062 at (16,16)/(24,24)/
(32.5,32.5)/(48,32.5)/(60,55) — recompute at measured actual_opt
when folding (error ≤0.07, immaterial vs ±1.5 band here, unlike
t16 where it exceeded the margin).

## Reading vs swarm116 (estimate arithmetic, labelled)

```
t18 margin B0=1e6: excl-S -32.7±1.5 -> incl-odd -27.70 -> incl-all-S -25.59±1.5
    rho_needed est. incl-all-S = 72.8263/(72.8263-25.59) = 1.542
    crossing est. 1.7e10 * e^(-7.112/3.5)=0.131 -> ~2.2e9
C19 margin B0=1e6: excl-S -34.4±1.5 -> incl-odd -32.46 -> incl-all-S -30.35±1.5
    rho_needed est. incl-all-S = 74.5317/(74.5317-30.35) = 1.687
    crossing est. 3.0e10 * e^(-4.054/3.5)=0.314 -> ~9.4e9
```

Inclusion legitimacy as before: L=Cl_S quotient, S classes vanish
in Cl_S (`bddf_gs_definition.py`); omission was skip-safe and lossy.
Even the +1.5 band end leaves margins ≤−24, so no B0≤1e8 reading
changes: at 1e8 swarm116 excl-S −16.6/−18.3 becomes ≈−9.5/−14.2
incl-all-S. This closes the exact-W_S precondition (swarm127/128
rule) for every slice t15–C19: no delta pricing sheet now rests on
an unbounded omitted S term. Next artefact remains swarm116's:
one actual-envelope slope measurement per field at B0=1e6 (main
dispatch, hardened, fold W_S(p=2) at measured params; pre-registered
reprice thresholds −20/−22 incl-S-odd are now known to require
W_all ≥52.8/52.5, i.e. >12 above anchor — unchanged), or a Jason
R6/large-B0 decision. No Jason decision owed for this computation.

Reproduction (seconds): brace-wrapped gp, `nf=nfinit(x^n+4*sum(i=0,n-1,x^i))`
n=35/37, `idealprimedec(nf,p)` small S p, `factormod` odd cross-check,
run `< /dev/null` with timeout; gp at `~/miniforge3/envs/sage/bin/gp`.
Python weights via `drafts/bddf_plateau.f_plateau`, ceilings via
`bddf_plateau_actual_t17_t19.ceiling/load_field`.

RESULT swarm129_delta_ws_t18_c19 WS_exact=1 t18_dec2=[(35,1)] dec3=[(8,1),(9,1),(9,2)] dec179=[(1,1),(2,1),(1,1),(1,1),(1,10),(1,20)] dec891571=[(2,1),(1,1)x4,(1,2)x2,(1,3),(1,4),(1,18)] rest29_match=1 WS_t18_p2=2.1156800757 WS_t18_p3=4.5391546972 WS_t18_odd_trunc=4.9963232648 WS_t18_allS_trunc=7.1120033406 WS_t18_allS_unrestr=7.1120033407 ceil_t18=72.8263 margin_t18_excl_est=-32.7 incl_odd_est=-27.70 incl_allS_est=-25.59_pm1.5 rho_est=1.542 cross_est=2.2e9 C19_dec2=[(37,1)] dec3=[(1,1),(1,18)x2] dec433=[(2,1),(1,1),(1,2)x2,(1,3),(1,8),(1,19)] dec467=[(2,1),(1,3),(1,4),(1,11),(1,17)] dec22259=[(1,1),(2,1),(1,1),(1,2),(1,3),(1,28)] rest32_match=1 WS_C19_p2=2.1156800757 WS_C19_p3_trunc=1.7716783775 WS_C19_odd_trunc=1.9388072155 WS_C19_allS_trunc=4.0544872912 WS_C19_allS_unrestr=4.0544891322 ceil_C19=74.5317 margin_C19_excl_est=-34.4 incl_odd_est=-32.46 incl_allS_est=-30.35_pm1.5 rho_est=1.687 cross_est=9.4e9 A=B_taper=32.5 B0=1000000_same_at_5e6 swarm116_verdict_stands=1 no_rescue=1 envelope_measured=0 fold_WS_p2_at_measured_params=owed delta_paid=0 poitou_owed=1 grh=1 certified=0 closes=0 dispatched=0
EXIT:0

## Friction footer

- Trouble: swarm116 priced t18/C19 crossings with a t14-sized S
  scenario (3.0125) while exact W_S is 7.11/4.05 — third slice
  running where the scenario understated the omitted term, though
  here the deficit was large enough that the verdict survived.
  Rule (swarm127/128, now closed for t15–C19): exact W_S before
  any margin/crossing pricing, same lane; scenario gains are not
  bounds in either direction.
- Trouble: none computational — banked selmer logs already held
  exact (e,f) for every S prime incl. huge ones; only weights were
  missing. Rule: grep banked logs for `dec .* types=` before any
  nfinit rerun; re-verify small p only (seconds) as the check.
- Measure: exact-W_S precondition now discharged at t15/t16/t18/C19
  (t17 S=[2,3,huge,huge] still uncomputed — same one-lane job if
  t17 pricing is ever quoted incl-S); next delta artefact is a
  measured envelope RESULT folded whole, or Jason R6/large-B0.
