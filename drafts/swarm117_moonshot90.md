# swarm117 lane153 moonshot90 — Bloch group / Bloch–Wigner dilogarithm regulator (K3, scissors congruence) for the missing generator / δ_class

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test inline,
python3 + numpy/mpmath). A killed moonshot is not progress:
closes=0, δ_paid unchanged, no span vector produced.

## Distinctness

Grep for `bloch group|bloch-wigner|dilogarithm|scissors congruence|
dehn invariant|borel regulator|pre-bloch|goncharov` over
`theories-h2.md`, `master-theory.md`, `drafts/theories/`,
`drafts/theories2/`, `drafts/swarm117_moonshot*.md`: **0 hits**
(grep exit 1). Adjacent but distinct, already staffed/killed:
tame symbol / Weil reciprocity (theories t02 — that is K2 of the
function field, not K3/Bloch of the number field), K3 *surfaces*
(theories2 t01 N17 / t20 — a surface, not algebraic K-theory K3),
unit regulator / ζ_K residue at s=1 (the existing δ_class route),
Coleman logarithms (archimedean analogue is not this). B1–B50 and
swarm117 moonshots 1–84 contain no Bloch/dilog/scissors item.

## Idea (steelmanned)

H2: `R_{2t}(a) = b^2+b+1`, curve `C_t`, 2-descent field
`K = K_{2t} = Q[z]/(g_{2t}(z))`,
`g_{2t}(z) = z^{2t-1} + 4 Σ_{i=0}^{2t-2} z^i`, signature
`(r1,r2) = (1,t-1)`. The hard slices (t12/t17/t18/C19) are short
one orbit-span vector, and δ_class is unpaid there.

Borel's theorem: `rank K3(O_K) = r2 = t-1`, and the dilogarithm
(Bloch–Wigner) regulator `D(z) = Im Li2(z) + arg(1-z)·log|z|`
realises `K3(O_K) ⊗ R ≅ R^{t-1}` via the Bloch group
`B(K) = ker(δ : P(K) → ∧²(K*/tors))`, `δ[z] = (1-z) ∧ z`,
with regulator covolume `~ ζ_K(2)·√|disc| / π^{2r2}` up to a
rational factor. Temptation: the canonical root `θ` of `g_{2t}`
has `t-1` complex embeddings, exactly the right count, and
`D(θ_j) ≈ 1` (below) — so `[θ]` looks like a ready-made regulator
vector. If `[θ] ∈ B(K)` (or a short combination of conjugates /
cross-ratios of branch points were), its regulator lattice could
in principle certify an exact ζ_K(2) rational relation, a
class-number-style certificate obtained *without* the
Selmer/Coleman/Poitou machinery — and, in the wildest version, a
hypothetical solution `a` would supply a Bloch element `[a]`
whose regulator must vanish/behave, constraining `a`. Scissors
congruence is the same object geometrically (ideal tetrahedra
with cross-ratio θ, Dehn invariant = δ[θ]).

## Cheap test (exact, decisive for the canonical candidates)

`[z] ∈ B(K)` requires `δ[z] = (1-z) ∧ z = 0` in `∧²(K*/tors)`,
i.e. `z` and `1-z` multiplicatively dependent modulo torsion:
some `(m,n) ≠ (0,0)` with `θ^m (1-θ)^n ∈ tors`. Take norms.
`d = 2t-1` is odd and `g_{2t}(0) = 4`, so

- `N(θ) = (-1)^d g_{2t}(0) = -4`,
- `N(1-θ) = g_{2t}(1) = 1 + 4(2t-1) = 8t-3` (odd, `> 1` for `t ≥ 2`).

A torsion relation forces `4^m (8t-3)^n = ±1` in Q, but `8t-3`
is odd `>1` and coprime to 4, so `n = 0`, then `m = 0`.
**Hence `δ[θ] ≠ 0`: `[θ] ∉ B(K)`, for every t, exactly.**
Same for every conjugate `θ_j` (same norms) and for the
solution-side candidate: `[a]`, `a ≥ 3`, has
`δ[a] = (1-a) ∧ a ≠ 0` in `∧²(Q*/±1)` since `a, a-1 > 1` are
coprime (disjoint prime support), and `D(a) = 0` anyway (a real).

