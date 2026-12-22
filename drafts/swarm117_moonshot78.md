# swarm117 lane141 moonshot78 — Differential Galois / Picard–Vessiot (Picard–Fuchs) for the missing generator

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test
script `/tmp/m78_test.py`). **A killed moonshot is not
progress:** H2 OPEN, gap-1 slices t17/t18/C19 still span
s−1, delta_paid=0, closes=0, all GRH/Stage-1 labels whole.

## Distinctness

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories2/`, `drafts/swarm117_moonshot*.md` for
`picard.vessiot|differential galois|picard.fuchs|cassidy|
liouvillian|schlesinger`: zero hits (grep exit 1). Nearest
neighbours are distinct mechanisms: Coleman/formal-group-log
lanes (p-adic integration on residue disks of the fixed
curve, no deformation parameter, no ODE Galois group),
moonshot64 (resurgence/Écalle alien calculus of the Coleman
integral — asymptotics of one integral, not the Galois group
of the period connection), moonshot23 (arithmetic dynamics).
The claim below — the Picard–Vessiot group of the
Picard–Fuchs connection in a deformation parameter `s`
produces the missing span vector / a Coleman annihilator —
is none of those, and is not in theories/B1–B50.

## The moonshot

Write the curve as `w² = f_t(y)`, `w = 2x+1`,
`f_t(y) = 4R_{2t}(y) − 3`, `R_{2t}(y) = Σ_{i<2t} y^i`,
genus `g = t−1`. Deform: `C_{t,s}: w² = f_t(y) − s`.
Periods of the de Rham basis `ω_i = y^i dy/w`
(`i = 0..2g−1`) satisfy a Picard–Fuchs linear ODE in `s`
with connection matrix from Griffiths–Dwork reduction:
`∂_s ω_i = ½ y^i dy/w³`, reduced modulo exact forms
`d(y^k/w) = [k y^{k−1}(f_t−s) − ½ y^k f_t'] dy/w³`.
Hope: the (parametrized, Cassidy–Singer) differential
Galois group of this connection is small — e.g. preserves a
subspace or a first integral — and that invariant, specialised
to `s = 0`, is a ready-made annihilator / separates the
missing coset on a gap-1 slice, with no box search and no
saturation. This would be a *producer*, not a repackaging:
closed-form (Liouvillian) periods would hand us relations
among Coleman integrals for free.

## Cheap test (run, EXIT:0)

Compute the monodromy of the Picard–Fuchs connection
numerically for the two smallest analogues `t=3 (g=2)` and
`t=4 (g=3)`, and the Lie algebra it generates. The connection
is geometric, hence regular-singular, so by Schlesinger
density the differential Galois group is the Zariski closure
of monodromy; the Riemann bilinear relations force it inside
`Sp(2g)`. If the monodromy Lie algebra already has dimension
`dim sp(2g) = g(2g+1)`, the Galois group is all of `Sp(2g)`:
the operator is irreducible, has no Liouvillian solutions
(identity component semisimple, not solvable), no invariant
subspace and no algebraic first integral.

Method: at each `s`, build the reduction system above as a
complex linear system and solve by least squares (residual
`< 1e-8` asserted); integrate `V' = C(s)V` (DOP853,
rtol `1e-10`) around a loop from `s₀=0` encircling each
critical value `s = f_t(y₀)`, `f_t'(y₀)=0`, once; bracket-close
the nilpotents `log M = M − I`.

```text
t=3 g=2: 4 critical values, min pairwise separation 1.092
  each M: eig = {1,1,1,1}, rank(M-I)=1, ||(M-I)^2|| <= 7.7e-12
  dim Lie algebra generated = 10 = dim sp(4)
t=4 g=3: 6 critical values, min pairwise separation 0.812
  each M: eig = {1}^6, rank(M-I)=1, ||(M-I)^2|| <= 4.3e-12
  dim Lie algebra generated = 21 = dim sp(6)
RESULT moonshot78 pf_monodromy_lie_dim_t3=10/10 t4=21/21 galois=Sp2g liouvillian=0 invariant_subspace=0 verdict=KILLED EXIT:0
```

Each local monodromy is exactly a Picard–Lefschetz
transvection (unipotent, rank-1 `M−I`, `(M−I)²=0`), the
critical values are distinct (all singular fibres nodal),
and together they generate the full symplectic Lie algebra
already at `g=2,3`.

## Verdict: KILLED

Two independent reasons. (1) **No invariant to harvest:**
the differential Galois group is the full `Sp(2g)` in both
testable analogues, so the period ODE has no Liouvillian
closed form, no invariant subspace, and no first integral —
there is no relation among periods for the theory to hand
us. (2) **Wrong locus anyway:** only `s=0` is the
Goormaghtigh curve; `s≠0` fibres do not encode the repunit
equation, and a Galois-theoretic statement about the family
is a statement about the *generic* fibre. The Coleman
annihilator we actually need exists (when it does) because
of arithmetic of the specific fibre — rank `< g`, rational
points, Selmer data — which is precisely the existing
Chabauty/Stoll input, not a property of the deformation
connection. Differential Galois therefore adds formalism,
not information, and says nothing about delta_class or
saturation. Do not staff. (Honesty caveat: the test is
numeric and at `t=3,4`, not a proof at `t=17/18/C19`; the
kill rests on the mechanism — full-`Sp` monodromy is the
generic hyperelliptic behaviour and reason (2) is
`t`-independent — not on an exact computation at the hard
slices. A future lane claiming a smaller Galois group at a
hard slice would need an exact, slice-specific symmetry of
`f_t(y) − s`, which the `s`-deformation does not have.)

## Friction footer

- First attempt solved the reduction system symbolically
  over `Q(s)` with sympy `rref`; it did not finish in 10s
  and was killed. Fix that worked: never form `C(s)`
  symbolically — solve the reduction linear system
  numerically at each ODE step. Rule: for connection/
  monodromy probes, numeric-per-step beats symbolic
  rational-function algebra at these sizes.
- Distinctness grep needed the `picard.fuchs`/`liouvillian`
  alternatives to be meaningful; a bare `galois` grep is
  useless in this repo (Galois representations everywhere).
  Rule kept from sibling lanes: grep the mechanism's
  proper names, not the field's.
- No Lean/GHA/git run, per brief; only this file written.
