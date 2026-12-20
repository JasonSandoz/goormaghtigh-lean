# Height-bound direct sweep vs Selmer, Branch A t = 6..21

Date: 2026-12-19. Scope: desk equation `x^2+x+1 = R_{2t}(y)`,
Branch A `y % 12 = 0`, `y > 2000` (y ≤ 2000 assembly already owed/
closed separately), `6 ≤ t ≤ 21`. No Lean/git/heavy CAS run by this
agent; numerics recomputed in light Python. Credit: Gemini (Google)
Neon High — theorem guidance, per repo convention.

**Headline: exactly two curves are sweep-feasible, t = 20 and
t = 21, and both bypass their worst Selmer blockers (t = 20 unsplit
C70, t = 21 degree-41 field). Every t ≤ 18 has F(t) < 0, so the
spectral inequality gives no height bound at any constant and a
direct sweep is impossible in principle; t = 19 has a bound but at
y ≤ ~10^13, far beyond enumeration. Selmer/Coleman remains the only
route for t = 6..19 (Branch A side).** The sweep is not free: its
cost moves from CAS to Lean certificate size, quantified in §3.

## 1. Where the bounds come from

Master spectral inequality in the form `F(t)·log y ≤ C`
(`drafts/spectral_branchA_p3_audit.md` §5):

```
F(t) = (S+ - 2/3)·t - 7/6 - R/(2t-1),  S+ = 0.73639967, R = 3.40306633
C = 2.35  current unified constant (checked adapter)
C = 2.02  Branch A constant, available from existing rounded proof,
          NOT yet landed/checked (audit §4, margin ~0.00035)
C ≈ 1.79  exact accounting, requires t-dependent p=3 loss rework
```

`F(t) > 0` iff `t ≥ 19`. For `F(t) ≤ 0` no sharpening of `C`, and
no re-optimisation of `q`, produces any bound (audit §6: max
`F(18) ≈ -0.0082` over q). This is a hard wall, not a constants
problem: t ≤ 18 cannot be swept, period.

## 2. Table t = 6..21

Bounds are `y ≤ exp(C/F(t))`, rounded; exact integer cutoffs still
need cutoff lemmas in Lean (style of `cutoff_19`) before any sweep
consumes them — do not hardcode the rounded numbers below.
"Selmer deg" is descent field degree `2t-1`; threshold is Exact-3
`dim Sel ≤ t-3`, zero-slack prior `ker = t-2` marginal
(`drafts/branchA_marginal_ker_fallback.md`).

| t | F(t) | y ≤ (C=2.35) | y ≤ (C=2.02) | Sweep? | Selmer side |
|---|------|--------------|--------------|--------|-------------|
| 6 | -1.058 | — | — | No bound | deg 11, thr 3; cheapest Selmer, pilot-grade |
| 7 | -0.940 | — | — | No bound | shared Branch B curve C7, h_K certified |
| 8 | -0.836 | — | — | No bound | deg 15, thr 5; designated pilot |
| 9 | -0.739 | — | — | No bound | deg 17, thr 6, 3∣t wild |
| 10 | -0.648 | — | — | No bound | deg 19, thr 7 |
| 11 | -0.562 | — | — | No bound | deg 21, thr 8, fewest ramified |
| 12 | -0.478 | — | — | No bound | deg 23, thr 9, 3∣t, p=5 Exact-3-shaped |
| 13 | -0.396 | — | — | No bound | shared Branch B C13, GRH-conditional |
| 14 | -0.316 | — | — | No bound | deg 27 composite, thr 11 |
| 15 | -0.238 | — | — | No bound | deg 29, thr 12, 3∣t |
| 16 | -0.161 | — | — | No bound | deg 31, thr 13 |
| 17 | -0.084 | — | — | No bound | deg 33, thr 14, hardest bnfinit (root disc) |
| 18 | -0.009 | — | — | No bound, structurally | deg 35, thr 15, 3∣t wild; F<0 at every q |
| 19 | +0.066 | 2.5×10^15 | 1.7×10^13 | No — bound astronomically beyond enumeration | shared Branch B C19, deg 37 |
| 20 | +0.141 | 1.8×10^7 | 1.7×10^6 | **YES** | deg 39, thr 17, **blocked on unsplit C70** — sweep bypasses ECM entirely |
| 21 | +0.215 | 5.7×10^4 | 1.3×10^4 | **YES** | deg 41, thr 18, class-group blowup — sweep bypasses bnfinit entirely |

Notes:

- t = 7, 13, 19 are the shared Branch B curves; closing the curve
  closes both branches, but on the Branch A side they still need
  Selmer/Coleman (t = 19's bound only budgets MW-sieve/Coleman
  height inputs, audit §7).
- Forcing primes (only surviving residue mod p is y ≡ 0, checked
  p < 500): t = 8, 16 (p = 17), t = 10, 12 (p = 5), t = 15
  (p = 11), t = 20 (p = 5 **and** p = 41). These help Selmer-side
  slice restriction but do not create sweep feasibility without a
  height bound.
- Exact constants (C ≈ 1.79) would give t = 20: y ≤ 3.3×10^5,
  t = 21: y ≤ 4.2×10^3. Per §3 neither is needed; do not spend the
  t-dependent-loss rework for sweep purposes.

## 3. Sweep mechanics and real cost (t = 20, 21)

Residue sieve: y mod p survives iff `R_{2t}(y) mod p ∈ {a^2+a+1}`.
All counts below recomputed exactly in Python 2026-12-19 over
`2000 < y ≤ bound`, `y % 12 = 0`.

