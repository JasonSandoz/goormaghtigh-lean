# Round 8 — Outside-the-Box: simplifications, LTE design, density warnings

Jonas Bergström, Outside-the-Box Researcher. No Lean checks run, no Lean
files edited. Sources read: `research-record.md` Round 7 (ll.552–662),
`lab/round7-outside.md`, `agent.txt` gap-two notes, `fencepost.lean`,
`h2mod5.lean`, `jay-h3-fencepost-and-h2-filters.md`, and the
`jacobi_transfer`/`jacobi_transfer'` pattern in `lab/tree/R1.H2.R1.lean`
(ll.432–574). Small Python evaluations below are sanity checks of
identities/congruences, not proofs and not Lean verification.

Notation: `R_k(b)=1+b+…+b^{k-1}` (`repunit b k`). Desk H2 orientation is
`R_3(x)=R_n(y)`, `n` even; Jay's filters use the opposite letters
(`R_m(a)=R_3(b)` below, `a` = even-length base = desk `y`).

Headline, in priority order:

1. **Gap-two even–even is cheaper than the Round-7 estimate.** Taking
   `|U'|` in descent deletes the hardest positivity argument and the
   whole classification `A^k(1,1)`. Core ≈90–130 lines, assembly
   ≈50–70. Two checks, high confidence. It closes no leaf.
2. **The odd–odd Lucas LTE has an elementary special-case proof**
   (recurrence + Taylor congruence mod `p²`, plus one mod-`W_3` trick
   for `p=3`), with no binomial sums, no Lucas ring, no prime ideals.
   It is still ≈250–350 lines on top of pair/classification
   infrastructure, so unconditional gap-two does **not** fit safely in
   the same 8 checks as everything else. Exact design in §2.
3. **Jacobi extension should be one generic `2^a` theorem**, not
   case-by-case copies: `t≡1 mod 4 ⇒ J(4y+1|257)≠-1` and
   `t≡1 mod 8 ⇒ J(4y+1|65537)≠-1` are corollaries of one statement
   proved by the existing `jacobi_transfer'` pattern. ≈130–170 lines,
   2 checks. Density thinning only; CRT witness caps it.
4. **H2 filters via order/`ZMod` are formalizable without R1's prime
   package, but duplicative.** The mod-9 parts are nearly free; the
   divisor-residue parts need a prime-factor-residue lemma. Recommend
   0 checks unless a standalone API is wanted.
5. **Fencepost `k=3`: no direct trick. Allocate 0.** Naive fences
   either fail or bracket with width `2x/d`, so the `omega` closure
   has no analogue. §5.

---

## 1. Gap-two even–even: descent with `|U'|`, no classification

Round 7 §1.3–1.4 estimated 150–220 lines for a generic descent lemma
(classification `(U,V)=A^k(1,1)`, positivity of both descended
coordinates via the `Δ` argument) plus 60–90 assembly. Both costs are
avoidable for even–even.

### 1.1 The simplification

Equation (P): `tU²+1=(t+1)V²`, `U=x^r`, `V=y^s`, `y=2t+1`, `x=y+2`.
Descent `D(U,V)=((2t+1)U-2(t+1)V, (2t+1)V-2tU)`. Observe:

- The equation and both divisibility statements only see `U'²` and
  `y ∣ U'`. So replace the signed first coordinate by its `natAbs`.
  Positivity of `U'` — the `Δ` argument, the only non-obvious step in
  Round 7 §1.3 — is then never needed. Only `V'>0` and `V'<V` are
  needed, and both are short (below).
- Carry the invariant "`y` divides exactly one of `U,V`" down the
  descent instead of classifying solutions. Descent swaps
  divisibility: with `m ∣ 2t+1`,
  `U'_signed=(2t+1)U-2(t+1)V ≡ -V (mod m)` and
  `V'=(2t+1)V-2tU ≡ U (mod m)`, since `2(t+1)=(2t+1)+1≡1` and
  `-2t≡1 (mod m)`. So exactly-one is preserved, `V` strictly
  decreases, and `V=1` forces `U=1` (for `t≥1`), contradicting
  exactly-one when `m≥2`. No ascent map, no pair sequence, no
  uniqueness.
- Initial exactly-one: `y ∣ V=y^s` (`s≥1`) and `y ∤ U=x^r` since
  `gcd(y,x)=gcd(y,2)=1` (`y` odd). This `y∤U` is the price of avoiding
  classification; it is ~10 lines via coprimality, versus ~70 for
  positivity + classification.

