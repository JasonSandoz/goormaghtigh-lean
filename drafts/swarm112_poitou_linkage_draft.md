# swarm112 — PoitouLinkage statement-only design (steps 4+5, pre-ratification)

Date: 2026-12-21. Light only: no git/Lean/GHA/CAS; this file only.
**Spec only — no `.lean` file is emitted by this draft, and none may be
emitted from it until the gate below clears.** Lean-shaped snippets are
design pseudocode, uncompiled, spellings unverified.
Inputs: `swarm112_delta_next.md` (steps 4+5, acceptance, pricing),
`swarm110_poitou_lean_consumption.md` Tier 1 steps 4–5,
`swarm110_poitou_tier0.md` P1–P6, `swarm99_poitou_linkage_bridge.md`
§1–§3 (LNK fields, bridge L/M/R), `swarm95_poitou_lemma_spec.md` §6.3
(non-circularity), `drafts/PoitouBDDFCert.lean` (`BDDFCertData`,
`BDDFWitness`, `checkBDDFMargin`, `PoitouBDDFHyp`,
`delta_class_le_of_bddf_cert`), `drafts/bddf_poitou_lemma.lean` header.
Pays nothing: paid STRONG t9 only (1/11); t10/t11/t12/C13 numeric-only,
`delta_paid=0 poitou_owed=1 grh=1` at all four. WEAK only: eventual
`deltaClass <= B`, never `=0`, never cond2 de-conditioning, never GRH
removal.

## 0. Gate: P1–P6 UNRATIFIED (blocking)

P1–P6 in `swarm110_poitou_tier0.md` are **recommendations, unratified**
as of this draft (swarm112_delta_next grep 2026-12-21: no ratification
line in swarm11* or STATUS). This draft is written *conditional* on the
recommended decisions so transcription is mechanical once ratified; it
does not ratify them, and quoting any field below without
"per unratified P<n>" over-claims. Parent ratify/override per item is
the blocking artefact; overrides reprice as follows, and must land
before the `.lean` file is written, not during:

| Item | Recommended (assumed below) | If overridden, redesign |
|---|---|---|
| P1 | separate `PoitouLinkage`, frozen `PoitouBDDFHyp` untouched | whole shape; swarm98/99 line refs stale |
| P2 | LNK-D2 `cert.B = B` required field | D2 deleted only by recorded decision; cert/B tie lost |
| P3 | `cert.d = 2^(B+1)`, chosen degree-exactly-`d` subextension `L` | D3/D4, all `d` rows, pole term, margins re-derived |
| P4 | `Sfin : Finset Nat` rational primes; `ClS` S-quotient; ordinary (not narrow); `cComp=0`; Nat form | D1, ClS/classOf pinning, Sfin rows, deltaClass equation |
| P5 | `w.p = Ideal.absNorm 𝔭`; principal `(α)=𝔭`, `α ∈ 𝒪_K`; sPaired `(β)*q=𝔭`, `[q] ∈ H_known` | W1/W3/W4/W6 and bridge L1 coefficient |
| P6 | route (b) plateau autocorrelation `f_analytic`; `fStepRat` lower-bound device only | F1–F4, L4/R2/R3(ii) become citations or new dominations |

Journal provenance also still partial (Tier 0 step 2: pp.1185–1187 spot
check matches preprint; eq.(3)/(16)/(21) journal forms UNVERIFIED);
the header template in §2 carries that line until step 2 closes.

## 1. Deliverable shape (when gate clears)

One new file `drafts/PoitouLinkage.lean`, statement-only, ~200–280
lines, minimal imports (only what statements need, never wholesale
Mathlib), no edit to frozen `PoitouBDDFCert.lean`, same-pass
header-only fix to `bddf_poitou_lemma.lean` (§7). Contents in order:
header (§2), auxiliary owed-predicate specs (§3.1), `PoitouLinkage`
structure (§3.2, field list §4), bridge lemma statement (§5),
per-field literal rows (§6). Explicitly not in the file: concrete
certs or `checkBDDFMargin cert = true` proofs (step 12), witness
instantiation (11), quotient/class-field proofs (6–7), R/L bridge
proofs (8–9), any label flip (14), any definition of `SClassGroup`
(step 6 — the main cost-blowup risk; abstract `ClS` instead, §3.2).

