# Mechanism 4b at C13 — reciprocity allowed-profile space P

Date: 2026-12-20 (H2 swarm67 2/10). Scope: this file only.
No Lean, no git, no CAS/PARI run, nothing
committed/pushed/submitted. Paper derivation from exported
data; the only arithmetic by author is F₂ linear algebra on
matrices already in the exports (ranks/kernels/projections
below, reproducible from the cited JSON fields). It
authorises no run, no cap change, and no label change. If a
newer RESULT line contradicts a row here, the RESULT line
wins and this sheet is superseded in place, not stacked.

Sources: `drafts/immunity_scoping.md` §2 (I1)/(I2), §3
(dim Im δ₂ measurement owed), §4b (mechanism + pre-registered
kill), §5 (C13 prototype, s = 2, [269] note);
`drafts/c13_selmer_export.json` (S_fin, M, beta spans,
σ matrix, kernel basis); `drafts/stoll_q_c13_export.json`
(Y, im σ basis, cond2 = 1, GRH = 1);
`drafts/prime269_audit.md` §§1–4 ([269] is one functional,
β₀ = 14 − θ, completeness gap);
`drafts/wall1_c13_selmer_pipeline.md` §§2, 4–5 (ambient,
norm rows, local rows, dim Im targets);
δ_unit C13 rank 13/13, dunit_hi = 0 (grh_delta_next.md).

> **SUPERSEDED (H2 swarm70 3/10, 2026-12-20) — the headline
> verdict below is withdrawn; do not quote or staff it.**
> Per `drafts/immunity_4a_audit.md` §0/§3/§5, the canonical
> sentence is: "immunity ⟺ δ_class = 0 modulo B1/B2a
> (4a/4b dead, ψ = 0 by reciprocity + square identity)".
> dim P = s and proj(P) = im σ_c are automatic consequences
> of that square identity plus reciprocity, hold whether
> q = 0 or q = δ_class > 0, and distinguish nothing; the
> "kill test passes / 4b alive and re-scoped" reading and
> the h-decides rollout below are therefore superseded, not
> a live route. The body is retained only as a record of
> the F₂ arithmetic on the exported S_fin and of the [269]
> ε-direction bookkeeping, with the B1/B2a and [269] caveats
> of `immunity_4a_audit.md` §4 travelling with any citation.

## 0. Headline — kill test passes on exported S_fin, immunity does not yet follow

Pre-registered kill (immunity_scoping §4b): construct P at
C13; **dim P > s (= 2) or a forbidden coset hit ⇒ 4b dead**;
dim P = 2 and projection clean ⇒ route alive.

- **On the exported S_fin, the kill test PASSES.**
  P (defined §2) has **dim P = 2 = s**, and its projection
  to the 2-component is **exactly im σ_c**, so
  proj(P) ∩ Y = {0, σ(d0)}: neither forbidden coset
  (v, v + σ(d0)) is hit (§3, explicit basis).
- **But this is not yet (I2), and it is not (I1) at all.**
  Two gaps, both stated before any claim sentence:
  1. **[269] ε-direction.** True profiles have a 269
     component the exported P does not see. Enlarging P by
     that one effective direction (§4) gives dim P′ ∈ {2, 3},
     decided by a single exported-data-adjacent datum
     h ∈ F₂⁴⁵ not in the exports: h ∉ colspan(locᵀ) ⇒
     dim P′ = 2, ε forced 0, (I2) follows (modulo labelled
     inputs §2); h ∈ colspan(locᵀ) ⇒ dim P′ = 3 > s, the
     pre-registered kill fires for P′ as scoped, and the
     extra profile's 2-projection must then be computed
     before (I2) can even be asked. **The kill test is
     therefore half-run: passed on S_fin, undecided on
     S_fin ∪ {269}.** No per-curve rollout before h.
  2. **(I1) is not a profile statement.** Even with P′ clean,
     4b proves image control σ_true(Sel_true) = im σ_c,
     hence (I2). It does not prove ker σ_true = 0: a missing
     direction with trivial profile at every v ∈ S_fin ∪ {269}
     is invisible to P by construction, and (I1) is
     *equivalent* to the absence of exactly those directions
     (§5). immunity_scoping §4b's phrase "injective mod
     im σ_c on P/P_c" does not imply (I1); that wording is
     corrected here. (I1) needs a separate input
     (ker-of-profile = 0, a 4a-shaped statement), at C13 and
     at every consumer curve.
