# C₇ V1 — finite Cantor/Mumford certificate, tiny integrals = 63L

Date 2026-12-19. **Wave10 check: 66 errors, fixed edit-only,
recheck owed** (`drafts/h2_c7_v1_cert_check_wave10.log`): 65×
docstring-before-`set_option ... in` parse errors on the §3
identities (recovery elaborated them; no `decide` errors,
`mumford63_valid` axiom-free) + 1× `Decidable` synthesis failure
on the 61-fold `cantor_shape_steps` conjunction. Fixes, in both
generator and draft: `set_option` before docstring; componentwise
`exact ⟨by decide, …⟩` (61) for `cantor_shape_steps` (statement
unchanged; 33-fold `cantor_shape_chain` untouched, it passed).
Not Lean-green until the serialized recheck. Draft:
`drafts/h2_c7_v1_cert.lean.txt` (985 lines, 199 KB generated witness
data, no `sorry`, no `native_decide`). Computation/generator:
`drafts/h2_c7_v1_cert.py` / `.out` (exact rational Cantor +
PARI `factorpadic`; deterministic regeneration of the Lean draft).
Context: `h2_c7_vanishes_design.md` (V1 = `logJ D0 j = L j`,
`j = 0,4,5` only), `h2_c7_root_data` (checked: `alpha1/alpha2/
gamma/tLin/tau`, mod-16 obligations), assembly v14 (`c7L`,
`c7_vanishes_cert` V1–V3, no GRH anywhere in C7).

## 1. What was computed

Curve `X² = f(y)`, `f = 1 + 4(y+…+y¹³)`, genus 6,
`D₀ = [(0,1) − ∞]` in `(y,X)` (the `(0,0)` point in `(x,y)`),
Mumford `a = y`, `b = 1`. Cantor arithmetic over ℚ from scratch,
double-and-add chain `1,2,4,8,16,32,48,56,60,62,63`
(degrees `1,2,4,6,6,6,6,6,6,6,6`):

- **`63•D₀` Mumford pair reproduced exactly**: equals the
  `a63/b63` previously copied from `h2_c7_saturation.out` §D into
  `h2_c7_coleman_cert.lean.txt` (asserted in the generator).
  `a63` monic degree 6, coefficients 195–196 digits,
  `v₂(a63) = (−1,−3,−4,−2,−2,−2,0)`; `b63` degree 5,
  292–294 digits, `v₂(b63) = (−1,−3,−4,−1,−2,−2)`;
  validity `b63² − f = a63·q63`, `deg q63 = 7`.
  So the divisor data root_data was built from is no longer
  trusted/copied — it is the output of a witnessed Cantor chain.
- **Every step is generic**: `d = gcd(a₁,a₂,b₁+b₂) = 1` at all
  10 steps (Bezout witnesses `s₁a₁+s₂a₂+s₃(b₁+b₂) = 1`), composed
  `A = a₁a₂`, `B ≡ bᵢ (mod aᵢ)` (CRT quotient witnesses `u₁,u₂`),
  reductions `12→10→8→6` / `10→8→6` / `8→6` / `7→6` with
  witnesses `f − B² = lc·A·A'`, `B + B' = A'·v`, `A'` monic.
  Total 65 polynomial identities + 94 shape conjuncts
  (lengths/monic leading coefficients), all emitted to Lean as
  integer-scaled coefficient-list identities
  (`ptrimZ (Σ scaled products) = []`, each rational poly stored
  as integer list / common denominator) and closed by `decide`
  — pure `Int` arithmetic, no `Rat` gcd normalisation.
  Independently re-verified by parsing the emitted Lean text
  and evaluating all 65 identities + shapes + residues in
  Python (mirroring the Lean list operations): all pass;
  `a63Z/a63Den = [c0..c6]/c6`, `b63 = [b0..b5]` against
  root_data verbatim.
- **`63 = #J(𝔽₂)`** from point counts
  `#C(𝔽_{2^k}) = 3,5,3,17,53,77` (`k = 1..6`),
  `L(T) = 1 − 2T³ + 4T⁵ + 4T⁶ + 8T⁷ − 16T⁹ + 64T¹²`,
  `L(1) = 63`. Hence `63•D₀` reduces to the identity mod 2 and
  the tiny-integral disk decomposition applies.