### 1.2 Concrete Lean statements (ℕ statement, ℤ proof)

State the equation in ℕ as `t*U^2+1=(t+1)*V^2` (no truncated
subtraction), cast to ℤ inside proofs. Minimal hypotheses: the step
lemma needs **no** `1≤t` (if `t=0`, (P) gives `V=1`, excluded by
`1<V`); the core needs only `2≤m`.

```lean
/-- One descent step.  `U'` is the natAbs of the signed descent
    coordinate; divisibility by any `m ∣ 2t+1` swaps. -/
theorem pell_descent_step {t m U V : ℕ} (hm : m ∣ 2 * t + 1)
    (hV : 1 < V) (h : t * U ^ 2 + 1 = (t + 1) * V ^ 2) :
    ∃ U' V' : ℕ, t * U' ^ 2 + 1 = (t + 1) * V' ^ 2 ∧ 1 ≤ V' ∧ V' < V
      ∧ (m ∣ U' ↔ m ∣ V) ∧ (m ∣ V' ↔ m ∣ U) := by
  refine ⟨Int.natAbs ((2*t+1 : ℤ)*U - 2*(t+1)*V),
          Int.natAbs ((2*t+1 : ℤ)*V - 2*t*U), ?_, ?_, ?_, ?_, ?_⟩
  -- preservation: ring identity
  --   t*U'²-(t+1)*V'² = t*U²-(t+1)*V²  (linear_combination h cast to ℤ;
  --   natAbs squares via Int.natAbs_sq / sq_abs)
  -- V' > 0: ((2t+1)V-2tU)((2t+1)V+2tU) = V²+4t > 0 and second factor > 0,
  --   so first factor > 0 (by_contra + mul_nonpos_of_nonpos_of_nonneg,
  --   or nlinarith with the product identity).  Hence natAbs = itself.
  -- U > V: if U ≤ V then tU²+1 ≤ tV²+1 < (t+1)V² since V²>1.
  --   V' < V ⟺ V < U by linarith on the signed formula.
  -- divisibility: Int.ModEq / dvd manipulations from
  --   U'_signed = (2t+1)(U-V) - V,  V' = (2t+1)(V-U) + U,
  --   and m ∣ 2t+1; natAbs preserves dvd (Int.natAbs_dvd / Int.ofNat_dvd).
  sorry -- design only; not checked

/-- Core: exactly-one-divisible is impossible.  Strong induction on V,
    generalizing U.  Base V=1: tU²=t; if t=0 then m∣1, contra 2≤m;
    else U=1, neither coordinate divisible by m, contra exactly-one. -/
theorem pell_not_xor_dvd {t m : ℕ} (hm : 2 ≤ m) (hmd : m ∣ 2 * t + 1) :
    ∀ U V : ℕ, t * U ^ 2 + 1 = (t + 1) * V ^ 2 → 1 ≤ V →
      ¬ ((m ∣ U ∧ ¬ m ∣ V) ∨ (¬ m ∣ U ∧ m ∣ V)) := by
  sorry -- design only; not checked
```

The `m ∣ 2t+1` generality is free (same proof) and is exactly what
jangojangojango's shifted-gap divisor generalization in `agent.txt`
needs (modulus dividing `2t+1` at which one coordinate vanishes).
Do not generalize further: no statement about all solutions, no
ascent, no `A^k`.

### 1.3 Assembly (even–even, plus the two cheap parity cases)

```lean
theorem gap_two_even_even {y r s : ℕ} (hy : Odd y) (hy3 : 3 ≤ y)
    (hr : 1 ≤ r) (hs : 1 ≤ s) :
    repunit (y + 2) (2 * r) ≠ repunit y (2 * s) := by
  sorry -- design only; not checked
