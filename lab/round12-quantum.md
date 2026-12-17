# Round 12 — Quantum Specialist: fixed-base attack a ∈ {5,8,33,37}, then [3,39]

Notation (Jay): `R_M(a)=R_N(b)`, `a` smaller/longer, `b` larger/shorter.
H1: `N=3`, `M` odd `≥15` (Runge discharged `M≤13`), `a≥3`,
`R_M(a)=b²+b+1`. Desk flipped: `x=b, y=a, n=M`; translate every desk
statement. Sources: `round11-quantum.md`, `round11-quantum-moduleD.md`,
`round11-fixedbase.md`, `round10-quantum.md` §2 (class numbers),
BGK TAMS §5.5.1 (`lab/BeGhKr-TAMS-2020.txt` ll.1089–1117; desk `x=a` there).
**No Lean checks run. Nothing submitted.** Exact-integer python only
(sympy factorisation, orbit enumeration, bad-prime search); all numbers
below recomputed this round unless cited to Round 11.

## 0. Verdicts up front (ranked)

1. **a=5 is the only elementary closure in hand** (Gaussian descent +
   Skolem prime `ℓ=17`, Round 11 fixedbase §2.1). Pilot it; nothing in
   this round displaces it. New cheap pre-filters: `5∤M`, `19∤M` (§2).
2. **a=37 is mathematically closed conditional on BHV, and is the cleanest
   labelled leaf in the programme.** Descent gives `U_M(6,37)=±1`;
   Bilu–Hanrot–Voutier primitive divisors for Lucas sequences give a
   primitive prime divisor of `U_M` for `M>30`, impossible if `U_M=±1`;
   narrowing already forces `M≡2741 (mod 5476)`, so `M>30` is free.
   BHV in Lean is infeasible; as a *labelled unproved leaf* it is one
   clean Lucas statement, far cleaner than 3 elliptic integral-point
   lists. **Flag for Jay (§7): BHV exact statement/exceptions must be
   verified from source before the leaf is written into a file.**
3. **a=8 and a=33 are Baker/elliptic/Le-gated. No elementary finish is
   known to this lab** (Skolem search negative Round 11; this round's
   Eisenstein, real-orbit, primitive-divisor and local routes all
   narrow but provably do not close, §§2–5). Descent+narrowing only,
   unless Le arrives (a=8 prime power dies; a=33 dies via Le+Pell).
4. **New universal cheap lemma (Eisenstein divisor trick, §2):** every
   prime divisor `p≠3` of `R_M(a)=b²+b+1` satisfies `p≡1 (mod 3)`;
   hence for every divisor `d∣M`, `R_d(a)` has no prime factor
   `p≡2 (mod 3)`. This kills composite `M` with a "bad" prime factor
   `ℓ` (where `R_ℓ(a)` has such a prime) for many `(a,ℓ)` — exact
   tables §2.2 — at ~80–150 shared Lean lines. It does **not** close
   any base: `M` prime `≥17` and `M=3^k·(good primes)` survive, and
   many `R_ℓ(a)` are themselves prime `≡1 (mod 3)` (e.g. `R_7(5)=19531`).
5. **New structural alternative (real-quadratic orbit, §4):**
   `X²−a(a−1)u²=a(3a+1)`, `X=2a^{(M+1)/2}`, unit
   `ε=(2a−1)+2√(a(a−1))`. Orbit representatives are generically exactly
   the `M=1` and `M=3` orbits (verified `a≤100`; extra orbits only at
   `a∈{8,9,16,25,40,49,56,81,96}`, and every extra orbit dies mod `a²`).
   Main orbits force orbit index `k≡−1 (mod a)` resp. `k≡0 (mod a)`.
   This is class-number-free and uniform in `a`, but the finish is a
   linear-form-in-logs (Baker) gate, **not** elementary: §4.3 shows
   exactly where the naive LTE closure fails. Do not budget it as a
   closer; budget it only if a uniform narrowing module is wanted.