- Prerequisite measurement from immunity_scoping §3 is now
  on record: **dim Im δ₂ = 12** (betaSpanDims["2"]), so the
  effective quotient Im δ₂/im σ_c has dim 10, not 25. The
  heuristic is moot at C13 anyway: proj(P) is computed, not
  sampled, and equals im σ_c on the nose.

Net: 4b is **alive and re-scoped** — it is a cond2-immunity
mechanism modulo one 45-bit datum h and labelled theory
inputs, not a full immunity mechanism. δ_class at C13
remains unbounded, rank bound remains GRH-conditional,
Stage-1 ceiling stands, [269] label stands until h (or
PT-269 / enlarged-S) lands. Nothing here closes C13.

## 1. Exported data used (C13, t = 13, Branch B)

- S_fin = [2, 3, 538073, 1167482317, 3456875449,
  140841385373621]; modelBadPrimes = S_fin ∪ {269};
  omittedModelBadPrimes = [269]. isoUsed = 0, depUsed = 0.
- Ambient dim 45 (a₀ = −1, a₁..a₁₂ fundamental units,
  a₁₃ = x¹³/2, a₁₄..a₄₄ principal generators of the
  remaining S-primes, export normalisation string);
  M = kernelCert.localMatrix, 45 × 45, rank 43,
  kerDim s = 2, kernel basis columns
  α₀ = a₀a₂, α₁ = a₆a₁₀a₁₁, d0 = α₀α₁ (d0Coords [1,1]).
- M row blocks (kernelCert.rowLabels): 7 norm rows
  (norm_sign + norm_p, p ∈ S_fin), then loc rows per place
  with counts = betaSpanDims: 12 (v=2), 8 (v=3), 5, 5, 3, 5;
  total loc rows 38. coordDims (dim K_v*/squares):
  [27, 18, 12, 12, 8, 12]. isotropyChecks all true.
- σ: stollSigma.localDim = 27, kerSigmaDim = 0, cond1 true,
  sigmaMatrix 27 × 2 (columns = σ(α₀), σ(α₁) in pairing
  coordinates against testLabels ambient_a0..a24, a26, a27),
  σ(d0) = col₀ + col₁ ≠ 0.
- Y (stoll_q export): |Y| = 4, Y = {0, σ(d0), v, v + σ(d0)},
  cond2 = 1, cond2_tag q_computed, GRH = 1. Forbidden
  cosets for (I2): v + im σ_c and v + σ(d0) + im σ_c.

## 2. Construction of P and why true profiles lie in it

**Variables.** For each v ∈ S_fin, x_v ∈ Im δ_v, written in
the exported beta basis: x_v = Σ_k c_{v,k} β_{v,k},
c_v ∈ F₂^{betaDim_v}. Total variables
12 + 8 + 5 + 5 + 3 + 5 = **38**. Norm-square is automatic:
Im δ_v ⊆ ker N_v (maximal isotropic, B2a labelled input;
beta span = Im δ_v is the same labelled input, span dims
and isotropy exported). No separate norm equations are
imposed on P — imposing the 7 norm rows on c would be a
category error (they constrain ambient elements, not
profiles).

**Equations (reciprocity).** For a true Selmer element w
with profile (x_v) and any a ∈ K*, Hilbert reciprocity
gives Σ_all v ⟨w, a⟩_v = 0. Take a ranging over the
computed ambient generators a₀..a₄₄. The terms outside
S_fin ∪ {269, ∞} vanish: there w is unramified (unit class
mod squares, B2a unramified criterion) and a is an S-unit
(unit at those places), and the tame Hilbert symbol of two
units at an odd place is 1. At ∞, x_∞ ∈ Im δ_∞ = 0. This
leaves, *modulo the 269 term treated in §4*,

  Σ_{v ∈ S_fin} ⟨x_v, a_j⟩_v = 0,   j = 0..44.        (R)

Now ⟨β_{v,k}, a_j⟩_v is exactly the exported loc row
entry loc_v[k][j] (wall1 pipeline §5.1: rows are pairing
functionals against betas; author-checked identity
loc_v = B_vᵀ G_v C_v from localRowsFast gram/betaCoords/
coordGens at every v). So (R) is the linear system

  R c = 0,   R = locᵀ  (45 equations × 38 variables),

where loc is M with its 7 norm rows deleted. **P := ker R.**
That is the whole construction: P is the left-kernel-shaped
dual of the local-row block, no new local data.

