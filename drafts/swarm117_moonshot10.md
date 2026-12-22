# swarm117 lane53 moonshot10 — Mason–Stothers (function-field abc) + transfer

HEAD `acb792a`. One new moonshot, cheap test run, verdict below.
No Lean/GHA/git run; this note is the only repo write (test script
in `/tmp`). **A killed moonshot is not progress:** H2 OPEN,
delta_paid=0, closes=0, all GRH labels whole.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25`,
`drafts/batchP*.md`, `drafts/b26_*.py` (B26–B50 headers), and
`drafts/swarm117_moonshot*.md` for: `Mason`, `Stothers`,
`function-field ABC`, `polynomial ABC`. **Zero hits.**
Adjacent but distinct, already listed: abc **over Z** as an
external/conjectural import (`theories-h2.md` M17.2 and its
"Moonshot 2 — Import explicit abc", incl. the 6-tower constant
kill). This is not that: Mason–Stothers is a *theorem*
(elementary Wronskian/derivative proof, Lean-cheap in principle),
so the proposal is to run it in a function field and *transfer*
the bound back to integer points, with no conjectural import.
Distinct from swarm117 moonshots 1–7,9 (square sieve, GA search,
determinant method, Vieta jumping, closed-point/Wagner, affine
sieve, CDCL/SMT, NFS index calculus; moonshot8 absent at
writing): no characters, no search, no auxiliary polynomial —
a derivative/ramification inequality plus a specialization step.

## The moonshot

H2 slice `t≥3`: `1+x+x² = R_{2t}(y)`, i.e.

  `1 + (y−1)·R_{2t}(y) = y^{2t}`,   `X² = f_t(y) := 4R_{2t}(y) − 3`.

Mason–Stothers: for coprime polynomials `a+b=c` over C, not all
constant, `max deg ≤ N₀(abc) − 1`, `N₀` = number of distinct
roots. It is the proved function-field abc, and its proof is one
Wronskian. Hope: realise a putative integer solution inside a
polynomial identity — e.g. a nonconstant lift `Y(T), X(T)` with
`X(T)² = f_t(Y(T))` and `Y(0)=y` (spreading out / deformation),
or apply Mason in `Q(C_t)` to `1 + (Y−1)R_{2t}(Y) = Y^{2t}` with
`Y` the coordinate function — and read off a degree/height bound
that excludes large `y`, bypassing Selmer/Coleman/delta.

## Cheap test (run, exact)

Script `/tmp/moonshot10_test.py` (exact counts; separability via
sympy discriminant). Two computations:

1. **Slack of Mason on the repunit triple.** With `Y=T^n`,
   `a=1, b=Y^{2t}−1, c=Y^{2t}`: `deg c = 2tn`, and
   `N₀(abc) = 2tn+1` exactly (roots of `T^{2tn}−1` are simple in
   char 0, plus `T=0`). Hence Mason reads `2tn ≤ 2tn`:
   **slack = 0 for every t=3..19, n=1..8** (min slack over the
   grid: 0). The inequality is saturated by the very triple H2
   produces; there is no margin to spend. For general `Y` of
   degree `n`, `N₀ ≤ (2t+1)n` gives slack at most `n−1`, and
   getting a contradiction would need ≥n root collisions in the
   fibres of `Y` over `0` and the `2t`-th roots of unity —
   collisions Riemann–Hurwitz does not force (budget `2n−2`,
   spendable elsewhere; `Y=T^n` realises exactly the `n−1`
   collisions that saturate the bound).
2. **Mason in `Q(C_t)` is Riemann–Hurwitz.** `f_t` is separable
   for all t=3..19 (discriminant ≠ 0, checked exactly), so
   `Y : C_t → P¹` (degree 2) ramifies exactly at the `2t−1`
   roots of `f_t` plus ∞: `2t` ramification points,
   `2g−2 = −4 + 2t`, `g = t−1` — an identity at every t
   (t=19: g=18, 38 points, 34=34). The function-field abc on
   `C_t` returns the genus we already know and nothing about
   integral points.

## Why transfer cannot rescue it

- A nonconstant polynomial lift `X(T)² = f_t(Y(T))` is a
  nonconstant morphism `A¹ → C_t`, extending to `P¹ → C_t`;
  impossible for `g = t−1 ≥ 2`. So the only polynomial
  "solutions" are constants — exactly where Mason's hypothesis
  (not all constant) fails. The lift the moonshot needs is
  ruled out by genus, before any inequality.
- Spreading out an integer point gives a section over
  `Spec Z[1/N]`, not a `Q(T)`-identity; there is no derivation
  on the number field `Q(x,y)=Q` for the Wronskian step, and
  mod-p/Frobenius lifts are constant in `T` for the same reason.
- What remains after removing the transfer is abc over Z,
  which is already listed (M17.2 / theories-h2 Moonshot 2) with
  its own kill (6-tower constant); re-deriving it from Mason
  would be a proof of abc, not an H2 shortcut.

## Verdict

**KILLED, in principle, not just in constants.** Mechanism is
new to the theories/B1–B50 and swarm117 moonshot lists, but
Mason is saturated (slack exactly 0) on the H2 triple, its
`Q(C_t)` form is the Riemann–Hurwitz tautology `g=t−1`, and the
specialization/lift needed to reach integer points is blocked
by genus ≥ 2. Do not staff. Zero progress: no slice moved,
delta_paid=0, closes=0.

`RESULT swarm117_moonshot10 theory=mason_stothers_transfer novel=1 slack_t3_19_n1_8=0 f_separable_t3_19=1 genus_identity=1 lift_blocked_by_genus=1 verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Parallel-lane collision risk is real: moonshot7 (SAT) and
  moonshot9 (NFS) landed *during* this lane's novelty grep, and
  moonshot8 was still absent at writing — novelty claims in
  this swarm are time-stamped facts, not stable ones. Rule:
  re-`ls drafts/swarm117_moonshot*.md` immediately before
  writing, and state which lanes were absent at writing.
- Adjacency trap: `abc` greps hit theories-h2 M17.2 heavily;
  only the qualified terms (`Mason`, `Stothers`,
  `function-field ABC`) separate this mechanism from the listed
  abc-over-Z import. Rule: novelty grep must include the
  mechanism's proper names, not just the family keyword, and
  the note must cite the adjacent listed item explicitly.
- Guessed: nothing computational; slack/separability/genus
  numbers are from the run quoted. The genus obstruction to
  `P¹ → C_t` is standard (nonconstant map from P¹ forces
  g=0) and stated without a checked reference — adequate for
  a kill, do not quote as a repo-verified lemma.
