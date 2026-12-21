# Stoll bypass design — Chabauty without MW generators, from Wall 1 output

Date: 2026-12-19. FOCUS H2 swarm, disjoint scope: this file only.
No Lean run, no git, no heavy CAS. Uncommitted until walls finished.
Inputs: `drafts/mw_generators_rank_gt1.md` §5 (the sketch this
expands; two corrections in §1 below), `drafts/wall1_c7_selmer_pipeline.md`
(export shape), `drafts/coleman_p3_redesign.md` (endgame disk),
`h2_coleman_p3_bridge.lean` (checked, C1–C3 labelled fields).
Primary source: Stoll, *Chabauty without the Mordell–Weil group*
(7 Dec 2017), Thm 2.1, Alg 2.7/4.1, §3 (q of a disk), §5 (halving).
URL in §8. Nothing here is computed yet; every numeric claim is
either derived inline or marked as a gate.

## 0. Headline

1. **The bypass does not replace Coleman; it replaces the
   generator search.** With `Γ = ⟨D0⟩`, Stoll Thm 2.1 concludes
   `i(P) ∈ Γ̄` (saturation of `⟨D0⟩`) for endgame `P`. Then
   annihilator rows need only annihilate `log D0` — one known
   log vector, no MW generators, no finite-index certificate,
   no 3-saturation question. C1 of the checked p3 bridge is
   replaced by: Stoll conditions (finite F2 data + halving
   tree) + "rows annihilate `D0`" (Sage, one generator).
   This is the cheapest honest route for C13/C19 if the two
   Stoll conditions pass.
2. **Γ = torsion (Stoll Thm 2.6 / Alg 4.1 as stated) cannot
   work on the Branch B endgame disk.** At p = 2 the endgame
   subdisk `y ≡ 4 (mod 8)` has local descent class equal to
   `σ(d0)` (§2, valuation computation), so Alg 4.1 step 7a
   returns FAIL by construction. The `Γ = ⟨D0⟩` form of
   Thm 2.1 is mandatory here, and its conclusion is only
   saturation — the Coleman step on `⟨D0⟩` is still owed.
   `mw_generators_rank_gt1.md` §5 stated the conditions with
   `Γ = ⟨D0⟩` but did not flag that the conclusion is weaker
   than "disk empty"; this file corrects that.
3. **Condition (1) `ker σ ⊆ δ(π(Γ))` is NOT computable from
   the current Wall 1 export.** The v = 2 local rows are
   pairing functionals against `Im δ_2` only; every Selmer
   class passes those by definition. Testing `σ(α) = 0`
   needs pairings against a complement of `Im δ_2` in
   `ker N_2` (or full local coordinates). One extra exported
   matrix (§3) fixes this; it reuses `nfhilbert` machinery
   already in the export scripts. **Add it to the C7/C13/C19
   exporters before they run** — retrofitting means rerunning
   the CAS stage.
4. **C7 is a vacuous test of the bypass** (s = 1 ⇒ condition
   (1) automatic, condition (2) automatic since
   `im σ = π_2(Γ)`); it validates plumbing only. The real
   gate is C13: s = 3 expected, need `dim ker σ ≤ 1` with
   `ker σ ⊆ ⟨d0⟩`, and `q(i(X)+Γ) ∩ im σ ⊆ π_2(Γ)`, a
   genuine finite check once the halving tree is computed.

## 1. Exact statement used (Stoll Thm 2.1, p = 2, Γ = ⟨D0⟩)

Notation per curve `C_t : x^2+x = f_t(y)`, `g = t-1`,
`i : C_t → J`, `i(P) = [P-∞]`, `D0 = i((0,0))`,
`δ : J(Q)/2J(Q) → Sel^(2)` descent (injective since
`J(Q)[2] = 0`), `π : J(Q) → J(Q)/2J(Q)`,
`σ : Sel^(2) → J(Q_2)/2J(Q_2)` localisation,
`π_2 : J(Q_2) → J(Q_2)/2J(Q_2)`, and for `Z ⊆ J(Q_2)`

    q(Z) = { π_2(Q) : Q ∈ J(Q_2), ∃ n ≥ 0, 2^n Q ∈ Z }.

