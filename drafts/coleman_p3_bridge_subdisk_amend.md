# Coleman p=3 bridge — subdisk amendment design

Date: 2026-12-19. Swarm agent 1 of 10, disjoint scope: this
file only. No Lean run, no git, no heavy CAS. Light Python
congruence checks this session only. Uncommitted until both
walls finished (Jason).

Target: `h2_coleman_p3_bridge.lean` (checked EXIT:0, 8s,
uninstantiated; grep-verified no other `.lean` consumer of
`ColemanBridgeCert3` / `DiskSeriesCert3` /
`no_curve_sol_of_bridge3`). This amendment is therefore a
replace-in-place of the series/cert layer, not a parallel
bridge. Annihilator/log layers (`AnnihilatorCert3`,
`ColemanLogCert3`, `CurveSol`, `Prime3Disk` provenance) are
untouched.

## 0. Why: lead_spec as stated is uninstantiable at C7

Current consumed lead condition (`DiskSeriesCert3.lead_spec`,
bridge :158-159): some row has `¬ 3 ∣ c0` at the single
endgame centre `P* = (y*, 1)`, parameter `v = x - 1`.

Probe result (`drafts/coleman_ramified_disk_route.md` §2,
Sage 10.10 prec 10, W-split route, HEURISTIC until exported
with guard precision): rank-1 annihilator, holomorphic
`c = ∫_{P0}^{P*} ω` valuations `[1,1,3,1,1,1]`, primitive
annihilator rows `v3(c0) ∈ {2,1,1,1,2}`. Every row has
`3 ∣ c0`. **Do not export a `v3(c0) = 0` claim for C7, and
do not weaken `lead_spec` to `3 ∣ c0`** — that is vacuous
against `3 ∣ v` and proves nothing. The consumed form must
become a *dominance* statement per subdisk: `c0` has exact
valuation `m`, and everything else in the series value is
divisible by `3^(m+1)` on that subdisk.

First refinement step already computed (ramified-disk route
§4): subdisks `x ≡ 1, 4, 7 mod 9`; `x ≡ 1, 7` excluded
(min row `v3(c0/3 + k·c1) = 0`), `x ≡ 4 mod 9` survives,
recentred row valuations `v3(c0) = [4,2,2,2,5]` at `x = 4`
vs `[2,1,1,1,2]` at `x = 1, 7` centres.

## 1. Elementary pre-filter on the surviving subdisk (Jason)

Notation pin, load-bearing: repo `f_7(y) = y + ... + y^13`
(bridge header, ramified-disk route §1), so `81 ∣ f_7(y)`
is **false** as literally stated. The correct object is
`F_7(y) := 4·R_14(y) - 3 = 4·f_7(y) + 1 = (2x+1)^2` on the
curve. All valuations below are `v3(F_7(y))`, re-verified
this session in light Python (min over lifts, so class
claims are exact, not representative-dependent):

- `x ≡ 4 mod 9` ⇒ `X = 2x+1 ≡ 0 mod 9` ⇒ `81 ∣ F_7(y)`,
  i.e. `v3(F_7(y)) ≥ 4`.
- Endgame `y % 36 = 20` already forces `y % 9 = 2`, so the
  only relevant classes are `y mod 27 ∈ {2, 11, 20}`.
  (Classes `5, 8, 14, 17, 23, 26 mod 27` with `v3 = 1` are
  real but already excluded by `y % 9 = 2`; they are not
  consumed anywhere and should not enter the Lean coverage
  proof.)
- `y ≡ 11, 20 mod 27`: `v3(F_7(y)) = 2` exactly —
  incompatible with `≥ 4`. Dead, no Coleman data needed.
- `y ≡ 2 mod 27` lifts to mod 81: `29, 56` give
  `v3 = 3` exactly (odd, also impossible for a square);
  `38, 47, 65, 74` and `11, 20` give `v3 = 2`. Only
  `y ≡ 2 mod 81` has `v3 ≥ 4` (min over lifts `= 4`).
