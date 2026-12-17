# Round 12 — Proof Architect: BGK d=2 Lean architecture, Phase One H1

Design only. No Lean checked by me (serial CPU, desk build in main,
another agent verifying bgk1.lean this wave). Nothing submitted.
Sources: bgk1.lean (241 lines, UNVERIFIED, log empty), round11-quantum.md,
round11-quantum-moduleD.md, round11-fixedbase.md, round11-architect.md
(H2/BL design; BGK content is in quantum/moduleD), lab/tree/R1.H1.R2.lean
(parent leaf read verbatim), runge1/runge2 Ring.choose precedent.
Draft code: lab/bgk2-draft.lean (140 lines, UNVERIFIED, no sorry,
incomplete modules as named hypothesis Props).

## 0. Notation, target decision, headline

Jay letters everywhere unless marked desk: `R_M(a) = R_N(b)`, `a`
smaller base / longer length `M`, `b` larger base / shorter length `N`.
H1: `N = 3`, `M = 2*m0+1`, `m0 >= 2`, `a >= 3`, equation
`R_M(a) = b^2+b+1`. Desk letters at leaf `R1.H1.R2.H2` are flipped:
desk `x = b`, desk `y = a`, desk `n = M`. Parent leaf verbatim:

    def H2 : Prop :=
      ∀ x y n : ℕ, 3 ≤ y → y < x → 5 ≤ n → Odd n → y ∣ x * (x + 1) →
        x ^ 2 + x + 1 = Goormaghtigh.repunit y n →
        x ^ 2 + x + 1 = 31 ∨ x ^ 2 + x + 1 = 8191

**Target: crude `a <= 100`, not BGK `a <= 39`.** Reason, in one line:
`a <= 39` needs Prop. 3.3 saddle constants and an `m0 <= 95` finite
check against real-valued bounds; `a <= 100` needs only integer
inequalities (exact table `m0 <= 36` + induction, §5) and the same
Padé modules. Residual leaf grows 37 -> 98 bases (`a in [3,100]`),
downstream fixed-base wall unchanged in kind (round11-fixedbase:
bad-prime/orbit/parity kill 0 of 98; Le or elliptic integral points
finish them). BGK splits H1, it does not close it. Say so in every
headline; do not let `a <= 100` be reported as H1 closure.

Parameters: `m1 = ceil(2*m0/7) = (2*m0+6)/7` (Nat division),
`m2 = m0 + m1`, ratio `3*m1 <= m2`, `2*m2 <= 9*m1` (draft
`ratio_range`, omega). `alpha = sqrt((a-1)/a)`, `P = 2*a^m0`,
`Q = 2*b+1`, `Lambda = P - alpha*Q`. Padé polynomials at `z = -1/a`:

    P(z) = sum_{k=0}^{m1} binom(m2+1/2,k) binom(m1+m2-k,m2) z^k
    Q(z) = sum_{k=0}^{m2} binom(m1-1/2,k) binom(m1+m2-k,m1) z^k
    Q1   = a^m2 C(m2) Q(-1/a),   P1 = a^m1 C(m1) P(-1/a)
    C(k) = 2^(k+v2(k!)),  C0P1 = a^m0 (C(m2)/C(m1)) P1
    delta = C0P1 - alpha Q1

Type discipline (no logs anywhere; logs appear only in margin
heuristics on paper, never in a Lean statement):

- `ℕ`: `a b m0 m1 m2`, `C2`, binomials, finite table, induction.
- `ℚ`: Padé coefficients via `Ring.choose`, `Q1rat`, `P1rat`,
  integrality statements (`exists Q1 : ℤ, (Q1:ℚ) = Q1rat a m0`).
- `ℤ`: `Q1 P1`, determinant bracket, parity.
- `ℝ`: `alpha`, `Lambda`, `delta`, upper/lower bounds. Only module
  A/D/E/G touch `ℝ`; everything else is `ℕ/ℚ/ℤ`.

## 1. bgk1.lean audit (Module A + determinant skeleton)

Contents: `repunit`, `repunit_three`, `sub_one_mul_repunit_add_one`,
`pell_identity` (`(2a^m0)^2 - (a-1)(2b+1)^2 = 3a+1` over `ℤ`),
`lambda_bounds` (`0 < Lambda <= 2/a^m0`, `Q <= 3a^m0` over `ℝ`),
`q1_lower_bound` (conditional: `Odd Q1`, `C0P1 = a^m0 * t`, `Even t`,
`|delta| <= 1/6` imply `(1/2) a^(2m0) <= |Q1|`). 0 sorry, 0
double-quote characters (grep verified by me). Log empty, UNVERIFIED.

