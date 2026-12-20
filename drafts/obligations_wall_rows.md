# Obligations rows — walls (per-field, for OBLIGATIONS.md integration)

Drafted 2026-12-19, uncommitted. Per agents.md rule: every new
labelled structure gets per-field OBLIGATIONS rows at creation.
Numbering continues OBLIGATIONS.md rows 1-86. Row format matches
OBLIGATIONS.md plus an explicit closing-criterion column (main
agent may fold it into Status on integration). Status vocabulary:
DISCHARGED, DISCHARGED-ELSEWHERE, OPEN, OPEN-PUBLISHED, VACUOUS,
DRAFT, SUPERSEDED. Conditional computation is never DISCHARGED:
GRH/heuristic-conditional results stay OPEN with the conditional
evidence named. Closing any row requires the evidence link named
in its closing criterion (check log / computation output / proof
file), per OBLIGATIONS.md header.

Sources: general cert draft
`drafts/wall2_cert_general_draft.lean.txt` (404 lines, UNCHECKED,
UNINSTANTIATED); Coleman design
`drafts/wall2_coleman_bridge_design.md`; Selmer design
`drafts/wall2_selmer_bridge_design.md`; fake-Selmer reconstruction
`drafts/wall1_fake_selmer_reconstruction.md`; field data
`drafts/wall1_c7_field_data.md`, `drafts/wall1_c13_field_data.md`,
`drafts/wall1_c19_field_data.md`; PARI logs
`drafts/pari_20261219_*.log` (gp 2.15.4). Nothing here closes
C7/C13/C19/Branch B/H2.

## A. General cert draft structures (DRAFT, unchecked)

Assembly `no_curve_sol_of_certs` and per-t corollaries are pure
arithmetic from bridge fields; they discharge no row below.
Data fields are supply obligations, proof fields are bridges or
consistency checks. Per t in {7,13,19} unless stated generic.

