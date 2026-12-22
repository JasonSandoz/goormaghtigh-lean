# swarm119 moonshot181 (swarm117 series) — Erdős–Ko–Rado / Katona circle method + shifting (compression) intersecting-family forcing for the missing generator

## Setting (one line)

Gap-1 slices t17 (span 4/5), t18 (10/11), C19 (5/6), t12 (6/7): known orbit
divisors span a hyperplane of the Selmer kernel; one more independent
generator (or a proof none is needed) is owed, plus saturation/Coleman fusion.

## The moonshot

Model each candidate coset in the Mumford box by the set S(c) of screening
primes that "see" it (nontrivial local condition / kills or detects c), a
k-subset of an n-element prime pool. Claim to test: the family {S(c)} is
intersecting (any two candidates share a detecting prime — e.g. because all
candidates lie in one hyperplane coset of the known span, so some local
obstruction is common). Then Erdős–Ko–Rado (Katona's circle proof; shifting/
compression to a left-compressed family) says an intersecting k-uniform
family has ≤ C(n−1, k−1) members, with equality only for a star (all sets
through one prime p*). If the candidate count exceeded the star bound, or
equality structure were forced, p* would be a universal detecting prime —
read off a divisor at p* as the missing generator / saturation witness.

Distinctness: no EKR/Katona/shifting entry in B1–B50 or moonshots 1–180
(checked titles; nearest neighbours are moonshot31 LLL/Moser–Tardos,
69 Borsuk–Ulam, 116 Szemerédi regularity, 165 positroid/LGV — none is
extremal intersecting-family theory).

## Cheap test (run, pure python, <1s)

1. Hilton–Milner: the largest intersecting family with EMPTY total
   intersection (no common prime at all) is C(n−1,k−1) − C(n−k−1,k−1) + 1.
   Ratios HM/EKR: (12,3) 0.509, (15,4) 0.673, (20,4) 0.531, (20,5) 0.742,
   (30,5) 0.553. So intersecting families at 51–74% of the EKR maximum need
   share no prime whatsoever — intersectingness alone forces no p*, hence no
   generator. Forcing a star needs the family to be essentially maximal,
   which nothing in the sieve provides.
2. Scale: candidate counts are 2^kerDim — t18: 2^11 = 2048, C19: 2^6 = 64 —
   versus the star threshold C(19,4) = 3876 already at modest n=20, k=5.
   Even taking EVERY candidate coset as a family member cannot reach the
   size where EKR structure kicks in; the bound is vacuous at box scale.
3. The intersecting hypothesis itself is unmotivated/backwards: distinct
   cosets are separated precisely by screens that detect one and not another,
   so S(c) sets are expected to differ, not pairwise intersect; and shifting
   (compression) destroys the arithmetic meaning of the sets anyway — a
   compressed family member is not a coset, so no divisor can be read back.

## Verdict: KILLED

EKR is a non-constructive extremal bound: at candidate-box scale it is
vacuous (2048 < 3876), below maximality Hilton–Milner families show no common
prime is forced, and even a forced star would name a prime, not produce an
orbit divisor, a saturation certificate, or anything Lean-consumable. No
follow-up; do not revisit unless a genuinely maximal intersecting screen
family is exhibited (it will not be — see point 3).

## Friction footer

- Friction: moonshot180 title not yet on disk when checked (176 files, max
  179) — sibling presumably in flight; distinctness checked against titles
  present plus B1–B50 summary. Smallest fix: none needed, title-grep is fast.
- No Lean/GHA/git touched, per brief. One python heredoc, <1s.
