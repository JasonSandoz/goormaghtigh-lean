# The Even-Length Goormaghtigh Equation: Zones 1–5

## `Goormaghtigh.goormaghtigh_conjecture.R1.H2`

**Left to Solve problem:** `Goormaghtigh.goormaghtigh_conjecture.R1.H2`
(even length versus three digits). Incorporates the Zone 5 Route B /
$\Phi_2$ theory batch from
`Goormaghtigh.goormaghtigh_conjecture.R1.H2.zone5-routeB-phi2-batch`,
with all **40 H2 Lean files** (the 23 prior Zone 1–4 / Track B / Chabauty
files plus all 17 Zone 5 real-quadratic, CM biquadratic, $y \equiv 2 \pmod 4$,
$[62, 2000]$ frontier, $3y + 1 = m^2$, $\mathcal{O}_K$ cubic/sextic small-unit,
complete $y = m^2 + 5$ Richaud–Degert closure, arbitrary-degree conductor
descent, inert-prime and split-prime Eisenstein reciprocity locks, odd-trace
ternary form, $4 \mid y$ local-image dichotomy, complete pronic BHV closure,
and half-period norm-$\pm R$ descent modules) verified
**LEAN-GREEN** under Lean `v4.34.1` (0 errors, 0 `sorry`, 0 `nlinarith` in
new modules, standard axioms only).

**Credit: Gemini (Google) Neon High — theorem guidance.** Include this
credit in every submission derived from this document. Lean
formalisation, audits, and check verification by Muse (Muse Spark)
and Antigravity for Jay.

### Abstract

We study the even-length case of the Goormaghtigh equation

```math
R_{2t}(a)=\frac{a^{2t}-1}{a-1}=1+a+\dots+a^{2t-1}
=b^2+b+1=R_3(b),\qquad 2\le a<b,\quad t\ge 2,
```

where $a$ is the smaller base with the longer (even) length $2t$ and
$b$ is the larger base with length $3$. No solution is known in this
case; the two classical Goormaghtigh solutions
$(a,b,M,N)=(2,5,5,3)$ and $(2,90,13,3)$ have odd longer length and
belong to H1. This document gives the complete theory of the present
attack, organised as five zones. **Zone 1** ($t=2$) is proved
unconditionally in Lean 4 (**LEAN-GREEN**). **Zone 2** (small bases
$2\le a\le 60$, universal free kills, aligned/prime-power kills, and
universal non-Wieferich pronic kills) is proved unconditionally in
Lean 4 via the Track B quadratic-order certificate scheme and the two
universal collapses (**LEAN-GREEN**). **Zone 3** (fixed $t=3,4,5$) is
treated by Chabauty–Coleman analysis of the hyperelliptic curves
$C_t:X^2+X=Y+\dots+Y^{2t-1}$, with all finite orbit sieves ($t=3,4,5$)
and $p=2$ valuation-trap / Exact-3 / $\Phi_2$ algebraic cores
**LEAN-GREEN**, and the Jacobian, 2-Selmer, and Coleman inputs
recorded as explicitly labelled hypotheses where Mathlib lacks the
machinery. **Zone 4** (very large height) is **LEAN-GREEN**
conditionally on an effective $abc$ theorem taken only as a labelled
hypothesis, reducing the wall to an explicit finite box
$4a^{2t}\le\mathrm{tow}_6(4\cdot10^{15})$; a Witt-length audit
(rational arithmetic **LEAN-GREEN**) shows the box can in principle be
improved by one exponential level but remains unsearchable. **Zone 5**
— balanced composite bases $a\ge62$, $t\ge6$, inside that box, at the
$\ell=0$ wall — is open. Two routes into Zone 5 are analysed in full:
Route A (uniform Architecture A unit-Selmer bound plus an exact-3
$p=2$ multi-differential Chabauty theorem, blocked by uniform control
of $\mathrm{Cl}(K_{2t})[2]$ and one further $\mathbb F_2$-obstruction)
and Route B (two-place auxiliary polynomials and relative
Bugeaud–Hanrot–Voutier, both shown to hit structural walls). Nothing
here claims a complete proof of R1.H2.

### Status labels

- **LEAN-GREEN** — kernel-checked, log independently grepped for
  `error`/`sorry`, standard axioms only
  (`propext`, `Classical.choice`, `Quot.sound`).
- **QUEUED** — Lean file written and committed pre-check; serial check
  pending. Not claimed green. (All 20 items in `h2_check_queue.md` are
  now completed and **LEAN-GREEN**.)
- **VERIFIED (computation)** — independently recomputed exactly, not
  (yet) in Lean.
- **CONDITIONAL** — proved modulo an explicitly labelled hypothesis
  field in Lean (not an axiom, not `sorry`).
- **UNVERIFIED** — recorded claim, not yet independently checked.
- **DEAD END** — documented negative result.

**Headline honesty boundary:** R1.H2 is **not closed**. Zones 1–2 are
unconditionally **LEAN-GREEN**; Zones 3–4 are **LEAN-GREEN** modulo
their explicitly labelled hypotheses (Chabauty/Selmer/Coleman,
Theorem A) and two PARI/GP class-number certifications.
**Zone 5 is the open wall.**

---


## 1. Notation and the equation

Jay's fixed notation (2026-12-16): $R_M(a) = R_N(b)$ with $a$ the smaller
base / longer length $M$, $b$ the larger base / shorter length $N$;
known solutions $(a,b,M,N) = (2,5,5,3)$ and $(2,90,13,3)$ (both H1).
Congruences are always on the small base $a$. Desk (Left to Solve) H1/H2
files are flipped ($x = b$, $y = a$); H3 files match. Translate letters
explicitly in every brief.

**H2** is the even-length case $M = 2t$, $N = 3$, $t \ge 2$:

```math
R_{2t}(a) = R_3(b) = b^2 + b + 1, \qquad a \ge 2,\ b > a,\ 2t \ge 4.
```

Desk letters ($y = a$ small base, $x = b$ large base):
$x^2 + x + 1 = R_{2t}(y)$. The leaves under R1.H2 are R1.H2.R1
($a \equiv 0 \pmod 6$ / $a \equiv 2 \pmod{18}$ with cube/Eisenstein/Jacobi
hypotheses pre-loaded), R1.H2.R2.H1 ($n = 4$, i.e. $t = 2$), and
R1.H2.R2.H2 ($n \ge 6$ even, i.e. $t \ge 3$).

### 1.1 Reformulations

Factorisation of the even repunit:

```math
R_{2t}(a) = R_t(a)\,(a^t + 1) = b^2 + b + 1.
```

Pell form (multiply by $4(a-1)$ and complete the square):

```math
(a-1)(2b+1)^2 + (3a+1) = 4a^{2t}.
```

Pell triple for effective $abc$ (§9), desk letters, even $y$:

```math
A + B = C, \quad A = (y-1)(2x+1)^2,\quad B = 3y+1,\quad C = 4y^{2t},
```

pairwise coprime for even $y$. (Not the naive triple
$1 + (y-1)(x^2+x+1) = y^{2t}$ — that was corrected.)

Hyperelliptic family (fixed $t$): with $X = b$, $Y = a$,

```math
C_t : X^2 + X = Y + Y^2 + \dots + Y^{2t-1}, \qquad g(C_t) = t-1,
```

known rational points $\{\infty, (0,0), (0,-1)\}$ in $(Y,X)$-coordinates
as used in §7–§8. The 2-descent field is
$K_{2t} = \mathbb{Q}[z]/(g_{2t}(z))$ with

```math
g_{2t}(z) = z^{2t-1} + 4\sum_{i=0}^{2t-2} z^i,
\qquad (z-1)g_{2t}(z) = z^{2t} + 3z^{2t-1} - 4 =: P_{2t}(z),
```

signature $(r_1, r_2) = (1, t-1)$, unit rank $r_1 + r_2 - 1 = t - 1 = g$.

---

## 2. The five-zone carve

Desk letters $y$ = small base, $x$ = large base, $x^2+x+1 = R_{2t}(y)$.
Formalised in `h2_zone_carve.lean` (**LEAN-GREEN**,
`h2_zone_carve_check1.log`: `zone_partition`, `zone5_not_zone1234`,
`no_solution_of_zone_kills`, `solution_mem_zone5`; zone kills are
labelled `ZoneKills` fields and `Zone5Wall` is a labelled open `Prop`,
not assumed) and assembled in `h2_zones1_to_4_master.lean`
(**LEAN-GREEN** via `h2_zones1_to_4_master_check.lean`,
`h2_zones1_to_4_master_check1.log`: `h2_zones1_to_4_reduction`,
tightened Zone 4 bound §9).

| Zone | Scope | Mechanism | Status |
|---|---|---|---|
| 1 | $t = 2$ ($n = 4$), all $y \ge 2$ | coprime cubes | **LEAN-GREEN** (`h2_r2_h1_check4.log`) |
| 2 | $2 \le y \le 60$, all $t \ge 2$; free kills; pronic $y = k(k+1)$ | Track B certificates; collapses §5 | **LEAN-GREEN** (`h2_free_aligned_check5.log`, `h2_trackB_closed_check2.log`, `h2_pronic_universal_check1.log`) |
| 3 | fixed $t = 3,4,5$ ($n = 6,8,10$), all $y$ | Chabauty–Coleman $C_3, C_4, C_5$ | sieves **LEAN-GREEN**; Selmer+Coleman **CONDITIONAL** |
| 4 | even $y \ge 8$, $t \ge 5$, $4y^{2t} > \mathrm{tow}_6(5\cdot10^{15})$ | effective $abc$ on Pell triple | **LEAN-GREEN / CONDITIONAL** on Theorem A |
| 5 | $62 \le y$, $y$ even, $6 \le t$, $4y^{2t} \le \mathrm{tow}_6(5\cdot10^{15})$, outside Zone 3 | — | **OPEN WALL** |

Note: an earlier numbering (plan, 2026-12-17) called $2 \le y \le 60$
"Zone 1" and $t \in \{2,3,4,5\}$ "Zone 2", with free kills as Zone 3.
The table above follows Jay's final Zones 1–4 status message. The
mathematical content is identical; only labels moved.

Expected shape of a Zone 5 survivor (**UNVERIFIED** reduction, not in
the Lean definition): $\ell = 0$, $t = m \ge 5$, $|\Psi.y| \ge 2$ in
Track B notation (§4).

---

## 3. Zone 1 and the free kills (Lean-green)

### 3.1 $t = 2$ ($n = 4$) — LEAN-GREEN

`h2_r2_h1.lean`, Check 4 green 2026-12-17, standard axioms. From
$R_4(a) = (a^2+1)(a+1)$-type factorisation one gets coprime cubes
$(x-y)(x+y+1) = y^3$ (desk letters), killing all $1 \le y < x$. Nothing
remains in Zone 1.

### 3.2 Universal free kills — LEAN-GREEN

`h2_free_aligned.lean` (446 lines), Check 5 GREEN 2026-12-17, 0 errors,
0 sorry, standard axioms. Theorems (small base $a$):

- **Parity:** $a$ odd impossible (`not_odd_a`) — $R_{2t}(a)$ even vs.
  $b^2+b+1$ odd.
- $a \not\equiv 1 \pmod 3$ (`not_a_mod_three_eq_one`), via a prime
  $p \equiv 2 \pmod 3$ dividing $b^2+b+1$ being impossible
  (`not_prime_dvd_bsq`).
- $a \equiv 2 \pmod 3 \Rightarrow t$ odd (`odd_t_of_a_mod_three_eq_two`).
- $a \not\equiv 8 \pmod 9$ when $t$ odd (`not_a_mod_nine_eq_eight`).
- $a - 1$ is not a square (`not_square_a_sub_one`).
- **Aligned / prime-power collapse** (`aligned_impossible_pos/neg`,
  `prime_power_impossible_h2`, `gamma_split_at_prime_h2`): if the
  quadratic-order element $\gamma$ (§4) is aligned
  ($\gamma \mid \Phi$-type divisibility) then $|\Psi.y| = 1$ forces a
  contradiction for $a \ge 3$, $t \ge 2$; in particular prime-power
  bases $a = p^e$ are impossible. Norm identity
  $N(\gamma_u) = (a-1)a^{2t}$ with $\gamma_u.y = 1$ (audit-verified).

Survivors after free kills in $[2,60]$: $a \equiv 0 \pmod 6$ together
with $\{2, 20, 38, 56\}$ (Track B audit, **VERIFIED**).

### 3.3 Subsumed filters

Jay's H2 divisibility/mod filters are true in his orientation but
subsumed by the existing tree; `h2mod5.lean` mod-5 exclusion audited
subsumed. Congruence/Jacobi thinning in general hits a CRT/Hensel
ceiling (0% closure) — **DEAD END** for closing H2 (moduli
257/65537/205/3277 were H1/H3 thinning, not H2 closure).

---

## 4. Zone 2: Track B — quadratic order and finite-base certificates

### 4.1 Setup

Work in the quadratic order $\mathcal{O}_a$ (desk $y = a$) with elements
written $\Psi, \Phi$ as `QuadElt` pairs; $\gamma_u$ satisfies
$N(\gamma_u) = (a-1)a^{2t}$, $\gamma_u.y = 1$. A solution forces a
factorisation $\Psi \Phi^\ell$-type identity where $\ell \ge 0$ measures
the non-aligned part, $m$ is the associated exponent parameter, and
$t = m$ iff $\ell = 0$.

### 4.2 Rules A and B (LEAN-GREEN)

For $a \le 60$: **Rule A** — 9 splits; **Rule B** — gcd-4 splits;
pronic bases at stride 6: $\{6, 12, 20, 30, 42, 56\}$. Certificates
generated by `gen_h2_trackB_certs.py` (19 splits verified);
`h2_trackB_closed.lean` ($2 \le y \le 60$). The entire Lean chain
`h2_trackB_helpers.lean` → `h2_trackB_engine.lean` →
`h2_trackB_ruleB.lean` → `h2_trackB_closed.lean` is **LEAN-GREEN**
(`h2_trackB_ruleB_check4.log`, `h2_trackB_closed_check2.log`; 0 errors,
0 `sorry`, standard axioms only).

### 4.3 Laurent bound (paper; do not formalise)

Laurent-type linear-forms bound gives $t/m \le 20295$,
$\ell \le 10147$ (**UNVERIFIED** constants). It cannot touch $\ell = 0$,
so it does not close the wall — **DEAD END** as a closure route, not
worth formalising.

---

## 5. The two collapses and the pronic kill

### 5.1 Collapse #1: $\Psi.y \mid \Phi.y$ (LEAN-GREEN)

`h2_pronic_universal.lean` (**LEAN-GREEN** via
`h2_pronic_universal_check.lean`, `h2_pronic_universal_check1.log`):
`psi_y_dvd_phi_y` — on a non-pronic split with
$(y-1) \mid \mathrm{tr}(\Psi)$ and
$(\Psi^2).y = \pm(y-1)\Phi.y$, one gets $\Psi.y \mid \Phi.y$;
`psi_y_dvd_pow_seq` — hence $\Psi.y \mid (\Psi\Phi^\ell).y$ for all
$\ell$. So $|\Psi.y| \ge 2$ kills every $\ell \ge 0$ in one line, and
non-pronic $\ell \ge 1$ reduces to $\ell = 0$.

### 5.2 Collapse #2: universal non-Wieferich pronic kill (LEAN-GREEN)

`h2_pronic_universal_non_wieferich` /
`h2_pronic_quadElt_non_wieferich` (**LEAN-GREEN**,
`h2_pronic_universal_check1.log`): for **every** pronic base
$y = k(k+1)$, $k \ge 2$, and any odd prime $p \mid (2k+1)$ that is
non-Wieferich ($\neg\, p^2 \mid 2^{p-1} - 1$),
$(\Psi\Phi^\ell).y \ne \pm 1$ for all $\ell \ge 1$ — pure binomial proof,
zero LTE/`orderOf` imports. Optional next step: fold the ~60-line
collapse into `h2_trackB_ruleB.lean` to bank the whole pronic family.

