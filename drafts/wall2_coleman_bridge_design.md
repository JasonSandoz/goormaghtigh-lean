# Wall 2 (Coleman side) — certificate-style Exact-3 Chabauty bridge design

Date: 2026-12-19. Swarm agent 1 of 10, disjoint scope: this file only.
No Lean run, no push. Head context `1c3418e` plus uncommitted work;
leave uncommitted until both walls finished (Jason). Pins: Lean
v4.34.1, Mathlib `d13f23b7`. Minimal imports only (agents.md).

Goal: a bridge that is honest in layers — finite data checked by
`decide +kernel`, elementary p-adic analysis proved in Lean from
explicit valuation hypotheses, and the genuinely missing theory
(Jacobian, Coleman integration, Mordell–Weil) as labelled fields
whose statements mention the concrete data they constrain. No bare
`Prop` fields, no false quantification (agents.md trouble log).

## 1. What the repo already proves

### Exact-3 disks and tail inequalities — `ct_padic2_chabauty_exact3.lean`
- Imports (lines 1–10): NormNum/Ring/Linarith/FinCases tactics,
  BigOperators Finset, Nat.Prime/GCD, ZMod, Nat.Choose. Minimal already.
- `ct_mod2_exact_three` (line 47): for every `t ≥ 2`, affine
  `x^2+x = ∑_{j=1}^{2t-1} y^j` over `ZMod 2` has only
  `(y,x) = (0,0), (0,1)`. With infinity, `#C_t(F_2) = 3` for all t.
  This is the disk classification input; it is a theorem, so the
  bridge must cite it, not re-assume it as a field.
- `central_binom_even` (line 67): `2 ∣ Nat.choose (2k) k`, the
  evenness behind `(2x+1)⁻¹` expansion coefficients in `Z_2[[y]]`.
- `padic2_tail_strict_deg1..deg4` (lines 101, 122, 143, 166):
  pure Nat inequalities `k+e+1 ≤ n*k` etc. under `2^e ∣ n`.
  These are the valuation-tail engine for zero-counting on disks,
  but note: they are inequalities about exponents, not yet a
  statement about a power series having few zeros. That packaging
  is new work (section 4, Layer B).
- Caveat: file ends with `#print axioms` lines (188–193), so it is
  not LTS-submission-shaped as-is; axiom checks belong in scratch.

### Formal group / square closure — `ct_phi2_formal_group.lean`
- Imports (lines 1–6): Ring.Defs, Group.Units.Defs, ZMod, Ring,
  FinCases, Ext. Very light.
- `o2Mul` (35), `o2Mul_comm` (38), `o2Mul_assoc` (42),
  `o2Mul_sq_snd_zero` (47): ring laws and square-closure
  `(P,R)^2 = (P^2 + λR^2, 0)` in char 2, over any comm ring.
- `phi2` (56), `phi2_mul` (63): exact formal group law
  `Φ_2` multiplicativity with denominator `1 + λ Φ_2 Φ_2`.
- `star_self` (89), `phi2_vt_eq_one` (96), `phi2_deg1_linear`
  (115): exponent-2 law, universal unit witness `Φ_2(v_t)=1`,
  degree-1 linearity (XOR) on `(ZMod 2)[z]/(z^2)`.
- Relevance to Coleman side: this is descent-side local data
  (unit square classes at 2), not Coleman integration. It feeds
  Wall 1 / Selmer local conditions at p=2. Do not let the Coleman
  bridge depend on it; keep the two walls' interfaces separate,
  meeting only at `rank ≤ selmer_dim` and `rank ≤ genus - 2`.

### Per-curve templates — `h2_n6_chabauty.lean` (t=3), `h2_n8_chabauty.lean` (t=4)
- Layer 1 finite certs by `decide +kernel`: point counts
  (n6 lines 135–138, 167–169, 186; n8 lines 116–119), nonsquare
  checks (n6 163–165, 219; n8 155), Jacobian-order arithmetic and
  gcd (n6 192–202; n8 126), torsion-trivial consequence
  (n6 208; n8 128), discriminant factorisation arithmetic
  (n6 104; n8 99–103), local-kill root data (n6 221–242;
  n8 143–163), smoothness at 2 (n6 122; n8 106).
