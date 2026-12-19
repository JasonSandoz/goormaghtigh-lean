# C₁₉ Poitou–Tate detector — NO-GO; detector proves ψ ≡ 0 and is blind to extra classes

Date 2026-12-19. No Lean run. Single target R1.H2.R1.H2, branch-B curve t=19.
Computation: `drafts/h2_c19_pt_detector.py`, output
`drafts/h2_c19_pt_detector.out` (EXIT:0, pure Python F₂ linear algebra).
Phi rows are from main-workspace `drafts/h2_vann_mod2_c19.out`
(authoritative; the C₁₉ Phi rows in `h2_vann_mod2.md` §3 are wrong,
STATUS.md — not used; script asserts transcription against the `.out`).
Inputs: `h2_c19_kerpsi.md` (fake dim 6, `dim Sel⁽²⁾ = 6 + dim ker ψ`,
threshold `dim ker ψ ≤ 10`, pattern needs `ker ψ = 0`),
`h2_c13_c19_dim_bounds.md` (local ranks, `dim Q_loc = 6`),
`h2_vann_mod2.md` (Φ, `U_F`, good pattern; GRH label inherited).

## 0. Verdict

**NO-GO.** A Poitou–Tate / Hilbert-symbol detector with test classes in
the fake Selmer group `F` (dim 6) cannot detect, bound, or exclude extra
Selmer classes, and cannot save the annihilator pattern. Sharper: the
detector pairing is perfect on `Q_loc` and reciprocity forces

```
ψ : Cl_K[2] → Q_loc   is identically zero,
dim Sel⁽²⁾ = 6 + dim Cl_K[2]        (k := dim ker ψ = dim Cl_K[2]),
```

so the GRH label `ker ψ = 0` is *equivalent* to `Cl_K[2] = 0` (not merely
implied by it), the threshold is `dim Cl_K[2] ≤ 10`, and every PT detector
functional vanishes on every class it was meant to detect. This also
corrects `h2_c13_c19_dim_bounds.md` §2: `dim Q_loc = dim F = 6` is
Poitou–Tate duality, not a numerical coincidence — but duality gives an
identity, not a bound (the quotient-bound retraction stands).

What PT does give, exactly: detector rank 6 with kernel `ker ψ = Cl_K[2]`;
Greenberg–Wiles identity `dim Sel_relaxed(2) − dim Sel_strict(2) = 18`;
`k − s ≤ 12` where `s = dim Sel_strict(2) ≤ k`. No bound on `k`, on
`dim Sel⁽²⁾ ≤ 16`, or on the position of `Φ(extra)` follows. The pattern
survival criterion in Φ-coordinates is computed in §4: it depends only on
where `Φ(extra)` sits, about which PT says nothing. GRH label stands.

## 1. Setup and labelled inputs

`C₁₉`, genus `g = 18`, `K = ℚ[z]/(g)`, `deg g = 37`, signature `(1,18)`,
`S' = {𝔭₂}`. Labelled inputs (same status as Selmer/vann notes):
2-descent description `Sel⁽²⁾ ≅ {α ∈ K*/K*² : Nα ∈ ℚ*², α_p ∈ L_p ∀p}`,
fake Selmer `F` dim 6 with basis as in the `.out` (unit products),
`dim Sel⁽²⁾ = 6 + dim ker(ψ : Cl_K[2] → Q_loc)`,
`Q_loc = V/(L₂ + units_norm)` where
`V = {ξ₂ ∈ K₂*/sq : Nξ₂ ∈ ℚ₂*²}`, `dim V = 36`,
`dim L₂ = 18`, `dim units_norm = 18`, `rank(L₂ + units_norm) = 30`
(dim-bounds table, recomputed there from `c19_selmer.out`).
Standard inputs: local Tate pairing on `H¹(ℚ₂, J[2])` (dim 36) identified
under descent with the Hilbert symbol on `V`; Kummer image `L₂` maximal
isotropic; Hilbert reciprocity in `K`; tame symbol at odd primes.

Script-verified from `.out` Phi rows: `Φ(L₂)` rank 18 (`Φ : L₂ ≅ 𝔽₂¹⁸`),
`Φ(F)` rank 6 (so `loc₂|_F` injective, `F ∩ Sel_strict(2) = 0`),
`Φ(D₀) ∈ Φ(F)` with coefficients `[1,0,1,0,0,0]` in the `.out` basis
order, `dim U_F = Φ(F)^⊥ = 12` with span equal to the `.out` U-basis span,
good-pattern `c* = [1,0,1,1,0,1,0,…,0,1] ∈ U_F`.

## 2. The detector pairing is perfect, and ψ ≡ 0

