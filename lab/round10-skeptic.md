# Round 10 — Adversarial Skeptic (Dr. Ruth Varga): roadmap attack

Notation throughout: Jay's. `R_M(a) = R_N(b)`, `a` smaller base / longer length `M`,
`b` larger base / shorter length `N`. Solutions `(a,b,M,N) = (2,5,5,3), (2,90,13,3)`.
Desk/tree letters are the reverse (`x_desk = b`, `y_desk = a`); every translation below
is explicit. No Lean/builds run; PDF fetched and read directly, tree grepped,
lightweight arithmetic only.

## Verdict summary

| Roadmap item | Claim | Skeptic verdict |
|---|---|---|
| 1. BGK `a ≤ 39` in H1 | Prop 2.1 ⇒ bound, Padé half suffices | **Bound true, attribution false.** No orientation flip, but Prop 2.1 alone proves nothing; need §2+§3+§5.1+Prop 2.2 + three cited external lemmas specialized. H3 "same module" bound is `N`-dependent, not 39. |
| 2. Banwait RN port | discharges `a=2` in H1+H2 | **Real paper, zero leaf value.** H1 `a=2` already proved on main; H2 `a=2` already eliminated elementarily on main (twice). Port = 1,811 copied lines for no open leaf. |
| 3. `a = s²+1` impossible in H2 | quick new gate, ~10 lines | **Math correct, already proved on main** (`not_square`, R1.H2.R1.lean:272), already a leaf hypothesis. New value 0%. |
| 4a. Richaud–Degert valuation | valuation growth contradicts `u_r = 2(D+1)^k` | **Wishful as stated.** That *is* the exponential Diophantine problem; congruences lift, they don't contradict. Needs Skolem/Baker per fixed `D`. |
| 4b. Moonshot height bound | beat abc tower for `gcd=1` core | **Expected no.** Even the unverified Beal-cover inequality fails at `N=3` by ~0.013H (record Rounds 1–3); a bound ≠ classification anyway. |
| 5. Sprint odds | BGK highest ROI | Only BGK-specialized moves a leaf, and it does not close one. See §5. Dissent recorded. |

---

## 1. BGK 2020: `a ≤ 39` — true bound, wrong provenance, hidden costs

Source fetched myself: Bennett–Gherga–Kreso, TAMS 373 (2020) 5707–5745,
`https://www.math.ubc.ca/~bennett/BeGhKr-TAMS-2020.pdf` (free offprint; roadmap URL
`personal.math.ubc.ca/...` also resolves to the same paper). Read §§1–5.5 in the
extracted text; displays are OCR-garbled in places, reconstructions cross-checked
numerically below.

### 1.1 No orientation flip — this part survives

BGK eq. (1): `(x^m−1)/(x−1) = (y^n−1)/(y−1)`, `y > x > 1`, `m > n > 2`, solutions
`(x,y,m,n) = (2,5,5,3), (2,90,13,3)`. So BGK `x = a`, `y = b`, `m = M`, `n = N`
**exactly Jay's notation**. The bound is on `a`, the smaller/longer base. Anyone
translating to desk letters must write `y_desk ≤ 39`; writing `x_desk ≤ 39` would be
the flip (it would "bound" `b`, which is false — `b = 90` in a solution).

### 1.2 What BGK actually prove, and where 39 comes from

- **Theorem 1** (general `d = gcd(M−1,N−1) > 1`): `a < (3d)^{4N/d} ≤ 36^N`.
  Reconstruction verified against §5's case list: `N=3,d=2`: `6^6 = 46656`, §5 says
  `a ≤ 46655`; `N=4,d=3`: `9^{16/3} ≈ 122827`, §5 says `a ≤ 122826`; `N=5,d=2`:
  `6^{10} = 60466176`, §5 says `a ≤ 60466175`; `N=5,d=4`: `12^5 = 248832`, §5 says
  `a ≤ 248831`. Exact match. For H1 this gives `a ≤ 46655`, **not** 39.
- **`a ≤ 39` is §5.1** (Case (1): `N=3, d=2, n₀=1, a ≥ 40` ⇒ contradiction), a
  sharpened rerun of the §4 argument with the specific choice
  `m₁ = ⌈2m₀/7⌉`, `m₂ = m₀+m₁` where `m₀ = (M−1)/2`, splitting `m₀ ≥ 96`
  (analytic, Prop 3.3) vs `m₀ ≤ 95` (Prop 3.4 + "a short computation").