| # | Obligation | Type | Discharge route | Owner | Status | Closing criterion |
|---|------------|------|-----------------|-------|--------|-------------------|
| 87 | Whole draft checked + axioms (`wall2_cert_general_draft.lean.txt:1` header) | formalization | promote to `h2_branchB_certs.lean`, serialized `./h2_check.sh`, scratch axiom print for `no_curve_sol_of_certs` | wall2 | DRAFT — no Lean run | check log EXIT:0 + standard axioms only; likely failures: kernel decide counts t=13/19, `sum_range_succ'` form, `curve_of_sol` cast |
| 88 | `CurveSol.ht/hy/hmod/heq` (`:90-96`) | data (putative solution) | supplied by R3 H3 leaf dispatch at use site | bridge | DRAFT — excluded-from-ledger class (cf. OBLIGATIONS §9) once checked | row 87 log; no separate discharge |
| 89 | `FieldDataCert` data: `discrValue/discrFactorisation/badPrimes/integralBasisCoeffs/integralBasisDenominators/indexValue/signatureR1/R2/unitRank` (`:196-204`) | computation (data supply) | §D values per t from sympy drafts + PARI nfinit | wall1 | OPEN per t — values computed (rows 140-151), not transcribed into Lean | Lean instance with provenance header (tool/version/params) + row 87-style check log |
| 90 | `FieldDataCert.discr_eq` (`:207`) | computation | Sylvester/`Polynomial.discr` kernel computation per t, or external cert + Lean verification | wall1 | OPEN per t — disc values exact in drafts, no Lean proof | checked theorem/instance field, EXIT:0 log |
| 91 | `FieldDataCert.badPrimes_eq` (`:210`) | computation | factorisation of `discrValue` (rows 140/144/148) + primality certs | wall1 | OPEN per t | checked instance; badPrimes = odd prime divisors exactly |
| 92 | `FieldDataCert.irreducible_bridge` (`:214`) | computation/formalization | C7: g mod 5 irreducible; C13: Newton polygon at 2; C19: draft certificate; Lean-side proof per t | wall1 | OPEN per t — external evidence in field-data drafts | checked Lean proof per t (no external-only claim) |
| 93 | `FieldDataCert.integralBasis_length/rows/denominators_length` (`:218-222`) | consistency (finite check) | `decide` on supplied rows | wall2 | OPEN per t — no instance | instance + check log |
| 94 | Basis maximality (deliberately NOT a field, `:217` comment) | external obligation | PARI nfinit zk/index per t (rows 141/145/149); Lean statement needs integral-closure type | wall1 | OPEN per t — external data exists C7, partial C13/C19 | maximality evidence with provenance + honest Lean encoding or permanent external row; never a false-quantified field |
| 95 | `FieldDataCert.signature_eq/unitRank_eq/index_pos` (`:224-227`) | consistency (arithmetic) | `decide`/`omega` on supplied numerals; signature values rows 140/144/148 | wall2 | OPEN per t — values known (1,6)/(1,12)/(1,18) | instance + check log |
| 96 | `ClassUnitCert` data: `fundamentalUnitCoeffs/unitInverseCoeffs/unitQuotientCoeffs/unitNorms/relationMatrixMod2/principalGeneratorCoeffs` (`:236-241`) | computation (data supply) | export from PARI bnf (fu count 6/12/18 known; coefficients not yet exported) | wall1 | OPEN per t | exported coefficient rows with provenance + Lean instance + check log |
| 97 | `ClassUnitCert.fundamentalUnit_rows/principalGenerator_rows/unitInverse_length/unitQuotient_length/unitNorms_length` (`:244-252`) | consistency (finite check) | `decide` on supplied rows | wall2 | OPEN per t — no instance | instance + check log |
| 98 | `ClassUnitCert.classNumber_pos` (`:256`) | consistency | numeral positivity once classNumber supplied | wall2 | OPEN per t | instance + check log |
| 99 | Unit generation mod squares (deliberately NOT a field, `:242-243`) | external obligation | bnfcertify (C7 done row 142; C13/C19 rows 146/150) + saturation data | wall1 | OPEN per t (C7 external evidence complete) | certification log per t + encoding decision as row 94 |
| 100 | Exact `classNumber`/`classTwoRank` values (parameters, `:235`; assembly uses neither) | computation | rows 142/146/150 | wall1 | OPEN per t — C7 certified 1/0 externally, C13/C19 conditional 1/0 | per-t certification evidence; conditional values may not instantiate as unconditional |
| 101 | `SelmerCert` data: `descentPrimes/ambientGeneratorCoeffs/localConditionMatricesMod2/kernelBasisMod2/localKillWitnesses` (`:263-267`) | computation (data supply) | fake-Selmer pipeline §E/§F; nothing in repo yet | wall1 | OPEN per t | matrices with named row/col bases + N0-N6 declaration + Lean instance |
| 102 | `SelmerCert.selmer_dim_eq_fake_add_ker` (`:275`) | hypothesis (descent/Wall 1) | B1+B2a+B2b (rows 128-130) + normalisation §F | wall1 | OPEN per t — false as stated if imported fake normalisation differs; restate, do not discharge, in that case | normalisation pinned (rows 152-157) + psi data or Cl_S[2]=0 evidence + checked instance |
| 103 | `SelmerCert.fake_add_ker_le_threshold` (`:281`, fake+ker ≤ t-3 = 4/10/16) | computation (Wall 1 bound) | fake dim from row 101 kernel + ker bound (slack ker ≤7/10 if brief fake 3/6 import; ker=0 if class certs land) | wall1 | OPEN per t | explicit fake/ker numerals with evidence links; inequality checked in Lean |
| 104 | `SelmerCert.localMatrices_length/ambientGenerator_rows/kernelBasis_length/kernelBasis_rows` (`:285-292`) | consistency (finite check) | `decide` on supplied data; kernel correctness proper is F2KernelCert rows 124-127 | wall2 | OPEN per t — no instance | instance + check log |
| 105 | `RankCert` data: `jacOrderData/torsionBound` (`:300-301`) | computation (data supply) | point counts at good primes (C7 Layer 1: 3,4,5,10 at p=2,3,5,7) + torsion argument | wall1 | OPEN per t | explicit orders with provenance + Lean instance |
| 106 | `RankCert.rank_le_selmer` (`:303`) | formalization (descent theory) | B3 row 131; no Mathlib Jacobian/descent API | wall2 | OPEN per t | labelled field accepted as Wall 2 residue, or upstream descent sequence; never silently discharged |
| 107 | `RankCert.torsion_dvd_bridge` (`:306`) | computation | gcd of supplied jac orders | wall1 | OPEN per t | checked instance with row 105 data |
| 108 | `RankCert.jacOrder_primes` (`:310`) | consistency (finite check) | `decide`/`norm_num` primality | wall2 | OPEN per t — no instance | instance + check log |
| 109 | `ColemanExact3Cert` data: `annihilatorMatrix/colemanIntegralData/diskCount` (`:319-321`) | computation (data supply) | external Coleman computation with provenance (program/version/precision/curve); superseded shape by §B design | wall2 | OPEN per t — `colemanIntegralData` constrains nothing (no precision/error/matrix tie) | replaced by ColemanBridgeCert data rows 113-118, or data + ties supplied |
| 110 | `ColemanExact3Cert.diskCount_eq` (`:322`) | consistency | `rfl`/`decide` (3 disks, `ct_mod2_exact_three`) | wall2 | OPEN per t — generic fact proved in repo | instance + check log |
| 111 | `ColemanExact3Cert.annihilator_rows` (`:325`) | consistency | row count vs rank threshold | wall2 | OPEN per t — no instance | instance + check log |
| 112 | `ColemanExact3Cert.chabauty_bridge` (`:332`, bundles whole Coleman conclusion) | hypothesis (Coleman) | decompose into C1-C3 rows 119-121; do not discharge bundled form | wall2 | OPEN per t — SUPERSEDED as shape by §B once bridge file lands | C1-C3 rows closed/labelled + assembly check log |