- Jointly with `y % 36 = 20`: surviving class is
  `y ≡ 164 mod 324` (check: `164 % 36 = 20`,
  `164 % 81 = 2`). Next split is `y mod 243 ∈ {164}`
  forced by the mod-324 class, i.e. go straight to the
  mod-243 / mod-729 joint `(y, x)` table; do not spend
  Coleman centres on `y ≡ 11, 20 mod 27` classes.

Per-curve warning: the surviving residue is t-specific.
Same light check: t=13 survives only at `y ≡ 38 mod 81`,
t=19 only at `y ≡ 47 mod 81` (min `v3 ≥ 4`), **not**
`y ≡ 2`. Nothing in §1 may be hardcoded into the generic
bridge; it belongs in the per-curve coverage proof (§3)
and the export's centre provenance.

Consequence for centre choice at C7: if depth-2 dominance
fails (§4), depth-3 centres are `x ≡ 4, 13, 22 mod 27`
(the three lifts of `x ≡ 4 mod 9`; `x ≡ 13` forces
`27 ∣ X`, `v3(F_7) ≥ 6`, a thinner class), with `y`
restricted by the mod-324 class above. Centre `y*_a` is
Hensel `f_7(y*_a) = a^2 + a` per redesign §7.1.

## 2. Lean amendment: dominance subdisk cert

Replace `DiskSeriesCert3` + `seriesValue3` +
`ColemanBridgeCert3` + assembly with the `Sub` versions
below. Old bridge is the special case: one subdisk,
`depth = 1`, `xRes = 1`, `leadVal = 0` (dominance then
reads `3 ∣ c1 · 3`, vacuous; tail bound `3^1`; coverage
`x % 3 = 1`). So t=13/19, whose lead gates are untested,
instantiate either way with no second structure.

```lean
/-- One subdisk of the endgame disk: x ≡ xRes (mod 3^depth),
centre x = xRes (Hensel y*_a in export provenance, not
consumed), parameter v = x - xRes. coeffs r = [c0_r, c1_r]
for annihilator row r at this centre; rows may differ per
subdisk via leadRow. leadVal is the exact valuation m of
the lead row's c0. -/
structure Subdisk3 where
  depth : ℕ
  xRes : ℕ
  leadRow : ℕ
  leadVal : ℕ
  coeffs : List (List ℤ)

structure DiskSeriesCert3Sub (rowCount prec : ℕ) where
  subdisks : List Subdisk3
  coeffs_length : ∀ d ∈ subdisks, d.coeffs.length = rowCount
  coeffs_rows : ∀ d ∈ subdisks, ∀ r, r < rowCount →
    (d.coeffs.getD r []).length = 2
  xRes_lt : ∀ d ∈ subdisks, d.xRes < 3 ^ d.depth
  depth_pos : ∀ d ∈ subdisks, 1 ≤ d.depth
  lead_lt : ∀ d ∈ subdisks, d.leadRow < rowCount
  /-- Exported c0 congruence must be inside proved
  precision: m < prec, else c0 = 3^m * u is not data. -/
  leadVal_lt_prec : ∀ d ∈ subdisks, d.leadVal < prec
  /-- Room for the O(v^2) tail: v^2 divisible by
  3^(2*depth) must reach 3^(m+1), else C2 below is a
  stronger claim than the series expansion supports
  (false-as-stated risk, cf. p=2 tail form). -/
  tail_room : ∀ d ∈ subdisks, d.leadVal + 1 ≤ 2 * d.depth
  /-- Exact lead valuation, finite congruence on
  instantiation: c0 = 3^m * u, 3 ∤ u. -/
  lead_spec : ∀ d ∈ subdisks, ∃ u : ℤ, ¬ 3 ∣ u ∧
    entry d.coeffs d.leadRow 0 = 3 ^ d.leadVal * u
  /-- c1 term dominated on the subdisk: v multiple of
  3^depth, so it suffices that 3^(m+1) ∣ c1 * 3^depth.
  Finite congruence; vacuous when m < depth. -/
  lead_dominance : ∀ d ∈ subdisks,
    (3 : ℤ) ^ (d.leadVal + 1) ∣
      entry d.coeffs d.leadRow 1 * 3 ^ d.depth
```

