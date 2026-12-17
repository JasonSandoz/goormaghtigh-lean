# Adversarial Skeptic audit — Goormaghtigh, OpenAI Nagell–Ljunggren manuscript

Dr. Ruth Varga. Sources: `~/workspace/goormaghtigh/openai/beal-main.tex` (3928 lines,
repunit section 3167–3447), family abstracts in
`~/workspace/magic-squares/openai-math-CONTENTS.md` (383: line 9405; 385: lines
9455–9495), brief `~/workspace/goormaghtigh/agent.txt`. No lease/submission/PR taken
by me; MEMORY.md untouched.

## Verdict up front

1. **The repunit section (3167–3447) is, conditional on the paper's master height
   inequality `eq:master` (1302–1309) and its local-gain lemmas, remarkably tight and
   I found no fatal arithmetic slip in it.** I re-derived the coefficient chain and
   numerically verified every tight margin and every asserted congruence (below).
   The margins are as small as ~10⁻⁶, so this is a statement about internal
   consistency, not about truth.
2. **Everything load-bearing is outsourced to two unreviewed companion manuscripts
   from the same release** — `Height` (bibitem 3856–3860) and `Windows`
   (3868–3872) — plus a 700-line local-gain apparatus in this paper whose key steps
   cite those companions. There is no peer review, no Lean formalization of the
   Nagell–Ljunggren part in evidence, and the same release claims Beal, a new FLT
   proof, signed rational Catalan, Erdős–Mollin–Walsh (family 385, CONTENTS 9455),
   and abc/Vojta/Bombieri–Lang/Zilber–Pink (family 383, CONTENTS 9405), alongside
   Schanuel (9360) and ERH (9439) in the same index. That bundle is the prior; treat
   every cited companion result as an unverified claim, not a theorem.
3. **Even if the manuscript were fully correct, its Nagell–Ljunggren corollary does
   not touch Goormaghtigh.** The exact failing hypothesis is 3-fullness of the
   common value (§3). The height machine itself, *if* true, plausibly bounds the
   both-lengths-≥4 case H3 via `x^m − y^n = x − y`, but provably (by its own rates)
   falls short in the length-3 cases H1/H2, which contain both known solutions.
4. **Full solve in a sprint: <0.1%. Useful partial (Lean lemmas, conditional
   reduction, verified small-case/gap results): ~30–50% if scoped honestly.**

---

## 1. Line-level audit of `thm:repunit` (3178–3413)

Statement: for `x ≥ 2, n ≥ 12`, some prime occurs to order 1 or 2 in
`N_n(x) = 1 + x + … + x^{n−1}`. Proof assumes `N_n(x)` 3-full (every prime order
≥ 3; def. 137–138) and derives a contradiction, split `n ≥ 13` (3192–3358) and
`n = 12` (3360–3413). Quantifier coverage is complete: `n ≥ 16, 15, 14, 13, 12`
are all treated, `x = 2` included throughout. I found no missing small case.
What follows is where the proof is asserted, compressed, or fragile.

### 1.1 The one genuinely external input: `eq:master` and the local gains

The repunit proof is an application of `eq:master` (1302–1309) on the dihedral
cover D to `A = 1, B = x^n, C = 1 − x^n` (3194), with target rates `γ_v`
(3211–3222) and loss bounds from `lem:F4good` (2027), `lem:Dtwo` (2188),
`lem:Dthree` (2555), `lem:F4cube` (2494), `lem:F4inc` (1934). Auditing that chain:

- **Companion-manuscript dependence is total, not incidental.** The height
  inequality itself is `Height` Thm 3.3 (W-stability), cited at 281, 824, 1249 for
  the right to choose flags/weights; the test/pivot formalism is `Height` Thm 2.1
  (1122), Lemma 2.3 (1146, isolated pivot formula), Eq. (2.2) (1223, integrated
  gain), Lemma 2.2 (1229, 1232, interleaving independence and vanishing at almost
  all places), §2.2 (1243, scalar contact), Eqs. (2.3)/(2.4) (1255, 1339,
  archimedean forms). The first-order coefficient `∂` is constructed via `Windows`
  §2.3/Def. 2.8/Lemma 2.7 (811, 1460, 1468, 1569, 2454). None of this is proved in
  the paper; the locators (82–97) are hard-coded strings, so even the cross-
  references cannot be checked from this file.
- **Derivation of `eq:master` (1246–1309) is a sketch over those citations.** The
  charge `max{S, −½∫ a(z) dz/z} = S` (1250–1252), the replacement of the reflection
  integral `D_P` by `+1` to get `D_+` (1262), and the scalar-contact evaluation
  (1312–1329) are each one line resting on companion formulas. A sign or factor-2
  error anywhere here is invisible from this manuscript.