Already supplied by `checkBDDFMargin cert = true`, **do not
re-hypothesise as fields**: `0 < M`, `0 < R0 M g`, `0 < d`,
`0 < h_num`, `0 < h_den`, `0 < logDK_den`, `1 ≤ logTerms`, every
witness passes `checkWitnessValid` (`2 ≤ p`, `1 ≤ m`, `1 ≤ mult`,
norm equation), and the strict margin inequality itself. The checker
does not give `0 < n`, `r1 ≤ n`, primality of `w.p`, or any relation
to `K` — those are linkage (§4) or explicitly owed.

## 2. Header template (acceptance item, not style)

~15 lines, must contain verbatim-in-substance:

- Tier declaration: Tier 1 statement layer; named theory fields listed
  by name (M1 explicit formula, F-domination, F-pole identity, and any
  L5/R4 field not proved in-file — §4 class (c)); not LTS-submittable
  as-is; Tier-1-as-submission-basis is a Jason decision (D4), not an
  agent assumption.
- WEAK-only ceiling: conclusion shape is `deltaClass ≤ B` only.
- P1–P6 citation: "per swarm110_poitou_tier0, ratified <date>" — the
  date slot stays visibly unfilled until ratification exists; a file
  emitted with the slot filled by assumption fails review.
- Journal provenance: preprint + pp.1185–1187 spot check, journal
  eq.(3)/(16)/(21) UNVERIFIED, until Tier 0 step 2 closes.
- Labels: `delta_paid=0 poitou_owed=1` restated in header; no field in
  the file flips any label.

## 3. Structure design

### 3.1 Auxiliary owed predicates (named, unfolding specified here)

Each is a named `Prop`-valued definition to be written in the file
with exactly the unfolding below (statement only; no proof owed at
this step), or — where the unfolding needs Tier 2 machinery — a named
parameter predicate with the unfolding recorded as `-- owed: step <n>`
and listed in the header. An auxiliary predicate whose unfolding is
neither written nor specified here is an opaque-Prop smuggle (§5.2).

- `SplitsCompletely (L K) (𝔭 : Ideal 𝒪_K) : Prop` — owed unfolding
  (step 7): every prime of `𝒪_L` above `𝔭` has ramification index 1
  and residue degree 1 (equivalently the stated Frobenius-trivial
  form, quoted verbatim from the explicit-formula candidate at M1
  matching time; swarm99 LNK-D5). Until step 7, parameter predicate.
- `IsElemAb2Extension (L K) : Prop` — Galois, Galois group elementary
  abelian 2-group (every element order ≤ 2, abelian), unramified at
  all finite and infinite places. Unramified/splitting-at-real-places
  sub-predicates named separately so step 7 can discharge piecewise.
- `WitnessData (K) (w : BDDFWitness) : Type` — data bundle (§3.3):
  the `w.mult` prime ideals, kind identity per ideal, `q`-class
  membership. Data, not Prop, so D3/D5 splitting refers to *the same*
  ideals W1/W3/W4 describe (coherence, §3.3).
- Analytic quantities `P` (prime sum) and `A` (analytic ceiling) as
  **defined terms with pinned shapes** (§5.1), never free parameters:
  `P` = sum over prime ideals/prime powers of the candidate summand
  (coefficient shape per W6); `A = log|D_K| - n*(gamma + log 4pi) - 1
  + ∫(1 - f_analytic) H + 4 * ∫f_analytic / d`,
  `H x = n / sinh x + r1 / (1 + cosh x)` (swarm99 §3; constants
  replaced verbatim if the candidate's differ, difference
  margin-charged). If defining `P`/`A` in-file needs integral/sum
  machinery beyond statement budget, they enter as parameters **plus**
  pinning fields equating them to the shapes above once the owed
  definitions land — and the bridge lemma is then explicitly Tier 1
  with `P`/`A` pinning in the header theory list. Free `P`/`A` with
  only L5/M1/R4 inequalities is banned (§5.2: choose `P = A =
  certWeightLower`, conclusion for free).

### 3.2 Main structure (pseudocode, uncompiled)

