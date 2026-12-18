# Master Theory — Goormaghtigh H2

## `Goormaghtigh.goormaghtigh_conjecture.R1.H2` — even length vs. 3-digit

**Credit: Gemini (Google) Neon High — theorem guidance.** Include this
credit in every submission derived from this document. Lean formalisation,
audits, and check verification by Muse (Muse Spark) for Jay.

This file collects **all H2 theories and theorems from the chat, the plan
(`h2_plan.md`), the README, and the Lean files**, with honest status on
every claim. Status labels used throughout:

- **LEAN-GREEN** — kernel-checked, log independently grepped for
  `error`/`sorry`, standard axioms only
  (`propext`, `Classical.choice`, `Quot.sound`).
- **QUEUED** — Lean file written and committed pre-check; serial check
  pending (see §12). Not claimed green.
- **VERIFIED (computation)** — independently recomputed exactly
  (Python brute force / Cantor arithmetic / certificates), not in Lean.
- **CONDITIONAL** — proved modulo an explicitly labelled hypothesis
  field in Lean (not an axiom, not `sorry`).
- **UNVERIFIED** — Jay/Gemini claim recorded from chat/PDF; not yet
  independently checked. Treat as hypothesis generation.
- **DEAD END** — documented negative result; do not repeat without a
  new idea.

**Headline honesty boundary:** R1.H2 is **not closed**. Zones 1–4 are
mathematically solved *as claimed* (Jay, 2026-12-17) modulo Lean checks,
two class-number certifications, and Chabauty/Selmer formalisation that
Mathlib does not yet support. **Zone 5 is the open wall** (§10).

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
Formalised in `h2_zone_carve.lean` (**QUEUED** #13:
`zone_partition`, `zone5_not_zone1234`, `no_solution_of_zone_kills`,
`solution_mem_zone5`; zone kills are labelled `ZoneKills` fields and
`Zone5Wall` is a labelled open `Prop`, not assumed) and assembled in
`h2_zones1_to_4_master.lean` (**QUEUED** #18:
`h2_zones1_to_4_reduction`, tightened Zone 4 bound §9).

| Zone | Scope | Mechanism | Status |
|---|---|---|---|
| 1 | $t = 2$ ($n = 4$), all $y \ge 2$ | coprime cubes | **LEAN-GREEN** |
| 2 | $2 \le y \le 60$, all $t \ge 2$; free kills; pronic $y = k(k+1)$ | Track B certificates; collapses §5 | files written, **QUEUED** |
| 3 | fixed $t = 3,4,5$ ($n = 6,8,10$), all $y$ | Chabauty–Coleman $C_3, C_4, C_5$ | sieves green/queued; Selmer+Coleman **CONDITIONAL** |
| 4 | even $y \ge 8$, $t \ge 5$, $4y^{2t} > \mathrm{tow}_6(5\cdot10^{15})$ | effective $abc$ on Pell triple | **CONDITIONAL** on Theorem A |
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

### 4.2 Rules A and B (paper; Lean chain QUEUED)

For $a \le 60$: **Rule A** — 9 splits; **Rule B** — gcd-4 splits;
pronic bases at stride 6: $\{6, 12, 20, 30, 42, 56\}$. Certificates
generated by `gen_h2_trackB_certs.py` (19 splits verified);
`h2_trackB_closed.lean` (1,334 lines generated, $2 \le y \le 60$) +
assembly 6,837 lines. Lean chain `h2_trackB_helpers.lean` →
`h2_trackB_engine.lean` → `h2_trackB_ruleB.lean` →
`h2_trackB_closed.lean` is **QUEUED** (#2 ruleB, #3 closed; an earlier
closed check OOM'd at exit 137 under parallel load — not a math
failure; rerun serially). Track B audit (`lab/h2-trackb-audit.md`):
norm identity and free kills sound, aligned collapse sound and cleaner
than H1; Rule A/B algebra correct given class forcing; class forcing /
$\mathfrak{R}$ order / table were unverified at audit time.

### 4.3 Laurent bound (paper; do not formalise)

Laurent-type linear-forms bound gives $t/m \le 20295$,
$\ell \le 10147$ (**UNVERIFIED** constants). It cannot touch $\ell = 0$,
so it does not close the wall — **DEAD END** as a closure route, not
worth formalising.

---

## 5. The two collapses and the pronic kill

### 5.1 Collapse #1: $\Psi.y \mid \Phi.y$ (QUEUED #15)

