# The Even-Length Case of the Goormaghtigh Equation

**Left to Solve problem:** `Goormaghtigh.goormaghtigh_conjecture.R1.H2`

## Status, theory, and theorems for $R_{2t}(a) = R_3(b)$

### Abstract

This branch records work on the even-length case of the Goormaghtigh
equation: a repunit of even length $2t \ge 4$ in base $a$ equalling a
three-digit repunit in a larger base $b$,

```math
R_{2t}(a) \;=\; \frac{a^{2t}-1}{a-1} \;=\; b^2+b+1 \;=\; R_3(b),
\qquad 2 \le a < b,\;\; t \ge 2.
```

The case $t = 2$ is proved unconditionally in Lean 4 and kernel-checked
with only the standard axioms. For $t \ge 3$ the problem is **open** in
full generality. What is established here is a layered reduction: a set
of universal congruence and factorisation kills; a quadratic-order
(Track B) certificate scheme designed to close every base $2 \le a \le 60$
for all even lengths simultaneously; fixed-exponent Chabauty–Coleman
analyses at $t = 3$ ($n = 6$) and $t = 4$ ($n = 8$) carried out
mathematically, with their finite, decidable parts formalised; and a
precise identification of the remaining obstruction — the
$\ell = 0$ wall for large balanced composite bases. Several classical
attack routes are proved or shown to be dead ends for this wall, and are
documented as such. Conditionally on an effective $abc$ theorem
(Theorem A of the December 2026 manuscript, taken here only as a
labelled hypothesis), the Pell triple below reduces the wall to an
explicit finite box; a Witt-length audit of that manuscript's
Lemma 3.2 is recorded in §5.1. Nothing in this document claims a
complete proof of the even-length case.

**Credit.** Theorem guidance for the Track B, Chabauty, Architecture A,
effective-$abc$, and Witt-audit directions: Gemini (Google) Neon High.

**Verification convention.** A result is called *Lean-green* only when a
completed Lean check log shows zero errors and the declaration depends
only on the axioms `propext`, `Classical.choice`, and `Quot.sound`.
Results proved on paper or verified by exact computer algebra but not
yet kernel-checked are labelled *mathematical* or *computational*.
Conjectural or externally supplied claims not yet independently verified
are labelled *unverified*. Files committed before their checks complete
are labelled *unchecked*; their presence in the repository is not a
proof claim.

---

## 1. The equation and its reformulations

Write $R_n(a) = 1 + a + \dots + a^{n-1}$. Throughout, $a$ denotes the
smaller base (longer length $2t$) and $b$ the larger base (length $3$).
In the reduction tree of the Goormaghtigh conjecture this is hypothesis
**R1.H2**; note that the desk files for R1.H1 and R1.H2 use the opposite
letter convention ($x = b$, $y = a$), and all statements below are
translated into the $(a, b, t)$ convention.

Two reformulations drive everything that follows.

**Factorisation.** Since the length is even,

```math
R_{2t}(a) \;=\; R_t(a)\,\bigl(a^t + 1\bigr) \;=\; b^2 + b + 1. \qquad (\text{1})
```

**Quadratic form.** Clearing denominators in
$(a-1)(b^2+b+1) = a^{2t} - 1$ and completing the square in $b$ gives

```math
(a-1)(2b+1)^2 + (3a+1) \;=\; 4a^{2t},
\qquad\text{equivalently}\qquad
\bigl(2a^t\bigr)^2 - (a-1)(2b+1)^2 \;=\; 3a+1. \qquad (\text{2})
```

Equation (2) is a norm equation in the quadratic order
$\mathcal{O}_a = \mathbb{Z}[\omega_a]$ of discriminant
$D = -(a-1)(3a+1)$ used in §4, and, for fixed $t$, a hyperelliptic
curve used in §5.

The known Goormaghtigh numbers $31 = R_5(2) = R_3(5)$ and
$8191 = R_{13}(2) = R_3(90)$ have odd length, so the even-length case
is expected to have **no solutions at all**: the target theorem is that
$R_{2t}(a) = b^2+b+1$ has no solutions with $2 \le a < b$ and $t \ge 2$.

---

## 2. What is proved

### 2.1 The case $t = 2$ ($n = 4$): Lean-green

**Theorem 1** (`h2_r2_h1.lean`, `no_sol_t2`, `H1`; check 4 green,
standard axioms only).
*There are no natural numbers $1 \le a < b$ with
$b^2 + b + 1 = R_4(a) = a^3 + a^2 + a + 1$.*

*Proof.* Rearranging,
$(b-a)(b+a+1) = a^3$. The two factors are coprime: any common divisor
divides their sum $2b+1$ and difference $2a+1$, and a short gcd
computation using $(b-a)(b+a+1) = a^3$ shows the gcd is $1$. Coprime
factors of a cube are cubes, so $b - a = u^3$ and $b + a + 1 = v^3$
with $uv = a$ and $v > u \ge 1$. Subtracting,
$v^3 - u^3 = 2a + 1 = 2uv + 1$. But $v^3 - u^3 - 2uv - 1$ is
increasing in $v$ for $v > u$, and already at $v = u+1$ it equals
$u^2 + u > 0$ — a contradiction. $\square$

This closes the leaf R1.H2.R2.H1 of the reduction tree, with hypotheses
strictly weaker than the leaf requires (no parity or lower-bound
assumptions on $a$ are needed).

### 2.2 Universal free kills: Lean-green (check 5)

The free kills below are formalised in `h2_free_aligned.lean`
(446 lines) and are **Lean-green**: `h2_free_aligned_check5.log`
shows 0 errors (linter/deprecation warnings only), and
`not_odd_a`, `not_a_mod_three_eq_one`,
`odd_t_of_a_mod_three_eq_two`, `not_a_mod_nine_eq_eight`, and
`not_square_a_sub_one` each depend only on the standard axioms
`propext`, `Classical.choice`, and `Quot.sound`. That is: $a$ odd is
impossible, $a \equiv 1 \pmod 3$ is impossible, $a \equiv 2 \pmod 3$
forces $t$ odd and $a \not\equiv 8 \pmod 9$, and $a - 1$ a perfect
square is impossible (in particular $a = 2$). The two refinements in
items 3--4 below ($3 \nmid t$ and the bad-prime divisor kill) are also
**Lean-green** in standalone `h2_free_kills.lean`
(`h2_free_kills_check2.log`, 0 errors, standard axioms only).

