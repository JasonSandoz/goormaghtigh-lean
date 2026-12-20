# Coleman p=3 gate, general t — audit of the C13/C19 generalization

Date: 2026-12-19. Swarm agent 1 of 10, disjoint scope: this file
only. No Lean, no git, no heavy CAS. Light exact Python
enumeration this session (reproduced in §2). Uncommitted until
both walls finished (Jason).

Claim under audit (Jason, 2026-12-19 11:42 PST): the C7
S-centred Newton-dominance theorem generalizes verbatim to
C13 (g=12) and C19 (g=18); unique mod-3 root, Hensel root
y(S) with unit derivative, leading coefficient
c_{α,0} ≡ 2A(2) (mod 3), same finite gate A(2) ≢ 0 (mod 3),
margin Δ_k(m) = 2km − v3(2k+1) > 0, dim(Ann) ≥ 9 / ≥ 12
from r ≤ 3 / r ≤ 6, y ≡ 20 (mod 81) local solvability split,
survival fractions 2/3, 4/9, 11/27 → 3/8, and a four-piece
Lean certificate spec.

## 0. Verdict

**Correct in substance, with one notation translation and one
logical gap to close at export time.**

1. Every number in the claim reproduces exactly (§2), once
   the user's `f_t` is read as the repo's `g_t` (§1). The
   dominance argument is genuinely t-independent given three
   inputs: simple root `r ≡ 2 (mod 3)` with unit derivative,
   series integrality at `S`, and one annihilator row passing
   the finite gate. Genus, `2t−1`, and the `1/(2k+1)` poles
   create no new obstruction; the margin lemma is uniform.
2. **Gap:** `dim(Ann) ≥ 9` (resp. 12) does **not** by itself
   imply a row outside the kernel of `α ↦ A(2) mod 3`. A
   9-dimensional subspace of `F_3^12` can lie inside a
   hyperplane. Existence of a gate-passing row is a genuine
   per-t empirical fact about the actual annihilator (MW-log
   annihilator or Stoll σ-rows, whichever is exported), not a
   dimension corollary. This is exactly the per-t unit-row
   verification already queued for t=13,19; the claim's
   "you only need one row outside its codimension-1 kernel"
   must not be read as "dimension guarantees one exists".
   C7 passed empirically (3 of 5 primitive rows,
   `drafts/newton_dominance_audit.md` §3); C13/C19 are open
   until the D0 log / σ export lands.
3. The four-piece Lean spec is right in outline; §4 gives the
   exact consumed form aligned with the checked
   `h2_coleman_p3_bridge.lean` shapes (integer proxy value,
   labelled theory fields), including which pieces are finite
   `decide` checks, which are proved lemmas, and which stay
   labelled.

## 1. Notation pins (read before comparing any two docs)

- **User's `f_t` = repo's `g_t`.** Repo desk model:
  `x^2+x = f_t(y)`, `f_t = y+...+y^{2t-1} = R_{2t}(y)−1`,
  `W = 2x+1`, `W^2 = g_t(y) := 4f_t(y)+1 = 4R_{2t}(y)−3`.
  The claim's "`f_t(2) ≡ 0 (mod 3)`", "`f_t(−1) = −3`",
  "`f_t(0) = 1`" are statements about `g_t`; repo `f_t`
  gives `f_t(2) = 2^{2t}−2`, `f_t(−1) = −1`, `f_t(0) = 0`.
  All roots/derivatives below are `g_t`, `g_t'`. Exporters
  must write `g_t` or the next audit re-derives this.
- **User's `c_{α,0}` = Newton audit's `b0`**, the linear
  coefficient in the S-centred series
  `F_α = b0·w + Σ_{k≥1} b_{2k} w^{2k+1}/(2k+1)`, `w = W`.
  It is **not** the `c0` of `h2_coleman_p3_bridge.lean`
  (`DiskSeriesCert3.coeffs`, constant term at the P*-centre
  `v = x−1`, whose lead `¬3∣c0` FAILED at C7). Same letter,
  different centre, opposite verdicts. Lean spec in §4 names
  it `gateCoeff` / `b0` only.
- **Row/basis:** `α = Σ_{j=0}^{g−1} a_j ω_j`,
  `ω_j = y^j dy/W`, `g = t−1`, `A(y) = Σ a_j y^j`,
  `A(2) = Σ a_j 2^j`. Row primitive integral:
  `min_j v3(a_j) = 0`. Note the gate `¬3∣A(2)` already
  implies primitivity (if all `3∣a_j` then `3∣A(2)`), so
  primitivity is provenance, not a separate finite field.
  Sage-basis conversion factors are 3-adic units
  (`2^{2i−11}` at C7) and do not affect the gate, but the
  exported row must state its basis.
