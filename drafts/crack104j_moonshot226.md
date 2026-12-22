# Moonshot 226 (lane J) — Branch-B cubic-reciprocity lock `(y/α₁)₃ = (α₁/y)₃`

Verdict: **KILLED as an H2 crack** (proved never to eliminate any
Branch-B `y` standalone; exact computation corroborates).
Salvage: combined with the mod-27 condition it is a genuine extra
filter, killing 121/834 `(y, t mod 18)` combos at `y ≤ 5000` beyond
mod-27 alone — a sieve input, not a closure. `delta_paid=0, closes=0`.

Script: `drafts/crack104j_cubic.py` (stdlib, ~1.4s).

## Novelty grep

`cubic reciprocity` in `theories-h2.md`/`master-theory.md`/`dead_end.md`:
exactly one hit, M16.1 (`theories-h2.md:4162,4154`) — pairwise
`(α_d/α_e)₃` between cyclotomic factors, Branch A, killed at mod 3
and mod `λ⁴` (`drafts/batchQ_lambda4_result.md`). No `(y/α₁)₃`,
no Branch-B cubic symbol, in theories/master/dead_end. Mechanism is
Eisenstein cubic reciprocity with denominator `y` itself (unbounded
modulus), input `ord_p(y) | 2t` coprime to 3 — not spectral/BDDF,
not a revival of M16.1's pairwise lock.

## The moonshot

Hypothetical H2 solution `x²+x+1 = R_{2t}(y)`, Branch B:
`y` even, `y ≡ 2 (mod 9)` (hence `y ≡ 2 (mod 18)`), `t` odd,
every prime divisor of `t` is `1 mod 6`, so `3 ∤ t`, `t ≡ 1 (mod 6)`.

In `Z[ω]`, `ω²+ω+1=0`: `α = x−ω`, `N(α) = R_{2t}(y)`.
`R_{2t}(y) ≡ 3 (mod 9)` (since `y≡2 mod 9`, `2t≡2 mod 12`), so
`v₃(N(α))=1`, `x≡1 (mod 3)`, and with `λ=1−ω`,
`α = λ·α₁'`, `α₁' = ((2x+1)+(x−1)ω)/3`.
Let `α₁ = u·α₁'` be the primary associate (`α₁≡2 mod 3`);
`u` is determined by `x mod 9 ∈ {1,4,7}`:
`u = −1, −ω², −ω` respectively (checked in script).

Claim 1: `(y/α₁)₃ = 1`. Each prime `π | α₁` lies over
`p | R_{2t}(y)/3`, `p≡1 (mod 3)`, `p≠3`. Mod `p`: either
`y≡1`, or `y^{2t}≡1` from `(y−1)R_{2t}(y)=y^{2t}−1≡0`.
Either way `ord_p(y) | 2t`, coprime to 3, so `y` lies in the
subgroup `<y> ⊂ F_p^×` on which cubing is a bijection:
`y` is a cube mod `π`, symbol `1`, multiplicities included.

Claim 2: cubic reciprocity (`y` primary since `y≡2 mod 3`;
`α₁` primary; coprime since `gcd(y,R_{2t}(y))=1`; both coprime
to 3) gives `(α₁/y)₃ = (y/α₁)₃ = 1`.

RHS depends only on finite data: `x mod 9` (through `u`) and,
for each prime power `q^e ‖ y`, the bit `x≡0` or `x≡−1 (mod q^e)`
(forced by `x(x+1)≡0 (mod y)`, `gcd(x,x+1)=1`), since
`α₁ mod q = u·((2x+1)+(x−1)ω)/3` in `(Z/q)[ω]`.
Moonshot hope: for some/all Branch-B `y`, no `(bits, x mod 9)`
gives symbol `1`, eliminating `y` (ideally all of Branch B).

## Kill: exactly one `x mod 9` works per bit pattern, always