**Theorem 2** (free kills). *Let $R_{2t}(a) = b^2+b+1$ with $a \ge 2$,
$t \ge 2$. Then:*

1. *$a$ is even.* (Parity: $b^2+b+1$ is odd, while for odd $a$ the
   factor $a^t+1$ in (1) is even.)
2. *$a \not\equiv 1 \pmod 3$.* (If $a \equiv 1 \pmod 3$ then
   $a^t + 1 \equiv 2 \pmod 3$, so $a^t+1$ has a prime divisor
   $p \equiv 2 \pmod 3$; but every prime divisor of $b^2+b+1$ is $3$ or
   $\equiv 1 \pmod 3$, since $-3$ must be a quadratic residue mod $p$.)
3. *If $a \equiv 2 \pmod 3$ then $t$ is odd, $3 \nmid t$ is forced by
   the same Eisenstein argument applied one level up, and
   $a \not\equiv 8 \pmod 9$* (since $9 \nmid a^t+1$ for odd $t$ when
   $a \equiv 2 \pmod 3$: $v_3(a^t+1) = v_3(a+1)$ by LTE, and
   $a \equiv 8 \pmod 9$ would force $9 \mid a^t + 1 \mid b^2+b+1$,
   impossible as $b^2+b+1 \not\equiv 0 \pmod 9$).
4. *No prime $p \equiv 2 \pmod 3$ divides $a^t + 1$; for odd $t$, none
   divides $a+1$.* This kills e.g. $a \in \{8, 14, 26, 32, 44, 50\}$
   in the surviving congruence classes.
5. *$a - 1$ is not a perfect square.* (If $a - 1 = c^2$, equation (2)
   factors as
   $\bigl(2a^t - c(2b+1)\bigr)\bigl(2a^t + c(2b+1)\bigr) = 3a+1$,
   but the second factor exceeds $3a+1$ for $t \ge 2$.)

Consequently every solution has $a \equiv 0 \pmod 6$ or
$a \equiv 2 \pmod 6$ with $t$ odd, $3 \nmid t$, $a \not\equiv 8 \pmod 9$, and no bad prime dividing $a+1$; in $[2, 60]$ the survivors
of the congruence kills alone are $a \equiv 0 \pmod 6$ together with
$\{2, 20, 38, 56\}$.

### 2.3 Aligned collapse and prime-power bases: Lean-green (check 5)

Equation (2) says that the element $\gamma_u \in \mathcal{O}_a$
attached to a solution (with $\gamma_u$'s second coordinate equal to
$\pm 1$) has norm

```math
N(\gamma_u) \;=\; (a-1)\,a^{2t}. \qquad (\text{3})
```

**Theorem 3** (aligned collapse; `h2_free_aligned.lean`,
`aligned_impossible_pos/neg`, `prime_power_impossible_h2`).
*If a prime power $p^e \parallel a$ is "aligned" — the prime ideals
above $p$ in $\mathcal{O}_a$ do not split the factorisation of
$(\gamma_u)$ — then no solution exists. In particular there is no
solution with $a = 2^e$ for any $e \ge 1$, and the aligned branch of
every composite base is impossible.*

The mechanism is that alignment forces a square to divide a quantity
whose exact valuation is odd, contradicting (3) together with the
coordinate condition. This disposes of all prime-power bases
$2, 4, 8, 16, 32, \dots$ without any appeal to Ramanujan–Nagell-type
results. This aligned/prime-power kill is **Lean-green** in the same
check 5: `prime_power_impossible_h2` (every prime power
$a = p^e \ge 3$, $t \ge 2$, via `aligned_impossible_pos/neg`) depends
only on `propext`, `Classical.choice`, and `Quot.sound`, with 0 errors
in `h2_free_aligned_check5.log`; $a = 2$ is already killed by
`not_square_a_sub_one` above.

---

## 3. Track B: the quadratic order and finite-base certificates

### 3.1 Setup

For a non-aligned split $a = AB$ with $\gcd(A, B) = 1$, $A, B > 1$,
let $\mathfrak{A}, \mathfrak{B}$ be the prime-ideal factors of $A, B$
in $\mathcal{O}_a$ and $\mathfrak{R}_{a-1}$ the ramified ideal above
$a-1$, with $\mathfrak{R}_{a-1}^2 = (a-1)$. The factorisation of
$(\gamma_u)$ and the unit group $\mathcal{O}_a^\times = \{\pm 1\}$
(for $|D| = (a-1)(3a+1) > 4$) force the class-group relation

```math
[\mathfrak{A}]^{4t} \;=\; [\mathfrak{R}_{a-1}]
\qquad\text{in } \mathrm{Cl}(\mathcal{O}_a), \qquad (\text{4})
```

where $[\mathfrak{R}_{a-1}]$ has order $2$. Writing
$\mathrm{ord}([\mathfrak{A}]) = 8m$ when $8 \mid \mathrm{ord}([\mathfrak{A}])$, (4) forces $t = m(2\ell+1)$ for some
$\ell \ge 0$ and a collapse

```math
\gamma_u \;=\; \pm\, \Psi \Phi^{\ell}, \qquad (\text{5})
```

where $\Psi$ generates
$\mathfrak{R}_{a-1}\mathfrak{A}^{2m}\bar{\mathfrak{B}}^{2m}$
(norm $(a-1)a^{2m}$) and $\Phi$ generates
$\mathfrak{A}^{4m}\bar{\mathfrak{B}}^{4m}$ (norm $a^{4m}$), with
$\Psi^2 = \pm (a-1)\Phi$.

### 3.2 Rules A and B

**Rule A** ($8 \nmid \mathrm{ord}([\mathfrak{A}])$). Then (4) is
impossible. Formally (`h2_trackB_engine.lean`, `h2_ruleA_kill_core`
and sign variants) a single explicit element $\psi_0$ of norm $A^d$
with $8 \nmid d$ certifies the kill; no Gauss reduction or
non-principality certificate is needed. This closes the splits at
$a \in \{18, 24, 36, 38, 48, 60\}$ among bases $\le 60$.

