# Round 6 — Adversarial Skeptic (Dr. Ruth Varga)

Scope: (1) Le 2002 sourcing/audit, (2) Runge coefficient chunk, uniform
scaling `L_k = 2^(2k-1)`, threshold `x > 2^(2k-1)`, completeness
m ∈ {9,11,13} via `decide +kernel`, (3) ABC Cases 1–2 assembly conditional
on `AbcNat 20` (single-K convention `c^q ≤ K·rad^(q+1)`).
No Lean checks run. Numerical attacks in Python (exact integer arithmetic).
Read: research-record.md, runge1.lean, abc-nat1.lean, pell1.lean,
jay-runge-and-nat-abc-upgrades.md, jay-abc-finiteness-sketch.md,
round3-proof-architect.md, round6-pi.md, round6-outside.md (Le proof
NOT obtained by anyone; exact Le statement verified from two
independent citing sources per Outside).

**Headline: the mathematics of both chunks survives. The plan around them
has three real breaks: (i) the uniform threshold does NOT give the
benchmarked m=13 range — it gives [3,2048], and runge1's
`no_solution_m13_of_check` ([3,512], Jay scaling) cannot be combined with
the uniform ceiling; (ii) ABC assembly as scoped is missing owed pieces
((3,4) port, swap/m=n, B-construction, repunit API merge) that are not in
anyone's line count; (iii) 8 checks for both chunks is roughly half the
empirical rate. Plus one simplification nobody priced: Case 2 runs at
q=20 directly, so the q=20⇒q=12 implication lemma is unnecessary.**

---

## 1. RUNGE

Setup verified independently: `Q_k(x) = L_k·Σ_{j≤k} c_j x^{k-j}`,
`c_j = 2·C(2j,j)/4^j`, `L_k = 2^(2k-1)`, coefficient of `x^(k-j)` is
`2^(2(k-j))·C(2j,j)` (matches rungeQ). `D_k = L_k²·R_k − Q_k²`,
`R_k = 4·Σ_{i≤2k} x^i − 3`. Exact coefficients e_i of D_k computed for
k=0..7.

### 1.1 Strictness at threshold — SURVIVES, slack is enormous
For k ≥ 2: e_i = 0 for k ≤ i ≤ 2k; 0 < e_i < 4L_k² for 1 ≤ i < k;
e_0 = L_k² − C(2k,k)² ∈ (0, L_k²). Hence D_k(x) > 0 for all x ≥ 0
(lower squeeze strict everywhere, no threshold needed), and
`(x−1)·D_k(x) < 4L_k²x^k` for x ≥ 2 even if the coefficient bound is
formalized non-strictly (`e_i ≤ 4L_k²`), because
`(x−1)Σ_{i<k}x^i = x^k − 1 < x^k` supplies the strictness. With
`2Q_k+1 > 4L_kx^k` (rungeQ_lower + the +1) and x−1 ≥ L_k, i.e.
**x ≥ L_k+1, equivalently x > L_k**, the upper squeeze is strict with
room to spare: exact first x where `D_k < 2Q_k+1` is
k=2..6 → 5, 19, 64, 232, 859, versus L_k = 8, 32, 128, 512, 2048.
At x = L_k itself the upper squeeze already holds for k ≤ 6 (gap at
k=6, x=2048 is ~3.5×10^35), so there is no equality-case danger at the
threshold in either direction: **x > L_k excluded, x ≤ L_k finite check,
no gap, no overlap problem.** A ≤-chain formalization fails only if it
also drops the `−1` in `x^k−1` AND the `+1` in `2Q+1` simultaneously;
keep one strict step explicit. Severity: none, if stated as above.
Note the coefficient bound itself is asymptotically tight
(max_i e_i/(4L_k²) at i=1: k=6 → 0.889, k=7 → 0.906, →1), so do not
expect to improve the uniform threshold by sharpening e_i < 4L_k²;
the slack is in the geometric sum, not the coefficients.

