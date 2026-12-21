# swarm108 — enlarged-Γ cond2 vacuity feasibility: t18 + C19

Date: 2026-12-21. Light only: no git/Lean/heavy/GHA run by author;
one light Python recomputation (EXIT:0, ~6s) via
`drafts/mumford_gap.py:Slice` / `drafts/orbit_coords.py` machinery.
H2 OPEN; `delta_paid=0`, `closes=0`. Nothing here closes t18 or C19,
and no cond2 statement of any sign is made for t18.

## 0. Verdict

**Enlarged-Γ cond2 vacuity is NOT feasible at either slice today.
Both are exactly one independent generator short.** The reported
spans verify: **t18 span 10/11, C19 span 5/6** (gap 1 each), so
π₂(Γ_enlarged) is an index-2 subspace of im σ at both slices, not
equal to it. One further rational divisor class whose kernel coords
lie outside the current span flips each slice to the C13/t15
situation (`tag=im_eq_pi2Gamma_enlarged`, swarm105/107); until then
cond2 still needs a q computation (t18) or rests on the already
landed q row (C19).

Provenance correction to the brief: the span raises are not
"crack19" — crack19 (ternary deg 5..12) is the search machinery.
C19 4→5 is **crack20** (sparse u, EXIT:0 on record in its header);
t18 9→10 is **crack21** (ternary deg 13..16, EXIT:0 on record in
its header). Quote those names.

## 1. Criterion (why gap 1 = not vacuous)

Cond2 is `q(i(X)+Γ) ∩ im(σ) ⊆ π₂(Γ)` (swarm105 §0). Enlarged-Γ
vacuity holds iff the Γ-basis kernel coords span all of F₂^s
(s = kerDim), for then π₂(Γ_enlarged) = im(σ) as sets and the
inclusion holds for every q-set Y, computed or not. At span s−1
with rank σ = s (both slices, §2), π₂(Γ_enlarged) = σ(span) has
index exactly 2 in im σ, and cond2 becomes the genuine statement
that no q value lands in the missing coset. That is a q/halving
obligation, not vacuity; no qSet may be fabricated for the
enlarged tag (swarm105 §2 refusal rules, implemented swarm107).

## 2. Verification (recomputed, not transcribed)

Inputs present on disk and used: `drafts/t18_selmer_fast_v3.json`
(sha256 `4ae025ab…c40850`), `drafts/c19_selmer_export.json`
(sha256 `af8a7938…c3286`), orbit coords recomputed from the
exports (D0 calibration asserted inside `Slice`), crack20/21 hit
u-polynomials from their headers. Span, π₂ and im σ below are
re-derived by enumeration from `sigmaMatrix` + coords, not read
from any summary.

| slice | s=kerDim | localDim | rank σ | kerSigmaDim | span | \|π₂(Γ_enl)\| | \|im σ\| | π₂=im σ? |
|---|---|---|---|---|---|---|---|---|
| t18 | 11 (=kerDimUpper) | 37 | 11 | 0 | **10/11** | 1024 | 2048 | **no, index 2** |
| C19 | 6 (kerDimUpper **7**) | 39 | 6 | 0 | **5/6** | 32 | 64 | **no, index 2** |

- t18: orbit+D0 span 9 (D0, D3, D5, D6, D7, D9, D11, D12, D18,
  D33, D35, D36 coords; greedy basis D0,D3,D5,D6,D7,D9,D11,D12,
  D18). Crack21 deg-14 u = `[1,1,0,1,0,0,1,-1,0,0,0,1,0,0,1]`
  (coeffs low→high) has kernel coords `[1,0,0,1,0,1,1,1,0,1,0]`,
  matching its header, raising span 9→10; σ-rank on the enlarged
  span is 10. Exact-norm corroboration: Norm(f₁₈ mod u) =
  933267001237561 = 30549419². The deg-15 hit raises nothing
  further (same new direction mod base, as its header says), but
  **its header coords `[0,1,0,0,1,0,1,0,0,0,0]` do not match
  recomputation from its header u, which gives
  `[0,1,0,0,0,1,1,1,0,1,0]`** (Norm = 122171941197109772721 =
  11053141689², so u is a genuine hit; one of the two transcribed
  vectors is wrong). Span verdict is unaffected (deg-14 alone
  raises, coords verified), but the deg-15 record must not be
  quoted until adjudicated.
- C19: orbit+D0 span 3 (D0, D5, D7, D35, D37); D14 (u = Φ₁₄,
  v = 1+2y²+2y⁴, exact division re-verified here) coords
  `[1,1,0,1,0,0]` raise to 4; crack20 u = y⁷−y⁶−1,
  v = −29−24y−18y²−14y³−10y⁴−8y⁵−34y⁶ (exact division
  u | v²−f₁₉ re-verified here), coords `[1,1,1,1,1,1]`, raise
  to 5. Greedy basis: D0, D5, D7, D14, crack20. σ-rank on span 5.
- Missing direction, exact: the annihilator of the current span
  is w = e₁₁ at t18 (span = {c : c₁₁ = 0}; missing coset rep
  e₁₁, σ(e₁₁) ∉ π₂ verified) and w = e₅+e₆ at C19
  (span = {c : c₅+c₆ = 0}; rep e₅, σ(e₅) ∉ π₂ verified).
  **A closing generator is exactly a rational divisor class with
  w·coords = 1** (t18: last coord 1; C19: coords 5,6 of opposite
  parity). That is the screening test for any future hit claim.

