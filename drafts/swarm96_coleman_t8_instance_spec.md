# swarm96 — ColemanTrueAnnihilator t8 instance spec (exact construction)

Scope: this file only. Light: no Lean/git/heavy/GHA/download run by
author. Head at writing: `095f22f`. Interface read in full:
`drafts/ColemanTrueAnnihilator.lean` (428 lines, interface only,
UNCHECKED, no instance at any curve). This sheet specs the first
t8 instance of `TrueAnnihilatorPackage`; it constructs nothing.

**Ceiling, quotable whole until every acceptance item in §6 banks:
`true_ann = 0`, `delta_paid = 0`, Stage-1 row only, promotion owed,
t8 not closed, H2 open.** A term of the package type over abstract
`Prop` parameters is *not* a discharge: every `Prop` parameter
below must be a concrete named definition (never `True`, never an
empty-slice/vacuous proposition) with a proof term whose provenance
label travels with it. Filling fields with `True`/`trivial`
typechecks and proves nothing — that shape is a defect, pre-registered.

## 1. Instance identity: two packages, not one

t = 8, Branch A (3 ∤ 8), Coleman prime p = 3, genus g = 7, slice
y ≡ 0 mod 12, gate disks `known_y0_W1` and `known_y0_W-1` (the
y ≡ 1 pair and y ≡ 2 ramified disk are slice-disjoint). Sources:
`drafts/coleman_t8_p3_logD0_export_v2.json` (sha256
`3beb4c57…a2c768`, prec 10 / guard 15, stable, `PASS_ALPHA0_UNIT`,
`alpha0_hol_pass_rows = 1`, membership field literally "Stage-1
D0-only until cond2/Route-B promotion"),
`drafts/h2_coleman_t8_finite.lean` (checked finite layer,
`check_20261220_t8_finite.log` EXIT:0), `drafts/coleman_t8_promotion_exact.md`.

The structure has **no disk parameter** — disk identity lives inside
the `Prop` definitions. Therefore the t8 instance is **two**
`TrueAnnihilatorPackage` terms, one per gate disk, identical in
every numeral, differing in the concrete `DiskIdentity`,
`KnownPointC0`, `Shape`, `ExistsTrueJet`, `same_row` definitions
(per-centre lead sign c1 = +1 at (0,1), c1 = −1 at (0,−1);
`leadCoeffsZeroZero8 = [0,1]`, `leadCoeffsZeroNegOne8 = [0,-1]`).
One package quoted for both disks is a misquote. Row, both disks:
exact α = ω₀ + c·ω₁₃ with c := −L₀/L₁₃ asserted by the fused field;
the finite layer's `alphaFull8 = [1,0,…,0,19980]` carries only the
mod 3^10 shadow of c (19980), basis factor folded once, never
re-applied; `alphaHol8 = [1,0,0,0,0,0,0]`, a₀ = 1 normalisation
shared by shape/vanishes/P0 — any rescale is a new sheet.

## 2. Numeral parameters (in structure order)

`TrueAnnihilatorPackage t p g rSel rKnown delta deltaR vKnownDim e
jetRank gateE V m gateKind coeffVal` + 15 `Prop` parameters (§3).

| param | value | source / status |
|---|---|---|
| t | 8 | export `t` |
| p | 3 | export `p`; 3 ∤ 8 Branch A |
| g | 7 | export `genus`; B1 `hg : g = t - 1` by rfl |
| rSel | 3 | `drafts/t8_selmer_fast_v3.json`: kerDim = rankBound = 3, threshold 5, slack 2, isoUsed = 0, certifyResult = 1 (bnfcertify, `drafts/pari_20261219_t8_certify.log`) — **unconditional**, lends nothing to GRH neighbours |
| rKnown | 1 | the known class D0 = [(0,0) − ∞] (`d0Coords = [1,0,1]` in Selmer JSON). PIN: discharge must cite where D0 ≠ 0 / rank ≥ 1 is proved; no draft read here proves it in Lean. If that citation fails, rKnown is main-owed, not 1 by assertion |
| delta | 0 | delta_class allowance claimed. Justification owed in `DeltaClassLe` proof: clgpOrder = 1 + certify = 1 in Selmer JSON. This is the *allowance parameter*, not payment: `delta_paid = 0` ceiling stands until §6 banks |
| deltaR | 2 | = rSel − rKnown = 3 − 1; C1 `hdeltaR` by rfl. **deltaR > 0 is load-bearing** (§4) |
| vKnownDim | **NO SOURCED VALUE — blocker, §4** | must satisfy `hvKnown : vKnownDim ≤ 7` and `e + deltaR < vKnownDim` |
| e (jet length) | 1 | alpha0-unit jet: length-1 jet at disk centre. With deltaR = 2, promotion side condition is `1 + 2 < vKnownDim`, i.e. vKnownDim ≥ 4. Any e ≥ 2 needs a new jet-rank computation and re-pricing; do not silently raise |
| jetRank | ≤ 1, exact value owed | `hjet : jetRank ≤ e = 1`. Candidate 1 (alpha0_hol_mod3 = 1 on the named row) but jet rank is a property of the *basis* (§4), not the named row; exact value comes with the §4 export, not before |
| gateE | 1 | alpha0-unit disjunct; c_e Newton polygon not computed, not needed; j0 banned (no constructor, by design) |
| V | 0 | v₃(c₁) = 0, c₁ = ±1 per centre |
| m | **NO SOURCED VALUE — main pin** | reduction-killing multiple for `FormalLogInterface`. No draft read here computes #J(F₃) or its exponent (#C₈(F₃) = 6: 5 affine + ∞, export disk table — that is the curve count, **not** m). Both gate disks are known-point disks, where the interface itself says m is not needed for c0; but `hm : 1 ≤ m` and `extension_by_m` still require a named m. Inventing a numeral here is numeral shopping. Artefact owed: Cantor double-and-add computation in Mumford coordinates mod 3 naming m and verifying it kills the reduction of every consumed class, or a main-ratified statement of `ExtensionByM` that is honestly vacuous *for the known-point disks only* and says so in its definition |
| gateKind | `GateKind.alpha0Unit` | export `gate_status = PASS_ALPHA0_UNIT` |
| coeffVal | `Nat → Nat`, see trap | `coeffVal 1 = 0` (gate_val, from c₁ = ±1). **Trap:** coeffVal 0 would be v₃(c₀) with c₀ = 0 exactly — valuation ∞, not a Nat. The function is total, so coeffVal 0 must be a dummy (spec: 0) explicitly labelled dummy in the discharge header; it is consumed nowhere (`gate_val` at e = 1, `checked`/`tail_beats` only for m > 1) and must never be quoted as v₃(c₀). For m ≥ 2 coeffVal m is *defined* as v₃(c_m) in the pinned normalisation, c_m = (1/m)·Σ_{j<m} α_j a_{m−1−j}; its values are not in any landed artefact beyond the bound in §5 — the definition plus bound is the content, a table of numerals is neither available nor required |

Arithmetic fields then close by `omega`/`rfl` only: B1 `ht, hg,
hrSel : 3 ≤ 7, hrKnown : 1 ≤ 3`; formal-log `ht, hp : 3 ≤ 3, hm`
(once m pinned); C1 `hrKnown, hdeltaR, hvKnown, hjet` (once §4
lands); C2 `hp`. `annDimLower 7 3 = 4`: true annihilator dimension
≥ 4 is B1 arithmetic, not a row.

## 3. The 15 Prop parameters, field by field

Each: concrete definition required, proof owed, data source in
drafts/, label. "Owed theory" = no landed artefact pays it; it
enters as a labelled hypothesis field (OBLIGATIONS row at structure
creation, per `coleman_t8_promotion_exact.md` step 3), never as a
proved lemma by naming.

### B1 `SelmerRankBound 8 7 3 1 0 …`
- `DescentBound` / `descent_bound`: Schaefer descent, computed
  Selmer kernel ⇒ rank ≤ 3, consuming B1-weak at delta = 0.
  Owed theory (B1/B3 bridge; Selmer JSON flags already say
  `rankBound THEORY-BRIDGE-B3`). Data input: `t8_selmer_fast_v3.json`
  (kernelCertOk = 1, cond1 verifier-recomputed, kerSigmaDim = 0).
  Label: unconditional ambient (certify = 1, isoUsed = 0); the
  *bridge* is the debt, not the arithmetic.
- `DeltaUnitZero` / `delta_unit_zero`: delta_unit = 0 at this
  field. Input: fuCount = 7, certify = 1 in Selmer JSON. Proof
  term owed; do not cite the JSON boolean as the proof.
- `DeltaClassLe` / `delta_class_le`: delta_class ≤ 0. Input:
  clgpOrder = 1, clgpCyc = [], certify = 1. Same discipline.
  Until §6, quoting this field does not move `delta_paid` off 0.

### Formal log `FormalLogInterface 8 3 m …`
All six owed theory (Mathlib at pin has no Jacobian/Coleman/formal
group; companion `drafts/FormalGroupLog.lean`,
`drafts/theory_c1_coleman.lean` are statement-side only):
- `LogKernel`: formal log on J¹(Q₃), pinned differential basis
  ω_j = y^j dy/W (export `basis` + `basis_factor` list, length 14,
  holomorphic = first 7) and row normalisation a₀ = 1. Residual
  Sage-basis pin X^i dX/(2V) travels in the definition's doc
  comment (common factor-2 cancels in c; per-index discrepancy
  would move the shadow, none indicated).
- `ExtensionByM`: extension via the §2-pinned m, Cantor-verified.
  Blocked on the m pin.
- `DiskIdentity`: Coleman series on the named disk = formal log ∘
  local parameter (param = y, truncLen = 2, tailExp = 2 conditional
  on Shape text — `drafts/swarm95_t8_open_pins.md` §§1–2,4),
  coefficients integral. Per-disk definition (sign).
- `KnownPointC0`: c₀ = 0 at the known centre. Finite half landed:
  `lead_zeroZero` / `lead_zeroNegOne` in the finite layer. The
  identification of that finite [0, ±1] with the series constant
  term is the owed half — the finite lemma alone does not pay it.
- `ZeroPointC0`: **no zero-point gate disk at t8** (both gate disks
  known-point). Field still required. Spec: definition must state
  exactly that — quantified over zero-point disks of this slice,
  of which there are none, with the disk enumeration
  (`#C₈(F₃) = 6` checksum, export disk table) cited in the proof —
  not bare `True`, and not the refuted "min valuation zero forces
  tail up" shape (counterexample F(z) = 1 + z at p = 5, interface
  header). If main prefers, this is the one field where a
  structure amendment (dropping the field for known-point-only
  packages) is cleaner than a vacuous proof; either is a main
  decision, recorded, not an author choice.
