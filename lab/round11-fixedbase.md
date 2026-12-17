# Round 11 continuation — Proof Architect: fixed-base programme a ∈ {5,8,33,37} + residual triage a ≤ 100

Design only. No Lean checked, nothing submitted. Sources: `research-record.md`
(Rounds 6–10 + LTS sync), `lab/round11-{pi,pure,quantum,computational,outside,
skeptic,architect}.md`, `lab/round10-{quantum,computational,architect}.md`,
`lab/tree/R1.H1.R2.lean` (read verbatim), BGK §5.5.1 text in
`lab/BeGhKr-TAMS-2020.txt`. Computations below (factorisations, Lucas values,
Skolem-prime search, reduced forms) are exact-integer python, hypothesis/design
evidence, not Lean proof.

## 0. Scope, notation, headline verdicts

Phase One assumption (Quantum gate PASS, round11-quantum §0–1): BGK crude
redesign gives `a ≤ 100` at leaf `R1.H1.R2.H2`. Desk letters: `y = a`
(small base), `x = b` (length-3 base), `n = M` odd, `a < b`, `a ∣ b(b+1)`,
`b²+b+1 = R_M(a)`. Runge (runge2, checked) discharges `M ∈ {5,7,9,11,13}`,
so residual `M ≥ 15` odd, `a ∈ [3,100]`. Trivial solutions `M = 1, b = 0`
and `M = 3, b = a` exist for **every** `a`; any per-`a` finisher must use
`M ≥ 5` essentially. This single fact kills several naive certificates (§5).

Verdicts up front:

1. **Bad-prime, orbit-obstruction, and parity/mod certificates kill 0 of the
   98 residual H1 bases.** All three are H2 (even `M`) mechanisms
   (round11-outside §5, round11-computational §2). Lists are computed in §5
   for contrast; importing them into H1 is the orientation trap of this round.
2. **Le shortcut dominates the ring programme if Le is ever obtained.**
   Le + leaf divisibility alone kills every prime-power `a` (34 of 98,
   §5.4); Le + proved Pell congruence (`pell1.lean`) kills all `a`.
   In particular `a = 5, 37` (prime) and `a = 8 = 2³` need no ring at all
   conditional on Le. The quadratic programme below is the
   **Le-independent** alternative; its value is insurance, not speed.
3. **Descent to a Lucas equation works cleanly for all four bases**
   (class number 1, norm-Euclidean, coprime conjugates — §2). Descent alone
   does **not** close any of them: it converts `R_M(a) = b²+b+1` into
   `V_M(P,Q) = P` (a = 5, 8, 33) or `U_M(6,37) = ±1` (a = 37), with
   `M = 1, 3` as known solutions. Finishing is a Skolem/Baker/elliptic step.
4. **Skolem-prime finish: PASS for a = 5 (ℓ = 17, asymmetry verified
   exactly, §2.1); FAIL (searched, none ℓ < 30000, restricted-congruence
   search none ℓ < 20000) for a = 8, 33, 37.** Asymmetry is Wieferich-type
   rare (§3.3); do not budget Lean for 8/33/37 finishes until a prime is
   found on paper or Le arrives. Descent + narrowing for those three is
   leaf-strengthening only.
5. **Narrowing is strong and elementary** (mod `Q²` expansion + valuation
   at a prime dividing `α`, §3.2): `M ≡ 3 (mod 50)`, `3 (mod 128)`,
   `3 (mod 2178)`, `2741 (mod 5476)` for a = 5, 8, 33, 37 respectively
   (with exact-valuation side conditions). Next candidate exponents are
   therefore `M ≥ 53, 131, 2181, 2741` — but congruence narrowing alone
   never closes (CRT witness principle, Round 8).

## 1. Common setup

`u := 2b+1` (odd, positive). From `(a−1)R_M(a) = a^M − 1` and
`4(b²+b+1) = u²+3`:

```
4a^M = (a−1)u² + (3a+1).                                    (E)
```

With `D₀ = (a−1)(3a+1)`, `X = (a−1)u`: `X² + D₀ = 4(a−1)a^M`, i.e.
`N_{K/ℚ}(X + √(−D₀)) = 4(a−1)a^M` for `K = ℚ(√(−D₀))`
(round10-quantum §2). Per-`a` simplification of (E) is much cleaner than the
generic form; §2 uses it. Two structural facts, both already in the record:

- Every prime `p ∣ a` splits in `K` (`D₀ ≡ −1 (mod p)`), so there is no
  inert-prime parity kill (round10-quantum §2). Likewise `M = 1, 3`
  solutions give `p`-adic points for all `p`: no local obstruction exists.