**Rule B** ($8 \mid \mathrm{ord}([\mathfrak{A}])$, so (5) applies).
Two sub-kills:

- *GCD kill.* If a common divisor $g \ge 2$ divides both coordinates
  entering $(\Psi\Phi^\ell).y = \pm 1$ — concretely when
  $\gcd(8t, 8m) \mid 4t$ fails in the Bézout sense, or strict divisors
  $g \in \{8, 16\}$ are certified non-principal — the coordinate
  condition is impossible. This closes $a = 30$ ($A = 2, 3$),
  $a = 42$ ($A = 3$), $a = 54$ ($A = 2$).
- *Pronic stride kill.* For pronic bases $a = k(k+1)$ ($m = 1$),
  $\Psi = \gamma_u$ at $\ell = 0$ corresponds to the trivial solution
  $R_2(a) = a+1 = k^2+k+1$, so $\ell \ge 1$ must be excluded
  directly. A $p$-adic stride argument
  (`h2_trackB_ruleB.lean`, `h2_pronic_y_ne_pm_one`) shows
  $(\Psi\Phi^\ell).y \ne \pm 1$ for all $\ell \ge 1$: writing
  $\ell = rq + j$ with $\Phi^r \equiv \langle 1, 0\rangle \pmod{p^2}$
  for a chosen prime $p \mid 2k+1$, the residue table forces $j = 0$,
  and the binomial expansion of $\Psi(\Phi^r)^q$ then has a leading
  term of exact $p$-valuation $v_p(q) + 2$ dominating all higher terms.
  This closes $a \in \{6, 12, 20, 30, 42, 56\}$ (the $A = 5$ and
  $A = 7$ splits of $30$ and $42$ respectively).

**Theorem 4** (Track B closure, **Lean-green**: `h2_trackB_closed.lean`
via `h2_trackB_closed_check.lean`, `h2_trackB_closed_check2.log`,
0 errors, 0 `sorry`, standard axioms only).
*Every base $2 \le a \le 60$ admits no solution to
$R_{2t}(a) = b^2+b+1$ for any $t \ge 2$.*

The 59 bases partition as: 30 odd bases (Theorem 2.1); 10 bases
$\equiv 4 \pmod 6$ (Theorem 2.2); prime powers $2, 8, 32$ (Theorem 3);
$a = 26$ (Theorem 2.3, mod 9); $a \in \{14, 44, 50\}$ (Theorem 2.4,
bad prime); and 19 non-aligned splits closed by Rules A and B above
(9 Rule A, 4 Rule B GCD, 6 Rule B pronic).

### 3.3 Two universal collapses: Lean-green (`h2_pronic_universal.lean`)

Both structural collapses below are now formalised and **Lean-green**
in `h2_pronic_universal.lean` (verified via
`h2_pronic_universal_check.lean`, `h2_pronic_universal_check1.log`,
0 errors, 0 `sorry`, standard axioms only):

1. `psi_y_dvd_phi_y` and `psi_y_dvd_pow_seq`: from
   $\Psi^2 = \pm(a-1)\Phi$ and $\Psi \in \mathfrak{R}_{a-1}$ one
   gets $\Psi.y \mid \Phi.y$, hence by (5) and induction
   $\Psi.y \mid (\Psi\Phi^\ell).y$ for all $\ell \ge 0$, so
   $|\Psi.y| \ge 2$ kills every $\ell \ge 0$ at once.
2. `h2_pronic_universal_non_wieferich` and
   `h2_pronic_quadElt_non_wieferich`: for every pronic base
   $a = k(k+1)$ ($k \ge 2$) and any odd prime $p \mid 2k+1$ that is
   non-Wieferich ($p^2 \nmid 2^{p-1}-1$), $(\Psi\Phi^\ell).y \ne \pm 1$
   for all $\ell \ge 1$. The only possible exceptions have $2k+1$
   composed exclusively of Wieferich primes ($1093, 3511, \dots$).

---

## 4. Fixed exponents: Chabauty–Coleman at $t = 3$ and $t = 4$

For fixed $t$, equation (2) defines the hyperelliptic curve

```math
C_t : \; x^2 + x \;=\; y^{2t-1} + y^{2t-2} + \dots + y,
\qquad g(C_t) = t - 1,
```

with known rational points $\{\infty, (0,0), (0,-1)\}$ only. A solution
of the even-length equation at exponent $t$ gives a further rational
point. When $\mathrm{rank}\, J(C_t)(\mathbb{Q}) < g(C_t)$,
Chabauty–Coleman applies. Mathlib currently has no hyperelliptic
Jacobians, Coleman integration, or genus-$\ge 2$ descent, so the
formalisation strategy is: kernel-check every finite, decidable
ingredient (point counts, Cantor orbit sieves, valuation tail bounds),
and carry the descent/Chabauty inputs as explicitly labelled hypotheses
until elementary certificates replace them.

### 4.1 $t = 3$ ($n = 6$, genus 2): mathematical, formalisation partial

The curve $C_3 : x^2+x = y^5+y^4+y^3+y^2+y$ has discriminant
$2^8 \cdot 3^5 \cdot 23$, is smooth at $p = 2$, and has bad primes
only $3$ and $23$. Corrected Jacobian orders (an earlier table with a
sign error in the $c_2$ coefficient is superseded; the file
`h2_n6_chabauty.lean` still contains the superseded values
$23, 24, 109$ and must be corrected before use) are

```math
\#J(C_3)(\mathbb{F}_p) = 7,\ 35,\ 120,\ 133,\ 208
\quad\text{for } p = 2,\ 5,\ 7,\ 11,\ 13,
```

