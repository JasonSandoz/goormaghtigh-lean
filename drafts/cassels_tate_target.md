# Cassels–Tate pairing from Selmer data: rank target count, PARI feasibility

Date: 2026-12-19. FOCUS H2 swarm, disjoint scope: this file only.
No Lean run, no git, no heavy CAS. Uncommitted until walls finished.
Context: `drafts/mw_generators_rank_gt1.md` §3.3 (this file
expands and **corrects** it), `drafts/wall1_c7_selmer_pipeline.md`
§§5–6, `drafts/wall1_c13_selmer_pipeline.md` §§6,8,
`drafts/wall1_c19_selmer_pipeline.md`, export scripts
`drafts/c{7,13,19}_selmer_export.gp`.

## 0. Headline

1. **The naive matrix is identically zero.** For Selmer
   representatives `α, β ∈ K*/K*²` (S-units, norm a square),
   `∏_v ⟨α,β⟩_v = ∏_v ∏_{P|v} (α,β)_P = 1` by Hilbert
   reciprocity in each component — this is already
   pre-registered test (iii) of the C7 pipeline (§5.1).
   So "CT matrix = local Hilbert symbols of Selmer
   representatives, same `nfhilbert` machinery"
   (`mw_generators_rank_gt1.md` §3.3) computes nothing.
   The Cassels–Tate pairing is **not** a function of the
   exported kernel basis + ambient coefficients alone via
   pairwise symbols; it needs local covering data
   (§2) that the current export does not contain.
2. **Rank formula correction.** With `s = dim Sel⁽²⁾`,
   `r = rank J(Q)` (`J(Q)[2] = 0`, `D0` non-torsion):
   `0 → J(Q)/2J(Q) → Sel⁽²⁾ → Sha[2] → 0`, so
   `s − r = dim Sha[2]`. The Cassels pairing on `Sel⁽²⁾`
   is alternating, its radical contains the image of
   `J(Q)/2J(Q)`, and it induces the Cassels–Tate pairing
   on `Sha[2]`, nondegenerate modulo the divisible part
   of Sha. Hence, writing `ρ = rank` of the pairing
   matrix (necessarily even):
   `s − r = ρ + dim(Sha[2] ∩ Sha_div)`, i.e.
   **`r = s − ρ − dim(radical ∩ Sha[2]) ≤ s − ρ`**,
   equality iff `Sha[2] ∩ Sha_div = 0` (in particular if
   Sha is finite — not known in general for Jacobians,
   so this is a labelled bridge, §4). §3.3's
   "`r = rank of pairing`" has the wrong sign/direction:
   the pairing measures Sha, not rank. Fix that file.
3. **Parity alone already cuts the generator-search
   target by one** (modulo the same radical bridge):
   `s − r` even. C13 (`s = 3` expected): `r ∈ {1,3}`;
   finding **one** extra independent class beyond `D0`
   (`r ≥ 2`) forces `r = 3 = s`, Sha[2] = 0, finite
   index — no CT computation needed. C19 (`s = 6`
   expected): `r ∈ {2,4,6}` (`r ≥ 1` from `D0`, parity
   excludes 1); finding 4 extra independent classes
   (`r ≥ 5`) forces `r = 6`. C7 (`s = 1`): `r = 1`,
   already closed. Branch A t: target is `s − 1`
   independent classes total, not `s`, whenever the
   parity bridge is imported.
4. **PARI feasibility: poor as a primary route.** The
   computable formula (§2) needs Hilbert symbols
   `(α, θ_v)` where `θ_v² = u_v(z)/β ∈ K*` but
   `θ_v ∉ K` in general — i.e. symbols in the quadratic
   extension `K(√w)`, degree `2(2t−1)` = 26/50/74 for
   t = 7/13/19, or a local square-root + local symbol
   algorithm PARI does not expose (`nfhilbert` takes
   elements of the base field only). This is a Rédei-type
   symbol computation, not a reuse of Wall 1 rows.
   Recommendation: **do not staff CT first.** Order:
   parity bridge + generator search to `s − 1` classes;
   Stoll bypass in parallel (`mw_generators_rank_gt1.md`
   §5); CT/visualisation only if search stalls at
   `≤ s − 2` classes **and** Stoll fails (§5 gates).