**Why a₀..a₄₄ are all the unit constraints.** The equations
(R) for the 45 computed generators are valid for any true
w regardless of spanning (each a_j is a genuine global
element). Spanning matters only for strength: δ_unit = 0
(φ rank 13/13) says a₀..a₁₂ span U/U²; a₁₃..a₄₄ have
triangular valuations at the 32 S-prime ideals by
construction (wall1 §2, export normalisation), so together
they span U_S/U_S² (dim 13 + 32 = 45) — labelled input:
triangularity/principality as exported, not re-derived
here, and *not* GRH-dependent in form (the generators are
explicit elements; what GRH would add is Cl_S[2] = 0, i.e.
K(S,2) = U_S, which P deliberately does not assume).
Reciprocity against all of U_S is exactly what makes P
small; reciprocity against units a₀..a₁₂ alone gives
dim ker = 28 (author F₂ check) and would kill 4b trivially.
Any future 4b quote must say "reciprocity against U_S",
never "against units".

**Containment, stated honestly.** profile(w) ∈ P holds
iff the 269 reciprocity term ⟨w, a_j⟩₂₆₉ vanishes for all
j, or is absorbed as in §4. Outside that term, containment
uses only: reciprocity, tame-symbol vanishing, B2a
(beta = Im, unramified criterion), δ_unit = 0 + triangular
valuations for spanning strength. No δ_class input, no
tower finiteness, no Magma.

## 3. Computation on exported S_fin — dim P = 2, projection = im σ_c

F₂ ranks (author arithmetic on exported M): rank(norm
block) = 7; each loc_v block has full row rank
(12/12, 8/8, 5/5, 5/5, 3/3, 5/5); **rank(loc) = 36** of 38
rows (2 dependencies across places — the Poitou–Tate
shadow already noted in wall1 §5); rank(M) = 43.
Hence

  dim P = 38 − rank(R) = 38 − 36 = **2 = s**.   ✓ not killed

Basis of P (c blocked by place 2 | 3 | 538073 | 1167482317 |
3456875449 | 140841385373621):

  p₁ = 100000000000 | 10000000 | 10000 | 10000 | 100 | 10000
  p₂ = 000100110010 | 00111010 | 10100 | 11011 | 111 | 01000

(p₁ is β₀ at every place — the D0 profile, as it must be:
d0 ∈ Sel_c has profile in P and σ(d0) ≠ 0.)

**Projection to v = 2.** In σ pairing coordinates, the
2-component of a profile with beta-coefficients c₂ is
(⟨x₂, a_j⟩₂)_{j ∈ tests} = c₂ᵀ · loc₂[:, tests], tests =
[0..24, 26, 27]. Computing:

  proj(p₁) = σ(d0) = [0…0 1111 000 111 0]  (wt 7, = Y[1])
  proj(p₂) = σ(α₀) = col₀ of sigmaMatrix   (wt 9)

So proj: P → F₂²⁷ has rank 2 and **proj(P) = im σ_c**
(span equality checked against both sigmaMatrix columns
and stoll_q sigma.imSigmaBasis). The four elements of
proj(P) are {0, σ(d0), σ(α₀), σ(α₁)}; intersected with Y
this is {0, σ(d0)}: **no forbidden coset is hit**.   ✓

Readings against the pre-registered kill, on S_fin:
dim P = s (not >), forbidden cosets avoided. **4b passes
on the exported S_fin.** What this buys, conditional on
§4's h and §2's labelled inputs: σ_true(w) ∈ im σ_c for
every true w, i.e. Y ∩ im σ_true ⊆ {0, σ(d0)} — (I2),
cond2-immunity at C13, with δ_class still unbounded.
What it does not buy: (I1) (§5), rank bound, Coleman
true-annihilator (Stage-1 ceiling stands), any other curve.

## 4. The 269 enlargement — one datum h decides dim P′

prime269_audit §§1–2: 269 is unramified in K but model-bad;
Im δ₂₆₉ ⊄ U₂₆₉ (β₀ = 14 − θ has v_{P_twin}(β₀) = 1,
f_{P_twin} = 2), and Im₂₆₉ ∩ U₂₆₉ has codimension 1 in
Im₂₆₉. A true profile therefore has a 269 component
x₂₆₉ ∈ Im₂₆₉ whose only reciprocity-visible part against
S-units a_j (units at 269, odd prime) is the quotient
direction: if x₂₆₉ ∈ Im₂₆₉ ∩ U₂₆₉ it is a unit class and
⟨x₂₆₉, a_j⟩₂₆₉ = 1 by tameness; else
⟨x₂₆₉, a_j⟩₂₆₉ = ⟨β₀, a_j⟩₂₆₉. So the enlarged profile
space is, effectively,

  P′ = { (c, ε) ∈ F₂³⁸ × F₂ : R c + ε h = 0 },
  h_j = ⟨β₀, a_j⟩₂₆₉ = Legendre(N_{F₂₆₉²/F₂₆₉}(a_j mod P_twin))