Issues to fix at packaging, none mathematical:

1. Two `#print axioms` lines at end: checker forbids `#`-commands.
   Strip before any desk check; keep in scratch only.
2. Dead `hgoal` have-block in `q1_lower_bound` (unused, field_simp
   risk). Delete.
3. `lambda_bounds` let-bound statement is awkward for consumers
   (`simp only []` to unfold). Restate with explicit `P Q alpha`
   definitions or plain inequality form before assembly.
4. Hypothesis `Even t` is weaker than truth: `t = (C(m2)/C(m1)) P1`
   is divisible by `2^m0`, hence by 4. Keep `Even t` (bracket
   `2*Q1 - t*Q = 2 mod 4` needs exactly this), but Module B must
   deliver `t` in this form; draft `ModuleB` Prop states it.
5. `hm0 : 1 <= m0` in `q1_lower_bound`; application has `m0 >= 2`.
   Fine, keep weaker.

Verdict: architecture sound, conditional exactly where it should be.
Verification is the other agent's check this wave; if it fails on
`nlinarith`/`field_simp` steps, repair is local, no redesign.

## 2. Module sequence and exact lemma statements

One self-contained file at assembly (checker: Mathlib-only, single
file, no sibling imports assumed). Scratch chunks may split, final
file concatenates A-H in dependency order. Names below are Jay
letters `a b m0`; desk translation only in Module H.

### Module A — setup (bgk1.lean, done, unverified): 241 lines actual

`pell_identity`, `lambda_bounds`, `q1_lower_bound` as above.

### Module B — integrality and Q1 odd: THE critical spike

Definitions (draft bgk2-draft.lean): `C2 k` in Legendre product form
`prod e in range(k+1), 2^(k/2^e)` (kernel-evaluable; identity
`C2 k = 2^(k+v2(k!))` is a lemma to prove, via Mathlib Legendre
`padicValNat` factorial formula, name to probe), `Q1rat`, `P1rat`
as `ℚ` sums with `Ring.choose`.

Key reduction (verified numerically by me, exact fractions,
`m1 < 15, m2 < 30` termwise; `m0 < 60, a in {3,4,65,101}` for
Q1 odd / P1 integer / `4 | (C(m2)/C(m1)) P1`): everything follows
from ONE lemma, because `C(k) binom(r/2,k)` is an odd integer for
odd `r`:

    theorem C2_mul_choose_half_odd (s k : ℕ) :
        ∃ n : ℤ, Odd n ∧ (n : ℚ) = (C2 k : ℚ)
          * Ring.choose ((s : ℚ) + 1 / 2) k
    -- and the s - 1/2 form, or unify with r : ℤ, Odd r.

Then: `Q1` term `k < m2` carries factor `C(m2)/C(k)`, an even
integer (exponent `m2-k+v2(m2!)-v2(k!) >= 1`); term `k = m2` is
`(-1)^m2 * odd * binom(m1,m1) * a^0`, odd. Hence `Q1` odd — no
mod-`a` argument, works for `a` even and odd alike. `P1` termwise
integer via `C(m1)/C(k)`. `t = (C(m2)/C(m1)) P1` divisible by
`2^m0`. This kills the round11 warning that Q1-odd needs full
2-adic valuation of the sum: termwise is enough, IF the one lemma
holds. Proof route for the one lemma: `binom(s+1/2,k) = U/(2^k k!)`
with `U = prod_{i<k} (2s+1-2i)` odd; need odd part of `k!` dividing
`U`, i.e. for odd prime `p`, `v_p(U) >= v_p(k!)`. Legendre:
`v_p(k!) = sum_{e>=1} floor(k/p^e)`. Counting: among `i in [0,k)`,
those with `p^e | (2s+1-2i)` are one residue class mod `p^e`
(step 2 invertible, `p` odd), count `>= floor(k/p^e)` by injection
`j |-> i0 + j*p^e`, `i0` least representative. Sum over `e` with
`v_p(U) = sum_i v_p(2s+1-2i) = sum_e #{i : p^e | 2s+1-2i}`.
Formalization: `padicValNat`/`Nat.factorization` API probe first;
fallback `Nat.multiplicity`. Estimate 180-300 lines / 3-5 checks.
Kill criterion: if AP-counting + Legendre exceeds 2 checks with no
clean statement, stop and re-price; do not burn Module D budget.

