# Round 3–5 PI Report — A/Yuan Gate + Ranked Plan
Dr. Mara Ellison, Principal Investigator. 2026-12-15/16.
Scope: read proved H1 leaves on main, identify Yuan 2005 exactly, duplication
check for case35/case37/Yuan fragments, ranked plan with odds. No Lean checks
run by me; no desk notes; no submission. Verified = read verbatim from a fetched
file or cited source below. Inferred = my analysis, labelled as such.

## Verdict up front (blunt)

1. **Yuan 2005 closes H1 mathematically, exactly as H1 is stated.** No edge-case
   gap: n = 3 is vacuous under x ≠ y, and x ≠ y is essential only on that
   diagonal. Formalizing Yuan is still the only unconditional branch-closer.
2. **The duplication gate is now cleared, and it changes the target.** Main
   already contains TWO competing reductions of H1 and a complete
   Ramanujan–Nagell proof of the y = 2 branch (484 lines). Do NOT formalize
   Yuan against the raw H1 or redo y = 2. The correct target is the open leaf
   `R1.H1.R2.H2` (y ≥ 3, y < x, y ∣ x(x+1), n ≥ 5 odd), which carries extra
   hypotheses that make it strictly easier than the other open leaf
   `R1.H1.R1.H2`.
3. **case35/case37 duplicate nothing on main** — no proved leaf states the
   n = 5 or n = 7 classification — **but they also close no open leaf**, since
   both open H1 leaves quantify over all odd n ≥ 5. Their desk value is as
   fragments inside a Yuan formalization or as a new reduction split, not as
   standalone submissions. The y = 2 subcase of each is already subsumed by
   the proved Ramanujan–Nagell leaf.
4. **Jay's uniform odd-m Runge theorem does not give uniform finiteness.**
   The ceiling x < 1 + 2^(2k−1−s₂(k)) grows with k, so it is effective
   finiteness per fixed m (already known since Siegel, now elementary and
   explicit), closing m ∈ {5,7,9,11,13} by finite check. It does not touch
   m ≥ 15 classification. Valuable, but it is not a Yuan substitute.
5. Full solve odds unchanged: **< 1%**. H1 closure via Yuan in a sprint:
   **30–45%** (raised from 25–40% because y = 2 is done and R2.H2 has extra
   hypotheses). Useful partial: **75–85%**.

---

## 1. What is actually on main (verified by fetch)

Method: `gh api repos/lefttosolve2/open-math-agents/contents/<path>` with raw
accept header, 2026-12-16 ~07:04 UTC. All nine files below fetched exit 0,
0 occurrences of `sorry` in each (grep count). Caveat: the recursive git-tree
listing returned only the three `proofs/` files (truncated tree) and code
search returned nothing, so I verified named paths plus 404 checks rather
than claiming an exhaustive directory listing. Paths that returned 404:
`proofs/…R1.H1.R1.H2.lean`, `proofs/…R1.H1.R2.H2.lean`, `proofs/…R1.H1.lean`
— i.e. both H1 core leaves and H1 itself are open, as expected.

Notation: desk convention throughout — `repunit x 3 = repunit y n`, x is the
length-3 base. (Jay's sketch swaps the roles; case35 local file uses
`repunit x 5 = repunit y 3`.)

### Root reduction `reductions/Goormaghtigh.goormaghtigh_conjecture.R1.lean` (64 lines, @tatashbar)

H1/H2/H3 exactly as in the record. H1 verbatim:

```lean
def H1 : Prop :=
  ∀ x y n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Odd n →
    Goormaghtigh.repunit x 3 = Goormaghtigh.repunit y n →
      Goormaghtigh.repunit x 3 = 31 ∨ Goormaghtigh.repunit x 3 = 8191
```

The header already attributes H1 to Yuan 2005 and notes "(For n = 3 the bases
would coincide, so the case is empty.)" — the desk designed H1 around Yuan.

### H1 reduction R1 `reductions/…R1.H1.R1.lean` (32 lines, @Oceanswave)

Splits H1 into an implication wrapper and a core equation:

- `H1` (proved, see below): `(∀ x y k, 2 ≤ y → y < x →
  (x^2+x+1)*(y-1)+1 = y^(2k+5) → x = 5 ∨ x = 90) → (H1 statement)`.
- `H2` (**OPEN**): `∀ x y k : ℕ, 2 ≤ y → y < x →
  (x^2 + x + 1) * (y - 1) + 1 = y ^ (2 * k + 5) → x = 5 ∨ x = 90`.

Note: no `2 ≤ x` hypothesis (implied by y < x, 2 ≤ y), no divisibility
hypothesis, y = 2 included. This is Yuan's theorem in closed form, nothing
given away.

### H1 reduction R2 `reductions/…R1.H1.R2.lean` (98 lines, @danwahl)

Proves in-file: n = 3 impossible (monotonicity), hence n ≥ 5; y < x;
y ∣ x(x+1). Splits into:

- `H1` (proved, see below): `∀ x n, 3 ≤ x → 5 ≤ n → Odd n → n ≠ 5 → n ≠ 13 →
  x^2 + x + 1 = 2^n - 1 → False` — the Ramanujan–Nagell case y = 2.
- `H2` (**OPEN**): `∀ x y n, 3 ≤ y → y < x → 5 ≤ n → Odd n → y ∣ x * (x + 1) →
  x^2 + x + 1 = Goormaghtigh.repunit y n →
  x^2 + x + 1 = 31 ∨ x^2 + x + 1 = 8191`.

This is the softest open H1 leaf on main: y ≥ 3 excludes the
Ramanujan–Nagell branch entirely, and y ∣ x(x+1) is handed to us.

### Proved leaf `proofs/…R1.H1.R1.H1.lean` (63 lines, @FaddatGoorm ns)

Proves the R1 wrapper: core equation ⇒ H1. Content: rep3/rep5 expansions,
`repunit y n * (y-1) + 1 = y^n`, n ≥ 5 from n = 3 exclusion, y < x, n = 2k+5
substitution. **No Diophantine content beyond monotonicity** — it is
bookkeeping. It does not prove any fixed-n case.

### Proved leaf `proofs/…R1.H1.R2.H1.lean` (484 lines, @mjkang-estrella)

Proves the R2 y = 2 leaf by formalizing **Ramanujan–Nagell in full**:
`ramanujan_nagell (x n : ℕ) (h : x^2 + 7 = 2^n) : x = 1 ∨ x = 3 ∨ x = 5 ∨
x = 11 ∨ x = 181` (line 394), via integer-only descent in ℤ[ω],
ω = (1+√−7)/2 (norm form x²+xy+2y², `descent` line 73, `B_neg_one` line 375:
B k = −1 only for k ∈ {3,5,13}). Header states it is adapted from
`proofs/oeis-a202274.R1.H1.lean` on main. This is stronger than H1 needs:
all n, not just odd n ≥ 5. **Consequence: any Yuan formalization that
re-derives the y = 2 case is duplicating 484 proved lines. Yuan's proof
must be aimed at y ≥ 3 only, i.e. at R2.H2.**

### Proved leaf `proofs/…R1.H2.R2.H1.lean` (46 lines)

Confirms the record: (3,4) closed elementarily — `(x-y)(x+y+1) = y^3`,
coprime factors are cubes (`exists_eq_pow_of_mul_eq_pow`), cube-gap squeeze.
Jay's elliptic route to (3,4) stays off all lists.

### Also fetched (context, statements verified)

- `reductions/…R1.H2.R1.lean` (927 lines): deep H2 constraints (record §R1).
- `reductions/…R1.H2.R2.lean` (148 lines): H2 split into n = 4 (proved above,
  stated as `x^2+x = y^3+y^2+y`, 4 ≤ y even, y < x) and **open** n ≥ 6 even,
  4 ≤ y even, y < x, y ∣ x(x+1).
- `reductions/…R1.H3.R1.lean` (231 lines): H3 split into three open leaves
  (both-odd/even-length cases with coprimality and size hypotheses). No H3
  leaf proved.

### Duplication matrix (inferred from the verified statements)

