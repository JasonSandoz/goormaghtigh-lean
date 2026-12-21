# H2 swarm62 2/10 — phi bridge static audit

Scope: static audit only of the emitted `drafts/h2_phi_t10_bridge.lean`
(600 lines, 21,247 bytes, sha256
`9d857cb22edbcbb4e6add5da439bc43e426e8e7de8f88d082250c62c230a17c4`
at audit time). No Lean check, no CAS, no git. Nothing here is a
checked/EXIT:0 claim; kernel behaviour below is priced, not measured.

## 0. Verdict

Static PASS as a finite layer, with the header ceiling intact and
load-bearing. Forbidden tokens: clean. All five finite theorems use
`decide +kernel`, none plain `decide`, none `native_decide`. The one
real decide risk is `rows_ok` (line 575), dominated by the single
degree-17 row at p=7; the other four decide theorems are trivially
small. Axiom cleanliness is NOT established statically (no
`#print axioms` in-file, correctly) and remains owed to main's
serialized check plus a separate scratch axioms file. `rows_ok` /
`ker_trivial` must not be quoted beyond transcribed-data statements
until the labelled fields in the header are discharged or carried.

## 1. Shape

- No `import`, no `open`, no `variable`, no `set_option`, no
  `#`-command: standalone core-only file, namespace
  `GoormaghtighH2PhiT10` (69) closed at 600. Good for LTS
  single-file shape; the cost is pin-drift exposure on core
  `simp`/`omega`/List lemma names (see §4).
- 37 `def`s, 15 `theorem`s, 0 structures/inductives/instances/
  axioms/abbrevs. Absence of any labelled structure or corollary
  matches the header's "finite layer only" ceiling — there is
  literally nothing in the file that states a delta/GRH/closed-t10
  conclusion.
- Data defs: constants `t10t/t10deg/t10index/t10Sfin/t10slackB`
  (71–79), `unitCoeffs2` 10 rows × 19 Int coeffs (84–97),
  `certRows` 10 rows `(p, h, mask)` in log order (100–113),
  `invMasks` 10 entries (116), `certMasks` derived by map (118).
  Row primes: 5,5,7,7,7,11,13,13,17,19; h-lengths
  3,3,2,2,18,4,2,3,3,2; all masks and invMasks in 1..1023 by
  inspection (and `shape_ok` asserts exactly this).
- Computation defs (121–364): poly arithmetic mod p
  (`trim/addMod/subMod/scaleMod/mulMod/modFuel/modPoly`),
  binary exponentiation (`powModFuel` fuel 64, `powModNatFuel`
  fuel 16), `monicPoly`, `gcdFuel/gcdPoly`, `irredFuel/irreducible`,
  `symbolBit/symbolMaskAux/symbolMask`, `rowOk` (303–322), then
  the kernel-triviality routine `pow2/dotF/xorF/comboF/unitMasks`
  (328–364) using only `% 2`, `/ 2`, `Bool.xor`, lists — no core
  bitwise op named, as the header claims.
- No `partial`/`unsafe`/`noncomputable`: every recursion is
  structural or fuel-bounded, so kernel reduction is not blocked
  by well-founded-recursion opacity on its face. Fuel sentinels
  fail closed (`powModFuel`/`gcdFuel` exhaustion → `[]`, which
  fails classification / `== [1]`); `modFuel` exhaustion returns
  the trimmed input, with the header/comment argument (171–178)
  that this still fails in divisibility position and symbol
  residues are re-reduced. That argument is prose, not proved —
  but note it only affects *semantics*: `rows_ok` as a Bool
  equality is whatever the computation computes, and semantic
  identification is owed to the labelled layer anyway.
- Cosmetic: max line length 102 (line 89, a data row), no tabs,
  no trailing whitespace, final newline present, no CRLF.

## 2. Theorems (15)

Finite, `by decide +kernel` (5):

| Line | Name | Statement scope | Static cost |
|---|---|---|---|
| 368 | `inv_ok` | `invMasks.map (comboF 10 · certMasks) = unitMasks 10` | tiny: 10 combos × 10 masks × 10-bit xorF |
| 575 | `rows_ok` | `certRows.all rowOk = true` | **the** risk, §4 |
| 578 | `shape_ok` | lengths 10/10/19, masks/invMasks <1024, nonzero | trivial |
| 590 | `a0_row_ok` | head of `unitCoeffs2` is the −2,0,… row | trivial |
| 594 | `constants_ok` | t=10, deg=19, index=512, slackB=5 | trivial |