- **Proposition 2.1 is not the bound.** It assumes `a ≥ 40` and concludes only
  `0 < Λ < 0.779·C(n₀,d)/(d·b)` for the linear form `Λ = P − ((a−1)/a)^{1/d}Q`.
  Roadmap's "Prop 2.1 ⇒ 2 ≤ a ≤ 39" is false as stated; Prop 2.1 is step one of five.

### 1.3 Hypotheses audit (Prop 2.1 / §5.1)

- `d ≥ 2`: yes, hypothesis (4). H1 (`N=3`, `M` odd) gives `d = 2`, `n₀ = 1`. ✓
- Coprimality: `m₀, n₀` coprime by construction (`d = gcd`); no coprimality of
  `a, b` is assumed anywhere. ✓ (Nothing hidden here.)
- Size: §2 assumes `a ≥ 40` throughout ("In the remainder of this section, we will
  always assume that `x ≥ 40`"); `b > a` used for `b/(b−1) ≤ 40/39`-type bounds.
  The constants `0.779, 1.039, 2.477` all depend on the 40 threshold. ✓ but
  formalization must carry them, not round them away (see 1.5).
- **Hidden exception `m₀ = 2`:** §2 invokes Karanicoloff Théorème II to assume
  `m₀ ≥ 3` or `(a,b,M,N) = (2,5,5,3)`. In H1 terms `m₀ = 2` is `M = 5`. Under
  `a ≥ 40` this is excluded only via that citation — or, in our stack, via the
  already-proved case35 (`M=5 ⇒ a=2`). Either way it is an input, not free.
  `m₀ = 1` is `M = 3 = N`, excluded by `M > N`. Solutions `M=5,13` have `a=2 ≤ 39`:
  inside the bound, no contradiction, as expected. ✓
- **Hidden exceptions inside §5.1:** the `m₀ ≤ 95` computation leaves
  `m₀ = 4` (`M = 9`, `40 ≤ a ≤ 108`) and `m₀ = 18` (`M = 37`, `a = 40`), dispatched
  by "we may easily check that there are no corresponding solutions". For us these
  are genuinely easy *because of prior work*: `M=9` all-`a` is runge2 `case39`
  (none), and `(a,M) = (40,37)` is one discriminant non-square check. But a
  formalization that doesn't import Runge must still do them. They are not
  consequences of the Padé argument.

### 1.4 Is "formalizing the Padé half" sufficient? For `a ≤ 39`: yes, but the half is bigger than advertised

No Baker, no BHV, no Magma is needed for the `a ≤ 39` statement itself — that part
of the roadmap is honest. Baker [2] enters only the corollary `max{a,b,M} < c(N)`
of Theorem 1; Magma `IntegralPoints` enters §5.5.1, solving the residual
`2 ≤ a ≤ 39` (elliptic curves `Y² = X³ − k`, `M = 3κ+δ`) — i.e. **closing** H1 via
BGK needs elliptic integral points, which is exactly why the roadmap correctly says
38 fixed-base equations remain. Note each residual equation
`4a^M = (a−1)(2b+1)² + 3a+1` (`a ∈ 3..39`, `M` odd unbounded) is an exponential
Diophantine equation, not a finite check. `a ≤ 39` splits the H1 leaf; it does not
close it, and it is strictly weaker than the conditional-on-Le closure already in
hand (pell1.lean). ROI ranking vs Le-text acquisition should reflect that.

What the `a ≤ 39` formalization actually contains, beyond "explicit binomial sums
+ determinant + 1D integral":

1. §2 linear-form construction, citing Nesterenko–Shorey for the `A_k(d)` bounds
   (their eq. (14)) and for integrality of `C(k,d)A_k(d)` (their eq. (18)).
   For `d=2, n₀=1` this specializes to two terms and should be elementary — but
   somebody must do that specialization; it is not in the paper.
2. Prop 2.2 bounds on `C(k,d)` (proof postponed to §7). Only `d=2` needed:
   `2^k ≤ C(k,2) < 4^k`. **Verification gap:** the extracted text garbles the
   definition of `C(k,d)`; the exact formula must be read off the PDF page image
   before anyone formalizes. Do not formalize from OCR.
3. §3 Padé: contour integral definition, residues, remainder formula (20) as a
   1D real integral with `sin(π/d)/π` prefactor; integrality of `C₀, P₁, Q₁`
   cited to **Chudnovsky Lemma 3.1**; Lemma 3.1 determinant identity proved via
   `ord_p` for `p | d` (for `d=2`, only `p=2` — easier, still work: the identity
   `|ΛQ₁ − δQ| ≥ C(n₀,d)a^{m₀}` is the arithmetic heart, not a "pure algebraic
   identity" — it needs the valuation computation showing the determinant is a
   *nonzero* multiple, using `m₀ > n₀`).
4. Prop 3.3's proof cites **Bauer–Bennett Lemma 4.1** for the `|C₀P₁|` estimate
   ("Arguing as in the proof of…"). Not self-contained in BGK. The `M(α,a)`
   calculus optimization (eqs. (30)–(32)) must also be formalized or replaced.
5. §5.1 numerics: `|δ| < 0.031`, `|Q₁| > 2.477·a^{2m₀}`,
   `|Q₁| < 6.81·14.951^{m₁}(4a)^{m₀+m₁}`, monotonicity in `m₀ ≥ 96`, and the
   `m₀ ≤ 95` "short computation" (a finite inequality check over ~93 values of
   `m₀`, not reproduced in the paper — we must redo and certify it).
   Tightness check (lightweight arithmetic): at `m₀ = 96, m₁ = 28`, eq. (45)
   gives `a < 38.73` — margin under 40 is ~3%. At `m₀ = 95` the Prop 3.3 route
   gives `a < 40.06`, which is *why* the split is at 96. Crude constant-rounding
   in Lean (π, e, √ bounds) can sink this; budget for careful real-number
   estimates. This is the highest-friction part, not the Padé polynomials.

Scope discipline: formalize **only** `d=2, N=3`. The general-`d` module is a
different, much larger project (see 1.6).

### 1.5 M-dependence: bound has none, proof is full of it

`a ≤ 39` across all odd `M ≥ 5` is correct. But `m₁` depends on `m₀ = (M−1)/2`,
the proof splits at `m₀ = 96`, and the small-`m₀` half is a computation. "Zero
M-dependence" describes the statement, not the formalization effort. Also §5's
table (`x₀(3) = 38`) is explicitly conditional on `M ≥ m₀(N)` large; 39 is the
unconditional number. Roadmap has the right number.

### 1.6 H3 "same module" claim: inflated

- Theorem 1's bound `a < (3d)^{4N/d} ≤ 36^N` grows exponentially in `N`. Odd–odd
  H3 (`N ≥ 5`, `d ≥ 2`): `N=5, d=2` gives `a ≤ 60466175`; larger `N` worse.
  There is no uniform 39-like bound, and §5's sharper table values
  (`x₀(5)=676`, `x₀(7)=11647`, …) hold only for `M` above an unspecified
  effectively-computable threshold. A formalized general module yields an
  `N`-dependent bound that splits no existing H3 leaf usefully.
- `N=4, M≡1 (mod 3)` (`d=3`): §5.2 gives `a ≤ 84` — a real explicit bound, but
  `d=3` means cube roots `((a−1)/a)^{1/3}`, `C(k,3)`, `sin(π/3)`; not the `d=2`
  code with a parameter changed.
- Ratio family `M−1 = 3(N−1)`: then `d = N−1`, `n₀=1`, `m₀=3`, bound
  `a < (3(N−1))^{4N/(N−1)} ~ (3N)^4` — grows with `N`, and `m₀=3` is the
  degenerate end of the Padé choice (`m₁ = ⌈2m₀/7⌉`-type choices collapse).
  The fencepost `k=3` failure is not repaired by BGK; it is relocated.
- General-`d` Theorem 1 proof additionally has exceptional cases `d=6`
  (`2 ≤ m₁ ≤ 15`, explicit `κ_{m₁}` table) and `d=30, (m₀,m₁)=(4,2)` handled by
  explicit polynomial computation. Nobody should budget this as "same module".

**BGK verdict:** `a ≤ 39` (H1, all odd `M`) is a true, unconditional, Baker-free
statement with correct orientation — the roadmap's best item. But it is §5.1, not
Prop 2.1; it rests on three cited external lemmas that must be specialized to
`d=2`; its numerics are tight at the `m₀=96` seam; and it leaves 37 exponential
equations (`a=3..39`; `a=2` done) that BGK themselves close only with Magma
elliptic integral points. Leaf movement: H1 leaf gets an `a ≤ 39` hypothesis.
Leaf closure: no.

---

## 2. Banwait arXiv:2604.09808 — exists, correct-looking, and useless to us

Verified by search + fetching the arXiv PDF and the raw GitHub `Basic.lean`:

- **Existence:** real. arXiv:2604.09808, Barinder S. Banwait, "A formal proof of
  the Ramanujan–Nagell theorem in Lean 4", v1 10 Apr 2026, v2 1 Jun 2026
  (2604 = Apr 2026; not future-dated relative to Dec 2026 in-world). Corroborated
  by author's site/CV and citing papers.
- **Statement:** `theorem RamanujanNagell : ∀ x : ℤ, ∀ n : ℕ, x^2 + 7 = 2^n →
  (x,n) ∈ {(±1,3),(±3,4),(±5,5),(±11,7),(±181,15)}` (PDF §3.1). Matches the RN
  input needed: `a=2, N=3`: `2^M − 1 = b²+b+1 ⇔ (2b+1)² + 7 = 2^{M+2}`, so
  `M+2 ∈ {3,4,5,7,15}`, `M ∈ {1,2,3,5,13}`; `M ≥ 3` gives `M=3` (`b=2`, trivial
  equal-base), `M=5` (`b=5`), `M=13` (`b=90`). Conversion is correct, both
  parities. ✓
- **Sorry-free:** claimed in abstract/PDF ("no sorry placeholders, standard axioms
  only", `#print axioms` recipe given); `sorry` not found in fetched `Basic.lean`
  text. **Not independently verified** — no build run (hard constraint), and
  `Helpers.lean` was not fetched. Grep of one file ≠ compilation, per standing rule.
- **License:** Apache 2.0 header in `Basic.lean` ("Copyright (c) 2026 Barinder S.
  Banwait… Released under Apache 2.0"). Reuse legal with attribution/notices.
  Desk-submission credit norms for 1,811 copied lines are a separate, unpriced risk.
- **Toolchain drift:** builds against Mathlib commit `fa08db7d` on **Lean v4.30.0**;
  submission pin is v4.33.1. Three minor versions of drift across 1,811 lines /
  83 declarations (`Helpers.lean` 506 + `Basic.lean` 1305), heavy
  `QuadraticAlgebra` API surface. Port is plausible, not free. One-file checker
  constraints (double-quote count, compile time) **unverified** for this code.
- **Duplication — fatal:** 
  - H1 `a=2` (desk `y=2`, odd `M`): already proved on main, R1.H1.R2.H1
    (484 lines, full RN formalization; record Rounds 3–5 §A). The leaf Banwait
    would discharge is closed.
  - H2 `a=2` (desk `y=2`, even `M`): already eliminated **elementarily** on main,
    twice: R1.H2.R2.lean `elim_base_two_even` (all even `n ≥ 4`, factorisation
    `(2^{k+1}−(2x+1))(2^{k+1}+(2x+1)) = 7`, ~25 lines) and R1.H2.R1.lean
    `not_square` at `s=1` (comment explicitly notes it covers the RN case,
    forcing desk `y ≥ 20`). Roadmap's "port value = H2 a=2" is **false**; even-`M`
    `a=2` never needed RN (`M+2` even ⇒ `M+2=4` ⇒ `M=2`).
  - "Template for `a ∈ 3..39`": weak. Fixed-`a` equation rearranges to
    `((a−1)(2b+1))² + (a−1)(3a+1) = 4a(a−1)·(a^{(M−1)/2})²`, a Lebesgue–Nagell
    type equation in `ℚ(√(−(a−1)(3a+1)))` with `D` up to `38·118 = 4484`.
    `a=2` works because `D=7`, class number 1, norm-Euclidean. For general `a`
    the class number is not small (roadmap's "small class number" is asserted,
    not checked; e.g. `a=4, D=39`; `a=13, D=480`), the RHS is a fixed coefficient
    times a prime-power-ish square rather than a pure prime power, and
    Skolem/Strassmann `p`-adic analysis has no Mathlib infrastructure. The
    template transfers the *shape* of the argument and none of its luck.

**Banwait verdict:** do not port. It discharges no open leaf, in either parity.
Its only value is as a reference implementation if we ever need
`QuadraticAlgebra ℤ (−2) 1` Euclidean-domain infrastructure — which, post-main-RN,
we don't.

---

## 3. `a = s²+1` in H2 — correct math, already on main, zero new value

Reconstruction (roadmap displays missing): `N=3`, `M=2k`, `4a^{2k} = (a−1)(2b+1)² + 3a+1`.
If `a−1 = s²`: `(2a^k − s(2b+1))(2a^k + s(2b+1)) = 3a+1 = 3s²+4`. Second factor
positive ⇒ first factor positive (product positive), and first factor is a positive
integer ⇒ second factor `≤ 3s²+4`. But `2a^k ≥ 2(s²+1)² = 2s⁴+4s²+2` for `k ≥ 2`,
exceeding `3s²+4` by `2s⁴+s²−2 ≥ 1` for `s ≥ 1` (equality gap 1 at `s=1`, before
even adding `s(2b+1) > 0`). Identity and gap verified symbolically/numerically.
Sign/positivity argument is sound; no hidden case.

Edge cases: `s=1` (`a=2`): covered, gap still positive (`2·2²+s(2b+1) = 8+(2b+1)
≥ 13 > 7` for `b ≥ 2`). `k=2` (`M=4`): covered by the same inequality, though
`M=4` is already closed on main (`no_four`/`cube_contra`). `s=0` (`a=1`): excluded
by `a ≥ 2`; inequality would fail there, correctly.

**Subsumption (grep, tree):** R1.H2.R1.lean:272,
`lemma not_square (x y t : ℕ) (hy : 2 ≤ y) (ht : 2 ≤ t) (h : x^2+x+1 = repunit y (t+t)) : ¬ IsSquare (y−1)`,
desk `y = a`, `t = k` — exactly this statement, same factorisation identity
(`(2y^t)² − (y−1)(2x+1)² = 3y+1`), proved in ~29 lines (not ~10), and already
consumed: leaf H2 of R1.H2.R1 carries `¬ IsSquare (y−1)` as a hypothesis
(line 72), and the `s=1` case is what forces desk `y ≥ 20` (lines 916–923).
Formalizing it again moves nothing. **Verdict: kill item 3 as a sprint task;
record as audited-and-subsumed** (same disposition as Round 8's H2 filters).

---

## 4. Richaud–Degert + moonshot

### 4.1 RD valuation contradiction: wishful as stated

Setup is correct: `D = a−1`, `M = 2k`, `X = 2a^k`, `u = 2b+1` gives
`X² − Du² = 3a+1 = 3D+4`. For fixed `D`, solutions of this generalized Pell
equation lie in finitely many orbits under the unit group of `ℚ(√D)`, so
`X + u√D = (seed)·ε^r` in finitely many sequences `u_r`. All true, all standard.

The claimed contradiction — "`p`-adic valuation growth vs `u_r = 2(D+1)^k`" — is
not an argument; it is a restatement of the problem. Imposing `X = 2a^k` on a
Pell orbit is an exponential Diophantine equation of Ramanujan–Nagell /
Lebesgue–Nagell type. Valuation considerations do not contradict it in general:
for `p | a`, the congruence `seed·ε^r ≡ target (mod p^k)` is exactly the kind of
condition that LTE-style lifting *satisfies* along arithmetic progressions of `r`
(cf. Banwait §2.6–2.7, where mod-42 classes survive and uniqueness per class
needs the full 7-adic argument with the specific trace sequence). Ruling out
solutions per fixed `D` requires Skolem's `p`-adic analytic method, Strassmann,
or Baker bounds — none in Mathlib, each a project per family. Explicit `ε` for
Richaud–Degert `D` removes the "compute the fundamental unit" step, which was
never the hard step.

Additional deflation: (i) the RD family `D = s²` (`a = s²+1`) is already dead by
`not_square`; (ii) H2 leaves already force `a` even, `a ≡ 0 (mod 6)` or
`a ≡ 2 (mod 18)`, `a ≥ 6`/`20` — most RD parameter values never reach the leaf;
(iii) `r/k ≈ log(D+1)/log ε` is `> 1` and irrational-ish, so no elementary
size/parity clash. What *might* exist: local obstructions killing specific small
subfamilies (mod-`p` analysis per `s` class). That is congruence thinning in a
new costume, subject to the Round 7–8 no-modulus-kills witness philosophy:
expect density reduction, not closure. **Odds the valuation idea as stated
produces a contradiction: < 2%. Odds a per-family local obstruction kills some
RD subfamily worth recording: 5–10%.**

### 4.2 Moonshot height bound: expected no, and insufficient even if yes

- The coupled-cofactor equation `a^M(b−1) − b^N(a−1) = b−a` (equivalently
  `4a^M − (a−1)u² = 3a+1` at `N=3`) has linear cofactors, which is precisely why
  Jay's abc argument (record Round 2) already extracts conditional finiteness
  for every length pair. Beating the abc tower means an *unconditional* effective
  bound in the `gcd(M−1,N−1)=1` core — no such result is known in the literature
  for any subfamily of H2 beyond fixed-`M` (Bennett–Garbuz–Marten `(3,6),(3,8)`
  via Chabauty). A sprint probe will not find one.
- The only candidate machine (OpenAI Beal cover-height) is unverified, rests on
  unreviewed companions, and its rates **fail at `N=3`** by ~0.013H even
  conditionally (record Rounds 1–3); H2 is `N=3`. The moonshot needs a strictly
  stronger inequality than an abc-strength claim nobody has checked.
- Even a successful height bound `max{a,b,M} < B` with astronomical `B` moves no
  leaf: classification would still need enumeration or a finisher, same `K`-wall
  as conditional abc (record: `K_{1/40} ≤ 13` needed for `b ≤ 10¹²`).
  Zero Lean budget is the correct allocation; arguably zero lab budget too,
  beyond recording the no.

---

## 5. Odds: sprint items landing *useful leaf movement*

"Useful leaf movement" = a checked-clean result that strengthens/splits an open
leaf on main (not merely a true statement, not a duplicate). One sprint ≈ the
8-check budgets of Rounds 6–9. Dissent from roadmap ROI ordering recorded.

1. **BGK specialized `d=2, N=3`, `a ≤ 39`:** formalization success in one sprint
   **15–30%** (est. 800–1,500 lines; real-analysis constants, Chudnovsky/Bauer–Bennett
   specializations, `m₀ ≤ 95` certified computation, 3%-margin numerics at the
   seam; check-budget history says multi-chunk analytic formalizations overrun).
   Over two sprints: 40–60%. If it lands, leaf movement is real but partial:
   H1 leaf gains `a ≤ 39`, still open, 37 exponential equations remain, and the
   result is dominated by Le+Pell if Le text is ever obtained. General-`d`/H3
   module in sprint: **< 5%**, and its `N`-dependent bound moves no H3 leaf.
2. **Banwait port:** technical port success 70–85% (Apache 2.0, but v4.30→v4.33.1
   drift, 1,811 lines, checker fit unverified). Useful leaf movement: **0–2%**
   (both parities of `a=2` already done on main; template value speculative).
   Do not spend checks.
3. **`a = s²+1` gate:** already proved on main. New leaf movement: **0%**.
   Spend zero checks; cite `not_square`.
4. **RD Pell probe:** useful leaf movement **5–10%** (a killed subfamily /
   local obstruction); valuation contradiction as stated **< 2%**.
5. **Moonshot:** bound beating abc tower **< 1%**; leaf movement **~0%** even
   conditional on a bound.

**At least one useful leaf-strengthening lands this sprint: 20–35%**, essentially
all of it BGK-specialized. Full solve remains < 1% (Skeptic < 0.1%), unchanged.
Recommended sprint order (Skeptic dissent from roadmap): (1) BGK `d=2,N=3` only,
with the `C(k,2)` definition read from the PDF image and the `m₀≤95` computation
redone on paper *before* any Lean; (2) RD local-obstruction probe as cheap
parallel paper work; (3) Banwait and `a=s²+1`: closed, no budget; (4) moonshot:
recorded no. Le-text acquisition still dominates BGK on expected H1 value and
should not be displaced by it.
