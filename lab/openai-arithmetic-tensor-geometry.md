# OpenAI arithmetic tensor geometry — research note

Date: 2026-12-16. Sources: Jay's uploaded paper `~/workspace/user/files/paper__2.pdf`
(OpenAI, "Arithmetic tensor geometry", Dec 9 2026, 104 pp.), local sparse clone
`~/workspace/magic-squares/openai-math-lean` (CONTENTS.md, history.md, lean/docs/382.md,
lean/docs/385.md, grep only — no compilation), web search. Read-only; nothing submitted.

## What it is

Arithmetic tensor geometry is OpenAI's name (family 382, Dec 11–12 2026 drop) for an
arithmetic extension of the Nov 24 "Euclidean geometry in the asymptotic spectrum of
tensors": place tensor factors at points of a plane, price a shared index by half the
perimeter of the convex hull of its points times log of alphabet size (a wire between
two points costs its length; a bit shared by a unit equilateral triangle's vertices
costs 3/2). The arithmetic step: the lower bound is stable under two simultaneous
errors — small in Euclidean norm at one embedding, and divisible by a power of 2 —
which is what a field-trace argument produces. That stability is the bridge from
tensor-network lower bounds (matrix multiplication exponent 9/4 in the companion
paper, tripod geometry) to Diophantine approximation / transcendence.

## The paper (104 pp.)

- **Thm 1.1 (two-error bound).** Compatible planar spectral functionals H with
  H(D_I(d)) = Δ(I) log d exist; for Y a product of shared indices and a decomposition
  Y = Z + G + L with Z ∈ 2^{-b}Z, G ∈ 2^q Z entrywise, α = log(1+3‖L‖_F/‖Y‖_F),
  β = b/(b+q): (1−α−β)P(Y) − P(Z) ≤ (α+β)·diam(S)·log D_Y + Δ(S)·log 3, where P is
  the pointwise supremum over compatible systems. Norm of G arbitrary; L need not
  respect the congruence.
- **Cor 1.2 (per copy).** Y^{⊗n} = Z_n + G_n + L_n with b_n/q_n → 0 and relative norm
  error → 0 implies lim inf P(Z_n)/n ≥ w(Y); a sum of 2^{o(n)} wire-product
  restrictions has a summand of weighted wire length ≥ n·w(Y) − o(n). Triangle:
  sharing n bits at three vertices needs 3n/2 − o(n) wire capacity somewhere.
  Cut ranks miss this (little Coppersmith–Winograd comparison).
- **Thm 16.4 (archimedean transfer).** No sequence of tensors T over a number field K,
  size ≤ H, very close to target X at one embedding ι, admitting at other archimedean
  places of total weight ρ approximations to Q bits by polynomial certificates with
  spectral bound w − g, when ρQ ≥ H/g^4 (plus size/accuracy/growth conditions and
  w+1 certificates at all embeddings). Congruence variant included.
- **Thm 16.7 (finite-prime transfer).** Same shape at places above a fixed prime:
  p-adic approximation by polynomial tensors + complex-sheet interpolation to recover
  certificate bounds; Q/P superpolynomial. Includes p = 2.
- **Matrix multiplication:** mentioned as companion application ([33] in paper):
  tripod with three unit arms, exponent 9/4 lower bound; this paper returns to the
  planar question. Not proved here.

Proof architecture: Part I spectral functionals, Part II two-error stability
(lattice box, boundary contraction), Part III geometric spaces by induction on
dimension, §16 trace transfer.

## Claims built on it (manuscript claims, unverified by us)

Family 382 (8 papers): Schanuel over ℂ and p-adic, e/π algebraic independence, four
exponentials, Tarski decidability via Macintyre–Wilkie, π,ζ(3),ζ(5),… independence,
Zagier MZV dimension, Mumford–Tate, Leopoldt, Gross–Kuz'min.
Family 385 (Dec 14): Beal, FLT, Nagell–Ljunggren, signed Catalan, Erdős–Mollin–Walsh
— "height inequalities from arithmetic tensor geometry."
Family 383: effective abc. Family 384: ERH.
All credited to an unnamed internal model; README: raw research data, some
unformalized results could have issues.

## Lean formalization status (grep only, no compile)

- lean/docs/382.md: Lean claimed to prove Schanuel (complex + p-adic), four
  exponentials, Leopoldt/Gross–Kuz'min rank formulas, odd-zeta independence, Hoffman
  basis/Zagier, period approximation, subspace theorem. **Comparator statements do
  NOT cover this paper's general tensor bounds** (Thm 1.1/16.4/16.7), adelic Hodge
  comparison, monodromy, Mumford–Tate, decidability. So the ATG paper itself is not
  formalized as stated; downstream consequences are claimed formalized.
- ComparatorChallenges/Schanuel.lean: statement + sorry placeholder (by design).
  OAI/NumberTheory/Transcendence/Schanuel.lean: 17-line wrapper, 0 sorry.
  Transcendence tree: 11,725 Lean files; targeted sorry grep found no nonzero hits
  before timeout (incomplete). Prior audit: whole OAI library 211,584 files, exactly
  5 with sorry, none in NumberTheory; grep ≠ compilation.
- Beal tree 655 files 0 sorry (prior audit); docs/385 scope = Beal/FLT only, other
  three papers' main results not covered.

## Verification status

Established: papers exist, statements as above, Lean trees exist with near-zero
sorry by grep. Unverified: manuscript proofs (no peer review), Lean compilation by
us, statement faithfulness of Comparator targets, whether formalized downstream
results actually route through ATG or a different argument (Beal Lean proof
explicitly differs from its paper).

## Relevance to Goormaghtigh H1

Direct: none usable. H1 residue is 64 composite bases a∈[3,100], R_M(a)=b²+b+1,
M odd ≥15 — fixed-base exponential Diophantine, killed by Le/BS-type results, not
transcendence. Indirect: family 385's Nagell–Ljunggren claim is adjacent
(repunit = perfect power) but prior verdict stands: 3-fullness fails for
Goormaghtigh, manuscript-only, no Lean-usable ingredient; abc (383) already assessed
infeasible to vendor. ATG height inequalities are the claimed engine behind
Beal/NL; if ever formalized at usable scale they'd be a labelled-leaf citation at
best, like Alpöge. No change to BGK + BS-leaf route.