6. **No local obstruction exists for any `a`** (§5): no modulus kills
   odd `M≥15`. Computationally verified `q≤200` (Round 11); paper
   proof sketch via CRT+Hensel in §5, with two cases flagged for Jay
   before it is quoted as a theorem. Congruence thinning cannot close
   H1 — consistent with Round 8 ceiling.
7. **BGK module: no new shortcut to the Padé core.** Module D series
   form (Round 11 continuation) remains the shortcut. The divisor
   trick and orbit module are downstream of `a≤100` and uniform in
   `a`, so they strengthen the case for the crude `a≤100` target over
   chasing `a≤39`: the cheap lemmas cost the same at 98 bases as at 37;
   only the (gated) finishers scale with base count.

## 1. The three quadratic fields, and what each buys

Equation in the three useful forms (`u=2b+1`):

```
(E)  4a^M = (a−1)u² + (3a+1)
     X² − a(a−1)u² = a(3a+1),   X = 2a^{(M+1)/2}        [multiply (E) by a]
     (a−1)(b²+b+1) + 1 = a^M,   b²+b+1 = N_{ℚ(√−3)}(b−ω)  [Eisenstein]
```

| field | element | norm | buys | gate |
|---|---|---|---|---|
| `ℚ(√(−D₀))`, `D₀=(a−1)(3a+1)` | `β`, `N(β)=a^M` (per-`a` reduced, Round 11 §2) | `a^M` | Lucas descent `V_M(P,Q)=P` / `U_M=±1` | class number; `h=1` only `a∈{5,8,33,37}` in `[3,39]` |
| `ℚ(√−3)` (Eisenstein, `h=1` always) | `β=b−ω`, `ω=e^{2πi/3}` | `R_M(a)` | prime-divisor condition `p≡1 (3)`, divisor trick (§2), Zsigmondy (§3) | `R_M(a)` is not a prime power; no descent to fixed value |
| `ℚ(√(a(a−1)))` (real) | `ξ=X+u√(a(a−1))` | `a(3a+1)` (constant!) | orbit classification, explicit unit `ε`, `k` congruence (§4) | finish is Baker (log approximation) |
| `ℚ(√a)` | `a^M=a·(a^{(M−1)/2})²` | — | Pell congruence `a∣b(b+1)` only; if `a=c²`, reduces to base `c`, exponent `2M` | no new content beyond Pell (already proved) |

`QuadraticAlgebra ℤ r s` is the Lean vehicle for the `ℚ(√−7)` maximal
order (`r=−2,s=1`, Round 11 B3) and could host `ℤ[√D]`, `D=a(a−1)`, for
§4 (star/norm API exists; no Euclidean instance needed there — orbit
reduction uses only norm, unit `ε`, and the real embedding).
Eisenstein integers: Mathlib has `EisensteinInt`? **Name-probe owed**;
§2 deliberately avoids the ring entirely (elementary order argument in
`ZMod p`), so no probe blocks it.

## 2. Eisenstein divisor trick (new, cheap, universal)

### 2.1 Lemma and proof

**Lemma E1.** If `R_M(a)=b²+b+1` and prime `p∣R_M(a)`, `p≠3`, then
`p≡1 (mod 3)`.
*Proof.* `b²+b+1≡0 (mod p)`, so `b³≡1 (mod p)`. If `b≡1` then
`p∣3`, excluded. So `orderOf (b : ZMod p) = 3`, and `3 ∣ p−1` by
`orderOf_dvd_card`. ∎ (Equivalently `−3` is a QR mod `p`.)
In Eisenstein language: `p∣N(b−ω)`, `p≡2 (mod 3)` inert, impossible.

**Corollary E2.** If `d∣M` then `R_d(a)∣R_M(a)` (geometric factorisation
`R_{ds}(a)=R_d(a)·R_s(a^d)`), so `R_d(a)` has no prime factor
`p≡2 (mod 3)`, `p≠3` (note `p=3` is `0 mod 3`, never `2`; statement is
clean: no prime factor `≡2 (mod 3)` at all).