```lean
-- SPEC ONLY. Names/spellings provisional; P1-P6 unratified.
structure PoitouLinkage (K : Type*) [Field K] [NumberField K]
    (B : ℕ) (cert : BDDFCertData) (deltaClass : ℕ)
    (ClS : Type*) [AddCommGroup ClS]          -- abstract, step 6 def owed
    (Sfin : Finset ℕ)                          -- rational primes, per P4
    (classOf : Ideal 𝒪_K → ClS)               -- abstract, pinned by D1/K3 fields
    (Hknown : AddSubgroup ClS)
    (fAnalytic : ℝ → ℝ) where                  -- pinned by F-fields, per P6
  -- fields §4: K1..K3, D1..D5, R1..R2, W1..W6 (via witnessData), F1..F4
  witnessData : ∀ w ∈ cert.witnesses, WitnessData K w  -- W1/W3/W4/W5 data
  -- M1/M2 middle + L5/R4 assembly: §5, separate named fields, class (c)
```

Design notes:

- `deltaClass` is a parameter tied by equality field D1
  (`deltaClass = finrank (ZMod 2) (twoTorsion ClS)`), **not** defined
  as that finrank and not tied by `≤`: the `≤ cComp + B` form
  (swarm95 §1, P4) is the bridge conclusion, and putting it in D1
  would be conclusion-shaped (§5.2). With `cComp = 0` rows (§6) the
  conclusion `deltaClass ≤ B` is exactly `finrank … ≤ B`.
- `ClS`, `classOf`, `Hknown`, `Sfin`, `fAnalytic` are abstract
  parameters, each with a pinning field (§4) identifying it with the
  intended object (S-class quotient of `K` w.r.t. `Sfin`, quotient
  class map, S-prime-generated subgroup, model's bad primes, plateau
  autocorrelation of `(cert.M, cert.g, cert.stepH)`). An unpinned
  abstract parameter is a vacuity hole: trivial `ClS`/`classOf` makes
  D1/W4 vacuous, huge `fAnalytic` makes F-domination vacuous. Pinning
  fields are class (a)/(b) in §4 and their discharge is step 6
  (quotient) / step 8–9 (kernel) — until then the structure is
  honestly Tier 1 and cannot be instantiated as mathematics, only
  compiled as a statement. That is the intended step-4 state.
- `twoTorsion ClS` spelling is a known risk (swarm112_delta_next risk
  (i)): if it needs a new definition, abstract it as a parameterised
  submodule field rather than building theory in this file.
- Structure is data-carrying (not `: Prop`) solely because of
  `witnessData`; all other fields are Props. If parent prefers the
  swarm99 `: Prop` shape, the equivalent is one bundled conditional
  existential field (§3.3 alternative) — record the choice at
  ratification; do not mix both.

### 3.3 Coherence requirements (the two bundling traps)

1. **Same ideals.** W1 (ideal), W3/W4 (kind identity), W5 (mult /
   disjointness), W2/D5 (splitting in `L`) must all refer to the same
   prime ideals. Separate `∀ w, ∃ 𝔭, …` fields per W-item allow a
   different `𝔭` per field and prove nothing jointly. Hence
   `witnessData` carries, per `w ∈ cert.witnesses`: a finset of
   `w.mult` distinct prime ideals of `𝒪_K`, each `absNorm = w.p`
   (W1, per P5), each with kind identity — principal: `α ∈ 𝒪_K`,
   `Ideal.span {α} = 𝔭`; sPaired `qN`: `β ∈ 𝒪_K`, integral ideal
   `q`, `absNorm q = qN`, `(β) * q = 𝔭`, `classOf q ∈ Hknown`
   (W3/W4) — and W5 is the cross-entry disjointness field over the
   whole list (no `(𝔭, m)` summand represented twice, via `mult` or
   duplicate entry; `certWeightLower` counts list entries exactly as
   written). Note W1 is per-ideal-at-`mult`-scale, not one `𝔭` per
   witness, whenever `mult > 1`.
