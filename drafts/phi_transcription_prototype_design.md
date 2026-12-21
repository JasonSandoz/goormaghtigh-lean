# φ transcription prototype — t10 design

Date: 2026-12-20 (H2 swarm55 10/10). Scope: this file only.
Design sheet only — no Lean, git, CAS, or commit by this agent;
nothing here is run or checked. It specifies the prototype
that `drafts/lts_packaging_v4.md` §2 owes: one curve
end-to-end, generator transcription of a log-resident φ
`CERT_JSON` into Lean data with in-file re-verification, so
decide cost and shape are measured before any leaf split is
committed to. t10 is the prototype curve: smallest degree
among the shave-≥3 fields, isoUsed=0, no [269]-analogue,
honest slack B = 5.

## 0. Inputs, pinned (re-hashed at writing)

- φ log `drafts/delta_unit_legendre_t10_20261220.log`
  sha256 `6f83fec2…547918c`: RESULT `delta_unit t10 rank=10
  t=10 dunit_hi=0 rows=10 pmax_used=19 GRH_class=open
  slack=5`, EXIT:0; one `CERT_JSON` line, 10 rows
  `(p, h, bits)`, p ∈ {5,5,7,7,7,11,13,13,17,19},
  h degrees 2,2,1,1,17,3,2,2,2,1 (ascending coefficients
  mod p, monic).
- Selmer export `drafts/t10_selmer_fast_v3.json` sha256
  `339fa5af…cdaf`: t=10, degree 19, index 512 = 2⁹,
  threshold 7, kerDim=kerDimUpper=2, slack 5,
  S_fin = [2, 3, 3253, 346501, 17594986063, 58665747109],
  omittedModelBadPrimes=[], certifyMode=0.
  `ambientGeneratorCoeffs[0..9]` are the unit generators
  a₀=−1, a₁..a₉: 10×19 rationals, denominators ⊆ {1,2},
  numerators ≤ 3 digits, 151/190 coefficients nonzero.
- φ script `drafts/delta_unit_legendre.py` sha256
  `ce08edd1…7478b` (bytes at writing; the generator pins
  whatever bytes it reads and refuses on drift from the
  values recorded in its own header — see §2).

What the certificate means (script docstring, plan §2):
g = z¹⁹ + 4(z¹⁸+…+1); for each row, h is an irreducible
factor of g mod p, p odd, p ∤ index, p ∉ S_fin, p dividing
no coefficient denominator, so Dedekind gives a prime ideal
𝔭 above p with residue field 𝔽_p[z]/(h), and
bits[i] = 0/1 according as the Legendre symbol
(aᵢ/𝔭) = +1/−1. The 10 bit-vectors have F₂-rank 10, so
ker φ = 0 and δ_unit^hi = t − rank = 0. Unit half only:
δ_class is open at t10 (budget B = 5, shave needed 3
conditional on unproved 2-tower finiteness,
`drafts/delta_class_queue_v3.md`), GRH label unmoved,
rank-bound close provisional on B1/B2a, σ route still needs
δ = 0 total or a per-field immunity proof. Every statement
below carries that ceiling; a bare δ=0/GRH-removed name or
header is a ceiling-drop defect (lts_packaging_v4 §2.4).

## 1. Generator (sole writer, never hand-copy)

New file `drafts/gen_phi_bridge.py`, modelled on
`gen_cond2_bridge.py` discipline:

- CLI: `--curve t10 --log <phi log> --selmer <export>
  --out drafts/h2_phi_t10_bridge.lean [--check]`.
  Prototype hard-codes the t10 registry row (t, degree,
  index, S_fin, honest slack B=5, expected RESULT fields,
  pinned sha256 of log and export); generalising to a
  registry table is a later scope, after the prototype
  measures decide cost. Adding a curve later = one registry
  row, never a new code branch (agents.md PINNED-table rule).
- Refuse-to-emit asserts, all before any byte is written,
  sentinel/out file untouched on refusal:
  1. sha256 of log and export equal the pins; exactly one
     `CERT_JSON` line and one `RESULT delta_unit t10 …`
     line in the log; RESULT fields equal the registry
     (rank=10, dunit_hi=0, rows=10, GRH_class=open,
     slack=5); CERT_JSON field/t/rank/dunit_hi agree.
  2. Export facts equal the registry (t, degree, index,
     threshold, kerDimUpper, S_fin, omitted=[],
     certifyMode=0); honest slack recomputed as
     threshold − kerDimUpper = 5, never read from the
     export `slack` field alone.
  3. Row shape: 10 rows; each p odd prime ≤ Pmax=2000,
     p ∤ index, p ∉ S_fin; h monic, coefficients in
     [0,p), 1 ≤ deg h ≤ 18; bits length 10, entries 0/1.
  4. **Independent recomputation in the generator**
     (pure Python, mirroring `verify_rows`): h ∣ g mod p,
     h irreducible by x^(p^i) gcd tests, every symbol bit
     recomputed from `ambientGeneratorCoeffs[0..9]`,
     F₂-rank of masks = 10. The generator does not trust
     the log's bits; a mismatch is a refusal, not a
     transcription of the wrong bits. (This duplicates the
     φ script's own re-verification deliberately: the
     generator is the last CAS-side gate before Lean, and
     Lean then re-verifies a third time — §3.)
  5. Inverse witness: compute the F₂ inverse of the
     10×10 mask matrix (rows as masks, §3.3) and assert
     both products are the identity in Python before
     emitting it.
