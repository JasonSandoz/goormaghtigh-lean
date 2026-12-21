# Stoll condition (2) for C7 — design

Date: 2026-12-19. FOCUS H2 swarm, disjoint scope: this file only.
No Lean run, no git, no heavy CAS. Uncommitted until walls finished.

Inputs read for this design:

- `drafts/stoll_bypass_design.md` §1–§6 (Stoll Thm 2.1 with
  `Γ = ⟨D0⟩`, endgame 2-adic disk, condition (1) σ-export,
  condition (2) halving design, Lean bridge shape).
- `drafts/sigma_export_patch.md` (σ pairing matrix, augmented
  rank gate, G0 cross-check, verifier rules).
- `drafts/coleman_true_ann_plan.md` §1 (Route A status:
  cond1 done everywhere, cond2 not yet computed for any curve,
  C7 named as halving validation case).
- `drafts/c7_selmer_export.json` (`stollSigma` block) and
  `drafts/pari_20261219_c7_selmer_fast16.log` RESULT line —
  the actual C7 numbers used below, quoted exactly.

## 0. Headline

**For C7, condition (2) is vacuous given the exported σ data.
No halving computation is needed to close C7 via Stoll, and
none should be staffed as a C7 gate.** The exported data give
`im σ = {0, σ(d0)} = π₂(Γ)`, so

```
q(i(X) + Γ) ∩ im σ ⊆ im σ = π₂(Γ)
```

holds for *any* set `q(i(X) + Γ)`, computed or not. This is
the `s = 1` degeneracy already noted in
`stoll_bypass_design.md` §0.4/§6 and
`coleman_true_ann_plan.md` §1 ("cond2 automatic at s = 1"),
made exact with the landed numbers in §1 below.

Halving code still has to be written and validated once,
because C13 (`s = 2`) is the first real cond2 gate and every
larger curve needs it. C7 is the right validation case
(genus 6, smallest precision/depth, known answer for the
`n = 0` layer). But that run is **plumbing validation for
C13+, explicitly not a C7 proof obligation**: its failure
would block the C13 cond2 computation, not the C7 closure.
§3–§5 design that validation run so it is specified before
anyone staffs it; §2 gives the C7 proof-side design that
needs no halving at all.

Do not let a generic `StollCert` structure force a fake
`qSet` field into the C7 instantiation (§6): a structure
that cannot express "cond2 by `im σ = π₂(Γ)`" will either
stall C7 behind unneeded halving or, worse, get filled with
a placeholder q-set that later readers mistake for data.

## 1. Exact C7 data (landed, not predicted)

From `drafts/pari_20261219_c7_selmer_fast16.log`:

```
RESULT c7_selmer PASS rank=17 kerDim=1
  d0=[0,1,0,0,0,1,1,0,0,0,0,0,0,0,0,0,0,0]
  sigma_rank=15/15 cond1=1 g0ok=1 fast=1 isoUsed=0 depUsed=0
```

From `drafts/c7_selmer_export.json`, `stollSigma` block
(leading `json\n` header line stripped before parsing, as
the verifier does):

- `prime = 2`, `localDim = 15 = 2t+1` for `t = 7`,
  `complete = true`, `rankAug = 15`,
  `ambientCandidateRank = 15` (ambient generators already
  span `K₂*/K₂*²` locally; no fallback test elements were
  needed — `testLabels` are 15 ambient labels
  `ambient_a0..a12, a14, a15`).
- `sigmaMatrix` is `15 × 1` (one Selmer basis column,
  `kerDim = s = 1`):
  `[0,0,0,0,0,0,0,0,0,0,0,1,0,0,0]ᵀ`.
- `sigmaD0 = [0,0,0,0,0,0,0,0,0,0,0,1,0,0,0]`, i.e. the
  unit vector `e₁₁` (0-indexed) in pairing coordinates.
  In particular **`sigmaD0 ≠ 0`**: σ is injective on the
  1-dimensional (fake = true, see below) Selmer group.
- `kerSigmaDim = 0`, `kerSigmaBasis = []`, `cond1 = true`
  in the strong form `ker σ = 0`, not merely
  `ker σ ⊆ ⟨d0⟩`.
- `d0Coords = [1]`: the Selmer basis is `d0` itself, and
  `sigmaMatrix · d0Coords = sigmaD0` by inspection.
