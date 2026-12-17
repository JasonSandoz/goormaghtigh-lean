# Round 11 — Pure Mathematician: H2 SL2(Z) descents, orbit obstruction, Baker-gated leaves

Notation (Jay): `R_M(a) = R_N(b)`, `a` smaller base / longer length, `b` larger /
shorter. H2: `N = 3`, `M = 2k`, `k >= 2`, equation

```
R_{2k}(a) = b^2 + b + 1,        (2b+1)^2 = 4 R_{2k}(a) - 3.
```

No Lean checks run (coordinator implements); nothing submitted. Sources read:
`research-record.md`, `jay-gemini-notes-digest.md`,
`jay-gemini-chat-understanding.md`, `lab/tree/R1.H2.R1.lean` (and grep of
`lab/tree/*.lean` for duplication), Round-10 Pure/Outside RD sections.

## Verdicts

| Claim | Verdict |
|---|---|
| `a = t^2 - 1` excluded elementarily by SL2(Z) descent | **TRUE, proved below.** Stronger: every such base with `t` odd is orbit-obstructed (no norm solution with `a^2 | X` at all). |
| `a = t^2` excluded elementarily by SL2(Z) descent | **FALSE as stated / incomplete.** Descent works and kills the endpoint orbit, but terminates at the main orbit equation `Z_m = t^{2k-1}`, which is lifting (e.g. `a = 4`, `a = 36` hit `2a^2 | X_j`) and Baker/BHV-gated. The failure point is exactly the valuation step `v_p(Z_m) = (2k-1) v_p(t)` with `m < k`. |
| Orbit-obstructed vs lifting via `X_j mod a^2` | Precise definition + finite certificate below. `a = 6` obstructed (certificate given), `a = 12` lifting (hit at `j = 20`, `288 | X_20`). |
| Rank of apparition | Corrected scope in §4: `m` must be hit **spacing**, not hit index. `r_{2a} | m` in the `a | X_0` case (under the gcd hypothesis made explicit), `r_{a^2} ∤ m` in general (`a = 12`: `72 ∤ 24`); general mechanism gives `r_{a^2/gcd(a^2,q)} | spacing`, hence `r_a | spacing` when `gcd(a^2,q) | a`. |
| Baker-gated leaves | Two leaves, exact statements in §5: (i) H3 `gcd(M-1,N-1) = 2`, residual `a < 36^N` (with `N = 5` fixed-base subleaf); (ii) H2 lifting bases. Central analytic input named `bugeaud_laurent_inert`; Sprint A = QuadVal + TruncLogExp only. |

Duplication vs tree: `R1.H2.R1.lean` `not_square` excludes `a - 1` a square
(i.e. `a = s^2 + 1`), **not** `a = t^2` or `a = t^2 - 1`;
`elim_base_two_even` (`R1.H2.R2.lean:74`) is `a = 2` only. Neither family is
in the tree. Insofar as they survive the tree's branch split both lie in
branch A (`a ≡ 0 mod 6`): `a = t^2` needs `3 | t`; `a = t^2 - 1`, `t` odd,
`3 | t` gives `a ≡ 8 mod 18`, already excluded by the tree, so `3 ∤ t`.
The proofs below are unconditional (parity only), hence stronger.

## 0. Pell form (exact)

`(a-1) R_{2k}(a) = a^{2k} - 1` and `R_{2k}(a) = b^2+b+1`, so with
`X = 2a^k`, `U = 2b+1`, `D = a-1`:

```
X^2 - D U^2 = 3a + 1 = 3D + 4.        (P)
```

Check: `(a-1)(2b+1)^2 = (a-1)(4R_{2k}(a)-3) = 4a^{2k} - 4 - 3(a-1)
= 4a^{2k} - 3a - 1`, so `X^2 = (a-1)U^2 + 3a + 1`. Conversely a solution of
(P) with `X = 2a^k`, `U` odd positive gives an H2 solution with
`b = (U-1)/2`. Necessary condition used throughout: `k >= 2` gives
`2a^2 | X`, in particular `a^2 | X`. Also `a` is even (for odd `a`,
`R_{2k}(a)` is a sum of `2k` odd terms, hence even, but `b^2+b+1` is odd).

