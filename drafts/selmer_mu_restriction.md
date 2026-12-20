# Slice-restricted local conditions μ₂, μ₃ — Branch A y ≡ 0 (mod 12)

Date: 2026-12-19. Swarm agent 1/10, disjoint scope (this file
only). No Lean, no git, no heavy CAS. Design only; no Selmer
matrix has been computed at any Branch A t yet, so nothing
below claims a kernel dimension. Uncommitted; focus = closing
H2. Inputs: per-t pipelines `drafts/branchA_t*_pipeline.md`
(t=8 pilot: `branchA_t8_selmer_pipeline.md`),
`wall1_c7_selmer_pipeline.md` §5 (beta generation / pairing
rows), `stoll_bypass_design.md` §§1–3,
`branchA_marginal_ker_fallback.md`, `cassels_tate_target.md`.
Suggestion under design (Jason, 2026-12-19): restrict μ₂ and
μ₃ to the Branch A slice v₂(y) ≥ 2, v₃(y) ≥ 1 instead of all
Q_p-points; if a curve still lands at dim = t−2, Bruin–Stoll
fake 2-Selmer / two-cover descent is the tiebreaker.

## 0. Headline — what this buys, and what it does not

1. **It does not bound rank.** The restricted kernel
   `Sel^A` below is a subgroup of (fake) Selmer cut out by
   stricter local conditions at 2 and 3. `dim Sel^A ≤ t−3`
   does **not** imply `rank ≤ t−3`, does not discharge the
   Exact-3 threshold, and must never be exported or quoted
   as a Selmer dimension. A marginal `ker M = t−2` that
   drops to `t−3` under restriction is still marginal for
   classical Chabauty. This is the one misreading to
   pre-register against.
2. **What it does buy is Stoll cond1 and sieve strength.**
   Every Branch A point `P` (y ≡ 0 mod 12) has
   `δ(i(P)) ∈ Sel^A` by construction, so in Stoll Thm 2.1
   (`stoll_bypass_design.md` §1) the element the proof
   actually feeds through cond1/cond2 already lies in the
   restricted group. Cond1 only needs
   `ker(σ|_{Sel^A}) ⊆ ⟨d0⟩` and cond2 only needs
   `im(σ|_{Sel^A})` — both strictly easier than the
   unrestricted versions. This is a proof-adaptation of
   Stoll, not Stoll verbatim: label it S1a′ in the bridge,
   do not cite Thm 2.1 as covering it directly.
3. **At v=2 the restriction is maximally strong, for free.**
   On the slice disk y ≡ 0 (mod 4), μ₂ is constant:
   `μ₂(i(P)) = σ(d0)` for all P (valuation computation in
   `stoll_bypass_design.md` §2, Branch A analogue noted
   there: `(y−θ)/(−θ) = 1 − yz`, `v(yz) ≥ 2e+2 > 2e`,
   `e = 2t−1`, so the ratio is a local square). Hence the
   restricted local image at 2 is 1-dimensional,
   `Im_A δ₂ = ⟨σ(d0)⟩`, versus `dim Im δ₂ = g = t−1`
   unrestricted. The v=2 block gains `g−1 = t−2` extra
   independent rows, and satisfying them is *equivalent* to
   `σ(α) ∈ {0, σ(d0)}` — i.e. the restricted v=2 condition
   already encodes the conclusion cond1 wants. Expect
   `dim Sel^A` to drop by up to `t−2` from the v=2 block
   alone; whether it drops that far is data, not a claim.
4. **At v=3 the gain is unknown and t-dependent.** Slice
   disk y ≡ 0 (mod 3) only (Branch A gives no mod-9
   condition). Restricted beta span `dim Im_A δ₃` must be
   computed per t; gain = `dim Im δ₃ − dim Im_A δ₃` extra
   rows. 3∤t (3 unramified, anchor in S) and 3∣t (3 wild,
   c₃ symbolic in several pipelines) are different regimes;
   do not transfer a span dimension between them.

## 1. Definitions (pinned normalisation, as pipelines)

Curve `C_t`, genus `g = t−1`, `K = Q[z]/(g_{2t})`,
`θ = 1/z`, `δ([P−∞]) = y(P) − θ` mod squares (repo
normalisation; D0 = (0,0), `δ(D0) = −z`, N(−z) = 4).
Ambient `U_S` / fake-Selmer matrix `M` exactly as the
per-t pipeline (norm rows + local pairing rows at each
v ∈ S_fin, beta-generated per C7 §5.2). Nothing in the
ambient, S set, or normalisation changes.

