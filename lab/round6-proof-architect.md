# Round 6 — Proof Architect (Dr. Helen Cho): Runge coefficient chunk implemented

Status: `~/workspace/goormaghtigh/runge2.lean` written, **not Lean-checked**
(coordinator sequences; ready for check 1 of the 3 allocated). Self-contained:
runge1.lean copied in full (header updated), then chunk 2 appended inside the
same namespace. 1019 lines total (chunk 2 is lines ~276-1017, longer than the
250-400 estimate because every coefficient case is spelled out rather than
compressed; no part left unfinished or commented out).

## What is in the file

1. **Truncated convolution trichotomy** (`truncConv k r`, sub-sum of
   `sum_u C_u C_{r-u}` keeping both indices at most k):
   - `truncConv_eq_of_le`: r at most k gives exactly `4^r`
     (directly `centralBinom_convolution`, no reindexing);
   - `truncConv_lt_of_lt`: r above k gives strictly below `4^r`
     (u = 0 term missing; `Finset.sum_lt_sum`);
   - `truncConv_pos`: k below r at most 2k gives positive (u = k term).
2. **Polynomial layer**: `Qpoly` (ascending coefficients
   `qcoeff k a = 2^(2a) C_{k-a}`), `Rpoly`, `Dpoly = C(L_k^2) Rpoly - Qpoly^2`.
   `coeff_Qpoly_sq`: coefficient at i at most 2k is
   `2^(2i) * truncConv k (2k-i)`, via `coeff_mul`, antidiagonal-to-range
   (same lemma runge1 used), and one bijection `conv_reindex` (u = k - a on
   the effective Icc interval, `Finset.sum_image` + image equality by omega).
   Coefficient above 2k is zero.
3. **Defect coefficients** `rungeE k i` and `Dpoly_eq_sum` (k at least 2):
   `Dpoly k = sum_{i below k} monomial i (rungeE k i)`, where
   `e_0 = L_k^2 - C(2k,k)^2 > 0` (new lemma `centralBinom_lt_rungeL`,
   induction from `Nat.succ_mul_centralBinom_succ`, base k = 2) and for
   1 at most i below k, `e_i = 2^(4k) - 2^(2i) truncConv k (2k-i)`, with
   `0 < e_i < 4 L_k^2` (`rungeE_pos`, `rungeE_lt`). Coefficients at
   i in [k, 2k] vanish (untruncated convolution), above 2k by degree.
4. **Squeeze bounds**: `rungeD_eq_sum`, `rungeD_pos` (D_k(x) > 0 for
   k at least 2, x at least 1; i = 1 term), `rungeD_lt`
   (D_k(x) < 2 Q_k(x) + 1 for x above L_k; coefficients below 4 L_k^2,
   geometric sum, leading-term bound `rungeQ_lower`).
5. **Ceiling** `runge_ceiling`: k at least 2, x at least 2,
   `repunit x (2k+1) = repunit y 3` implies **x at most L_k = 2^(2k-1)**,
   via `squeeze_false` with a = Q_k(x), t = L_k (2y+1). Per-k only;
   no bound uniform in k stated anywhere.
6. **Completeness m in {9, 11, 13}**: new interfaces
   `no_solution_of_check` (general k, square test over Icc 2 B, B at least
   L_k) and `case313_of_check` (Icc 3 2048, conclusion x = 2 and y = 90 via
   Nat.sqrt of 181^2). Headlines `case39` (check Icc 2 128, k = 4),
   `case311` (Icc 2 512, k = 5), `case313` (Icc 3 2048, k = 6).
   Chunk 1 `no_solution_m13_of_check` (Jay range [3, 512]) is present from
   the copied chunk 1 but **not used** by any chunk 2 theorem.
7. `#print axioms` on rungeD_pos, rungeD_lt, runge_ceiling, case39,
   case311, case313 at end of file.

## Threshold proved, exactly

Upper squeeze holds for **x > L_k = 2^(2k-1)**; ceiling **x at most
2^(2k-1)**. Values: k = 4 gives 128, k = 5 gives 512, k = 6 gives 2048,
hence the m = 13 check range Icc 3 2048 (2046 values) as instructed.
No popcount-sharper ceiling claimed. Strictness: one strict step kept at
each end (e_i < 4 L_k^2 strict in `rungeD_lt` via sum_lt_sum with strict
i = 0 term; D > 0 via positive i = 1 term), so the chain has the slack the
Skeptic noted.

## Skeptic findings folded in

- 2 at most k carried explicitly in rungeE_pos/lt, Dpoly_eq_sum,
  rungeD_pos/lt, runge_ceiling, no_solution_of_check; x at least 2 in
  ceiling and all completeness theorems (rungeD_pos alone allows x at
  least 1, which is true and harmless).
- New m = 13 interface over Icc 3 2048 with classification conclusion;
  m = 9, 11 interfaces written (Icc 2 128, Icc 2 512, no solutions).
- Per-k ceiling only, no exists-B-forall-k form.
- decide +kernel theorems (`check_m9`, `check_m11`, `check_m13`)
  isolated near the end, after all proof work, before the three headline
  completeness theorems that consume them; `set_option maxRecDepth 10000`
  as in bench13.lean. Two tiny decide +kernel uses earlier (base case
  C_2 < L_2, discrOdd 6 2 = 181^2) are negligible.
