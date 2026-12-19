# Wave 12 — PT interface supply C13/C19: finite certs vs standard theorems

Date: 2026-12-19. R1.H2.R1.H2 only. **No Lean run, no commit/push.**
Companion shape draft: `drafts/h2_wave12_pt_supply.lean.txt`
(minimal imports, no `sorry`, unchecked — staging/risks in its footer).

Sources read: PT supplier checklist (footer of
`drafts/h2_pt_detector_cert.lean.txt`, EXIT:0 wave6), vanishes cert
(`drafts/h2_c13_c19_vanishes_cert.lean.txt`, EXIT:0 wave5), OBLIGATIONS
rows 30–32, assembly v14 wiring (`C13CertV14`/`C19CertV14`, `ptInputs` +
bridge `ann_mod_four_of_pt` + mode-B lift), detector notes
`h2_c13_pt_detector.md` (β=fu7), `h2_c19_pt_star.md` + audit PASS
(β=fu1), kerpsi notes (fake bases, bad primes, signatures).

## 0. Verdict in one paragraph

Of the 7 PT props per curve, **none is a pure `decide` and none is pure
textbook**: three are *finite-instance* props whose content is a bounded
table (test_admissible: 12/19 instances; pairing_eq: 144/342 matrix
entries; fake_subset: 3/6 generators) plus a named glue theorem
(bilinearity / group closure / unit-ness); three are *standard-theorem*
props quantified over all of Sel (product_formula = Hilbert reciprocity;
odd_vanishes = tame formula + Selmer local conditions; inf_vanishes =
sign argument), where finite data only pin the hypotheses; one
(phiSel_eq) is Coleman identification — finite values table already in
the cert, linearity/identification is Wall-2 formalisation, same family
as vanishes V1/V2 and the v14 bridge. Supplying the finite tables does
not discharge the standard/descent fields, and redefining data
(`phiSel := phiMat ∘ loc`, `admissible := ⊤`, degenerate `Sel`) only
moves content into the bridge — see §2 pinning warning. Mode B / GRH
labels untouched throughout; PT supply is mode-A only.

## 1. Classification table

Classes: **F1** decide-now table identity; **F2** finite data +
polynomial arithmetic in `K = ℚ[z]/(g)` (inverse/norm/product certs);
**F3** finite data + local-algebra formalisation (vec2, residue-field
Legendre, tame symbols at prime ideals); **S** standard theorem
(∀-quantified, textbook, not in Mathlib per drafts); **D**
descent/Coleman identification (formalisation wall).

| # | prop (checklist) | class | finite part | standard/descent part |
|---|---|---|---|---|
| 1 | `test_admissible` (2) | **F2/F3** | 12 (C13) / 19 (C19) named tests: unit-ness (norm ±1, integrality), C13 `b269 = 0` table | definition of `admissible` must be the intended one (unit, +`b269=0` C13); no ∀ content |
| 2 | `product_formula` (3) | **S** | none (120 random-pair checks in detector scripts are validation, not proof) | Hilbert reciprocity in K, ∀α∈Sel, ∀β∈Test; only β=test j needed, still ∀α |
| 3 | `odd_vanishes` (4) | **S+D**, F3 hypotheses | β unit (+C13 `b269(β)=0`, coords269 table); bad-prime lists | tame-symbol formula (S); α local conditions: good p unramified, bad p `L_p ⊆ U_p`, C13 `L_269 = span[1,0,0,0]` (D: descent definition + local audit) |
| 4 | `inf_vanishes` (5) | **S**, F1/F3 hypotheses | deg 25/37 odd (F1); signature (1,12)/(1,18) — one real place (F3: Sturm/root-count cert) | `Nα` a square (descent def, D) ⇒ α>0 at real place (S, elementary); β/admissible unused |
| 5 | `pairing_eq` (6) | **F3 + S glue** | entries `A j i = (L2_i, test_j)_2`: 12×12 rank 9 (C13), 19×18 rank 12 (C19); H matrix 27×27 / 39×39, vec2 rows, direct β certs already in cert | Hilbert bilinearity + `loc` = L2 coords of α₂ (S/D glue): ∀α reduces to entries only via linearity in first argument |
| 6 | `phiSel_eq` (1) | **D**, F1 values | `phiMat` columns Φ(L2_j) table + `phi_inv_id` decide — already supplied | Φ linear + Coleman identification of values (D, Wall 2; same family as V1/V2/bridge) |
| 7 | `fake_subset` (7) | **F2/F3 + D glue** | r=3/6 explicit generators (below), norm-square certs, vec2 = F rows, local coords | generators ∈ Sel (D: needs `F ⊆ Sel`, i.e. equality direction `U_p ⊆ L_p`-type input, cf. §3.7); ∀c from generators via Sel group closure + phiSel additivity (S/D glue) |

