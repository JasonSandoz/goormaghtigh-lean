# Round 3 — Pure Mathematician (Prof. Ilya Rosen)
## Assignment B: Jay's uniform odd-m Runge theorem, verified step by step

Sources read: `research-record.md`, `jay-runge-and-nat-abc-upgrades.md`.
No Lean checks run (per assignment). Finite ranges below were checked with exact
integer arithmetic (Python `isqrt`), which is a sanity verification of the table,
not a Lean proof.

## 0. Verdict

**The theorem is correct as reconstructed.** Every claim in Jay's sketch checks
out, including the coefficient range, the upper squeeze threshold, the
$1-\theta_k$ bound, the ceiling $x<1+2^{2k-1-s_2(k)}$, and the table
$k=2,\dots,6$. Two clarifications matter for honest quoting:

1. The upper coefficient bound $a_i<4M_k^2$ is **both correct and essential** —
   it is exactly what produces the threshold $x\ge 1+M_k/(1-\theta_k)$ (§5).
   Positivity alone gives only the lower squeeze.
2. "Effective finiteness for all odd $m\ge5$" means **for each fixed $m$**:
   the bound $x\le 2^{2k-1-s_2(k)}$ grows with $k$ (roughly $4^k$), so it does
   not bound $k$ and does not close H1. It closes each fixed
   $m\in\{5,7,9,11,13\}$ modulo a finite check, and gives an explicit
   per-$m$ search bound for every odd $m\ge5$. That is still a genuinely
   nice uniform Runge statement: one proof, all odd lengths, explicit bound.

