# Wall 1 reconstruction — fake vs true 2-Selmer for C_t

Date: 2026-12-19. Swarm research draft, disjoint scope (this file
only). No Lean run, no push, leave uncommitted. Main agent owns
integration into STATUS.md / OBLIGATIONS.md / agents.md.

## 0. Status of every definition below

**Nothing in §§2–6 is defined in this repo.** The repo at the
current head contains no fake 2-Selmer group, no map `psi`, no
`ker psi`, no `Cl_K[2]` computation, and no C7/C13/C19 Selmer
matrices or generators (audit: `drafts/branchB_wall1.md`, cited not
redone). What the repo does contain:

- `g2t` and two algebraic identities (square-closure, universal
  half-integer unit), with a header claim
  `dim(unit Selmer) ≤ t - 2 = g - 1`
  (`ct_uniform_unit_selmer.lean:9-18,24-26,55-65`). The identities
  are proved; the dimension claim is a header assertion whose
  Selmer-side definitions are not in the file.
- Exact-3 at `p = 2`: `#C_t(F_2) = 3`, disks `{∞, (0,0), (0,-1)}`
  (`ct_padic2_chabauty_exact3.lean:14-26`;
  `drafts/finite_curves_skeleton.lean.txt:73-83`).
- The labelled interface that the Selmer computation must fill:
  `CurveHypotheses.selmer_dim`, `selmer_dim_le : selmer_dim ≤ t - 3`,
  `rank_le_selmer`, `rank_ge_one`
  (`drafts/finite_curves_skeleton.lean.txt:66-83`), and for C7
  `C7SelmerCert.selmer_dim_eq_of_class : classNumber = 1 →
  selmerDim = 1` (`h2_c7_certs.lean:245-269`).

Everything else below is **reconstruction** from the standard
explicit 2-descent literature, specialised to this curve family,
plus a proposed definition of `psi` chosen so that the brief
formula `dim Sel = fake + dim ker psi` is true by construction.
Where the brief's usage could differ from the reconstruction, the
alternative is stated and flagged. Do not quote any dimension
below as a repo fact.

Literature anchors (standard, not repo-verified):

- Schaefer, *2-descent on the Jacobians of hyperelliptic curves*,
  J. Number Theory 51 (1995): odd-degree model, `J(Q)/2J(Q)`
  injects into `ker(N : L*/L*2 → Q*/Q*2)`, `L = Q[T]/(f)`, and
  this kernel is `H^1(G_Q, J[2])`; Selmer computed inside
  `L*/L*2` by local conditions. Surveyed in Poonen,
  *Computational aspects of curves of genus at least 2*:
  https://math.mit.edu/~poonen/papers/ants2.pdf
- Poonen–Schaefer (1997), even-degree case: the `(x - T)` map can
  fail to be injective/surjective onto the cohomology group; this
  is the original "fake descent" terminology. Bruin–Poonen–Stoll
  summarise: odd degree = true descent, even degree = fake
  descent: https://www.mathe2.uni-bayreuth.de/stoll/papers/genus3.pdf
- Bruin–Stoll, *Two-cover descent on hyperelliptic curves*:
  "fake 2-Selmer set" = finite subset of `L*/L*2` (or
  `L*/(Q* L*2)`, parity-dependent) containing the image of
  `C(Q)`, computed from class and unit groups of the summands
  of `L`: https://archive.org/download/arxiv-0803.2052/0803.2052.pdf
- Stoll, *Implementing 2-descent for Jacobians of hyperelliptic
  curves*, Acta Arith. 98 (2001): exact sequence
  `0 → J(Q)/2J(Q) → Sel^(2) → Sha[2] → 0` and
  `rank + dim J(Q)[2] + dim Sha[2] = dim Sel^(2)`:
  https://www.impan.pl/shop/en/publication/transaction/download/product/83397
- Stoll–van Luijk, *Explicit Selmer groups for cyclic covers of
  P^1*, Acta Arith. 159 (2013): Selmer as local-condition kernel
  in `H^1`, fake Selmer terminology for cyclic covers:
  https://www.impan.pl/shop/publication/transaction/download/product/82336