## B. Coleman bridge design (`wall2_coleman_bridge_design.md`)

Design only; no Lean file yet. Smallest first file
`h2_coleman_exact3_bridge.lean` (~250 lines, minimal imports).

| # | Obligation | Type | Discharge route | Owner | Status | Closing criterion |
|---|------------|------|-----------------|-------|--------|-------------------|
| 113 | `AnnihilatorCert.scale_pos/rows_length/rows_card/minorCols_lt` (design §4) | consistency (finite check) | `decide +kernel` on supplied rows | wall2 | DRAFT — design only, no data | bridge file check log + per-t instance |
| 114 | `AnnihilatorCert.minorDet_eq/minorDet_ne` | computation (finite check) | det2 computation, `decide`/`norm_num` | wall2 | DRAFT — no data | instance with det ≠ 0 checked, EXIT:0 |
| 115 | `ColemanLogCert.logMatrix_shape` | consistency (finite check) | `decide` on supplied log matrix | wall2 | DRAFT — no data | instance + check log, provenance (prec ≥ 30 suggested) in header |
| 116 | `ColemanLogCert.ortho_check` (scaled dot-product bounds) | computation (finite check) | `decide` scaled-integer dot products | wall2 | DRAFT — no data; proves nothing without C1 | instance + check log + error-budget row 117 |
| 117 | Layer B error-budget forcing lemma (approx ⇒ exact vanishing) | formalization | proved Nat/ℚ inequality lemma, explicit error budget | wall2 | OPEN — not written | checked theorem, standard axioms |
| 118 | `DiskSeriesCert.coeffs_shape/leadIndex_lt/lead_unit` + Layer B series zero-count lemma | consistency + formalization | congruences by `decide`; zero-count from `padic2_tail_strict_deg1..4` valuation bounds | wall2 | OPEN — tail inequalities exist, zero-count not proved | checked lemma (abstract over c : ℕ → ℚ) + per-t series instance |
| 119 | C1 `ColemanBridgeCert.annihilator_vanishes` (rows annihilate J(Q), series value 0 at putative solution) | hypothesis (Jacobian/Coleman/MW-span) | external Coleman data + MW generators spanning J(Q)⊗ℚ (rank from Wall 1); Mathlib has no genus ≥2 Jacobian/Coleman | wall2 | OPEN per t — core Wall 2 residue | labelled field with concrete matrices; discharge only via upstream Jacobian/Coleman or accepted external certificate with provenance |
| 120 | C2 `ColemanBridgeCert.series_tail_bounds` (series = Coleman integral + tail bounds; `tailValBound` must be defined predicate) | hypothesis (Coleman theory) | Coleman integral computation per disk + tail estimates | wall2 | OPEN per t | defined predicate (not bare Prop) + per-t data + provenance; theory part stays labelled |
| 121 | C3 `ColemanBridgeCert.diskOf_spec` (solution in named disk: infinity/zeroZero/zeroNegOne) | formalization (shrinkable) | `ct_mod2_exact_three` + parity/mod facts; residue = infinity disk, y parity split | wall2 | OPEN per t — partly repo lemmas | checked proof per disk; row shrinks as lemmas absorb it, tracked per disk |
| 122 | Coleman assembly `rank + 2 ≤ g → ColemanBridgeCert → CurveSol t → False` | formalization | disk split + Layer B zero-count + known-point exclusion | wall2 | OPEN — not written | checked theorem + axiom scratch, standard axioms |
| 123 | Replace C7 `chabauty_bridge`/`colemanIntegralData` shape with §B cert in `h2_c7_certs.lean` | formalization | re-shape then serialized re-check | wall2 | OPEN | re-check log EXIT:0, no unconstrained data fields |