## 3. What the partial span does buy (not vacuity)

- π₂ grows from 2 (Γ=⟨D0⟩) to 1024 (t18) / 32 (C19); the cond2
  exclusion burden shrinks from 2046 to 1024 elements at t18 and
  from 62 to 32 at C19 — i.e. a halving/q run against Γ_enlarged
  must exclude exactly one coset of π₂ in im σ instead of
  everything outside {0, σ(d0)}. Whether that reprices halving
  depth/N at t18 is **not** assessed here; the t18 diag/prod
  wrapper defects and prod-cap Jason decision (swarm93/96) stand
  unchanged, and no cond2 row has landed at t18.
- C19 cond2 is already landed via the q_computed route (halving
  cond2=1, verifier ok=1, bridge row; GRH=1, isoUsed=1). Enlarged
  vacuity there would only retire the S1b/q dependence, as at C13;
  it is not needed for cond2 and must not displace the landed row.
- If a closing generator lands at t18: the slice is otherwise
  clean for the swarm105/107 pattern (isoUsed=0,
  kerDimUpper=kerDim=11, omittedModelBadPrimes=[], kerSigmaDim=0),
  so an enlarged row is a registry extension + orbit-style
  verifier artefact + serialized Lean check, with
  |π₂|=|im σ|=2048 enumeration (37-bit vectors; larger than
  t15's 32×31 — split per-row if the check balloons, phi-t10
  precedent). At C19 a closing generator is **not sufficient**:
  isoUsed=1 / kerDimUpper=7 means the computed kerDim=6 kernel
  may be one dimension short of the true kernel, and the
  swarm105 §2 rules refuse enlarged emit at isoUsed≠0; the iso
  row must be discharged first, else "full span" is full only
  inside a possibly-deficient kernel.

## 4. Missing artefacts (named, owed before any enlarged row)

1. **Closing generator at each slice** (the gap-1 class above);
   searched-and-absent boxes are crack19/20/21's stated spaces
   only — absence there is not a height bound.
2. **t18 crack21 (u,v) record**: headers give u + coords but no
   v for either t18 hit, so the exact-division certificate
   u | v²−f₁₈ is not on disk (norm-square corroboration above
   is a filter, not the certificate); plus the deg-15 coords
   transcription mismatch in §2 to adjudicate. C19 records are
   complete (D14 and crack20 (u,v) both verified here).
3. **Orbit-cond2 verifier artefact for t18/C19**: none exists —
   `drafts/orbit_cond2.py` SLICES=(13,15) and the swarm105
   verifier artefact covers C13/t15 only. A t18/C19 analogue
   (basis coords, span/π₂/im-σ re-derivation, mutations) is owed
   before generator work, per swarm103 §4 pattern.
4. **Generator registry**: `drafts/gen_cond2_bridge.py` ENLARGED
   is exactly {c13, t15} and refuses other slices by design
   (swarm107); t18/C19 rows need their own spec pins (Selmer
   sha256 in §2, basis coords, label pins) — no silent
   generalisation.
5. Coleman logs of the new basis generators, independence/
   saturation in J(Q), and S1c basis-only wording remain owed
   lanes even after a closing hit (swarm107 ceilings).

## 5. Ceilings, whole

GRH=1 at both slices (certifyMode/Result=0/0 in both Selmer
exports; bnfcertify never run at C19, certify owed at t18) —
every span/π₂/im-σ number here is relative to the
GRH-conditional computed kernel, and delta_class/GRH removal is
untouched (`delta_paid=0`). C19 additionally: isoUsed=1,
kerDimUpper=7 — never quote bare kerDim=6, and span 5/6 is 5
inside the computed kernel, potentially 5/7 against the true
one. t18: isoUsed=0, kerDimUpper=11, omittedModelBadPrimes=[].
Cond1 holds at both (kerSigmaDim=0, exporter/verifier-recomputed
per provenance); enlargement buys nothing for cond1 here.
Known-span dims lower-bound rank only given the δ formula and
the computed-kernel identification; saturation is not computed.
No q was computed, no Y exists for the enlarged Γ at either
slice, and none may be attached to the enlarged tag. H2 OPEN,
`closes=0`; t18 cond2 remains unlanded by any route, C19 cond2
rests solely on its landed q_computed row.

RESULT swarm108_t18_c19_enlarged_feasibility t18_span=10/11 c19_span=5/6 gap=1,1 pi2_index_in_imSigma=2,2 vacuity_feasible=0,0 closing_test_t18=c11=1 closing_test_c19=c5+c6=1 crack21_deg15_coords_mismatch=1 t18_uv_record_missing=1 orbit_verifier_artefact_missing=1 generator_registry={c13,t15} grh=1,1 c19_isoUsed=1 c19_kerDimUpper=7 delta_paid=0 closes=0 EXIT:0

Friction footer: the brief's "after crack19" shorthand mislabels
the provenance (crack20 raised C19, crack21 raised t18; crack19
is shared machinery), and crack21's header carries a coords
vector that does not recompute from its own u — header-only hit
records without (u,v) pairs are how both errors survive. Smallest
fixing rule: every span-raising hit lands as a machine-checkable
(u, v, coords) record (exact division + coords recomputed by an
independent verifier slot) before its span number is quoted in a
brief; briefs cite the raising script, not the machinery. Measure:
next feasibility sheet verifies span from records alone, with
zero header-transcription mismatches.
