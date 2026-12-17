# Round 8 — Computational audit (Ravi Patel)

**Computation is hypothesis generation, never proof.** Labels: **[EXACT]** =
exact integer/rational arithmetic on the stated finite range, or a
coefficient/polynomial identity checked by expansion; **[SEARCH]** = finite
search, absence in range only. Derivations in §1–§2 are mathematics audited
step by step (not Lean-checked); the script verifies their arithmetic
instances. No Lean checks were run.

Artifacts: `round8-computational.py` (591 lines), `round8-computational.log`
(exit 0, "ALL ASSERTIONS PASSED", ~1.2 s). Notation as in Round 7:
`R_n(y)=1+y+…+y^{n-1}`, H2 is `x²+x+1=R_{2t}(y)`, `(2x+1)²=D:=4R_{2t}(y)-3`,
branch A `y≡0 (mod 6)`, branch B `y≡2 (mod 18)`, `t≡1 (mod 6)`.
`J(a|n)` is the Jacobi symbol. The script's Jacobi implementation
(reciprocity/Euclidean) was cross-checked against the factorization
definition for odd `n<500` [EXACT].

## Headline verdicts

1. **Round 7 §3.1 cyclotomic–Jacobi derivation is correct**, with three
   clarifications (§1 below): the `y²` factor is skipped in the prose,
   `k≥2` is essential (`k=1` fails), and in fact `C_k≡1 (mod 4)` for
   `k≥3`, so symbol orientation is immaterial. All four named hypotheses
   (257, 65537, 205/341, 3277/5461) are **correct, nonduplicative**
   (none of these moduli occurs in `lab/tree/R1.H2.R1.lean`; grep-verified),
   and **cheap** via the existing `jacobi_transfer'` lemma — 257 cheapest
   and broadest, the rest diminishing returns (§3).
2. **Round 7 §4.3 no-modulus-kills witness is correct** in both branches,
   including the Hensel step; the key subtlety (pinning `v₃(D)=2` via
   `D≡9 (mod 27)`, not `0`) is handled correctly. Scope: fixed `t`,
   congruence conditions on `y` only (§2).
