# EMW Theorem 3.5 / D12 constants — extraction and K1/K2 rerun

Swarm research note, 2026-12-19. No Lean run, no git status, only
this file edited, uncommitted. Nothing here is proved; EMW/Pham/
Hotta are unrefereed external evidence. Constants labelled
exact/float/inferred and primary/secondary per agents.md.

## 0. Verdict

- **K2 passes on cross-checked constants:** `Y_*/R_* =
  1 - sqrt(5/8) = 0.209430584958` (exact closed form, secondary
  source quoting EMW §15.6; see §2), so `6Y/R - 1 =
  0.256583509747 > 6/26 = 0.230769`. Margin at n=26 is
  `+0.671171`, at n=38 `+3.750173` (float). Pham remark's
  `n >= 24` threshold reproduced exactly.
- **K1 flips under correct normalization, but is not closed:**
  the EMW overhead constant in the same normalization as Pham's
  margin `(6Y/R - 1)n - 6` is `C0/R_* = 3.214910` (float,
  k<=24 form), not `C0 = 13.555250`. If D12 local losses at
  p=2,3 and archimedean terms are already inside the `-6` or
  bounded by Kummer-style defects, the implied bound at n=26 is
  `log y < 4.79` (y<121) to `log y < 9.31` (y<11057, with a
  worst-case defect allowance, inferred) — practical, and
  cheaper than the prior draft feared. But no source states a
  D12 Goormaghtigh master inequality with explicit
  `C0_D12, beta2_D12, beta3_D12`; those remain to be derived
  for the dihedral/Chebyshev cover. K1 is therefore
  **conditionally passed, derivation owed**, not discharged.
- Prior draft `drafts/d12_constants_transfer.md` §1/§6 K1
  compared unnormalized `C0` against normalized margin; that
  comparison should be corrected on integration.

## 1. Primary source locator

- EMW = OpenAI, *The Erdős–Mollin–Walsh conjecture and gaps in
  powerful progressions*, 14 Dec 2026, in openai/math under
  `preprints/The-Erdos-Mollin-Walsh-conjecture-and-gaps-in-powerful-progressions-December-14-2026/`
  (paper.pdf 1,611,873 bytes, blob sha
  `7abd35ac6c69e0e8583b3dfab8f68014dffbd9dc` via GitHub API
  2026-12-19; LaTeX source in its `build/` directory, 701,109
  bytes). Companion: *Absolute spectral height inequalities on
  the projective line*, same date (Theorem 3.3 there; EMW
  Theorem 3.5 is the fixed-interval/first-order form).
- Honesty flag: this note did **not** read the EMW primary text
  line-by-line. Constants below are extracted from Pham's
  Kummer-shifts manuscript (Hexagon 2612.03202v1, LaTeX source
  read 2026-12-19), which quotes EMW Definition 3.6,
  Lemma 15.10, §15.2, §15.6, eq. (15.5)/(15.6) with explicit
  formulas, and from Pham Goormaghtigh 2612.03209v1 as already
  audited in `drafts/d12_constants_transfer.md`. Label:
  **secondary, formula-explicit, primary locator pinned**.
  A main-agent pass over EMW §3/§15 should confirm
  Definition 3.6 and §15.6 verbatim before any leaf is stated.

## 2. Constants extracted

EMW quadratic frequency intervals over `F = Q(sqrt 3)`
(Pham 2612.03202v1 lines 210-229, citing EMW Def. 3.6):
`(b, Theta) in {(sqrt 3, -0.962), (b_*, -0.9752)}`,
`b_* = 1 + sqrt(5/8)`, with

```
a = 3/(8b),  B_int = log(8b^2/3),  R = 8b/3 - 1/b,
s_* = 2/sqrt(3),  l = (1/2) log 2,  Y = 2 - 2/b,
A_rate = Y - R/6,  J_m = 2 s_* sqrt(1 - m^-2) - 2/b
```
(Lemma 15.10 form), `D_F = (1/2) log 12` (root discriminant,
F=Q(sqrt3), disc 12). Master inequality overhead (Pham lines
263-275, from EMW Thm 3.5 + Lemmas 15.8-15.12):
`R * ( (1/6) log A + log(1+A^-1/6) + log(k/2) + B_int
+ log 12 + 4 Theta )`, k=[E:F].