- `pairVecMinusZ = pairVec4MinusTheta = sigmaD0`,
  `g0PairVecEqual = true`: the G0 normalisation cross-check
  of `stoll_bypass_design.md` §3/§6 passes — the pairing
  vector of `4 − θ` (representative endgame point, `y = 4`)
  equals that of `−θ = δ(D0)`, confirming
  `μ₂(i(X)) = σ(d0)` on the endgame disk `X = {y ≡ 4 mod 8}`
  at the level of exported pairing coordinates.
- Provenance: `isoUsed = 0` (all local rows are true rows,
  no ALGEBRAIC-B2a iso-completion rows to replace);
  field/class group certified (`bnfcertify = 1`,
  `h_K = 1`), so `kerPsiDim = 0` and fake Selmer = true
  Selmer, `selmerDim = 1`, unconditional — no GRH label on
  any C7 input to this design. The σ pairing itself remains
  labelled THEORY-BRIDGE-B2a/Stoll-S1a (identification of
  pairing coordinates with `J(Q₂)/2J(Q₂)` via `δ₂`), as in
  the export flags.

## 2. Why cond2 needs no computation for C7

Stoll Thm 2.1 (`stoll_bypass_design.md` §1) with
`Γ = ⟨D0⟩`, `X = {P ∈ C₇(Q₂) : y(P) ≡ 4 (mod 8)}`
(Branch B slice `y % 36 = 20` lands in this subdisk)
requires:

1. `ker σ ⊆ δ(π(Γ))` — landed in strong form:
   `kerSigmaDim = 0`.
2. `q(i(X) + Γ) ∩ im σ ⊆ π₂(Γ)`, where
   `q(Z) = {π₂(Q) : ∃ n ≥ 0, 2ⁿQ ∈ Z}`.

For (2), the exported σ data give, in pairing coordinates
(modulo the B2a/S1a identification, which is the same
labelled input cond1 already consumes):

- `im σ = colspace(sigmaMatrix) = {0, e₁₁}`, since the
  single column is `e₁₁ ≠ 0`.
- `π₂(Γ) = {0, π₂(D0)}` and `π₂(D0)` has pairing vector
  `sigmaD0 = e₁₁` (exported equality
  `pairVecMinusZ = sigmaD0`, i.e. `δ₂(π₂(D0))` is the class
  of `−z`, paired against the spanning test elements).
- Hence `im σ = π₂(Γ)` as subsets of `F₂¹⁵` pairing
  coordinates, and (2) follows by `A ∩ B ⊆ B` with
  `B = π₂(Γ)`, for the uncomputed set `A = q(i(X) + Γ)`.

Three honesty notes, so this is not over-read:

- **This is not a computation of `q`.** Nothing here says
  what `q(i(X) + Γ)` is, how deep the halving tree goes,
  or whether `q ∘ i` is constant on `X`. All of that is
  irrelevant at `s = 1` and all of it becomes load-bearing
  at C13. The C7 instantiation must record cond2's
  justification as `im_eq_pi2Gamma`, never as a q-set.
- **The identification is labelled, as before.** The step
  "`im σ` in pairing coordinates = `im σ ⊆ J(Q₂)/2J(Q₂)`"
  is bridge B2a/S1a (`stoll_bypass_design.md` §5, obligation
  S1a), and "`π₂(D0)` has vector `sigmaD0`" is the same
  identification applied to `D0`. Cond2-vacuous adds no new
  labelled assumption beyond what cond1 already needs; it
  also removes none.
- **Conclusion strength is unchanged.** Thm 2.1 concludes
  `i(P) ∈ Γ̄` (saturation of `⟨D0⟩`) for rational endgame
  `P`, not disk-empty. Coleman rows annihilating `log D0`
  then vanish at `P` (`stoll_bypass_design.md` §2). For C7
  this is equivalent to the rank-1 route (`s = 1`,
  `rank = 1` exported); the bypass buys nothing new for C7
  itself — its value is that C7 exercises the same bridge
  shape C13/C19/Branch A will consume, with every finite
  check already green.

