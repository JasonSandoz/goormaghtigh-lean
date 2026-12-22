# Moonshot 230 — p-adic L / Iwasawa / Mazur–Tate–Teitelbaum bound at t=17,18,19 (C19)

Verdict: **KILLED** (exact test `drafts/moonshot230.py`, EXIT:0, ~1s).
The ordinarity gate *passes* — ordinary primes are abundant — but the
rank-0 conclusion the route was supposed to buy is **false** at every
hard slice: `rank J_t(Q) >= 1` for `t=17,18,19`, certified by finite
witnesses below. MTT predicts `ord_{s=1} L_p(J_t) = rank >= 1`, so
`L_p(J_t,1) != 0` is the wrong target; and the delta variant is killed
by prime mismatch (`delta_class` is 2-primary, ordinary `L_p` at odd
`p` controls only the p-primary Selmer group). Salvage: ordinarity /
exceptional-factor table and `-z` non-square witnesses at t=17,18
(t=19 already in repo). `delta_paid=0, closes=0`. H2 OPEN.
No commit/push, no local Lean.

Numbering note: `drafts/lane116_moonshot230.*` (Aurifeuillean, also
KILLED) landed in a parallel lane; this is the distinct
`drafts/moonshot230.*` p-adic-L lane from the brief. Do not merge the
two verdicts.

## Novelty / duplicate check

`drafts/theories2/t06.md` already covers p-adic L / Iwasawa generically
(no computation run; proposed an ordinary scan and a rank-0 J-route).
Moonshot47 already ran a Hasse–Witt scan (supersingular hunt; ordinary
counts to p<=300). Pivot executed here, not a repeat: (i) the
exceptional-zero factor `det(I-A) mod p` at ordinary primes, and
(ii) a finite-witness proof that t06's rank-0 target is false at
t=17,18,19, which t06 did not check. The `-z` witness mechanism is
from `drafts/rank_lower_bound_c7.md` §2 (t=7,13,19 there); t=17,18
witnesses are new, t=19 reproduces its `(p,r)=(11,9)`.

## The moonshot

`C_t: X^2 = f_t(y) = 1+4y+...+4y^(2t-1)`, genus `g=t-1`, `J_t=Jac(C_t)`.
Hope (t06 J-route): at a good ordinary prime `p`, certify
`L_p(J_t,1) != 0` via interpolation
`L_p(J_t,1) = e_p * L(J_t,1)/Omega`, `e_p = prod_i (1-alpha_i^-1)`
over unit roots `alpha_i`, then a main-conjecture / Euler-system
implication gives `Sel_{p^infty}` finite, `rank=0`, bypassing
delta/Coleman/spectral at t=17,18,C19. K-route variant: 2-adic
Iwasawa theory of `K_t=Q[z]/(g_t)`,
`g_t=z^(2t-1)+4(z^(2t-2)+...+1)`, bounds the 2-primary `delta_class`.

## Kill 1 (decisive): rank >= 1, so the rank-0 target is false

Known point `P=(y,X)=(0,1)`, `D0=[P-infinity] in J_t(Q)`.
Chain (finite steps script-verified; two labelled standard bridges):

- **Irreducibility.** Newton polygon of `g_t` at 2 is the single
  segment `(0,2)-(2t-1,0)`, slope `-2/(2t-1)`, `gcd(2,2t-1)=1`
  (t=17: `-2/33`; t=18: `-2/35`; t=19: `-2/37`). So `g_t`, hence its
  reciprocal `f_t`, is irreducible over `Q_2`, hence over `Q`; Galois
  acts transitively on the `2t-1` finite Weierstrass points.
- **`J_t(Q)[2]=0`.** Rational 2-torsion = Galois-invariant even
  subsets of Weierstrass points (roots plus infinity) mod complement.
  Transitivity + infinity fixed leaves only `empty` and
  `all roots + infinity` (size `2t`, complement empty): trivial.
