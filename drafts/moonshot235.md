# Moonshot235 — S-unit equation in `K=Q[z]/(g_{2t})` bypassing class group via explicit ambient units

Verdict: **KILLED** (exact test `drafts/moonshot235.py`, EXIT:0).
`delta_paid=0, closes=0`, H2 OPEN, C19 gap1 / t12 gap2 unchanged.
No commit, no local Lean.

## Duplicate check / pivot

S-unit routes are not new: theories2 t05/t09/t15 (S-unit in `Z[ω]` /
cyclotomic), moonshot20 (Belyi → S-unit, killed), moonshot195
(norm/S-unit circularity, killed), and `drafts/design_delta_class_fix.md`
already states the exact sequence below and "immunity iff
δ_class=0; no bypass". The assigned variant — descent field
`K=Q[z]/(g_{2t})`, `g_{2t}=z^{2t-1}+4(z^{2t-2}+…+1)`, plus explicit
ambient units full-rank and q-pure for q≤31 (index factor ≥37 open) —
is the only untested combination, so the test targets exactly the
claimed implication: *unit completeness/purity ⇒ descent classes are
captured by explicit S-units, no class group needed.* It is false.

## The reformulation, and where it breaks

Curve `X²=f_t(y)=4R_{2t}(y)-3`, descent element `α=1-yz∈K`.
Exact (script, t=3..19): `N_{K/Q}(α)=y^{2t-1}g_{2t}(1/y)=f_t(y)`,
`N(z)=-4`, `z^{2t-1}(z+3)=4`. A point gives `N(α)=X²` and
`[α]∈K(S,2)` for S above the descent primes. Two forms of the hope:

1. **Naive unit equation** `α+yz=1` with α, yz fixed-S units.
   Dead: S would have to grow with y. At t12 and C19, `5∉descentPrimes`
   yet (script) `N(5z)=-4·5^{2t-1}` and `N(1-5z)=f_t(5)` has
   outside-descent prime factors (t12: 43, 223, 1094801, 1892563;
   C19: 7², 11, 659, 1889, 3407, 15761, 3365711369). So neither
   summand is an S-unit for the fixed descent S as a function of y;
   on a solution the norm being a square removes only the norm-level
   obstruction, not the element-level one in (2).

2. **Sophisticated form** `α=s·β²`, s in the explicit ambient span,
   β∈K — then expand / Baker / sieve in explicit generators.
   This is exactly the fake-Selmer assumption, and unit purity does
   not imply it. The governing exact sequence
   (`design_delta_class_fix.md:30`) is

   ```
   0 → U_S/U_S² → K(S,2) → Cl_S(K)[2] → 0.
   ```

   Explicit ambient units (even granting the full `U_S/U_S²`, which
   is stronger than q-pure ordinary units) span only the left term.
   The cokernel `Cl_S(K)[2]` is precisely δ_class. Of "q-pure ≤31"
   only q=2 can matter mod squares (index-m subgroup maps isomorphically
   mod 2 iff m odd; odd index factors, incl. the open ≥37 factor if
   odd, are invisible to a 2-descent), and 2-purity of units says
   nothing about 2-torsion in the class group. Dimension count from
   the exports (script): t12 ambientDim=39=12+27, C19
   ambientDim=52=19+33, i.e. ambient = `t+|S_K| = dim U_S/U_S²`;
   granting it full, `dim K(S,2)=ambientDim+dim Cl_S(K)[2]`. Any true
   Cl_S[2] class is a descent class no explicit S-unit span contains,
   however pure the units — so assuming `[α]` is captured assumes
   the δ_class vanishing for that class. Circular, not a bypass.

## Exact counterexample to the implication

`K₀=Q(√-5)`, S=∅ (script-verified): units are exactly `{±1}`
(`a²+5b²=1`), so explicit units are complete, full-rank, index 1,
q-pure for every q. Yet `[2]∈K₀(∅,2)∖{±1}` mod squares:
`(2)=𝔭₂²` for `𝔭₂=(2,1+√-5)` (generators of 𝔭₂² are
`4, 2(1+√-5), -4+2√-5`, all in `(2)`, and norms agree: 4=|N(2)|),
so all valuations of 2 are even and `N(2)=4`; but `2=±(a+b√-5)²`,
a,b∈Q, forces `ab=0` and `a²=±2` or `b²=∓2/5`, none a rational
square. Defect 1, entirely class-group (`Cl[2]`), with unit defect 0.
This is the δ=δ_unit+δ_class split (`delta_unit_results.md` §3) in
miniature: δ_unit=0 everywhere in H2 already, and it has never paid
δ_class. The special shape of `g_{2t}` (the `z^{2t-1}(z+3)=4`
relation) is a unit/S-unit relation inside the left term; it does
not touch the cokernel.

## Salvage / revival condition

None new. `α=sβ²` with s ranging over explicit kernel representatives
(kerDim 7 at t12, 6 at C19) is the existing conditional descent;
solving the resulting Thue/S-unit systems is existing work, valid
only modulo δ_class=0 (or a per-class immunity proof, already known
equivalent to δ_class=0). Revival would require an explicit element
of K(S,2) provably outside the ambient span at a hard slice — that
would *measure* δ_class>0, the opposite of a bypass — or a proof
Cl_S(K)[2]=0, which is δ_class itself (certify/BDDF/Poitou lanes).

```
RESULT moonshot235 sunit_bypass=0 naive_fixedS=0 toy_defect=1 units_index=1 cokernel=Cl_S[2] delta_paid=0 closes=0 live=0
EXIT:0
```

## Friction footer

- Trouble: brief's "ambient units q-pure≤31" is ambiguous between
  ordinary units and the full S-unit ambient; tested the stronger
  reading (grant full `U_S/U_S²`) so the kill covers both.
- Trouble: first factorisation pass grouped a composite remainder
  with a spurious exponent; raised trial bound and re-ran — parent
  rule: never print factor exponents from a capped trial division
  without a primality check on the remainder.
- No Lean/git/heavy used; only `drafts/moonshot235.{py,md}` written.
