# lane126-2 delta consumption: r4 ingredient (ii) discharged in Lean (unchecked, dispatch blocked not-on-ref)

**Verdict: H2 OPEN, closes=0, delta_paid=t9 only — unchanged.
Next genuine consumption chunk executed: the gamma half
`577/1000 <= eulerMascheroniConstant` (the single hypothesis
lane125_5 left owed) is now a complete unconditional Lean
proof, and combined with lane125_5's log half (copied verbatim
into the same file) gives r4 ingredient (ii)
`3108/1000 <= gamma + log (4*pi)` unconditionally — exactly
the `hgamma` shape lane120 `r4_of_ingredients` consumes, at
every slice (t11 n=21 / t14 n=27 forms included). Exact
Fraction verifier EXIT:0. NO GHA dispatch: target is not on
ref (see blocker), no-commit scope. On slot PASS, ingredient
(ii) is paid; r1/arch/fPole/m1/l5/fDom/witnessData still owed,
so delta_paid does not move yet.**

## State read (supersedes brief shorthand)
- lane124_delta: t14 S-witness slot 51183223930 EXIT:1, 2
  `decide` free-variable examples :2803/:2807, patch
  `decide +revert` priced. Verified this lane: patch still
  NOT on ref (remote `499dadd`, fetched; sed shows bare
  `decide` x2), so redispatch would repeat EXIT:1.
- lane124_poitou: `bddf_poitou_lemma` EXIT:0 projection only,
  consumption=0; PoitouLogSound 3-line patch still unapplied.
- lane125_5_delta: log half `2531/1000 <= log (4*pi)` proved
  (unchecked), gamma `577/1000` owed. Its files are untracked
  and absent from remote ref `499dadd` (ls-tree empty), so it
  cannot be dispatched either. This lane's file contains its
  three theorems verbatim, so one slot checks both halves;
  lane125_5 as a standalone file remains unchecked.
- Head moved a59798d -> 499dadd during this lane (sibling
  push, lane125_2); brief head stale again.

## Artefact
- `drafts/lane126_2_delta.lean` (260 lines, sha256
  09359414a04fdb260e41fe63abc5ef3be988cfa9aac39cdfe23fca1b5cbe06e9,
  sorry/admit/native_decide grep 0). Standalone Mathlib-only
  imports (same set as lane125_5), no repo_deps. 8 `#print
  axioms`.
- Gamma route, no large literal: increment bound
  `seq (n+1) - seq n >= 1/(2*(n+1)*(n+2))` from
  `log ((a+1)/a) <= 1/a - 1/(2a(a+1))`, proved via
  `Real.quadratic_le_exp_of_nonneg` and the exact identity
  `1+y+y^2/2 = (a+1)/a + 1/(8a^2(a+1)^2)`. Telescoped
  (`Nat.le_induction`) 20 -> 100000:
  `seq 100000 >= seq 20 + (1/2)(1/21 - 1/100001)`, and
  `seq 100000 < gamma` is Mathlib's
  `eulerMascheroniSeq_lt_eulerMascheroniConstant` — no limit
  lemma needed. `seq 20 = 55835135/15519504 - log 21` exact;
  `log 21 <= 304453/100000` via `exp(3 + 4453/100000)
  = exp 1^3 * exp(4453/100000) >= 21` from
  `Real.exp_one_gt_d9` cubed times degree-3 Taylor sum
  (floored constant 1045536177027/10^12).
- Theorems: `seq_succ_sub_ge`, `seq_ge_of_ge20`,
  `log_twentyone_le`, `gamma_ge`, `log_four_pi_ge` (+
  `exp_one_le`, `exp_531_le` from lane125_5),
  `gammaLog4pi_ge`, `t11_gamma_term_ge`, `t14_gamma_term_ge`.
- `drafts/lane126_2_delta.py` + `.log` EXIT:0: exact Fraction
  mirror — increment identity as polynomial identity
  (coefficient dict), H_20, telescope spot-check, exp product
  21.000155484518 > 21, final gamma bound 0.577014181003,
  slack over 577/1000 = 1.418e-5, lane125 log product
  rechecked. Negative controls all fail as expected: no tail
  (seq 20 alone), weaker log bound 3.044549, degree-2 Taylor.

## Dispatch blocker + priced command (coordinator)
Target not on ref: `git ls-tree -r FETCH_HEAD(499dadd) --
drafts/lane126_2_delta.lean drafts/lane125_5_delta.lean`
empty; both untracked locally. Dispatching now hits the
heavy-slot guard (target not found on ref) — vacuous, not
attempted. Coordinator: commit/push `drafts/lane126_2_delta.*`
only (disjoint; exclude pycache/bulk), then dispatch once:
```
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f target=drafts/lane126_2_delta.lean \
  -f inner_timeout_seconds=7200 -f timeout_minutes=180
```
Acceptance: slot.log RESULT+EXIT:0, target/head match, error
grep 0, 8 axiom lines each exactly
[propext, Classical.choice, Quot.sound]. Expected
seconds-to-minutes (norm_num Taylor sums + H_20 expansion are
the only work; induction is generic in M=100000, no literal).
Untested-locally risks (serialized-Lean rule, main agent
only): `field_simp; ring` identities (ne-hypotheses supplied),
`norm_num [harmonic, Finset.sum_range_succ]` for H_20,
`Nat.le_induction` syntax, `pow_le_pow_left₀` argument order.
On PASS: r4 ingredient (ii) paid at all slices; next delta
steps are arch (iii) / fPole (iv) / m1 journal gate, plus
t14 `decide +revert` commit+redispatch and t14 hC.
delta_paid stays t9 only until those land.

RESULT lane126_2_delta piece=r4_ingredient_ii gamma_ge=577/1000_le_gamma gammaLog4pi_ge=3108/1000_unconditional lean_lines=260 sha256=09359414 verifier_EXIT=0 slack=1.418e-05 lean_checked=pending_dispatch dispatch_blocked=not_on_ref_499dadd r1_arch_fPole_m1_owed=1 delta_paid=t9_only closes=0
EXIT:0

## Friction footer
- Trouble: brief head a59798d moved to 499dadd mid-lane and
  both predecessor artefacts (lane125_5 files, lane123_9
  decide patch) are still not on ref, so every dispatch leg
  in this area is structurally blocked until coordinator
  commits. Rule (repeat): delta lanes should be sequenced
  generate -> commit -> dispatch across rounds, or briefs
  state up-front "untracked, prepare-only". Measure: this
  file dispatched in the round after commit, not re-prepared.
- Trouble: first Taylor constant transcribed from the wrong
  x (44549 vs 4453) — caught only by recomputing the exact
  sum before writing the verifier. Rule: every floored
  rational constant in emitted Lean is generated/checked by
  the lane's exact verifier (name+value grep), never typed
  from a float. Measure: verifier asserts floor <= Taylor
  sum and product > 21 with the same constant string.
- What worked: finite telescope to M=100000 + Mathlib's
  `seq n < gamma` avoids both the n>2300 harmonic literal
  and any limit-of-tail formalisation; slack 1.4e-5 is
  comfortable at n=20.