**Corollary E3 (bad-prime certificate).** If prime `ℓ∣M` and
`R_ℓ(a)` has a prime factor `p≡2 (mod 3)`, contradiction. Certificate
data per `(a,ℓ)`: one prime `p≡2 (mod 3)` with `a^ℓ≡1 (mod p)`,
`a≠1 (mod p)` (then `p∣R_ℓ(a)` by the geometric sum mod `p`).

### 2.2 Exact tables (recomputed; factorisations by sympy, certificates
verified by direct `pow(a,ℓ,p)=1`)

Four bases, cheap certificates (small `p`, Lean-friendly):

```
a=5 :  5∤M  (p=11,  R_5(5)=781=11·71)      19∤M (p=191)
a=8 : 11∤M  (p=23)                        23∤M (p=47)
a=33: 23∤M  (p=461)     [13∤M p=5586803, 17∤M p=113357: true, pricier certs]
a=37:  5∤M  (p=11)       7∤M (p=71)       11∤M (p=2663)
       [17∤M, 19∤M true via large bad primes 109172471, 4413131: skip in Lean]
```

Good `ℓ` (no bad prime; `R_ℓ(a)` Eisenstein-good — divisor trick
silent): `a=5: ℓ=7,11,13,17` (`R_7=19531`, `R_11=12207031`,
`R_13=305175781` all prime `≡1 (3)`; `R_17=409·466344409`);
`a=8: ℓ=5,7,13,17,19` (`R_5=31·151`, `R_7=7·127·337`, all `≡1 (3)`);
`a=33: ℓ=5,7,11,19`; `a=37: ℓ=13` (`R_13` prime `≡1 (3)`).
Pattern: `R_ℓ(a)≡1 (mod 3)` whenever `a≡0,2 (mod 3)`, `ℓ` odd, so a
prime value is automatically good — bad primes are a coin flip, not a
theorem. **No claim is made that a bad prime exists for large `ℓ`.**

General `a∈[3,39]`, exact (full factorisation of `R_ℓ(a)`):

```
ℓ=5 : bad-prime kill for 27 bases; good a ∈ {8,12,17,23,24,29,30,32,33,35}
ℓ=7 : kill for 15 bases;          good a ∈ {3,4,5,6,8,9,11,13,14,15,17,21,
                                            22,26,27,29,31,33,34,35,38,39}
ℓ=11: kill for 30 bases;          good a ∈ {5,14,17,20,21,30,33}
ℓ=13: kill for 20 bases;          good a ∈ {3,4,5,6,7,8,9,11,12,14,23,25,
                                            27,32,34,37}
```

Combined with Runge (`M≤13` dead) and narrowing, surviving `M` shapes:
`M` prime `≥17`, or `M=3^k·∏(good primes ≥17)`, or `M=ℓ^k`, `ℓ≥17`
good. E.g. `a=37`: `M≡2741 (mod 5476)`, `2741` prime, and
`5,7,11∤M` — composite `M` in that class needs a good prime factor
`≥13` twice over. Narrowing, not closure. Prime powers: `R_{ℓ²}(a)`
bad-prime search (`p≤2·10⁶`) found certificates for
`(a,ℓ²)∈{(5,25),(5,121),(5,169),(8,121),(37,25),(37,49),(37,121)}`
(mostly inherited from `R_ℓ`); none small for `a=33` — do not budget
prime-power certificates beyond inheritance.

### 2.3 Lean cost

Shared module: E1 (`ZMod p` order argument) + `R_d∣R_M` + E3 assembly:
**80–150 lines / 1–2 checks**. Per certificate `(a,ℓ,p)`, `p≤2663`:
`norm_num` primality + `a^ℓ≡1 (mod p)` by `decide`/`norm_num`:
**10–30 lines each**, no check each if batched. Total for the four
bases' cheap list (9 certificates): **~200–350 lines / 2–3 checks**,
uniform in `a` — same module serves all 98 residual bases at `a≤100`
(certificates per base are the only scaling cost, and only where a
small bad prime exists).

