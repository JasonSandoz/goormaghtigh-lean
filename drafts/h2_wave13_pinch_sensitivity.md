# Wave-13 pinch sensitivity: p|N loss `2/3 → 1/2, 1/3` (C13/C19/C7)

No Lean, no commit. Recomputation: `drafts/h2_wave13_pinch_sensitivity.py`
→ `.out` (mpmath 50 dps + numpy sieve, ~50 s). Sources:
`drafts/h2_wave12_audit_q174.md` §1 (formulas), `drafts/h2_wave12_audit_finite.md`
(sieve/cert model), `h2_spectral_adapter.lean` §3/§9–§11/§14 (gain classes),
`h2_cyclic_signatures.md` §2 (`Local` constructors/caps).

## 0. Verdict

- **p|N pinch to `1/2` or `1/3` does NOT bound C13 (or C7) at any q.**
  C13 denominator goes `-0.396 → -0.230` (`c_N=1/2`) `→ -0.063`
  (`c_N=1/3`); q-optimization moves it by only `+0.00005`. Any C13 bound
  needs `c_N < 0.270`; `log y ≤ 10.8` needs `c_N ≤ 0.113`;
  `y ≤ 353` needs `c_N ≤ 0.001` — i.e. essentially total elimination of
  the N-loss (`c_N=0` gives `y ≤ 342` at q=7/4, `≤ 318` q-optimized).
- **C19 is transformed**: `c_N=1/2` ⇒ `log y ≤ 9.13`, `y ≤ 9240`
  (200 candidates in the open range — trivial finite elimination);
  `c_N=1/3` ⇒ `y ≤ 130 < 2000`, closes outright against the small-y
  closure, no finite step needed.
- **C7 is untouched by any single-class pinch**: even `c_N=0` leaves
  denom `-0.274`. Only `c_N=c_D=0` together bound it (`y ≤ 1064`).
- **Leverage ranking** (per unit coefficient): archimedean/slope
  (`×t`) ≫ `c_N ≈ c_D` (denom `+1` per unit; `c_N` slightly ahead via
  the `log 3` constant) ≫ rad (`1/(2t-1)`) > three_X/overhead
  (constant-only, cannot create a bound when denom ≤ 0). Among
  *feasible-sized* pinches, `c_D` has as much denom headroom as the
  proposed `c_N` moves: `c_D: 1/2→1/3` ≡ `c_N: 2/3→1/2` in denom, and
  the combo `c_N=c_D=1/3` is the first "moderate pinch" that bounds
  C13 (`y ≤ 1.4e8`, finite-elimination feasible, §5).

## 1. Model — which 2/3 is which

Branch B (`y%36=20`, `3∤y`, `3∣X`), `L=log y`:

```
denom(t) = (S(q) - 2/3)·t - (c_N + c_D) - rad(q)/(2t-1)   > 0  ⇒  L ≤ C/denom
C = overhead(q) + (2/3)log4 + 1/1000 - 2S(q)log2 + c_N·(log3 + 1/3000) + (1/2)log3
S(q)=2(α√q-1)/(q-1), rad(q)=2α√q/(q-1), α=(4/3)^(-1/8),
overhead(q)=½log3+max(0,log3+budget(q))   [audit_q174 §1]
```

The `2/3` multiplied by `t` is the **archimedean** coefficient
(`Aarch=(2/3)tL+…`); the p|N loss `c_N=2/3` (gain `min(0,-1+v_p(N)/3)`,
sum `≥ -(2/3)log N`) sits inside `c_N+c_D=7/6` as a coefficient of `L`
only. So improving `c_N` by `Δ` raises denom by exactly `Δ`
(independent of `t`) and lowers `C` by `Δ·(log3+1/3000)≈1.099Δ`
(via `log N ≤ L+log3+1/3000`). It does **not** get the `×t`
multiplier — that is the whole reason C13 stays out of reach.
Baseline check reproduces audit_q174: q=7/4, `S=0.736400`,
`rad=3.40307`, `overhead=1.12405`, `C=2.31032`;
denom `t=7/13/19 = -0.940/-0.396/+0.0663`, `t=19: y≤1.37e15`
(rounded adapter constants: `2.76e15`).

Structural note on what the pinch would require: at `v_p(N)=1` the
Inactive gain is `-D_jet+1/3` with current jet loss `D_jet=1`.
`c_N=1/2, 1/3, 0.270, 0.113` require `D_jet ≤ 5/6, 2/3, 0.604, 0.446`
respectively. This note only prices the improvement; it does not
claim any of these jet bounds.