- **`S = (r, −1/2)`** desk coordinates, `g_t(r) = 0`,
  `r ∈ Z_3`, `r ≡ 2 (mod 3)`. User's `y(S)` is this `r`.
  Endgame disk: `w = W ≡ 0 (mod 3)`, i.e. `x ≡ 1 (mod 3)`,
  `y ≡ 2 (mod 9)` on Branch B (`y ≡ 20 (mod 36)`).

## 2. Verification (exact Python, this session)

`g_t(y) = 4·Σ_{i<2t} y^i − 3`, `g_t'(y) = 4·Σ_{1≤i<2t} i·y^{i−1}`.

| t | g | mod-3 roots | r mod 27 | r mod 81 | r mod 3^12 | g_t'(r) mod 9 | g_t'(2) mod 3 |
|---|---|---|---|---|---|---|---|
| 7  | 6  | {2} | 2  | 2  | 55487  | 1 | 1 |
| 13 | 12 | {2} | 11 | 38 | 448697 | 7 | 1 |
| 19 | 18 | {2} | 20 | 47 | 467336 | 4 | 1 |

All entries match the claim verbatim (Hensel lift unique at
each step, asserted in code). Uniform facts behind the table,
valid for every `t ≡ 1 (mod 3)` — in fact the root exists for
all `t` and the derivative is a unit iff `3 ∤ t`:

- `g_t(0) = 1`, `g_t(1) = 8t−3 ≡ 2t (mod 3)`,
  `g_t(2) = 2^{2t+2}−7 ≡ 0 (mod 3)`. Unique mod-3 root
  `y ≡ 2` when `3 ∤ t` (if `3∣t`, `y≡1` is also a root —
  Branch A 3∣t curves are a different setup, p=5).
- `g_t'(2) = 4·Σ_{i=1}^{2t−1} i·2^{i−1} ≡ Σ i(−1)^{i−1}
  = t (mod 3)` (pair `(2j−1)−2j = −1`, last term `2t−1`).
  Claim's `−2t ≡ t ≡ 1 (mod 3)` is the same residue; state
  it as `≡ t` in Lean to avoid a spurious sign. Hence
  `v3(g_t'(2)) = 0`, Hensel gives unique `r ∈ Z_3`,
  `r ≡ 2 (mod 3)`, `g_t'(r)` a unit, and
  `g_t'(r) ≡ g_t'(2) ≡ 1 (mod 3)` (mod-9 values 1/7/4 in
  the table are t-specific, only mod 3 is consumed).
- Leading coefficient: `y = Y(w^2)` with
  `Y ∈ Z_3[[u]]` by formal inversion (`g_t'(r)` unit,
  `r ∈ Z_3`, integral coefficients), `Y'(0) = 1/g_t'(r)`;
  `α = A(y)·dy/W = 2A(Y(w^2))·Y'(w^2) dw`, so every
  `b_{2k} ∈ Z_3` and
  `b0 = 2A(r)/g_t'(r) ≡ 2A(2) (mod 3)`.
  Claim's `c_{α,0} ≡ 2A(2)` confirmed, factor 2 included.
  Gate `A(2) ≢ 0 (mod 3)` ⟺ `b0` unit, for every such t.
- Margin: `Δ_k(m) = 2km − v3(2k+1) ≥ 1` for all `k,m ≥ 1`
  (checked k<500; proof: `3^{v3(2k+1)} ≤ 2k+1 < 3^{2k} ≤
  3^{2km}` — actually `2k+1 < 3^{2k}` for k≥1 by induction,
  so `v3(2k+1) < 2k ≤ 2km`). Minimum at `k=m=1`: `Δ=1`;
  `Δ_4(1)=6`, `Δ_13(1)=23` as claimed. Hence tail term k
  has valuation `≥ (2k+1)m − v3(2k+1) ≥ m+1 > m =
  v3(b0·w)`, so `v3(F_α(P)) = m` exactly, `F_α(P) ≠ 0`,
  for every endgame point `P ≠ S`, given `F_α(S) = 0`
  (labelled theory field: `[S−∞]` 2-torsion, `[P0−∞] = D0`,
  α annihilates the relevant logs — provenance must state
  whether α annihilates full MW logs or only `log D0` /
  Stoll σ-span; the consumed vanishing is at solution
  classes, see §4 C1).
- `y ≡ 20 (mod 81)`: `v3(g_7(20))=2`, quotient `≡2 (mod 3)`
  (non-square, C7 dead); `v3(g_13(20))=2`, quotient
  `≡1 (mod 3)` (C13 survives locally); `v3(g_19(20))=3`
  (odd, C19 dead). Valuation and quotient are constant on
  the whole class mod 81: Taylor correction
  `81k·g_t'(20)+…` has `v3 ≥ 4` (`g_t'(20) ≡ 1 (mod 3)`),
  strictly above 2 and 3. Matches claim. Note this is a
  statement about the single class `20 mod 81`, not the
  endgame disk; C13 survival there is consistent with
  `r ≡ 38 (mod 81)` being the S-approaching class.
