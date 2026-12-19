# Wave 12 Wall 1 (mode B): new-route evaluation + first computations

Date: 2026-12-19. No Lean run, no commit/push. Read in full:
`dead_end.md`, `drafts/h2_blocker_final.md` (and `h2_alt_descent.md`,
which already dead-ends several of the routes named in the task —
quadratic Chabauty §4.2, MW sieve §4.4, unit equation §4.6,
isogeny/odd-ℓ §4.7; those are re-evaluated numerically below, not
retried as if new). Script/output: `drafts/h2_wave12_wall1_new.py/.out`
(PARI `hyperellpadicfrobenius` at p=5 + sympy; run with
`PYTHONPATH=/usr/lib/python3/dist-packages ~/workspace/tools/pari-venv/bin/python -u`).

**Leaf OPEN. Nothing here discharges mode B.** Two genuinely new
certificates were computed (§1–2: Gal = S₂₅/S₃₇, J simple over ℚ,
End⁰(J)=ℚ, ρ(J)=1), which convert several "expected" NO-GOs in
alt-descent into proved NO-GOs. No route below closes mode B; the
best-ranked live item is a generator hunt (§4.1), reconnaissance only.

## 0. What mode B needs (recap, one paragraph)

C_t: X² = f_t(y) = 1 + 4(y+…+y^{2t−1}), t=13 (g=12), 19 (g=18).
Mode A is dead (Φ(Sel⁽²⁾)=Φ(F), dim F=3/6). Mode B: a primitive
saturation generator D∈J(ℚ), ℓ(D)∈4ℤ₂^g, ℓ(D)/4≡e₀ (mod 2), i.e.
J(ℚ)∩2J(ℚ₂)≠2J(ℚ) in the bad direction, i.e. e₀∈W^⊥∖Φ(Sel⁽²⁾).
Any successful route must either (a) bound rank/Selmer from above
unconditionally (the ker ψ / Cl_K[2] wall), (b) produce a finite-index
MW subgroup (equivalent to exact rank — stronger), or (c) exclude
integral points by a method whose hypothesis is not a rank bound.
Known subgroup ranks: 2 (C₁₃: D₀,D₅), 3 (C₁₉: D₀,D₅,D₇); GRH ranks
≤3/≤6. Every route is scored against (a)/(b)/(c).

## 1. NEW certificate: Gal(f_t) = S_{2t−1} both curves

Dedekind cycle types from f mod p factor degrees (script §2):

| t | n-cycle | (n−1)-cycle | prime-cycle power |
|---|---|---|---|
| 13 | p=307, (25) | p=7, (24,1) | p=11, (23,2): ^23 = transposition |
| 19 | p=457, (37) | p=47, (36,1) | p=11, (17,16,3,1): ^48 = 17-cycle |

n-cycle ⇒ transitive. Primitive: n=37 prime is automatic; n=25,
a block system has block size 5, but a 24-cycle fixing one point
would preserve its block (size 5) while acting as a 24-cycle on the
other 24 points — impossible. Jordan: primitive subgroup of S_n
containing a p-cycle, p prime ≤ n−3 (transposition p=2; 17≤34),
is A_n or S_n. The (n−1)-cycle is odd (23 resp. 35 transpositions),
excluding A_n. Hence **Gal = S₂₅, S₃₇** (modulo Dedekind + Jordan,
both standard; no GRH, no class group).

Consequences (all previously only "expected" in alt-descent):
- J[2] ≅ {v∈𝔽₂^n : Σv=0} (n odd), the standard representation,
  absolutely irreducible with commutant 𝔽₂. Rational endomorphisms
  act on J[2] commuting with Gal, and End(J)/2↪End(J[2]) is
  injective, so **End(J)=ℤ, End⁰(J)=ℚ, ρ(J)=1** (NS⊗ℚ = symmetric
  endomorphisms). No Richelot/(2,2)-isogeny, no quotient Jacobian,
  no Prym factor over ℚ, no extra Néron–Severi class for QC.