`entry` is the existing bridge definition (:84). Note
`coeffs_rows` length `= 2`, not `≥ 2`: with `truncLen`
gone, `evalCoeffs_eq`'s `v^2 * K` term is `v^2 * 0`, and
the true `O(v^2)` series tail lives entirely in C2's
supplied `tail`, where `tail_room` prices it. Do not
reintroduce a general `truncLen` without re-pricing that
term against `3^(m+1)`.

Layer B, replacing `series_ne_zero_mod3` (keep the old
lemma; it is the `m = 0` shadow and other drafts cite it):

```lean
/-- Dominance zero-count: c0 of exact valuation m, rest
divisible by 3^(m+1), sum is nonzero. -/
theorem series_ne_zero_dominance {c0 rest u : ℤ} {m : ℕ}
    (hc0 : c0 = 3 ^ m * u) (hu : ¬ 3 ∣ u)
    (hrest : (3 : ℤ) ^ (m + 1) ∣ rest) :
    c0 + rest ≠ 0 := by
  obtain ⟨K, hK⟩ := hrest
  intro hzero
  apply hu
  refine ⟨-K, ?_⟩
  -- hzero : 3^m * u + 3^(m+1) * K = 0, factor 3^m ≠ 0
  have hfact : (3 : ℤ) ^ m * (u + 3 * K) = 0 := by
    rw [hc0, hK] at hzero
    linear_combination hzero  -- or ring_nf at hzero ⊢
  have := (mul_eq_zero.mp hfact).resolve_left
    (pow_ne_zero m (by norm_num))
  linarith
```

(`linear_combination` availability under the current
import list — NormNum/Ring/Linarith/Finset.Basic — is a
check-time question for the main agent; fallback is
`have : (3:ℤ)^(m+1) * K = 3^m * (3 * K) := by ring`
then `linarith [hzero]` after factoring by hand, or
`omega` on the factored form. No new imports without
the minimal-imports rule being re-run.)

Series value and cert:

```lean
def seriesValue3Sub {t : ℕ}
    (tail : Subdisk3 → ℕ → CurveSol t → ℤ)
    (d : Subdisk3) (r : ℕ) (s : CurveSol t) : ℤ :=
  evalCoeffs (d.coeffs.getD r []) ((s.x : ℤ) - d.xRes)
    + tail d r s

structure ColemanBridgeCert3Sub (t g rank : ℕ) where
  genus_eq : g + 1 = t
  annihilators : AnnihilatorCert3 g rank
  logs : ColemanLogCert3 g annihilators.rows
  series : DiskSeriesCert3Sub annihilators.rows.length
    logs.prec
  tail : Subdisk3 → ℕ → CurveSol t → ℤ
  /-- C1, annihilator vanishing at the assigned subdisk.
  Same labelled content as before, plus: exported c0/c1
  congruences at each centre are the true Coleman values
  mod 3^(m+1) resp. to the dominance precision, with
  m < prec (leadVal_lt_prec). Centre provenance (Hensel
  y*_a, W-split endpoint route, basis conversion
  2^(2i-11), proved-vs-heuristic precision) is export
  header content, not Lean fields. -/
  annihilator_vanishes : ∀ (s : CurveSol t)
    (d : Subdisk3), d ∈ series.subdisks →
    s.x % 3 ^ d.depth = d.xRes →
    ∀ r, r < annihilators.rows.length →
    seriesValue3Sub tail d r s = 0
  /-- C2, tail bound at dominance strength: tail beyond
  [c0, c1] divisible by 3^(m+1) on each subdisk. Priced
  by tail_room (O(v^2) term) + prec > m (approximation
  error). Stronger than old tail = 3 * K exactly when
  m ≥ 1; that strength is the labelled claim. -/
  series_tail_bounds : ∀ (d : Subdisk3),
    d ∈ series.subdisks → ∀ (s : CurveSol t),
    s.x % 3 ^ d.depth = d.xRes →
    ∃ K : ℤ, tail d d.leadRow s
      = 3 ^ (d.leadVal + 1) * K
  /-- C3, subdisk coverage: every endgame solution lies
  in a listed subdisk. ELEMENTARY finite congruence
  (equation mod 3^k + y % 36 = 20), not Coleman theory:
  field only until the per-curve enumeration lemma lands,
  then delete and cite it. Per-field OBLIGATIONS row
  either way; do not bury coverage inside C1. -/
  coverage : ∀ s : CurveSol t, ∃ d ∈ series.subdisks,
    s.x % 3 ^ d.depth = d.xRes
```

