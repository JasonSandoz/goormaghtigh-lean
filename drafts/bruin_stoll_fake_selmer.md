# Bruin–Stoll fake Selmer / two-cover descent as marginal tiebreaker

Date: 2026-12-19. Swarm agent 1/10, disjoint scope (this file
only). No Lean, no git, no heavy CAS. Design only; no Branch A
Selmer matrix, σ-matrix, or local-image set has been computed
yet, so nothing below claims a dimension or a surviving class.
Uncommitted; focus = closing H2. Sources:
`branchA_marginal_ker_fallback.md` (marginal = ker M = t−2),
`stoll_bypass_design.md` (Thm 2.1, Γ = ⟨D0⟩, σ-matrix),
`wall1_fake_selmer_reconstruction.md` (repo normalisation
N0–N6, D0 anchor), Bruin–Stoll, *Two-cover descent on
hyperelliptic curves*, Math. Comp. 78 (2009), arXiv:0803.2052,
§2 (fake Selmer set), §3 (two-covers), §4 (local image of μ),
§6 (computing the fake Selmer set), §8 (rational points).

## 0. Headline, and a naming collision to fix first

Three different objects are all being called "fake Selmer" in
this repo's orbit. They must not be conflated in exports,
obligations, or Lean field names:

1. **Repo `Sel_fake`** (`wall1_fake_selmer_reconstruction.md`
   §4): a *subgroup* of the S-unit ambient `U_S`, cut out by
   norm-square + `α_v ∈ Im δ_v` for `v ∈ S`. This is what
   ker M measures. It satisfies `Sel_fake ⊆ Sel^(2)(J/Q)`,
   with `dim Sel = dim Sel_fake + dim ker ψ`,
   `ker ψ ⊆ Cl_S(K)[2]`. It is **smaller** than true Selmer
   when the S-class group contributes.
2. **True Jacobian Selmer** `Sel^(2)(J/Q)`: subgroup of
   `ker(N : K*/K*2 → Q*/Q*2)`, local conditions
   `α_v ∈ Im δ_v` at all v. Rank bound lives here.
3. **Bruin–Stoll `Sel_fake^(2)(C/Q)`**: a *set* (not a group)
   of everywhere-locally-solvable two-covers, presented as
   `δ ∈ H_Q` with `ρ_v(δ) ∈ μ_v(C(Q_v))` at all v, where
   `μ(P) = y(P) − θ`. For odd-degree models the hyperelliptic
   involution acts trivially on `H^1(Q, J[2])` (BS Prop. 3.3,
   odd degree case), so no `⟨ι*⟩` quotient ambiguity arises
   for `C_t`; `H_Q = {δ ∈ K*/K*2 : Nδ ∈ Q*2}` in repo
   normalisation (leading coefficient of `f_t` is 4, a square,
   so BS's `Nδ ∈ f_n Q*2` is the norm-square condition).

Consequence that must be recorded wherever it is used: any
claim of the form "the bypass consumes fake Selmer, hence is
robust to ker ψ ≠ 0" is only valid for object 3 (or for a
`K(S,2)`-ambient computation), **not** for object 1. A
condition checked on ker M alone (e.g. Stoll cond1
`ker Σ ⊆ ⟨d0⟩`) does not imply the same condition on true
Selmer unless the exporter run also certifies `ker ψ = 0`
in effect — which in practice it does gate on, since the
ambient basis construction asserts `bnfisprincipal` exponent
`e = 0` for S-prime generators and the certify flag records
whether class-group triviality is CERTIFIED /
CERTIFIED-QUOTIENT / GRH-CONDITIONAL. The provenance flag is
therefore load-bearing for every argument in this file, and
must be quoted next to any slice-set conclusion. Where
`ker ψ` is genuinely unresolved, §5 below (full `K(S,2)`
ambient) is the Bruin–Stoll computation proper, and the
S-unit computation is only a subset computation.

## 1. The slice fake Selmer set (the actual tiebreaker)

Branch A slice: rational point `P` on `C_t` with
`y(P) ≡ 0 (mod 12)`, `y(P) > 2000` (assembly dispatch), in
particular `v_2(y) ≥ 2` and `v_3(y) ≥ 1`. Define the
**slice fake Selmer set**

    Sel_fake,slice := { δ ∈ H_Q :
        ρ_v(δ) ∈ μ_v(C(Q_v))            for all v ∉ {2,3},
        ρ_2(δ) ∈ μ_2(C(Q_2)_slice),
        ρ_3(δ) ∈ μ_3(C(Q_3)_slice) },

