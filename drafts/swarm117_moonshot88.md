# swarm117 lane151 moonshot88 — Gowers U³ uniformity / higher-order Fourier inverse theorem for the missing generator

One new moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git.

## Distinctness

Grep for `gowers|uniformity norm|U\^3|higher-order Fourier` over
`drafts/swarm117_moonshot*.md`, `drafts/theories/`, `drafts/theories2/`:
only hit is moonshot57 mentioning Gowers–Green–Manners–Tao as authors of
polynomial Freiman–Ruzsa (additive-set structure, different mechanism).
Neighbours, all different: moonshot28 = Boolean Walsh spectrum /
Goldreich–Levin (linear characters only, i.e. U²-level); moonshot57 =
Freiman–Ruzsa structure of the survivor set itself; moonshot81 =
Furstenberg–Sárközy density recurrence. None uses U³ / quadratic phases.
Not in theories t01–t25 / theories2 / B1–B50 as far as those greps reach.

## The claim

Encode the Mumford coefficient box (gap-1 slices t12 6/7, t17 4/5,
t18 10/11, C19 5/6) as `F₂ⁿ` via binary expansion of coefficients.
Let `A` = screen survivors, `f = 1_A − α`, `α = |A|/2ⁿ`. If the
missing generator imposes a hidden quadratic constraint on survivors
(the bad-root / square-class conditions are quadratic in flavour),
then `‖f‖_{U³}` should be anomalously large, and the U³ inverse
theorem (Green–Tao–Ziegler over F₂ⁿ: large U³ ⇒ correlation with a
quadratic phase `(−1)^{Q(x)}`) would recover `Q`, hence the missing
direction, without enumerating generators.

## Cheap test (run, exact, pure Python)

Exact U³ on `F₂¹⁰` via `‖f‖_{U³}⁸ = E_h ‖Δ_h f‖_{U²}⁴` with Walsh–Hadamard
transforms. Planted model maximally favourable to the claim: `A` drawn
from the level set of a genuine quadratic
`Q = x₀x₁⊕x₂x₃⊕x₄x₅⊕x₆x₇⊕x₈` (density exactly 1/2), thinned to
density `α`; control `A` uniform random at same `α`. Balanced
`f = 1_A − α`, 3 trials each:

| α | U³ planted | U³ random | signal |
|---|---|---|---|
| 0.500 | 0.5000 | 0.2680–0.2684 | large (unthinned level set) |
| 0.125 | 0.1783–0.1790 | 0.1772–0.1775 | ≈0.001 (≈0.6% relative) |
| 0.0156 | 0.0798–0.0813 | 0.0781–0.0806 | within trial noise |

Real survivor density is nowhere near even the last row: moonshot81
records B5 survivor density ≈2e-6, and the gap-1 slices have O(1)
survivors in boxes of size ≫10⁶. The planted signal is already
statistically invisible at α=1/64 under a *perfect* quadratic plant in
the *same* coordinates; at α≈2e-6 there is nothing to invert. (The
nonzero floor at small α is degenerate-corner mass, present identically
for random sets — it carries no phase information.)

## Structural kills (independent of the numerics)

1. **Circularity of evaluation.** Computing `‖f‖_{U³}` exactly requires
   the survivor indicator over the whole box — that enumeration *is*
   the search being avoided. Sampling instead: an 8-corner product is
   nonzero with probability ≲α, so ≫1/α≈5×10⁵ samples merely to see
   survivors, before any phase estimation; inverse-theorem correlation
   guarantees are in any case far smaller than the (already invisible)
   signal above.
2. **Wrong group.** The inverse theorem outputs a quadratic phase on
   the chosen `F₂ⁿ` embedding. Binary expansion of Mumford coefficients
   is not a homomorphism from `J_t` or the Selmer group; carries/borrows
   in coefficient arithmetic destroy quadraticity, so a recovered `Q`
   has no map back to a divisor class / span vector. The actual
   constraints (square classes in `K_t`, local conditions) are not
   quadratic polynomials in coefficient bits.
3. **Density regime.** U³ inverse theory is a positive-density /
   `α = Ω(1)` tool (or `α ≥ n^{-O(1)}` with heavy machinery); H2
   survivors are at `α ~ 10⁻⁶` and falling with box size. Same
   density-zero wall as moonshot81, reached by a different road.

## Verdict

**KILLED.** Do not re-dispatch as "U⁴ / nilsequence inverse theorem",
"higher-order Fourier on the box", or "quadratic-phase recovery" — kill
1 (evaluation circularity) and kill 2 (no group map to `J_t`) apply at
every order, and kill 3 worsens. Revival would need a positive-density
survivor family on a group that actually maps to the Selmer group —
i.e. a different problem.

```
RESULT swarm117_moonshot88 theory=gowers_u3_inverse novel=1 planted_signal_alpha_1_8=0.001 planted_signal_alpha_1_64=noise realistic_alpha=2e-6 verdict=KILLED delta_paid=0 closes=0 EXIT:0
```

## Friction footer

- First exact-U³ attempt used the naive `N⁴` corner sum at n=7
  (2.7×10⁸ Python iterations) and had to be killed; the
  derivative+FWHT identity `‖f‖_{U³}⁸ = E_h‖Δ_h f‖_{U²}⁴` made n=10
  exact in ~25 s. Rule: for uniformity norms, always go through the
  derivative/Fourier identity, never the corner definition.
- Distinctness grep nearly false-positived on moonshot57 (Gowers as
  PFR author). Rule: grep the mechanism (`uniformity`, `U^3`,
  `quadratic phase`), not the surname.
- No Lean/GHA/git used; only this file written.