- No rational ℓ-isogeny descent to a smaller abelian variety for
  any ℓ (a quotient factor would be a nontrivial idempotent in
  End⁰). Odd-ℓ descent on J itself remains formally possible but
  J[ℓ] splitting field has degree |GL_{2g}(𝔽_ℓ)|-scale
  (ℓ=3: log₁₀|GL|≈275 (g=12) / ≈618 (g=18), script §5) and its
  class group is strictly worse than K. **Isogeny/other descent:
  NO-GO, now proved rather than expected.**

## 2. NEW certificate: Frobenius charpoly at p=5 irreducible ⇒ J simple

PARI `hyperellpadicfrobenius(f,5,n)`, n=120 (t=13) / 160 (t=19);
coefficients recovered exactly (padicprec vs Weil bound checked per
coefficient, reciprocal symmetry coeffs[k]=5^{g−k}coeffs[2g−k]
verified; script §1). Charpolys (low→high coeffs in .out) are
**irreducible over ℚ, degrees 24 and 36**; trace −1, #C(𝔽₅)=7 both;
#J(𝔽₅)=cp(1)=317,876,600 (C₁₃), 6,069,079,169,472 (C₁₉).
Irreducible Frobenius charpoly at a good prime ⇒ **J simple over ℚ**
(no isogeny factorisation A×B), independently confirming §1.
(p=3 is useless here: f mod 3 = 1+y+…+y^{2t−1} is cyclotomic,
charpoly sparse — do not use p=3 for genericity arguments.)

## 3. Route-by-route evaluation

### 3.1 Quadratic Chabauty — NO-GO (proved ρ=1; finite index missing)
QC needs r < g+ρ−1 and a known finite-index subgroup to compute
p-adic heights. Now ρ=1 proved (§1), so condition is r≤11 (C₁₃) /
r≤17 (C₁₉): margin over GRH rank (3/6) is large, but r itself is
unbounded unconditionally (ker ψ), and the known subgroup
(rank 2/3) is not finite-index (parity predicts rank 3, resp. 4/6,
so for C₁₃ it is provably-not-known and likely infinite-index).
With subgroup H only, the QC function vanishes on H⊗ℚ, not J(ℚ);
an integral point class outside H⊗ℚ is unconstrained. Depth-2
Selmer-variety dimension = r+ρ−1+dim Sha-type terms — same unknown.
No implementation at g=12/18, bad prime 2. **NO-GO for mode B.**
Salvage: none beyond §1's ρ=1 certificate.

### 3.2 Odd-p MW sieve with explicit generators — NO-GO
Sieve needs finite-index H (exact rank, §0(b)) — circular and
stronger than ker ψ=0. Quantitatively hopeless with H alone:
#J(𝔽₅)≈3.2×10⁸ / 6.1×10¹² (§2), image of rank-2/3 H covers a
negligible proportion of residue classes at any odd p, and the
uncovered cosets are exactly where a mode-B generator / integral
point could live. Sieve with fake Selmer F as mod-2 overgroup
misses ker ψ cosets by construction. **NO-GO** (already dead-ended;
numbers now explicit).

### 3.3 Covering collections (2-coverings of C, Bruin–Wetherell) — NO-GO
Nontrivial α∈F give 7 (C₁₃) / 63 (C₁₉) unramified double covers
C_α→C of genus 2g−1=23/35; Jac(C_α)∼J×Prym, dim Prym=g−1=11/17.
Chabauty on C_α needs rank Jac(C_α)=r+r_Prym<23/35 — a weaker
inequality than r<g, which is the only attraction. But r_Prym is
unbounded by anything known: 2-descent on Jac(C_α) (hyperelliptic
model degree ≈48/72, descent field degree 47/71) has a worse class
group than K, and ker ψ-type obstruction reappears for the Prym.
Known points on C_α lift known points only; finite-index subgroup
of Jac(C_α)(ℚ) unavailable. Coverings for α∈Sel∖F (ker ψ classes)
are not even explicit. **NO-GO**: trades one unbounded rank for two.