Verifier consequence: the C7 verifier should recompute
cond2-vacuous from `stollSigma` alone — check
`sigmaMatrix` has exactly the columns claimed,
`colspace(sigmaMatrix) = {0, sigmaD0}`, `sigmaD0 ≠ 0`,
`d0Coords` consistent — and export/report
`cond2 = true (by im_eq_pi2Gamma, q not computed)`.
A verifier that demands a `qSet` for C7 is mis-specified;
fix the verifier, do not fabricate the set.

## 3. Halving validation run on C7 (for C13+, not a C7 gate)

Purpose, stated in the run's own header so the log cannot
be misread later: validate the cond2 halving pipeline
(precision, constancy on `X`, unique halves, pairing-vector
coordinates, export + verifier) on the smallest curve,
where the `n = 0` answer is known exactly (§1: both cosets
`i(P₄)`, `i(P₄) + D0` have pairing vectors `e₁₁`, `0`
respectively: `μ₂(i(P)) = σ(d0) = e₁₁` for
`P ∈ X` by G0, and `μ₂(i(P) + D0) = e₁₁ + e₁₁ = 0`, so the
`D0`-coset representative is locally divisible by 2 and the
tree genuinely descends at least one level; that is a
feature — it exercises the halving step immediately, on
known data). Success here licenses the C13 run; failure
here is a code/precision bug to fix before C13, and says
nothing against C7 closure (§2 stands regardless).

### 3.1 Setup pinned before coding

- Curve/model: `C₇`, desk equation as in repo; Mumford
  representation on the odd-degree model
  `W² = g₇(y)`, `g₇ = 4R₁₄(y) − 3`, `W = 2x + 1`
  (notation pin from the valuation-kill work: repo `f₇`
  is a different polynomial; the halving code must state
  which model its `(a, b)` live on, in the export header).
  Genus `g = 6`.
- Disk: `X = {y ≡ 4 (mod 8)}` in `C₇(Q₂)`. Representatives
  for constancy check: `y = 4, 12, 20, 28`, each with
  `W = sqrt(g₇(y)) ∈ Q₂` (`g₇(y) ≡ 1 mod 8` for even `y`,
  Hensel-lifted; record which sqrt branch — the two branches
  differ by the hyperelliptic involution and must give
  pairing vectors summing to the `∞`-disk convention;
  assert, do not assume). `P_y = (y, W_y)`,
  `i(P_y) = [P_y − ∞]`, Mumford `(a, b) = (Y − y, W_y)`
  in polynomial variable `Y` (rename in code so the
  coordinate `y` and the Mumford variable never collide —
  this collision is a standing friction source).
- Cosets: `R = {0, D0}` representatives for `Γ/2Γ`,
  `D0 = i((0,0))` desk, Mumford data for `D0` stated
  explicitly in the export (do not re-derive it inside the
  halving loop from a sign convention).
- Local field: `K₂ = Q₂[z]/(g₁₄(z))`,
  `g₁₄ = z¹³ + 4(z¹² + … + 1)`, degree `e = 13`, 2 totally
  ramified, `θ = 1/z`. Pairing coordinates are against the
  exported test elements `γ₁..γ₁₅` (`testCoeffs` in
  `stollSigma`, power basis in `z`, `[num, den]` string
  pairs) — **reuse the exported `γ_j` verbatim**, do not
  re-select test elements in the halving code, or the
  resulting Y vectors will not be comparable to
  `colspace(sigmaMatrix)` and cond2 becomes meaningless.
  This is the single easiest way to silently break cond2;
  the export must carry a hash/echo of `testLabels` and the
  verifier must check Y-vectors and `sigmaMatrix` are in
  the same coordinates by recomputing `sigmaD0` from
  `testCoeffs` + `−z` if the tooling allows, else by exact
  `testLabels` match against the Selmer export.
- Pairing vector of a Mumford class `(a, b)`, `d = deg a`:
  `μ = (−1)ᵈ · a(θ) ∈ K₂*/K₂*²`, vector entry `j` =
  `(1 − ⟨γ_j, μ⟩₂)/2` (Hilbert symbol at `𝔓₂`), matching
  `sigma_export_patch.md` §2 conventions. Calibration
  asserts before any halving: vector of `i(P₄)` equals
  `pairVec4MinusTheta = e₁₁`; vector of `D0` equals
  `sigmaD0 = e₁₁`; vector of `i(P₄) + D0` (Mumford-add,
  then pair) equals `0`. If any calibration assert fails,
  stop: normalisation/sign/model mismatch, fix declaration,
  do not proceed to the tree (same discipline as G0).