where `C(Q_2)_slice = {P ∈ C(Q_2) : v_2(y(P)) ≥ 2}` and
`C(Q_3)_slice = {P ∈ C(Q_3) : v_3(y(P)) ≥ 1}`. Every Branch A
rational point maps into this set under μ. This is strictly
stronger than both the repo Selmer condition (which at
`v = 2,3` only asks `α_v ∈ Im δ_v`, all local points allowed)
and the un-sliced BS condition. Restricting μ_2, μ_3 to the
slice is exactly the cut that removes non-Branch-A classes:
a Selmer class represented by local points with `y` odd or
`y ≢ 0 (mod 3)` everywhere it is represented dies here even
though it survives ker M.

**Local slice images are singletons.** Claim:
`μ_2(C(Q_2)_slice) = {ρ_2(d0)}` and
`μ_3(C(Q_3)_slice) = {ρ_3(d0)}`, where `d0 = δ(D0) = −z`,
`D0 = [(0,0) − ∞]`, `μ((0,0)) = −θ ≡ −z = d0`.

- At 2: for `P` in the slice, `μ_2(P)/(−θ) = 1 − y z`
  (θ = 1/z). 2 is totally ramified in K, `e = 2t−1`,
  `v_𝔓2(z) = 2` (normalised `v_𝔓2(2) = e`), and
  `v_2(y) ≥ 2` gives `v_𝔓2(y z) ≥ 2e + 2 > 2e`. Elements of
  `1 + 𝔪^{2e+1}` are squares in `K_2` (Hensel for `u ↦ u^2`
  at `u = 1`, derivative valuation `e`). Hence
  `μ_2(P) = −θ = d0` in `K_2*/K_2*2`. This is the same
  computation as `stoll_bypass_design.md` §2 (there for
  `y ≡ 4 (mod 8)`; it only needs `v_2(y) ≥ 2`, i.e. all of
  Branch A, and in fact `y ≡ 0 (mod 4)`).
- At 3: `z` is a 3-adic unit in every component of `K_3`
  (`g_{2t}(z) = 0` with constant term 4: `v(z) < 0` makes the
  leading term the unique minimum, `v(z) > 0` leaves the
  constant 4 as unique minimum at any odd prime; so
  `v_𝔭(z) = 0` for all 𝔭 | 3, ramified or not). For
  `v_3(y) ≥ 1`, `y z ∈ 3·O_{K_3} ⊆ 𝔪_𝔭` for every 𝔭 | 3,
  so `μ_3(P)/(−θ) = 1 − y z ∈ 1 + 𝔪_𝔭` componentwise, and
  `1 + 𝔪_𝔭` consists of squares at odd residue
  characteristic (Hensel, derivative 2 a unit; equivalently
  the binomial sqrt series for `1 + 3a`, `a` integral,
  converges 3-adically). Hence `μ_3(P) = d0` in
  `K_3*/K_3*2`, for both 3∤t and 3∣t curves. No condition on
  the decomposition type of 3 is needed — in particular the
  symbolic `c_3` blocker in the 3∣t pipelines does not block
  this local computation, only the matrix size.

So the slice conditions are **affine-linear equations**, not
set-membership tests:

    ρ_2(δ) = ρ_2(d0),   ρ_3(δ) = ρ_3(d0).              (1.1)

Writing `δ = d0 · β` (multiplicatively; additively
`δ = d0 + β` in F2 coordinates), (1.1) is
`β ∈ ker(loc_2) ∩ ker(loc_3)`. Intersected with the repo
Selmer kernel:

    Sel_fake,slice ∩ U_S  ≅  d0 + (ker M ∩ ker Σ_2 ∩ ker Σ_3)
    (as sets; Σ_2 = σ-matrix at 2, Σ_3 = §3 below),   (1.2)

provided the non-{2,3} BS conditions are identified with the
repo local conditions — that identification is bridge B1/B2a
(ambient exhaustiveness + local identification), already owed
for the rank route, not new debt specific to this file. Note
`δ = 1` (the cover of ∞, `μ(∞) = f_n = 4 ≡ 1`) survives
(1.1) iff `ρ_2(d0) = 1` and `ρ_3(d0) = 1`; record
`sigmaD0` zero/nonzero per t, do not assume.