**Theorem (Stoll 2.1).** Fix `Γ ⊆ J(Q)` and `X ⊆ C(Q_2)`. If

  (1) `ker σ ⊆ δ(π(Γ))`, and
  (2) `q(i(X) + Γ) ∩ im σ ⊆ π_2(Γ)`,

then `i(C(Q) ∩ X) ⊆ Γ̄ = {Q ∈ J(Q) : ∃ n ≥ 1, nQ ∈ Γ}`.

Proof is elementary induction (Stoll §2); the content is in
computing `σ`, `q(i(X)+Γ)`, and identifying the F2 data with
these maps (bridge fields, §5).

Two corrections to the §5 sketch in `mw_generators_rank_gt1.md`:

- (a) Condition (1) there was written `ker σ ⊆ δ(π(Γ))` with
  `Γ = ⟨D0⟩` — correct for Thm 2.1, but Stoll's headline
  Alg 2.7/4.1 uses `Γ = J(Q)_tors` and concludes the disk
  contains only the known point. That form fails here (§2).
  Do not cite Alg 4.1 as the design; cite Thm 2.1 + Γ.
- (b) "σ is the v = 2 local matrix block" is wrong as stated:
  the v = 2 block is the *condition* defining Selmer at 2
  (pairings against `Im δ_2`), whereas `σ` is the *value*
  map into `J(Q_2)/2J(Q_2) ≅ Im δ_2 ⊆ ker N_2 ⊆ K_2*/K_2*2`.
  They are dual data. §3 gives the export that computes σ.

## 2. The endgame disk at p = 2, and why Γ = ⟨D0⟩ is forced

Branch B: `y % 36 = 20` ⇒ `y ≡ 4 (mod 8)`, `y ≡ 2 (mod 9)`.
At p = 2 take `X = {P ∈ C_t(Q_2) : y(P) ≡ 4 (mod 8)}`
(a subdisk of the even-y residue disk; `f_t(y) ≡ 1 mod 8`
for even y, so `X` is nonempty in `C_t(Q_2)`, and
`#C_t(F_2) = 3` disks are too coarse: known points
`(0,0), (0,-1)` have even y, same residue disk as endgame).

Local descent class: for `P ∈ X`, `μ_2(i(P)) = y(P) - θ`
in `K_2*/K_2*2` (repo normalisation, `θ = 1/z`,
`δ(D0) = -θ = -z` mod squares; sign/factor per Wall 1
normalisation declaration — verify against `d0`, §6 gate G0).

Claim: `μ_2` is constant on `X` and equals `σ(d0)`.
Indeed `K = Q[z]/(g_{2t})`, 2 totally ramified, `e = 2t-1`,
`(z) = 𝔓_2^2` so `v(θ) = -2` (normalised `v(2) = e`).
For `y ≡ 4 (mod 8)`:
`(y-θ)/(-θ) = 1 - y/θ = 1 - yz`, `v(yz) ≥ v(4) + v(z)
= 2e + 2 > 2e`. Elements of `1 + 𝔪^{2e+1}` are squares in
`K_2` (Hensel for `u ↦ u^2` at `u = 1`, derivative
valuation `e`). Hence `(y-θ) = (-θ)·(square)`, i.e.
`μ_2(i(P)) = σ(d0)` for all `P ∈ X`, all t. ∎ (modulo the
normalisation factor, which cancels in the ratio as long as
the same factor applies to `D0` and to `P` — G0.)

Consequences:

- Alg 4.1 step 7a (`μ_2(X) ⊄ Sel_2(C)` needed to pass)
  fails: `μ_2(X) = σ(d0) ∈ r(Sel^(2))`, and `d0` is even in
  the Selmer *set* image (it comes from the rational point
  `(0,0)`). No refinement of X inside the 2-adic disk helps:
  the computation above shows every `y ≡ 0 (mod 4)` subdisk
  has the same class; `y ≡ 2, 6 (mod 8)` is excluded by
  `y % 36 = 20` but would give `1-yz`, `v = e+2 ≤ 2e`,
  possibly different — irrelevant, not our slice.
- With `Γ = ⟨D0⟩`: `π_2(Γ) = {0, π_2(D0)}` and
  `π_2(D0) = σ(d0) = μ_2(i(X))`, so the `n = 0` part of
  `q(i(X)+Γ)` already meets `im σ` in `π_2(Γ)` — allowed
  by (2). The content of (2) is the `n ≥ 1` halving part:
  no iterated half of `i(X) + Γ` may land in
  `im σ ∖ π_2(Γ)`.