Hilbert symbol on `K₂*/sq` (dim 39, nondegenerate) restricts
nondegenerately to `V` (dim 36): `V^⊥` in the full space is the embedded
`ℚ₂*/sq` (dim 3, via `(c,ξ) = (c,Nξ)_{ℚ₂}` and dimension count), and
`V ∩ ℚ₂*/sq = 0` since `N(c) = c³⁷ ≡ c (mod sq)`.

- `L₂ ⊂ V`, dim 18, isotropic (Kummer maximal isotropic), so
  `L₂^⊥ ∩ V = L₂`.
- `units_norm ⊂ V`, dim 18, isotropic: for global norm-+1 units
  `u₁,u₂`, Hilbert reciprocity gives `∏_𝔭 (u₁,u₂)_𝔭 = 1`; at odd `𝔭`
  both are units so the tame symbol is 1; at the real place
  `N(u₁) = +1` forces `u₁ > 0` (complex pairs contribute positively),
  so the symbol is 1; hence `(u₁,u₂)_{𝔭₂} = 1`. So
  `units_norm^⊥ ∩ V = units_norm`.
- `F ⊆ L₂ ∩ units_norm` (fake classes are norm-+1 units in `L₂`), and
  `dim(L₂ ∩ units_norm) = 18+18−30 = 6 = dim F`, so equality.

Therefore `(L₂ + units_norm)^⊥ ∩ V = L₂ ∩ units_norm = F`, and the
Hilbert symbol induces a **perfect pairing**

```
F × Q_loc → {±1},    (η, [ξ₂]) ↦ (α_η, ξ₂)_{𝔭₂}.
```

This is the PT duality behind `dim Q_loc = dim F`.

Detector: for `ξ = [𝔞] ∈ Cl_K[2]`, `𝔞² = (β)`, adjust `β` by `−1` if
needed so `Nβ` is a square (`N(−1) = −1`, deg 37); `ψ(ξ) = [β₂] ∈ Q_loc`.
For `η ∈ F`, `D_η(ξ) := (α_η, β)_{𝔭₂}` is well defined (changing `β`
by a norm-+1 unit `u` changes it by `(α_η,u)_{𝔭₂} = 1` by the isotropy
above; changing `𝔞` by a principal ideal changes `β` by a square) and
depends only on `ψ(ξ)` (changing `β₂` by `L₂` is invisible since
`α_η ∈ L₂` isotropic; by `units_norm` invisible as above). By perfectness
`η ↦ D_η` is an isomorphism `F ≅ Hom(Q_loc, {±1})`: the detector detects
`ψ(ξ)` exactly, with kernel `ker ψ`.

But reciprocity computes `D_η(ξ)` directly: `α_η` is a unit, `β` has even
valuation at every finite prime, so at odd `𝔭`, `β` is a unit times a
square locally and `(α_η,β)_𝔭 = 1` (tame); at ∞, `α_η > 0` so the symbol
is 1. Hence `(α_η,β)_{𝔭₂} = 1` for all `η ∈ F`, all `ξ ∈ Cl_K[2]`.
Perfectness then gives **`ψ(ξ) = 0` for all `ξ`**, i.e. `ψ ≡ 0` and

```
k = dim ker ψ = dim Cl_K[2],   dim Sel⁽²⁾ = 6 + dim Cl_K[2].
```

Intuition: `𝔭₂` is the only prime where the local condition is not
already forced by even valuation + norm, and reciprocity makes that last
condition automatic modulo global units. The 6 conditions counted by
`Q_loc` are exactly dual to the 6 fake classes and are already satisfied
by every class-group class. A detector built from `F` therefore returns
`+1` on everything: it cannot distinguish extra classes from fake ones,
let alone bound their number. (Contrast C₁₃, where the extra prime 269
leaves a possibly nonzero `ψ` component; that is the sibling task.)

## 3. Greenberg–Wiles / modified local conditions: identities only

In `J[2]`-cohomology (self-dual, `J(ℚ)[2] = 0`, `dim H¹(ℚ₂,J[2]) = 36`,
`L₂` dim 18 maximal isotropic), PT/Greenberg–Wiles for relaxing resp.
strictifying the condition at 2 only gives

```
dim Sel_relaxed(2) − dim Sel_strict(2) = 18,
loc₂(Sel_relaxed)/L₂ = loc₂(Sel_strict-dual)^⊥  (annihilator identity),
```