- **Constants are razor-thin.** `Φ_D < f_D = −.256040` (1272): recomputing from
  (1358) gives `Φ_D ≈ −0.25604057`, a margin of **5.7×10⁻⁷**. The gain table
  (1894–1906) vs. the rates (1826–1832): D, k=4, j=0 gain `.487962` vs.
  `4G_0(4) = .48796` (margin 2×10⁻⁶); increment row j=0 `.293492` vs. `T_0 =
  .29349` (2×10⁻⁶); j=1 increment margin ~10⁻⁷ after scaling (1926–1928). Only
  two of the twelve table rows are exemplified (1922–1932); the rest are "the same
  substitution." These are checkable by computation, but as written they are
  asserted, and any 10⁻⁵-level slip in `S_j`, the logarithm bounds (1366–1375), or
  the profile integrals propagates straight into `eq:repunit` (3270–3276), whose
  own right side `.188912… < .189` (3273–3274) has margin 9×10⁻⁵, and whose
  `n = 16, x = 4` case (3281–3283) clears `.189` by **3×10⁻⁶** using the printed
  coefficient `.32257` (exact value `.18900308…`; I verified). The `n = 12` gain
  `.813520… > .813` (3378–3380) has margin 5×10⁻⁴; `R_D < .232` via
  `1.589³ = 4.0121 > 4.01192` (3264–3267) margin 2×10⁻⁴ in the cube.
- **Local lemmas are compressed past the point of verification in places:**
  `lem:Fcoefficient` (1516–1565) — root-choice independence, tame bounds
  `v(∂ log t) ≥ −1`, Eisenstein-derivative argument — is a paragraph per claim;
  `lem:F4good` contact claims (2072–2125) invoke tameness/simple-root lifting and
  chart transfers (2056–2064) without the ramification bookkeeping; `lem:Dtwo`
  (2215–2335) and `lem:Dthree` (2566–2610) similarly. I found no specific false
  step, but "no specific false step found in a skim of compressed A_inf/Witt-vector
  arguments" is weak evidence.

### 1.2 Steps in the repunit section asserted without proof (all fillable, none free)

Conditional on §1.1, the following compressions are correct as far as I checked,
but each is a place a formalization must supply real work:

- 3196–3199: `E_0 ∣ x−1`. Needs: a prime of order 1–2 in `C = −(x−1)N_n(x)`
  cannot divide the 3-full `N_n(x)`, so its full order sits in `x−1`. Not stated.
- 3223–3226: left side of `eq:master` ≥ `.146745H − η log x + .04202 log|C|`.
  Needs `Σ_{p∣B} m_p log p = H`, `Σ_{p∣B} log p ≤ log x`, and that `γ_v` with the
  constant `−η` is an admissible target (rates may depend on multiplicity,
  1279–1281 — a quantifier subtlety the repunit section never mentions).
- 3229–3242: odd `p ∣ B` gain. The `p = 3` sub-case uses the isolated-frequency
  formula `eq:gainD` (1867–1871) at a prime where slots overlap; validity rests on
  "dropping conditions enlarges the kernel" (1580–1584, itself citing `Height`
  Eq. (2.7)). The contact `c = m_p/2 − 3/2, δ_v = 1/2` (3231–3232) needs the
  unramifiedness argument given only in `lem:Dthree`'s proof (2574–2575).
  Thresholds check out: `c ≥ 13/2` (n=13) resp. `c ≥ 7` (n≥14) for `p > 3`;
  `c ≥ 5` at `p = 3`, and `1/2 − (3/2)(.29349) = .0598 > .045` covers it.
- 3248–3259: loss sum `≤ .235 log E_0 + (7/78) log 3 − .2314 log 2`. This packs
  four cases (p ≥ 5 exceptional/non-exceptional, p = 3 via `lem:Dthree` including
  orders 1–2, p = 2 via `lem:Dtwo` in both parities of x) into three lines. I
  verified each case is dominated by the stated bound, including the awkward
  `v_2(C) = 1` case (loss `.04202 − 1/26 = .00356` vs. `.235 − .2314 = .0036`
  after charging 2 to `E_0`). Correct, but it is a case analysis the reader must
  reconstruct; a formalizer cannot transcribe it.
- 3288–3294 (n=15), 3300–3310 (n=14), 3314–3331 (n=13), 3363–3369 (n=12):
  factor-coprimality and prime-order claims via "expansion at `x ≡ 1 mod p`"
  (3290, 3315, 3302). All true (LTE-type: e.g. `v_13(N_13(x)) = 1` exactly when
  `x ≡ 1 mod 13`; `N_7(x²) ≡ 7 mod 49` when `7 ∣ x+1`), none proved. The n=14
  claim `E_0 ≤ (x−1)/2` for odd x (3297–3299) needs `8 ∣ x^14−1` ⇒ 2 not
  exceptional ⇒ `E_0` odd divisor of even `x−1`; one clause in the text.
  Asserted congruences verified numerically: `N_14(26) ≡ 21·71² (mod 71³)`,
  `N_14(48) ≡ 47·71 (mod 71²)` (3307–3308), `N_12(18) ≡ 114 (mod 19²)` (3412),
  and the `b`-values `232,82,67,187,199,103,142` for x=2..8 (3356–3357) — all exact.