- Pell congruence (proved, `pell1.lean`): `a ∣ b` or `a ∣ b+1`. Hence
  `b ≡ a` or `b ≡ −a−1 (mod a²)` (from `R_M(a) ≡ 1+a (mod a²)`).
  The `a`-even branch of the leaf is not special: `R_M(a)` is odd for
  `a` even (any `M`) and for `a` odd, `M` odd; `a ∣ b(b+1)` with `a` even
  is automatic at the 2-part level (`v₂(b(b+1)) ≥ 1` always, and mod-8
  analysis gives `v₂(b(b+1)) = v₂(a)` forced, never contradictory —
  checked: `a ≡ 2 (mod 4) ⇒ b ≡ 2,5 (mod 8), v₂ = 1 = v₂(a)`;
  `a ≡ 4 (mod 8) ⇒ b ≡ 3,4 (mod 8), v₂ = 2 = v₂(a)`;
  `a ≡ 0 (mod 8) ⇒ b ≡ 0,7 (mod 8), v₂ ≥ 3`). Parity kills nothing in H1.

Lucas sequences: for `α, ᾱ` roots of `t² − Pt + Q`, `V_M = α^M + ᾱ^M`,
`U_M = (α^M − ᾱ^M)/(α − ᾱ)`, recurrence `S_{n+1} = P·S_n − Q·S_{n−1}`,
`V_0 = 2, V_1 = P, U_0 = 0, U_1 = 1`. Key identity for a = 5, 8, 33:
`P² − 3Q = 1`, hence `V_3 = P³ − 3PQ = P = V_1`: the two trivial
solutions are exactly `V_M = P` at `M = 1, 3`.

## 2. Per-base programme

Summary table. `β` is the element of norm `a^M` (up to the stated factor);
`α` is the element whose powers `β` must be associated to.

| a | exact equation (E) reduced | K, disc, h | ring O_K | β, N(β) | α, (P,Q) | descent conclusion |
|---|---|---|---|---|---|---|
| 5 | `u² + 4 = 5^M` | ℚ(i), −4, 1 | ℤ[i] | `u+2i`, `5^M` | `2+i`, (4,5) | `Re α^M = 2`, `V_M(4,5) = 4` |
| 8 | `7u² + 25 = 2^{3M+2}` | ℚ(√−7), −7, 1 | ℤ[(1+√−7)/2] | `(5+u√−7)/2`, `2^{3M}` | `(5+√−7)/2 = −θ³`, (5,8) | `V_M(5,8) = 5` |
| 33 | `8u² + 25 = 33^M` | ℚ(√−2), −8, 1 | ℤ[√−2] | `5+2u√−2`, `33^M` | `5+2√−2`, (10,33) | `V_M(10,33) = 10` |
| 37 | `9u² + 28 = 37^M` | ℚ(√−7), −7, 1 | ℤ[(1+√−7)/2] | `3u+2√−7`, `37^M` | `3+2√−7`, (6,37) | `U_M(6,37) = (−1)^t`, `M=2t+1` |

Class-number verification route (all four): paper gate by reduced forms —
disc −4: `(1,0,1)`; disc −8: `(1,0,2)`; disc −7: `(1,1,2)`; in each case
`a ≤ √(|disc|/3) < 2` forces the principal form only, so `h = 1`
(recomputed exactly). Lean route is **not** class-group computation
(no Mathlib API, §4): prove the ring norm-Euclidean by rounding
(all three fields are norm-Euclidean: discriminants −4, −8, −7),
then `EuclideanDomain → PID → UFD` from Mathlib. Unit groups from
`N(ε) = 1`: ℚ(i): `{±1, ±i}` (order 4, the only case needing sign care);
ℚ(√−2), ℚ(√−7): `{±1}` (for √−7: `(s²+7t²)/4 = 1`, `s ≡ t (mod 2)`
forces `t = 0, s = ±2`).

Coprimality of conjugates (the descent licence) is uniform: any common
divisor of `β, β̄` has norm dividing both `N(β) = a^M`-power and
`N(β+β̄)`-type small integer coprime to `a`; details per base below.
Descent shape: `β = unit · π^M` (resp. product over primes above `a`),
where `π` runs over prime elements of norm `p ∣ a`. Two formalisation
routes: (i) UFD multiplicity of each `π` in `β` (needs a
coprime-conjugate ⇒ associated-power lemma, name-probe required, §4);
(ii) elementary prime-divisibility iteration: `π ∣ ββ̄`, `π` prime,
`π ∤ β̄` (coprimality) ⇒ `π ∣ β`, divide and iterate `M` times.
Route (ii) avoids general UFD power lemmas; primality of `π` is
`norm π` prime + Euclidean domain. Budget route (ii) as primary.

