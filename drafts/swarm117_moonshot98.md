# swarm119 lane5 moonshot98 (retry) — Morse theory / Witten deformation of the Néron–Tate height on J_t(R)

Status: **KILLED** (cheap structural test below). No Lean/GHA/git.
Ceilings whole: H2 OPEN, delta_paid=0, closes=0, GRH labels whole;
nothing here moves span/saturation/Coleman/delta.

## The moonshot

Target: the C19 missing span vector (span 5/6, missing functional
c5+c6=1, per `drafts/swarm116_moonshot_ledger.md`), and by analogy
any gap-1 slice. Idea: put a Morse function on the real Jacobian
J_t(R) — e.g. a periodised Néron–Tate height, or the Witten-deformed
de Rham complex d_s = e^{-s h} d e^{s h} — and use Morse
inequalities / gradient flow from the known orbit divisors to force
an extra critical point, whose rounding to the Mordell–Weil lattice
would be the missing generator. Supersymmetric-QM packaging: the
Witten Laplacian's low spectrum localises at critical points as
s→∞, allegedly "finding" the extra class the way instantons find
extra vacua.

## Distinctness

- Grep of `drafts/*.md` for `morse|gradient flow`: **0 hits**.
  `witten` hits only moonshot25's Witten *genus* / TMF (chromatic
  invariant), a different object from Witten *deformation* / Morse
  theory; no overlap in mechanism or output.
- Not B1–B50 / theories2 (tropical/Berkovich, Mahler-measure height
  floor H20.5, Cassels–Tate, quadratic Chabauty all already staffed
  and avoided here), and not swarm117 moonshots 1–97 by title scan:
  nearest neighbours are 36 (persistent homology of the orbit cloud —
  topology of a point cloud, not of J(R)), 43 (lattice CVP — see kill
  step 3), 66 (score-based diffusion sampling — stochastic, not
  deterministic gradient flow / Morse inequalities), 40 (optimal
  transport barycentres). None uses critical-point forcing on J(R).

## Cheap test (run, exact/numeric, seed 98)

Model the height as h(x)=xᵀAx, A SPD 6×6 (C19 kerDim=6), known span
= {w·x=0} for w=c5+c6, start x0=(1,0,1,0,1,-1) in-span. Gradient
flow x(t)=exp(-2At)x0 sampled at 2001 points t∈[0,2]:

```
A_eigs [ 1.0491  6.1484 11.0173 25.7664 45.1325 70.8863]
critical_points: solve Ax=0 -> [0. 0. 0. 0. 0. 0.] unique (det=5858379.0)
w.x(t) range over flow: -0.090747 0.038354   w.x(0)=0, w.x(inf)->0
closest approach to any odd-w lattice point along flow: dist=0.969464
g_C19=18 sum_Betti(T^18)=262144  height critical points per component=1
RESULT moonshot98 morse_witten_height_flow killed=1
  reason=unique_minimum+continuum_no_exact_lattice_hit+rounding_is_CVP_moonshot43
```

## Why it is killed (structural, not seed-dependent)

1. **Category error.** The Néron–Tate height is a quadratic form on
   J(Q)⊗R; it does not descend to a function on the compact torus
   J(R) (not Λ-periodic). Any genuinely periodic Morse function on
   J(R) is an analytic choice with no arithmetic content: its
   critical points are real-analytic data, while the missing vector
   is a 2-primary Selmer / F2-coordinate fact (c5+c6=1). Morse
   inequalities on T^18 (Σ Betti = 2^18 = 262144) count critical
   points of that chosen function, not rational divisor classes.
2. **No forced extra critical point.** Where the height *is*
   defined (MW⊗R), it is SPD quadratic: exactly one critical point
   (the origin), confirmed above. Gradient flow contracts the known
   span toward 0; w·x(t) wanders through a continuum of small real
   values (range above) and returns to 0 — it never selects an
   exact lattice point with w·x odd (closest approach 0.97 in the
   model, and generically the flow curve misses the countable
   lattice entirely after t=0).
3. **The only salvage is already staffed.** Rounding a flow point to
   the nearest lattice point with w·x odd is closest-vector /
   lattice sieving in the height lattice — moonshot43 verbatim.
   Witten localisation as s→∞ likewise only recovers the de Rham
   cohomology of the torus (exterior algebra, known a priori), with
   no map to H¹(G_Q, J[2]) / the Selmer kernel.

Verdict: **killed as producer and as certificate**; do not re-staff
as Morse/Witten/gradient-flow/SUSY-QM on J_t(R). A live relative
would need a periodic function canonically attached to the
2-descent itself — none is known to this lane, and that absence is
the kill, not a gap to price.

## Friction

- Stub-first rule worked: file existed before the distinctness scan,
  so the retry could not silently vanish.
- First candidates (tropical/Berkovich, Mahler measure) were already
  staffed (theories2 t01 N07; H20.5) and only caught by grepping all
  of `drafts/*.md`, not just moonshot titles — title scan alone
  would have duplicated them. Rule candidate: distinctness grep must
  cover theories/landscape files, not only `swarm117_moonshot*.md`.
- The numeric model is schematic (F2 coords vs real embedding); the
  kill rests on steps 1–3, with numerics as illustration only —
  flagged so nobody quotes the 0.97 as a bound on C19.