- **Tiny integrals `T_j = 63L_j`** (affine `-Φ_j(α₁)+Φ_j(α₂)`,
  signs `−1,+1`, `α₁≡2380`, `α₂≡1474 mod 4096`; linear-∞
  `t_lin = b(β)/(2β⁷)`, `4β≡621`, `γ=1/β≡3476 mod 4096`,
  `t_lin ≡ 202 mod 512`; cubic-∞ trace), all `j = 0..5`,
  truncations 240/320 agreeing mod `2⁶⁴` (components mod `2³²`):

  | j | v₂ aff/lin/cub/T/L | T mod 2⁶⁴ | L mod 2⁶⁴ |
  |---|---|---|---|
  | 0 | 1/11/5/1/1 | 1771721444738007578 | 5591426330876499814 |
  | 1 | 1/9/3/1/1 | 441549886503835970 | 14354476341242410558 |
  | 2 | 4/7/4/5/5 | 2620029660116623904 | 16145888154192729568 |
  | 3 | 2/5/3/2/2 | 13396955228188647788 | 3140704697861653396 |
  | 4 | 5/3/1/1/1 | 12926047622179888798 | 10453366511143082466 |
  | 5 | 5/1/1/3/3 | 4638903758865398168 | 1244855238947676264 |

  `v₂(L) = (1,1,5,2,1,3)` (correct vector; spurious
  `(1,1,4,2,3,1)` not used), `L/2 mod 256 = (179,241,52)` at
  `j = 0,4,5`, `j = 5` cancellation `lin5+cub5 ≡ 6+2 = 8 (mod 16)`
  retained. Components mod `2³²` and `T,L` mod `2³²` are recorded
  in the Lean draft as residue data with `decide`-checked
  consistency (`aff+lin+cub ≡ T`, `63L ≡ T`).

## 2. What the Lean chunk proves / labels

Proved (intended; check owed): the 65 Cantor identities and
shapes above; `a63Q_eq_rootData`, `b63Q_eq_rootData`;
`tinyT j = 63 * Lcert63 j` exactly (exact tsums
`taffOf alpha1 alpha2 + tinfLinOf · tLin + tinfCubOf · tau`,
`Lcert63` = root_data `lcertOf` vector = assembly `c7L`,
projection-form `rfl` included); residue consistency;
`log_D0_zero/four/five_of_v1` and `toVanishesCert` wiring.

Labelled (exactly one field, three components):
`C7V1Cert.log_63D0_zero/four/five`:
`logJ ((63:ℤ) • D0) j = tinyT j`, `j = 0,4,5`, abstract `J/D0/logJ`.
It packages only the two standard theorems Mathlib lacks:
(i) Cantor/Mumford theory — the certified chain computes
`63•D₀` in `J(ℚ)`; (ii) Coleman integration — log of that
divisor is the tiny-integral sum over its three residue disks
(signs, `β/γ` disk, cubic trace as in root_data). No arithmetic
is hidden in the field. This is strictly sharper than bare V1
for abstract `L`: `L := Lcert63` explicit, divisor certified,
series and residues explicit. Components `1,2,3` still not
asserted as log identities (ω does not see them; `Lcert`
compatibility, vanishes-design §3) — their residues above are
audit data only.

Honesty boundary: agreement of `tinyT` with the recorded
residues to `ErrGe 32/64` is **not** proved in Lean (upstream
proves mod-16 obligations, which is all the valuation fields
consume). The residues are transcript/audit data for the
labelled field; a mod-`2³²` Lean extension (more finite terms
in affine/inf parts; root_data approximations have precision)
is optional future work, not downstream-needed. Truncated `L`
anywhere remains a dead end (`vanishes` false).

## 3. Assembly integration / minimality

`toVanishesCert H pt identification rank_one_relation :
C7VanishesCert J Lcert63` — so `c7_vanishes_cert` decomposes as
V1 (this file, one labelled field) + V2 + V3, field count
unchanged, saturation/generator/torsion-triviality still not
needed, no GRH label. Dropping the labelled field leaves
`tinyT` an explicit series unrelated to `D₀` (annihilation
collapses, as in vanishes-design minimality); the Cantor
certificate alone does not prove any log identity, and the
tiny-integral computation alone does not prove the divisor is
`63•D₀` — both halves are now explicit and separately auditable,
which is the gain. Leaf remains OPEN; nothing here is
Lean-green until the serialized check (risks in draft footer:
`decide` wall-clock on 300–1000-digit coefficients with
`maxHeartbeats 0` per theorem, `ptrimZ` equation compiler,
`norm_num` list-of-`Rat` equality, `show`/defeq and
`mul_inv_cancel₀`/`mul_left_cancel₀`/`map_zsmul` forms,
`decide` over `∀ j : Fin 6`).

## Dead-end entry draft (for `dead_end.md`)

> **2026-12-19 — C7 V1: `a63/b63` are no longer trusted data;
> do not re-derive them by copying saturation output.**
> Cantor chain `1,2,4,8,16,32,48,56,60,62,63` from
> `(a,b) = (y,1)` on `X² = 1+4(y+…+y¹³)` reproduces `a63/b63`
> exactly, `d = gcd(a₁,a₂,b₁+b₂) = 1` at every step, 65
> integer-scaled witness identities in
> `drafts/h2_c7_v1_cert.lean.txt` (generated by
> `h2_c7_v1_cert.py`, unchecked, no `sorry`); tiny integrals
> `T = 63L` recomputed mod `2⁶⁴` all components
> (`v₂(L) = (1,1,5,2,1,3)`). Remaining V1 content is exactly
> one labelled field `logJ (63•D0) j = tinyT j` (`j = 0,4,5`):
> Cantor/Mumford identification + Coleman tiny integrals.
> Residues mod `2³²/2⁶⁴` are audit data, not Lean-proved
> `ErrGe` statements (mod-16 obligations upstream are the
> proved precision); do not cite them as proved, and do not
> assert components `1,2,3` as log identities.