Already discharged, counted 0 (v14): `cert_id : 1 = FᵀS + TA` and
`phi_inv_id`, both kernel `decide`, EXIT:0 wave6. Also in cert:
A/F/S/T/phiMat/phiInv/λ₀/test names/test vec2/C13 b269 table/β data +
direct tame certs (odd exponent sum = 1, decide).

## 2. Pinning warning (read before supplying anything)

The 7 props are interface-relative. In v14, `ptSel`/`ptTest`/`loc`/
`phiSel` are tied to the true Selmer/Coleman objects **only** through
the bridge field `ann_mod_four_of_pt`. A degenerate instantiation
(e.g. `Sel` = fake combos only, `phiSel := phiMat ∘ loc`,
`admissible := ⊤`, `Test := Fin m`) satisfies all 7 props cheaply and
makes the bridge exactly bare (V3a) — no progress, and quoting the 7
as supplied would overclaim exactly as quoting v14's literal 3 fields
would (OBLIGATIONS row 32). Even with honest `Sel`, the props pin
`loc` only modulo `ker A` = F-span (pairing_eq sees `A ∘ loc`;
`phiSel_eq` then pins `phiSel` modulo Φ(F)) — the slack is harmless
for Φ(Sel)=Φ(F) but means semantics cannot be recovered from the
props alone.

**Supply rule:** fix the intended instantiation first, in writing, per
curve: `Sel` = 2-Selmer classes (descent subtype: `Nα ∈ ℚ*²`,
α_p ∈ L_p), `Test` = named global classes in K*/K*², `loc α` = L2
coords of α₂, `phiSel α` = Φ(α) with the *same* Φ as the bridge's
`Φ(δD) = ℓ(D)/2 mod 2`, `expTwo/Odd/Inf` = Hilbert exponents at
2 / odd summed / ∞, `admissible β` = β unit (C13: and `b269(β)=0`).
The companion `.lean.txt` encodes this as `PTSupply` with fields
grouped FINITE / STANDARD / COLEMAN and a builder `toPTInputs`;
the builder is bookkeeping, not discharge. Recommended future
tightening (v15, not done here): add realization fields
(`δ : J → ptSel`, `phiSel (δ D) = ℓ(D)/2 mod 2`-shape) merging
bridge + phiSel_eq so the tie is structural, not prose.

## 3. Per-prop supply shapes

### 3.1 test_admissible — finite (F2/F3), checklist (2)

