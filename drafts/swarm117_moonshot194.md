# swarm119 moonshot194 (swarm117 series) — Harris–FKG positive correlation + Russo–Margulis sharp threshold for the missing generator

One NEW moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git.

Distinctness: title scan of `swarm117_moonshot{1..193}.md` has no Harris/FKG,
no Russo, no sharp-threshold entry (moonshot68's "Margulis" is
Ratner/Margulis unipotent equidistribution — a different theorem from the
Russo–Margulis derivative formula used here); not among B1–B50 as recorded.
Closest neighbours are moonshot31 (Lovász Local Lemma — dependency-graph
avoidance, not correlation/threshold) and moonshot129 (hypercontractivity).

## The idea

Gap-1 slices (t17 4/5, t18 10/11, C19 5/6, t12 6/7 known orbit span vs
Selmer kerDim) need one more independent generator, or a saturation
certificate. Model a Mumford-box candidate `u` as a point of a product
lattice, each prime screen `A_p = {u : u mod p ∈ S_p}` as an event, and:

1. **Harris–FKG**: if the `A_p` were increasing events under a
   log-supermodular measure, `P(∩ A_p) ≥ ∏ P(A_p)`, giving a survivor
   lower bound stronger than the independence (sieve) heuristic — ideally
   forcing a survivor in the missing coset.
2. **Russo–Margulis**: `d/dq P_q(A) = Σ_i Inf_i(A)` under product
   Bernoulli(q), plus Friedgut–Kalai sharp threshold, to show the
   survivor event switches on in a narrow window, so a small extra screen
   budget / box enlargement must cross it.

## Cheap test (run, exact toy enumeration)

Period box `Z/30`, illustrative proper congruence screens
`A_2={even}`, `A_3={≡1 mod 3}`, `A_5={≡1,4 mod 5}`:

```
densities:            0.5000, 0.3333, 0.4000
P(A2∩A3)=0.166667  P(A2)P(A3)=0.166667  diff=+0.000000
P(A2∩A5)=0.200000  P(A2)P(A5)=0.200000  diff=+0.000000
P(A3∩A5)=0.133333  P(A3)P(A5)=0.133333  diff=+0.000000
A3 indicator 0,1,0,0,1,0,...: monotonicity violations 100/435 = 0.2299
g=2 screen {x+y≡1 mod 3} in [0,9)^2: |U|=27/81, upward-closure failures=48
OR_n Russo toy: q_{1/2}=0.1294/0.0611/0.0378 for n=5/11/18 (artificial bias)
```

## Why it dies (structural, not just numeric)

1. **FKG hypothesis is incompatible with congruence screens.** A screen
   set `U ⊆ Z^g` is periodic mod p in every coordinate. If `U` were also
   an up-set (increasing) and nonempty, pick `a ∈ U`; for any `x`,
   `x + kp(1,…,1) ≥ a` coordinatewise for large k, so upward closure puts
   `x + kp(1,…,1) ∈ U`, and p-periodicity then gives `x ∈ U`. Hence
   `U = Z^g`. Same for down-sets. So the only monotone congruence screen
   is the trivial one — no reordering of the box fixes this, since the
   argument uses only product order + periodicity, and any lattice order
   making all screens up-sets would have to break the coordinate
   translations that define the screens. Toy confirms: 23% of pairs
   violate monotonicity for a single screen.
2. **Even the conclusion would gain nothing.** Over a complete period,
   screens at distinct primes are exactly CRT-independent (diff = 0
   above), so FKG's inequality is saturated as equality by the sieve
   count we already have; there is no positive-correlation surplus to
   spend. Deviations in a truncated box are boundary error, already
   accounted in existing Mumford sieve bookkeeping.
3. **Russo's parameter does not exist arithmetically.** `q` is an
   artificial per-coordinate Bernoulli bias; no operation on the actual
   problem (adding a prime, enlarging the box, enlarging Γ) moves `q`,
   and pivotal-coordinate influence is just a recount of sieve boundary
   points. A sharp threshold in `q` therefore implies nothing about
   prime density (Mertens) or about crossing at any attainable screen
   budget.
4. **Wrong output type anyway.** A survivor lower bound gives a box point
   passing necessary screens; the gap-1 problem needs a point whose class
   is independent in `J_t`/Selmer (span) or a saturation proof. FKG/Russo
   say nothing about the class of the survivor — known survivors already
   exist and span only kerDim−1.

Revival condition: a genuinely monotone statistic of `u` (not a congruence
condition) whose level sets separate the missing coset, with a
log-supermodular measure on candidates that is not already CRT-product.
None is known; searching for one is a new idea, not this one.

## Verdict

**KILLED** — hypothesis provably incompatible with periodic screens
(point 1 is a proof, not a heuristic), conclusion already saturated by
CRT independence, threshold parameter has no arithmetic counterpart, and
survivor existence is the wrong output type for span/saturation. No
progress on H2; do not re-run variants (FKG on sub-boxes, decreasing
events, influence-based screen allocation — all hit point 1 or 3).

## Friction footer

- Friction: 185/191/193 titles still TBD in-file, so distinctness for those
  three rests on the brief's numbering, not their titles; title-scan grep
  also false-positives on "Margulis" (moonshot68, different theorem) —
  checked manually.
- Rule applied: file created with title first, then filled; cheap exact
  toy enumeration before any prose claim; no Lean/GHA/git touched.