so $\gcd(35, 120, 133) = 1$ and the torsion is trivial; the divisor
$D_0 = [(0,0) - \infty]$ has infinite order. A 2-Selmer computation on
$K = \mathbb{Q}[z]/(z^5+4z^4+4z^3+4z^2+4z+4)$ — class number $1$ via
explicit principal generators below the Minkowski bound $\approx 18.6$,
fundamental units $u_1 = -3-z$ and
$u_2 = \tfrac{1}{2}(-2-4z-4z^2-z^3)$, local kills at $p = 23, 3, 2$ —
gives $\dim_{\mathbb{F}_2} \mathrm{Sel}^{(2)}(J(C_3)/\mathbb{Q}) = 1$,
hence $\mathrm{rank}\, J(C_3)(\mathbb{Q}) = 1 < g = 2$ with odd index
$[J(\mathbb{Q}) : \mathbb{Z} D_0]$. At $p = 13$,
$\mathrm{ord}_{\mathbb{F}_{13}}(D_0) = 26$ and
$\#J(\mathbb{F}_{13}) = 208 = 2^4 \cdot 13$, so the odd-index argument
forces the reduction image to be exactly $\langle D_0 \bmod 13\rangle$;
only the three known points lie in it, emptying 13 of 16 residue
disks. The Coleman integral ratio from $26 D_0$ gives the annihilating
differential $\bar\omega = (4+u)\,\frac{du}{2v} \pmod{13}$, nonvanishing
on all three surviving disks, so each contains at most one rational
point.

**Theorem 5** (mathematical; not Lean-green).
$C_3(\mathbb{Q}) = \{\infty, (0,0), (0,-1)\}$; in particular
$x^2+x+1 = R_6(a)$ has no solutions.

The decidable core — Cantor arithmetic over $\mathbb{F}_{13}$ proving
$\mathrm{ord}(D_0) = 26$ and the orbit sieve, plus the 13-adic tail
inequality $nk \ge k + e + 1$ for $n \ge 2$, $13^e \mid n$ that
replaces Strassmann's theorem on simple-zero disks — is formalised in
`c3_mod13_sieve.lean` (**Lean-green**, Check 3
`c3_mod13_sieve_check3.log`: 0 errors, 0 `sorry`, standard axioms
only; `decide +kernel` for the orbit theorems, narrow Mathlib
imports). Module 1 of 4; Modules 2--4 (Jacobian via `ClassGroup`,
algebraic 2-Selmer, 13-adic formal logarithm) are not yet written.

### 4.2 $t = 4$ ($n = 8$, genus 3): largely verified computationally

For $C_4 : x^2+x = y^7+\dots+y$, independent exact computation
(brute-force point counts, Cantor arithmetic) confirms:
$\mathrm{disc} = -2^{12} \cdot 23 \cdot 282809$;
$\#C_4(\mathbb{F}_p) = 3, 4, 5, 10$ and
$\#J(C_4)(\mathbb{F}_p) = 11, 32, 106, 490$ for $p = 2, 3, 5, 7$;
torsion trivial ($\gcd(11,32) = 1$); orbit sieves at $p = 3$
($\mathrm{ord}_3(D_0) = 8$) and $p = 5$ ($\mathrm{ord}_5(D_0) = 53$)
leave exactly the three known disks. On the degree-7 field
$K_8 = \mathbb{Q}[z]/(z^7+4z^6+\dots+4)$ the integral basis
$\{1, z, z^2, z^3, z^4/2, z^5/2, z^6/2\}$ is proved maximal,
$d_{K_8} = -2^6 \cdot 23 \cdot 282809$, and $h_{K_8} = 1$ is proved by
explicit generators for all 49 prime ideals of norm $\le 258$
(Minkowski bound $257.7$). A third unit
$u_3 = -1+2z-2z^2+2z^3-z^4+\tfrac{1}{2}z^5+\tfrac{1}{2}z^6$ completes
$\{u_1, u_2, u_3\}$ with regulator $\approx 86.505$, and saturation
modulo squares is proved, so
$\mathcal{O}_{K_8}^\times/(\mathcal{O}_{K_8}^\times)^2$ is generated by
$\{-1, u_1, u_2, u_3\}$.

**Not yet verified:** the Coleman integral values (the claimed
$(2,1,1) \bmod 3$ direction must be $L/3 \bmod 3$ by valuation, and a
genuine Kedlaya-type computation is needed), the Selmer local kills for
$u_3$, and hence $\mathrm{rank}\, J(C_4)(\mathbb{Q}) = 1$ itself.
The $p = 5$ sieve core is formalised in `c4_mod5_sieve.lean`
(**Lean-green**, `c4_mod5_sieve_check1.log`) and the
labelled-hypothesis assembly in `h2_n8_chabauty.lean`
(**Lean-green**, `h2_n8_chabauty_check1.log`).

### 4.3 The family $\{C_t\}$ and Architecture A

Across $C_3, C_4$ and a computed $C_5$ ($n = 10$, genus 4, claimed
rank $2$, class-number certification pending), a uniform structure is
visible. The field $K_{2t} = \mathbb{Q}[z]/(z^{2t-1} + 4(z^{2t-2} + \dots + 1))$ is totally ramified at $2$ with uniformizer
$\pi = z^t/2$; $u_1 = -3-z$ is a universal norm-$1$ unit with
$(-3-z)(z^{2t-2}+\dots+1) = 1$; and the local image
$J(C_t)(\mathbb{Q}_2)/2J(C_t)(\mathbb{Q}_2)$ is trapped in the top
$t-1$ odd-valuation slots of
$\mathcal{O}_{K_{2t},2}^\times/(\mathcal{O}_{K_{2t},2}^\times)^2 \cong \mathbb{F}_2^{2t}$ (the "$p = 2$ valuation trap", proved on
paper for all $t \ge 2$; algebraic core **Lean-green** in
`h2_ct_algebra.lean` and `h2_p2_trap_core.lean`,
`h2_ct_algebra_check1.log` / `h2_p2_trap_core_check1.log`).
Cyclotomic divisors $d \mid 2t-1$, $d > 1$, contribute independent
generators, suggesting
$\mathrm{rank}\, J(C_t)(\mathbb{Q}) = \tau(2t-1) - 1 \ll g = t-1$
(conjectural in general). The obstruction to a uniform-in-$t$ theorem
is controlling $\mathrm{Cl}(K_{2t})[2]$ and non-cyclotomic units
uniformly in $t$, for which no method is known; Architecture A
therefore closes fixed exponents one at a time ($t = 2$ in Lean;
$t = 3, 4$ mathematically; $t = 5$ claimed), not the family.

