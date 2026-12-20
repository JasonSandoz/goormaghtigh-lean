# Cert shape mapping — general vs Coleman vs Selmer vs C7

Date: 2026-12-19. Swarm agent, disjoint scope: this file only.
No Lean run, no git, no push; leave uncommitted until both walls
finished (Jason). Sources read in full:

- GEN: `drafts/wall2_cert_general_draft.lean.txt` (404 lines,
  unchecked; intended `h2_branchB_certs.lean`,
  namespace `GoormaghtighH2BranchBCerts`)
- COL-D: `drafts/wall2_coleman_bridge_design.md`;
  COL-L: `drafts/wall2_coleman_bridge_draft.lean.txt` (318 lines,
  unchecked; namespace `GoormaghtighH2ColemanBridge`) — the Lean
  draft already implements COL-D with deviations noted below
- SEL-D: `drafts/wall2_selmer_bridge_design.md`;
  SEL-L: `drafts/wall2_f2_kernel_cert_draft.lean.txt` (150 lines,
  unchecked; intended `h2_selmer_kernel_cert.lean`,
  namespace `GoormaghtighH2SelmerKernel`)
- C7: `h2_c7_certs.lean` (358 lines, checked EXIT:0 per STATUS,
  uninstantiated; namespace `GoormaghtighH2C7Certs`)
- STATUS.md current: C7 h_K=1 bnfcertify-certified; C13/C19
  trivial class group GRH-conditional (bnfinit), bnfcertify
  pending/running. This changes instantiation prospects, not
  shapes: no shape below may assert classTwoRank=0 for C13/C19
  until certification lands.

Verdict up front: the four artefacts are not four competing
designs. GEN is the umbrella assembly (5 certs, slack form);
SEL-L is the finite core + interface that should replace GEN
Cert 3 internals and absorb GEN Cert 4's rank_le_selmer;
COL-L is the decomposed replacement for GEN/C7 Cert 5.
C7 is the checked t=7 ancestor, superseded field-by-field
below except its Layer 1 counts at p=3,5,7 and rank_eq_one.
Canonical end state = GEN assembly theorem, with Cert 3 :=
SelmerBridgeCert (SEL-L) and Cert 5 := ColemanBridgeCert
(COL-L), Certs 1-2 as GEN, C7 file retired to Layer 1 +
historical interface once GEN checks green.

## 1. Canonical naming

One name per concept; aliases in other files are renamed on
integration, not kept as synonyms.

| Concept | Canonical | Aliases to rename |
|---|---|---|
| putative solution | `CurveSol (t)` GEN/COL-L (identical fields, order differs: GEN ht,x,y; COL-L x,y,ht — pick GEN order) | C7 `CurveSol7` |
| repunit | `repunit` (all agree) | — |
| curve RHS | GEN `hCurve t` | C7 `h7` (= hCurve 7, explicit) |
| descent poly | GEN `gPoly/gPolyInt/gPolyRat t` | C7 inline polynomial in discr_eq/irreducible_bridge; `g14` function |
| genus | derived `g = t-1`, stated `genus_eq : g + 1 = t` (COL-L) | GEN/C7 inline `t-1`, `6`; COL-D hypothesis `(hg : g = t - 1)` — COL-L form wins (no Nat-subtraction) |
| threshold | `rank + 2 ≤ g` (COL) ≡ `rank ≤ t - 3` (GEN) — canonical arithmetic form `rank + 2 ≤ g` at Coleman interface, `fake + ker ≤ t - 3` at Selmer interface, conversion proved once in assembly | C7 `rank ≤ 4` |
| fake dim | `fakeSelmerDim` (GEN) | SEL `fakeDim` — rename SEL to fakeSelmerDim |
| ker dim | `kerPsiDim` (GEN/SEL agree) | — |
| selmer dim | `selmerDim` (all agree) | — |
| dim equation | `selmer_dim_eq : selmerDim = fakeSelmerDim + kerPsiDim` (SEL name) | GEN `selmer_dim_eq_fake_add_ker` — rename to SEL name |
| slack inequality | GEN field `fake_add_ker_le_threshold` | SEL assembly hypothesis `hfake` — keep GEN as field (see §4) |
| rank bridge | `rank_le_selmer` (all agree) | — |
| Coleman bridge | COL-L `ColemanBridgeCert` + fields C1 `annihilator_vanishes`, C2 `series_tail_bounds`, C3 `diskOf_spec` | GEN/C7 `ColemanExact3Cert`/`C7ColemanExact3Cert`, `chabauty_bridge` — superseded |
| kernel cert | SEL `F2KernelCert`, `finrank_ker_eq_kernelDim` | GEN `kernelBasisMod2` list — superseded |
| assembly | GEN `no_curve_sol_of_certs` (umbrella); SEL `selmer_dim_le_of_cert`; COL `no_curve_sol_of_bridge` | C7 `no_curve_sol7_of_certs`, GEN per-t `no_curve_sol_t{7,13,19}_of_certs`, COL `no_curve_sol_t{7,13,19}` — per-t corollaries keep GEN names only |
| namespaces | one per integrated file, GEN `GoormaghtighH2BranchBCerts` for umbrella | C7 namespace retired with file |