## 1. What the pairing would buy, per curve

Exact-3/Coleman assembly needs a finite-index subgroup
`H ⊆ J(Q)`, i.e. `rank H = r` certified
(`mw_generators_rank_gt1.md` §§0–1). CT's only role is
setting the target count `r` when search cannot reach
`s` classes. Expected values (brief fake dims, to be
replaced by exported ker dims; all conditional on
`h_K = 1` certifying so fake = true):

| curve | s (exp.) | r range (D0 + parity*) | ρ = s−r (exp. options) | classes to find beyond D0 |
|---|---|---|---|---|
| C7 | 1 | 1 | 0 | 0 (done) |
| C13 | 3 | 1 or 3 | 2 or 0 | 1 forces r=3; 0 + CT ρ=2 forces r=1 |
| C19 | 6 | 2, 4, or 6 | 4, 2, or 0 | 4 forces r=6; fewer + CT sets r |
| Branch A t | s_t (uncomputed) | r ≡ s_t (mod 2)*, 1 ≤ r ≤ s_t | even | s_t − 2 beyond D0 forces r = s_t |

\* Parity and the `ρ` column assume
`Sha[2] ∩ Sha_div = 0` (§4, bridge CT2). Without it:
`r ≤ s − ρ`, `s − r ≥ ρ`, no parity conclusion; search
target reverts to `s` classes for an unconditional
finite-index certificate, or CT gives only an upper
bound on `r` (still useful: `r ≤ s − ρ` plus `r ≥`
classes found can meet in the middle).

Note the asymmetry: CT can prove `r` **small** (Sha
large), search proves `r` **large**. They meet when
`#independent classes found = s − ρ`. For C13 the
interesting CT outcome is `ρ = 2` (r = 1, D0 alone
generates finite index, Coleman rows from D0 only —
much cheaper than finding generators); `ρ = 0` says
search must find the classes (1 suffices by parity).
Either outcome unblocks C13, which is the real value
of computing ρ there. For C19, `ρ = 4` (r = 2) would
likewise collapse the 5-generator search to 1 extra
class; `ρ = 0` leaves the 4-extra-class search.

## 2. Correct formula shape (what data it actually needs)

Standard construction (Cassels; Fisher, visualisation
form): the pairing `⟨α, β⟩_CT ∈ {±1}` is a product
over places of local terms involving a **local point
on the 2-covering of β**, not β itself. In Schaefer
coordinates for `C_t : x²+x = f_t(y)`, odd-degree model,
`K = Q[z]/(g_{2t})`, `δ(D) = u_D(z)` up to the pinned
normalisation factor (`δ(D0) = −z` calibration):

- For each Selmer basis class `β_j` and each place
  `v ∈ S` (outside `S` the term must be shown `= 1`,
  §3), choose a local divisor `D_{j,v} ∈ J(Q_v)` with
  `δ(D_{j,v}) = β_j` in `K_v*/K_v*²`. Concretely from
  Wall 1 data: `β_j|_v` is a product of beta witnesses
  `β_{y0} = y0 − z` (local points `[P_{y0} − ∞]`),
  because the witnesses span `Im δ_v` (B2a). The
  combination vector `e_{j,v} ∈ F2^{#witnesses at v}`
  is **not in the current export** — it must be solved
  for (pairing matrix of witnesses vs. ambient, or
  local square-class coordinates) and exported.
- Mumford `u_{j,v}(y) = ∏ (y − y0)^{e}` (careful:
  repeated `y0`, conjugate pairs, degree vs. genus,
  and the normalisation sign), so
  `w_{j,v} := u_{j,v}(z)/β_j ∈ K*` is a square in
  `K_v*`: `w_{j,v} = θ_{j,v}²`, `θ_{j,v} ∈ K_v*`.
