# swarm117 lane125 moonshot62 — Christol automatic sequences / Mahler equations for C_t coefficients

HEAD `acb792a`. One new moonshot, cheap test run, verdict **KILLED**
below. No Lean/GHA/git.

## Distinctness

Grep for `Christol|Mahler equation|automatic sequence` over
`theories-h2.md`, `drafts/theories2/`, `drafts/swarm117_moonshot*.md`,
`drafts/swarm116_moonshot_ledger.md`, `master-theory.md`: **0 hits**
(grep exit 1). Not the digit-DP automaton of moonshot21 (that reads
digits of the *point* `y` / Mumford coefficients mod `p^k`); this reads
digits of the *coefficient index* `n` of an algebraic power series.
Not B1–B50 / theories-h2 (analytic, descent, Coleman, Selmer routes).

## The moonshot

H2 branch A: `x^2+x+1 = R_{2t}(y) = 1+y+...+y^{2t-1}`, i.e. points on
`C_t : v^2 = F_t(y) := 4R_{2t}(y)-3`, `v=2x+1`, genus `t-1`.
Hard slices: one missing independent orbit/Selmer generator at each of
t17 (span 4/5), t18 (10/11), C19 (5/6); Coleman true-annihilator and
delta_class also owed. Nothing here is claimed solved.

Christol's theorem: a power series over `F_p` is algebraic over
`F_p(z)` iff its coefficient sequence is `p`-automatic (finite
`p`-kernel: finitely many subsequences `a_{p^k n+r}`). Equivalently
algebraic series satisfy Mahler-type functional equations under the
Cartier operators. `sqrt(F_t(y)) in F_3[[y]]` is algebraic (degree 2),
so its coefficients `a_n` are 3-automatic.

Hoped-for payoffs, in decreasing ambition:
1. **Automaton sieve:** the finite automaton computing `a_n` from the
   base-3 digits of `n` gives a new finite-state local condition on
   rational points / missing-generator candidates, stronger than the
   existing mod-`p^k` Mumford sieve.
2. **Fast Coleman coefficients:** automatic generation gives each
   Taylor/Coleman-log coefficient in `O(log n)` instead of the
   `O(n)` recurrence, speeding annihilator production.
3. **Mahler extrapolation:** a Mahler equation for `a_n` (or for
   Mumford coordinates of `3^k D_0`) extrapolates finitely many known
   orbit divisors to the missing generator, as linear recurrences
   extrapolate via Berlekamp–Massey.

## Cheap test (run, exact integer arithmetic, ~14 s)

`a_n` = coefficients of `sqrt(F_t(y))` at `y=0`, `a_0=1`, via
`2 a_n + sum_{i=1}^{n-1} a_i a_{n-i} = [y^n]F_t`, computed mod 3, 9, 27
for `N = 3^8 = 6561` terms, t=6 (control) and t=17 (hard slice).
For each `k<=5` count distinct truncated kernel subsequences
`(a_{3^k n+r})_{n<81}`, `r<3^k`. Distinct truncations => distinct
kernel elements, so counts are **lower bounds** on kernel/automaton
size. `a[:12] = [1,2,0,2,1,0,0,0,0,2,1,0] mod 3` (both t, as
`F_t` agrees to that order).

| t | mod | k=2 (of 9) | k=3 (of 27) | k=4 (of 81) | k=5 (of 243) |
|---|-----|-----------|-------------|-------------|--------------|
| 6  | 3   | 7  | 7   | 9   | 9   |
| 6  | 9   | 9  | 24  | 51  | 92  |
| 6  | 27  | 9  | 26  | 76  | 197 |
| 17 | 3   | 9  | 27  | 63  | 166 |
| 17 | 9   | 9  | 27  | 76  | 220 |
| 17 | 27  | 9  | 27  | 81  | 243 (saturated) |

## Why killed

1. **No unknown, no new condition (kills payoff 1 in principle).**
   `F_t` is known exactly; automaticity is a theorem *about that known
   sequence*, not a constraint on an unknown. Any sieve predicate
   derived solely from the automaton is a function of `F_t mod 3`,
   hence of data the existing mod-`3^k` Mumford/CRT sieve already
   uses at equal or higher precision (data-processing). It cannot
   exclude a candidate that survives the same-modulus sieve, and it
   says nothing about Selmer classes, saturation, or delta_class,
   which are not functions of `F_t mod 3` alone in any usable form.
2. **Index/evaluation mismatch.** The automaton reads digits of the
   coefficient index `n`; a rational point is an *evaluation*
   `F_t(y) = square`, `y in Z`. Christol gives no finite-state
   predicate on digits of `y` — that is exactly moonshot21's digit
   DP, already staffed, and it comes from `F_t mod p^k`, not Christol.
3. **No small automaton at hard t (kills payoffs 1–2 in practice).**
   Even mod 3, t=17 has **>=166 distinct 3-kernel elements** already
   at `k=5` (vs 9 for the t=6 control): the automaton is not small
   where we need it, and building it costs at least as much as the
   coefficient table it would replace.
4. **Precision wall (kills payoff 2).** Christol is mod `p` only;
   Coleman/Strassmann work needs `p`-adic precision (prec-12 rows
   banked). Mod 9/27 the kernel counts blow up (t17: 166 -> 220 ->
   243/243 saturated; t6: 9 -> 92 -> 197): no finite-state
   compression survives lifting, consistent with algebraic series
   over `Z/p^m`, `m>=2`, not being automatic in general. And even
   mod `p`, producing all coefficients to precision `N` has output
   size `Omega(N)`, so per-coefficient `O(log n)` generation buys
   no asymptotic speedup for annihilator production.
5. **Mahler extrapolation has nothing to extrapolate (kills 3).**
   The Mahler/Cartier relations hold for the known `a_n` identically;
   the missing generator is not a term, coefficient, or subsequence
   of `sqrt(F_t)`. For `3^k D_0` Mumford coordinates, eventual
   periodicity mod `p^m` is just finiteness of `J(F_{p^m})`, already
   known and already what orbit sieves use.

## Verdict

**KILLED.** Live residue: none for H2. (Christol remains a true and
pretty fact about `C_t` coefficients, and the t=6 kernel collapsing
to 9 is a curiosity; neither moves span, saturation, Coleman, or
delta.) Do not staff an automaton/Mahler lane; if coefficient
generation ever bottlenecks, the fix is FFT-based series arithmetic
at working precision, not automaticity.

## Friction footer

- Friction: first grep for candidate topics hit theories2 t01 N07
  (tropical Jacobian) only after choosing it — sibling/theories2
  title lists should be grepped *before* picking a moonshot topic,
  which the second pick (this one) did. Smallest rule: briefs for
  moonshot lanes should include the one-line `grep -ril` distinctness
  command as step 0.
- Friction: naive `O(N^2)` series recurrence at `N=3^8` backgrounded
  (~14 s); fine here, but cheap tests should cap `N` or use the
  quadratic-equation Newton iteration to stay foreground.
- No Lean/GHA/git touched; only this file written.
