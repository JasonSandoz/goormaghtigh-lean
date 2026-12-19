# Wave-12 audit: C19 q=1.74 claim `y ∈ [2000, 1.4e17)`

Claim audited: C19 (`t=19`, `y % 36 = 20`) is reduced to
`y ∈ [2000, 1.4e17)` unconditionally via spectral `q=1.74` with
`(c,d)=(m,m-1)` specialization.

**Verdict: CORRECT as a containment, very conservative (not sharp,
not optimistic), and `q=1.74` is unnecessary for a bound that weak.**
Exact constants at `q=1.74` give `y ≤ 1.14e15`; the already-checked
`q=7/4` adapter inequality (rounded constants) already gives
`y ≤ 2.76e15` at `t=19` by pure rearrangement. `1.4e17` is larger by
factors `123×` (exact q=1.74), `102×` (exact q=7/4), `51×` (rounded
q=7/4). If `1.4e17` was presented as the sharp output of the
computation, that arithmetic is wrong/unexplained: it would need
constant `C=2.641` instead of the actual `C=2.319` (see §3).
"Unconditional" is right mathematically (no GRH/labelled input;
`hg` is proved and `Global` allows every `q>1`), but **no q=1.74
version is Lean-checked**: adapter/hg_v2 hardcode `7/4` throughout,
and even at `7/4` no `t=19` y-bound corollary is formalized
(cutoffs are `cutoff_31/23/22` only). No Lean run in this audit.

Recomputation: `drafts/h2_wave12_audit_q174.py` (mpmath, 50 dps),
output `drafts/h2_wave12_audit_q174.out`. Sources:
`h2_spectral_tail_audit.md` §2–3, `h2_spectral_adapter.lean`
§3 (gain/overhead/rounded constants), §12 (score lower bound),
§14 (`primeSum_lower`, `overhead_le`), `drafts/h2_spectral_hg_v2.lean.txt`
§4 cutoffs, upstream `Cyclic/Global.lean` (`budget`, `Global`),
`Cyclic/Local.lean` (`score`, `Local.active`), signatures in
`h2_cyclic_signatures.md` §1–3.

## 1. Formulas (general q)

`σ = weightLog hex true = log(4/3)/4`, `α = exp(-σ/2) = (4/3)^(-1/8)
= 0.964678629960309`, `K(q) = α√q`.

```
score(q,σ,c,d) = 2(K√(d(2c-d)) - c)/(q-1)
budget(q)      = 2 log q + 2(q/(q-1) log q - log(q-1)) - 4.83
overhead(q)    = ½log 3 + max(0, log 3 + budget(q))     (n=3, |R|=2)
```

Active class `p ∣ y`, `p ≠ 3`: `depth = m`, `c=m`, `d=m-1`, `vf=0`
(§4 below), so `gain = score(q,σ,m,m-1)
= (2/(q-1))(K√(m²-1) - m) ≥ S(q)·m - rad(q)/(2m-1)` with

```
S(q)   = 2(K-1)/(q-1)      (slope; audit S_+, adapter §12 (8/3)(K-1) at 7/4)
rad(q) = 2K/(q-1)          (adapter §12 (8/3)K at 7/4)
```

Summing as in adapter §13–14 (`Σ_{p∣y} v_p log p = L := log y`, loss
`≤ rad/(2t-1)` per unit `L`, p=2 extra `+2S log 2`; N-cost
`-(2/3)log N`, D-cost `-(1/2)log D`, p=3 off-class `-(1/2)log 3`
since `3 ∤ y` here; arch `(2/3)tL + (2/3)log 4 + 1/1000`;
`log N ≤ L + log 3 + 1/3000` for `y ≥ 2000`):

```
(S(q) - 2/3)·t·L ≤ (7/6 + rad(q)/(2t-1))·L + C(q)
C(q) = overhead(q) + (2/3)log 4 + 1/1000 - 2S(q)log 2
       + (7/6)log 3 + (2/3)/3000
```

(`(7/6)log 3 = (2/3)log 3` N-cost `+ (1/2)log 3` off-class;
audit §3's `2.3091` is `C(7/4)` without the `1/1000+(2/3)/3000`
epsilons.) For fixed `t`, with
`denom(t,q) := (S-2/3)t - 7/6 - rad/(2t-1) > 0`:
`L ≤ C(q)/denom(t,q)`, `y ≤ exp(C/denom)`.

## 2. Constants at q=1.74 vs q=7/4 (exact)

