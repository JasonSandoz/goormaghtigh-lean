# swarm128 moonshot211 (swarm117 series) — Nevanlinna–Pick interpolation / Schur algorithm (Pick-matrix PSD) for the missing generator

One NEW moonshot, cheap exact test run, verdict **KILLED**. No Lean/GHA/git.
A killed moonshot is not progress: H2 OPEN, C19 span 5/6 gap 1
(`φ=c5+c6`), t12 span 5/7 gap 2, closes=0, δ_paid unchanged.

Distinctness: title written first, before the test. Grep over
`drafts/swarm117_moonshot*.md` (≤210 at title time; 212 =
Chebyshev bias / Rubinstein–Sarnak landed in parallel, unrelated)
plus `drafts/theories{,2}/t*.md` (B1–B50 territory) for
`Nevanlinna|Pick matrix|Pick interpolation|Schur algorithm|Schur
function` = 0 hits outside this file. Closest neighbours, different
mechanisms: moonshot40 (entropic OT / Sinkhorn couplings — transport
plan, no analyticity, no PSD interpolation criterion), moonshot95
(permanent / Birkhoff–von Neumann — counting matchings), moonshot185
(Combinatorial Nullstellenssatz — polynomial coefficient extraction
over a field, no disc / bounded-analytic constraint). This lane is
classical Nevanlinna–Pick: given points `z_i` in the unit disc and
targets `w_i`, a Schur function (`f` holomorphic, `|f|≤1`)
interpolating `f(z_i)=w_i` exists iff the Pick matrix
`P_ij=(1−w_i·conj(w_j))/(1−z_i·conj(z_j))` is PSD; the Schur
algorithm / Nevanlinna parametrization then describes all
interpolants and the possible values at a new point (a disc).

## The idea

Embed candidates `x` in the Mumford box as disc points `z_x`
(e.g. normalised screen/coefficient data), set target
`w_x=(−1)^{φ(x)}` (known span `φ=0 ↦ +1`, missing coset `φ=1 ↦ −1`,
C19-shaped), or a scaled version `w_x=r·(−1)^{φ(x)}`, `r<1`.
Hope: Pick-PSD for the known points plus a candidate certifies a
bounded analytic `f` realising the missing label, the Schur
algorithm constructs it, and reading `f` at new points
predicts/forces a `φ=1` point — ideally one that is also
screen-good, i.e. the missing generator, with PSD as a
Lean-checkable certificate.

## Cheap test (run, exact fractions, `/tmp/m211.py`, EXIT:0)

Two-point core: known point `z_1=0, w_1=+1` (resp. `+r`), missing
point `z_2=a, w_2=−1` (resp. `−r`).

```
exact +-1, a=1/2:  P=[[0,2],[2,0]]  det=-4  eigenvalues +-2  not PSD
r=1/2, a=1/2:  P11=3/4 P22=1     P12=5/4  det=-13/16  not PSD
r=1/2, a=4/5:  P11=3/4 P22=25/12 P12=5/4  det=0       PSD (boundary)
r=1/2, a=9/10: P11=3/4 P22=75/19 P12=5/4  det=425/304 PSD
one known point z=0,w=r; value at a=1/2, real extremes (r+-a)/(1+-ra):
  r=1/2: f(1/2) in [0, 4/5]      r=1/4: f(1/2) in [-2/7, 2/3]
```

## Why killed (structural, three independent reasons)

1. **Exact labels are boundary values: no interpolant exists.**
   Encoding `φ` faithfully means `|w_i|=1` at interior points
   `z_i`. A Schur function with `|f(z_1)|=1` interior is constant
   (maximum modulus), so it cannot also take `−1`. Pick says the
   same exactly: `P=[[0,2],[2,0]]`, `det=−4`, indefinite. This is
   not a small-sample accident — any dataset containing both labels
   at interior points is non-interpolable, so the hoped-for
   certificate can never be issued for the actual C19/t12 label
   split. (Putting `z_i` on the boundary instead leaves Pick
   theory: `1−|z_i|²=0`, the criterion is undefined.)
2. **Scaling to `r<1` makes PSD an artefact of the arbitrary
   embedding.** With identical arithmetic labels `(+1/2,−1/2)`,
   PSD flips purely by moving the embedding point: indefinite at
   `a=1/2` (`det=−13/16`), singular at `a=4/5`, PSD at `a=9/10`
   (`det=425/304`). Nothing in the Mumford box / prime screens
   canonically fixes `z_x` or `r` — screen data are congruences
   and divisibility (`u∣f−v²`), not disc geometry — so a PSD
   verdict certifies a choice of embedding, not an arithmetic
   fact. Any embedding can be dilated to manufacture PSD, and
   contracted to destroy it.
3. **Even granted PSD, the interpolant neither forces the label
   nor names a generator.** Nevanlinna parametrization: values at
   a new point fill a disc of positive radius (unless Pick is
   singular, i.e. the answer was already pinned by the data).
   Exactly: one known point `f(0)=r` leaves `f(1/2)` ranging over
   `[0,4/5]` at `r=1/2` and `[−2/7,2/3]` at `r=1/4` (real slice) —
   sign of the "predicted" label depends on the arbitrary scale
   `r`, and `0` (no label at all) is always attainable in the
   first case. And `w` encodes only the `φ` label: screen-goodness,
   saturation and cond2 are never in the interpolation data, so
   even a perfect `φ=1` prediction is a missing-coset point, not
   a generator. The output `f` is a complex analytic function —
   no divisor, no `u∣f−v²`, nothing Lean-consumable toward span,
   saturation, Coleman, or δ_class. Pays 0.

Do not retry with Carathéodory–Fejér / Toeplitz-PSD variants
(same boundary-value obstruction, same embedding artefact), with
`H∞` / Sarason / commutant-lifting reformulations (same
interpolant, same non-uniqueness disc), with disc embeddings from
Coleman logs or `p`-adic discs (no canonical archimedean disc
geometry; label still boundary), or as a heuristic classifier
(a sign readout of an arbitrary embedding is a relabelled
nearest-neighbour rule with no theorem behind the arithmetic).

Salvage: none for H2.

`RESULT swarm128_moonshot211 theory=nevanlinna_pick_schur novel=1 exact_det=-4 scaled_det_a_half=-13/16 scaled_det_a_9_10=425/304 value_range_r_quarter=[-2/7,2/3] producer=0 verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Title-first + grep worked; 212 (Chebyshev bias) landed in
  parallel during the check — re-globbed `moonshot21*.md` before
  writing the body to confirm no collision.
- The trap is that scaled Pick-PSD is genuinely attainable
  (`det=425/304>0`), which looks like a certificate until one
  notices the same labels are indefinite at `a=1/2`: the
  embedding-flip pair is the whole kill, worth computing first.
- Neighbour care: 40/95/185 all involve PSD/counting/polynomial
  certificates; distinctness rests on bounded-analytic
  interpolation specifically, stated explicitly above.