### 3.2 Halving step

Per `stoll_bypass_design.md` §4.2 (Stoll Prop 5.1):

- Divisibility test: class `Q` is in `2J(Q₂)` iff its
  pairing vector is `0` (i.e. `μ(Q)` is a square in `K₂*`,
  using nondegeneracy + spanning `γ_j`, `rankAug = 15`
  already certified). No separate square test needed; if
  one is implemented as a cross-check, disagreements are
  bugs, log both values.
- Unique halves: `J(Q₂)[2] = 0` because `g₇` is irreducible
  over `Q₂` (single Newton segment at 2, totally ramified
  root of degree 13 — export the Newton-polygon data as
  the `J_Q2_2TORSION-ZERO` certificate, do not assert from
  memory). Hence each divisible node has exactly one half;
  the tree is a path per coset, no branching factor, no
  `J(Q₂)[2]`-translate enumeration. State this in the
  export; C13/C19/Branch A reuse it only after re-verifying
  total ramification per curve (it holds by the same Newton
  argument for all `t`, but the certificate is per-curve).
- Half computation: solve Stoll (5.1) congruence system
  over `Q₂` at working precision (§3.3): find `s` with
  `s² ≡ (−c)^{deg a}(a − a₁f₁) (mod g₇)` in `Q₂[Y]`, where
  Stoll's `c` is the leading coefficient of `g₇`, i.e.
  **`c = 4`** (`g₇ = 1 + 4Y + … + 4Y¹³`, not monic;
  correction per `drafts/stoll_51_transcription.md` §2–§3,
  C7 instantiation §5). `c = 4` is square-equivalent to
  `c = 1` (`(−4)^d = (−1)^d (2^d)^2`, `d = deg a`: same
  half, `s, u, v` rescaled by `2^d`), but mixing
  normalisations is a precision/bookkeeping hazard over
  `Q₂`; implement the true `c = 4` normalisation and declare
  it, with the exact (5.1) form and `a₁, f₁` defined, in the
  code/export header (transcription §3.2, §6 — the formula is
  pinned there, not to be reconstructed from memory, because
  a sign/factor slip here produces halves of the wrong class
  that still "look" like Mumford data — the
  guard is the verification assert next bullet, not care).
- **Verification assert per node (mandatory):** given
  computed half `Q'`, Mumford-double it and check
  `2Q' = Q` at working precision (coefficients agree mod
  `2^{N−guard}`), and check the pairing vector of `Q'`
  is whatever it is (recorded, not predicted). A half that
  does not double back is a failed node, not data.
- Recursion: node `Q` (starting from `i(P_y) + T`,
  `T ∈ {0, D0}`) contributes `π₂(Q)` — represented by its
  pairing vector — to `Y` at every level; descend while
  either coset `Q`, `Q + D0` is divisible (pairing vector
  `0`), replacing `Q` by the half of the divisible coset
  (modulo `Γ`-equivalence, Lemma 2.4 recursion as in
  `stoll_bypass_design.md` §4.1). Terminate a branch when
  both cosets have nonzero pairing vectors
  (`ν(Q + Γ) = 0`); record terminal vectors. Depth cap
  **40**, pre-registered: hitting the cap is a reported
  FAIL with depth/ν evidence, never silent truncation of
  `Y`. Expected depth is small; the known first step
  (§3 preamble: `i(P₄) + D0` divisible) means depth ≥ 1
  on that coset is predicted, and depth exactly 0 overall
  would itself indicate a bug.

### 3.3 Precision discipline

- Working precision `N ≥ 2e + guard`, `e = 13`,
  `guard ≥ 10`, so `N ≥ 36`; run at `N = 40` and rerun at
  `N = 50`, assert `Y`, tree depth, and every node's
  pairing vector identical. Pairing vectors depend on
  classes mod squares, i.e. on `1 + 𝔪^{2e+1}` in `K₂`
  (`v(2) = e` normalised), which is what the `2e` term
  pays for; Mumford coefficients are carried mod `2^N`
  as integers (lift representatives stated in export).
