# D12 constants transfer — can the formalized cyclic inequality bypass Wall 1 at n=26,38?

Swarm research note, 2026-12-19. No Lean run, no other file edited,
work left uncommitted per Jason decision (STATUS.md). Claim
discipline: nothing here is proved. Pham/Hotta/OpenAI manuscripts
are unrefereed external evidence (REFERENCES.md); constants below
are labelled exact-rational, float, or inferred.

## 0. Verdict

**No direct transfer.** The formalized inequality in this repo
(`hg : Global Shape.Local`, discharged in `h2_spectral_hg_full.lean`
per STATUS.md) cannot be re-pointed at the D12 cover or Map R by
changing constants, `q`, or the pair `(a1,b1)`. Three independent
obstructions, each sufficient:

1. **Shape obstruction (formal).** `Shape` in the OAI closure is an
   inductive with exactly two constructors, `square` (`n=2`) and
   `hex` (`n=3`); `weightLog`, `delta`, `vd`, `vf`, `depth` are
   hardcoded for those two. D12 needs the 12th-root/dihedral flag
   configuration (6 lines through ± pairs, `n=6` in this notation),
   which is not a `Shape`, and `Shape.Local` active/light classes
   only measure contact with `x = ±1` (`JBound (x - ε)`, `ε = ±1`).
   There is no constructor, weight, or local predicate to instantiate.
2. **Slope obstruction (numeric, exact).** Even staying with the
   hex pair, optimizing `q` cannot close C13: max slope
   `S_+(q) ≈ 0.73657` (float, §3) is below the `0.76688` needed at
   `t=13` given the adapter archimedean cost and losses. The
   adapter net margin per unit `n` is `≈0.0349`; the D12 remark
   margin coefficient is `≈0.2566` per unit `n` — about 7× larger.
   That factor comes from the cover (six simple points measuring
   `X1 = 4y^n`), not from tuning.
3. **Local-estimate obstruction (mathematical).** D12/Map R need
   fiber-sum local bounds at `p | y`, `p | (y-1)`, `p | (3y+1)`,
   `p | (2x+1)`, and exact `p = 2, 3` bounds (Hotta §4.4–4.5,
   Pham §"Applying Map R"). None exists in the repo in that form;
   the adapter local classes are for the single ratio `z1 = a1/b1`
   near `±1`, a different contact geometry (§5).

What *is* feasible is the already-recommended specialized leaf:
assume/prove a fiber-master inequality for Map R (or D12) at
`n ∈ {26, 38}` only, with explicit constants, as a labelled
hypothesis structure in the repo style, then finite-check the
resulting `y` bound. That bypasses Wall 1 *conditional on that
leaf*, exactly as Pham bypasses it conditional on OpenAI
Theorem 3.3 + Hotta. It does not make the leaf true, formalized,
or single-file submittable (§6).

## 1. The remark, decoded

Pham, Hexagon 2612.03209v1, remark after Theorem 1.2 proof
(LaTeX source lines 921–927, fetched 2026-12-19 from
hexagonmath.org/api/v1/works/2612.03209v1/source?path=main.tex):

> Under the fixed-interval spectral inequality [EMW Theorem 3.5]
> alone on the dihedral cover D12 (without variable orders), the
> leading margin `(6Y/R - 1)n - 6` becomes positive at even
> `n ≥ 24`, whereas Map R reaches `n ≥ 16` and misses `n = 14`
> by only `-0.0982`.

Context in the same source: Map R is degree 12, ramification
`(1^6 6, 2^6, 12)`, `F(U) = 4Y(U^6-1) - X1 U^12` with
`X1 = 4y^n`, `Y = 3y+1`, `X1 - Y = (y-1)(2x+1)^2` pairwise coprime
(lines 288–297, 835–845). Its master inequality (lines 897–904) is