- Conclusion `i(P) ∈ Γ̄`: some `n ≥ 1` with `n·i(P) = m·D0`.
  For Coleman: if row `α` annihilates `log D0` then
  `n·F_α(P) = m·F_α((0,0)) = 0`, so `F_α(P) = 0` in `Q_3`.
  Saturation index n never needs computing. This is exactly
  the C1 replacement: rows annihilate the *known* subgroup,
  Stoll promotes to the endgame point.

Branch A analogue (for later): `y ≡ 0 (mod 12)`, take
`X = {y ≡ 0 (mod 4)}` or the mod-8 subdisk containing the
slice; same computation gives `μ_2(i(X)) = σ(d0)`, same
Γ-forced conclusion. Curves with s = 1 need no bypass
(rank already 1); bypass matters when s ≥ 2.

## 3. Condition (1) from Wall 1 output: the σ-matrix export

`σ(α) = 0` iff `α` is a square in `K_2*` (identifying
`J(Q_2)/2J(Q_2)` with `Im δ_2` via `δ_2`, and `σ(α)` with
the class of a representative of α in `K_2*/K_2*2`; this
identification is bridge B2a, already owed). By
nondegeneracy of the Hilbert pairing on `K_2*/K_2*2`
(dim `e + 2 = 2t+1`; C7: 15, C13: 27, C19: 39 — one
component since 2 totally ramified), `α` is a local square
iff `⟨α, γ⟩_2 = 1` for all `γ ∈ K_2*/K_2*2`.

Export addition (per curve, in the existing GP scripts):

- `sigmaPairingMatrix`: rows = test elements
  `γ_1..γ_{2t+1} ∈ K*` whose local classes span
  `K_2*/K_2*2`, columns = ambient basis `a_0..a_{amb-1}`,
  entry = `(1 - nfhilbert(nf, γ_j, a_i, 𝔓_2))/2 ∈ F2`.
  First try `γ_j` = ambient generators themselves: the
  ambient×ambient pairing matrix at 𝔓_2 (amb×amb, e.g.
  18×18 for C7) has rank ≤ 2t+1; **gate: rank = 2t+1**
  certifies the ambient spans `K_2*/K_2*2` locally. If rank
  falls short, add explicit local test elements
  `γ = 1 + z^k` (k odd/even ranges) and `γ = z`, `-1`
  until rank `2t+1`; record every γ as coefficient row.
  Cost: amb^2 `nfhilbert` calls at 𝔓_2 — same order as
  existing local-row computation, no new CAS stage.
- Derived in the verifier (Python, F2): restrict columns to
  Selmer kernel basis `B` (exported `kernelBasis`):
  `Σ = sigmaPairingMatrix · B`, size `(2t+1) × s`.
  `ker σ ≅ ker Σ` (under B2a identification).
  Condition (1) check: `ker Σ ⊆ span{d0Coords}` in the
  Selmer basis coordinates. Export `sigmaMatrix`,
  `kerSigmaBasis`, `cond1 : bool` in the JSON; verifier
  recomputes from `sigmaPairingMatrix` + `kernelBasis`,
  does not trust the GP-computed kernel.
- Also export `sigmaD0 = Σ · (coords of d0)` and assert
  `sigmaPairingMatrix · d0 = ` pairing vector of `-z`;
  cross-check `μ_2(i(X)) = σ(d0)` computationally:
  pairing vector of `4 - θ` (as element `4 - 1/z ∈ K*`)
  against all γ_j must equal that of `-θ`. This is the
  finite check of §2's claim, including normalisation
  factor: if they differ, normalisation or §2 is wrong —
  stop, do not proceed to halving.

Expected outcomes: C7 s = 1: `ker Σ ⊆ ⟨d0⟩` automatic
(either σ injective or `ker σ = ⟨d0⟩`); record which.
C13 s = 3: need `dim ker Σ ≤ 1`. Heuristic (Stoll §4,
Bhargava–Gross): σ injective with probability
`≥ 1 - 2^{1-g-dim J(Q_2)[2]}`-ish; g = 12, so failure
would be surprising but is a real gate, not a formality.
C19 s = 6, g = 18: same, more slack. If `dim ker Σ ≥ 2`:
enlarge Γ with any independent classes found by the
`mw_generators` search (each found class whose δ-image
lies in `ker Σ` direction helps), else bypass dead for
that curve — Coleman rows then need real generators.

