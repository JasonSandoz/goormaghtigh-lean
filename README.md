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
argument in Lean is complete for H1: all three
foundation components --- the stride argument for
$a \in \{3, 4, 7\}$, the first Bennett-Gherga-Kreso module, and
the quadratic-order bridge --- have passed kernel checking with
standard axioms. Every remaining component of the H1 argument is
now written in full with no `sorry`: the Hensel prime-splitting
layer (`hensel_split_full.lean`, 2040 lines), the q-adic
prime-power exclusion (`qadic_aligned_jay.lean`, 568 lines), the
composite-base helpers and generated certificates
(`composite_helpers.lean`, 535 lines; `composite_certs.lean`,
684 lines, closing $3 \le a \le 39$), the remaining
Bennett-Gherga-Kreso modules (`bgk2_jay.lean`, 1546 lines;
`bgk3_jay.lean`, 508 lines; `bgk4_jay.lean`, 41 lines, closing
$a \ge 40$ for odd $M \ge 15$), and the final assembly
(`h1_complete_jay.lean`, 228 lines), which reduces H1 to a
three-field interface `TrackCMain` carrying three boundary
theorems (the $a = 2$ Ramanujan-Nagell case established
upstream, and the $M = 11$ and $M = 13$ cases proved in
`runge2.lean` in this repository). The Hensel layer
has now passed kernel checking: the sixth check completed with
exit status 0, no errors, no `sorry`, and standard axioms for
all 15 principal declarations (`hensel_full_check6.log`). The
q-adic layer has likewise passed kernel checking: the third
check of the assembled file (bridge, stride file, Hensel layer,
q-adic layer) completed with no errors, no `sorry`, only linter
warnings, and standard axioms for `seqC_ne_pm_one_all`,
`aligned_impossible`, `prime_power_impossible`, and
`six_impossible` (`qadic_check3.log`), closing every prime-power
base $a = p^e \ge 3$ at odd $M \ge 5$. The second
Bennett-Gherga-Kreso module has likewise passed kernel checking:
the seventh check of the assembled file (first module, second
module) completed with exit status 0, no errors, no `sorry`, and
standard axioms for `Cm2_le_half_four_pow`, `odd_Q1Int`,
`four_dvd_tInt`, `Q1Int_upper_bound`, `delta_eq_integral`,
`delta_abs_le_beta_bound`, and `bgk_contradiction_of_bounds`
(`bgk2_check7.log`). The composite-base layer has likewise
passed kernel checking: the second check of the assembled
Track B file (quadratic-order bridge, stride file, Hensel
layer, q-adic layer, composite helpers, generated
certificates; 4733 lines) completed with exit status 0, no
errors, no `sorry`, and standard axioms for `trackB_closed`
(`trackB_check2.log`), excluding every solution with
$3 \le a \le 39$ at odd $M \ge 5$. The third and fourth
Bennett-Gherga-Kreso modules have likewise passed kernel
checking: the third check of the assembled file (first,
second, third, and fourth modules; 2307 lines) completed
with exit status 0, no errors, no `sorry`, and standard
axioms for `delta_bound_all` and `trackA_closed`, with
`delta_table_7_40` depending only on `propext`
(`bgk34_check3.log`), excluding every solution with
$a \ge 40$ at odd $M \ge 15$. The final assembly has
likewise passed kernel checking: the second check of the
assembled file (quadratic-order bridge, stride file, Hensel
layer, q-adic layer, composite helpers, generated
certificates, the four Bennett-Gherga-Kreso modules, and
the final assembly; 7262 lines) completed with exit status
0, no errors, no `sorry`, and standard axioms for
`repunit_eq_to_quad_eq`, `m0_two_impossible`,
`m0_three_impossible`, `m0_four_impossible`, `h1_complete`,
and `h1_complete_geom` (`h1_complete_check2.log`). The three-field interface
`TrackCMain` has now been instantiated in
`trackC_wiring.lean` (158 lines): the $a = 2$ field from
the Ramanujan-Nagell theorem established upstream, and the
$M = 11$ and $M = 13$ fields from `case311` and `case313`
in `runge2.lean`. The second check of the full assembled
file (8806 lines: the 7262-line assembly, `runge2.lean`,
the upstream Ramanujan-Nagell namespace body, and the
wiring) completed with exit status 0, no errors, no
`sorry`, and standard axioms for `trackCMain_inst`,
`h1_unconditional`, and `h1_unconditional_geom`
(`h1_unconditional_check2.log`). H1 is therefore closed
unconditionally: the only solutions at odd $M \ge 5$ are
$(a, b, M) = (2, 5, 5)$ and $(2, 90, 13)$.
Cases H2 and H3 remain open in general, with partial reductions
recorded in Section 5. On this `h2` branch, however, the H2
$t = 2$ leaf (even length $M = 2t = 4$ against $N = 3$; upstream
step `R1.H2.R2.H1`) is closed unconditionally in Lean:
`h2_r2_h1.lean` (178 lines) proves there are no solutions in
$\mathbb{N}$ with $1 \le y < x$ to $x^2 + x = y^3 + y^2 + y$,
via the coprime-cube factorization
$(x - y)(x + y + 1) = y^3$. Its fourth check
(`h2_r2_h1_check4.log`) completed with exit status 0, no errors,
no `sorry`, and standard axioms
{`propext`, `Classical.choice`, `Quot.sound`} for
`GoormaghtighH2R2H1.H1`. This closes only the $t = 2$ leaf;
H2 for $t \ge 3$ remains open. See also the audit note
`lab/h2-trackb-audit.md`. Two further H2 files,
`h2_free_kills.lean` (320 lines) and `h2_trackB_engine.lean`
(530 lines), have been extracted in token-verified form and
committed to this branch before kernel checking: their check
is pending, and no result from either file is claimed as
proved until that check passes with no errors, no `sorry`,
and standard axioms. Even conditional on a passing check,
they would not close H2 in general: the large-$a$ wall
described in Section 5 remains open.

