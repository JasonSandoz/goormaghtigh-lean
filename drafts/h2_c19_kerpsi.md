# C₁₉ ker ψ GRH-removal — NO-GO (all four routes quantified)

Date 2026-12-19. No Lean run, no `bnfcertify`. Computation:
`drafts/h2_c19_kerpsi.py`, output `drafts/h2_c19_kerpsi.out`
(cypari2/PARI 2.17.2, 52.8 s, EXIT:0; candidate generation shells out to
`/usr/bin/python3`+numpy for root-value filtering only, every candidate
then verified exactly in PARI). Single target R1.H2.R1.H2, t=19.
Inputs: `h2_c19_selmer.md` (fake dim 6, GRH h=1), `h2_c19_saturation.md`
(2-saturation; its §3 quotient bound `dim Sel ≤ 12` is **retracted**,
see `h2_c13_c19_dim_bounds.md`), STATUS.md correction wave.

## 0. Verdict

**NO-GO for unconditional `dim ker ψ ≤ 10` (exact-3 threshold) and
a fortiori for `ker ψ = 0` (annihilator pattern), by certified 2-part
class group / relation saturation / genus / explicit relations /
analytic hR, at any feasible scale found here.** The GRH label
`ker ψ = 0` (⇐ `Cl_K[2]=0` ⇐ GRH `h_K=1`) must stay. Recall

```
dim Sel⁽²⁾ = 6 + dim ker(ψ : Cl_K[2] → Q_loc),   dim Q_loc = 6,
threshold dim Sel ≤ 16  ⇔  dim ker ψ ≤ 10,
pattern needs ker ψ = 0 (or Φ(Sel) computed), not just the threshold.
```

New certified facts from this computation (all unconditional, in `.out`):

- `Gal(g) = S₃₇` (§2).
- Genus subgroup trivial; no genus class (§2) — but genus cannot bound
  `ker ψ` anyway: certified cubic counterexample, 1 ramified prime,
  `Cl[2]` rank 2 (§2).
- Explicit polynomial relations among prime ideals of norm ≤10000:
  640 smooth relations, **F₂ rank only 10** on a 1296-ideal factor base
  (§3). This route is hopeless as implemented; general lattice
  relations (bnfinit) are essential and still leave the generation gap.
- Unit index `m=[O_K*:H]`, `H=⟨fu1..fu18⟩`: odd (prior 2-saturation)
  and **not divisible by any prime ℓ≤101** (new ℓ-saturation, rank
  18/18 for each ℓ, §4). So `m=1` or `m≥103`. This does **not** close
  the analytic route — it pushes `m` the wrong way (§4).

## 1. Setup

`K=ℚ[z]/(g)`, `g=z³⁷+4∑_{i<37}zⁱ`, deg 37, signature (1,18),
`disc K = 2³⁶·433·467·22259·393611657377·362510470041896853815854444840444253302767198698173`,
`log|disc K|=190.297`, index `[O_K:ℤ[z]]=2¹⁸` (nfinit, unconditional).
Fake Selmer dim 6 certified mod local/descent audit (saturation draft);
extra classes are `ker ψ` as above. An element of `ker ψ` is represented
by `α∈K*/K*²`, `(α)=𝔞²`, `Nα` a square, `α>0` at the real place,
`α₂∈L₂+units_norm`, `α_p∈U_p` at odd bad p. Dually, `Cl_K[2]` is
detected by quadratic Hecke characters χ of K unramified outside 𝔭₂
(conductor a power of 𝔭₂), trivial on principal ideals. Bounding
`ker ψ` is bounding such χ with the extra local condition at 2.

## 2. Genus / Galois-module route — NO-GO

Factorisation types (script §1, `factormod`):

```
mod 59:  degrees [2,3,3,29]
mod 89:  degrees [2,35]     Frobenius^35 = transposition
mod 457: degrees [37]       37-cycle (also: g irreducible ⇒ transitive)
```

Transitive subgroup of `S₃₇` containing a transposition is `S₃₇`
(conjugate transpositions are edges of a connected graph on 37 roots).
**`Gal(g)=S₃₇`, certified.**

Ramified primes and `(e,f)` (recomputed except huge prime, from selmer
draft): `2:[(37,1)]`, `433:[(2,1),(1,1),(1,2),(1,2),(1,3),(1,8),(1,19)]`,
`467:[(2,1),(1,3),(1,4),(1,11),(1,17)]`,
`22259:[(1,1),(2,1),(1,1),(1,2),(1,3),(1,28)]`,
`393611657377:[(2,1),(1,1),(1,2),(1,2),(1,13),(1,17)]`,
huge `:[(1,1),(2,1),(1,2),(1,4),(1,28)]`. Exactly 6 ramified primes.

