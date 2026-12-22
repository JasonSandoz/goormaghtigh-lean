# swarm117 lane119 moonshot56 — Bost–Connes / KMS-state explicit class field for delta_class

One new moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git.

## Distinctness

Checked titles of `drafts/swarm117_moonshot{1..50}.md` (present subset),
`drafts/theories/` (t01–t25) and `drafts/theories2/` (t01–t25, i.e. the
B1–B50 range as represented there). Grep for
`bost|connes|KMS|noncommutative` over those files: only hit is
moonshot34 (free probability / noncommutative probability space), which
is a different subject. Nearest neighbours: theories T24 (analytic
class number, residue × regulator), theories2 t16 (Stark units /
`L'(0)`), t25 (Galois group `S_{2t-1}` + H¹ bound), moonshot9/14
(index calculus / quantum class group). None is the operator-algebraic
Bost–Connes system. This lane is that system specifically.

## The moonshot

H2 state aimed at: `delta_class` unpaid on the hard slices
(t17/t18/C19 span gap 1, GRH-conditional class-group input), where
`C_t: X² = 4R_{2t}(y) − 3`, `f_t(y) = 4y^{2t−1} + … + 4y + 1`,
`(y−1)f_t(y) = 4y^{2t} − 3y − 1`, `K_t = Q(θ)`, `f_t(θ)=0`.

Claim: run a Bost–Connes-type quantum statistical mechanical system
whose extremal KMS states at inverse temperature `β → ∞` (ground
states) are parametrised by the Galois group of the maximal abelian
extension, with expectation values of an arithmetic subalgebra landing
in that extension (for Q: partition function `ζ(β)`, ground states
↔ `Gal(Q^ab/Q)`, values in `Q^ab` via cyclotomic units — explicit
class field theory for Q). Either (a) the Q-system manufactures the
units / divisor data H2 needs, or (b) a `K_t`-system (partition
function `ζ_{K_t}(β)`, ground states ↔ `Gal(K_t^ab/K_t)`) reads off
`Cl(K_t)` / pays `delta_class` with no GRH, no Poitou, no
`bnfcertify`.

## Cheap test (run, python3/sympy, seconds)

Two necessary conditions, both fail — one for each variant.

1. **Q-system cannot reach `K_t` (output is abelian, `K_t` is not).**
   Every Bost–Connes ground-state value lies in `Q^ab`; if `K_t` were
   contained in an abelian extension of Q, `Gal(f_t/Q)` would be
   abelian. It is not, certified cheaply from mod-`p` factorisation
   types of `f_t` (Dedekind: factor degrees = Frobenius cycle type):

   | slice | p | factor degrees | p | factor degrees |
   |---|---|---|---|---|
   | t17 (n=33) | 13 | [21, 12] | 23 | [28, 5] |
   | t18 (n=35) | 13 | [22, 13] | 17 | [23, 8, 4] |
   | t19 (n=37) | 23 | [24, 10, 3] | 31 | [20, 11, 6] |

   Irreducibility: a Q-factor degree must be a subset-sum of the
   mod-`p` degrees for every `p`; the two rows per slice share only
   the subset-sum `n` itself (e.g. t17: {21,12,33} ∩ {28,5,33} =
   {33}), so `f_t` is irreducible, `Gal(f_t/Q)` transitive. A
   transitive abelian subgroup of `S_n` is regular of order `n`, so
   every Frobenius element would have all cycles of equal length —
   contradicted by e.g. [21, 12]. Hence `Gal(f_t/Q)` is nonabelian
   on all three hard slices, `K_t ⊄ Q^ab`, and variant (a) can see
   at most the maximal abelian subfield of the splitting field
   (at most quadratic if `Gal = S_n`, per theories2 t25 — i.e. the
   discriminant/parity data already banked). It produces no missing
   span vector and no `delta_class` information. (Sanity: `disc(f_t)`
   is a non-square for t=3..12, alternating sign, computed directly.)

2. **`K_t`-system is circular: it is T24 in operator-algebra dress.**
   For a general number field the Bost–Connes-type partition
   function is the Dedekind zeta `ζ_{K_t}(β)`, whose pole at `β=1`
   has residue `∝ h_{K_t} · R_{K_t}` (analytic class number
   formula). Extracting `h_{K_t}` / a `delta_class` bound from it
   is exactly theories T24, with the same GRH-conditional
   certification problem — the KMS formalism adds no error bound,
   no finite truncation certificate (the ground-state limit is
   `β → ∞`, the class-number data sits in the `β → 1⁺` pole), and
   no algorithm: the parametrisation of extremal ground states by
   `Gal(K_t^ab/K_t)` is a restatement of Artin reciprocity, and
   evaluating a ground state on the arithmetic subalgebra requires
   the Artin map / explicit class field for `K_t` as *input* —
   precisely what is not known (that is the `delta_class` problem).
   Formalising C*-algebras / KMS states in Lean is also strictly
   heavier than the analytic stack already priced in theories
   T01/T03, for zero additional arithmetic output.

## Verdict

**KILLED.** Variant (a) is structurally blind to `K_t`
(nonabelian Galois group vs abelian output, certified above);
variant (b) collapses to the already-tested analytic class number
route (T24) plus a circular appeal to explicit class field theory
for `K_t`. Pays 0 toward span gap / `delta_class` / saturation.
Do not re-dispatch as "Connes–Marcolli GL₂", "KMS/Stark", or
"noncommutative class field" — same two obstructions. Revival
condition: an explicit, finite, error-bounded construction of
ground-state values for a non-Galois field like `K_t` that does not
take the Artin map as input; none exists in the literature.

```
RESULT swarm117_moonshot56 theory=bost_connes_kms novel=1 gal_nonabelian_t17_t18_t19=1 kt_in_qab=0 kt_system_circular_T24=1 verdict=KILLED delta_paid=0 closes=0 EXIT:0
```

## Friction footer

- Friction: distinctness required scanning 50 moonshot titles plus
  theories/theories2 and grepping for near-synonyms; moonshot34's
  "noncommutative probability" is a false friend for
  "noncommutative geometry" and nearly caused a false distinctness
  rejection. Rule: grep distinctness on the mechanism's proper
  names (here `bost|connes|KMS`), not the umbrella adjective.
- Friction: `f_t`'s exact shape had to be recovered from
  theories2/t25.md rather than a single canonical slice-definition
  file. Rule: moonshot briefs should inline `C_t/f_t/K_t`
  definitions (as done above) so lanes don't re-derive them.
- No Lean/GHA/git used; only this file written.
