# swarm131 moonshot218 (swarm117 series) — Noether continuous symmetry / conserved charge (one-parameter flow transport) for the missing generator

One NEW moonshot, cheap exact test run, verdict **KILLED**. No Lean/GHA/git.
A killed moonshot is not progress: H2 OPEN, C19 span 5/6 gap 1
(`φ=c5+c6`), t12 span 5/7 gap 2, closes=0, δ_paid unchanged.

Distinctness: title written first, before the test. Grep over
`drafts/swarm117_moonshot*.md` (1–217 on disk; 217 = CAT(0)/
Alexandrov fixed point) plus `drafts/theories/`,
`drafts/theories2/` (B1–B50 territory) for
`noether|conserved current|continuous symmetry|angular momentum`
= 0 hits. Nearest neighbours, different mechanisms: moonshot78
(differential Galois — Lie algebra of a Picard–Vessiot group, not
a symmetry of the candidate set), 208 (Burnside/Pólya — *finite*
group orbit counting), 146 (finite Galois-group averaging), 217
(CAT(0) barycentre/fixed point), theories t19 (`one-parameter`
= an archimedean integral parameter, no symmetry). None is
Noether's theorem: a continuous (one-parameter Lie group)
symmetry of an action ⇒ a conserved charge/current, with the
flow transporting solutions to solutions.

## The idea

Find a one-parameter symmetry flow `g_t` of the ambient
geometry (Jacobian `J_t`, theta divisor, Mumford box) that
preserves the arithmetic screen conditions, and either
(a) transport a known screen-good orbit divisor along its
`g_t`-orbit until `φ` flips `0 → 1`, producing the missing C19
generator (same shape t12), or (b) use the Noether conserved
charge `Q` of the flow as a quantized invariant whose known-side
values force a screen-good divisor in the `φ=1` coset — in
either case without sieving the coset.

## Cheap test (run, exact, `/tmp/m218.py`, EXIT:0)

C19-shaped model `X=F2^6` as vertices `{0,1}^6 ⊂ R^6`,
`φ=c5+c6`, known span `S=ker φ`:

```
|X|=64 |ker phi|=32 |phi=1 coset|=32
min_intervertex_dist2=1 components_at_radius<1: 64 isolated
signed_perms_preserving_Z6=46080 (=2^6*6!)
sign_flip_frob2=4 (discrete: no sequence -> I except eventually constant)
perms_preserving_phi=48 (=4!*2!) signed=3072
phi_preserving_orbit_escapes_from_ker=0
rot_0: (1.000000,0.000000) phi_tilde=1.000000 in_Z2=True
rot_pi/4: (0.707107,0.707107) phi_tilde=1.414214 in_Z2=False
rot_pi/2: (0.000000,1.000000) phi_tilde=1.000000 in_Z2=True
rot_pi/4 exact: (sqrt2/2,sqrt2/2), phi_tilde=sqrt2, not a vertex, screen undefined
L56_with_p_equals_x: [0] on 64/64 vertices
p56=(1, 0) L56 ker values=[-1, 0] coset values=[-1, 0] overlap=[-1, 0]
p56=(0, 1) L56 ker values=[0, 1] coset values=[0, 1] overlap=[0, 1]
p56=(1, 1) L56 ker values=[0] coset values=[-1, 1] overlap=[]
dim_so6=15 nonzero_A_with_exp_tA_in_GL6Z_on_interval=0 (continuity+discreteness)
```

## Why it dies (dichotomy: preserve the arithmetic set ⇒ flow is trivial; don't ⇒ orbit leaves the category)

1. **A continuous flow preserving a finite/discrete candidate
   set fixes every point.** The screen-good candidates are a
   finite subset of `F2^6` (min inter-vertex distance 1, 64
   isolated components above). For any continuous one-parameter
   action with `g_t(S_good) ⊆ S_good`, each orbit
   `t ↦ g_t(x)` is a continuous path in a finite set, hence
   constant: `g_t(x)=x` for all `t`. So transport (a) cannot move
   a `φ=0` divisor to `φ=1` — or anywhere. In matrix terms the
   lattice-preserving orthogonal symmetries are the 46080 signed
   permutations, a discrete set (nearest distinct element at
   Frobenius distance² 4 from a sign flip); `exp(tA) ∈ GL(6,Z)`
   on any interval forces `A=0`, despite `dim so(6)=15`. The
   48 permutations (3072 signed) that preserve `φ` have orbits
   that never escape `ker φ` (0 escapes, checked exhaustively);
   permutations that do move the coset do not preserve `φ`, and
   nothing says they preserve the prime screens — checking their
   images *is* the existing sieve, with Noether adding nothing.
