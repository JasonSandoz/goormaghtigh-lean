# swarm119 moonshot122 (swarm117 series) — Matrix completion / nuclear-norm (Candès–Recht) recovery of the prime-screen matrix for the missing generator

One NEW moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git.

## Distinctness

Grepped `drafts/swarm117_moonshot{1..121}.md` titles/bodies and
`drafts/theories{,2}/` (B1–B50 lineage) for
`matrix completion|nuclear norm|Candès|Candes`: no hits. Nearest
neighbours are different machinery: moonshot29 (compressed sensing /
ℓ₁ sparse recovery of a *vector* — sparsity, not low rank),
moonshot75 (streaming sketches — space-bounded estimation),
moonshot39/41 (Reed–Solomon list decoding — algebraic code, not
entry sampling), moonshot58 (batch-gcd screening — deterministic
evaluation of every candidate). Low-rank matrix completion from
sampled entries is untouched. (Moonshots 115/117/118/119 were
placeholder/WIP at grep time; distinctness vs them rests on titles,
none of which is matrix completion.)

## The idea

The live obstruction is the last orbit-span gap of 1 on hard slices
(t17 4/5, t18 10/11, C19 5/6, t12 6/7): one more independent
generator/divisor is owed, searched for in a Mumford-coefficient
box, with saturation/Coleman fusion still owed.

Moonshot: form the prime-screen matrix `M`, rows = primes `p`,
columns = box candidates `c`, entry `M[p,c] = (-1)^{screen_p(c)} ∈
{±1}`. Hope `M` is (approximately) low rank — screen outcomes are
governed by the candidate's class `v_c` in the Selmer kernel
`F₂^d` (`d = kerDim`: t17 5, C19 6, t12 7, t18 11) and the prime's
functional `a_p ∈ (F₂^d)^∨`, via `M[p,c] = (-1)^{a_p·v_c}` — so
sample a small random subset of entries (cheap: one screen
evaluation each), recover all of `M` exactly by nuclear-norm
minimisation (Candès–Recht), and read off the column whose pattern
is the missing class, without screening every candidate at every
prime.

## Cheap test (exact rank + sample-complexity comparison, run this lane)

The low-rank hope is true and useless, for an exact reason: `M` is
a submatrix of the Walsh–Hadamard matrix, whose distinct rows are
*orthogonal*. Hence, with `r` = number of distinct screen
functionals present,

    rank(M) = r,   distinct columns ≤ 2^d,   distinct rows = r ≤ 2^d,

i.e. one dimension of the *distinct* matrix equals its rank.
Verified numerically (python3, this lane; full orthogonality
`MMᵀ = 2^d I` for d ≤ 7, 64 sampled rows at d = 11):

```
d=5  N=32    orthogonal=True     d=7  N=128   orthogonal=True
d=6  N=64    orthogonal=True     d=11 N=2048  orthogonal=True (64 rows)

slice  d  n=2^d  r    dof=r(m+n-r)  full distinct entries  ratio
t17    5  32     5    160           160                    1.000
C19    6  64     6    384           384                    1.000
t12    7  128    7    896           896                    1.000
t18    11 2048   11   22528         22528                  1.000
(same ratio 1.000 at maximal r = 2^d on every slice)
```

So on the deduplicated matrix, the degrees of freedom of a rank-`r`
matrix, `r(m+n−r)` with `m = r`, equal the full entry count `rn`:
completion must sample essentially *every* distinct `(a_p, v_c)`
pair. The apparent saving on the raw `m×n` matrix (many primes,
huge box) is an artefact of duplicate rows/columns — repeated
entries carry no new information.

Worse, completion is dominated by the trivial exact strategy it was
meant to replace. Pick `d` primes whose functionals `a_p` form a
basis of `(F₂^d)^∨` (identifying each `a_p` costs `d` evaluations
against known classes); evaluating those `d` screens on every
candidate — `dn` entries, deterministic, exact — determines every
`v_c` and hence all of `M`. Matrix completion needs
`Ω(r(m+n) log)` sampled entries (Candès–Recht lower bound is the
dof count) with `r ≥ d` for the screens to separate classes at all,
i.e. strictly more evaluations than `dn`, plus a log factor, plus
only probabilistic exact recovery under incoherence/random-sampling
hypotheses. A Lean-consumable certificate needs the deterministic
version anyway, which is just basis screening.

Finally, even a perfectly recovered `M` produces no divisor: it
labels candidates by class `v_c`, and finding a candidate with the
missing label is the original box search. Completion predicts
screen *outcomes*; it does not manufacture Mumford coefficients,
pay δ_class, or discharge saturation/Coleman fusion.

## Verdict: KILLED

The screen matrix is low-rank in the degenerate way (rank = number
of distinct rows, by Walsh orthogonality), so matrix completion's
sample complexity equals or exceeds direct basis screening
(`dn` exact evaluations) on every hard slice, with probabilistic
guarantees where Lean needs certainty, and its output — class
labels — is not the missing generator. Do not revisit; if screen
evaluation cost ever dominates, the optimisation is choosing a
good basis of `d` screens, which is existing Selmer linear algebra,
not completion.

## Friction footer

- Friction: moonshots 115/117/118/119 (and 120/121, not yet on
  disk) are placeholder/WIP, so distinctness against the newest
  lanes rests on titles only; grepped all on-disk bodies +
  theories/theories2 to compensate. One candidate idea
  (Beurling–Selberg extremal majorants) was discarded after grep
  found it already named in `drafts/theories/t19.md` — title-only
  checking would have missed that.
- Smallest fixing rule: before claiming distinctness, grep bodies
  (not just titles) of theories/theories2 as well as moonshots;
  B-lineage files mention machinery in passing that titles hide.
- No Lean/GHA/git run, per brief; test was pure python3 arithmetic
  (Walsh orthogonality + dof count), ~7 s.
