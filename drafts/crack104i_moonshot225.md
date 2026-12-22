# crack104i moonshot225 — Mazur formal immersion / Eisenstein-quotient rank-0 disk kill for C_t

One NEW moonshot, cheap exact test run, verdict **KILLED** (as a
standalone producer/certificate). No Lean/GHA/git/heavy CAS; caps
frozen. A killed moonshot is not progress: H2 OPEN, closes=0,
δ_paid unchanged, t12 span 5/7 gap 2 / C19 span 5/6 gap 1 stand.

## Novelty (grep, before the test)

`grep -R -i -E "formal immersion|Eisenstein ideal"` over
`drafts/swarm117_moonshot*.md`, `drafts/theories/`,
`drafts/theories2/`, `theories-h2.md`, `master-theory.md`,
`dead_end.md` = **0 hits**. Nearest neighbours, different
mechanisms: Coleman/Chabauty–Stoll lanes (p-adic analytic
annihilator on `J_t` itself, rank < genus, no quotient);
moonshot184 (Hahn–Banach/**Mazur** separating hyperplane — convex
geometry, not Mazur's modular-curve argument); the many
"Eisenstein" hits in theories are Eisenstein *integers* `Z[ω]`
(norm `x²+x+1`), not the Eisenstein *ideal* in a Hecke algebra;
theories/t09 "Mazur-type irreducibility / newform elimination"
is the Frey/modular-method lane, no formal immersion. First
candidate tried this lane (reciprocal/Atkin–Lehner involution
`y↦1/y`) was dropped pre-test: already in theories/t09,
theories2/t20, t23 ("no reciprocal involution").

## Operating point

- Polynomial: `C_t : X² = f_t(y) = 1 + 4y + … + 4y^{2t−1}`
  (`X = 2x+1`, from `x²+x+1 = R_{2t}(y)`), at **t = 12**:
  `f₁₂` degree 23, genus 11.
- Branch modulus: Branch A, `y ≡ 0 (mod 6)`, `y ≥ 6`.
- Prime/disk: `p = 5`. Exact screen (below): `C₁₂(F₅)` has only
  `(0,±1)` and `∞`, so a Branch-A solution must have
  `y ≡ 0 (mod 30)` and lie in one of two residue disks
  `P₀=(0,1)`, `P₀'=(0,−1)` mod 5. (Screen itself is not claimed
  new; it only fixes the disks the moonshot would have to kill.)

## The idea (steelman)

Mazur's formal-immersion method: for a modular curve `X₀(N)`,
take the Eisenstein quotient `A` of `J₀(N)` (cut out by the
Eisenstein ideal in the Hecke algebra), which has
`rank A(Q) = 0`; if `X₀(N) → J₀(N) → A` is a formal immersion
at a mod-`ℓ` point (differential injective), then at most one
rational point lies in that residue disk — the known one.
Transplant: find a quotient `A` of `J₁₂` with `rank A(Q)=0`
such that `C₁₂ → J₁₂ → A` is a formal immersion at `P₀` and
`P₀'` mod 5. Then no Branch-A solution exists at t=12 at all —
stronger than the missing-generator span problem, no Mumford
sieve, no δ_class. That is the moonshot.

## Cheap exact test (run)

`drafts/crack104i_moonshot225.py`, exact integer/F₅ arithmetic,
<1s, EXIT:0:

```
f12(0)=1 f12'(0)=4 genus=11
gcd(f12,f12') mod5 = [1]  (separable, good reduction at 5)
C12(F5) finite points=[(0, 1), (0, 4)] plus infinity, total=3
y mod30 classes surviving branch+F5 screen: [0]
differential evals at P0: ['1/2','0',...,'0'] rank=1
E: Y^2=x^3-2 points (3,5),(3,-5) same F5 disk (3,0),
   identity formal immersion, rank(E)>0
disc(E)=-1728, 25 does not divide disc -> (3,5) infinite order
RESULT moonshot225 formal_immersion_eisenstein novel=1
  C12_F5_pts=3 disks_to_kill=2 FI_identity=1
  rank0_quotient_supplied=0 counterexample_E_same_disk_pts=2
  verdict=KILLED closes=0 EXIT:0
```

Reading: differentials `ωᵢ = yⁱdy/(2X)`, `i=0..10`, evaluate at
`P₀` as `(1/2,0,…,0)`, so Abel–Jacobi `C₁₂ → J₁₂` already has
injective differential at `P₀` mod 5 — formal immersion for the
identity quotient is free. The model curve `E: Y²=x³−2` shows
what that buys without rank 0: identity `E→E` is a formal
immersion at `(3,5)` mod 5 (smooth disk `(3,0)`), yet `(3,5)`
and `(3,−5)` are two rational points in the *same* disk, and
`(3,5)` has infinite order (Nagell–Lutz: `25 ∤ disc(E)=−1728`).

## Why it dies

1. **Formal immersion alone is vacuous here.** It holds for the
   identity quotient `A = J₁₂` at both disks (rank-1 evaluation
   above; same at `P₀'` by `X↦−X`), and the `E` counterexample
   proves FI + a known point in a disk does not imply uniqueness
   in that disk. All the content is in Mazur's other input:
   `rank A(Q)=0`.
2. **No Eisenstein quotient is supplied, and FI does not
   construct one.** The Eisenstein ideal lives in the Hecke
   algebra acting on `J₀(N)`; `J₁₂` comes with no modular
   parametrization / Hecke action in this repo, so there is no
   ideal to quotient by and no tangent-space computation
   (Mazur's is via modular symbols / q-expansions) to run.
   Producing *any* quotient `A` of `J₁₂` with provable
   `rank A(Q)=0` and FI at `P₀,P₀'` is a new rank input of the
   same difficulty as the existing Selmer/saturation problem
   (t12 kerDim 7, span 5/7) — the moonshot assumes its
   conclusion's hard half.
3. **Even granted, it is one slice, two disks.** It would kill
   t=12 Branch A only; C19/t17/t18/δ_class untouched, and each
   slice needs its own rank-0 quotient. No generator, no
   certificate, no δ payment is produced by the test above.

Salvage, stated plainly: *if* a rank-0 quotient of some `J_t`
with FI at all solution disks were ever found, that would be a
genuine Chabauty-type breakthrough for that slice — but it is a
wish, not a route: nothing in formal-immersion/Eisenstein
machinery constructs it for non-modular `J_t`. Critical path
unchanged: C19 gap-1 / t12 gap-2 orbit-divisor production, iso
discharge, saturation/Coleman fusion, δ_class formalisation.

RESULT moonshot225 verdict=KILLED novel=1 closes=0 delta_paid=0 EXIT:0

## Friction

- "Eisenstein" grep is polluted by `Z[ω]` hits and "Mazur" by
  Hahn–Banach/Frey hits; novelty rests on the exact phrases
  `formal immersion` / `Eisenstein ideal` = 0 hits, checked
  before fixing the title.
- First candidate (Atkin–Lehner/reciprocal involution) died at
  the novelty grep (theories/t09, theories2/t20+t23) — grep
  theories, not just moonshots, first.
- Concurrent crack104 lanes not on disk at check time;
  distinctness vs them rests on mechanism name obscurity.