- Schaefer, *Class groups and Selmer groups*, J. Number Theory 56
  (1996): class-group-related group and Selmer group embedded in
  one cohomology group, intersection computed locally; 2-part of
  class groups of subfields controls the difference:
  https://arxiv.org/pdf/1507.08324

**Terminology warning.** In the literature "fake" primarily marks
the even-degree defect of the `(x - T)` map. Our curve (below)
has an odd-degree model, so literature-fake does not apply. The
brief's "fake" must therefore mean something computational:
a Selmer group computed inside an ambient group that ignores
`Cl_K[2]` (units or S-units only). That is the reconstruction
adopted here. If the external source instead used an even-degree
model (e.g. `X^2 = f(y)` with `deg f = 2t` after a shift), its
fake dims are not comparable to anything below until the model
is imported. This is normalisation question N0 in §7.

## 1. The curve, the descent field, D0 [reconstruction, elementary]

`C_t : x^2 + x + 1 = R_{2t}(y)`, `R_{2t}(y) = 1 + y + … + y^(2t-1)`.
With `X = 2x + 1`:

    X^2 = 4 R_{2t}(y) - 3 = f_t(y) := 1 + 4y + 4y^2 + … + 4y^(2t-1).

So `C_t` is hyperelliptic `X^2 = f_t(y)`, `deg f_t = 2t - 1` odd,
genus `g = t - 1`, one rational Weierstrass point at infinity.
Known rational points: `(x, y) = (0, 0), (-1, 0)`, i.e.
`(X, y) = (1, 0), (-1, 0)`, plus infinity. (Repo point-count and
disk conventions use both `(x, y)` and `(y, x)` order; see
`h2_c7_certs.lean` header and Exact-3 file. Pin the order in any
imported data.)

Descent algebra: `L = Q[y]/(f_t)`. The repo polynomial is
`g2t t z = z^(2t-1) + 4 * sum_{i<2t-1} z^i`
(`ct_uniform_unit_selmer.lean:24-26`), and

    f_t(y) = y^(2t-1) * g2t t (1/y),

so roots of `f_t` are reciprocals of roots of `g2t`. If `g2t` is
irreducible over Q (not in repo for any t; an import item, §8),
then `L` is a field and

    K := Q[z]/(g2t t z)  ≅  L,   z ↦ 1/y-root,   deg K = 2t - 1.

Write `θ` for the class of `y` in `L` (a root of `f_t`) and `z`
for the class of `z` in `K`, so `θ = 1/z` under the isomorphism.
`N_{K/Q}(z) = -4` (constant term of monic `g2t` is 4, degree
odd), `N_{K/Q}(-z) = 4 ≡ 1 mod Q*2`.

Descent map (Schaefer, odd degree): `δ : J(Q)/2J(Q) → K*/K*2`,
on a divisor class represented away from infinity by
`prod (y(P_i) - θ)`, landing in `ker(N : K*/K*2 → Q*/Q*2)`,
and `δ` is the Kummer coboundary under
`H^1(G_Q, J[2]) ≅ ker N`.

**D0 anchor.** `D0 = [(0,0) - ∞]` (skeleton convention,
`finite_curves_skeleton.lean.txt:69-72`) has `y = 0`, so

    δ(D0) = (0 - θ) = -θ = -1/z ≡ -z   in K*/K*2

(since `-1/z = -z · (1/z^2)`). Norm check: `N(-z) = 4`, a square,
as required. This is the single most useful normalisation anchor:
**whatever pipeline produced fake dims 3/6 must send D0 to the
class of `-z`, and that class must be a nonzero element of its
fake Selmer group** (assuming `D0` non-torsion, itself a labelled
field, not a repo proof). Note `-z` is not a unit
(`N(-z) = 4`); the ideal `(z)` has norm 4, so `(z) = P^2` or
`P·P'` for prime(s) above 2, and `-z` is an S-unit for any `S`
containing 2 only after dividing by a square of a generator of
that ideal — which exists iff that ideal is principal. This is
exactly where unit-ambient vs S-unit-ambient vs `K(S,2)`-ambient
normalisations diverge (§3), and where the repo square-closure
identity at 2 (`ct_uniform_unit_selmer.lean:55`) is meant to bite.