A result is described as proved in this document only when the
corresponding Lean file has passed kernel checking with no errors,
no `sorry`, and axioms contained in
{`propext`, `Classical.choice`, `Quot.sound`}. Paper arguments,
conditional results, and unchecked files are labelled as such.

Status as of 17 December 2026.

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
$m_0$). With $m_1 = \lfloor 59 m_0 / 200 \rfloor$ the finite
range is $7 \le m_0 \le 199$, verified by an integer table
with exact central-binomial values; for $m_0 \ge 200$ one has
$0.290 \le m_1/m_0 \le 0.295$ and both exponents remain
strictly positive, so a tail induction covers that range. No result of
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
| `bgk1-jay.lean` (229) | Section 3.1, first module: Pell identity $a(2a^{m_0})^2 - (a-1)(2b+1)^2 = 3a + 1$, bounds $0 < \Lambda \le \dfrac{2}{a^{m_0}}$ and $Q \le 3a^{m_0}$, and the determinant lower bound for $\lvert Q_1 \rvert$ under oddness of $Q_1$ and $4 \mid t$ with $2 \le m_0$. Third check passed with no errors, no warnings, and standard axioms for `lambda_bounds`, `q1_lower_bound`, and `q1_lower_bound_of_four_dvd`. See `bgk1-jay3.log` |
| `quad_ideal_bridge.lean` (569) | Section 3.2, algebraic core: the order $\mathcal{O}_a$ as pairs of integers with norm, conjugation, and trace; discriminant identity $\operatorname{disc}(\mathcal{O}_a) = -(a-1)(3a+1)$; the six exact identities for $\gamma_u$, $\gamma_1$, $\bar\alpha_a$, and $\beta_\pm$; $N(\beta_\pm) = a^{2k+2}$ on a solution; unit group $\{\pm 1\}$ for $a \ge 3$; certificate non-principality under the norm-balance hypothesis $N(\mu)\,N(\mathfrak{K}) = N(\nu)\,N(\mathfrak{J})$; the $yCoeff$ recurrence; and non-principality of $\mathfrak{P}_2^4$ at $a = 6$. Third check passed with no errors and standard axioms for `disc_eq`, `gamma_identities`, `beta_norms`, `units`, `nonprincipal_of_cert`, `aligned_yCoeff_eq_pm_one`, and `spikeJ_nonprincipal`. See `quad_ideal_bridge3.log` |
| `hensel_split_full.lean` (2040) | Section 3.2, prime-splitting layer on `QuadElt`/`IdealCert` with no Dedekind-domain or class-group API: canonical root $c_0 = \lfloor a/2 \rfloor + 1$ with $f_a(c_0) = a^2$, $f_a'(c_0) = a + 1$; Hensel lift and uniqueness; exclusive prime-power dichotomy for $\phi_c(\gamma_u)$; congruence ideals, principality from a norm-matching member, and Chinese-remainder lifting; Master Theorems 1--3 (aligned collapse, order-divisibility with Rule A kills, Rule B collapse and valuation kill); and the end-to-end $a = 6$ test. Sixth check passed with exit status 0, no errors, no `sorry`, and standard axioms for all 15 principal declarations. See `hensel_full_check6.log` |
| `qadic_aligned_jay.lean` (568) | Section 3.2, mechanism 1: auxiliary sequence $u_j$ with $u_0 = 1$, $u_1 = 0$, $u_{j+2} = (a-1)u_{j+1} - (a-1)au_j$, its binomial-transform relation to $c_k$, and $(a-1)^{\lceil j/2 \rceil} \mid u_j$; exact $q$-adic valuation comparisons excluding $c_k = \pm 1$ ($k \ge 2$) whenever a prime power $q \ge 5$, $9$, or $4$ divides $a - 1$, with such a witness for every $a \notin \{3, 4, 7\}$; combined with the stride instances and aligned collapse, exclusion of all aligned solutions for $a \ge 3$ (`aligned_impossible`) and of every prime-power base $a = p^e \ge 3$ at odd $M \ge 5$ (`prime_power_impossible`), with $a = 6$ end to end (`six_impossible`). Third check passed with no errors, no `sorry`, only linter warnings, and standard axioms for all four principal declarations. See `qadic_check3.log` |
| `bgk2_jay.lean` (1546) | Section 3.1, second module at the floor schedule $m_1 = \lfloor 59 m_0 / 200 \rfloor$, $m_2 = m_1 + m_0$: self-contained $2$-adic factorial split with exact denominator-clearing factor $C(m_2, 2) = 2^{m_2 + v_2(m_2!)}$ and $2\,C(m_2, 2) \le 4^{m_2}$; exact integer approximants $Q_1$, $t$, $C_0P_1$ in all-positive Pfaff form, with $Q_1$ odd, $4 \mid t$, $Q_1 > 0$, and the Pfaff upper bound; a single integration-by-parts master theorem by the fundamental theorem of calculus in the two exponents, giving the exact integral representation of $\delta = C_0P_1 - \sqrt{\frac{a-1}{a}}\,Q_1$ and the elementary Beta upper bound; and the bridge `bgk_contradiction_of_bounds` into the first module. Seventh check passed with exit status 0, no errors, no `sorry`, and standard axioms for all seven principal declarations. See `bgk2_check7.log` |