### 1.2 Trichotomy edge cases — NEEDS FIX in statement (k ≥ 2, x ≥ 2)
- **k=1 (m=3): D_1 ≡ 0** (e = [0,0,0]; Q_1 = 2x+2, L_1 = 2,
  R_1 = (2x+1)²). The "ceiling" is false: R_3(x)=R_3(x) for all x.
  k=0: rungeL 0 = 2^(0−1) = 1 by Nat truncation (not 1/2), D_0 = 0,
  and `2·rungeL k = 2^(2k)` fails at k=0. **Every ceiling/squeeze
  theorem must carry 2 ≤ k explicitly**; e_0 > 0 is exactly where
  k ≥ 2 is consumed (C(2,1)=2=L_1 gives e_0=0 at k=1; C(2k,k) < 2^(2k−1)
  strict iff k ≥ 2). Architect's design says this; make sure the Lean
  statement does, including in any `∃ B` corollary (see 1.5).
- x=1: discrOdd k 1 = 8k+1, which IS a square for k=1 (9) and k=3 (25,
  i.e. R_7(1)=7=R_3(2)). Base x ≥ 2 is load-bearing in completeness
  statements; the finite check must start at 2 (or 3 with x=2 handled),
  never 0/1, and the ceiling theorem alone does not exclude x=1.
- x=2: upper squeeze fails at every k tested (2Q+1−D < 0 for k=2..6),
  as it must at k=2,6 (genuine solutions) — no accidental exclusion.
- Division-free evaluation bound `(x−1)·D < 4L²x^k` in ℕ is FALSE at
  x=0 (truncated x−1=0, RHS=0) and vacuous-tight at x=1; state x ≥ 2.
  In ℤ it holds at x=0,1 but the ℕ form is what will be formalized.

### 1.3 Completeness ranges — BREAKS as currently assembled (integration)
Uniform threshold gives finite ranges **[2,128] (m=9), [2,512] (m=11),
[2,2048] (m=13)**. Verified by exact computation: square-discriminant
x in those ranges: m=9 none, m=11 none, m=13 exactly x=2
(discr 32761=181²). In particular **no x=2 solution is missed at m=9,11**:
R_9(2)=511, discr=2041 (45²=2025<2041<2116=46²); R_11(2)=2047,
discr=8185 (90²=8100<8185<8281=91²). But:
- runge1.lean's `no_solution_m13_of_check` assumes the check on
  **[3,512]** — Jay's sharper scaling threshold. The coefficient chunk
  as scoped (uniform scaling only) proves exclusion for x > 2048.
  **These two do not compose.** m=13 completeness via uniform scaling
  needs a NEW check on [3,2048] (2046 values, discriminant up to
  135 bits vs 111 bits at x=512) or an explicit-k=6 gap argument
  (exact threshold 859) or Jay-scaling P_6. The 12 s benchmark
  (510 values to 512) does not benchmark this; Python analogue scales
  ~5×, so kernel decide plausibly ~60 s — feasible for the checker
  (30 min) but it must be benchmarked, and it must not be re-paid on
  every repair check (see §4). PI's "m=13 decide benchmarked" and
  65–80% odds are priced on the wrong range. Severity: HIGH for
  planning, LOW for mathematics.
- m=13 conclusion form: classification (x=2, then y=90), not
  no-solution. The split x=2 vs x≥3 and the y=90 extraction
  ((2y+1)²=181², y≥0 ⇒ y=90) are owed lines. m=9,11: no-solution
  form, check includes x=2.
- No interface lemmas for m=9,11 exist in runge1 yet (only m13);
  budget them.