Other anchor elements: `-3 - z` has norm 1 when `g2t t (-3) = 1`
(verified in repo only for t = 7: `g14(-3) = 1`,
`h2_c7_certs.lean` Layer 1), hence is a unit where that holds;
the universal half-integer unit `v_t`
(`ct_uniform_unit_selmer.lean:65`) is a unit of `O_K` not in
`Z[z]`, for every t, by the proved identity — modulo the
integrality interpretation in the file header, which is not
itself formalised (no `O_K` in the file).

## 2. True 2-Selmer group [reconstruction, standard]

    Sel := Sel^(2)(J/Q) = { α ∈ ker(N : K*/K*2 → Q*/Q*2) :
             α_v ∈ Im(δ_v : J(Q_v)/2J(Q_v) → K_v*/K_v*2)
             for all places v },

where `K_v = K ⊗ Q_v` (étale algebra over `Q_v`) and `δ_v` is
the local descent map. Exact sequence and dimension formula
(Stoll 2001, eq. (1.1) in the survey form):

    0 → J(Q)/2J(Q) → Sel → Sha(J/Q)[2] → 0,
    dim Sel = rank J(Q) + dim J(Q)[2] + dim Sha[2].        (2.1)

Torsion term: rational 2-torsion on an odd-degree hyperelliptic
Jacobian corresponds to Galois-stable even-cardinality subsets
of the Weierstrass points (roots of `f_t`, plus infinity). If
`f_t` is irreducible of degree `2t - 1 ≥ 13`, there is no
nontrivial stable subset, so `J(Q)[2] = 0` and

    dim Sel = rank + dim Sha[2],   rank ≤ dim Sel,          (2.2)

with equality iff `Sha[2] = 0`. Irreducibility is an import item;
without it `dim J(Q)[2]` must be computed from the factorisation
type of `f_t` and subtracted before any rank conclusion.
Skeleton fields `rank_ge_one`, `rank_le_selmer` presuppose (2.2)
plus `D0` non-torsion; neither is discharged in repo.

Exact-3 threshold: the p=2 multi-differential Chabauty core
needs `rank ≤ g - 2 = t - 3` (skeleton `selmer_dim_le`), i.e.
by (2.2) it suffices that

    dim Sel ≤ t - 3.                                        (2.3)

t = 7: `dim Sel ≤ 4`; t = 13: `≤ 10`; t = 19: `≤ 16`.
The repo uniform unit bound `≤ g - 1 = t - 2` is one dimension
short of (2.3) for every t; the missing dimension is the
per-curve content (skeleton comment, lines 78-80).

## 3. Ambient groups: units, S-units, K(S,2) [reconstruction]

Let `S` be a finite set of places of Q containing infinity, 2,
and every prime of bad reduction of `C_t` (odd primes dividing
`disc(f_t)`; equivalently dividing `disc(g2t)` up to powers of
2 — the exact bad set is an import item, §8). Let `S_K` be the
primes of K above finite places in S. Three ambient groups, in
increasing order:

1. **Unit ambient** `U := O_K^*/O_K^*2`.
2. **S-unit ambient** `U_S := O_{K,S}^*/O_{K,S}^*2`, where
   `O_{K,S}` is the ring of S-integers.
3. **Full ambient**
   `K(S,2) := { α ∈ K*/K*2 : v_P(α) even for all P ∉ S_K }`.

Standard exact sequence (class field theory / Kummer):

    1 → U_S → K(S,2) → Cl_S(K)[2] → 1,                      (3.1)

where `Cl_S(K) = Cl_K / <classes of P ∈ S_K>` is the S-class
group, and the last map sends `α` with `(α) = I^2 · a`,
`a` an S-ideal, to the class of `I`. In particular
`K(S,2) = U_S` iff `Cl_S(K)[2] = 0`, and `Cl_K[2] = 0` is
sufficient but **not necessary**: S-prime classes can kill
2-torsion in the quotient. Any brief claim of the form
"ker psi = 0 iff Cl_K[2] = 0" is therefore false at this level
of generality; see §4.