**Descent lemma (used twice).** Let `D > 0` be a nonsquare,
`eta = p + q√D > 1` with `p^2 - Dq^2 = 1` (so multiplication by `eta` is the
matrix `[[p, Dq],[q, p]] ∈ SL_2(Z)`, inverse `[[p, -Dq],[-q, p]]`), and
`N > 0`. Every `X, U ∈ ℕ` with `X^2 - DU^2 = N` descends to a **seed**
`(X_0, U_0) ∈ ℕ^2` with `X_0^2 - DU_0^2 = N` and
`√N <= alpha_0 < eta·√N`, where `alpha_0 = X_0 + U_0√D`, and
`(X, U) = (X_j, U_j)` for some `j >= 0`, `(X_{j+1}, U_{j+1}) =
(pX_j + DqU_j, qX_j + pU_j)`.

Proof: `alpha = X + U√D >= X >= √N`. Take `j >= 0` maximal with
`alpha·eta^{-j} >= √N` (exists since `eta^{-j} -> 0`); then
`alpha_0 = alpha·eta^{-j}` lies in `[√N, eta√N)`, has integer coordinates
(`eta^{-1} = p - q√D ∈ Z[√D]`), conjugate `alpha_0' = N/alpha_0 ∈
(√N/eta, √N]`, so `X_0 = (alpha_0+alpha_0')/2 > 0`,
`U_0 = (alpha_0-alpha_0')/(2√D) >= 0`, and
`U_0 < eta·√N/(2√D)`. ∎

## 1. `a = t^2 - 1`: PROVED (orbit-obstructed)

`t` even gives `a` odd, excluded by parity. Assume `t` odd, `t >= 3`,
`a = t^2 - 1` (even, `>= 8`), `D = a - 1 = t^2 - 2` (nonsquare:
`(t-1)^2 < t^2-2 < t^2`), `N = 3a+1 = 3t^2-2`. Unit:
`eta = a + t√D`, norm `a^2 - t^2(t^2-2) = (t^2-1)^2 - t^4 + 2t^2 = 1`,
matrix `[[a, tD],[t, a]]`. Note `eta < 2a` since `t√D < a`
(`t^2 D = t^4 - 2t^2 < a^2 = t^4 - 2t^2 + 1`).

**Claim: no solution of (P) has `a^2 | X`** (hence no H2 solution, since
`2a^2 | X = 2a^k`). Descend a putative solution to a seed `(X_0, U_0)`,
index `j`. Seed bound: `U_0 < eta√N/(2√D) < a·√((3a+1)/(a-1))`; for
`t >= 5` (`a >= 24`) this is `< 1.85a < 2a - 1`; for `t = 3` (`a = 8`)
`U_0 < 8√(25/7) < 15.2`, so `U_0 <= 15`.

Rotation mod `a`: `X_{j+1} = aX_j + tDU_j ≡ -tU_j (mod a)`,
`U_{j+1} = tX_j + aU_j ≡ tX_j (mod a)`, and `gcd(t, a) = 1`. Hence
`a | X_j` implies: `j` even `=> a | X_0`; `j` odd `=> a | U_0`
(induction on the pair of divisibilities). Since `a^2 | X_j`, `a | X_j`.

*Case `j` even, `a | X_0`.* (P) mod `a` gives `U_0^2 ≡ 1 (mod a)`.
With the bound, `U_0 ∈ {1, a-1, a+1}` for `t >= 5`
(`U_0 ∈ {1, 7, 9, 15}` for `t = 3`). All impossible:
- `U_0 = 1`: `X_0^2 = D + N = 4t^2 - 4 = 4(t^2-1)`, so `(X_0/2)^2 = t^2-1`,
  strictly between `(t-1)^2` and `t^2` for `t >= 2`. No.