- Survival fractions: denominator pin — lifts of
  `y ≡ 2 (mod 9)` to mod `3^k` with `g_t(y)` a square
  mod `3^k`. Counts identical for t=7,13,19:
  `2/3` (k=3), `4/9` (k=4), `11/27` (k=5), `31/81` (k=6,
  computed here, not in claim). Limit `3/8` is a Haar-density
  statement, consistent with the counts (31/81 ≈ 0.383) but
  not proved by them and not consumed anywhere; do not cite
  as a lemma. (Unconditioned on `y≡2 (mod 9)` the counts are
  2/9, 4/27, 11/81 among `y≡2 (mod 3)` lifts — denominator
  must be stated or the fractions look wrong by 3×.)

## 3. The dimension gap, precisely

`dim(Ann) = g − dim span{logs}`; with rank `r ≤ 3` (C13,
Selmer s=3) / `r ≤ 6` (C19, s=6) and p-adic log injective
mod torsion, `dim(Ann) ≥ 9` / `≥ 12`. Correct as stated.
But the gate functional `φ: Ann → F_3`, `φ(α) = A(2) mod 3`
(well-defined on primitive rows up to unit scale; on the
annihilator lattice mod 3), can vanish identically on a
large subspace. Dimension gives many rows; it does not give
one outside `ker φ`. Failure mode is real, not pedantic:
at C7, 2 of 5 primitive basis rows fail the gate
(`v3(b0) = 2, 4`); a basis could in principle fail entirely
while some combination passes, or `φ|Ann ≡ 0` outright.

Consequences for export design:

- Export must include the actual row(s) and the finite check
  `A(2) mod 3 ≠ 0` per t; no dimension field substitutes.
- If the first exported basis fails entirely, test `φ` on
  the lattice: compute `A(2) mod 3` over a basis of Ann mod 3
  — if any basis vector or combination passes, export that
  combination as the named row. Only `φ|Ann ≡ 0` is a true
  gate failure, triggering fallback (more rows won't help;
  MW sieve / auxiliary prime / Stoll σ-row variant).
- Same caveat for Stoll σ-annihilator rows: gate is a
  property of the exported row set, checked finitely.

## 4. Exact Lean certificate spec (four pieces, consumed form)

Aligned with checked `h2_coleman_p3_bridge.lean`
(`CurveSol`, `evalCoeffs`, Layer A/B/C discipline: finite
integer data, proved elementary lemmas, labelled theory
fields tied to concrete data; no bare propositions, no
vacuous fields). This **replaces** `DiskSeriesCert3` +
P*-centred `lead_spec` (failed lead) with an S-centred gate;
`AnnihilatorCert3`/`ColemanLogCert3` provenance fields stay
as-is. No new imports beyond the bridge's current set
(NormNum/Ring/Linarith/BigOperators) for the consumed form;
`padicValNat` only if piece 3 is stated with it (below).

**Piece 1 — root/derivative (finite + uniform lemma).**
Per t ∈ {7,13,19}: `g_t(2) % 3 = 0` and `g_t'(2) % 3 = 1`
by `decide +kernel` on explicit integer polynomials, or one
uniform lemma for `t % 3 = 1`:
`g_t(2) = 2^{2t+2} − 7`, `g_t'(2) ≡ t (mod 3)` (sum identity
`Σ_{i=1}^{2t−1} i(−1)^{i−1} = t`). Consumed only as
justification for piece 2's labelled field; assembly does
not use `r` directly. Hensel existence of `r ∈ Z_3` is
**not** formalised — it lives inside piece 2's theory field.
Do not import PadicInt for this.

**Piece 2 — series integrality + shape (labelled theory).**
Consumed integer-proxy form. New structure (replacing
`DiskSeriesCert3`):

```lean
structure GateCert3 (t g : ℕ) where
  row : List ℤ                 -- named primitive annihilator row
  row_length : row.length = g  -- g = t - 1, basis ω_j = y^j dy/W
  gate : ¬ 3 ∣ evalCoeffs row 2   -- A(2) ≢ 0 (mod 3), finite
  /-- Labelled: Coleman value at a solution, scaled to the
  integer proxy. Discharging needs: S-centred series
  F_α = b0 w + Σ b_{2k} w^{2k+1}/(2k+1), b_{2k} ∈ Z_3
  (formal inversion at simple root r, piece 1),
  b0 ≡ 2A(2) (mod 3), F_α(S) = 0, margin (piece 3) giving
  F_α(P)/w = b0 + 3T, T ∈ Z_3, on the endgame disk. -/
  shape : ∀ s : CurveSol t, ∃ K : ℤ,
    gateValue s = (2 * s.x + 1) * (2 * evalCoeffs row 2 + 3 * K)
  /-- Labelled C1: α annihilates the solution class, so the
  Coleman value, hence the proxy, vanishes. Provenance:
  MW-log annihilator (rank input) or Stoll σ-rows; state
  which in the instantiation header. -/
  vanishes : ∀ s : CurveSol t, gateValue s = 0
```