---

## 5. The wall: what remains open

After §§2–4, the entire remaining content of R1.H2 is:

> **The $\ell = 0$ wall.** For balanced composite $a = AB \ge 62$
> ($a \equiv 0, 2 \pmod 6$, $\gcd(A,B) = 1$) with
> $\mathrm{ord}_{\mathrm{Cl}(\mathcal{O}_a)}(\mathfrak{A}) = 8m$,
> $m \ge 5$, prove $|\Psi.y| \ge 2$ for the generator $\Psi$ of
> $\mathfrak{R}_{a-1}\mathfrak{A}^{2m}\bar{\mathfrak{B}}^{2m}$ —
> equivalently, rule out $t = m$ with $\Psi.y = \pm 1$.

This is an open problem. The solution, if it existed, would sit at the
square-root barrier: $\alpha = \Psi/\bar\Psi$ is a unit-circle
$S$-unit of height $\approx m \log a$ with
$|\alpha - 1| \approx e^{-m \log a}$, exactly where Liouville/Roth
bounds lose a square root, and with $\ell = 0$ there is no power
$\Phi^\ell$ to feed a two-logarithm form. A Laurent (2008) two-log
bound does give the absolute estimate $t/m \le 20\,295$
($\ell \le 10\,147$) independent of $a$ and $m$ — in particular
$t \le 20\,295$ on the whole pronic family — but it is vacuous at
$\ell = 0$ and is not worth formalising for this problem.


### 5.1 Effective $abc$ on the Pell triple, and the Witt-length audit

The correct $abc$ triple for H2 is the Pell triple, not
$1+(a-1)(b^2+b+1)=a^{2t}$ (which has no power structure). With
$X=2b+1$,

```math
A=(a-1)X^2,\qquad B=3a+1,\qquad C=4a^{2t},\qquad A+B=C,
```

pairwise coprime for even $a$, and
$\mathrm{rad}(ABC)\le(a-1)X(3a+1)a$. Every solution is therefore an
exceptional $abc$ triple, with deficit
$\eta=1-\log\mathrm{rad}(ABC)/\log C$ satisfying
$\eta\ge0.0635$ for $t\ge3$ and $\eta\ge0.2324$ for $t\ge5$
($a\ge62$). *Conditional* on Theorem A of the effective-$abc$
manuscript at $\varepsilon=1/4$, the
$\mathrm{rad}(ABC)^{1+\varepsilon}$ branch is impossible and

```math
4a^{2t}\;\le\;\mathrm{tow}_6\!\left(5\cdot10^{15}\right),
```

so the wall becomes a finite (but unsearchable) box.
`h2_abc_reduction.lean` formalises exactly this bridge —
`effectiveABC_quarter_of_real` and
`h2_wall_bounded_by_effective_abc` (even $a\ge8$, $t\ge5$; desk
letters $y=a$, $x=b$) — with Theorem A as the labelled hypotheses
`EffectiveABCReal`/`EffectiveABCQuarter`. It is **Lean-green**
(`h2_abc_reduction_check1.log`, standard axioms only); Theorem A itself
is not proved in the file.

Can the tower constant be crushed by shrinking the Witt length $s$
in the manuscript's Lemma 3.2 for the H2 power pair $(X^2,a^{2t})$?
The audit recorded in `h2_plan.md` and `h2_witt_audit.lean`
(**Lean-green**, `h2_witt_audit_check1.log`, standard axioms only) says:
no at tiny $s$, yes by one exponential level at large $s$ — all
*unverified* beyond the elementary rational certificates in the file.

- $s=2$ ceiling: exact finite-field linear algebra in
  $W_2(\mathbb{F}_p)$ caps $\alpha_{\max}=2/5=0.4000$
  ($p=3,5$ attain it; $p=7$: $8/21$; $p=11$: $13/33$), below the
  $0.4348$ needed at $2t=10$ and below the strict $0.4000$
  threshold as $t\to\infty$.
- The energy weight $\phi(j)=j$ is forced: Witt-multiplication
  preservation needs $\phi$ at least linear, simplex concentration
  needs $\sum 1/\phi(j)$ divergent, i.e. $\phi$ at most linear.
  Fluctuations therefore decay like $1/\log s$.
- Replacing the manuscript's fourth-moment bound by the exact
  Gumbel-simplex volume gives claimed
  $s_{\min}\approx1.8\times10^6$ ($t\ge5$),
  $\approx9.1\times10^4$ ($t\ge6$), $\approx512$–$1670$ (large
  $t$), versus $s=2^{4\cdot10^9}$ in the manuscript at
  $\eta=1/4$: one exponential level shaved,
  $\mathrm{tow}_6\to\mathrm{tow}_5$.
- The intermediate box still cannot be brute-forced: the digit
  parameter scales as $k\ge2^{s^{120}}$, far beyond finite search
  even at $s=512$.

In `h2_witt_audit.lean` only the rational arithmetic of these
thresholds is proved; the finite-field nullity computation, the
Gumbel volume estimate, and $\mathrm{tow}_6\to\mathrm{tow}_5$ are
labelled hypothesis fields. Credit: Gemini (Google) Neon High —
theorem guidance.

### Dead ends (documented, do not repeat without a new idea)

- **Padé / Runge (the odd-length Track A method).** $\sqrt{a-1}$ is
  ramified at $1/a = 0$; there is no uniform square-squeeze and no
  base cutoff. This is the fundamental asymmetry with the odd case.
- **Congruence and Jacobi-symbol thinning.** CRT/Hensel obstructions
  have a provable ceiling: admissible residue classes always survive,
  so thinning never closes a leaf.
- **Composite-$t$ descent (Path 2).** For $3 \mid t$ the
  $\mathbb{Z}[\omega]$-quotient $(b-\omega)/(a^s-\omega)$ either does
  not divide (composite splitting across conjugate factors) or, when
  it does, reproduces the original equation with no degree drop. For
  $2 \mid t$, Eisenstein admissibility thins but never empties
  (e.g. $a = 6, 90, 180$ survive at $n = 8$), and $4R_8(a)-3$ is
  irreducible, so there is no elliptic quotient.