Dimension formulas (Dirichlet S-unit theorem). Write
`(r1, r2)` for the signature of K, `r1 + 2 r2 = 2t - 1`.
`μ_K = {±1}` (degree odd, so `i ∉ K`, `-1` is not a square in K):

    dim U   = r1 + r2,                                      (3.2)
    dim U_S = r1 + r2 + |S_K|,                              (3.3)
    dim K(S,2) = r1 + r2 + |S_K| + dim Cl_S(K)[2].          (3.4)

(3.2): unit rank `r1 + r2 - 1`, plus 1 for `-1` mod squares.
(3.3): S-unit rank adds `|S_K|`. Signature is not in repo for
any t. The repo header bound `dim(unit Selmer) ≤ g - 1 = t - 2`
is consistent with signature `(r1, r2) = (1, t - 1)`: then
`dim U = t`, the norm condition `N α ∈ Q*2` cuts at least one
dimension (norm of `-1` is `-1`, non-square, so the norm map
on `U` is onto `Q*/Q*2` at least at the sign), and the universal
unit `v_t` supplies one further relation, giving `≤ t - 2`.
**Flag:** signature `(1, t-1)`, i.e. `g2t` has exactly one real
root, is reconstruction, not repo content; it must be certified
per t (Sturm / root isolation) on import. If `r1 > 1`, every
dimension count below shifts by `(r1 - 1)/2` and the uniform
bound argument needs redoing.

Norm condition: `N : K*/K*2 → Q*/Q*2`; on the ambient groups
the image lies in `Q(S,2) = < -1, p ∈ S finite >`, of dimension
`|S_fin| + 1`. Kernel dimensions are ambient dimension minus
rank of the norm matrix (§8); no closed form without the
splitting data.

## 4. Fake Selmer and psi [reconstruction, proposed definitions]

**Proposed definition.** The fake 2-Selmer group is the true
Selmer group computed inside the S-unit ambient, i.e. pretending
`Cl_S(K)[2] = 0`:

    Sel_fake := { α ∈ U_S : N α ∈ Q*2,
                  α_v ∈ Im δ_v for all v ∈ S }.           (4.1)

Local conditions at `v ∉ S` are automatic for `α ∈ U_S`
(valuations even outside `S_K`, good reduction, unramified
condition), which is why only `v ∈ S` appear. There is a natural
inclusion `Sel_fake ⊆ Sel` (identify `U_S ⊆ K(S,2)`; an element
of `Sel` lies in `K(S,2)` because local conditions outside S
force even valuations). The quotient injects into `Cl_S(K)[2]`
by (3.1).

**Proposed psi.** For `c ∈ Cl_S(K)[2]`, choose a lift
`α ∈ K(S,2)` with `N α ∈ Q*2` (possible iff `c` is in the
image of the norm-kernel part of (3.1); otherwise `c` cannot
contribute to Sel at all). The local obstructions
`α_v mod Im δ_v ∈ ker(N_v)/Im δ_v`, `v ∈ S`, depend on the lift
only modulo local images of norm-kernel S-units. Define

    ψ : Cl_S(K)[2]  ⇢  ⊕_{v∈S} ker(N_v) / (Im δ_v + loc_v(U_S ∩ ker N))

as this obstruction assignment (a genuine homomorphism once the
norm-kernel domain restriction and the quotient are made
precise; both are part of the reconstruction, not repo content).
Then by construction

    Sel / Sel_fake ≅ ker ψ,
    dim Sel = dim Sel_fake + dim ker ψ,                    (4.2)
    ker ψ ⊆ Cl_S(K)[2],  a quotient of Cl_K[2].            (4.3)

Consequences and corrections to brief-shaped claims:

- `ker ψ = 0` is **strictly weaker** than `Cl_K[2] = 0` in two
  independent ways: `Cl_S[2]` can vanish while `Cl_K[2] ≠ 0`
  (S-primes kill it), and `ψ` can be injective on a nonzero
  `Cl_S[2]` (every class obstructed locally). Wall 1 does not
  require class number odd; it requires the obstruction map to
  have small kernel. This is the mathematical content behind
  the slack reframing in STATUS.md.