For v ∈ {2, 3} define the slice disk and restricted image

    X_v   = { P ∈ C_t(Q_v) : v_p(y(P)) ≥ a_v },
            a_2 = 2, a_3 = 1        (y ≡ 0 mod 4, resp. mod 3)
    Im_A δ_v = span{ δ_v(i(P)) : P ∈ X_v }  ⊆  Im δ_v ⊆ ker N_v

and the restricted (slice) Selmer group

    Sel^A = { α ∈ U_S : norm conditions hold;
              α ⊥ Im_A δ_v for v ∈ {2,3};
              α ⊥ Im δ_v   for v ∈ S_fin ∖ {2,3} }

where ⊥ is the Cassels pairing `<α,β>_v = 1` of C7 §5.1.
Then `δ(i(P)) ∈ Sel^A` for every rational Branch A point P,
and `Sel^A ⊆ Sel_fake`, with equality iff both restricted
spans equal the unrestricted spans (not expected at v=2
for t ≥ 6, by §0.3).

**Normalisation gate (do first, cheap).** The restriction is
a condition on the *desk* base coordinate y. The exporter
beta search parametrises candidates by a rational `y0` with
a local-square test on `f(y0)` (C7 §5.2). Before any
restricted run, verify in the exporter header that its `y0`
*is* desk y (same model, same square test the unrestricted
span targets were calibrated against), and that `y0 = 0`
gives D0. If the beta parametrisation's coordinate differs
from desk y by the model transform, the conditions
`v₂(y0) ≥ 2`, `v₃(y0) ≥ 1` must be translated through that
transform first — restricting the wrong coordinate silently
computes a different subgroup that slice points need not
lie in, and every conclusion below collapses. Record the
translation (or identity) in the export provenance.

## 2. Matrix construction — rectangular, appended, never replacing

Keep the unrestricted stacked matrix `M` as the canonical
export (threshold/marginal read off it, §0.1). Build the
restricted matrix `M_A` by *replacing only the v=2 and v=3
local blocks* with restricted blocks:

    rows_v^A = dim ker N_v − dim Im_A δ_v      (v = 2, 3)
    rows_v^A ≥ rows_v,  gain_v = dim Im δ_v − dim Im_A δ_v

`M_A` is rectangular (more rows than ambient columns);
`ker M_A ≅ Sel^A` in ambient coordinates. Construction via
the existing machinery, no new CAS stage:

- **Beta generation, restricted.** Same search as C7 §5.2
  with the extra filter `v_p(y0) ≥ a_v` on candidates
  (v=2: y0 divisible by 4 in desk coordinates; v=3: y0
  divisible by 3), same local-square test, same isotropy
  assertion on the chosen betas. Witnesses exported with
  the valuation condition recorded per witness.
- **Span dimension is measured, not targeted.** Unrestricted
  span has the maximal-isotropy target `dim Im δ_v`;
  restricted span has no such target — the search stops
  when the candidate pool (pre-registered range, then
  rational `y0 = a/p^k` extension as in C7 §5.2) stops
  increasing the span, and the achieved `dim Im_A δ_v` is
  exported as data with the pool description. A short span
  from a thin pool *overstates* the gain (rows cut classes
  that genuine slice points would not cut) — this is the
  main correctness risk, see §4.
- **Rows from orthogonal complement.** Restricted rows are
  a basis of `(Im_A δ_v)^⊥` inside `ker N_v`, realised as
  pairing functionals `<α, β>_v` for β ranging over a
  complement basis — equivalently: take the unrestricted
  beta basis, extend the restricted betas to a basis of
  `Im δ_v`, and add pairing rows against the extension
  vectors' duals. Implementation detail for the exporter
  agent; the invariant to assert is
  `rank(rows_v^A) = dim ker N_v − dim Im_A δ_v` and
  `d0 ∈ ker M_A` (D0 is a slice point: y=0; failure =
  normalisation or span bug, stop).
- **v=2 shortcut / cross-check.** By §0.3,
  `Im_A δ₂ = ⟨σ(d0)⟩`, so restricted v=2 rows can be
  generated directly as a basis of `⟨σ(d0)⟩^⊥` from the
  σ-pairing matrix already exported (`stollSigma` block),
  without beta search. Run both routes at the t=8 pilot
  and assert agreement of `ker M_A`; disagreement
  localises the bug to beta span vs σ data. Thereafter the
  σ route is primary at v=2 (cheaper, no pool-thinness
  risk), beta route is the audit.