2. **Same `L`.** `L` exists only under `B < deltaClass` (D3), so it
   cannot be a structure parameter (instantiation would demand `L`
   even when `deltaClass ≤ B`). D3+D5 are one conditional field:
   `B < deltaClass → ∃ L, [field/algebra data] ∧ IsElemAb2Extension L K
   ∧ finrank K L = cert.d ∧ (∀ p ∈ Sfin, every prime above p splits)
   ∧ (real places split) ∧ ∀ w hw, ∀ 𝔭 ∈ (witnessData w hw).ideals,
   SplitsCompletely L 𝔭`. Splitting strength quoted verbatim from
   candidate (complete split vs Frobenius trivial vs S-split,
   swarm99 LNK-D5) and matched at M1. Alternative if `: Prop` shape
   chosen: fold `witnessData` existentials into this same field —
   larger, still coherent; separate existentials are not an option.

## 4. Field list (complete; 0 silently dropped)

Classes: (a) equality/identification, (b) existential math data,
(c) named theory/owed inequality — class (c) fields are listed in the
header (§2) and each carries `-- owed: step <n>` in-file. "Owed step"
= swarm110_poitou_lean_consumption numbering. Every swarm99 §2 LNK
field appears by name; merges are the two in §3.3, stated there.

| Field | Statement sketch | Class | P | Owed |
|---|---|---|---|---|
| K1 | `cert.n = Module.finrank ℚ K` | (a) | — | 5 (row) / 6 |
| K2 | `cert.r1 = NumberField.nrRealPlaces K ∧ cert.r1 = 1`; derived `r2 = (n-r1)/2`, `n = r1 + 2*r2` stated, not hard-coded `r1=0`/`r2=0` | (a) | — | 5/6 |
| K3 | `K` is the intended `K_t` (same model/embedding as witness + discriminant data); `ClS`/`classOf` are its S-quotient/class map w.r.t. `Sfin`; `Sfin` = model's bad rational primes, `2 ∈ Sfin`, `3 ∈ Sfin` | (a) | P4 | 6 |
| D1 | `deltaClass = finrank (ZMod 2) (twoTorsion ClS)` (equality only, §3.2); `Hknown` generated by S-prime classes (rows: nothing else, `cComp=0` as definition) | (a) | P4 | 6 |
| D2 | `cert.B = B` | (a) | P2 | 12 (emit) |
| D3+D5 | conditional chosen-`L` bundle, §3.3(2): elem-ab-2, unramified finite+infinite, splits `Sfin` primes, real places, all witness ideals, `finrank K L = cert.d` | (b) | P3/P4 | 7 (+11 split) |
| D4 | `cert.d = 2^(B+1)` exactly | (a) | P3 | 5 (row) |
| R1 | `Real.log |D_K| ≤ (cert.logDKUpper : ℝ)`, `D_K` absolute discriminant of same `K` as K3, Mathlib notion named in-file | (c) | — | 9 |
| R2 | normalisation pin: natural log, `log|D_K|` not `log rd_K`; conversion shown explicitly in discharge audit (factor-`n` slip > t12 margin) | (a) | — | 9 |
| W1 | in `witnessData`: `w.mult` prime ideals, each `Ideal.absNorm 𝔭 = w.p` (ideal norm, not rational prime below) | (b) | P5 | 11 |
| W2 | splitting of those ideals in the D3 `L` (inside D3+D5 bundle; strength verbatim from candidate) | (b) | P5 | 7/11 |
| W3 | principal: `α ∈ 𝒪_K`, `(α) = 𝔭` per ideal (checker `alphaNorm = p` alone never quoted as split) | (b) | P5 | 11 |
| W4 | sPaired `qN`: `β ∈ 𝒪_K`, integral `q`, `absNorm q = qN`, `(β) * q = 𝔭`, `classOf q ∈ Hknown` named field, not prose | (b) | P5 | 11 |
| W5 | `mult` = distinct ideals represented; entries disjoint across list; no double count vs fold-sum | (b) | P5 | 11 |
| W6 | `w.m` is explicit-formula exponent: summand function of `m * log (absNorm 𝔭)`, `absNorm 𝔭 ^ m`, coefficient `4 * mult * log p / (p^m + 1)` shape; differing candidate weight ⇒ named comparison lemma (bridge L1), not a remark | (a)/(c) | P5 | 10/11 |
| F1 | `h := (cert.stepH : ℝ) > 0` from checker positivity; `fRat M g 0 = 1`, `0 ≤ fRat … ≤ 1`, `R0 M g > 0` cited from in-tree lemmas, not re-assumed | (a) | P6 | 8 |
| F2 | `fAnalytic` is plateau autocorrelation of same `(cert.M, cert.g, cert.stepH)`: continuous plateau `G`, `f x = ∫G(t)G(t+x)dt / ∫G²`, `f 0 = 1`, `f ≥ 0`, `f̂ ≥ 0`, C1 piecewise-quadratic; support/normalisation pinned | (a)/(b) | P6 | 8 |
| F3 | regularity/positivity actually owned (C1, `min f̂ ≥ 0`; strip positivity **not** owned) matched against candidate hypotheses; C2/strip hypotheses kill unless smoothing priced | (a) | P6 | 3 done*/10 |
| F4 | substitution pin: if candidate stated for `F x = f x / cosh (x/2)`, every bridge term converted; no mixed normalisations | (a) | P6 | 10 |
| F-dom | domination owed: `max 0 (min fLo fHi) ≤ fAnalytic (w.m * log w.p)` per witness, `fLo/fHi = fStepRat … (m*logLB/UB)` (bridge L4; needs L3 log soundness + coeff ≥ 0) | (c) | P6 | 8/9 |
| F-pole | pole identity owed: `4 * ∫fAnalytic / cert.d = (poleTerm cert.M cert.g cert.stepH cert.d : ℝ)`; equality vs bound stated; candidate pole coefficient (`4/d` vs `2/d` vs `1/d`) verbatim | (c) | P6 | 8/9 |
| M1 | explicit formula `P ≤ A` at `(K, L, fAnalytic)`, hypotheses matched field-by-field (signature, F3, D5/W2, zeta/Gamma normalisation named); any extra candidate hypothesis = new field by amendment | (c) | P6 | 10i/10ii |
| M2 | `P` in M1 is same `P` as L5 (same summands, `fAnalytic`, `L`); rational-prime/`L`/quotient sum ⇒ named identification lemma | (a)/(c) | — | 10 |
| L5 | `(certWeightLower cert : ℝ) ≤ P` from L1–L4 + W5 (foldl = sum lemma owed; casts explicit; dropped terms ≥ 0 per L2 or margin-charged) | (c) | P5/P6 | 8/9/11 |
| R4 | `(A : ℝ) ≤ (poitouCeilingUpper cert : ℝ)` from R1 + F-pole (R2) + archimedean R3 (Hughes bound for `fAnalytic`, moment constants, constant-term sign — sub-obligations swarm99 §3.3) | (c) | P6 | 8/9 |