- Layer 2 labelled structures: `ChabautyHypotheses` (n6 line 252),
  `ChabautyHypothesesN8` (n8 line 168). Weakness to fix: the
  `chabauty` field (n6 ~line 282, n8 ~line 196) is the whole
  conclusion `rank < g → rational_points ⊆ {known}` — correct as a
  labelled hypothesis, but it bundles annihilator existence,
  Coleman vanishing, disk zero-count, and reduction into one
  field, so no part of it can be discharged incrementally.
  Also `rational_points : Set (ℤ × ℤ)` as supplied data is
  awkward: a future proof must show every rational point is in
  the set, which is the theorem itself. Replace with: quantify
  over an arbitrary putative solution point (as `CurveSol7`
  does in h2_c7_certs.lean) and derive False / membership in the
  known list.
- Layer 3 assembly (n6 286–303; n8 202–217): rank arithmetic and
  dispatch. This pattern is right and is reused below.

### C7 interfaces — `h2_c7_certs.lean` (checked EXIT:0, uninstantiated)
- `C7ColemanExact3Cert` (line 297): `annihilatorMatrix`,
  `colemanIntegralData`, `diskCount = 3`, row-count bound, and
  `chabauty_bridge : rank ≤ 4 → CurveSol7 → False` (line 318).
  Same bundling weakness as n6/n8, plus `colemanIntegralData`
  (list of num/den pairs) is not tied by any field to the matrix,
  the known points, a precision, or an error bound — as stated it
  constrains nothing. Section 4 replaces this cert with a
  decomposed version; keep the name or version it (`...Cert2`)
  so STATUS/OBLIGATIONS references do not silently change meaning.

## 2. What Mathlib lacks (at d13f23b7)

Absent, so must be labelled fields, not imports:
- Jacobian / Picard variety of a curve, Abel–Jacobi map,
  Mordell–Weil group, rank, torsion (as theorems about `J(Q)`).
- Coleman integration, p-adic integration on curves, formal
  group of a Jacobian, Coleman–Gross / Chabauty–Coleman theorem.
- Holomorphic differentials on a curve as `H^0(C, Ω^1)` with a
  basis theorem (Kähler differentials exist algebraically, but
  there is no curve/genus package to state `dim = g` against).
- Reduction of rational points mod p, residue disks as subsets
  of `C(Q_p)`, Strassman's theorem.
- 2-descent / Selmer groups (Wall 1 side, listed for interface).

Present and usable with minimal imports (names to re-verify at
check time; do not import bundles to get them):
- `ZMod`, `Finset` big operators, `Nat.choose` — already used.
- `Padic` / `PadicInt`, `padicValRat`, `padicNorm` — for stating
  valuation hypotheses on concrete rational coefficients.
- `PowerSeries` — only if needed; prefer explicit coefficient
  lists / functions `ℕ → ℚ` with valuation bounds, which check
  faster and avoid series-API overhead.
- `Matrix.det` — optional; a hand-rolled determinant over `ℤ`
  for a supplied minor is smaller and `decide +kernel`-friendly.
- Tactics: NormNum, Ring, Linarith, FinCases, IntervalCases.

## 3. Design principle: three layers, fields tied to data

- **Layer A (finite, `decide +kernel` / `norm_num`):** matrices,
  minors, point counts, congruences, scaled-integer inequalities.
  Data is `List (List ℤ)` (scaled integers, not `ℚ`, so kernel
  reduction stays fast and denominators are explicit precision).
- **Layer B (elementary analysis, proved in Lean):** zero-count
  for an abstract series given explicit coefficient valuation
  bounds, using the existing tail inequalities. Hypotheses are
  concrete inequalities on named coefficients, so the lemma is
  unconditional mathematics, not a labelled field.
- **Layer C (labelled theory):** exactly three bridge fields
  (annihilator existence/orthogonality, Coleman-equals-series on
  each disk, reduction of a rational point into a named disk).
  Each mentions the Layer A data it constrains. Everything else
  is assembly arithmetic.