- If an external computation shows `ψ ≡ 0` (brief: C19
  Poitou–Tate detector, recorded as dead end), then
  `ker ψ = Cl_S(K)[2]` (on the norm-kernel domain) and (4.2)
  becomes `dim Sel = fake + dim Cl_S[2]`: every S-class
  2-torsion class lifts to a Selmer element, and no local
  argument can remove them. That is a statement about this
  curve, not a general identity, and it must be imported with
  its proof, not assumed for C7/C13.
- "Mode B Φ-injectivity `J(Q) ∩ 2J(Q_2) = 2J(Q)` iff
  `ker ψ = 0`" (brief) is **not** equivalent to (4.2) as stated:
  the left side is a single-place (v = 2) saturation statement
  about rational points, the right side is a global class-group
  obstruction kernel. At most one direction could hold under
  extra hypotheses (e.g. all other local conditions already
  imposed in fake, Sha[2] controlled). Flagged as unproved
  equivalence; do not use it to convert a p=2 computation into
  a ker ψ bound or vice versa without the missing argument.
- **Unit-only variant.** If the external "fake" was computed in
  `U` instead of `U_S` (repo header says "unit Selmer"), then
  `Sel_fake^unit ⊆ Sel_fake ⊆ Sel` and (4.2) gains a middle
  term: `dim Sel = dim Sel_fake^unit + dim(Sel_fake/Sel_fake^unit)
  + dim ker ψ`. The middle term is governed by S-prime ideals
  above all by the ideal `(z)` above 2 (§1): `δ(D0) = -z` lies
  in `U_S` but in `U` only if `(z)` is a square of a principal
  ideal. A unit-only fake dim that does not contain D0 cannot
  be the fake dim in (4.2). See normalisation tests, §7.

## 5. Local conditions at S [reconstruction]

For each `v ∈ S`, the condition is `α_v ∈ Im δ_v`, where
`δ_v : J(Q_v)/2J(Q_v) → ker(N_v : K_v*/K_v*2 → Q_v*/Q_v*2)`.
What must be computed per place:

- `v = ∞`: sign condition. `K_∞ = R^{r1} × C^{r2}`; with
  signature `(1, t-1)`, `K_∞*/squares ≅ F2` (sign at the real
  embedding), `N_∞` is that sign, so `ker N_∞ = 0` and the
  condition is: `α` positive at the real embedding. Check:
  real root of `g2t` is negative (reconstruction, §3), so
  `-z > 0` at the real embedding and D0 passes, as it must.
- `v = p` odd bad prime: `K_p = ∏_{P|p} K_P`. Need the
  factorisation type of `g2t mod p` (degrees, ramification),
  a basis of `ker N_p`, and `Im δ_p`, computed from
  `J(Q_p)/2J(Q_p)` via component group of the Néron model /
  reduction type, or by evaluating `δ_p` on enough local points
  plus a dimension count `dim J(Q_p)/2J(Q_p) =
  dim J(Q_p)[2] + dim component-group[2]-part` (standard:
  for odd p, `dim J(Q_p)/2 = dim J(Q_p)[2]` plus component
  contribution). The quotient `ker N_p / Im δ_p` is the local
  obstruction space; its dimension is the number of independent
  F2 conditions at p.
- `v = 2`: the hard place. `J(Q_2)/2J(Q_2)` is larger
  (formal group contributes), and the repo Exact-3 / square-
  closure machinery is aimed here: `#C_t(F_2) = 3` disks
  (`ct_padic2_chabauty_exact3.lean`), `(O_{K,2})^2 ⊆ Z_2[z]`
  square-closure and the universal unit
  (`ct_uniform_unit_selmer.lean`). In Selmer terms these are
  claims about `Im δ_2` and about which S-unit classes can
  satisfy the 2-adic condition; neither file states `δ_2`, so
  the translation is reconstruction. Import must include:
  factorisation of `g2t` over `Q_2`, basis of `ker N_2`,
  `Im δ_2` generators (images of D0 and of local points in the
  three disks), and the resulting condition matrix.
- `v ∉ S`: no matrix; even-valuation condition already encoded
  by the ambient group. This is only valid if S really contains
  all bad primes: an omitted bad prime silently enlarges both
  fake and true Selmer. Disc factorisation (§8) is therefore
  part of the Selmer data, not a preliminary.

