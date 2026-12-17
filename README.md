# The Goormaghtigh Conjecture: Lean Formalization

## Abstract

This repository contains Lean 4 formalization work, supporting
computations, and research notes directed at the Goormaghtigh
conjecture: the only integers greater than 1 that are repunits in two
distinct bases, with repunit length at least 3 in each base, are 31
and 8191. The formal target is the statement
`Goormaghtigh.goormaghtigh_conjecture` in the Left to Solve problem
registry, corresponding to the formal-conjectures statement of the
same name.

The problem decomposes into three cases according to the repunit
lengths (Section 2). The principal line of work concerns case H1,
in which the shorter length is 3 and the longer length is odd. A
complete paper argument closing H1, with no appeal to the abc
conjecture, to Baker-type lower bounds for linear forms in
logarithms, or to the results of Le or Bugeaud-Shorey, was assembled
and audited in December 2026 (Section 3). Formalization of that
argument in Lean is in progress and is not complete: the stride
argument for $a \in \{3, 4, 7\}$ has passed kernel checking;
patches addressing every documented error in the first
Bennett-Gherga-Kreso module and in the quadratic-order bridge have
been applied and their rechecks were running at the time of
writing; and the next two components exist as unchecked drafts
with explicitly labelled unproved interfaces (Section 4).
Cases H2 and H3 remain open, with partial reductions recorded in
Section 5.

A result is described as proved in this document only when the
corresponding Lean file has passed kernel checking with no errors,
no `sorry`, and axioms contained in
{`propext`, `Classical.choice`, `Quot.sound`}. Paper arguments,
conditional results, and unchecked files are labelled as such.

Status as of 16 December 2026.

## 1. Notation and statement

For a base $x \ge 2$ and length $k \ge 3$, write

$$R_k(x) = 1 + x + \dots + x^{k-1} = \frac{x^k - 1}{x - 1}.$$

Throughout, equations are written $R_M(a) = R_N(b)$, where $a$ is
the smaller base, $M$ the longer length, $b$ the larger base, and
$N$ the shorter length, so $2 \le a < b$ and $M > N \ge 3$. The two
known solutions are

$$(a, b, M, N) = (2, 5, 5, 3), \qquad (2, 90, 13, 3),$$

giving $R_5(2) = R_3(5) = 31$ and $R_{13}(2) = R_3(90) = 8191$.
The conjecture asserts that there are no others.

A notational warning is necessary when reading the upstream
reduction tree: the H1 and H2 files there use the letters in the
opposite convention ($x = b$, $y = a$, $n = M$), while the H3 files
agree with the convention above. Congruences in the arguments below
are conditions on the smaller base $a$.

## 2. Decomposition

The upstream reduction splits the problem by the parity and size of
the lengths:

- **H1:** $N = 3$, $M$ odd. The subcase $a = 2$ is the
  Ramanujan-Nagell equation and is proved upstream (484 lines),
  giving $M \in \{5, 13\}$. The remaining leaf is $a \ge 3$,
  $M \ge 15$ odd, with $a \mid b(b+1)$ (step `R1.H1.R2.H2`).
- **H2:** $N = 3$, $M$ even. Upstream reductions leave the branches
  $a \equiv 0 \pmod 6$ and $a \equiv 2 \pmod{18}$ open; the cases
  $a = 2$ and $a = s^2 + 1$ are excluded upstream.
- **H3:** $M, N \ge 4$. A reduction combining a fencepost family and
  the gap-two even-even case has been submitted upstream as
  pull request #303817 (step `R1.H3.R4`); it closes no leaf.

The boundary cases of H1 are already settled, so H1 reduces
strictly to $a \ge 3$, $M$ odd, $M \ge 15$:

- $M = 5$: $R_5(a) = R_3(b)$ forces $(a, b) = (2, 5)$
  (`chunk1.lean`, checked).
- $M = 7$: no solutions (`chunk1.lean`, checked).
- $M = 9, 11$: no solutions; $M = 13$: only $(a, b) = (2, 90)$
  (`runge2.lean`, checked, by a Runge-type ceiling
  $a \le 2^{2k-1}$ for $M = 2k+1$ followed by kernel computation).