- **Laurent/Baker two-log bounds.** Bound $\ell$ absolutely; cannot
  touch $\ell = 0$ (§5).
- **Fencepost at $k = 3$.** The gap family that closes long-vs-long
  cases is a mathematical no-go at the three-digit end.
- **Frey–Ribet–Wiles.** The conductor of a Frey curve attached to
  $(a-1)X^2 + (3a+1) = 4a^{2m}$ retains the primes dividing
  $(a-1)(3a+1)$ at exponent $1$; level lowering cannot strip them.
- **Bilu–Hanrot–Voutier primitive divisors.** $\Psi$ is not a
  $2m$-th power in $\mathcal{O}_a$ (precisely because
  $\mathrm{ord}(\mathfrak{A}) = 8m$); passing to the Hilbert class
  field makes it one, but the degree $\sim a$ grows, while BHV needs
  fixed degree.
- **Effective subspace theorem.** The two-place ($A$-adic/$B$-adic)
  configuration is exactly Corvaja–Zannier territory, but Schmidt's
  theorem is ineffective and no effective coupled Padé zero estimate
  is known for this family.

### Candidate routes

1. **Architecture A continued:** fixed-$t$ Chabauty ($t = 5, 6, \dots$)
   plus the uniform $p = 2$ trap; banks exponents, not uniformity.
2. **Sub-reduction submission:** carve $a \le 60$, prime powers,
   non-Wieferich pronic bases, and $8 \nmid \mathrm{ord}$ splits into
   verified leaves, isolating the $\ell = 0$, $a \ge 66$, $m \ge 5$
   wall as the lone open child of R1.H2.R1.
3. **Effective $abc$ / Witt machinery (§5.1):** conditional finite
   box only; even the audited $s$-bound leaves an unsearchable
   intermediate box, so this banks a reduction, not a closure.
4. **New mathematics** for the $\ell = 0$ wall (uniform class-group
   control, effective two-place Padé, or relative primitive divisors);
   none currently exists.

---

## 6. Formalisation status

Checks run serially in the order of `h2_check_queue.md`; each file is
committed before its check and again after a green check, with the
status stated honestly in the commit message.

| File | Content | Status |
|---|---|---|
| `h2_r2_h1.lean` | Theorem 1 ($t = 2$) | **Lean-green** (`h2_r2_h1_check4.log`), standard axioms |
| `h2_free_aligned.lean` | Theorems 2–3 (free kills + aligned/prime-power kill) | **Lean-green** (`h2_free_aligned_check5.log`), 0 errors, standard axioms |
| `h2_free_kills.lean` | Theorem 2 (standalone, incl. $3 \nmid t$ & bad-prime kill) | **Lean-green** (`h2_free_kills_check2.log`), 0 errors, standard axioms |
| `h2_trackB_engine.lean` | Rule A, aligned core | **Lean-green** (via `h2_trackB_ruleB_check4.log` & `h2_trackB_closed_check2.log`), standard axioms |
| `h2_trackB_ruleB.lean` | Rule B collapse, GCD kill, pronic stride | **Lean-green** (`h2_trackB_ruleB_check4.log`), 0 errors, standard axioms |
| `h2_trackB_helpers.lean` | GCD/Bézout glue, non-principality, split dispatch | **Lean-green** (via `h2_trackB_closed_check2.log`), standard axioms |
| `h2_trackB_closed.lean` | Theorem 4 (complete Track B closure, $2 \le a \le 60$) | **Lean-green** (`h2_trackB_closed_check2.log`), 0 errors, standard axioms |
| `h2_pronic_universal.lean` | Universal $\Psi.y \mid \Phi.y$ & non-Wieferich pronic kill | **Lean-green** (`h2_pronic_universal_check1.log`), 0 errors, standard axioms |
| `c3_mod13_sieve.lean` | $t = 3$ orbit sieve, 13-adic tail bound | **Lean-green** (`c3_mod13_sieve_check3.log`), standard axioms |
| `h2_n6_chabauty.lean` | $t = 3$ certificates + labelled Chabauty hypotheses | **Lean-green** (`h2_n6_chabauty_check2.log`), 0 errors, standard axioms (conditional on labelled hypotheses) |
| `c4_mod5_sieve.lean` | $t = 4$ orbit sieve, 5-adic tail bound | **Lean-green** (`c4_mod5_sieve_check1.log`), 0 errors, standard axioms |
| `h2_n8_chabauty.lean` | $t = 4$ certificates + labelled Chabauty hypotheses | **Lean-green** (`h2_n8_chabauty_check1.log`), 0 errors, standard axioms (conditional on labelled hypotheses) |
| `c5_mod3_sieve.lean` | $t = 5$ mod-3 Cantor orbit sieve | **Lean-green** (`c5_mod3_sieve_check1.log`), 0 errors, standard axioms (subgroup size 72 vs 36 note still applies) |
| `h2_ct_algebra.lean` | $C_t$ algebraic identities | **Lean-green** (`h2_ct_algebra_check1.log`), 0 errors, standard axioms |
| `h2_p2_trap_core.lean` | $p = 2$ valuation trap arithmetic core | **Lean-green** (`h2_p2_trap_core_check1.log`), 0 errors, standard axioms |
| `h2_architectureA_hypotheses.lean` | Architecture A labelled hypotheses | **Lean-green** (`h2_architectureA_hypotheses_check1.log`), 0 errors, standard axioms (labelled hypotheses) |
| `ct_uniform_unit_selmer.lean` | Uniform $C_t$ unit-Selmer reduction + labelled hypotheses | **Lean-green** (`ct_uniform_unit_selmer_check1.log`), 0 errors, standard axioms (labelled hypotheses) |
| `ct_padic2_chabauty_exact3.lean` | All-$t$ Exact-3 $p = 2$ multi-differential Chabauty core | **Lean-green** (`ct_padic2_chabauty_exact3_check1.log`), 0 errors, standard axioms |
| `h2_abc_reduction.lean` | §5.1 Pell-triple bridge from Theorem A (labelled hypothesis) to $4a^{2t}\le\mathrm{tow}_6(5\cdot10^{15})$ | **Lean-green** (`h2_abc_reduction_check1.log`), 0 errors, standard axioms (conditional on `EffectiveABCReal`/`EffectiveABCQuarter`) |
| `h2_witt_audit.lean` | §5.1 Witt $s$-audit rational certificates + labelled hypotheses | **Lean-green** (`h2_witt_audit_check1.log`), 0 errors, standard axioms (rational arithmetic proved; Gumbel/tower fields labelled) |
| `h2_zone_carve.lean` | Five-zone H2 partition & `solution_mem_zone5` reduction | **Lean-green** (`h2_zone_carve_check1.log`), 0 errors, standard axioms (zone kills & `Zone5Wall` labelled) |
| `h2_zones1_to_4_master.lean` | Zones 1–4 master reduction combining Track B + effective $abc$ | **Lean-green** (`h2_zones1_to_4_master_check1.log`), 0 errors, standard axioms (conditional on labelled hypotheses) |