2. **The geometry itself has no continuous symmetry to use.**
   `Aut(C_t)` is finite (genus ≥ 2). The one continuous symmetry
   nearby, translation on the Jacobian torus `J_t`, does not
   preserve the data that matters: translating a degree-`g`
   Mumford divisor by `a` shifts its class by `g·a`, so
   preserving the Selmer class / `φ` forces `g·a=0` (finite
   torsion); preserving the theta line bundle forces
   `a ∈ K(L)`, finite for ample `L`. Identity component trivial
   in every formulation that keeps the arithmetic conditions.
3. **A flow that doesn't preserve the set leaves arithmetic
   immediately.** Rotation in the `(c5,c6)` plane sends
   `(1,0)` to `(√2/2,√2/2)` at `t=π/4`, with real extension
   `φ̃=√2`: not a vertex, no divisor, no prime screen, `φ`
   undefined as an `F2` value. Lattice points on the orbit occur
   only at discrete angles (multiples of `π/2`), i.e. exactly
   the finite signed-permutation case of point 1. There is no
   intermediate-value/continuity argument across `φ∈F2` because
   the path exits the space where `φ` and screens are defined.
4. **The conserved charge is not a function of the divisor.**
   Noether's `Q` lives on phase space: `L56 = x5·p6 − x6·p5`
   needs a momentum `p` that a divisor/Selmer class does not
   carry. With the only canonical choice `p=x`, `L56 ≡ 0` on
   64/64 vertices. With arbitrary fixed `p` the values overlap
   both cosets (`p56=(1,0)`: `{-1,0}` on each side); the one
   separating choice `p56=(1,1)` gives `Q=c5−c6`, i.e. it
   repackages an already-known coordinate functional and says
   nothing about screen-goodness or existence. Conservation
   along a flow that fixes every candidate (point 1) is vacuous,
   and along a flow leaving the candidate set (point 3) it
   constrains non-arithmetic points. World A (missing generator
   exists) and world B (it doesn't) have identical ambient Lie
   algebra, identical charges, identical trivial identity
   component — Noether data cannot distinguish them.
5. **Wrong output type regardless.** A conserved real-valued
   charge is not a divisor, not a span certificate, and pays 0
   toward span, saturation, cond2, Coleman, or δ_class; no
   Lean-checkable artefact.

Do not retry with Noether's second theorem (gauge symmetries /
differential identities — same discreteness, no gauge group acts
on the finite candidate set), Hamiltonian/Lie–Poisson or
symplectic reduction (needs the missing phase-space structure,
point 4), moment maps / GIT quotients (continuous group action
on the candidate set is trivial by point 1; on the ambient space
it is point 3), or discrete Noether / variational integrators
(that is the finite signed-permutation search, already the
sieve).

Salvage: none for H2.

`RESULT swarm131_moonshot218 theory=noether_continuous_symmetry_conserved_charge novel=1 signed_perms=46080 phi_preserving_perms=48 orbit_escapes=0 flow_on_candidates=trivial charge_separates=0 producer=0 verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Title-first + grep distinctness was clean (0 hits for
  noether/conserved-current/continuous-symmetry/angular-momentum
  incl. B1–B50 territory; 217 landed during the check as CAT(0)
  fixed point — re-grepped after it appeared, still 0 hits).
- First candidate (Brouwer/Schauder fixed point) was dropped
  before drafting: 217's Bruhat–Tits fixed point made the
  fixed-point family too adjacent, even though `brouwer` itself
  greps 0 — neighbour-title check, not just keyword count.
- The kill is a clean dichotomy (preserve finite set ⇒ trivial
  flow; don't ⇒ leave the category), so the exact test only had
  to enumerate signed permutations / `φ`-preserving orbits and
  the rotation orbit; no parameter tuning. Honest near-miss
  recorded: `p56=(1,1)` charge separates cosets in the model,
  but it is just the known functional `c5−c6`, not new
  information — flagged in-body rather than hidden.