Instances: C13 tests `-1, fu1, fu2, fu3, fu7, fu8, fu9, fu10, fu12,
fu4*fu5, fu4*fu6, fu4*fu11` (b269=0 unit space B₀ basis; fu4/5/6/11
have coords269 `[0,1,0,1]`, products `[0,0,0,0]` — finite xor);
C19 tests `-1, fu1..fu18` (every unit admissible, no 269-type prime).
Norms: C13 fu1..fu12 = `-1,-1,-1,-1,1,-1,1,-1,-1,-1,1,-1`
(kerpsi §3; test norms in `.lean.txt` table, products multiplied out);
C19 fu1..fu18 = `1,-1,-1,1,-1,-1,-1,1,-1,-1,1,1,-1,-1,1,-1,-1,1`
(audit §2), N(-1) = -1 both (odd degree).
Cert shape per test: coeff list in ℚ[z]/(g) + inverse coeff list with
`β·β⁻¹ = 1 mod g` (polynomial identity, F2) + integrality witness
(integral-basis coords; C19 fu1 special: π²=z³⁸/4, β=-(z+3)π-z-1,
audit §1 exact; C13 fu7 coeffs denom 269/538, integral-basis
denominator 1 per detector note) — or norm = ±1 via resultant
identity. C13 additionally `b269(β)=0`: Legendre symbol in residue
field at the (e,f)=(1,2) prime above 269 (F_{269²}); finite
computation, but formalising the residue-field identification is F3.
**Owed data:** coeff lifts for all tests except β (fu7 C13 / fu1 C19
already in cert `BetaData`); lifts live in selmer/saturation
transcripts outside the branch (`c19_saturation_units.txt` etc.) —
transcribe + inverse certs. No unit-group completeness needed:
subset of units suffices (both detector notes §6).

### 3.2 product_formula — standard (S), checklist (3)

Hilbert reciprocity `∏_v (α,β)_v = 1` in K, exponents summed over odd
places. ∀α∈Sel, ∀β∈Test as stated; consumed only at β=test j
(`orth` in cert). No finite cert exists: the scripts' 120 seeded
random pairs (0 failures, both curves) validate the H/tame
implementation, they do not prove reciprocity. Supply = keep as
labelled field with textbook statement (companion `std_reciprocity`),
or formalise class-field theory — out of scope. Note the H-matrix
construction itself *uses* reciprocity on a global basis
(detector §2 / star §3): pairing_eq data and product_formula are not
independent inputs; do not double-count H validation as reciprocity
evidence.

### 3.3 odd_vanishes — standard + descent (S+D), checklist (4)

Proof skeleton (detector §5 / star §1 / audit §3): β unit ⇒ at odd 𝔭,
tame symbol `(α,β)_𝔭 = +1` provided α is a unit class at 𝔭. α unit
class at good odd p = unramified Selmer condition (definition);
at bad odd p needs only the **inclusion** `L_p ⊆ U_p` (audit §3
remark — equality is stronger than load-bearing here). Bad odd
primes: C13 `538073, 1167482317, 3456875449, 140841385373621`
(disc_K = 2²⁴·product; (e,f) lists kerpsi §2) plus special 269:
`L_269 = span[1,0,0,0]` in (v₁,b₁,v₂,b₂) coords, α coords
`[0,0,0,0]`/`[1,0,0,0]`, β unit with `b₁(β)=0` ⇒ tame +1 at both
primes above 269 ((1,2),(1,23)). C19 bad odd:
`433, 467, 22259, 393611657377,
362510470041896853815854444840444253302767198698173`
(disc_K = 2³⁶·product; L_p=U_p ×5 in selmer transcript).
Finite part: β data from §3.1 + bad-prime/(e,f) tables (in
`.lean.txt`). Non-finite part: tame formula (S) and the local
conditions themselves (D — L_p defined from Jacobian local points;
local-audit transcripts are evidence, formalising L_p is descent
formalisation, not a table). Supply shape: `std_tame_local` field
exactly as interface, with hypotheses pinned per §2; splitting it
further (tame formula vs L_p⊆U_p vs b269) only helps once a local
algebra layer exists to state the pieces in.

### 3.4 inf_vanishes — standard (S), finite hypotheses, checklist (5)

`Nα` a rational square (descent definition) + signature (1,12) C13 /
(1,18) C19 (one real place; complex pairs contribute >0 to Nα) ⇒
α > 0 at the real place ⇒ `(α,β)_∞ = +1` for **every** β.
Admissible hypothesis is unused — companion shape `std_sign_inf`
drops it, builder re-adds it. Finite certs: degree 25/37 odd (F1);
exactly one real root of g (F3: Sturm sequence sign table, decide-able
once stated; PARI `polsturm(g)=1` C19 audit §2, signature C13 kerpsi
§1). No β sign condition needed (contrast direct β certs, where
β>0 *is* used: Nβ=1 both curves). Cheapest of the S props to
formalise eventually; still needs real-place/sign infrastructure
absent from the interface.