Genus candidates `d∈ℚ*` composed of ramified primes and sign: every
odd ramified prime has `e=1` primes above it, so `v_𝔭(d)` is odd there
if `q|d`; `v_𝔭₂(2)=37` is odd. Hence only a square `d` has even
valuation everywhere, and `N(d)=d³⁷` is a square iff `d` is. **Genus
subgroup is trivial** — there is no genus class to quotient by, and
conversely no genus bound: the would-be bound `dim Cl[2] ≤ t-1`
(`t`= #ramified primes, quadratic-field genus theory) is **false** for
prime-degree non-Galois fields. Certified counterexample (script §3):

```
h = x^3+4x^2-4x+9,  disc = -6571 (prime, t=1),
Cl = [4, [2,2], ...],  bnfcertify = 1.
```

So `dim Cl[2]=2` with `t=1`. Module view: for `α∈ker ψ`, conjugates
`α_i` in the Galois closure `M` span an `S₃₇`-submodule `V` of
`M*/M*²` which is a quotient of the permutation module `F₂³⁷`;
`∑α_i = Nα = 0` in `M*/M*²` (norm square) forces `V` to be a quotient
of the augmentation/standard module (dim 36, irreducible for `S₃₇`
over F₂, 37 odd), so `V=0` or `V=` standard (dim 36), with
`α₁` corresponding to `(0,1,…,1)`. The cubic example is exactly the
standard module (dim 2) realised. Nothing in ramification at the 6
primes, inertia transpositions at odd bad primes, or the norm-square
condition excludes `V=` standard; the only extra input is the local
condition `α₂∈L₂+units_norm` at 2, which is precisely `ψ(α)=0` —
circular for a genus argument. **Genus/module gives no bound
`dim ker ψ ≤ 10`, let alone `=0`.** (It also gives no lower bound:
one extra class spans the 36-dim standard module in `M`, not 36
independent classes in `K`.)

Golod–Shafarevich/Odlyzko do not rescue a bound either: root
discriminant `|disc K|^{1/37}=171.3` (`log=5.143`) is far above the
Odlyzko asymptotic bound (~23 for signature proportion `r₁/n=1/37`),
so an infinite pro-2 tower unramified outside 2 is not excluded by
discriminant bounds; GS-type generator/relation counts therefore
yield no contradiction at `dim ker ψ ≥ 11`.

## 3. Certified 2-part / relation saturation — NO-GO (generation gap)

Certifying `Cl_K[2]=0` (or `dim ker ψ≤10`) via relations requires:
(i) relations showing χ trivial on a factor base of prime ideals of
norm `≤B`, and (ii) a **generation/detection theorem**: χ trivial on
the factor base ⇒ χ trivial. Step (ii) is the GRH gap, quantified:

```
Bach bound (GRH):            12 log²|disc|   = 434,554
Grenié–Molteni (GRH):        4.01 log²|disc| = 145,213
Minkowski bound (uncond.):   (4/π)¹⁸·37!/37³⁷·√|disc| = 2.119×10²⁸
ratio Minkowski/Bach:        4.9×10²²
```

Unconditional effective Chebotarev/Linnik bounds for the least prime
ideal detecting χ (Lagarias–Montgomery–Odlyzko; Thorner–Zaman explicit
form `Np ≤ C^{n}(disc_K·N𝔣)^{c}` for ray-class characters, conductor
`𝔣` a power of 𝔭₂) are of `disc^{c}` shape and do not beat Minkowski
generation at `log|disc|=190` in any evaluated form available here.
`bnfcertify` is exactly Minkowski enumeration (cf. C₁₃: ~3000-year ETA
at Minkowski `2.27×10¹⁴`; here `2.12×10²⁸`). **Do not run it.**

Step (i) by explicit elements only (script §4): candidates
`h(z)`, `h∈ℤ[x]` ternary deg≤12 / quinary deg≤8 / septenary deg≤6,
root-value filtered to `log|N h(z)|<30` (26,519 candidates), exact
norm + `idealfactor` verification, 10000-smooth relations:

| sub-base norm ≤ | #prime ideals | smooth relations supported | F₂ rank | nullity |
|---|---|---|---|---|
| 100 | 21 | 160 | 4 | 17 |
| 500 | 102 | 588 | 8 | 94 |
| 1000 | 179 | 591 | 8 | 171 |
| 5000 | 720 | 640 | 10 | 710 |
| 10000 | 1296 | 640 | **10** | 1286 |

The 640 relations involve only 12 rational primes to odd exponent
(`3,7,13,17,19,37,73,109,113,149,241,401`; checked separately).
Polynomial elements `h(z)` are far too special — saturation needs
general algebraic integers from ideal-lattice enumeration, i.e.
bnfinit's relation search. Probe of that (not in script, debug trace
only): `bnfinit(g,0,[0.276,0.276])` (factor base norm ≤9994, 1296
ideals, matching the table) found 1311 small-norm relations in 181 s
but reached only tentative class number **2**, unit rank **2**,
hR check `5.3×10⁹¹`, and timed out at 300 s in the random-relation /
precision-increase phase. Default-tech `bnfinit(g,0)` does finish
(241–791 s, prior drafts) with a larger factor base + random
relations, but its conclusion `h_K=1` rests on GRH generation
(step (ii)); individual relations/generators would be verifiable if
exported, yet even a full-rank relation matrix on a `B≈10⁵` factor
base leaves exactly the Bach-vs-Minkowski gap above. **Relation
saturation certifies χ trivial on small prime ideals; it cannot
certify there is no χ detected only above `B` without GRH.**