- `U_0 = a-1 = t^2-2`: `X_0^2 = (t^2-2)^3 + 3t^2 - 2
  = t^6 - 6t^4 + 15t^2 - 10`, strictly between `(t^3-3t)^2`
  (difference `6t^2-10 > 0`) and `(t^3-3t+1)^2` (difference
  `2t^3-6t^2-6t+11 > 0` for `t >= 5`). For `t = 3`: `X_0^2 = 368`,
  `19^2 < 368 < 20^2`. No.
- `U_0 = a+1 = t^2`: `X_0^2 = t^6 - 2t^4 + 3t^2 - 2`, strictly between
  `(t^3-t)^2` (diff. `2t^2-2`) and `(t^3-t+1)^2`
  (diff. `2t^3-2t^2-2t+3 > 0`, `t >= 2`). No.
- `t = 3`, `U_0 = 15`: `X_0^2 = 25 + 7·225 = 1600`, `X_0 = 40`, but then
  `alpha_0 = 40 + 15√7 = 5(8+3√7) = eta·√N`, contradicting
  `alpha_0 < eta·√N`. (Also `U_0 = 1, 9` give `X_0^2 = 32, 592`, nonsquares.)
  No.

*Case `j` odd, `a | U_0`.* Bound gives `U_0 ∈ {0, a}`.
- `U_0 = a = t^2-1`: `X_0^2 = t^6 - 4t^4 + 8t^2 - 4`, strictly between
  `(t^3-2t)^2` (diff. `4t^2-4`) and `(t^3-2t+1)^2`
  (diff. `2t^3-4t^2-4t+5 > 0`, `t >= 3`). No.
- `U_0 = 0` (endpoint orbit): `X_0^2 = N = 3t^2 - 2`, `gcd(X_0, a) = 1`
  (common divisor divides `X_0^2 - 3a = 1`). Write
  `eta^j = P_j + Q_j√D`; `X_j = X_0 P_j`, `P_0 = 1`, `P_1 = a`,
  `P_{j+1} = 2aP_j - P_{j-1}`. Induction gives, mod `a^2`:
  `P_{2m} ≡ (-1)^m`, `P_{2m+1} ≡ (-1)^m (2m+1) a`.
  (Step: `P_{2m+2} = 2aP_{2m+1} - P_{2m} ≡ -P_{2m}` since `a | P_{2m+1}`;
  `P_{2m+3} = 2aP_{2m+2} - P_{2m+1} ≡ 2a(-1)^{m+1} - (-1)^m(2m+1)a`.)
  For `j = 2m+1` odd, `a^2 | X_j = X_0P_j` forces
  `a | X_0·j`, hence `a | j`. But `a` is even and `j` is odd. Contradiction.

∎ So `a = t^2 - 1` (`t` odd) is orbit-obstructed in the sense of §3, and
with parity there is **no H2 solution with `a = t^2 - 1`, any `t >= 2`,
any `k >= 2`**. The mechanism: `eta` has `p = a`, so the mod-`a` rotation
is strong enough that seed forcing leaves only the endpoint orbit, and
endpoint hits `a | X_j` never lift to `a^2 | X_j` because the lift factor
is exactly `j`, coprime to the parity condition. Contrast §2, where
`p = t = √a`.

Lean-ready statements:

```lean
theorem obstructed_sq_sub_one {t X U : ℕ} (ht : 3 ≤ t) (htodd : Odd t)
    (h : X ^ 2 = (t ^ 2 - 2) * U ^ 2 + (3 * t ^ 2 - 2)) :
    ¬ (t ^ 2 - 1) ^ 2 ∣ X

theorem no_h2_sq_sub_one (t b k : ℕ) (ht : 2 ≤ t) (hk : 2 ≤ k) :
    Goormaghtigh.repunit (t ^ 2 - 1) (2 * k) ≠ Goormaghtigh.repunit b 3
```