Parameter order canonical: `(t fakeSelmerDim kerPsiDim
selmerDim rank ...)` SEL order, except GEN Cert 3 order
`(t selmerDim fakeSelmerDim kerPsiDim)` — flip GEN to SEL
order so umbrella and Selmer file read identically.
Coleman `(t g rank)` COL order.

## 2. Field-by-field: solution, Layer 1, Certs 1-2

### CurveSol
GEN: ht, x, y, hy (2000<y), hmod (y%36=20), heq.
COL-L: same six, ht third. C7 CurveSol7: x, y, hy, h4 (4∣y),
hmod (y%12=8), heq (repunit y 14); no ht (t fixed).
Mapping: GEN/COL canonical. C7 h4+hmod are implied by
y%36=20 (20 mod 36 ⇒ 4∣y, y%12=8) — on retirement prove
`CurveSol7` from `CurveSol 7` in 3 lines or drop; do not
carry both normalisations. Note GEN/COL CurveSol does not
carry 2≤x etc.; R3 H3 shape is the contract, keep.

### Layer 1 (no external data)
- GEN: genus_threshold_values, degree_values,
  repunit_two_mul_eq, curve_of_sol, known_points_on_curve,
  gPoly_zero, smooth_at_two, affineCountFp t p,
  count_fp_two_t{7,13,19} (decide +kernel, unchecked —
  t13/t19 kernel cost is failure point 1).
- C7: repunit_fourteen, curve_of_repunit_fourteen,
  known_points_on_curve, g14_evaluations (g14(-3)=1,
  g14(-1)=3, g14(0)=4), smooth_at_two, affineCountFp p,
  count_fp_{two,three,five,seven} (checked).
- COL-L: det2/dot/evalCoeffs + examples, error_budget_forces_zero,
  evalCoeffs_eq, series_ne_zero (Layer B, §5).
- SEL-L: toyCert + toy_finrank_ker.
Mapping: GEN Layer 1 supersedes C7 except (a) counts at
p=3,5,7 (Jacobian-order/torsion input, keep as t=7 instance
of GEN affineCountFp — definitional match must be checked:
C7 inlines h7 polynomial, GEN uses hCurve sum; values must
re-decide), (b) g14_evaluations at -3,-1 (norm witnesses
N(-3-z)=1, N(-1-z)=3; GEN gPoly_zero covers only 0).
Add GEN `gPoly_eval` values or keep C7 lemma as t=7 data.
ct_mod2_exact_three (repo, proved) supersedes all count_fp_two
as disk classification; counts remain cross-checks only.

### Cert 1 FieldDataCert
GEN `FieldDataCert t` vs C7 `C7FieldDataCert`: identical
field names (discrValue, discrFactorisation, badPrimes,
integralBasisCoeffs, integralBasisDenominators, indexValue,
signatureR1/R2, unitRank; discr_eq, badPrimes_eq,
irreducible_bridge, integralBasis_length/rows,
integralBasisDenominators_length, signature_eq, unitRank_eq,
index_pos), generalised 13→2t-1, inline poly→gPolyInt/gPolyRat.
Differences: GEN irreducible_bridge adds f≠0 (C7 version:
f=0 divides everything, natDegree 0, so C7 field is still
true — GEN form cleaner, keep GEN). Neither has a
discrFactorisation product check field (both say finite check
on integration) — add on instantiation:
`discrFactorisation_prod : ∏ pair ∈ discrFactorisation,
pair.1 ^ pair.2 = discrValue.natAbs` decide/norm_num, plus
primality of factors. Neither states field discriminant vs
polynomial discriminant relation (index^2 · d_K = discrValue)
— add `fieldDiscrValue` + bridge on instantiation; PARI data
now exists for all t (STATUS), so this is fillable, and
badPrimes must be re-derived from field disc, not poly disc
(C13: 269 divides poly disc, not field disc — GEN badPrimes_eq
as stated is about discrValue=poly disc; descent S needs
field-disc primes ∪ {2}. Flag: rename field to
polyBadPrimes or restate against fieldDiscrValue before
instantiating. This is the one GEN Cert 1 field that is
wrong-shaped for its downstream use.)
Basis maximality: external obligation in both, correctly
not a field.