3. **Jay's H2 filters are correct as stated in Jay's orientation**
   `R_m(x)=R_3(y)`, but every one is **already implied by the R1.H2.R1 leaf
   hypotheses** after translating variables (Jay's `x` = leaf `y`). The
   orientation trap is real: e.g. `9∣m ⇒ x≠1 (mod 3)` is about the
   even-length base, not the leaf's length-3 base `x` (§5).
4. **Gap-two descent identities/invariants verify exactly** on orbits and
   brute-force solution sets; the Lucas LTE step remains [SEARCH]-supported
   only, exactly as flagged (§6).
5. **Fencepost k=3 naive candidate fails**: lower fence holds on the tested
   range, upper fence `y₁=x³+x²/d` fails in **741/741** cases. Laurent
   coefficient `b=(d+1)/(2d²)>0` explains why; corrected upper fence holds
   on range but bracket width `~x/(2d)` gives no omega-style exclusion.
   No equality near misses below relative gap `3.0×10⁻⁹` [SEARCH] (§7).

---

## 1. Audit of §3.1 derivation (cyclotomic–Jacobi)

Claim: `k∣2(t-1)`, `y` even ⇒ `J(4y+1∣C_k)≠-1`,
`C_k=4^{φ(k)}Φ_k(-1/4)`. Step-by-step:

- **Divisibility.** `Φ_k(y)∣R_k(y)` for `k>1` since
  `R_k(y)=(y^k-1)/(y-1)=∏_{d∣k,d>1}Φ_d(y)`, and `R_k(y)∣R_{2t-2}(y)` since
  `k∣2t-2`. Hence `Φ_k(y)∣R_{2t}(y)-R_2(y)` — true, but via
  `R_{2t}(y)-R_2(y)=y²R_{2t-2}(y)`; Round 7's prose skips the `y²` factor.
  So `R_{2t}(y)≡1+y (mod Φ_k(y))` and `(2x+1)²≡4y+1 (mod Φ_k(y))`.
  [EXACT instances: `Φ_k(y)∣R_k(y)` and the congruence, 5,805 `(k,y,t)`
  cases, `k∈{3,4,5,6,7,8,10,12,14,16}`.]
- **`Φ_k(y)` odd positive.** `y` even ⇒ `Φ_k(y)≡Φ_k(0)=±1 (mod 2)`, odd.
  Positive for `y>1`: product over primitive roots `∏(y-ζ)`, conjugate
  pairs contribute `|y-ζ|²>0`. So `J(4y+1∣Φ_k(y))≠-1` because `4y+1` is a
  square mod `Φ_k(y)` (each prime factor contributes Legendre `0` or `1`;
  non-coprime case gives `0`, still `≠-1` — 907 symbol-0 instances in the
  transform check below).
- **Reciprocity.** `4y+1≡1 (mod 4)`, so `J(4y+1∣Φ_k(y))=J(Φ_k(y)∣4y+1)`
  with sign `+1`. No coprimality needed (both sides `0` if a common prime
  factor exists; Mathlib's `quadratic_reciprocity_one_mod_four` as used in
  R1 needs none either).
- **Square multiplier + congruence.** `4^{φ(k)}=(2^{φ(k)})²` is a square
  coprime to `4y+1`, so multiplying the numerator by it does not change the
  symbol. Mod `4y+1`, `4y≡-1`, hence
  `4^{φ(k)}Φ_k(y)≡Σa_i4^{φ(k)-i}(-1)^i=C_k (mod 4y+1)`, an integer since
  `Φ_k∈ℤ[x]`. [EXACT: congruence checked `k∈{3,…,24}` list, even `y<400`.]
- **`C_k` odd positive — needs `k≥2`.** `Φ_k(-1/4)>0` for `k≥2` (conjugate
  pairs; the only real primitive root is `ζ=-1` at `k=2`, contributing
  factor `3/4>0`). `k=1` genuinely fails: `Φ_1∤R_1` and `C_1=-5<0`.
  Stronger than Round 7 stated: for `k≥3`, `φ(k)` is even, so every term
  of `C_k` except `i=φ(k)` is divisible by 4 and `C_k≡1 (mod 4)`.
  Therefore the final reciprocity step `J(C_k∣4y+1)=J(4y+1∣C_k)` also has
  sign `+1`, and **orientation is immaterial**:
  `J(4y+1∣C_k)=J(C_k∣4y+1)` [EXACT on range]. `k=2` gives `C_2=3`, the
  already-known `y≠1 (mod 3)` condition — duplicative, correctly excluded
  from the table.
- **Transform equality** `J(4y+1∣Φ_k(y))=J(4y+1∣C_k)`: 9,640 instances
  (`k∈{3,4,5,6,7,8,10,12,14,16}`, branch-A/B and general even `y`),
  0 mismatches [EXACT instances; the derivation above is the proof].

### Named hypotheses: values, densities, branch assumptions

All `C_k` recomputed from cyclotomic coefficients obtained by exact
recursion `x^k-1=∏_{d∣k}Φ_d` (independent of Round 7's script):

| subclass | k | Φ_k(y) | C_k | factorization | allowed density `J(4y+1∣C_k)≠-1` |
|---|---|---|---|---|---:|
| t≡1 (4) | 8 | y⁴+1 | 257 | prime | 129/257 = 0.5019 |
| t≡1 (8) | 16 | y⁸+1 | 65537 | prime | 32769/65537 = 0.50001 |
| t≡1 (5) | 5 | y⁴+y³+y²+y+1 | 205 | 5·41 | 125/205 = 0.6098 |
| t≡1 (5) | 10 | y⁴-y³+y²-y+1 | 341 | 11·31 | 191/341 = 0.5601 |
| t≡1 (7) | 7 | y⁶+…+1 | 3277 | 29·113 | 1709/3277 = 0.5215 |
| t≡1 (7) | 14 | y⁶-y⁵+…+1 | 5461 | 43·127 | 2815/5461 = 0.5155 |

Subclass implications are pure arithmetic: `t≡1 (mod 4)⇒8∣2(t-1)`, etc.
[EXACT on `t<5000`]. Note `t≡1 (mod 8)` is a subset of `t≡1 (mod 4)`, so
65537 is incremental on top of 257. In branch B the subclasses are
`t≡1 (mod 12)` (257; e.g. t=13), `t≡1 (mod 24)` (65537; first
divisor-condition-valid t=49), `t≡1 (mod 30)` (205/341; t=31),
`t≡1 (mod 42)` (3277/5461; t=43).

**Density formula audited.** As `y` ranges mod `C`, `a=4y+1` ranges over all
residues (4 invertible mod odd `C`). `#{a:J(a∣C)=-1}=φ(C)/2` iff the Jacobi
character mod `C` is nontrivial iff `C` is not a perfect square — all six
`C` are squarefree non-squares. Allowed density `=1-φ(C)/(2C)`, recomputed
three ways: sign-vector CRT convolution over prime factors, direct residue
count (C≤5461), direct square-set count (65537: 32769 allowed) [EXACT].
All six `C` are coprime to 6, so branch-A and branch-B densities equal the
all-`y` density (CRT against `y≡0 (6)` / `y≡2 (18)`). Pairwise coprimality
(205⊥341, 3277⊥5461, 17⊥257⊥65537, and all coprime to main's 17/13/7/241)
makes combined densities exact products [EXACT; direct combined counts mod
4369 and mod 69905 agree]:

- t≡1 (4): 17+257 combined `1161/4369=0.2657`; **incremental** factor of
  257 over main's 17 is `0.5019` (Round 7's "kills 73.4%" is vs no
  condition at all and excludes main's mod-3 conditions — correct as
  labelled, but the incremental number is the decision-relevant one).
- t≡1 (8): `0.1329` combined; 65537 incremental factor `0.5000`.
- t≡1 (5): `4775/13981=0.3415` combined (no main condition at these k;
  main may still apply via t mod 2/3 independently).
- t≡1 (7): `0.2688` combined.

The two conditions in each pair (5,10) and (7,14) are independent
characters (coprime moduli); neither implies the other.

## 2. Audit of §4.3 (no modulus kills either branch)

**Correct.** Branch A: `y≡0 (mod lcm(6,M))` gives `R_{2t}(y)≡1`,
`D≡1 (mod M)`, a square, every `t,M` [EXACT: M<500 + large M].
Branch B: write `M=3^eM'`, `3∤M'`. The construction `y≡0 (mod M')`,
`y≡2 (mod 18)`, `y≡r (mod 27)` with `r` chosen so `D≡9 (mod 27)` is
CRT-compatible because `gcd(M',54)∈{1,2}` and the mod-54 residue forced by
`(2 mod 18, r mod 27)` is even. `D` mod 27 table recomputed [EXACT]:

| t mod 18 | y≡2 | y≡11 | y≡20 (mod 27) |
|---|---:|---:|---:|
| 7 | 0 | **9** | 18 |
| 13 | 18 | 0 | **9** |
| 1 | **9** | 18 | 0 |

Choosing the **9** entry pins `v₃(D)=2` exactly, so `D=9u`, `u≡1 (mod 3)`,
and `u` is a square mod `3^{e-2}` by Hensel (`f(z)=z²-u`, `f'(1)=2` a
3-adic unit); `e≤2` is direct (`D≡0 mod 9`). Choosing the `0` entry would
not lift — Round 7 avoids that trap correctly. Script constructs the CRT
witness and brute-force-verifies `D` is a square mod `M` in 2,884 `(t,M)`
cases including `3^e`, `e≤8`, and mixed moduli [EXACT instances].

Scope caveats (Round 7 states these; confirmed): fixed `t`; conditions that
are purely congruences on `y`. It does not rule out `t`-dependent moduli
growing with `t`, nor non-congruence input. It does imply every Jacobi
hypothesis in §1 leaves a positive-density survivor set — thinning only.

## 3. Duplication and Lean cost vs R1.H2.R1 Jacobi package

R1.H2.R1 already contains exactly `k=4` (17), `k=3` (13), `k=6` (21, refined
to mod 7 in branch B), `k=12` (241), plus the `r=4` case (57→19), via
`jacobi_transfer` / `jacobi_transfer'` (`L≡1 (4)`, `L` square mod odd `m`,
`k²m≡c (mod L)` ⇒ `J(L∣c)≠-1`). **None of 257, 65537, 205, 341, 3277, 5461
appears in the file** (grep), and CRT-independence from main's moduli shows
none is implied by main's conditions. All six are nonduplicative.

Cost: each new case is the `jacobi_241` pattern verbatim with
`L=4y+1`, `m=Φ_k(y)`, multiplier `2^{φ(k)}`, `c=C_k`. The only new ingredient
per case is "`4y+1` is a square mod `Φ_k(y)`", via explicit factorizations
[EXACT polynomial identities, script §4]:
`R_8=(y⁴+1)(y²+1)(y+1)`, `R_16=(y⁸+1)(y⁴+1)(y²+1)(y+1)`, `R_5=Φ_5`,
`R_10=(y+1)Φ_5Φ_10`, `R_7=Φ_7`, `R_14=(y+1)Φ_7Φ_14`, plus existing
`repunit_mul` divisibility. Estimated 40–60 lines per modulus following the
existing pattern (cf. `jacobi_241`+`repunit_mod_phi12` ≈ 58 lines);
general-`k` cyclotomic API would be far more and is not worth it.

**Ranking (correct / cheap / nonduplicative — all six pass all three;
value differs):**
1. **257 (t≡1 mod 4)** — cheapest (degree-4 `m=y⁴+1`, multiplier 16 exactly
   as in `jacobi_241`), broadest subclass, incremental factor 0.502.
   The only one clearly worth adding as a leaf hypothesis
   `(t % 4 = 1 → jacobiSym (4*y+1) 257 ≠ -1)` in both H1 and H2 leaves.
2. **205/341 (t≡1 mod 5)** — degree 4, combined factor 0.342, but narrower
   subclass; worth it only if a t≡1 (5) sub-attack is planned.
3. **3277/5461 (t≡1 mod 7)** — degree 6, combined 0.269, narrow subclass.
4. **65537 (t≡1 mod 8)** — degree 8, subset of the 257 subclass,
   incremental 0.500; hypothesis must stay in Jacobi form (32,769 allowed
   residues, not listable). Lowest priority.

Honest value note: per §2, none of these closes anything; each is a
density-thinning leaf hypothesis whose worth depends entirely on a
downstream consumer (decide bounds / sieve). Adding all six bloats the leaf
statement for no closure gain.

## 4. What was not audited / remains open

Round 7 §3.4 (no other linear cyclotomic conditions), §4.1–4.2 (QR sieve,
3-adic), §5–§6 searches were outside this task's audit scope except where
noted. Branch-B refinement when `3∣C_k` (k=18,36,…) remains unexplored, as
Round 7 flagged.

## 5. Jay H2 filters: verification and duplication

Orientation: Jay's file states filters for `R_m(x)=R_3(y)` — `x` is the
even-length base, i.e. **leaf `y`**; Jay's `y` is leaf `x`. All statements
verified in Jay's orientation:

- Preliminary divisor theorem: odd prime `p`, prime `q≠p` dividing
  `R_p(y)` ⇒ `ord_q(y)=p` ⇒ `q≡1 (mod p)`; `p∣R_p(y)` ⇒ `y≡1 (mod p)` and
  `R_p(y)≡p (mod p²)` (binomial: `R_p(1+kp)≡p+kp·p(p-1)/2≡p (mod p²)`), so
  `v_p(R_p(y))≤1`; every divisor `D∣R_p(y)` has `D≡1 (mod p)` or
  `D≡p (mod p²)`. [EXACT instances: p=3,5,7,11, y<300, including full
  divisor enumeration where feasible.]
- `2∣m`: `x+1∣R_m(x)=R_3(y)` odd ⇒ `2∣x`; `x≡1 (3)` ⇒ divisor `x+1≡2 (3)`,
  impossible; `x≡8 (9)` ⇒ `9∣R_3(y)`, impossible. ✓
- `4∣m`: `x²+1∣R_4(x)∣R_3(y)`; `3∤x` ⇒ `x²+1≡2 (3)`, impossible; with
  `2∣m`, `6∣x`. ✓ (`R_4=(x+1)(x²+1)` [EXACT].)
- `6∣m`: `x≡2 (3)` ⇒ `3∣(x+1)` and `3∣(x⁴+x²+1)` ⇒ `9∣R_6(x)∣R_3(y)`,
  contradiction; `x≡1 (3)` already excluded; hence `6∣x`. ✓
  (`R_6=(x+1)(x⁴+x²+1)` [EXACT].)
- `9∣m`: `x≡1 (3)` ⇒ `3∣R_3(x)`, `3∣R_3(x³)` ⇒ `9∣R_9(x)∣R_3(y)`,
  contradiction. ✓ (`R_9=R_3(x)R_3(x³)` [EXACT].)
- None closes `x≡0 (mod 6)`: every such `x` passes all filters [EXACT,
  x<3000]. Broad-range obstruction check: x<3000, 14 values of m, 41,972
  pairs — every violating case exhibits even `R_m(x)`, a divisor `≡2 (3)`,
  or `9∣R_m(x)`, each impossible for `R_3(y)` [EXACT instances].

**Duplication verdict: all implied in leaf context.** Translating
(Jay `x`→leaf `y`, `m=2t`): `y` even and `y≠1 (mod 3)` are already proved in
R1; `y≠8 (mod 9)` follows from branch residues (`y≡0 (6)` ⇒ y mod 9 ∈
{0,3,6}; `y≡2 (18)` ⇒ 2); `4∣m⇒6∣y` is branch A's `y≡0 (mod 6)` (branch B
has t odd); `6∣m⇒6∣y` likewise (branch B `t≡1 (6)` excludes `6∣m`);
`9∣m⇒y≠1 (mod 3)` already known. As standalone lemmas they are correct and
cheap, but formalizing them for H2 adds no leaf content. **Trap flagged:**
read in leaf orientation, `9∣m⇒x≠1 (mod 3)` looks like a new fact about
leaf `x` when `9∣t`; Jay's proof gives it about leaf `y` only. (Leaf
`x≠1 (mod 3)` in branch A is already a hypothesis via prime divisors of
`x²+x+1`.)