- `CantorPrecision`: precision p^(v₃(m)+2) at which c₀ was checked.
  With no zero-point disk and m unpinned, same disposition as
  `ZeroPointC0`; if m is pinned with v₃(m) named, state the
  numeral. Export prec 10 / guard 15 is the Stage-1 precision and
  does **not** automatically discharge this field.

### C1 `JetPromotion 7 3 1 2 vKnownDim 1 jetRank …`
- `FullBasisExported` / `full_basis`: **not satisfied by anything
  landed** — §4. deltaR = 2 > 0, so by the interface's own design
  a single-row export makes C1 uninstantiable.
- `JetRankComputed` / `jet_rank_computed`: length-1 jet rank on
  the §4 basis at the named centre, exact mod 3. Owed with §4.
  `alpha0_hol_pass_rows = 1` (unique pass row in the Stage-1
  kernel basis) is an input hint, not this computation.
- `ExistsTrueJet` + `promotion : 1 + 2 < vKnownDim → ExistsTrueJet`:
  owed theory (B1 dimension arithmetic + formal log at discharge
  time). The implication shape must stay visible; `package_true_jet`
  is a projection, not a discharge. Slice strength only: a true
  jet on this disk/slice, never quoted global, never transferred
  across curve/prime/disk/row.

### C2 `NewtonGate 3 1 0 alpha0Unit coeffVal …`
- `gate_val : coeffVal 1 = 0`: finite half landed
  (`alpha0_unit : ¬ 3 ∣ 1`, lead lemmas, `alpha0_hol_mod3 = 1`);
  identification of exported alpha0 with coeffVal 1 in the pinned
  normalisation is the owed half (same identification debt as
  `KnownPointC0`; pay once, cite twice, do not double-count).