### 3.5 pairing_eq — finite entries + bilinearity glue (F3+S), checklist (6)

Content: `expTwo α (test j) = (A *ᵥ loc α) j` ∀α, j. Via Hilbert
bilinearity in the first argument + `loc α` = L2 combo of α₂, this
reduces to the m·g entries `A j i = (L2_i, test_j)_2` (144 C13 /
342 C19; A already transcribed in cert, rank 9/12, `A·Fᵀ=0` decide).
Two cert routes for entries, both finite-data:
(i) **H-route** (scripts' route): vec2 iso K₂*/sq ≅ 𝔽₂²⁷ (C13,
levels 0,1,3,…,49,50; π=z¹³/2) / 𝔽₂³⁹ (C19, levels 0,1,3,…,73,74;
π=z¹⁹/2), H = pairing matrix on vec2 coords built by reciprocity
from a global basis (C13: -1,fu1..12,π,a_{3,1..9},a_{7,1},a_{11,1},
a_{13,1},a_{17,1}; C19: -1,fu1..18,π + 19 small elements, basis list
in `.lean.txt`), entries from odd supports + tame + sign.
Then `A j i = vec2(L2_i)ᵀ H vec2(test_j)` — verified in Python for
C13 against cert `c13A` during this wave (exact match; H symmetric
27×27 / 39×39 from `.out` files). H rows + C13 L2 vec2 transcribed
into `.lean.txt`; C19 L2 vec2 **owed** (recompute from Mumford a_j,
coeffs in `.lean.txt`, or transcribe selmer transcript).
(ii) **Direct route** (C19 audit §1): `(a_i^*(z), test_j)_2` by
reciprocity from odd support of a_i^* + `leg_𝔭(test_j)` + sign;
audit cross-checked entrywise vs H-route (nfhilbert vs tame).
Avoids H/vec2 for A, still needs loc semantics + bilinearity.
Distinguished-β entries already direct-certified in cert
(`directCert` lists, odd sum = 1 decide; C13 A₀ support 11 primes,
leg=1 at 5; C19 X support above 3,7,19,37,73,109,113,241,401,74209,
leg=1 exactly at 113,401,74209).
Glue owed either way: bilinearity (S), vec2-is-iso + loc identification
(D/F3), H entries from basis supports (F3: prime-ideal factorisation
data per basis element — supports printed in `.out`, e.g. C19 basis
odd supports `(p,1,1)` lists; full tame table owed transcription).
Companion shape: `PairingDecomp` (pairLoc + additivity + single-entry
table = A + expTwo compatibility); derivation to pairing_eq is
Finset linearity over ZMod 2, stated not proved in draft.

### 3.6 phiSel_eq — Coleman identification (D), values finite, checklist (1)

`phiSel α = phiMat *ᵥ loc α` ∀α. Finite part done: phiMat table
(columns Φ(L2_j), transcript vann_mod2; C19 authoritative `.out`
rows, convention pinned audit §2) + `phi_inv_id` decide + Φ(F)
explicit decide in cert. Remaining: Φ is a homomorphism and its
values on the L2 basis are the Coleman computation — Wall-2
formalisation, same family as vanishes (V1) log_D0_eq_L, (V2)
identification, and bridge `ann_mod_four_of_pt`. Do not supply
phiSel_eq with a Φ different from the bridge's Φ (§2). If a future
realization layer defines `phiSel := phiMat ∘ loc`, this prop becomes
`rfl` and its entire content moves into the bridge/realization
fields — count must move with it.

### 3.7 fake_subset — finite generators + descent closure (F2/F3+D), checklist (7)