### 2.1 a = 5 — the pilot; Skolem finish exists (ℓ = 17)

Equation `u² + 4 = 5^M`, `u` odd. `β = u + 2i ∈ ℤ[i]`, `N(β) = 5^M`.
`gcd(β, β̄) ∣ 4i` and `N(β)` odd ⇒ coprime. `5 = (2+i)(2−i)`, both prime
(norm 5). Descent: `β = unit · (2+i)^M` or `unit · (2−i)^M`.
Mod-8 normalisation: `α = 2+i`, `α^M` has `Re ≡ 2 (mod 8)`, `Im` odd
(`α² = 3+4i`, `α⁴ ≡ 1 (mod 8)`, `M` odd); since
`{|Re|, |Im|} = {u, 2}` with `u` odd, `|Re| = 2` and `Re = +2`.
Conclusion: **`V_M(4,5) = 4`**, `M` odd `≥ 5` (known `M = 1, 3`;
`V_5 = −76`).

Finish (Skolem prime ℓ = 17, verified exactly): prime ideal
`𝔭 = (4−i)`, embedding `ℤ[i] → 𝔽₁₇`, `i ↦ 4`, `α ↦ 6`, `ᾱ ↦ 15`.
`V_M ≡ 4 (mod 17)` for odd `M` forces `M ≡ 1, 3 (mod 16)`
(values at `M = 1,3,…,15`: `4,4,9,5,9,14,12,11` — recomputed).
Asymmetry mod `𝔭²`: lift `i ↦ 38 (mod 289)` (`38² ≡ −1`), `α ↦ 40`,
`ᾱ ↦ −36`; `40¹⁶ ≡ 1 (mod 289)` (via `40²≡155, 40⁴≡38, 40⁸≡−1`),
`(−36)¹⁶ ≡ 205 ≢ 1 (mod 289)`. So `v_𝔭(α¹⁶−1) ≥ 2`,
`v_𝔭(ᾱ¹⁶−1) = 1`. For `M ≡ 1 (mod 16)`, `M ≥ 17`:
`α(α^{M−1}−1) + ᾱ(ᾱ^{M−1}−1) = 0` (from `V_M = V_1`), `M−1 = 16s`;
LTE at `𝔭` gives valuations `≥ 2 + v₁₇(s)` vs exactly `1 + v₁₇(s)`
(`α, ᾱ` units at `𝔭`), contradiction. `M ≡ 3 (mod 16)`, `M ≥ 19`:
same with `α³(α^{M−3}−1) + ᾱ³(ᾱ^{M−3}−1) = 0`. ∎ (paper proof complete;
Lean cost §4). Narrowing backup: `v₅(t−1) = 2`, `t = (M−1)/2`, i.e.
`M ≡ 3 (mod 50)`, `M ≢ 3 (mod 250)` (§3.2) — not needed if ℓ = 17 lands.

Kill criteria: if GaussianInt multiplicity/LTE bespoke lemma exceeds
~350 lines in draft, switch to integer-lift formulation
(`φ_k : ℤ[i] → ℤ/17^k`, `i ↦ r_k` Hensel lift of `√−1`, Mathlib integer
LTE `Int.emultiplicity_pow_sub_pow`); if both exceed budget, a = 5
reverts to descent+narrowing only and the pilot is declared failed —
do not silently extend.

### 2.2 a = 8 — descent clean, finish gated