- `Shape` / `shape`: concrete definition — integral coefficients,
  basis + unit factor pinned (export `basis_factor`), exact tail
  factor named, relative tail form `(y·3)·K` or `y²·K` carried
  inside the definition (`swarm95_t8_open_pins.md` §1: absolute
  `9 ∣ tail` alone does not exclude v₃(y) ≥ 2 points). Owed
  theory text, main-supplied (promotion_exact step 3 shape pins).
- `TailValuation` / `tail_valuation` + `tail_beats`: Bernoulli
  estimate v₃(c_m) ≥ (m−1)(p−2)/(p−1), i.e. beyond
  `tailHorizon 3 0 = 1` every coeffVal m > 0. `tail_arith` in the
  interface is the integer arithmetic only; the valuation estimate
  itself is owed theory. Note m = 2 is the binding case
  (v₃(c₂) ≥ 1 from c₂ = (1/2)Σ α_j a_{1−j} integrality) — the
  discharge must show it, not hide it in the horizon formula.
- `checked`: **empty range, provable now**: ∀ m, 1 < m → m ≤
  tailHorizon 3 0 = 1 → 0 < coeffVal m, by omega on hypotheses.
  This is the only C2 field closable without new theory, and it
  closes *because* gateE = 1, V = 0. (Contrast the j0 trap
  p = 3, e = 2, V = 1, horizon 3, m = 3 hand-check — not this
  instance; importing that shape here is a defect.)