Changes vs old C1/C2/C3, stated plainly: `diskOf` field
deleted (coverage existential replaces it; no supplied
assignment to audit); C1 quantified over the covering
subdisk instead of `diskOf s`; C2 only at `leadRow`
(old C2 was all rows — assembly never consumed non-lead
rows, and all-rows tail at dominance strength would be
unpriced labelled content); C3 `diskOf_spec` triple
replaced by coverage, with `x % 3 = 1` / `y % 9 = 2`
demoted to ingredients of the coverage proof.

Assembly `no_curve_sol_of_bridge3_subdisk`, same
signature `(hrank : rank + 2 ≤ g) (cert) (s) : False`:
obtain `⟨d, hd, hx⟩ := cert.coverage s`; lead row
`d.leadRow`, `⟨u, hu, hc0⟩ := cert.series.lead_spec d hd`;
C1 vanishing at `(s, d, hd, hx, d.leadRow, lead_lt)`;
decompose `evalCoeffs [c0, c1] v = c0 + c1 * v`
(`evalCoeffs_eq` with length 2, `K = 0`); `v = (s.x:ℤ) -
d.xRes` divisible by `3^d.depth` from `hx` (cast care as
in current assembly :276-283, generalised: `s.x =
3^depth * q + xRes` by `Nat.div_add_mod`); hence
`3^(m+1) ∣ c1 * v` by `lead_dominance` (multiply the
divisibility by `q`); C2 tail likewise; sum is
`c0 + rest` with `3^(m+1) ∣ rest`; contradict
`series_ne_zero_dominance`. Per-curve shapes
`no_curve_sol3_t7/t13/t19` re-point at the new assembly,
signatures unchanged.

## 3. Coverage is a finite check, priced per curve

Coverage for a proposed subdisk list is decidable from
`heq` mod `3^k` + `hmod`, but `omega` will not do it:
`repunit y (2t)` mod `3^k` needs the finite enumeration
written as a lemma (residue table for `y mod lcm(36,3^k)`,
`x mod 3^k`, equation mod `3^k`). At C7 depth 2 that is
`x mod 9 ∈ {1,4,7}` from `x % 3 = 1` — trivial. The §1
filter (`x ≡ 4 mod 9` ⇒ `y ≡ 164 mod 324`) is only
needed if depth-3 centres are used to *restrict* which
classes need Coleman data; coverage itself never needs
`yRes` as a consumed field. Keep `yRes` in export
provenance only. Cap: depth `≤ 4` (`3^4 = 81`, redesign
§7.1); exceeding the cap is a logged decision point
(p=3 demotion, redesign §7.1(b)), not silent iteration.
Note the cap is on `x`-depth; the §1 `y mod 81` filter
is elementary and does not consume Coleman depth.

## 4. C7 instantiation checklist (data still owed)

Depth-2 candidate list, from probe valuations (all
HEURISTIC until export-grade recomputation):

| subdisk | depth | xRes | leadVal m | dominance needs | status |
|---|---|---|---|---|---|
| x≡1 mod 9 | 2 | 1 | 1 | `9 ∣ c1·9` vacuous | rows `v3(c0)=[2,1,1,1,2]`, pick m=1 row |
| x≡7 mod 9 | 2 | 7 | 1 | vacuous | same valuations at x=7 centre |
| x≡4 mod 9 | 2 | 4 | 2 | `27 ∣ c1·9`, i.e. `3 ∣ c1` | **c1 at x=4 centre not yet computed** |