Note: condition (1) uses only the *fake* Selmer group as
exported; if `ker ψ ≠ 0` (C13/C19 class group uncertified),
exported s is `dim Sel_fake` and Σ is computed on it.
`ker σ_fake ⊆ ⟨d0⟩` implies the condition for the true
Selmer group (subgroup), and condition (2) with
`im σ_fake ⊇ im σ_true` is stronger than needed
(Remark 4.2 principle: larger S still valid). So the bypass
is **robust to ker ψ**: it consumes the fake Selmer group
directly and never needs `dim Sel = s` or `h_K = 1`, only
that exported kernel ⊇ true Selmer (B1/B2b direction:
ambient exhaustiveness + local conditions necessary, not
sufficient). State this in provenance; it is a genuine
advantage over the rank-bound route, which needs the
threshold `s ≤ t-3` for the true group.

## 4. Condition (2): computing q(i(X) + Γ) by halving

`Y := q(i(X) + Γ) ⊆ J(Q_2)/2J(Q_2)`, identified via `δ_2`
with a subset of `Im δ_2 ⊆ K_2*/K_2*2`, represented by
pairing vectors against the γ_j of §3 (length 2t+1 bits) —
same coordinates as `im σ` columns, so condition (2) is a
finite set inclusion in `F2^{2t+1}`:
`Y ∩ colspace(Σ) ⊆ {0, sigmaD0}`.

Computation (Stoll §3 + §5, implement in Python/PARI,
no Sage, no Coleman):

1. Representative point: `y = 4`, `X_4 = sqrt(g_t(4)) ∈ Q_2`
   (`g_t(4) = 4f_t(4)+1 ≡ 1 mod 8`), Hensel to precision
   `2^N`, N from step 4. `P_4 = (4, X_4) ∈ X`,
   `i(P_4) = [P_4 - ∞]`, Mumford `(a,b) = (y-4, X_4)`.
   Γ-cosets: representatives `R = {0, D0}` for `Γ/2Γ`.
   By Lemma 2.4 recursion: `q(i(X)+Γ)` is generated by
   `π_2(i(P) + T)`, `T ∈ R`, plus `q(Q + Γ)` over halves
   `Q` of `i(P) + T`, modulo Γ-equivalence of halves.
   Constancy on X: Cor 3.2 — q∘i is constant on subdisks
   of radius `2^{-(e(n+1)+μ)}`-type bound once
   `ν(i(P)+Γ) ≤ n` is certified; in practice subdivide
   `y ≡ 4 (mod 8)` by `y mod 2^k` (k = 3,4,...) and check
   q-values stabilise / agree on representatives, with the
   Cor 3.2 bound recorded as the labelled justification
   (bridge field S2b, §5). Expected: constant already at
   k = 3 because `μ_2` is constant (§2) — but q sees
   halves, not just μ_2, so this must be verified, not
   assumed. If not constant, export Y as union over the
   finite subdisk partition actually used.
