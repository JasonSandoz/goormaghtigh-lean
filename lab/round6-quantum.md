# Round 6 — Quantum (Dr. Sana Iqbal): abc2.lean draft, ready for check 1

Status: **written, NOT Lean-checked** (coordinator sequences; this chunk
has 3 checks, Runge has priority if the reserve is contested).
File: `~/workspace/goormaghtigh/abc2.lean`, **1006 lines**, self-contained,
Mathlib-only, single namespace `GoormaghtighAbc` (no chunk1 collision:
repunit API + `case35` copied in, `case37` not copied).
Grep counts: double-quote character **0**, sorry **0**, native_decide **0**,
macro **0**. No unfinished parts are commented out; assembly is included.

## Structure

1. Lines 1–182: `abc-nat1.lean` verbatim (rad API, `AbcNat`, `AbcReal`,
   bridge), header note updated to say the file continues.
2. Lines ~184–300: chunk1 repunit API + `case35` verbatim.
3. New: repunit monotonicity (`repunit_mono_base`, `repunit_lt_base`
   strict in base for length ≥ 2, `repunit_lt_two_pow`,
   `length_le_of_repunit_eq`), `abcNat_exists_pos` (K replaced by K+1),
   `triple_of_add` (g = gcd of the two left numerators only; g ∣ C
   automatic; only `Nat.Coprime a b` produced), key identities
   `case1_key`, `case2_key` (pure ℕ, omega on exact identities, no ℤ),
   `case34` reproof, `case1_bound`, `case2_bound`,
   `conditional_bound`, `conditional_bound_of_abcReal`.
   `#print axioms` on case34, case1_bound, case2_bound,
   conditional_bound, conditional_bound_of_abcReal.

## Exact headline statements (as written)

- `case34 {x y} (hx : 2 ≤ x) (hy : 2 ≤ y) (h : repunit x 4 = repunit y 3) : False`
  Pronic route adapted to Jay notation: x < y,
  (y−x)(y+x+1) = x³, factors coprime (prime divisor divides 2x+1 and x),
  cubes via GCDMonoid `exists_eq_pow_of_mul_eq_pow` with
  `IsUnit (gcd _ _)` from `gcd_eq_nat_gcd`; y−x = a³, y+x+1 = b³, x = a·b,
  (b−a)(b²+ab+a²) = 2ab+1 < b²+ab+a² ≤ LHS. ~85 lines with helpers.
- `case1_bound (h20 : AbcNat 20) : ∃ B, ∀ x y m n, 2 ≤ x → 2 ≤ y →
  4 ≤ n → n < m → repunit x m = repunit y n → x ≤ B ∧ y ≤ B ∧ m ≤ B ∧ n ≤ B`
- `case2_bound (h20 : AbcNat 20) : ∃ B, ∀ x y m, 2 ≤ x → 2 ≤ y → 6 ≤ m →
  repunit x m = repunit y 3 → x ≤ B ∧ y ≤ B ∧ m ≤ B`
  (q = 20 directly, per Skeptic; no q12, no q20⇒q12 bridge.)
- `conditional_bound (h20 : AbcNat 20) : ∃ B, ∀ x y m n, 2 ≤ x → 2 ≤ y →
  3 ≤ m → 3 ≤ n → x ≠ y → repunit x m = repunit y n →
  x ≤ B ∧ y ≤ B ∧ m ≤ B ∧ n ≤ B`
  AbcNat 20 hypothesis visible in statement; B chosen after the
  hypothesis (quantifier order correct); proof normalizes to n < m
  (n ≥ 4 Case 1; n = 3, m = 4 case34, m = 5 case35, m ≥ 6 Case 2),
  then swaps, so all solutions covered, not only n < m. m = n forces
  x = y by strict base monotonicity, excluded by x ≠ y (load-bearing:
  diagonal x = y, m = n is unbounded). No Set.Finite corollary
  (bound form is stronger and avoids tuple-set API friction).