| `composite_helpers.lean` (535), `gen_composite_certs.py` (502), `composite_certs.lean` (684) | Section 3.2, mechanism 3: Gauss-reduction non-principality of congruence ideals from reduced data, two-prime Chinese-remainder combination, and two- and three-prime aligned-collapse, Rule A, and Rule B kill wrappers; the generator, with all exact-integer assertions passing, produces 21 splits over the 19 composite non-prime-power bases in $[6, 39]$ (15 Rule A, 6 Rule B at $a = 18, 24, 28, 36, 38, 39$), and the generated certificates prove one `base_<a>_impossible` theorem per composite base, assembled with `prime_power_impossible` into `trackB_closed`: no solution with $3 \le a \le 39$ and odd $M = 2m_0 + 1 \ge 5$. Second check of the assembled 4733-line Track B file passed with exit status 0, no errors, no `sorry`, and standard axioms for `trackB_closed`. See `trackB_check2.log` |
| `bgk3_jay.lean` (508), `bgk4_jay.lean` (41) | Section 3.1, third and fourth modules: the $Q_1$ bound for all $a \ge 40$, $m_0 \ge 7$ with no finite table (`Q_bound_all`), reduced to the single rational inequality $\left(\frac{40}{39}\right)^{10}\left(\left(\frac{8}{65}\right)^{10}\left(\frac{40960}{39}\right)^3\right)^4 < 1$; the coarse $\delta$ bound at $a = 40$ with an exact 27-slot rational contraction under $m_0 \mapsto m_0 + 17$ for $m_0 \ge 24$, reducing $\lvert\delta\rvert \le \frac{1}{6}$ to the 34 values $7 \le m_0 \le 40$; that table discharged by `decide` (`delta_table_7_40`, `propext` only), giving `delta_bound_all` and the complete large-base closure `trackA_closed`: no solution with $a \ge 40$ at odd $M \ge 15$. Third check of the assembled 2307-line Track A file passed with exit status 0, no errors, no `sorry`, and standard axioms. See `bgk34_check3.log` |

| `h1_complete_jay.lean` (228) | Final assembly: bridges between the repunit, geometric $(a-1)(b^2+b+1)+1 = a^M$, and Track B quadratic forms; inline Runge squeezes excluding $M = 5$ for $a \ge 3$ and $M = 7, 9$ for $a \ge 40$; and `h1_no_solutions_ge_three`, `h1_complete`, `h1_complete_geom` combining `trackB_closed` ($3 \le a \le 39$), the inline squeezes, and `trackA_closed` ($a \ge 40$, odd $M \ge 15$) to classify all solutions at odd $M \ge 5$ as $(a, b, M) = (2, 5, 5)$ and $(2, 90, 13)$, conditional on the three-field interface `TrackCMain` ($a = 2$ Ramanujan-Nagell; $M = 11$ and $M = 13$ at $a \ge 40$), which is taken as a hypothesis in this file and instantiated in `trackC_wiring.lean`. Second check of the assembled 7262-line file passed with exit status 0, no errors, no `sorry`, and standard axioms for all six principal declarations. See `h1_complete_check2.log` |
| `trackC_wiring.lean` (158) | Instantiation of `TrackCMain`: $a = 2$ from upstream `ramanujan_nagell`; $M = 11, 13$ at $a \ge 40$ from `case311`/`case313` in `runge2.lean` (with a $b \ge 2$ helper); corollaries `h1_unconditional` and `h1_unconditional_geom` classifying all solutions at odd $M \ge 5$ as $(2, 5, 5)$ and $(2, 90, 13)$ with no remaining hypothesis. Second check of the assembled 8806-line file passed with exit status 0, no errors, no `sorry`, and standard axioms. See `h1_unconditional_check2.log` |
| `h2_r2_h1.lean` (178) | H2 $t = 2$ leaf closed (`R1.H2.R2.H1`, $M = 4$ vs $N = 3$): `no_sol_t2` excludes $x^2 + x = y^3 + y^2 + y$ for $1 \le y < x$ in $\mathbb{N}$ by factoring $(x - y)(x + y + 1) = y^3$, proving the two coprime factors are each cubes (strong induction on the cube root, no `nlinarith`), and deriving a contradiction from $v^3 = u^3 + 2uv + 1$ with $u < v$; `H1` is the upstream-shaped target ($4 \le y$, `Even y`, $y < x$). Fourth check passed with exit status 0, no errors, no `sorry`, and standard axioms. See `h2_r2_h1_check4.log` and `lab/h2-trackb-audit.md` |

### 4.2 Files under active development

All remaining components of Section 3 are written in full with
no `sorry`. The Hensel layer, the q-adic layer, the second
Bennett-Gherga-Kreso module, the composite-base layer
(helpers, generator, and generated certificates, assembled
as the 4733-line Track B file), and the third and fourth
Bennett-Gherga-Kreso modules (assembled as the 2307-line
Track A file) have passed kernel
checking in full (Section 4.1); the remaining
Bennett-Gherga-Kreso modules have likewise passed checking
in full, and the final assembly has likewise passed
checking in full, and the `TrackCMain` interface has been
instantiated and the full 8806-line assembly rechecked
(`h1_unconditional_check2.log`). No formalization work
remains outstanding for H1. The three
foundation files of Section 4.1 --- the stride file, the first
Bennett-Gherga-Kreso module, and the quadratic-order bridge ---
have likewise passed checking in full.

