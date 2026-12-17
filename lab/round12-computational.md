# Round 12 — Computational Mathematician (sole Lean checker this wave)

Notation (Jay): R_M(a) = R_N(b), a smaller base / longer length M,
b larger base / shorter length N. H1: N=3, M=2m0+1 odd >= 5, a >= 3
(desk flipped: x=b, y=a, n=M). Solutions (a,b,M,N)=(2,5,5,3),(2,90,13,3).

## Verdict: bgk1.lean is NOT clean — `pell_identity` as stated is FALSE

Do not build on bgk1.lean as written. Per Jay's rule, stopping and
reporting the exact issue; no code was fixed.

### The false statement (bgk1.lean lines 26–30)

```lean
theorem pell_identity {a b m0 : ℕ} (ha : 2 ≤ a)
    (h : repunit a (2 * m0 + 1) = repunit b 3) :
    (2 * (a : ℤ) ^ m0) ^ 2 - ((a : ℤ) - 1) * (2 * (b : ℤ) + 1) ^ 2
      = 3 * (a : ℤ) + 1
```

Counterexample satisfying both hypotheses, exact integer arithmetic:
(a,b,m0) = (2,5,2): R_5(2) = 31 = R_3(5), but

  LHS = (2·2²)² − (2−1)(2·5+1)² = 64 − 121 = −57 ≠ 7 = 3a+1.

Second solution (a,b,m0) = (2,90,6): R_13(2) = 8191 = R_3(90), but
LHS = (2·2⁶)² − 181² = 16384 − 32761 = −16377 ≠ 7.

### Correct identity (for Jay's decision, NOT applied)

A factor `a` is missing on the first term:

  a·(2a^m0)² − (a−1)(2b+1)² = 3a+1,

i.e. P² − ((a−1)/a)·Q² = (3a+1)/a with P=2a^m0, Q=2b+1.
Check: (2,5,2): 2·64 − 121 = 7 ✓. (2,90,6): 2·16384 − 32761 = 7 ✓.
Derivation: (a−1)(b²+b+1)+1 = a^(2m0+1); multiply by 4 and use
4(b²+b+1) = (2b+1)²+3:
  (a−1)Q² + 3(a−1) + 4 = 4a^(2m0+1) = a·(2a^m0)²,
so a·P² − (a−1)Q² = 3a+1. ∎ (on paper)

### Downstream impact inside bgk1.lean

- `lambda_bounds` (line 45): conclusions
  0 < P − αQ ≤ 2/a^m0 and Q ≤ 3a^m0 (α=√((a−1)/a)) are consistent
  with both solutions ((2,5,2): Λ≈0.222 ≤ 0.5, Q=11 ≤ 12;
  (2,90,6): Λ≈0.0137 ≤ 0.03125, Q=181 ≤ 192) and with the corrected
  identity, since (P−αQ)(P+αQ) = P² − ((a−1)/a)Q² = (3a+1)/a is true.
  But the proof routes through the false `hpellR`
  (P² − (a−1)Q² = 3a+1, line 65) and a false intermediate
  (a−1)Q² ≤ 4(a^m0)² (line ~102; with the corrected identity
  (a−1)Q² = 4a^(2m0+1) − (3a+1), which exceeds 4a^(2m0) for a ≥ 3).
  Q ≤ 3a^m0 is still the right bound ((a−1)Q² ≤ 9(a−1)a^(2m0) holds
  since 9(a−1) − 4a = 5a−9 ≥ 1 for a ≥ 2), but the written proof
  cannot go through. Salvageable after the one-factor fix; not proved.
- `q1_lower_bound` (line 115): conditional determinant skeleton
  ((1/2)a^(2m0) ≤ |Q1| given Q1 odd, C0P1 = a^m0·t with t even,
  |δ| ≤ 1/6). Its determinant algebra
  Λ·Q1 − δ·Q = a^m0(2Q1 − tQ) does not itself use the false identity;
  it depends on `lambda_bounds`, so it is unverified until that is
  repaired and rechecked. Note its constant 1/2 is far weaker than
  BGK's 2.477 — fine for a skeleton, not the BGK bound.

## Lean check run (1 of max 2 spent)

- File: ~/workspace/goormaghtigh/bgk1.lean, 241 lines,
  sha256 0f4d6cd7ba2091da8000b7dc9b3a9c4217818c4b0d54d4ff1a4e0fb33ec485b1.
  Source grep: no `sorry`/`admit`/`axiom` declarations, 0 double-quote
  characters. `#print axioms lambda_bounds` and
  `#print axioms q1_lower_bound` already present (lines 238–239),
  so no second check for axioms was needed/warranted.