**What a singleton conclusion would and would not give.**
If (1.2) computes to `{d0}` (and §5 completeness holds),
every Branch A rational point satisfies `μ(P) = d0`, i.e.
`δ([P − (0,0)]) = 1`, i.e. `[P − (0,0)] ∈ 2J(Q)` (δ
injective since `J(Q)[2] = 0`). That is **not** `P = (0,0)`
and does not close the curve by itself: it is a
2-divisibility statement, to be consumed by Coleman/Stoll
exactly as saturation is consumed in the bypass (annihilator
rows vanishing on the relevant log lattice, lead-gate
valuation bookkeeping — with the factor 2 now explicit:
`log[P] = log D0 + 2 log Q`, so a row annihilating `log D0`
gives `F_α(P) = 2·α(log Q)`, and a lead gate must beat that
factor, e.g. exact valuation 1 at an odd Coleman prime is
*consistent* with `2·(unit)` and does not contradict; the
gate arithmetic must be redone for this consumption shape,
not copied from the saturation shape). Conversely if (1.2)
has dimension `r ≥ 1`, the surviving classes
`d0 + β_1, …, d0 + β_r` are explicit two-covers
`D_δ` (BS §3 quadratic-forms model) that are everywhere
locally solvable and slice-solvable at 2,3; §4 is about
killing them at auxiliary primes. Either way the output is
a finite, explicit list — that is the tiebreaker value at
marginal ker, where the rank route gives no list at all.

## 2. Where this sits in the marginal fallback order

Marginal outcome: ker M = t−2 = g−1, one above the
Exact-3 threshold t−3 (see marginal fallback §0; per-t
values t6:4 … t21:19). Existing order: audit (§1 there) →
parity read → Stoll bypass cond1/cond2 → generator search →
rank-(g−1) Coleman → heavy machinery (MW sieve, 4-descent
parked/no Magma, Cassels–Tate last resort).

Insert the slice computation **immediately after the audit
and in parallel with Stoll cond1**, because it is the same
linear algebra with one extra matrix:

- Stoll cond1 asks `ker Σ_2|_{ker M} ⊆ ⟨d0⟩`. The slice
  computation asks `ker Σ_2 ∩ ker Σ_3|_{ker M} = 0` (for
  singleton `{d0}`) or computes its dimension. If cond1
  passes, slice-at-2 already forces (1.2) ⊆ {0, d0} and
  Σ_3 is a consistency check. If cond1 fails with
  `dim ker Σ_2|_{ker M} = 1 + j`, the Σ_3 intersection is
  the cheapest possible repair: each independent row of
  Σ_3 restricted to that kernel can cut one dimension, and
  `loc_3` has target dimension `2c_3` (§3), so `j ≤ 2c_3`
  is in principle repairable at p = 3 alone. This is
  strictly cheaper than enlarging Γ by generator search
  (each found class also relaxes cond1 by one dimension,
  but at search cost and only for t ≤ 12 realistically).
- If slice dimension `r ≥ 1` survives 2 and 3, auxiliary
  prime local-image tests (§4) are the next step — this is
  two-cover descent proper, and it is also the front end of
  the MW sieve (§6 of marginal fallback), so no work is
  wasted if the route escalates.
- Generator search and rank-(g−1) Coleman are unchanged;
  slice data feeds both (surviving β directions are the
  classes a generator search must realise or a CT pairing
  must kill; singleton slice + certified r = g−1 changes
  the lead-gate arithmetic as noted in §1).

Decision rule, pre-registered: at marginal t, compute
`r_slice = dim(ker M ∩ ker Σ_2 ∩ ker Σ_3)` before staffing
generator search. `r_slice = 0`: slice-singleton route,
Coleman consumption shape per §1, Stoll cond2 may be
skippable if the Coleman gate arithmetic closes (decide per
t, record which). `r_slice ≥ 1`: §4 auxiliary primes with
budget below; exhaustion there is evidence, not a proof,
and escalates to MW sieve / CT / park per marginal §6–§7.

## 3. Export additions: Σ_3 pairing matrix

Σ_2 already exists in the exporters (`stollSigma` block,
augmented-column rank gate `2t+1`, G0 pairvec equality).
Add the p = 3 analogue, same discipline:

- `sigma3PairingMatrix`: rows = test elements
  `γ ∈ K*` whose local classes span `K_3*/K_3*2`, columns =
  ambient basis, entry `(1 − nfhilbert(nf, γ, a_i, 𝔭))/2`
  summed/product over 𝔭 | 3 per component — or, cleaner,
  one block per 𝔭 | 3 with the component recorded, since
  `K_3` is an étale algebra, not a field, when 3 splits.
  Local dimension: each component `L = K_𝔭` at odd residue
  characteristic has `dim_{F2} L*/L*2 = 2` (uniformizer +
  nonsquare unit), so total rank gate is `2c_3` where
  `c_3 = #{𝔭 | 3}`. Candidate γ pool: ambient generators
  first, then `-1, z, 3, 1+z^k` fallbacks, greedy
  rank-increase selection against augmented columns exactly
  as in the σ patch (ambient-only rank gate unattainable in
  general — same correction applies). Export
  `rankAug3`, `ambientCandidateRank3`, `complete3` flag;
  incomplete exports anyway, never abort the Selmer run.
- Derived in verifier (F2, recomputed, not trusted from GP):
  `Σ_3 = sigma3PairingMatrix · kernelBasis`,
  `sigma3D0 = Σ_3 · d0Coords`, `kerSigma3Basis`,
  `r_slice` and a basis of
  `ker M ∩ ker Σ_2 ∩ ker Σ_3` in kernel coordinates, plus
  the surviving δ list as ambient-coordinate vectors
  `d0 + β` (explicit elements, not just a dimension — §4
  consumes elements). Cross-checks: pairing vector of
  `1 − 3z`-type slice representatives equals that of `−z`
  at both 2 and 3 (the §1 singleton claim as a finite
  check, G0-style; failure = normalisation or §1 error,
  stop). idealstar cross-check at 𝔭 | 3 optional, same
  corrected form as at 2 (`idealstar(nf, 𝔭^(2e_𝔭+1), 2, 2)`
  + valuation strip + `ideallog % 2`; cycmod does not
  quotient by squares).
- Cost: `nfhilbert` calls at 𝔭 | 3 of the same order as the
  σ stage; stage-timed in log. At 3∣t curves `c_3` is
  currently symbolic in several pipelines — the exporter
  computes decomposition at runtime, so Σ_3 does not wait
  on the field-data drafts, but the rank gate `2c_3` must be
  read from the export, not from a pipeline table.

Retrofit warning, same as σ: add Σ_3 to all four exporters
(C7/C13/C19/general) **before** their first real runs.
Branch B does not need Σ_3 for its slice (y ≡ 20 mod 36
gives `v_3(y) = 0`, μ_3 image is the endgame disk, not a
singleton — that is the Coleman p = 3 setup, different
computation), but exporting Σ_3 there is harmless and the
general exporter is shared; do not fork the schema by branch.

## 4. Auxiliary primes: two-cover local obstruction

If `r_slice ≥ 1`, surviving δ classes (at most
`2^{r_slice}` coset elements; marginal s = t−2 ≤ 19, and
after §1 cuts `r_slice` is expected small — if it is not,
that itself is data: log it and re-plan) are tested at
auxiliary primes ℓ ∉ S, ℓ odd, good reduction:

- Compute `μ_ℓ(C(Q_ℓ))` as a finite set of pairing vectors:
  enumerate residue disks mod ℓ, subdivide mod ℓ^k until μ
  is provably constant on each subdisk (valuation criterion:
  `y` varying in a disk where `y − θ` has constant valuation
  in each component and the ratio of two values is
  `1 + 𝔪` componentwise; Weierstrass disks, where
  `v_𝔭(y − θ) > 0` for some 𝔭 | ℓ, need the BS §4
  LocalImage treatment, not naive enumeration — flag disks
  where constancy is asserted vs proved, per disk).
  Note `μ_ℓ(C(Q_ℓ))` is generally a proper subset of the
  affine coset `d0_ℓ + Im δ_ℓ`: the Selmer condition only
  sees the coset, two-cover descent sees the subset. That
  gap is the whole point of the auxiliary test, and it is
  also why good primes ℓ ∉ S, whose local condition is
  automatic for repo Selmer, can still kill classes here.