- Hilbert-symbol evaluation for node classes: two allowed
  implementations, pick one and record it —
  (a) lift `μ = (−1)ᵈa(θ)` to a global element of `K*`
  from the mod-`2^N` Mumford coefficients and call PARI
  `nfhilbert` at `𝔓₂` against each `γ_j` (reuses exported
  machinery; stability in `N` is then an empirical assert,
  the `N`/`N+10` rerun); or
  (b) direct local arithmetic in `Q₂[z]/(g₁₄)` with an
  explicit square-class coordinate map (more code, no
  global lift ambiguity). (a) is recommended for the
  validation run; whichever is chosen, the calibration
  asserts of §3.1 must pass through the *same* code path
  as tree nodes, not a special case.
- Constancy on `X`: compute `Y` from each representative
  `y = 4, 12, 20, 28`; assert all four `Y` sets equal.
  If they differ, subdivide (`y mod 16`, `mod 32`, …),
  export `Y` as the union over the partition actually
  used, and record the partition — with Cor 3.2
  (`stoll_bypass_design.md` §4.1) cited as the labelled
  justification that some finite partition suffices
  (obligation S1b), never as a computed fact. For C7
  validation, non-constancy at `mod 8` is a finding about
  the pipeline's assumptions to carry into C13 planning,
  not a C7 problem (§2).

### 3.4 Export and verifier (validation artefact)

Export `drafts/stoll_q_c7_export.json` (name per
`coleman_true_ann_plan.md` §1 schema direction) containing:

- Header: `t = 7`, model pin (`W² = g₇(y)`, `W = 2x+1`),
  disk congruence `y ≡ 4 (mod 8)`, representatives used,
  `testLabels` echo + source export filename,
  implementation choice (a)/(b) for Hilbert symbols,
  tool/version, `N` values run.
- Tree nodes: index, parent index, coset (`0`/`D0`),
  Mumford `(a, b)` coefficient rows mod `2^N` (as integer
  strings), pairing vector (length 15), divisible flag,
  doubling-verification flag.
- `Y`: list of length-15 bitvectors; `imSigmaBasis`:
  `[[0,…,0],[0,…,1,…,0]]` i.e. `{0, e₁₁}` copied from
  `sigmaMatrix` colspace, not recomputed by different code;
  `pi2Gamma = {0, sigmaD0}`; `cond2` recomputed by the
  verifier from `Y + sigmaMatrix`, with justification tag
  `q_computed_validation` — distinct from the proof-side
  tag `im_eq_pi2Gamma` of §2, so the two are never
  conflated in status reporting.
- Provenance flags: `HALVING-PRECISION-N`,
  `Q-CONSTANCY-COR3.2` (labelled) or explicit partition,
  `J_Q2_2TORSION-ZERO` with Newton data,
  `VALIDATION-ONLY-NOT-C7-GATE`.

Verifier (independent Python, F2 + shape checks only):
recompute `cond2` from exported `Y` and the Selmer
export's `sigmaMatrix`/`sigmaD0`; check every Y-vector
length 15, entries 0/1; check terminal-node vectors are
exactly the non-`n=0` part of `Y` as claimed; check
`testLabels` echo matches Selmer export; mutation tests:
flip one Y entry into `im σ ∖ {0, e₁₁}` — impossible at
`s = 1` since that set is empty, so instead flip a
`sigmaMatrix` entry and confirm the verifier's
`im_eq_pi2Gamma` check (§2) catches it; truncate a node
row and confirm shape check catches it. Note honestly in
the verifier header what it cannot check: halving
arithmetic mod `2^N` correctness beyond the exported
doubling flags, tree completeness, constancy — those stay
labelled S1b regardless of verifier PASS.

### 3.5 Acceptance / failure routing (pre-registered)

- **PASS:** calibration asserts green; `Y` stable under
  `N = 40 → 50`; constancy on `y = 4,12,20,28` (or finite
  partition exported); depth < 40 with terminal nodes
  recorded; verifier PASS. Consequence: halving pipeline
  licensed for C13 cond2 (first real gate, `s = 2`,
  `im σ` 4-element, cond2 a genuine inclusion). Record
  measured depth, `|Y|`, runtime, precision actually
  needed — these are the C13/C19 budget inputs.