- **`-z` is a non-square in `K_t`** (script witnesses; simple root
  `r` of `g_t mod p` Hensel-lifts to an embedding `K_t -> Q_p` sending
  `-z` to a non-square residue, hence a non-square in `Q_p`):
  t=17: `(p,r)=(7,1)`, `g'(r)=3`, `-r=6 mod 7`, Legendre `-1`;
  t=18: `(p,r)=(47,1)`, `g'(r)=18`, `-r=46 mod 47`, Legendre `-1`;
  t=19: `(p,r)=(11,9)`, `g'(r)=5`, `-r=2 mod 11`, Legendre `-1`.
  (Pattern: `g_t(1)=8t-3`; 133=7*19, 141=3*47.)
- **Descent bridge** (Schaefer odd-degree, repo
  `rank_lower_bound_c7.md` §1): `delta: J(Q)/2J(Q) -> K*/K*2`,
  `delta(D0) = -z != 1`, so `D0 notin 2J(Q)`.
- If `D0` were torsion, by `J(Q)[2]=0` its order is odd, so
  multiplication-by-2 is an automorphism of `<D0>` and `D0 in 2J(Q)` —
  contradiction. Hence `D0` non-torsion, **`rank J_t(Q) >= 1`**
  (Mordell–Weil bridge) at t=17,18,19.

Therefore any package "`L_p(J_t,1)!=0` + main conjecture => rank 0"
cannot hold at these t: at least one input is false, and MTT itself
predicts `ord_{s=1} L_p >= 1`. This is stronger than t06's J-kill 2
(no Euler system / main conjecture for `H^1` of a genus 16–18
non-modular Jacobian — still true, and independently fatal): even if
that theorem arrived tomorrow, it would prove `ord L_p = rank >= 1`,
not close a slice. A derivative variant (`L_p'(1)!=0` => rank exactly
1) still needs the missing main conjecture, an exact `L'(J_t,1)`
computation at conductor `disc f_t` scale, and a Perrin–Riou height
input to manufacture a Coleman annihilator — none available, and
rank<=1 alone pays no delta and no Coleman promotion.

## Kill 2: ordinarity passes, exceptional factor mostly clean — and it buys nothing

Hasse–Witt `A_ij=[y^(pi-j)] f_t^((p-1)/2) mod p`, good odd `p<=101`,
sanity `tr A = a1 mod p` asserted at every good p (script):

| t | g | good p<=101 | ordinary | first ordinary | non-ordinary | det(I-A)=0 mod p (ordinary p) |
|---|---|---|---|---|---|---|
| 17 | 16 | 25 | 18 | 23 | 3,5,7,11,13,17,19 | none |
| 18 | 17 | 24 (bad: 3) | 17 | 17 | 5,7,11,13,19,23,47 | 29 |
| 19 | 18 | 25 | 16 | 31 | 3,5,7,11,13,17,19,23,29 | 37 |

Consistent with moonshot47's scan to 300. `det(I-A)=0 mod p` at
(t,p)=(18,29),(19,37) means some unit root `alpha = 1` mod a prime
above p, so the interpolation factor `(1-alpha^-1)` is not a p-adic
unit there (exceptional-zero proximity; exact `alpha=1` is not
claimed). Elsewhere `e_p` is a unit — but by Kill 1 the interpolated
value must vanish to order >=1 anyway under MTT, so a clean `e_p`
certifies nothing toward closure. Note the Coleman design primes are
exactly non-ordinary here (t17 p=3, t18 p=5, t19 p=3), so this table
also does not upgrade Coleman.

## Kill 3: delta variant — prime mismatch + p=2 degeneracy

`delta_class` deficits at t17/t18/C19 are 2-primary (dim Cl[2]-type).
An odd-p `L_p` / main conjecture controls `Sel_{p^infty}` only and
contributes exactly 0 to the 2-primary delta. Forcing p=2: script
checks `f_t mod 2 = 1` (model degenerate, `#C_t(F2)=3` in the
`x^2+x` model), `g_t mod 2 = z^(2t-1)`, 2 totally ramified in `K_t`
with `e=33,35,37`; `K_t` has signature `(1,t-1)`, not totally real,
so Deligne–Ribet does not apply, and `zeta_{p,K}(1)` at the class-group
point is the class number formula restated (t06 K-kill). No
non-circular finite 2-adic input was found; do not re-staff as
signed/non-ordinary L-functions, Greenberg-style Artin L-functions for
the Galois closure, or lambda-invariant heuristics without a named
theorem plus a rank>=1-compatible target.