## 2. Denominator vs c_N, q=7/4 and q-optimized

q-opt = q>1 minimizing `Lmax=C/denom` (maximizing denom if no q bounds).
q-optimization is worth ≤0.01 in denom everywhere here and never
changes a sign: slope is already near its max (`S≤0.73657` at q≈1.72)
and rad/overhead trade against it.

| t | c_N | denom (7/4) | Lmax / ymax (7/4) | q-opt | denom (q-opt) | Lmax / ymax (q-opt) |
|---:|---:|---:|---|---:|---:|---|
| 13 | 2/3 | -0.3963 | none | 1.755 | -0.3962 | none |
| 13 | 1/2 | -0.2296 | none | 1.755 | -0.2295 | none |
| 13 | 1/3 | -0.0629 | none | 1.755 | -0.0629 | none |
| 13 | 1/4 | +0.0204 | 90.78 / 2.7e39 | 1.758 | +0.0204 | 90.32 / 1.7e39 |
| 13 | 0 | +0.2704 | 5.83 / 342 | 1.793 | +0.2680 | 5.76 / 318 |
| 19 | 2/3 | +0.0663 | 34.85 / 1.37e15 | 1.738 | +0.0669 | 34.67 / 1.14e15 |
| 19 | 1/2 | +0.2330 | 9.13 / 9240 | 1.751 | +0.2329 | 9.13 / 9239 |
| 19 | 1/3 | +0.3996 | 4.86 / 130 | 1.766 | +0.3977 | 4.86 / 129 |
| 19 | 0 | +0.7330 | 2.15 / 8.6 | 1.804 | +0.7217 | 2.13 / 8.4 |
| 7 | 2/3 | -0.9403 | none | 1.855 | -0.9302 | none |
| 7 | 1/2 | -0.7736 | none | 1.855 | -0.7636 | none |
| 7 | 1/3 | -0.6070 | none | 1.855 | -0.5969 | none |
| 7 | 0 | -0.2736 | none | 1.855 | -0.2636 | none |

Note the cliff at C13: denom crosses 0 only at `c_N≈0.27`, and just
below the crossing the bound is useless (`c_N=1/4 ⇒ y≤2.7e39`,
finite elimination hopeless, §5). Useful C13 bounds need `c_N`
well under the crossing.

## 3. Thresholds: c_N* for target log y (c_D=1/2 fixed)

`c_N*(L*) = (A - Cbase/L*)/(1+(log3+1/3000)/L*)`,
`A=(S-2/3)t-1/2-rad/(2t-1)`, `Cbase=C(c_N=0)=1.5777` at q=7/4.
Bound `Lmax≤L*` iff `c_N ≤ c_N*`.

| target | t=13 c_N* (7/4 / best-q) | t=19 c_N* (7/4 / best-q) | t=7 c_N* |
|---|---|---|---|
| any bound (denom>0) | 0.270 / 0.270 | 0.733 / 0.734 | -0.274 (impossible) |
| Lmax≤10.8 (y≤49020) | **0.113 / 0.114** | 0.533 / 0.533 | -0.381 (impossible) |
| Lmax≤8.2 (y≤3641) | 0.069 / 0.070 | 0.477 / 0.477 | -0.411 (impossible) |
| Lmax≤log2000 (closes vs small-y) | 0.055 / 0.057 | 0.459 / 0.459 | -0.420 (impossible) |
| Lmax≤log353 (y≤353) | **0.001 / 0.004** | 0.391 / 0.391 | -0.457 (impossible) |

So for C19 even `c_N=1/2` beats the `log y≤10.8` target
(`9.13<10.8`) and `c_N=0.459` would close it against `y≤2000`.
For C13 the proposed `1/2, 1/3` miss every target; the gap from
`1/3` to "any bound" is another `0.063` of coefficient, and to a
*useful* bound (`10.8`) another `0.220`.

## 4. Other classes: sensitivity table

One change at a time from baseline (q=7/4 exact), plus combos.
`Δdenom` is t-independent except slope/rad rows.

