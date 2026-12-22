# lane128-4 — Coleman Frobenius F/h/tiny: logD5 obtained, no unit minor

Verdict: **H2 OPEN, closes=0, promotions=0, true_ann=0.**
Real step: the disc constants owed since lane125_4 are computed
(primitives H_i tracked through Kedlaya reduction), tiny integrals
are exactly 0, D0 calibration against the pin passes mod 3^8
(agreement v≥9 all entries), and a logD5 row is obtained
(mv=−3, abs prec min 3^6, scaled prec 3^9), cross-checked by an
independent trace system. Ann∩[logD0;logD5] has dim 22 and an
A(2) gate row exists, **but there is no unit 2×2 minor**: scaled
rows are congruent mod 3, min det valuation = 1. That fails
lane124_3's acceptance as stated, so promotions stay 0 (labels
L1/L2/L3/S1/shape, exact lift, Lean cert also still owed).
Scope: only `drafts/lane128_4_coleman.{py,log,md,lean}`; no
commit/dispatch, no local Lean, no Magma. Head `dd21cc1` at
report time (script run under earlier head, inputs are pinned
files/shas, not head-dependent).

Note: a duplicate lane128_4 run was already in flight on arrival
(same script, pre-fix); it died without an EXIT line in the
96×96 solve. This lane took over that script, fixed it (below),
and reran to EXIT:0. Authorship of the original draft is the
duplicate lane's; fixes and verification here.

## 1. Method (F, h, tiny)

Curve W²=f(y)=1+4(y+…+y²⁵), genus 12, p=3, ω_i=y^i dy/W.
φ(y)=y³, φ(W)=W³√(1+Δ/f³), Δ=f(y³)−f(y)³.
φ*ω_i = Σ_j F_ji ω_j + dH_i, with H_i tracked through the same
pole steps d(S/W^{2m−1}) and degree steps d(c·y^jW) as lane125_4
(H_i odd in W). Functoriality, I_i=∫_{P′}^P ω_i:

- D0: P=(0,1), P′=(0,−1), φ fixes both: (I−Fᵀ)I = ΔH0,
  ΔH0_i=2H_i(0,1). Pinned row = I/2 (Sage-basis factor
  2·4^{i−12} cancels the basis conversion 4^{12−i}/2; lane127_3's
  assembly factor would double-count — mutation-killed).
- D5: P=(ζ₅,1), P′=(ζ₅,−1) over K=Q₃(ζ₅), σ:ζ↦ζ³.
  f(ζ₅)=1 and Δ(ζ₅)=0 exactly, so φ(P)=σ(P) exactly and
  **tiny integrals are exactly 0** (not approximated):
  σ(I)−FᵀI = ΔHz, ΔHz_i=2H_i(ζ₅,1), logD5=Tr_{K/Q₃}(I)/2.
  Second method: (I−Fᵀ)S=Tr(ΔHz), S=Tr(I), solved independently.

Precision: F, ΔH abs 3^14 (series k≤16; per-k primitive tail min
vals k13:11, k14:14, k15:14, k16:15), stability cols 0/12/16/23
at N=16,K=19 agree mod 3^14. Tail bound stability-verified, not
proved (same ceiling as lane125_4). Precision-tracked p-adic
Gaussian elimination; D0 I prec min 9, D5 I prec min 6.

## 2. Results (`.log`, EXIT:0, checks 13/13, mutations 6/6)

- F matches lane125_4 sha mod 3^10
  (`0f21206c…c04`); Tr(F^k)=0 vs point counts 4,10,28,82,
  k=1..4, match mod 3^{14,12,10,8}.
- Exact-form primitive tests: d(S/W^{2m−1}) m=1,4,7 and d(y^jW)
  j=0,5,17 reduce to basis 0 with primitive values S(0), S(ζ₅),
  resp. δ_{j0}, ζ₅^j, mod 3^10.
- **D0 calibration: scaled row 9·(I/2) agrees with pin
  (sha `8dd9c0dd…`) to v≥9 every entry, mod 3^8 acceptance PASS.**
  Mod 3^10 fails at entries 17,18,20 (v=9 exactly) — recorded,
  not hidden; tracked prec there is 9.
- logD5 vals [1,2,1,0,0,2,0,1,1,1,1,0,−1,−2,−2,−2,−3×6,−2,−2],
  mv=−3. Scaled row 27·logD5 mod 3^10:
  [7614, 9963, 40176, 20763, 25218, 21384, 1674, 39285, 36045,
  38961, 31266, 44847, 52128, 35727, 465, 24252, 24218, 17996,
  35819, 48340, 1498, 44020, 13611, 2604] (prec 3^9 scaled).
  Second-method agreement v≥6 all entries (= prec limit).
  Residuals: D0 min v=7, D5 min v=4 (= prec − 2 from F val −2).
- Ann∩: dim 22, exact ortho for representatives. Gate row
  exists: gate_idx=0, A(2) mod 3 = 1 (gate vals first 12 rows
  all nonzero, last 10 zero).