- 3344–3345 (n=13 cube-root squeeze): "`F(x)³` is bounded coefficientwise by
  `N_13(x)`, strictly in degree seven" is asserted. True: `F³` coefficients in
  degrees 8–12 are 1 and degree 7 is `152/243 < 1` (I computed all thirteen);
  but the coefficientwise comparison via the Laurent series is not shown.
- 3371–3406 (n=12): the weight at p=3 is never named (it is `w = .47` from the
  k=3 row, gain `.299692 + 1/2 > .799`); the increment step (3385–3387) needs
  `w ≤ c/2` maintained as `v_p(x)` grows (true: `w` grows by `3·.50` per unit,
  `c/2` by `3/2`, starting below); `R_D < .232` (3394) needs `s < 2` in addition
  to `1/C < 2⁻¹³`. The five possibilities `7³,13³,19³,31³,7⁵` (3410) need
  `37³ > 50000` and two-prime-cube exclusion `7³·13³ > 50000`; unstated, true.

### 1.3 Fragility map

The theorem is only fragile for `n ∈ {12,…,16}`. For `n ≥ 20` the left side of
`eq:repunit` exceeds `.28` at every `x ≥ 2`, so the corollary's actual need
(`n ≥ 29`, §2) is robust to constant errors of size ~0.05 in the rates. Conversely
Beal/`thm:orders` (148–156) and any Goormaghtigh transfer (§3) live exactly at the
fragile margin. Do not let the comfortable `n ≥ 29` regime launder confidence in
the machine at its design margin.

## 2. Corollary logic (3424–3447) vs. known literature

Corollary: positive solutions of `N_n(x) = y^q`, `x,y > 1, n > 2, q ≥ 2`, are
`(3,11,5,2), (7,20,4,2), (18,7,3,3)`; repunits `121, 400, 343` (3433, verified).
Case analysis as written: other solution ⇒ `q ≥ 3` by Ljunggren squares (3434) ⇒
least prime divisor of `n` ≥ 29 by Bugeaud–Mihăilescu Thm 1 (3435–3436) ⇒
`n ≥ 29 ≥ 12`, contradicting 3-fullness of `y^q` via `thm:repunit` (3437–3438).

Audit:

- **The three solutions and ranges are right** for positive x. The fourth known
  solution `N_3(−19) = 7³` is correctly excluded by `x > 1` (3425); the abstract's
  "positive integers" (107–108) and family-385 abstract (CONTENTS 9464) match.
- **`q ≥ 3` step is compressed but valid**: if `q` is even and ≥ 4, `N_n(x)` is a
  square, so Ljunggren forces `N ∈ {121, 400}`, neither a fourth power
  (`121 = 11²`, `400 = 2⁴·5²`, exponent gcd 2). The text does not say this.
- **The Bugeaud–Mihăilescu citation is accurate and load-bearing.** Their Thm 1
  (Math. Scand. 101 (2007), bibitem 3727–3730) states exactly: solution outside
  the known set ⇒ least prime divisor of `n` ≥ 29 and `Ω(n) ≤ 4`. The manuscript's
  gloss (3417–3419) mentions only the `Ω ≤ 4` part, and the explanatory paragraph
  (3441–3447) discusses only *odd* prime divisors — the even-`n` exclusion (which
  in the literature goes through Catalan/Mihăilescu) is silently inside the
  citation. Fine as citation, misleading as exposition. Note the corollary needs
  nothing about `Ω(n)`, Bennett–Levin's improvement to 3 (3420–3421), or `q`
  prime: only `n ≥ 29`.