### Cert 2 ClassUnitCert
GEN `ClassUnitCert t classNumber classTwoRank` vs C7
`C7ClassUnitCert classNumber`: same data fields
(fundamentalUnitCoeffs, unitInverseCoeffs, unitQuotientCoeffs,
unitNorms, relationMatrixMod2, principalGeneratorCoeffs).
GEN adds fundamentalUnit_rows, principalGenerator_rows,
classNumber_pos; drops C7 `class_number_eq : classNumber = 1`
(superseded — the key GEN improvement); adds classTwoRank
parameter but no field constraining it (deliberate: assembly
never uses it). C7 unitInverse/Quotient_length, unitNorms_length
kept in GEN. Missing in both, add on instantiation: unit
identity checks u·uInverse = 1 + g·quotient (finite), norm
values vs unitNorms (finite), relationMatrixMod2 shape/rank,
fundamentalUnitCoeffs.length = unitRank (GEN Cert 1) —
currently no field ties unit count to signature; add
`fundamentalUnit_length : fundamentalUnitCoeffs.length =
unitRank` via Cert 1 parameter or assembly hypothesis.
Unit generation mod squares: external obligation both.
Status note: C7 class_number_eq is now dischargeable from
bnfcertify log, C13/C19 only GRH-conditional — GEN shape
(classNumber_pos only) stays canonical; exact values enter
as instantiation data + provenance, never as structure fields.

## 3. Field-by-field: Cert 3 Selmer (GEN vs SEL vs C7)

| Field | GEN SelmerCert | SEL SelmerBridgeCert | C7 C7SelmerCert | Canonical |
|---|---|---|---|---|
| params | t selmerDim fakeSelmerDim kerPsiDim | t fakeDim kerPsiDim selmerDim rank ambientDim localRows | classNumber selmerDim | SEL + rename fakeDim |
| descentPrimes | List ℕ, no primality | List ℕ + descentPrimes_prime | List ℕ | SEL (primality finite) |
| ambientGeneratorCoeffs | rows length 2t-1 | + ambient_length = ambientDim, ambient_rows | data only, no shape fields | SEL |
| local matrices | localConditionMatricesMod2 : List (List (List ℕ)), length = descentPrimes.length | kernelCert.localMatrix : Matrix (Fin localRows) (Fin ambientDim) (ZMod 2) | same as GEN | SEL matrix; GEN list form superseded |
| kernel basis | kernelBasisMod2 list, length=selmerDim, rows=ambient length | kernelCert.kernelBasis matrix + basisLeftInv + projComplement, 3 identities | kernelBasisMod2, length only | SEL F2KernelCert; GEN/C7 assert basis, cannot prove upper bound — superseded |
| witnesses | localKillWitnesses : List (ℕ×ℕ×ℕ) | localWitnesses : List (ℕ×ℕ×ℕ×ℕ), length=localRows | localKillWitnesses triples | SEL quadruple (prime, gen index, residue, outcome); GEN triple (prime, root, nonsquare) is per-kill not per-row — if both needed keep SEL name for per-row, GEN renamed localKillWitnesses as extra data |
| dim bridge | selmer_dim_eq_fake_add_ker | selmer_dim_eq (B2b) | selmer_dim_eq_of_class : classNumber=1 → selmerDim=1 | SEL/GEN equation; C7 superseded (hardcodes fake=1, ker=0) |
| slack | fake_add_ker_le_threshold field | hfake hypothesis in assembly | none (selmerDim=1 ≤ 4 by omega) | GEN field (see below) |
| rank bridge | in Cert 4 RankCert | rank_le_selmer in same cert (B3) | in C7RankCert | SEL: merge, delete GEN Cert 4 rank_le_selmer duplication |
| B1 ambient exhaustiveness | folded into selmer_dim_eq comment | deliberately absent, OBLIGATIONS row | folded into selmer_dim_eq_of_class comment | SEL: absent + obligations row |
| B2a local rows exact | folded into selmer_dim_eq comment | deliberately absent, obligations row vs localWitnesses | folded in | SEL |