```

Assembly steps, reusing `h2mod5.lean` API where possible:

1. `y=2t+1`, `t≥1`. Geometric identity over ℤ:
   `((b:ℤ)-1) * repunit b k = b^k - 1` from `geom_sum_mul`
   (name to grep-verify; ≈15 lines with the cast of the sum, cf.
   `repunit_cast` in `fencepost.lean`).
2. Equality of repunits with `x-1=2(t+1)`, `y-1=2t` gives
   `t*(x^r)^2+1=(t+1)*(y^s)^2` by `linear_combination`:
   `t*(hx) - (t+1)*(hy)` kills the repunit term (state the goal
   doubled if the `/2` coefficients are awkward, then `omega`/`linarith`).
3. `y ∣ y^s`; `y ∤ (y+2)^r`: `Nat.Coprime y (y+2)` from
   `gcd(y,y+2)=gcd(y,2)=1` (`Nat.gcd_rec` + `omega` on the mod, or
   coprime-add lemmas — grep names first), then
   `(hcop.pow_right r)` and coprime-eq-one-of-dvd
   (`Nat.Coprime.eq_one_of_dvd`, name to verify) against `y ∣ (y+2)^r`.
4. Apply `pell_not_xor_dvd` with `m=y`.

Cheap companions, same file, ≈35 lines total: `y` even, any lengths
`≥2`, via `R_k(b)≡1+b (mod 4)` for even `b` (split
`R_k=R_2+b²R_{k-2}` by `repunit_add_length`, `4∣b²`); `y` odd, mixed
length parity, via `R_k(odd)≡k (mod 2)` (`ZMod 2` cast, sum of ones).
Generalize `repunit_cast_zmod` in `h2mod5.lean` from `ZMod 5` to
`ZMod n` once and reuse.

**Estimate: 140–200 lines total, 2 checks** (draft + one repair),
versus Round 7's ≈250 for even–even alone. Payoff honesty unchanged:
closes no H2/H3 leaf (in H2 it is already implied by mod 4), removes
`b=a+2` from every H3 leaf, density-zero slice. Value = clean
complete-parity-except-odd–odd theorem + reusable descent step.

---

## 2. Odd–odd LTE: exact statement and an elementary proof design

Round 7 §1.5 needs, for `t=(y-1)(y+2)/2`, `W_ℓ=V_{(ℓ-1)/2}` the
second coordinate of the ascent pair, odd prime `p∣y` (so `p∣t+1`),
odd `ℓ` divisible by `p`:

```
v_p(W_ℓ) = v_p(W_p) + v_p(ℓ/p).                        (LTE)
```

Record estimate: 300–500 lines via matrix/binomial LTE, success
uncertain, ramified case `p∣discriminant` the risk. The special
structure here (`p∣t+1`, i.e. `t≡-1 mod p`) makes it elementary.
Only the **upper bound** `v_p(W_ℓ) ≤ v_p(W_p)+v_p(ℓ/p)` is used in
the assembly (equality `W_ℓ=y^s` supplies the large valuation), and
for `p≥5` it collapses to `v_p(W_ℓ)=v_p(ℓ)`.

### 2.1 Definitions that make it elementary

```lean
/-- Ascent pair: pellPair t k = (U_k, V_k), T^k (1,1),
    T(U,V) = ((2t+1)U + 2(t+1)V, 2tU + (2t+1)V). -/
def pellPair (t : ℕ) : ℕ → ℕ × ℕ
  | 0 => (1, 1)
  | k + 1 => let p := pellPair t k
             ((2*t+1)*p.1 + 2*(t+1)*p.2, 2*t*p.1 + (2*t+1)*p.2)

/-- For odd ℓ: A_ℓ = U_{(ℓ-1)/2}, W_ℓ = V_{(ℓ-1)/2}. -/
def pellA (t ℓ : ℕ) : ℕ := (pellPair t ((ℓ - 1) / 2)).1
def pellW (t ℓ : ℕ) : ℕ := (pellPair t ((ℓ - 1) / 2)).2

/-- Chebyshev-type quotient sequence in s, via pair state to keep
    recursion structural: chebG s j = F_{2j+1}(s) where
    F_1=1, F_3=4s+1, F_{r+2}=(4s+2)F_r - F_{r-2}. -/
def chebPair (s : ℤ) : ℕ → ℤ × ℤ
  | 0 => (1, 4*s + 1)
  | j + 1 => let p := chebPair s j; (p.2, (4*s+2)*p.2 - p.1)
def chebG (s : ℤ) (j : ℕ) : ℤ := (chebPair s j).1
```

Invariant `t*U_k²+1=(t+1)*V_k²` by induction (`ring` step). Hence
with `s=t*A_m²`: `s+1=(t+1)*W_m²`, in particular `p∣s+1` when
`p∣t+1`. This one identity replaces all Lucas-sequence algebra.

### 2.2 Quotient formula (the only real lemma)

```lean
theorem pellW_mul_odd {t m : ℕ} (hm : Odd m) (j : ℕ) :
    (pellW t ((2*j+1) * m) : ℤ)
      = pellW t m * chebG (t * (pellA t m)^2) j := by
  sorry -- design only; not checked
