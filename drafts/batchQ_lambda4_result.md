# Batch Q — M16.1 mod-λ⁴ enumeration: DEAD at λ⁴

Light python only, 2026-12-21. No git/Lean/heavy/GHA/downloads.
Script: `drafts/batchQ_lambda4.py` (stdlib only, DP over the
81-element ring `Z[ω]/(9)`, exact counts). Frozen statement:
`drafts/batchP_P17_cyclotomic.md` §3. `delta_paid=0`, closes=0,
GRH/certify labels unchanged.

## Verdict

Pre-registered Q kill (batchP §3): ≥1 admissible tuple for every
`t ∈ {6,8,9,12,16,18}` ⇒ M16.1 dead at λ⁴. **Met, in the strongest
form**: not merely ≥1 tuple per `t` — *every* `(y₀, x mod 9, s)`
class survives at every `t` (all `y₀ ∈ {0,12,24}`, all admissible
`x`, all `2^τ` sign patterns), with a uniform number of `a`-tuples
per class. There is no partial thinning to price: the surviving
classes are exactly the full Branch A + `x mod 3 ∈ {0,2}` set, so
no new proved congruence either. M16.1 is dead at modulus 3
(batchP §2) and at λ⁴; per the batchP scope guard, a pairwise
cubic-reciprocity refinement `(α_d/α_e)₃` would be a new moonshot
needing its own statement, not a revival of M16.1. This also
removes the batchP §4 trigger for M16.2 ("dispatch only if
M16.1-λ⁴ shows near-incompatibility" — it shows the opposite).

## Setup as executed (exactly the frozen statement)

Elements `(a,b) = a + bω mod 9`, `ω²+ω+1=0`,
`N(a+bω) = a²−ab+b²`, conjugate `(a−b, −b)`. `Φ_d(y₀)` computed
exactly over ℤ by polynomial division (`x^d−1 = ∏_{e|d} Φ_e`),
then mod 9. For each `t`, `D_t = {d>1 : d|2t}`, `τ=|D_t|`,
`S(t,d,y₀) = {a : a≡2 (mod 3), N(a)≡Φ_d(y₀) (mod 9)}`, admissible
`x ∈ Z/9` with `x mod 3 ∈ {0,2}` and
`x²+x+1 ≡ ∏_d Φ_d(y₀) (mod 9)`, `U` forced by `(τ parity, x mod 3)`
(batchP §2), tuple `(y₀,(a_d),s,x)` counted when
`∏_d a_d^{s_d} = U·(x−ω)` in `Z[ω]/(9)`. Counts are per the frozen
tuple definition: `(a_d, s_d=−1)` and `(ā_d, s_d=+1)` are distinct
tuples, and at `y₀=0` the targets for `x=0` and `x=8` coincide
(both `(8,0)` for odd `τ`, `(1,0)` for even `τ`) so one product
counts for both `x` values. Existence/verdict are unaffected by
either multiplicity.

## Results

`|S(t,d,y₀)| = 3` for every `(t,d,y₀)` — no empty `S`, so no
`y₀`-class kill from the lift sets. Admissible `x` depends only on
`y₀`: `y₀=0` (prod `Φ ≡ 1`): `x ∈ {0,8}`; `y₀=12` (prod `≡ 4`):
`x ∈ {3,5}`; `y₀=24` (prod `≡ 7`): `x ∈ {2,6}`. Per-`y₀` tuple
counts are equal within each `t` (total/3).

| t | D_t | τ | tuples per y₀ | total tuples | surviving (x,s) classes per y₀ | a-tuples per class |
|---|---|---|---|---|---|---|
| 6 | 2,3,4,6,12 | 5 | 5184 | 15552 | 64/64 | 81 |
| 8 | 2,4,8,16 | 4 | 864 | 2592 | 32/32 | 27 |
| 9 | 2,3,6,9,18 | 5 | 5184 | 15552 | 64/64 | 81 |
| 12 | 2,3,4,6,8,12,24 | 7 | 186624 | 559872 | 256/256 | 729 |
| 16 | 2,4,8,16,32 | 5 | 5184 | 15552 | 64/64 | 81 |
| 18 | 2,3,4,6,9,12,18,36 | 8 | 1119744 | 3359232 | 512/512 | 2187 |

`Φ_d(y₀) mod 9` (in `D_t` order) and one example tuple per `t`
(`y₀=0`, `x=0`, `s` all `+`; `a_d` as `(a,b)` pairs) are printed by
the script; e.g. `t=6`: `Φ mod 9 = [1,1,1,1,1]` at `y₀=0`,
`[4,4,1,7,1]` at `y₀=12`, `[7,7,4,1,1]` at `y₀=24`, example
`a = [(2,6),(2,6),(2,6),(2,6),(5,3)]` with product `(8,0) =
ω²·(0−ω)`. Per-sign-class counts sum to the DP total at every
`(t,y₀)` (asserted in-script).

## Mutation controls (all behave; run not void)

(i) **Drop-primary** (`S` without `a≡2 mod 3`, same `x`/`U`/equation):
satisfying tuples at every `t` — totals `t=6: 20155392`,
`t=8: 559872`, `t=9: 20155392`, `t=12: 26121388032`,
`t=16: 20155392`, `t=18: 940369969152` (equal per `y₀`). OK.

(ii) **`x≡1 (mod 3)` zero**: admissible-`x` count `0` at every
`(t,y₀)` (`x²+x+1≡0 mod 3` vs prod `Φ≡1 mod 3`), hence `0` tuples
for every `U ∈ μ₆` at every `t`. OK.

(iii) **Mod-3 forced-`U` table**, re-derived by searching `μ₆` for
`2^τ ≡ U·(x−ω) (mod 3)`:

| τ parity | x mod 3 = 0 | x mod 3 = 1 | x mod 3 = 2 |
|---|---|---|---|
| even | `U=−ω²` (unique) | no `U` | `U=ω` (unique) |
| odd | `U=ω²` (unique) | no `U` | `U=−ω` (unique) |

Matches batchP §2 exactly. Additionally every surviving class's
example tuple was reduced mod 3 in-script: product `≡ 2^τ`,
equal to `U·(x−ω) mod 3`, at every `t`. OK.

Extra cross-check beyond the spec: independent brute force over
`(a_d,s_d)` at `t=8` gives `2592`, matching the DP total. Ring
sanity (`a·ā = N(a)`, units norm 1, 81 elements) and `Φ` values
(`Φ₁(12)=11, Φ₂(12)=13, Φ₃(12)=157, Φ₆(12)=133`) asserted.

```
RESULT batchQ_lambda4=1 verdict=DEAD_m16_1_lambda4 every_t>=1_tuple delta_paid=0
EXIT=0
```

(`RESULT=1` = deliverable complete with controls passing; the
verdict is DEAD. Script prints `RESULT ...=0 / EXIT=1` if any
control fails.)

Friction footer: two traps, both caught by controls before any
verdict was written. (1) The first brute-force cross-check
deduplicated targets into a set and undercounted (2160 vs DP 2592
at `t=8`): targets `U(τ,x mod 3)·(x−ω)` for distinct `x` can
coincide in `Z[ω]/(9)` (at `y₀=0`, `x=0` and `x=8` give the same
target, since `U` flips with `x mod 3`), so tuple counts must keep
per-`x` multiplicity — rule: in product-class enumerations, never
deduplicate targets across a parameter that also enters the
normalisation unit. (2) Printing every surviving class produced
~330KB of output because *all* classes survive; compact
surviving/total counts plus one example per `(t,y₀)` carry the
same information — rule: pre-register compact class reporting
(counts + example) with full listing only on partial survival.
Memory-tight respected: one stdlib script (~2s), no
git/Lean/heavy/GHA/downloads.