2. Halving (Stoll Prop 5.1): given Mumford `(a,b)` over
   `Q_2` (precision `2^N`), decide `P ∈ 2J(Q_2)` by
   whether `μ_2(P) = 1` in `K_2*/K_2*2` — pairing vector
   zero, reusing §3 γ_j and `nfhilbert`-style local symbol
   computation in the 2-adic field (implement via PARI
   `nfhilbert` on global representatives approximating the
   Mumford data, or direct local arithmetic in
   `Q_2[z]/(g_{2t})` — design choice at implementation;
   precision bookkeeping is the risk, see friction).
   If divisible, find `s` with `s^2 ≡ (-c)^{deg a}(a - a_1 f_1)
   (mod g_t)` in `Q_2[y]`, where Stoll's `c` is the leading
   coefficient of `g_t`, i.e. **`c = 4`** (`g_t = 1 + 4Y + … +
   4Y^{2t-1}`, not monic; correction per
   `drafts/stoll_51_transcription.md` §2–§3, which transcribes
   Prop. 5.1/(5.1)–(5.3) and defines `a_1, f_1, u, v, w, r`).
   `c = 4` is square-equivalent to `c = 1`
   (`(-4)^d = (-1)^d (2^d)^2`, `d = deg a`: same half, `s, u, v`
   rescaled by `2^d`), but mixing normalisations is a
   precision/bookkeeping hazard over `Q_2`; implement the true
   `c = 4` normalisation and declare it in the code/export
   header (transcription §3.2, §6). Solve the
   congruence system (5.1) for `(u,v,w)`, half is
   `Q = [w, r]`. All halves: `s` up to sign and
   `J(Q_2)[2]`-translates; `J(Q_2)[2]` here: 2-torsion
   from factorisation of g_t over Q_2 — g_t has the
   totally ramified root θ of degree 2t-1 over Q_2? No:
   θ generates K_2, degree 2t-1, so g_t is irreducible
   over Q_2, `J(Q_2)[2] = 0`, half is unique if it exists.
   Verify irreducibility over Q_2 in the export (Newton
   polygon at 2, already in field-data drafts). Unique
   halves make the tree a path per coset — major
   simplification, state it as a checked input, not folklore.
3. Recursion terminates when a node `Q` has `ν(Q+Γ) = 0`
   (pairing vector of both `Q`, `Q+D0` nonzero) — record
   `π_2(Q)`, `π_2(Q+D0)` in Y and stop that branch.
   Non-termination would mean `i(X)` meets `cl(Γ)` beyond
   the known coset (Lemma 2.5); cap depth (e.g. 40) and
   report FAIL with the depth reached, do not silently
   truncate Y. Expected depth: small (ν bounded by
   2-adic distance from i(X) to cl(Γ); Y/R size O(g^2)
   heuristic, Stoll §4).
4. Precision: work mod `2^N` with N chosen so pairing
   vectors (which depend on classes mod squares, i.e. on
   `1 + 𝔪^{2e+1}` in K_2, `v(2) = e`) are stable:
   Mumford coefficients to `2^{N}`, `N ≥ 2e + guard`,
   guard ≥ 10, and re-run at `N + 10` asserting Y
   unchanged. Export N, guard, and both Y sets.

Export (`stoll_q_export.json` per curve): t, disk
congruence, representative(s), halving tree nodes
(Mumford a,b coefficient rows mod 2^N, parent index,
pairing vector), Y as list of bitvectors, `imSigmaBasis`
(= colspace Σ basis), `pi2Gamma = {0, sigmaD0}`,
`cond2 : bool` recomputed by verifier from Y + Σ.
Provenance flags: `HALVING-PRECISION-N`, `Q-CONSTANCY-COR3.2`
(labelled), `J_Q2_2TORSION-ZERO` with Newton-polygon cert.

Failure modes, pre-registered: (i) Y meets
`colspace(Σ) ∖ {0, sigmaD0}` ⇒ condition (2) fails;
continuation: enlarge Γ (found classes), or shrink X
using the mod-9 part of the slice — but q is 2-adic, X
shrinking must be 2-adic (`y mod 2^k` from a stronger
congruence than Branch B gives: none available), so
realistically enlarge Γ or abandon bypass for that curve.
(ii) Halving precision instability ⇒ raise N; if Y keeps
growing, ν is large, log depth/ν and stop. (iii) q not
constant on X at feasible subdivision ⇒ export union;
if partition explodes, bypass impractical, log it.

## 5. Lean bridge design

New file (main agent checks, serialized):
`h2_stoll_bridge.lean`, minimal imports, following the
checked `h2_coleman_p3_bridge.lean` pattern: finite F2 data
consumed by `decide`/matrix identities, theory in exactly
labelled fields, per-field OBLIGATIONS rows at creation.