- A surviving δ dies at ℓ if `ρ_ℓ(δ) ∉ μ_ℓ(C(Q_ℓ))`
  (pairing-vector membership, verifier-recomputed).
  Pre-register the ℓ list and budget before running:
  smallest good ℓ with `#C(F_ℓ)` small and decomposition
  type giving `dim K_ℓ*/K_ℓ*2 = 2c_ℓ` large enough to
  separate classes (heuristic only); cap total ℓ tested
  (e.g. ℓ ≤ 200, or first 30 good primes) and record every
  ℓ tried, including non-kills, so exhaustion is citable.
  No silent prime shopping beyond the cap: exceeding it is
  a named escalation to MW sieve with cosets, not more ℓ.
- Covers `D_δ` themselves (BS §3 quadratic forms,
  `P^{2t−2}` model) are **not** constructed unless a δ
  survives the full ℓ budget: genus of `D_δ` is
  `2^{2g}(g−1)+1`-scale, Chabauty on the cover is not a
  plan at these genera, and local solvability of `D_δ` is
  exactly the μ-image membership test above. Constructing
  `D_δ` buys nothing until a Brauer–Manin / descent-on-cover
  step is staffed, which it is not (no Magma).

Outcome shapes: all non-d0 δ killed at auxiliary ℓ ⇒
slice-singleton conclusion as in §1, with the ℓ list and
per-δ killing prime as certificate data. Some δ survive ⇒
those classes are genuine everywhere-locally-solvable
slice two-covers; remaining routes are MW sieve hybrid,
CT pairing on the surviving directions, generator
realisation, or park — per marginal fallback §6, with the
surviving list as the exact input. A δ surviving is not a
rational point and must never be reported as one.

## 5. Completeness: K(S,2) ambient and ker ψ

Everything in §§1–4 computed inside `U_S` is complete iff
`Sel_fake = Sel` on the relevant coset, i.e. iff no
`ker ψ` class lifts to a slice two-cover. Bruin–Stoll's
algorithm (§6, FakeSelmerSet) computes in the full ambient
`H_Q(S) ⊆ K(S,2)`: S-unit part plus representatives for
`Cl_S(K)[2]` via ideal classes `I` with `I^2` principal up
to S-ideals, norm condition imposed, then local conditions.
Repo status per curve decides which computation is owed:

- Exporter run with certify flag CERTIFIED /
  CERTIFIED-QUOTIENT and trivial class group: `Cl_S[2] = 0`
  in effect, `U_S = K(S,2)`, §§1–4 complete as stated.
  Quote the flag.
- GRH-CONDITIONAL trivial class group: §§1–4 complete
  modulo GRH; conclusion labelled GRH-conditional, stays
  OPEN in obligations, same discipline as rank bound.
- Class group nontrivial or uncertified (expected at large
  Branch A t, e.g. t = 18/21 where bnfcertify is not a
  plan): owed either (a) `Cl_S(K)[2]` representatives added
  to the ambient basis (export schema extension: ideal
  representatives, norm-check, local pairing rows for the
  extra columns — Σ_2/Σ_3/auxiliary-ℓ machinery unchanged,
  only more columns), or (b) an explicit `ker ψ` bound /
  obstruction computation showing no extra class satisfies
  (1.1) + local conditions. Option (a) is the BS algorithm
  and is preferred: it makes the slice set computation
  unconditional on class-group triviality, at the cost of
  `bnfinit` class-group data (GRH-conditional units/class
  group still labelled as such; `bnfcertify` quotient mode
  upgrades the class-group part only, per
  `wall1_bnfcertify_semantics.md`).
- t = 20: S itself is not writable until C70 splits
  (ECM gate in t20 pipeline); slice computation queues
  behind that, no partial-S version is meaningful (omitted
  bad prime = wrong local conditions, 269 lesson).

## 6. Lean / export consequences

- New labelled fields, fused into the Coleman cert C1
  discharge shapes (marginal fallback §8 lists three; this
  adds a fourth, labelled, never conflated):
  `slice_singleton_of_fake_selmer`: finite F2 checks
  (`r_slice = 0` from exported Σ_2/Σ_3/kernel basis,
  auxiliary-ℓ kill list if used) + labelled theory fields
  (BS §2 μ-map and slice-singleton local computation §1,
  B1/B2a identification of non-{2,3} conditions,
  completeness flag §5) ⇒ `∀ slice s, μ(s) = d0`-shaped
  conclusion in whatever abstract vocabulary the Stoll
  packaging (A) adopts; Coleman consumption then needs the
  factor-2 gate arithmetic of §1, stated in the field
  docstring, not assumed from saturation shape.