## 3. Primitive divisors (Bang–Zsigmondy / BHV): where they bite

**Zsigmondy on `a^M−1`** (`a≥3`, `M≥15`: no exceptions): primitive
prime `p∣R_M(a)`, order of `a` mod `p` exactly `M`, so `p≡1 (mod M)`;
by E1 also `p≡1 (mod 3)`. No contradiction — `p` exists and is
consistent. Value: `M∣p−1` plus size `p≤R_M(a)` is vacuous. **Do not
budget Zsigmondy as a finisher for `V_M=P` bases.**

**BHV on the Lucas sequence** is different per base:

- `a=37`: `U_M(6,37)=±1`. BHV ⇒ primitive divisor for `M>30` ⇒
  `|U_M|>1`, contradiction. With narrowing `M≥2741` this is a complete
  mathematical closure modulo BHV. Without narrowing: BHV + finite
  check `U_M≠±1` for odd `M∈[15,29]` (exact recurrence values,
  `|U_29|~10²²`, `decide`-feasible) also closes. **Lean: BHV is a
  labelled leaf or nothing** (no Mathlib primitive-divisor API;
  formalising BHV is a research project). Leaf statement §6.
- `a=5,8,33`: `V_M(P,Q)=P`, `P²−3Q=1`. Identity (verified):
  `V_{2t+1}=D·U_t·U_{t+1}+P·Q^t`, `D=P²−4Q`, so
  `D·U_t·U_{t+1}=P(1−Q^t)`, `M=2t+1`. Primitive divisor `p∣U_t`
  forces `Q^t≡1 (mod p)` (if `p∤P`) and `p≡±1 (mod t)` — consistent,
  no contradiction (size check: primitive part of `U_t` is
  `~Q^{φ(t)/2}`, RHS `~Q^t`). BHV does **not** finish these three.
  Their finishes remain: Skolem prime (found only `a=5`), elliptic
  integral points (literature, Magma), Baker linear forms, or Le.

## 4. Real-quadratic orbit module (structural alternative, uniform in a)

### 4.1 Setup and orbit representatives

`D=a(a−1)`, `C=a(3a+1)`, `ξ=X+u√D`, `X=2a^{(M+1)/2}`, `u=2b+1` odd,
`N(ξ)=C>0`, `ε=(2a−1)+2√D=(√a+√(a−1))²`, `N(ε)=1`, `ε>1`,
`ε^{−1}=(2a−1)−2√D∈ℤ[√D]`. Multiplying by `ε^{−k}` brings `ξ` to a
representative `ξ'=X'+u'√D` with `√C≤ξ'<ε√C`, `X',u'∈ℤ`, `X'>0`,
`u'≥0`, `u'≡u (mod 2)` (parity: `u↦2X+(2a−1)u≡u (mod 2)`), and
`X'²−Du'²=C`. Bound `u'<ε√C/(2√D)<4a²/(a−1)` (using `ε<4a`,
`√C<2a`, `√D>a−1`), so representatives are a finite per-`a` enumeration.

**Computed exactly, `a∈[3,100]`:** odd-`u'` representatives are exactly
`(X',u')=(2a,1)` (`M=1` orbit) and `(2a²,2a+1)` (`M=3` orbit), except
extra orbits at `a∈{8,9,16,25,40,49,56,81,96}`:
`a=8:(40,5)`; `a=9:(30,3),(78,9)`; `a=16:(112,7)`; `a=25:(130,5),(370,15)`;
`a=40:(440,11)`; `a=49:(350,7),(1022,21)`; `a=56:(728,13)`;
`a=81:(738,9),(2178,27)`; `a=96:(1632,17)`.
In `[3,39]` only `a=8,9,16,25` have extras; of the four target bases
only `a=8`.

### 4.2 Extra orbits die mod a²; main orbits give k congruence

Orbit sequence `ξ_k=ξ'ε^k`, `X_k` its `√D`-free part,
`X_{k+1}=(4a−2)X_k−X_{k−1}`, target `X_k=2a^e`, `e=(M+1)/2≥8`.