`h2_pronic_universal.lean` (463 lines, from Jay's PDF):
`psi_y_dvd_phi_y` — on a non-pronic split with
$(y-1) \mid \mathrm{tr}(\Psi)$ and
$(\Psi^2).y = \pm(y-1)\Phi.y$, one gets $\Psi.y \mid \Phi.y$;
`psi_y_dvd_pow_seq` — hence $\Psi.y \mid (\Psi\Phi^\ell).y$ for all
$\ell$. So $|\Psi.y| \ge 2$ kills every $\ell \ge 0$ in one line, and
non-pronic $\ell \ge 1$ reduces to $\ell = 0$.

### 5.2 Collapse #2: universal non-Wieferich pronic kill (QUEUED #15)

`h2_pronic_universal_non_wieferich` /
`h2_pronic_quadElt_non_wieferich`: for **every** pronic base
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
- `h2_n6_chabauty.lean` (301 lines, **QUEUED** #6): discriminant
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
- Lean: `c4_mod5_sieve.lean` (**QUEUED** #5/#16:
  `c4_mod5_ord_53`, `c4_mod5_orbit_curve_pts`, `padic5_tail_strict`)
  and `h2_n8_chabauty.lean` (228 lines, **QUEUED** #5; Check 6 had 4
  errors, patched; hypotheses include $h_{K_8} = 1$ pending
  `bnfcertify`, $\dim \mathrm{Sel}^{(2)} = 1$, Coleman direction
  $(2,2,3) \bmod 5$; consequence rank $= 1 < 3$ conditional).
- **$p = 2$ closure claim (UNVERIFIED):** §8.3 — $C_4$ closed at
  $p = 2$ alone, zero odd-prime sieving.

Still open for $C_4$: Selmer local kills for $u_3$, ambient $S$-unit
norm-square cut, rank $= 1$ itself in Lean, Coleman differential.

### 6.3 $t = 5$ ($n = 10$, genus 4, $C_5$): $p = 3$ — claimed sealed

- Rank 2 claimed; 2-Selmer + $p = 3$ orbit sieve done on paper.
- **Flag:** $|\langle D_0, D_3\rangle| = 72$, not 36 (index 2;
  odd-index argument fails). The PDF `c5_mod3_sieve.lean`
  (**QUEUED** #8/#17) claims cyclic order 36 — flagged in queue;
  do not trust that theorem statement until corrected/rechecked.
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
`h2_architectureA_hypotheses.lean` (**QUEUED** #10, labelled
`ArchAHypotheses`), `h2_p2_trap_core.lean` (**QUEUED** #9, correct
identity), `h2_ct_algebra.lean` (**QUEUED** #7 — theorems 2–3 were
**false as stated**, counterexamples $z=1,m=2$ and $z=0,t=2$; corrected
to $(-3-z)S_m = 1 - (z^m + 4S_m)$ and
$z^{2t-1} + 4S_{2t-1} = (z+4)S_{2t-1} - S_{2t-1} + 1$ before check).

### 7.1 Four unconditional all-$t$ theorems (Jay/Gemini; algebra QUEUED #14)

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
eliminated. Algebraic core in Lean (**QUEUED** #14,
`ct_uniform_unit_selmer.lean`): `square_closure_pow`,
$z^{2t} = z \cdot g_{2t}(z) - 4z\sum_{i<2t-1} z^i$ over any commutative
ring.

**Theorem 3 (universal half-integer unit).** Explicit
$v_t \in \mathcal{O}_{K_{2t}}^\times \setminus \mathbb{Z}[z]^\times$
for every $t \ge 2$, $N(v_t) = +1$, $z^t$-coefficient $-3/2$
($-1/2$ at $t = 2$), via the exact identity (clearing denominators
by 4), Lean `universal_half_int_unit_identity` (**QUEUED** #14):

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
**UNVERIFIED**; algebraic core **QUEUED** #19,
`ct_padic2_chabauty_exact3.lean`: `ct_mod2_exact_three`,
`central_binom_even`, `padic2_tail_strict_deg1`–`deg4`).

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

### 9.1 $abc$ on the Pell triple (CONDITIONAL, QUEUED #11)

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
(`h2_zones1_to_4_master.lean`, **QUEUED** #18): $\varepsilon = 1/3$,
$N = 4$ gives $4y^{2t} \le \mathrm{tow}_6(4\cdot10^{15})$ for $t \ge 6$.
`h2_abc_reduction.lean` (235 lines) formalises exactly this bridge with
Theorem A as labelled hypotheses `EffectiveABCReal` /
`EffectiveABCQuarter` (`pell_eq_of_repunit`, `pell_triple_coprime`,
`rad_pell_le`, `h2_wall_bounded_by_effective_abc`). Theorem A itself is
**not proved** in the file; the intermediate box is unsearchable.
Vendoring the claimed $abc$ formalisation was already judged infeasible
for H1 (507 files / 104,499 lines / checker limits).

### 9.2 Witt-length audit (UNVERIFIED, QUEUED #12)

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

**Green:** `h2_r2_h1.lean` ($t = 2$), `h2_free_aligned.lean` (Check 5),
`c3_mod13_sieve.lean` (Check 3).

**Serial queue** (`h2_check_queue.md`, order unchanged):

1. ~~`h2_free_aligned`~~ GREEN
2. `h2_trackB_ruleB_check.lean`
3. `h2_trackB_closed_check.lean`
4. ~~`c3_mod13_sieve.lean`~~ GREEN
5. `c4_mod5_sieve.lean` / `h2_n8_chabauty.lean`
6. `h2_n6_chabauty.lean`
7. `h2_ct_algebra.lean` (corrected identities)
8. `c5_mod3_sieve.lean`
9. `h2_p2_trap_core.lean`
10. `h2_architectureA_hypotheses.lean`
11. `h2_abc_reduction.lean`
12. `h2_witt_audit.lean`
13. `h2_zone_carve.lean`
14. `ct_uniform_unit_selmer.lean`
15. `h2_pronic_universal.lean` (assembly needed)
16. `c4_mod5_sieve.lean` (PDF version, recheck)
17. `c5_mod3_sieve.lean` (PDF version, recheck; order-36 claim flagged)
18. `h2_zones1_to_4_master.lean`
19. `ct_padic2_chabauty_exact3.lean`

Supporting files: `h2_free_kills.lean` (superseded by green aligned),
`h2_trackB_helpers.lean`, `h2_trackB_engine.lean`,
`h2_trackB_ruleB.lean`, `h2_trackB_closed.lean`, `quad_ideal_bridge.lean`.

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

## 14. Route B audit, C6, Phi2 formal group, status (2026-12-17)

Unverified (Jay/Gemini) unless noted. Credit: Gemini (Google)
Neon High — theorem guidance.

### Route B walls (ell=0)
Diagonal Pade approximants of sqrt((1+3y)/(1-y)) satisfy
(y-1)P_d^2+(3y+1)Q_d^2=4y^{2d+1} (d=1..6, growth ~1.57^d);
single-place A-adic Pade ratio <1 for every proper A|y.
Two-place auxiliary F vanishing at both +/-f(y) collapses to
multiples of (y-1)X^2+(3y+1) — zero new inequality.
Relative BHV/Bugeaud-Shorey stalls: p|t implies p|h(O_y)
(t=ord(A)/8 divides h/8), forcing Hilbert class field of
degree 2h~y with no uniform primitive-divisor theorem.

### C6 (t=6, n=12, genus 5)
Point counts N=[3,9,3,9,13], c=[0,2,-2,0,-8];
ord_{F5}(D0)=1406=2*19*37, gcd(33,1406)=1; 33D0/66D0
2-adic valuations mixed; dim(unit Selmer)=3=g-2 with
non-cyclotomic w=u2*u3; full closure needs 4-descent /
Sha[2] check before 2-adic integral on all generators.

### Phi2 formal group (correction)
Phi2 is not additive in full: exact law
x star y = (x+y)/(1+lambda xy), lambda=z+...+z^{t-2}
mod (2,z^{t-1}), exponent-2 abelian; first two coordinates
(z^0,z^1) are XOR-linear, Phi2(v_t)=(1,0).
`ct_phi2_formal_group.lean` (o2Mul square-closure, phi2_mul,
star_self, phi2_vt_eq_one, phi2_deg1_linear) queued item 20,
unchecked, nothing claimed green.

### Status
R1.H2 not completely solved. Zone 1 green in Lean; Zone 2
Lean written ready Check 1; Zone 3 math claimed, Lean
Jacobian/ClassGroup/2-Selmer/Coleman + bnfcertify
h_{K8}=h_{K10}=1 remain; Zone 4 conditional on abc
Theorem A, tow6(4*10^15); Zone 5 open — Blocker A1
uniform Sel^(2)<=g-2 / Cl(K_{2t})[2], Route B walls above,
finite box unsearchable.

## 15. T1-4/T1-5 Dual-Number Sign Lock, [62,600] survivors (2026-12-17)

**Status: UNVERIFIED (Jay/Gemini). No Lean file yet; proposed
~80-line addition to `h2_real_quad_theory1.lean`. Zone 5 open.**
Credit: Gemini (Google) Neon High — theorem guidance.

Claim: all 4 remaining bases in [62,600] dead for all t>=1;
all 30/30 survivors, i.e. all 270 even bases 62<=y<=600, dead.

### T1-4 Dual-Number Sign Lock
2y^t+X sqrt(y-1)=alpha0 eps_+^k, alpha0=u0+v0 sqrt(y-1),
N(alpha0)=3y+1, eps_+=T+W sqrt(y-1), N(eps_+)=+1, T>0.
- Positivity: u0^2-(y-1)v0^2=3y+1>0, so both embeddings
  u0+-v0 sqrt(y-1) share sgn(u0); eps_+,conj(eps_+)>0 gives
  sgn(U_k)=sgn(u0) all k; U_k=2y^t>0 forces u0>0.
- Dual numbers: Z[sqrt(y-1)]/(y-1) cong (Z/(y-1))[delta]/(delta^2).
- Odd q|(y-1): tau_q(eps_+) in {+1,-1} (T^2=1 mod q),
  u0=2 sigma_q mod q (u0^2=3y+1=4 mod q); simultaneous sign
  system (display formula truncated in source) for all t>=1.
Claimed effect on 24 Theory-1 solvable bases in [62,600]:
9/24 killed outright (66,92,246,276,336,416,426,456,540),
k parity locked on 11/24 more.

Survivors (claimed, with auxiliary-prime circle sieve
U_k mod q in 2<y> in F_q^x):
- y=92 (D=7*13): sign lock alone, tau7=-1, tau13=+1, neither
  parity gives +2 mod 91 on either class.
- y=576 (D=5^2*23): sign lock forces k odd both classes;
  Theory 1 mod 576 and Theory 2 CM force k even; empty.
- y=542 (D=541): aux q=7, ord7(eps_+)=1, lcm=272 —
  **table row truncated in source message; completion unknown.**
- y=596 (D=5*7*17): aux q=61, ord61(eps_+)=6, lcm=444 —
  **table row truncated in source message; completion unknown.**

### T1-5 Non-principal kill, even square bases y=z^2, z>=4
eps_+=z+sqrt(z^2-1); U_k=u0 z^k mod z^2-1; 2y^t=2 mod z^2-1:
k even => u0=2 mod z^2-1; k odd => u0=2z mod z^2-1.
Nagell fundamental domain: minimal positive representative
u0^2 <= (3z^2+1)(z+1)/2 < (z^2-1)^2 for z>=4 (122.5<225 at
z=4), so 0<u0<z^2-1 and congruence is exact equality.
u0=2 => v0^2=-3 impossible; u0=2z => v0=+-1, principal only.
Combined with principal pos/neg kills (unchecked Lean):
x^2+x+1=R_{2t}(z^2), even z>=4, t>=2 => t>=z^2=y.
Proposed next: Richaud-Degert y-1=m^2+r, r|4m, Nagell
O(y^{3/4})<y-1 generalisation. R1.H2 not closed.

## 16. Theory 2 scorecard + H2 progress estimate (2026-12-17)

**Status: UNVERIFIED/CONDITIONAL as labelled. Percentages are
Jay/Gemini estimate, not verified. R1.H2 not closed, Zone 5
open. No Lean check run for this update.**
Credit: Gemini (Google) Neon High — theorem guidance.

Theory 2 recap: even y, gcd(y^t+1,R_t(y))=1, Eisenstein lift;
L=Q(omega,sqrt(y-1)) CM biquadratic, unit rank 1. Three
subfield norms (K^+, K^-, K0) collapse; Z*Zbar=3y+1;
(3y+1)Xi^2=(2y^t-(2x+1)sqrt(y-1))(2-sqrt(-3(y-1)))Z
(Lean unchecked, h2_cm_biquad_theory2.lean). With Theory 1
alpha0 eps_+^k, global square test in L^x/(L^x)^2, Z choices
2^{omega(3y+1)+1} up to mu6 squares.

CM audit claimed (24 Theory-1 solvable bases [62,600], 30
split primes): killed 4/24 all t>=1 (66,336,372,456) via
Cl(L)[2] order-2 ideal, subfield norms principal;
parity-locked 12/24 (92,162,180,192,200,312,330,416,432,
540,576,596; 576 even both); both parities 8/24 (126,246,
276,366,426,510,522,542; eps_+ square in K^+, N(eps_-)=-1
or D square factor). Survivors 92/542/576/596: CM parity
matches circle hits, Theory 2 alone does not kill them
(§18 sign lock/aux primes claimed; 542/596 rows truncated).
Ceiling: rank O_L^x=1, regulator R_y=log eps_+~sqrt(y) same
as Theory 1; principal case 20/24 allows k=0 window
6<=t<~sqrt(y)/2, Baker bottleneck; local Hilbert conditions
already satisfied on circle hits.

Zone 5 scorecard: Route A (square-closure/v_t/Phi2/exact-3,
Blocker A1 Cl(K2t)[2] uniform; v_t mechanism repair flag);
Route B (Pade collapse, p|t => p|h(O_y)); ATG/Hermite
(tow6 conditional, Gumbel tow5 claimed, Sylvester-Fredholm
tower lock); Thue-Minkowski (q~y^0.69-0.96 cancels Matveev);
Theory 1 (m^2+1, square bases, 26/30 [62,600] claimed,
R_y ceiling); Theory 2 (identity + 4/24 Cl(L)[2], same R_y);
Theory 3 BGK (conjugate cancels).

Progress estimate 85-90% H2: Zone1 t=2 100% Lean-green;
Zone2 ~95% math claimed/Lean checks pending; Zone3 t=3,4,5
~85% Chabauty claimed, Jacobian/Selmer/Coleman Lean +
class-number cert remain; Zone4 ~90% conditional abc
Theorem A, tow6(4*10^15), wiring remains; Zone5 ~65-70%,
y>=62 even composite t>=6 ell=0 in box, cut by Z5/sign/
square/CM claims, genuinely open. Reduction to Zone 5 is
conditional on abc + t=3,4,5 closures. 100% = uniform Zone 5
breakthrough or finish checks/formalisation zero sorry
standard axioms.

---

## 19. Real-Quadratic Frontier [62, 2000], Angle 1 (Even t=2r), and Angle 3 (Multi-Prime Baker)

- **Frontier [62, 2000] (UNCHECKED):** `h2_zone5_cuts_and_nagell.lean` +
  `gen_h2_frontier_2000.py` -> `h2_frontier_62_to_2000_rq.lean` covers
  863/970 even bases in [62, 2000] directly (323 mod-6, 2 prime powers,
  366 Z5-1, 125 Z5-2, 3 T1-1, 10 T1-6/small-unit, 34 decidable
  Nagell-Box 0-sol certs), leaving 2 square + 37 pronic + 68 huge-T
  Track B bases.
- **Angle 1 (Even t = 2r, y ≡ 0 mod 6):** 2-power cyclotomic cuts
  y^(2^a)+1 | x^2+x+1 kill y ≡ +-2 (mod 5) at t ≡ 2 (mod 4) (36/87
  survive in [62,2000]) and 8/16 residues mod 17 at t ≡ 4 (mod 8)
  (31/87 survive); 3|t gives no cut (norms in Z[omega]). Zsigmondy
  forces only q ≡ 1 (mod 12r); Cohn quartic 2-descent stalls because
  12/25 tested bases have T ≡ 1 (mod 4) => T_{2^j} ≡ 1 (mod 4).
- **Angle 3 (Multi-prime p-adic linear forms over p|y):** Bugeaud-Laurent
  Theorem 4 incurs p^{f_p}/(log p)^4 (f_p=1 if p≡1 mod 4, f_p=2 if
  p≡3 mod 4). Summing over all p|y strictly hurts vs single smallest
  prime p=2 (up to 10^17x worse at y ~ 2*10^12). Even at p=2 alone,
  generic h(alpha_0) ~ R_y/2 yields A_1 A_2 ~ R_y^2 ~ y(log y)^2,
  failing to beat t_imag <= 0.14 y log y.
- **Zone 5 wall (y > 2000 even composite, t >= 6, ell = 0, T >= y - 1):**
  Audited blocked across fixed-t C_t (Cl(K_{2t})[2]), fixed-y quadratic
  orders (k=0 window & A_1 A_2 ~ R_y^2), and abc/Pade/BHV/multi-prime
  Baker (Sylvester-Fredholm Omega(1/eps), H1 diagonal Pade collapse,
  p | h(O_y), p^{f_p} penalty).