Differential basis convention (state it in the file header, since
Mathlib cannot): for `C_t : x^2 + x = ∑_{j=1}^{2t-1} y^j`, genus
`g = t - 1`, basis `ω_i = y^i dy / (2x+1)`, `i = 0, ..., g-1`.
An annihilating differential is a coefficient row
`c : List ℚ`, `c.length = g`, not all zero, whose Coleman
integral vanishes on `J(Q)`. Exact-3 needs, per disk, at least
one annihilator whose local series is not identically zero with
controlled leading term; `rank ≤ g - 2` (equivalently
`dim Sel ≤ g - 2` via Wall 1) is the hypothesis that supplies
at least two independent annihilators, which is what makes the
three disks simultaneously killable. State that implication as
Layer C field C1 below, not as folklore in a comment.

## 4. Exact structures (proposed Lean shapes)

Generic in `t` where possible; instantiate `t = 7, 13, 19`
(genera 6, 12, 18) for Branch B. All fields concrete.

```lean
inductive Exact3Disk | infinity | zeroZero | zeroNegOne
  deriving DecidableEq
-- (y,x) order: infinity, (0,0), (0,-1); matches ct_mod2_exact_three
-- affine points (y,x)=(0,0),(0,1) since -1 = 1 in ZMod 2.

structure AnnihilatorCert (g rank : ℕ) where
  -- rows are scaled-integer coefficient vectors, length g each;
  -- row r represents sum_i rows[r][i] * ω_i / scale
  scale : ℕ
  scale_pos : 0 < scale
  rows : List (List ℤ)
  rows_length : ∀ row ∈ rows, row.length = g
  -- at least two independent annihilators when rank ≤ g - 2
  rows_card : rank + 2 ≤ g → 2 ≤ rows.length
  -- independence certificate: a named 2×2 minor with nonzero det
  minorCols : ℕ × ℕ
  minorCols_lt : minorCols.1 < g ∧ minorCols.2 < g ∧
    minorCols.1 ≠ minorCols.2
  minorDet : ℤ
  minorDet_eq : minorDet = det2 rows minorCols  -- def, Layer A
  minorDet_ne : minorDet ≠ 0
```

`det2` is a small explicit function on lists (getD with default 0
is acceptable only because `rows_length` + `minorCols_lt` pin the
entries; state that in a comment). `minorDet_ne` for supplied
data is `decide +kernel` / `norm_num`.

```lean
structure ColemanLogCert (g : ℕ) where
  -- Coleman log matrix of supplied MW generators, scaled by 2^prec:
  -- entry (generator, i) approximates ∫ ω_i over that generator
  prec : ℕ
  genCount : ℕ
  logMatrix : List (List ℤ)
  logMatrix_shape : logMatrix.length = genCount ∧
    ∀ row ∈ logMatrix, row.length = g
  -- orthogonality of annihilator rows against log matrix,
  -- as a scaled-integer inequality with explicit error budget:
  orthoBound : ℕ
  ortho_check : ∀ a ∈ annihilatorRows, ∀ gen ∈ logMatrix,
    (dot a gen).natAbs ≤ orthoBound   -- Layer A, decide
```

(In the real file `annihilatorRows` is a parameter or the two
certs are merged; do not leave a free name. Orthogonality alone
proves nothing without C1 tying `logMatrix` to true Coleman
logs with error `< 2^-prec` per entry and `orthoBound` chosen so
the true pairing is forced to 0 — that forcing arithmetic is
Layer B and must be a proved lemma, with the error budget as
explicit Nat inequalities, not a comment.)

```lean
structure DiskSeriesCert (g : ℕ) where
  -- per disk, per annihilator row: truncated series coefficients
  -- (scaled integers) in the disk local parameter, plus the
  -- valuation data Layer B needs
  truncLen : ℕ
  coeffs : Exact3Disk → List (List ℤ)  -- [row][n], n < truncLen
  coeffs_shape : ∀ d, (coeffs d).length = rows.length ∧
    ∀ row ∈ coeffs d, row.length = truncLen
  leadIndex : Exact3Disk → ℕ
  leadIndex_lt : ∀ d, leadIndex d < truncLen
  -- some row has a unit leading coefficient at leadIndex on d,
  -- and all earlier coefficients of that row vanish mod the
  -- stated power of 2 (concrete congruences, Layer A decide)
  lead_unit : ∀ d, ∃ r < rows.length,
    Odd ((coeffs d).getD r []).getD (leadIndex d) 0 ∧
    ∀ n < leadIndex d,
      ((coeffs d).getD r []).getD n 0 % 2 = 0
```