- `conditional_bound_of_abcReal (h : AbcReal) :` same conclusion,
  via `abcNat_of_abcReal`. Conditional finiteness, not classification.

## Constants recomputed under single-K AbcNat (c²⁰ ≤ K·rad²¹, K ≥ 1)

Case 1 (n = k+4 destructured, no Nat-subtraction exponents):
g·rad ≤ x(x−1)y(y−1)(y−x); rad ≤ x²y³; rad·y^(k+1) ≤ c·x;
raise to 20, cancel rad²⁰, rad ≤ x²y³, cancel y³:
**y^(20k+17) ≤ K·x²²** (i.e. y^(20n−63) ≤ K·x²²).
- n = 4: x⁴ ≤ 2y³, raise to 4: y⁶⁸ ≤ K⁴(x⁴)²² ≤ 2²²K⁴y⁶⁶, cancel y⁶⁶:
  **y² ≤ 2²²·K⁴** (not K⁸⁰ — convention trap avoided), y ≤ 2048K².
- n ≥ 5: **y^(20n−85) ≤ K** — stronger than Skeptic 32K and
  Computational 22K. Reason: their route raises to n first; here
  y^(20n−63) ≤ Kx²² ≤ Ky²² by x < y, and 20n−63 = 22 + (20n−85),
  so cancelling y²² gives ≤ K directly. Independently re-derived
  and exponent-checked by script. Hence y ≤ K and
  n ≤ 20n−85 ≤ 2^(20n−85) ≤ y^(20n−85) ≤ K.
- B₀ = 2048(K+1)²+5 bounds x, y, n; m ≤ 2B₀^B₀+B₀ via
  2^(m−1) ≤ x^(m−1) < R_m(x) = R_n(y) < 2y^(n−1) ≤ 2B₀^B₀. B = that.

Case 2 (m = t+6, u = 2y+1, cheap rad, no g ∣ 4 split):
rad ≤ 6x³u **and** the load-bearing **rad·u ≤ 8x²c** (rad ≤ 6x³u alone
does not close it, per Skeptic; the 8 = 2·4 comes from rad c ≤ 2x and
2x(3x+1) ≤ 8x², (x−1)u² ≤ 4x^m = g·c, b-factor carries /g).
Raise to 20 (q = 20 directly): cancel rad²⁰, rad ≤ 6x³u, cancel u:
**u¹⁹ ≤ 6·8²⁰·K·x⁴³**. Lower bound 3x^(t+5) ≤ u². Square:
3¹⁹x^(19t+95) ≤ 36·8⁴⁰K²x⁸⁶, cancel x⁸⁶:
**3¹⁹·x^(19t+9) ≤ 36·8⁴⁰·K²** (m = 6 exponent 9, matches Skeptic form
3¹⁹x^(19m−105)). B₀ = 36·8⁴⁰(K+1)²+10 bounds x and m = t+6
(t+6 ≤ 19t+9 ≤ 2^(19t+9) ≤ x^(19t+9)); y ≤ u ≤ u¹⁹ ≤ 6·8²⁰(K+1)B₀⁴³.
B = 6·8²⁰(K+1)B₀⁴³ + B₀.

All inequalities are ≤ (strictness weakened where free), which removes
most positivity side conditions. Exponent destructuring: n = k+4,
m = t+6, m = s+1 inside the x^(k+4) ≤ 2y^(k+3) step.

## Check-1 risk points (in expected failure order)

1. `ring` on numeral-exponent pow identities: (8x²c)²⁰ = 8²⁰x⁴⁰c²⁰,
   (Kx²²)⁴ = K⁴(x⁴)²², (6·8²⁰Kx⁴³)² = 36·8⁴⁰K²x⁸⁶. If ring balks,
   replace with mul_pow/←pow_mul rewrites (pattern already used
   elsewhere in the file).
2. `congr 1; ring` for exponent equalities after ←pow_add
   (y^(20k+20) = y³·y^(20k+17) and the j-case analogue).