- Deterministic emission: fixed row order = CERT_JSON
  order (greedy rank-increasing order; do not sort — the
  log order is the provenance), fixed formatting, header
  carrying pins, RESULT line verbatim, and the §0 ceiling
  sentence. `--check` regenerates and byte-compares.
- No double-quote character anywhere in emitted Lean
  (LTS forbidden-token rule): no string literals; header
  is a block comment, RESULT quoted inside the comment
  with quotes stripped or replaced. Generator asserts
  `chr(34) not in output`, plus absence of
  sorry/admit/axiom/native_decide/macro/syntax/elab/
  attribute/#-command tokens, before writing.

## 2. Lean data shape (emitted)

Import-free plain Lean (prototype stage; LTS import
minimisation is a packaging scope, not this one).
Namespace `GoormaghtighH2PhiT10`. All data as `Nat`/`Int`
literals in `List`s — no `Fin`, no `Vector`, no Mathlib
types, so kernel reduction is structural:

- `unitCoeffs2 : List (List Int)` — 2·aᵢ coefficient
  vectors (ascending, length 19 each). Denominators are
  ⊆ {1,2} at t10, so scaling by 2 clears them exactly;
  the generator asserts that denominator set and refuses
  otherwise (a curve with dens {1,2,3,6}, e.g. t15, needs
  its own scale factor in the registry row — do not
  assume 2). Symbol recovery: aᵢ ≡ (2aᵢ)·2⁻¹ mod 𝔭 with
  p odd, so the Lean symbol routine multiplies the scaled
  residue by the inverse of 2 mod p (generator emits
  nothing extra; routine computes `(p+1)/2`).
  Provenance warning: `unitCoeffs2` in the file is data
  transcribed from the export, **not** yet identified with
  the true unit generators of the field — that
  identification is the labelled field of §4 (B1 absence,
  lts_packaging_v4 §2.3). Transcribing the coefficients
  does not discharge it.