*F3: Tier 0 step 3 f-regularity banked (route (b), C1, weighted-BV)
modulo journal eq.(3) wording (swarm112_delta_next); F3 field states
what is owned, discharge cites that sheet, journal closure still owed.

Count: LNK K1–K3, D1–D5, R1–R2, W1–W6, F1–F4 = 20 (D3+D5 and W1–W5
bundled per §3.3, names retained in comments) + F-dom/F-pole
(delta_next F-group) + M1/M2/L5/R4 (bridge middle/assembly, §5) = 26
named obligations. Field-count acceptance: reviewer ticks each row
present-by-name or merged-with-comment; 0 dropped.

## 5. Bridge lemma + non-circularity

### 5.1 Statement (hypothesis-argument form is the honest shape)

```lean
-- SPEC ONLY.
theorem delta_class_le_of_linkage
    (link : PoitouLinkage K B cert deltaClass ClS Sfin classOf Hknown fAnalytic)
    (hC : checkBDDFMargin cert = true) : deltaClass ≤ B
```

Proof, when written, is projection only: by contradiction
`B < deltaClass`; D3+D5 supplies `L`; L5 + M1 + R4 give
`(certWeightLower cert : ℝ) ≤ (poitouCeilingUpper cert : ℝ)`, cast
back to `ℚ`; checker gives strict `>`; contradiction — equivalently
assemble `PoitouBDDFHyp K B cert deltaClass` and apply existing
`delta_class_le_of_bddf_cert`. No `sorry` either way: every unproved
ingredient is a named field above, so the lemma itself is proved by
projection at statement time or not stated as a theorem at all
(statement with M1/L5/R4 as explicit hypothesis arguments is the
fallback shape). The middle hypothesis, if argument-shaped, must be
`P ≤ A` with `P`/`A` pinned per §3.1 — never the assembled
`certWeightLower ≤ poitouCeilingUpper`.