```

In particular `W_{pm}=W_m * chebG (t*A_m²) ((p-1)/2)` for odd `p`.
Proof by two-step induction on `j` (prove `P j ∧ P (j+1)`), both
sides satisfying `a_{j+1}=(4s+2)a_j - a_{j-1}`:

- RHS: by definition of `chebG`.
- LHS: `a_j=V_{jm+(m-1)/2}`; step in `j` is applying `T^m`.
  Cayley–Hamilton for `T^m` done manually: with
  `γ`-pair `(a_k,d_k)` defined by `(a_0,d_0)=(1,0)`,
  `(a_{k+1},d_{k+1})=((2t+1)a_k+2t(t+1)d_k, 2a_k+(2t+1)d_k)`
  (i.e. `(2t+1)+2√(t(t+1))` powers, as integer pairs — no ring
  quotient needed), prove by induction
  `U_k=a_k+(t+1)d_k`, `V_k=a_k+td_k`,
  `a_k²-t(t+1)d_k²=1`, and the transformation formula
  `T^k(U,V)=(a_kU+(t+1)d_kV, td_kU+a_kV)`.
  Then `T^m(T^m(U,V))=2a_m·T^m(U,V)-(U,V)` by `linear_combination`
  with `a_m²-t(t+1)d_m²=1`.
- Multiplier identification: `2a_m=4t*A_m²+2` for odd `m=2k+1`, via
  the doubling identity
  `(a_{2k+1}, d_{2k+1}) = (2t*U_k²+1, 2*U_k*V_k)`,
  induction on `k`; step is `linear_combination` with invariant
  `tU_k²+1-(t+1)V_k²=0`, coefficients `-8t(t+1)` and `-4(2t+1)`
  respectively (verified symbolically). Base case `j=1` of the
  quotient is the same identity:
  `V_{k+m}=td_mU_k+a_mV_k=(4tU_k²+1)V_k`.

No binomial sums, no `√`, no matrix API. Estimated 130–180 lines
including `γ`-pair infrastructure. (Sanity: quotient identity
checked numerically for `t∈{2,5,11,3827}`, `p∈{3,5,7,11}`,
`m∈{1,3,5,9,15}`.)

### 2.3 Valuation of the quotient: Taylor mod `p²`

```lean
/-- chebG at s=-1 and its derivative there, as integer recurrences:
    g_j = (-1)^j (2j+1),  3*h_j = (-1)^(j+1) (2j+1) j (j+1). -/
theorem chebG_neg_one (j : ℕ) : chebG (-1) j = (-1)^j * (2*j+1) := by
  sorry -- two-step induction; multiplier 4s+2 = -2 at s=-1

/-- Taylor congruence: chebG s j ≡ g_j + h_j (s+1)  (mod (s+1)^2),
    where h_j is defined by h_0=0, h_1=4,
    h_{j+1} = 4*g_j - 2*h_j - h_{j-1}.  Induction on j from the
    recurrence; no Polynomial Taylor API. -/
theorem chebG_taylor (s : ℤ) (j : ℕ) :
    chebG s j ≡ chebG (-1) j + chebH j * (s + 1) [ZMOD (s+1)^2] := by
  sorry -- design only; not checked
```

For `p≥5`, `j=(p-1)/2`: `g_j=±p`, and `p∣h_j` because
`3h_j=±p·j(j+1)` and `p∤3` (`Prime.dvd_of_dvd_mul_left` with
coprimality). With `δ=s+1=(t+1)W_m²` divisible by `p`:
`chebG s j ≡ ±p (mod p²)`, i.e. `v_p(quotient)=1` **for every odd
`m`**, whether or not `p∣m`. Iterating over `ℓ=p^a·m₀`, `p∤m₀`
(and `W_{m₀}≡±m₀ mod p`, from the pair congruence
`V_k≡(-1)^k(2k+1) mod (t+1)`, induction on `k`):

```lean
theorem pellW_padicValNat_ge_five {t p ℓ : ℕ} (hp : p.Prime)
    (hp5 : 5 ≤ p) (hpt : p ∣ t + 1) (hℓ : Odd ℓ) :
    padicValNat p (pellW t ℓ) = padicValNat p ℓ := by
  sorry -- design only; padicValNat API to grep first
         -- (fallback statement: p ∣ Q ∧ ¬ p^2 ∣ Q for the quotient,
         --  assembly by ¬ p^(a+1) ∣ W_ℓ induction)