| quantity | q=1.74 | q=7/4 | Δ |
|---|---:|---:|---:|
| K = α√q | 1.27249850877620 | 1.27614987498674 | −0.003651 |
| slope S | 0.736482456151892 | 0.736399666631309 | +8.28e-5 |
| surplus S−2/3 | 0.0698157894852258 | 0.0697329999646423 | +8.28e-5 |
| radLoss rad | 3.43918515885460 | 3.40306633329798 | +0.036119 (worse) |
| budget | −0.515262569022521 | −0.523863935526954 | +0.008601 (worse) |
| overhead | 1.13265586397964 | 1.12405449747521 | +0.008601 |
| C | 2.31880718770083 | 2.31032059184194 | +0.008487 |
| denom(19,q) | 0.06688238331 | 0.06628556690 | +0.000597 (+0.90%) |
| Lmax (t=19) | 34.66992462 | 34.85405195 | −0.184 |
| ymax (t=19) | **1.1401368e15** | **1.3706369e15** | ×0.832 |

q=1.74 trades worse rad/budget/overhead for better slope; at
`t=19`, `19·ΔS = 0.001573` beats `Δrad/37 = 0.000976`, net gain
small. It is essentially optimal for this t: scan optimum
`q ≈ 1.7385`, `Lmax ≈ 34.666`, `ymax ≈ 1.136e15` (slope alone is
maximized at `q ≈ 1.7155`, `S ≈ 0.736570`; rad/budget push the
t=19 optimum up). At larger t q=1.74 stops helping (t=22:
Lmax 8.0152 vs 8.0131 at 7/4).

Fixed-t bounds (exact; `denom ≤ 0` ⇒ no finite y bound):

| t | denom(1.74) | ymax(1.74) | denom(7/4) | ymax(7/4) |
|---:|---:|---:|---:|---:|
| 18 | −0.008245 | none | −0.008703 | none |
| 19 | 0.066882 | 1.14e15 | 0.066286 | 1.37e15 |
| 20 | 0.141465 | 1.31e7 | 0.140735 | 1.35e7 |
| 21 | 0.215582 | 4.69e4 | 0.214725 | 4.71e4 |
| 22 | 0.289300 | 3027 | 0.288318 | 3020 |
| 23 | 0.362670 | 598 | 0.361569 | 596 |

t=19 is the first t with a finite bound and denom is small, hence
high sensitivity: `dLmax/dC = 1/denom ≈ 14.95`, so `+0.01` in C
inflates ymax by ~16%. Rounding still leaves huge margin vs claim
(§3). t-bound as function of L (real root, integer floor):
L=log 2000 ⇒ t≤22.21 (22) both q (matches hg_v2 `cutoff_23` at
L≥7.6); L=8.2 ⇒ 21.91 (21) (`cutoff_22`); L=20 ⇒ 19.66 (19);
L=30 ⇒ 19.14 (19); L=log(1.4e17)=39.4804 ⇒ 18.89 (18), i.e. t=19
already excluded well before the claimed endpoint. hg_v2
`cutoff_31` (t≥31 vs L≥2.9, Sol′ `20 ≤ y`) is the same inequality
at the other end; none of the three cutoffs states a t=19 y-bound.

## 3. Is 1.4e17 correct, optimistic, or wrong?

Correct containment, conservative by ~2 orders of magnitude.
`log(1.4e17) = 39.4804188175`; margin at q=1.74:
`denom·log(claim) − C = 0.32174 > 0`. For 1.4e17 to be sharp at
q=1.74 would need `C = 2.64054` (actual 2.31881) or
`denom = 0.058733` (actual 0.066882). Variants (t=19, script §variants):

| variant | Lmax | ymax |
|---|---:|---:|
| exact q=1.74 | 34.670 | 1.14e15 |
| exact q=7/4 | 34.854 | 1.37e15 |
| adapter rounded q=7/4 (slopeLB=0.73639, radLossUB=3.4032, constUB=2.35) | 35.553 | 2.76e15 |
| q=1.74 exact S/rad, constUB=2.35 retained | 35.136 | 1.82e15 |
| q=1.74, overhead frozen at 7/4 (budget not updated) | 34.541 | 1.00e15 |
| q=1.74 Lean-style rounded (slopeLB=0.73648, radLossUB=3.4392, overhead≤1.14, constUB=2.33) | 34.862 | 1.38e15 |
| q=1.74, both p=3 costs (wrong branch, §4) | 36.390 | 6.37e15 |
| q=1.74, arch `log 4` for `(2/3)log 4` (error) | 41.579 | 1.14e18 |
| q=1.74, rad dropped = c=d (invalid, §4) | 14.508 | 2.00e6 |
| q=1.74, p=2 `+2` dropped (m=t·v₂, §4) | 49.935 | 4.86e21 |

No standard variant lands near 1.4e17; it looks like a deliberately
crude safe bound (or unexplained slack of 0.322 in C). Either way
the interval statement is true, with room to spare. Lower endpoint:
spectral alone (hg_v2 Sol′, `20 ≤ y`, `4∣y`, `y%12∈{0,8}`, `t≥6`;
`y%36=20 ⇒ y%12=8`) gives the upper bound for all `y ≥ 20` in the
slice; `[2000, …)` is intersection with the not-yet-closed region
(`y=2000` itself has `2000%36=20` and is in the hg_v2 slice).