- **v=3 subdisk refinement (optional, labelled).** Branch A
  also gives y > 2000 and y ≡ 0 (mod 12) jointly, but no
  finer 3-adic condition; do not restrict to y ≡ 0 (mod 9)
  — that would exclude genuine slice points with
  v₃(y) = 1. If the v=3 gain is 0, that is the answer for
  v=3; the v=2 gain stands alone.

## 3. Pre-registered outcomes and what each licenses

Read `s = ker M` (unrestricted, threshold t−3, marginal
t−2) and `s_A = ker M_A ≤ s` together. Per t, in order:

1. `s ≤ t−3`: threshold pass as before; restriction is
   unnecessary. Still export `s_A` if computed (free
   cond1 insurance), do not spend a CAS slot on it.
2. `s = t−2` (marginal), `s_A ≤ t−3`: **not** a threshold
   pass (§0.1). Licensed conclusions: Stoll cond1/cond2
   tested on `Sel^A` (S1a′ bridge), MW-sieve class set for
   slice points has dim `s_A`. Coleman rows still need
   Stoll promotion or generators; annihilator dimension is
   governed by rank, not `s_A`.
3. `s_A = 1`: `Sel^A = ⟨d0⟩` (assert d0 spans it). Then
   every Branch A point has `δ(i(P)) ∈ {0, d0}`, i.e.
   `i(P) ∈ 2J(Q)` or `D0 + 2J(Q)` (δ injective mod 2J,
   J(Q)[2] = 0 — labelled bridge). This is the strongest
   sieve outcome; combined with Stoll cond2 halving it is
   the cleanest Coleman input short of rank 1. Do not
   state it as rank 1.
4. `s_A = s` (no gain): restriction bought nothing at this
   t — possible only if restricted spans equal unrestricted
   spans, contradicting §0.3 at v=2 for t ≥ 6; treat as a
   bug signal (normalisation gate §1, or beta pool spanning
   non-slice classes), diagnose before believing.
5. `d0 ∉ ker M_A` at any point: bug, stop (§2).

Heuristic prior (labelled guess, not data): v=2 gain alone
is `t−2` extra rows against a marginal kernel of dim
`t−2`, so outcome 3 is plausible at many t *if* the extra
rows are independent on `ker M`. They need not be: rows
act through σ, and `ker(σ|_{Sel})` is exactly what cond1
measures — `s_A = 1 + dim ker(σ|_{Sel})`-ish at v=2-only
restriction. So outcome 3 ⟺ cond1 already held. The
restriction does not manufacture cond1; it packages it as
a kernel computation and adds the v=3 cut on top. State it
that way in STATUS; do not oversell as new rank evidence.

## 4. Correctness risks specific to the restriction

- **Pool thinness (§2).** `Im_A δ_v` computed from found
  betas is a subspace of the true restricted image; rows
  from its orthogonal complement are then *too many*, and
  `Sel^A` computed is *too small* — slice points could be
  cut. Mitigations: v=2 σ-route (exact, §0.3 proof);
  v=3 span must be certified complete, not just maximal
  in pool — e.g. dimension argument from the disk's
  residue structure, or saturation: span stable under
  pool extension by pre-registered factor + rational
  candidates. Until certified, v=3-restricted results are
  labelled `span-uncertified` in provenance and license
  only outcome-2-style conclusions conditionally.
- **Fake vs true, again.** `Sel^A ⊆ Sel_fake`; if
  ker ψ ≠ 0 unresolved, true slice classes could exceed
  `Sel^A`? No — δ(i(P)) for rational P lands in the fake
  group as exported (D0 does), and the restricted local
  conditions are conditions on that class; ker ψ concerns
  Selmer classes with no rational point. Stoll/sieve use
  is robust to ker ψ for the same reason as unrestricted
  Stoll. Rank conclusions remain blocked by ker ψ exactly
  as before; restriction changes nothing there.