```

This is strictly simpler than Round 7's base-valuation computation
via binomial formula (3): no `C(ℓ,2i)` sum anywhere.

### 2.4 The `p=3` case: one extra congruence

`chebG s 1 = 4s+1`, so quotient `Q_m=W_{3m}/W_m=4(t+1)W_m²-3`
(using `s+1=(t+1)W_m²`), and `W_3=4t+1=4(t+1)-3`.

- If `3∣m`: `3∣W_m` (pair congruence mod `t+1`, `3∣t+1`), so
  `Q_m=4(t+1)W_m²-3` has `v_3=1` exactly (first term `v_3≥3`).
- If `3∤m`: claim `W_3 ∣ W_m²-1`. Proof: `V_k` satisfies
  `V_{k+1}=(4t+2)V_k-V_{k-1}` (two-step unfolding of `pellPair`,
  `ring`), and `4t+2≡1 (mod W_3=4t+1)`, so
  `V_{k+3}≡-V_k (mod W_3)`; with `V_0=1,V_2≡-1` this gives
  `V_k≡±1 (mod W_3)` for `k≠1 mod 3`, i.e. `3∤ℓ=2k+1`.
  Then `Q_m-W_3=4(t+1)(W_m²-1)`, so
  `Q_m=W_3·(1+4(t+1)z)` with `3∣t+1`, hence the bracket `≡1 mod 3`
  and `v_3(Q_m)=v_3(W_3)` exactly. (This is where the possibly large
  `v_3(W_3)`, e.g. `y=87`, is carried correctly.)

```lean
theorem pellW_padicValNat_three {t ℓ : ℕ} (ht : 3 ∣ t + 1)
    (hℓ : Odd ℓ) (h3 : 3 ∣ ℓ) :
    padicValNat 3 (pellW t ℓ)
      = padicValNat 3 (pellW t 3) + padicValNat 3 (ℓ / 3) := by
  sorry -- design only; not checked
```

Unified form if wanted:
`padicValNat p (pellW t ℓ) = padicValNat p (pellW t p) + padicValNat p (ℓ/p)`
for odd prime `p∣t+1`, `p∣ℓ`, `ℓ` odd. **Estimate for §2.1–2.4:
250–350 lines, 3 checks if segmented** (pair+γ+quotient;
Taylor+`p≥5`; `p=3`+valuation assembly), success odds much higher
than the record's 40–60% because every step is recurrence algebra —
but it is infrastructure, not a leaf.

### 2.5 Odd–odd assembly simplifications (given LTE)

Parametrize `y=2u+1` (`u≥1`) to avoid nat division:
`t=u(2u+3)`, `t+1=(u+1)y`, `x=2u+3`. Lengths `M=2r+1<N=2s+1`
(`M<N` by termwise sum comparison, ≈25 lines).

- `M≡1 mod (y+1)`: `ZMod (y+1)`, `x≡1 ⇒ R_M(x)≡M`,
  `y≡-1`, `N` odd `⇒ R_N(y)≡1`. Two generic repunit-mod lemmas
  (base `≡1`; base `≡-1`, odd length), induction via
  `repunit_add_length` blocks. Hence `M≥y+2`, `s≥(y+3)/2`.
- Classification `(x^r,y^s)=pellPair t k`: this **does** need
  positivity of descended `U'` (ascent must invert descent on the
  nose, `|U'|` breaks it). Use the `Δ` argument with the cheaper
  `Δ=0` finish: `Δ(2(t+1)V+(2t+1)U)=4(t+1)-U²`; `Δ≥1` contradicts
  size as in Round 7; `Δ=0` gives `U²=4(t+1)`, plug into (P):
  `(t+1)(V²-4t)=1`, impossible for `t≥1` — no coprimality of
  `2t+1,2t+2` needed. ≈40 lines + strong induction ≈30.
- Growth `ℓ=2k+1≤s`: one line per step, no recurrence:
  `V_{k+1}=2tU_k+(2t+1)V_k>(2t+1)V_k` and `2t+1=y²+y-1>y²`, so
  `V_k>y^{2k}` for `k≥1`; `y^s=V_k` gives `s>2k`.
- `y∣ℓ`: pair congruence mod `y` (`2t≡-2`, `2(t+1)≡0`):
  `U_k≡(-1)^k`, `V_k≡(-1)^kℓ (mod y)` by induction; `y∣V_k=y^s`.