| scenario | Δdenom | ΔC | t=7 | t=13 | t=19 |
|---|---:|---:|---|---|---|
| baseline | 0 | 0 | -0.940 none | -0.396 none | 34.85 / 1.37e15 |
| c_N 2/3→1/2 | +0.167 | -0.183 | -0.774 none | -0.230 none | 9.13 / 9240 |
| c_N 2/3→1/3 | +0.333 | -0.366 | -0.607 none | -0.063 none | 4.86 / 130 |
| c_N→0 | +0.667 | -0.733 | -0.274 none | 5.83 / 342 | 2.15 / 8.6 |
| c_D 1/2→1/3 | +0.167 | 0 | -0.774 none | -0.230 none | 9.92 / 2.0e4 |
| c_D 1/2→1/4 | +0.250 | 0 | -0.690 none | -0.146 none | 7.30 / 1487 |
| c_D→0 | +0.500 | 0 | -0.440 none | 22.27 / 4.7e9 | 4.08 / 59 |
| three_X (½log3)→0 | 0 | -0.549 | none | none | 26.57 / 3.5e11 |
| overhead→½log3 (0.549) | 0 | -0.575 | none | none | 26.18 / 2.4e11 |
| overhead→0 | 0 | -1.124 | none | none | 17.90 / 5.9e7 |
| three+overhead→0 | 0 | -1.673 | none | none | 9.61 / 1.5e4 |
| rad→0 (illegal c=d) | +rad/(2t-1) | 0 | -0.679 none | -0.260 none | 14.60 / 2.2e6 |
| slope +0.01 (=arch -0.01) | +0.01t | -0.014 | -0.870 none | -0.266 none | 8.96 / 7790 |
| c_N=c_D=1/3 | +0.500 | -0.366 | -0.440 none | **18.74 / 1.4e8** | 3.43 / 31 |
| c_N=1/2, c_D=0 | +0.667 | -0.183 | -0.274 none | 7.87 / 2609 | 2.90 / 18 |
| c_N=1/3, c_D=0 | +0.833 | -0.366 | -0.107 none | 4.45 / 85 | 2.16 / 8.7 |
| c_N=c_D=0 | +1.167 | -0.733 | **6.97 / 1064** | 2.05 / 7.8 | 1.28 / 3.6 |
| c_N=c_D=1/3, three→0, ovh→½log3 | +0.500 | -1.490 | none | 7.90 / 2708 | 1.45 / 4.3 |

Derivative leverage (`ΔLmax` per `-0.01` of coefficient; constants
per `-0.01` of C), at three reference points:

| lever | t=19 baseline (denom .066) | t=13 at c_N=0 (denom .270) | t=7 at c_N=c_D=0 (denom .226) |
|---|---:|---:|---:|
| c_N -0.01 | -4.71 | -0.25 | -0.34 |
| c_D -0.01 | -4.57 | -0.21 | -0.29 |
| three_X/overhead const -0.01 | -0.15 | -0.037 | -0.044 |
| slope +0.01 / arch -0.01 | -25.9 | -1.93 | -1.69 |
| rad -0.1 | -1.37 | -0.085 | -0.23 |

Reading per curve:

- **All curves**: slope/arch is the dominant lever per unit
  (`Δdenom=t·Δ`), but slope is already at its q-maximum and arch
  `2/3` is structural (`|a₁|^{2/3}+|b₁|^{2/3}`, n=3). Next are
  `c_N≈c_D` (identical denom effect; `c_N` wins ties by the extra
  `1.099Δ` off C — visible above: `c_N→1/2` gives ymax 9240 vs
  `c_D→1/3` giving 2.0e4 at t=19 for the same Δdenom).
- **p|D Light `c_D=1/2`**: gain `min(0,v_p(D)/2-1)`, worst at
  `v_p(D)=1`. Same pricing as c_N; total headroom `+0.500` denom
  vs c_N's `+0.667`. Alone, `c_D→0` is the only single-class move
  that bounds C13 at all (`y≤4.7e9`, borderline finite, §5) —
  because its headroom (0.500) exceeds the C13 deficit (0.396),
  while the proposed c_N moves (0.167/0.333) do not.
- **p|X**: no positive leverage exists in this framework. `other`
  gain is already `0`, the cap for both Inactive (`gain≤-vd≤0`)
  and Light (`gain≤min(0,depth-1)≤0`) constructors; there is no
  `+a·log X ~ a(t-½)L` term to harvest. The only X-class cost is
  three_X `-(1/2)log3` in C (p=3, `vd=1/2` Inactive cap; Light-long
  would give `min(0,v₃(X)-3/2)`, i.e. `0` only if `v₃(X)≥2`, not
  guaranteed). Removing it entirely: Δdenom=0, ΔC=-0.549 —
  worthless for C13/C7 (denom<0), and at C19 only `1.37e15→3.5e11`.