```
((s(n)-1)n - 17λ) log y
  < 12(¼ log 3 + Φ) + β2(n) + β3(n) + 11λ log(3 + 1/y_min) + ε∞
```

with profile `(L,a,b)`, `λ = (1/a - 1/b)/R*`,
`R* = (1 - 1/L) + (1/a - 1/b)` (lines 253–270), `s(n)` the combined
hexagonal rate (line 281). Table (lines 944–968): `n=26`, profile
`(4.5,1.9,3.8)`, margin `+3.44767`, `C0 = 11.667`, `y ≤ 29`;
`n=38` is inside the `34–62 (2|y)` row, `y ≤ 6`. These are
conditional on OpenAI Theorem 3.3 (variable order) plus Hotta
local bounds (lines 130–136, 872–895); Theorem 3.3 is not
formalized (STATUS.md 2612.03209 audit).

`Y` and `R` in the remark are the EMW Theorem 3.5 fixed-interval
gain/mass constants, **not defined in Pham's source**. Inferred
values (float, from a secondary Pham repo summary stating
`A*/R* = 5/6 - sqrt(5/8) ≈ 0.042764` with `A* = Y* - R*/6` at the
optimal interval; github.com/robertkohahimn/rational-kummer-diophantine,
search result 2026-12-19 — secondary, not primary-verified here):

```
A*/R* = 0.0427639183
Y/R   = A*/R* + 1/6 = 0.2094305850
6Y/R - 1 = 0.2565835097
threshold: n > 6 / 0.2565835097 = 23.3842   (hence even n ≥ 24 ✓)
margin(26) = 0.6711712534
margin(38) = 3.7501733704
```

The threshold reproducing Pham's `n ≥ 24` exactly is a consistency
check on the inference, not a derivation of `Y/R` from EMW.
Required values (exact): margin > 0 needs `Y/R > 0.205128` at
`n=26` and `Y/R > 0.192982` at `n=38`. The inferred `0.20943`
clears `n=26` by only `0.0043` in `Y/R` (margin `0.67` in `n`
units) — thin. Any constant loss in a formalized D12 local bound
(e.g. a worse `p=2,3` floor) can erase the `n=26` margin even if
the leading coefficient transfers. `n=38` margin `3.75` is robust
by comparison, but C19 already has `log y < 36` in-repo; the
curve where a bypass matters is C13, exactly where D12 is thinnest.