(audit §2 tame formula). h is **not in the exports** (no
269 rows were exported; a_j mod P_twin needs care where
exported coefficients have denominator 269 — the
index-prime phenomenon the audit flags for α₁). Dichotomy,
pure linear algebra given rank R = 36:

- **h ∉ colspan(R):** rank[R | h] = 37, dim P′ = 39 − 37
  = 2, and ε = 0 on all of P′. Every true profile lies in
  P (embedded ε = 0), §3 applies verbatim: (I2) at C13
  modulo §2 labelled inputs. Kill test fully passed.
- **h ∈ colspan(R):** dim P′ = 3 > s = 2. The
  pre-registered kill fires *as scoped* (dim P′ > s), and
  4b must not be rolled out on the S_fin computation
  alone. (I2) is then not refuted — it depends on
  proj of the ε = 1 profile (c solving R c = h, defined
  mod P, so its projection is defined mod im σ_c): if
  that coset avoids {v, v + σ(d0)} mod im σ_c, (I2) still
  follows by the same argument with dim P′ = 3; if it
  hits, 4b is dead at C13 for (I2) too. Either way the
  next datum is h itself, then one F₂ solve.

Cost to decide: one light slot of exact residue arithmetic
(a_j mod P_twin for j = 0..44 from exported
ambientGeneratorCoeffs, Legendre of the norm) — no PARI
bnf, no certify, no cap decision. It is *not* done here:
this sheet's scope is paper derivation from exported data,
and h is precisely the non-exported bit. Pre-registered
acceptance for that slot: h printed as a 45-bit vector with
per-generator residue certificates, the colspan membership
test and (if applicable) the ε = 1 projection coset
reported in the same RESULT line; readings as above, no
post-hoc redefinition of P′.

Note the asymmetry with immunity_scoping §5's [269] note:
there, restoring [269] shrinks Sel_c and Q grows by known
directions. Here the same prime enters on the *dual* side
as one extra profile direction with unknown reciprocity
vector. Both are the [269] completeness debt; neither is
discharged by §3.

## 5. (I1) gap — ker of the profile map is the exact obstruction

Assume the good case of §4 (h ∉ colspan R; the h ∈ case
only makes this worse). Then every true w has
σ_true(w) = proj(profile(w)) ∈ im σ_c, and proj: P →
im σ_c is an isomorphism. Hence

  σ_true(w) = 0  ⟺  profile(w) = 0 in P
                 ⟺  w_v = 1 for all v ∈ S_fin (and ε = 0).