Equation `7u² + 25 = 2^{3M+2}`. `β = (5+u√−7)/2 ∈ O_K`
(`u` odd ⇒ numerator coefficients match parity), `N(β) = 2^{3M}`.
`β + β̄ = 5`, so `gcd(β,β̄)` has norm dividing `gcd(25, 2^{3M}) = 1`:
coprime. Prime above 2: `θ = (1+√−7)/2`, `N(θ) = 2`, `θ' = (1−√−7)/2`.
Descent: `β = ±θ^{3M}` or `±θ'^{3M}`. With
`γ := (5+√−7)/2 = −θ³` (check: `θ³ = (−5−√−7)/2`), `M` odd gives
`β = γ^M` or `γ̄^M` up to the sign, and `Re β = 5/2 > 0` fixes sign `+`.
Conclusion: **`V_M(5,8) = 5`** (`γ` has `P = 5, Q = 8`, `P²−3Q = 1`;
`V_1 = V_3 = 5`, `V_5 = −275`).
Narrowing (§3.2, 2-adic LTE at `(θ)`): `v₂(t−1) = 6`, `t = (M−1)/2`, i.e.
`M ≡ 3 (mod 128)`, `M ≢ 3 (mod 256)`; next candidate `M ≥ 131`.
Finish: **none found.** Skolem split-prime search (condition
`V_M ≡ 5 (mod ℓ)` only at `M ≡ 1,3 (mod ℓ−1)`, plus asymmetry
`v_𝔭(α^{ℓ−1}−1) ≠ v_𝔭(ᾱ^{ℓ−1}−1)`): 417 candidate primes `ℓ < 30000`,
zero asymmetric; restricted search using `M ≡ 3 (mod 128)`:
809 candidates `ℓ < 20000`, zero asymmetric. Elliptic route
(BGK §5.5.1, `Y² = X³ − k`, `k = 16·25·7³·8^{2δ}`, `δ = M mod 3`):
Magma integral points in literature, no Mathlib rank/integral-points API.
Le route: prime power, dead conditional on Le (§5.4) — cheapest finish.
Kill criterion: no Lean finish budgeted; formalise descent+narrowing
only if desk values an `M ≡ 3 (mod 128)` leaf hypothesis.

### 2.3 a = 33 — the hard one (Le-surviving type, two split primes)

Equation `8u² + 25 = 33^M`. `β = 5 + 2u√−2 ∈ ℤ[√−2]`, `N(β) = 33^M`.
`β + β̄ = 10`, `gcd(100, 33^M) = 1`: coprime conjugates.
`3 = (1+√−2)(1−√−2)`, `11 = (3+√−2)(3−√−2)`, all four factors prime
(norms 3, 11). Descent: `β = ±α^M` or `±ᾱ^M` where the choice of prime
above 3 and above 11 gives two essentially distinct
`α₁ = (1+√−2)(3−√−2) = 5+2√−2` (`P=10, Q=33`) and
`α₂ = (1+√−2)(3+√−2) = 1+4√−2` (`P=2, Q=33`).
`α₂` branch dies mod 8: `α₂² ≡ 1 (mod 8)` in `ℤ[√−2]`, `M` odd ⇒
`Re α₂^M ≡ 1 (mod 8)`, but `Re β = ±5 ≡ 5,3 (mod 8)`. ∎
Conclusion: **`V_M(10,33) = 10`**, sign `+` (`Re α₁^M ≡ 5 (mod 8)`);
`V_1 = V_3 = 10`, `V_5 = −10550`.
Narrowing: `v₃(t−1) = v₁₁(t−1) = 2`, i.e. `M ≡ 3 (mod 2178)`,
`M ≢ 3 (mod 6534)`, `M ≢ 3 (mod 71874)`; next candidate `M ≥ 2181`.
Note `M ≡ 3 (mod 2178)` forces `3 ∣ M`: write `M = 3s`, `s ≡ 1 (mod 22)`,
`s ≥ 23`; equivalently `V_s(10, 33³) = 10` for `β' = α₁³ = 5+134√−2`.
Finish: **none found.** Skolem search: 863 candidates `ℓ < 30000`
(978 restricted, `ℓ < 20000`), zero asymmetric. Le alone does not kill
`ω(33) = 2` (§5.4); Le + Pell does. This is the base where the ring
programme would matter most and currently delivers least: descent +
narrowing only. Kill criterion: as a = 8; additionally, any claimed
finish must first survive the `M = 3s` reduction check above.

### 2.4 a = 37 — descent clean, one sign case killed elementarily

Equation `9u² + 28 = 37^M`. `β = 3u + 2√−7 ∈ ℤ[√−7] ⊂ O_K`,
`N(β) = 37^M`. `gcd(β,β̄) ∣ 6u` and `37 ∤ u` (else `37 ∣ 28`): coprime.
`π = 3+2√−7`, `N(π) = 37`, prime. Descent: `β = ±π^M` or `±π̄^M`.
Writing `π^M = s_M + t_M√−7`: `|t_M| = 2`, i.e.
**`U_M(6,37) = t_M/2 = ±1`**, and mod 37 (`U_M ≡ 6^{M−1}`,
`6² ≡ −1`) fixes the sign: `U_M = (−1)^t`, `M = 2t+1`
(`U_1 = 1`, `U_3 = −1`, `U_5 = −1331`).
Narrowing: mod `37²` expansion gives `t ≡ 1 (mod 37)` (§3.2).
Sign case `t` odd (`U_M = −1`) is then **killed**: base `M = 3` gives
`π³(π^{M−3}−1) = π̄³(π̄^{M−3}−1)`; valuation at `𝔭 = (π)` is `3` on the
left (`π^{M−3}−1 ≡ −1`), but `π̄ ≡ 6 (mod 𝔭)`, `M−3 = 2(t−1) ≡ 0
(mod 74)`, `6^{74} ≡ −1 (mod 37)`, so right valuation is `0`. Contradiction.
Hence `t` even, `M ≡ 1 (mod 4)`. Sign case `t` even: base-`M=3`
equation `π³(π^{M−3}+1) = π̄³(π̄^{M−3}+1)` + LTE at `𝔭`
(`π̄²+1 = −6π`, valuation exactly 1) forces `v₃₇(t−1) = 2`.
Combined: `t ≡ 1370 (mod 2738)`, **`M ≡ 2741 (mod 5476)`**; next
candidate `M ≥ 2741`. Finish beyond this: none found (Skolem search
435 candidates `ℓ < 30000`, 632 restricted to `U_M = 1` class
`ℓ < 20000`, zero asymmetric). Le route: prime, dead conditional on Le.
Kill criterion: as a = 8.

