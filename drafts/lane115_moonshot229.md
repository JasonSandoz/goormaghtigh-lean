# Moonshot 229 (lane115-9) — Big Witt vectors / ghost-component integrality forcing `y=2`

Verdict: **KILLED** (proved; exact test `drafts/lane115_moonshot229.py`,
EXIT:0). Salvage: none beyond the already-known parity and mod-3 screens,
which this repackages at prime indices 2 and 3. `delta_paid=0, closes=0`.
H2 OPEN. No git, no heavy, no Lean.

## Novelty / distinctness

Mechanism: big Witt vectors, ghost components, Dwork-style integrality.
Grep over `drafts/*moonshot*.md` + `drafts/theories{,2}/` for
`witt|ghost component|dwork`: no Witt-vector mechanism in moonshots 1–228.
False friends only: Hasse–Witt / Cartier–Manin matrix (moonshot47,
theories/t04), Griffiths–Dwork reduction (moonshot78), "ghosts" as
tomography metaphor (moonshot100). Not the Eisenstein-reciprocity locks
226/227, not Legendre CF forcing 228, not BDDF/covering/unit/kappa/spectral.

## The moonshot

H2: `x²+x+1 = R_{2t}(y) = (y^{2t}−1)/(y−1)`, i.e. `R_3(x) = R_{2t}(y)`.
For a base `z`, declare ghost components `w_n := R_n(z)` for all `n ≥ 1`.
Over `Q` the ghost map is an isomorphism, so there is a unique rational
Witt vector `a^{(z)}` with

```
w_n = Σ_{d|n} d·a_d^{n/d},   a_1 = w_1 = 1,
∏_{d≥1} (1 − a_d T^d)^{-1} = exp(Σ w_n T^n/n) = ((1−yT)/(1−T))^{1/(1−y)}  (z=y).
```

Hope: the solution equality `w_3^{(x)} = w_{2t}^{(y)}`, plus Witt
Frobenius/Verschiebung functoriality, forces `a^{(y)}` to be an *integral*
Witt vector (`a_d ∈ Z` for all `d`). As shown below that would force
`y = 2`, reducing H2 to `x²+x+1 = 2^{2t}−1`, i.e. `(2x+1)² = 2^{2t+2}−3` —
a Ramanujan–Nagell-type equation with no large solutions. That would crack
the hard slices elementarily. It dies because integrality is simply false
on genuine solutions.

## Kill

**Prime-index coordinates.** For prime `p`, `a_1 = 1` gives
`a_p = (R_p(z) − 1)/p`. With `d = z−1`,

```
R_p(z) = ((1+d)^p − 1)/d = p + C(p,2)d + … + d^{p−1} ≡ d^{p−1} (mod p),
```

so `R_p(z) ≡ 1 (mod p)` iff `p ∤ z−1`, and `R_p(z) ≡ 0 (mod p)` iff
`p | z−1`. Hence, exactly:

```
a_p ∈ Z   ⟺   p ∤ (z−1).
```

**Integrality ⟺ y=2.** If `y > 2`, any prime `p | y−1` gives
`a_p ∉ Z` (denominator exactly `p`). Conversely `y=2` is integral:
`F(T) = (1−T)/(1−2T) = 1 + T + 2T² + …`, and the `T^n` coefficient of
`∏(1−a_dT^d)^{-1}` is `a_n` plus an integer polynomial in `a_{<n}`, so
induction gives `a_n ∈ Z` for all `n`.

**But H2 does not imply integrality.** The `t=1` family `y = x²+x` gives
genuine solutions `R_2(y) = R_3(x)`. Already `x=2, y=6`: `R_2(6)=7=R_3(2)`,
yet `a^{(6)} = (1, 3, 14, 60, 1554/5, 1448, …)` — non-integral at
`p = 5 | y−1`. So the hoped implication is false on solutions themselves,
not merely unproved. Structurally: the equation equates **one** ghost
component of `a^{(x)}` (index 3) with **one** of `a^{(y)}` (index `2t`);
Witt operations act on the whole ghost sequence, and over `Q` the ghost
map is a bare change of coordinates, so nothing transports integrality
from one base to the other. The reformulation is exact and contentless.

**Salvage check.** Prime-index integrality at `p=2` is "`y` even" and at
`p=3` is "`y ≢ 1 (mod 3)`" — precisely the two known elementary screens.
At every `p ≥ 5` the screen is false in general (it would eliminate the
genuine solution `y=6` via `p=5`), so there is no filter salvage for the
hard slices. Do not re-staff as Dwork's lemma, `p`-typical Witt vectors,
ghost Frobenius congruences `w_{pn} ≡ w_n^p (mod p)`, or
Frobenius/Verschiebung transport — same prime screen, same kill.

## Exact test (`python3 drafts/lane115_moonshot229.py`, stdlib Fractions)

```
ghost_reconstruction_and_prime_formula: OK (z=2..30, n<=24)
prime_screen_equivalence: violations=0 (z=2..200, p<=50)
a2_a3_screens: OK (y=2..500)
y=2 integral n<=60: OK a1..a8=['1', '1', '2', '3', '6', '8', '18', '27']
every y=3..100 non-integral at p=spf(y-1): OK
t1_solution x=2 y=6 spf(y-1)=5 a_p=1554/5 nonintegral
t1_solution x=3 y=12 spf(y-1)=11 a_p=67546215516/11 nonintegral
t1_solution x=4 y=20 spf(y-1)=19 a_p=275941052631578947368420/19 nonintegral
t1_solution x=5 y=30 spf(y-1)=29 a_p=236656473672010344827586206896551724137930/29 nonintegral
t1_solution x=6 y=42 spf(y-1)=41 a_p=871840520007529456194959187945728558734309.../41 nonintegral
t1_solution x=7 y=56 spf(y-1)=5 a_p=10013304/5 nonintegral
t1_solutions_x2..20_all_nonintegral: 19/19
headline: R_2(6)=7=R_3(2)=7 a^(6)_1..6=['1', '3', '14', '60', '1554/5', '1448']
RESULT moonshot229 verdict=KILLED delta_paid=0 closes=0 EXIT:0
```

(a_p for x=6 truncated in this transcript copy only; script prints it in full.)

RESULT moonshot229 mechanism=big_witt_ghost_integrality novel=1 a_p_integral_iff=p_not_divide_y_minus_1 integral_iff_y_eq_2=1 t1_counterexample=x2_y6_a5_1554_over_5 t1_nonintegral=19/19 salvage=known_parity_mod3_only verdict=KILLED delta_paid=0 closes=0 EXIT:0

Friction: `grep -i witt` over the ledgers returns Hasse–Witt false friends
(moonshot47, theories/t04), which initially looked like a prior Witt
moonshot; word-boundary grep (`grep -w`) plus reading the hits separated
the Cartier–Manin matrix from big Witt vectors. Smallest fix: novelty-grep
with word boundaries and inspect false-friend hits before discarding a
candidate mechanism.