Layer B lemma (proved, not a field): if a series
`F(z) = ∑ c_n z^n` over `ℚ_2` has `v2(c_n) ≥ a` for `n < m`,
`v2(c_m) = a` (unit after scaling), and tail bounds
`v2(c_n) ≥ a + (n - m)`-style control supplied by the existing
`padic2_tail_strict_deg*` inequalities, then `F` has at most `m`
zeros in the open unit disk, and if the known point is a zero at
the centre with `m ≤ 1` on that disk, it is the only zero.
State valuation via `padicValRat` on explicit rationals or via
scaled-integer congruences; pick one and use it consistently.
This is the only genuinely new analysis; keep it abstract over
`c : ℕ → ℚ` so it is reusable for t=3,4,6,7,11,13,17,19.

Layer C fields (the whole remaining theory, three fields):

```lean
structure ColemanBridgeCert (t g rank : ℕ) (hg : g = t - 1) where
  annihilators : AnnihilatorCert g rank
  logs : ColemanLogCert g
  series : DiskSeriesCert g
  -- C1: rows really annihilate J(Q): true Coleman logs of the
  -- supplied generators are within 2^-prec of logMatrix, the
  -- generators span J(Q) ⊗ ℚ (rank supplied by Wall 1), hence
  -- each row's Coleman integral vanishes on every rational point.
  -- Quantified over the concrete matrices above; the conclusion
  -- is vanishing for a putative solution point, stated via the
  -- series in C2, not via an undefined Jacobian type.
  annihilator_vanishes : ∀ (s : CurveSol t) (d : Exact3Disk),
    diskOf s = d → seriesValue series d s = 0
  -- C2: series equals Coleman integral on each disk, with the
  -- tail valuation bounds Layer B consumes, for the local
  -- parameter of that disk. diskOf / seriesValue are defs from
  -- the concrete data (y, resp. 1/y at infinity), so this field
  -- is a statement about named numbers, not bare Prop.
  series_tail_bounds : ∀ (d : Exact3Disk) (r n : ℕ),
    truncLen ≤ n → tailValBound series d r n
  -- C3: reduction: every putative solution lies in exactly one
  -- named disk. This should mostly follow from
  -- ct_mod2_exact_three plus parity/mod facts already in repo;
  -- whatever residue remains (infinity disk, y even/odd split)
  -- is the field, stated over CurveSol t coordinates.
  diskOf_spec : ∀ s : CurveSol t,
    diskOf s = infinity ∨ diskOf s = zeroZero ∨
    diskOf s = zeroNegOne
```

Honesty notes on C1–C3:
- C1 is where Jacobian/Coleman/MW-span live. It is deliberately
  stated as vanishing of the concrete series value at a putative
  solution, so Layer B + assembly can consume it without a
  Jacobian type. When/if Mathlib gains Jacobians, C1 is the field
  to discharge; its statement will not need to change shape.
- C2's `tailValBound` must be a defined predicate (explicit
  inequality on coefficients), not a field of type `Prop`.
- C3 should shrink over time as repo lemmas absorb it; track in
  OBLIGATIONS.md as its own row per disk.
- Assembly theorem: `rank + 2 ≤ g → ColemanBridgeCert → CurveSol t → False`
  for the endgame slice (y > 2000 etc. as in `CurveSol7`), by
  disk case split + Layer B zero-count + known-point exclusion.
  Pure arithmetic/logic once C1–C3 are given.

## 5. Finite vs labelled: summary table

| Piece | Kind | How checked |
|---|---|---|
| `#C_t(F_2)=3`, disk list | proved already | ct_mod2_exact_three:47 |
| point counts, nonsquares, gcds | Layer A | decide +kernel (n6/n8 pattern) |
| annihilator rows shape, minor det ≠ 0 | Layer A | decide +kernel / norm_num |
| orthogonality vs log matrix | Layer A | decide (scaled ℤ dot products) |
| leading-coefficient unit/congruences | Layer A | decide |
| error-budget forcing (approx ⇒ exact 0) | Layer B | proved Nat/ℚ inequality lemma |
| series zero-count from valuation bounds | Layer B | proved, uses padic2_tail_strict_* |
| rows annihilate J(Q) (C1) | Layer C | labelled; needs Jacobian/Coleman/MW |
| series = Coleman integral + tail (C2) | Layer C | labelled; needs Coleman theory |
| reduction into named disk (C3) | Layer C, shrinkable | partly repo lemmas already |
| rank ≤ selmer_dim, selmer bound | Wall 1 interface | labelled there, consumed here |