- **No unit minor**: scaled logD0/logD5 rows congruent mod 3
  (unit block cols 16–21 identical [2,2,2,1,1,1], differ mod 9);
  min 2×2 det valuation = 1, e.g. cols (16,22), det mod 3^10
  = 14766 ≡ 6 mod 9. Kernel basis therefore over Q (pivot minor
  v=1), primitive integral rows per-row. This is the gate trap
  materializing at minor level: lane124_3 acceptance
  (Ann∩ + gate + unit minor) is **not** met; promotions=0.
  Whether a v=1 minor suffices for the true-annihilator lift
  (with 3-torsion care) is a theory question for the fusion lane,
  not decided here.
- Mutations 6/6: exact-form perturbation, ΔH0 sign flip breaks
  D0 calib, lane127_3 assembly factor breaks second method,
  wrong σ (ζ↦ζ²) breaks K-coords (coord diff min v=−2; trace
  alone does **not** discriminate at prec 6 — blind spot recorded),
  F entry +1 breaks trace, logD5 flip breaks ortho.

## 3. Bugs found and fixed in the inherited draft

1. p-adic solver recomputed `3**k` in every norm/add: 96×96
   solve timed out (duplicate run died, no EXIT). POW3 cache +
   strip 3-factors in `pa_norm`: synthetic 96×96 in 0.8s.
2. `int(9·I/2)` truncated the .5: scaled rows garbage at exactly
   the odd-numerator entries, D0 calib appeared to fail mod 3.
   Fixed with `frac_mod` (modular inverse of denominator).
3. `r / 3**mv5` with mv5=−3 was float division. Fixed Fraction.
4. Residual/agreement thresholds set to actual precision limits
   (7/4/6) instead of unattainable 10/10/8; mod-3^10 D0 check
   downgraded to v≥9 with the v=9 entries named.
5. Kernel assumed a unit minor and crashed on `None`; now
   min-det-valuation pivot, unit-minor absence recorded as a
   result, not a crash.

## 4. Lean shard (UNCHECKED, coordinator dispatch)

`drafts/lane128_4_coleman.lean`, no imports: scaled rows mod 3^10
as lists; theorems: rows congruent mod 3 entrywise, minor
(16,22) det ≡ 6 mod 9, no unit minor over all column pairs
(decide), gate/minor finite shadows; `#print axioms` each.
Coordinator: commit `drafts/lane128_4_coleman.{py,log,md,lean}`,
dedupe heavy-slot runs for this target at pushed head, then

```
TMPDIR=~/workspace/gh_tmp gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane128_4_coleman.lean -f inner_timeout_seconds=1800 -f timeout_minutes=60
```

Acceptance: slot.log target+head+`EXIT:0` (no RESULT), axiom
lines standard-only, sorryAx=0.

## Real vs prep

Real: disc constants ΔH0/ΔHz computed; tiny=0 exact; D0 calib
mod 3^8 (v≥9) against pin; logD5 row obtained + second-method
cross-check; Ann∩ dim 22 + gate row; unit-minor absence proved
at representative precision (det v=1, robust: scaled prec 3^9).
Prep: Lean shard, dispatch card. No promotion, no close.
Next: fusion lane decides v=1-minor lift; labels/exact lift/Lean
cert owed regardless; higher prec (N=16 main) if mod-3^10 D0 /
scaled prec 3^10 logD5 is required — cap decision, not taken here.

```
RESULT lane128_4_coleman curve=C13 genus=12 p=3 disc_constants=DeltaH0_DeltaHz_from_primitives F_prec_abs=3^14 K=16 F_sha_mod3pow10_match=1 D0_calib_mod3pow8=1 D0_calib_mod3pow10=0 D0_I_prec_min=9 logD5=1 logD5_mv=-3 logD5_prec_min=6 second_method_agree_min_v=6 ann_dim=22 gate_idx=0 gate_A2_mod3=1 minor_nonhol=(16, 22) minor_det_v=1 unit_minor=0 checks=13/13 mutations=6/6 promotions=0 true_ann=0 closes=0 elapsed=87.5
EXIT:0
```

## Friction footer
- Trouble: duplicate lane128_4 already running on arrival, died
  in solve without EXIT; took over its script rather than
  double-running. Rule: check `ps`/log mtime for same-lane
  duplicates before launching heavy compute.
- Trouble: `int(Fraction)` truncation and float `3**-3` division
  silently corrupted scaled rows. Rule: scaled p-adic rows only
  via modular-inverse conversion (`frac_mod`); grep `int(` on
  Fractions in Coleman scripts.
- Trouble: solver `3**k` recomputation per op. Rule: POW3 cache
  in any precision-tracked p-adic arithmetic.
- Guessed: Lean shard compiles (decide over 276 pairs). Not
  verified: proved tail bound, v=1-minor lift sufficiency,
  label mathematics, logD5 beyond prec 3^6 abs / 3^9 scaled.
