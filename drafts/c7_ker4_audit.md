# C7 ker dim 4 audit — is it plausible, and what would it mean?

Date: 2026-12-19. Scope: no Lean/git/heavy CAS. Evidence:
`drafts/pari_20261219_c7_selmer_fast13.log` (M rank 14, ker
18x4, `Md0 = 0`, spans 6/2/2/3 met, RESULT FAIL rank != 17),
`drafts/wall1_c7_selmer_pipeline.md`,
`drafts/wall1_fake_selmer_reconstruction.md`,
`drafts/c7_rank14_audit.md`, `drafts/c7_iso_constraints_audit.md`.
Light Python F2 rank recomputation from the logged M only.
Nothing committed.

## 1. The arithmetic frame (all verified, none of it is the issue)

- Field K = Q[z]/(z^13 + 4(z^12+...+1)), signature (1,6),
  unit rank 6, ramified {2,17,P}, P = 30337082355658157,
  h_K = 1 CERTIFIED (bnfcertify = 1).
- S_fin = {2,3,17,P} (3 is a safety/anchor prime, not bad:
  disc(f) = 17P), |S_K| = 1+3+3+4 = 11.
- Ambient dim: dim U_S/U_S^2 = (6 units + 1 torsion) + 11
  S-primes = 18. Since Cl_K = 1 certified, Cl_S[2] = 0,
  K(S,2) = U_S, ker psi = 0: fake = true in this
  normalisation, no class-group unknown. Ambient 18 is
  solid; ker 4 is not an ambient-dimension artefact.
- Rows: norm 5 (sign + v_p for p in S_fin; rank 5 logged)
  + local targets 6/2/2/3 = 13, from
  dim Im delta_v = (dim ker N_v)/2 with
  dim K_v*/sq = 15/6/6/8 and norm surjective onto
  Q_v*/sq (dim 3 at v=2, dim 2 odd). Total 18 rows.
- Expected: rank 17, ker 1 = <d0>, one row dependence
  (global reciprocity). Observed: rank 14, ker 4, i.e.
  three excess dependencies / three extra ambient classes
  passing every imposed row. d0 in ker M is verified in
  fast13 (`Md0 = 0`), so the matrix is not grossly wrong:
  it kills the known class's complement partially and
  spares d0 exactly as required.

## 2. Provenance of expected s = 1: brief claim, never computed

