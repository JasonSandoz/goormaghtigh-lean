# Swarm117 Moonshot 178 — Primitive-divisor size squeeze (Bang–Zsigmondy + LTE) as a standalone closer for the remaining slices

## Verdict: KILLED (as a standalone closer; at most a weak filter)

Cheap test run 2026-12-21 (pure Python, milliseconds, no Lean/GHA/git):
searched repunit collisions `R_n(x) = (x^n-1)/(x-1)`, `2 ≤ x < 200`,
`3 ≤ n < 12`, and compared the smallest prime `p ≡ 1 (mod n)` against
`R_n(2)` for `3 ≤ n ≤ 22`.

## The idea

For a putative Goormaghtigh equality `R_n(x) = R_m(y)` (`n,m ≥ 3`,
`{x,y}` not the known solution), take a primitive prime divisor `p` of
`x^n - 1` (Bang–Zsigmondy: exists except `(x,n) = (2,6)` and the usual
`n = 2` cases). Then `ord_p(x) = n`, so `n | p-1`, `p ∤ x-1`, hence
`p | R_n(x) = R_m(y)`. Hope: the congruence `p ≡ 1 (mod n)` plus LTE
valuation control on both sides squeezes `m, n` (or the remaining
`t`-slices) to contradiction — bypassing Selmer/orbit-divisor machinery
entirely. This is distinct in mechanism from the B1–B50 / swarm117
1–177 lines as briefed (no Selmer, Coleman, delta_class, or orbit input;
purely elementary primitive-divisor arithmetic).

## Why it dies

1. **The conclusion extracted is almost empty.** From `p | R_m(y)`:
   - if `y ≡ 1 (mod p)`, then `p | m`;
   - else `d := ord_p(y) > 1`, `d | m`, and `d | p-1`. But then
     `p | (y^m-1)/(y-1)` is *automatic* for any multiple `m` of `d`
     (denominator nonzero mod `p`). So all we learn is: some divisor
     `d > 1` of `m` divides `p-1` (which is already a multiple of `n`),
     or `p | m`. That is a restriction on which primitive prime can
     occur, not a contradiction — and Zsigmondy only gives existence of
     one such `p`, with no control over `p mod q` for prime factors
     `q | m`.
2. **No size squeeze.** The only lower bound is `p ≥ kn+1` for some
   `k ≥ 1`, while `R_n(2) = 2^n - 1` grows exponentially. Computed
   smallest admissible `p` vs `R_n(2)`: `n=17`: 103 vs 131071;
   `n=19`: 191 vs 524287; `n=22`: 23 vs 4194303. The gap widens
   exponentially, so `p | R_m(y)` never forces `y` or `m` into a
   finite checkable range beyond what is already known.
3. **LTE gives no exponent leverage.** For `p | Φ_n(x)`, `p ∤ n`,
   generically `v_p(R_n(x)) = 1` (higher valuation is a Wieferich-type
   accident, not forced). On the other side, with `m = ds`,
   `R_m(y) = R_d(y) · (1 + y^d + … + y^{d(s-1)})` and the second factor
   is `≡ s (mod p)`, so `v_p(R_m(y)) = v_p(R_d(y)) + v_p(s)` — again
   no forced growth to match against.
4. **The known solution saturates the mechanism exactly.** The search
   found the unique collision in range, `31 = R_5(2) = R_3(5)`, and it
   passes the primitive-divisor test perfectly: primitive prime of
   `2^5-1` is 31 with `ord_31(5) = 3 = m`; primitive prime of `5^3-1`
   is 31 with `ord_31(2) = 5 = n`. A test that the genuine solution
   passes with equality of orders cannot be sharpened into an exclusion
   without substantial extra input — at which point it is no longer
   this moonshot.

## Residual value

Only as a cheap necessary-condition filter inside existing machinery
(e.g. pruning candidate `(m,n)` pairs where every prime divisor of
`Φ_n(x)` is `≡ 1 (mod n)` yet shares no common factor structure with
`m`), which the current Selmer/orbit route already dominates. Do not
staff further; caps and critical path unchanged.

## Friction footer

- Friction: none material. Title-first write, then one bounded Python
  check; no Lean/GHA/git touched, per brief.
- Rule check: distinctness vs B1–B50 / swarm117 1–177 asserted by
  mechanism (elementary Zsigmondy/LTE only); if an earlier draft used
  the same mechanism under another name, this verdict (killed, with the
  saturating-solution obstruction) still stands as the cheap test.
