# swarm117 lane32 moonshot4 — Vieta jumping / cluster-algebra descent

HEAD `acb792a`. One new moonshot, cheap test, verdict below.
No Lean/GHA/git run. **A killed moonshot is not progress:**
H2 OPEN, delta_paid=0, closes=0, all GRH labels whole.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25`,
`drafts/batchP*.md`, `drafts/b26_*.py` (B26–B50 headers), and
`drafts/swarm117_moonshot{1,3}.md` for: `Vieta`,
`cluster algebra`, `Markov number`, `Hurwitz equation`.
Zero hits in all of them (and zero in the whole repo tree,
`*.md`/`*.py`). Moonshot1 was the square sieve / DFI delta
symbol (character sums), moonshot3 the Bombieri–Pila /
Heath–Brown determinant method (auxiliary polynomial);
`swarm117_moonshot2.md` does not exist at HEAD. This is
neither: no characters, no auxiliary polynomial — instead
the elementary descent that solves Markov/Hurwitz-type
equations, plus its cluster-algebra (mutation) form.

## The moonshot

H2 slice `t≥3`: `1+x+x² = R_{2t}(y) := 1+y+…+y^{2t−1}`.

Markov-type equations (`a²+b²+c²=3abc`, Hurwitz
`x₁²+…+xₙ² = a x₁…xₙ`) are solved by Vieta jumping: the
equation is quadratic in each variable, so fixing the others
gives a partner root `v' = (sum of roots) − v`, integral by
Vieta, and one descends to a minimal solution, which a
congruence/size check then kills. Cluster algebras package
the same move as mutation, and repunits are Lucas-sequence /
Chebyshev objects of the kind cluster exchange relations
produce, so the hope was: some presentation of H2 (original,
factored `(y^t−1)(y^t+1)=(y−1)(1+x+x²)`, or repunit-factor
`A·B=1+x+x²` for composite `2t`) is quadratic in two
independent variables, giving a height-decreasing descent to
a checkable minimal case — bypassing Selmer/Coleman/delta
entirely, with an elementary (hence Lean-cheap) proof.

## Cheap test (run here, python3/sympy, seconds)

1. **Only one variable is ever quadratic, and its partner
   has identical height.** For `t=2..9` symbolically:
   `deg_x F_t = 2`, `deg_y F_t = 2t−1 ∈ {3,5,…,17}`.
   The `x`-partner is `x' = −1−x`, with `2x'+1 = −(2x+1)`,
   so `|2x'+1| = |2x+1|` exactly — height ratio 1, no
   descent. In the factored form `z²−1=(y−1)(1+x+x²)`,
   `z=y^t`: degrees `(deg_z, deg_x, deg_y) = (2,2,1)`, but
   `z` is not independent of `y`, and its partner `z'=−z`
   again has identical height. These are the only quadratic
   slices; the descent graph's components are sign pairs.

2. **Generalised Vieta in `y` produces no partner base.**
   `F_t` as a polynomial in `y` has leading coefficients
   `−1, −1` (degrees `2t−1, 2t−2`), so the sum of all
   `2t−1` roots is `−1` and the "sum partner" is `−1−y < 0`.
   Constant term `x²+x`, odd degree, leading `−1`, so the
   product of all roots is `x²+x = y·R_{2t−1}(y)`; the
   "product partner" `(x²+x)/y = R_{2t−1}(y)` is the product
   of the other `2t−2 ≥ 4` conjugate roots, is `≫ y` for
   `y>1`, and cannot itself be a base with
   `R_{2t}(y') = 1+x+x²` by monotonicity of `R_{2t}` on
   `y'>1`. The remaining roots are algebraic conjugates of
   degree `2t−1 ≥ 5`, not integers — there is no integral
   partner to jump to. This degree asymmetry `(2, 2t−1)` is
   exactly what Markov/Hurwitz equations do not have.

3. **Cluster mutation degenerates to the identity.** The
   mutation candidate `x' = (R_{2t}(y)−1)/x − 1` satisfies,
   on the curve, `R_{2t}(y)−1 = x²+x`, hence
   `x' = (x²+x)/x − 1 = x` identically (verified symbolically
   `t=1..9`). No new cluster variable, no Laurent-phenomenon
   integrality to exploit, no Somos-type recurrence of
   solutions. Repunit-factor presentations `A·B = 1+x+x²`
   (composite `2t`) fare no better: `A, B` are both
   polynomials in the single variable `y` with
   `B ≡ b (mod A)`, not independent variables linked by a
   quadratic relation, so there is nothing to mutate.

4. **Sanity search.** `t=2..8`, `y<2000`: only the trivial
   solution `y=0, x=0` (partner `x=−1`, same height) — the
   descent graph on actual solutions is exactly the sign
   pairs of item 1.

Rescue considered and rejected: "Vieta jumping on the
Jacobian" — translation by a rational point / reflection in
the Mordell–Weil lattice — is not a new mechanism; it is the
existing Selmer/Coleman/orbit-divisor machinery under another
name, with the same saturation and delta debts.

## Verdict: KILLED

Vieta jumping / cluster mutation cannot move H2: every
quadratic slice has a height-preserving partner
(`x ↦ −1−x`, `z ↦ −z`), the `y`-direction has degree
`2t−1 ≥ 5` with no integral partner root, and the mutation
formula collapses to the identity on the curve. Descent
edges that decrease height: **0**, for every `t≥2`, by exact
symbolic computation — not a heuristic or a bounded search.
Do not re-staff as Markov/Hurwitz/cluster/Somos descent in
any presentation; the obstruction is the degree vector
`(2, 2t−1)` itself. Nothing here pays delta, saturation, or
Coleman; closes=0.

```
RESULT swarm117_moonshot4 mechanism=vieta_cluster_descent deg_y_min_t3=5 partner_height_ratio=1 mutation=identity descent_edges_height_decreasing=0 verdict=killed delta_paid=0 closes=0 EXIT:0
```

## Friction footer

- Friction: novelty had to be established by grep across
  seven locations because no single moonshot ledger indexes
  mechanisms (the swarm116 ledger indexes crack boxes, not
  theories); `swarm117_moonshot2.md` absent at HEAD meant
  moonshot2's mechanism could only be taken from the brief
  ("square sieve, determinant killed" covers 1 and 3).
  Smallest fixing rule: each moonshot note states its
  mechanism keywords in the title line (as here), so the
  next lane's novelty grep is one command over
  `drafts/swarm*_moonshot*.md` titles. Guessed: nothing —
  degrees, partners, and the mutation identity are exact
  sympy output; the `y<2000` search is labelled sanity only
  and carries no part of the verdict.