## C. Selmer bridge design (`wall2_selmer_bridge_design.md`)

Mathlib has `K(S,n)` (`RingTheory/DedekindDomain/SelmerGroup.lean`)
but exact sequence `1 → R_Sˣ/(R_Sˣ)ⁿ → K(S,n) → Cl_S[n] → 0` and
finiteness are TODO there. B1/B2a must NOT land as vacuous
placeholder equalities; they are rows here, data fields land in Lean.

| # | Obligation | Type | Discharge route | Owner | Status | Closing criterion |
|---|------------|------|-----------------|-------|--------|-------------------|
| 124 | `F2KernelCert.basis_in_kernel` (`localMatrix * kernelBasis = 0`) | computation (finite check) | `decide +kernel` on supplied F2 matrices | wall2 | DRAFT — design only | `h2_selmer_kernel_cert.lean` check log + per-t instance |
| 125 | `F2KernelCert.leftInv_basis` (`basisLeftInv * kernelBasis = 1`) | computation (finite check) | `decide +kernel` | wall2 | DRAFT | as row 124 |
| 126 | `F2KernelCert.proj_identity` (`kernelBasis * basisLeftInv + projComplement * localMatrix = 1`) | computation (finite check) | `decide +kernel`; gives kernel upper bound current C7 fields cannot | wall2 | DRAFT | as row 124 |
| 127 | Generic theorem `finrank_ker_eq_kernelDim` + toy instance | formalization | abstract matrix argument once; toy decide instance proves shape instantiable | wall2 | OPEN — smallest first file (~150-200 lines) | checked theorem + axiom scratch, standard axioms |
| 128 | B1 ambient exhaustiveness per t (generators exhaust K(S,2) mod squares; S-units + Cl_K[2]) | hypothesis (descent theory) | SelmerGroup exact sequence (Mathlib TODO) + S-unit/class data rows 96-100, 140-151 | wall1/wall2 | OPEN per t | external computation output with provenance + encoding over `K⟮S,2⟯` when upstream lands; until then named row, no placeholder field |
| 129 | B2a local-condition identification per t (matrix rows = true local conditions at descent primes, incl. p=2 square-closure) | hypothesis (local Tate/Kummer) | local witnesses finite-checkable (Legendre/valuation/Kummer-Dedekind); identification is theory | wall1 | OPEN per t — no witnesses yet | witness list paired with stated equations + identification evidence per place v ∈ S |
| 130 | B2b fake-to-true `selmer_dim_eq` per t (= row 102 content) | hypothesis (Wall 1) | psi data, or Cl_S[2]=0 from class certification rows 142/146/150 | wall1 | OPEN per t | psi matrix/ker basis, or certified class triviality + N0-N6 pinned |
| 131 | B3 `rank_le_selmer` per t (= row 106) | formalization (descent theory) | Jacobian 2-descent sequence; absent in Mathlib | wall2 | OPEN per t | as row 106 |
| 132 | `SelmerBridgeCert` consistency fields (`descentPrimes_prime`, ambient/kernel lengths and rows, `localWitnesses_length`) | consistency (finite check) | `decide` on supplied data | wall2 | DRAFT — design only | bridge file check log + per-t instance |
| 133 | Selmer assembly `fakeDim + kerPsiDim ≤ t-3 → selmerDim ≤ t-3 ∧ rank ≤ t-3` | formalization | pure arithmetic from B2b/B3 fields | wall2 | OPEN — not written | checked theorem + axiom scratch |