## Exact test (`python3 drafts/moonshot230.py`, stdlib+numpy)

```
t=17 g=16 newton2_segment=(0,2)-(33,0) slope=-2/33 gcd=1 irreducible_Q2=1 e_ramified=33
t=17 minus_z_nonsquare_witness p=7 r=1 g(r)=0 g'(r)=3 -r_mod_p=6 legendre=-1
t=17 good_odd_p_le101=25 bad=[] ordinary=18 first_ordinary=23 nonordinary=[3, 5, 7, 11, 13, 17, 19] detIminusA_eq0_mod_p=[]
t=17 f_mod2_deg=0 C_F2_points=3 delta_prime=2 model_degenerate=1
t=18 g=17 newton2_segment=(0,2)-(35,0) slope=-2/35 gcd=1 irreducible_Q2=1 e_ramified=35
t=18 minus_z_nonsquare_witness p=47 r=1 g(r)=0 g'(r)=18 -r_mod_p=46 legendre=-1
t=18 good_odd_p_le101=24 bad=[3] ordinary=17 first_ordinary=17 nonordinary=[5, 7, 11, 13, 19, 23, 47] detIminusA_eq0_mod_p=[29]
t=18 f_mod2_deg=0 C_F2_points=3 delta_prime=2 model_degenerate=1
t=19 g=18 newton2_segment=(0,2)-(37,0) slope=-2/37 gcd=1 irreducible_Q2=1 e_ramified=37
t=19 minus_z_nonsquare_witness p=11 r=9 g(r)=0 g'(r)=5 -r_mod_p=2 legendre=-1
t=19 good_odd_p_le101=25 bad=[] ordinary=16 first_ordinary=31 nonordinary=[3, 5, 7, 11, 13, 17, 19, 23, 29] detIminusA_eq0_mod_p=[37]
t=19 f_mod2_deg=0 C_F2_points=3 delta_prime=2 model_degenerate=1
RESULT moonshot230 mechanism=padicL_iwasawa_MTT_rank0_or_delta rank_ge_1_all_t17_18_19=1 ordinary_gate_passes=1 main_conjecture_available=0 delta_prime_mismatch=1 verdict=KILLED delta_paid=0 closes=0 EXIT:0
```

Actual shell exit: EXIT:0.

## What it buys / doesn't; next step

Buys: a documented kill of the t06 rank-0 J-route at the hard slices
(not just "missing theorem" — false target), reusable `-z` witnesses
at t=17,18 for any rank>=1 bridge field, and the exceptional-factor
table. Doesn't buy: delta, Coleman annihilator/promotion, span gap,
iso, or any close. Next step: none on this angle unless a named
main-conjecture/Euler-system theorem for `H^1(J_t)` appears *and* is
aimed at rank exactly 1 with a height/annihilator output; re-staffing
the rank-0 or delta form is a duplicate of a killed route.

Friction: (1) numbering collision — parallel lane116 already used
"moonshot230" for Aurifeuillean; brief-mandated filename
`drafts/moonshot230.*` kept and collision flagged in-file. Smallest
fix: lane-prefixed filenames in briefs (as lane114/115/116 did).
(2) First HW prototype with naive Python convolution took ~30s;
numpy `convolve` truncated to the `p*g` read window (moonshot47's
rule) brought the delivered script to ~1s. (3) A Cantor-arithmetic
probe of D0's reduction order backgrounded (~70s, order >3000 at
p=3,5,7,11,13 for t=17,19) and was unnecessary once the descent
witness route was found in-repo; smallest fix: grep repo drafts for
the divisor's name (D0) before building Jacobian arithmetic.
