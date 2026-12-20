# C7 row5 = row13 dependence: identification

Date: 2026-12-19. Scope: no Lean/git/heavy CAS. Evidence:
`drafts/pari_20261219_c7_selmer_fast13.log` (logged M, spans
6/2/2/3, M rank 14, Md0 = 0, DEBUG rows), exporter
`drafts/c7_selmer_export.gp` (beta, gens, candidates),
`drafts/c7_ker4_audit.md`, `drafts/c7_rank14_audit.md`.
Light Python F2 recomputation from logged M only.
Row indices 0-based as in ker4 audit: norm 0-4, v2 5-10,
v3 11-12, v17 13-14, vP 15-17. Nothing committed.

## 1. The dependence is global reciprocity, not norm double-count

Row 5 is the v=2 point row at y0=0; row 13 is the v=17
point row at y0=0. Both are pairing functionals against the
*same global element*

  beta0 = y0 - 1/z at y0=0  =  -1/z  =  1/(-z),

i.e. the inverse of delta(D0) = -z, hence the same square
class as d0 itself (a^{-1} = a.(a^{-1})^2). So row_v is
L_v(alpha) = sum_{pr|v} (alpha, beta0)_pr mod 2, the local
Cassels/Hilbert pairing of the ambient class alpha against
the D0 class, at each place v. Hilbert reciprocity says
sum over ALL places of L_v(alpha) = 0 for every alpha.
The observed identity L_2 = L_17 is exactly that sum, once
every other place is shown to contribute 0:

- v=3: L_3 = 0, verified two ways in fast13: rowFast and
  direct nfhilbert rowfor(beta0, dec[2]) both identically
  zero on all 18 gens. (Ambient coord rank at v3 is 6/6,
  so beta0 is a square at every pr|3, not merely orthogonal
  to a thin ambient image.)
- v=P: L_P = 0 on fast-row evidence: candidates(odd) starts
  at k=0, f(0)=1 passes issquareQp, and the first accepted
  vP beta is y0=1 with span 1, so the y0=0 row did not
  increase span from 0, i.e. it was the zero row. Caveat:
  this is rowFast only, and coordOdd's norm-Legendre unit
  coordinate is identically 0 at even residue degree
  (pr|P have f = 1,2,4,5), so L_P = 0 is NOT yet
  direct-verified. See section 3 for the cheap check.
- v=infinity: L_inf = 0. One real embedding; Hilbert symbol
  over R is nontrivial only if both entries are negative
  there. The real root z of z^13+4(z^12+...+1) is negative
  (g(0)=4>0, g(-1)=3, g(-4)<0, root in (-4,-1)), so
  beta0 = -1/z > 0 at the real embedding and pairs
  trivially with every alpha.
- pr outside S_K: L_pr = 0. pr is odd (the unique pr|2 is
  in S), alpha is an S-unit hence a unit at pr, and beta0
  is a unit at pr (N(z) = -4, so z is a unit away from 2).
  Tame Hilbert symbol of two units at an odd prime is 1.

Hence reciprocity gives L_2 + L_17 = 0, i.e. L_2 = L_17
over F2. That is row5 = row13. No coincidence and no
artefact: any correct exporter must produce this identity,
for this beta, at these two places, given the vanishing
elsewhere. Equivalently the identity *predicts* L_P = 0,
which is the one not-yet-directly-verified input.

## 2. Why the common row has support {a11, a13}

At v=17 the support is forced by the tame symbol. beta0 is
a unit at every pr|17 (z unit away from 2), pr|17 are odd,
so for alpha in the ambient space

  L_17(alpha) = sum_{pr|17} v_pr(alpha) * leg(beta0 mod pr),

unit parts of alpha contributing nothing. Ambient
coordinates a11,a12,a13 are exactly the valuations at the
three pr|17 (S-generator triangularity, asserted in the
exporter), and no other generator has valuation there.
Support {11,13} therefore says: beta0 is a nonsquare mod
the f=1 prime (a11) and mod the f=10 prime (a13), and a
square mod the e=2,f=1 prime (a12). A finite-field
computation, no mystery.

At v=2 there is no such local reason: alpha is a unit at
P2 except for the a7 coordinate, beta0 has v_P2(beta0) = -2
(v_P2(z)=2 since N(z)=-4, e=13, f=1), and the dyadic
pairing of beta0 against the 17 unit generators could a
priori be anything. Reciprocity is what forces it to be
nontrivial exactly on a11 and a13 and trivial on -1, the
six fundamental units, a8-a10, a12, a14-a17. The DEBUG line
in fast13 (v2 rowFast y0=0 support {11,13}) is this forced
value, and it doubles as a strong correctness check on the
v=2 Gram/coords: a wrong Gram would be very unlikely to
reproduce the reciprocity-forced row.