- $a = 2$, $M \ge 15$: excluded by Ramanujan-Nagell, upstream.

## 3. The H1 argument (paper)

The remaining H1 range is split at $a = 40$. The cutoff is chosen
for numerical slack in the analytic estimates; the paper argument
also closes at $a \ge 38$, at the cost of tighter margins.

### 3.1 Large bases: $a \ge 40$

The method is the elementary Pade-approximation argument of
Bennett, Gherga and Kreso [1, Section 5.1], adapted to the present
normalization. Writing $M = 2m_0 + 1$, a solution gives a Pell-type
identity relating a convergent of $\sqrt{\dfrac{a-1}{a}}$ to $2b + 1$, with
approximation quality

$$|\Lambda| \le \frac{2}{a^{m_0}}.$$ A determinant
argument applied to an auxiliary Pade pair $(P_1, Q_1)$ then yields
a lower bound $\tfrac12 a^{2m_0} \le |Q_1|$, provided $Q_1$ is odd
and $4 \mid t$ for the associated multiplier $t$; both conditions
are supplied by the arithmetic of the convergent. The upper bound
for $Q_1$ uses an all-positive form of the Pfaff identity, which
removes a spurious factor $\left(1 + \dfrac{1}{a}\right)^{m_1}$ present in the naive
estimate, together with a sharp binomial bound at the retuned
parameter $\lambda \approx 0.295$ and an AM-GM estimate for the
remainder $\delta$. At $a = 40$ the resulting exponents are
$E_Q = +0.0427$ and $E_\delta = +0.0229$ (natural-log units per
$m_0$), and the finite range $7 \le m_0 \le 4999$ is verified by an
integer table whose worst margin is a log-ratio of $1.629$ at
$m_0 = 13$; a tail induction covers $m_0 \ge 5000$. No result of
Baker type and no computer algebra system is required for the
bound; this is the point at which the argument departs from [1],
where the residual small bases are treated by elliptic-curve
integral points in Magma.

### 3.2 Small bases: $3 \le a \le 39$

Set $d = a - 1$, $u = 2b + 1$, $M = 2k + 1$. A solution satisfies

$$d u^2 + (3a + 1) = 4 a^M.$$

The argument works in the quadratic order
$\mathcal{O}_a = \mathbb{Z}[\omega_a]$, where the generator and its
minimal polynomial $\omega_a^2 = r_a \omega_a - s_a$ depend on the
parity of $a$:

| Parity | $\omega_a$ | $(r_a, s_a)$ |
|:---|:---:|:---:|
| $a$ even | $\dfrac{1 + \theta}{2}$ | $\left(1,\ \dfrac{a(3a-2)}{4}\right)$ |
| $a$ odd | $\dfrac{\theta}{2}$ | $\left(0,\ \dfrac{(a-1)(3a+1)}{4}\right)$ |

with $\theta^2 = -(a-1)(3a+1)$. In both parities
$\operatorname{disc}(\mathcal{O}_a) = -(a-1)(3a+1) \equiv 1
\pmod a$; hence every prime $p \mid a$ is unramified in
$\mathcal{O}_a$, is coprime to the conductor, and splits into two
explicit invertible prime ideals, whether or not the discriminant
is squarefree. The unit group is $\mathcal{O}_a^\times = \{\pm 1\}$
for every $a \ge 3$, with no exceptional cases: for even $a$,
$4N(x + y\omega_a) = (2x + y)^2 + (a-1)(3a+1)y^2$, and
$(a-1)(3a+1) \ge 39 > 4$ forces $y = 0$ for a unit; for odd $a$,
$N(x + y\omega_a) = x^2 + \tfrac{(a-1)(3a+1)}{4} y^2$ with
$\tfrac{(a-1)(3a+1)}{4} \ge 5 > 1$. (At $a = 5$ the order is
$\mathbb{Z}[4i]$, so the extra units of $\mathbb{Z}[i]$ do not
arise.)

From a solution one forms two conjugate elements
$\beta_-$, $\beta_+ = \overline{\beta_-} \in \mathcal{O}_a$ of
norm $a^{M+1}$, obtained from the cross-products of the elements
$\gamma_u$ and $\gamma_1$ attached to $u$ and to the trivial
solution; every ideal occurring in the argument therefore has norm
dividing a power of $a$ and is invertible. The prime ideals above
$p \mid a$ are given by explicit linear congruence conditions,
Hensel-lifted to prime powers. Three mechanisms then exclude the
small bases:

1. **Prime powers.** If $a$ is a prime power, the factorization of
   $(\beta_-)$ forces an aligned equation
   $\gamma_u = \pm \gamma_1 \bar\alpha_a^k$ (or its conjugate),
   where $\bar\alpha_a \in \mathcal{O}_a$ has norm $a^2$ and trace
   $a + 1$. Comparing $\omega_a$-coefficients gives $c_k = \pm 1$
   for the sequence $c_0 = c_1 = 1$,
   $c_{k+2} = (a+1)c_{k+1} - a^2 c_k$. For $a \notin \{3, 4, 7\}$
   a prime $q$ exists (with $q \ge 5$, or $q = 3$ and $9 \mid d$,
   or $q = 2$ and $4 \mid d$) such that
   $v_q(c_k - 1) = v_q(d) + v_q(\binom{k}{2}) < \infty$ for
   $k \ge 2$, which excludes $c_k = \pm 1$. The same aligned
   equation, and hence the same exclusion, applies to the aligned
   pattern at composite bases.
2. **The bases $a \in \{3, 4, 7\}$.** These are exactly the bases
   for which no such prime $q$ exists. They are excluded by a
   stride argument: for a suitable stride $r \in \{3, 4\}$, the
   $r$-th power of the companion matrix of the recurrence is
   congruent to $I + p^e A$ with $e \ge 2$ and
   $p \nmid (Av)_1$, and a general lifting lemma for such matrices
   shows the first coordinate of the orbit never returns to its
   initial value. Concretely: $a = 3$ uses stride 4 at $p = 2$,
   $e = 3$; $a = 4$ uses stride 3 at $p = 3$, $e = 2$; $a = 7$
   uses stride 4 at $p = 2$, $e = 4$.
3. **Composite bases.** For the 19 non-prime-power composites in
   $[6, 39]$, non-aligned patterns are excluded by certificates in
   $\mathcal{O}_a$. Each certificate exhibits elements
   $\mu, \nu$ and a primitive ideal $\mathfrak{J}$ with
   $1 < N(\mathfrak{J}) < \dfrac{(a-1)(3a+1)}{4}$ and
   $\mu \mathfrak{K} = \nu \mathfrak{J}$ for the relevant ideal
   $\mathfrak{K}$; a short norm argument then shows
   $\mathfrak{K}$ is not principal, contradicting the
   factorization of $(\beta_-)$. Two rules occur, according to the
   parity of the class-group order of the squared prime ideal
   above a prime dividing $a$, with valuation arguments at
   $a = 10$ and $a = 21$ and a congruence argument at $a = 33$.
   As an example, at $a = 6$ the prime $\mathfrak{P}_2 = (2,
   \omega_6)$ satisfies $\mathfrak{P}_2^8 = (8 - 3\omega_6)$ and
   $\mathfrak{J} = \mathfrak{P}_2^4$ has norm $16 < \dfrac{95}{4}$ and is
   not principal.

On paper this exhausts $3 \le a \le 39$ for every odd $M \ge 5$,
and with Section 3.1 closes H1. The supporting audits are in
`lab/`, principally `jay-three-claims-audit.md` (q-adic theorem and
composite certificates), `h1-final-three-audit.md` (stride
argument), and `moduleE-sanity-gate.md` (the estimates of
Section 3.1).

## 4. Formalization status

### 4.1 Checked files

The following files have passed kernel checking (exit status 0, no
errors, no `sorry`, standard axioms). Logs are stored beside the
sources.