- Method (from lab/round10-architect.md §4 + prior scratch logs):
  in the v4.33.1 formal-conjectures clone
  (~/workspace/open-math-agents/.oma/formal-conjectures,
  lean-toolchain leanprover/lean4:v4.33.1):
  `timeout 2700 lake env lean ~/workspace/goormaghtigh/bgk1.lean
   > ~/workspace/goormaghtigh/bgk1.log 2>&1`
  Started 2026-12-17T00:29:12Z, serial, main agent's desk parent
  build running concurrently (load ~5.4–6.9 on 1.5 CPUs).
- Result: KILLED before completion on Jay's order (2026-12-16
  16:51 PST: stop all Round 12 Lean checks, File 2 desk submit gets
  full CPU). Check had run from 2026-12-17T00:29:12Z to ~00:51:20Z
  (~22m wall; last observed 2m39s CPU at 16m45s elapsed, load
  ~4.9–6.9 on 1.5 CPUs from concurrent desk build). Process tree
  terminated (SIGTERM); verified no bgk1 lean/lake process remains
  (the only lake env lean left running is the File 2 desk submit,
  OMASubmission_4788.lean — not mine, left untouched).
  Log state: ~/workspace/goormaghtigh/bgk1.log is EMPTY (0 bytes) —
  no errors, warnings, or axiom output were emitted before the kill,
  so there is no Lean-log evidence either way from this run.
  The mathematical verdict above is independent of the log: a false
  theorem statement cannot check clean in a sound kernel.
  Checks resume only when the coordinator signals the File 2
  verdict has landed.

## Exact-integer verification of BGK finite-check claims (Python, no float verdicts)

All comparisons below are exact integer/rational; decimals are only
brackets proved by exact power comparisons.

1. Prop 3.4 finite check, m0 = 2..95, m1 = ⌈2m0/7⌉, m2 = m0+m1,
   C(k,2) = 2^(k+v2(k!)) (corrected form; NOT 2^popcount(k)):
   bound B = (C(m2,2)·binom(m1+m2, m1)/2.415)^(1/(m0−m1)) < 40
   ⟺ 1000·C(m2,2)·binom(m1+m2,m1) < 2415·40^(m0−m1), exact.
   Result: holds for every m0 in 2..95 EXCEPT exactly m0=4 and m0=18,
   matching BGK §5.1 / Round-10 Pure. Tightest passing margin:
   m0=25, 40/B ≈ 1.0516 (5.2%); then m0=8 (1.0532), m0=12 (1.0538),
   m0=15 (1.0566). (Floats here are display of exact ratios.)
2. Exceptions bracketed exactly: m0=4 (m1=2): B ∈ [108.96, 108.97)
   (paper: a ≤ 108); m0=18 (m1=6): B ∈ [40.10, 40.11) (paper: a ≤ 40).
3. Exception discriminant checks exact: M=9, a=40..108:
   4·R_9(a)−3 is never a perfect square (no hits); M=37, a=40:
   4·R_37(40)−3 is not a perfect square. So no solutions in either
   exceptional range, as BGK claims. (M=9 is in any case covered by
   the lab's Runge case39.)
4. Prop 3.3 range m0 ≥ 96, inequality (45)
   a^(m0−m1) < 2.75·14.95^m1·4^(m0+m1) with exact rationals
   275/100 and 1495/100: at m0=96 (m1=28) the implied bound is
   B ∈ [38.72, 38.73) (paper/Round-10: a < 38.73 ✓).
   a=40 is excluded for every m0 in 96..5000 (exact check; this is
   a finite sample, not a proof for all m0 ≥ 96 — monotonicity
   still needs the analytic argument).
   Correction to Round-10 Pure's "decreasing thereafter": B is NOT
   monotone — B ≥ 39 again at m0 = 99, 102, 106, 109, 116, 123
   (ceil jumps in m1), though B < 40 throughout 96..5000 and the
   asymptotic limit ≈35.8. The a ≥ 40 contradiction survives;
   any formalisation must not assume monotonicity of B in m0.
5. C(k,2) bounds: 2^k ≤ C(k,2) < 4^k exact for k=1..500
   (k=0 is the degenerate equality C=1=4^0).

## Checks spent / status

- Lean checks by me this wave: 1 spent (bgk1.lean, killed incomplete
  on Jay's stop order, empty log). Budget max 2; second check NOT
  spent — axioms lines already in file, and a second check of a file
  containing a false statement buys nothing. No new checks until the
  coordinator signals the File 2 verdict has landed.
- Nothing submitted, no desk/GitHub action, no code edited.
- Next step is Jay's call: apply the missing-factor fix
  (a·(2a^m0)² − (a−1)(2b+1)² = 3a+1, and repair hpellR / the
  (a−1)Q² intermediate in lambda_bounds) and recheck serially,
  or redirect. I did not silently fix it.
