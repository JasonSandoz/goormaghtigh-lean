# swarm117 lane137 moonshot74 — Matroid intersection / transversal matroid / basis exchange for the missing generator

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test script
`/tmp/m74_test.py`). **A killed moonshot is not progress:** H2 OPEN,
span gap 1 on the hard slices (t17 4/5, t18 10/11, C19 5/6,
t12 6/7), delta_paid=0, closes=0, all GRH labels whole.

## Distinctness

Grep for `matroid` over `theories-h2.md`, `drafts/theories/`,
`drafts/theories2/` and `drafts/swarm117_moonshot*.md` present at
lane start: **0 hits** (also 0 for `markov basis`,
`algebraic statistic`, `communication complexity`,
`proof complexity`, `prismatic`, `crystalline` — not used here).
Not B1–B50, not theories/theories2, not swarm117 moonshots present
(1–62, 64, 66–68, 70). Nearest neighbours are distinct mechanisms:
moonshot27/30 information-set decoding (subset search over a
parity-check matrix), 29 compressed sensing, 51/53 submodular
graph cuts, 61 Delsarte LP on the kernel as a code — none is a
matroid-intersection / transversal-matroid / basis-exchange
algorithm, and none invokes Rado's theorem or matroid union.

## Idea

Model the missing-generator search (e.g. C19: find a Mumford
divisor class outside the known 5-dim span in the 6-dim Selmer
kernel, i.e. with missing functional `c5+c6=1`; similarly
t17/t18/t12) as a matroid problem, hoping polynomial-time
matroid machinery replaces box enumeration:

- **Basis exchange / augmentation:** view known orbit divisors as
  an independent set in the linear matroid of the Selmer kernel;
  use augmenting-path / basis-exchange steps to grow it to a basis.
- **Matroid intersection:** ground set = candidate Mumford
  divisors in the search box; matroid 1 = linear matroid of
  Selmer/local conditions, matroid 2 = partition matroid encoding
  Mumford degree/root-count constraints (one pick per block).
  A maximum common independent set (Edmonds' algorithm,
  polynomial in ground-set size given independence oracles)
  would contain a divisor outside the known span.
- **Transversal matroid (Rado):** assign distinct local
  conditions/primes to divisor components via a system of
  distinct representatives, certifying independence by matching.

Hope: the augmenting path / common independent set *produces*
the sixth generator, or its non-existence certifies the span is
already full (contradicting kerDim, hence forcing a new
candidate into view).

## Cheap test (run, `/tmp/m74_test.py`)

Toy model with the C19 shape: known basis of a 5-dim span in
`F2^6` with `c5+c6=0` throughout, missing iff `c5+c6=1`;
partition-profile blindness check on a toy Mumford congruence
`v^2 ≡ f (mod u)`; explicit-ground-set cost table.

```
known span size=32 dim=5, all c5+c6={0} -> basis exchange inside span can never reach c5+c6=1
candidate u=5 v=2 partition_profile=(1,1) valid=False
candidate u=5 v=3 partition_profile=(1,1) valid=False
candidate u=7 v=2 partition_profile=(1,1) valid=True
candidate u=7 v=3 partition_profile=(1,1) valid=False
=> partition independence (counts only) cannot distinguish valid/invalid; oracle must test congruence per candidate
box=2^12=4096  listing ground set=4096 evals  naive O(n^3) oracle calls=6.872e+10  vs exhaustive=4096
box=2^20=1048576  listing ground set=1048576 evals  naive O(n^3) oracle calls=1.153e+18  vs exhaustive=1048576
box=2^30=1073741824  listing ground set=1073741824 evals  naive O(n^3) oracle calls=1.238e+27  vs exhaustive=1073741824
box=2^40=1099511627776  listing ground set=1099511627776 evals  naive O(n^3) oracle calls=1.329e+36  vs exhaustive=1099511627776
```

## Why killed (structural, three independent reasons)

1. **Basis exchange cannot leave the span it starts in.**
   Exchange/augmentation steps only recombine elements already
   in the ground set. On the known orbit divisors (rank 5, all
   with `c5+c6=0` in the toy; analogously the known 4/5, 10/11,
   5/6, 6/7 spans), every reachable independent set lies inside
   the known span, so no step can produce a vector with the
   missing functional = 1. Augmentation needs an outside element
   to augment *with* — which is exactly the missing generator.
   Circular.
2. **The Mumford condition is not a matroid constraint.**
   Validity is the quadratic congruence `u | f − v^2`
   (`v^2 ≡ f mod u`), not a cardinality-per-block condition.
   The test shows candidates with identical partition profiles
   split valid/invalid, so a partition (or transversal) matroid
   cannot encode validity; the independence oracle would have
   to test the congruence candidate-by-candidate. Once the
   oracle does that, it *is* the box scan, and the matroid layer
   adds only overhead. (Encoding the congruence into a second
   matroid is not available: solution sets of quadratic
   congruences do not satisfy the exchange axiom in general.)
3. **Explicit ground set = exhaustive enumeration; implicit
   ground set = the original problem.** Matroid intersection /
   union / transversal algorithms are polynomial in `n = |ground
   set|` and oracle calls. With ground set = Mumford box,
   merely listing it costs `n` candidate evaluations — already
   the exhaustive search the moonshot was meant to avoid, before
   any `O(n^3)`-style oracle traffic. The only escape, an
   implicit ground set with a separation/augmentation oracle
   that finds an element outside the known span on demand, is
   a restatement of the missing-generator search itself, not a
   method for it. Rado/matching certificates likewise certify
   independence of elements one already has; they produce no
   new element and pay nothing toward saturation or delta_class.

No fragment survives as a producer: matroid rank is already the
span dimension we know (gap 1), and matching-based independence
certificates duplicate the existing linear-algebra span checks.

## Verdict

**KILLED.** Do not dispatch. Buys no span vector, no saturation,
no delta_class, no close; H2 remains OPEN with closes=0.

## Friction footer

- Friction: several moonshot numbers (60, 63, 65, 69, 71–73)
  were absent from `drafts/` at lane start (presumably in flight
  in sibling lanes), so distinctness could only be checked
  against files present; the 0-hit `matroid` grep makes collision
  with an in-flight lane unlikely but not impossible. Smallest
  fix: parent ledger lists claimed moonshot titles at dispatch
  time, not only landed files.
- No other friction: single-file write, test in `/tmp`, no
  Lean/GHA/git, caps untouched.