```lean
structure StollCert (t s : ℕ) where
  /-- Σ : (2t+1) × s over F2, columns = σ of Selmer basis. -/
  sigmaMatrix : List (List Bool)      -- or Matrix (Fin ..) (Fin ..) (ZMod 2)
  d0Coords : List Bool                -- length s
  sigmaD0 : List Bool                 -- length 2t+1
  qSet : List (List Bool)             -- Y, bitvectors length 2t+1
  cond1 : kerOf sigmaMatrix ⊆ span {d0Coords}   -- finite, decide
  cond2 : ∀ y ∈ qSet, y ∈ colspace sigmaMatrix →
            y = 0 ∨ y = sigmaD0                  -- finite, decide
  /-- S1 (labelled): exported Σ, d0Coords, qSet are the
      Stoll data for C_t: sigmaMatrix = σ on a basis of a
      group containing Sel^(2) (fake allowed, §3), qSet ⊇
      q(i(X)+Γ) for X the endgame subdisk, Γ = ⟨D0⟩,
      identifications via δ_2 / B2a normalisation. -/
  stoll_data_spec : ∀ (s : CurveSol t), s.y % 36 = 20 →
      ∃ n m : ℕ, 1 ≤ n ∧ (n : ℤ) • (iOf s) = m • D0class
      -- ^ shape only: iOf/D0class are placeholders for the
      -- labelled Jacobian-class language; see below.
```

Honesty constraint: Mathlib has no Jacobian of `C_t`, no
`J(Q_2)`, no δ/σ. So `stoll_data_spec` cannot literally
state Thm 2.1's conclusion in current vocabulary. Two
packagings, in order of preference:

- **(A) Fuse with Coleman C1 (recommended).** Do not create
  a standalone Stoll conclusion. Instead replace C1's
  justification: new field
  `annihilator_vanishes_of_stoll : (rows annihilate log D0,
  finite ortho_mod check against the single D0 log row) →
  ∀ endgame s, series vanishes`, labelled, with doc comment
  citing Thm 2.1 + §2–§4 data + cond1/cond2 finite checks
  consumed as hypotheses of the field. Assembly
  `no_curve_sol_of_bridge3` unchanged. Obligation rows:
  S1a σ-identification (B2a), S1b qSet ⊇ q(i(X)+Γ)
  (halving + Cor 3.2 constancy), S1c Thm 2.1 application
  (published theorem, Γ = ⟨D0⟩, saturation ⇒ vanishing).
  This keeps one labelled field where C1 was, but its
  discharge path is now: finite F2 checks (in Lean) +
  Sage log of D0 only + published Stoll — no generator
  search, no saturation cert. Strictly weaker assumption
  than current C1 for C13/C19 (which implicitly needs
  finite-index H); for C7 equivalent (rank 1 known).
- **(B) Standalone StollCert with abstract class group.**
  Introduce an abstract additive group `Jt` with elements
  `iOf s`, `D0class` as structure fields and
  `stoll_data_spec` as above; then a lemma deriving series
  vanishing from a log homomorphism `Jt → ℤ_[3]^g`-shaped
  abstract map. More reusable (Branch A), but adds abstract
  vocabulary whose instantiation is itself labelled;
  risk of vacuous-field drift. Only if Branch A needs the
  same bridge for ≥ 3 curves — decide after C13 gate.

Finite-check shapes: `cond1`/`cond2` as `decide` over
explicit Bool lists is fine at these sizes (Σ ≤ 39×6,
|Y| expected ≤ ~100); if `decide` is slow, reuse
`F2KernelCert` projection identities from
`h2_selmer_kernel_cert.lean` for cond1 (kernel basis +
left inverse), and list-membership for cond2. Forbidden
tokens: none needed; standard axioms only.

What Lean does NOT verify: halving tree arithmetic mod 2^N
(exported for external verifier; in-Lean Mumford arithmetic
over ZMod (2^N) is possible later if obligation pressure
demands — polynomial congruences (5.1) are finite checks,
but the *completeness* of the tree (no missing halves,
constancy on X) remains labelled regardless, so in-Lean
tree checking buys little; skip initially).

## 6. Test plan: C7 plumbing, C13 gate, C19 scale

- **G0 (normalisation, before anything):** on C7 export,
  pairing vector of `4 - 1/z` equals pairing vector of
  `-z` (§3 cross-check) and `d0 ∈ ker M` as already
  asserted. Failure = normalisation factor mismatch;
  fix declaration, rerun export. Cheap, decisive.