- **`hensel_split_full.lean`** (2040 lines, no `sorry`; sixth
  kernel check passed with exit status 0 and no errors, recorded
  in `hensel_full_check6.log`, with standard axioms for all 15
  principal declarations; the earlier 14-error second check is
  recorded in `hensel_full_check2.log`) --- Section 3.2,
  prime-splitting layer built directly on `QuadElt` and
  `IdealCert` from `quad_ideal_bridge.lean`, with no
  Dedekind-domain or class-group API. The canonical root
  $c_0 = \lfloor a/2 \rfloor + 1$ satisfies
  $f_a(c_0) = a^2$ and $f_a'(c_0) = a + 1$ for
  $f_a(T) = T^2 - r_a T + s_a$, so Hensel lifting at every
  divisor $d \mid a$ starts pre-lifted with unit derivative.
  Contents: the four exact evaluation identities for
  $\phi_c(x + y\omega_a) = x + cy$ and exact divisibility
  (`dvd_of_phi_both`); Hensel lift and uniqueness
  (`hensel_lift`, `hensel_unique`); the exclusive prime-power
  dichotomy $p^{e(2k+1)} \mid \phi_c(\gamma_u)$ or
  $p^{e(2k+1)} \mid \phi_{\bar c}(\gamma_u)$
  (`gamma_split_at_prime`); congruence ideals `modIdeal` with
  principality from a norm-matching member
  (`isPrincipal_of_mem_and_norm`) and Chinese-remainder lifting
  (`crt_lift`); Master Theorem 1, aligned collapse
  (`aligned_eq_of_dvd_phi_pos`, `aligned_eq_of_dvd_phi_neg`,
  `aligned_eq_of_prime_power`); Master Theorem 2,
  order-divisibility by Bezout elimination
  (`exists_rho_of_split`, `order_dvd_of_nonprincipal`) with the
  Rule A kill in both orientations (`ruleA_kill_pos`,
  `ruleA_kill_neg`) and prime-power order divisibility
  (`order_prime_pow_dvd`); Master Theorem 3, Rule B collapse
  $\gamma = \zeta \Psi \Phi^\ell$ with $N(\zeta) = 1$
  (`ruleB_collapse_pos`, `ruleB_collapse_neg`) and the valuation
  kill from a common divisor $g \ge 2$ of $\Psi$ and $\Phi$
  $y$-coordinates (`ruleB_gcd_kill`, `ruleB_kill_pos`,
  `ruleB_kill_neg`); and the end-to-end $a = 6$ test
  (`six_implies_aligned`), in which both non-aligned splits die
  by Rule A from the non-principality of $\mathfrak{P}_2^4$.
  Axiom checks for the 15 principal declarations are included in
  the file; their output, recorded in `hensel_full_check6.log`,
  shows dependence only on `propext`, `Classical.choice`, and
  `Quot.sound` in every case.
- **`qadic_aligned_jay.lean`** (568 lines, no `sorry`; third
  kernel check passed with no errors, recorded in
  `qadic_check3.log`, with standard axioms for
  `seqC_ne_pm_one_all`, `aligned_impossible`,
  `prime_power_impossible`, and `six_impossible`) --- Section 3.2,
  mechanism 1 in full, superseding the earlier
  `qadic_aligned.lean` design skeleton. The sequence $u_j$ with
  $u_0 = 1$, $u_1 = 0$,
  $u_{j+2} = (a-1)u_{j+1} - (a-1)au_j$ and its binomial-transform
  relation to $c_k$; the divisibility
  $(a-1)^{\lceil j/2 \rceil} \mid u_j$; exact $q$-adic valuation
  comparisons excluding $c_k = 1$ when a prime power
  $q \ge 5$, $9$, or $4$ divides $a - 1$, and $c_k = -1$ for
  $a \ge 4$; existence of such a witness for every
  $a \notin \{3, 4, 7\}$ (`seqC_ne_pm_one_all`,
  `aligned_impossible`); and, combined with aligned collapse
  from the Hensel layer, exclusion of every prime-power base
  $a = p^e \ge 3$ at odd $M \ge 5$
  (`prime_power_impossible`), with $a = 6$ as a worked instance
  (`six_impossible`).
- **`composite_helpers.lean`** (535 lines, no `sorry`;
  second kernel check of the assembled Track B file passed
  with exit status 0 and no errors, recorded in
  `trackB_check2.log`) --- Section 3.2, mechanism 3 infrastructure: a
  universal two-basis-vector Gauss-reduction lemma giving
  non-principality of congruence ideals from reduced data
  (`nonprincipal_modIdeal_of_reduced`); two-prime
  Chinese-remainder combination (`crt_combine_two`, with the
  `dvd_pow_self` divisibility form); and the two- and
  three-prime aligned-collapse, Rule A, and Rule B kill
  wrappers consumed by the generated certificates.
- **`gen_composite_certs.py`** (502 lines) and
  **`composite_certs.lean`** (684 lines, no `sorry`; same
  passing Track B check, with standard axioms for
  `trackB_closed`)
  --- the certificate generator and its output. The generator
  ran cleanly with all exact-integer assertions passing,
  producing 21 splits over the 19 composite non-prime-power
  bases in $[6, 39]$: 15 Rule A splits with even order $t_A$
  and 6 Rule B splits ($a = 18, 24, 28, 36, 38, 39$) with odd
  $t_A$ and valuation-kill gcds $g = 4759$, $199105619$,
  $318655$, $52079$, $1505899$, $11106071$ respectively. The
  generated file proves one `base_<a>_impossible` theorem per
  composite base and assembles them with
  `prime_power_impossible` into `trackB_closed`: no solution
  with $3 \le a \le 39$ and odd $M = 2m_0 + 1 \ge 5$
  ($m_0 \ge 2$), in the quadratic form
  $(a-1)(2b+1)^2 + (3a+1) = 4a^{2m_0+1}$.