Supporting files: `h2_plan.md` (done / remaining / dead ends, including
the $C_4$ audit certificates), `h2_check_queue.md` (serial check
order), `gen_h2_trackB_certs.py` (certificate generator), and the
concatenated check assemblies `h2_free_aligned_check.lean`,
`h2_trackB_ruleB_check.lean`, `h2_trackB_closed_check.lean`,
`h2_pronic_universal_check.lean`, and `h2_zones1_to_4_master_check.lean`.

## 7. Summary

Proved unconditionally in Lean (standard axioms only, 0 errors, 0 `sorry`):
$t = 2$ (`h2_r2_h1.lean`), the universal free kills of §2.2
(`h2_free_aligned.lean`, `h2_free_kills.lean`), the aligned/prime-power
collapse of §2.3 (`h2_free_aligned.lean`), the complete Track B closure
of all bases $2 \le a \le 60$ for all $t \ge 2$ (`h2_trackB_closed.lean`),
the universal $\Psi.y \mid \Phi.y$ and non-Wieferich pronic kills
(`h2_pronic_universal.lean`), the decidable Cantor orbit sieves and
$p$-adic tail bounds at $t = 3, 4, 5$ (`c3_mod13_sieve.lean`,
`c4_mod5_sieve.lean`, `c5_mod3_sieve.lean`), the $C_t$ algebraic core,
$p = 2$ valuation trap arithmetic, and Exact-3 $p = 2$ Chabauty tail
bounds (`h2_ct_algebra.lean`, `h2_p2_trap_core.lean`,
`ct_padic2_chabauty_exact3.lean`), and the elementary five-zone
partition (`h2_zone_carve.lean`).
Kernel-checked conditional reductions (standard axioms only, explicitly
carrying labelled hypotheses): fixed-exponent Chabauty assemblies at
$t = 3, 4$ (`h2_n6_chabauty.lean`, `h2_n8_chabauty.lean`), Architecture A
and uniform unit-Selmer reductions (`h2_architectureA_hypotheses.lean`,
`ct_uniform_unit_selmer.lean`), the effective-$abc$ Pell-triple bridge to
$4a^{2t}\le\mathrm{tow}_6(5\cdot10^{15})$ (`h2_abc_reduction.lean`), the
Witt-audit rational certificates (`h2_witt_audit.lean`), and the Zones 1–4
master reduction (`h2_zones1_to_4_master.lean`).
Open: Zone 5 — large balanced composite bases at $\ell = 0$
($t = m \ge 5$), which no current method reaches. The even-length case
R1.H2 is therefore **not closed**; all 22 H2 formalisation files are now
Lean-green, documenting cleanly how far the verified reduction goes and
where the open wall stands.

## References

- Y. Bugeaud, T. N. Shorey, *On the number of solutions of the
  generalized Ramanujan–Nagell equation*, J. Reine Angew. Math. 539
  (2001).
- P. Corvaja, U. Zannier, *Some new applications of the subspace
  theorem*, Compositio Math. 131 (2003).
- M. Laurent, *Linear forms in two logarithms and interpolation
  determinants*, Acta Arith. 133 (2008); Cor. 2, Table 1.
- R. L. Miller et al., Chabauty–Coleman method; M. Stoll,
  *Chabauty without the Mordell–Weil group*, and uniform Chabauty
  (Katz–Rabinoff–Zureick-Brown, 2016).
- Bilu, Hanrot, Voutier, *Existence of primitive divisors of Lucas
  and Lehmer numbers*, J. Reine Angew. Math. 539 (2001).

## Architecture A / C5 (n = 10) — added before check, 2026-12-17

New files (originally added pre-check; now **Lean-green** in the
2026-12-17 full-sweep verification below, standard axioms only):

- `c5_mod3_sieve.lean`: explicit $\mathbb{F}_3$ Cantor arithmetic for
  $C_5$ (genus 4), $D_0=[(0,1)-\infty]$, cyclotomic
  $D_3=(u^2+u+1,1)$; `decide +kernel` theorems
  $\operatorname{ord}(D_0)=9$, $\operatorname{ord}(D_3)=36$, only
  $(0,1),(0,2)$ among finite $\mathbb{F}_3$-points in
  $\langle D_0,D_3\rangle$. Independent Python verification gives
  $|\langle D_0,D_3\rangle|=72$, not $36$ as claimed in the source
  theory, so the odd-index reduction-image step remains flagged open.
- `h2_p2_trap_core.lean`: algebraic core of the uniform $p=2$
  valuation trap: correct unit identity $(-3-z)S_m=1-g_m(z)$,
  Eisenstein data, slot count $2t-(t-1)-2=t-1$, norm congruences.
- `h2_architectureA_hypotheses.lean`: labelled hypotheses (p=2 trap,
  Selmer dimension $\tau(2t-1)-1$, class-group control, Chabauty)
  with elementary consequences; no axioms.

## Status snapshot — 2026-12-17 09:55 PST (pre-check commit)

All current H2 files, `h2_plan.md`, `h2_check_queue.md`, check logs,
`research-record.md`, and `lab/c4-audit/` scripts/certificates are
committed on this branch. Honest check status at snapshot time:

- Green in Lean: `h2_r2_h1.lean` (t = 2) Check 4, standard axioms only.
  Earlier logs Check 1 (6 errors), Check 2 (6 errors), Check 3 (1 error)
  are included for the record.