- **Calibration FAIL:** stop, fix normalisation/model/sign
  declaration; do not run the tree. This is the G0
  discipline applied to halving code.
- **Precision instability (`Y` changes `N → N+10`):**
  raise `N` once (`60`), rerun; if still unstable, log
  depth/ν evidence and stop — large ν is a measurement
  that reprices C13+, not a stall to push through.
- **Depth cap hit:** report FAIL with the path's pairing
  vectors; interpretation is `i(X)` 2-adically close to
  `cl(Γ)` beyond the known coset (Lemma 2.5 territory);
  for C7 this cannot affect closure (§2), but it must be
  understood before C13, where the same phenomenon could
  make cond2 fail genuinely.
- **Constancy partition explosion:** log partition size vs
  modulus; if `Y` union keeps growing, cond2-by-halving
  may be impractical at larger genus — escalate as a
  Route A risk in `coleman_true_ann_plan.md` terms
  (Route B pricing), do not silently cap the partition.

## 4. What this design deliberately does not do

- No halving computation is performed or claimed here;
  §3 is a specification. Any `Y` set for C7 quoted before
  that run exists is fabricated — the only Y-layer facts
  currently known are the `n = 0` pairing vectors
  `e₁₁` (coset `0`) and `0` (coset `D0`) from §1/§3.
- No new labelled assumption is introduced for C7 closure;
  B2a/S1a identification and S1c (Thm 2.1 application) are
  the existing obligations from `stoll_bypass_design.md`
  §5. S1b (`qSet ⊇ q(i(X)+Γ)`) is **not** an obligation
  for the C7 instantiation under §2 — it becomes one
  exactly when `im σ ⊋ π₂(Γ)`, first at C13. Obligation
  rows should say so, so S1b is not carried as phantom
  C7 debt.
- C7 cond2-vacuous does not transfer: every curve with
  `s ≥ 2` (C13 `s = 2`, C19 `s = 6`, Branch A
  `kerDim ≥ 2` curves) needs the real halving computation
  or a curve-specific argument that `im σ = π₂(Γ)`
  (possible in principle if `σ` has rank 1 with image
  `⟨σ(d0)⟩` despite `s ≥ 2` — check `sigmaMatrix` rank
  per curve before staffing halving; cond1's
  `kerSigmaDim` already determines this:
  `rank σ = s − kerSigmaDim`, so vacuity holds iff
  `rank σ = 0`, or `rank σ = s − kerSigmaDim = 1` with
  `sigmaD0 ≠ 0` (so `im σ = {0, sigmaD0}`). Record this
  check in each curve's cond2 plan; it is free and may
  delete halving work).

## 5. Lean bridge shape for C7 cond2 (design only, no Lean run)

Following `stoll_bypass_design.md` §5 option (A) (fuse
with Coleman C1; no standalone Stoll conclusion), the C7
instantiation needs finite data only:

- `sigmaMatrix : List (List Bool)` — the exported
  `15 × 1` matrix, transcribed by generator from
  `c7_selmer_export.json`, never hand-copied.
- `sigmaD0 : List Bool` — length 15, `e₁₁`.
- Finite checks (`decide`-shaped, or `F2KernelCert`
  projection identities if `decide` is slow — at `15 × 1`
  it will not be): `sigmaD0 ≠ 0`;
  `colspace sigmaMatrix = {0, sigmaD0}` stated as: every
  `F₂`-combination of columns is `0` or `sigmaD0`
  (one column: two cases); `kerSigmaDim = 0` equivalently
  the single column is nonzero.
- **No `qSet` field in the C7 instantiation.** If the
  generic structure carries `qSet` + `cond2` list-membership
  field, C7 must instantiate through a sum/alternative
  constructor — schematically
  `Cond2Evidence := ImEqPi2Gamma (finite checks above) |
  QSetInclusion (qSet, membership proof)` — or the generic
  structure is wrong and gets fixed before C13, while it is
  still cheap. Filling `qSet := []` or `qSet := {0, sigmaD0}`
  to satisfy a generic field is expressly forbidden: both
  are false-or-unproved claims about `q(i(X) + Γ)`
  (`{0, sigmaD0} ⊆ Y` is plausible from the `n = 0` layer
  but `Y = {0, sigmaD0}` is not known, and the tree
  descends, §3, so `Y` is very likely strictly larger).
