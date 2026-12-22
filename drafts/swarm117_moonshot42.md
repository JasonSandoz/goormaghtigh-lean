# swarm117 lane105 moonshot42 — QUBO / Ising ground-state encoding of the C19 missing generator

HEAD `acb792a`. One new moonshot, cheap test run, verdict **KILLED**
below. No Lean/GHA/git run; this note is the only repo write (test
script `/tmp/m42_test2.py`). **A killed moonshot is not progress:**
H2 OPEN, C19 span 5/6 (missing functional `c5+c6=1`), delta_paid=0,
closes=0, all GRH labels whole.

## Distinctness

Grep for `qubo|ising model|quantum anneal|d-wave` over
`theories-h2.md`, `master-theory.md`, `drafts/theories/t01–t25`,
`drafts/theories2/t01–t25`, `drafts/swarm117_moonshot*.md`: **0 hits**.
Not B1–B50 (no optimisation-hardware encoding there), and distinct
from swarm117 moonshots 1–38 present in `drafts/`: moonshot2 was
stochastic local search over a Legendre-symbol *fitness* (landscape
pseudorandom, killed); moonshot7 CDCL/SMT bit-blasting; moonshot13/14
quantum search / class group. This lane is different in kind: an
*exact* quadratic pseudo-boolean (QUBO/Ising) Hamiltonian whose
ground state is by construction a closing generator, handed to an
annealer (quantum or classical) — no fitness proxy, no Grover oracle.

## The moonshot

C19: `X² = f(y)`, `f = 1+4y+…+4y³⁷`, genus 18. A closing generator
is a monic Mumford `u` (deg `m ≤ 18`, `u | v²−f`) with kernel coords
`c5+c6=1`; necessary condition: `Res(u,f) = Norm(f mod u)` is a
rational square. Encode coefficients `c₀..c_{m−1} ∈ [−3,3]` in
3 bits each (offset binary, `n=3m` binary vars), introduce `s` with
penalty `H = (Res(u,f) − s²)²` (plus box/coordinate penalties), and
quadratize `H` into a QUBO. Ground state energy 0 ⟺ exact hit;
annealing supposedly tunnels/relaxes over the `7¹⁴ ≈ 6.8×10¹¹`
deg-14 box that enumeration cannot staff. If quadratization were
small and coefficients tame, this would be a genuinely new search
primitive for the last span gap (and t17/t18 analogues).

## Cheap test (run here, python3+sympy, EXIT:0)

1. **Degree obstruction (exact, not empirical).** `Res(u,f)` is a
   Sylvester determinant of size `m+37` with 37 rows containing the
   `u`-coefficients, so as a polynomial in `c₀..c_{m−1}` it has total
   degree ≤ 37, and the penalty `H=(Res−s²)²` has degree ≤ 74. A QUBO
   is degree 2. Quadratization must therefore replace high-degree
   monomials by ancilla chains; the monomial budget alone is
   `C(m+37,37)` = 3.8×10⁷ (m=7), 1.3×10¹² (m=14), 1.4×10¹⁴ (m=18),
   against only `C(3m,2)` = 210 / 861 / 1431 native quadratic terms.
   Even with maximal subproduct sharing, ancilla count is driven by
   the arithmetic, not the 42–54 decision variables.
2. **Magnitude / precision obstruction (measured).** Random
   `c ∈ [−3,3]^m`, 20 samples each: `|Res(u,f)|` bit-length
   min/med/max = 73/88/118 (m=7), 96/119/129 (m=14), 118/132/147
   (m=18). So `s` needs ~60–74 extra binary variables, and `H` has
   coefficients up to ~2²⁶⁰ while the gap that distinguishes a hit
   (`H=0`) from the nearest miss is 1. Any fixed-precision annealer
   sees a Hamiltonian whose meaningful dynamic range is ~260 bits;
   rescaling to hardware coefficient precision erases exactly the
   low-order bits that encode squareness. This is the standard
   binary-arithmetic QUBO failure (carry weights `2^k`), here with
   k up to ~130, not a tuning problem.
3. **Circuit-encoding rescue also fails on size (estimate).**
   Encoding `Res` as a bit-level arithmetic circuit instead of a
   polynomial: an `m×m` determinant (norm matrix) is ~`m³` ≈ 2744
   multiplications (m=14) with intermediates up to ~130 bits, i.e.
   order 2744·130² ≈ 5×10⁷ bit-gates, each needing ancilla(s) plus
   penalty weights spanning the same 2¹³⁰ hierarchy to enforce
   carries. No annealer (and no exact QUBO solver, which is just
   NP-hard search with worse structure than moonshot7's CDCL)
   absorbs 10⁷ ancillas with 130-bit penalty hierarchy.
4. **Mod-p screen variant is worse, not better.** Replacing the
   square condition by Legendre screens `(Res/p)=1` gives, as a
   polynomial, `Res^((p−1)/2) mod p`: degree ≤ 1850 in `c` for
   p=101, ≤ 3626 for p=197 (capped only by the 42 binary variables
   after `x²=x` reduction — i.e. essentially every monomial of the
   42 vars appears). There is no low-degree pseudo-boolean form of
   the screen for the annealer to exploit; this also explains
   moonshot2's pseudorandom landscape from the encoding side.

## Verdict

**KILLED.** The exact condition is degree-37/74 with ~130-bit
values; QUBO form requires either astronomically many monomials or
~10⁷ circuit ancillas, and in both forms a ~2²⁶⁰ coefficient dynamic
range against a unit gap. Annealing hardware precision and exact
QUBO solving both fail for structural reasons, independent of
annealer quality or schedule. No live residue: a QUBO encoding of a
*known* hit is a certificate no smaller than the hit itself.
C19 span remains 5/6, delta_paid=0, closes=0; nothing here moves
delta_class, Coleman fusion, or saturation.

## Friction footer

- Friction: first cheap test (symbolic `resultant` with indeterminate
  coefficients, m up to 7) ran >80 s with no output and had to be
  killed; the Sylvester row-count gives the degree bound for free
  and numeric resultants give magnitudes in <1 s.
- Fix/rule: for moonshot cheap tests, bound degree/size
  combinatorially and sample numerically *before* any symbolic
  elimination with indeterminate coefficients; cap symbolic runs
  with `timeout` in the same command.
- Distinctness grep must use word-boundary patterns (`ising` alone
  matches "raising" 23×); `qubo|ising model|quantum anneal|d-wave`
  gave the true 0.
