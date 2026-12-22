# swarm117 moonshot93 (retry) — Motivic cohomology H²_M(C_t, ℚ(2)) / indecomposable K₂(C_t) Beilinson regulator as saturation certificate

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write.
A killed moonshot is not progress: closes=0, δ_paid unchanged,
no span vector produced.

## Distinctness

Grep `motivic` over `theories-h2.md`, `drafts/theories/`,
`drafts/theories2/`, `drafts/swarm117_moonshot*.md` hits only:
Denef–Loeser motivic *integration* (theories2 t01 — a transfer
principle, not cohomology of C_t), "motivic weight 1" for L(J_t,s)
(theories2 t07), and moonshot90's friction note. Adjacent but
distinct, already staffed/killed: moonshot90 = K₃ of the *number
field* K_{2t} (Bloch group/dilogarithm, killed); tame symbol /
Weil reciprocity (theories t02 — the residue map, not a regulator
certificate); quadratic Chabauty / Chabauty–Kim depth-2 (already
in theories — see "collapse" below, which is part of the kill).
B1–B50 and swarm117 moonshots 1–92 contain no H²_M(C_t, ℚ(2)) /
indecomposable-K₂-of-the-curve item.

## Idea (steelmanned)

H2: `R_{2t}(a) = b²+b+1`, curve `C_t: X² = 4R_{2t}(y) − 3`
(`R_{2t}(y)=1+y+…+y^{2t−1}`), genus `g=t−1`, one point at ∞.
Hard slices (t12/t17/t18/C19) are short one orbit-span vector;
the bottleneck is certifying saturation of known generators /
paying δ_class, not a shortage of Coleman equations.

Motivic cohomology `H²_M(C_t, ℚ(2)) ≅ K₂(C_t)^{(2)}_ℚ`
(indecomposable part) carries a Beilinson regulator to Deligne
cohomology and a p-adic (syntomic/Coleman) regulator: a symbol
`ξ={f,g}`, `f,g∈ℚ(C_t)*`, with all tame symbols trivial, gives a
double Coleman integral `∫ log f · dlog g`, a locally analytic
function on `C_t(ℚ_p)` *outside* the span of abelian Coleman
integrals. Steelman: (a) one extra independent function for the
gap-1 slices; (b) wilder, the regulator covolume of
`H²_M(C_t,ℚ(2))` is Beilinson-conjecturally `~L(J_t,2)`-shaped,
so an explicit ξ plus regulator pairing against the missing
generator could certify saturation the way a unit regulator
certifies a unit lattice — paying δ_class without Selmer/Poitou.

## Cheap test (exact, decisive for the canonical candidates)

Tame symbol `∂_P{f,g} = (−1)^{v_P(f)v_P(g)} f^{v_P(g)} g^{−v_P(f)}|_P`;
ξ ∈ K₂(C_t) needs `∂_P ξ = 1` at every P. Known points
`P±=(X=±1,y=0)`; `v_∞(y)=−2`, `v_∞(X)=−(2t−1)`;
`div(y)=P₊+P₋−2∞`.

1. **The symbol that works is Steinberg-trivial.** `{y,1−y}`:
   tame symbol 1 at P± (g=1 there), 1 at the `y=1` points
   (∂=y=1), 1 at ∞ (`(y/(1−y))^{−2}→1`). But `{y,1−y}=0` in
   K₂ of the function field by the Steinberg relation. Regulator
   identically zero; buys nothing. (Its uncorrected cousin
   `{y,y−1}` has ∂=−1 at P± only, and the unique constant
   correction `{−1,y}` lands exactly on the Steinberg symbol.)
2. **The natural non-Steinberg symbol is tame-obstructed.**
   `ξ={y,(X−1)/(X+1)}`: zeros/poles of `(X−1)/(X+1)` at `X=±1`
   force `R_{2t}(y)=1`, i.e. `y·S(y)=0`,
   `S(y)=1+y+…+y^{2t−2}`. At `Q_j=(1,ζ_j)`, `ζ_j` a root of S:
   `∂_{Q_j}ξ = y(Q_j) = ζ_j ≠ 1`; at `(−1,ζ_j)`: `ζ_j^{−1}`;
   at P±: `−1`; at ∞: `1`. For t≥3, S has ≥2 distinct roots
   (checked t=17: deg S=32, S(0)=1, gcd(S,S′)=1 — python3/sympy,
   EXIT:0), so no single-constant correction `{c,X−1}` (tame
   value `c` at every Q_j) can kill all `ζ_j` at once. Same
   obstruction for `{y,X−1}` (∂_{Q_j}=ζ_j, ∂_{P±}=−1/2, ∂_∞=4;
   product 1 ✓ Weil reciprocity sanity check).
3. **Even a genuine ξ gives no equation on C_t(ℚ).** Pullback of
   ξ to a rational point lands in `K₂(ℚ)⊗ℚ`; its p-adic regulator
   is an unconstrained p-adic dilog-type value, not 0. Vanishing
   on rational points requires *relative* motivic cohomology with
   Bloch–Kato Selmer conditions at all bad primes — i.e. exactly
   quadratic Chabauty / Chabauty–Kim depth-2, already staffed in
   theories, not a new cheap certificate. The repair collapses
   to the existing machine.
4. **Bottleneck mismatch.** At t17, g=16 against kerDim 5: abelian
   Coleman equations are already in surplus; the gap-1 is
   generator/saturation certification. An extra locally analytic
   function does not certify saturation, and the covolume route
   (b) needs the Beilinson conjecture for J_t (rank of
   indecomposable K₂(C_t) is not known unconditionally for these
   Jacobians) — not Lean-certifiable, and δ_class is a
   class-group quantity of K_{2t}, not an L(J_t,2) quantity.

## Verdict

RESULT moonshot93 motivic_H2M_K2curve=1 steinberg_trivial=1 tame_zeta_obstruction=1 vanishing_on_rational_points=0 collapses_to_quadratic_chabauty=1 verdict=KILLED closes=0

What would revive it: an explicit indecomposable ξ∈K₂(C_t) with
provably trivial tame symbols *and* a relative/Selmer vanishing
theorem cheaper than quadratic Chabauty — neither is on the
shelf; (2) shows the canonical symbols fail at the first gate.

## Friction footer

- Friction: prior moonshot93 timed out unwritten; this retry
  wrote the skeleton file first, then filled it. Cost was one
  grep round for distinctness (motivic-integration and K₃ hits
  are false friends) plus hand tame-symbol arithmetic.
- Rule applied: write-first-then-fill for moonshot lanes;
  grep the candidate keyword before steelmanning, since
  "motivic" alone collides with Denef–Loeser (t01).