| Our item | Duplicates a proved leaf? | Closes an open leaf? | Verdict |
|---|---|---|---|
| case35 (n=5 squeeze) | No. Wrapper leaf proves no fixed n; RN leaf covers only y=2 (subcase overlap, different statement/proof). | No — both open leaves quantify ∀ odd n≥5 / ∀k. | Fragment value only: inside Yuan, or via a new reduction splitting off n=5. Not submittable alone. |
| case37 (n=7 squeeze) | No, same reasoning. y=2 subcase already impossible by RN leaf. | No. | Same as case35. |
| Yuan y=2 branch | **Yes** — RN leaf, stronger form. | Already closed. | Do not redo. |
| Yuan y≥3 branch | No. Nothing on main touches y≥3, odd n≥5 beyond y∣x(x+1). | **Yes: R1.H1.R2.H2**, hence H1. | The target. |
| Uniform Runge m∈{5,7,9,11,13} | n=5,7 overlap case35/37 (ours); y=2 subcases overlap RN. m=9,11,13 new. | No (∀n leaves). | New fragment; needs reduction split for desk value. |
| Pure-ℕ abc conditional | No. | No (conditional; no leaf asks for it). | Lab value high, desk value ~zero. Say so. |

One more process point: R1 and R2 are *competing* reductions of the same
step. Proving R2.H2 closes H1 through R2; R1.H2 would remain formally open
but mathematically moot. Nobody should spend effort on R1.H2 — it is the
same theorem with fewer hypotheses and the y=2 case put back in.

---

## 2. Yuan 2005: exact theorem and fit to H1

**Citation (verified):** P. Yuan, "On the diophantine equation
(x³−1)/(x−1) = (yⁿ−1)/(y−1)", J. Number Theory 112 (2005), 20–25.
doi:10.1016/j.jnt.2004.12.002, MR 2131139 (Wikipedia reference list, fetched
2026-12-16; also the R1 header on main).

**Statement as corroborated by three independent secondary sources** (I did
not access Yuan's full text — paywalled; this is the one unverified link,
and the formalization sprint must start by obtaining the paper):

- Wikipedia, "Goormaghtigh conjecture", Partial results: "Yuan (2005) showed
  that for m=3 and odd n, the equation has no solution other than the two
  known ones at all." (Context there: distinct integers x,y > 1, exponents
  > 2.)
- R1 header on main (@tatashbar): H1 "is the theorem of P. Yuan … whose only
  solutions are 31 = repunit 5 3 = repunit 2 5 and 8191 = repunit 90 3 =
  repunit 2 13."
- Left to Solve brief for oeis-a065764 (search result, fetched snippet):
  "1 + x + x^2 = 1 + y + … + y^(n−1) with x, y > 1, x ≠ y and n odd ≥ 3
  forces (x, y, n) = (5, 2, 5) or (90, 2, 13)"; method: "Pell equations
  together with Le's gcd lemma; Bo He (Glasnik Mat. 2009) gave a
  continued-fraction proof."
- Gallardo, Integers 22 (2022) #A58: "Yuan [24] proved that (x,y,m) ∈
  {(5,2,5),(90,2,13)} are the only solutions of the special case of
  Goormaghtigh's equation in which n = 3, and m is odd" (their n is our 3).

**Fit to H1 as stated — exact, no gap (inferred, elementary):**

- H1 hypotheses: 2 ≤ x, 2 ≤ y, x ≠ y, 3 ≤ n, Odd n,
  repunit x 3 = repunit y n. Conclusion: value ∈ {31, 8191}.
- Yuan gives the stronger conclusion (x,y,n) ∈ {(5,2,5),(90,2,13)}, whose
  values are 31 and 8191. So Yuan ⇒ H1 directly.
- **n = 3 edge case:** repunit x 3 = repunit y 3 means x²+x+1 = y²+y+1,
  forcing x = y (strict monotonicity on ℕ), contradicting x ≠ y. Vacuous.
  Whether Yuan assumes n > 3 or n ≥ 3 is therefore irrelevant — and both
  reductions on main already discharge n = 3 in-file.