## 3. Shared mathematics

### 3.1 Descent licence checklist (per base, all verified above)

(i) `β ∈ O_K` exactly (parity check for a = 8; a = 37 `β` lies in the
non-maximal order `ℤ[√−7]` but descent is in `O_K`, conclusion
`β = ±π^M` lands back in the order automatically since `π ∈ ℤ[√−7]`);
(ii) `N(β)` is a prime-power product over split primes with explicit
prime elements; (iii) `gcd(β,β̄) = 1` via `β+β̄` small and coprime to `a`;
(iv) unit group known, sign/rotation normalised by mod-8 or positivity;
(v) conclusion is a Lucas equation with `M = 1, 3` known solutions.
Failure of any item for a future base (e.g. `h > 1`, ramified `p ∣ a`,
`gcd(β,β̄) > 1`) stops the programme for that base — this is exactly why
only 4 of 98 residual bases are in scope (round10-quantum table:
`h = 1` only at `a = 5, 8, 33, 37` in `[3,39]`; `h ≥ 8` for 21 of 37).

### 3.2 Narrowing lemma (mod Q² + prime-dividing-α valuation)

For `V_M(P,Q) = P`, `P² − 3Q = 1`, `M = 2t+1 ≥ 5`:
`V_M ≡ P^M − MQ·P^{M−2} (mod Q²)` (binomial expansion of `α^M + ᾱ^M`,
`j = 1` coefficient `M`) and `P² = 1 + 3Q` give `t ≡ 1 (mod Q)`.
Sharper, from `αβ(β^{t−1}−1) + ᾱβ̄(β̄^{t−1}−1) = 0` with `β = α²`
(from `V_{2t+1} = V_3`), valuation at a prime `𝔭 ∣ α`:
left valuation `3v_𝔭(α)`; right `v_𝔭(β̄−1) + v_𝔭(t−1)` by LTE,
with `v_𝔭(β̄−1) = v_𝔭(α)` from
`(α²−1)(ᾱ²−1) = Q(Q−1)`. Hence `v_𝔭(t−1) = 2v_𝔭(α)` exactly
(a = 5: `v₅(t−1) = 2`; a = 33: `v₃ = v₁₁ = 2`; a = 8 is the 2-adic
variant at `(θ)`, `v₂(t−1) = 6`, LTE step checked by hand in §2.2
derivation: `β̄−1` has `(θ)`-valuation 3, squaring raises it by exactly 1).
For a = 37 the analogue is `U_M ≡ P^{M−1} − (M−2)Q·P^{M−3} (mod Q²)`,
`P² = Q−1`, giving `t ≡ 1 (mod 37)`, then §2.4.
Formalisation: Lucas expansion mod `Q²` is elementary binomial
manipulation in `ℤ` (no ring needed if `V_M` defined by recurrence and
expansion proved by induction); valuation step needs LTE in `O_K`
at one prime ideal — bespoke, §4. The mod-`Q²` half alone
(`M ≡ 3 (mod 2Q)`) is cheap and should land first.

### 3.3 Why Skolem finishes are rare (search design + negative results)