Two integration decisions:
1. Slack as field (GEN) vs hypothesis (SEL): field wins for
umbrella (assembly takes certs only), but SEL assembly
theorem keeps hfake form for the standalone file; umbrella
passes cert.fake_add_ker_le_threshold. No duplication.
2. fakeDim identification: SEL kernelCert is
F2KernelCert ambientDim localRows fakeDim, so
finrank_ker_eq_kernelDim proves matrix kernel dim = fakeDim.
GEN kernelBasis_length = selmerDim conflates fake kernel
with true Selmer — wrong once ker>0; another reason GEN
Cert 3 internals are superseded, not merged.

## 4. Cert 4 RankCert (GEN/C7) — mostly dissolves
GEN RankCert t rank selmerDim: jacOrderData, torsionBound,
rank_le_selmer, torsion_dvd_bridge, jacOrder_primes.
C7 C7RankCert: same minus jacOrder_primes, plus rank_ge_one.
Mapping: rank_le_selmer → SEL cert (B3). jacOrderData /
torsionBound / torsion_dvd_bridge / jacOrder_primes: keep as
small standalone `TorsionCert t` only if torsion bound is
consumed somewhere — currently assembly never uses it
(rank ≤ selmerDim suffices; torsion matters for D0
non-torsion / rank lower bound, i.e. Coleman log genCount,
not Exact-3 upper bound). rank_ge_one: superseded as field;
needed only for rank_eq_one corollary (C7) and MW generator
count provenance. Recommendation: GEN Cert 4 deleted from
umbrella; torsion data moves to instantiation provenance /
OBLIGATIONS; rank_eq_one kept as t=7 corollary with
rank_ge_one as hypothesis, not cert field. If main agent
wants 5-cert symmetry preserved for STATUS references,
keep RankCert as wrapper containing SEL cert + torsion
fields, but do not duplicate rank_le_selmer.

## 5. Cert 5 Coleman (GEN/C7 vs COL-D/COL-L)

| Field | GEN ColemanExact3Cert t rank | C7 | COL-L ColemanBridgeCert t g rank | Canonical |
|---|---|---|---|---|
| annihilatorMatrix : List (List ℚ) | yes | yes | annihilators.rows : List (List ℤ) scaled, + scale/scale_pos | COL scaled ℤ (kernel-fast, explicit denominator) |
| colemanIntegralData : List (ℤ×ℕ) | yes, unconstrained | yes, unconstrained | logs : ColemanLogCert (prec, genCount, logMatrix ℤ, orthoBound, ortho_check) | COL; GEN/C7 field constrains nothing — superseded, delete |
| diskCount / diskCount_eq=3 | yes | yes | Exact3Disk inductive (3 constructors) | COL; diskCount field superseded |
| annihilator_rows | rank≤t-3 → (t-1)-rank ≤ rows.length | rank≤4 → 6-rank ≤ length | annihilators.rows_card : rank+2≤g → 2≤rows.length + rows_length=g + minorCols/minorDet_ne | COL (independence certified; GEN count alone proves nothing) |
| chabauty_bridge : rank≤t-3 → CurveSol t → False | yes, whole theory | rank≤4 version | split C1 annihilator_vanishes, C2 series_tail_bounds, C3 diskOf_spec + series/diskOf/tail data + genus_eq | COL split; GEN/C7 bundled field superseded |
| series data | none | none | series : DiskSeriesCert (truncLen, coeffs per disk, lead_spec m≤1) | COL new |
| Layer B | none | none | error_budget_forces_zero, evalCoeffs_eq, series_ne_zero proved (unchecked) | COL new |

COL-D vs COL-L deviations (draft already diverged, mostly
improvements): COL-D minorDet field + minorDet_eq dropped,
minorDet_ne : det2 rows minorCols ≠ 0 direct (better).
COL-D DiskSeriesCert leadIndex/lead_unit generalised →
COL-L lead_spec m≤1 only (sufficient for 3 disks, simpler;
COL-D general m deferred). COL-D ColemanLogCert free
annihilatorRows → COL-L parametrised (fixed as designed).
COL-D C3 diskOf_spec (diskOf is one of three, near-vacuous)
→ COL-L diskOf_spec (never infinity, parity matches x —
real content, shrinkable via ct_mod2_exact_three). COL-D
seriesValue/tailValBound undefined → COL-L concrete
seriesValue + tail divisibility by y^2. Assembly COL-L
no_curve_sol_of_bridge takes _hrank unused? — check on
integration: rank hypothesis may be provenance-only since
C1 already asserts vanishing; header must say so (COL-L
comment does). GEN assembly rank arithmetic then feeds
hrank : rank + 2 ≤ g from rank ≤ t - 3, g = t - 1.