- Export must include: `sigma3*` block (§3), `r_slice`,
  surviving δ ambient coordinates, auxiliary-ℓ table
  (ℓ, disk partition depth, μ-image pairing vectors,
  per-δ verdict) if §4 ran, completeness provenance
  (certify flag + ambient type `U_S` vs `K(S,2)`).
  Verifier recomputes all F2 linear algebra and membership
  tests; mutation tests for Σ_3 block analogous to σ.
- Obligations: one row per gate invoked per t (Σ_3 rank
  gate, r_slice outcome, auxiliary-ℓ budget outcome,
  completeness route), closing evidence named; conditional
  (GRH) results stay OPEN. Naming: obligation rows and Lean
  fields must say `slice_fake_selmer` / `two_cover`, never
  bare `fake_selmer`, per §0 collision.

## 7. Kill criteria / gates

- G0-slice: pairing vector of slice representatives ≠ that
  of `−z` at 2 or 3 ⇒ §1 singleton claim or normalisation
  wrong; stop, do not proceed to Σ_3 interpretation.
- Σ_3 rank gate `rankAug3 < 2c_3` after fallback pool ⇒
  local coordinates at 3 incomplete; r_slice is an upper
  bound only, label it so, do not claim singleton.
- `r_slice ≥ 1` and auxiliary-ℓ budget exhausted with
  survivors ⇒ two-cover route exhausted at this t; escalate
  MW sieve / CT / park with surviving list as evidence.
- Completeness route (a) infeasible (class group data
  unavailable at deg 35/41) and (b) unbounded ⇒ slice
  conclusion conditional only; record as such, do not
  upgrade.
- Marginal ker at t = 8 pilot with `r_slice ≥ 2`: slice
  cut is weak in this family; re-plan machinery for larger
  t before their CAS slots (same trigger role as marginal
  §7 pilot rule).

## 8. Sources

- Bruin–Stoll, *Two-cover descent on hyperelliptic curves*,
  Math. Comp. 78 (2009) 2347–2370, arXiv:0803.2052: §2
  fake Selmer set definition + odd-degree Remark 2.1, §3
  two-covers and Thm 3.4 (`Sel_fake = Sel^(2)(C)/⟨ι*⟩`),
  Prop. 3.3 (ι* trivial, odd degree), §4 local image of μ
  (Lemma 4.3 unramified criterion), §6 FakeSelmerSet
  algorithm, §8 rational points when `C(k) ≠ ∅`.
- Repo: `branchA_marginal_ker_fallback.md` §§0–8,
  `stoll_bypass_design.md` §§1–3 (σ-matrix, cond1, §2 disk
  computation), `wall1_fake_selmer_reconstruction.md`
  §§1–4 (normalisation, D0 anchor, fake vs true, ψ),
  `sigma_export_patch.md` (augmented-column rank gate),
  `user_sigma_snippet_audit.md` (idealstar corrected form),
  `wall1_bnfcertify_semantics.md` (certify flags).

## Friction footer

Slowed by: the three-way "fake Selmer" naming collision
(repo S-unit subgroup vs true Jacobian Selmer vs BS set of
covers) — the marginal fallback and Stoll design use
"consumes fake Selmer, robust to ker ψ" in a sense that is
only correct for the BS/`K(S,2)` object, while the exporter
computes the S-unit object; reconciling which robustness
claims survive took the primary source (BS §2–§3) plus the
reconstruction §4 inclusion direction. Guessed: `r_slice`
small after 2,3 cuts (no Σ data at any Branch A t yet; C13
cond1 and t8 pilot are first measurements), auxiliary-ℓ
kill rate within budget, μ-image disk-constancy depth at
small good ℓ, `Cl_S[2]` representative cost at deg ≥ 31.
Rule that would help: every brief/export/obligation naming
"fake Selmer" states which of the three objects (§0) and
the ambient (`U_S` vs `K(S,2)`) plus certify flag in the
same line; slice/local-image briefs state the exact local
set (`C(Q_v)` vs slice subdisk) whose μ-image is being
computed, since the singleton-vs-coset distinction at
v = 2,3 is where the tiebreaker lives.