At `b_*` (Pham lines 504-556, table verified to 50 digits by
their ancillary script; recomputed here float, mpmath 50 dps,
agreement all digits shown):

| constant | closed form | value | label |
|---|---|---|---|
| b_* | 1+sqrt(5/8) | 1.790569415042 | exact form, secondary |
| a_* | 3/(8b_*) | 0.209430584958 | exact form, secondary |
| B_* | log(8b_*^2/3) | 2.145896609469 | float |
| R_* | 8b_*/3 - 1/b_* | 4.216370213558 | float |
| Y_* | 2 - 2/b_* | 0.883036880225 | float |
| A_* | Y_* - R_*/6 | 0.180308511298 | float |
| A_*/R_* | 5/6 - sqrt(5/8) | 0.042763918291 | exact, secondary |
| Y_*/R_* | 1 - sqrt(5/8) | 0.209430584958 | exact, EMW §15.6 via Pham l.551 |
| J_inf | 4/sqrt3 - 2/b_* | 1.192437956983 | float |
| Theta_* | -0.9752 | -0.9752 | decimal bound, EMW Def 3.6 via Pham |
| C0 (k<=24) | R_*(log12 + B_* + log12 + 4Theta_*) | 13.555250379771 | float, Pham l.540 |
| C0,2 (k=2) | R_*(B_* + log12 + 4Theta_*) | 3.077963998133 | float, Pham l.542 |
| C0/R_* | log12+B_*+log12+4Theta_* | 3.214909909050 | float, this note |

Note `a_* = Y_*/R_*` numerically at b_* (optimality identity);
at `b=sqrt3`, `Y/R = 0.209157373591`, `6Y/R-1 = 0.254944241547`,
margin(26)=0.628550 — K2 also passes on the sqrt3 interval
(float, this note). Theta is a stated decimal archimedean
bound, not an exact constant; using -0.9752 vs a sharper value
moves C0/R by 4*delta, negligible for K1.

## 3. K2 rerun (margin sign at n=26)

Criterion (`d12_constants_transfer.md` §6): if `6Y/R - 1 <=
6/26`, D12 does not cover C13.

```
6Y_*/R_* - 1 = 6(1 - sqrt(5/8)) - 1 = 0.256583509747  (exact form)
6/26         = 0.230769230769
margin(24)   = 0.158004233938
margin(26)   = 0.671171253433
margin(38)   = 3.750173370402
threshold n  > 23.3842  => even n >= 24, matching Pham remark
```
**K2: PASS** (conditional on EMW §15.6 identity as quoted;
primary-text confirmation still owed, §1 flag). The prior
inferred Y/R is now formula-backed, no longer a guess.

## 4. K1 rerun (overhead / finite-check size at n=26)

Criterion: if implied y-bound is impractical (~ >4e5, ~1e4
Branch B candidates), D12 leaf is dead vs Map R `y<=29`.

Normalization is the whole question. Pham margin
`(6Y/R - 1)n - 6` is divided by R. EMW overhead in unnormalized
form is C0=13.555250 (k<=24); normalized it is
`C0/R_* = 3.214910`. Prior draft's sensitivity table used
unnormalized values (11.667/20) against normalized margin,
overstating log y bound by factor ~R.

Scenarios at n=26, margin 0.671171 (float, this note;
**inferred mapping**, no D12 master inequality in any source):

| scenario | normalized overhead | log y < | y < |
|---|---|---|---|
| C0/R only, local losses inside -6 | 3.214910 | 4.790 | 121 |
| + Kummer-style p=2,3 defects R(2log2+1.5log3)/R=3.034213 | 6.249123 | 9.311 | 11057 |
| unnormalized C0 (prior draft, wrong norm) | 13.555250 | 20.196 | 5.9e8 |

At n=38, margin 3.750173: log y < 0.857 (y<2.36) resp.
< 1.666 (y<5.29) — C19 closed outright in either scenario,
consistent with Map R y<=6.

