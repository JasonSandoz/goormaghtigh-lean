# swarm117 lane91 moonshot29 — Compressed sensing / ℓ₁ sparse recovery of the missing generator

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test
script `/tmp/m29_test.py`).
**A killed moonshot is not progress:** H2 OPEN, C19 span 5/6
(missing functional `c5+c6=1`), delta_paid=0, closes=0, all
GRH labels whole.

## Novelty check (done before proposing)

Grepped `drafts/*.md`, `drafts/theories/t01–t25`,
`drafts/theories2/t01–t25` for `compressed sensing`,
`sparse recovery`, `inclusion-exclusion`, `diffusion`,
`transformer`: **zero hits** for compressed sensing / sparse
recovery. Distinct from theories/B1–B50 and swarm117
moonshots 1–24 on disk (square sieve, GA/hill-climbing,
determinant method, Vieta jumping, Wagner assembly, affine
sieve, CDCL/SMT, Coppersmith, NFS index calculus,
Mason–Stothers, Gröbner/XL, quantum ×2, homotopy
continuation, ultraproducts, tensor networks, SOS/Lasserre,
Belyi, digit DP, arithmetic dynamics, belief propagation):
none is ℓ₁-minimisation / RIP-based recovery. (Sparse
*enumeration* boxes `w7|3|` exist in the crack lanes — that
is brute force over a sparse box, not compressed sensing;
the distinction is exactly what the test below prices.)

## The moonshot

C19: `X² = f(y)`, `f = 4R₃₈(y) − 3`, deg 37, genus 18, span
5/6. A closing generator is monic Mumford `u` (deg `m`,
coeffs `c ∈ [−3,3]^m ∩ Z^m`) with `v ∈ Z[y]`, `deg v < m`,
`u | v² − f`, and Selmer coords satisfying `c5+c6=1`.
Motivation: the known non-raising hits are strikingly sparse
— crack20 `u = y⁷−y⁶−1`, the D14 cyclotomic hit
(`drafts/swarm117_c19_gap.md`) — so hypothesise the missing
generator is also `s`-sparse in the coefficient basis, and
recover it by compressed sensing: take `k ≪ m` linear
measurements `y = A·c` with `A` satisfying RIP, solve
`min ‖c‖₁ s.t. A·c = y` (basis pursuit / LASSO / OMP), and
read off `c` without enumerating the `7^m` box.

## Cheap test (run, `/tmp/m29_test.py`, EXIT:0)

```text
m=14 s<=3 sparse_box=81985        frac_of_7^m=1.21e-07 CS_meas~9.2  vs n=14
m=14 s<=7 sparse_box=1117795153    frac_of_7^m=0.00165  CS_meas~9.7  vs n=14
m=17 s<=3 sparse_box=151879        frac_of_7^m=6.53e-10 CS_meas~10.4 vs n=17
m=17 s<=5 sparse_box=51354247      frac_of_7^m=2.21e-07 CS_meas~12.2 vs n=17
m=17 s<=7 sparse_box=6072964231    frac_of_7^m=2.61e-05 CS_meas~12.4 vs n=17
m=18 s<=7 sparse_box=9845577649    frac_of_7^m=6.05e-06 CS_meas~13.2 vs n=18
deg17 w>=8 candidates: 232624441022976
EXIT:0
```

(`sparse_box` = support-≤s vectors in `[−3,3]^m`;
`CS_meas ~ 2s·ln(m/s)`, the standard order-of-magnitude
sufficient measurement count, constants ≥1 in practice.)

Three independent kills, any one sufficient:

1. **There is no measurement oracle — the fatal one.**
   Compressed sensing recovers an unknown signal from
   *given* linear measurements `y = A·c`. Here `c` is not
   measured by anything: the only access to the target is
   the membership predicate `P(c) = ∃v, u_c | v² − f`
   (plus the Selmer functional `c5+c6`, itself obtained by
   factorisation/discrete-log from `u`). For any `A` we
   invent, `y = A·c` is exactly as unknown as `c`. There is
   no physical/algebraic channel emitting linear functionals
   of the missing generator's coefficients — unlike MRI/NMR,
   where the scanner supplies `y`. Basis pursuit with no `y`
   is not an algorithm; `min ‖c‖₁ s.t. P(c)` is just sparse
   search, i.e. the crack lanes' `w`-box enumeration, already
   run (deg13–16 `w7|3|` dead, deg17 `w7|3|` priced at
   2,110,524,416; `drafts/swarm117_c19_gap.md`).
2. **Dimension is far too small for CS to buy anything even
   with an oracle.** CS pays when `n` is huge and
   `k ~ s log(n/s) ≪ n`. Here `n = m ∈ [14,18]` and the
   sufficient count is already `k ≈ 9–13` of `n` — a saving
   factor under 2 in dimension, against a box of `7^m`
   where the exponential is in the *alphabet*, not in `n`.
   Knowing 12 of 17 linear functionals still leaves a
   5-dimensional lattice slice to search; CS's polynomial
   recovery would need the ℓ₁ program to have a unique
   sparse solution, which is precisely the unproven sparsity
   hypothesis, not a theorem we can invoke.
3. **The sparsity prior is already falsified where it was
   testable, and invisible to the target functional.** The
   sparse hits that exist (`y⁷−y⁶−1`, D14) are exactly the
   *non-raising* ones already in the base span; every sparse
   box exhausted so far returned hits=0 raising. So either
   the missing generator is not sparse (support ≥8 at deg17
   leaves 2.33×10¹⁴ candidates — no longer "sparse" in any
   CS sense, `s/n ≈ 1/2`), or it is sparse in a basis we
   don't have. And `c5+c6=1` is F₂-linear in Selmer kernel
   coords, not in coefficient space: ℓ₁ geometry on `c`
   has no bias toward the missing coset, so even a perfect
   sparse-recovery oracle would preferentially return the
   known sparse non-raising generators.

**Loophole priced and closed:** "use mod-`p` reductions as
measurements" — reducing a *candidate* `u` mod `p` gives
data about that candidate, not about the unknown `c`; to
get `A·c mod p` one must already hold `c`. Likewise
"learn `A` from known generators" fits 5–6 known span
vectors in a 17-dim space: the learned model can only
reproduce the known span, whose annihilator is exactly the
missing functional. No variant manufactures the missing
measurement.

## Verdict

**KILLED, structurally, at zero setup cost.** Compressed
sensing needs (i) linear measurements of the unknown signal
— none exist, only a membership predicate; (ii) `n ≫ s
log n` — here `n ≤ 18`, `k/n ≈ 0.7`; (iii) a true sparsity
prior — falsified in every exhausted sparse box, with the
known sparse hits non-raising. The ℓ₁-flavoured residue
(`min ‖c‖₁ s.t. P(c)`) is sparse-box enumeration, already
staffed and largely exhausted. Do not staff CS/LASSO/OMP
variants for the missing generator at any slice (t12/t17/
C19 share the same no-oracle structure). H2 remains OPEN;
nothing here moves span, delta_class, or any GRH label.

## Friction footer

- Friction: `w7` in crack-lane notes is not support-size
  (my support-≤7 count at deg17 is 6.07×10⁹ vs the banked
  deg17 `w7|3|` box 2.11×10⁹), so cross-lane box counts
  can't be compared without the weight definition; the
  kill above was written to not depend on it.
  Smallest fix: crack headers state the weight definition
  (`w = #{i: c_i≠0}` vs `Σ|c_i|`) in one line.
- No Lean/GHA/git run, per brief; only write is this file.