Numerics (confirming the temptation is real but inert — the
D-values are O(1) and nonzero, they just do not assemble into a
Bloch element; norms match the exact values):

```
t=3  d=5  N(theta)=-4.000 N(1-theta)=21.000  pairs=2  max|D|=1.004978 sumD=1.470115
t=4  d=7  N(theta)=-4.000 N(1-theta)=29.000  pairs=3  max|D|=0.999925 sumD=2.178067
t=5  d=9  N(theta)=-4.000 N(1-theta)=37.000  pairs=4  max|D|=0.976331 sumD=2.874918
t=12 d=23 N(theta)=-4.000 N(1-theta)=93.000  pairs=11 max|D|=1.014419 sumD=7.641436
t=17 d=33 N(theta)=-4.000 N(1-theta)=133.000 pairs=16 max|D|=1.011741 sumD=11.010166
t=18 d=35 N(theta)=-4.000 N(1-theta)=141.000 pairs=17 max|D|=1.014714 sumD=11.682699
t=19 d=37 N(theta)=-4.000 N(1-theta)=149.000 pairs=18 max|D|=1.014410 sumD=12.354963
8t-3 odd>1 at t=12,17,18,19: 93,133,141,149  all True
gcd(a,a-1)=1 for a=62..70: all 1
```

## Why no repair within the idea

1. **Cancellation combinations are the whole problem again.**
   Abstractly `B(K) ⊗ Q ≅ K3(O_K) ⊗ Q` has rank `t-1`, so Bloch
   elements exist — but producing explicit ones (solving
   `Σ n_i (1-z_i) ∧ z_i = 0` over cross-ratios in a degree
   `2t-1` field, then proving the regulator covolume relation)
   is at least as hard as the unit/class-group computations
   already owed, with no known algorithm at degree 23–37 that
   beats them. The canonical free candidates are exactly the
   ones killed above.
2. **Wrong K-group / wrong L-value, even if produced.** δ_class
   and the missing span vector live at s=1 / in `Cl(K)` and in
   2-Selmer Galois cohomology `H¹` — discrete, mod-2 data.
   Borel K3 sees `ζ_K(2)`, an archimedean real covolume. There
   is no functorial map from the dilog regulator lattice to
   `J(Q)/2J(Q)` or to the Selmer kernel, and "reduce the
   regulator mod 2" is meaningless for a real lattice. A perfect
   ζ_K(2) certificate pays δ_paid = 0 and adds no span vector.
3. **Lean/LTS cost is maximal, payoff nil.** Mathlib has no
   Bloch group, no Borel regulator, no dilogarithm regulator
   theory; formalising even the statement is a research project
   strictly larger than the Coleman/Poitou theory fields owed.

## Verdict

**KILLED.** Exact norm argument: the only free Bloch candidates
(`[θ]`, its conjugates, `[a]`) fail `δ = 0` for every `t ≥ 2`;
general Bloch elements are as hard to produce as the existing
owed computations and, via Borel, certify `ζ_K(2)` — which does
not touch δ_class, the Selmer span gap, or cond2. Do not
re-propose Bloch-group / dilog-regulator / scissors-congruence /
Dehn-invariant variants for H2 without a stated map from K3 to
the 2-Selmer kernel (none is known).

RESULT moonshot90 bloch_dilog=1 delta_theta_nonzero_all_t=1 D_theta_O1=1 zetaK2_pays_delta=0 verdict=KILLED closes=0

## Friction footer

- Friction: first candidates checked (motivic integration /
  Denef–Loeser, tropical/Berkovich, quadratic Chabauty) were
  already in theories2/theories; caught only by grepping before
  writing. Rule already in agents.md spirit: grep the exact
  mechanism name across theories + theories2 + swarm117
  moonshots *before* steelmanning — it worked here, keep it.
- Friction: "K3" grep is polluted by K3 surfaces and crack30;
  disambiguate K-theory vs surfaces in future briefs.
- No Lean/GHA/git run, per brief; only this file written.