Formalization cost driver: the descent lemma (real interval
`[√N, eta√N)`, maximal `j`, conjugate bounds). Everything after is
integer arithmetic / squeezes / one induction mod `a^2`.

## 2. `a = t^2`: descent succeeds, exclusion FAILS at the main orbit

`t` odd gives `a` odd, parity-excluded; assume `t` even. (Surviving the
tree further needs `3 | t`, `t >= 6`; the reduction below is for `t >= 3`
even.) `D = t^2 - 1`, `N = 3t^2 + 1`, `eta = t + √D`, norm 1,
matrix `[[t, D],[1, t]]`. Here `p = t = √a`, not `a` — this is the whole
difference from §1.

Seed bound: `U_0 < eta√N/(2√D) < t·√((3t^2+1)/(t^2-1)) < 2t` for
`t^2 > 5`. Rotation mod `t`: `X_{j+1} ≡ -U_j`, `U_{j+1} ≡ X_j (mod t)`.
Actual solution `X_j = 2t^{2k}` is divisible by `t`, so:

- `j` odd `=> t | U_0 => U_0 ∈ {0, t}`.
  `U_0 = 0`: endpoint, `X_0^2 = 3t^2+1`.
  `U_0 = t`: `X_0^2 = (t^2-1)t^2 + 3t^2 + 1 = (t^2+1)^2`, seed
  `(t^2+1, t) = (2t-√D)·eta` — the conjugate of the main seed below.
- `j` even `=> t | X_0`, `X_0 = tτ`: (P) gives
  `t^2(τ^2 - U_0^2 - 3) = 1 - U_0^2`, so `m := (U_0^2-1)/t^2 ∈ {0,1,2,3}`
  (`U_0 < 2t`; `U_0 = 0` impossible since then `t^2 | 1`), and
  `τ^2 = U_0^2 + 3 - m`. `m = 1`: `U_0^2 = t^2+1`, impossible.
  `m = 2`: `τ^2 = U_0^2+1`, impossible. `m = 3`: `U_0^2 = 3t^2+1 = N`,
  `τ = U_0`, `alpha_0 = U_0·eta = eta·√N`, excluded by the half-open
  interval (this is the endpoint orbit shifted by one). Remaining
  `m = 0`: **main seed `(X_0, U_0) = (2t, 1)`**.

Endpoint orbit (`U_0 = 0`, `j = 2m+1` odd): as in §1,
`P_{2m+1} ≡ (-1)^m(2m+1)t (mod t^2)` for `eta^j = P_j + Q_j√D`, and
`gcd(X_0, t) = 1` (`X_0^2 = 3t^2+1`). `t^2 | X_j` forces `t | j`,
impossible for `t` even, `j` odd. **Endpoint killed**, same parity trick.

Main and conjugate orbits: main seed `alpha_0 = 2t + √D`, `j = 2m` even.
`X_{2m}` is divisible by `2t` (base `X_0 = 2t`, `X_2 = 2t(3t^2-2)`;
recurrence `X_{2m+2} = (4t^2-2)X_{2m} - X_{2m-2}` from
`eta^2 + eta^{-2} = 4t^2-2`). Define `Z_m = X_{2m}/(2t) ∈ ℤ`:
`Z_0 = 1`, `Z_1 = 3t^2-2`, `Z_{m+1} = (4t^2-2)Z_m - Z_{m-1}`.
Conjugate seed at odd `j` gives `X_j = X_{-(j+1)}^{main}`, i.e. the same
sequence at negative index `Z_{-m}` (`Z_{-1} = t^2`). The equation becomes

```
Z_m = t^{2k-1}   (m >= 1)   or   Z_{-m} = t^{2k-1}   (m >= 1),   |m| <= k,
```