- If `a∤X'`: `X_k≡(−1)^kX' (mod a)` for all `k` (recurrence mod `a`:
  `X_{k+1}≡−2X_k−X_{k−1}`, `X_1≡−X' (mod a)` since `a∣D`), so
  `a∤X_k`, contra `e≥1`. **Orbit dead.**
- If `a∣X'`, write `X_k=a·x_k` (preserved: `a∣D`). Then
  `x_k≡(−1)^k(x_0+2u'k) (mod a)` (from `x_1≡−x_0−2u' (mod a)`).
  Extra orbit `a=8`: `x_0=5,u'=5`, `x_k≡(−1)^k(5+2k) (mod 8)`, odd,
  never `0` — **dead for `e≥2`**. (Verified: every extra orbit
  `a≤100` has `X_k≠0 (mod a²)` for all `k`, period `≤48`.)
- Main orbits: `(2a,1)`: `x_k≡2(k+1)(−1)^k (mod a)`, so `e≥2⇒k≡−1 (mod a)`
  (for `gcd(2,a)=1`; `a` even gives the two classes of Round-12 scan,
  e.g. `a=8`: `k≡3,7 (mod 8)`). `(2a²,2a+1)`: `x_k≡2k(−1)^k (mod a)`,
  so `e≥2, k≠0⇒k≡0 (mod a)`. Size `ξ'ε^k≈4a^e` then gives
  `e≳a·log ε/log a`, i.e. an `M` lower bound `~2a·log(4a)/log a` —
  weaker than imaginary narrowing for the four bases, but uniform.

### 4.3 Why this does not close elementarily (flagged, not silently fixed)

`v_a(X_k)=e` with `k≈e·log a/log ε` requires `v_a(X_k)` to grow
linearly in `k`. LTE in `ℤ[√D]` at the ramified prime above `p∣a`
gives, with `r=v_p(X')≥1`:
`2ε^kX_k=ξ'(ε^{2k}−1)+2X'`, `v_𝔭(ξ'(ε^{2k}−1))=2+2v_p(k)`,
`v_𝔭(2X')=2r`. If `v_p(k)≠r−1`, `v_p(X_k)=min(r,1+v_p(k))`, bounded —
so a solution needs `v_p(k)=r−1` **and** cancellation in
`ξ'(ε^{2k}−1)+2X'` to precision `~e`. That cancellation is
`k` approximating a fixed `p`-adic integer `k₀`
(`k₀=log(−ξ̄'/ξ')/(2 log ε)`) to precision `p^{−e}` with
`k≪p^e` archimedeanly. Bounding that approximation is `p`-adic
Baker / linear forms in logs — **the gate**. Numerics confirm the
picture (`a=5`, orbit 1: `max v_5(X_k)=7` for `k<5000`, at `k=2604`;
Hensel lift, not a pattern). Any claim that orbit+LTE closes fixed
`a` elementarily is **false as stated**; the congruence `k≡−1 (mod a)`
is all that is elementary. Same gate as elliptic/Baker, different
packaging. Value of the module: uniform narrowing + extra-orbit kill
+ a clean S-unit/linear-form leaf statement (§6) if Jay ever wants
labelled leaves uniform in `a`.

### 4.4 Lean cost

Shared: `ℤ[√D]` via `Zsqrtd D` or `QuadraticAlgebra`, norm/star,
real embedding, orbit reduction (existence of `k` with
`ξ/ε^k∈[√C,ε√C)` — Archimedean/log argument in `ℝ`), parity,
sequence recurrence + mod-`a` formula: **250–400 lines / 3–5 checks**.
Per base: representative enumeration (`u'<4a²/(a−1)≤160` for `a≤39`,
`interval_cases` + `X'²=C+Du'²` square check): **50–120 lines / 1
check**. Payoff is narrowing only — rank below §2 and below the
`a=5` pilot; do not start before pilot verdict.

## 5. Local obstructions: none, for any a

