# swarm125 moonshot206 (swarm117 series) — Hamilton–Jacobi viscosity solutions / Hopf–Lax inf-convolution for the missing generator

One NEW moonshot, cheap exact test run, verdict **KILLED**. No Lean/GHA/git.
A killed moonshot is not progress: H2 OPEN, C19 span 5/6 gap 1
(`φ=c5+c6`), t12 span 5/7 gap 2, closes=0, δ_paid unchanged.

Distinctness: title written first, before the test. Grep over
`drafts/swarm117_moonshot*.md` (≤205 on disk, incl. 205 Dilworth/Mirsky)
plus `drafts/theories{,2}/*.md` (B1–B50 territory) for
`hamilton.jacobi|viscosity solution|hopf.lax|lax.oleinik|inf.convolution|weak kam|aubry|eikonal|fast marching`
= 0 hits. Closest neighbours, different mechanisms: moonshot21
(automaton/transfer-matrix dynamic programming — discrete state
recursion, no PDE/value-function smoothing), moonshot40 (entropic
optimal transport/Sinkhorn couplings), moonshot42 (QUBO/Ising
Hamiltonian — a physics energy, not the Hamilton–Jacobi PDE),
moonshot184 (Hahn–Banach dual certificate). This lane is HJ viscosity
theory: `∂_t V + ½|∇V|² = 0`, Hopf–Lax/Lax–Oleinik inf-convolution
`V_t(x) = inf_y { f(y) + |x−y|²/(2t) }`, comparison principle,
weak-KAM calibrated minimisers.

## The idea

Encode the prime screens + missing-coset condition `φ=1` as an initial
cost `f` on Mumford coefficient space `R^g` (0 on screen-good points in
the target coset, large/`+∞` elsewhere). Hope: (i) Hopf–Lax
inf-convolution smooths the discontinuous screen cost into a Lipschitz,
semiconcave value function whose minimiser/gradient flow lands on the
missing generator without a box search; (ii) the viscosity/comparison
machinery (or weak-KAM Aubry set of the associated Lagrangian) forces a
calibrated minimiser in the target coset; (iii) large-`t` asymptotics
separate the missing coset by value, giving a certificate.

## Cheap test (run, exact fractions, `/tmp/m206.py`, EXIT:0)

```
x=-1 phi=1 V=1 argmin=[0]      x=1 phi=1 V=1 argmin=[0,2]   # G={0,2}, t=1/2
x=3  phi=1 V=1 argmin=[2]      x=0,2 phi=0 V=0
t=1/2 V_t(1)=1   t=5 V_t(1)=1/10   t=500 V_t(1)=1/1000   argmin={0,2} always, dist=1
V'(1-) = 2   V'(1+) = -2       # kink exactly at the missing point x=1
m=e5, phi(m)=1;  proj_H(m)=(0,0,0,0,1/2,-1/2), phi(proj)=0, integral=False
dist^2(m,H)=1/2   (H={phi=0} in R^6, phi=c5+c6, C19-shaped)
box f (unique min 0 at y=5, else 1): T f(0)=1 argmin=[0];  T f(5)=0 argmin=[5]
```

## Why it dies (structural dichotomy, both horns exact)

1. **`f` = indicator of the known/screen-good set `G`: the argmin can
   never leave `G`.** By definition `argmin_y {f(y)+|x−y|²/(2t)} ⊆ G`
   (off `G`, `f=+∞`). In the model, at the missing point `x=1` the
   Hopf–Lax argmin is `{0,2}`, both in the wrong (`φ=0`) coset; in the
   C19-shaped model the argmin from a target point `m` is the
   projection `(0,0,0,0,½,−½)` onto the known hyperplane — half-integral
   and `φ=0`, i.e. not a Mumford tuple and not in the missing coset.
   Smoothing manufactures a finite *value* at the missing coset
   (`V_t(1)=1/(2t) → 0` as `t→∞`, below any threshold for large `t`)
   while the *witness* stays at distance 1 in the known set: value ≠
   generator, and large-`t` "separation" is a false positive with
   tunable size. Worse, `V` has a kink exactly at the missing point
   (`V'(1⁻)=+2`, `V'(1⁺)=−2`): the viscosity solution is
   non-differentiable there, so no gradient flow/characteristic selects
   it — characteristics run *away* from the tie point toward `0` and `2`.
2. **`f` finite on the whole box, encoding screens + `φ=1`: minimising
   `f` is the original search, and inf-convolution only corrupts it.**
   If `f` already knows its minimiser is the missing generator (model
   C: unique min at `y=5`), that knowledge *is* the generator — HJ adds
   nothing. And `T_t f` actively moves the argmin off the true
   minimiser away from `x=5` (`T f(0)` argmin `=[0]`, a wrong-coset
   point), because the quadratic transport cost trades against `f`.
   The comparison principle (`f≤g ⇒ T_t f≤T_t g`), Lipschitz/semiconcave
   regularity, and weak-KAM calibration are statements about the value
   function of a cost one must already supply; none is an arithmetic
   forcing theorem, none sees `F2`-cosets or mod-`p` screens (the cost
   is a real function on `R^g`, and rounding its minimiser flips
   `φ`/residues uncontrolled, cf. moonshot204 reason 1), and none
   outputs a named, Lean-checkable divisor. Pays 0 toward span,
   saturation, cond2, Coleman, or δ_class.

Do not retry with eikonal/fast-marching distance transforms (same
argmin⊆`G`, horn 1), with weak-KAM/Aubry-set language (calibrated
curves minimise the supplied Lagrangian — horn 2 circularity), or with
HJ as a heuristic screen-ranking score (`V_t` ranks by Euclidean
distance to known points, i.e. proximity to the known span — the
opposite of the missing coset; ranking lanes already killed).

Salvage: none for H2.

`RESULT swarm125_moonshot206 theory=hamilton_jacobi_hopf_lax novel=1 argmin_leaves_known=0 V_t_missing=1/(2t) proj_phi=0 proj_integral=0 kink_at_missing=1 producer=0 verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Title-first worked; distinctness grep must use `.` not `-` in
  `hamilton.jacobi`/`hopf.lax` (en-dash in titles silently evades an
  ASCII-hyphen grep — same trap that hid moonshot52 Fourier–Mukai from
  a first candidate check this lane; that candidate was dropped).
- 205 landed on disk mid-lane (Dilworth/Mirsky), so distinctness vs
  ≤205 is verified against content, not just title allocation.
- Model C's cost coefficient (`1/10`) was chosen so transport cost
  beats the `f`-gap at `x=0`; with a steeper cost the argmin stays at
  5 and horn 2's corruption example vanishes — check the trade-off
  scale before quoting an inf-convolution counterexample.