with `m < k` in the positive case (`X_{2m} > alpha_0 eta^{2m}/2 >
t·eta^{2m} > t^{2m+1}`, so `m >= k` gives `X > 2t^{2k}` for `t >= 2`),
`m <= k` in the negative case, and congruences
`Z_m ≡ (-1)^m (m+1) (mod t)`, `Z_{-m} ≡ (-1)^{m-1}(m-1) (mod t)`
(recurrence mod `t`), forcing `t | m+1` resp. `t | m-1`. In particular
`k > t - 1`. **No contradiction.** This is where the claimed elementary
proof dies:

1. **The family is lifting, not obstructed.** `t = 2` (`a = 4`): main orbit
   `X_6 = 7744`, divisible by `2a^2 = 32` (`Z_3 = 1936 = 2^4·121`).
   `t = 6` (`a = 36`, branch A): `Z_35` divisible by `216 = 6^3`
   (recurrence mod `216`), so `X_70` divisible by `2a^2 = 2592`.
   Orbit-mod-`a^2` obstruction cannot exclude `a = t^2`, even in branch A.
2. **Naive LTE is false.** Needed: `v_p(Z_m) = (2k-1)v_p(t)` for `p | t`,
   with `m < k`, `t | m+1`. A bound `v_p(Z_m) <= v_p(m+1) + C` with small
   absolute `C` is false: `t = 2`, `m = 211` gives `v_2(Z_m) = 11` while
   `v_2(m+1) = 2` (recurrence mod `2048`); `m = 3` already gives
   `v_2 = 4 > v_2(4) = 2`. Valuations grow like `log_p m` (p-adic zero of
   the analytic continuation of `Z_m`, approximated by integers `m`), so
   beating `(2k-1)v_p(t)` with `m < k` is a lower bound for a p-adic
   linear form in logarithms — Baker/Bugeaud–Laurent territory
   (`bugeaud_laurent_inert` for `p = 3`, inert since `D ≡ -1 (mod 3)`),
   or BHV primitive divisors for the Lucas-type sequence `Z_m`.
   Congruences and size alone give only `t | m+1`, `m < k`.

So: SL2(Z) descent is a **reduction**, not an exclusion, for `a = t^2`.
Lean-ready reduction (provable elementarily) and gated leaf (not proved):

```lean
-- Z t : ℤ → ℤ by Z t 0 = 1, Z t 1 = 3*t^2 - 2,
-- Z t (m+1) = (4*t^2 - 2) * Z t m - Z t (m-1)  (two-sided recurrence)
theorem h2_sq_reduction {t b k : ℕ} (ht : 3 ≤ t) (hteven : Even t)
    (hk : 2 ≤ k) (h : Goormaghtigh.repunit (t^2) (2*k)
      = Goormaghtigh.repunit b 3) :
    ∃ m : ℤ, 1 ≤ |m| ∧ |m| ≤ k ∧ (t : ℤ) ∣ m + 1 ∧ Z t m = t ^ (2*k - 1)

-- GATED LEAF (Baker/BHV), equivalent to no_h2_sq given the reduction:
theorem sq_orbit_leaf {t m k : ℕ} (ht : 6 ∣ t) (hm : 1 ≤ m) (hmk : m < k)
    (hdvd : t ∣ m + 1) : Zpos t m ≠ t ^ (2*k - 1)   -- + negative-index twin
```

## 3. Orbit-obstructed vs lifting bases: definitions and certificate

Fix even `a >= 2` with `D = a-1` nonsquare (`a = s^2+1` is already
excluded by tree `not_square`; `a = 2` by `elim_base_two_even`).
Intrinsic definitions (no choice of unit):

```lean
def Lifting (a : ℕ) : Prop :=
  ∃ X U : ℕ, X ^ 2 = (a - 1) * U ^ 2 + (3 * a + 1) ∧ a ^ 2 ∣ X

def OrbitObstructed (a : ℕ) : Prop :=
  ∀ X U : ℕ, X ^ 2 = (a - 1) * U ^ 2 + (3 * a + 1) → ¬ a ^ 2 ∣ X
```