Claim: for every modulus `q` there exist odd `M≥15` and `b` with
`R_M(a)≡b²+b+1 (mod q)`. Evidence: exact scan, no `q≤200` kills any
`a∈[3,100]` (Round 11 fixedbase §5.3). Paper sketch: CRT to prime
powers `p^e`; need `4R_M(a)−3` to be a square mod `p^e` (then `u=2b+1`
with parity). `p∤a`: take `M≡3` mod the period of `a` mod `p^{e+1}`,
giving `4R_M−3≡(2a+1)²`; Hensel if `p∤2a+1`, else use `M≡1` class
giving `u≡1`. `p∣a`: `R_M(a)→1/(1−a)` `p`-adically as `M→∞`, and
`4/(1−a)−3=(1+3a)/(1−a)=(2a+1)²+4a³/(1−a)`, a `p`-adic square near
`(2a+1)²` for odd `p∣a` (ratio `≡1 mod a³`, `p∤2a+1`); `p=2`, `a`
even: `(1+3a)/(1−a)≡1 (mod 8)`, a 2-adic square.
**Flag for Jay:** the `p∣2a+1` Hensel case and the `p=2`, `a` odd case
are sketched, not written out; quote as "no local obstruction
(computational `q≤200` + Hensel sketch)" until audited. Either way:
**budget 0 Lean lines** — its only use is killing proposals for
mod-`q` certificates in H1, including per-`a` mod-something filters.
The useful congruences are narrowing (`M≡3 mod 2Q` etc., Round 11
§3.2; `k≡−1 mod a`, §4.2), never exclusion.

## 6. Exact lemma / leaf statements

```lean
-- E1/E3 (elementary, shared)
theorem prime_dvd_repunit_mod3 {a b M p : ℕ} (hp : p.Prime)
    (h : repunit a M = b^2 + b + 1) (hpd : p ∣ repunit a M) :
    p = 3 ∨ p % 3 = 1
theorem not_dvd_of_bad_prime {a b M ℓ p : ℕ} (hp : p.Prime)
    (hp3 : p % 3 = 2) (hpa : a % p ≠ 1) (hpow : a^ℓ % p = 1)
    (h : repunit a M = b^2 + b + 1) : ¬ ℓ ∣ M
-- instances: (a,ℓ,p) = (5,5,11),(5,19,191),(8,11,23),(8,23,47),
--   (33,23,461),(37,5,11),(37,7,71),(37,11,2663)

-- Descent conclusions (Round 11 §2; M odd ≥ 15 interface)
theorem a5_lucas  : V M 4 5 = 4        -- finish: Skolem ℓ=17 (elementary)
theorem a8_lucas  : V M 5 8 = 5        -- + M ≡ 3 [MOD 128]; gated finish
theorem a33_lucas : V M 10 33 = 10     -- + M ≡ 3 [MOD 2178]; gated finish
theorem a37_lucas : U M 6 37 = (-1)^((M-1)/2)  -- + M ≡ 2741 [MOD 5476]

-- BHV labelled leaf (a=37 only; UNPROVED, verify statement vs source)
theorem bhv_leaf_37 {M : ℕ} (hM : 30 < M) : U M 6 37 ≠ 1 ∧ U M 6 37 ≠ -1

-- Elliptic labelled leaves (per a, δ = M % 3; UNPROVED, Magma in lit.)
-- Y^2 = X^3 - k, X = 4(a-1)a^(κ+δ), Y = 4(a-1)^2 (2b+1) a^δ,
-- k = 16(3a+1)(a-1)^3 a^(2δ):
--   a=5 : k ∈ {16384, 409600, 10240000}
--   a=8 : k ∈ {137200, 8780800, 561971200}
--   a=33: k ∈ {52428800, 57094963200, 62176414924800}
--   a=37: k ∈ {83607552, 114458738688, 156694013263872}
-- (BGK §5.5.1 integral points, a ≤ 39 all δ; X not of required form
--  except trivial points — importing this is importing Magma's list.)

-- Real-orbit narrowing (elementary, uniform in a)
theorem orbit_k_congr {a M b : ℕ} (ha : 3 ≤ a) (hao : Odd a)
    (hM : Odd M) (hM15 : 15 ≤ M)
    (h : repunit a M = b^2 + b + 1) :
    ∃ k : ℕ, (k ≡ a - 1 [MOD a] ∨ k ≡ 0 [MOD a]) ∧ 0 < k
    -- k = orbit index of ξ = 2a^((M+1)/2) + (2b+1)√(a(a-1)) under ε;
    -- extra orbits excluded mod a^2. a even variant (scan §4.2):
    -- orbit 1: k ≡ a/2-1 or a-1 [MOD a]; orbit 2: k ≡ 0 or a/2 [MOD a].
```