Stacked form: choose a basis of the ambient norm kernel
(`U_S ∩ ker N` for fake; `K(S,2) ∩ ker N` for true), write each
local condition as an F2 matrix (condition functionals =
basis of dual of `ker N_v / Im δ_v`), stack over `v ∈ S`.
Then `dim Sel_fake = dim(U_S ∩ ker N) - rank(stacked matrix)`,
and similarly for true with the larger ambient. Every number
in §6 is a rank/nullity of such a stack; importing the stack
makes the dim a `decide +kernel` linear-algebra check later
(Wall 2 finite layer), while proving the stack equals the local
conditions remains the labelled bridge.

## 6. What fake dims 3 and 6 would mean [conditional arithmetic]

Assume (brief, unverified, not in repo): `dim Sel_fake = 3`
(t = 13), `= 6` (t = 19), in the normalisation of §4 (S-unit
ambient, D0 counted, torsion not subtracted). Then by (4.2)
and threshold (2.3):

- t = 13, g = 12: `dim Sel = 3 + dim ker ψ ≤ 10` iff
  `dim ker ψ ≤ 7`.
- t = 19, g = 18: `dim Sel = 6 + dim ker ψ ≤ 16` iff
  `dim ker ψ ≤ 10`.
- t = 7, g = 6: brief claim is `dim Sel = 1` outright
  (`h2_c7_certs.lean:18-20` records it as external), i.e.
  fake `= 1` and `ker ψ = 0`, consistent with `Cl_K[2] = 0`
  (class number 1) via (3.1). Threshold is `≤ 4`, so C7 has
  slack 3 even if the brief dim is off by a normalisation
  shift of 1–2 (see §7); C13/C19 slack is exactly the ker ψ
  budget above and shifts 1-for-1 with any normalisation error.

Sanity ranges: ambient norm-kernel dimension before local
conditions is at most `dim U_S = t + |S_K|` (signature
`(1, t-1)`), so fake 3 at t = 13 means local conditions at S
cut at least `10 + |S_K| - (norm rank defect)` dimensions;
fake 6 at t = 19 cuts at least `13 + |S_K| - defect`. These are
large cuts, dominated by bad primes; they are plausible only
if `|S|` is large (disc of `g2t` has many prime factors) or
the 2-adic condition is very strong. Conversely, if imported
`|S_K|` is small, fake 3/6 would be arithmetically impossible
in S-unit normalisation and the brief numbers must be
unit-only or D0-quotiented. This is a cheap consistency check
on import: `fake ≥ dim(U_S ∩ ker N) - sum_v dim(ker N_v/Im δ_v)`,
with equality iff stacked conditions are independent.

Also note the cyclotomic prior `τ(2t-1) - 1 = 1, 2, 1` for
t = 7, 13, 19 (skeleton line 60, conjectural) is a prior for
`dim Sel` itself, not for fake; fake 3/6 exceeding the prior
2/1 would mean either the prior is wrong or most fake classes
die in Sha / fail to lift — fake classes are Selmer classes
only after ker ψ is added, and rank is bounded by true Sel,
not by fake. Do not compare fake dims to rank priors directly.

## 7. Normalisation questions and C7 verification protocol

Pin these on import, in order. Each shifts dims by a known
amount; C7 is the calibration curve because brief claims there
are strongest (class number 1, Sel dim 1) and the cert
structures already exist (`h2_c7_certs.lean`).

- **N0 Model.** Odd-degree `X^2 = f_t(y)` (this note) vs any
  even-degree model. If even-degree, literature-fake applies
  and §§2–4 must be redone. Test: imported `f` degree and
  leading coefficient.
- **N1 Ambient.** `U` vs `U_S` vs `K(S,2)`. Test on C7:
  is `δ(D0) = -z` in the ambient basis span? In `U_S` yes by
  construction; in `U` iff `(z)` is a principal square. The
  imported basis must contain a vector identified as D0;
  if the pipeline's fake group has no D0, it is unit-only or
  quotiented, and its dim is not the fake in (4.2).
- **N2 D0 counted or quotiented.** Some pipelines report
  `dim Sel / <D0>` or rank bound `dim Sel - 1`. Test: C7
  reported dim 1 with D0 counted = rank 1, Sha[2] = 0;
  reported dim 0 would mean quotiented. For C13/C19, fake
  3/6 quotiented would mean true fake 4/7 and ker budgets
  6/9 instead of 7/10.