Certifying annihilator matrix + Coleman values, concretely:
external computation (Magma/Sage/PARI) supplies rows, log matrix
at precision `prec` (suggest `prec ≥ 30` so error budget is
comfortable at genus 18), minor columns, series truncations.
Lean checks only: shapes, det ≠ 0, dot-product bounds, leading
units, congruences. Lean does not check that the external
Coleman values are correct — that is exactly C1/C2, labelled.
Record provenance (program, version, precision, input curve) in
the cert file header; a cert without provenance is not data.

## 6. Tariolle BrocardKernel pattern: adopt / do not adopt

From REFERENCES.md: Tariolle/brocard-ramanujan, 43 BrocardKernel/
files, `decide +kernel`, standard axioms, no `native_decide`,
806 vendored OAI files, multi-file Lake repo, arXiv:2612.26449.
- Adopt: kernel computation as the certificate mechanism for all
  finite data; standard-axioms discipline; small files with
  explicit data; credit line (already in agents.md).
- Do not adopt: vendoring hundreds of external modules (our
  Coleman gap is theory, not computation — vendoring cannot
  discharge C1/C2), and do not let `decide +kernel` scale creep:
  genus-18 matrices with scaled entries are fine, but any cert
  whose kernel check exceeds ~60s or ~2 GiB gets split or
  re-scaled, per serialized-check memory discipline.
- Difference: BrocardKernel certs close their statements;
  ours close only Layers A/B. Headers must say so, every time.

## 7. Smallest first Lean file for main agent to check serially

`h2_coleman_exact3_bridge.lean`, target ~250 lines, Mathlib-only:
- Imports: NormNum, Ring, Linarith, FinCases, ZMod.Basic,
  BigOperators.Group.Finset.Basic. Add `padicValRat` module only
  if Layer B statement needs it; try scaled-ℤ congruences first.
- Contents: `Exact3Disk`, `CurveSol t` (generalising CurveSol7),
  `det2` + `AnnihilatorCert`, `ColemanLogCert` with orthogonality
  check field, `DiskSeriesCert`, Layer B zero-count lemma stated
  over `c : ℕ → ℚ` with explicit valuation hypotheses (proof may
  initially cover only the `m ≤ 1` case the three disks need),
  `ColemanBridgeCert` with C1–C3, assembly theorem.
- No instantiation, no external data, no `#print axioms` in file
  (scratch check for axioms), no double-quote character if it is
  ever to be submission-shaped.
- Check: `./h2_check.sh h2_coleman_exact3_bridge.lean` serially,
  smallest-first rule; expected failure points: `padicValRat`
  import/name, list `getD` shape lemmas, Layer B valuation
  arithmetic. Then instantiate shapes for t=7 in h2_c7_certs.lean
  replacing `C7ColemanExact3Cert`, re-check that file serially.
- Only after that: external data import for C7 (rows/logs/series
  with provenance), then C13, then C19 (height-capped).

## Friction footer
- Slowed by: n6/n8/C7 structures bundle the whole Chabauty
  conclusion into one field, so inventorying "what is already
  proved vs labelled" required reading all three structures in
  full; a per-field obligations table in OBLIGATIONS.md would
  have made this a lookup. Suggested rule: every labelled
  structure gets one OBLIGATIONS row per field at creation time,
  not per structure.
- Guessed: differential basis convention and `rank ≤ g - 2`
  Exact-3 threshold are standard but not stated in the repo
  files read; flagged in section 3 for main-agent confirmation
  against plan.md/STATUS before coding. Mathlib names
  (`padicValRat`) not verified by a check (no Lean runs allowed);
  listed as expected failure point instead.
- Rule that would have helped: swarm briefs for design tasks
  name the exact assembly theorem signature wanted, so designs
  converge on one interface instead of each proposing its own.