`dim Sel = 1` for C7 is an external brief claim, not in the
repo at head and not computed anywhere in this session
(reconstruction section 6: "t = 7: brief claim is
dim Sel = 1 outright"; pipeline header: "Expected:
dim Sel_fake = dim Sel = 1"). What is actually established:

- rank >= 1 (D0 non-torsion, delta(D0) = -z, N(-z) = 4),
  J(Q)[2] = 0 (f irreducible, odd degree), so
  dim Sel = rank + dim Sha[2] >= 1 with equality iff
  rank = 1 and Sha[2] = 0. Neither is known.
- h_K = 1 certifies the ambient (fake = true), not the
  local-condition cut. It removes ker psi, nothing else.
- The C13/C19 brief fake dims 3/6 have the same status
  (unverified, normalisation unpinned); C7 was designated
  calibration curve precisely because its brief claim is
  sharpest, not because it is evidence.

So s = 1 is a hypothesis the exporter was built to test,
with the assert rank == 17 encoding it. Ker 4 does not
contradict any proved fact. It contradicts the brief.

## 3. Is ker 4 plausible as the true Selmer dimension?

Mathematically: yes, a priori. dim Sel = 4 would mean
rank + dim Sha[2] = 4 (J[2] = 0), e.g. rank 1 + Sha[2]
dim 3, rank 2 + 2, rank 4 + 0 — all unremarkable for a
genus-6 Jacobian; nothing (parity, analytic rank, known
points: exactly (0,0),(0,-1),inf known) excludes it.
Note 4 = t - 3 exactly: even if genuine, C7 would sit
exactly at the Exact-3 threshold dim Sel <= 4, not beyond
it — the Coleman/Stoll route would need the equality-case
arithmetic redone (annihilator existence is then a
per-row empirical question, cf. A(2) gate), but the curve
would not be dead. Rank 4 = g - 2 still leaves
dim Ann >= 2 if Sha[2] = 0; the dangerous sub-case is
rank 4 with the gate functional vanishing on Ann, which
is checkable only from exported rows.

As a reading of the current matrix: not yet. Ker 4 is the
kernel of the imposed rows, and the imposed rows are not
all proved local conditions, in both directions:

- Too weak (ker overestimates Sel): 5 of 13 local rows are
  iso-completed (v=2: 3 of 6; v=3: 2 of 2, point span 0),
  chosen in *some* maximal isotropic of ker N_v, not
  proved in Im delta_v (rank14 audit section 2). Dependent
  or wrong-isotropic rows impose less than the true local
  condition, inflating ker. Odd-place iso rows were also
  under-constrained (norm set {-1,2,5} misses the
  uniformizer row; iso-constraints audit) — that error
  cuts the other way (rows possibly too strong, ker
  possibly deflated below true Sel, the false-s=1
  direction). Net: current ker 4 bounds true dim Sel
  from neither side.
- Block-cumulative ranks recomputed from logged M:
  norm 5, +v2 = 11 (full 6), +v3 = 12 (+1 of 2),
  +v17 = 13 (+1 of 2), +vP = 14 (+1 of 3). The deficit
  is exactly one per odd place — systematic, not random
  iso noise. Left dependencies (0-based rows; norm 0-4,
  v2 5-10, v3 11-12, v17 13-14, vP 15-17) include
  row5 = row13 (first v2 point row y0=0 equals first v17
  point row y0=0, both genuine point rows), so at least
  one excess dependence is among witness-backed rows and
  has a structural explanation to find (pairing against
  beta_{y0=0} = -theta at different places reproducing a
  common functional on the ambient space, e.g. a norm/sign
  functional, is the obvious candidate mechanism).
  Reciprocity predicts one global dependence total; one
  per odd place suggests the target table double-counts:
  rows = dim Im delta_v counts functionals on ker N_v,
  but restricted to the 18-dim ambient (already cut by
  5 norm rows to a 13-dim norm kernel), the odd-place
  functionals may each lose one dimension to the norm
  rows — i.e. expected rank may be 14 and ker 4 may be
  the *correct* output of a correct matrix, with the
  pipeline section 6 expectation (rank 17) being the
  error. This is now a live hypothesis, not a fallback:
  it predicts exactly the observed cumrank pattern
  5/11/12/13/14 and the row5 = row13 identity. But the
  minimal-S submatrix check (section 4.1, done) gives
  ker 4 not ker 3, so double-counting alone does not
  explain all three excess dimensions.
- v=3 point span 0 remains unexplained (rank14 audit
  section 3): either ambient image at v=3 lies in
  Im delta_3 (then v=3 rows should contribute 0, not 1,
  and the count shifts again) or v=3 coords/Gram are
  degenerate (no spot-check line at v=3). Discriminator
  unchanged: direct nfhilbert row for y0=0 beta at v=3
  vs rowFast, full 18 entries.

## 4. Verdict and what decides it

Ker 4 is plausible three ways — genuine dim Sel = 4
(brief wrong), correct matrix with wrong rank-17
expectation (target double-count vs norm rows; currently
best fits the cumrank pattern), or artefact of iso rows /
v=3 degeneracy — and the present log cannot separate
them. Decisive, cheap, in order:

1. Minimal-S cross-check (pipeline section 6): S = {2,17,P},
   ambient 15, delete the three above-3 generator columns
   (gens 9-11) + v3 norm row + v3 local rows. DONE here
   in Python on logged M: 15x15 submatrix rank 11, ker 4.
   Rank-17-expectation predicted 14/ker1; naive
   double-count (one deficit each at 17 and P) predicted
   12/ker3. Observed ker stays 4: removing the whole v=3
   apparatus does not reduce the kernel, so the extra
   classes are not v=3 artefacts and the deficit is not
   solely per-odd-place double-counting — either genuine
   extra Selmer classes, or v=2 iso rows (3 of 6, still
   present) / 17,P rows impose too little. Witness-back
   the v=2 rows before concluding either way.
2. Identify the row5 = row13 functional theoretically:
   pairing against -theta; if it equals a norm-row
   combination, the per-odd-place deficit is explained
   and targets must be restated as ranks on the ambient
   norm kernel, with expected ker recomputed before any
   rerun assert is set.
3. v=3 nfhilbert-vs-rowFast row check (18 symbols).
4. Only then: replace iso rows with witness-backed betas
   (more point families / divisor classes) or prove
   beta in Im delta_v per iso row; rerun with the
   corrected expected rank. Acceptance must not assert
   rank 17 until step 2 settles what rank to expect.

Until then: do not quote s = 1, s = 4, or ker 4 as a
Selmer dimension in STATUS/plan; quote "M rank 14,
ker 4, d0 in ker, expectation under audit".

## Friction footer

- Trouble: the assert rank == 17 encoded an unverified
  brief claim as if it were a theorem, so a possibly
  correct matrix reported as FAIL and three sessions of
  diagnosis chased row provenance before anyone checked
  whether the target arithmetic double-counts against
  the norm rows. Cumrank pattern (one deficit per odd
  place) was available in the first rank-14 log.
- Rule: exporter acceptance asserts separate (a) internal
  consistency (d0 in ker, spans, isotropy, spot-checks —
  hard asserts) from (b) expected dimension (soft report,
  provenance stated: brief/theory/computed). Dimension
  targets state the space functionals are counted on
  (ker N_v vs ambient norm kernel) and predicted
  block-cumulative ranks, so a deficit pattern is
  recognisable in the log that first shows it.
- Expected effect: a ker != expected result triggers
  target-arithmetic audit before row-provenance audit;
  brief dims never silently become asserts.