## D. Field/class data now computed (per t)

Computation provenance: sympy 1.12 scripts in field-data drafts;
PARI/gp 2.15.4 logs named per row. bnfinit output is
GRH/heuristic-conditional until bnfcertify; only C7 is certified.

| # | Obligation | Type | Discharge route | Owner | Status | Closing criterion |
|---|------------|------|-----------------|-------|--------|-------------------|
| 140 | C7 field data: disc(g14)=2^24·17·30337082355658157, d_K=2^12·17·P, signature (1,6), ramified {2,17,P}, 2 totally ramified, irreducible (mod 5) | computation | `drafts/wall1_c7_field_data.md` + `drafts/pari_20261219_c7_nfinit.log` (disc 2112431718589188788224, index 64, sign [1,6], zk listed) | wall1 | DISCHARGED-ELSEWHERE — computed + PARI-confirmed, Lean transcription owed (rows 89-95) | Lean instance + check log |
| 141 | C7 integral basis/index 64 (basis 1..z^6, z^7/2..z^12/2 sympy; PARI zk in nfinit log) | computation | row 140 evidence | wall1 | DISCHARGED-ELSEWHERE — maximality external (row 94) | basis rows in Lean + provenance; maximality encoding decision |
| 142 | C7 class group trivial, h_K=1, 6 fundamental units, reg 530620.53, torsion ±1 | computation (certified) | `drafts/pari_20261219_c7_bnfinit.log` (66ms) + `drafts/pari_20261219_c7_bnfcertify.log` (`bnfcertify=1`, 3.8s, quotient variant 1) | wall1 | DISCHARGED-ELSEWHERE — CERTIFIED unconditional externally; unit coefficients not exported, Lean wiring owed (rows 96-100) | exported units/relations + Lean instance; brief h_K=1 claim now evidenced |
| 143 | C7 S-units, local matrices, fake/true Selmer dim (brief: Sel dim 1 spanned by -z) | computation (2-Selmer) | pipeline §F calibration; class triviality (row 142) gives Cl_S[2]=0, ker psi=0 in reconstruction normalisation | wall1 | OPEN — no matrices in repo | stacked matrix + kernel basis + N0-N6 declaration; dim 1 reproduced, not asserted |
| 144 | C13 field data: disc(g26)=2^48·269^2·538073·1167482317·3456875449·140841385373621 fully factored, signature (1,12), irreducible + 2 totally ramified (Newton polygon) | computation | `drafts/wall1_c13_field_data.md`; PARI nfinit in `drafts/pari_20261219_c13_bnfinit.log` (69ms) | wall1 | DISCHARGED-ELSEWHERE — computed, Lean transcription owed | Lean instance + check log |
| 145 | C13 field disc/index: d_K=2^24·538073·1167482317·3456875449·140841385373621, index 1101824, 269 unramified index prime | computation | `drafts/pari_20261219_c13_bnfinit.log` (disc/index/sign/factor_disc) | wall1 | DISCHARGED-ELSEWHERE — integral basis coefficients (zk) not in log, export owed | zk export with provenance + Lean rows |
| 146 | C13 class group trivial, 12 fundamental units, reg 1.9837e13, torsion ±1 | computation (conditional) | bnfinit 1.1s, `drafts/pari_20261219_c13_bnfinit.log`; `drafts/pari_20261219_c13_bnfcertify.log` currently shows only clgp line — certification NOT evidenced | wall1 | OPEN — GRH/heuristic-conditional; do not instantiate classTwoRank=0 unconditionally | completed bnfcertify log (=1) or quotient-certify direction verified + log; then DISCHARGED-ELSEWHERE |
| 147 | C13 fake Selmer (brief fake dim 3) + ker psi ≤ 7 slack, or ker=0 via row 146 | computation (2-Selmer) | pipeline + §F; no spectral height bound at t=13, binds first | wall1 | OPEN — no matrices, normalisation unpinned | as row 143, dim reproduced; fake+ker ≤ 10 evidenced |
| 148 | C19 field data: disc(g38)=2^72·433·467·22259·393611657377·P51 fully factored, signature (1,18), five odd ramified primes, odd index part 1 | computation | `drafts/wall1_c19_field_data.md`; PARI nfinit in `drafts/pari_20261219_c19_bnfinit.log` (292ms) | wall1 | DISCHARGED-ELSEWHERE — computed, Lean transcription owed | Lean instance + check log |
| 149 | C19 field disc/index: d_K=2^36·433·467·22259·393611657377·P51, index 262144=2^18, sign [1,18] | computation | `drafts/pari_20261219_c19_bnfinit.log` (disc/index/sign/factor_disc) | wall1 | DISCHARGED-ELSEWHERE — zk coefficients not in log, export owed; 2-adic maximal order now settled by nfinit | zk export with provenance + Lean rows |
| 150 | C19 class group trivial, 18 fundamental units, reg 7.5296e23, torsion ±1 | computation (conditional) | bnfinit 112.9s, `drafts/pari_20261219_c19_bnfinit.log`; no bnfcertify log exists | wall1 | OPEN — GRH/heuristic-conditional | bnfcertify log (=1) or verified quotient variant; feasibility at degree 37 untested, time/memory budget stated before run |
| 151 | C19 fake Selmer (brief fake dim 6) + ker psi ≤ 10 slack, or ker=0 via row 150; height bound log y<36 already checked in adapter copies | computation (2-Selmer) | pipeline + §F | wall1 | OPEN — no matrices, normalisation unpinned | as row 143; fake+ker ≤ 16 evidenced |
| 152 | Export discipline for all §D data (tool, version, parameters, GRH/heuristic flag, artefact path) | process (agents.md rule) | provenance header per imported file | wall1 | OPEN — logs exist, coefficient exports do not | every imported datum traceable to a log/script in repo |