### 3.4 Formal-group saturation at 2 — NO-GO (restates mode B)
Bad D has ℓ(D)∈4ℤ₂^g, i.e. D∈2J(ℚ₂) with bad half-log. Formal-group
log is an isomorphism on the kernel of reduction (pro-2 part);
component group / Tamagawa at 2 and cluster picture of f (roots
2-adically: f≡1 mod 2, no root mod 2) describe J(ℚ₂)/2J(ℚ₂)=L₂,
which is already fully computed (Φ iso, dim g). Saturation failure
is global (Sha/class-group), invisible to any purely 2-adic
formal-group computation: the level-4 consistency models
(dead_end) realise bad D with identical 2-adic data. p-adic height
at 2 (Coleman–Gross) is QC (§3.1) in disguise. **NO-GO.**

### 3.5 Height bounds (canonical height / Baker / effective Chabauty) — NO-GO as closure, GO as search heuristic
No height bound excludes a saturation generator: ℓ(D)∈4ℤ₂^g is a
2-adic condition with no archimedean height consequence (D could
have small height; known generators do). Effective integral-point
bounds via linear forms in logs reduce to the S-unit equation
(§3.6) with unit rank 11/17 — Baker bounds astronomically beyond
LLL reduction range in degree 24/36. Height *search* for extra
generators is the one live computational item (§4.1): Mumford
divisors (a,b), b²≡f mod a, deg a≤g; naive coefficient search is
H^{g+1}-scale, but f−b² factorisation for small b is cheap and is
how D₀/D₅/D₇ arise. **NO-GO closure; GO reconnaissance (§4.1).**

### 3.6 Unit equation / Eisenstein for t=13/19 — NO-GO (numbers)
x²+x+1=R_{2t}(y)=(y+1)Φ_t(y)Φ_{2t}(y) (verified, script §3;
resultant(Φ_t,Φ_{2t})=2^{12} / 2^{18}, Φ_t(−1)=1, Φ_{2t}(−1)=t).
Each factor is an Eisenstein norm up to small factors (primes
p≡2 mod 3 occur with even exponent). Correction to a tempting
shortcut: **Φ_t is irreducible over ℚ(ω)** (degree 12/18, script §3;
quadratic subfield of ℚ(ζ_t) is ℚ(√t), not ℚ(ω)), so there is no
degree-6/9 factor G(y) and no Thue-type reduction. The norm
condition Φ_t(y)=d(a²−ab+b²) is a surface; combined with the other
two factors it is the original curve. In L=ℚ(ζ_{3t}) (degree
24/36, unit rank 11/17) it is an S-unit equation with S above
2,3,t — beyond current solvers (Magma S-unit typically degree
≲10) and with no Lean path. Congruence-sieve shadow: primes
p≡1 mod t, p≡2 mod 3 force y mod p to avoid the t−1 roots of Φ_t
unless p²|Φ_t(y); surviving density after p<5000 is 0.58 (C₁₃,
27 primes) / 0.73 (C₁₉, 19 primes), decaying like (log B)^{−c},
c=(t−1)/φ(3t)·… small — no finite covering system, no bound on y.
**NO-GO.**

### 3.7 Other ideas checked and dismissed
- **ℓ-descent, ℓ odd, on J itself**: §1, splitting field
  |GL_{2g}(𝔽_ℓ)|-scale, class group worse than K. NO-GO.
- **Twists / base change / relative Chabauty**: rank only grows,
  End⁰=ℚ and Gal=S_n kill quotient hopes over any extension where
  Gal stays S_n; over ℚ(ζ₅) etc. J may acquire endomorphisms only
  if End⁰ grows — End⁰(J)=ℚ over ℚ does not preclude geometric
  endomorphisms, but §1's commutant argument over ℚ̄: geometric
  End⁰ is the commutant of Gal action on J[2] only for
  ℚ-rational endomorphisms; geometric endomorphisms are
  constrained by Frobenius charpoly irreducibility at p=5 plus
  Tate: End⁰(J_{𝔽̄₅}) is a division algebra whose dimension
  divides… not computed here; even if J splits geometrically,
  descent over the splitting field has worse class group. NO-GO.
