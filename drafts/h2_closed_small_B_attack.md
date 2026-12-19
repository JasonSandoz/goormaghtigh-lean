# Attack: narrowed `closed_small_B` (assembly v2, OBLIGATIONS row 3)

No Lean run by author (serialized-check rule). Companion skeleton:
`drafts/h2_closed_small_B.lean.txt` (209 lines, unchecked).

Target field verbatim (assembly v2 `RemainingInputs.closed_small_B`):

```lean
∀ x y t : ℕ, y ≤ 2000 → y % 36 = 20 → 31 ≤ t →
  (y ∉ [52-base list] ∨ t % 2520 = 1) →
  x ^ 2 + x + 1 = repunit y (2 * t) → False
```

## 0. Verdict

**Subcase (b) via spectral Sol′ is closer — and it kills (a) too.**
The adapter inequality already contradicts `t ≥ 31` at the smallest
possible base `y = 20` (margin 0.463, §3), so weakening `Sol.hy`
from `2000 < y` to `20 ≤ y` (4 small patch sites, all margins
computed below) plus proved `hg` discharges the *whole* field,
with `y ≤ 2000`, the 52-list, and `t % 2520 = 1` all unused.
Assembly v2 would then also drop its closed52 import/dispatch
(closed52 was only used to force the `t % 2520 = 1` disjunct).
RemainingInputs 7 → 6 fields.

Subcase (a) piecewise has **zero mathematical gap** — every base
already has a checked repo theorem (§2) — but it is a 56-arm
assembly + import repair + serialized check that leaves (b)
untouched, and becomes redundant if the spectral patch lands.
Keep it as fallback/cross-check (skeleton route P), do spectral
first. BHV-repaired route for (b) is far behind both (§4): the
hypothesis is repaired but still an unformalised labelled field,
and the repunit→stride bridge does not exist.

## 1. The class is only 56 bases

`y ≤ 2000, y % 36 = 20` ⟹ `y ∈ {20, 56, 92, …, 2000}` (56 values,
`y ≥ 20` automatic; also `4 ∣ y`, `y % 12 = 8`, `y % 3 = 2`).
Partition (verified by script against the frontier file's
theorem names and the assembly 52-list):

| class | count | bases |
|---|---|---|
| trackB `y ≤ 60` | 2 | 20, 56 |
| frontier `h2_y{Y}` | 37 | 92, 164, 236, 308, 344, 452, 488, 524, 560, 668, 704, 776, 848, 884, 920, 956, 1028, 1064, 1172, 1208, 1244, 1280, 1316, 1352, 1388, 1424, 1496, 1568, 1604, 1676, 1712, 1748, 1784, 1856, 1928, 1964, 2000 |
| prime-power | 1 | 128 = 2⁷ (512 % 36 = 8, **not** in class) |
| in 52-list | 16 | 200, 272, 380, 416, 596, 632, 740, 812, 992, 1100, 1136, 1460, 1532, 1640, 1820, 1892 |

2 + 37 + 1 + 16 = 56. Pronic ∩ class = {272, 380, 812, 992,
1640, 1892} (all in the 16; `t % 2520 = 1, t ≥ 31` ⟹ `t ≥ 2521`).

## 2. Subcase (a) `y ∉ 52`: exact repo theorems

All need only `t ≥ 2` (we have `t ≥ 31`); all stated for a local
∑-form `repunit`, defeq to assembly's (delta-unification at
`exact`; fallback `show … from heq` per namespace).

- **20, 56:** `GoormaghtighH2TrackBClosed.h2_trackB_closed`
  (`h2_trackB_closed.lean:1255`):
  `{x y t} (hy2 : 2 ≤ y) (hy60 : y ≤ 60) (ht : 2 ≤ t)
  (hsol : x^2+x+1 = repunit y (2*t)) : False`, repunit =
  `GoormaghtighH2Free.repunit` (via `open`). Evidence:
  `h2_trackB_closed_check2.log`, `h2_trackB_closed` standard-3.
- **37 frontier bases:** `GoormaghtighH2Frontier2000.h2_y{Y}`
  (`h2_frontier_62_to_2000_rq.lean`, 538 such theorems):
  `{x t} (ht : 2 ≤ t) (h : x^2+x+1 = repunit Y (2*t)) : False`,
  repunit = `GoormaghtighH2RealQuad.repunit` (`open` at :13;
  SmallUnit/Frontier define no repunit). Evidence:
  `h2_frontier_62_to_2000_rq_final.log` — no errors, but only 4
  sampled `#print axioms` (y66/y246/y500/y2000, standard-3);
  per-base axiom evidence for the 37 is **not** in the log.
  Skeleton check should `#print axioms` the assembled theorem,
  which covers all arms at once.