- **N3 Torsion subtracted.** `dim Sel` vs
  `dim Sel - dim J(Q)[2]` (rank bound form). Test: imported
  `J(Q)[2]` dim; expected 0 if `f_t` irreducible (§2). Any
  nonzero value changes (2.1) bookkeeping and skeleton fields.
- **N4 S set.** Exact list of bad primes, and whether 2 and
  infinity are in S for the ambient (they must be) vs only
  for local conditions. Test: disc factorisation vs S;
  recompute `|S_K|` from splitting types and check (3.3)
  against imported ambient dimension.
- **N5 Class group input.** Was `Cl_K` computed, assumed
  trivial, or bounded? GRH-conditional or certified
  (`bnfcertify`)? Test: C7 class number 1 certificate data
  (integral basis, units, relation matrix) filling
  `C7FieldDataCert` / `C7ClassUnitCert`; if C7 pipeline cannot
  produce these, its Sel dim 1 is an assumption, and C13/C19
  fake dims from the same pipeline inherit that status.
- **N6 Local condition completeness.** Were conditions imposed
  at all `v ∈ S`, or only at a subset (e.g. only 2 and
  infinity, "unit Selmer" style)? Test: stacked matrix row
  count vs `sum_v dim(ker N_v / Im δ_v)`; C7 fake dim must
  drop to 1 only after the full stack if brief claim is exact.

**C7 pipeline verification (expected values, §4 normalisation):**
signature `(1, 6)`; `dim U = 7`; `dim U_S = 7 + |S_K|`;
`Cl_S[2] = 0` if class number 1, hence `K(S,2) = U_S`,
`ψ` has zero domain, `ker ψ = 0`; stacked local conditions cut
`U_S ∩ ker N` down to `dim Sel_fake = dim Sel = 1`, spanned by
`-z` (D0); `rank = 1`, `Sha[2] = 0`, `J(Q)[2] = 0`.
Point counts `#C7(F_p) = 3, 4, 5, 10` for p = 2, 3, 5, 7
(repo Layer 1, `h2_c7_certs.lean`) cross-check Jacobian orders
at good primes for the torsion bound (`C7RankCert.jacOrderData`).
Any deviation localises the normalisation error: ambient dim
off → N1/N4/signature; D0 missing → N1/N2; final dim 0 or 2 →
N2/N3; final dim > 1 with class number 1 → N6 (missing local
conditions) or brief claim wrong.

## 8. Import / compute list for t = 7, 13, 19

Per t, in dependency order. "Matrix" means explicit F2 matrix
with named row/column bases, suitable for later kernel-checked
linear algebra; "generators" means explicit elements of K in
the power basis `1, z, …, z^(2t-2)` (rational coefficients,
denominators recorded), not existence claims.

1. **Field data.** `g2t` irreducibility certificate; disc(g2t)
   value and prime factorisation; integral basis of `O_K`
   (matrix + denominators), index `[O_K : Z[z]]`, field disc;
   signature `(r1, r2)` certificate. Fills `C7FieldDataCert`
   analogues. Bad set `S` derived here, not asserted.
2. **Splitting data.** For each finite `p ∈ S`: factorisation
   of `g2t mod p` and over `Q_p` (degrees, ramification
   indices, residue degrees), prime ideals `P | p` as
   `(p, h_P(z))` with `h_P` explicit, `|S_K|` count.
3. **Units.** Fundamental units of `O_K` (generators +
   inverses + norm values), torsion `-1`, relation/saturation
   matrix mod 2, regulator or saturation certificate;
   identification of universal unit `v_t` and of `-3 - z`
   (where unit) in the fundamental basis. GRH/certification
   flag per unit claim.
4. **S-units.** For each `P ∈ S_K`: either a generator of `P`
   (if principal) or its class in `Cl_K`; S-unit basis
   extending unit basis; valuation matrix of basis at `S_K`.
   In particular the ideal `(z)` above 2: factorisation,
   principality, generator if principal.