### 5.3 The bare wall

After both collapses: $\ell = 0$, $y \ge 62$, $m \ge 5$,
$|\Psi.y| \ge 2$ (**UNVERIFIED** as a complete reduction). This is
Zone 5.

---

## 6. Zone 3: fixed-$t$ Chabauty–Coleman ($t = 3, 4, 5$)

Mathlib has no hyperelliptic Jacobians, genus-$g$ 2-descent, Selmer
groups, or Coleman integration. Every file below therefore splits into:
(1) finite certificates (kernel-checkable), (2) **labelled hypothesis
fields** for Jacobian/Selmer/Chabauty inputs, (3) consequences proved
from (1)+(2). Nothing fakes the analytic step with `sorry`.

### 6.1 $t = 3$ ($n = 6$, genus 2, $C_3$): $p = 13$ — sieve LEAN-GREEN

- `c3_mod13_sieve.lean` (186 lines), Check 3 GREEN, standard axioms:
  $\mathrm{ord}_{13}(D_0) = 26$; curve points in $\langle D_0\rangle$
  exactly $(0,3)$ at $k = 1$, $(0,10)$ at $k = 25$ (`decide +kernel`);
  `padic13_tail_strict` 13-adic tail bound. Corrected Jacobian orders
  $7, 35, 120, 133, 208$ at the audit primes (an earlier table was
  wrong); $\mathrm{ord}_{13} D_0 = 26$, ratio $4 \bmod 13$.
- `h2_n6_chabauty.lean` (**LEAN-GREEN**, `h2_n6_chabauty_check2.log`;
  conditional on labelled hypotheses): discriminant
  $2^8 \cdot 3^5 \cdot 23 = 1430784$, point counts
  $\#C_3(\mathbb{F}_p) = 3,7,14,13$,
  $\#C_3(\mathbb{F}_{p^2}) = 9,31,58,119$ ($p = 2,5,7,11$), Jacobian
  orders $7, 23, 24, 109$ via $L_p(1)$, $\gcd = 1$ torsion consequence,
  local-kill data; hypotheses: $h_K = 1$, $\dim \mathrm{Sel}^{(2)} = 1$,
  rank $= 1 < 2$, Chabauty–Coleman conclusion; consequence: rational
  points $\subseteq \{\infty, (0,0), (0,-1)\}$, conditional $n = 6$
  closure. $n = 6$ is **not** closed unconditionally in Lean.
- Remaining formalisation: `c3_jacobian.lean` (via `ClassGroup`),
  `c3_selmer.lean`, `c3_chabauty13.lean` — unwritten.

### 6.2 $t = 4$ ($n = 8$, genus 3, $C_4$): $p = 5$, and $p = 2$ — largely VERIFIED

Audit 2026-12-17 (`lab/c4-audit/`, exact Python/Cantor):

- Model $v^2 = F_8(u)$, $u = 4y$, $v = 64(2x+1)$;
  $\mathrm{disc}(4R_8 - 3) = -2^{12} \cdot 23 \cdot 282809$,
  field discriminant $d_{K_8} = -2^6 \cdot 23 \cdot 282809$,
  $g_8$ irreducible, signature $(1,3)$, Minkowski bound $257.7$.
- $\#C_4(\mathbb{F}_p) = 3,4,5,10$, $\#J(C_4)(\mathbb{F}_p) = 11,32,106,490$
  for $p = 2,3,5,7$; torsion trivial since $\gcd(11,32) = 1$.
- Cantor orbits: $\mathrm{ord}_3(D_0) = 8$ (curve pts
  $\{\infty,(0,1),(0,2)\}$, extra $(2,0)$ excluded);
  $\mathrm{ord}_5(D_0) = 53$ (exactly $\{\infty,(0,4),(0,1)\}$, extra
  $(4,\pm2)$ excluded); $\mathrm{ord}_7(D_0) = 245$. $p = 3$/$p = 5$
  sieves **CONFIRMED**.
- Units $u_1 = -3-z$ ($N = 1$), $u_2$ all-ones in basis
  $\{1,z,z^2,z^3,z^4/2,z^5/2,z^6/2\}$ ($N = 1$),
  $\pi = z^4/2$ with 2-Eisenstein minpoly
  $w^7 - 40w^6 - 24w^5 - 12w^4 - 4w - 2$.
- **Maximality proved:** no $\alpha \in \frac12 L \setminus L$ integral
  (127 cases), so $L = \mathcal{O}_{K_8}$.
- **$h_{K_8} = 1$ proved** (stronger than $2 \nmid h$): all 49 prime
  ideals of norm $\le 258$ have explicit generators with exact norms;
  $p = 2$ generator $\pi$, $N(\pi) = 2$. (Jay's note: analytic value
  $1.0001$ pending `bnfcertify` — the certificate proof above is the
  rigorous version; PARI/GP `bnfcertify` still listed as cleanup.)
- **$u_3$ found:** $(-1, 2, -2, 2, -2, 1, 1)$ in the basis, i.e.
  $-1 + 2z - 2z^2 + 2z^3 - z^4 + z^5/2 + z^6/2$, $N(u_3) = 1$,
  independent; regulator of $\{u_1,u_2,u_3\}$ $= 86.505$; saturation
  mod squares **proved** (15 nontrivial combos, resultant irreducible
  degree 14), so $\mathcal{O}_{K_8}^\times/(\mathcal{O}_{K_8}^\times)^2$
  is generated by $-1, u_1, u_2, u_3$. Odd part of index uncertified.
- Bad primes: $g_8 \equiv (z-7)(z-6)^2(\cdots) \pmod{23}$,
  $u_1(6) = 14$, $(14/23) = -1$; double root $176753 \bmod 282809$,
  $u_1$ value $106053$, Legendre $-1$. As claimed.
- Coleman: valuation patterns $v_3(a) = v_5(a) = [-2,-2,-2,0]$
  confirmed, but claimed direction $(2,1,1) \bmod 3$ must be
  $L/3 \bmod 3$ (normalisation flag); naive series diverges (Mumford
  points reduce to Weierstrass $(2,0) \bmod 3$); Coleman values
  **NOT** independently verified — genuine Kedlaya needed.
- Lean: `c4_mod5_sieve.lean` (**LEAN-GREEN**, `c4_mod5_sieve_check1.log`:
  `c4_mod5_ord_53`, `c4_mod5_orbit_curve_pts`, `padic5_tail_strict`)
  and `h2_n8_chabauty.lean` (**LEAN-GREEN**, `h2_n8_chabauty_check1.log`;
  hypotheses include $h_{K_8} = 1$ pending `bnfcertify`,
  $\dim \mathrm{Sel}^{(2)} = 1$, Coleman direction $(2,2,3) \bmod 5$;
  consequence rank $= 1 < 3$ conditional).
- **$p = 2$ closure claim (UNVERIFIED):** §8.3 — $C_4$ closed at
  $p = 2$ alone, zero odd-prime sieving.

Still open for $C_4$: Selmer local kills for $u_3$, ambient $S$-unit
norm-square cut, rank $= 1$ itself in Lean, Coleman differential.

### 6.3 $t = 5$ ($n = 10$, genus 4, $C_5$): $p = 3$ — claimed sealed

- Rank 2 claimed; 2-Selmer + $p = 3$ orbit sieve done on paper.
- **Flag:** $|\langle D_0, D_3\rangle| = 72$, not 36 (index 2;
  odd-index argument fails). `c5_mod3_sieve.lean` (**LEAN-GREEN**,
  `c5_mod3_sieve_check1.log`) verifies the $\mathbb{F}_3$ orbit sieve
  (`decide +kernel`), while the subgroup-order 72 vs 36 note remains
  flagged for the odd-index reduction-image step.
- **$p = 3$ seal claim (UNVERIFIED):** integrating $9D_0$ and
  $4D_3 + D_0$ over $\mathbb{Q}_9 = \mathbb{Q}_3(i)$ gives
  $L(9D_0) = (3^3\cdot7,\ 3\cdot43,\ 3\cdot80,\ 3\cdot5)$,
  $\bar v_1 = (0,1,2,2) \bmod 3$;
  $L(4D_3 + D_0) = (3\cdot25,\ 3\cdot20,\ 3\cdot50,\ 3\cdot52)$,
  $\bar v_2 = (1,2,2,1) \bmod 3$; annihilator contains
  $\bar\omega = (1 + 2u^2 + u^3)\frac{du}{2v} \bmod 3$ with
  $c_0, c_3 \ne 0$, locking the 3 surviving $\mathbb{F}_3$-disks
  $\{\infty, (0,1), (0,2)\}$ to $\le 1$ rational point each.
- Cleanup owed: certify $h_{K_{10}} = 1$ rigorously (`bnfcertify`),
  run the 3-adic integral to pin $\bar\omega \bmod 3$ independently.

---

## 7. Architecture A: uniform $p = 2$ valuation trap (all $t$)

Goal: bound $\dim_{\mathbb{F}_2} \mathrm{Sel}^{(2)}(J(C_t)/\mathbb{Q})$
uniformly below $g = t-1$ (ideally $\le g-2$) for every $t \ge 2$, so
Chabauty applies to the whole family at once. Conjectural rank formula
$\mathrm{rank} = \tau(2t-1) - 1$ (**UNVERIFIED**); uniform class-group /
unit control is the open core. Lean scaffolding:
`h2_architectureA_hypotheses.lean` (**LEAN-GREEN**,
`h2_architectureA_hypotheses_check1.log`, labelled `ArchAHypotheses`),
`h2_p2_trap_core.lean` (**LEAN-GREEN**, `h2_p2_trap_core_check1.log`,
correct identity), `h2_ct_algebra.lean` (**LEAN-GREEN**,
`h2_ct_algebra_check1.log` — theorems 2–3 were **false as stated**,
counterexamples $z=1,m=2$ and $z=0,t=2$; corrected to
$(-3-z)S_m = 1 - (z^m + 4S_m)$ and
$z^{2t-1} + 4S_{2t-1} = (z+4)S_{2t-1} - S_{2t-1} + 1$).

### 7.1 Four unconditional all-$t$ theorems (Jay/Gemini; algebra LEAN-GREEN)

