# swarm119 moonshot119 (swarm117 series) — Hard-core model / Kotecký–Preiss cluster expansion & correlation decay (Weitz–Sinclair occupancy) for the missing generator

One NEW moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git.

## Target / context (self-contained)

H2 is open. On the hard slices the known orbit-divisor span is one
short of the Selmer kernel: t17 4/5, t18 10/11, C19 5/6 (kerDim
5/11/6 respectively, GRH-ambient, closes=0). What is owed is one more
*explicit, certifiable* generator outside the known span (then
saturation / Coleman fusion / delta_class still remain). A method
that merely proves existence, counts, or samples candidates does not
pay unless it hands over that vector with a checkable certificate.

## The moonshot

Encode Mumford candidates `u` (ternary, deg 13–16 in the crack21
searches, box `3^14`–`3^17`) as configurations of a hard-core /
polymer gas: vertices = coefficient choices or root slots, polymers =
"bad" local patterns (a root of `u` failing the `u | f_t - v^2`
condition, a repeated root, a forbidden residue), fugacity `λ` tuned
so the independence polynomial / partition function `Z(λ)` counts
valid `u`. Then:

1. Kotecký–Preiss / Shearer cluster expansion: if polymer weights
   satisfy `Σ_{S∋e} ∏ w ≤ …`, `log Z` converges absolutely and is
   computable to relative error `ε` in poly time (correlation decay,
   Weitz-style self-avoiding-walk tree).
2. Occupancy fraction / marginals: bound the probability a random
   valid configuration lies outside the known span; if occupancy of
   the "new" region is bounded below, derandomise / read off a
   generator; if `Z` exceeds the count of known-span configurations,
   a missing generator exists.

Hope: deterministic counting beats blind box search and certifies
the gap-1 is fillable from inside the box.

## Distinctness

Grepped `drafts/` for `hard-core|Koteck|cluster expansion|
correlation decay|occupancy|Weitz|independence polynomial`: only
false positives ("slot occupancy" in t12 F5 timing drafts). Not in
B1–B50 / theories2 as a named route, and distinct from neighbours:
moonshot31 LLL/Moser–Tardos (resampling existence, no partition
function), 45 annealing/parallel tempering and 2 stochastic local
search and 106 Markov-basis MCMC (sampling heuristics, no KP
convergence/occupancy theorem), 51/53 graph-cut energy minimisation,
89 hypergraph containers, 61 Delsarte LP code bound, 17 tensor
network contraction. This is the deterministic cluster-expansion /
correlation-decay counting route specifically.

## Cheap test (run, python3, seconds)

```
D=     5 p_max~1/(e(D+1))=6.131e-02
D=    10 p_max~1/(e(D+1))=3.344e-02
D=    50 p_max~1/(e(D+1))=7.213e-03
D=   500 p_max~1/(e(D+1))=7.343e-04
ternary deg13 box 3^14 = 4782969  deg16 3^17= 129140163
p=0.5:  max D for e p (D+1)<=1 is D<=-0.26
p=0.25: max D ... D<=0.47
p=0.1:  max D ... D<=2.68
valid=32   density in 3^14 box=6.690e-06
valid=64   density in 3^14 box=1.338e-05
valid=2048 density in 3^14 box=4.282e-04
```

Three independent kills, any one sufficient:

1. **No local polymer structure.** KP/Shearer/correlation-decay all
   need bad events of bounded dependency degree `D` with small
   probability/weight. Here the defining condition `u | f_t - v^2`
   (equivalently the Selmer/parity conditions on the roots of `u`)
   is *global*: every coefficient of `u` enters every root, so each
   bad event depends on essentially all others (`D ≈ M-1`, `M` =
   number of root/parity conditions), and a single parity/root
   condition fails with `p ≈ 1/2`, not `p ≲ 1/(e(D+1))`. The test
   shows `p=1/2` fails the Shearer/KP regime even at `D=0`; at
   realistic `D≥50` it misses by a factor ≥70. There is no
   bounded-degree graph whose independent sets are the valid `u` —
   validity is not a conjunction of pairwise/local exclusions.
2. **Counting ≠ span.** Even an exact `Z(λ)` only counts valid
   configurations. The owed object is a vector in
   `ker(σ) \ span(known)` over `F2` with a certificate; a count
   exceeding the known-span count would at most re-prove existence
   already implied by kerDim = span+1, and occupancy marginals are
   statements about a Gibbs measure, not a named generator. No
   marginal bound outputs coordinates, and derandomising it is just
   box search again.
3. **Density / fugacity regime is the wrong side.** Valid `u` are
   exponentially rare in the box (density ≲10⁻⁵ at deg13 scale for
   kernel-sized valid sets, per test). Cluster expansion converges
   in the dilute regime precisely where it says `Z ≈` (empty/small
   configurations) — i.e. it accurately counts the *known, trivial*
   part and is blind to the exponentially rare new generator, which
   is a large-deviation event, not an occupancy fluctuation. Tuning
   `λ` to make valid `u` typical exits the KP convergence region by
   kill 1.

## Verdict

**KILLED.** No live sub-route: the convergence hypotheses fail
structurally (global algebraic condition, `p≈1/2`, unbounded
dependency), and even a hypothetical exact partition function pays
nothing toward span/saturation/Coleman/delta_class — existence is
already known from kerDim, coordinates are what is owed. Do not
dispatch; the live lanes remain one-more-generator search (crack
style), Poitou/BDDF delta, Coleman true-annihilator, assembly.
closes=0, delta_paid=0, no Lean/GHA/git run.

## Friction footer

- Friction: several sibling moonshot files (109/110/111/115/117) are
  still title-only placeholders, so distinctness vs 1–118 had to be
  checked by title scan + keyword grep rather than full text; a
  placeholder could in principle later claim this idea. Mitigation
  used: grep over all of `drafts/*.md` for the technique's keywords
  (only slot-occupancy false positives), not just titles.
- Friction: none else; title-first write then fill worked as briefed.
- Rule candidate (smallest): moonshot placeholders should carry the
  technique name in the title line at creation, so the next lane's
  distinctness scan is sound without waiting for the fill.