- **128:** `GoormaghtighH2TrackB.h2_prime_power_impossible`
  (`h2_trackB_engine.lean:145`):
  `{y x t p e} (hy : 2 ≤ y) (ht : 2 ≤ t) (hp : Nat.Prime p)
  (he : 1 ≤ e) (hype : y = p^e)
  (hsol : ((y:ℤ)-1)*(2*(x:ℤ)+1)^2 + (3*(y:ℤ)+1) = 4*(y:ℤ)^(2*t))
  : False` — quad form, supplied by
  `GoormaghtighH2Free.h2_quad_eq (hy : 2 ≤ y) (hsol) : <quad form>`
  (`h2_free_kills.lean`, same statement). Instantiate p=2, e=7.
- **mod-3:** `GoormaghtighH2Free.h2_not_mod_three_eq_one`
  (`h2_free_kills.lean:157`) is **vacuous** here: `y % 36 = 20`
  ⟹ `y % 3 = 2 ≠ 1`. Do not wire it in.
- **16 bases in 52:** excluded by hypothesis in (a); in the full
  field they survive only via `t % 2520 = 1` (closed52 v4,
  main-workspace log, module not on branch — STATUS caveat).

Gaps for (a), all mechanical: (i) branch copies of
`h2_trackB_closed.lean`/`h2_trackB_engine.lean` still
`import hensel_split` (no such file on branch; main workspace
fixed to `hensel_split_full`, + `Mathlib.Tactic.NormNum.Parity` /
`Mathlib.RingTheory.Coprime.Lemmas`); branch frontier lacks
`Mathlib.Tactic.NormNum.Prime` vs main. Use main-workspace copies
for the check, then import onto branch. (ii) 56-arm dispatch
unchecked (skeleton route P: `omega` 56-disjunction, `rcases`
56×`rfl`, `hnot52 (by decide)` arms). (iii) repunit defeq
across three namespaces, unconfirmed by a check.

## 3. Subcase (b) pronic `t % 2520 = 1`: spectral Sol′ feasibility

Adapter: `~/workspace/goormaghtigh-lean/h2_spectral_adapter.lean`
(2743 lines, identical copy on branch; `h2_spectral_hg_full.lean`
= adapter + `hg_proved` + tail corollaries, EXIT:0 standard-3).
`Sol` (:77): `hy : 2000 < y, h4 : 4 ∣ y, hmod : y % 12 ∈ {0,8},
ht : 6 ≤ t, heq : (y-1)*(x^2+x+1) = y^(2t) - 1`.
Proved: `spectral_ineq (hg) (s) : (slopeLB - 2/3)*t*log y ≤
(7/6 + radLossUB/(2t-1))*log y + constUB`, slopeLB=0.73639,
radLossUB=3.4032, constUB=2.35.

**Key numerics** (recomputed): LHS−RHS at (y,t) = (20,31): **+0.463**;
(56,31): +1.430; (92,31): +1.896; (272,2521): +976.5;
(1892,2521): +1315.1. Max t allowed by inequality: y=20→28,
56→26, 92→25, 272→23. So `t ≥ 31` is impossible for **every**
`y ≥ 20` in class — pronicity, `t % 2520`, `y ≤ 2000`, 52-list
all irrelevant. This strengthens the earlier pronic analysis
(main-workspace `drafts/h2_pronic_small_tbound.md`, Sol′ at
`72 ≤ y`, t ≤ 25) to `20 ≤ y` for the `t ≥ 31` target.

**Audit of `s.hy` uses** (grep, all 44 `s.hy/h4/hmod` sites):
every use is `omega`-positivity (`0 < y`, `D ≠ 0`, `N = 3D+4`,
p≠2,3 via h4/hmod) **except** four quantitative sites. Patch spec
(refactor in place; do not duplicate the 2743 lines):

1. `Sol.hy : 20 ≤ y`; `AdapterInputs.log_y : 29/10 ≤ Real.log s.y`
   (was 76/10). `log_y_of_sol`: `log y ≥ log 20 = 2 log 2 + log 5
   ≥ 2.9957` via `Real.log_two_gt_d9`/`log_five_gt_d9` (already
   imported, ExponentialBounds). `spectral_ineq_of_global`'s
   `hnine` (9 ≤ Aarch): Aarch = (2/3)t·log y + (2/3)log 4 + 1/1000
   ≥ (2/3)·6·2.9 + 0.924 ≈ 12.5 > 9, existing `linarith [H.log_y]`
   shape survives.