- Local term (shape to be pinned against a reference
  before any computation — bridge CT1, §4):
  `⟨α, β_j⟩_v = ∏_{P|v} (α, θ_{j,v})_P`.
  Sanity: if `β_j = δ(D)` for a global `D`, take
  `D_{j,v} = D` everywhere, `θ ∈ K*` global, product
  over all `v` is 1 by reciprocity — radical contains
  `J(Q)/2J(Q)`, as required. Changing `D_{j,v}` by
  `2J(Q_v)` or `θ` by sign must not change the term:
  sign change multiplies by `∏_{P|v}(α,−1)_P =
  (Nα, −1)_v = 1` since `Nα` is a square — checkable.
  Alternating (`⟨α,α⟩ = 1`) and symmetry are then
  theorems to verify on the computed matrix, not
  inputs: a nonzero diagonal entry is a formula/
  normalisation bug, stop and diagnose.

The computational obstruction is `(α, θ_{j,v})_P` with
`θ ∉ K`: `nfhilbert(nf, α, θ, P)` does not typecheck.
Options, in increasing cost:

(a) **Quadratic-extension Hilbert symbols.** Work in
    `L = K(√w_{j,v})`, degree `4t−2`; `θ = √w ∈ L`,
    and `(α, θ)_P` for `P | v` in `K` is recovered
    from symbols at primes of `L` above `P` via norm
    compatibility — exact relation to be pinned (CT1).
    PARI: `nfinit` at degree 50 (C13) / 74 (C19) with
    the huge S-prime coefficients of `w` is untested
    territory on this machine (~7.8 GiB); `bnfinit`
    degree 37 already took 112.9 s (C19), and this is
    per `(j, v)` pair (C13: 3 × 6 = 18 extensions,
    C19: 6 × 7 = 42) unless `w`'s share structure.
    Feasibility: **unknown, likely heavy**; probe at
    C7 first (§3) where the answer is known (`ρ = 0`,
    1×1 zero matrix) and degree is only 26.
(b) **Local sqrt + explicit local symbol.** Compute
    `θ_{j,v}` as a `P`-adic element to precision
    sufficient for the Hilbert symbol (tame/wild
    formulas per component; `v = 2` component is
    degree `2t−1` totally ramified, wild — the hard
    case, same place Wall 1 already finds hardest).
    PARI exposes no `K_P` arithmetic; this is
    hand-rolled `p`-adic code in Python/PARI with
    precision proofs per component. Feasibility:
    **a project, not a script.**
(c) **Visualisation (Fisher).** Embed `J` in an abelian
    variety where the Sha classes become rational
    points, read off `r` from points found. No
    off-the-shelf implementation for genus 12/18
    Jacobians in PARI/Sage; Magma has
    `CasselsTatePairing` for elliptic curves, not
    general Jacobians (verify before relying on this
    sentence — flagged, not checked this session).
    Feasibility: **research-level, last resort.**

## 3. Calibration and pre-registered tests (before trusting ρ)

Run in this order; any failure stops the CT route
until diagnosed (same discipline as B2a tests):

1. **C7 end-to-end:** `s = 1`, basis `{d0}`, matrix
   must be `[0]`. This tests formula, normalisation
   sign, combination solving, extension-symbol
   relation, and outside-`S` terms at degree 26 —
   the cheapest possible probe of option (a) cost.
   Record wall time/RSS per `(j,v)`; extrapolate to
   C13/C19 before committing (degree and prime size
   both grow; do not promise C19 from a C7 timing).
2. **Global-class radical test:** at C13/C19, row and
   column for `d0` must be identically 0 (D0 is a
   global point). Nonzero ⇒ bug, not mathematics.
3. **Alternating/symmetric:** diagonal 0, matrix
   symmetric (over F2, alternating ⇒ symmetric with
   zero diagonal; `ρ` even automatically — an odd
   computed rank is a bug certificate).
4. **Choice-independence:** recompute one entry with a
   different witness combination `e_{j,v}` / different
   local divisor; entry must not change.
5. **Outside-`S` terms:** for `v ∉ S`, `α, β_j`
   S-units with even valuations and `D_{j,v}` from an
   integral local point: term `= 1` must be argued
   (bridge CT1) and spot-checked at one outside prime
   per curve, mirroring B2a test (iii). The prime 269
   at C13 (model-bad, omitted from `S`) needs explicit
   treatment here exactly as in the Selmer pipeline —
   do not silently include it in `S` for CT only.