where `gateValue : CurveSol t → ℤ` is supplied data (the
scaled proxy), exactly as `tail`/`diskOf` are supplied in
the current bridge. Honesty constraint: `shape`+`vanishes`
are the two labelled fields; everything else is finite or
proved. Assembly is then pure Layer B: `2x+1 ≠ 0`,
`2·A(2) + 3K ≠ 0` since `¬3∣A(2)` (mod-3 argument,
`series_ne_zero_mod3` shape), product nonzero, contradiction
with `vanishes`. No disk split, no `c0`, no subdisk.

**Piece 3 — margin lemma (proved, elementary).**

```lean
theorem margin (k m : ℕ) (hk : 1 ≤ k) (hm : 1 ≤ m) :
    padicValNat 3 (2 * k + 1) + 1 ≤ 2 * k * m
```
Proof route: `3 ^ padicValNat 3 (2k+1) ≤ 2k+1`
(`padicValNat.pow_dvd_iff` / `Nat.ordProj` API — exact name
to pin at writing time, targeted grep, not wholesale import)
and `2k+1 < 3^{2k}` by induction, so
`padicValNat 3 (2k+1) < 2k ≤ 2km`. If avoiding the
`padicValNat` import, consumed form suffices: for all
`k ≥ 1`, `¬ 3^{2k} ∣ (2k+1)`-style divisibility bound, or
state piece 2's field directly with the `3T` tail and cite
margin in the field docstring. Margin is justification for
`shape`, not consumed by assembly; either form is honest if
the docstring says so. Do not leave it as an unproved field.

**Piece 4 — exported row (finite, per t).**
One named row per t ∈ {7,13,19} (length 6/12/18), basis and
provenance stated (Sage D0-log kernel / Stoll σ / MW
generators), `gate` discharged by `decide +kernel` on
`evalCoeffs row 2 % 3`. C7: rows exist (probe, prec 15,
heuristic until exported with guard precision). C13/C19:
**open** — needs D0 Coleman log at g=12/18 (Sage, this
machine) or σ-export; dimension bounds (§3) do not discharge
it. Pre-registered failure branch: `φ|Ann ≡ 0` ⇒ gate route
dead at that t, fall back per §3; basis-fails-but-φ≠0 ⇒
export passing combination.

Per-field OBLIGATIONS rows owed at instantiation: piece 1
(finite, closed on check), piece 2 `shape` (theory),
`vanishes` (theory, rank/Selmer-dependent), piece 3 (proved
lemma), piece 4 per t (data). Assembly theorem replaces
`no_curve_sol_of_bridge3` conclusion shape; rank hypothesis
`rank + 2 ≤ g` is **not** consumed by the gate assembly
(single row suffices) — rank enters only through `vanishes`
provenance. Keep the old bridge file until the gate bridge
checks EXIT:0 serially; then retire `lead_spec` with a
pointer, do not silently delete the failed-lead record.

## 5. What this does not claim

- No rank proof: `vanishes` consumes Wall 1 input
  (Selmer s / finite-index subgroup / Stoll cond1) per t.
- No C13/C19 row existence yet (§3 gap); generalization is
  of the *argument*, conditional on piece 4.
- Survival limit 3/8 and mod-81 split are diagnostics, not
  consumed by the certificate.
- Branch A untouched: 3∤t Branch A uses known-point disks
  at p=3, 3∣t uses p=5; the S-centred gate is Branch B
  endgame only. (For 3∣t the mod-3 root is not unique and
  derivative not unit — do not template.)

## Friction footer

- Slowed by: notation collisions again — user's `f_t` =
  repo `g_t`, user's `c_{α,0}` = `b0` ≠ bridge `c0` (failed
  lead, different centre). Third Coleman audit in a row
  spending its first section on symbol translation; repeat
  footer = brief-template defect per agents.md Rule 0.
- Guessed: nothing numeric — all table entries, valuations,
  survival counts recomputed exactly this session. Limit 3/8
  flagged unproved/unconsumed rather than verified.
  `padicValNat` API name in piece 3 explicitly left to pin
  by targeted grep at writing time.
- Rule that would help: Coleman claims/exports state, in the
  headline block, polynomial symbol (`g_t = 4R_{2t}−3`),
  centre (`S`, `w = W`), basis (`ω_j = y^j dy/W`), and row
  provenance — and dimension claims about Ann must state
  whether the gate functional was evaluated on the actual
  lattice or merely bounded by dimension. Add both lines to
  the Coleman brief checklist verbatim.