### t = 21 (do first — smallest)

- C = 2.02 bound y ≤ ~1.22×10^4: 849 candidates (y = 12m).
  Sieve primes 5..53 kill **all** of them; last survivor y = 2796
  dies at p = 53. (User's ~1,083 count is mod-12 only, y ≥ 0.)
- Even at current C = 2.35 (y ≤ 5.7×10^4): 4,549 candidates, same
  primes ≤ 53 kill all. Landing 2.02 cuts certificate size ~5×,
  so land 2.02 first if it checks cheaply; not a hard prerequisite.
- No forcing prime at t = 21 (p = 5 leaves y ≡ 0,1,2), so the
  enumeration variable is m = y/12, ~850 `interval_cases` goals at
  C = 2.02, each discharged by `kill_mod (p := ·) (by decide)` in
  the exact shape of `h2_t22_y4096_ext.lean` (35 goals there).
  850 goals is 24× that file's case count — elaboration/memory is
  the risk, not decide cost (each decide is p ≤ 53, 42-term sum).
  Mitigation if needed: chunk m-range into blocks of ~100 per
  lemma, or split on m mod small primes first.

### t = 20

- Forcing primes p = 5 and p = 41 (only y ≡ 0 survives each;
  p = 41 because 2t = 40 and R_40 collapses mod 41) give
  `2460 ∣ y` on Branch A. Two residue lemmas (`decide` in ZMod 5
  and ZMod 41, latter 41 values × 40-term sum, trivial) in the
  shape of `five_dvd_of_sol`.
- C = 2.02 bound y ≤ ~1.71×10^6: y = 2460m, m = 1..695 — **695
  cases**, each killed by some prime ≤ 43 (sieve 5..43 empties the
  candidate set; sole post-41 survivor y = 344400 dies at p = 43).
  This is smaller than t = 21's certificate despite the larger
  bound. (User's ~5,151 count is after p = 5, 11 only; p = 41 is
  the missing factor ~7.4.)
- At current C = 2.35 (y ≤ 1.8×10^7): m ≤ ~7,276 cases, kill
  primes ≤ 59. Feasible only chunked; another reason to land 2.02
  first (10× reduction).
- Payoff: t = 20 closes with **no C70 factorisation, no ECM slot,
  no deg-39 bnfinit, no Selmer matrix, no Coleman**. The C70 ECM
  script and nfdisc-listP consolation both become unnecessary for
  closure (keep only if field data wanted for other reasons).

### Certificate-size honesty

- A Python sweep is seconds; the Lean certificate is the deliverable
  and its cost is `interval_cases` scale (~700–850 goals), untested
  at that size in this repo (largest precedent: 35 goals, t = 22;
  LTS budget ~200 decides/file is a submission constraint, not a
  repo-check constraint — these files may need splitting for LTS
  packaging later, flag at packaging time).
- Alternative encoding if interval_cases blows up: a single
  `decide` over `∀ m < N, kill-condition m` with precomputed
  residue sets. Kernel Nat computation over ~700 m values is
  trivial in principle; whether `decide` elaboration/memory behaves
  is unmeasured — prototype on t = 21 first, serialized, main agent.
- Prerequisites either way: (i) exact integer cutoff lemma from
  spectral inequality at the chosen C (2.35 already checked as
  constant; the per-t cutoff arithmetic is new), (ii) kill_mod
  generalised from R_44 to R_40/R_42 (mechanical), (iii) assembly
  dispatch updated so curve_A no longer owes t = 20, 21.

## 4. Recommendation / order

1. Land Branch A constant 202/100 + t = 20, 21 cutoff corollaries
   (audit §4/§7; also closes t = 22 Branch A without finite check).
2. Prototype t = 21 sweep certificate (849 cases, primes ≤ 53) —
   measures interval_cases/decide scaling at sweep size.
3. t = 20 sweep (695 cases via 2460 ∣ y, primes ≤ 43). Remove
   C70/ECM and t = 21 bnfinit from critical path on success.
4. Selmer/Coleman effort concentrates on t = 6..19 Branch A
   (13 distinct curves minus t = 20, 21 = 11, plus shared
   7/13/19), pilot t = 8 unchanged. t = 17/18 remain the hardest
   Selmer cases with no spectral help coming.
5. Do not revisit sweep for t ≤ 19: F(t) ≤ 0 (t ≤ 18) or bound
   ≥ 10^13 (t = 19) makes it a dead end, not a backlog item.

## Friction footer

- Slowed by: bound numbers exist at three constant levels across
  audit prose with rounded y-values that don't exactly match
  exp(C/F) recomputation (1.71 vs 1.8×10^6) — sweep briefs must
  state which C and demand the exact integer cutoff lemma, never
  copy rounded bounds into candidate counts as if exact.
- Guessed: Lean cost at 700–850 interval_cases goals is extrapolated
  from the 35-goal t = 22 file, unmeasured; chunking/decide
  alternatives are designs, not tested shapes. Sieve counts are
  exact Python enumeration, but kill-prime-per-case lists were not
  exported — generator script owed before Lean drafting.
- Rule that would help: height/sweep briefs state F(t) sign first
  (F ≤ 0 ⇒ sweep out of scope, as in spectral audit footer), then
  forcing primes, then candidate count at each constant level —
  the p = 41 forcing prime changed t = 20's verdict from
  "5,151 cases, borderline" to "695 cases, do it".