- Labelled field unchanged from §5(A) of the bypass
  design: `annihilator_vanishes_of_stoll`, consuming
  cond1 finite check + cond2 evidence (either constructor)
  + rows-annihilate-`log D0` ortho check, with doc comment
  citing Thm 2.1, `Γ = ⟨D0⟩`, saturation conclusion, and —
  for C7 — the `im_eq_pi2Gamma` justification tag.
  Obligations: S1a (σ identification), S1c (Thm 2.1);
  S1b explicitly marked not-applicable-at-C7 with the
  §4 rank criterion for when it activates.
- Minimal imports only, per standing rule; exact import
  list is for the implementing brief, with the checked
  `h2_coleman_p3_bridge.lean` / GateCert3 shapes as the
  template. Serialized main-agent check when built.

## 6. Run order from here

1. Verifier addition (§2): recompute cond2-vacuous for C7
   from `stollSigma`; report tag `im_eq_pi2Gamma`.
   Cheap, no CAS. Do first — it converts this design's
   headline into a checked artefact.
2. Per-curve vacuity screen (§4): from existing RESULT
   lines / exports, tabulate `s`, `kerSigmaDim`,
   `sigmaD0 ≠ 0` for C13, C19, Branch A curves; delete
   halving from any curve passing `s − kerSigmaDim = 1`.
   (C13 `s = 2`: vacuous iff `kerSigmaDim = 1` with
   `ker σ = ⟨d0⟩` — but then `sigmaD0 = 0` and the
   criterion's second clause fails, so C13 needs halving
   unless `kerSigmaDim = 0` and rank is still 1, impossible
   at `s = 2`; i.e. C13 halving is genuinely owed. The
   screen's value is Branch A curves with larger `s`.)
3. Halving implementation + C7 validation run (§3),
   light CAS slot, timeboxed; export + verifier per §3.4.
4. C13 cond2 real gate with the validated pipeline;
   then C19 / Branch A in the order already set by
   `coleman_true_ann_plan.md` §1.
5. Lean bridge (§5) once the `Cond2Evidence` shape is
   agreed — before C13 data lands, so C13 instantiates
   the `QSetInclusion` constructor of an existing checked
   structure rather than forcing a redesign.

Nothing committed (Jason: leave uncommitted until both
walls finished). No status/plan/README edits in this
scope; the parent agent folds the cond2-vacuous fact and
the §4 vacuity screen into STATUS same turn if adopted.

## Friction footer

- Slowed by: cond2's status was scattered — "automatic at
  s = 1" appears in two design files, but neither states
  it against the landed `sigmaMatrix`/`sigmaD0` values, so
  confirming vacuity required reading the JSON export
  directly (including its leading `json\n` header line)
  rather than trusting a status summary. The generic
  `StollCert` sketch in `stoll_bypass_design.md` §5 also
  hard-codes a `qSet` field, which silently presupposes
  the non-vacuous case.
- Guessed: halving depth/`|Y|` small at C7 (heuristic,
  Stoll §4); constancy of `q ∘ i` on `y ≡ 4 (mod 8)`
  already at the representatives `4,12,20,28` (Cor 3.2
  guarantees some finite partition, not this one);
  `N = 40` suffices with `N = 50` stability assert
  (`2e + guard = 36` floor is derived, the margin is
  chosen); global-lift Hilbert evaluation (option (a))
  is stable in `N` for node classes (empirical, gated by
  the rerun assert); exact Stoll (5.1) congruence form
  deliberately not pinned from memory — guarded by the
  per-node doubling assert instead.
- Rule that would help: every cond2 brief/plan states, in
  its first section, the curve's `s`, `kerSigmaDim`,
  `rank σ = s − kerSigmaDim`, and `sigmaD0 ≠ 0` or `= 0`,
  and which cond2 justification applies
  (`im_eq_pi2Gamma` vacuous vs `q_computed` halving) —
  the vacuity screen is free, deletes whole CAS stages,
  and is invisible if briefs only quote `cond1 = 1`.
  Corollary for structure design: finite-evidence fields
  that are vacuous in a degenerate case get a sum-type
  evidence constructor at design time, never a placeholder
  value at instantiation time.