`tail_room`: `m+1 ≤ 4` holds all three. `leadVal_lt_prec`:
need export `prec ≥ 3`, redesign suggests 12. So C7
Coleman side closes at depth 2 **iff** some row with
`v3(c0) = 2` at the `x = 4` centre also has `3 ∣ c1`
(c1 = A(y*_4)/f_7'(y*_4) per row, W-split route).
That single valuation is the next Sage datum to compute;
do not export depth-2 cert data before it.

If `3 ∤ c1` for both m=2 rows: depth 3, subdisks
`xRes ∈ {4, 13, 22}` replacing the x≡4 row (x≡1,7 stay
depth 2 — mixed depths are already supported by the
structure), centres Hensel at those `xRes`, `y` restricted
to `164 mod 324` by §1 for centre provenance, compute
`v3(c0), v3(c1)` per row per centre, gate =
`lead_dominance` as stated. If depth 3 also fails on a
class, depth 4 (`xRes` lifts mod 81) is the cap; log and
escalate per §3.

t=13/19: no lead data yet. Try old single-subdisk form
(depth 1, m = 0) first; subdisk list only on gate
failure, with per-t §1-style filter recomputed (surviving
`y mod 81` residues 38 / 47 above). W-split route needs
`g_t` Q_3-root check per t (ramified-disk route §4.3)
before centre integrals are promised.

## 5. Obligations / bookkeeping at integration

- Per-field OBLIGATIONS rows: C1 (now incl. per-centre
  c0/c1 congruence strength), C2 (dominance-strength
  tail), C3 coverage (elementary, shrinkable — mark
  DISCHARGED only when enumeration lemma checks, not
  when field is stated). Old rows for `lead_spec` /
  `diskOf_spec` marked SUPERSEDED by this amendment,
  not silently edited.
- Header of amended bridge: state lead gate failure at
  P* for C7 with probe provenance, dominance consumed
  form, depth cap, and that integer coeffs are reductions
  mod `3^prec` with `m < prec`. Credit line unchanged
  (Gemini Neon High theorem guidance).
- STATUS/plan/README same turn as the serialized check;
  claim discipline: amended bridge CHECKED ≠ C7 data
  exists; depth-2 table above is probe valuations, not
  exported cert data.
- Check (main agent, serialized, smallest first):
  apply amendment to `h2_coleman_p3_bridge.lean`, then
  `./h2_check.sh h2_coleman_p3_bridge.lean
  drafts/check_20261219_h2_coleman_p3_bridge_subdisk.log`
  Likely failure points: `linear_combination` import
  scope in Layer B; `entry` unfolding in `lead_spec`
  finite checks at instantiation (not in bridge check);
  cast `s.x % 3^depth = xRes` to `(3:ℤ)^depth ∣
  (s.x:ℤ) - xRes` when `xRes > s.x` is impossible but
  the subtraction is in ℤ — do it via `s.x = 3^depth*q +
  xRes` in ℕ first, as current assembly does.
- Nothing committed (Jason leave-uncommitted until both
  walls finished); no LTS submission implications yet
  (bridge is repo-side packaging, R3 slot untouched).

## Friction footer

- Slowed by: notation collision `f_7` (repo
  `y+...+y^13` vs the `4R_14-3` object in the §1
  suggestion) — the `81 ∣ f_7` claim is true only under
  the second reading, and stating it unpinned in Lean
  coverage would have produced a false lemma. Also
  `lead_spec` failure mode is easy to mis-amend into a
  vacuous `3 ∣ c0` field; dominance form had to be
  derived from the consumed assembly equation, not from
  the gate statement alone.
- Guessed: `c1` valuation at `x = 4` centre (the depth-2
  closing datum, §4) and depth-3 row valuations — both
  uncomputed; structure supports mixed depths so either
  outcome instantiates without redesign. `linear_combination`
  under current imports unverified (no Lean run in scope).
- Rule that would help: Coleman briefs pin every
  polynomial symbol (`f_t` vs `F_t = 4R_{2t}-3 = (2x+1)^2`)
  and state the consumed dominance inequality
  (`v3(c0) = m < m+1 ≤ v3(rest)`) with its pricing
  constraints (`m < prec`, `m+1 ≤ 2·depth`) up front —
  gate statements without the rest-of-series pricing are
  where false-as-stated fields hide (same lesson as p=5
  tailFactor).