6. **Minimal-S / enlarged-S agreement:** `ρ` computed
   from the minimal-S export must equal `ρ` from the
   full-S export (pairing is intrinsic; disagreement
   ⇒ combination or outside-`S` error).

## 4. Labelled bridges (Lean import status)

CT output enters Lean only as labelled fields, same
status as B1/B2a/B2b/B3; nothing here is finite-checkable
in Lean beyond the matrix rank arithmetic:

- **CT1 (formula):** local-term formula of §2,
  including normalisation factor, outside-`S`
  triviality, and the extension-symbol relation if
  option (a) is used. Pin against a primary reference
  (Cassels/Fisher/Stoll) with exact hypotheses before
  computing; the shape in §2 is a design sketch, not
  a cited theorem.
- **CT2 (radical):** `Sha[2] ∩ Sha_div = 0`, needed
  for `r = s − ρ` and for parity. Without CT2 the
  exportable statement is only `r ≤ s − ρ`.
- **CT3 (target consumption):** "`#independent classes
  found = s − ρ` (resp. `s − 1` by parity) ⇒ `H`
  finite index ⇒ annihilator rows annihilate `J(Q)`"
  — this is the C1 span claim of the Coleman bridge;
  CT does not discharge it, it only sets the count.

Export additions if CT is ever run (per curve, JSON
alongside the Selmer export): `ctMatrix` (s×s F2),
`ctRank ρ`, combination vectors `e_{j,v}`, witness
`y0` lists per place (already exported as
`localWitnesses`), `u_{j,v}` coefficients, `w_{j,v}`
ambient coordinates, per-`(j,v)` symbol values and
method flag (extension/local), calibration results
§3.1–3.6, provenance flags THEORY-BRIDGE-CT1/CT2,
normalisation declaration verbatim. Bare `ρ` is not
importable (agents.md normalisation rule).

## 5. Decision gates

- **Gate 0 (now):** import parity as CT2-labelled
  bridge; generator-search target is `s − 1` classes
  total (C13: 1 extra; C19: 4 extra). No CT code.
- **Gate 1:** if C13 search finds 1 extra class ⇒
  `r = 3`, CT never needed for C13. If search stalls
  at 0 extra after the pre-registered height bound
  (`mw_generators_rank_gt1.md` §3.2) **and** Stoll
  bypass conditions fail, run C7 CT calibration (§3.1)
  to price option (a); only then decide C13 CT
  (`ρ = 2` would close C13 with D0 alone).
- **Gate 2:** C19 CT only if C13 CT succeeded end-to-end
  and search stalls below 4 extra; degree-74 extensions
  × 42 pairs is the cost risk, re-price from C13 timings.
- **Kill criterion:** C7 calibration fails any §3 test
  or prices option (a) beyond the CAS budget ⇒ CT route
  parked; remaining routes are larger-height search,
  Stoll, or Magma access (Jason decision, already
  flagged in `mw_generators_rank_gt1.md` §3.2).

## Friction footer

- Slowed down: §3.3 of `mw_generators_rank_gt1.md`
  asserted both the wrong rank formula (`r = rank of
  pairing`) and a formula (pairwise Hilbert symbols of
  representatives) that reciprocity forces to be
  trivial; had to reconstruct the covering-point
  formula shape and re-derive `r = s − ρ − radical`
  from the exact sequence before any feasibility
  assessment was possible.
- Guessed: exact local-term formula in §2 (shape only,
  flagged CT1 — needs primary-reference pinning);
  Magma/Sage CT availability for Jacobians (flagged
  unverified); degree-50/74 `nfinit` cost (no data,
  C7 probe specified instead of an estimate).
- Rule that would help: design briefs that invoke a
  named pairing/theorem state its radical/kernel and
  one calibration case with known answer (here: C7
  matrix `[0]`, `d0` row zero) in the brief, so
  sign/direction errors are caught at design time,
  not by the next agent.