Human-proved (10), all generic or mask-only:

- L1 list-map membership: `exists_of_mem_map` (375),
  `mem_map_of_mem` (395) — own lemmas, no core lemma names.
- L2–L6 fuel-induction stack: `dotF_zero_left` (410),
  `dotF_xorF` (421), `dotF_comboF` (461), `dotF_succ_one` (488),
  `dotF_succ_double` (495), `eq_zero_of_dotF_units` (507).
  The `e < pow2 n` bound in L6 is necessary and the docstring
  says why (`pow2 n` counterexample) — good, sharp statement.
- Consumers: `ker_trivial` (545) and row form
  `ker_trivial_rows` (562): `e < 1024`, dot against all ten
  cert masks false ⇒ `e = 0`. Derived from `inv_ok` via
  L1/L4/L6; no 1024-case decide anywhere. Statement is about
  the ten transcribed masks only; docstring repeats the ceiling.

Proof-term surface: `simp` (14 uses), `omega` (8), `rfl`,
`by_cases`, `cases`. No `Classical`/`choice`/`propext`/`Quot`
token in text — but that does not bound the axiom footprint of
`simp`-generated terms. Static audit cannot certify
none/propext-only; that gate is still owed (scratch `#print
axioms`, not in this file).

## 3. Forbidden tokens

Against agents.md LTS list, word-boundary scan over the full file
including comments: `sorry` 0, `admit` 0, `axiom` 0,
`native_decide` 0, `macro` 0, `syntax` 0, `elab` 0,
`attribute` 0; double-quote characters 0; line-initial `#` 0.
Also absent: `sorryAx`, `unsafe`, `partial`, `noncomputable`,
`Mathlib`, core bitwise names (`Nat.land/lor/xor/shiftLeft/
shiftRight`, `&&&`, `|||`, `^^^`, `<<<`, `>>>`).

`decide` occurs 14 times, of which only 5 are tactic proofs, all
spelled `decide +kernel` (371, 576, 588, 592, 598). The other 9
are `Decidable` instance terms inside definitions/statements:
`modFuel` length test (171), five `rowOk` guards (307–319), two
inside `shape_ok`'s statement (584–585), one in header prose
(65). These are not plain-`decide` slips, but any future grep
gate must distinguish them or it will false-positive.

## 4. Decide risks

1. **`rows_ok` dominates.** Per row, `rowOk` checks bounds,
   odd p, `512 % p ≠ 0`, `p ∉ t10Sfin`, h monic with coeffs < p,
   `h ∣ g` (g = z^19 + 4·Σ_{i<19} z^i mod p), `irreducible p h`,
   `p^(deg h) ≤ 2^64`, and `symbolMask p h == some mask` —
   the last being 10 `symbolBit` computations (one per unit
   row), each a `powMod` to exponent `(p^deg − 1)/2`.
   Nine rows are tiny (p^deg ≤ 1331, symbol exponent ≤ 665,
   ≤10 bits). The degree-17 row at p=7 (mask 637) is the whole
   cost: p^deg = 7^17 = 232,630,513,987,207, symbol exponent
   ≈ 1.16×10^14 (47 bits), so each of its 10 symbol bits is
   ~47 squaring/multiply steps of degree-<17 polys mod 7 with
   `modPoly` reductions, plus 8 irreducibility iterations
   (`irredFuel` (17)/2 = 8, each a `powMod` by p=7 and a
   `gcdPoly`). Binary exponentiation keeps this polynomial in
   deg, not in the exponent — no unary blowup on its face —
   but kernel reduction of structural-recursion equation
   lemmas (`trim/addMod/mulMod/modFuel` pattern matches),
   `List.all/map/contains`, BEq instances, and Int literal
   handling in `intCoeffMod` is unmeasured. First measurement
   is main's serialized check; do not pre-price it as cheap.
   If it stalls, the split point is per-row `rows_ok` (the
   p=7 deg-17 row isolated) via the generator, never hand-edit.
2. **No case-enumeration decide.** `ker_trivial` is proved by
   induction, not by deciding over 1024 exponents; `inv_ok`
   is a 10×10 mask computation. This is the right shape and
   generalises; keep it.
3. **`shape_ok` statement embeds `decide (m < 1024)`** inside
   `List.all` (584–585): kernel must reduce those instances
   too, but over 10-element lists — negligible, noted only so
   the statement isn't misread as pure Prop conjunction.