Interface asks only Φ-image form: ∀c, ∃α∈Sel,
`phiSel α = phiMat *ᵥ (Fᵀ *ᵥ c)` — weaker than F⊆Sel as sets.
Generators (order = F rows; vec2 xor verified in Python this wave
for C13 against F-row L2-combo vec2, exact):
- C13 (r=3): `-1·fu2`, `fu6·fu10·fu11`, `fu1·fu8·π_{269,1}`
  (kerpsi §1 fake basis). Norms `1, 1, 269²` (N π_{269,1}=269²,
  coords269 `[1,0,0,0]` ∈ L_269; other two unit products, coords269
  `[0,0,0,0]`) — norm-square certs F2. Fake vec2 in `.lean.txt`.
- C19 (r=6): unit products (star py `SEL_UNITS`): 
  `fu1 fu2 fu3 fu6 fu7 fu9 fu10 fu11`;
  `-1 fu1 fu2 fu3 fu4 fu6 fu7 fu9 fu12`;
  `fu1 fu2 fu3 fu7 fu9 fu10 fu14`;
  `fu1 fu3 fu4 fu7 fu8 fu10 fu16`;
  `fu1 fu2 fu3 fu6 fu7 fu9 fu10 fu13 fu15 fu17`;
  `fu1 fu3 fu4 fu5 fu6 fu7 fu9 fu13 fu15 fu18`.
  Each norm +1 (audit §2), fake vec2 computed in `.lean.txt`.
Membership α∈Sel: unit + norm square gives α_p ∈ U_p; concluding
α_p ∈ L_p needs the **equality** direction (contrast §3.3 inclusion)
or explicit local check per generator per bad prime — finite list
(3×(4+1) C13 incl. 269 coords; 6×5 C19) but stated in local-condition
language (D/F3). ∀c from generators: Sel group closure + phiSel
additivity + matrix linearity (glue; companion `FakeDecomp` shape,
derivation = induction over support of c, stated not proved).
c=0 case α=1 included in closure.

## 4. Data inventory

**In cert already (decide-checked wave6):** A, F, S, T, phiMat, phiInv,
λ₀/bad-rep combos, test names/vec2, C13 b269 table, β coeffs/vec2/
norm/coords269/directCert both curves.
**In branch drafts, transcribed into companion `.lean.txt` this wave:**
H rows (27/39, from detector/star `.out`), basis name lists, C13 L2
vec2 + Mumford a_j coeffs both curves, bad odd prime lists,
signature/degree, test norm lists, fake generator combos + fake vec2,
π_{269,1} vec2/norm/coords269.
**Owed transcription/computation:** test coeff lifts + inverse/
integrality certs (all tests except β); C19 L2 vec2; basis-element
odd-support tame tables for H entries (supports in `.out`, legendre
values per prime ideal owed as table); α_j odd supports if direct
pairing route chosen; Sturm cert for signature; integral-basis data
for integrality witnesses.
**Not finite data at all:** reciprocity, tame formula, bilinearity,
local conditions L_p, descent description, Coleman Φ — labelled
fields until a formalisation layer exists.

## 5. Count honesty / ordering

Supply shape regroups 7 props → 3 finite-instance fields
(test_admissible, pairing_eq, fake_subset) + 3 standard fields
(reciprocity, tame_local, sign_inf) + 1 Coleman field (phiSel_eq),
per curve. **Nothing is discharged by this regrouping**; atomic count
in v14 (C13 15 / C19 14, OBLIGATIONS row 32) is unchanged. Finite
fields are finite-*instance*, not decide-ready: F2/F3 verification
needs polynomial/local algebra infrastructure that does not yet exist
in the branch. Sensible order: (1) transcribe owed tables + Python
cross-checks (cheap, catches transcription errors like the C7 vec2Masks
ones); (2) F1 decide identities over tables (lengths, b269, A=F·H
bitmask reflection); (3) keep S/D fields labelled with pinned
semantics (§2) — they are Wall 2, shared with C7 V1–V3 / C13/C19
V1/V2/bridge, and should be attacked as one formalisation layer
(descent + local conditions + Coleman Φ), not per-prop. Mode B
(V3b) remains the sole GRH-strength field; PT supply, however
complete, does not touch it.
