# swarm117 lane107 moonshot44 — Slice rank / Croot–Lev–Pach polynomial method for the missing span vector

HEAD `acb792a`. One new moonshot, cheap test run, verdict **KILLED**
below. No Lean/GHA/git run; this note is the only repo write (test
script `/tmp/m44_test.py`). **A killed moonshot is not progress:**
H2 OPEN, span gaps unchanged (t12 6/7, t17 4/5, t18 10/11, C19 5/6),
delta_paid=0, closes=0, all GRH labels whole.

## Distinctness

Not in theories t01–t25, theories2 t01–t25, B1–B50, batchP, or
swarm117 moonshots present in `drafts/` (1–10, 12–33, 36–38:
square sieve, GA, Bombieri–Pila, Vieta, Wagner, affine sieve, CDCL,
Coppersmith, NFS, Mason–Stothers, Gröbner/XL, quantum ×2, homotopy,
model theory, tensor network, ML, SOS/Lasserre, Belyi, digit DP,
ROBDD, dynamics, belief propagation, TMF, Khovanskii, ISD ×2,
Boolean Fourier, compressed sensing, LLL-local-lemma, CAD, A*,
TDA, e-graphs, theta/Kummer). Grep over those files plus
`theories-h2.md`/`master-theory.md`/`STATUS.md`:
`slice rank|cap set|croot|ellenberg|gijswijt` = **0 hits**.
("Polynomial method"/Stepanov auxiliary polynomials do occur —
that is the classical curve-points auxiliary-polynomial route,
already tested; slice rank is the tensor-diagonal method below,
a different mechanism with a different output type.)

## The idea (steelmanned)

Croot–Lev–Pach / Ellenberg–Gijswijt: for a cap set
A ⊆ F₃ⁿ (no 3-term progression), the tensor
T(a,b,c) = ∏ᵢ (1 − (aᵢ+bᵢ+cᵢ)²) restricted to A³ is the diagonal
tensor, whose slice rank is |A|; expanding T and grouping monomials
by degree gives slice rank ≤ 3·[x^{2n/3}](1+x+x²)ⁿ ≈ 2.756ⁿ,
beating 3ⁿ. Moonshot hope: encode the Mumford-coefficient box /
Selmer-coset search for the missing generator (e.g. C19, missing
functional `c5+c6=1`) as a pattern-free subset of F_qⁿ, and let a
slice-rank bound either (i) shrink the effective search space below
the box, or (ii) contradict the known orbit-divisor count unless a
new generator exists in the missing coset — forcing span closure
by counting rather than by search.

## Cheap test (`/tmp/m44_test.py`, exact integer/F₂ arithmetic)

1. **Characteristic-2 degeneracy (the actual setting).** The span
   problem lives over F₂ (Selmer kernel, missing functional
   `c5+c6=1`). There the progression equation degenerates:
   x − 2y + z = x + z, and a+a+b = b, so "no 3-term progression"
   is vacuous/false for every set of size ≥ 2 — there is no cap
   condition to feed the tensor. Direct check: the F₂ tensor
   T(a,b,c)=[a+b+c=0] on (F₂ⁿ)³ has flattening rank exactly 2ⁿ
   (full) for n=1,2,3,4 (ranks 2,4,8,16) — it is just the graph of
   addition, carrying no compression. The CLP monomial-degree
   saving is a q≥3 phenomenon (exponents up to q−1=2); at q=2
   exponents are 0/1 and the degree-truncation step has nothing
   to truncate against.
2. **Even the F₃ fantasy bound is useless at our sizes.** EG bound
   3·[x^{2n/3}](1+x+x²)ⁿ vs. the actual coefficient boxes:
   n=19 (C19-scale u-coefficients): bound 5.75×10⁷, but the whole
   F₂ box is only 2¹⁹ = 524,288 — the "bound" exceeds the search
   space by ~110×. n=37: bound 3.48×10¹⁵ vs. box 2³⁷≈1.37×10¹¹,
   worse. Per-coordinate base only improves 2.47→2.70 over
   n=10→100; the saving is asymptotic in n and our n≤37 with a
   binary (not ternary) alphabet, so it never bites. Lifting the
   mod-2 functional to mod 3 to access q=3 changes the problem:
   `c5+c6=1` over F₂ has no mod-3 shadow that certifies span.
3. **Wrong direction (fatal, independent of constants).** Slice
   rank produces an *upper* bound on a pattern-free set. We need
   the opposite: *existence/construction* of one element in an
   affine hyperplane ∩ Mumford variety, with a certificate
   (saturation/Coleman/delta still owed after any hit). An upper
   bound consistent with the known orbit divisors says nothing;
   an upper bound below their count would refute known data, not
   manufacture the missing generator. Variant (ii) above fails
   for the same reason: counting cannot force an element into a
   specific coset — the coset could be empty of *represented*
   divisors while the bound is satisfied by the known ones.

## Verdict

**KILLED.** Char-2 degeneracy kills the mechanism in the native
setting; the F₃ bound is ≥110× larger than the box at C19 scale;
and upper-bound technology cannot produce the owed generator or
certificate in any characteristic. Closes=0, no change to span
gaps, saturation, or delta_class. Do not re-propose slice-rank /
cap-set / CLP variants without (a) a q≥3-native formulation of
the span functional and (b) a lower-bound/construction output —
neither exists.

## Friction footer
- Friction: distinctness required grepping four corpora (theories,
  theories2, batchP, swarm117 moonshots) because no single ledger
  lists B1–B50 titles; moonshot numbering in `drafts/` is also
  non-contiguous (34/35/39–43 absent at HEAD, presumably in
  flight), so "distinct from swarm117 moonshots" could only be
  checked against files present. Smallest fix: one append-only
  moonshot ledger (title + verdict per lane) updated by each lane,
  as in `swarm116_moonshot_ledger.md`. Applied here by title+keyword
  grep and stating the checked set explicitly.
- No Lean/GHA/git touched; only this file written.
