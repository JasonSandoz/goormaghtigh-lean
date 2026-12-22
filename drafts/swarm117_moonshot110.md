# swarm119 moonshot110 (swarm117 series) — Hitchin / KP–Lax integrable flow (isospectral deformation) for the missing generator

Status: **KILLED (cheap test, exact enumeration, no Lean/GHA/git).**
H2 remains OPEN; this pays nothing toward span, saturation, cond2,
Coleman, or delta_class. closes=0.

## The moonshot

The Mumford representation `(u, v)`, `v^2 ≡ f_t (mod u)`, `deg u ≤ g`,
is not just bookkeeping: it comes from integrable systems. For a
hyperelliptic curve `C_t`, the Jacobian `J_t` is (a component of) an
isospectral manifold of a Lax matrix `L` whose spectral curve
`det(L − yI) = 0` is `C_t` itself; equivalently `J_t` is a Hitchin
fibre over the Hitchin base point given by the coefficients of `f_t`.
The KP hierarchy flows on `J_t` linearise under the Abel map, and in
Mumford coordinates they are explicit polynomial ODEs. Proposal: start
the flow at a known orbit divisor on a gap-1 slice (t17 span 4/5,
t18 10/11, C19 5/6), integrate a KP/Lax flow (or read the missing
coset off spectral / action–angle data), and land on a divisor in the
missing coset of `Selmer / known-span ≅ F2` — producing the missing
generator by dynamics instead of box search.

Distinctness: `grep -rli` over `drafts/swarm117_moonshot*.md`,
`drafts/theories/`, `drafts/theories2/`, `theories-h2.md` returns
**0 hits** for each of: `hitchin`, `integrable system`,
`kp hierarchy`, `lax pair`, `lax matrix`, `baker-akhiezer`,
`isospectral`, `spectral curve` (checked this lane; bare `lax`
hits are all "relaxation"). Nearest neighbours are different
mechanisms: moonshot78 (differential Galois / Picard–Fuchs —
monodromy as parameters vary), moonshot52 (Fourier–Mukai / spherical
twists on `D^b(J_t)`), moonshot87 (mirror symmetry / SYZ dual
fibration), moonshot98 (Morse theory of the Néron–Tate height),
moonshot46 (Okounkov body / SAGBI semigroup). None flows a divisor
along `J_t` by an integrable hierarchy. Not in B1–B50 as far as the
theories/theories2 titles and grep show.

## Cheap kill test (run this lane, pure python3, <0.1s)

The one structural fact everything rests on: **KP flows on `J_t` are
translations.** Linearisation under the Abel map means each flow is
`D ↦ D + s·U` for a fixed direction `U` (a constant vector field on
the abelian variety); that is the defining miracle of integrable
systems, and here it is fatal. Finite model of exactly the question
asked: known span `S = ker φ`, codimension 1 in `F2^k`
(`k = kerDim`: t17 `k=5`, C19 `k=6`, t18 `k=11`), flow from `0` in
direction `v`, reachable set `{0, v}` (integer time mod 2; continuous
time is handled structurally below). Enumerate all directions:

```
t17 k=5  directions=32   hit_missing=16   hit_implies_v_itself_missing_generator=16   hit_without_witness=0
C19 k=6  directions=64   hit_missing=32   hit_implies_v_itself_missing_generator=32   hit_without_witness=0
t18 k=11 directions=2048 hit_missing=1024 hit_implies_v_itself_missing_generator=1024 hit_without_witness=0
k=5  halving_preimages=32
k=6  halving_preimages=64
k=11 halving_preimages=2048
RESULT moonshot110 hitchin_kp_lax_flow verdict=killed hit_without_witness=0
```

Reading: a translation flow reaches the missing coset **iff the flow
direction `v` already lies in the missing coset** — i.e. iff you
already hold a missing generator to define the flow with.
`hit_without_witness=0` at every slice size: the flow transports a
witness, it cannot create one. Starting inside the known span and
flowing along any direction the known data can name stays in the
span; flowing along any other direction is circular.