Split prime `ℓ ∤ 2QD` (`D = P²−4Q`), `𝔭 ∣ ℓ`, `α mod 𝔭 = r ∈ 𝔽_ℓ`.
If `V_M ≡ P (mod ℓ)` forces `M ≡ 1,3 (mod ℓ−1)` (odd `M`), then
`M ≡ 1` resp. `3` base equations give
`v_𝔭(α^{M−c}−1) = v_𝔭(ᾱ^{M−c}−1)`, `c ∈ {1,3}`, and LTE reduces this to
`v_𝔭(α^{ℓ−1}−1) = v_𝔭(ᾱ^{ℓ−1}−1)`. Asymmetry (one side `= 1`, other
`≥ 2`, i.e. exactly one of `r^{ℓ−1}, r'^{ℓ−1} ≡ 1 (mod ℓ²)` for Hensel
lifts `r, r'`) therefore kills all `M ≥ 5`. But `r' = Q/r`, so asymmetry
is Wieferich-type: it requires `r^{ℓ−1} ≡ 1 (mod ℓ²)` xor
`Q^{ℓ−1} ≡ 1 (mod ℓ²)`-type accidents, probability `~2/ℓ` per candidate.
Search results (exact, this round): a = 5 found at `ℓ = 17` (first
asymmetric candidate); a = 8, 33, 37 none below 30000 (417/863/435
candidates), none in restricted-congruence search below 20000
(809/978/632 candidates). Inert primes cannot substitute: conjugation
preserves the prime ideal `(ℓ)`, so valuations of `α`- and `ᾱ`-sides are
automatically equal. **Gate: no Skolem prime on paper ⇒ no finish budget.**
Re-search at larger `ℓ` is cheap compute but a prime `ℓ ~ 10⁵` makes the
Lean residue check (`M mod ℓ−1` table) the bottleneck; cap search at
`ℓ ≤ 20000` for formalisation purposes.

### 3.4 Alternatives, honestly priced

- **Elliptic integral points** (`M = 3κ+δ`, `Y² = X³ − k`,
  `k = 16(3a+1)(a−1)³a^{2δ}`, BGK §5.5.1): literature-complete for
  `a ≤ 39` via Magma; Lean has no rank, torsion-bound, or integral-points
  API. Research project, budget 0.
- **Baker / linear forms in logs, BHV primitive divisors:** finish the
  Lucas equations in principle; no Mathlib infrastructure. Budget 0.
- **Le acquisition:** closes 5, 8, 37 immediately (prime power, §5.4)
  and 33 via Pell. Dominates everything above on expected value;
  decision is Jay/main-agent's, unchanged since Round 6.

## 4. Lean architecture, Mathlib gaps, estimates

Checker rules assumed: Mathlib-only import, zero double-quote characters,
standard three axioms, self-contained file (sibling scratch imports not
available; copy repunit API / Pell congruence patterns from
`chunk1.lean`/`pell1.lean` as needed).

Modules (shared first):

| module | content | lines | checks |
|---|---|---|---|
| A | repunit → (E), `u = 2b+1`, Lucas `V/U` def + recurrence + mod-`Q²` expansion, narrowing `M ≡ 3 (mod 2Q)` | 200–300 | 2–3 |
| B1 | ℤ[i]: GaussianInt API probe (Euclidean/UFD instances, norm, units) | 50–100 | 1 |
| B2 | ℤ[√−2]: Zsqrtd API probe; bespoke Euclidean rounding if instance absent | 100–200 | 1–2 |
| B3 | O_K for ℚ(√−7) as `QuadraticAlgebra ℤ (-2) 1`: norm/star, Euclidean rounding (Banwait-adapted, not copied wholesale), units | 200–350 | 2–4 |
| C | descent: prime element by prime norm, coprime conjugates, prime-divisibility iteration ⇒ associated power; sign normalisation | 200–300 shared + 50–100/base | 2–3 + 1/base |
| D | valuation/LTE at one prime element of O_K (multiplicity bespoke lemma: `γ = 1+πδ, π∤δ ⇒ v_π(γ^s−1) = 1+v_π(s)`, 2-adic variant for a = 8) | 200–350 | 2–3 |
| E | Skolem finish a = 5 (ℓ = 17 residue table, asymmetry mod 289, assembly) | 150–250 | 1–2 |
| F | leaf assembly per base (`M ≥ 15` interface, statement in desk letters) | 50–80/base | 1/base |

Per-base totals: **a = 5 full closure 600–950 lines / 6–10 checks**
(A+B1+C+D+E+F, pilot). a = 8 descent+narrowing 500–800 / 5–8 (no finish).
a = 37 descent+narrowing+sign-kill 550–850 / 5–8 (no finish).
a = 33 descent+narrowing 600–900 / 6–9 (two primes, α₂ mod-8 kill; no
finish). Shared B3/C/D amortise across 8/37 and partially 33 if sequenced
after the a = 5 pilot; do not start B3 before pilot verdict.

Mathlib gaps (grep-verified in record where stated; name-probes owed at
pin v4.33.1 before any check is spent):