Margin alone gives no `y` bound: `log y < C0_D12 / margin` needs
the D12 overhead constant `C0_D12`, which Pham's remark does not
state. Sensitivity (float, hypothetical `C0` values, **not**
claims): at `n=26`, `C0 = 11.667` (Map R's value, for scale only)
gives `log y < 17.38`, `y < 3.5e7` — finite-checkable in
principle, not trivially; `C0 = 20` gives `y < 8.7e12`, not
checkable by enumeration. At `n=38` any `C0 ≤ 20` gives `y ≤ 207`.
**Kill criterion K1:** if the actual D12 `C0` at `n=26` exceeds
about `12` (so `y` bound exceeds ~`6e7` with Branch B congruence
still ~`1e6` candidates needing certificates), the D12 leaf is
not obviously cheaper than Map R, whose `y ≤ 29` is already
stated. Get `C0_D12` from EMW/Hotta before any formalization.

## 2. What the repo formalization actually is

Adapter (`h2_spectral_adapter.lean`): slice `4|y`, `y>2000`,
`y%12 ∈ {0,8}`, `t ≥ 6`, `(y-1)(x²+x+1) = y^{2t}-1` (lines 77–85
in current numbering approx.; `Sol` structure). One pair
`a1 = Xδ + 2y^t`, `b1 = Xδ - 2y^t`, `δ² = y-1`, `X = 2x+1`,
`a1·b1 = -(3y+1)`, `z1 = a1/b1`, `z1 - 1 = 4y^t/b1`. Instantiation
of `Global`: `Shape.hex`, `ι = Unit`, `R = {z1, z1⁻¹}`, `q = 7/4`,
`cap = 0` (`spectral_ineq_of_global`). Gain classes: `p|y` Active
short side, `m = t·v_p(y)` (+2 at `p=2`), `c = depth`, `d = c-1`,
`gain = 2·vf + score(7/4, weightLog true, c, c-1)`; `p|(3y+1)`
Inactive; `p|(y-1)` Light; `p=3` cost `-1/2`; else 0.
Constants: `slopeLB = 73639/100000` (rounded-down
`S_+(7/4) = 0.73639967…`), `radLossUB = 34032/10000`,
`constUB = 235/100`, archimedean `A = (2/3)t log y + (2/3)log 4
+ 1/1000`, overhead `½log 3 + max 0 (log 3 + budget(7/4))
= 1.12405…` (float). Master inequality:

```
(slopeLB - 2/3)·t·L ≤ (7/6 + radLossUB/(2t-1))·L + constUB,  L = log y
```

`Global` itself (OAI `Cyclic/Global.lean` at `d8a83e95f278`,
7-module closure): for a `Shape`, root `w`, inverse-stable finite
`R`, finitely many pairs `(a_i, b_i)` with `a_i/b_i ∈ R`, `q > 1`,
gain `g`, cap: if archimedean bound `A` holds per pair and per
prime there exist local gains `d_i` with
`card ι · g(p) ≤ Σ_i (d_i + padMin)`, then
`primeSum g ≤ A + delta + max 0 (log(n·card R/2) + budget q)`.
Note `ι` is arbitrary — the fiber-sum *shape* is present. What is
not present is any `Shape`/`Local` for 12th-root flags: `Shape`
is `square|hex`, `Local` active/light measure `JBound (x ∓ 1)`,
`score(q,σ,c,d) = 2(exp(-σ/2)√q·√(d(2c-d)) - c)/(q-1)` is the
fixed-interval first-order gain on `[1,q]`. This is the cyclic
degree-6 specialization, consistent with STATUS.md: OpenAI Lean
covers the cyclic case, not Theorem 3.3 / EMW Theorem 3.5 in
D12 generality. (EMW Theorem 3.5 itself is also unformalized per
secondary summaries; family 385 docs exclude powerful-progression
main results. Not primary-verified here.)

## 3. Constants: adapter vs D12 vs Map R (computed)

Exact-rational adapter coefficients
`coeff(t) = (slopeLB - 2/3)t - (7/6 + radLossUB/(2t-1))`
(Python `fractions`, this note):

| t | n=2t | coeff(t) exact | float | consequence |
|---|---|---|---|---|
| 7 | 14 | -3667513/3900000 | -0.940388 | no bound |
| 13 | 26 | -594587/1500000 | -0.396391 | **no C13 bound** |
| 18 | 36 | -373/42000 | -0.008881 | no bound |
| 19 | 38 | 733691/11100000 | +0.066098 | `L ≤ 35.553` (checked corollary) |
| 22 | 44 | 1858261/6450000 | +0.288102 | tail |
| 23 | 46 | 108403/300000 | +0.361343 | tail |

Slope optimization (float): `S_+(q) = 2(exp(-σ/2)√q - 1)/(q-1)`,
`σ = log(4/3)/4`, maximized at `q ≈ 1.7153`, `S_+ ≈ 0.736570`,
vs `0.736400` at `q=7/4`. Needed at `t=13`:
`slope > 2/3 + (7/6 + radLossUB/25)/13 = 0.766882`. Shortfall
`0.0303` — no `q` closes C13 with this pair, archimedean cost,
and loss structure. At `t=19` needed slope is `0.732911`, which
is why C19 barely closes to a height bound. This also re-confirms
STATUS.md: `q=1.737` gains ~nothing.

Margin-per-`n` comparison (float): adapter net
`(slopeLB - 2/3)/2 = 0.034862` per unit `n` before losses;
D12 leading `0.256584` per unit `n` before `-6`; Map R
`s(n)-1 ≈ 0.2979` implied at `n=26` profile `(4.5,1.9,3.8)`
(`λ = 0.252809` exact from profile formula; `s` back-solved from
Pham margin `3.44767 = (s-1)·26 - 17λ`, float, consistency only).
The D12/Map R advantage is structural: six simple points each
gain `≈ s·n·v_p(y)` at `p|y` against height cost `≈ n log y`,
whereas the adapter's single pair gains `≈0.736·t·v_p(y)`
against archimedean `(2/3)t log y`. No constant tuning bridges
a 7× structural gap.

Could `ι` with 6/12 pairs inside existing `Global` simulate the
fiber sum? Only if pairs `(a_i,b_i)` exist with ratios in an
inverse-stable `R`, each ratio `p`-adically near `±1` with depth
`≈ n·v_p(y)` at `p|y` (active), controlled inactive/light
behaviour at `p|(y-1)`, `p|(3y+1)`, `p|(2x+1)`, and archimedean
bound `A` not growing with `ι` (the `9 + primeSum cap ≤ A`
side condition and per-pair arch bound are the pinch points:
`A` must stay `O(log y)`, not `O(n log y)` per root summed).
The Map R roots `U` satisfy `4Y(U^6-1) = X1 U^12`; ratios built
from `U` near `μ6` targets are near 6th roots of unity, not
`±1`, and `Shape.Local` has no such target. Constructing such
pairs with hex-local estimates is exactly the missing D12 local
theory, not a re-instantiation. **Do not claim this works**
without deriving those pairs and estimates; nobody has, in-repo
or in Pham (Pham uses Theorem 3.3, not the cyclic `Global`).

## 4. Exact missing local estimates for a D12/Map R leaf

For a specialized leaf at `n ∈ {26,38}`, `X1 = 4y^n`, `Y = 3y+1`,
`X1 - Y = (y-1)(2x+1)^2`, Branch B `y ≡ 20 (mod 36)` (so
`4|y`, `y%12=8`, `3 ∤ y` — note: this kills several Pham cases;
`6 ∤ y` here, `y_min` and `β3` worst-case branch apply), the
following must be supplied, each as a labelled field or proof:

1. **Fiber-master inequality** itself: sum over 12 roots of
   local gains `≤ log max(X1,Y) + ε∞ + 12(¼log 3 + Φ)` (Map R
   form), or the D12 fixed-interval analogue with explicit
   `Y, R, C0_D12`. This is Theorem 3.3 / EMW 3.5 content.
   Not in Mathlib, not in OAI closure, not derivable from
   `Global Shape.Local` (§2–3).
2. **Good primes `p ≥ 5`, `p | y`:** six simple points gain
   `≥ s(n)·n·v_p(y)` (Map R) with profile scaling defect
   `-6λ(1 - k/q0)_+`, `k = n·v_p(y) ≥ 26` so defect vanishes;
   unmeasured index-6 point defect `λ(6-k)_+ = 0`. D12 analogue:
   gain rate `6Y/R` per unit `n·v_p(y)` with its defect terms.
3. **`p | (2x+1)`, `p ∤ (y-1)`:** index-2 points over `T=2`,
   zero defect since `2 | v_p(X1-Y)`. D12: corresponding
   ramification defect `D_{E1}(k)` at even `k`.
4. **`p | (y-1)`:** cost `≤ 6λ·v_p(y-1)` (Map R `D_{E1}(1)=6`);
   D12 defect constant to be supplied. Summed: `6λ log(y-1)`.
5. **`p | Y = 3y+1`:** cost `≤ 11λ·v_p(Y)` (Map R
   `D_{E∞}(1)=11`); summed `11λ log(3y+1)`. Items 4+5 give the
   `17λ log y` loss in the master margin.
6. **`p = 2`:** `m2 = n·v2(y) + 2 ≥ 28` at `n=26` (Branch B
   `4|y`); simple-point contact `m2 - 3`, loss
   `(s(n) + 18λ/(n+2)) log 2` relative, wild defect zero since
   `v2(1/U) = (m2-2)/6 > 2 = 1 + v2(6)`; total
   `β2 = (2 + s(n) + 18λ/(n+2)) log 2` (Pham lines 872–879,
   citing Hotta §4.5). D12 `p=2` analogue not stated by Pham.
7. **`p = 3`:** Branch B `3 ∤ y`, so Pham's good case
   (`3|y`) does **not** apply; worst-case `β3 = 18λ log 3`
   (Hotta §4.4 zero-weight bound, Pham lines 884–895) is the
   applicable one, including the `-1/2` floor per unmeasured
   root. Any D12 leaf must carry this, not the smaller `β3`.
8. **Archimedean:** `ε∞` bound (Pham lines 837–845):
   `6 log(1 + ((6+2/y_min)/y_min^{n-1})^{1/6}) + …`, negligible
   at `n ≥ 26`, `y > 2000`, but must be stated, not dropped.
9. **Non-rationality/stability:** no root rational over Q,
   inverse-stability of the root set, `y_cov ∉ {0,1}` —
   elementary given `y > 2000`, `n ≥ 26`, but part of the leaf.
10. **Finite check:** resulting `y` bound + Branch B congruence
    + exact isqrt/QR sieve, kernel-checked (`decide +kernel`
    style) if it is to discharge anything in Lean. Map R:
    `y ≤ 29` (n=26), trivial. D12: depends on `C0_D12` (K1).

Items 2–5 at `p ≥ 5` are plausibly elementary given item 1
(defect bookkeeping); items 1, 6, 7 are the real content
(spectral inequality + wild ramification at 2, 3).

## 5. Specialized leaf vs Wall 1: effort comparison

| route | closes | conditional on | formalization effort | risk |
|---|---|---|---|---|
| Wall 1 slack bound `dim ker ψ ≤ 7` (C13) | C13 via Exact-3, still needs Wall 2 | imported fake dim 3 + matrices (absent) | data import + F2 certs; class-group 2-rank bound theory | data may not exist/be GRH-conditional; slack may vanish on import (branchB_wall1.md §7) |
| Map R leaf `n∈{26,38}` | C13+C19 outright (`y≤29/6`) | fiber-master (Thm 3.3) + Hotta `p=2,3` | leaf as labelled hypothesis: small; proving leaf: multi-hundred-module, infeasible single-file (STATUS.md) | leaf is exactly the unformalized theorem; as hypothesis it moves the wall, doesn't remove it |
| D12 leaf `n∈{26,38}` | C13 if `C0_D12` small (K1), C19 easily | EMW Thm 3.5 + D12 local bounds (unstated by Pham) | strictly more than Map R: constants + local bounds must first be extracted from EMW/Hotta | `n=26` margin thin (0.67); `C0` unknown; no stated `β2/β3` |
| Adapt cyclic `Global` | — | — | impossible as stated (§0) | slope + shape obstructions are proofs of impossibility for this route, not effort |

Honest ordering: Map R leaf dominates D12 leaf (stated constants,
stated `β2/β3`, `y≤29`), and both dominate Wall 1 *as conditional
statements* while being worthless as unconditional progress unless
the leaf is proved. The D12 remark's only advantage is that
EMW Theorem 3.5 is fixed-interval/first-order, closer in spirit
to the formalized cyclic inequality than variable-order
Theorem 3.3 — but "closer in spirit" still requires a new
`Shape`, new `Local`, new score/weight/delta, and a new spectral
proof (the 798-module closure proves the hex/square case only).
That is a research formalization project, not an adapter edit.
Estimate (labelled estimate): new-shape spectral formalization
is at least the size of the existing cyclic closure again;
Wall 1 data import is weeks-scale computation if the external
data exists; Map R leaf-as-hypothesis is days-scale writing and
buys a clean conditional theorem + finite check.

## 6. Kill criteria and next steps

- **K1 (above):** extract `C0_D12`, `β2`, `β3` for D12 at
  `n=26`, Branch B `3∤y`, from EMW Theorem 3.5 / Hotta.
  If `C0_D12 / 0.671 > log(2000) + log(200)` (i.e. bound not
  below ~`4e5`, ~`1e4` Branch B candidates), D12 leaf is dead
  as a practical route; use Map R leaf instead.
- **K2:** verify `Y/R` from EMW primary text. If `6Y/R - 1 ≤
  6/26 = 0.230769`, D12 margin at `n=26` is non-positive and
  the remark does not cover C13 at all. (Inferred value
  `0.256584` clears it; primary verification owed.)
- **K3:** any proposed `ι`-pair construction inside existing
  `Global` must first pass the slope test: total active gain
  rate at `p|y` minus archimedean rate must exceed
  `(7/6 + radLossUB/25)/13 ≈ 0.1002` per unit `t` at `t=13`
  (equivalently beat §3 shortfall). If the construction's gain
  is bounded by hex `score` per pair with arch cost per pair,
  it fails by §3 and should not be formalized.
- **K4:** if Wall 1 import (branchB_wall1.md §6) lands with
  fake dim 3 and slack intact, Wall 1 + Wall 2 is the
  unconditional path and spectral leaves revert to backup.
  Conversely if import shows GRH-conditional or slack ≤ 0,
  Map R leaf-as-hypothesis becomes the main conditional route.
- Next step (cheap, no Lean): one research agent extracts
  EMW Theorem 3.5 statement + D12 constants (`Y, R, C0, β2, β3`)
  from the OpenAI manuscript in openai/math, primary source,
  and re-runs §1/K1/K2 with primary numbers. Until then the
  D12 route is **unverified**, and STATUS.md wording
  ("margin positive n≥24 per Pham remark, unverified") stands.

## Sources

- Pham, Hexagon 2612.03209v1, LaTeX source fetched 2026-12-19:
  hexagonmath.org/api/v1/works/2612.03209v1/source?path=main.tex
  (remark lines 921–927; fiber-master 301–332; Map R 835–968;
  bibliography Hotta 2612.02415v1, EMW/SH preprints 14 Dec 2026).
- Repo: STATUS.md (2612.03209 audit, C19 corollary, uncommitted
  decision), drafts/branchB_wall1.md (Wall 1 slack, height bound),
  h2_spectral_adapter.lean (constants, gain classes, instantiation),
  REFERENCES.md (external list, unrefereed status).
- OAI closure files read locally: Cyclic/Global.lean, Cover.lean,
  Local.lean at `d8a83e95f278` (Shape/Local/score definitions).
- Secondary (labelled, for `Y/R` inference only):
  github.com/robertkohahimn/rational-kummer-diophantine summary
  (`A*/R* = 5/6 - sqrt(5/8)`), via web search 2026-12-19.
  EMW Theorem 3.5 primary text not read in this note — K2 owed.

## Friction footer

- Slowed by: Pham remark uses undefined `Y/R`; EMW primary text
  not in repo and not fetched (openai/math tree listing was slow
  and grep-truncated). Rule that would help: swarm briefs citing
  an external remark should include the primary-source locator
  (repo path + theorem number) for every undefined symbol, or
  explicitly assign primary extraction as step 1.
- Guessed: `Y/R` inferred from a secondary repo summary;
  consistency check (threshold 23.38 → even n≥24) supports but
  does not prove it. Flagged as inferred + K2 throughout.
- Rule candidate: constants-transfer notes must state, per
  constant, exact/float/inferred and primary/secondary source —
  done here; worth promoting to agents.md if main agent agrees.