- Size finish, unified (no `e≥2`/`e=1`/`y≥15` split):
  prime `p∣y`, `e=v_p(y)`. If `p≥5`: `p^{se}≤ℓ≤s`, impossible
  (`s<5^s≤p^{se}` for `s≥1`, via `Nat.lt_two_pow_self` + monotonicity).
  Else `y=3^e`: LTE gives
  `3^{se}=3^{v_3(W_3)+v_3(ℓ/3)}≤W_3·(ℓ/3)≤(2y²+2y)s/3`
  (using `p^{v_p(n)}≤n`), but `s≥(y+3)/2`, `y≥3` makes
  `3^s>(2y²+2y)s/3` (reduce to `y≤2s-3`, induction on `s≥3`;
  base `27>24`). Contradiction.

Assembly ≈150–190 lines given LTE + classification. **Total
unconditional gap-two: even–even 2 checks + classification/assembly
2 + LTE 3 = 7 checks with zero reserve** — feasible only if nothing
else is done this round and drafts land near-clean. My recommendation
is in §6.

---

## 3. Jacobi extension: one generic `2^a` theorem via `jacobi_transfer'`

Existing pattern (`R1.H2.R1.lean:556–574`): if `L≡1 mod 4` is a
square mod odd `m` and `k²m≡c (mod L)`, `c` odd, `gcd(k,L)=1`, then
`jacobiSym L c ≠ -1`. Copy `jacobi_transfer'` verbatim (19 lines);
do not re-derive reciprocity. Here `L=4y+1`, square root `2x+1`,
from `(2x+1)²=4R_{2t}(y)-3≡4y+1 (mod m)` whenever
`R_{2t}(y)≡y+1 (mod m)`.

Generic block lemma (reuses `repunit_add_length` from `h2mod5.lean`):

```lean
theorem repunit_mod_eq_two {y m k s : ℕ}
    (hm : ((repunit y k : ℕ) : ZMod m) = 0) :
    ((repunit y (k * s + 2) : ℕ) : ZMod m) = (y : ZMod m) + 1 := by
  sorry -- induction s; R_{k(s+1)+2} = R_{ks+2} + y^{ks+2} R_k(y)
```

Generic `2^a` case (`Φ_{2^a}(y)=y^{2^{a-1}}+1`):

```lean
theorem jacobi_pow_two {x y t a : ℕ} (ha : 3 ≤ a) (hy : y % 2 = 0)
    (ht : t % 2^(a-1) = 1)
    (h : x^2 + x + 1 = repunit y (t + t)) :
    jacobiSym (4 * y + 1) (1 + 2^(2^a)) ≠ -1 := by
  sorry -- design only; not checked

-- corollaries (norm_num on exponents):
-- t % 4 = 1 → jacobiSym (4y+1) 257 ≠ -1
-- t % 8 = 1 → jacobiSym (4y+1) 65537 ≠ -1
```

Proof ingredients, all pattern copies:

- `m=y^{2^{a-1}}+1` odd (`y` even); `R_{2^a}(y)=R_{2^{a-1}}(y)·m`
  by `repunit_mul_length` (`R_{2b}=R_b·R_2(y^b)`, `b=2^{a-1}`), so
  `R_{2^a}(y)≡0 (mod m)`; `2t=2^a·s+2` from `ht`, block lemma gives
  `R_{2t}(y)≡y+1 (mod m)`.
- `K=2^{2^{a-1}}`, `c=1+2^{2^a}`: `K²m=(4y)^{2^{a-1}}+K²≡1+K²=c
  (mod 4y+1)` since `4y≡-1` and exponent `2^{a-1}` is even (`a≥3`).
  Exponent algebra: `K²=4^{2^{a-1}}` (`←pow_mul`), `mul_pow`.
  `Nat.Coprime K (4y+1)`: power of 2 vs odd.
- `IsSquare ((4y+1:ℤ) : ZMod m)` via `⟨2x+1, linear_combination -4*hmod⟩`
  exactly as `jacobi_241` (R1:651–680).

Estimate **130–170 lines including copied `jacobi_transfer'` and
repunit API, 2 checks**. Generic-in-`a` costs ≈40 lines over the
single `257` case and buys `65537` (and `4294967297`, useless) free.
Keep conclusions in Jacobi form: residue enumeration mod 257 is
128 classes, mod 65537 is kernel-hostile; R1's leaf already carries
`241` in Jacobi form, so `257` slots in identically.

Optional second Jacobi chunk, same block lemma, instantiate
`ℓ=5` and `k=10` directly (do **not** do generic odd `ℓ`: the
`c=(4^ℓ+1)/5` sum identity is ≈80–120 extra lines for no new shape):