**Theorem 1 (closed-form discriminant).** From
$P_{2t}(z) = z^{2t} + 3z^{2t-1} - 4$,
$P'_{2t}(z) = z^{2t-2}(2tz + 3(2t-1))$, single nonzero critical point
$z_0 = -\frac{3(2t-1)}{2t}$, and
$\mathrm{Res}(P_{2t}, P'_{2t})/g_{2t}(1)^2$: since
$3^{2t}(2t-1)^{2t-1} + 4(2t)^{2t}$ is always odd,

```math
v_2(\mathrm{disc}(g_{2t})) = 4t - 4, \qquad v_2(d_{K_{2t}}) = 2t - 2
\quad \text{for all } t \ge 2.
```

(Full closed form was in a formula image in chat; the 2-adic
consequences above are what is recorded. **UNVERIFIED** beyond that.)

**Theorem 2 (square-closure; collapse of the $p = 2$ trap).** The
2-maximal order is
$\mathcal{O}_{K_{2t},2} = \mathbb{Z}_2[z] + M$,
$M = \frac{z^t}{2}\mathbb{Z}_2[z]$ (index $2^{t-1}$). Since
$z^{2t} = -4z\sum_{i=0}^{2t-2} z^i \in 4\mathbb{Z}[z] \pmod{g_{2t}}$,
$M^2 \subseteq \mathbb{Z}_2[z]$ and $2M \subseteq \mathbb{Z}_2[z]$, so
squares of 2-integral elements land in $\mathbb{Z}_2[z]$. Consequence:
a global norm-$(+1)$ unit $\varepsilon \in \mathcal{O}_{K_{2t}}^\times$
survives the $p = 2$ local Selmer condition **iff**
$\varepsilon \in \mathbb{Z}[z]^\times$ literally (zero half-integer
coefficients, not just up to squares) — all $\pi$-adic bit computations
eliminated. Algebraic core in Lean (**LEAN-GREEN**,
`ct_uniform_unit_selmer.lean`, `ct_uniform_unit_selmer_check1.log`):
`square_closure_pow`,
$z^{2t} = z \cdot g_{2t}(z) - 4z\sum_{i<2t-1} z^i$ over any commutative
ring.

**Theorem 3 (universal half-integer unit).** Explicit
$v_t \in \mathcal{O}_{K_{2t}}^\times \setminus \mathbb{Z}[z]^\times$
for every $t \ge 2$, $N(v_t) = +1$, $z^t$-coefficient $-3/2$
($-1/2$ at $t = 2$), via the exact identity (clearing denominators
by 4), Lean `universal_half_int_unit_identity` (**LEAN-GREEN**):

```math
(2 + 2z + 3z^t + z^{t+1})\left(2 + 4z\sum_{i<t-1} z^i + z^t\right)
= 4 + z(z+3)\,g_{2t}(z).
```

Sparse-uniqueness: exhaustive search at $t = 4,5,6$ over sparse and
half-integer forms found $v_t$ the unique sparse universal
half-integer unit (**UNVERIFIED** computation).

**Theorem 4 (uniform unit-Selmer bound).** The unit part of the
2-Selmer exact sequence has middle dimension $t - 1 = g$, and
$\Phi_2(v_t) \ne 0$ for all $t \ge 2$ by Theorem 3, hence
unconditionally

```math
\dim_{\mathbb{F}_2}(\text{unit Selmer}) \le t - 2 = g - 1 < g
\quad \text{for all } t \ge 2.
```

Whenever $2 \nmid h_{K_{2t}}$ and odd bad-prime contributions vanish
(e.g. squarefree odd part of $\mathrm{disc}(g_{2t})$; claimed
$t = 2,4,5,7,8$), rank $J(C_t)(\mathbb{Q}) \le g - 1$ automatically —
Chabauty regime with no unit search. (**UNVERIFIED** as a whole;
Theorems 2–3 algebra is what Lean will check.)

### 7.2 $C_6$ ($t = 6$, genus 5) stress test and counterexample

$2t - 1 = 11$ prime, so $\tau(11) - 1 = 1$: no cyclotomic units besides
$u_1 = -3 - z$. Minkowski–LLL nevertheless found a **non-cyclotomic,
non-square norm-$(+1)$ unit $w \in \mathbb{Z}[z]^\times$**
(counterexample to the naive cyclotomic-only conjecture; explicit $w$
was in a formula image in chat), verified non-square at
$(p, r) = (11, 7)$, passing $p = 2$ (Theorem 2), $p = 3$
($\mathrm{disc}/9 = 5909 \equiv 2 \pmod 3$, unramified
$\mathbb{Q}_3(\sqrt{5909})$, residue field $\mathbb{F}_9$), and odd bad
primes $47$ and $8995391$ (Legendre $+1$). Theorem 4 still forces
$\dim(\text{unit Selmer}) \le g - 1 = 4$ (in fact $\le 3$ on $C_6$), so
Chabauty still applies. All **UNVERIFIED** here.

### 7.3 Architectures B and C (open)

- **B:** subspace-theorem route — ineffective bounds, open.
- **C:** BHV (Bugeaud–Hanrot–Voutier)-type route — Hilbert class field
  degree grows with $t$, open.

---

## 8. Zone 5 Route A: Exact-3 $p = 2$ multi-differential Chabauty

Blocker A2 (the $O(g)$ barrier) claimed crushed (Jay/Gemini,
**UNVERIFIED**; algebraic core **LEAN-GREEN**,
`ct_padic2_chabauty_exact3.lean`, `ct_padic2_chabauty_exact3_check1.log`:
`ct_mod2_exact_three`, `central_binom_even`,
`padic2_tail_strict_deg1`–`deg4`).

### 8.1 Exactly 3 $\mathbb{F}_2$-disks, all $t \ge 2$

Over $\mathbb{F}_2$: $y = 0 \Rightarrow x \in \{0,1\}$;
$y = 1 \Rightarrow x^2 + x = 2t - 1 \equiv 1 \pmod 2$, no solution.
Hence $\#C_t(\mathbb{F}_2) = 3$ identically — only
$\{\infty, (0,0), (0,-1)\}$, zero extra disks for any $t$.

### 8.2 Disk $\infty$ zero-collision (all $t \ge 2$)

In the smooth $\mathbb{Z}_2$-chart at $\infty$
($Y = 1/y$, $X = x/y^t$, $X^2 + XY^t = \sum_{k=1}^{2t-1} Y^k$):
$Y(X) = X^2 - X^4 + \dots \in \mathbb{Z}_2[[X]]$, first odd power at
$X^{2t+1}$. For $0 \le j \le t-2$ the $X^1$-coefficient of
$\omega_j/dX$ is identically $0$; any annihilating
$\omega = \sum c_j \omega_j$ with $c_{g-1}$ odd has
$\int_\infty^P \omega = -c_{g-1}X + 0\cdot X^2 + \sum_{n\ge3} \frac{b_{n-1}}{n} X^n$,
and $nk - v_2(n) > k$ for $n \ge 3$, $k \ge 1$
(Lean: `padic2_tail_strict_deg1`) — disk $\infty$ holds only $\infty$.
This replaces the Katz–Rabinoff–Zureick-Brown $O(g)$ bound with
exact-3, given rank $\le g - 2$.

### 8.3 Disks $(0,0)$, $(0,-1)$: multi-differential Newton intersection ($t \ge 4$)

On $y \in 2\mathbb{Z}_2$, $(2x+1)^{-1} = (1 + 4S)^{-1/2}$ has every
non-constant coefficient even since
$\binom{2k}{k} = 2\binom{2k-1}{k-1}$ (Lean: `central_binom_even`).

- **Single-differential kill:** if some $\omega \in V_{\mathrm{ann}}$
  has $c_0$ odd, $c_1$ even, then $(c_1 - 2c_0)/2 \in \mathbb{Z}_2$
  removes the $n = 2$ collision; both disks $\le 1$ point each.
- **Two-differential kill** (every $\omega$ has $c_0$ even, as on
  $C_3, C_4$): with
  $\omega^{(1)} = (c_0 + y + \dots)\frac{dy}{2x+1}$, $v_2(c_0) = a \ge 1$,
  and $\omega^{(2)} = (d_0 + 0\cdot y + y^2 + d_3y^3 + \dots)\frac{dy}{2x+1}$,
  $v_2(d_0) = b \ge 1$, $d_3$ even: $nk - v_2(n) > 2k - 1$
  (`padic2_tail_strict_deg2`) forces any nonzero root of
  $\int_0^y \omega^{(1)} = 0$ to have $k = v_2(y) = a + 1 \ge 2$;
  $nk - v_2(n) > 3k$ for $n \ge 5$, $k \ge 2$
  (`padic2_tail_strict_deg3`) then forces $b = 2(a+1)$. Hence for
  $b \ne 2(a+1)$ (including $b = \infty$) no common nonzero zero —
  both disks locked to one rational point.
- **Resonance breaker:** if $b = 2(a+1)$, a third differential
  $\omega^{(3)} = (e_0 + y^3 + \dots)\frac{dy}{2x+1}$ adds
  $v_2(e_0) = 3a + 1$ via $nk - v_2(n) > 4k - 2$
  (`padic2_tail_strict_deg4`).

**Live check $C_4$ (UNVERIFIED):** $L(22D_0) = (2^2\cdot15,\ 2^3\cdot61,\ 2^3\cdot3)$
gives $a = 1$, $b = 1 \ne 4$, $c_2$ odd — $C_4(\mathbb{Q}) =
\{\infty, (0,0), (0,-1)\}$ at $p = 2$ alone. On $C_3$,
$L(14D_0) = (2^2\cdot39,\ 2^4\cdot17)$, $\dim V_{\mathrm{ann}} = 1$,
one spurious 2-adic root at $v_2(y) = 3$: $g - r \ge 2$ is the exact
threshold.

### 8.4 Blocker A1 — what remains on Route A

Theorem 4 gives $\dim(\text{unit Selmer}) \le g - 1$; Exact-3 needs
$\dim \mathrm{Sel}^{(2)}(J(C_t)/\mathbb{Q}) \le g - 2$ uniformly for
$t \ge 6$. Missing: (i) uniform control of
$\mathrm{Cl}(K_{2t})[2]$ across the infinite non-Galois degree-$(2t-1)$
family (open problem in algebraic number theory), and (ii) one more
uniform $\mathbb{F}_2$-obstruction on units/bad primes, despite
non-cyclotomic $\mathbb{Z}[z]$-units like $C_6$'s $w$. Candidate next
steps: 2-Selmer/class-group structure on $C_6, C_7, C_8$;
higher-degree universal half-integer units; $p = 3$ local kills.

---

## 9. Zone 4: effective $abc$ and the Witt-length audit

### 9.1 $abc$ on the Pell triple (CONDITIONAL, LEAN-GREEN)

$\mathrm{rad}(ABC) \le (y-1)(2x+1)(3y+1)y$, so H2 solutions are
exceptional $abc$ triples with deficit
$\eta \ge 0.0635$ ($t \ge 3$, $\varepsilon = 1/16$) and
$\eta \ge 0.2324$ ($t \ge 5$, $\varepsilon = 1/4$) for $y \ge 62$.
**If** Theorem A of the effective-$abc$ manuscript (Family 383 /
OpenAI claimed $abc$ proof) holds, the $\mathrm{rad}^{1+\varepsilon}$
branch is impossible and

```math
4y^{2t} \le \mathrm{tow}_6(5\cdot10^{15}) \quad (\varepsilon = 1/4),
```

turning the wall into a finite box. Tightened
(`h2_zones1_to_4_master.lean`, **LEAN-GREEN**,
`h2_zones1_to_4_master_check1.log`): $\varepsilon = 1/3$,
$N = 4$ gives $4y^{2t} \le \mathrm{tow}_6(4\cdot10^{15})$ for $t \ge 6$.
`h2_abc_reduction.lean` (235 lines, **LEAN-GREEN**,
`h2_abc_reduction_check1.log`) formalises exactly this bridge with
Theorem A as labelled hypotheses `EffectiveABCReal` /
`EffectiveABCQuarter` (`pell_eq_of_repunit`, `pell_triple_coprime`,
`rad_pell_le`, `h2_wall_bounded_by_effective_abc`). Theorem A itself is
**not proved** in the file; the intermediate box is unsearchable.
Vendoring the claimed $abc$ formalisation was already judged infeasible
for H1 (507 files / 104,499 lines / checker limits).

### 9.2 Witt-length audit (rational core LEAN-GREEN; Gumbel/tower UNVERIFIED)

Can Lemma 3.2's Witt length $s$ be crushed for the H2 power pair
$(X^2, y^{2t})$? `h2_witt_audit.lean` formalises the rational
certificates (`s2_alpha_cap`, `s2_cap_below_threshold`,
`weight_exponent_forced`, `smin_table_lt_manuscript`); finite-field
nullity, Gumbel volume, and $\mathrm{tow}_6 \to \mathrm{tow}_5$ are
labelled hypotheses.

- **$s = 2$ ceiling:** exact $\mathbb{F}_p$ linear algebra in
  $W_2(\mathbb{F}_p)$ caps $\alpha_{\max} = 2/5 = 0.4000$
  ($p = 3,5$ attain it; $p = 7$: $8/21 \approx 0.3810$;
  $p = 11$: $13/33 \approx 0.3939$), below the $0.4348$ needed at
  $2t = 10$ and below the strict $0.4000$ threshold as $t \to \infty$.
  Ghost identity
  $w_1(G^e) \equiv g_0^{ep} + ep\,g_0^{(e-1)p}g_1 \pmod{p^2}$ makes
  $X$-degree $\ge \alpha D_0$ give $g_0^{(e-1)\alpha D_0}$
  divisibility for free. Tiny $s$ is impossible.
- **Weight $\phi(j) = j$ forced:** Witt multiplication needs
  $\phi(i) + \phi(j) \le \phi(i+j)$ (at least linear); simplex
  concentration needs $\sum 1/\phi(j)$ divergent (at most linear).
  Fluctuations decay like $1/h_{s-1} \approx 1/\log s$.
- **Exact Gumbel-simplex volume** vs. the manuscript's 4th-moment bound
  ($\Delta_m = 4/h_{s-1}$): $s_{\min} \approx 4.4\times10^{13}$
  ($t \ge 3$), $1.8\times10^6$ ($t \ge 5$), $9.1\times10^4$
  ($t \ge 6$), $1.2\times10^4$ ($t \ge 10$), $512$–$1670$ (large $t$),
  vs. manuscript $s = 2^{4\cdot10^9}$ at $\eta = 1/4$. Gain:
  $\mathrm{tow}_6 \to \mathrm{tow}_5$, one exponential level shaved.
- **Box still unsearchable:** digit parameter $k \ge 2^{s^{120}}$
  (Hermite-transport height $C(L_+) = C_s e^{L_+/32}$,
  $L_+ \sim s^{116}$); even $s = 512$ is beyond finite search.

### 9.3 Route B (Zone 5 alternative)

Two-place auxiliary polynomials / crushing the finite-box ceiling —
named as the alternative to pushing Blocker A1; no results recorded yet.

---

## 10. Zone 5: the wall, stated precisely

```math
62 \le y,\quad y \text{ even},\quad 6 \le t,\quad
4y^{2t} \le \mathrm{tow}_6(5\cdot10^{15}),\quad
y \text{ outside Zone 3 free kills}.
```

Everything outside Zone 5 is banked or queued (§2). Inside it, the two
live routes are **Route A** (Architecture A + Exact-3, blocked on A1:
uniform $\mathrm{Sel}^{(2)} \le g-2$ and $\mathrm{Cl}(K_{2t})[2]$) and
**Route B** (auxiliary polynomials / finite-box ceiling). Strategic
alternative: pivot to R1.H3 (past R1.H3.R4), where unconditional leaves
remain open without a $\mathrm{tow}_5$ gap. That choice is Jay's.

---

## 11. Dead ends and corrections (do not repeat)

- **BGK Padé:** branch point $\sqrt{a-1}$, no cutoff for H2 (unlike H1).
- **Congruence/Jacobi thinning:** CRT/Hensel ceiling, 0% closure.
- **Composite-$t$ descent (Path 2):** no degree drop.
- **Laurent bound:** cannot touch $\ell = 0$; do not formalise.
- **Fencepost $k = 3$:** mathematical no-go.
- **Cyclotomic-only units:** false at $t = 6$ (§7.2).
- **$s = 2$ Witt length:** capped at $\alpha = 2/5$ (§9.2).
- **Corrected claims:** $C_3$ Jacobian order table (first version
  wrong); $C_5$ subgroup order 72 not 36; $C_4$ Coleman direction
  $(2,1,1)$ is $L/3$ normalisation; `h2_ct_algebra` theorems 2–3 false
  as first stated (fixed); naive $abc$ triple replaced by Pell triple;
  Gemini's claimed DeepMind PR #102 closing H1 was false (checked) —
  verify every external claim before formalising.

---

## 12. Lean file index and serial check queue

Branch: `Goormaghtigh.goormaghtigh_conjecture.R1.H2` (exact Left to
Solve id) in JasonSandoz/goormaghtigh-lean. Checks run **serially, one
at a time** (parallel checks OOM at exit 137 on this machine); commit
before the check and after green, detailed message + README update,
fetch-first (another agent shares the GitHub; no force-push, no
clobber). Check command pattern, from the formal-conjectures directory:

```bash
lake env lean ~/workspace/goormaghtigh/<file>.lean > <log> 2>&1
# then independently: grep -c error <log>; grep sorryAx <log>; grep axioms <log>
```

**Green (all 23 H2 files — 0 errors, 0 `sorry`, standard axioms only, Lean `v4.34.1`):**
`h2_r2_h1.lean` ($t = 2$, `h2_r2_h1_check4.log`) plus all 20 items of `h2_check_queue.md`:

**Serial queue** (`h2_check_queue.md`, all 20 items completed):

1. ~~`h2_free_aligned`~~ **LEAN-GREEN** (`h2_free_aligned_check5.log`)
2. ~~`h2_trackB_ruleB_check.lean`~~ **LEAN-GREEN** (`h2_trackB_ruleB_check4.log`)
3. ~~`h2_trackB_closed_check.lean`~~ **LEAN-GREEN** (`h2_trackB_closed_check2.log`)
4. ~~`c3_mod13_sieve.lean`~~ **LEAN-GREEN** (`c3_mod13_sieve_check3.log`)
5. ~~`c4_mod5_sieve.lean` / `h2_n8_chabauty.lean`~~ **LEAN-GREEN** (`c4_mod5_sieve_check1.log`, `h2_n8_chabauty_check1.log`; conditional on labelled Chabauty hypotheses)
6. ~~`h2_n6_chabauty.lean`~~ **LEAN-GREEN** (`h2_n6_chabauty_check2.log`; conditional on labelled Chabauty hypotheses)
7. ~~`h2_ct_algebra.lean`~~ **LEAN-GREEN** (`h2_ct_algebra_check1.log`, corrected identities)
8. ~~`c5_mod3_sieve.lean`~~ **LEAN-GREEN** (`c5_mod3_sieve_check1.log`; order-72 vs 36 note still applies)
9. ~~`h2_p2_trap_core.lean`~~ **LEAN-GREEN** (`h2_p2_trap_core_check1.log`)
10. ~~`h2_architectureA_hypotheses.lean`~~ **LEAN-GREEN** (`h2_architectureA_hypotheses_check1.log`; labelled hypotheses)
11. ~~`h2_abc_reduction.lean`~~ **LEAN-GREEN** (`h2_abc_reduction_check1.log`; conditional on Theorem A)
12. ~~`h2_witt_audit.lean`~~ **LEAN-GREEN** (`h2_witt_audit_check1.log`; rational arithmetic proved, Gumbel/tower fields labelled)
13. ~~`h2_zone_carve.lean`~~ **LEAN-GREEN** (`h2_zone_carve_check1.log`; zone kills & `Zone5Wall` labelled)
14. ~~`ct_uniform_unit_selmer.lean`~~ **LEAN-GREEN** (`ct_uniform_unit_selmer_check1.log`; labelled hypotheses)
15. ~~`h2_pronic_universal.lean`~~ **LEAN-GREEN** (via `h2_pronic_universal_check.lean`, `h2_pronic_universal_check1.log`)
16. ~~`c4_mod5_sieve.lean` (recheck)~~ **LEAN-GREEN** (`c4_mod5_sieve_check1.log`)
17. ~~`c5_mod3_sieve.lean` (recheck)~~ **LEAN-GREEN** (`c5_mod3_sieve_check1.log`)
18. ~~`h2_zones1_to_4_master.lean`~~ **LEAN-GREEN** (via `h2_zones1_to_4_master_check.lean`, `h2_zones1_to_4_master_check2.log`; tightened with Z5-1..Z5-3, conditional on labelled hypotheses)
19. ~~`ct_padic2_chabauty_exact3.lean`~~ **LEAN-GREEN** (`ct_padic2_chabauty_exact3_check1.log`)
20. ~~`ct_phi2_formal_group.lean`~~ **LEAN-GREEN** (`ct_phi2_formal_group_check1.log`; §14)
21. ~~`h2_zone5_cuts.lean`~~ **LEAN-GREEN** (`h2_zone5_cuts_check1.log`; Theorems Z5-1..Z5-4, §15)

Supporting files (all **LEAN-GREEN**): `h2_free_kills.lean`
(`h2_free_kills_check2.log`), `h2_trackB_engine.lean` &
`h2_trackB_ruleB.lean` (`h2_trackB_ruleB_check4.log`),
`h2_trackB_helpers.lean` & `h2_trackB_closed.lean`
(`h2_trackB_closed_check2.log`), `gen_h2_trackB_certs.py`, and
`quad_ideal_bridge.lean`.

**Remaining non-Lean cleanup:** certify $h_{K_8} = h_{K_{10}} = 1$ via
PARI/GP `bnfcertify`; 3-adic integral on $C_5$; build
`c3_jacobian`/`c3_selmer`/`c3_chabauty13` and clones for $C_4, C_5$ —
all gated on Mathlib gaining Jacobian/2-descent/Coleman machinery or
on labelled-hypothesis acceptance at submission.

---

## 13. Sources

- `h2_plan.md` — running plan, audits, zone carve, queue notes.
- README on branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2` —
  scientific-paper write-up, status snapshots.
- Jay/Gemini chat + PDFs in `~/workspace/user/files/` (free kills,
  Track B engine, Rule B, helpers, Zones 1–4 modules) — theorem
  guidance, **Credit: Gemini (Google) Neon High**.
- `lab/h2-trackb-audit.md`, `lab/c4-audit/` — independent audits.
- Lean files listed in §12; check logs alongside them.

---

## 14. Zone 5, Route B audit, $C_6$, and the $\Phi_2$ formal group

All claims in this section are **UNVERIFIED** (Jay/Gemini) unless a Lean
file is named; `ct_phi2_formal_group.lean` is **LEAN-GREEN**
(`ct_phi2_formal_group_check1.log`, 0 errors, standard axioms only).
**Credit: Gemini (Google) Neon High — theorem guidance.**

### 14.1 Route B, first wall: diagonal Padé approximants

Expand, in desk letters ($y=a$),

```math
f(y)=\sqrt{\frac{1+3y}{1-y}}=1+2y+2y^3-2y^4+6y^5-12y^6+\dots
\in\mathbb Z[[y]].
```

The exact diagonal Padé approximants $P_d(y)/Q_d(y)$, $d=1,\dots,6$
(maximum coefficients $2,3,4,6,10,15$), satisfy the unexpected identity

```math
(y-1)P_d(y)^2+(3y+1)Q_d(y)^2=4y^{2d+1}\qquad(d=1,\dots,6),
```

i.e. they are polynomial solutions of the *odd*-exponent (H1) Pell
equation, with coefficient growth $\approx1.57^d$. This explains both
Padé failures at once. Single-place $A$-adic Padé fails for every
proper $A\mid y$: on
$P_d(y)-Q_d(y)X\equiv0\pmod{A^{\min(2t,2d+1)}}$ the integer size is
$\sim1.57^d y^{d+t-1/2}$, and maximising

```math
\frac{\min(2t,2d+1)\log A}{(d+t-\tfrac12)\log y}
\quad\text{at }d=t-\tfrac12\text{ gives at most}\quad
\frac{2t}{2t-1}\cdot\frac{\log A}{\log y}<1
\qquad(A<y),
```

even for maximally unbalanced splits $A=y/2$.

### 14.2 Route B, second wall: two-place auxiliary polynomials collapse

Let $F(y,X)=F_{\mathrm{even}}(y,X^2)+X F_{\mathrm{odd}}(y,X^2)
\in\mathbb Z[y,X]$ vanish to order $M$ at both $(y,+f(y))$ and
$(y,-f(y))$, so $A^M\mid F(y,X)$ and $B^M\mid F(y,X)$ for
$y=AB$, $\gcd(A,B)=1$, hence $y^M\mid F(y,X)$. Adding and subtracting
the two vanishings forces the even and odd parts to vanish separately;
since $(1+3y)/(1-y)$ is rational in $y$, the minimal relation is linear
in $X^2$, so $F$ collapses to a multiple of $(y-1)X^2+(3y+1)$ — which
already equals $4y^{2t}$ at every solution. **Zero new inequality is
obtained: two-place auxiliary polynomials are a DEAD END at $\ell=0$.**

### 14.3 Route B, third wall: relative BHV / Bugeaud–Shorey stalls

Bugeaud–Shorey (2001) resolves $D_1X^2+D_2=4k^p$ via
Bilu–Hanrot–Voutier primitive divisors when a prime $p$ dividing the
exponent satisfies $p\nmid h(\mathcal O_y)$, making the relevant ideal
power principal in $\mathcal O_y$. On the $\ell=0$ wall, however,

```math
t=m=\operatorname{ord}_{\mathrm{Cl}(\mathcal O_y)}(\mathfrak A)/8
\ \Big|\ h(\mathcal O_y)/8,
```

so **every** prime $p\mid t$ automatically divides $h(\mathcal O_y)$.
BHV inside $\mathcal O_y$ is permanently blocked, and descent is forced
into the Hilbert class field $H_y$ of growing degree
$2h(\mathcal O_y)\sim y$, where no uniform primitive-divisor theorem
exists. Route B is therefore audited closed as an approach, not as a
solution.

### 14.4 The $C_6$ stress test ($t=6$, $n=12$, genus $5$)

Exact invariants claimed: point counts over $\mathbb F_{2^k}$,
$k=1,\dots,5$, give $N_{1\dots5}=[3,9,3,9,13]$ and
$c_{1\dots5}=[0,2,-2,0,-8]$ for the $p=2$ zeta function.
$\#C_6(\mathbb F_5)=4$ (points $\infty$, $(0,4)$, $(0,1)$, and the
Weierstrass point $(4,0)$), and for $D_0=[(0,1024)-\infty]$,

```math
\operatorname{ord}_{\mathbb F_5}(D_0)=1406=2\cdot19\cdot37,
\qquad 703D_0=[(4,0)-\infty],\qquad \gcd(33,1406)=1,
```

so $D_0$ has order coprime to $33$ modulo $5$. Computing $33D_0$ and
$66D_0$ at $2^{90}$ precision in $J(C_6)(\mathbb Q_2)$ gives
$u(y)$-valuation patterns $[-2,-1,-2,0,-2,0]$ and $[-9,-5,-6,-1,0,0]$
(mixed infinity/finite Newton polygons). Since
$\dim(\text{unit Selmer})=3=g-2$ on $C_6$ (with the non-cyclotomic unit
$w=u_2u_3\in\mathbb Z[z]^\times$ of §7.2), closing $C_6$ completely
requires checking whether the two extra Selmer classes lift to rational
divisors or lie in $\Sha[2]$ (via 4-descent / height search) before
running the 2-adic integral on all generators.

### 14.5 Correction: the exact $\Phi_2$ formal group law

Checking $\Phi_2(P+\frac{z^t}{2}R)=RP^{-1}\bmod(2,z^{t-1})$ against
square-closure (§7.1, Theorem 2) shows the naive additive formula is
**false in full**: $\lambda=z^2+\dots+z^{t-2}$-type terms survive modulo
$z^{t-1}$ for $t\ge3$. The exact statement is:

**Theorem ($\Phi_2$ formal group).** On the full quotient
$\mathcal O_{K_{2t},2}^\times/\mathbb Z_2[z]^\times$,
$\Phi_2(P+\frac{z^t}{2}R)=RP^{-1}$ is an exact group isomorphism onto
$(\mathbb F_2[z]/(z^{t-1}),\star)$ under

```math
x\star y=\frac{x+y}{1+\lambda xy},
\qquad
\lambda\equiv z+z^2+\dots+z^{t-2}\pmod{(2,z^{t-1})},
```

an exponent-2 abelian group law ($x\star x=0$), verified against actual
$\mathcal O_{K_{2t},2}$ multiplication for $t=3,4,5,6$. The first two
coordinates collapse to ordinary XOR: in $\mathbb F_2[z]/(z^2)$,
$\lambda=z$ and $(x_0+y_0)x_0y_0=x_0^2y_0+x_0y_0^2=0$ identically, so
both the $z^0$- and $z^1$-coordinates of $\Phi_2$ are literal additive
homomorphisms into $(\mathbb F_2^2,+)$, with $\Phi_2(v_t)=(1,0)$ for
the universal half-integer unit $v_t$ of Theorem 3.

Lean formalisation (**LEAN-GREEN**, `ct_phi2_formal_group.lean`,
`ct_phi2_formal_group_check1.log`, 123 lines, 0 errors, 0 `sorry`,
standard axioms only): `o2Mul_comm`, `o2Mul_assoc`,
`o2Mul_sq_snd_zero` (square-closure in the pair model
$(P,R)\leftrightarrow P+\frac{z^t}{2}R$ over a characteristic-2 ring),
`phi2_mul` (the exact law $x\star y=(x+y)(1+\lambda xy)^{-1}$),
`star_self` ($x\star x=0$), `phi2_vt_eq_one` ($\Phi_2(v_t)=1\ne0$),
and `phi2_deg1_linear` (exact XOR-linearity of the
$(z^0,z^1)$-projection).

### 14.6 Where H2 stands

R1.H2 is **not completely solved**. All 23 H2 Lean files (queue items
1–20 plus `h2_r2_h1.lean` and Track B supporting modules) are now
**LEAN-GREEN** with 0 errors, 0 `sorry`, and standard axioms only:
Zone 1 ($t=2$) and Zone 2 (free kills, aligned/prime-power kills,
Track B closure for all $2\le y\le 60$, universal $\Psi.y\mid\Phi.y$
and non-Wieferich pronic kills) are proved unconditionally in Lean;
Zone 3 orbit sieves (`c3_mod13_sieve`, `c4_mod5_sieve`, `c5_mod3_sieve`),
$p=2$ trap/Exact-3/$\Phi_2$ formal-group cores are Lean-green, while
full Jacobian/ClassGroup/2-Selmer/Coleman formalisation and
`bnfcertify` certification of $h_{K_8}=h_{K_{10}}=1$ remain owed;
Zone 4 is Lean-green conditionally on effective-$abc$ Theorem A with
box $\mathrm{tow}_6(4\cdot10^{15})$; **Zone 5 is open**, blocked on
Route A by Blocker A1 (uniform $\mathrm{Sel}^{(2)}\le g-2$ and
$\mathrm{Cl}(K_{2t})[2]$ control) and on Route B by the three walls of
§14.1–§14.3, with the finite box unsearchable. The strategic
alternative — pivoting to R1.H3 past R1.H3.R4, where unconditional
leaves remain open without a $\mathrm{tow}_5$ gap — is a decision for
the project lead, recorded here without prejudice.

---

## 15. Zone 5 Unconditional Cuts (Theorems Z5-1 through Z5-4) — LEAN-GREEN

Formalised unconditionally in `h2_zone5_cuts.lean` (**LEAN-GREEN**,
`h2_zone5_cuts_check1.log`, 0 errors, 0 `sorry`, zero `nlinarith`,
standard axioms only) and wired into the tightened master reduction
`h2_zones1_to_4_tight_zone5` in `h2_zones1_to_4_master.lean`
(**LEAN-GREEN**, `h2_zones1_to_4_master_check2.log`):

1. **Theorem Z5-1 (`z5_one_add_not_nine_dvd`, `z5_one_add_prime_kill`):**
   $(y + 1) \mid R_{2t}(y) = x^2 + x + 1$, so $9 \nmid (y + 1)$ and
   every prime $q \mid (y + 1)$ satisfies $q = 3$ or $q \equiv 1 \pmod 3$.
2. **Theorem Z5-2 (`z5_three_y_add_one_prime_kill`):**
   Every prime $q \mid (3y + 1)$ satisfies $q \equiv 1 \pmod 3$.
3. **Theorem Z5-3 (`z5_mod_three_eq_two_lock`):**
   When $y \equiv 2 \pmod 3$: $t$ is odd, $y \not\equiv 8 \pmod 9$,
   $3 \nmid t$, and $\frac{y + 1}{3} \cdot t \equiv 1 \pmod 3$.
4. **Theorem Z5-4 (`z5_disc_mod_eight`, `z5_unsplit_form_disc`,
   `z5_ideal_collapse_sl2`, `z5_class_group_unsplit_dead`,
   `z5_class_group_order_structure`, `z5_ell0_class_number_dvd`):**
   For even $y \ge 2$, $\Delta_y = -(y - 1)(3y + 1) \equiv 1 \pmod 8$,
   $(y + 1)^2 - \Delta_y = 4y^2$, and the unimodular $\mathrm{SL}_2(\mathbb{Z})$
   change of variables $(u, v) = (U + V, -U)$ maps the unsplit form
   $(y, y + 1, y)$ identically to the ramified form $(y - 1, y - 1, y) = \mathfrak{D}$.
   In any finite abelian group modeling $\mathrm{Cl}(\mathcal{O}_y)$ with
   $[\mathfrak{D}]$ of order $2$ and $[\mathfrak{Y}] = [\mathfrak{D}]$:
   the unsplit case ($B = 1$) is unconditionally impossible; every
   nontrivial split forces $[\mathfrak{D}] = [\mathfrak{A}]^{4t}$,
   $\mathrm{ord}([\mathfrak{A}]) \mid 8t$,
   $\mathrm{ord}([\mathfrak{A}]) \nmid 4t$, $8 \mid h(\mathcal{O}_y)$,
   and $\mathrm{ord}([\mathfrak{A}]) = 8m$ with $t = m(2\ell + 1)$; and
   on the $\ell = 0$ wall ($\mathrm{ord}([\mathfrak{A}]) = 8t$),
   $8t \mid h(\mathcal{O}_y)$ (in particular $48 \mid h(\mathcal{O}_y)$
   for all $t \ge 6$).

## 16. Theory 1: real-quadratic dual in $\mathbb{Z}[\sqrt{y-1}]$ — UNCHECKED

**Credit: Gemini (Google) Neon High — theorem guidance.**

New file `h2_real_quad_theory1.lean` (801 lines, self-contained, Mathlib only)
banks Theory 1. **It has not been checked yet**: no Lean kernel check has
been run on this file, so nothing in this section is claimed LEAN-GREEN.
The source claims zero `sorry`, zero `nlinarith`, standard axioms only
(the only `sorry` occurrence in the extracted file is in its doc comment);
that claim awaits Check 1, including the five `#print axioms` lines at the
end of the file. R1.H2 is not closed; Zone 5 remains open.

### 16.1 The real-quadratic Pell form

A solution of $x^2+x+1=R_{2t}(y)$ ($y\ge2$, $t\ge2$, desk letters) satisfies

```math
(2y^t)^2-(y-1)(2x+1)^2=3y+1,
```

i.e. $u^2-(y-1)v^2=3y+1$ with $u=2y^t$, $v=2x+1$ in
$\mathbb{Z}[\sqrt{y-1}]$ (`pell_real_quad_eq`).

### 16.2 Theorem T1-1: the family $y=m^2+1$ is impossible

For every $m\ge1$ and $t\ge2$, $x^2+x+1\ne R_{2t}(m^2+1)$
(`h2_square_plus_one_impossible`). Here $y-1=m^2$, so the Pell form
factors over $\mathbb{Z}$:
$(u-mv)(u+mv)=3y+1$ with $u=2y^t$, $v=2x+1$. But $u>3y+1$ for $t\ge2$,
while $u-mv\ge1$ forces $u+mv\le(u-mv)(u+mv)=3y+1<u$, a contradiction.
This kills the entire infinite family $y=m^2+1$ unconditionally
(pending check).

### 16.3 Theorem T1-2: circle-group period engine

`realQuad_circle_period_kill` is a general modular engine in
$\mathbb{Z}[\sqrt D]$: multiplication, norm, and powers are modelled as
pairs $(u,v)$ (`rqMul`, `rqNorm`, `rqPow`) and reduced mod $M$
(`rqMulMod`, `rqPowMod`, `rqCast`). If $\varepsilon^P\equiv(1,0)\pmod M$
and no $r<P$ gives $M\mid U_r$ with $V_r$ odd, then no $k$ does either —
period reduction in $(\mathrm{ZMod}\ M)^2$. This is the tool intended to
discharge finite bases (e.g. mod-$y$ / mod-$2y^2$ kills in $[62,600]$) by
`decide`, once checked. The modulus hypothesis is $1\le M$ (the $M=0$
case, where $2\mid0$, is excluded explicitly); parity of $V_r$ is read off
via `ZMod.natCast_zmod_val` and `ZMod.intCast_eq_intCast_iff_dvd_sub`
when $2\mid M$.

### 16.4 Theorem T1-3: even square bases $y=z^2$

For even $z\ge2$ on the principal class in $\mathbb{Z}[\sqrt{z^2-1}]$:

- `h2_square_base_odd_impossible`: odd Pell indices are always odd, hence
  never equal $2z^{2t}$.
- `h2_square_base_principal_pos_kill`: $U_{2r-2}(z)=2z^{2t}$ forces
  $z^2\mid r$ and $z^2\le t$, killing all $2\le t<y$ on this branch.
- `h2_square_base_principal_neg_kill`: $U_{-2r-2}(z)=2z^{2t}$ forces
  $z^2\mid r$ and $z^2+2\le t$, killing all $2\le t\le y+1$ on this branch.

The divisibility $z^2\mid r$ comes from a universal binomial-recurrence
valuation theorem; the bound on $t$ is Archimedean growth of the Pell
sequence. Together with T1-1 this attacks Zone 5 from the base side:
square and square-plus-one bases are excluded or pushed to $t\ge y$.

### 16.5 Status

UNCHECKED — queued for Check 1 (`lake env lean h2_real_quad_theory1.lean`,
then grep the log for `error`/`sorryAx`/axioms independently). Next
planned theory: Theory 2, Eisenstein UFD in $\mathbb{Z}[\omega]$.

## 17. Zone 5 Theory 2: Eisenstein UFD and CM biquadratic triple-norm identity (UNCHECKED)

`h2_cm_biquad_theory2.lean` (303 lines, self-contained, Mathlib only)
banks Theory 2 for Zone 5. **Status: UNCHECKED** — committed before
Check 1, nothing claimed LEAN-GREEN; the file states zero `sorry`,
zero `nlinarith`, standard axioms only, to be verified by
`lake env lean h2_cm_biquad_theory2.lean` plus independent grep of
the log for `error`/`sorryAx`/axioms. Credit: Gemini (Google) Neon
High — theorem guidance.

### 17.1 Even-base coprimality bridge

For even $y\ge2$, $t\ge1$ (desk letters, $x^2+x+1=R_{2t}(y)$):

```math
R_{2t}(y)=R_t(y)\,(y^t+1),\qquad \gcd(y^t+1,\,R_t(y))=1
```

(`repunit_even_split`, `repunit_coprime_add_one`). Any common divisor
divides $2$, and $y$ even excludes $2$. This splits the even-length
repunit into two coprime factors, the entry point for Eisenstein
factorisation in $\mathbb{Z}[\omega]$, $\omega^2+\omega+1=0$.

### 17.2 Concrete Eisenstein arithmetic

`eisenMul`, `eisenConj`, `eisenNorm` model $\mathbb{Z}[\omega]$ as
pairs $(u,v)\leftrightarrow u+v\omega$ with
$N(u+v\omega)=u^2-uv+v^2$; `eisenMul_conj` and `eisenNorm_mul` give
exact norm multiplicativity.

### 17.3 CM biquadratic triple norm and square identity

In $L=\mathbb{Q}(\omega,\sqrt{y-1})$, with $s^2=y-1$,
$\Xi=\alpha-s\bar\gamma$ and the five Eisenstein factorisation
equations $\alpha\bar\alpha=Y_t+1$,
$(y-1)\gamma\bar\gamma=Y_t-1$, $\alpha\gamma=x-\omega$,
$\bar\alpha\bar\gamma=x+1+\omega$ (where $Y_t=y^t$), all three
subfield norms collapse over any commutative ring $R$
(`cm_norm_real`, `cm_norm_imag`, `cm_norm_eisen`, `cm_Z_norm`):

```math
N_{K^+}(\Xi)=2y^t-(2x+1)s,\quad
N_{K^-}(\Xi)=2-(2\omega+1)s,\quad
Z=\alpha^2-(y-1)\bar\gamma^2,\ \ Z\bar Z=3y+1
```

where $K^+=\mathbb{Q}(\sqrt{y-1})$,
$K^-=\mathbb{Q}(\sqrt{-3(y-1)})$, $K_0=\mathbb{Q}(\omega)$. The
imaginary norm is constant in $x$ and $t$, and
$N_{\mathbb{Q}}(2-\sqrt{-3(y-1)})=3y+1$. Multiplying gives the exact
biquadratic square identity (`cm_biquad_square_identity`):

```math
(3y+1)\,\Xi^2=\bigl(2y^t-(2x+1)s\bigr)\bigl(2-(2\omega+1)s\bigr)Z
```

### 17.4 Split-prime CM 2-descent obstruction

`cm_unit_isSquare` and `cm_split_prime_mod_isSquare`: for every odd
prime $p\nmid(3y+1)$ splitting completely in $L$
($r_3^2=-3$, $r_D^2=y-1$ in $\mathbb{F}_p$), all four embeddings
$(\pm r_3,\pm r_D)$ of

```math
\frac{\bigl(2y^t-(2x+1)s\bigr)\bigl(2-r_3s\bigr)Z}{3y+1}\in\mathbb{F}_p
```

must be quadratic residues (`IsSquare`). This is the local
2-descent condition intended to sieve Zone 5 bases: a single split
prime where any embedding is a non-residue kills that base.
Zone 5 / R1.H2 remains open; this banks the algebraic engine,
unchecked.

## 18. Zone 5 Theorems T1-4 and T1-5: Dual-Number Sign Lock (Lean written, UNCHECKED)

**Status: theory/computation UNVERIFIED (2026-12-17); Lean
algebraic core now written in `h2_dual_number_sign_lock.lean`
(346 lines, §18.4) but UNCHECKED — pushed before any Lean check
was run. Nothing here is claimed LEAN-GREEN, and Zone 5 / R1.H2
remains open.**
Credit: Gemini (Google) Neon High — theorem guidance.

Claim: the last $4$ surviving bases in $[62,600]$ are dead for
all $t\ge1$, hence all $30/30$ Zone 5 survivors — all $270$ even
bases $62\le y\le600$ — are dead for every $t\ge1$.

### 18.1 T1-4: the Dual-Number Sign Lock

In $\mathbb{Z}[\sqrt{y-1}]$ write

```math
2y^t+X\sqrt{y-1}=\alpha_0\varepsilon_+^k,\qquad
\alpha_0=u_0+v_0\sqrt{y-1},\quad N(\alpha_0)=3y+1,
```
```math
\varepsilon_+=T+W\sqrt{y-1},\qquad N(\varepsilon_+)=+1,\quad T>0.
```

*Positivity lock.* Since $u_0^2-(y-1)v_0^2=3y+1>0$, both real
embeddings $u_0\pm v_0\sqrt{y-1}$ share the sign of $u_0$.
As $\varepsilon_+>0$ and $\bar\varepsilon_+>0$,
$\operatorname{sgn}(U_k)=\operatorname{sgn}(u_0)$ for every
$k\in\mathbb{Z}$; $U_k=2y^t>0$ forces $u_0>0$.

*Dual-number collapse.* Modulo $y-1$ the radical squares to $0$:

```math
\mathbb{Z}[\sqrt{y-1}]/(y-1)\cong
\bigl(\mathbb{Z}/(y-1)\mathbb{Z}\bigr)[\delta]/(\delta^2),
\qquad \delta^2=0.
```

*Simultaneous sign system.* For every odd prime $q\mid(y-1)$,
$T^2\equiv1\pmod q$ gives $\tau_q(\varepsilon_+)\in\{+1,-1\}$ and
$u_0^2\equiv3y+1\equiv4\pmod q$ gives
$u_0\equiv2\sigma_q(\alpha_0)\pmod q$,
$\sigma_q\in\{+1,-1\}$. Every solution, any $t\ge1$, must satisfy
the resulting simultaneous sign system (its display formula was
truncated in the source message and is not reconstructed here).

Claimed effect across the $24$ Theory-1 solvable bases in
$[62,600]$: $9/24$ killed outright for all $t\ge1$
($66,92,246,276,336,416,426,456,540$) and the parity of $k$
locked on $11/24$ more.

### 18.2 The four remaining survivors in $[62,600]$

Combined with the auxiliary-prime circle sieve
($U_k\bmod q\in2\langle y\rangle\subseteq\mathbb{F}_q^\times$):

| $y$ | Claimed kill, all $t\ge1$ |
|---|---|
| $92$ ($D=7\cdot13$) | Sign lock alone: $\tau_7=-1$, $\tau_{13}=+1$; neither parity gives $+2\pmod{91}$ on either class |
| $576$ ($D=5^2\cdot23$) | Parity collision: sign lock forces $k$ odd on both classes; Theory 1 mod $576$ and Theory 2 (CM) force $k$ even |
| $542$ ($D=541$) | Auxiliary prime $q=7$, $\operatorname{ord}_7(\varepsilon_+)=1$, $\operatorname{lcm}=272$ — **row truncated in source; completion unknown** |
| $596$ ($D=5\cdot7\cdot17$) | Auxiliary prime $q=61$, $\operatorname{ord}_{61}(\varepsilon_+)=6$, $\operatorname{lcm}=444$ — **row truncated in source; completion unknown** |

The truncated rows must be supplied and verified before either
kill is relied on; no completion is invented here.

### 18.3 T1-5: non-principal classes on even square bases

For $y=z^2$, $z\ge4$ even, $\varepsilon_+=z+\sqrt{z^2-1}$ and
$U_k\equiv u_0z^k\pmod{z^2-1}$, while $2y^t\equiv2\pmod{z^2-1}$:

```math
k\ \text{even}\implies u_0\equiv2\pmod{z^2-1},\qquad
k\ \text{odd}\implies u_0\equiv2z\pmod{z^2-1}.
```

Nagell's fundamental-domain bound gives a minimal positive
representative with

```math
u_0^2\le\frac{(3z^2+1)(z+1)}{2}<(z^2-1)^2\qquad(z\ge4),
```

($122.5<225$ at $z=4$), so $0<u_0<z^2-1$ and the congruence is
exact equality. Then $u_0=2$ gives $v_0^2=-3$, impossible, and
$u_0=2z$ gives $v_0=\pm1$, the principal class only. Combined
with the principal-class kills in `h2_real_quad_theory1.lean`
(unchecked), every solution of $x^2+x+1=R_{2t}(z^2)$ with even
$z\ge4$, $t\ge2$ would force $t\ge z^2=y$, with no
principal-class caveat. A Richaud–Degert generalisation
($y-1=m^2+r$, $r\mid4m$, Nagell bound $O(y^{3/4})<y-1$) is
proposed next. Zone 5 / R1.H2 remains open.

### 18.4 Lean formalisation: `h2_dual_number_sign_lock.lean` (UNCHECKED)

**Pushed before check; not LEAN-GREEN.** Self-contained
(Mathlib only), namespace `GoormaghtighH2DualSignLock`, queued
for Check 1 (queue item 21). Credit: Gemini (Google) Neon High
— theorem guidance.

Banked algebraic core:

- `positivity_lock_sq`, `positivity_lock_embeddings`: from
  $u_0^2-(y-1)v_0^2=3y+1$, $(y-1)v_0^2<u_0^2$, and for $u_0>0$
  both real embeddings $u_0\pm v_0\sqrt{y-1}$ are positive.
- `dnPow_first_dvd`, `dual_number_first_dvd`: dual-number
  collapse $U_k\equiv u_0T^k\pmod{y-1}$.
- `alpha_norm_congr`, `eps_norm_congr`:
  $u_0^2\equiv4$, $T^2\equiv1\pmod{y-1}$.
- `sign_lock_congr`: a solution first component $2y^t$ forces

```math
u_0T^k\equiv2\pmod{y-1}\qquad\text{for every }t.
```

- `sign_cases_zmod`, `sign_lock_zmod`: at an odd prime
  $q\mid y-1$, $(u_0,T^k)\equiv(2,1)$ or $(-2,-1)\pmod q$ —
  the simultaneous sign system.
- `nagell_bound_lt`: $(3z^2+1)(z+1)<2(z^2-1)^2$ for $z\ge4$.
- `eq_of_dvd_sub_of_bounds`, `t15_collapse`: given a
  Nagell-minimal representative $0<u_0<z^2-1$ (hypothesis) with
  $u_0\equiv2$ or $2z\pmod{z^2-1}$, exact collapse to
  $u_0=2z$, $v_0=\pm1$; $u_0=2$ is impossible.
- `t15_parity_congr`: even $k$ gives $u_0\equiv2$, odd $k$
  gives $u_0\equiv2z\pmod{z^2-1}$ on square bases.
- `t15_nonprincipal_kill`: conditional non-principal class
  kill — any such representative hitting $2(z^2)^t$ is the
  principal class only.

Not formalised: existence of the Pell-class decomposition
$\alpha_0\varepsilon_+^k$ and of the Nagell minimal
representative; the $[62,600]$ survivor computation (truncated
$y=542$, $y=596$ rows still flagged in §18.2); principal-class
$t\ge z^2$ kills (in `h2_real_quad_theory1.lean`, unchecked).
Zone 5 / R1.H2 remains open.

### 18.5 The dual-number theory in detail

**Idea.** Theory 1 (§16) puts a hypothetical solution on a Pell
orbit in the real quadratic ring $\mathbb Z[\sqrt{y-1}]$. The
orbit is infinite and its regulator is usually large, so
directly solving for the orbit index $k$ and exponent $t$ is
hard. The dual-number trick avoids solving either: reduce the
whole orbit modulo $y-1$. There the radical becomes nilpotent,
the orbit collapses to a one-parameter sign, and matching the
solution value $2y^t$ becomes a finite simultaneous sign
condition at the prime divisors of $y-1$ — independent of $t$.

#### Step 1: the Pell orbit

A solution of $x^2+x+1=R_{2t}(y)$ gives (Theory 1)

```math
(2y^t)^2-(y-1)(2x+1)^2=3y+1,
```

i.e. an element $2y^t+(2x+1)\sqrt{y-1}$ of norm $3y+1$ in
$\mathbb Z[\sqrt{y-1}]$. Elements of a fixed norm fall into
finitely many Pell classes; in each class every element is a
fixed representative times a power of the norm-$+1$ unit
$\varepsilon_+=T+W\sqrt{y-1}$ ($T>0$):

```math
U_k+V_k\sqrt{y-1}=\alpha_0\varepsilon_+^k,\qquad
\alpha_0=u_0+v_0\sqrt{y-1},\quad
u_0^2-(y-1)v_0^2=3y+1,
```

and a solution is exactly an index $k$ with $U_k=2y^t$ (and
$V_k=2x+1$ odd). Existence of this decomposition and of the
class representatives is an input here, not formalised in the
unchecked Lean file (§18.4).

#### Step 2: positivity lock — $\alpha_0$ cannot be negated

From $u_0^2=(y-1)v_0^2+3y+1>(y-1)v_0^2$ we get
$|u_0|>|v_0|\sqrt{y-1}$, so the two real embeddings
$u_0\pm v_0\sqrt{y-1}$ cannot straddle $0$: both have the sign
of $u_0$. Since $N(\varepsilon_+)=+1$ and $T>0$, both
$\varepsilon_+$ and $\bar\varepsilon_+$ are positive, hence
multiplying by $\varepsilon_+^k$ never changes either sign,
for any $k\in\mathbb Z$:

```math
\operatorname{sgn}(U_k)=\operatorname{sgn}(u_0)
\qquad\text{for every }k.
```

A solution has $U_k=2y^t>0$, so $u_0>0$ in every class that can
occur. This removes the trivial sign ambiguity
$\alpha_0\leftrightarrow-\alpha_0$ before any congruence is
taken — without it, every sign condition below would have a
spurious negated solution.

#### Step 3: dual-number collapse modulo $y-1$

Reduce coefficients modulo $y-1$. The defining relation
$(\sqrt{y-1})^2=y-1$ becomes $\delta^2=0$:

```math
\mathbb Z[\sqrt{y-1}]/(y-1)\;\cong\;
\bigl(\mathbb Z/(y-1)\mathbb Z\bigr)[\delta]/(\delta^2),
\qquad \delta^2=0,
```

the ring of dual numbers over $\mathbb Z/(y-1)$. In it,
$\alpha_0\equiv u_0+v_0\delta$ and
$\varepsilon_+\equiv T+W\delta$, and because $\delta^2=0$ the
binomial expansion of a power truncates after the linear term:

```math
\varepsilon_+^k\equiv T^k+kT^{k-1}W\delta\pmod{y-1},
```

so the first component of the whole orbit is simply

```math
U_k\equiv u_0T^k\pmod{y-1}\qquad\text{for every }k.
```

All the complicated Pell recurrence has disappeared from the
first component: only $u_0$ and the single number $T$ survive.
Matching a solution, $U_k=2y^t\equiv2\pmod{y-1}$ (since
$y\equiv1$), gives the master congruence, valid for every
$t\ge1$ at once:

```math
u_0T^k\equiv2\pmod{y-1}.
```

This $t$-independence is the point: one congruence tests all
exponents simultaneously, where circle sieves mod $y$ or
$2y^2$ must track $t$ through a period.

#### Step 4: simultaneous sign system at $q\mid y-1$

The norm equations reduce mod $y-1$ to
$u_0^2\equiv3y+1\equiv4$ and $T^2\equiv1$ (from
$T^2-(y-1)W^2=1$). At each odd prime $q\mid y-1$ this forces
pure signs:

```math
u_0\equiv2\sigma_q\pmod q,\qquad
T\equiv\tau_q\pmod q,\qquad
\sigma_q,\tau_q\in\{+1,-1\},
```

and the master congruence becomes, after cancelling $2$
($q$ odd),

```math
\sigma_q\,\tau_q^{\,k}=1
\qquad\text{for every odd prime }q\mid y-1,
```

equivalently $(u_0,T^k)\equiv(2,1)$ or $(-2,-1)\pmod q$ —
exactly `sign_lock_zmod` in the Lean file. Now read off the
consequences by parity of $k$:

- **$k$ even:** $\tau_q^k=1$, so $\sigma_q=+1$ is required at
  *every* $q\mid y-1$. One prime with $\sigma_q=-1$ kills all
  even $k$ in that class.
- **$k$ odd:** $\sigma_q\tau_q=1$ is required at every $q$,
  i.e. $\sigma_q=\tau_q$ everywhere. One prime with
  $\sigma_q\ne\tau_q$ kills all odd $k$ in that class.
- **Class killed outright:** if the signs
  $(\sigma_q,\tau_q)$ over $q\mid y-1$ are mixed so that
  neither parity works — some $q$ with $\sigma_q=-1$ and
  (the same or another) $q'$ with $\sigma_{q'}\ne\tau_{q'}$ —
  no $k$ at all can give a solution in that class, for any
  $t\ge1$.
- **Parity locked:** if exactly one parity survives, $k$ is
  forced even or forced odd in that class, a condition that
  can then collide with parity forced by other theories
  (Theory 1 mod $y$/$2y^2$, Theory 2 CM descent §17/§19).

Because the condition must hold at all $q\mid y-1$
*simultaneously* with the same $k$, bases where $y-1$ has
several prime factors with conflicting signs die immediately.
Claimed audit (§18.1, UNVERIFIED): of the $24$ Theory-1
solvable bases in $[62,600]$, $9$ die outright this way and
$11$ more get $k$-parity locked.

*Example $y=92$.* $y-1=91=7\cdot13$ with claimed
$\tau_7=-1$, $\tau_{13}=+1$ and sign patterns on both classes
such that neither even nor odd $k$ gives $U_k\equiv+2\pmod{91}$
— the sign lock alone kills $y=92$ for all $t\ge1$.

*Example $y=576$.* The sign lock forces $k$ odd on both
classes, while Theory 1 (mod $576$) and Theory 2 (CM parity,
§19.2) force $k$ even: odd $\cap$ even $=\emptyset$, so
$y=576$ dies by parity collision between theories, not by any
one theory alone. This is the general pattern to look for:
each theory locks a parity, and contradictory locks kill the
base.

The remaining claimed kills $y=542$ ($q=7$ auxiliary prime)
and $y=596$ ($q=61$) combine the sign lock with the
auxiliary-prime circle sieve $U_k\bmod q\in2\langle y\rangle
\subseteq\mathbb F_q^\times$; their source rows are truncated
(§18.2) and must be completed and verified before use.

#### Step 5: T1-5 — square bases, congruence becomes equality

For an even square base $y=z^2$ ($z\ge4$ even) everything is
explicit: $\varepsilon_+=z+\sqrt{z^2-1}$, so $T=z$ and the
master congruence mod $y-1=z^2-1$ is $U_k\equiv u_0z^k$ with
$z^2\equiv1$, while $2y^t\equiv2$. Hence

```math
k\text{ even}\Rightarrow u_0\equiv2\pmod{z^2-1},\qquad
k\text{ odd}\Rightarrow zu_0\equiv2,\ \text{i.e. }
u_0\equiv2z\pmod{z^2-1}
```

(using $z^{-1}\equiv z$). Normally a congruence this weak
would leave infinitely many $u_0$. The extra ingredient is
Nagell's fundamental-domain bound: multiplying a positive
representative by $(z,-\operatorname{sgn}v_0)$ strictly
decreases $u_0$ while keeping it positive whenever
$2u_0^2>(3z^2+1)(z+1)$, so the minimal positive representative
of each class satisfies

```math
u_0^2\le\frac{(3z^2+1)(z+1)}{2}<(z^2-1)^2
\qquad(z\ge4;\ 122.5<225\text{ at }z=4),
```

i.e. $0<u_0<z^2-1$. A number in $(0,z^2-1)$ congruent to $2$
or $2z$ mod $z^2-1$ *equals* $2$ or $2z$ — the congruence
collapses to exact equality. Then the norm equation decides:

```math
u_0=2:\quad 4-(z^2-1)v_0^2=3z^2+1\Rightarrow v_0^2=-3
\ \text{impossible};\qquad
u_0=2z:\quad 4z^2-(z^2-1)v_0^2=3z^2+1\Rightarrow v_0=\pm1,
```

and $(u_0,v_0)=(2z,\pm1)$ is precisely the principal class.
So every non-principal Pell class on every even square base
$y=z^2$, $z\ge4$, is dead for all $t$; combined with the
principal-class kills (§16, unchecked Lean) any solution
forces $t\ge z^2=y$. The mechanism to generalise is clear:
whenever $T$ is explicit and a fundamental-domain bound gives
$u_0<y-1$, the dual-number congruence becomes an exact
Diophantine equation. Richaud–Degert bases
$y-1=m^2+r$, $r\mid4m$, are the proposed next family
($T$ polynomial in $m$, Nagell bound $O(y^{3/4})<y-1$).

#### Scope and honest limits

- The sign lock is a *necessary* condition: it kills classes
  and locks parities, but a class passing it is not shown to
  contain a solution, and generic bases with $y-1$ prime (one
  sign condition, usually satisfiable) are barely constrained.
- It does not touch the large-regulator ceiling: surviving
  classes still allow the $k=0$ window $t\lesssim\sqrt y/2$
  (§19.2), so alone it cannot close Zone 5 for all $y$.
- Formalised so far (UNCHECKED, §18.4): positivity lock,
  dual-number collapse $U_k\equiv u_0T^k$, norm congruences,
  sign system, Nagell numeric bound and the $u_0=2/2z$
  collapse given a minimal representative. Not formalised:
  Pell-class decomposition, Nagell minimal-representative
  existence, the $[62,600]$ computation. Zone 5 / R1.H2
  remains open.


## 19. Theory 2 scorecard and H2 progress estimate (85–90%)

**Status labels: UNVERIFIED / CONDITIONAL where stated.
Percentages below are a Jay/Gemini progress estimate, not a
verified measure. R1.H2 is not closed; Zone 5 remains open.
No Lean check was run for this update.**
Credit: Gemini (Google) Neon High — theorem guidance.

### 19.1 Theory 2: CM biquadratic triple-norm identity

For even $y$, $\gcd(y^t+1,R_t(y))=1$, so
$x^2+x+1=(y^t+1)R_t(y)$ lifts in the UFD $\mathbb Z[\omega]$,
$\omega^2+\omega+1=0$. In the degree-4 CM biquadratic field
$L=\mathbb Q(\omega,\sqrt{y-1})$ (unit rank 1, as for
$\mathbb Q(\sqrt{y-1})$), a single element $\Xi$ has three
subfield norms collapsing to closed forms: to
$K^+=\mathbb Q(\sqrt{y-1})$, to
$K^-=\mathbb Q(\sqrt{-3(y-1)})$, and to
$K_0=\mathbb Q(\omega)$, with $Z\bar Z=3y+1$ for the Eisenstein
norm $Z$. Multiplying the three norms and dividing by
$N_{L/\mathbb Q}(\Xi)=3y+1$ gives the exact square identity
banked (unchecked) in `h2_cm_biquad_theory2.lean` (§17):

```math
(3y+1)\Xi^2=
\bigl(2y^t-(2x+1)\sqrt{y-1}\bigr)
\bigl(2-\sqrt{-3(y-1)}\bigr)Z .
```

Substituting Theory 1's
$2y^t-(2x+1)\sqrt{y-1}=\alpha_0\varepsilon_+^k$ turns each
base into a global square test in $L^\times/(L^\times)^2$:
for some $Z\in\mathbb Z[\omega]$ of norm $3y+1$ (only
$2^{\omega(3y+1)+1}$ choices up to squares in $\mu_6$),

```math
\frac{\alpha_0\varepsilon_+^k\,
\bigl(2-\sqrt{-3(y-1)}\bigr)Z}{3y+1}
\quad\text{must be a square in }L.
```

### 19.2 CM 2-descent audit, 24 solvable bases in $[62,600]$

Claimed audit (UNVERIFIED computation; 30 completely split
primes of $L$ per base):

| Outcome | Count | Bases | Explanation |
|---|---|---|---|
| Killed, all $t\ge1$ | $4/24$ | $66,336,372,456$ | No $\Xi\in L$ for any $k,Z$: ideal above $(\alpha_0)$ and $(2-\sqrt{-3(y-1)})$ has order 2 in $\mathrm{Cl}(L)[2]$, non-principal although all three subfield norms are principal |
| Parity-locked per class | $12/24$ | $92,162,180,192,200,312,330,416,432,540,576,596$ | $\varepsilon_+\notin(L^\times)^2$; each class $\alpha_0$ allows one parity of $k$ ($576$: even $k$ on both classes) |
| Both parities survive | $8/24$ | $126,246,276,366,426,510,522,542$ | $\varepsilon_+\in(K^{+\times})^2\subset(L^\times)^2$: $N(\varepsilon_-)=-1$ ($126,542$) or $D=y-1$ has a square factor ($246$: $245=5\cdot7^2$; $276$: $275=11\cdot5^2$) |

Theory 2 alone does **not** kill the four Theory-1 circle-sieve
survivors: every surviving mod-$y$ hit matches the CM-allowed
parity ($92$: odd/even; $542$: both/both,
$\varepsilon_+=\varepsilon_-^2$; $576$: even/even; $596$:
odd/even). Their claimed deaths in §18 use the dual-number
sign lock / auxiliary primes, with the $y=542,596$ rows still
flagged truncated.

**Ceiling (honest):** $L$ is CM over $K^+$, so
$\operatorname{rank}\mathcal O_L^\times=1$ with the same
regulator $R_y=\log\varepsilon_+\sim\sqrt y$ as Theory 1.
When the ideal is principal ($20/24$ bases),
$\Xi=\zeta\varepsilon_L^k\Xi_0$ still allows the $k=0$
fundamental-solution window $6\le t\lesssim\sqrt y/2$ and the
same large-$R_y$ Baker bottleneck. Local Hilbert-symbol norm
conditions for $L/K^+$ are already satisfied on circle hits
(e.g. $2y^t-(2x+1)\sqrt{y-1}\equiv1\pmod3$ for
$y\equiv2\pmod6$), explaining the parity alignment.

### 19.3 Complete Zone 5 scorecard

| Direction | Proved / killed (as labelled) | Remaining wall |
|---|---|---|
| Route A: 2-Selmer + $p=2$ Chabauty on $C_t$ | $p=2$ square-closure, $v_t$, $\Phi_2$ formal group, exact-3 $p=2$ Chabauty (Blocker A2); $C_3$–$C_5$ claimed | Uniform $\mathrm{Cl}(K_{2t})[2]$ control over $S_{2t-1}$-fields (Blocker A1); $v_t$ norm/mechanism flagged for repair in research audit |
| Route B: two-place Padé, relative BHV | Diagonal Padé $=$ H1 polynomials; two-place auxiliary polynomials collapse | Every prime $p\mid t$ divides $h(\mathcal O_y)$ at $\ell=0$ |
| ATG / Hermite transport | Effective $abc$: $4y^{2t}\le\operatorname{tow}_6(4\cdot10^{15})$ conditional; Gumbel drops $\operatorname{tow}_6\to\operatorname{tow}_5$ claimed | Sylvester–Fredholm $h(R)+h(R^{-1})\ge\Omega(1/\varepsilon)$ locks the tower |
| Thue–Minkowski / biquadratic $\mathcal O_y$ | $q^d\Psi=\pm\alpha\beta^d$ decomposition | Reduced norm $q\sim y^{0.69\text{--}0.96}$ cancels $d$ in Matveev 3-log bound |
| Theory 1: $\mathbb Z[\sqrt{y-1}]$ | $y=m^2+1$; square bases $2\le t<y$ principal, extended §18; $26/30$ bases in $[62,600]$ claimed | Generic regulator $R_y\sim\sqrt y$, $k=0$ window |
| Theory 2: Eisenstein $\to$ CM $L$ | Triple-norm and $(3y+1)\Xi^2$ identity (Lean unchecked); $4/24$ bases via $\mathrm{Cl}(L)[2]$ claimed | Same unit rank 1 and $R_y\sim\sqrt y$ when principal |
| Theory 3: Archimedean BGK over $\mathbb Q(\sqrt{y-1})$ | Exact norm calculation | Conjugate $\bar L_r\sim y^{+t(2r+1)}$ cancels $y^{-t(2r+1)}$ |

### 19.4 H2 progress breakdown: roughly 85–90%

Estimate only; conditional/unchecked items are not done.

| Part | Status | Approx. |
|---|---|---|
| Zone 1: $t=2$, all $y\ge2$ | Closed, Lean-green, standard axioms | 100% |
| Zone 2: $2\le y\le60$, odd $y$, $y\equiv4\pmod6$, prime powers, non-Wieferich pronic, $\ell\ge1$ non-pronic | Math claimed closed; Lean written, checks pending | ~95% |
| Zone 3: fixed $t=3,4,5$, all $y\ge2$ | Math claimed via 1-prime Chabauty–Coleman ($C_3$ $p=13$, $C_4$ $p=2/5$, $C_5$ $p=3$); sieve/tail Lean written; Jacobian/2-Selmer/Coleman Lean and class-number certification remain | ~85% |
| Zone 4: $4y^{2t}>\operatorname{tow}_6(4\cdot10^{15})$, even $y\ge8$, $t\ge6$ | Conditional on $abc$ Theorem A; Lean written unchecked; wiring to effective $abc$ remains | ~90% |
| Zone 5: $y\ge62$ even composite, $t\ge6$, $\ell=0$, $4y^{2t}\le\operatorname{tow}_6(4\cdot10^{15})$ | Cut by Z5 cuts, sign locks, square-base and CM descent claims; still genuinely open in full generality | ~65–70% |

Practically: R1.H2 is reduced to Zone 5 conditional on the
$abc$ bound and $t=3,4,5$ Chabauty/Selmer closures, with
family kills inside Zone 5. 100% requires either a uniform
Zone 5 breakthrough or completing Lean checks/formalisation
of the solved pieces with zero `sorry` on standard axioms.
Zone 5 / R1.H2 remains open.

---

## 20. Real-Quadratic Frontier ($y \le 2000$), Angle 1 (Even $t = 2r$), and Angle 3 (Multi-Prime $p$-adic Linear Forms)

### 20.1 Real-Quadratic Track B Frontier ($62 \le y \le 2000$, LEAN-GREEN)

Files verified **LEAN-GREEN** (0 errors, 0 `sorry`, 0 `nlinarith`, standard axioms only):
- `h2_zone5_cuts_and_nagell.lean` (`h2_zone5_cuts_and_nagell_check5.log`) — Z5-1 (`h2_kill_y_add_one_prime`, `h2_kill_y_add_one_nine`), Z5-2 (`h2_kill_three_y_add_one_prime`), Theorem T1-6 (`nagell_dual_number_descent_even_u`, `h2_small_unit_odd_T_impossible` extending small-unit annihilation from $2T < y - 1$ to $T < y - 1$ when $2 \mid W$), and the decidable Nagell-box zero-solution certifier (`h2_nagell_box_cert_kill`).
- `gen_h2_frontier_2000.py` → emits `h2_frontier_62_to_2000_rq.lean` (`h2_frontier_62_to_2000_rq_final.log`; 538 base theorems + 323 mod-6 kills + 2 prime powers = **863 / 970** even bases in $[62, 2000]$ without imaginary-quadratic class groups):
  - `y ≡ 4 (mod 6)`: 323
  - Prime powers (`128, 512`): 2
  - Theorem Z5-1 (`259` prime + `107` mod 9): 366
  - Theorem Z5-2 (`3y + 1`): 125
  - Theorem T1-1 (`y = m^2 + 1`: `290, 902, 1682`): 3
  - Theorem T1-6 / Small unit (`9` standard + `1` odd-$T$): 10
  - Decidable Nagell-Box 0-sol certificate ($T \le 10000 D$, $\max Q_{\max} = 116$, 641 total iterations): 34
  - Remainder for square / pronic / Track B certificates: 2 square bases (`576, 1296`), 37 pronic bases ($8 \le k \le 44$, all non-Wieferich), and 68 huge-$T$ bases (34 pure Rule A + 34 Collapse #1, $\max \operatorname{ord}(\mathfrak{U}^2) = 1058$).

### 20.2 Angle 1: Even $t = 2r$ ($n = 4r$, $y \equiv 0 \pmod 6$) — Cyclotomic Cuts, Zsigmondy & Quartic Pell

1. **Elementary 2-power cyclotomic cuts ($y^{2^a} + 1 \mid x^2 + x + 1$):** Writing $t = 2^a u$ ($a \ge 1$, $u$ odd), $\Phi_{2^{a+1}}(y) = y^{2^a} + 1$ divides $R_{2t}(y) = x^2 + x + 1$, forcing every prime $q \mid (y^{2^a} + 1)$ to satisfy $q \equiv 1 \pmod{3 \cdot 2^{a+1}}$. Across the 87 surviving $y \equiv 0 \pmod 6$ bases in $[62, 2000]$:

| Exponent Class | Forced Factor of $x^2 + x + 1$ | Immediate Congruence Kill | Surviving Bases in $[62, 2000]$ |
|---|---|---|---|
| $t \equiv 2 \pmod 4$ | $y^2 + 1$ | Every $y \equiv \pm 2 \pmod 5$ has $5 \mid (y^2 + 1)$ ($5 \equiv 2 \bmod 3$) $\implies$ dead | $36 / 87$ ($41.4\%$) |
| $t \equiv 4 \pmod 8$ | $y^4 + 1$ | $8 / 16$ residues mod $17$ have $17 \mid (y^4 + 1)$ ($17 \equiv 2 \bmod 3$) $\implies$ dead | $31 / 87$ ($35.6\%$) |
| $3 \mid t$ | $y^4 + y^2 + 1 = (y^2 + y + 1)(y^2 - y + 1)$ | None — both factors are norms $N(y \pm \omega)$ in $\mathbb{Z}[\omega]$, so they never have a $2 \pmod 3$ prime factor | $87 / 87$ ($100\%$) |

2. **Why Zsigmondy and quartic Pell descent do not close even $t = 2r$ uniformly (DEAD END):**
   - **Zsigmondy on $y^{2r} + 1$:** Guarantees a primitive prime divisor $q \equiv 1 \pmod{4r}$, and $(y - 1)X^2 + (3y + 1) = 4y^{4r} \bmod q$ reduces to $X^2 \equiv -3 \pmod q$, giving $q \equiv 1 \pmod{12r}$ and no further constraint. For any fixed $r$, infinitely many bases $y \equiv 0 \pmod 6$ have all prime factors of $y^{2r} + 1$ congruent to $1 \pmod{12r}$.
   - **Quartic Pell / Cohn 2-descent on $U_k = 2Z^2$ ($Z = y^r$):** Since $\varepsilon_+^{2m} \equiv -1 \pmod{2 T_m}$, we get $U_{k + 2m} \equiv -U_k \pmod{2 T_m}$. Unlike standard Pell (where $U_0 = 1$ is a fixed square), here $U_0 = u_0$ is base-dependent; worse, on $12 / 25$ of tested $y \equiv 0 \pmod 6$ bases, $T \equiv 1 \pmod 4$, forcing $T_{2^j} \equiv 1 \pmod 4$ for every $j \ge 0$ ($\left(\frac{-1}{T_{2^j}}\right) = +1$), so Cohn's sign-flip obstruction never triggers.

### 20.3 Angle 3: Multi-Prime $p$-adic Linear Forms Summed Over $p \mid y$ (DEAD END)

In $\mathbb{Z}[\sqrt{y - 1}]$, $U_k = 2y^t$ gives a $p$-adic linear form in two logarithms at every prime $p \mid y$ (with $e_p = v_p(y)$). Because $y - 1 \equiv -1 \pmod p$ for every odd $p \mid y$, the residue degree in $K^+ = \mathbb{Q}(\sqrt{y - 1})$ is $f_p = 1$ if $p \equiv 1 \pmod 4$ (split) and $f_p = 2$ if $p \equiv 3 \pmod 4$ (inert). Bugeaud–Laurent (1996, Theorem 4) incurs an explicit $p^{f_p} / (\log p)^4$ prefactor. Testing across balanced and smooth composite $y$ at worst-case regulator $R_y = \frac{1}{2}\sqrt{y}\log y$ vs. the imaginary-quadratic class-number ceiling $t_{\mathrm{imag}} \le 0.14\, y \log y$:

| Composite Base $y$ | $t_{\mathrm{imag}}$ Ceiling | Best Single Prime ($p = 2$) | Large Odd Prime $p \mid y$ | Weighted Sum Over All $p \mid y$ |
|---|---|---|---|---|
| $2 \cdot 500009 \approx 10^6$ ($p \equiv 1 \bmod 4$) | $1.93 \times 10^6$ | $1.26 \times 10^{12}$ | $2.46 \times 10^{12}$ | $2.40 \times 10^{12}$ (worse) |
| $6 \cdot 409 \cdot 419 \approx 10^6$ | $1.99 \times 10^6$ | $1.31 \times 10^{12}$ | $2.00 \times 10^{13}$ ($419$, $f = 2$) | $8.88 \times 10^{12}$ (worse) |
| $2^6 \cdot 3^4 \cdot 5^2 \cdot 7 \approx 9 \times 10^5$ | $1.74 \times 10^6$ | $1.85 \times 10^{11}$ | $4.78 \times 10^{10}$ ($p = 5^2$) | $1.93 \times 10^{11}$ (worse) |
| $2 \cdot (10^{12} + 39) \approx 2 \times 10^{12}$ | $7.93 \times 10^{12}$ | $5.54 \times 10^{19}$ | $1.10 \times 10^{37}$ ($f = 2$) | $1.07 \times 10^{37}$ ($10^{17}\times$ worse) |

Two crisp conclusions:
- **Summing over all $p \mid y$ strictly hurts:** Because $p^{f_p} / (\log p)^3$ grows polynomially in $p$, summing across prime factors of a balanced composite $y$ is strictly worse than taking the single smallest prime ($p = 2$, or $p = 5$ when $5^2 \mid y$). Avoiding the $p^{f_p}$ penalty across a varying set of primes $S = \{p \mid y\}$ would effectively require a polynomial-height effective $abc$ theorem.
- **Even at $p = 2$ alone, $h(\alpha_0)$ blocks beating $t_{\mathrm{imag}}$:** While a small fundamental solution $h(\alpha_0) = O(\log y)$ gives $A_1 A_2 \sim R_y \log y \sim \sqrt{y}(\log y)^2 \ll y \log y$, in the generic large-$R_y$ case $h(\alpha_0)$ can be as large as $R_y / 2$, giving $A_1 A_2 \sim R_y^2 \sim y(\log y)^2$ — and even a sharper upper bound on $t$ still cannot yield a contradiction without a matching lower bound on $t$ (outside special families like square bases $y = z^2$ where $t > y^2 / 16$).

### 20.4 Honest Picture of Where Zone 5 Stands

Every classical and modern Diophantine engine has now been tested against Zone 5 ($y > 2000$ even composite, $t \ge 6$, $\ell = 0$, large regulator $T \ge y - 1$) with an exact, audited reason for where it stops:
- **Fixed-$t$ geometry ($C_t$):** Blocked uniformly by $\operatorname{Cl}(K_{2t})[2]$ across $S_{2t-1}$-fields.
- **Fixed-$y$ quadratic orders ($\mathcal{O}_y$, $\mathbb{Z}[\sqrt{y-1}]$, $L = \mathbb{Q}(\omega, \sqrt{y-1})$):** Every family with small regulator/unit ($T < (y - 1)/2$, odd $T < y - 1$, $T_2 < (y - 1)/2$ in $\mathcal{O}_K$, $y = m^2 + \{-3, -1, 0, 1, 2, 3\}$, $3y + 1 = m^2$ on 75% of branches, $y \equiv 2 \pmod 4$) and every explicit base up to $y = 2000$ is handled; generic large-$T$ bases with $y \equiv 0 \pmod 4$ ($T \gg y$) allow $k = 0$ and blow up $A_1 A_2 \sim R_y^2$.
- **Effective $abc$ / Padé / BHV / Multi-prime Baker:** Locked by the Sylvester–Fredholm $\Omega(1/\varepsilon)$ floor (ATG), rational collapse to H1 diagonal Padé, $p \mid h(\mathcal{O}_y)$ at $\ell = 0$, and the $p^{f_p}$ prime penalty.

---

## 21. Zone 5 Unconditional Breakthroughs & Verified Lean 4 Audit (2026-12-17)

All 17 new/updated Zone 5 and real-quadratic Lean 4 modules have been kernel-checked under Lean `v4.34.1` (`EXIT=0`, 0 errors, 0 `sorry`, 0 `nlinarith`, standard axioms `[propext, Classical.choice, Quot.sound]` only):

- **Theorem Z5-13 — Complete Annihilation of $y \equiv 2 \pmod 4$ (`h2_y_mod4_eq2_kill.lean`, LEAN-GREEN):** Unconditionally eliminates every even base $y \equiv 2 \pmod 4$ for all $t \ge 2$ via quadratic Hilbert reciprocity and an exhaustive 2-adic sign contradiction — cutting Zone 5 in half unconditionally (`y ≡ 0 (mod 4)` only, including all $y \equiv 2 \pmod 4$ pronics such as Wieferich $p = 1093$, $y = 298{,}662$).
- **Theorems Z5-11 & Z5-12 — Inert-Prime Eisenstein Reciprocity Locks (`h2_eisenstein_inert_locks.lean`, LEAN-GREEN):** Formalizes the Frobenius identity $z^p = \bar{z}$, $z^{p+1} = N(z)$ in $\mathbb{Z}[\omega]/(p) \cong \mathbb{F}_{p^2}$ for odd inert primes $p \equiv 2 \pmod 3$, proving $Z^{(p+1)/2} = 2$ for every odd $p \equiv 2 \pmod 3$ dividing $y - 1$ (**Z5-11**) and $Z^{(p+1)/2} = (-1)^{(p+1)/2}$ for every odd $p \equiv 2 \pmod 3$ dividing $y$ (**Z5-12**). Combined with Z5-13, the zero-Pell-unit Eisenstein engine kills $279 / 298$ ($93.62\%$) of surviving Z5-1/Z5-2 bases in $[62, 5000]$ ($100\%$ of $y \equiv 2 \pmod 4$, $130 / 149 = 87.25\%$ of $y \equiv 0 \pmod 4$, leaving only 19 bases in $[62, 5000]$ and 1 base, $596$, in $[62, 600]$).
- **Theorems Z5-6 & Z5-7 + Odd-Trace Ternary Form (`h2_eisenstein_split_and_ternary.lean`, LEAN-GREEN):** Formalizes the split-prime homomorphism $\varphi_{\omega_p} : \mathbb{Z}[\omega] \to \mathbb{Z}/p\mathbb{Z}$ for primes $p \equiv 1 \pmod 3$, proving $\varphi_{\omega_p}(Z)$ is a square for $p \mid y - 1$ (**Z5-6**) and $-\varphi_{\omega_p}(Z)$ is a nonzero square for $p \mid y$ (**Z5-7**), and derives for ALL even $y \ge 2, t \ge 1$ (including the $4 \mid y$ slice) the odd-trace ternary form $C(3C - 4) + B^2 = 4y$ ($C$ odd nonzero) together with the full-spectrum Legendre lock $\left(\frac{C}{p}\right) = +1$ at every odd prime $p \mid y$ with $p \nmid C$ (combining split and inert primes).
- **$4 \mid y$ Local-Image Dichotomy (`h2_y_mod4_eq0_local_obstruction.lean`, LEAN-GREEN):** Formalizes the exact local-square obstruction explaining why local congruences on $Z$ kill $100\%$ of $y \equiv 2 \pmod 4$ ($t \ge 2$) yet cannot kill all $4 \mid y$: in $\mathbb{Z}[\omega]/(8)$, both $1 = 1^2$ and $5 = (1 + 2\omega)^2$ are squares, so for every $4 \mid y$ and $t \ge 2$, $R_t(y) \equiv 1 \text{ or } 5 \pmod 8$ is a local square in $\mathbb{Z}[\omega]/(8)$ and in $\mathbb{Z}/p\mathbb{Z}$ for every $p \mid y$ (matching $R_1(y) = 1$), whereas for $y \equiv 2 \pmod 4$, $R_t(y) \equiv 3 \pmod 4$ is never a square in $\mathbb{Z}[\omega]/(4)$.
- **Complete Pronic Closure — Zero Wieferich Exception (`h2_pronic_complete_bhv.lean`, LEAN-GREEN / CONDITIONAL on `BHVOddLehmerHyp` for $\ell \ge 15$):** Identifies `pronicSeq y M ℓ` ($M = (4y + 1)(y - 1)$) with $(-1)^\ell L_{2\ell+1}(\sqrt{M}, y^2)$, proves Lehmer coprimality, $\Delta = -(3y+1) < 0$, and non-degeneracy for all $y \ge 2$, closes $1 \le \ell \le 14$ **100% unconditionally** for all $k \ge 1$ via $y^2 \mid \mathrm{pronicSeq}(y, M, \ell) - (1 + 3\ell y)$ ($y \ge 43$) + `decide` ($y \in \{2, 6, 12, 20, 30, 42\}$), and closes all $\ell \ge 15$ modulo the explicitly labelled Bilu–Hanrot–Voutier (2001, Theorem 1.4) hypothesis `BHVOddLehmerHyp` — eliminating Wieferich $p = 3511$ ($y = 3{,}081{,}780$) and all unknown Wieferich primes.
- **Theorems T1-15a, T1-15b, T1-15c — Universal Half-Period Norm-$\pm R$ Descent on $4 \mid y$ (`h2_half_period_nagell.lean`, LEAN-GREEN):** Two-state Nagell descent on symmetric measure $E_0 = \varepsilon_2 u^2$ / $E_1 = r \tilde{u}^2$ with half-period convergent $T_h^2 - D W_h^2 = \sigma \varepsilon_2 r$ ($D = r D'$, $T_h = r t_h$), collapsing State 1 to the universal master identity $V_0^2 = 4 W_h^2 - 3\sigma\varepsilon_2 r$ (mod-4 impossible for all $\varepsilon_2 = 2$ and for $\varepsilon_2 = 1$ with $\sigma r \equiv 3 \pmod 4$). Zero-exception quadratic norm-$\pm 2$ kills (`7 * T₂ ≤ y - 1`, $T_2 \ge 3$, covering $T \le D^2 / 49$) via strictly positive-coefficient polynomial margins, plus immediate infinite $4 \mid y$ families $y = 9k^2 + 10k + 4$ ($k \ge 8$ even, $T \approx 9D$) and $y = 49k^2 + 20k + 3$ ($k \ge 9$ odd, $T \approx 49D$).
- **Theorem T1-8 — $3y + 1 = m^2$ Family (`h2_3y_plus_1_square.lean`, LEAN-GREEN):** Unconditionally kills $y = 4k(3k - 1)$ for all $k \ge 1, t \ge 1$ (mod 4) and $y = 4k(3k + 1)$ for all odd $k \ge 1, t \ge 1$ (mod 8) — 75% of the family — and proves the three exact quadratic-residue filters on the remaining 25% ($y = 8r(6r + 1)$).
- **Theorems T1-9, T1-10, T1-11 — Maximal-Order $\mathcal{O}_K$ Cubic Small-Unit Engine (`h2_ok_cubic_small_unit.lean`, LEAN-GREEN):** Formalizes maximal-order $\mathcal{O}_K = \mathbb{Z}[(1+\sqrt{D})/2]$ Nagell descent + Dual-Number Sign Lock, extending small-unit annihilation to $2T_2 < y - 1$ (killing $\mathbb{Z}[\sqrt{D}]$ units up to $T \sim D^3/16$), unconditionally kills $y = m^2 - 3$ for all odd $m \ge 5, t \ge 1$, and kills $y = m^2 + 5$ for all odd $m \ge 7$ with $m \bmod 9 \in \{1, 4, 5, 8\}$ ($3 \parallel y$) and $t \ge 2$ via a mod-18 period-12 invariant.
- **Moonshot 1 — 100% Complete Closure of $y = m^2 + 5$ & All Richaud–Degert Bases (`h2_m2_add_five_complete.lean`, LEAN-GREEN):** Combines the $\mathcal{O}_K$ Dual-Number Sign Lock (forcing even $k$) with a mod-16 period-12 `decide` invariant for $m \equiv 1, 7 \pmod 8$ and the Lucas recurrence collapse $y \mid L_{2n} = L_n^2 + 2$ ($n$ odd, contradicting $(y/2) \equiv 7 \pmod 8$ via `legendreSym.at_neg_two`) for $m \equiv 3, 5 \pmod 8$. Closes 100% of $y = m^2 + 5$ (all odd $m \ge 7$, all $t \ge 2$) and, together with Breakthrough 1 / T1-6 / T1-9 / T1-10, unconditionally closes **100% of all Richaud–Degert bases** $y - 1 = m^2 + r$ ($r \mid 4m$).
- **Moonshot 2 — Theorems T1-12 & T1-13: Quadratic ($T \lesssim \frac{2}{25}D^2$) & Sextic ($T \lesssim D^6 / (2 \cdot 8^6)$) Negative-Norm Nagell Kills (`h2_neg_norm_nagell.lean`, LEAN-GREEN):** Symmetric $\pm N$ / $\pm 4N$ Nagell descent using norm-$-1$ units in $\mathbb{Z}[\sqrt{D}]$ ($4 \le T_1$, $5 T_1 \le D$, zero exceptions) and norm-$-4$ units in $\mathcal{O}_K$ ($4 \le T_1$, $8 T_1 \le D$, $W_1 \ge 2$, zero exceptions — killing units up to $T \approx T_1^6/2$, e.g. $T = 2.26 \times 10^{22}$ at $y = 42{,}366$).
- **Moonshot 3 — Theorem T1-14: Arbitrary-Degree Conductor Descent ($D = f^2 d_0$, $T_D \sim D^{f/2}$) (`h2_conductor_descent.lean`, LEAN-GREEN):** Descends in the core order $\mathbb{Z}[\sqrt{d_0}]$ to bypass conductor unit blowup; unconditionally kills the explicit arbitrary-degree family $y = f^2(m^2 - 1) + 1$ for all $f \ge 2$ and $2m \ge 3f^2 + 5$ ($T_D \sim (2m)^f \sim D^{f/2}$).

### Small-Unit & Infinite-Family Ladder on Zone 5 (All LEAN-GREEN)

| Theorem | Unconditional Ceiling on $T$ (in $\mathbb{Z}[\sqrt{y - 1}]$) | Families / Regime Closed |
|---|---|---|
| Breakthrough 1 + T1-6 | $T < D/2$ (all $y$), $T < D$ ($2 \mid W$ / all $y \equiv 2 \bmod 4$) | All $r \mid 2m$ Richaud–Degert |
| Theorems T1-15a/b/c | $T \le D^2 / 49$ (quadratic, norm $\pm 2$ & general $\pm R$ on $4 \mid y$) | Zero exceptions ($7 T_2 \le D$); $9k^2 + 10k + 4$, $49k^2 + 20k + 3$ |
| Theorem T1-12 | $T \lesssim \frac{2}{25} D^2$ (quadratic, norm $-1$ in $\mathbb{Z}[\sqrt{D}]$) | Zero exceptions; subsumes $m^2 + 2$ ($m \ge 6$) |
| Theorem T1-9 | $T < D^3 / 16$ (cubic, norm $+1$ in $\mathcal{O}_K$) | $m^2 - 3$ (T1-10), all $r = \pm 4d$ Richaud–Degert |
| Theorem T1-13 | $T \lesssim D^6 / (5.2 \times 10^5)$ (sextic, norm $-4$ in $\mathcal{O}_K$) | Zero exceptions ($W_1 \ge 2$); kills $T = 2.26 \times 10^{22}$ at $y = 42{,}366$ |
| Theorem T1-14 | $T_D \sim D^{f/2}$ (arbitrary degree via conductor $f^2 \mid D$) | All $y = f^2(m^2 - 1) + 1$ ($2m \ge 3f^2 + 5$, $f \ge 2$) |
| Moonshot 1 ($m^2 + 5$) | Mod-16 + Lucas $L_{2n} = L_n^2 + 2$ | 100% of all Richaud–Degert bases closed |

### Updated Final Map of H2 (`n = 2t ≥ 4`)

| Slice of H2 | Status | Mechanism |
|---|---|---|
| Odd $y \ge 3$, $y \equiv 4 \pmod 6$, prime powers $y = p^e$ | **CLOSED (LEAN-GREEN)** | `h2_free_kills.lean` |
| ALL $y \equiv 2 \pmod 4$, ALL $t \ge 2$ | **CLOSED (LEAN-GREEN)** | Theorem Z5-13 (`h2_y_mod4_eq2_kill.lean`) |
| ALL pronic bases $y = k(k+1)$, ALL $k \ge 1$ (zero Wieferich exception) | **CLOSED (LEAN-GREEN, cond. BHV for $\ell \ge 15$)** | `h2_pronic_complete_bhv.lean` ($1 \le \ell \le 14$ unconditional; $\ell \ge 15$ via `BHVOddLehmerHyp`) |
| ALL $y \le 2000$ (including $[62, 2000]$ RQ frontier) | **CLOSED (LEAN-GREEN)** | `h2_y_le_60`, `h2_frontier_62_to_2000_rq.lean` + Track B |
| Remaining 19 surviving $4 \mid y$ bases in $[2002, 5000]$ | **UNVERIFIED (computation)** | Reported closed via Track B / Real-Quadratic Engine (e.g. $y = 3260$, $T \sim 10^{57}$ via $q = 13, L = 164$); not yet in Lean |
| ALL Richaud–Degert $y - 1 = m^2 + r$ ($r \mid 4m$), square $y = z^2$, $75\%$ of $3y + 1 = m^2$, $4 \mid y$ half-period $T \le D^2/49$, $T \lesssim D^6$, conductor $T_D \sim D^{f/2}$ | **CLOSED (LEAN-GREEN)** | `h2_m2_add_five_complete.lean`, `h2_half_period_nagell.lean`, `h2_neg_norm_nagell.lean`, `h2_conductor_descent.lean`, `h2_3y_plus_1_square.lean`, `h2_small_unit_and_squares.lean` |
| **Open remainder:** $4 \mid y$ ($y > 2000$ Lean / $> 5000$ comp.), passing Z5-1 through Z5-12, huge half-period $T_h > D/7$ ($T \gg D^2$), $6 \le t \le \min(h(\mathcal{O}_y)/8, \mathrm{tow}_6)$ | **OPEN (density 0)** | ~0.70% of even bases through $y = 20{,}000$, shrinking as $(\log y)^{-c} \to 0$; immune to pure local congruences on $Z$ (`h2_y_mod4_eq0_local_obstruction.lean`) |

### Complete Verification Table (New & Updated H2 Modules)

| Lean Module | Main Results | Verified Log | Status |
|---|---|---|---|
| `h2_y_mod4_eq2_kill.lean` | Theorem Z5-13: Unconditional kill of all $y \equiv 2 \pmod 4$, $t \ge 2$ | `h2_y_mod4_eq2_kill_check.log` | **LEAN-GREEN** |
| `h2_eisenstein_inert_locks.lean` | Theorems Z5-11 & Z5-12: Inert-prime ($p \equiv 2 \bmod 3$) Frobenius $(p+1)/2$ locks | `h2_eisenstein_inert_locks_check4.log` | **LEAN-GREEN** |
| `h2_eisenstein_split_and_ternary.lean` | Theorems Z5-6 & Z5-7 (split primes $p \equiv 1 \bmod 3$), odd-trace ternary form $C(3C-4)+B^2=4y$ & full-spectrum Legendre lock $\left(\frac{C}{p}\right)=1$ | `h2_eisenstein_split_and_ternary_check5.log` | **LEAN-GREEN** |
| `h2_y_mod4_eq0_local_obstruction.lean` | $4 \mid y$ local-image dichotomy ($5 = (1+2\omega)^2$ in $\mathbb{Z}[\omega]/(8)$ vs $3 \notin (\mathbb{Z}[\omega]/(4))^2$) | `h2_y_mod4_eq0_local_obstruction_check4.log` | **LEAN-GREEN** |
| `h2_pronic_complete_bhv.lean` | Complete pronic closure $y = k(k+1)$ ($1 \le \ell \le 14$ unconditional, $\ell \ge 15$ via `BHVOddLehmerHyp`, zero Wieferich caveat) | `h2_pronic_complete_bhv_check4.log` | **LEAN-GREEN** |
| `h2_half_period_nagell.lean` | Theorems T1-15a/b/c: Two-state half-period norm-$\pm R$ descent on $4 \mid y$ ($7T_2 \le D$), families $9k^2+10k+4$ & $49k^2+20k+3$ | `h2_half_period_nagell_check3.log` | **LEAN-GREEN** |
| `h2_cm_biquad_theory2.lean` | CM biquadratic triple-norm & $(3y+1)\Xi^2$ identity | `h2_cm_biquad_theory2_check2.log` | **LEAN-GREEN** |
| `h2_real_quad_theory1.lean` | Real-quadratic Pell form, $y = m^2 + 1$ kill, square-base lower bound | `h2_real_quad_theory1_check5.log` | **LEAN-GREEN** |
| `h2_theory1_sign_and_sqbase.lean` | Dual-number sign lock & square-base descent | `h2_theory1_sign_and_sqbase_check3.log` | **LEAN-GREEN** |
| `h2_small_unit_and_squares.lean` | Small-unit kill ($2T < y - 1$) & square bases $y = z^2$ | `h2_small_unit_and_squares_check4.log` | **LEAN-GREEN** |
| `h2_zone5_cuts_and_nagell.lean` | Z5-1, Z5-2, T1-6 ($T < y - 1$ for even $W$), decidable Nagell-box certifier | `h2_zone5_cuts_and_nagell_check5.log` | **LEAN-GREEN** |
| `h2_frontier_62_to_2000_rq.lean` | 863 / 970 even bases in $[62, 2000]$ (via `gen_h2_frontier_2000.py`) | `h2_frontier_62_to_2000_rq_final.log` | **LEAN-GREEN** |
| `h2_3y_plus_1_square.lean` | T1-8: $y = 4k(3k-1)$, odd-$k$ $4k(3k+1)$, QR filters on $8r(6r+1)$ | `h2_3y_plus_1_square_final.log` | **LEAN-GREEN** |
| `h2_ok_cubic_small_unit.lean` | $\mathcal{O}_K$ Nagell descent, T1-9 ($2T_2 < y-1$), T1-10 ($m^2-3$), T1-11 ($m^2+5$, $3\parallel y$) | `h2_ok_cubic_small_unit_final.log` | **LEAN-GREEN** |
| `h2_m2_add_five_complete.lean` | Moonshot 1: 100% closure of $y = m^2 + 5$ (all odd $m \ge 7$, $t \ge 2$) & all Richaud–Degert | `h2_m2_add_five_complete_check2.log` | **LEAN-GREEN** |
| `h2_neg_norm_nagell.lean` | Moonshot 2: T1-12 quadratic norm-$-1$ ($5T_1 \le D$) & T1-13 sextic $\mathcal{O}_K$ norm-$-4$ ($8T_1 \le D$) | `h2_neg_norm_nagell_check2.log` | **LEAN-GREEN** |
| `h2_conductor_descent.lean` | Moonshot 3: T1-14 conductor descent ($D = f^2 d_0$) & family $y = f^2(m^2 - 1) + 1$ ($T_D \sim D^{f/2}$) | `h2_conductor_descent_check2.log` | **LEAN-GREEN** |