## 3. Consequences for the rank-14 / ker-4 question

Recomputed from logged M (Python, F2):

- Row5 is NOT in the norm-row span: rank(norm) = 5,
  rank(norm + row5) = 6. The ker4 audit's "target
  double-count vs norm rows" hypothesis is therefore wrong
  for this dependence: it is the one reciprocity dependence
  the rank-17 expectation already budgets for.
- Each odd block is full rank against norm alone:
  rank(norm+v3 block) = 7, rank(norm+v17 block) = 7,
  rank(norm+vP block) = 8 = 5 + target. The cumrank
  deficits (5/11/12/13/14) appear only cumulatively across
  places, i.e. they are cross-place dependencies, exactly
  where reciprocity-type relations live.
- Norm + genuine point rows only (13 rows: norm 5, v2
  point 3, v17 2, vP 3): rank 12, and the unique dependence
  is row5 = row13. The point-row matrix is exactly as
  independent as reciprocity allows.
- The 5 iso-completed rows (v2 #3-#5, v3 iso0/iso1) add
  only 2 to the rank (12 -> 14), where 5 independent rows
  are needed to reach 17. All three excess left
  dependencies involve iso rows:
  (5,9,10,12), (5,8,10,11,14,16), (10,14,15,17)
  in 0-based row indices, besides (5,13) itself.

So the excess kernel is entirely an iso-row phenomenon:
iso completion enforces within-place independence, isotropy
against point betas, and norm constraints, but the chosen
betas are not proved in Im delta_v and their rows are
globally dependent on rows already present. Either the
true Im delta_v rows really are this dependent on the
ambient space (genuine ker > 1, e.g. v3 imposing nothing:
point betas at v3 all had zero rows, and if point betas
span Im delta_3 then every true v3 row restricts to 0 on
the ambient space, target 2 notwithstanding), or the iso
choices picked the wrong maximal isotropic. Row5=row13
does not decide that; it removes the norm-double-count
explanation and localises the whole deficit to iso rows /
true local restriction ranks.

Decisive cheap checks, in order, for the next CAS slot:

1. Direct nfhilbert row for beta0 at v=P (18 calls, pr|P):
   reciprocity + row5=row13 + L_3=L_inf=L_outside=0 predict
   identically zero. A nonzero entry would indict rowFast
   at even-f primes (coordOdd bug) and reopen everything;
   zero confirms the identification end-to-end.
2. Direct nfhilbert rows at v=3 for a few y0 != 0 point
   betas: if all zero while beta coords (corrected
   coordOdd) span a 2-dim isotropic, then v3 truly imposes
   0 on the ambient space and expected rank must be
   restated before any assert is set. If some direct row is
   nonzero, coordOdd/Gram at v3 is the bug and iso rows at
   v3 were completing a phantom span.
3. Only then witness-back or re-choose v2 iso rows with a
   global-independence criterion (row must increase rank of
   norm + all point rows + previously chosen iso rows, not
   just within-place span).

Until then quote only: "M rank 14, ker 4, d0 in ker,
row5=row13 is reciprocity for beta0=-1/z, excess deficit
localised to iso rows, expectation under audit".

## Friction footer

- Trouble: a dependence between two point rows at different
  places was first read as target double-counting against
  norm rows, when the two rows are pairings against the
  same global beta0 = -1/z and reciprocity forces the
  identity once the other places vanish. The beta identity
  across places was not stated in any log line; rows were
  labelled only by (v, y0), hiding that y0=0 at every place
  is one global element (the D0 class itself).
- Rule: local-row logs and audits label each row by its
  global beta (or beta square class) as well as (v, y0);
  before auditing a cross-place dependence as an artefact,
  check whether the betas coincide globally and whether
  reciprocity plus vanishing at the remaining places
  (including infinity and outside S, stated explicitly)
  already forces it. Predicted block-cumranks must budget
  exactly one reciprocity dependence and say which rows it
  is expected to involve.
- Expected effect: genuine reciprocity dependencies are
  recognised in the log that first shows them, diagnosis
  goes straight to the rows that are actually excess
  (here: iso rows), and no session is spent re-deriving
  norm-row double-count hypotheses that a rank(norm+row)
  computation refutes in one line.