```lean
-- t % 5 = 1 → jacobiSym (4y+1) 205 ≠ -1   (m = R_5(y), K = 16,
--   256*R_5(y) ≡ 205 mod (4y+1) by explicit quotient witness, ring)
-- t % 5 = 1 → jacobiSym (4y+1) 341 ≠ -1   (m = y^4-y^3+y^2-y+1, K = 16,
--   R_10(y) = (y+1)*R_5(y)*m by ring, 256*m ≡ 341 mod (4y+1) witness)
```

Each ≈35–45 lines given the block lemma + generic transfer wrapper.
Combined they kill ≈66% of branch-A `y` for `t≡1 mod 5`
(Computational §3.2); `257`+`17` kill ≈73% for `t≡1 mod 4`.

**Density warning (binding):** Computational §4.3's CRT witness
(`y≡0 mod M` branch A) proves no finite Jacobi/congruence package
closes H2. These are leaf-strengthening hypotheses in exactly R1's
shape — real but thinning-only value. Do not spend reserve checks
chasing larger moduli (`3277`, `5461`, …): each additional prime
factor buys a factor ≈2 in a density that provably never reaches 0,
at full pattern-copy cost.

---

## 4. H2 filters via order/`ZMod`: possible, duplicative, mostly skip

Jay's filters (desk orientation): `n` even ⇒ `y` even, `y≠1 mod 3`,
`y≠8 mod 9`; `4∣n ⇒ 6∣y`; `6∣n ⇒ 6∣y`; `9∣n ⇒ y≠1 mod 3`.
All are already implied by R1.H2.R1's branch hypotheses
(`y≡0 mod 6` or `y≡2 mod 18`, `t` restrictions). Standalone formalization
is nevertheless possible without copying R1's prime-divisor package:

**Nearly free (mod 9, `decide` on `ZMod 9`):** `x²+x+1≠0 mod 9` for
all `x` (cf. `repunit_three_ne_zero_zmod` in `h2mod5.lean`, same
proof shape). Then:
- `y≡8 mod 9`, `n` even: `9∣y+1∣R_3(x)` (`succ_dvd_repunit_three`),
  contradiction. ≈15 lines.
- `6∣n`, `y≡2 mod 3`: `R_6(y)=(y+1)(y²+y+1)(y²-y+1)` by `ring`,
  `3∣y+1` and `3∣y²-y+1`, so `9∣R_6(y)∣R_n(y)=R_3(x)`
  (`repunit_dvd_of_dvd`), contradiction. With `y` even and
  `y≠1 mod 3` this gives `6∣y`. ≈30 lines.
- `9∣n`, `y≡1 mod 3`: `R_9(y)≡0 mod 9` by `interval_cases y%9`
  on the cast sum, `R_9(y)∣R_n(y)`, contradiction. ≈25 lines.
  (Already implied by `y≠1 mod 3` from `n` even; skip.)

**Divisor-residue parts (`y≠1 mod 3`; `4∣n⇒3∣y` via
`y²+1∣R_4(y)∣R_3(x)`, `y²+1≡2 mod 3` if `3∤y`):** both need
"no divisor `D≡2 mod 3` of `R_3(x)`". Order/`ZMod` route:

```lean
theorem prime_dvd_repunit_three {p x : ℕ} (hp : p.Prime)
    (h : p ∣ repunit x 3) : p = 3 ∨ p % 3 = 1 := by
  -- In ZMod p: x^2+x+1=0, x≠0, x^3=1; if x=1 then p∣3.
  -- Else orderOf (Units.mk0 (x : ZMod p) hx0) = 3,
  -- orderOf_dvd_card_univ, card (ZMod p)ˣ = p-1
  -- (ZMod.card_units_eq_totient, Nat.totient_prime — grep names),
  -- so 3 ∣ p-1.
  sorry -- design only; ≈50–70 lines

theorem exists_prime_dvd_mod_three_eq_two {D : ℕ} (hD : D % 3 = 2) :
    ∃ p, p.Prime ∧ p ∣ D ∧ p % 3 = 2 := by
  -- Strong induction on D: prime case done; else D=a*b,
  -- residues multiply to 2 mod 3, one factor ≡2 mod 3, recurse.
  -- ≈45 lines; Nat.exists_dvd_of_not_prime-type lemma to grep.
  sorry -- design only

theorem not_dvd_repunit_three_of_mod_three_eq_two {D x : ℕ}
    (hD : D % 3 = 2) : ¬ D ∣ repunit x 3 := by
  sorry -- combine the two above; ≈15 lines
```