- Statement form of checks matches bench13.lean exactly
  (forall x in Finset.Icc, Nat.sqrt (discrOdd k x)^2 not equal discrOdd k x),
  with discrOdd in place of the inline discriminant.

## Expected elaboration friction, in order

1. `coeff_Qpoly` / `coeff_Rpoly` / RHS coefficient in `Dpoly_eq_sum`:
   simp closing sum-of-monomial coefficients (finsetSum_coeff and
   sum_ite_eq' are simp lemmas in the local Mathlib pin, verified by grep;
   coeff_monomial passed explicitly). If simp normal form differs, these
   three small lemmas are where it shows.
2. `conv_reindex`: omega goals with min and truncated subtraction
   (image equality, injectivity, index identity k - (i - a) = r - (k - a)).
   Omega should handle min/sub; if not, failures are local to this lemma.
3. `coeff_Qpoly_sq`: antidiagonal rewrite shape (same as runge1, which
   checked clean) and the linear_combination exponent step.
4. Cast plumbing in `Dpoly_eq_sum` (Nat.cast_sub + push_cast + linarith
   against `4 L_k^2 = 2^(4k)`) and `eval_Qpoly` (sum_range_reflect +
   push_cast). Names checked against local pin: finsetSum_coeff,
   eval_finsetSum, geom_sum_mul, Nat.centralBinom_pos, sum_lt_sum,
   single_le_sum, pow_lt_pow_left₀, Nat.sqrt_eq', lt_of_mul_lt_mul_left,
   mul_lt_mul_of_pos_left all exist with the signatures used.
5. decide +kernel runtime on Icc 3 2048 (coordinator benchmark; split
   check_m13 out if too slow, interfaces already separate).

## Grep verification (source, this draft)

- sorry: 0 occurrences. native_decide: 0. Double-quote character: 0.
  macro: 0.
- decide +kernel: 5 occurrences (2 tiny, 3 finite checks at end).
- Line count: 1019.

Honest status: mathematics is the verified uniform-scaling argument with
threshold exactly 2^(2k-1); formalization is complete on paper with no
gaps or placeholders, but unverified until check 1. Nothing here bounds k
or touches even m; completeness is exactly m in {9, 11, 13} at n = 3.

## Repair shift (check 1 -> check 2)

Check 1: exit 1, 17 error locations, 0 sorry, 0 double-quotes. All
elaboration/API slips; no statement or mathematics changed, hypotheses
2 at most k / x at least 2 and the decide +kernel theorems at the end
untouched. Root causes and fixes, by check-1 line:

- 303 `two_pow_two_mul_eq`: the exponent rewrite also hit the `2*k`
  inside the unfolded RHS. Now proved via a standalone
  `pow_succ'` equation with the exponent identity rewritten in that
  hypothesis only.
- 382 `truncConv_pos` and 779 `rungeD_pos`: `Finset.single_le_sum`
  could not infer `f`/`s` from the nonnegativity proof (membership
  omega goal had a metavariable bound). `f` and `s` now explicit,
  membership bounds stated (`k < r+1`, `1 < k`).
- 432/436/440: `Qpoly`/`Rpoly`/`Dpoly` marked `noncomputable`
  (polynomial ring structure is noncomputable in this pin).
- 447/449 `coeff_Qpoly`, 457/460/463 `coeff_Rpoly`, 666/668 RHS
  coefficient in `Dpoly_eq_sum`: in this pin `coeff_monomial` is the
  function equality `(monomial n r).coeff = Finsupp.single n r`, so
  `simp [coeff_monomial]` stranded a `Finsupp.single` application
  under the sum. Replaced by `finsetSum_coeff` +
  `simp only [coeff_monomial_apply, Finset.sum_ite_eq',
  Finset.mem_range]` (names grep-verified in the TauCeti Mathlib
  pin); `coeff_Rpoly` additionally rewrites `coeff_sub`,
  `coeff_C_mul`, `coeff_C` explicitly and finishes `split_ifs <;> omega`.
- 533 `conv_reindex`: `Finset.sum_image` inferred the reindexing map
  as `HSub.hSub k`; now `(f := fun a => k - a)` explicit.
- 550 `coeff_Qpoly_sq`: cast blocked `Finset.mul_sum`; inserted
  `Nat.cast_sum` before it, and the negative branch now uses
  `simp only [if_neg hcond, Nat.cast_zero, mul_zero]` so the cast
  zero is handled.
- 582 `coeff_Qpoly_sq_eq_zero`: `rw [Finset.mem_antidiagonal]` fails
  on the `HasAntidiagonal.antidiagonal` instance-argument pattern;
  replaced by term-mode `mem_antidiagonal.mp hab` (as chunk 1 used).
- 660 `Dpoly_eq_sum` hcoeffD: `simp [coeff_C_mul]` first rewrote
  `C (L_k^2)` to a polynomial cast, stranding the coefficient.
  Replaced by exact `rw [coeff_sub, coeff_C_mul]`.

Post-repair grep: 1022 lines, sorry 0, native_decide 0, double-quote
0, decide +kernel 5 (unchanged). Not Lean-checked by the repair shift
(coordinator sequences); ready for check 2 of 3.
