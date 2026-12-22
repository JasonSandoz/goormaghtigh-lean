# swarm117 lane49 moonshot9 — NFS-style index calculus for Cl(K_t) / delta_class

HEAD `acb792a`. One new moonshot, cheap test run, verdict below.
No Lean/GHA/git run; this note is the only repo write.
**A killed moonshot is not progress:** H2 OPEN, delta_paid=0,
closes=0, all GRH labels whole (t17/t18/C19 delta still
GRH-conditional, C19 span 5/6).

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25`
(incl. t01's N01–N25 list), `drafts/b26_*.py` (B26–B50
headers), and `drafts/swarm117_moonshot{1,2,3,6}.md` for:
`index calculus`, `number field sieve`, `relation collection`,
`Biasse`, `Joux`, `block Wiedemann`, `factor base`.
Zero hits for the mechanism (`factor base` occurs only for the
Minkowski/Bach generation certificate in theories t17, which is
a bound, not a relation-collection algorithm).
Adjacent but distinct, already listed: LLL/BKZ class-group
certificates (theories t11), certified relation-lattice/BKZ
(theories2 t17 — lattice certification of a relation lattice
already computed, not NFS smoothness relation *collection*),
Shanks infrastructure (theories2 t01 N11), Bach-bound
certificate pricing (theories t17 M17.1 — generation bound
under GRH, no sieve). Swarm117 moonshots on disk: 1 = square
sieve, 2 = GA/hill-climbing, 3 = determinant method,
6 = affine sieve/expander. This is none of those: it is
subexponential smoothness-based relation collection
(Buchmann / Biasse–Vollmer style) aimed at `Cl(K_t)` itself.

## The moonshot

The hard delta slices are t17/t18/C19: `K_t = Q(theta)`,
`theta` a root of `f_t`, degree `n = 33/35/37`,
`ln|D_K| ~ 165/178/190` (theories t17 pricing). delta_class
there is paid only under GRH (BDDF deficits 18–29); PARI
`bnfinit` gives the class group uncertified and `bnfcertify`
is infeasible at these sizes (STATUS.md). Moonshot: run a
genuine index-calculus class-group computation — choose a
factor base of prime ideals of norm `<= B`, collect smooth
relations from random elements / sieving in the ring of
integers (NFS-style, as in Biasse's subexponential class-group
algorithms), sparse linear algebra (block Wiedemann) over the
relation matrix, read off `Cl(K_t)` and hence the 2-part /
delta defect — bypassing BDDF explicit formula, Poitou, and
the GRH gate entirely. If relation collection at
`ln|D| ~ 190` were within reach, delta at the three hard
slices becomes a computation, not an analytic theorem.

## Cheap test (run here, python3, seconds, EXIT:0)

1. **Complexity is already fatal at this size.** With
   `Q = |D_K|`, `ln Q = 165/178/190`:
   - Buchmann `L_Q(1/2, 1)`: `exp(29.0) = 4.0e12` (t17),
     `exp(30.4) = 1.5e13` (t18), `exp(31.6) = 5.2e13` (C19)
     heuristic operations.
   - Biasse-style `L_Q(1/3, (64/9)^{1/3})`, `c = 1.923`:
     `exp(31.3) = 3.8e13`, `exp(32.4) = 1.2e14`,
     `exp(33.4) = 3.1e14` — *worse* than `L(1/2)` at this
     size; the `L(1/3)` regime has not crossed over at
     `ln Q ~ 190`, so the NFS machinery buys nothing here.
   Even the better figure, ~5e13 heuristic operations with
   large hidden constants (degree-37 arithmetic, ideal
   factorisation per candidate), is ~6 orders beyond a
   feasible lane/GHA budget, and these are heuristics, not
   bounds.

2. **Certification is the real wall, and index calculus does
   not move it.** Relations among a factor base prove the
   class group only if the factor base *generates* `Cl(K)`.
   Generation is certified either by Bach's bound
   `12 (ln|D|)^2 = 326700 / 380208 / 433200` prime ideals —
   which assumes GRH, i.e. exactly the label we are trying to
   remove — or unconditionally by the Minkowski bound
   `~exp(ln|D|/2) = 6.8e35 / 4.5e38 / 1.8e41`, a factor
   `exp(70)/exp(76)/exp(82)` beyond Bach. No relation
   collection, however fast, closes that gap: smoothness
   relations cannot prove a prime ideal outside the factor
   base is in the span. This is precisely why `bnfinit`
   output at t17/t18/C19 is GRH-conditional in-repo today;
   reimplementing its relation collection with NFS sieving
   reproduces the same conditional answer slower.

3. **Smoothness arithmetic confirms no small-B shortcut.**
   Dickman `rho(u)`: `rho(5) = 3.5e-4`, `rho(7) = 8.7e-7`,
   `rho(10) = 2.8e-11`. Candidate norms in degree 37 are
   astronomically larger than any feasible `B`, so `u` sits
   deep in the tail; shrinking `B` to make the linear algebra
   feasible collapses the relation yield per candidate by
   orders of magnitude per unit `u`. There is no parameter
   regime where both sides fit.

## Verdict: KILLED

Index calculus fails on all three axes that matter here:
heuristic cost `>= 4e12` operations at the smallest hard
slice, `L(1/3)` not yet crossed over at `ln|D| ~ 190`, and —
decisively — it cannot certify generation of `Cl(K_t)`
unconditionally, so it pays delta_class nowhere that
`bnfinit` + GRH does not already reach. Do not staff.
The live delta routes remain BDDF/Poitou formalisation and
the GRH-gate/Bach pricing already in theories t17; this
moonshot adds nothing to either. delta_paid=0, closes=0.

## Friction footer

- Friction: moonshots 4/5/7/8 were not on disk at writing
  (parallel lanes), so novelty vs those could only be checked
  against 1/2/3/6; picked a mechanism (NFS relation
  collection) far from all on-disk lanes to minimise collision
  risk.
- Friction: `ln|D_K|` values taken from theories t17 pricing
  (`~165/178/190`), not recomputed; adequate for an
  order-of-magnitude kill (verdict survives +-20 in `ln|D|`).
- Rule candidate: moonshot lanes should state the
  certification/generation gap explicitly when targeting
  delta_class — computation of `Cl(K)` under heuristics is
  already banked via `bnfinit`; only unconditional generation
  pays.