Note the order argument in `ZMod D` for composite `D` does **not**
suffice (`3∣φ(D)` is compatible with `D≡2 mod 3`, e.g. `D=35`);
the prime-factor-residue lemma is essential. Total package
≈130–160 lines, 2 checks, for conclusions R1 already encodes.
**Recommend 0 checks** unless Jay wants `prime_dvd_repunit_three`
as reusable API (it also generalizes `h2mod5` to all primes
`p≡2 mod 3`: `R_3(x)≠0 mod p`, exclusions `y≡-1 mod p` / `y≡1, p∣n`
— same density-thinning caveat, duplicative of `y+1∣R_3(x)`).

---

## 5. Fencepost `k=3`: no direct trick, allocate 0

Would-be statement `R_{d+1}(y)≠R_{3d+1}(x)`, family
`(4,10),(5,13),…`. The `k=2` proof (`fencepost.lean`) works because
fences `x²+(x-1)/d < y < x²+x/d` have width `1/d` and `omega` closes.
For `k=3`:

- Naive upper fence `y₁=x³+x²/d` is **false**:
  `R_{d+1}(y₁)<R_{3d+1}(x)` (top term `≈x^{3d}e^{1/x}` falls short
  of top triple `x^{3d}(1+1/x+1/x²)`; the quadratic binomial term
  supplies coefficient `≈1/2` where `1` is needed). The centre is
  `y*≈x³+x²/d+x/(2d)+O(1/d)`.
- Corrected fences `x³+(x²-x)/d < y < x³+(x²+x)/d` do bracket in
  numerical tests (`x≤8,d≤20`, exact fractions — sanity only), but
  width is `2x/d`: `dy` is trapped between `dx³+x²-x` and
  `dx³+x²+x`, containing many integers. No `omega` closure. The
  subcase `d>x²+x` would close from these fences (interval inside
  `(x³,x³+1)`), but `d≤x²+x` is an infinite remaining region.
- Lower fence alone adapts from `lower_fence` (≈80 lines, same
  Bernoulli `u=(x-1)/x²`, termwise triple grouping) and proves
  nothing by itself. Do not formalize it speculatively.
- Real mechanism is Jay's Laurent/`p`-adic denominator growth
  (`v_p(denom c_j)` strictly increasing for `p∣d`): a Runge-style
  design round, plausibly 300+ lines, literature-known statement
  (ratio-3), density-zero slice, closes no leaf.

Gate for any future `k≥3` claim: exact uniform fences or Laurent
coefficients with named `padicValNat` API and ≤300-line estimate,
plus explicit acceptance of literature-known status. Until then
reject at the gate.

---

## 6. Budget: prioritized allocation of ≤8 checks

**Recommended (balanced, reserve kept):**

| # | Item | Lines | Checks | Yield |
|---|---|---|---|---|
| 1 | Gap-two even–even + parity cases (§1) | 140–200 | 2 | Complete theorem except odd–odd; reusable descent step |
| 2 | Jacobi generic `2^a`: 257 + 65537 (§3) | 130–170 | 2 | Leaf-strengthening, R1 shape; thinning only |
| 3 | Jacobi 205 + 341 (§3, optional) | 80–100 | 2 | Thinning only; drop first if reserve needed |
| 4 | Reserve for diagnosed repairs to 1–2 | — | 2 | — |
| — | H2 filters (§4), fencepost k=3 (§5) | — | 0 | Duplicative / no-go |

Stop rules: if item 1 draft has >5 errors, spend reserve there and
drop item 3. If generic-`a` exponent algebra stalls in item 2,
instantiate `a=3` (257 only) rather than burning reserve.

**Alternative (only if Jay values complete gap-two over thinning):**
items 1 (2 checks) + classification/odd–odd assembly given LTE
(2) + LTE §2 (3) + reserve (1) = 8, dropping all Jacobi work.
Success odds for unconditional gap-two in-round: ≈40–55% (LTE
design is now elementary, but 450–550 new lines with 1 reserve
check is exactly the fencepost-ate-6-checks failure mode).
Conditional odd–odd (LTE as named hypothesis, Le/abc discipline)
is the fallback deliverable in that branch, not a failure.

**Warnings, bluntly:** every item above closes no leaf. Gap-two and
fencepost are density-zero slices; Jacobi/H2-filter work thins a
positive-density set that CRT witnesses prove never empties.
The honest ranking is by completeness and reusability of the
fragment — gap-two descent and the LTE quotient lemma are reusable
infrastructure; Jacobi moduli and H2 filters are not — not by
proximity to H2/H3 closure, which none of these moves.