and with `s := dim Sel_strict(2)`: `s ≤ k` (strict classes inject into
`ker ψ = Cl_K[2]` since `F ∩ strict = 0` by `Φ(F)` rank 6, §1) and
`dim loc₂(Sel⁽²⁾) = 6 + k − s ≤ 18`, i.e. **`k − s ≤ 12`**. That is the
only inequality PT yields here, and it does not bound `k`: strict classes
(extra classes trivial at 2) are invisible to `loc₂` and to the detector,
and `s` can a priori absorb all of `k`. In particular `k ≤ 10`
(threshold) does not follow — even `s = 0` would give only `k ≤ 12`.
Cassels–Tate adds only parity: `dim Sel⁽²⁾ = rank + dim Sha[2]`
(torsion 0), CT alternating nondegenerate on `Sha[2]/divisible`, rank
unknown `≥ 1`; test classes beyond `F` are themselves unknown extra
classes, so no computable detector matrix exists. Dual Selmer is the
same class-group type (dead_end.md quotient-bound entry); PT relates
`k` to `s` and to itself, never to the local ranks alone.

## 4. Pattern survival in Φ-coordinates (computed, .out rows)

`U_true = Φ(Sel⁽²⁾)^⊥ = U_F ∩ Φ(extra)^⊥`, `dim U_F = 12`. Good-pattern
affine space `G = {c ∈ U_F : c₀=1, c₁=0, c₁₇=1}`: script verifies
`π : U_F → 𝔽₂³`, `c ↦ (c₀,c₁,c₁₇)`, is surjective and `|G| = 512`
(dim 9). An extra class `ξ` imposes the affine equation
`Φ(ξ)·c = 0` on `G`. Hence, exactly:

- Pattern survives iff the span of functionals `Φ(extra)|_{U_F}`
  contains **no bad functional**, where the bad functionals are the 4
  functionals constant `1` on `G`:
  `ev₀, ev₀+ev₁, ev₁₇, ev₁+ev₁₇` restricted to `U_F`.
- A single extra class kills the pattern iff
  `Φ(ξ) mod Φ(F) ∈ {e₀, e₀+e₁, e₁₇, e₁+e₁₇} + Φ(F)` — 4 of the 4096
  classes in `𝔽₂¹⁸/Φ(F)` (script: exhaustive check over all `2¹⁸`
  vectors, 256 = 4·|Φ(F)| killers). The specific `c*` survives `ξ` iff
  `Φ(ξ)·c* = 0`, one linear condition.
- With `k' := dim span Φ(extra)|_{U_F} = k − s ≤ 12`: pattern death is
  possible already at `k' = 1`, survival possible up to `k' = 11`, forced
  death only at `k' = 12`. Exact counts of `k'`-subspaces of `(U_F)^*`
  avoiding all bad functionals are tabulated in the `.out`
  (e.g. fraction avoiding: `k'=1`: 0.999, `k'=6`: 0.940, `k'=9`: 0.588,
  `k'=11`: 0.125) — heuristic robustness only, **not** a proof: PT
  imposes no restriction on `Φ(ξ)` beyond `ξ₂ ∈ L₂`, and `Φ : L₂ ≅ 𝔽₂¹⁸`
  is an isomorphism, so every bad coset is a priori attainable by a local
  class; only global existence (i.e. `Cl_K[2]` itself) decides.

## 5. Obligations / dead ends / reproducibility

- **Obligation unchanged, relabelled:** C₁₉ Selmer dim 6, rank ≤ 6, and
  `ann_exists` pattern stay GRH-conditional, with hypothesis now
  `Cl_K[2] = 0` exactly (`ker ψ = Cl_K[2]`); threshold hypothesis
  `dim Cl_K[2] ≤ 10`. Do not quote `dim Sel⁽²⁾ ≤ 16`, `rank ≤ 12`, or the
  pattern as unconditional.
- **Dead end (record):** PT/Hilbert detector with fake-Selmer test
  classes for C₁₉ — pairing is perfect on `Q_loc` but `ψ ≡ 0` by
  reciprocity, so detector is identically trivial on `Cl_K[2]`;
  Greenberg–Wiles modified conditions give `k − s ≤ 12` and identities,
  no bound on `k = dim Cl_K[2]`; Cassels–Tate gives parity only.
  `dim Q_loc = dim F` is duality, not a bound (quotient bound stays
  retracted).
- **What would close it:** a global input bounding `Cl_K[2]` (none
  feasible, `h2_c19_kerpsi.md`), or computing `Φ(extra)` / `V_ann`
  directly (requires the extra classes or MW generators), or a descent
  avoiding `Cl_K[2]`. PT duality alone cannot.
- **Reproducibility:** `python3 drafts/h2_c19_pt_detector.py` in the
  branch worktree (pure Python, <1 s, EXIT:0, output
  `drafts/h2_c19_pt_detector.out`). Phi/U rows embedded from
  main-workspace `drafts/h2_vann_mod2_c19.out` and asserted against that
  file when present; `.md` §3 C₁₉ Phi rows deliberately not used.
  Hilbert/Tate identification, maximal isotropy, descent description,
  and local ranks are labelled standard/computed inputs, not reproved.
  No Lean run, no push.