### 5.2 Non-circularity audit (swarm95 §6.3, swarm99 §3 R4)

Banned shapes — any one present fails review, however named:

1. A field/hypothesis that is, or unfolds to,
   `certWeightLower cert ≤ poitouCeilingUpper cert`,
   `deltaClass ≤ B`, `B < deltaClass → checkBDDFMargin cert = true →
   certWeightLower cert ≤ poitouCeilingUpper cert` (= `PoitouBDDFHyp`
   itself), or `margin > 0 → delta_class ≤ B`.
2. Free analytic parameters: `P`, `A`, `fAnalytic`, `ClS`, `classOf`
   without their §4 pinning fields (vacuity = circularity in effect:
   trivial/huge choices satisfy the inequalities for free).
3. D1 stated with `≤ cComp + B`, or `deltaClass` defined so the
   conclusion is definitional.
4. Use of the checker margin inequality anywhere in L1–R3 discharge;
   checker content usable only as §1 positivity/witness-validity.
   The bridge proves the `≤` contradicting the checker's strict `>`.
5. Opaque auxiliary predicates (§3.1) or unnamed `Prop` fields
   smuggling step 6/7/11/12 content; every owed proof is a named
   field with `-- owed: step <n>`.

Why the §4 list passes: class (a) fields are identifications between
independently-defined quantities; class (b) fields assert existence
of mathematical objects (`L`, `𝔭`, `α`/`β`/`q`) with properties that
do not mention `certWeightLower`/`poitouCeilingUpper`/`deltaClass ≤
B`; class (c) fields are inequalities between pinned analytic
quantities (`P`, `A`, `log|D_K|`, `∫fAnalytic`, endpoint values of
`fAnalytic`) and certified quantities, each strictly weaker than the
assembled conclusion and each independently falsifiable (wrong `d`,
wrong pole coefficient, negative dropped terms, `fStepRat` above
`fAnalytic` all kill a named field, charged against t12 margin
+2.183851 per swarm99 §4). M1 is the single explicit-formula theory
field, stated with all terms (swarm95 §6.3), Tier-labelled in header.

## 6. Per-field literal rows (step 5 folded in)

Four records, transcription not choice. `n = 2t-1`, `r1 = 1`,
`d = 2^(B+1)`, `cComp = 0`, `Hknown` = S-prime classes only (trivial
computed clgp, as definition not hypothesis). Margin column is
provenance comment only (scorer RESULT/EXIT/run id from swarm108 to
be quoted in-file; not reproduced from memory here).

| Row | n | r1 | B | d | cComp | Margin (comment) | Sfin |
|---|---|---|---|---|---|---|---|
| t10 | 19 | 1 | 5 | 64 | 0 | +9.544615 excl-S | parameter, owed transcribe |
| t11 | 21 | 1 | 4 | 32 | 0 | +3.777349 excl-S | parameter, owed transcribe |
| t12 | 23 | 1 | 2 | 8 | 0 | +2.183851 incl-S_lb (tightest, acceptance row) | parameter; must contain 1677323 counted once via W_S |
| C13 | 25 | 1 | 8 | 512 | 0 | +8.647360 excl-S | parameter, owed transcribe |

Rules: `Sfin` as `Finset Nat` literal only where the literal is
already on record; otherwise named parameter +
`-- owed: transcribe from model bad primes`, never a guessed literal.
Shard exclusion set {2, 3, 131, 1093} is not `Sfin`. t14 row excluded
(shards unbanked; excl-S −0.0706, incl-S accounting required first).
Rows carry no `checkBDDFMargin = true` claim (step 12) and no witness
data (step 11). All margins > 1, so a=0 real-split fallback survives
numerically at all four (step 6 pricing note, not a field).

## 7. Same-pass stale-header fix (spec; not applied by this draft)