3. `exists_eq_pow_of_mul_eq_pow` at ℕ: needs GCDMonoid ℕ +
   Subsingleton ℕˣ (Unique ℕˣ instance exists at pin); `gcd` there is
   GCDMonoid gcd, bridged by `gcd_eq_nat_gcd`.
4. omega treating set-bound B0 and products like 36·8⁴⁰·(K+1)² as
   atoms consistently between hB0def and goals.
5. Defeq exponent ascriptions: c^20 ≤ K·rad^21 from hK at q = 20
   (20+1 ≡ 21), hI0 : y^17 ≤ K·x^22 at k = 0, pow_succ' forms
   y^(k+2) = y·y^(k+1), u^20 = u·u^19, x^(t+6) = x·x^(t+5).
6. Name drift at submission pin (checked against formal-conjectures
   Mathlib, v4.33.1 toolchain): Finset.sum_lt_sum, le_self_pow₀,
   pow_le_pow_right₀, le_of_pow_le_pow_left₀, Nat.coprime_of_dvd',
   Nat.lt_two_pow_self, Nat.coprime_div_gcd_div_gcd (core).

Nothing here is claimed proved until check 1 returns clean and the log
is grepped for error/sorry and the #print axioms lines inspected.

## Repair for check 2 (after check 1: exit 1, 22 error lines, 3m7s)

File now **1008 lines** (+2), sorry 0, double-quotes 0, native_decide 0,
macro 0. Statements/constants untouched; `AbcNat 20` hypothesis unchanged
in case1_bound / case2_bound / conditional_bound. Lean NOT run by repair
shift; ready for coordinator check 2 of 3.

Fixes per check-1 error:
- 344: `add_lt_add_right` -> `add_lt_add_left` (at scratch pin
  v4.37.0-rc1, add_lt_add_right is a+b<a+c, add_lt_add_left is b+a<c+a;
  to_additive of mul_lt_mul_left in Algebra/Order/Monoid/Unbundled/Basic).
- 373 omega: rcases succ-succ form of h was a different omega atom from
  repunit x (s+2); added defeq-normalized `h' : repunit x (s+2) =
  repunit y n := h` before omega.
- 479/485: `Nat.dvd_sub'` unknown at scratch pin -> `Nat.dvd_sub`
  (core name; Mathlib uses Nat.dvd_sub hp hpx, e.g. Data/ZMod/Units).
- 514: le_of_pow_le_pow_left₀ base is a*b, not a: Nat.zero_le a ->
  Nat.zero_le _.
- 557 omega: rw [repunit_add_length] split n+1+t as (n+1)+t, not
  n+(1+t); added heq : n+1+t = n+(1+t) and rw [heq, repunit_add_length].
- 597, 832, 835 No goals: rw [hgb]/rw [hgc] already closes by rfl
  (association matches); dropped trailing `; ring` at those three sites.
- 659/852 calc type, 713/714/716, 737/738, 903/907 calc steps: root
  cause is `apply Nat.le_of_mul_le_mul_left _ (pow_pos (by omega) k)` —
  the cancelling factor is a metavariable, and omega unified its base
  with b (from hb : 0 < b), resp. rad_pos _ left the argument free.
  Pinned bases explicitly: pow_pos (rad_pos (a*b*c)) 20 (x2),
  pow_pos (show 0 < y by omega) 66, ... 22, pow_pos (show 0 < x by
  omega) 86.
- 963: `le_or_lt` unknown -> `le_or_gt 4 n` (4 ≤ n ∨ n < 4;
  Order/Defs/LinearOrder at scratch pin).
- 984/987: subst heq (m = n) eliminates n; repunit_lt_base (d := n)
  -> (d := m) at both sites.

Name drifts vs submission pin noted for port-back: Nat.dvd_sub' ->
Nat.dvd_sub, le_or_lt -> le_or_gt, add_lt_add_right/left orientation
(varying argument side). No other statement-level changes.