## 4. (c,d)=(m,m−1) vs adapter active class

Correct **iff** `m = mActive` as in adapter §3/§8:

- `mActive(s,p) = t·v_p(y) + (2 if p=2 else 0)`
  (`= v_p(4y^t)`; the `+2` absorbs the `v_p(2) ≤ 1` jet loss at p=2,
  §8 `active_y_of_sol`: `JBound (σz₁−1) m (m−1)`).
- `cActive = depth hex p true mActive`; for `p ≠ 3`,
  `depth = mActive`, `vf = 0`, so `(c,d) = (m, m−1)` exactly, both
  at their `Local.active` maxima (`hc : c ≤ depth`,
  `hd : d ≤ depth−1`). Adapter `gain` at `p∣y` is
  `2·vf + score q (weightLog true) cActive (cActive−1)`.
- Branch check: `y%36=20 ⇒ 4∣y, y%12=8, 3∤y, v₂(y)≥2`. So p=3 is
  never Active here; it is the off-class Inactive `gain=−1/2`
  (`three_X`, cost `(1/2)log 3`, already in C). The p=3 Active
  correction (`depth = m−3/2`, `vf=1/2`, `c=m−3/2 ≠ m`) that would
  falsify a blanket `(c,d)=(m,m−1)` on the `y%12=0` branch does
  not arise. Adding both p=3 costs would be branch double-counting
  (still only 6.37e15, §3).
- Two misreadings that break the claim: (i) `m = t·v_p(y)` without
  the p=2 `+2` — still a legal `Local.active` choice
  (`c ≤ depth−2`) but loses `+2S log 2 ≈ 1.021` in C, giving
  `ymax ≈ 4.86e21`, so 1.4e17 would be false/optimistic;
  (ii) `c=d=m` — illegal (`hd : d ≤ depth−1`), would drop the rad
  loss and give a spurious `ymax ≈ 2.0e6`. The stated `(m,m−1)`
  with adapter `m` avoids both. (`m=t` alone, ignoring `v_p`,
  would not sum to `L` at all.)
- Score check q=1.74: `score(19,18)=13.90259903 ≥ S·19−rad/37
  =13.90021572` (gap 0.00238); `score(40,39)=29.41630171 ≥
  29.41576426`. The `S·m − rad/(2m−1)` lower bound used above is
  valid and near-tight.

## 5. Unconditional? Formalization delta

Mathematically unconditional: `hg_proved : Global Shape.Local`
(kernel-checked, standard-3 axioms; STATUS.md, `h2_spectral_hg_full.lean`),
`Global` quantifies over all real `q` with only `1 < q`, inactive/
light gains and all jet/arch/envelope/finite-support inputs are
q-independent, active gain is `score q …` by definition. No GRH,
no labelled hypothesis enters. In fact the checked q=7/4
`spectral_ineq` + hg_v2 already implies `y ≤ 2.76e15` at t=19
(rounded constants, §3) — q=1.74 only improves the exact bound
1.37e15 → 1.14e15.

Not yet Lean-green at q=1.74 (or as a t=19 corollary at any q).
To formalize q=1.74, copy/parameterize hg_v2 changing every
hardcoded `7/4`: `gain` score, `overhead` budget, `AdapterInputs`
field types `Shape.Local … (7/4)`, `hg` instantiation `(7/4)`
(`1 < 174/100` by norm_num), §12 `scoreK` (`K^8 = (3/4)q^4`,
factor `2/(q−1)=100/37` replacing `8/3`, new rational sandwich),
`overhead_le` (budget at 87/50 needs log bounds incl. log 29 or a
cruder route to `overhead ≤ 1.14`), `primeSum_lower` constants
(proposed roundings in §3: slopeLB=0.73648, radLossUB=3.4392,
constUB=2.33; general-slice p=3 loss `≤23/100` still holds:
`3·slopeLB/2−1 + radLossUB(1/8−1/11) ≈ 0.222 < 0.23`), plus a new
cutoff/corollary `t=19 ⇒ log y ≤ 34.87 ⇒ y < 1.4e15` (exp bound).
Cheaper: keep q=7/4 and add only the t=19 rearrangement +
exp bound to get `y ≤ 2.76e15 < 1.4e17` from checked material.
Either needs a serialized Lean check (not run here, per task).

**Bottom line:** accept `y ∈ [2000, 1.4e17)` as a true, unconditional
(mathematical) reduction for C19 under adapter-`m` reading; record
the sharp spectral bound as `y ≤ 1.14e15` (q=1.74 exact),
`≤1.38e15` with Lean-style roundings, `≤2.76e15` from existing
checked q=7/4 constants; do not cite 1.4e17 as sharp or as
Lean-checked.