## 6. Assembly mapping
GEN no_curve_sol_of_certs: field+class (unused, underscore)
+ selmer + rank + coleman → False; selmer_le_threshold_of_certs
intermediate. SEL selmer_dim_le_of_cert: cert + hfake →
selmerDim ≤ t-3 ∧ rank ≤ t-3. COL no_curve_sol_of_bridge:
rank+2≤g + bridge cert + CurveSol → False.
Canonical umbrella proof: SEL assembly (hfake :=
fake_add_ker_le_threshold) gives rank ≤ t-3; convert to
rank+2≤g with genus_eq; COL assembly closes. GEN
selmer_le_threshold_of_certs deleted (subsumed). Field/class
certs remain underscore inputs — keep for obligation
tracking, or drop from assembly signature and keep in
per-t instantiation files; recommend drop from theorem,
keep in file (a theorem hypothesis that is unused invites
false claim that field data was consumed).

## 7. Superseded list (delete/retire on integration)
1. C7 whole file as interface (keep Layer 1 p=3,5,7 counts +
   g14_evaluations migrated; checked status does not transfer
   to GEN — GEN needs own green log).
2. C7 class_number_eq, selmer_dim_eq_of_class, rank_ge_one
   as fields; CurveSol7 normalisation.
3. GEN SelmerCert internals: localConditionMatricesMod2,
   kernelBasisMod2 + length/rows, localMatrices_length,
   ambientGenerator_rows (SEL versions), selmer_dim_eq_fake_add_ker
   name, parameter order.
4. GEN RankCert as umbrella cert (rank_le_selmer duplicated).
5. GEN/C7 ColemanExact3Cert: annihilatorMatrix ℚ,
   colemanIntegralData, diskCount, annihilator_rows,
   chabauty_bridge.
6. SEL-D placeholder fields fake_dim_eq/ambient_dim_eq
   (already excluded in SEL-L; never land).
7. COL-D minorDet/minorDet_eq, leadIndex form, C3 weak form.
8. GEN selmer_le_threshold_of_certs, per-t corollaries in
   COL-L (keep GEN per-t names, one set only).

## 8. Integration order, smallest checks first
Serialized, main agent only, memory pre-flight (agents.md).
Each step: copy draft to final name, check, axiom scratch,
update STATUS/OBLIGATIONS per-field rows, then next.
1. SEL-L → h2_selmer_kernel_cert.lean (150 lines, smallest
   imports, toy decide). Likely failures: finrank lemma names,
   Matrix notation. Green here unlocks Cert 3 replacement.
2. COL-L → h2_coleman_exact3_bridge.lean (318 lines).
   Likely failures: getD/omega in series_ne_zero, unused
   _hrank warning, Parity import need.
3. GEN → h2_branchB_certs.lean but edited first per §3-6:
   Cert 3 := SelmerBridgeCert shape, Cert 5 :=
   ColemanBridgeCert shape, Cert 4 deleted, badPrimes
   restated vs field disc, imports = union trimmed after
   green. If editing GEN before its first check risks
   conflating draft errors with integration errors, check
   GEN verbatim first (404 lines, count_fp_two_t13/t19
   kernel cost is the risk; fallback drop t13/t19 counts,
   ct_mod2_exact_three covers), then integrate and recheck.
   Recommend verbatim-first: one variable at a time.
4. C7 migration: t=7 instantiation skeleton from PARI data
   (field disc/index/basis, h=1 certified provenance) against
   GEN Certs 1-2; counts p=3,5,7 re-decided under hCurve.
5. OBLIGATIONS per-field rows for B1, B2a, B2b, B3, C1, C2,
   C3 per t; STATUS wording: Mathlib K(S,n) exists, exact
   sequence TODO (SEL-D §1).
6. Only then external Selmer/Coleman data instantiation
   C7 → C13 → C19.

## Friction footer
- Slowed by: COL-L/SEL-L Lean drafts appeared after the
  design docs and diverge from them in load-bearing ways
  (C3 strength, lead_spec m≤1, minorDet) with no changelog;
  mapping required diffing design vs draft field-by-field.
  Also STATUS moved during the swarm (PARI results), so
  several design premises (no class data) are stale.
- Guessed: that GEN verbatim-check-first beats
  integrate-first (judgement, flagged §8.3); torsion cert
  unconsumed (traced assembly uses only, not downstream
  R3/Branch A consumers); hCurve vs h7 count definitional
  match at p=3,5,7.
- Rule that would have helped: when a coding draft implements
  a design doc, its header lists deviations from the design
  (field added/dropped/strengthened) so mapping is a lookup;
  swarm briefs name sibling drafts expected to exist by the
  time of reading, with their intended final filenames.