## E. Fake-Selmer normalisation N0-N6

From `drafts/wall1_fake_selmer_reconstruction.md` §7. Nothing is
defined in repo; brief fake dims 3/6 and Sel dim 1 are bare
integers until these are pinned. C7 is calibration curve.
D0 anchor: δ(D0) = -z, N(-z) = 4; any valid pipeline contains
-z as nonzero fake element.

| # | Obligation | Type | Discharge route | Owner | Status | Closing criterion |
|---|------------|------|-----------------|-------|--------|-------------------|
| 153 | N0 model: odd-degree X^2=f_t(y) vs even-degree (literature-fake) model | definition | imported f degree + leading coefficient | wall1 | OPEN — reconstruction assumes odd-degree | written normalisation declaration naming model per t |
| 154 | N1 ambient: U vs U_S vs K(S,2); -z in ambient span test | definition/computation | C7 test: D0 vector identified in imported basis | wall1 | OPEN | ambient basis + D0 coordinates (row 143/147/151 data) |
| 155 | N2 D0 counted vs quotiented (shifts fake dims; quotiented 3/6 ⇒ true 4/7, ker budgets 6/9) | definition | C7 reported dim 1 counted vs 0 quotiented | wall1 | OPEN | declaration + C7 dim reproduced under it |
| 156 | N3 torsion subtracted or not (dim Sel vs dim Sel - dim J(Q)[2]; expected J(Q)[2]=0 if f_t irreducible) | definition/computation | imported J(Q)[2] dim per t | wall1 | OPEN | torsion dim evidenced per t (rows 92, 105) |
| 157 | N4 S set exact list; 2 and infinity in ambient and/or local conditions; \|S_K\| from splitting types | definition/computation | disc factorisation rows 140/144/148 + splitting data per p ∈ S | wall1 | OPEN — ramified sets known, S_K splitting not exported | S list + splitting types + ambient dim check vs formula |
| 158 | N5 class group input: computed/assumed/bounded, GRH vs certified | process/computation | rows 142/146/150 | wall1 | OPEN for C13/C19, DISCHARGED-ELSEWHERE C7 (certified) | certification logs per t; pipeline fake dims inherit weakest flag |
| 159 | N6 local condition completeness: all v ∈ S vs subset (unit-Selmer style) | definition/computation | stacked row count vs sum of local quotient dims; C7 dim drops to 1 only after full stack | wall1 | OPEN | stacked matrix with per-place blocks labelled (row 129) |
| 160 | Brief equivalence ker psi=0 iff Cl_K[2]=0, and Mode B Phi-injectivity equivalence | hypothesis (unproved as stated) | reconstruction: ker psi=0 strictly weaker (Cl_{K,S}[2] target, psi domain quotient); restate before use | wall1 | OPEN — flagged false/unproved in reconstruction; do not cite equivalence | corrected statement with proof route, or SUPERSEDED by rows 128-130 formulation |