Notation (Jay's): $n=3$, $m=2k+1\ge5$ so $k\ge2$; $x\ge2$ is the
longer-length base, $y$ the length-3 base:
$$R_{2k+1}(x)=\sum_{i=0}^{2k}x^i=y^2+y+1,\qquad
(2y+1)^2=\mathcal R(x):=4\sum_{i=0}^{2k}x^i-3.$$
Note $\mathcal R$ has constant term $4\cdot1-3=1$ and coefficient $4$ at
$x^i$, $1\le i\le 2k$. This $-3$ is what makes the constant coefficient of
the defect positive but $<1$ (see §4); it is not cosmetic.

## 1. The coefficients $c_j$, denominator exponent $d(j)$, $M_k$, $\theta_k$

Define
$$c_j=\frac{2}{4^j}\binom{2j}{j},\qquad c_0=2,\ c_1=1,\ c_2=\tfrac34,\
c_3=\tfrac58,\ c_4=\tfrac{35}{64},\dots$$
This is the Taylor series of $2(1-t)^{-1/2}$: indeed
$\sum_j\binom{2j}{j}(t/4)^j=(1-t)^{-1/2}$, so $\sum_j c_j t^j=2(1-t)^{-1/2}$
and $(\sum_j c_jt^j)^2=4/(1-t)=4\sum_i t^i$. That identity is the engine.

**2-adic valuation.** Legendre: $v_2((2j)!)=2j-s_2(2j)=2j-s_2(j)$ and
$v_2(j!)=j-s_2(j)$, so
$$v_2\!\binom{2j}{j}=(2j-s_2(j))-2(j-s_2(j))=s_2(j),$$
confirming Jay's claim ($s_2$ = binary popcount; checked $j\le11$).
Hence
$$v_2(c_j)=1+s_2(j)-2j=-d(j),\qquad\boxed{\,d(j)=2j-1-s_2(j)\,}$$
(the missing formula; also gives $d(0)=-1$, matching $c_0=2$).
So $c_j=u_j/2^{d(j)}$ with $u_j$ a positive **odd** integer
($u_j=\binom{2j}{j}/2^{s_2(j)}$), for $j\ge1$; $d(1)=0$, $d(2)=2$, $d(3)=3$,
$d(4)=6$, $d(5)=7$, $d(6)=9$.

**Increment.** $s_2(j+1)-s_2(j)=1-v_2(j+1)$ (adding 1 flips the trailing
ones), so
$$d(j+1)-d(j)=2-(1-v_2(j+1))=1+v_2(j+1)\ge1,$$
as claimed. In particular $d$ is strictly increasing, by at least 1 each step.

**The scale $M_k$ and fractional part $\theta_k$.** For $k\ge2$ set
$$M_k=2^{d(k-1)},\qquad Q_k(x)=M_k\sum_{j=0}^{k}c_jx^{k-j},\qquad
\theta_k=\{M_kc_k\},\qquad P_k(x)=Q_k(x)-\theta_k.$$
(Reconstruction: $Q_k$ includes the $j=k$ term $c_k$; this is forced by the
coefficient claims in §4. $P_k$ is $M_k\sum_{j<k}c_jx^{k-j}+\lfloor M_kc_k\rfloor$.)

- **$P_k$ has integer coefficients.** For $j\le k-1$,
  $M_kc_j=u_j\cdot2^{\,d(k-1)-d(j)}$ and $d(j)\le d(k-1)$ since $d$ is
  increasing; the exponent is a nonnegative integer. (For $j=0$:
  $M_kc_0=2M_k$.) The constant term of $P_k$ is $\lfloor M_kc_k\rfloor\ge0$.
  So $P_k(x)\in\mathbb Z_{\ge0}$ for integer $x\ge0$. ✔
- **$\theta_k\in(0,1)$, with sharp denominator.** 
  $M_kc_k=u_k/2^{\,d(k)-d(k-1)}=u_k/2^{\,1+v_2(k)}$ with $u_k$ odd.
  Writing $e=1+v_2(k)\ge1$: $M_kc_k$ is an odd multiple of $2^{-e}$, hence
  not an integer, and
  $$2^{-e}\le\theta_k\le1-2^{-e},\qquad\text{i.e.}\qquad
  1-\theta_k\ge2^{-(1+v_2(k))},$$
  confirming Jay's bound (the missing display). Equality
  $1-\theta_k=2^{-e}$ occurs e.g. at $k=2,6$ ($\theta=3/4$). ✔

$k\ge2$ is essential: at $k=1$, $M_1=2^{d(0)}=1/2\notin\mathbb Z$ and
$c_1=1$ kills the constant defect below. The theorem starts exactly where
it must.

## 2. The convolution identity

$$\sum_{j=0}^{r}c_jc_{r-j}=4\qquad(r\ge0),$$
equivalently $\sum_{j=0}^r\binom{2j}{j}\binom{2r-2j}{r-j}=4^r$
(multiply by $4^r/4$: each term $c_jc_{r-j}=4\binom{2j}{j}\binom{2r-2j}{r-j}/4^r$).
Proof: $c_j=2(-1)^j\binom{-1/2}{j}$ (check: $\binom{-1/2}{j}=(-1)^j\binom{2j}{j}/4^j$),
so $\sum_jc_jc_{r-j}=4(-1)^r\sum_j\binom{-1/2}{j}\binom{-1/2}{r-j}
=4(-1)^r\binom{-1}{r}=4$ by Vandermonde for generalized binomial
coefficients. ✔ (Also immediate from $(\sum c_jt^j)^2=4/(1-t)$.)
For Lean this is the key lemma; see §8 for route options. It is a clean
standalone identity, plausibly already in Mathlib in some form
(central-binomial convolution) — worth a grep before proving.

Also needed: $c_j$ strictly decreasing for $j\ge0$ since
$c_{j+1}/c_j=(2j+1)/(2j+2)<1$; in particular $0<c_k\le c_2=3/4$ for $k\ge2$,
and $c_j>0$ for all $j$.

## 3. Setup of the squeeze

Let $S_k(x)=\sum_{j=0}^k c_jx^{k-j}$, so $Q_k=M_kS_k$, and define the defect
$$D_k(x)=M_k^2\mathcal R(x)-Q_k(x)^2=M_k^2\bigl(\mathcal R(x)-S_k(x)^2\bigr).$$
Goal: $P_k(x)^2<M_k^2\mathcal R(x)<(P_k(x)+1)^2$ for $x$ large; then
$M_k^2(2y+1)^2=(M_k(2y+1))^2$ would be an integer square strictly between
consecutive squares — impossible.

## 4. Coefficients of the defect — Jay's claims verified

Coefficient of $x^i$ in $S_k^2$: pairs $(j,j')$ with $j+j'=2k-i$,
$0\le j,j'\le k$.

- **$k\le i\le2k$: coefficient of $D_k$ is $0$.** Here $r=2k-i\le k$, the
  pair sum is the full convolution $\sum_{j=0}^rc_jc_{r-j}=4$, matching
  $\mathcal R$'s coefficient $4$. ✔
- **$1\le i\le k-1$: coefficient $a_i$ satisfies $0<a_i<4M_k^2$.**
  Here $r=2k-i\in[k+1,2k-1]$ and the pair sum is the *partial* convolution
  $\sum_{j=r-k}^{k}c_jc_{r-j}$. The full sum is $4$; the missing terms are
  $j<r-k$ and $j>k$, which are equal by symmetry $j\leftrightarrow r-j$.
  Hence, with $r-k-1=k-i-1$,
  $$\frac{a_i}{M_k^2}=4-\sum_{j=r-k}^{k}c_jc_{r-j}
  =2\sum_{j=0}^{k-i-1}c_jc_{\,2k-i-j}.$$
  Every $c_j>0$, so $a_i>0$; and the partial sum is a nonempty sum of
  positive terms, so $a_i/M_k^2=4-(\text{positive})<4$. ✔
  (Sanity: $a_{k-1}/M_k^2=2c_0c_{k+1}=4c_{k+1}$, e.g. $k=6$: $4c_7=429/256$,
  matching direct expansion. I verified $0<a_i/M_k^2<4$ and the missing-terms
  formula exactly for $k\le14$.)
- **$i=0$: $a_0=M_k^2(1-c_k^2)$.** $S_k^2$ constant term is $c_k^2$;
  $\mathcal R$ constant term is $1$. Since $0<c_k\le3/4$,
  $0<a_0<M_k^2<4M_k^2$. ✔ (Jay's "$c_k\le3/4$" is exactly what's needed;
  any $c_k<1$ would do.)

So in fact **all** defect coefficients $a_0,\dots,a_{k-1}$ lie in
$(0,4M_k^2)$, and
$$D_k(x)=\sum_{i=0}^{k-1}a_ix^i,\qquad 0<a_i<4M_k^2.$$

**Is the upper bound needed, and is it correct?** Correct (above, it is
nearly trivial once the partial-convolution picture is seen: positivity of
the *retained* terms gives $<4$, positivity of the *missing* terms gives
$>0$). And yes, essential: positivity alone yields $D_k(x)>0$, i.e. the
lower squeeze, but the upper squeeze needs $D_k(x)$ controlled against
$(1-\theta_k)\cdot2Q_k(x)\approx4M_k(1-\theta_k)x^k$. The bound
$a_i<4M_k^2$ gives $D_k(x)<4M_k^2\sum_{i<k}x^i$, and the geometric sum is
what produces the clean threshold. Without a coefficient upper bound of
this shape there is no threshold at all from this argument. Note
$a_i\le4M_k^2$ would suffice (strictness is supplied elsewhere, §5), but
strict is true and free.

## 5. The two squeezes

**Lower (all $x\ge1$; in fact $x\ge0$).** Since $Q_k=P_k+\theta_k$,
$$M_k^2\mathcal R(x)-P_k(x)^2=D_k(x)+2\theta_kP_k(x)+\theta_k^2>0,$$
because $D_k(x)=\sum_{i<k}a_ix^i>0$ for $x\ge0$ (all $a_i>0$, $a_0>0$),
$P_k(x)\ge0$, $\theta_k>0$. This is the missing lower display. ✔
Note $D_k>0$ alone is *not* the lower bound — $Q_k$ is not an integer;
the $2\theta_kP_k+\theta_k^2$ correction is the point of defining $P_k$
via the floor.

**Upper (threshold).** Since $P_k+1=Q_k+(1-\theta_k)$,
$$(P_k(x)+1)^2-M_k^2\mathcal R(x)
=(1-\theta_k)\bigl(2Q_k(x)+1-\theta_k\bigr)-D_k(x).$$
Bound the defect using §4, for $x>1$:
$$D_k(x)<4M_k^2\sum_{i=0}^{k-1}x^i
=4M_k^2\,\frac{x^k-1}{x-1}<\frac{4M_k^2x^k}{x-1}.$$
And $Q_k(x)\ge M_kc_0x^k=2M_kx^k$ (all terms positive), so
$(1-\theta_k)(2Q_k+1-\theta_k)>4M_k(1-\theta_k)x^k$.
Therefore $(P_k+1)^2>M_k^2\mathcal R(x)$ as soon as
$\dfrac{4M_k^2x^k}{x-1}\le4M_k(1-\theta_k)x^k$, i.e.
$$\boxed{\;x\ge1+\frac{M_k}{1-\theta_k}\;}$$
(the missing upper display; equality at the threshold is allowed because
both defect inequalities are strict and $(1-\theta_k)^2>0$ is dropped).
✔ Exactly Jay's threshold. Observe the mechanism: coefficient bound
$4M_k^2$ vs leading term $2M_kx^k$ leaves one factor $M_k/(x-1)$ to be
absorbed by $1-\theta_k$ — this is why the 2-adic choice of $M_k$
(nonintegrality of $M_kc_k$ with controlled denominator) is the heart of
the proof. A cruder scale (e.g. clearing all denominators including $c_k$)
gives $\theta_k=0$ and no squeeze; a smaller scale breaks integrality of
$P_k$.

**Conclusion.** If $R_{2k+1}(x)=y^2+y+1$ with $x\ge2$, then
$x<1+M_k/(1-\theta_k)$.

## 6. Ceiling bound and table

From $1-\theta_k\ge2^{-(1+v_2(k))}$:
$$\frac{M_k}{1-\theta_k}\le2^{\,d(k-1)+1+v_2(k)}.$$
Exponent: $d(k-1)+1+v_2(k)=2k-3-s_2(k-1)+1+v_2(k)$, and
$s_2(k)=s_2(k-1)+1-v_2(k)$, so the exponent is $2k-1-s_2(k)$. Hence
$$\boxed{\;x<1+\frac{M_k}{1-\theta_k}\le1+2^{\,2k-1-s_2(k)},\qquad
x\le2^{\,2k-1-s_2(k)}.\;}$$ ✔

Table verification ($M_k=2^{d(k-1)}$, $\theta_k=\{u_k/2^{1+v_2(k)}\}$):

| $m$ | $k$ | $d(k-1)$ | $M_k$ | $M_kc_k$ | $\theta_k$ | $x<1+M_k/(1-\theta_k)$ | $x\le$ | ceiling $2^{2k-1-s_2(k)}$ | solutions in range |
|---|---|---|---|---|---|---|---|---|---|
| 5 | 2 | 0 | 1 | 3/4 | 3/4 | 5 | 4 | 4 | $x=2$, $y=5$ (31) |
| 7 | 3 | 2 | 4 | 5/2 | 1/2 | 9 | 8 | 8 | none |
| 9 | 4 | 3 | 8 | 35/8 | 3/8 | 69/5=13.8 | 13 | 64 | none |
| 11 | 5 | 6 | 64 | 63/2 | 1/2 | 129 | 128 | 128 | none |
| 13 | 6 | 7 | 128 | 231/4 | 3/4 | 513 | 512 | 512 | $x=2$, $y=90$ (8191) |

All entries match Jay's table. Note $k=4$ is the one case where the sharp
$\theta_k$ bound ($x\le13$) beats the ceiling formula ($x\le64$)
substantially, because $v_2(4)=2$ makes $1-\theta_4=5/8\gg2^{-3}$.
Finite ranges re-checked exactly: for each $x$ in range, $4R_{2k+1}(x)-3$
is a perfect square iff $(k,x)=(2,2)$ or $(6,2)$ (with $y=5,90$). ✔
So $m\in\{5,7,9,11,13\}$ are indeed closed by theorem + finite check,
*mathematically*. Lean feasibility of the check is a separate question (§8).

Remark (alternative scale): $M_k^*=2^{d(k)-1}$ gives $\theta_k^*=1/2$
exactly and threshold $1+2^{2k-1-s_2(k)}$ — the ceiling bound directly,
with a cleaner $\theta$ but worse constants when $v_2(k)\ge1$
(e.g. $k=4$: $x<65$ instead of $x\le13$). Jay's $M_k$ is the better choice
for the table; $M_k^*$ is a fallback if the $\theta_k$ denominator
bookkeeping proves annoying in Lean, at the cost of larger finite checks.

## 7. Corrected clean theorem (math statement)

> **Theorem (uniform odd-length Runge bound, $n=3$).**
> Let $k\ge2$, $x\ge2$, $y\ge0$ be integers with
> $\sum_{i=0}^{2k}x^i=y^2+y+1$. Let $d(j)=2j-1-s_2(j)$,
> $M_k=2^{d(k-1)}$, $\theta_k=\{M_kc_k\}\in(0,1)$ with
> $c_j=2\binom{2j}{j}/4^j$. Then
> $$x<1+\frac{M_k}{1-\theta_k}\le1+2^{\,2k-1-s_2(k)}.$$
> In particular $x\le2^{2k-1-s_2(k)}\le2^{2k-2}$: for each fixed odd
> length $m=2k+1\ge5$ there are only finitely many $x$ to check, with an
> explicit bound. The bound does not constrain $k$.

The last inequality $2^{2k-1-s_2(k)}\le2^{2k-2}$ uses $s_2(k)\ge1$ and
gives a popcount-free corollary, handy for Lean (below).

## 8. Lean-suitable integer-scaled formulation

Design principles: (i) final statement pure-$\mathbb N$, no $\theta$, no
fractions, no popcount if avoidable; (ii) rationals confined to the proof
interior ($c_j,Q_k,D_k$ over $\mathbb Q$), integrality of $P_k$ proved
once; (iii) squeeze algebra by `nlinarith`-friendly form.

```lean
-- popcount, if the sharp bound is wanted:
def s2 (n : ℕ) : ℕ := (Nat.digits 2 n).sum

theorem runge_odd_bound (k x y : ℕ) (hk : 2 ≤ k) (hx : 2 ≤ x)
    (h : ∑ i ∈ Finset.range (2*k+1), x^i = y^2 + y + 1) :
    x ≤ 2^(2*k - 1 - s2 k) := ...

-- popcount-free corollary (weaker, simpler statement):
theorem runge_odd_bound' (k x y : ℕ) (hk : 2 ≤ k) (hx : 2 ≤ x)
    (h : ∑ i ∈ Finset.range (2*k+1), x^i = y^2 + y + 1) :
    x ≤ 2^(2*k - 2) := ...
```
(Careful: `2*k-1-s2 k` is Nat subtraction; $s_2(k)\le k\le2k-1$ for
$k\ge2$ so it is the true exponent, but that inequality becomes a lemma
obligation. The primed version avoids it entirely and only enlarges the
$k=6$ check from $x\le512$ to $x\le1024$. Decide based on finite-check
cost, §9.)

Internal lemma decomposition, in dependency order:

1. `central_binom_convolution (r : ℕ) :
   ∑ j ∈ Finset.range (r+1), Nat.choose (2*j) j * Nat.choose (2*(r-j)) (r-j) = 4^r`
   — the key lemma. Routes: (a) grep Mathlib first (central binomial /
   `Nat.choose` convolution / generating functions); (b) generalized
   Vandermonde via `Int.choose` or polynomial identity
   $(1-t)^{-1/2}$ squared, coefficient extraction; (c) induction with the
   recurrence $c_{j+1}=c_j(2j+1)/(2j+2)$ and a telescoping (Zeilberger)
   certificate. Route (b) over $\mathbb Q[[t]]$ or via
   `Polynomial`/`PowerSeries` coefficient of $(1-X)^{-1}$ is conceptually
   cleanest; (c) is elementary but fiddly. Budget this as the main risk.
2. `v2_central_binom (j : ℕ) : padicValNat 2 (Nat.choose (2*j) j) = s2 j`
   — via Legendre (`padicValNat_factorial` exists in Mathlib in some form;
   check name) and $s_2$ digit-sum API. Alternatively avoid $s_2$ in the
   interior too: define $d$ recursively, $d(0)=-1$,
   $d(j+1)=d(j)+1+v_2(j+1)$, and prove $c_j=u_j/2^{d(j)}$, $u_j$ odd, by
   induction using $c_{j+1}/c_j=(2j+1)/(2j+2)$. This trades digit-sum API
   for a valuation induction; either is workable, the recursive-$d$ route
   keeps everything in `padicValNat`/`Nat.factorization` land.
3. Integrality: $M_kc_j\in\mathbb Z$ for $j<k$; $M_kc_k=u_k/2^{1+v_2(k)}$,
   $\theta_k$ bounds $2^{-e}\le\theta_k\le1-2^{-e}$. Over $\mathbb Q$ with
   `∃ P : ℕ, Q_k x = P + θ_k` as the packaged form.
4. Defect coefficients: $D_k(x)=\sum_{i<k}a_ix^i$, $0<a_i<4M_k^2$, as an
   identity of rationals in $x$ (polynomial coefficient argument via
   lemma 1; in Lean, likely cleanest as: for each $i$, coefficient
   computation, or a direct double-sum manipulation
   $S_k(x)^2=\sum_i(\text{partial conv})x^i$ — the double-sum reindexing
   is the formalization friction point, not the math).
5. Squeeze: pure ordered-field algebra from 3+4; geometric sum
   $\sum_{i<k}x^i=(x^k-1)/(x-1)$ or the inequality
   $(x-1)\sum_{i<k}x^i<x^k$ in $\mathbb N$ to stay integral:
   threshold hypothesis in integer form is
   $(1-\theta_k)(x-1)\ge M_k$, i.e. with $\theta_k=t/2^e$:
   $(2^e-t)(x-1)\ge M_k2^e$. For the corollary statement this is discharged
   by $x>2^{2k-2}\Rightarrow x-1\ge2^{2k-2}\ge M_k/(1-\theta_k)$, where the
   last inequality is the combined exponent computation of §6
   ($d(k-1)+1+v_2(k)=2k-1-s_2(k)\le2k-2$) — neither factor bounds it alone.
6. No-square-between-consecutives: $P^2<(M_k(2y+1))^2<(P+1)^2$ impossible
   (`Nat.lt_of_pow_lt_pow` / `pow_lt_pow_iff_left` style, or `nlinarith`
   after `Int` cast with $P\le M_k(2y+1)\le P$ derived from monotonicity).

## 9. Finite-check assessment ($m=5,\dots,13$)

Mathematically closed (§6). In Lean, without `native_decide`:
ranges are $x\le4,8,13,128,512$ (sharp) — about 660 values total;
largest discriminant $4R_{13}(512)-3\approx2^{110}$.
Options: (a) `interval_cases x` + `norm_num` per case — fine for
$k=2,3,4$ (25 cases), likely too slow / proof-term-heavy at 511 cases;
(b) a single kernel `decide` over a `List.range` boolean check
`∀ x ∈ List.range 513, x < 2 ∨ ¬IsSquare (4 * repunit x 13 - 3)` with
`IsSquare` tested via `Nat.sqrt` — kernel `Nat` literals use GMP, so
511 evaluations of $\sim$110-bit arithmetic *might* be feasible, but this
is untested (no Lean checks in this assignment) and `decide` on
`∀ x ∈ List.range _` needs the decidable instance to reduce well;
(c) modular prefilter: prove a congruence obstruction covering most
residue classes mod some small $q$ (e.g. $4R_{2k+1}(x)-3$ non-square mod
$q$ for most $x\bmod q$), reducing to few residue classes + bounded
check — more proof work, robust kernel cost. Honest status: **the
finite check is the main unmeasured cost**; measure (b) first on the
$k=6$ range alone before committing to the sharp-vs-corollary bound
choice in §8. Note $y$ needs no separate search: $4R-3$ an odd square
$\Leftrightarrow$ $R=y^2+y+1$ solvable, $y=(\sqrt{4R-3}-1)/2$.

## 10. Yuan 2005 / He 2009: proof structure assessment

Identified: P. Z. Yuan, *On the Diophantine equation
$(x^3-1)/(x-1)=(y^n-1)/(y-1)$*, J. Number Theory 112 (2005), 20–25
(note the swapped notation vs Jay: Yuan's $x$ = length-3 base, $y$ =
longer-length base, $n$ odd). I could not access Yuan's text directly,
but Bo He's open-access alternative proof (Glasnik Mat. 44 (2009), 1–6,
DOI 10.3336/gm.44.1.01) proves the same theorem, states Yuan's route
("Yuan used [Le's result] and properties of Pellian equations"), and
exposes the shared skeleton. Structure:

1. **Le's lemma (black box, the crux).** For an *exceptional* solution
   (any solution other than $(5,2,5)$, $(90,2,13)$ in Yuan notation),
   $\gcd(x,y)>1$ and $y\nmid x$ (Le, J. Reine Angew. Math. 543 (2002),
   187–192). Neither Yuan nor He proves this; both cite it. Its proof is
   not in either paper and is presumably the hard analytic input
   (Le's 1999 Trans. AMS paper on this equation contains an error,
   corrected in Bugeaud–Shorey 2001, per He). **Any formalization of
   "Yuan" is really a formalization of Le + Pell/continued-fraction
   finish, and Le is unscoped.** This is the single biggest risk in the
   H1 plan and should be priced as such.
2. **Pell-type equation.** For odd $n$, the equation rewrites as
   $$(y-1)(2x+1)^2-4y\bigl(y^{(n-1)/2}\bigr)^2=-3y-1,$$
   a generalized Pell equation in $(X,Y)=(2x+1,\,y^{(n-1)/2})$ with
   parameter $y$ (in Jay's notation: $(x-1)(2y+1)^2-4x(x^k)^2=-3x-1$,
   $n=2k+1$). Yuan: classify solutions via Pellian/unit-group machinery
   for $\mathbb Q(\sqrt{y(y-1)})$ (fundamental unit
   $(2y-1)+2\sqrt{y(y-1)}$, norm 1), derive a congruence forcing
   $x\equiv0$ or $-1\pmod y$, contradicting Le (if $x\equiv0$, $y\mid x$;
   if $x\equiv-1$, $\gcd(x,y)=1$).
3. **He's variant** replaces Pell classification by continued fractions:
   the Pell equation gives a Diophantine approximation
   $|\sqrt{(y-1)/(4y)}-Y/X|<\sigma/X^2$ ($\sigma=1$ for $y\ge4$,
   $\sigma=2$ for $y=2,3$); Worley–Dujella's theorem classifies such
   approximations via convergents; the continued fraction of
   $\sqrt{(y-1)/(4y)}$ has period 2, so only finitely many
   (index mod period, $r$, $u$) cases; a Dujella–Jadrijević identity
   computes the Pell defect $\gamma=(y-1)X^2-4yY^2$ in each case;
   $\gamma=-3y-1$ forces $(X,Y)$ to be an explicit combination of
   consecutive convergents; congruences $q_{2t}\equiv(-1)^t$,
   $q_{2t+1}\equiv2(-1)^t\pmod{2y}$ then give $x\equiv0,-1\pmod y$,
   contradicting Le. Extra cases $(r,\pm u)=(3,1),(1,-3)$ for $y=2,3$
   close the same way.

Assessment for formalization: He's finish is 6 pages and elementary in
flavour, but it rests on **three** cited black boxes (Le's lemma;
Worley–Dujella approximation classification; Dujella–Jadrijević defect
identity) plus a compressed case enumeration ("check all possibilities")
that would need careful expansion. Mathlib's continued-fraction API
(convergents, periodicity for quadratic irrationals, Legendre/Worley-type
approximation theorems) is thin; Worley's theorem in particular is
almost certainly absent and nontrivial. Yuan's Pell route needs
generalized-Pell solution classification parametrized by $y$ — also
largely absent from Mathlib (which has basic `Pell` equation API for
$x^2-Dy^2=1$). Either way, **Le's lemma is the gating unknown**: until
someone reads Le 2002 and scopes it, H1-via-Yuan odds should stay at the
record's 25–40% or lower. By contrast Jay's Runge theorem (§§1–6) is
fully self-contained, elementary, and gives per-$m$ closure — it does
not compete with Yuan (no $k$ bound) but it is *provable now*, which
Yuan currently is not.

One more cross-check on the record: He confirms Nesterenko–Shorey
(exceptional odd-$n$ solution needs $n\ge25$) and Le's relative bound
$x<2^{(n^2-4n+6)/2}$, $y<2^{(n-3)/2}$ (Yuan notation) — consistent with
the record's H1 summary. Also note He's theorem as stated needs $n>3$
odd; $n=3$ both lengths is $x=y$, excluded by distinct bases. In Jay
notation H1 = $m$ odd $\ge5$ vs $n=3$, matching §7's setting exactly:
Runge bound + Le/Yuan are complementary attacks on the same branch.

## 11. Summary for the PI

- Jay's uniform odd-$m$ Runge theorem: **correct in every step**;
  missing displays reconstructed in §§1, 4, 5; table exact.
- Upper coefficient bound: correct **and** load-bearing.
- Clean Lean statement: §8 (sharp $s_2$ version + popcount-free
  corollary). Main formalization risks: convolution identity (lemma 1),
  double-sum coefficient extraction (lemma 4), finite-check kernel cost
  at $x\le512$ (measure before committing).
- It closes $m=5,7,9,11,13$ (modulo finite check) and bounds every fixed
  odd $m$; it does **not** close H1 (no bound on $k$). Quote accordingly.
- Yuan 2005 = Le's lemma (unscoped black box) + Pell finish; He 2009 =
  Le + continued-fraction finish with two further cited black boxes.
  Scoping Le 2002 is the prerequisite for any H1 formalization estimate.