## 4. Analytic hR / unit-index route — NO-GO

Saturation gives `H=⟨fu1..fu18⟩` of odd index `m=[O_K*:H]`, so
`R_H = m·R_K` with `R_H=7.5296×10²⁶` (regulator of the fu, computed
from the verified units). Analytic class number formula gives
`h_K·R_K = C_K·Res ζ_K`, i.e. `h_K/m` is determined by the residue.
If `h_K/m` were known to relative precision `<1/m`, then `h_K=m`
would follow, `h_K` odd, `Cl_K[2]=0`. But:

- Friedman regulator bound `R_K/w ≥ 0.0031·exp(0.241·37+0.497)`,
  `w=2`, gives only `R_K ≥ 76.0`, hence `m ≤ 9.9×10²⁴`. Worst-case
  required residue precision is ~`10⁻²⁵` relative.
- New ℓ-saturation (script §6): symbol matrices
  `fu_j^{(q-1)/ℓ}` in residue fields `F_q`, `q≡1 mod ℓ`, greedy
  rank-increasing prime ideals, rank **18/18 for every prime
  ℓ≤101** (max prime used ≤1889; fu verified integral, norm ±1 in
  script). Same proof as 2-saturation: no combo `∏fu_j^{a_j}` is an
  ℓ-th power in `K*`, `H/H^ℓ→O_K*/O_K*ℓ` injective, both dim 18
  (torsion `-1` is an ℓ-th power, ℓ odd), so `ℓ∤m`. Hence
  **`m=1` or `m≥103`** — certified. But this pushes `m` *up*, not
  down: with residue precision ε, `h_K=m±1` (h even, m odd) is
  consistent whenever `m>1/ε`. ℓ-saturation to larger ℓ makes the
  required ε smaller, never sufficient.
- Unconditional residue computation to any useful precision is the
  same gap as §3: partial Euler product error at `s=1` is controlled
  by the zero-free region / GRH (Bach bound); approximate functional
  equation sum length is ~`√|disc|=e⁹⁵`. PARI's bnfinit hR check
  (`1.0092`, prior draft) is a GRH-quality consistency check, not an
  unconditional error bound.

**Analytic route cannot force `h_K` odd.** It would need either
`m` bounded above by ~100 (regulator lower bound `R_K≥10²⁴`, false
in general and unprovable here — GRH says `m=1`, `R_K=R_H`, but that
is the point) or residue precision `10⁻²⁵` unconditional.

## 5. What would actually suffice (none feasible here)

1. `bnfcertify=1` — Minkowski enumeration `2.12×10²⁸`, infeasible
   (task excludes it; C₁₃ analogue already ~3000 yr at `10¹⁴`).
2. An evaluated unconditional detection bound for quadratic χ of K
   with conductor at 𝔭₂ beating `B≈1.45×10⁵` (Grenié–Molteni GRH
   bound) — no such bound is available; known forms are `disc^c`.
3. A genuinely different global input: dual-Selmer bound, descent on
   a quotient/Prym, or analytic rank bound `rank≤16` plus
   `Φ(Sel)` computation for the pattern. Not in the drafts; no
   computation here supports it. Note rank bound alone does not
   validate the explicit annihilator pattern
   (`h2_c13_c19_dim_bounds.md` §4).
4. Accept the labelled hypothesis `ker ψ=0` (GRH) in assembly.
   This remains the status: **exact-3 threshold and pattern are
   GRH-conditional for C₁₉; fake dim 6 and `dim Sel=6+dim ker ψ`
   are unconditional mod local/descent audit.**

## 6. Reproducibility / caveats

- Script `h2_c19_kerpsi.py` (52.8 s, EXIT:0, output
  `h2_c19_kerpsi.out`): nfinit/disc, factor types mod 59/89/457,
  ramified `(e,f)` (huge prime cited, not recomputed), cubic
  counterexample with `bnfcertify=1`, explicit-relation table,
  bound arithmetic, ℓ-saturation ℓ≤101. Numerics (numpy roots) only
  propose candidates; norms/factorisations/symbols are exact PARI.
- The `bnfinit(g,0,[0.276,0.276])` probe (§3) was a separate
  300 s timeout run, debug trace quoted; not part of the script.
  Do not rerun longer — default-tech bnfinit already known to
  finish GRH-conditionally, and no factor-base size closes §3(ii).
- Friedman bound and Grenié–Molteni/Bach bounds are quoted external
  theorems (search-verified statements); Thorner–Zaman form quoted
  qualitatively, constants not evaluated — the NO-GO does not depend
  on their exact values, only on `disc^c` shape vs Minkowski.
- No Lean claim. Assembly labels unchanged: C₁₉ GRH `ker ψ=0`.