- **Modular/Frey**: no perfect power, conductor has prime factor
  ~10¹⁴ (C₁₃) / ~10⁴⁹ (C₁₉) (disc factors, script §0). NO-GO.
- **Analytic rank/BSD**: conductor huge, L(J,s) infeasible, and an
  upper bound on analytic rank is not rigorous from numerics.
  NO-GO.
- **Multi-differential / mod-4 annihilator**: needs Φ₄(Sel),
  i.e. level-4 data — dead-ended. NO-GO.

## 4. Ranking and first computation

| rank | route | verdict |
|---|---|---|
| 1 | Generator hunt via f−b² factorisation / cyclotomic square test (§4.1) | **GO reconnaissance** — only item that can change the data; not closure |
| 2 | Gal=S_n + ρ=1 + J simple certificates (§1–2) | **DONE this wave** — converts expected NO-GOs to proved; kills QC gain/isogeny/covering-quotient hopes permanently |
| 3 | Covering collections | NO-GO (r_Prym unbounded) |
| 4 | Quadratic Chabauty | NO-GO (ρ=1 proved; finite index = exact rank) |
| 5 | Odd-p MW sieve | NO-GO (finite index; #J(𝔽₅)≈10⁸/10¹³ vs rank-2/3 image) |
| 6 | Formal-group saturation at 2 | NO-GO (restates mode B; level-4 models) |
| 7 | Height/Baker bounds | NO-GO closure (no height consequence of ℓ(D)∈4ℤ₂^g) |
| 8 | Unit equation/Eisenstein | NO-GO (Φ_t irreducible over ℚ(ω); deg 24/36, unit rank 11/17; sieve density 0.58/0.73 at p<5000, no covering) |
| 9 | Isogeny/odd-ℓ descent | NO-GO proved (End⁰=ℚ, J simple) |

### 4.1 First computation done: small-b generator hunt
Script §4: all b of degree ≤3 with coefficients in [−3,3] plus
monomial+constant b=c·y^k+d (k≤12, c,d∈[−3,3]), exact factorisation over ℤ via PARI `factor`
(degree-1 factor y from b(0)=±1 discarded as trivial/D₀);
reporting rational factors of f−b² of degree 2..g (each gives a Mumford divisor class in J(ℚ)).
Result (script §4, EXIT:0): 1460 b up to sign per curve; **every hit
is the known cyclotomic factor** — Φ₅=x⁴+x³+x²+x+1 (both curves,
the D₅ divisor; b=−1, and b variants agreeing with ±1 at 5th roots
of unity, e.g. b=1−2y⁵, b=−y⁵) and additionally Φ₇=x⁶+…+1 for
C₁₉ (D₇, b=−1−2y). **No new generator** in this range.
Interpretation either way: a new independent class raises r_lb
(toward 3/6) and is valuable reconnaissance (annihilator of the
enlarged subgroup, parity check), but does **not** prove finite
index or mode B — an extra generator outside the span is exactly
the obstruction. No new class in this range is also not a dead
end for the hunt (b degree up to g, larger coefficients, and the
cyclotomic test f(ζ_m) square in ℚ(ζ_m), m≤120, remain).

## 5. Bottom line

Mode B remains GRH-strength. This wave's contribution is negative
certificates: Gal=S₂₅/S₃₇, End⁰(J)=ℚ, ρ=1, J simple — so quadratic
Chabauty gains nothing over classical, isogeny/quotient descent is
impossible, and covering collections trade one unbounded rank for
two. Every route that could close mode B still needs exactly the
unconditional rank/Selmer upper bound that ker ψ/Cl_K[2] blocks, or
a finite-index MW subgroup (stronger). Do not respawn §3 routes;
the only live computational allocation is the generator hunt
(§4.1, larger b / cyclotomic m) as reconnaissance, and it cannot
close the leaf by itself.