## 6. Gap-two descent: identities and termination invariants

Against Round 7 Outside §1.3–1.5 (Pell form `tU²-(t+1)V²=-1`, ascent `A`,
descent `D`):

- Identity `t(U²-1)-(t+1)(V²-1)=2t(t+1)(R_{2a}(x)-R_{2c}(y))`
  (`y=2t+1`, `x=y+2`, `U=x^a`, `V=y^c`): 2,000 random exact instances;
  algebra is `(U²-1)/(x-1)=R_{2a}(x)` etc. [EXACT]
- Ascent/descent preserve the Pell invariant; descent from `A^14(1,1)`
  strictly decreases `V`, stays positive, terminates at `(1,1)` in exactly
  14 steps: t=1..100 [EXACT instances]. Brute force: every solution with
  t≤30, V<3000 lies on the `A`-orbit of `(1,1)` and descends legally
  whenever `V>1` [EXACT on range]. This supports, but does not replace,
  Outside's positivity proof (the `Δ` argument) — numerics cannot prove
  descent legality for all t.
- Even–even swap `(U',V')≡(V,-U) (mod y)`, `y=2t+1`: exact along orbits,
  t<60. Odd–odd (`t=(y-1)(y+2)/2`): `V_k≡(-1)^k(2k+1) (mod y)`,
  `U_k≡2k+1 (mod x)`, binomial formula
  `V_k=Σ_i C(2k+1,2i)(t+1)^{k-i}t^i`, growth `V_{j+1}>(4t+1)V_j` (j≥1),
  `V_1=2y²+2y-3`: odd y<200, k<10 [EXACT instances].