| File | Content |
|:---|:---|
| `chunk1.lean` (174 lines) | repunit API; $M = 5$ classification; $M = 7$ excluded |
| `runge1.lean` (275), `runge2.lean` (1025) | central-binomial convolution; Runge ceiling; completeness for $M = 9, 11, 13$ |
| `fencepost.lean` (379) | $R_n(b) \ne R_{2n-1}(a)$ for $n \ge 4$ |
| `gap2.lean` (235) | gap-two case, both lengths even |
| `pell1.lean` (174) | Pell descent; H1 closure conditional on a named hypothesis (Le's lemma). Superseded by Section 3; retained as a fallback |
| `abc-nat1.lean` (184), `abc2.lean` (1012) | conditional finiteness modulo an explicit abc-type hypothesis. A bound, not a classification |
| `h2mod5.lean` (126) | mod-5 exclusion for H2; subsumed by the upstream tree |
| `jacobi257.lean` (178), `jacobi205.lean` (175) | Jacobi-symbol thinning for H2. Congruence methods of this type provably cannot close H2 (Chinese remainder and Hensel obstruction) and are not being extended |
| `small_bases_3_4_7.lean` (376) | Section 3.2, mechanism 2: $2 \times 2$ integer matrices, the expansion $(I + qA)^m = I + mqA + q^2 B$, the general $p$-adic lifting lemma, the sequence $c_k$ and its matrix realization, and the three stride instances $a = 3, 4, 7$, excluding $c_k = \pm 1$ for $k \ge 2$. Passed checking with no errors and no `sorry`; six linter warnings concerning an unexecuted `norm_num` remain. See `small_bases2.log` |

### 4.2 Files under active development

Two patched files and two unchecked drafts implement the next
components of Section 3. None of the four has yet passed checking
in full; the stride file of Section 4.1 is the first component of
the Section 3 argument to do so.

- **`bgk1-jay.lean`** (229 lines) — Section 3.1, first module: the
  Pell identity $a(2a^{m_0})^2 - (a-1)(2b+1)^2 = 3a + 1$, the
  bounds $0 < \Lambda \le \dfrac{2}{a^{m_0}}$ and $Q \le 3a^{m_0}$, and the
  determinant lower bound for $|Q_1|$ under the hypotheses that
  $Q_1$ is odd and $4 \mid t$ (with $2 \le m_0$). The first check
  failed with a single error (a redundant `simp only []` at line
  139). After deletion of that line, the second check failed with
  **3 errors**: `linarith` failure at line 188, "no goals" at line
  204, and a type mismatch at line 207, all inside
  `q1_lower_bound`. The declarations `pell_identity` and
  `lambda_bounds` check cleanly with standard axioms; the two
  lower-bound declarations depended on `sorryAx` through error
  recovery in that check. Patches addressing all three errors
  (reversal of the triangle-inequality step to the lower-bound
  direction, removal of a trailing tactic after `field_simp`, and
  a fully specified `mul_comm` rewrite) and three linter warnings
  have since been applied; **the recheck was running at the time
  of writing** and no verdict is recorded here. See
  `bgk1-jay.log` and `bgk1-jay2.log` for the earlier checks.
  The earlier draft `bgk1.lean` (and its copy `bgk1-orig.lean`)
  contains two false statements — `pell_identity` missing a factor
  of $a$, and `q1_lower_bound` false as stated — and is retained
  only for the record. It should not be used.
- **`quad_ideal_bridge.lean`** (569 lines) — Section 3.2, algebraic
  core: the order $\mathcal{O}_a$ as pairs of integers, norm,
  conjugation and trace; the discriminant identity; the six exact
  identities for $\gamma_u$, $\gamma_1$, $\bar\alpha_a$ and
  $\beta_\pm$; the norm computation $N(\beta_\pm) = a^{2k+2}$ on a
  solution; the unit group $\{\pm 1\}$; the certificate
  non-principality lemma (with the norm-balance hypothesis
  $N(\mu)\,N(\mathfrak{K}) = N(\nu)\,N(\mathfrak{J})$, without
  which the statement is false); the recurrence for the
  $\omega_a$-coefficient $yCoeff$ and its identification with the
  sequence $c_k$; and the $a = 6$ example
  $\mathfrak{P}_2^4$ non-principal. The first check failed with
  **22 errors**, including unsolved goals in the parity-reduction
  lemmas (lines 189-208), `linarith` failures (lines 353, 406), a
  failed rewrite (line 454), four `omega` failures (line 507), and
  transport errors in the $a = 6$ example (lines 542-543). Only
  `disc_eq` checked with standard axioms in that run. Patches
  addressing all 22 errors and the associated warnings have since
  been applied: direct rewriting in the six parity-reduction
  lemmas, a factored lemma for the $\omega_a$-coefficient of
  $\gamma_u$, explicit trace arguments where a variable did not
  occur in a conclusion, left-identity lemmas for multiplication
  by $\pm 1$, and a substitution-based transport for the $a = 6$
  example; **the recheck was running at the time of writing** and
  no verdict is recorded here. See `quad_ideal_bridge.log` for
  the first check. The superseded 324-line skeleton is
  `quad_ideal_bridge-skeleton.lean`.
- **`qadic_aligned.lean`** (160 lines, unchecked draft) — Section
  3.2, mechanism 1, design skeleton: congruence ideals
  $\mathfrak{P}_p = \{x + y\omega_a : p \mid x + cy\}$ above
  primes $p \mid a$ with explicit roots by parity and unit
  derivative, so that Hensel lifting is elementary and no
  Dedekind-domain or class-group API is required. The open steps
  are recorded as explicitly labelled interface fields: split
  root, Hensel lift, congruence-prime property, prime-power
  alignment, aligned composite pattern, identification of the
  $\omega_a$-coefficient with $c_k$, and the generic q-adic
  exclusion for $a \notin \{2, 3, 4, 7\}$. No proof is claimed
  for any interface field. Design note:
  `lab/qadic-aligned-design.md`.
- **`bgk2.lean`** (217 lines, unchecked draft) — Section 3.1,
  second module, design skeleton at the $a \ge 40$ cutoff with
  $m_1 = \lceil 59 m_0 / 200 \rceil$: Pade coefficient
  definitions in convolution form, the bridge assembling oddness
  of $Q_1$, the factorization $C_0P_1 = a^{m_0} t$ with
  $4 \mid t$, and the approximation estimate into the
  determinant lower bound of `bgk1-jay.lean`. Integrality and
  parity of the Pade coefficients, the series estimates, and the
  Pfaff-identity upper bound with its numerical table and tail
  induction are recorded as explicitly labelled unproved
  interfaces. No proof is claimed for any interface field.
  Design note: `lab/bgk2-design.md`.

### 4.3 Remaining formalization work for H1

- Verdicts on the rechecks of `bgk1-jay.lean` and
  `quad_ideal_bridge.lean`, and repair of any residual errors.
- Section 3.1, remaining modules, drafted in `bgk2.lean`:
  construction of the Pade pair with $Q_1$ odd and $4 \mid t$;
  the Pfaff-identity upper bound for $Q_1$ with the binomial and
  AM-GM estimates; the integer table for $7 \le m_0 \le 4999$
  and the tail induction.
- Section 3.2, remaining layers, drafted in `qadic_aligned.lean`:
  the prime-ideal factorization over $p \mid a$ via
  Hensel-lifted congruence conditions; the generic q-adic
  exclusion for prime powers and the aligned composite pattern;
  generation of the 19 composite certificates.
- Assembly with the boundary cases of Section 2, giving H1
  unconditionally on the three standard axioms.

## 5. Submission status and the remaining cases

Reduction files for the upstream tree are collected in
`submission/`, with a manifest (`submission/MANIFEST.md`) and the
checker logs under `submission/check/`. The upstream checker
accepts a single Mathlib-only file, forbids `sorry`,
`native_decide`, macros and `#`-commands, forbids the double-quote
character, restricts axioms to the standard three, and imposes a
time limit of approximately 30 minutes; `decide +kernel` is
permitted.

- **File 1** (fencepost and gap-two even-even, 878 lines): checker
  accepted; submitted as pull request #303817 against
  `lefttosolve2/open-math-agents`, where it appears as step
  `R1.H3.R4`.
- **File 2** (Le-split of `R1.H1.R2.H2`, 237 lines): checker
  accepted on 16 December 2026; the accepted file is queued in a
  local submission batch whose transmission is currently paused.
  Under the argument of Section 3 the Le hypothesis is
  fallback-only, and the file is retained as insurance until the
  algebraic core of Section 3.2 is formalized.
- **File 3** (Runge split of `R1.H1.R2.H2`, 1294 lines,
  discharging $M \in \{5, 7, 9, 11, 13\}$): packaged, not yet
  submitted.
- A fourth file, based on the Bugeaud-Shorey theorem on $S$-unit
  equations, was drafted and then withdrawn as unnecessary once
  the q-adic mechanism of Section 3.2 was available; it is
  retained in `submission/` as a fallback. Its first formulation
  was false (the Ramanujan-Nagell solution leaked through the
  hypotheses); the corrected specification is analysed in
  `lab/bs-leaf-spec-audit.md`.

For **H2**, the open branches are $a \equiv 0 \pmod 6$ and
$a \equiv 2 \pmod{18}$. Planned approaches include descents at
$a = t^2$ and $a = t^2 - 1$, an orbit classification for
$a \le 1000$, and a Bugeaud-Laurent type argument beginning at
$a = 12$; the matrix lifting lemma and the non-principality lemma
of Section 3.2 are expected to transfer. Congruence and
Jacobi-symbol thinning cannot close H2 and will not be extended.

For **H3**, in addition to File 1, the odd-odd gap-two file
`gap2odd.lean` (1342 lines) is unverified: its first check produced
23 errors, repairs were made, and the recheck has not been
completed. The Pade machinery of Section 3.1 applies to the slice
$\gcd(M-1, N-1) \ge 2$; the coprime core is expected to require
abc- or Baker-type input and is documented rather than attacked
directly.

## 6. Reproduction

All files are checked against Lean `leanprover/lean4:v4.33.1` with
the Mathlib version pinned by the formal-conjectures project at
that toolchain. Later Mathlib versions rename declarations used
here, so the pin should be retained.

```bash
# Install the Lean toolchain manager and the pinned toolchain.
curl https://elan.lean-lang.org -sSf | sh
elan toolchain install leanprover/lean4:v4.33.1

# Obtain a Mathlib environment at the pinned version, with
# prebuilt oleans.
git clone https://github.com/google-deepmind/formal-conjectures
cd formal-conjectures
lake exe cache get

# Check an individual file from this repository.
lake env lean /path/to/goormaghtigh-lean/runge2.lean
```

Verification of a check should not rest on the exit status alone:
the log should be searched for `error` and `sorry`, the output of
`#print axioms` compared against
{`propext`, `Classical.choice`, `Quot.sound`}, and line counts
confirmed. Before upstream submission, `#print axioms` lines must
be removed and the file confirmed to contain no double-quote
character.

## 7. Repository layout

- `*.lean`, `*.log` (root): formalization sources and their check
  logs, as inventoried in Section 4. Scratch files
  (`badprime.lean`, `bench13.lean`) are unverified experiments.
- `submission/`: reduction files for the upstream tree, manifest,
  packaging script, and checker logs.
- `research-record.md`: chronological research record.
- `lab/`: audit notes, computational scripts and their output, and
  reference material, including [1] and [2]. `lab/tree/` holds
  snapshots of the upstream reduction tree used for collision
  checking. External claims relied upon in the notes were verified
  against primary sources before use; two claims circulating in
  secondary sources — a purported upstream pull request closing
  H1, and a cutoff $a \ge 65$ for the analytic argument — were
  checked and are false.
- Root-level `*.md` notes: sketches of the abc, Runge, fencepost
  and roadmap arguments in the forms in which they were first
  recorded.

## References

[1] M. A. Bennett, A. Gherga and D. Kreso, *Goormaghtigh's
conjecture and related Diophantine equations*, Trans. Amer. Math.
Soc. 373 (2020). Copy in `lab/BeGhKr-TAMS-2020.pdf`.

[2] B. He, work on the Goormaghtigh equation, Glasnik Matematicki
44 (2009), 1-6. Copy in `lab/he-2009-glasnik-44-1-1-6.pdf`.

[3] Maohua Le, *A note on Goormaghtigh's conjecture*, J. Reine
Angew. Math. (2002), doi:10.1515/crll.2002.014. Used only as a
named hypothesis in `pell1.lean` and File 2; not required by
Section 3.

[4] Y. Bugeaud and T. N. Shorey, *On the Diophantine equation
$\dfrac{x^n - 1}{x - 1} = \dfrac{y^m - 1}{y - 1}$*, J. Reine Angew. Math.
539 (2001). Used only in the withdrawn fallback file of Section 5.