- **`bgk2_jay.lean`** (1546 lines, no `sorry`; seventh
  kernel check passed with exit status 0 and no errors, recorded
  in `bgk2_check7.log`, with standard axioms for all seven
  principal declarations) ---
  Section 3.1, second module in full at the floor schedule
  $m_1 = \lfloor 59 m_0 / 200 \rfloor$, $m_2 = m_1 + m_0$,
  superseding the `bgk2.lean` design skeleton. A self-contained
  $2$-adic factorial split (no `padicValNat`) giving the exact
  denominator-clearing factor
  $C(m_2, 2) = 2^{m_2 + v_2(m_2!)}$ with
  $2\,C(m_2, 2) \le 4^{m_2}$; Pascal integrality of the odd
  falling products, defining the exact integer approximants
  $Q_1$, $t$, and $C_0P_1 = a^{m_0} t$ directly in all-positive
  Pfaff form, with $Q_1$ odd unconditionally, $2^{m_0} \mid t$
  hence $4 \mid t$, $Q_1 > 0$, and the Pfaff upper bound
  $Q_1 \le C(m_2, 2)\,a^{m_2}\,\frac{a}{a-1}\binom{m_1+m_2}{m_1}$.
  A single integration-by-parts master theorem, proved by the
  fundamental theorem of calculus inductively in the two
  exponents with no Gamma or Beta imports, gives the exact
  integral representation of
  $\delta = C_0P_1 - \sqrt{\frac{a-1}{a}}\,Q_1$ and the
  elementary Beta upper bound `deltaBetaBound`, together with
  the one-shot bridge `bgk_contradiction_of_bounds` into
  `q1_lower_bound_of_four_dvd` from `bgk1-jay.lean`.
- **`bgk3_jay.lean`** (508 lines, no `sorry`; third
  kernel check of the assembled Track A file passed with
  exit status 0 and no errors, recorded in
  `bgk34_check3.log`) ---
  Section 3.1, analytic bounds. The $Q_1$ bound holds for all
  $a \ge 40$ and all $m_0 \ge 7$ with no finite table
  (`Q_bound_all`): the binomial estimate at $x = \frac{3}{16}$
  with $10 m_1 \le 3 m_0$ reduces it to the single rational
  inequality
  $\left(\frac{40}{39}\right)^{10}
  \left(\left(\frac{8}{65}\right)^{10}
  \left(\frac{40960}{39}\right)^3\right)^4 < 1$.
  For $\delta$, monotonicity in $a \ge 40$ and
  $C(m_2, 2) \le \frac{1}{2}4^{m_2}$ give a coarse bound at
  $a = 40$; an exact 27-slot rational contraction shows the
  coarse bound does not increase under $m_0 \mapsto m_0 + 17$
  for $m_0 \ge 24$ (five slots bounded by $\frac{59}{318}$,
  twenty-two by $\frac{268}{318}$), reducing
  $\lvert\delta\rvert \le \frac{1}{6}$ for all $a \ge 40$,
  $m_0 \ge 7$ to a pure natural-number check on the 34 values
  $7 \le m_0 \le 40$ (`delta_bound_of_table`).
- **`bgk4_jay.lean`** (41 lines, no `sorry`; same
  passing Track A check, with standard axioms for
  `delta_bound_all` and `trackA_closed` and only `propext`
  for `delta_table_7_40`) ---
  the 34-integer table discharged by `decide`
  (`delta_table_7_40`), giving `delta_bound_all`, and the
  complete large-base closure `trackA_closed`: no solution
  $\mathrm{repunit}\ a\ (2m_0+1) = \mathrm{repunit}\ b\ 3$
  with $a \ge 40$ and $m_0 \ge 7$, i.e. odd $M \ge 15$.
- **`h1_complete_jay.lean`** (228 lines, no `sorry`;
  second kernel check of the assembled 7262-line file
  passed with exit status 0, no errors, and standard
  axioms for all six principal declarations, recorded in
  `h1_complete_check2.log`) --- final assembly. The algebraic bridges between
  the repunit, geometric
  $(a-1)(b^2+b+1)+1 = a^M$, and quadratic forms; inline Runge
  squeezes excluding $M = 5$ for $a \ge 3$ and $M = 7, 9$ for
  $a \ge 40$ by consecutive-square comparison; and
  `h1_complete` / `h1_complete_geom`, which combine
  `trackA_closed`, `trackB_closed`, and the inline squeezes to
  reduce H1 to a three-field interface `TrackCMain` carrying
  three boundary theorems: $a = 2$ (Ramanujan-Nagell,
  established upstream, giving $(b, M) = (5, 5)$ and
  $(90, 13)$), $M = 11$ at $a \ge 40$, and $M = 13$ at
  $a \ge 40$ (the last two proved in `runge2.lean` in this
  repository, Section 4.1). The interface is a hypothesis
  of `h1_complete` and `h1_complete_geom` in this file;
  it is instantiated in `trackC_wiring.lean`, and the
  assembled 8806-line file has been rechecked with no
  errors and standard axioms, closing H1 unconditionally
  (`h1_unconditional_check2.log`).