In `bddf_poitou_lemma.lean`, header comment only, no statement change,
when step 4 is staffed: BDF08 GRH label per-theorem (not blanket
"BDF08 itself is GRH-conditional" — Thm 5.1 unconditional route vs
small-generators conditionality distinguished), `c0 = r1` pin stated
(per swarm112_delta_next; verify against primary pin before applying,
do not transcribe from this draft alone), eq.(18)-not-(19) citation.
Reviewer greps docstring claims against the §4 field list — this lane
has repeatedly over-claimed in docstrings (`PoitouBDDFHyp` body links
neither `K` nor `deltaClass`).

## 8. Imports / spelling risks (for the emitting lane)

Minimal, each justified by a §4 field: cert file itself
(`BDDFCertData` etc.), number-field basics (`nrRealPlaces`, finrank),
ideal `absNorm`, `Real.log`, integral notation only if F-pole/M1
stated with `∫` in-file (else pinning-field form, §3.1). Known drift
risks priced as fix-forward in the emitting lane: `nrRealPlaces`,
`Ideal.absNorm`, `twoTorsion` (§3.2 fallback), `𝒪_K` notation,
discriminant notion name (R1). Kill criterion: any spelling needing
new theory ⇒ abstract as parameterised field + header listing, never
build theory inside the statement file.

## 9. Acceptance (all conjunctive, else step not done)

From swarm112_delta_next, unchanged: P1–P6 ratification line exists
before emission; one serialized local Lean check of the new file
(+ header-fixed lemma file), `EXIT:0`, RESULT quoted, no GHA heavy
slot; `#print axioms` on bridge lemma standard only, no `sorryAx`;
greps clean (`sorry`, `native_decide`, wholesale Mathlib import,
opaque conclusion-shaped field by manual read against §5.2);
field-count check against §4 (26 named obligations, 0 dropped);
labels unchanged same turn (`delta_paid=0 poitou_owed=1` restated
wherever announced; STATUS/plan fold names file + RESULT/EXIT, claims
no payment). Price (estimate): ~3 light lanes + 1 serialized check,
zero GHA/CAS/Jason cap decision. This draft discharges none of it —
it is the pre-ratification design only; next artefact is the
ratification line, then the `.lean` file.

RESULT swarm112_poitou_linkage_draft spec_only=1 lean_emitted=0 P1-P6=UNRATIFIED_blocking_gate fields=26_named_LNK_K1-K3_D1-D5_R1-R2_W1-W6_F1-F4_plus_Fdom_Fpole_M1_M2_L5_R4 classes=a_identification_b_existence_c_named_theory coherence=witnessData_data_bundle_same_ideals_D3D5_conditional_same_L noncircularity=swarm95_6.3_banned_shapes_5_P_A_f_ClS_classOf_pinned_never_free bridge=projection_only_no_sorry rows=t10_n19_B5_d64,t11_n21_B4_d32,t12_n23_B2_d8_1677323,C13_n25_B8_d512_Sfin_parameter_owed_transcribe delta_paid=0 poitou_owed=1
EXIT:0

## Friction footer

- Trouble: the cheapest delta step remains gated on the one artefact
  no swarm lane can produce (P1–P6 ratification), and design drafts
  like this one risk becoming the fourth Poitou pricing/audit sheet
  swarm112_delta_next banned. Mitigation in this draft: it is
  transcription-ready field-by-field (not another pricing sheet) and
  §0/§9 name ratification as blocking with slot-level prominence.
  Rule stands: no further Poitou design/pricing sheet before the
  ratification line; next delta artefact is that line, then
  `PoitouLinkage.lean` with quoted RESULT/EXIT.
- Trouble: swarm99's `: Prop` structure sketch and per-W-item
  existential fields are incoherent as written (different `𝔭` per
  field; `L` unparameterisable), and delta_next's "middle inequality
  as hypothesis argument" is circular if the middle is the assembled
  `certWeightLower ≤ poitouCeilingUpper`. Rule: emitting lane follows
  §3.3 bundling + §5.2 banned shapes; reviewer checks coherence and
  pinning, not just field names.
- Measure: ratification line landed (date filled in §2 header slot),
  then statement file passes §9 conjunctively with 0 §5.2 findings;
  until then `delta_paid=0 poitou_owed=1` and this draft pays nothing.