- Base valuation `v_p(V_{(p-1)/2})=1` for `p∣y`, `p≥5`: odd y<300 [EXACT
  instances]. Lucas LTE `v_p(U_ℓ)=v_p(U_p)+v_p(ℓ/p)`: 481 cases, odd
  y<120, no counterexample [SEARCH — numerical support only; the ramified
  LTE citation remains the single external ingredient, unchanged].

## 7. Fencepost k=3 candidate

Candidate generalization `R_{d+1}(y)=R_{3d+1}(x)` (i.e. lengths
`(n,3n-2)`), naive fences `y₀=x³+(x²-1)/d`, `y₁=x³+x²/d` by analogy with
the proved k=2 case (`fencepost.lean`: `y₀=x²+(x-1)/d<y<x²+x/d=y₁`, d≥3).

- k=2 control: both fences hold, d=3..20, x=2..40 [EXACT rational].
- k=3 naive: **lower fence holds 741/741, upper fence fails 741/741**
  (d=2..20, x=2..40) [EXACT rational]. The naive k=3 fencepost is false,
  not merely unproved.
- Why: Laurent root `y=x³+ax²+bx+c+…` with `a=1/d`,
  `b=(d+1)/(2d²)>0`, `c=-(d²-1)/(2d³)-(d-1)(d-2)/(6d³)<0`
  (coefficient identities at `x^{3d-1},x^{3d-2},x^{3d-3}` exact, d=2..29).
  The root sits **above** `x³+x²/d` by `~bx`, so no upper fence of naive
  form can work. (For k=2 the analogous `b`-term is absorbed because the
  deficit sum `S<x^{2d-2}` closes the gap; for k=3 it does not.)