- `certRows : List (Nat × List Nat × Nat)` — (p, h, mask)
  per row, mask = Σ bits[i]·2ⁱ (bit i ↔ aᵢ, matching the
  φ script's `Row.mask`). Masks, not bit lists: rank and
  symbol comparison become Nat equality.
- `invMasks : List Nat` — the 10 inverse-witness masks
  (§3.3).
- Constants `t10t = 10`, `t10deg = 19`, `t10index = 512`,
  `t10Sfin : List Nat`, `t10slackB = 5` as plain `def`s
  so statements quote numbers, not prose.

## 3. In-file re-verification (Lean must not trust)

Pure functions over `List Nat`, all structurally recursive
with explicit fuel where needed — **no well-founded
recursion**, which kernel `decide` cannot unfold:

3.1 Polynomial arithmetic mod p: `trim`, `addMod`, `subMod`,
`mulMod` (schoolbook, coefficients reduced mod p each
step), `modPoly` (division by monic h — monic is asserted
in the check, so no leading-coefficient inverse is ever
needed), `powMod` (binary exponentiation on the exponent
as Nat; exponent (p^deg h −1)/2 is a Nat literal computed
by the routine, never expanded).

3.2 Row validity, one `Bool` per row, combined:
`rowOk (p,h,mask) =` p odd ∧ p ∤ 512 ∧ p ∉ S_fin ∧
h monic ∧ coeffs < p ∧ `modPoly gModP h p = []` ∧
`irreducible h p` ∧ `symbolMask p h = mask`, where
`gModP` is g's coefficient list reduced mod p
([4,…,4,1] length 20) and `symbolMask` recomputes all
10 bits: residue rᵢ = (2aᵢ mod p, scaled by 2⁻¹) mod h,
sᵢ = rᵢ^((p^deg h −1)/2) mod h, bit 0 if sᵢ = [1],
1 if sᵢ = [p−1], and **any other value makes rowOk
false** (zero residue or non-±1 symbol is a defect, never
a dropped column — same rule as `symbol_bit`).
`irreducible h p`: x^(p^i) gcd test for i = 1..deg(h)/2
exactly as `fp_is_irreducible`, with `gcdPoly` implemented
by fuel-bounded Euclidean recursion (fuel = deg h + 2,
asserted sufficient by the check returning the expected
value; fuel exhaustion returns a sentinel that fails the
check, never silently passes). At t10 only the deg-17
row (p=7) exercises i up to 8; the rest are deg ≤ 3.

3.3 Rank: no rank algorithm in Lean. The generator's
inverse witness is checked instead: with M the mask
matrix (row r, column i = bit i of mask r), emit
`invMasks` and prove by decide that M·M⁻¹ = I over F₂
(parity-of-AND of masks: entry (r,c) =
popcount(mask r ∧ invCol c) mod 2 — generator emits
inverse in whichever orientation makes this a mask
operation, and documents it in the header). Then
ker-triviality is a short human proof from M·M⁻¹ = I,
not a decide: `ker_trivial : ∀ e : Nat, e < 1024 →
(∀ r ∈ certRows, parity (mask r &&& e) = 0) → e = 0`,
proved by applying the inverse rows. This is the finite
content of rank φ = 10.

3.4 Theorems (finite layer, decide +kernel):
- `rows_ok : certRows.all rowOk = true` (one decide;
  split per-row `row_ok_0 … row_ok_9` only if timing
  forces it, §5).
- `inv_ok : mulF2 certMasks invMasks = identityMasks`.
- `ker_trivial` as above, from `inv_ok` (no decide over
  1024 cases — the inverse proof is cheaper and is the
  point of the witness).
- Shape pins: `certRows.length = 10`, `unitCoeffs2`
  shape 10×19, a₀ row = [−2,0,…,0] (a₀ = −1 scaled),
  by decide/rfl.

## 4. Labelled layer (what decide cannot pay)

One structure, fields main-supplied, none filled by
decide on numerics:

```
structure PhiT10Inputs where
  unit_identification : <transcribed unitCoeffs2 are
    2·(a₀..a₉), a₀=-1, a₁..a₉ computed unit generators
    of K in exporter order, as in the pinned export>
  dedekind_rows : <each rowOk row gives a prime ideal
    above p with residue field F_p[z]/(h); excluded-prime
    conditions in rowOk are exactly Dedekind's hypotheses>
  symbol_is_legendre : <symbolMask bit = 0/1 iff
    (aᵢ/𝔭) = +1/-1, incl. the 2⁻¹ scaling>
  delta_unit_bound : <ker φ = 0 (ker_trivial) implies
    δ_unit^hi = 0 for the computed-to-true unit map,
    Dirichlet rank/torsion accounting included>
```

Corollary shape (name carries the ceiling):
`dunit_hi_eq_zero_t10_of_inputs (H : PhiT10Inputs) :
  δ_unit^hi t10 = 0 ∧ δ_class t10 open ∧ B = 5` —
in whatever δ vocabulary the assembly layer fixes; until
that vocabulary exists, the corollary is stated against
the structure's own conclusion field and the header says
so. It must not be named or quoted as δ=0, GRH removed,
or t10 closed: δ_class ≤ 5 is still owed (shave 3,
conditional on unproved 2-tower finiteness if GS-routed),
rank-bound use is provisional on B1/B2a, σ/cond2 at t10
is not de-conditioned by this file.

## 5. Decide timing risk — assessment and gates

Work estimate, worst row (p=7, deg h=17): symbol
powmod exponent (7¹⁷−1)/2 ≈ 2.3×10¹⁴, binary
exponentiation ≈ 48 squarings/multiplications of
polynomials of degree <17 over 𝔽₇, schoolbook ≈ 289
coefficient mults each — order 10⁴ small-Nat operations
per symbol, 10 symbols, plus irreducibility
(8 Frobenius powmods + gcds of similar size). All other
rows are deg ≤ 3, p ≤ 19 — negligible beside it. Total
kernel work is orders of magnitude below the cond2
bridge's enumeration decides (68 thm, ~34 s). Expected
prototype check: seconds. Risks that could still bite,
in order:

1. **Non-reducing definitions**: well-founded recursion,
   `Nat.gcd`-style opaque lemmas, or Mathlib `Polynomial`
   would make decide hang or fail opaquely. Mitigation is
   the §3 shape itself: structural recursion + fuel,
   List Nat only, import-free. This is the main risk and
   it is a shape risk, not a size risk.
2. **Nat literal / List overhead in kernel**: masks and
   coefficients are tiny; exponent is a computed Nat
   (7¹⁷) — binary exponentiation must recurse on the
   exponent's bits (halving), never unary. Generator
   emits the routine accordingly; a unary `powMod` is a
   defect the timing gate exists to catch.
3. **Scaling to C19** (t=19, deg 37, 19 rows): h degrees
   and coefficient sizes grow; decide timing there is
   unmeasured and gates leaf splits (lts_packaging_v4
   §2.2). The t10 prototype does **not** measure C19.
   Before generalising, run the same generator shape on
   C19 data in a scratch check (main, serialized) and
   record wall time; if rows_ok decide exceeds ~120 s,
   split per-row theorems and/or per-symbol lemmas
   before committing to a leaf layout. Do not extrapolate
   t10 seconds to C19 in any estimate.
4. **Fuel sentinel masking**: gcd fuel too small must
   fail the check, not pass it (§3.2). Mutation M3 below
   tests exactly this path.

Timing gate for the prototype slot: serialized main
check, exact `~/.elan/bin/lean` path in log header,
MemAvailable ≥ 300 Mi gate logged, timeout 600 s
(pre-registered; a timeout is a shape defect to diagnose,
never a cap to raise silently), wall time recorded in
the log and folded into lts_packaging's next revision.

## 6. Mutations (pre-registered, binding labels)

On /tmp copies of the emitted file; quote per-mutation,
never bare "mutations EXIT:1":

- M1 binding=rows_ok/symbolMask: flip one bit of one
  mask in certRows → rows_ok decide must fail.
- M2 binding=rows_ok/irreducible: replace the deg-17 h
  by a reducible degree-17 factor-shaped list (e.g.
  product of two emitted small h's padded, generator
  constructs it) → rows_ok must fail on irreducibility
  or divisibility; record which.
- M3 binding=rows_ok/gcd-fuel: set gcd fuel to 1 →
  rows_ok must fail (sentinel path), proving fuel
  exhaustion cannot pass.
- M4 binding=inv_ok: flip one bit of one invMask →
  inv_ok decide must fail.
- M5 binding=unitCoeffs2: change one nonzero coefficient
  of a₁ → rows_ok must fail (symbol mismatch somewhere;
  if it does not, that coefficient is symbol-invisible
  at these primes — record as non-binding with the
  reason, do not count it).
- M6 binding=generator-refusal: flip one bit in a copy
  of the log's CERT_JSON → generator must refuse
  (recomputation mismatch), out file untouched. Likewise
  a copy of the export with one unit coefficient changed
  → sha refusal.

## 7. Acceptance for the prototype slot

1. Generator emits, `--check` byte-identical, refusal
   matrix M6 green, no forbidden tokens incl. double-quote.
2. Serialized main Lean EXIT:0 within the 600 s cap,
   wall time logged; axiom gate on all theorems:
   none/propext only, no sorryAx/ofReduceBool/Classical/
   Quot surprises (decide +kernel should need none;
   propext-only is acceptable, anything else is a defect
   to explain, not absorb).
3. Mutations M1–M5 each EXIT:1 with binding label as
   pre-registered (M5 non-binding outcome recorded
   honestly if it occurs).
4. Docs fold same turn: status/STATUS/plan/OBLIGATIONS
   record transcription state change for t10
   (log-resident → generator-emitted → Lean-checked,
   lts_packaging_v4 friction rule) with the §0 ceiling
   whole; estimate bump only as pre-registered in
   rejudge24, not invented at landing.
5. Exit is exactly one of: prototype landed (shape +
   timing measured, generalisation to other curves is a
   new scoped decision), or logged shape/timing defect
   with the failing stage named. Anything less leaves φ
   at zero submittable bytes and says so.

## Friction footer

- Trouble: φ evidence is log-resident and quotable
  ("δ_unit=0 everywhere") while contributing zero
  submittable bytes; the two easiest transcription
  shapes are both wrong — hand-copying CERT_JSON bits
  into Lean (trusts the log, no re-verification) and
  transcribing bits without unit coefficients (symbols
  become unrecomputable assertions) — and the third
  trap is a decide that hangs on well-founded recursion
  and gets misread as "φ is expensive" when the actual
  arithmetic is ~10⁴ small operations.
- Rule: generator sole-writer with sha pins + independent
  Python recomputation + refuse-to-emit; Lean re-verifies
  h∣g, irreducibility, symbols, and rank (via inverse
  witness, not a rank algorithm) from transcribed
  coefficients; structural recursion + fuel only;
  identification/Dedekind/Legendre/δ-bound stay labelled
  fields; ceiling (δ_class open, B, route, B1/B2a
  provisional) in the theorem name/header sentence.
- Expected effect: t10 measures the true decide cost and
  fixes the shape once; other curves become registry
  rows + a C19 timing scratch, not ten new designs; no
  δ claim enters an LTS file at proved-looking strength
  while B1 is absent.
- Guessed: file names (`gen_phi_bridge.py`,
  `h2_phi_t10_bridge.lean`), namespace, structure/field
  names, δ vocabulary in the corollary, 600 s cap and
  120 s C19 split threshold, inverse-witness orientation.
  Not guessed: pins, row data, slack/ceiling numbers,
  denominator set, symbol/irreducibility algorithms
  (mirrored from the φ script).