(I1) is ker σ_true ⊆ ⟨d0⟩, and σ(d0) ≠ 0, so (I1) ⟺
ker σ_true = 0 ⟺ **no nonzero true Selmer element has
trivial S_fin-profile**. Such an element has even valuation
at every place (locally square on S_fin ∪ {269} in the
ε = 0 case, unramified outside), so (w) = I² for an ideal
I with [I] ∈ Cl(K)[2], I split at S in the profile sense.
That is a class-group-shaped vanishing — weaker than
δ_class = 0 and weaker than q = 0 (missing directions with
nonzero profile are allowed and indeed forced into
im σ_c), but not implied by anything in §3. P/P_c = 0
controls the *image* of σ_true; (I1) controls its *kernel*;
profile methods see only the image. This corrects
immunity_scoping §4b, whose kill-test wording ("injective
mod im σ_c on P/P_c") would have over-claimed (I1) from a
clean P.

Consequence for staffing: 4b (after h) discharges (I2)
only. (I1) at C13 still needs one of: ker-of-profile = 0
via a 4a/Poitou–Tate dual computation (now with a precise
target: the dual of ker(profile), not of all of Q);
δ_class = 0 (certify, Jason-gated, expiries stand); or a
labelled SigmaImmunity-style field carrying (I1) as a
hypothesis (immunity_scoping §2 non-tautology requirement
— GRH label replaced by immunity label for the σ leaf,
not removed). Claim sentence shape if h lands good:
"cond2 at C13 de-conditioned via 4b profile argument
(dim P′ = 2, proj = im σ_c, h ∉ colspan locᵀ) modulo B2a
+ δ_unit = 0 + ambient spanning; (I1) still open
(ker-of-profile), δ_class still unbounded, rank bound
still GRH-conditional, Stage-1 ceiling stands" — all
clauses, same sentence.

Family note (only if h lands good): the construction is
per-curve F₂ linear algebra on already-exported loc blocks
(P = ker locᵀ, proj vs Y), so ready consumers
(t10/t11/t14/C19/t12, immunity_scoping §5) are each one
light slot — *provided* each curve's omitted-prime /
S-completeness audit is checked for its own ε-directions
first, and provided nobody quotes it as (I1). C19
additionally carries isoUsed = 1. t9 remains
immunity-impossible; t15–t18 remain premature (no Y).

## Friction footer

- Trouble: the pre-registered 4b kill test, run naively on
  the exported S_fin, passes cleanly (dim P = 2 = s,
  proj(P) = im σ_c, no forbidden coset) — and that clean
  pass invites two over-claims the exports do not support:
  (a) full immunity, although P controls im σ_true only
  and (I1) is exactly the invisible ker-of-profile; and
  (b) (I2) outright, although the true profile space P′
  has a 269 ε-direction whose reciprocity vector h is not
  exported, with dim P′ ∈ {2, 3} undecided. The scoping
  sheet's §4b wording ("injective mod im σ_c on P/P_c")
  encoded over-claim (a); its §5 [269] note located the
  prime on the Sel_c side only, missing the dual-side
  ε-direction (b). Also: reciprocity against units alone
  gives dim 28 — the argument lives or dies on U_S
  spanning (δ_unit = 0 + triangular valuations), which a
  bare "reciprocity" quote would hide.
- Rule: 4b quotes name (I1)/(I2) separately, say
  "reciprocity against U_S", and carry the h-status
  (uncomputed / ∉ colspan / ∈ colspan + ε-projection
  coset) and δ_class/Stage-1 ceilings in the same
  sentence; no consumer-curve 4b slot before C13's h slot
  returns, and each consumer first audits its own
  omitted primes for ε-directions; a dim P = s pass on an
  exported S is never quoted without the P′ enlargement
  for that S's omitted model-bad primes.
- Expected effect: 4b becomes a priced cond2-immunity
  route with a one-slot, no-cap-decision experiment (h)
  deciding it at C13, instead of either a dead heuristic
  or a false full-immunity claim; (I1) is re-aimed at its
  exact target (ker-of-profile = 0) for the 4a slot.
- Guessed: that h is computable in one light slot from
  exported coefficients despite denominator-269 generators
  (residue-field arithmetic at P_twin, audit §2 formula),
  and family rollout cost per consumer. Not guessed:
  dim P = 2, basis, proj(P) = im σ_c, Y-intersection,
  rank(loc) = 36, dim Im δ₂ = 12, the P′ dichotomy, and
  the (I1) ⟺ ker-of-profile equivalence — F₂ arithmetic
  on exported matrices plus the cited audit/scoping
  sheets.

### Friction addendum (H2 swarm70 3/10, supersession banner)

- Trouble: this sheet and `immunity_4a_audit.md` landed in
  the same swarm67 round with opposite headline readings —
  "4b alive and re-scoped" here versus 4a/4b dead there —
  so a reader (or a later brief) quoting this headline
  alone could staff the h slot / consumer rollout that 4a
  §5 pre-registers as no-information, since dim P = s and
  a clean projection are forced by the square identity.
- Rule: a superseded sheet carries the banner at its
  headline, quoting the superseding canonical sentence
  verbatim ("immunity ⟺ δ_class = 0 modulo B1/B2a
  (4a/4b dead, ψ = 0 by reciprocity + square identity)"),
  with the body retained as historical record only; the
  old friction rule above (h-status quotes, rollout gated
  on h) is likewise superseded and must not be applied.
- Expected effect: no slot is spent on P, its projection,
  or h as an immunity test, and immunity is quoted only
  at δ_class = 0 strength modulo B1/B2a.
- Guessed: nothing in the banner; it transcribes the 4a
  audit's canonical sentence and §0/§3/§5 readings. Not
  re-derived here: ψ = 0, q = δ_class, or the [269]
  restoration behaviour — those stand or fall with 4a.