`(α₁/y)₃ = (u/y)₃·(α₁'/y)₃`; second factor depends only on bits.
`u` runs over `−1·{1, ω², ω}` as `x mod 9` runs over `{1,4,7}`.
`( −1/y)₃ = 1` (split `p≡1 mod 6` ⇒ `(p−1)/3` even; inert odd
`q` ⇒ `(q²−1)/3` even; `q=2` ⇒ `−1=1` in `F₄`).
`(ω/y)₃ = ω^S`, `S = Σ_{π^e‖(y)} e·(Nπ−1)/3`.
Since each `Nπ≡1 (mod 3)` and `∏ Nπ^e = N(y) = y²`,
`S ≡ (y²−1)/3 (mod 3)` (induction via
`(ab−1)/3 = (a−1)/3+(b−1)/3+((a−1)/3)(b−1)`, last term `0 mod 3`).
`y≡2 (mod 9)` ⇒ `(y²−1)/3 = 1+12k+27k² ≡ 1 (mod 3)`.
So `(u/y)₃` takes all three values as `x mod 9` varies:
**for every `y` and every bit pattern, exactly one `x mod 9`
satisfies the lock. No `y` is ever eliminated.** The lock only
determines `x mod 9` from the `x mod q^e` pattern, which CRT
leaves free. KILLED as a crack, in full generality, not just
in the computed range.

## Exact computation (corroboration + salvage filter)

`drafts/crack104j_cubic.py`, exact Eisenstein arithmetic
(split primes via `ω↦r`, `r²+r+1≡0 (mod q)`; inert via
`(Z/q)[ω]`), `y≡2 (mod 18)`, `y≤5000`:

```
total y = 278
patterns (bits, x9) total=5184 admissible(symbol=1)=1728   (= exactly 1/3)
y eliminated (no admissible pattern): 0
symbol exponent distribution y<2000: {0:620, 1:620, 2:620}
```

Salvage: mod 27 independently forces `x mod 9` (or is impossible)
given `y mod 27` and `t mod 18 ∈ {1,7,13}`, since
`R_{2t}(y) mod 27` is then fixed (`y−1` invertible mod 27).
The cubic lock restricts which `x mod 9` values occur over all
bit patterns (computed: admissible set is `{1,4,7}` or `{1,7}`),
so the combination kills combos mod-27 alone does not:

```
(y, t mod 18) combos=834  mod27-dead=278  cubic-extra-dead=121  live=435
```

i.e. +14.5% of combos, +43.5% relative to the mod-27 kill count,
at `y≤5000`. E.g. `y=2, t≡7 (mod 18)`: mod 27 forces
`x≡4 (mod 9)`, cubic lock admits only `x≡1,7 (mod 9)` over all
patterns. This is a proved-shape filter for Branch-B sieve work
(mod-27 + cubic lock), worth folding into any `(y,t)`-class sieve;
it does not bound `y` or `t`, does not touch Branch A, and pays
nothing toward `delta_class`/cond2/Coleman. Not LIVE as a crack.

## RESULT

```
RESULT moonshot226 verdict=KILLED_as_crack salvage=filter
  mechanism=eisenstein_cubic_reciprocity_(y/alpha1)=(alpha1/y)_branchB
  proof=exactly_one_x_mod_9_per_bit_pattern_(omega/y)=omega^S_S=1_mod3
  computed y_le_5000: y_total=278 y_eliminated=0 patterns=5184 admissible=1728
  combined_mod27: combos=834 mod27_dead=278 cubic_extra_dead=121 live=435
  delta_paid=0 closes=0
```

Friction: cubic reciprocity adjacency to dead M16.1 required a
grep + reading batchQ scope guard to confirm this is a distinct
statement (denominator `y`, Branch B) not a revival; the kill
proof came from noticing `(u/y)₃` is bijective in `x mod 9`,
which the uniform 620/620/620 symbol distribution hinted at
before the proof was written. No git/Lean/heavy CAS; caps untouched.