- **C7 test (plumbing):** add sigmaPairingMatrix to
  `c7_selmer_export.gp`, run in CAS queue after current
  bnfcertify, verifier recomputes Σ (15×1), cond1
  (automatic), sigmaD0 (record zero/nonzero — either is
  consistent). Halving: implement §4 for t = 7, compute Y;
  cond2 automatic if s = 1 (`colspace Σ = {0, sigmaD0}`),
  so the test validates halving/precision/constancy code
  and Y size/depth, not the mathematics. Success criterion:
  Y stable under N → N+10, depth finite, q constant on
  `y ≡ 4 (mod 8)` representatives `y = 4, 12, 20, 28`.
- **C13 gate (the real test):** Σ 27×3 from export;
  cond1: `dim ker Σ ≤ 1` and `ker Σ ⊆ ⟨d0⟩`. Then halving
  genus 12, Y, cond2. Both pass ⇒ C13 endgame reduces to
  Coleman rows annihilating D0 (Sage, one log vector,
  lead gate `v3(c0) = 0` as in p3 redesign) — generator
  search for C13 cancelled. Either fails ⇒ §3/§4
  continuations (enlarge Γ / abandon), decision logged
  with the failing matrix/Y as evidence.
- **C19:** same, Σ 39×6, genus 18 halving; only after C13
  halving cost (time, precision, depth) is measured.
- **Branch A:** per curve with s ≥ 2, same pipeline;
  disk `y ≡ 0 (mod 4)` subdisk per slice; queue behind
  per-t Selmer export. s = 1 curves skip bypass entirely.

Order vs Coleman primary route: Stoll gates are cheap
(F2 + 2-adic halving in Python/PARI) relative to Sage
generator logs; run cond1 as soon as each Selmer export
lands, before staffing generator search for that curve.
Sage D0 log + lead gate still needed either way — bypass
removes generators, not Coleman.

## 7. Kill criteria

- G0 fails and normalisation cannot be reconciled ⇒ §2
  disk identification wrong; bypass design void, log and
  revert to generator search.
- C13 `dim ker Σ ≥ 2` and no extra classes found at search
  budget ⇒ bypass dead for C13 (condition (1) is necessary
  for Thm 2.1 with this Γ; no workaround within Stoll).
- cond2 fails with Y ∩ im σ containing a class outside
  π_2(Γ) that persists under Γ enlargement by found
  classes ⇒ bypass dead for that curve.
- Halving non-termination / precision instability at
  N ≤ 200 ⇒ impractical; log ν/depth evidence, abandon.

## 8. Sources

- Stoll, *Chabauty without the Mordell–Weil group*,
  7 Dec 2017: Thm 2.1, Lemma 2.4/2.5, Thm 2.6, Alg 2.7,
  §3 Cor 3.2, §4 Alg 4.1 + Remark 4.2, §5 Prop 5.1.
  http://ftp.mathe2.uni-bayreuth.de/stoll/papers/ratpts-selmer-2016-12-07.pdf
- Poonen–Stoll, *Most odd degree hyperelliptic curves have
  only one rational point* (origin of Thm 2.1 form).
- Repo: `drafts/mw_generators_rank_gt1.md` §5,
  `drafts/wall1_c7_selmer_pipeline.md` §5–§6 (local rows,
  beta targets), `drafts/coleman_p3_redesign.md` §1–§2
  (endgame disk), `h2_coleman_p3_bridge.lean` C1 field.

## Friction footer

- Slowed by: the §5 sketch's two compressions — Γ = torsion
  vs Γ = ⟨D0⟩ conclusion strength, and "σ = v = 2 block"
  duality — each needed the primary source (Thm 2.1 vs
  Alg 4.1) plus the §2 valuation computation to resolve;
  neither is visible from repo drafts alone.
- Guessed: ambient generators span `K_2*/K_2*2` locally
  (rank gate specified, fallback test elements named);
  q constant on `y ≡ 4 (mod 8)` (constancy check specified,
  subdivision fallback); halving depth/Y size small
  (heuristic only); `J(Q_2)[2] = 0` from irreducibility of
  g_t over Q_2 (Newton polygon cert owed in export);
  normalisation factor cancels in §2 ratio (G0 gate).
- Rule that would help: bypass/alternative-route briefs
  state the exact theorem form and conclusion strength
  being invoked (here: Thm 2.1 with Γ, conclusion =
  saturation, not disk-empty), and which exported matrices
  the conditions consume — condition (1) needing a matrix
  the exporter does not yet produce is exactly the kind of
  gap that is cheap before the CAS run and expensive after.