- **`h2_free_kills.lean`** (320 lines; extracted,
  token-verified, **unchecked --- kernel check pending**) ---
  H2 universal exclusions and the quadratic bridge. In this
  file the letters are $(x, y) = (b, a)$ in the notation of
  Section 1, so a solution is written
  $b^2 + b + 1 = R_{2t}(a)$ with $a \ge 2$ and $t \ge 2$.
  The stated contents are the even-length factorisation
  $$R_{2t}(a) = (a^t + 1)\,R_t(a),$$
  the quadratic-order equation
  $$(a - 1)(2b + 1)^2 + (3a + 1) = 4a^{2t},$$
  and the exclusions: $a$ is even; $a \not\equiv 1 \pmod 3$
  (with parity, $a \not\equiv 4 \pmod 6$);
  $a \equiv 2 \pmod 3$ forces $t$ odd, the proof using the
  prime-factor obstruction at primes $p \equiv 2 \pmod 3$
  via $\left(\frac{-3}{p}\right) = -1$; $9 \nmid a^t + 1$;
  and $a - 1$ is not a square. These are statements of the
  extracted file, not checked results, until the pending
  kernel check passes.
- **`h2_trackB_engine.lean`** (530 lines; extracted,
  token-verified, **unchecked --- kernel check pending**) ---
  the H2 Track B engine in the quadratic order
  $\mathcal{O}_a$, importing `quad_ideal_bridge.lean`,
  `hensel_split.lean`, and `h2_free_kills.lean`, with the
  same letter convention $(x, y) = (b, a)$. The stated
  contents are: $N(\gamma) = (a - 1)a^{2t}$ on a solution
  of $(a - 1)(2b + 1)^2 + (3a + 1) = 4a^{2t}$; no element
  $\zeta \in \mathcal{O}_a$ has $N(\zeta) = a - 1$;
  aligned branches and prime-power bases $a = p^e$ are
  excluded (`h2_aligned_impossible_core`,
  `h2_prime_power_impossible`), in particular every
  $a = 2^e$ without recourse to Ramanujan-Nagell; on a
  non-aligned split $a = AB$ with $a$ even, elements
  $\eta$ and $\rho = \eta^2/(a - 1)$ are constructed with
  $$N(\eta) = (a - 1)A^{4t}, \qquad N(\rho) = A^{8t};$$
  and a one-element Rule A exclusion
  (`h2_ruleA_kill_core`, `h2_ruleA_kill_pos`,
  `h2_ruleA_kill_neg`) applies to any split carrying an
  element $\psi_0$ of norm $A^d$ in the corresponding
  congruence ideal with $8 \nmid d$, with no class-group
  input and no Gauss reduction. As with
  `h2_free_kills.lean`, none of this is claimed as proved
  until the pending kernel check passes.

- **`h2_trackB_ruleB.lean`** (605 lines; extracted from PDF,
  **unchecked --- kernel check pending**) --- H2 Rule B
  collapse and the pronic $p$-adic stride kill, importing
  `quad_ideal_bridge.lean`, `hensel_split.lean`,
  `qadic_aligned.lean`, `h2_free_kills.lean`, and
  `h2_trackB_engine.lean`, with letters $(x, y) = (b, a)$.
  The stated contents are `h2_pronic_y_ne_pm_one`, excluding
  $(\Psi\Phi^\ell).y = \pm 1$ for $\ell \ge 1$ under a
  prime $p \ge 3$, a stride $r$ with
  $\Phi^r \equiv \langle 1, 0\rangle \pmod{p^2}$,
  $p \nmid (\Psi\Delta).y$, and no intermediate residue hit
  modulo $p^2$, by exact $p$-adic valuation of the binomial
  expansion; and `h2_ruleB_collapse_core`, collapsing
  $\gamma = \zeta\Psi\Phi^\ell$ with $N(\zeta) = 1$ from
  $t = m(2\ell + 1)$ and exact generators of norms
  $(a - 1)A^{4m}$ and $A^{8m}$. The header also names
  gcd and pronic kill wrappers and a certificate generator
  for bases $2 \le a \le 60$; those wrappers and the
  generator are not in the extracted file, and nothing in
  this file is claimed as proved until the pending kernel
  check of the assembled imports passes.

- **`h2_free_aligned.lean`** (444 lines; **check in
  progress --- not yet green**) --- H2 free kills and the
  aligned collapse in Jay notation
  $R_{2t}(a) = b^2 + b + 1$, concatenated after
  `quad_ideal_bridge.lean` and `hensel_split_full.lean`
  in the check assembly `h2_free_aligned_check.lean`
  (3031 lines). The stated contents are the parity
  exclusion ($a$ odd impossible), $a \not\equiv 1
  \pmod 3$, $a \equiv 2 \pmod 3$ forcing $t$ odd and
  $a \not\equiv 8 \pmod 9$, $a - 1$ not a square, the
  norm identity for `gammaElt` on an H2 solution, and
  the aligned collapse (`aligned_impossible_pos`,
  `aligned_impossible_neg`, `prime_power_impossible_h2`)
  excluding every prime-power base $a = p^e \ge 3$ with
  no Ramanujan-Nagell input. Check status at commit
  time: check 1 failed with 19 errors
  (`h2_free_aligned_check1.log`); check 2 failed with
  5 errors (`h2_free_aligned_check2.log`), with
  `not_odd_a`, `not_a_mod_nine_eq_eight`, and
  `not_square_a_sub_one` already depending only on the
  standard axioms and the remaining declarations still
  carrying `sorryAx`; check 3 was running. Nothing in
  this file is claimed as proved until a check passes.
  The Track B and Rule B check assemblies
  `h2_trackB_check.lean` (3425 lines) and
  `h2_trackB_ruleB_check.lean` (4963 lines) are likewise
  committed as checking scaffolding with no completed
  check log yet.

