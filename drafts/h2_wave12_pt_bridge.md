# Wave12 PT bridge — Φ→Coleman certificate for C13+C19

Date 2026-12-19. Draft: `drafts/h2_wave12_pt_bridge.lean.txt`
(no placeholder proofs, minimal imports, never
`import Mathlib` wholesale). **No Lean run by author**
(task instruction) — serialized check owed, staging/risks in
the file footer. Leaf OPEN; nothing here is Lean-green until
that check log exists, and wiring this in does not close
R1.H2 (mode B / GRH wall untouched).

## Gap being supplied

Assembly v14 (EXIT:0 conditional, 34 atomic props) carries
per curve one bundled labelled field `ann_mod_four_of_pt`:
from the checked PT conclusions `Phi(Sel) = Phi(F)`,
`e0 ∉ Phi(Sel)` (C19: + bad reps) to (V3a)
`cPattern · logJ D ∈ 4ℤ₂ ∀ D`. Neither checked module
(PT detector wave6, vanishes cert wave5) connects Φ-images
to the Coleman pairing. The missing mathematics, per v14
notes, is exactly: `cPattern mod 2 ∈ U_F`, `ell(D) ∈ 2ℤ₂^g`,
`Phi(delta D) = ell(D)/2 mod 2`, `delta D ∈ Sel`.

## Decomposition (per curve)

Generic structure `PTBridgeInputs J Sel logJ cPattern phiSel
phiMat F pat` (g=12,r=3 C13; g=18,r=6 C19; `phiSel :=
ptInputs.phiSel`, `Sel := ptSel` at wiring):

Data (3/curve): `delta : J → Sel` (Kummer map; `delta D ∈
Sel` by typing, so supplier must instantiate `Sel` as the
actual 2-Selmer classes — same caveat as PT interface),
`cPatternInt : Fin g → ℤ_[2]`, `halfLog : J → Fin g → ℤ_[2]`
(choice of `ell(D)/2`).

Labelled props (4/curve, no GRH on any):

- (B1) `cPattern_eq_coe`: `cPattern j = (cPatternInt j : ℚ₂)`
  — integral Coleman differential in the `ω_j` basis.
- (B2) `cPattern_mod_two`: `PadicInt.toZMod (cPatternInt j)
  = pat j` — explicit pattern (C13 `[1,0,…,0,1,1]`, C19
  `[1,0,1,1,0,1,0,…,0,1]`). Membership `pat ∈ U_F` is *not*
  labelled: finite `decide` below. Only tying abstract
  `cPattern` to `pat` is labelled; supplier may choose
  `cPattern` in v14 accordingly.
- (B3) `logJ_eq_two_mul_half`: `logJ D j = 2·(halfLog D j)`
  — `ell(D) ∈ 2ℤ₂^g`, Coleman log evenness.
- (B4) `phi_delta_eq_half_mod_two`: `phiSel (delta D) j =
  toZMod (halfLog D j)` — `Phi(δD) = ell(D)/2 mod 2`, incl.
  basis/coordinate-order alignment of `phiSel`, `pat`,
  `logJ`, `phiMat`, `F` (all `ω_j` coordinates).

Finite part (in draft, `decide`, check owed):
`c13_pat_mem_UF` / `c19_pat_mem_UF`: `dotF2 pat (phiMat *ᵥ
(Fᵀ *ᵥ c)) = 0` for *every* fake combo `c` (2³ resp. 2⁶
cases), stated against the PT matrices directly — `Phi(F)`
columns are the Coleman-formal `phiSelmerRows`, but no
transcription between bases is hidden in the statement.
Plus `pat 0 = 1` both curves.

## Proof of the bridge (generic theorem)

`ann_mod_four_of_phi_eq`: `Phi(δD) ∈ Phi(Sel) = Phi(F)`, so
finite orthogonality gives `pat · Phi(δD) = 0` in `ZMod 2`.
Integral pairing `a := ∑ cInt j · halfLog D j ∈ ℤ₂` reduces
mod 2 to that dot product by (B2)+(B4) (`map_sum`/`map_mul`
for the ring hom `PadicInt.toZMod`), so
`a ∈ ker toZMod = maximalIdeal ℤ₂ = span {2}` by Mathlib
`PadicInt.ker_toZMod` + `PadicInt.maximalIdeal_eq_span_p`
(import `Mathlib.NumberTheory.Padics.RingHoms`), i.e.
`a = 2b`. Then (B1)+(B3):
`omegaEval cPattern (logJ D) = 2·(a:ℚ₂) = 4·(b:ℚ₂)`, with
`0 ≤ (b:ℚ₂).valuation` (`PadicInt.valuation_coe_nonneg`) —
exactly `InFourZ2`. Key design point: no abstract reduction
map is labelled (a ring hom `ℚ₂ → ZMod 2` cannot exist, `2`
being invertible in `ℚ₂`); integrality is carried in `ℤ₂`
and Mathlib supplies `toZMod` + kernel. That is what makes
4 fields sufficient and minimal: drop any one and the
argument breaks (no integrality ⇒ no mod-2 reduction; no
pattern tie ⇒ wrong `U_F` element; no evenness ⇒ only
`2ℤ₂` conclusion; no Φ identification ⇒ PT conclusion
never reaches the pairing).

Corollaries `c13/c19_ann_mod_four_of_pt B` have *exactly*
the v14 field shape, so wiring is
`ann_mod_four_of_pt := c13_ann_mod_four_of_pt B` (resp. C19)
inside `C13CertV14`/`C19CertV14`, with `B` supplied
alongside `ptInputs`. Note the `e0 ∉ Phi(Sel)` / bad-rep
antecedents are **accepted and ignored**: `Phi(Sel)=Phi(F)`
+ `pat ∈ U_F` already imply (V3a). Sharp forms
`*_ann_mod_four_of_phi_eq` take only the equality. The
detector conclusions remain mode-A provenance (they are how
`Phi(Sel)=Phi(F)` / pattern were found), not load-bearing
for (V3a) given the bridge.

## Count honesty / labels

Replacing 1 bundled bridge prop/curve by 4 labelled props
+ 3 data/curve **raises** the atomic count: v14 total
34 → 40 (C13 15→18, C19 14→17). This is decomposition, not
discharge — do not quote it as progress. Gain: each field
is a named standard theorem (integral differentials +
pattern computation; Coleman log evenness; Φ = ell/2 mod 2
identification; Kummer lands in Selmer), separately
auditable/dischargeable, GRH-free. Mode B
(`modeB_lift_of_ann_mod_four`) remains sole GRH-strength
field/curve, untouched: bridge gives mod-4 only, and a
mode-B generator `ell(D)=4e₀` satisfies it with
`cPattern·ell(D) ≡ 4c₀ ≢ 0 (mod 8)`. (V1)/(V2), PT
interface 7 props/curve, also untouched. No Selmer/rank
bound claimed.

## Check owed / risks

Serialized staging + 7 named risks with fallbacks in the
`.lean.txt` footer (stage after PT + vanishes certs; main
risks: `map_sum`/`RingHom.mem_ker` shapes, `Fact (Nat.Prime
2)` instance unification, `push_cast` on `((2:ℤ_[2]):ℚ_[2])`,
`decide` ∀-over-`Fin 6 → ZMod 2` instance, `Finset.mul_sum`
name). Expected if green: standard-3 or fewer axioms for
the 5 `#print axioms` entries. Until then: UNCHECKED draft,
bridge still labelled in v14, leaf OPEN, no push/submission.