Defect allowance used: Pham Kummer master local defects
Delta_2 <= 2, Delta_3 <= 3/2 (2612.03202v1 lines 281-287),
loss `R * Delta_p * log p`. For the Goormaghtigh D12
(dihedral/Chebyshev) cover the true defects differ — primes
dividing y-1, 3y+1, 2x+1 enter, Branch B has 4|y, 3∤y —
and whether the `-6` in Pham's margin already absorbs the
proportional-to-log y losses (analogue of Map R 17*lambda)
is not stated in the remark. **K1: conditionally PASS**
(bound practical in all correctly-normalized scenarios),
**derivation owed**: a D12 master inequality for
X1=4y^n, Y=3y+1 with explicit beta2_D12, beta3_D12,
archimedean term, and stability hypothesis check at
y>2000, n=26/38. Until that exists, D12 leaf is a
well-sized hypothesis, not a stated theorem.

## 5. beta2 / beta3: what exists

- Map R (Pham 2612.03209v1, via prior draft §4): 
  `beta2 = (2 + s(n) + 18 lambda/(n+2)) log 2`,
  `beta3_worst = 18 lambda log 3` (Branch B 3∤y case, Hotta
  §4.4). At n=26 profile (4.5,1.9,3.8): lambda=0.252809
  (exact from profile formula), s=1.297901 back-solved from
  stated margin (float, consistency only), beta2=2.398581,
  beta3=4.999303 (float, this note). Hotta 2612.02415v1
  §4.4-4.5 is the cited source; not re-read here.
- D12: **no beta2/beta3 stated anywhere found.** Kummer
  analogues are the Delta_2/Delta_3 defect caps above.
  Extracting D12 wild-ramification bounds at 2,3 for the
  Chebyshev cover is part of the derivation owed in §4,
  likely from EMW §15 local lemmas (15.8-15.12) + Hotta
  fiber-sum bookkeeping, not from Pham remark.

## 6. Recommendation

1. Main agent: confirm EMW Def. 3.6 / §15.6 / Thm 3.5 statement
   in primary text (locator §1); correct K1 normalization in
   STATUS/d12 draft on integration.
2. D12 leaf now looks *cheaper* than Map R leaf as a labelled
   hypothesis (fixed interval, explicit constants, practical
   bound), reversing prior ordering — but only after the §4
   derivation exists. Do not state the leaf before then.
3. Wall 1 remains the unconditional path; D12/Map R are
   conditional backups. No change to that ordering.

## Sources

- Pham, Hexagon 2612.03202v1 LaTeX source (Kummer shifts),
  lines 95-102, 171-202, 210-299, 500-563 read 2026-12-19:
  hexagonmath.org/api/v1/works/2612.03202v1/source?path=main.tex
- Pham, Hexagon 2612.03209v1 via drafts/d12_constants_transfer.md
  (remark, Map R constants, beta formulas, Hotta citations).
- openai/math GitHub API 2026-12-19: EMW preprint directory,
  paper.pdf size/blob sha (§1). Primary text not read here.
- Hotta, Hexagon 2612.02415v1: cited via Pham, not re-read.
- Recomputation: mpmath 50 dps, formulas above; float label.

## Friction footer

- Slowed by: EMW primary text is a 701KB LaTeX file / 1.6MB PDF
  in a huge repo; locating it took tree/API exploration, and
  this note relied on Pham's formula-explicit secondary quoting
  instead of reading §3/§15 directly. Rule that would help:
  briefs assign a byte/line budget and a named section range
  for primary extraction, or explicitly accept
  secondary-with-locator as the deliverable.
- Guessed: mapping of Kummer overhead/defects onto D12
  Goormaghtigh cover (§4 scenarios labelled inferred); whether
  Pham's -6 absorbs proportional losses is unstated in sources.
- Rule candidate: kill-criterion reruns must state normalization
  of every constant before comparing — the prior K1 error was
  purely a normalization mismatch, caught only by recomputing
  C0/R. Worth adding to agents.md constants rule.