- **`h2_n6_chabauty.lean`** (301 lines; **committed before
  check --- not yet green**) --- Path 1A for length
  $2t = 6$ ($t = 3$): a solution of
  $x^2 + x + 1 = R_6(y)$ lies on the genus-2 curve
  $C_3 : x^2 + x = y^5 + y^4 + y^3 + y^2 + y$, with claimed
  $\operatorname{rank} J(C_3)(\mathbb{Q}) = 1 < g = 2$ so
  Chabauty--Coleman applies. The file separates three
  layers: (1) finite certificates to be verified in Lean ---
  discriminant factorisation
  $2^8 \cdot 3^5 \cdot 23 = 1430784$ and its prime divisors,
  smoothness at $p = 2$, exact counts $\#C_3(\mathbb{F}_p)$
  and $\#C_3(\mathbb{F}_{p^2})$ for $p \in \{2, 5, 7, 11\}$
  by enumeration over $\mathbb{F}_p$ and explicit
  $\mathbb{F}_p[\sqrt{d}]$ / $\mathbb{F}_4$ models, Jacobian
  orders $7, 23, 24, 109$ with $\gcd = 1$ torsion arithmetic,
  and local-kill data ($11$ nonsquare mod $23$, $2$ nonsquare
  mod $3$, $g \equiv (z-1)^2(z+1)^3 \pmod 3$,
  $g(9) \equiv g'(9) \equiv 0 \pmod{23}$,
  $g(-3) = 1$, $g(-1) = 3$, $g(0) = 4$); (2) labelled
  hypotheses as explicit structure fields, not axioms ---
  the discriminant value itself, class number, integral
  basis and units of $K = \mathbb{Q}[z]/(g)$, exact
  $\dim \operatorname{Sel}^{(2)}(J(C_3)/\mathbb{Q}) = 1$,
  the rank--Selmer bound, $\operatorname{rank} \ge 1$, and
  the Chabauty--Coleman conclusion, none of which Mathlib
  currently supports for genus-2 Jacobians; (3) elementary
  consequences --- $\operatorname{rank} = 1 < 2$, affine
  rational points contained in $\{(0,0), (0,-1)\}$, and
  conditional closure of $n = 6$. Nothing in this file is
  claimed as proved until its kernel check passes, and
  $n = 6$ is not closed unconditionally until layer (2) is
  formalised.

- **`c3_mod13_sieve.lean`** (184 lines; **committed before
  check --- not yet green**) --- Module 1 of the four-module
  formalisation of the $n = 6$ ($t = 3$) Chabauty--Coleman
  proof for $C_3 : v^2 = u^5 + 4u^4 + 16u^3 + 64u^2 + 256u
  + 256$. Explicit $\mathbb{F}_{13}$ polynomial arithmetic
  on coefficient lists and Cantor composition/reduction for
  reduced Mumford divisors mod $13$, where
  $v^2 = u^5 + 4u^4 + 3u^3 + 12u^2 + 9u + 9$. Stated
  theorems: `c3_mod13_ord_26` ($D_0 = [(0,3) - \infty]$ has
  exact order $26$ in $J(C_3)(\mathbb{F}_{13})$),
  `c3_mod13_orbit_curve_pts` (the only finite
  $\mathbb{F}_{13}$ points whose divisor lies in
  $\langle D_0 \bmod 13 \rangle$ are $(0,3)$ and $(0,10)$,
  so $13$ of the $16$ residue disks are empty), both by
  `decide`, and `padic13_tail_strict`
  ($13^e \mid n$, $n \ge 2$, $k \ge 1$ imply
  $nk \ge k + e + 1$), the ultrametric tail inequality
  replacing Strassmann's theorem on the three simple-zero
  disks $\infty$, $(0,3)$, $(0,10)$ where
  $\bar\omega = (4 + u)\frac{du}{2v} \not\equiv 0$.
  Check 1 is queued behind the running H2 checks; nothing
  here is claimed as proved until it passes with standard
  axioms only. Modules 2--4 (Jacobian via `ClassGroup`,
  algebraic 2-Selmer, 13-adic formal logarithm) are not yet
  written, so $n = 6$ is not closed by this file alone.

### 4.3 Remaining formalization work for H1

None. The `TrackCMain` interface is instantiated in
`trackC_wiring.lean` and the assembled 8806-line file has
passed kernel checking with no errors, no `sorry`, and
standard axioms for `trackCMain_inst`,
`h1_unconditional`, and `h1_unconditional_geom`
(`h1_unconditional_check2.log`). Remaining work is
submission packaging (Section 5) and cases H2 and H3.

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

For **H2** ($N = 3$, $M = 2t$ even, $t \ge 2$), the
$t = 2$ leaf ($M = 2t = 4$, upstream `R1.H2.R2.H1`) is
closed on this branch by `h2_r2_h1.lean` (Section 4.1):
its check is green, with exit status 0, no errors, no
`sorry`, and standard axioms. The case $t \ge 3$ remains
open. In general the open branches are
$a \equiv 0 \pmod 6$ and $a \equiv 2 \pmod{18}$.