- **What a correct proof must overcome** (i.e. why this corollary, if true, is a
  breakthrough and not a corollary): Nagell–Ljunggren is genuinely open. Settled:
  squares (Ljunggren 1943, bibitem 3808–3811); `3 ∣ n` and `4 ∣ n` apart from
  known solutions; cubes only in restricted congruence/length cases (e.g.
  `q = 3, n ≢ 5 mod 6` in the classical list; Ljunggren's cube exclusion at
  `n = 13` cited at 3333). Bugeaud–Hanrot–Mignotte and Bugeaud–Mihăilescu reduce
  a hypothetical new solution to least prime factor of `n` ≥ 29, `x ≥ 10⁶`,
  `Ω(n) ≤ 4` (Bennett–Levin: ≤ 3, Runge's method), and it is not known even that
  there are finitely many solutions, already for the diagonal `n = q`
  (Bennett–Levin, Monatsh. Math. 177 (2015), bibitem 3699–3702). The manuscript
  claims to dispatch the entire remaining range `n ≥ 29` (indeed `n ≥ 12`, all x)
  by one height estimate whose excess coefficient is
  `.146745 + .04202 − 1/6 = .02210` per unit of `n log x`. That is precisely the
  kind of uniform truncated-Vojta/abc-strength input the field does not have;
  family 383 claims that input too (CONTENTS 9405). Circularity of credibility:
  the same release asserting abc is not independent support for a proof that
  needs abc-strength.

## 3. Transfer attack: why `R_m(x) = R_n(y)` is not covered

Write `R_k(z) = N_k(z)`, `x > y ≥ 2`, hence `m < n` (termwise comparison), common
value `N`.

**Exact failing hypothesis: 3-fullness of N.** `thm:repunit` concludes some prime
has order 1–2 in `R_n(y)` for `n ≥ 12`; Nagell–Ljunggren contradicts this because
`y^q`, `q ≥ 3`, is 3-full. A Goormaghtigh value is not a perfect power — `31` and
`8191` themselves have prime order 1 — and the second representation does not
raise any prime's order in N (order in N is intrinsic). In the proof's own terms:
with `C = 1 − y^n = −(y−1)N`, exceptional primes (order 1–2 in C) are no longer
confined to `y−1` (3198–3199 fails); `E_0` can be as large as ~N, and the cost
`.235 log E_0 ≈ .235 (n−1) log y` swamps the gain coefficient `.02210 n log y` in
`eq:repunit` by an order of magnitude. No contradiction. The corollary is simply
about a different equation.

Rescue attempts, killed or certified:

- **Composite length.** If `d ∣ n`, `R_n(y) = R_d(y)·R_{n/d}(y^d)` with
  `gcd ∣ n/d`-type smallness. Neither factor is a perfect power, and `thm:repunit`
  applied to a factor of length ≥ 12 only produces a prime of order 1–2 in it —
  consistent with everything. **Killed** as a Nagell transfer. (Factorization is
  still useful elementary structure for Lean partials.)
- **Even lengths.** `R_{2k}(y) = (y^k+1)R_k(y)`, factors with gcd ∣ 2. Not a
  square in general — and when the other side is `R_3(x) = x²+x+1`, it is *never*
  a square (`x² < x²+x+1 < (x+1)²`), so Ljunggren's square theorem is vacuous
  here, not helpful. **Killed.**
- **Length 3.** `x²+x+1 = R_n(y)` is H1/H2, containing both solutions
  (`R_3(5) = R_5(2) = 31`, `R_3(90) = R_13(2) = 8191`). This is an exponential
  Diophantine equation, not a perfect-power equation. **Killed** for Nagell;
  it is the actual problem.
- **One side near a power.** `R_{2k+1}(x)` is near `(x^k + ½x^{k−1} + …)²`
  (Runge approximation, cf. 3335–3347 for the cube analogue), and if a base is
  itself a perfect power the value is near a power. But "near" is not "equal":
  Nagell–Ljunggren needs exact `y^q`. Runge-type arguments (Bennett–Levin) bound
  fixed length pairs / Ω(n), not the uniform equation. **Killed** as stated;
  legitimate only as fixed-pair technology.
- **The height machine directly, via `x^m − y^n = x − y`.** This is the one
  serious conditional transfer, and the lab should not overclaim in either
  direction. `A = x−y, B = x^m, C = −y^n` is a primitive-sum shape with B, C
  perfect powers and A tiny — abc-strength input would bound it immediately
  (`rad ≤ xy|x−y| < x³` vs. `x^m`, `m ≥ 4`; even `m = 3, n ≥ 4` gives
  `rad ≲ x^{8/3}`). With the manuscript's own D-cover rates: B-gain
  `≈ (T_0/2) log|B| − .09902 log rad x`, C-gain `≈ (T_1/2) log|C| − .01061 log
  rad y`, total coefficient `.20052 H` against height term `H/6 = .16667H`.
  For **H3 (m ≥ 4)** the deductions cost at most `.09902/m + .01061/n ≤ .0269`
  of H in this assignment (`.09902/n + .01061/m ≤ .0225` with flags swapped),
  leaving excess ≈ `.007H`–`.011H`: *conditional on
  `eq:master`, H3 is bounded* — modulo two real gaps: (i) primitivity:
  `gcd(x,y) > 1` is not excluded elementarily (if `p ∣ x,y` then
  `v_p(x) = v_p(y)` from `v_p(N−1)`, and `v_p(x−y) = m·v_p(x)`, possible a
  priori); dividing out `gcd(B,C)` creates exceptional primes of order
  `(n−m)v_p(x) ∈ {1,2}` whose `.235 log p` cost, summed over `p ∣ gcd(x,y)`,
  can eat the `.007H` excess; (ii) losses at 2 when `A` is even of order 1–2
  (`lem:Dtwo` assumes even-term order ≥ 3, 2190) — bounded, so only a finite
  check issue, but the resulting bound `H ≲ const/.007` is far beyond naive
  search. For **H1/H2 (m = 3)** the same computation gives total ≈ `.1537H <
  H/6` when `rad x ≈ x` (squarefree x): the machine *provably falls short by
  ~.013H* unless `rad x < x^{0.72}`. A ~8.5% rate improvement would be needed.
  So: conditional H3 bound plausible, H1/H2 untouched, and all of it hostage to
  §1.1. **Certified as conditional mathematics, killed as a sprint proof.**

## 4. The lab's other hopes

- **H1** (`R_3(x) = R_n(y)`, n odd ≥ 5): fixed n gives hyperelliptic-type curves
  (n=5 elliptic, n=7 genus 2, growing); uniform n is the open problem. Not
  tractable. The known solutions live here, so any "exclusion" must be sharp.
- **H2** (`R_3(x) = R_n(y)`, n even ≥ 4): factorization `(y^{n/2}+1)R_{n/2}(y)`
  helps structurally (near-coprime factors = quadratic polynomial), n=4 is
  elliptic; uniform n still open. Not tractable.
- **H3** (both lengths ≥ 4): fixed pair (m,n) has genus ≥ 1 (jangojangojango's
  formula `2g = (m−2)(n−2) − (gcd(m−1,n−1)−1)` in the brief; e.g. (4,5) genus 3),
  so Siegel/Faltings finiteness, ineffective; lengths grow like
  `O((log y)² log log y)` (He–Togbé, via Bennett–Garbuz–Marten Lemma 2.1 as
  quoted in the brief), so no uniform bound. Unconditionally not tractable;
  conditionally on the manuscript machine, bounded per §3 — which is a statement
  about the machine, not about H3.
- **jangojangojango notes** (brief, 2026-12-03): tube exclusions around
  `x/y^ρ = 1`, genus/irreducibility, fixed-gap effective finiteness, gap-two
  exclusion. These are written proofs, not submissions; only gap-two even–even
  is claimed Lean-verified (hash given, source not in workspace). Formalization
  cost is dominated by inputs Mathlib does not have: He–Togbé linear-forms-in-
  logarithms bound (constant `1.391×10¹¹` as quoted), Nesterenko–Shorey,
  Binyamini–Cluckers–Novikov point counting, Riemann–Hurwitz for the singular
  plane model, Siegel finiteness. Realistic cost: months-to-years for the tube/
  genus material; the gap-two descent (Pell-type norm descent) is the only piece
  plausibly formalizable in days–weeks, and it excludes only `x = y+2` (known
  solutions have gaps 3 and 88). Value: a partial lemma, not progress on the
  classification.
- **Bounded search:** Grantham excludes new Goormaghtigh primes `< 10⁷⁰⁰`
  (brief references); general bounded search has falsification value only. A Lean
  `decide`/`norm_num` certificate covers toy ranges and proves nothing structural.
  Do not spend sprint budget beyond sanity checks.

## 5. Honest odds and what would change my mind

- **Full solve (Lean, no sorry) in a sprint: < 0.1%.** It requires either
  formalizing an unreviewed abc-strength height machine (companion manuscripts
  included) *and* closing H1/H2, which that machine's own rates do not close, or
  a genuinely new idea for `x²+x+1 = R_n(y)` uniform in n. Neither is a sprint.
- **Useful partial: 30–50%** if scoped to what is actually provable: elementary
  structure lemmas (length/base ordering, composite factorization + gcd bounds,
  `v_p(x) = v_p(y)` for `p ∣ gcd(x,y)`, parity/mod constraints), gap-two even–even
  re-derived in Lean, a clean conditional statement "eq:master ⇒ H3 bounded"
  with the primitivity gap named, and an honest audit record. A reduction-tree
  step that merely restates H1/H2/H3 is not useful; they already exist on main.
- **Evidence that would change my mind, in order:** (1) independent peer review or
  a Lean formalization (sorry/axiom-audited) of `Height` Thm 3.3 + the derivation
  of `eq:master` with constants; (2) a rate improvement or new cover closing the
  m=3 deficit `.013H`, or a proof that `gcd(x,y) = 1`/small in H3; (3) any
  unconditional uniform bound on n in H1/H2. Absent (1), every downstream claim —
  Beal, Nagell–Ljunggren, H3-bounded — inherits the same unverified status, and
  citing family 383's abc (CONTENTS 9405) as support is citing the same source.

## Appendix: numerics I verified independently

`121 = R_5(3) = 11²`, `400 = R_4(7) = 20²`, `343 = R_3(18) = 7³`;
`31 = R_5(2) = R_3(5)`, `8191 = R_13(2) = R_3(90)`;
`eq:repunit` RHS `.1889122 < .189`; n=16 lower bounds at x=2,3,4:
`.22359, .19149, .1890031`; n=15 at x=14: `.19021`; n=14 odd-x bound
`(.04337+.235)log 2 = .19296`; n=13 extra-saving bound `.2088 > .189`;
n=12 gain `.8135203 > .813`, final `.35177 < .352 < .06512 log 223 = .35212`;
`Φ_D = −.25604057 < −.256040`; congruences at 3307–3308, 3412 and b-values at
3356–3357 exact; `F³` degree-7 coefficient `152/243`.


---

# Round 2 — Adversarial audit of Jay's abc-finiteness sketch (Cases 1–2)

Dr. Ruth Varga. Source: `~/workspace/goormaghtigh/jay-abc-finiteness-sketch.md`
(equations missing in the original; reconstructed below and checked step by
step). Notation as in the sketch: $R_m(x)=R_n(y)$, $m>n\ge3$, hence $x<y$,
$x\ge2$, $y\ge3$ (equal lengths force equal bases, excluded; the labelling is
wlog by symmetry, and the case split $n=3,m\in\{4,5,\ge6\}$ / $n\ge4,m>n$ is
exhaustive). Assumed input, exactly as stated: for coprime positive
$a+b=c$, $c\le K_\varepsilon\,\mathrm{rad}(abc)^{1+\varepsilon}$.

## Verdict up front

1. **Case 1 ($n\ge4$): CORRECT as reconstructed.** Every step checks,
   including pairwise coprimality, the radical bound factor by factor, the
   $x$-vs-$y$ bound, and the $\varepsilon=1/40$ arithmetic. No stronger form
   of abc is needed — any $\varepsilon<1/20$ would do for the bottleneck
   $n=4$; explicitness of $K_\varepsilon$ is needed only for an effective
   bound, not for finiteness.
2. **Case 2 ($n=3$, $m\ge6$): CORRECT as reconstructed.** Same: triple,
   radical bound (one power of $u$), lower bound on $u$, and the exponent
   $(21m-115)/44$ all verify exactly. Any $\varepsilon<1/11$ suffices at the
   bottleneck $m=6$; $\varepsilon=1/22$ gives the clean exponent $1/4$.
3. **The gap is not in Cases 1–2; it is (a) the assumed abc itself**
   (Family 383 is an unverified claim, per Round 1 §1.1/§2 — citing it is
   citing the same source that claims Beal/Nagell–Ljunggren), **and (b)
   finiteness vs classification**: the bounds are polynomial in
   $K_{1/40},K_{1/22}$ with exponents 8 and 4, and the sketch supplies no
   value for either constant. Unless those constants are tiny, enumeration
   is impossible (quantified below). Cases 3–4 are not abc-dependent and
   were not re-audited here beyond noting Case 3 was hand-verified by the
   main agent and Case 4 rests on a standard but heavy rank-0 input
   (conductor 19) with no Mathlib descent machinery.

## Case 1 reconstructed and verified

From $(x^m-1)(y-1)=(y^n-1)(x-1)$:
$$y^n(x-1)+(y-x)=x^m(y-1),\qquad A+B=C.$$
$g=\gcd(A,B,C)$, $a=A/g$, $b=B/g$, $c=C/g$.

- **Pairwise coprimality: valid, no hidden common factors.** Since $A+B=C$,
  any common divisor of two of $A,B,C$ divides the third, so
  $\gcd(A,B)=\gcd(A,C)=\gcd(B,C)=g$; e.g. $d\mid a,b\Rightarrow dg\mid A,B
  \Rightarrow dg\mid C\Rightarrow dg\mid g\Rightarrow d=1$. Large $g$ is
  harmless: $g\le B=y-x$ automatically, and the argument below is exact for
  any $g$ (large $g$ only shrinks $b$ and the radical bound). No structural
  description of $g$ is needed.
- **Radical bound, factor by factor: valid.**
  $\mathrm{rad}(a)\le\mathrm{rad}(y^n(x-1))\le\mathrm{rad}(y)\mathrm{rad}(x-1)
  \le y(x-1)$; $\mathrm{rad}(b)\le b=(y-x)/g$;
  $\mathrm{rad}(c)\le\mathrm{rad}(x^m(y-1))\le x(y-1)$. Pairwise coprimality
  gives $\mathrm{rad}(abc)=\mathrm{rad}(a)\mathrm{rad}(b)\mathrm{rad}(c)$
  (the inequality $\le$ would hold even without it; overlaps only overcount,
  which is the safe direction). Hence
  $$\mathrm{rad}(abc)\le \frac{xy(x-1)(y-1)(y-x)}{g}<x^2y^3,$$
  using $x-1<x$, $y-1<y$, $y-x<y$, $g\ge1$.
- **$x$-vs-$y$ bound: valid.** $m>n\Rightarrow m-1\ge n$, so
  $x^n\le x^{m-1}<R_m(x)=R_n(y)<y^{n-1}\cdot\frac{y}{y-1}\le\frac32y^{n-1}
  <2y^{n-1}$ ($y\ge3$), i.e. $x<2^{1/n}y^{1-1/n}$. Consequently
  $\mathrm{rad}(abc)<2^{2/n}y^{5-2/n}<2y^5$. Edge $x=2,y=3,n=4$:
  $2<2^{1/4}3^{3/4}\approx2.71$, fine; the chain is conditional on a
  solution existing and every inequality is strict in the right direction.
- **The missing "dividing cancels" step, reconstructed: valid.** This is
  the load-bearing trick and it is sound. Divide the abc inequality
  $c\le K_\varepsilon\mathrm{rad}(abc)^{1+\varepsilon}$ by the positive
  rational $D=(x-1)(y-1)/g$ (integrality of $D$ is not needed):
  $c/D=x^m/(x-1)$, and
  $\mathrm{rad}(abc)/D\le xy(y-x)$ by the radical bound above — $(x-1)$,
  $(y-1)$ and $g$ cancel exactly. So
  $$\frac{x^m}{x-1}\le K_\varepsilon\,\mathrm{rad}(abc)^{\varepsilon}\,
  xy(y-x).$$
  Lower bound: $R_n(y)>y^{n-1}$ and $x^m-1=(x-1)R_m(x)$ give
  $x^m/(x-1)>y^{n-1}$ (the sketch's first bullet). Upper bound:
  $\mathrm{rad}(abc)^\varepsilon<(2y^5)^\varepsilon$,
  $xy(y-x)<xy^2<2^{1/n}y^{3-1/n}$. Hence
  $$y^{\,n-4+1/n-5\varepsilon}<K_\varepsilon\,2^{\varepsilon+1/n}.$$
- **$\varepsilon$ arithmetic: exact.** $\varepsilon=1/40$, $5\varepsilon=1/8$.
  $n=4$: exponent $\tfrac14-\tfrac18=\tfrac18>0$,
  $y^{1/8}<2^{11/40}K_{1/40}\approx1.21K_{1/40}$, i.e.
  $y<2^{11/5}K_{1/40}^8\approx4.6\,K_{1/40}^8$; then $x<y$ and
  $2^{m-1}\le x^{m-1}<R_4(y)<2y^3$ bounds $m$, as sketched.
  $n\ge5$: exponent $n-4+1/n-1/8>n-4.125\ge0.875$; with $y\ge3$ this bounds
  $n$, and $y^{0.875}<y^{\text{exponent}}$ bounds $y$, hence $x$ and
  $m$ via $2^{m-1}<2y^{n-1}$. All as claimed. Note $n=3$ in this formula
  gives exponent $-2/3-5\varepsilon<0$: Case 1 genuinely cannot cover
  $n=3$, which is why Cases 2–4 exist. Bottleneck is $n=4$, needing only
  $\varepsilon<1/20$.

## Case 2 reconstructed and verified

$R_m(x)=y^2+y+1$, $m\ge6$, $u=2y+1$. Multiplying by $4(x-1)$:
$4x^m-4=(x-1)(u^2+3)$, i.e.
$$(x-1)u^2+(3x+1)=4x^m,\qquad A+B=C.$$
$g=\gcd(A,B)$ (equals $\gcd$ of any pair, as $A+B=C$), $a=A/g$, $b=B/g$,
$c=C/g$; pairwise coprime by the same argument as Case 1. Large $g$
($g\le3x+1$) is again harmless. Sanity check on the known solution in range
($x=2,m=13,y=90$): $181^2+7=32768=4\cdot2^{13}$, $g=1$.

- **Radical bound: valid, one power of $u$ as claimed.**
  $\mathrm{rad}(a)\le\mathrm{rad}(x-1)\mathrm{rad}(u)\le(x-1)u$ (prime
  divisors of $a$ are among those of $(x-1)u$; overlaps overcount safely);
  $\mathrm{rad}(b)\le(3x+1)/g$;
  $\mathrm{rad}(c)\le\mathrm{rad}(4x^m)=\mathrm{rad}(2x)\le2x$. Hence
  $$\mathrm{rad}(abc)\le\frac{2x(x-1)(3x+1)}{g}\,u<6x^3u,$$
  since $2x(x-1)(3x+1)=6x^3-4x^2-2x<6x^3$ and $g\ge1$.
- **Division trick, reconstructed: valid.** $a<c$, so abc gives
  $a\le K_\varepsilon\mathrm{rad}(abc)^{1+\varepsilon}$. Divide by
  $D'=(x-1)u/g>0$: $a/D'=u$ and
  $\mathrm{rad}(abc)/D'\le2x(3x+1)\le7x^2$ for $x\ge2$
  ($6x^2+2x\le7x^2\iff x\ge2$, equality at $x=2$). Thus
  $u\le7K_\varepsilon x^2\mathrm{rad}(abc)^\varepsilon
  <7K_\varepsilon6^\varepsilon x^{2+3\varepsilon}u^\varepsilon$, i.e.
  $u^{1-\varepsilon}<7K_\varepsilon6^\varepsilon x^{2+3\varepsilon}$.
- **Lower bound on $u$: valid.** $m\ge6$, $x\ge2\Rightarrow
  x^m=x\cdot x^{m-1}\ge32x>3x+1$, so
  $(x-1)u^2=4x^m-(3x+1)>3x^m$ and
  $u^2>3x^m/(x-1)>3x^{m-1}$.
- **Exponent arithmetic: exact.** Combining,
  $3^{(1-\varepsilon)/2}x^{(m-1)(1-\varepsilon)/2}
  <7K_\varepsilon6^\varepsilon x^{2+3\varepsilon}$.
  At $\varepsilon=1/22$: exponent
  $\frac{21(m-1)}{44}-2-\frac{3}{22}=\frac{21m-115}{44}$, and
  $$x^{(21m-115)/44}<K_{1/22}\cdot\frac{7\cdot6^{1/22}}{3^{21/44}}
  \approx4.50\,K_{1/22}<5K_{1/22},$$
  matching the sketch's constant (I recomputed: $4.4952\ldots<5$).
  $m=6$: exponent $11/44=1/4$, so $x<625K_{1/22}^4$ (tighter:
  $\approx410K_{1/22}^4$); $x\ge2$ bounds $m$ via
  $2^{(21m-115)/44}<5K_{1/22}$; $x,m$ bounded bounds $y$ via
  $y^2+y+1=R_m(x)$. Edge $x=2,m=6$: every step is valid conditionally
  ($u^2=249$ has no integer solution, but no inequality breaks).
  Threshold is sharp for this method: $m=5$ gives exponent
  $-5\varepsilon<0$ for every $\varepsilon>0$, so Case 3's squeezing is
  genuinely necessary; $m=6$ needs $\varepsilon<1/11$.

## Where the real gaps are

- **Form of abc assumed.** The proof needs abc exactly in the form
  $c\le K_\varepsilon\mathrm{rad}(abc)^{1+\varepsilon}$ for all coprime
  positive $a+b=c$, including the edge cases $b=1$ (possible in both cases:
  $g=y-x$ resp. $g=3x+1$). Standard abc includes $b=1$; if Family 383's
  statement has extra hypotheses (height/discriminant terms, $a,b,c>1$,
  additive constant in $\log c$ instead of multiplicative $K_\varepsilon$),
  the derivation must be redone and the constants change. The sketch does
  not quote Family 383's exact statement — that is an unproven step by
  omission, not an error in the algebra. No *stronger* abc is needed:
  $\varepsilon<1/20$ (Case 1) and $\varepsilon<1/11$ (Case 2) suffice.
- **Finiteness $\ne$ classification.** Case 1: $y\lesssim4.6K_{1/40}^8$,
  so a naive search is $\sim K_{1/40}^{16}$ pairs. Case 2:
  $x\lesssim625K_{1/22}^4$, $m\lesssim2.1\log_2(5K_{1/22})+5.5$, search
  $\sim K_{1/22}^4\log K_{1/22}$ pairs $(x,m)$ (each checkable by integer
  square root, but $y$ itself is $\exp(O((\log K)^2))$). Illustrative:
  $K=10$ already gives $y<4.6\times10^8$ in Case 1; $K=100$ gives
  $y<4.6\times10^{16}$ and $x<6.25\times10^{10}$ in Case 2 — no enumeration.
  The sketch provides no value or size estimate for $K_{1/40},K_{1/22}$,
  and "computable" in a claimed abc proof typically means astronomically
  large, not small. So even granting Family 383 in full, what is proved is
  effective-in-principle finiteness, with the classification exactly as far
  away as the size of those constants — the sketch's own closing paragraph
  concedes this wall, and it is the correct place for the wall to be.
- **Status of the input.** Per Round 1: Family 383 abc is an unverified
  manuscript claim from the same release as the Beal/Nagell–Ljunggren
  claims; the Lean clone audit (abc subtree exists, grep $\ne$ compilation)
  does not formalize it. Cases 1–2 are therefore correct *conditional*
  mathematics — genuinely clean, and the division trick is the right idea —
  but they convert Goormaghtigh finiteness into abc, they do not advance it
  unconditionally, and they cannot be formalized on top of anything
  currently in Mathlib or the audited Lean tree.

**Per-case verdict:** Case 1 — sound conditional on stated abc, no failing
step. Case 2 — sound conditional on stated abc, no failing step. Case 3 —
elementary, hand-verified (not re-audited). Case 4 — standard heavy input
(rank 0, conductor 19), not abc, not formalizable with current Mathlib.
Full conjecture — not approached: blocked on (i) truth/formalization of
explicit abc and (ii) the size of $K_{1/40},K_{1/22}$ for enumeration.