2. `arch_of_sol` (:665): `hyR : (20:ℝ) ≤ s.y`. `hNleA` (N ≤ A via
   y² ≤ y^t): 3y+1 ≤ 2y² at y ≥ 20, nlinarith hint change.
   `h1000` ((4y^t)^{2/3} ≥ 1000): current `hMge : 16000000 ≤ M`
   from y² fails at y=20 (M ≥ 1600 only); use y³ ≤ y^t (t ≥ 6),
   y³ ≥ 8000, `hMge : 32000 ≤ M`, M² ≥ 1.024·10⁹ ≥ 1000³. Same
   cube argument after that.
3. `primeSum_lower_of_sol` (:2579): `hyR : 20 ≤ s.y`,
   `1/y ≤ 1/20`, `3 + 1/y ≤ 3*(1 + 1/60)`, so
   `log N ≤ log y + log 3 + 1/60` (was 1/3000). Extra final cost
   (2/3)(1/60 − 1/3000) ≈ 0.0109 < worst-branch slack 0.0337
   (3∤y branch — ours, y%12=8; slack after patch ≈ 0.0228).
   Final `linarith` unchanged in shape.
4. New `cutoff_31` (copy `cutoff_23` pattern): `31 ≤ t`,
   `29/10 ≤ L` contradicts inequality. radLossUB/61 term:
   7/6 + radLossUB/61 ≤ 1223/1000; LHS coeff ≥ (697/10000)·31;
   margin ((697/10000)·31 − 1.223)·2.9 − 2.35 ≈ **0.369** > 0.

**Downstream restatements** (consequences of weakening `hy`):
`t_le_22_of_global`/`t_le_22`/`t_le_22_unconditional` are false
as stated for y=20 (inequality allows t≤28) — add hypothesis
`(hlog : 76/10 ≤ Real.log s.y)` (keep old `log_y_of_sol` proof as
`log_y_of_sol_gt2000 (s) (hy : 2000 < s.y)`); `t_le_21*` already
takes `82/10 ≤ log y`, unchanged. Assembly v2 call sites: Sol
anonymous constructor `hy2000` → `(by omega : 20 ≤ y)`;
`t_le_22_unconditional ⟨…⟩` → supply log bound from `2000 < y`
(old log_y proof / log_3641-style). Add in hg_full:
`t_lt_31_unconditional (s : Sol) : s.t < 31` (via cutoff_31 +
adapter log_y), i.e. exactly skeleton's `Spectral31Input.no_sol`
after unfolding Sol fields (hmod: Or.inr).

Cost: ~40 lines changed in one file + 2 assembly call sites +
one serialized check of hg_full (798-module oleans already built;
adapter check was ~8s) + assembly v2 recheck with field deleted.
No new mathematics, no GRH, hg already proved.

## 4. BHV-repaired route: not competitive

Main-workspace `h2_pronic_complete_bhv.lean` **already repaired**:
`BHVOddLehmerHyp.odd_ne_pm_one` includes `Q ≠ 0` (:213; false
counterexample (R,Q)=(−1,0) noted in docstring), check4 log
standard-3 conditional on the structure. But: (i) it remains a
labelled hypothesis — BHV 2001 is not formalised, so consuming it
adds a field to RemainingInputs instead of deleting one;
(ii) **no bridge exists** from `x^2+x+1 = repunit y (2t)` to the
QuadElt stride form `(Ψ·Φ^ℓ).y = ±1` with `hΨ0/hΨ1/hTr/hN`
(`h2_pronic_quadElt_complete_all_k` :251 has zero consumers
outside its file; ℓ is a unit exponent, relation to t unbuilt);
(iii) pronic files are not on this branch at all. The
non-Wieferich variant (`h2_pronic_universal.lean:476`,
`h2_pronic_quadElt_non_wieferich`, unconditional, standard-3)
removes (i) for our 6 bases — k = 16,19,28,31,40,43,
2k+1 = 33,39,57,63,81,87, each with a non-Wieferich prime
factor p ≤ 29, `hnw` by decide — but (ii) is the whole cost and
is Track-B-scale assembly. Spectral (§3) needs none of it.

## 5. Recommendation / exact gaps

1. **Do spectral Sol′ patch (§3) first.** Gaps: 4 patch sites
   (margins 0.369 / 0.0228 / arch exact / log 2.9957≥2.9),
   t_le_22 restatement, 2 assembly call sites, serialized
   hg_full + assembly rechecks. Then delete `closed_small_B`
   field and closed52 dispatch from assembly v2.
2. Piecewise (a) only as fallback if patch check surprises:
   gaps are import repair (hensel_split→hensel_split_full etc.),
   56-arm dispatch check, repunit defeq, frontier per-base
   axioms (covered by assembled `#print axioms`). It cannot
   close (b).
3. BHV/non-Wieferich: shelve; bridge + (for BHV) labelled field
   make it strictly worse than spectral here. Eisenstein/QR
   routes cannot kill t≥2521 (pronic t=1 genuine solution,
   periodicity — dead_end/pronic analysis §5).