Two H2 files have now been extracted in token-verified
form and committed to this branch ahead of kernel
checking (Section 4.2): `h2_free_kills.lean` (320 lines),
stating the factorisation $R_{2t}(a) = (a^t + 1)R_t(a)$,
the bridge $(a - 1)(2b + 1)^2 + (3a + 1) = 4a^{2t}$, and
the universal exclusions $2 \mid a$,
$a \not\equiv 1 \pmod 3$, $a \equiv 2 \pmod 3 \Rightarrow
2 \nmid t$, $9 \nmid a^t + 1$, and $a - 1 \ne c^2$; and
`h2_trackB_engine.lean` (530 lines), stating the Track B
engine in $\mathcal{O}_a$: $N(\gamma) = (a - 1)a^{2t}$,
the impossibility of $N(\zeta) = a - 1$, exclusion of
aligned branches and of prime-power bases $a = p^e$, the
elements $\eta$, $\rho$ with $N(\eta) = (a - 1)A^{4t}$
and $N(\rho) = A^{8t}$ on a non-aligned split $a = AB$,
and the one-element Rule A exclusion when a norm-$A^d$
element exists with $8 \nmid d$. The kernel check of
both files is pending; until it passes with no errors,
no `sorry`, and axioms contained in
{`propext`, `Classical.choice`, `Quot.sound`}, these
statements carry the status of extracted, unchecked
formalization, and no H2 result beyond the $t = 2$ leaf
is claimed.

Conditional on that check passing, the residual problem
is the large-$a$ wall: no bound of the form $a \le a_0$,
and no exclusion of general large $a$ in the branches
$a \equiv 0 \pmod 6$ and $a \equiv 2 \pmod{18}$ at
$t \ge 3$, is presently available, and neither extracted
file supplies one. Planned approaches include descents at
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

### H2 Track B closure files (pre-check commit)

`h2_trackB_helpers.lean` (551 lines), `gen_h2_trackB_certs.py`
(527 lines) and the generated `h2_trackB_closed.lean` (1,334
lines) aim to close every H2 base $2 \le y \le 60$ for even
$n = 2t \ge 4$: 9 Rule A splits, 4 Rule B GCD splits, 6 Rule B
pronic splits, and the remaining bases by parity, mod-3,
prime-power, mod-9 and bad-prime kills. The generator
self-verifies all 19 splits in Python. **Lean check pending at
this commit; nothing is claimed proved until the assembled
check passes with standard axioms only.**

### C4 (`n = 8`, `t = 4`) Chabauty files — added before check, not yet green

- `c4_mod5_sieve.lean` (195 lines): explicit `ZMod 5` Cantor arithmetic for
  $v^2 = F_8(u)$, $D_0 = [(0,64)-\infty]$.  `decide` theorems stated:
  $\operatorname{ord}_5(D_0) = 53$ and the only finite $C_4(\mathbb{F}_5)$
  points in $\langle D_0 \bmod 5\rangle$ are $(0,4)$ and $(0,1)$, plus the
  5-adic tail inequality.  Orbit cross-checked in Python; Lean check queued
  behind the current H2 checks.  Nothing claimed proved until green.
- `h2_n8_chabauty.lean` (223 lines): verified finite certificates
  (discriminant factorisations, $\#C_4(\mathbb{F}_p) = 3,4,5,10$,
  $\gcd(11,32)=1$, bad-prime data at $23$ and $282809$) plus explicitly
  labelled Selmer/Chabauty hypotheses — including $h_{K_8}=1$ **pending
  `bnfcertify`** — and the conditional $n=8$ consequence.  Not yet checked.

### C_t algebraic core (`h2_ct_algebra.lean`) — added before check, not yet green

- `h2_ct_algebra.lean` (45 lines): algebraic identities behind the
  uniform $p = 2$ valuation trap for the family
  $C_t : x^2 + x = y^{2t-1} + \dots + y$ (genus $t-1$), with
  $K_{2t} = \mathbb{Q}[z]/(g_{2t}(z))$,
  $g_{2t}(z) = z^{2t-1} + 4(z^{2t-2} + \dots + 1)$.
  Theorems stated: `quad_plus_three_eq`
  ($4(x^2+x+1) = (2x+1)^2+3$), `neg_three_sub_mul_geom`
  ($(-3-z)\sum_{i<m} z^i = 1-(z+4)\sum_{i<m} z^i$, showing $-3-z$
  inverts $\sum_{i<2t-1} z^i$ modulo $g_{2t}$), and
  `g_even_poly_rewrite`
  ($g_{2t}(z) = (z+4)\sum_{i<2t-1} z^i - 3$).
  Queued last (item 7) in `h2_check_queue.md`, behind the current
  H2 checks.  **Lean check pending at this commit; nothing is
  claimed proved until it passes with standard axioms only.**


## Architecture A / C5 (n = 10) — added before check, 2026-12-17

New files, checks pending (queue items 8-10 in `h2_check_queue.md`),
nothing claimed proved until green with standard axioms:

- `c5_mod3_sieve.lean`: explicit $\mathbb{F}_3$ Cantor arithmetic for
  $C_5$ (genus 4), $D_0=[(0,1)-\infty]$, cyclotomic
  $D_3=(u^2+u+1,1)$; `decide` theorems
  $\operatorname{ord}(D_0)=9$, $\operatorname{ord}(D_3)=36$, only
  $(0,1),(0,2)$ among finite $\mathbb{F}_3$-points in
  $\langle D_0,D_3\rangle$. Independent Python verification gives
  $|\langle D_0,D_3\rangle|=72$, not $36$ as claimed in the source
  theory, so the odd-index reduction-image step is flagged open.
- `h2_p2_trap_core.lean`: algebraic core of the uniform $p=2$
  valuation trap: correct unit identity $(-3-z)S_m=1-g_m(z)$,
  Eisenstein data, slot count $2t-(t-1)-2=t-1$, norm congruences.
  Notes `h2_ct_algebra.lean` theorems 2-3 are false as stated.
- `h2_architectureA_hypotheses.lean`: labelled hypotheses (p=2 trap,
  Selmer dimension $\tau(2t-1)-1$, class-group control, Chabauty)
  with elementary consequences; no axioms.