`OrbitObstructed a` implies no H2 solution at base `a` (since
`a^2 | 2a^k = X`). By the descent lemma, for any norm-1 unit
`eta = p + q√D > 1` in the **order** `Z[√D]` (not the maximal order —
half-integer units need not preserve the orbit; e.g. `a = 6`, `D = 5`,
fundamental unit of the order is `9 + 4√5`, not `(1+√5)/2`), every norm
solution is `X_j` for a seed `(X_0, U_0)` in `[√N, eta√N)`, `j >= 0`.
Hence the intrinsic definition equals: *no seed orbit hits
`X_j ≡ 0 (mod a^2)`* — the `X_j mod a^2` formulation. (Sharper necessary
condition is `2a^2 | X`; `a^2`-obstructed is sufficient, and some
`a^2`-lifting bases may still be `2a^2`-obstructed. Keep both levels
distinct in certificates.)

**Certificate that `a` is obstructed** (finite, Lean-checkable):
1. `p, q` with `p^2 - Dq^2 = 1`, `p, q > 0` (any such `eta`; fundamental
   unit of the order minimizes the seed list but is not required —
   a power of it gives finer orbits and a larger, still finite, list).
2. Integer seed bound `B` with `U_0 <= B` for all seeds, proved from
   `U_0 < eta√N/(2√D)` by explicit sqrt inequalities; complete list of
   norm solutions `(X_0, U_0)`, `U_0 <= B`, with `alpha_0 < eta√N`
   (completeness = checking `N + DU^2` is a square only for listed `U`,
   `U = 0..B`).
3. For each seed, a period `s` of the vector `(X_j, U_j) mod a^2` under
   `[[p, Dq],[q, p]]` (exists: matrix in finite `SL_2(Z/a^2)`) and the
   residues `X_j mod a^2`, `j < s`, none `0`. Verification is recurrence
   arithmetic mod `a^2` plus return of the seed vector.
Then descent + periodicity gives `a^2 ∤ X` for every norm solution.
Certificate size is governed by `eta` (regulator) and the period
(`<= |SL_2(Z/a^2)| = O(a^6)` worst case); per-base test `a <= 1000` via
full period mod `a^2` is the chat's programme — obstructed bases become
Lean certificates, lifting bases go to the Baker leaf (§5).

**Certificate that `a` is lifting** is one hit: a seed and index `j` with
`X_j ≡ 0 (mod a^2)` (recurrence mod `a^2`), or explicit `(X, U)`.

Examples (arithmetic verified by recurrence mod `a^2` / `2a^2`):
- `a = 6` **obstructed**: `D = 5`, `N = 19`, `eta = 9 + 4√5`,
  `U_0 < 18` (`eta < 18`, `√19 < 4.36`, `2√5 > 4.47`), so `U_0 <= 17`;
  `19 + 5U^2` is a square only for `U = 3, 5` (`U = 0..17` values
  `19,24,39,64,99,144,199,264,339,424,519,624,739,864,999,1144,1299,1464`).
  Seeds `(8,3)`, `(12,5)`; `X_j mod 36` periods
  `8, 24, 28, 12` and `12, 28, 24, 8` — never `0`. Hence no H2 solution
  at `a = 6` (tree does not exclude `a = 6`: it passes the mod
  `17/7/13/19` residue sets).
- `a = 12` **lifting**: `D = 11`, `N = 37`, `eta = 10 + 3√11`, seeds
  `(9,2)`, `(24,7)`. Seed `(24,7)`: `X_j mod 288` for `j = 0..20` is
  `24,183,180,249,192,135,204,201,72,87,228,153,240,39,252,105,120,279,
  276,57,0`; `X_20` divisible by `288 = 2a^2`. So `a^2 | X` (even
  `2a^2 | X`) cannot close `a = 12`; S-unit / p-adic log input is
  essential. (Seed `(9,2)` hits `0 mod 144` at `j = 3` but only
  `144 mod 288` — the `a^2` vs `2a^2` distinction is real.)