- No class-number computation, no `O_K` for ℚ(√−7) as such;
  `QuadraticAlgebra` exists with star/norm API but **no EuclideanDomain
  instance** (round10-architect §2 grep) — B3 is bespoke.
- GaussianInt Euclidean/UFD: believed present, **probe first** (B1 is a
  probe, not a promise). Zsqrtd(−2) Euclidean instance: uncertain, probe.
- No Lucas `V/U` API; no LTE in quadratic rings (Mathlib LTE is
  ℤ/ℕ-only: `Nat.emultiplicity_pow_sub_pow`,
  `Int.emultiplicity_pow_sub_pow`, round10-architect §2).
- No Skolem/Strassmann, no BHV primitive divisor, no Baker, no elliptic
  rank/integral points. All finishes beyond §2.1 are gated on paper
  mathematics, not formalisation effort.
- Associated-power-from-coprime-product lemma name unknown; route (ii)
  prime-divisibility iteration is budgeted to avoid depending on it.

Kill criteria (programme level): (1) Le obtained ⇒ stop ring work for
5, 8, 37 immediately, reassess 33 (Pell+Le closes it too — stop all).
(2) a = 5 pilot exceeds 10 checks or D-module exceeds 350 lines ⇒
declare Skolem formalisation failed, keep descent+narrowing only.
(3) No Skolem prime `ℓ ≤ 20000` for 8/33/37 (already searched: none) ⇒
no finish checks for those bases, ever, until new paper input.
(4) Any base where descent licence (§3.1) fails on re-audit ⇒ drop base,
do not patch with class-group machinery.

## 5. Residual triage a ∈ [3,100] (98 bases)

### 5.1 Bad-prime certificate: 43 bases satisfy it, 0 die in H1

Condition (round11-outside §5): prime `p ≡ 2 (mod 3)` with
`v_p(3a+1)` odd. Computed exactly, holds for 43 bases:
3, 7, 11, 13, 15, 18, 19, 23, 27, 28, 29, 31, 35, 38, 39, 43, 45, 47, 48,
51, 53, 55, 59, 61, 62, 63, 67, 68, 71, 73, 75, 77, 78, 79, 83, 84, 87, 88,
91, 93, 95, 98, 99. Passes (55): 4, 5, 6, 8, 9, 10, 12, 14, 16, 17, 20, 21,
22, 24, 25, 26, 30, 32, 33, 34, 36, 37, 40, 41, 42, 44, 46, 49, 50, 52, 54,
56, 57, 58, 60, 64, 65, 66, 69, 70, 72, 74, 76, 80, 81, 82, 85, 86, 89, 90,
92, 94, 96, 97, 100.
**H1 verdict: kills none.** The certificate is the H2 Pell identity
`X² − (a−1)Y² = 3a+1`, `X = 2a^k`, `M = 2k` even. For H1 odd `M`,
(E) mod `p ∣ 3a+1` gives `u² ≡ −3a^M ≡ (a^{(M−1)/2})² (mod p)`
(since `a ≡ −1/3`, `M` odd): a square, no obstruction; valuation side:
`4a^M − (3a+1)` has `v_p = 0`. Note `a = 5, 8, 33, 37` all pass the
condition anyway. The 43-base list is H2 value only (density ~40% of
even `a`, round11-outside §5); do not book it against R1.H1.R2.H2.

### 5.2 Orbit obstruction: 61 bases obstructed, 0 die in H1

H2 Pell-orbit classification (round11-computational §2, exact):
obstructed `a ≤ 100` (61): 3, 6, 7, 8, 11, 13, 15, 18, 19, 21, 22, 23, 24,
27, 28, 29, 30, 31, 32, 35, 38, 39, 40, 43, 45, 46, 47, 48, 51, 53, 55,
59, 60, 61, 62, 63, 67, 68, 69, 70, 71, 73, 75, 77, 78, 79, 80, 83, 84, 85,
87, 88, 90, 91, 93, 94, 95, 96, 97, 98, 99.
Lifting (29): 4, 9, 12, 14, 16, 20, 25, 33, 34, 36, 41, 42, 44, 49, 52,
54, 56, 57, 58, 64, 66, 72, 74, 76, 81, 86, 89, 92, 100.
Excluded from classification, `a−1` square (8): 5, 10, 17, 26, 37, 50, 65, 82
(H2-dead elementarily on main, `not_square`).
**H1 verdict: kills none.** The orbit is multiplication by the real-quadratic
fundamental unit in `X² − (a−1)Y² = 3a+1`; H1 lives in the imaginary
quadratic field of §1 with finite unit group — there is no orbit, and the
`a² ∣ X` lifting condition has no H1 analogue (H1 analogue
`b ≡ a, −a−1 (mod a²)`, §1, is always satisfiable). Note the trap in
miniature: `a = 8` is orbit-obstructed and `a = 33` lifting, `a = 5, 37`
excluded — none of which says anything about their H1 status in §2.