## Integration notes for main agent

- Rows 102/130, 106/131 are the same content in general-cert and
  Selmer-design shapes; keep one canonical row each on integration
  and cross-reference, do not double-count discharge.
- Row 112 bundled `chabauty_bridge` should be marked SUPERSEDED
  once §B bridge file is checked; C1-C3 remain OPEN labelled.
- §D DISCHARGED-ELSEWHERE means computed/certified externally with
  log evidence; Lean transcription and statement-match are still
  owed in every such row. C13/C19 class triviality must stay OPEN
  (conditional) until certification logs exist — C13 certify log
  is currently incomplete, C19 has none.
- Existing OBLIGATIONS rows 45-50 (finite-curve skeleton) are
  refined, not replaced, by rows 87-160 for branch B t=7/13/19;
  branch A t=6..21 still needs its own per-field rows when its
  cert shape is chosen.

## Friction footer

- Slowed by: three overlapping shapes for the same bridges
  (general cert, Coleman design, Selmer design) with no canonical
  naming map; had to cross-reference rows 102/130, 106/131, 112
  manually. Also C13 bnfcertify log exists but is incomplete
  (clgp line only), so status had to be read from log content,
  not filename.
- Guessed: nothing numerical; owner labels are suggested roles
  matching OBLIGATIONS.md convention. Row numbering 87-160 with
  gaps at section boundaries (134-139 unused) to allow insertion.
- Rule that would help: when a design draft supersedes a cert
  shape, the draft must include a field-by-field mapping table
  (old field -> new field/row) so obligation rows are written
  once; and computation logs must end with an explicit
  RESULT/EXIT line so completeness is checkable from the tail.