Also Module B: `2^k <= C2 k < 4^k`, `C2 m1 ∣ C2 m2`,
`4 ∣ C2 m2 / C2 m1` for `m0 >= 2` (exponent arithmetic on product
form: exponent difference is sum of floor differences `>= m2-m1`).

### Module C — Padé coefficient vanishing (shared with D)

    -- qCoeff k = binom(m1-1/2,k) * binom(m1+m2-k, m1)  (generalized
    -- second factor: Ring.choose (m1+m2-k : ℚ) m1, zero for
    -- m2 < k <= m1+m2, sign (-1)^m1 binom(k-m2-1,m1) beyond)
    theorem coeff_eq (N : ℕ) :
        (∑ k ∈ Finset.range (N+1),
          qCoeff m1 m2 k * Ring.choose (1/2 : ℚ) (N-k))
        = if N ≤ m1 then pCoeff m1 m2 N else 0

Unified form: truncated vanishing (`N <= m1+m2`, Module C proper)
and full convolution `F_N = 0` for `N > m1` (moduleD Lemma D-a)
are the same statement. Proof: `phi(k) = binom_gen(m1+m2-k,m1)` is
polynomial in `k` of degree `m1`, falling-factorial basis,
Chu-Vandermonde `Ring.add_choose_eq` (runge1/runge2 precedent,
verified in scratch), `binom(m1-s, N-s) = 0` for `N > m1 >= s`.
Estimate 150-250 lines / 2-4 checks. Freeze this statement before
Module D starts (moduleD kill criterion 1).

### Module D — delta bound, series form, no integral/pi/Gamma

Consumes C. Identity (D2) and bound from round11-quantum-moduleD:

    delta = C(m2) * alpha * a^(-(m1+1))
            * sum_{t>=0} A_t * binom(m1+t,m1) * a^(-t)  >  0
    A_t = |binom(m1-1/2, m1+m2+1+t)|,  A_t decreasing, A_t <= A_0
    A_0 <= (m2+1) * S,  S = m2^m2 m1^m1 / (m1+m2)^(m1+m2)
    delta < ((m2+1)/100) * (3/4)^m1 <= 0.064 < 1/6   at a >= 101

Pieces: tail sign computation; Cauchy product `Qtilde(z) sqrt(1+z)
= P(z)` at `z = -1/a` (summability + `Summable.tsum_mul_tsum...`,
highest risk, prototype first); `A_t` monotone (ratio
`(m2+t+3/2)/(m1+m2+t+2) < 1`); negative-binomial sum
`hasSum_choose_mul_geometric_of_norm_lt_one` (name probe);
`A_0` factorization + binomial-mode bound `(N+1) T_m2 >= 1`;
rational numerics `512*729/(5324*100) <= 3/4`, `m1 (3/4)^m1 <=
81/64`. All `ℝ`/`ℚ`, no logs, no `Real.exp`. Estimate 300-480
lines / 5-7 checks standalone, 220-380 incremental over C.
Do NOT formalize integral identity (22): +150-300 lines, zero leaf
value (moduleD §4-5). Stretch `a >= 65` surcharge +80-120 lines,
deferred.

### Module E — Q1 upper bound, termwise, no exp

    theorem Q1_upper (ha : 101 ≤ a) (hm0 : 2 ≤ m0) :
        |(Q1 : ℝ)| ≤ binom(m1+m2,m1) * C(m2) * a^m2 * (2^m1 + 1)

Proof: term ratio to `k=0` term; `binom(m1+m2-k,m1) <=
binom(m1+m2,m1)`; `|binom(m1-1/2,k)| <= binom(m1,k)` for `k <= m1`
(factorwise), `<= 1` for `k > m1` (decreasing, value at `k=m1` is
`prod (2i-1)/(2i) <= 1`); sum `S <= (1+1/a)^m1 + m2/a^(m1+1)
<= 2^m1 + 1`. Cruder than round11 `e^(m1/a)` form, margin at
`a=101` still positive (exact table §5 absorbs it; asymptotic gap
0.23 nats/`m0`). Kills `a<=64` stretch, acceptable. No `Real.exp`,
no Prop. 3.3. Estimate 120-200 lines / 2-3 checks (down from
150-250: exp series gone).