5. **Class group 2-part.** Presentation of `Cl_K[2]` and
   `Cl_S(K)[2]`: ideal generators, relation matrix, Smith
   normal form data; or a bound `dim Cl_S[2] ≤ B` with proof
   route stated. Full `bnfcertify` is a recorded dead end at
   C13 scale; a 2-rank bound with slack (§6) is the target,
   but the presentation is still needed to define ψ's domain.
6. **Ambient basis and norm matrix.** Basis of `U_S`
   (generators from 3+4), norm matrix `U_S → Q(S,2)`
   (sign + p-adic valuation parities), kernel basis of norm,
   coordinates of `-z` (D0) in ambient basis. Dimension check
   against (3.3).
7. **Local condition matrices.** For each `v ∈ S`: basis of
   `ker N_v`, generators of `Im δ_v` (local points / component
   group computation, method stated per place), quotient
   condition matrix in ambient coordinates. At `v = 2`,
   additionally the disk decomposition and how Exact-3 /
   square-closure inputs were used, if at all.
8. **Stack and fake kernel.** Stacked matrix over `v ∈ S`,
   rank, kernel basis (generators in K), resulting
   `dim Sel_fake` with N0–N6 normalisation declaration (§7).
   This is the object that makes fake = 1/3/6 checkable.
9. **Psi data.** Basis of `Cl_S[2]` (from 5), chosen lifts to
   `K(S,2) ∩ ker N` (generators), obstruction vectors at each
   `v ∈ S`, ψ matrix, `dim ker ψ`, kernel basis lifts.
   Or a proof that `ψ ≡ 0` / `ψ` injective / `dim ker ψ ≤ B`,
   with method (Poitou–Tate, local duality, genus theory)
   stated; dead-end routes in STATUS.md not retried silently.
10. **Rank/torsion closure.** `J(Q)[2]` dim from factorisation
    type; Jacobian orders at good primes (point counts) for
    torsion bound; D0 non-torsion evidence (height or
    reduction argument); resulting `rank ≤ dim Sel` via (2.1)
    and comparison with threshold `t - 3`.

Items 1–4, 6–8 are finite data + F2 linear algebra once
computed (Wall 2 finite layer). Items 5, 9 are Wall 1 proper.
Item 10 plus Coleman/Exact-3 is Wall 2. No item currently
exists in repo for t = 7, 13, or 19 beyond the C7 finite
Layer 1 point counts and `g14` evaluations.

## 9. Bottom line

- True Selmer: standard odd-degree Schaefer descent in
  `K = Q[z]/(g2t)`, `dim Sel = rank + dim J(Q)[2] + dim Sha[2]`,
  threshold `dim Sel ≤ t - 3`. [Reconstruction; skeleton fields
  presuppose it.]
- Fake Selmer (proposed): same local conditions inside S-unit
  ambient `U_S`, ignoring `Cl_S[2]`. Then
  `dim Sel = fake + dim ker ψ` with `ψ` the local-obstruction
  map on `Cl_S[2]`, and `ker ψ = 0` is strictly weaker than
  `Cl_K[2] = 0`. [Reconstruction; brief equivalence claims
  flagged false/unproved in §4.]
- Fake 3/6, if in this normalisation, leave ker ψ budgets
  7 (C13) and 10 (C19). Any normalisation shift (unit-only,
  D0-quotiented, torsion-subtracted, incomplete S or local
  conditions) moves the budget 1-for-1; C7 calibration (§7)
  is how the shift is detected before C13/C19 numbers are used.
- Nothing here discharges any `CurveHypotheses` or
  `C7SelmerCert` field. Import list §8 is the blocker.

## Friction footer

- Slowed down: "fake Selmer" and "psi" are undefined in repo, so
  the central definitions had to be reconstructed and the brief
  formula reverse-engineered; literature uses "fake" for a
  different (even-degree) defect, which is a trap for future
  agents reading only the brief.
- Guessed: signature `(1, t-1)`, irreducibility of `g2t`,
  S-unit (vs unit) ambient for brief fake dims, and the
  obstruction-map definition of ψ. All flagged in place.
- Rule that would help: any external dimension claim imported
  into the repo must arrive with a normalisation declaration
  (model, ambient, D0/torsion counting, S set, local conditions
  imposed) — a bare integer dim is not importable data.