- **Overhead** `1.124`: constant-only. Via q it is already traded
  optimally (budget min `-0.754` at q≈2.54 gives overhead `0.894`
  but slope collapses; at relevant q overhead is 1.09–1.13).
  Deleting it wholesale (needs a stronger Global, not a pinch)
  still leaves C13/C7 unbounded and C19 at `y≤5.9e7` — worse than
  `c_N→1/2`. Constant pinches only matter once denom is already
  comfortably positive (last table row: they turn C13 combo bound
  `1.4e8→2708`).
- **Rad**: `rad/(2t-1)` is `0.262/0.136/0.092` at t=7/13/19;
  even illegally zeroing it (c=d) bounds nothing new.

**Most leverage per curve, among pinchable classes**: C19 — `c_N`
(proposed 1/2 already suffices for trivial finite elimination);
C13 — `c_D` headroom or the `c_N+c_D` combo (neither proposed c_N
value alone does anything); C7 — nothing single-class, needs
`Δdenom>0.94` total, i.e. essentially both classes eliminated.

## 5. Finite-elimination feasibility at the resulting/target ranges

Cert model from audit_finite: direct enumeration = #candidates
(`y%36=20`) arms; CRT covering balance ≈ `N^(1-eff)`,
eff (greedy-by-efficiency, recomputed) `t=7:0.276, 13:0.234, 19:0.214`.
Kernel-feasible ≲1e6 classes, heroic at 1e8.

| range | candidates in (2000, ymax] | direct arms | balance classes (t=13 / t=19) | verdict |
|---|---:|---:|---:|---|
| y≤353 | 0 (10 total) | 10 | ~1 | empty vs open range; trivial |
| log y≤10.8, y≤49020 | 1306 | 1306 | 243 / 282 | trivial |
| t=19, c_N=1/2: y≤9240 | 200 | 200 | — / 65 | trivial (≈ branchB finite, done: 45 cand) |
| t=13 combo c_N=c_D=1/3: y≤1.4e8 | 3.8e6 | 3.8e6 | ~1.1e5 | feasible (CRT cert) |
| t=13 c_D→0 alone: y≤4.7e9 | 1.3e8 | 1.3e8 | ~1.6e6 | borderline/heroic |
| t=13 c_N=1/4: y≤2.7e39 | 7.4e37 | — | ~1e29 | infeasible |
| t=19 baseline y≤1.37e15 | 3.8e13 | — | 4.8e10 | infeasible (audit_finite) |

Empirical confirmation on the target ranges (script §6, exact
integer-sqrt check of `f_t(y)=4R_{2t}(y)-3`, no solutions):
`y≤353`: 10 candidates, none a solution (all t). `y≤49020`:
1362 candidates, none; sieve over `(2000,49020]` (1306 candidates)
with QR-mod-p primes in order leaves 0 alive after 15 primes
(t=7), 20 primes (t=13, t=19), tracking `N·∏ρ_p`. So *if* a bound
`log y≤10.8` (or `y≤353`) were ever obtained for C13, the finite
step is a non-issue — a ~1.3e3-arm decide certificate or ~2.4e2-class
CRT certificate. (If `353` was meant as a lower cutoff instead:
`(353,49020]` has 1352 candidates, same conclusion.) The entire
difficulty is upstream: reaching `log y≤10.8` at t=13 requires
`c_N≤0.113` alone, or e.g. `c_N=c_D=1/3` plus constant pinches
(`Lmax=7.90`, §4 last row), or `c_N=1/2+c_D=0` (`Lmax=7.87`).

## 6. Bottom line for allocation

1. Do not pursue `c_N: 2/3→1/2` or `→1/3` *for C13* — priced
   exactly, both leave denom negative at every q; C13 needs
   `c_N<0.270` for anything and `≤0.113` for a useful bound.
2. The same pinch *does* close C19's finite step (`1/2` ⇒ 200
   candidates; `1/3` ⇒ outright), if the jet bound `D_jet≤5/6`
   is actually attainable — that attainability, not the pricing,
   is the open question.
3. For C13, pinch effort should target `c_D` or `c_N+c_D` jointly
   (combo `1/3+1/3` ⇒ `y≤1.4e8`, feasible cert; plus three_X/
   overhead constants ⇒ `y≤2708`), or slope/arch-class changes
   (`×t` leverage), not c_N alone. Constant-only pinches
   (three_X, overhead) cannot bound C13/C7 in principle.
4. C7 needs `Δdenom>0.94`: no single class suffices even at zero;
   only near-total elimination of both N and D losses bounds it.