### 1.4 discrOdd vs rungeR, decide +kernel trust — SURVIVES with caveats
- discrOdd k x = 4·(Σ_{i<2k+1}x^i) − 3 in ℕ: sum ≥ 1 always (i=0 term),
  so truncated subtraction never bites and `(discrOdd k x : ℤ) = rungeR k x`
  for all k,x; sign/truncation is a non-issue. But this cast lemma is
  owed if the squeeze is proved over ℤ (rungeR) and the check over ℕ
  (discrOdd) — or prove the squeeze directly in ℕ form
  `Q² < L²·discrOdd < (Q+1)²`. Pick one; the interface conversion
  `(2y+1)² = discrOdd k x` from `repunit x (2k+1) = repunit y 3` is
  also owed (chunk1's repunit vs runge1's bare sum: defeq, but the
  decide predicate's syntactic shape matters, next point).
- `decide +kernel` trust: proof term is kernel reduction
  (`of_decide_eq_true (Eq.refl true)`-shaped); trusted base = Lean
  kernel typechecker + kernel Nat-literal acceleration (GMP-backed
  Nat add/mul/div/mod/gcd/beq/ble; Nat.sqrt unfolds to literal ops).
  No compiler, no native code, no extra axioms — `#print axioms`
  should show exactly the standard three, and must be run on the
  completeness theorems, not just the interface. This is within
  checker rules as recorded (native_decide banned, kernel decide not).
  Real risks are operational, not logical: (a) plain `decide` already
  FAILS on this predicate shape (stuck unfolding repunit) — do not
  change the predicate's defeq shape (repunit vs discrOdd vs bare sum)
  without re-benchmarking; (b) `set_option maxRecDepth 10000` in
  bench13.lean — confirm the checker accepts set_option and that
  2048-range recursion depth/stack is OK; (c) Decidable instance for
  `∀ x ∈ Finset.Icc a b` evaluation cost/memory at b=2048 unmeasured.

### 1.5 Quantifier audit of the ceiling theorem — NEEDS FIX (statement form)
Correct form: `∀ k, 2 ≤ k → ∀ x y, 2 ≤ x → repunit x (2k+1) = repunit y 3
→ x ≤ 2^(2k−1)`. Architect's sketched conclusion
`∃ B, ∀ k≥2, … x ≤ max B (2^(2k−1))` has a spurious B (harmless but
invites misquotation). **Any form `∃ B, ∀ k, … x ≤ B` is NOT proved by
Runge** (bound grows like 4^k; uniform-in-k bound is H1 itself).
Per-fixed-m effective finiteness only; completeness for m∈{9,11,13}
additionally needs the finite checks of §1.3. Do not let "effective
finiteness for all odd m" be quoted as bounding m or closing H1.

---

## 2. ABC ASSEMBLY (conditional on AbcNat 20, single-K)

Notation: normalized `repunit x m = repunit y n`, m > n ≥ 3, x,y ≥ 2,
hence x < y (see 2.5). AbcNat q := ∃K, ∀a b c, 0<a→0<b→a+b=c→Coprime a b
→ c^q ≤ K·rad(a·b·c)^(q+1) (abc-nat1.lean, as written).

### 2.1 Coprimality and the g definition — SURVIVES, but define g right
Case 1: A'=(x−1)y^n, B'=y−x, C'=(y−1)x^m, A'+B'=C'. **Define
g = gcd(A', B')**, not Jay's triple gcd: then g ∣ C' automatically,
a=A'/g, b=B'/g are coprime by `Nat.coprime_div_gcd_div_gcd` (name to
verify at pin), and AbcNat needs only Coprime a b. Triple-gcd
definition costs a pairwise-coprime argument for zero benefit.
Edge cases all survive: b=1 iff g=y−x (AbcNat allows b=1, Coprime a 1,
rad includes factor 1 — this is exactly why abc must include b=1);
y−x=1 ⇒ g=1, b=1; x=2 ⇒ x−1=1, a=y^n/g, rad a ≤ y, all bounds intact.
Case 2: A'=(x−1)u², B'=3x+1, C'=4x^m, u=2y+1, g=gcd(A',B'), same
pattern. b=1 would need 3x+1=g∣4 (using g∣4), impossible for x≥2 —
but the cheap route below doesn't need to know that. x=2: A'=u²,
B'=7, bounds intact (checked numerically in the chain below).

### 2.2 Radical bound crux (b carries /g) — SURVIVES, statement must keep /g
Case 1: rad a ≤ (x−1)y (a ∣ (x−1)y^n, rad_pow, rad_le_self),
rad c ≤ (y−1)x, **rad b ≤ b = (y−x)/g exactly**. Hence
`g·rad ≤ x(x−1)y(y−1)(y−x)` and `rad·y^(n−3) < c·x` follows
division-free: suffices (x−1)(y−x)y^(n−2) < x^m, from
(x−1)y^(n−1) < x^m (since (x−1)R_m(x)=x^m−1, R_m(x)=R_n(y)>y^(n−1))
and y−x < y, x−1 > 0. If rad b is bounded by y−x instead of (y−x)/g,
the key inequality fails by a factor g (g can be as large as y−x);
this is THE crux and the formal statement of the rad lemma must be
the g-multiplied form. Same trap in Case 2: cheap bound must be
`rad ≤ 2x(x−1)(3x+1)u/g` (rad A ≤ (x−1)u, rad B ≤ (3x+1)/g,
rad C ≤ rad(4x^m) ≤ 2x), giving `rad·u < 8x²C`; the commonly quoted
`rad < 6x³u` (dropping /g) is enough for the second use but NOT for
`rad·u < const·x²C`, since C=4x^m/g and g is a priori up to 3x+1.
Record's "cheap rad<6x³u closes q=12 skipping mod-4 split" is true
only with /g retained in the first inequality (constant 8, not
architect's 4 — irrelevant). Naive `rad(v/g) ≤ rad(v)/g` is false
(v=24,g=8); the bound survives only via rad B ≤ B carrying /g and
rad A, rad C bounded through divisibility into the undivided forms.
Formalize exactly that; do not state a general rad-div lemma.

### 2.3 Single-K constants recomputed; q=20⇒q=12 — SURVIVES + SIMPLIFICATION
Single-K convention: K_single = K_Jay^q. Architect's chains already use
single-K; recomputed independently:
- Case 1, q=20: `y^(20n−63) < K·x^22`; raise to n, x^n < 2y^(n−1)
  (from x^(m−1) < R_m(x) = R_n(y) < 2y^(n−1), m−1 ≥ n; R_n(y)<2y^(n−1)
  holds for all y≥2, strict, via (y−1)R_n = y^n−1):
  `y^(n(20n−85)+22) < 2^22·K^n`. n=4: **y² < 2^22·K^4** (not K^80 —
  that was Jay's K^q convention; mixing conventions here is the
  easiest way to corrupt the B formula). n≥5: strip y^22, 
  `y^(20n−85) < 32K` (2^22 ≤ 32^n needs n≥5; nth-root step
  `lt_of_pow_lt_pow_left'` name/signature to verify). Both 22s
  (from q+2=22 and from (x^n)^22) must not cancel — architect is right.
- q=20⇒q=12 same-K: TRUE but not free. Proof: cube
  c^20 ≤ K·rad^21 to c^60 ≤ K³rad^63 ≤ K⁵rad^65 = (K·rad^13)^5,
  needs K ≥ 1 (extract from triple 1+1=2: 2^20 ≤ K·2^21 ⇒ K≥1;
  K=0 witness is impossible but must be discharged) and rad ≥ 1,
  then 5th-root. ~20–30 lines of Nat pow manipulation. **But it is
  unnecessary: Case 2 runs at q=20 directly.** With rad·u < 8x²C and
  rad < 6x³u: u^19 < 6·8^20·K·x^43; square with u² > 3x^(m−1)
  (verified: (x−1)u² = 4x^m−(3x+1), m≥6, x≥2):
  `3^19·x^(19m−105) < 36·8^40·K²`, m=6 exponent 9 > 0. Bounds x and m.
  (q=12 version: x^(11m−65), m=6 exponent 1 — sharp as recorded.)
  Recommendation: assembly takes **AbcNat 20 only**, Case 2 at q=20,
  delete the implication lemma from the budget. Constants are uglier;
  nobody cares, B is existential.
- AbcNat 20 is a consequence of standard abc (bridge in abc-nat1,
  log now clean — see §4), so conditioning on it is weaker hypothesis /
  stronger theorem than conditioning on AbcReal. State it that way.

### 2.4 Assembly gaps — NEEDS FIX (owed pieces not in line counts)
The normalized theorem `AbcNat 20 → ∃B, ∀x y m n, 2≤x→2≤y→3≤n→n<m→
repunit x m = repunit y n → x≤B∧y≤B∧m≤B∧n≤B` requires, beyond
Cases 1–2 chains:
(a) **(n,m)=(3,4) and (3,5)**: Case 1 needs n≥4, Case 2 needs m≥6.
(3,5) is chunk1 case35 (checked; statement ∀x y, 2≤x→2≤y→
repunit x 5 = repunit y 3 → x=2∧y=5 — correct orientation).
**(3,4) is on main in desk notation and NOT in scratch**; abc-nat1
imports Mathlib only, so "import" is not an option — reprove the cube
argument in scratch (~50 lines, role-swapped: repunit x 4 = repunit y 3
has no solutions) or the assembly has a hole at m=4 (x unbounded by
the proof as written). Nobody's estimate includes this.
(b) **x<y and monotonicity**: m>n + equality ⇒ x<y (if y≤x then
R_n(y) ≤ R_n(x) < R_m(x), x≥2). Needed for B'=y−x>0 in Case 1 and
y≥3. Strict base-monotonicity of repunit (n≥2) and length-monotonicity
are owed API; abc-nat1 has no repunit definition at all — merge with
chunk1's API (namespace collision check: chunk1 is un-namespaced,
abc-nat1 is GoormaghtighAbc, runge1 GoormaghtighRunge, pell1
GoormaghtighPell; repunit/no_square_between defined in both chunk1
and pell1/runge1 variants).
(c) **B-construction**: from y,n bounded (Case 1) derive m bounded
(2^(m−1) ≤ x^(m−1) < 2y^(n−1), crude explicit B); from x,m bounded
(Case 2) derive y bounded (y² < R_3(y) = R_m(x) ≤ explicit). Plus
max over cases including (3,4)/(3,5) values. Existential-B plumbing
with K-dependence: **quantifier order `AbcNat 20 → ∃B, …` is
load-bearing**; `∃B, AbcNat 20 → …` (B uniform in K) is unprovable
and must not appear. K≥1 extraction (2.3) also owed.
(d) Nat-subtraction exponents: y^(n−3), 20n−85, 11m−65/19m−105 —
destruct n=4 / n≥5 and m≥6 into explicit forms (n=n'+5 etc.) before
exponent arithmetic, or truncated subtraction will eat a check.

### 2.5 Conclusion form: normalized vs all solutions — NEEDS FIX (corollary owed)
As sketched, boundedness is proved only for **normalized** quadruples
(n<m). All-solutions form needs: given lengths m,n ≥ 3, bases ≥2
distinct, equality ⇒ m≠n (m=n ⇒ x=y by strict base monotonicity,
contradicting distinctness; note if distinctness is dropped, m=n,x=y
is an unbounded family — the distinct-bases hypothesis is
load-bearing), then WLOG swap to n<m, bounds symmetric. Lengths
exactly 3 both sides: covered by m=n case. Base equality x=y, m≠n:
impossible by length monotonicity. ~30 lines, but without it the
theorem does not say "finitely many Goormaghtigh solutions" and
Set.Finite corollaries (of quadruples, let alone of values N) are
further plumbing. State the normalized theorem honestly and add the
swap corollary if "finiteness" is claimed. Hypothesis visibility:
final statement must carry `AbcNat 20` as a named hypothesis (not an
axiom, not buried in a section variable that #print axioms would
hide — actually section variables DO show in the statement; axioms
would show in #print axioms; either way, verify by printing the
final statement verbatim in the report).

---

## 3. LE

No Le text obtained (PI round6: bibliography only; my own brief search
found nothing beyond citing papers). Audit of pell1.lean `hle` against
He 2009 Lemma 4 as quoted verbatim by PI: "exceptional solution
(x>y>1, n>3) ⇒ gcd(x,y)>1 and y∤x", exceptional = other than
(5,2,5),(90,2,13), parity-free.
- `hle : ∀x y k, 3≤y → y<x → 2≤k → repunit x 3 = repunit y (2k+1) →
  1<gcd x y ∧ ¬y∣x` is **strictly weaker than Le as quoted**: y≥3
  makes exceptionality automatic; n=2k+1≥5 ⊂ n>3; y<x is He's x>y.
  So conditional closure is NOT weaker than advertised — hle follows
  from Le + unfolding "exceptional", assuming PI's quote and He's
  definition are accurate (Pure to confirm verbatim; the one failure
  mode is if He's equation (3) carries a hidden hypothesis, e.g.
  gcd(x,y)=1 or n prime, that PI's summary dropped).
- Both conjuncts are exactly consumed: Pell dichotomy y∣x (kills
  ¬y∣x) or y∣x+1 (forces gcd=1, kills gcd>1). If Le gave only one
  conjunct, closure fails. This tailoring is why verbatim confirmation
  matters.
- Honesty note: given pell_congruence, `hle` is equivalent to the
  no-solutions conclusion itself (hle⇒False proved; False⇒hle
  vacuous). "Conditional on Le" is meaningful only insofar as hle is
  verbatim-Le-derived; do not quote no_solution_of_le as progress
  beyond "Pell half done, Le half assumed in exactly the needed form".
- Quantifier fit vs leaf R1.H1.R2.H2 (y≥3, y<x, y∣x(x+1), n≥5 odd →
  31∨8191): perfect, and stronger (False conclusion, y∣x(x+1) not
  assumed but derived in dichotomy form; solutions have y=2, excluded).
  Provided leaf variable orientation matches pell1 (x=length-3 base) —
  record says yes; coordinator to eyeball the leaf statement once.
- Le 1999 error: PI's correction stands — error patched by
  Bugeaud–Shorey JRAM 539 (2001) generalized Ramanujan–Nagell, a
  Baker-type paper. If Le 2002a outsources to it (PI's speculative
  architecture, plausible), formalizing Le = formalizing a
  generalized Ramanujan–Nagell special case. **Obtaining the text is
  the gate; until then H1 closure odds stay low (see §5).** Also add
  Le 2002b (Acta Math. Sinica 45, 505–508, Chinese) to sourcing.

---

## 4. PROCESS

- **Check budget: 8 checks for both chunks is unrealistic.** Empirical
  rate this project: runge1 (275 lines) 5 checks, abc-nat1 (184) ≥3,
  pell1 (174) 5. Remaining work: Runge coefficient chunk 250–400 lines
  + m∈{9,11,13} interfaces/checks; ABC triples+chains+assembly
  500–700 lines including §2.4 owed pieces. At the observed rate that
  is 12–18 checks. With 8, expect ONE chunk to land clean and the
  other partial. Decide priority in advance; do not split 4/4 and
  land neither. Sequence decides LAST (add finite checks only after
  coefficient chunk is clean) or every repair check re-pays kernel
  decide (~12 s at [3,512], unmeasured ~60 s at [3,2048], plus import).
- **Record staleness**: research-record says abc-nat1 fix unverified and
  runge1 axioms unprinted; the logs on disk now show BOTH clean
  (0 errors, axioms exactly [propext, Classical.choice, Quot.sound]
  for abcNat_of_abcReal, rad_mul_le, centralBinom_convolution,
  no_solution_m13_of_check; log timestamps after lean timestamps).
  Coordinator: update record, do not spend a check re-verifying.
- **Duplication**: PI §2 stands — Runge {9,11,13} splits H1 (residue
  odd n≥15 with case35/37), closes no leaf, literature-covered
  (Bennett–Garbuz–Marten/Yuan), Lean-new. ABC conditional closes/splits
  nothing; Grantham corrigendum reports external Lean abc verification
  for n≥5, so our differentiator (length 4 and length-3/m≥6 coverage)
  must be foregrounded in the statement or it reads as duplication.
- **Toolchain drift** (scratch v4.37.0-rc1 vs submission v4.33.1-era):
  drift-prone names in play: Ring.choose / descPochhammer API,
  antidiagonal lemmas, Nat.centralBinom API, Nat.primeFactors API,
  lt_of_pow_lt_pow_left', Nat.coprime_div_gcd_div_gcd, pow_le_pow_left₀,
  exists_nat_ge, decide +kernel syntax, maxRecDepth set_option.
  push_neg is already deprecated in scratch (warnings in logs) — fine
  at the older pin, but new code should use `push Not` form only if
  it parses at the submission pin; safest is to avoid both. Reserve
  1 of the 8 checks for a submission-pin port check of whichever
  chunk is submission-bound, or explicitly defer and say so.

---

## 5. Verdicts and odds (dissent explicit)

| Attack | Verdict | Severity |
|---|---|---|
| Runge threshold strictness / equality | survives | — |
| Trichotomy k=2, x=1, x=2 edges | needs fix (carry 2≤k, 2≤x) | medium |
| Uniform ranges [2,128]/[2,512]/[3,2048] completeness | math survives; **assembly breaks** (m13 [3,512] interface ≠ uniform ceiling) | high (planning) |
| discrOdd truncation/sign | survives (cast lemma owed) | low |
| decide +kernel trust | survives (operational risks only) | low |
| Ceiling quantifiers (∃B uniform) | needs fix (per-k form only) | medium |
| ABC coprimality / g definition | survives (use gcd(A',B')) | low |
| Rad bound /g crux | survives if /g retained in statement | medium |
| Single-K constants; q20⇒q12 | survives; **q20 Case 2 makes implication unnecessary** | low (saving) |
| Assembly gaps (3,4) port, swap, B, API merge | needs fix, unbudgeted | high |
| Normalized vs all solutions; hypothesis visibility | needs fix (corollary + verbatim statement) | medium |
| hle vs Le (He Lemma 4) | survives — hle weaker than Le as quoted | low, pending verbatim check |
| hle vs leaf R1.H1.R2.H2 quantifiers | survives | — |
| 8-check budget, two chunks | **breaks** (≈half the empirical need) | high |
| Duplication / desk value | PI assessment stands | medium |

Odds dissent: Runge completeness certified within this session's
shared 8 checks: **45–60%** (PI 65–80% priced on Jay ranges +
benchmarked 512; rises to ~70% if [3,2048] decide is benchmarked
first or explicit-k gap thresholds 64/232/859 are used). ABC assembly
certified within shared budget: **40–55%** (PI 60–75%; §2.4 owed
pieces + volume; ~65% if given a dedicated 8). Both chunks clean in
8 total: **<25%**. H1 closure via Le this sprint: **10–20%**
(PI 20–35%; Bugeaud–Shorey-2001 dependency signal + text not yet
obtained). Full solve <0.1% unchanged. Nothing found that breaks the
mathematics of Jay's Runge or abc arguments; every break above is
statement-form, integration, or budget — which is where this project
actually loses time.