### 5.3 Parity/mod: 0 bases die; one partial narrowing

Parity: §1, no kill (both parities of `a` compatible with odd `M`).
Prime modulus `ℓ`: no kill — if `ℓ ∣ a`, `R_M(a) ≡ 1 = 0²+0+1`;
if `a ≡ 1 (mod ℓ)`, `R_M ≡ M`, take `M ≡ 1 (mod ℓ)` odd;
else `R_M` is periodic in `M` with even period dividing `ℓ−1` up to the
affine-map period, and `M ≡ 1` class gives `R_M ≡ R_1 = 1`. In all cases
some odd `M ≥ 15` passes mod `ℓ`. Computational scan (exact): no modulus
`q ≤ 200` kills any `a ∈ [3,100]` at odd `M ≥ 15` (every `(a,q)` pair has
a hit). Partial narrowing only: `a ≡ 1 (mod 3)` (32 bases: 4, 7, 10, 13,
16, 19, 22, 25, 28, 31, 34, 37, 40, 43, 46, 49, 52, 55, 58, 61, 64, 67,
70, 73, 76, 79, 82, 85, 88, 91, 94, 97, 100) forces `M ≢ 2 (mod 3)`
(`R_M ≡ M (mod 3)`, `b²+b+1 ∈ {0,1} (mod 3)`); `M ≡ 0,1 (mod 3)` survive.
Congruence thinning ceiling (Round 8) applies: this cannot close H1.

### 5.4 What actually triages the 98 (conditional / structural)

- **Le + leaf divisibility (conditional on Le text): prime-power bases
  die (34):** 3, 4, 5, 7, 8, 9, 11, 13, 16, 17, 19, 23, 25, 27, 29, 31, 32,
  37, 41, 43, 47, 49, 53, 59, 61, 64, 67, 71, 73, 79, 81, 83, 89, 97.
  Proof: `gcd(a,b) > 1` (Le) ⇒ `p ∣ b` for the unique prime `p ∣ a`;
  `a ∣ b(b+1)`, `gcd(b+1,p) = 1` ⇒ `a ∣ b`, contradicting Le's `a ∤ b`.
  Survivors `ω(a) ≥ 2` (64): 6, 10, 12, 14, 15, 18, 20, 21, 22, 24, 26, 28,
  30, 33, 34, 35, 36, 38, 39, 40, 42, 44, 45, 46, 48, 50, 51, 52, 54, 55,
  56, 57, 58, 60, 62, 63, 65, 66, 68, 69, 70, 72, 74, 75, 76, 77, 78, 80,
  82, 84, 85, 86, 87, 88, 90, 91, 92, 93, 94, 95, 96, 98, 99, 100.
  Le + proved Pell congruence kills these too (`b ≡ 0` or `−1 (mod a)`
  vs `gcd(a,b) > 1`, `a ∤ b`): Le acquisition = full H1 closure,
  unchanged gate.
- **Class-number-1 fixed-base programme (unconditional, this file):**
  `a ∈ {5, 8, 33, 37}` only, and only a = 5 has a finish (§2.1).
  For `a ∈ [40,100]` class numbers were not recomputed here; Round 10
  table (`a ≤ 39`) already shows `h = 1` is the exception, so expect
  few or no additions — recompute before promising any.
- **Everything else (94 bases, unconditional):** no certificate in hand.
  BGK `a ≤ 100` + Runge `M ≥ 15` + narrowing congruences per base are
  hypothesis-strengthening, not closure. Honest residual after Phase One
  + this programme: 97 bases open unconditionally (a = 5 closable by
  pilot), 0 open conditional on Le.

## 6. Sequencing recommendation

1. Paper gates first (0 checks): Skeptic re-audit of §2.1 ℓ = 17 argument
   and §2.4 sign-kill; name-probes B1/B2 at pin v4.33.1.
2. If pilot approved: a = 5 only, modules A+B1+C+D+E+F, budget 10 checks,
   kill criteria §4. Success = first Le-independent fixed-base closure
   and a reusable Skolem-finish template.
3. a = 8/33/37: paper only until Skolem prime found or Le arrives.
   Descent+narrowing formalisation only on explicit desk-value judgement.
4. Triage lists §5.1–5.2 belong to H2 planning; keep them out of H1
   leaf statements. §5.4 prime-power list is the correct H1 triage
   to attach to any Le-acquisition proposal.