### Module F — determinant (in bgk1.lean `q1_lower_bound`)

Done conditional on B (`Odd Q1`, `Even t`) and D (`|delta|<=1/6`).
Assembly glue: identify `C0P1 = a^m0 * t` from B definitions,
`delta` definition match between D and bgk1. Estimate 40-80 lines
glue / 1 check.

### Module G — numerics: exact table + induction, integer only

Contradiction needs `2 * binom(m1+m2,m1) * C(m2) * (2^m1+1)
< a^(m0-m1)` at `a >= 101` (from `(1/2)a^(2m0) <= |Q1| <=
binom C(m2) a^m2 (2^m1+1)`, divide `a^m2`, `2m0-m2 = m0-m1`).
Exact exceptions: only `m0 = 2, 4` (verified exact integer
arithmetic `m0 < 80` by me; `M = 5, 9`, Runge/case35/case39).
Split: exact table `7 <= m0 <= 36` by `decide +kernel`; `m0 <= 6`
is Runge `M <= 13` (assembly, Module H); `m0 >= 37` by crude
bounds `binom <= 2^(m1+m2)`, `C(m2) < 4^m2`, `2^m1+1 <= 2^(m1+1)`
reducing to `2^(5m1+3m0+2) <= 101^(m0-m1)`, clearing factor 7 via
`7m1 <= 2m0+6`: suffices `2^(31m0+44) <= 101^(5m0-6)`, induction
from tight base `m0=37`, step ratio `101^5 > 2^31`. Draft contains
both `finite_table` and `crude_induction` statements/proofs
(UNVERIFIED). Estimate 80-150 lines / 1-2 checks.

### Module H — assembly into reduction at R1.H1.R2.H2

Desk letters explicit. New leaf (labelled, unproved, fixed-base
programme): 

    def H1 : Prop := ∀ x y n : ℕ, 3 ≤ y → y ≤ 100 → y < x → 5 ≤ n →
      Odd n → y ∣ x * (x + 1) → x ^ 2 + x + 1 = Goormaghtigh.repunit y n →
      False
    theorem main : H1 → OMA.R_..._R1_H1_R2.H2

Proof: desk `y = a >= 101` case: `n = 2m0+1`, `m0 >= 2`; BGK
Modules A-G contradiction except `m0 in {2,4}` (`n in {5,9}`);
discharge those by copied case35/case39 (chunk1/runge2 shapes,
self-contained copy 80-150 lines) or second labelled leaf — decide
at packaging, prefer copy (leaf stays single, `y <= 100`).
Desk `y <= 100`: leaf H1 gives False. Conclusion `=31 ∨ =8191`
by ex falso (both solutions have desk `y = 2`, excluded by `3 <= y`).
Also feeds Oceanswave leaf `R1.H1.R1.H2` as desk `y <= 100`
(moduleD §6), duplication check required there first.
Estimate 120-220 lines / 2-3 checks including port to v4.33.1,
strip `#print`, double-quote grep, axiom check subset
{propext, Classical.choice, Quot.sound}.

## 3. Dependency graph

    A (bgk1: Lambda, determinant) ──────────────┐
    B (C2, integrality, Q1 odd) ──> F glue ─────┤
    C (coeff vanishing) ──> D (delta) ──────────┤
    B ──> E (Q1 upper) ─────────────────────────┼──> G numerics ──> H leaf
    B (C2 bounds) ──────────────────────────────┘
    Runge M<=13 / case35+39 ───────────────────> H

Critical path: B and C->D in parallel (paper), checks serial.
E, G independent of C/D given B definitions. A done pending verify.

## 4. Estimates: reconciling 6-10 vs 22-38

| module | lines | checks | status |
|---|---|---|---|
| A setup+determinant | 241 actual | 1 verify | written, unverified |
| B integrality/Q1 odd | 180-300 | 3-5 | spike first |
| C coeff vanishing | 150-250 | 2-4 | statement freeze |
| D delta series | 220-380 incr. | 4-6 | Cauchy prototype |
| E Q1 upper | 120-200 | 2-3 | exp removed |
| F glue | 40-80 | 1 | |
| G numerics | 80-150 | 1-2 | draft written |
| H assembly+port | 120-220 | 2-3 | |
| **Total** | **1150-1850** | **16-29** | central ~1500 / ~22 |

