# swarm117 lane23 moonshot3 — Bombieri–Pila / Heath–Brown determinant method

HEAD `acb792a`. One new moonshot, cheap test, verdict below.
No Lean/GHA/git run. **A killed moonshot is not progress:**
H2 OPEN, delta_paid=0, closes=0, all GRH labels whole.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25`,
`drafts/batchP*.md`, `drafts/b26_*.py` (B26–B50 headers), and
`drafts/swarm117_moonshot1.md` for: `determinant method`,
`Bombieri–Pila`, `Salberger`, `incidence`, `polynomial method`,
`Ellenberg`, `Guth–Katz`, `affine sieve`, `sum-product`.
Zero hits for the mechanism below (`Bombieri` hits are all
Bombieri–Lang, a different conjecture; B27's expander is a
class-group Cayley graph, not an affine sieve).
`drafts/swarm117_moonshot2.md` does not exist at HEAD, so no
collision there; moonshot1 was the square sieve / DFI delta
symbol (character sums), which this is not: no characters,
no primes averaged — instead an auxiliary polynomial forced
to vanish on all putative points, with integrality of a
determinant doing the work. Adjacent but distinct, already
listed: Padé/auxiliary polynomials for linear forms in logs
(theories t05 M5.8, t20 H20.4 — approximants to a fixed
transcendental quantity, not point-counting on `C_t`), and
Vojta's auxiliary polynomial (theories2 t11 — Dyson/Roth
multiplicity on a product, conditional height machinery).

## The moonshot

H2 slice `t≥3`: `1+x+x² = R_{2t}(y)`, i.e. with `X=2x+1`,

  `X² = f_t(y) := 4R_{2t}(y) − 3`,  `deg f_t = d = 2t−1 ≥ 5`.

Moonshot: count integral points `N_t(Y) = #{y ≤ Y : f_t(y)
is a square}` by the determinant method. Take monomials
`y^i, X·y^i` (`i < D`, reducing `X²` via the curve), form the
evaluation determinant at putative points, and use
Siegel's lemma / lattice reduction to build an auxiliary
polynomial `A(y,X) ≢ 0` on `C_t` vanishing at every point
with `y ≤ Y`; Bézout then bounds the count. Variants
(Heath–Brown's `p`-adic determinant, Salberger's weighted
determinant) sharpen the exponent for anisotropic boxes —
here the box is very anisotropic, `y ≤ Y`, `X ≲ Y^{d/2}` —
so the hope is the weighted version beats the naive bound
enough, possibly combined with the banked spectral height
bound, to force `N_t(Y) = 0` past the searched range,
bypassing Selmer/Coleman/delta entirely.

## Cheap test (run here, python3, seconds)

1. **Naive scaling gives exponent 1/2, independent of `t`.**
   Bombieri–Pila-type bound for an irreducible plane curve
   of degree `d` in a box of side `B` is `N ≪ B^{1/d+ε}`.
   Here the box side is set by `X`, `B ≍ Y^{d/2}`, so
   `N_t(Y) ≪ Y^{(d/2)(1/d)} = Y^{1/2+ε}` for every `t`:
   t=3 (d=5) through C19 (d=37) all give exponent `0.5`,
   against the heuristic tail exponent `1 − d/2`
   (−1.5 at t=3, −17.5 at C19) and the required exponent
   `< 0` (zero points past the searched range). Same
   exponent as moonshot1's square sieve, by coincidence of
   scaling, via a disjoint mechanism.

2. **No anisotropic sharpening can cross zero — structural.**
   Every determinant-method output has the shape
   `N_t(Y) ≤ C_t · Y^{θ}` with `θ > 0` (the auxiliary
   polynomial has positive degree, Bézout gives a positive
   count per dyadic block, and summing blocks cannot produce
   a decaying bound). Proving emptiness needs the bound
   `< 1`, i.e. `θ·log Y + log C_t < 0`, impossible for large
   `Y` at any `θ > 0`. Sensitivity check (python3): even
   granting a hypothetical `θ = 2/(d+2)` — far better than
   the naive `1/2` at large `t`, quoted only as a stress
   test, not a literature exponent — gives `θ = 0.286`
   (t=3), `0.057` (t=17), `0.051` (C19), all `> 0`, so the
   bound still permits arbitrarily many points as
   `Y → ∞`. Finiteness itself is exactly what the method
   cannot prove; that is the Siegel/Faltings wall again.

3. **Height bound does not rescue it.** At C19 the banked
   spectral height figure is `M19=35.45` with
   `M17=M18=inf` (per `drafts/swarm117_moonshot1.md`, citing
   `drafts/theories2/t01.md:21`). Feeding `Y ≤ e^{35.45}`
   into `C·Y^θ` with `C ≥ 1`: `θ=0.5` permits
   `~5×10⁷` points; the stress-test `θ=0.051` still permits
   `e^{1.82} ≈ 6.2` points; even `θ=0.01` permits `≈1.4`.
   Getting `< 1` needs `θ < 0` or `C_t < e^{−θ·35.45}`,
   neither available — determinant-method constants grow
   with `d`, they do not shrink below 1. At t17/t18 there
   is no finite `Y` to feed in at all.

4. **Monomial-size sanity check.** With `D=10` (20 monomials
   `y^i, Xy^i`), average `log_Y` monomial size is `5.75`
   (t=3), `12.75` (t=17), `13.75` (C19), max `11.5/25.5/27.5`
   — the `X`-monomials dominate by `d/2`, confirming the box
   anisotropy is intrinsic to the curve, not a coordinate
   choice a weighted variant can remove: any auxiliary
   polynomial distinguishing points must pay the `Y^{d/2}`
   size of `X` somewhere.

## Verdict

**KILLED.** Mechanism is new to the theories/B1–B50 lists
and distinct from swarm117 moonshot1, but every
determinant-method bound is `C_t·Y^θ`, `θ>0`, which cannot
prove finiteness or emptiness at any `t`, with or without
the banked height bound (and t17/t18 have none). The
`p`-adic determinant variant only helps when paired with a
rank/genus hypothesis — at which point it is Chabauty, the
existing route, not a bypass. Do not staff. This counts as
**zero progress** toward H2: no slice moved, delta_paid=0,
closes=0.

`RESULT swarm117_moonshot3 theory=bombieri_pila_determinant novel=1 naive_exp=0.5 needed_exp<0 stress_theta_C19=0.051 height_rescue=0 verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Novelty grep must include `drafts/b26_*.py` and
  `drafts/batchP*.md`, not just theories dirs (same friction
  as moonshot1); `Bombieri` alone false-positives on
  Bombieri–Lang, so grep the full mechanism phrases.
- Guessed: the `θ=2/(d+2)` stress exponent is invented for
  sensitivity only and labelled as such in-file; the kill
  rests on `θ>0` for any determinant bound plus the naive
  `B^{1/d}` scaling, neither quoted from a checked
  reference — adequate for a kill, do not quote as a
  literature result. Height figures reused from moonshot1's
  citation, not re-verified here.