- `Strassmann` / `strassmann`: at most 1 zero in Z₃ from dominance.
  Owed theory; implication shape stays visible.
  `package_at_most_e_zeros` alone excludes no rational point —
  exclusion additionally needs C1 vanishing + C3 disk spec
  (`drafts/theory_c2_disk.lean`, `drafts/swarm95_t8_promotion_pair.md`),
  separately labelled. This package is not the whole t8 closure.

### `same_row` / `same_row_proof`
The C1-promoted jet is the C2-gated series, same disk, same
normalisation, same exact row α = ω₀ + c·ω₁₃ (c exact, not the
19980 shadow). Owed; this is where cond2 enters: cond2 production
N = 1280/1290 verifier ok = 1 (`drafts/stoll_q_t8_export.json`
sha `fca3a3c1…`, cond2 bridge 69-thm `0bc6d5d3…279a`) plus labels
L1/L3/S1a/S1b/S1c (main-supplied text, promotion_exact step 3;
L2 cited from `drafts/t8_basis_code_audit.md`) are inputs to this
proof, never substitutes. Forbidden substitutes, pre-registered:
vacuous log fill, two-row rank substitution, hand-edited JSON,
hand-copied row tables.

## 4. The vKnownDim blocker (exact)

`kernel_dim = 13` in the Stage-1 export is the D0-log kernel in
the full 14-coordinate space (2g − 1). It **cannot** be vKnownDim:
`hvKnown : vKnownDim ≤ g = 7` fails, and dimension counting never
yields a gate row (promotion_exact dimension guard). Nor can the
holomorphic projection: `kernel_basis_hol_mod` (13 rows, length 7)
projects to a space whose rows are annihilators only via their
13th coordinate (the length-7 dot is 40554 ≠ 0 mod 3^10,
`hol_dot_ne_zero`) — quoting its rank as vKnownDim would name
non-annihilators as V_known.

What the instance actually needs, as one artefact before any
fused emit: a full basis matrix of V_known as the interface
defines it (exported Stage-1 annihilator basis in H⁰, dim
vKnownDim ≤ 7, with 4 ≤ vKnownDim for the e = 1 side condition;
expected dim g − rKnown = 6 if V_known is the D0-annihilator in
H⁰, but that identification is itself part of the artefact, not
assumed here), plus the length-1 jet matrix on that basis at each
gate centre and its exact mod-3 rank (jetRank), generator-emitted
with sha256, `--check` byte-identical, basis/normalisation pins
matching §1. Until that lands, C1 is uninstantiable at t8 by
design and the package term does not exist — correctly.

## 5. Labels that travel whole, every quote

Unconditional ambient (bnfcertify = 1, isoUsed = 0; no label
imported across curves) · Stage-1 D0-only row until promotion
closes · gate alpha0-unit, c_e not needed, j0 unused · prec 10 /
guard 15 · cond2 prod ok = 1 (input, not promotion) · shadow
c = 19980 mod 3^10 only, exact c asserted by fused field ·
coeffVal 0 dummy · two packages (one per disk) · slice y ≡ 0
mod 12 only · `true_ann = 0`, `delta_paid = 0` until §6.