- **Two-cover tiebreaker scope.** Bruin–Stoll fake
  2-Selmer / two-cover descent tests whether individual
  (true) Selmer classes come from rational points by
  refining to covers and checking local solubility. It is
  the right tiebreaker when `s = t−2` and one needs to
  know whether the extra dimension is Sha or rank — but
  it operates on Selmer classes, not on `Sel^A`, and its
  cost/feasibility at genus up to 20 without Magma is
  unassessed in repo. Order of spend at marginal t:
  restriction (this file, near-free, reuses export) →
  Stoll cond1/cond2 on `Sel^A` → generator search
  (parity-targeted) → two-cover/CT as last resorts
  (`branchA_marginal_ker_fallback.md` §§2–6 ordering,
  with restriction inserted as new step 1.5). Do not staff
  two-cover before the t=8 pilot prices the cheaper steps.
- **Slice definition drift.** Branch A is y ≡ 0 (mod 12),
  y > 2000, 6 ≤ t ≤ 21. Restriction uses only the mod-12
  part. If assembly restatement ever changes the slice
  (e.g. y ≡ 0 mod 12 split by mod 8), `a_v` and X_v must
  be re-derived; export the slice predicate verbatim in
  provenance so a stale restriction is detectable.

## 5. Export schema additions (general exporter, pre-run)

Add to schema v2 as a sibling block `sliceRestriction`
(next to `stollSigma`), computed in the same run — retro-
fitting costs a second CAS run at the largest primes:

    slicePredicate        "y%12==0" verbatim + a_2, a_3
    betaCoordNormalisation  identity/translation vs desk y (§1 gate)
    restrictedSpanDims    {2: dim Im_A δ_2, 3: dim Im_A δ_3}
    restrictedWitnesses   per beta: v, y0 num/den, v_p(y0),
                          square certificate (as localWitnesses)
    spanCertified         {2: true (σ-route/proof), 3: bool + method}
    matrixA               rows of M_A (rectangular) + rowLabelsA
    kerADim, kernelBasisA, d0InKerA (assert true)
    sigmaRestricted       Σ restricted to kernelBasisA,
                          kerSigmaADim, cond1A bool
    gain                  {2: gain_2, 3: gain_3}

Verifier recomputes: `ker M_A` from matrixA, `d0 ∈ ker M_A`,
`kernelBasisA ⊆ ker M` (restriction only cuts),
witness valuations `v_p(y0) ≥ a_v`, cond1A from
sigmaRestricted. Mutation tests: flip a matrixA entry,
drop the v=3 block, misstate kerADim — all must fail.
RESULT line appends `kerA=<s_A> gain2=<> gain3=<> cond1A=<>`.
Exploratory-first pattern applies: restriction block is
exported even when unrestricted ker is marginal/over
threshold (`SELMER_THRESHOLD=99` run), since outcome 2/3
is precisely the marginal case.

Lean shape: no new bridge structure. `Sel^A` data enters
as labelled sub-fields S1a′ (restricted cond1) alongside
S1a–S1c in the Coleman C1 discharge; matrixA kernel
identities are F2KernelCert-shaped (rectangular variant:
projection identities with `M_A` in place of `M`, kernel
dim `s_A`). Per-field obligation rows at structure
creation, per agents.md rule.

## 6. Pilot order

1. t=8 (pilot, 3 unramified): unrestricted export first
   (already queued); restriction block in same run;
   v=2 both routes asserted equal; v=3 span + certification
   method priced. Success = schema + verifier green,
   whatever `s_A` is.
2. t=6 (3∣t template, threshold 3, marginal 4): v=3 wild
   regime; restriction gain at 3 measured here before any
   larger 3∣t curve spends.
3. Remaining Branch A in pipeline queue order; restriction
   block mandatory in every exporter invocation from now
   (pre-run gate, same status as σ-matrix).
4. Branch B analogue is *not* this file: slice
   y ≡ 20 (mod 36) gives v₂(y) = 2 exactly and
   y ≡ 2 (mod 9); μ₂ constancy already used there
   (Stoll §2). A μ₃ restriction to y ≡ 2 (mod 9) is a
   separate design if C13/C19 cond1 needs it.

## Friction footer

- Slowed by: normalisation ambiguity in beta parametrisation
  (desk y vs exporter y0 vs model transform) — §1 gate
  exists because the drafts do not state the identification
  in one place. Guessed: v=3 restricted span behaviour
  (no data; §0.4/§3 prior labelled), two-cover feasibility
  at genus ≤ 20 without Magma (unassessed, §4).
- Rule that would help: local-condition briefs state the
  slice predicate, the coordinate it constrains, and
  whether the resulting group bounds rank or only slice
  point classes — the rank-vs-slice distinction (§0.1) is
  exactly where a restricted kernel gets misquoted as a
  threshold pass.