- `a = t^2 - 1`, `t` odd: obstructed uniformly (§1, no per-base check).
  `a = t^2`: lifting in general (`a = 4, 36` above).

## 4. Rank of apparition: corrected scope

For `eta = p + q√D`, let `U_j = U_j(2p, 1)` be the Lucas sequence
(`U_0 = 0`, `U_1 = 1`, `U_{j+1} = 2pU_j - U_{j-1}`; `eta^j = P_j + qU_j√D`)
and `r_d` = least `j > 0` with `d | U_j` (rank of apparition).
Rank divisibility holds for all `d`: `d | U_j ⟺ r_d | j`.
(Elementary: `A = [[2p,-1],[1,0]]`, `A^j = [[U_{j+1},-U_j],[U_j,-U_{j-1}]]`;
if `d | U_r` then Cassini `U_{r+1}U_{r-1} - U_r^2 = 1` gives
`A^r ≡ uI (mod d)`, `u = U_{r+1}` a unit mod `d`; write `j = qr + s`,
`U_j ≡ u^q U_s (mod d)`, so `d | U_j` forces `U_s ≡ 0`, `s = 0` by
minimality.)

**`m` is hit spacing, not hit index.** Let `s > 0` be the spacing between
consecutive hits `j, j+s` with `a^2 | X_j, X_{j+s}` on one seed orbit.
Then `eta^s ≡` rational integer `(mod a^2)` in `Z[√D]`: indeed
`eta^s = alpha_{j+s}·alpha_j' / N`, `alpha_{j+s} ≡ U_{j+s}√D`,
`alpha_j' ≡ -U_j√D (mod a^2)`, product `≡ -DU_jU_{j+s} (mod a^2)`, and
`N = 3a+1` is invertible mod `a^2`. Hence the `√D`-coefficient vanishes:
`a^2 | qU_s`, i.e.

```
r_{a^2 / gcd(a^2, q)}  |  s        (hit spacing).
```

Consequences and corrections:
- General: `r_a | s` whenever `gcd(a^2, q) | a` (then
  `a | a^2/gcd(a^2,q)` and `r_a | r_{a^2/gcd(a^2,q)}`). This hypothesis
  must be checked per base (it fails if a squared prime factor of `a`
  divides `q`); the chat's "general `r_a` divides hit spacing" is this
  statement with the hypothesis suppressed.
- `a | X_0` orbits: chat form `r_{2a} | m`, `r_{a^2} ∤ m` with
  `m = s` = spacing. This holds when `gcd(a^2, q) | a/2` (then
  `2a | a^2/gcd(a^2,q)`), and `r_{a^2} | s` is **false in general**:
  `a = 12`, seed `(24,7)` (`a | X_0`), hits mod `144` at `j ≡ 20 (mod 24)`,
  spacing `m = 24`; `U_j(20,1)` ranks `r_12 = 6`, `r_24 = 12`,
  `r_144 = 72`: `12 | 24` but `72 ∤ 24`. Mechanism: `q = 3`,
  `a^2/gcd(a^2,q) = 48`, `r_48 = 24 | s` exactly.
- No rank divisibility for the hit **index** `j`: `a = 12` hit at
  `j = 20`, but `r_12 = 6 ∤ 20`, `r_24 = 12 ∤ 20`, `r_144 = 72 ∤ 20`.
  From `a | X_0` and a hit `a^2 | X_j` one only gets `a | qU_j`
  (same ratio argument mod `a`), i.e. `r_{a/gcd(a,q)} | j`
  (`r_4 = 2 | 20`). Any argument claiming `r_{a^2} | j`, or
  `a | X_0 => a^2 ∤ X_j` for all `j`, is falsified by `a = 12, j = 20`.

Zero-run / spacing constraints of this type bound gaps between hits;
they give **no upper bound** on the first hit index or on `k`. That is
precisely the Baker gate.