- Corrected upper fence `y₁'=x³+x²/d+(d+1)x/(2d²)`: holds 741/741 on range
  [EXACT rational instances], but bracket width
  `y₁'-y₀=1/d+(d+1)x/(2d²)~x/(2d)` (e.g. 22.6 at x=100,d=3) contains many
  integers — no omega-style exclusion. A k=3 exclusion needs Jay's
  p-adic Laurent-denominator argument, not a fencepost interval.
- Equality near misses [SEARCH]: d=2..12, x=2..200, integer y within 4 of
  the Laurent root approximation: **no equalities**; closest relative gap
  `3.04×10⁻⁹` (d=6,x=133,y=2355598 and d=7,x=183,y=6133286). For scale,
  k=2 closest in analogous search is `8.4×10⁻⁶` (and k=2 is proved
  impossible). Near-miss closeness at this scale is expected from density
  of values; it is not evidence for a solution.

## 8. Recommendations

1. Add **only** the 257 hypothesis to the H2 leaves if a Jacobi refinement
   is wanted at all; 205/341 next if t≡1 (5) becomes a target. Skip
   65537/3277/5461 unless a consumer appears. Remember §2: thinning, never
   closure.
2. Do not formalize Jay's H2 filters for H2 (duplicative in leaf context);
   keep the orientation warning attached to the note.
3. Do not attempt a naive k=3 fencepost; it is false. k=3 needs the
   p-adic Laurent route.
4. Gap-two: descent core is numerically solid; odd–odd still gated on
   Lucas LTE (citation check or direct proof), unchanged by this audit.
