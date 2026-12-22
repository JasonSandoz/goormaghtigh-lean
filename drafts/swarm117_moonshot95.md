# swarm119 lane2 moonshot95-retry — Permanent / Birkhoff–von Neumann / Bregman–Minc matching count for the missing generator

One NEW moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git.
Stub was written first per brief, then filled.

## Distinctness

Not in B1–B50 (`drafts/theories/` + `drafts/theories2/`, titles checked) and
not in swarm117 moonshots 1–93 (titles checked; 94/95 absent on disk, 97/98
are sibling stubs). Grep for `permanent|Birkhoff|Ryser|Bregman` over all of
those files: only hits are the adverb "permanently" and one meta-mention in
moonshot67 — no permanent/Birkhoff-polytope route. Nearest neighbours, and
why this is not them: moonshot74 (matroid intersection / transversal matroid
— basis exchange, no counting), moonshot40 (entropic OT / Sinkhorn couplings
— continuous transport, killed there), moonshot61 (Delsarte LP bound),
moonshot49 (MIP branch-and-cut). This lane is specifically: count/select the
missing span vector as a perfect matching via the permanent, the
Birkhoff–von Neumann decomposition, and the Bregman–Minc bound.

## The idea (steelmanned)

Hard slices sit at span gap 1 (t17 4/5, t18 10/11, C19 5/6, t12 6/7): one
more orbit divisor / Selmer generator is owed. Encode a candidate as a
system of distinct representatives: rows = local conditions / coordinates,
columns = candidate components, entry `A_ij = 1` if component `j` can serve
condition `i`. Then a valid generator is a perfect matching, existence is
`per(A) > 0`, the Bregman–Minc bound `per(A) ≤ ∏ (r_i!)^{1/r_i}` certifies
scarcity, Birkhoff–von Neumann writes any doubly-stochastic relaxation as a
convex combination of matchings (so a fractional solution rounds to integral
candidates), and Ryser's formula computes `per(A)` in `O(n·2^n)` — trivial
at n = 5..11. If it worked, it would either produce the missing vector or
prove the box contains none.

## Cheap test (run, python3, <1s)

1. **Parity obstruction (the kill).** The actual validity condition is
   F₂-linear/quadratic (Selmer kernel membership, Mumford `u² ≡ f mod v`):
   parity-type, with cancellation. A permanent over `{0,1}`/ℝ≥0 is monotone
   OR-of-ANDs over edges — it can only *forbid edges*, never impose a global
   parity. Minimal witness: even permutations `A₃ ⊂ S₃`. Brute force over
   all 512 support matrices: **0** have perfect-matching set exactly `A₃`.
   Any support containing the three even matchings contains all 9 entries,
   hence also the odd matchings. So no edge-incidence encoding exists even
   for the smallest parity condition; a fortiori not for kernel membership
   in dimension 5–11.
2. **Signed escape collapses to what we already have.** Allowing signs to
   get cancellation turns the permanent into the determinant
   (`Σ_{σ∈S₃} sgn σ = 0` in the test) — i.e. ordinary F₂/ℚ linear algebra,
   which is exactly the span computation that already reports gap 1. No new
   vector, no new certificate.
3. **Bregman–Minc cannot prove existence.** It is an upper bound only:
   test matrix `[[1,0],[1,0]]` has row sums (1,1), bound `1.0`, but
   `per = 0`. A positive bound is consistent with no matching at all, so it
   can never discharge "the missing generator exists in this box", and a
   bound `< 1` would only re-prove emptiness of a box whose emptiness is
   already decidable directly.
4. **Birkhoff rounding is content-free here.** `J/n` is always doubly
   stochastic, so the relaxation is always feasible and its Birkhoff
   decomposition returns arbitrary permutations; the symmetry group
   `S_n × S_n` of `K_{n,n}` (per = 120, 720, 5040, 39916800 at
   n = 5, 6, 7, 11) acts transitively, so every invariant statistic
   (permanent, Bregman bound, Sinkhorn scaling) is identical for all
   candidates and cannot select the one that lifts to a Mumford divisor.
   Adding edge weights that encode validity re-imports the original
   problem: validity is not edge-local (point 1), so the weights would have
   to be computed from the full quadratic condition per candidate — the
   enumeration we were trying to avoid. Ryser's `n·2^n` (160…22528 terms)
   is cheap only because it counts matchings of a shadow that has already
   discarded the arithmetic.

## Verdict

**KILLED** (structural, cheap test above). The permanent/Birkhoff machinery
sees only the bipartite incidence shadow; the missing-generator condition is
a parity/quadratic condition that provably has no such encoding (0/512 at
n=3), the signed version is the determinant we already compute, and
Bregman–Minc is one-sided in the wrong direction. Do not staff
permanent/Ryser/Birkhoff-rounding variants for the gap-1 slices. This buys
nothing toward closing H2: no generator, no bound, no certificate — it only
closes off one more search formalism.

## Friction footer

- Friction: moonshot numbering on disk is gappy (76, 79, 85, 94, 95 missing;
  97/98 present as sibling stubs), so "distinct from 1–94" required a title
  scan + keyword grep rather than trusting the ledger; several titles are
  near-duplicates of each other (27/30, 39/41, 51/53), which makes
  distinctness claims fragile. Smallest fix: a one-line-per-moonshot index
  file appended at stub-write time.
- No Lean/GHA/git used, per brief. One python3 heredoc, <1s.