## 7. Ranked fixed-base plan + gates + flags for Jay

| rank | base(s) | route | status | Lean cost |
|---|---|---|---|---|
| 1 | `a=5` | Gaussian descent + Skolem `ℓ=17` (+ §2 pre-filters) | elementary closure on paper | 600–950 lines / 6–10 checks (Round 11) |
| 2 | all `a` | Eisenstein divisor module §2 | elementary narrowing, uniform | 200–350 / 2–3 (four bases' certs) |
| 3 | `a=37` | descent + narrowing + BHV leaf | closed mod BHV; leaf clean | descent+narrowing 550–850 / 5–8; leaf 0 |
| 4 | `a=8` | descent + narrowing `M≡3 (128)`, `11,23∤M` | gated: Baker/elliptic/Le | 500–800 / 5–8, no finish |
| 5 | `a=33` | descent + narrowing `M≡3 (2178)`, `23∤M`, `M=3s` | gated, hardest (`ω(a)=2`) | 600–900 / 6–9, no finish |
| 6 | `h=2`: `3,16,17,21` | class-group-order-2 descent | paper design owed before any Lean | unestimated; do not start |
| 7 | `h≥8` (21 of 37 in `[3,39]`) | elliptic integral points (lit.) / Le / Baker | labelled leaves only | leaf statements only |
| — | all `a` | real-orbit module §4 | uniform narrowing, Baker-gated finish | 250–400 shared + 50–120/base |

Sequencing: (i) §2 module first if any fixed-base Lean is approved —
cheapest, uniform, no ring API risk; (ii) `a=5` pilot as Round 11
sequenced; (iii) `a=37` descent only if a labelled BHV leaf is
acceptable desk currency — otherwise paper only; (iv) `a=8,33` paper
only until Skolem prime / Le / Jay's call on labelled leaves;
(v) BGK crude `a≤100` unchanged — §2/§4 uniformity means residual
98 bases cost no more in cheap lemmas than 37, and finishers are
gated either way, so do not spend Padé numerics chasing `a≤39`.

**Flags for Jay (math gaps, no silent fixes):**
1. BHV leaf: exact primitive-divisor statement, hypotheses
   (`α+β,αβ` coprime nonzero, `α/β` not root of unity — here
   `P=6,Q=37,D=−112`, satisfied) and the `M>30` threshold need
   source verification before `bhv_leaf_37` is written as a leaf.
   Formula at stake: `U_M(6,37)=±1`, `M≡2741 (mod 5476)`.
2. No-local-obstruction (§5): Hensel cases `p∣2a+1` and `p=2`, `a` odd,
   sketched only. Computational fact `q≤200` stands regardless.
3. Real-orbit LTE (§4.3): cancellation/`p`-adic approximation is the
   Baker gate; `k≡−1 (mod a)` must not be oversold as closure.
4. Elliptic leaves import Magma integral-point lists (BGK §5.5.1);
   the paper lists only points with `4(a−1)a²∣X`, so a Lean leaf
   needs the full per-curve list or the `X`-form restriction stated
   exactly — desk-value judgement, not mathematics.
5. `EisensteinInt` / `Zsqrtd` API name-probes owed at pin v4.33.1
   before §4 Lean; §2 needs neither.
