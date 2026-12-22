# Solve121 (Lane4) — saturation extension: t18 ℓ=5 DISCHARGED (11/11), C19 known-5 ℓ=3 discharged; F_{p⁵} arm killed

Verdict: **LIVE / closure of the saturation ledger at every
full-span slice.** Exact test `drafts/solve121_sat.py`, log
`drafts/solve121_sat.log`, both runs EXIT:0. H2 OPEN, `closes=0`,
`delta_paid=0`, GRH/Selmer identification unchanged. No commit, no
local Lean; only `drafts/solve121_sat.{py,md,log}` written.
Method/calibration/controls exactly moonshot244 (imported
machinery; exact `u | v²−f_t` over Z per generator, point-count
cross-check, `|H|=ℓ^k` certification, controls, skip tokens never
counted). Ranks rechecked independently from logged coords.

## Result

| slice | s | Coleman ℓ | before | now |
|---|---:|---:|---|---|
| t18 | 11 | 5 | sat5 rank 5/11 (p≤127), sat3=1 | **sat5=1, rank 11/11** |
| C19 known-5 | 5 | 3 | not staffed (span 5/6) | **sat3=1, rank 5/5**; sat5 rank 3/5 |

t18: seed rows recomputed individually at p=17,47,53,61,79
(rank 5/11 reproduced, coords now banked), then scan p=131..283
(2 GP workers, chunks of 6): hits 157,181,197,199,263,281, each
r=1 and each rank-raising, 11/11 at p=281. Skipped: 179:bad only.
So basis-only Γ at t18 is 5-saturated (and 3-saturated per
moonshot244): **all five full-span slices C13/t12/t15/t17/t18 now
have Coleman-ℓ saturation discharged unconditionally**; Coleman
log primitivity / fusion at t18 drops the saturation conditional
(rank/finite-index still carries the GRH-labelled Selmer
identification; cond2 rows, true-annihilator assembly, logs,
delta_class, Lean assembly all remain).

C19: Γ_known=⟨D0,D5,D7,D14,crack20⟩ (D5: Φ₅,v=2y+1; D7: Φ₇,
v=2y+1; D14: Φ₁₄,v=1+2y²+2y⁴; crack20: u=y⁷−y⁶−1,
v=[−29,−24,−18,−14,−10,−8,−34] reconstructed via PARI
nfeltissquare+nfbasistoalg, exact division verified in-script).
ℓ=3 rows p=3,17,19,29,67,73,83 rank 5/5; ℓ=5 rows p=41,43,73
rank 3/5 (scan stopped by design once ℓ=3 full past p=67; ℓ=5 is
not the Coleman prime). Skipped 5,7,11:u_nonsep.
**Ceiling whole:** this is saturation of the known-5 subgroup
only — Z-independence + 3-primitivity of the landed five. It does
NOT discharge claim C for a full C19 Γ (span 5/6, closing test
c5+c6=1, isoUsed=1, s∈{6,7}); a closing generator enlarges Γ and
saturation must be redone (the test is then ~10min at these GP
rates, basis records now named). Coleman fusion at C19 remains
gated on closing generator + iso=0 per swarm116; nothing here
unblocks it.

## F_{p⁵} arm: killed in general (moonshot244 ceiling correction)

moonshot244 priced an F_{p⁵} Cantor arm at t18 seed primes
(v₅(#J(F_{p⁵}))>v₅(#J(F_p)); verified k=1,k5=2 at p=17,47,53 via
GP `polresultant(L,x^5-1)=∏(1−α_i⁵)`). It can never add a
functional for F_p-rational generators: #J(F_{p⁵})=N·M with
M=∏(1+α_i+…+α_i⁴), v₅(M)=k5−k, so the F_{p⁵} projection is
a_i^(q)=(N5/5^k5)D_i=(M/5^{k5−k})·a_i^(1) where a_i^(1) has order
|5^k and M/5^{k5−k} is a 5-unit — the F_{p⁵} coordinate row is a
unit scalar multiple of the F_p row, or zero. Same for r=5^e;
r prime to ℓ is trace-equal to r=1. Extension fields at the same
p are dead for saturation of rational Γ, at every slice/ℓ.
Also checked: t18 u_nonsep primes 5,7,11,23 have 5∤#J(F_p) or bad
reduction (GP scan p≤127), so no representative-shift rescue.
Scanning new primes is the only arm, and it sufficed.

## Parent fold candidates

- Saturation ledger: t18 claim C discharged at ℓ=5 (replace
  rank5/11 UNKNOWN); saturation now closed at all full-span
  slices; C19 known-5 sat3=1 with full-Γ claim C still NA
  (span5/6, isoUsed=1).
- moonshot244 ceiling: delete F_{p⁵} arm pricing (proof above);
  p-scan pricing was optimistic (see friction).

```
RESULT solve121_sat C19known5:s5,sat3=1,sat5=0(rank3/5),coleman_ell=3,coleman_sat_known5=1,fullGamma_claimC=NA_span5of6_isoUsed1 t18:s11,sat3=1_m244,sat5=1(rank11/11),coleman_ell=5,coleman_sat=1 delta_paid=0 closes=0
EXIT:0
```

## Friction footer

- Trouble: moonshot244 log kept ranks, not coords, so t18 seed
  rows had to be recomputed (5 GP calls, ~68s) before scanning.
  Rule: saturation logs bank coords (this log does); a rank-only
  summary forces seed recompute on every extension.
- Trouble: GP hyperellcharpoly at genus17/18, p≈130–280 cost
  46–81s/prime under swarm load (moonshot244 quoted 17.8s at
  p=131), C19 612s and t18 1238s wall despite 2 workers on t18.
  Hit rate t18 scan 6/29 primes. Rule: price saturation scans at
  ≥60s/prime under load, budget ≥25 primes per 5–6 ranks needed;
  chunked 2-worker GP with per-prime elapsed printed worked and
  stayed inside memory (~0.4–0.7GB available).
- Trouble: crack20 v was not banked anywhere (swarm108/moonshot233
  note v omitted); reconstructed in one GP nfeltissquare call.
  Rule: hit records bank (u,v) pairs, not u alone.
- Trouble: local Sage CLI broken (missing `gap` binary on
  startup) — irrelevant after F_{p⁵} kill, but any local-Sage
  plan must smoke-test first; GHA sage slots unaffected.
- Guessed: nothing in verdicts; C19 ℓ=5 completion not attempted
  (non-Coleman prime, scan-stop rule in script).