4. **Core-name pin risk (elaboration, not decide).** With no
   imports, `simp [dotF, ih]`, `simp only [List.map_cons,
   List.mem_cons]`, `omega`, `Bool.xor` rely on core names/
   simp sets at the pinned toolchain. A pin move can break
   elaboration before any decide runs; failure there is not
   evidence about decide cost (agents.md rule).
5. **Fuel bounds are asserted, not proved.** `powMod` fuel 64
   vs the `rowOk` guard `p^deg ≤ 2^64` (symbol exponent
   < 2^63, so 64 halvings suffice — arithmetic checks out
   statically); `monicPoly` inverse fuel 16 vs p ≤ 2000
   (exponent p−2 < 2^11, suffices); `gcdPoly` fuel
   `h.length + 1`. All consistent on inspection, but the
   *semantic* claims (Fermat inverse needs prime p; gcd/
   irreducibility correctness; symbol = Legendre with the
   inverse-of-two scaling) are not theorems in this file.
   Degree-1 rows: `irreducible` is vacuous
   (`irredFuel 0 = true`) — mathematically fine for linear h,
   still semantic debt for the labelled layer.
6. **`rowOk` does not check** primality of p, p ∤ coefficient
   denominators, unit identification, Dedekind hypotheses
   beyond the listed guards, or any delta bound. Header says
   so explicitly. `rows_ok = true` therefore certifies only
   that this Bool computation returns true on transcribed
   data.

## 5. Header ceiling (lines 1–67)

Complete and internally consistent. It states: sole writer
`drafts/gen_phi_bridge.py` selector t10, do-not-hand-edit, log
row order never sorted; both pinned inputs with sha256 — both
re-hashed at audit time and **match** the files on disk
(`delta_unit_legendre_t10_20261220.log` `6f83fec2…918c`,
`t10_selmer_fast_v3.json` `339fa5af…cdaf`); RESULT line quoted
with quote characters removed, flagged as not verbatim
(`rank=10 dunit_hi=0 rows=10 pmax_used=19 GRH_class=open
slack=5`); ceiling whole — delta_unit ≤ 0 conditional on absent
labelled inputs, delta_class open at slack 5 with conditional
shave-of-3 owed, rank use provisional on unit-identification and
true-generator fields, sigma/cond2 route not de-conditioned,
GRH label unmoved, no total-delta / GRH-removed / closed-t10
claim, zero submittable bytes until the acceptance gate;
packaging decision (scaled coefficients as unidentified
transcribed data, no corollary quotable without the
identification field); owed labelled fields enumerated
(unit identification, Dedekind rows, symbol-is-Legendre incl.
inverse-of-two, delta_unit bound with rank/torsion accounting),
types to be written/reviewed before statement;
generator-asserted items named (p prime, p ∤ denominators,
denominators ⊆ {1,2} so p odd covers it at t10); inverse-witness
orientation spelled out and matching `inv_ok`/`comboF` as
emitted.

Minor header gaps (not ceiling breaches): no as-of date, no
generator sha/version, no Lean toolchain pin, no check status
(correctly not claimed — but a reader cannot tell from the file
whether it has ever been checked; that lives in check logs);
`t10index=512`, `t10Sfin`, `t10slackB=5` are bare defs whose
semantics (index, finite S, slack) are only recoverable from
the RESULT line and `rowOk` usage. If the generator is touched
again, glossing those three in the header is the cheapest fix —
via generator only.

## 6. What remains owed (unchanged by this audit)

Main's serialized Lean check (first `rows_ok` kernel-cost
measurement) + scratch `#print axioms` gate; the four labelled
fields with reviewed types; delta_class at t10; acceptance gate
before any submittable bytes. This audit moves none of those.

## Friction footer

- Friction: `decide` grep counts (14) overstate tactic decides
  (5) because `rowOk`/`modFuel`/`shape_ok` embed `Decidable`
  terms; a naive forbidden/plain-decide gate would false-alarm.
  Smallest rule: gates grep `by decide` / line-initial tactic
  position for the spelling check, and report instance-term
  `decide` separately. Measure: next phi static audit reports
  both counts distinctly (this one does).
- Friction: header carries no check status or toolchain pin, so
  static audit had to re-hash pins and still cannot state
  checked/unchecked from the file. Smallest rule: generator
  header gains one line naming toolchain pin + "unchecked at
  emit; check log is the authority" — generator edit only,
  next emit. Measure: next emitted bridge header contains it.
- No Lean/CAS/git run in this slot, per scope; all cost claims
  above are static pricing, explicitly unmeasured.