## Structural kills (independent of the enumeration)

1. **Canonical KP directions are tangent vectors, not points.** The
   hierarchy's directions are determined by the local parameter at
   infinity and live in `Lie(J_t) ≅ H^0(C_t, ω)^*`, dimension `g`.
   There is no canonical map `Lie(J_t) → J_t(Q)/2J_t(Q)` or into the
   Selmer quotient: turning a direction into an `F2` coset requires
   a period-lattice / exponential choice plus a halving (2-division)
   choice, whose ambiguity is `J_t[2]` (dimension `2g` over `F2` —
   the finite model above, with `2^k` preimages, *understates* it).
   Choosing the right halving is precisely the missing information;
   this route re-imports the halving fork the orbit-divisor route
   already had to bypass at t15, in a worse form. Continuous time
   `s ∈ R` or `s ∈ Q_p` does not help: a rational Selmer point needs
   the endpoint defined over `Q` with the right 2-division class,
   and imposing that is the original arithmetic problem, not an ODE
   initial-value problem.
2. **Spectral invariants label the fibre, not the point.** By
   construction the flow is isospectral: the spectral curve, the
   Hitchin-base coordinates, and all Casimirs are the coefficients
   of `f_t` — the input data, identical for both cosets, since both
   cosets are points of the same `J_t` over the same Hitchin base
   point. Action variables are known and coset-blind; angle
   variables are the point of `J_t`, i.e. the unknown. No spectral
   invariant can distinguish the missing coset, and delta_class /
   class-group arithmetic is invisible to the Lax matrix for the
   same reason.
3. **Dimension equivalence, no equations saved.** There are `g`
   independent KP times and `dim J_t = g`; specifying a flow endpoint
   is specifying a point of `J_t`, i.e. solving inverse Abel–Jacobi,
   i.e. producing a Mumford representative — the original search.
   Integrating the Mumford-coordinate ODE exactly to a rational
   endpoint is a polynomial system of the same size as the box
   system, and any endpoint found still needs the same exact
   certificate check as a box candidate. Nothing is quotiented away.

## Verdict

**KILLED.** Integrable flow on `J_t` is translation, so it reaches
the missing coset only from a direction that already is a missing
generator (`hit_without_witness=0`); its canonical directions are
tangent vectors whose conversion to an `F2` coset is the halving
problem; and its spectral invariants are the coefficients of `f_t`,
blind to cosets by construction. Do not spend a slot on KP/Lax/
Hitchin dynamics, Baker–Akhiezer reconstruction, or action–angle
coordinates for the missing generator. (A flow on a *compactified*
Jacobian of a singular spectral curve, or a non-translation
deformation that changes `C_t` itself, would be a different
moonshot needing its own brief — it would also leave the fixed
slice, so it would not directly produce a generator on t17/t18/C19.)

## Friction footer

- Friction: the cheap test is a quotient-level finite model of the
  translation structure, not a numerical integration of the KP ODE
  on the actual `C_t` (no `f_t` was pinned in this lane). The kill
  rests on the standard theorem that KP flows linearise to
  translations on `J_t`, cited from memory, not from a repo source;
  that is safe for a kill (if flows did not linearise, the proposal
  would lose its only mechanism), but a *live* verdict would have
  needed the theorem pinned and `f_t` in hand. Rule: structural
  kills may cite the defining theorem of the proposed mechanism
  from memory when the kill is "the mechanism working as advertised
  is already insufficient"; state that dependence in-file (done).
- Friction: `kerDim` values (t17=5, C19=6, t18=11) taken from the
  STATUS/memory headline, not re-derived; the enumeration verdict
  (`hit_without_witness=0`) holds for every `k ≥ 1`, so data error
  cannot rescue the moonshot.
- No Lean/GHA/git run, per brief. Stub was written first, then
  filled after the test.