## 5. The two Baker-gated leaves (exact statements)

"Baker-gated" = every known route needs linear forms in logarithms
(Bugeaud–Laurent p-adic, central result to formalize named
**`bugeaud_laurent_inert`** — inert prime `p` in `Q(√D)`, two p-adic
logs; Sprint A this round is QuadVal + TruncLogExp only, per alignment
addendum — no BL result is claimed formalized). Not a claim of
independence or falsity.

### Leaf 1: H3, `gcd(M-1, N-1) = 2`, residual `a < 36^N`

BGK Theorem 1 (record Round 10): `d = gcd(M-1,N-1) > 1` implies
`a < (3d)^{4N/d}`; at `d = 2`, `a < 6^{2N} = 36^N`. (`d = 2` forces
`M, N` odd.) The residual leaf — BGK supplies the bound, this leaf is
what remains; it is **not** a finite check, since `N` is unbounded and
the bound grows exponentially in `N`:

```lean
theorem h3_gcd_two_leaf {a b M N : ℕ} (ha : 2 ≤ a) (hab : a < b)
    (hN : 4 ≤ N) (hNM : N < M) (hgcd : Nat.gcd (M - 1) (N - 1) = 2)
    (hbound : a < 36 ^ N) :
    Goormaghtigh.repunit a M ≠ Goormaghtigh.repunit b N
```

`N = 5` fixed-base subleaf (chat: congruences close no fixed base,
Runge bounds `a` for fixed `M` but gives no bound on `M` for fixed `a`,
Baker unavoidable). `gcd(M-1, 4) = 2` iff `M ≡ 3 (mod 4)`; `36^5 =
60466176`:

```lean
theorem h3_n5_leaf {a b M : ℕ} (ha : 2 ≤ a) (hab : a < b)
    (hM : 5 < M) (hM4 : M % 4 = 3) (hbound : a < 36 ^ 5) :
    Goormaghtigh.repunit a M ≠ Goormaghtigh.repunit b 5
```

Per fixed `a` this is the exponential Diophantine
`a^M (b-1) - b^5 (a-1) = b - a` in unknowns `M, b`; congruence conditions
on `M` are periodic and (per chat, not re-proved here) always solvable,
Runge's bound on `a` grows with `M`, so bounding `M` needs a linear
form in logs. Same for general `N` in Leaf 1.

### Leaf 2: H2 lifting bases

```lean
theorem h2_lifting_leaf {a : ℕ} (ha : 2 ≤ a) (haeven : Even a)
    (hlift : Lifting a) (b k : ℕ) (hk : 2 ≤ k) :
    Goormaghtigh.repunit a (2 * k) ≠ Goormaghtigh.repunit b 3
```

Equivalently per fixed lifting `a`: the orbit equation `X_j = 2a^k`
(`j, k` unbounded) has no solution, although `a^2 | X_j` occurs
(e.g. `a = 12`, `j = 20`). Proof route: choose prime `p | a` inert in
`Q(√(a-1))` when available (`D ≡ -1 (mod p)`, inert iff `p ≡ 3 (mod 4)`;
branch A `6 | a` gives `p = 3`; `a = 12`, `p = 3`, `D = 11` is the
blueprint case), p-adic linear form in two logs
(`bugeaud_laurent_inert`) bounds the index `j`, then finite digit check
(`O(log Mmax)` digits, no LLL). Bases with no inert prime divisor of `a`
need the split-prime / S-unit variant — same Baker gate, different
central lemma; do not quote `bugeaud_laurent_inert` for them.
The `a = t^2` family (§2) is a subcase of this leaf, not a separate
elementary exclusion.

Together: H2 = obstructed bases (certificates, §3; includes
`a = t^2 - 1` uniformly, `a = 6`) + Leaf 2; H3 `gcd = 2` slice =
BGK bound + Leaf 1. Neither leaf is closed by congruences, descent,
Runge, or orbit periodicity alone. Never claim closure.