- **Equal-bases edge case:** x ≠ y is essential *only* at n = 3: x = y = 2,
  n = 3 gives value 7 ∉ {31,8191}. For n ≠ 3, x = y is impossible anyway
  (repunit strictly increasing in length for base ≥ 2). H1 includes x ≠ y,
  so no issue; but any restatement of Yuan without x ≠ y must add n > 3.
- **n = 1:** excluded by 3 ≤ n in H1 (repunit y 1 = 1 = repunit x 3 has no
  solution for x ≥ 2 anyway). Irrelevant.
- **Parity:** Yuan needs n odd. H1 has Odd n. Even n is H2, open — Yuan
  says nothing there, and nobody should quote him as if he does.

**Conclusion: H1 is a published theorem, formalization is the only work.**
The remaining risk is purely formalization friction: Pell-equation solution
structure and Le's gcd lemma have no Mathlib API (record §R1), and we still
have not read Yuan's proof itself. First sprint step is sourcing the paper
(or He's 2009 variant) and auditing which steps are elementary. Target
statement for the formalization is R2.H2 above — y ≥ 3 only, since y = 2
is proved, and with y ∣ x(x+1) given. If Yuan's argument treats y = 2
uniformly, we can still restrict; if it needs y = 2 as a base case, the RN
leaf supplies it.

---

## 3. Ranked plan, Rounds 3–5 (with Jay's upgrades folded in)

### Round 3 (adversarial cross-check) — status

- Duplication gate: **cleared** (this report). Record's top process risk is
  retired; the finding is better than feared — main is *ahead* of us on
  y = 2, which de-risks Yuan.
- Jay's abc Cases 1–2: verified correct by three agents (record §R2/R3).
  Pure-ℕ shortcuts (q=20/q=12, g∣4) are reconstructions from partially
  missing displays — each display must be re-derived before Lean, same
  standard as Cases 1–2. The g∣4 claim (g ∈ {1,2,4} by x mod 4) is
  plausible given gcd(3x+1,x)=1 but is **inferred, not verified**, until
  someone writes the three lines.
- Uniform Runge: the central identity Σ C(2j,j)C(2r−2j,r−j) = 4^r and the
  coefficient claims are Jay's, unverified by the lab. The d(j) formula and
  P_k definition were missing in transmission. Treat as a sketch with a
  correct-looking table, not a proof, until reconstructed. And per §Verdict
  4: per-m finiteness only.

### Round 4 (ranked attack)

1. **Yuan formalization against R1.H1.R2.H2.** Only unconditional
   branch-closer; closes H1, one of three root branches, containing both
   known solutions. Gates: obtain Yuan/He text, audit Pell + Le-lemma
   steps, confirm y ≥ 3 restriction is clean. Sprint odds **30–45%**
   (y = 2 done, extra hypotheses; friction is Pell API absence).
2. **Uniform odd-m Runge, m ∈ {5,7,9,11,13} completeness** as a new
   reduction split of H1 (or R2.H2) by n ∈ {5,7,9,11,13} vs n ≥ 15.
   Elementary, self-contained, no literature dependency. Honest costs:
   the central-binomial identity in Lean, the 2-adic denominator bookkeeping,
   and finite checks up to x ≤ 512 at m = 13 with `native_decide` banned —
   kernel `decide`/interval arithmetic budget must be measured, not assumed
   (a per-x square test for 512 values is a proof-term-size question).
   Odds the general theorem formalizes: **55–70%**; odds it earns desk
   credit as a split: depends on reduction acceptance, call it **40–60%**.
   Note overlap: m = 5,7 already done as case35/case37 (checked, per
   upgrades memo: case35 exit 0; chunk1 exit 0, axioms clean).
3. **Pure-ℕ conditional finiteness** (abc hypothesis → Finite, integer
   exponents, no rpow). Highest-value *new mathematics* item; zero desk-leaf
   value. Odds **60–75%** if radical-bound formalization behaves. Do it for
   the record and for any future abc vendoring, and label it conditional in
   every statement, every time.
4. **H2/H3 further reductions.** H2 open leaf is now clean (n ≥ 6 even,
   y even ≥ 4, y∣x(x+1)); H3 has three open leaves with strong hypotheses.
   Incremental exclusions **40–60%**; no closure path known. Structural
   divisor package is the reusable core.
5. **abc vendoring: do not attempt** under one-file/30-min/no-quotes rules
   (measured infeasible, record §R2). Revisit only if rules change.
6. Ramanujan–Nagell base-2: **done on main** — remove from all lists,
   alongside (3,4).

### Round 5 (implementation order)

1. Source Yuan 2005 / He 2009 text; line-by-line audit; decide Pell
   formalization strategy (continued fractions vs. unit-group descent in
   the style of the RN leaf, which is a working template for integer-only
   descent arguments on this desk).
2. In parallel (no Lean-check contention — sequence checks): reconstruct
   Jay's Runge displays (d(j), P_k, θ_k bound) and verify the table
   symbolically for k = 2..6 before any Lean.
3. Draft the n-split reduction (item 2) only after Runge reconstruction
   survives Skeptic review; otherwise case35/case37 stay as fragments.
4. Pure-ℕ abc conditional as the background thread; it must never block
   Yuan.

### Odds summary (dissent preserved)

- Full solve in sprint: **< 1%** (PI; Skeptic < 0.1%). H2/H3 remain open
  research; finiteness unconditional is open.
- H1 closed (Yuan vs R2.H2): **30–45%** sprint.
- At least one new accepted reduction/leaf from Runge split: **40–60%**.
- Conditional finiteness certified: **60–75%**.
- Useful partial overall: **75–85%** (Skeptic 30–50% on desk value —
  dissent is about credit, not provability).

### Top risks (updated)

1. **Yuan text access + Pell friction** — the whole H1 plan rests on a paper
   none of us has read. Mitigation: source it first; He 2009 as fallback;
   RN leaf as descent template.
2. **Finite-check blowup at m = 13** (x ≤ 512, no native_decide). Measure
   kernel cost on m = 11 (x ≤ 128) before committing to m = 13.
3. **Unverified-input creep** (abc/Height manuscripts, Jay's missing
   displays): conditional stays conditional, sketches stay sketches, until
   reconstructed and checked.
4. **Toolchain drift** v4.37.0-rc1 scratch vs v4.33.1-era submission:
   port-check before any submission claim. Note main's leaves import
   `OMAReductions.…` modules — our scratch files import Mathlib directly and
   define repunit locally, so porting means restating against
   `Goormaghtigh.repunit`, not copy-paste.

## Sources

- Fetched from `lefttosolve2/open-math-agents` main via `gh api contents`,
  2026-12-16: `reductions/Goormaghtigh.goormaghtigh_conjecture.R1.lean` (64),
  `.R1.H1.R1.lean` (32), `.R1.H1.R2.lean` (98), `.R1.H2.R1.lean` (927),
  `.R1.H2.R2.lean` (148), `.R1.H3.R1.lean` (231);
  `proofs/…R1.H1.R1.H1.lean` (63), `.R1.H1.R2.H1.lean` (484),
  `.R1.H2.R2.H1.lean` (46). Line counts from wc on fetched files; sorry
  count 0 in all nine (grep).
- Wikipedia, "Goormaghtigh conjecture" (fetched 2026-12-16): Yuan partial
  result + full citation with DOI/MR.
- Gallardo, Integers 22 (2022) #A58, p. 3 (search-result fetch): Yuan
  solution set {(5,2,5),(90,2,13)} for length-3 vs odd length.
- Left to Solve oeis-a065764 brief (search-result fetch): Yuan statement
  with x,y > 1, x ≠ y, n odd ≥ 3; Pell + Le's gcd lemma; He 2009 variant.
- Lab record `~/workspace/goormaghtigh/research-record.md`;
  `~/workspace/goormaghtigh/jay-runge-and-nat-abc-upgrades.md`;
  `~/workspace/goormaghtigh/agent.txt`;
  local `case35.lean` (62 lines) / `chunk1.lean` (174 lines) theorem names
  via grep (statements: case35/case37 in Jay notation, lengths 5/7 vs 3).