- Green: `h2_free_aligned` Check 5, 0 errors, warnings only, all 6
  printed theorems standard axioms only (Checks 3–4 had 2 errors with
  `sorryAx` present; superseded by the completed Check 5 log
  `h2_free_aligned_check5.log`).
- Not green: `h2_trackB_ruleB` assembled check
  (`h2_trackB_ruleB_check7.log`) failed with 41 errors: 16 in
  `h2_free_kills.lean`/`h2_trackB_engine.lean`, 1 assembly slice bug,
  and 24 in `h2_trackB_ruleB.lean` itself. The Rule B patches
  (624 lines) and rebuilt 4072-line assembly are committed before
  the recheck completes; nothing in Rule B is claimed proved yet.
- Empty logs (`h2_free_kills_check1.log`,
  `h2_trackB_closed_check1.log`, `h2_n6_chabauty_check1.log`) mean checks were running with no output
  yet, not passes.
- Track B bases up to 60, Chabauty at t = 3, 4, 5, Architecture A, and
  the collapses remain as labelled in `h2_plan.md`: mathematical /
  computational / unverified as stated there, not Lean-green.
  R1.H2 is not closed; the ell = 0 wall remains.
- `lab/c4-audit/` contains the exact-Python C4 audit scripts and
  `k8_prime_generators.json` certificates (h_K8 = 1, u3, saturation);
  Coleman values remain unverified as flagged in `h2_plan.md`.

## Status snapshot — 2026-12-17 (Witt/abc update, pre-check)

Queue order in `h2_check_queue.md` is unchanged (serial; no
reordering): ruleB, trackB_closed, c4/n8, n6, ct_algebra, c5,
p2_trap_core, architectureA_hypotheses, abc_reduction (item 11),
witt_audit (item 12). Green since the previous snapshot:
`h2_free_aligned` Check 5 and `c3_mod13_sieve` Check 3, both
standard axioms only. `h2_abc_reduction.lean` and
`h2_witt_audit.lean` are committed before check and are not claimed
green; Theorem A and the Witt/Gumbel claims remain labelled
hypotheses/unverified as in §5.1. R1.H2 is not closed; the
$\ell=0$ wall remains. Credit: Gemini (Google) Neon High — theorem
guidance.

## Status snapshot — 2026-12-17 (five-zone carve, pre-check)

`h2_zone_carve.lean` (appended as queue item 13; existing serial
order unchanged) partitions H2 (desk letters: $y$ small base,
$x^2+x+1=R_{2t}(y)$) into five zones: Zone 1 small bases
$2\le y\le60$ (Track B, queue item 3, not green); Zone 2 small
exponents $t\in\{2,3,4,5\}$ ($t=2$ green, $t=3$ sieve green,
$t=4,5$ queued with labelled Selmer/Coleman hypotheses); Zone 3
free-kill/aligned families ($y$ odd, $y\equiv1\pmod3$, $y-1$ square,
$y$ prime power; green, Check 5); Zone 4 asymptotic
$\mathrm{tow}_6(5\cdot10^{15})<4y^{2t}$ (conditional $abc$ bridge,
queue item 11); and Zone 5, the carved-out open wall:
$62\le y$, $y$ even, $6\le t$, $4y^{2t}\le\mathrm{tow}_6(5\cdot10^{15})$,
outside Zone 3 (expected $\ell=0$, $t=m\ge5$, $|\Psi.y|\ge2$;
unverified reduction, not part of the definition). The file proves
the elementary partition, Zone 5 disjointness, and the reduction
`solution_mem_zone5`; zone kills are labelled `ZoneKills` fields and
`Zone5Wall` is a labelled open proposition, not assumed. It is
committed before check and not claimed green. Also
`h2_ct_algebra.lean` theorems 2–3 were corrected to true identities
(the earlier statements were false) ahead of its queue item 7 check.
R1.H2 is not closed. Credit: Gemini (Google) Neon High — theorem
guidance.

## Status snapshot — 2026-12-17 (all 22 H2 files Lean-green)

All 22 H2 Lean files (15 standalone files + 7 dependent files verified
via 5 concatenated check assemblies: `h2_free_aligned_check.lean`,
`h2_trackB_ruleB_check.lean`, `h2_trackB_closed_check.lean`,
`h2_pronic_universal_check.lean`, `h2_zones1_to_4_master_check.lean`)
have now been checked serially under Lean `v4.34.1` (`formal-conjectures`
Mathlib cache) with **0 errors, 0 `sorry`, and standard axioms only**
(`propext`, `Classical.choice`, `Quot.sound`). Fresh check logs are
committed alongside the patched Lean files and updated
`gen_h2_trackB_certs.py` generator:

- Unconditional Lean-green closures: `h2_r2_h1_check4.log` ($t = 2$),
  `h2_free_aligned_check5.log` & `h2_free_kills_check2.log` (free kills
  and aligned/prime-power kills), `h2_trackB_ruleB_check4.log` &
  `h2_trackB_closed_check2.log` (complete Track B closure for all
  $2 \le a \le 60$, all $t \ge 2$), `h2_pronic_universal_check1.log`
  (universal $\Psi.y \mid \Phi.y$ and non-Wieferich pronic kill),
  `c3_mod13_sieve_check3.log`, `c4_mod5_sieve_check1.log`,
  `c5_mod3_sieve_check1.log`, `h2_ct_algebra_check1.log`,
  `h2_p2_trap_core_check1.log`, and `ct_padic2_chabauty_exact3_check1.log`.
- Conditional / labelled-hypothesis Lean-green assemblies:
  `h2_n6_chabauty_check2.log`, `h2_n8_chabauty_check1.log`,
  `h2_architectureA_hypotheses_check1.log`,
  `ct_uniform_unit_selmer_check1.log`, `h2_abc_reduction_check1.log`,
  `h2_witt_audit_check1.log`, `h2_zone_carve_check1.log`, and
  `h2_zones1_to_4_master_check1.log`.

R1.H2 itself remains **open** at Zone 5 (the $\ell = 0$ wall);
conditional files remain conditional on their explicitly labelled
hypotheses (Theorem A / Selmer / Coleman / Gumbel-Witt bounds).