Outside 600-1000 / 6-10 is refuted as planning number: it prices
B+C+D (integrality, vanishing, delta identity) near zero and
assumes ~1 check/module against lab calibration (runge2 1025
lines, fencepost 379/6 checks, gap2 235/3). Architect 1150-2050 /
22-38 confirmed in substance; crude `a<=100` + series-D + exp-free
E shave top end to 16-29 checks. Round budget is 8: this round
cannot finish BGK. Allocation: (1) bgk1 verify [other agent],
(2) B spike: `C2_mul_choose_half_odd` statement + AP counting,
(3) B integrality assembly, (4) C vanishing, (5) D Cauchy
prototype, (6) E upper, (7) G table decide calibration,
(8) reserve repair. Kill/redirect per module above; never leave a
one-token fix unverified (abc2 lesson).

## 5. Finite-check strategy: m0 <= 95 vs our table

BGK `a <= 39` route: Prop. 3.3 kills `m0 >= 96` (margin 3-12% at
`m0=96`), Prop. 3.4 + finite check `m0 <= 95`, exceptions
`m0=4` (`M=9, a<=108`) and `m0=18` (`M=37, a=40`) discriminant.
Formalizing that finite check is NOT a Nat `decide`: bounds are
real saddle values `M(alpha,a)`, `14.95^m1`, `0.031`, `2.477`;
each `m0` needs a rational enclosure proof. That is the hidden
cost of `a<=39`. Our route: integer inequality only.

Kernel cost design (draft `finite_table`): statement
`∀ m0 < 37, 7 <= m0 → 2 * binomFact (m1+m2) m1 * C2 m2 * (2^m1+1)
< 101^(m0-m1)` by `decide +kernel`. Traps avoided: `Nat.choose`
kernel recursion is exponential (choose(49,12) tree ~10^11) — use
`binomFact = factorial/(factorial*factorial)`, kernel-accelerated
`Nat.div`; `C2` product form, no `Nat.factorization` unfolding;
numbers `<= 101^25 ~ 10^50`, factorials `<= 49!`. Expected seconds
to low minutes; calibrate `m0 < 20` first in check 7, split table
if slow. Base `m0=37` induction decide: `2^1191 <= 101^179`,
~1200-bit ints, trivial. Checker ~30 min: whole-file check cost is
dominated by Mathlib import + elaboration, not these decides,
provided choose/factorization traps stay avoided. `decide +kernel`
allowed, `native_decide` banned (axiom), plain `decide` proof term
may blow up — use `+kernel` form as in bench13 precedent.

## 6. Math flags for Jay (formulas, per standing rule)

1. Target is `a <= 100`, residual 98 bases, NOT `a <= 39` / 37
   bases. Formulas: contradiction inequality
   `2 binom(m1+m2,m1) C(m2) (2^m1+1) < 101^(m0-m1)`, exact
   exceptions `m0 = 2, 4` only; induction sufficient condition
   `2^(31m0+44) <= 101^(5m0-6)` for `m0 >= 37`, base tight
   (`2^1191` vs `101^179`, ratio step `101^5/2^31 ~ 4.9`).
2. Q1-odd mechanism is termwise: `C(k) binom(m1-1/2,k)` odd
   integer for all `k`; `Q1 = odd (k=m2 term) + even (k<m2 terms,
   factor C(m2)/C(k))`. If that one lemma is false in some regime
   I did not sample (`m1>=15` termwise untested by me; BGK Lemma
   3.1 says true), Module B reopens. Spike it first.
3. Delta bound `delta < ((m2+1)/100)(3/4)^m1 <= 0.064 < 1/6` at
   `a >= 101`; no integral identity formalized, series (D2) only.
4. Nothing here closes H1: leaf `3 <= a <= 100`, `M >= 15` odd
   (Runge), remains for Le / fixed-base programme. BGK value is
   hypothesis-strengthening + H3 gcd=2 template reuse.
5. bgk1.lean unverified, `#print axioms` must strip, dead `hgoal`
   delete. No submission, no lease change from this design.

## 7. Draft deliverable

lab/bgk2-draft.lean (140 lines): `m1Of m2Of C2 binomFact`,
`ratio_range`, `Q1rat P1rat`, hypothesis Props `ModuleB ModuleD
ModuleE` with exact statements, `finite_table`, `crude_induction`,
conditional `no_large_a_of_bounds`. UNVERIFIED, no sorry, no
double-quote, no hash commands (grep verified). Next implementer:
check 2 = Module B spike against `ModuleB` Prop; do not start D
Lean until C statement frozen.