## 6. Acceptance (all required; missing RESULT/EXIT = failure)

1. §4 basis + jet artefact landed (sha256 in discharge header,
   generator-transcribed, no hand-copied tables); m pin artefact
   (§2) or main-ratified known-point disposition for
   `ExtensionByM`/`ZeroPointC0`/`CantorPrecision`; rKnown citation.
2. Main supplies label text L1/L3/S1a/S1b/S1c + shape pins + B1/B2
   disposition (promotion_exact step 3); each labelled field gets
   an OBLIGATIONS row cited by name in the fused field doc comment.
   A label that cannot be stated pauses the slot; invent no labels.
3. Fused emission by generator (extend `drafts/gen_t8_promotion.py`
   or successor; refuse-to-emit asserts before any write;
   `--check` byte-identical; no sorry/admit/axiom/native_decide/
   #-commands in emission; minimal Mathlib imports, never
   wholesale; no `True`-valued Prop parameter — grep the emission
   for `:= True` / `trivial` field fills as a named check).
4. Serialized Lean check, main only, swarm quiesced, mem gate B+D
   logged at launch minute; log header file/sha256/Lean 4.34.1/
   UTC/`free -h`; EXIT:0 line mandatory. Interface file itself is
   currently UNCHECKED — its check is part of this slot, and any
   interface byte change re-owes it.
5. Axiom gate: scratch `#print axioms` on both package terms and
   both consumption corollaries, EXIT:0. STOP on sorryAx,
   ofReduceBool, unexpected Classical.choice/Quot.sound, or a
   labelled field appearing in an axiom list (hypothesis, wrong
   shape). Expected: finite lemmas axiom-free/propext-only;
   propext inherited if cond2_t8 consumed — state it.
6. Binding mutations (scratch copies, original sha unchanged,
   per-mutation results quoted): the six pre-registered finite
   mutations (19980→19981 / →49707 / →11880; d0LogRow8[13]
   44465→44466; alpha[0] 1→3; length-7 truncation dot) **plus**
   package-level: gateE 1→2 must fail `checked` emptiness or
   gate_val; vKnownDim := 13 must fail `hvKnown`; deltaR := 0
   must fail `hdeltaR`; swapping the two disks' lead signs must
   fail the per-disk Shape/KnownPointC0 identification. Any
   MUT_EXIT:0 = logged shape defect, reprice, never silently drop.
7. Only after 1–6: ceiling may move to "t8 slice promotion
   banked, modulo labelled theory fields [named]" — still not
   "t8 closed" (C3/assembly corollary `CurveSolA3 8 → False`
   modulo labelled fields is a separate consumer), and
   `delta_paid` moves only for the delta actually discharged by
   the banked `DeltaClassLe` proof, quoted with its label.
8. Docs same turn: STATUS/plan/README/OBLIGATIONS/agents.md +
   cond2/true-Ann sheets' t8 row, supersede in place. Nothing
   committed/pushed/submitted without Jason approval (standing
   H2 scope as briefed by parent).

Failure routing, pre-registered: §4 basis dim < 4 or jetRank
making `1 + 2 < vKnownDim` fail ⇒ e = 1 promotion dead at t8,
log and reprice (Route B / enlarged Gamma is a new sheet, no
Magma); m computation contradicting known-point c₀ ⇒ stop, the
disk identification is wrong somewhere, do not patch numerals;
any acceptance item failing leaves ceiling exactly as §5.

Friction footer:
- Trouble: the interface typechecks over abstract Props, so the
  cheapest "instance" is fifteen `True`s; and the two numerals
  nearest to hand (kernel_dim = 13, #C(F₃) = 6) are both wrong
  for the slots they tempt (vKnownDim, m), while coeffVal 0 has
  no honest Nat value at all.
- Rule: spec every numeral with its source or as a named pin,
  every Prop with its concrete definition owed and label, and
  pre-register the mutations that would catch each temptation
  (vKnownDim := 13, gateE := 2, disk-sign swap, `:= True` grep);
  measure by whether the discharge slot can start without
  re-deriving any value in this sheet.
- Status: spec only, UNCHECKED, no Lean run in this slot per
  brief; blockers are §4 basis artefact, m pin, main label text;
  `true_ann = 0`, `delta_paid = 0`, closes no curve.
