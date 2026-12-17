# Round 8 — Quantum (Sana Qureshi): fencepost generalisation
# $R_n(y)\ne R_{k(n-1)+1}(x)$, $k\ge2$, especially $k=3$

Status: paper mathematics only. **No Lean checks run, no Lean files edited.**
Exact-rational spot checks (Python `Fraction`, $2\le d,x\le 20$ for the
$k=3$ fences; fractional-part search to $d,x<1000$) were used only to test
that the stated inequalities are not false at small values; they are not
proofs. The $k=3$ fence inequalities in §4 are proved on paper below.
The headline conclusion is negative for a uniform $k=3$ fencepost and
positive for Jay's fixed-pair Laurent/Runge bonus.

## Executive verdict

1. **Jay's $v_p$ denominator claim is exactly true** (§2), with one
   correction of emphasis: the Laurent coefficient of $x^0$ in $y$ is not
   $c_k$ but $a_k=c_k-1/d$. For $k\ge2$ this does not change the
   $p$-adic valuation, because $v_p(c_k)<v_p(1/d)$ strictly.
2. **The Laurent/Runge argument generalises to every fixed pair
   $(d,k)$**, $d=n-1\ge2$, $k\ge2$: it bounds $x$ in terms of $d,k$
   (heuristically $x\lesssim d^{\,k-1}k!/(k+1)$, §3). It does **not**
   give a uniform-in-$d$ theorem for fixed $k\ge3$, because the bound
   grows with $d$ and the remaining finite check is per-pair.
3. **$k=2$ is special, and the reason is a scaling coincidence**
   (§3): the natural fence interval has width $1/d$ for every $k$, but
   its centre $P_{k-1}(x)=\sum_{j<k}c_jx^{k-j}$ has denominator
   $\approx d^{\,k-1}(k-1)!$. Only for $k=2$ is that denominator exactly
   $d$, so only for $k=2$ are the fences consecutive multiples of
   $1/d$ and `omega` closes. For $k=3$ the interval
   $(P-1/d,P)$, $P=x^3+x^2/d+(d+1)x/(2d^2)$, is a true fence
   (proved in §4) but contains an integer for infinitely many residue
   classes, e.g. $(d,x)=(3,4)$: interval $(69.8\overline8,70.2\overline2)
   \ni70$; $(d,x)=(5,2)$: $(8.84,9.04)\ni9$. No `omega` step exists.
4. Cost: formalising just the $k=3$ fences (which do not close) is
   estimated at **450–700 new Lean lines and 6–10 checks**, i.e. more
   than the entire 379-line `fencepost.lean`, for a fragment exclusion
   (pairs with $\operatorname{frac}(P)\notin(0,1/d)$). Not recommended
   unless that filter is wanted for its own sake. A fixed pair such as
   $(n,m)=(4,10)$ ($d=3,k=3$) via Runge + finite check is estimated
   250–400 lines (§6). A uniform $k=3$ theorem needs a genuinely new
   ingredient for the surviving residue classes
   $(2dx^2+(d+1)x)\bmod 2d^2\in(0,2d)$; this report does not find one,
   and does not claim none exists.

## 1. Setup and Laurent expansion

Write $d=n-1\ge2$, $m=kd+1$, $R_{d+1}(y)=R_{kd+1}(x)$, $x,y\ge2$.
Grouping the right side in $k$-tuples,
$R_{kd+1}(x)=1+\sum_{r=1}^{d}x^{kr}(1+x^{-1}+\dots+x^{-(k-1)})$,
so a real root $y$ of $R_{d+1}(y)=R_{kd+1}(x)$ satisfies $y\sim x^k$.
Put $t=1/x$, $y=x^kY(t)$. Dividing the equation by $x^{kd}$,

$$Y^d\sum_{i=0}^{d}(t^k/Y)^i=\sum_{i=0}^{kd}t^i.\tag{1}$$

As formal power series in $t$ (fixed $d,k$; equivalently asymptotics as
$x\to\infty$), both sides agree with
$Y^d/(1-t^k/Y)=1/(1-t)$ up to order $t^{kd}$, since truncation of the
geometric series first bites at $t^{k(d+1)}$ resp. $t^{kd+1}$. Define

$$C(t)=(1-t)^{-1/d}=\sum_{j\ge0}c_jt^j,\qquad
c_j=(-1)^j\binom{-1/d}{j}=\prod_{i=0}^{j-1}\frac{i+1/d}{i+1}
=\frac{\prod_{i=0}^{j-1}(1+id)}{d^jj!},$$

so $c_0=1$, $c_1=1/d$, $c_2=(d+1)/(2d^2)$,
$c_3=(d+1)(2d+1)/(6d^3)$, $c_{j+1}/c_j=(j+1/d)/(j+1)<1$ ($d\ge2$),
$c_j\sim 1/(dj)$ as $d\to\infty$ with $j$ fixed, and $C(t)^d=1/(1-t)$.
The series equation is $Y^d=C(t)^d(1-t^k/Y)$, i.e.
$Y=C(t)(1-t^k/Y)^{1/d}$. Writing $Y=C+u$, $u=O(t^k)$:
$C^d+dC^{d-1}u+O(t^{2k})=C^d-C^dt^k/Y$, hence
$u=-Ct^k/(dY)+O(t^{2k})=-t^k/d+O(t^{2k})$. Therefore

$$\boxed{\;Y(t)=C(t)-\frac{t^k}{d}+O(t^{2k})\;}\qquad\Longrightarrow\qquad
y=\sum_{j=0}^{k-1}c_jx^{k-j}+\Bigl(c_k-\frac1d\Bigr)
+\frac{c_{k+1}}{x}+\dots+\frac{c_{2k-1}}{x^{k-1}}+O(x^{-k}).\tag{2}$$

So with $P_{k-1}(x)=\sum_{j<k}c_jx^{k-j}$ and $a_k=c_k-1/d<0$
($0<c_k\le c_1=1/d$, strict for $k\ge2$):
$y=P_{k-1}(x)+a_k+c_{k+1}/x+O(1/x^2)$, and in particular the natural
fence interval, for every $k\ge2$, is

$$P_{k-1}(x)-\frac1d \;<\;y\;<\;P_{k-1}(x),\tag{3}$$

since $a_k\in(-1/d,0)$ and the tail is $O(1/x)$ with positive leading
coefficient $c_{k+1}$. For $k=2$ this is exactly Jay's fencepost
$x^2+(x-1)/d<y<x^2+x/d$. For $k=3$ it is proved for all $x,d\ge2$ in
§4. For general $k$ (3) is asserted here only asymptotically /
numerically ($k\le6$, $2\le d,x\le12$, exact rationals: holds except
the known solution $k=d=x=2$, i.e. $R_3(5)=R_5(2)$); a uniform proof
would need binomial truncation to order $k$ plus a tail bound, as in
§4, with cost growing in $k$.

## 2. The $v_p$ denominator claim: verified

Let $p\mid d$, $e=v_p(d)\ge1$, $j\ge1$. From
$c_j=N_j/(d^jj!)$ with $N_j=\prod_{i<j}(1+id)$: every factor
$1+id\equiv1\pmod p$, so $\gcd(N_j,p)=1$ — Jay's "numerator coprime to
$p$" is correct in this representation, hence also after reduction.
Thus

$$v_p(c_j)=-je-v_p(j!),\qquad
v_p(\operatorname{denom}c_j)=je+v_p(j!),$$

strictly increasing in $j$ with increment $e+v_p(j+1)\ge e\ge1$. ∎

Consequences. (i) $D:=d^{\,k-1}(k-1)!$ clears all $c_j$, $j<k$:
$Dc_j\in\mathbb Z$ since $D/(d^jj!)=d^{k-1-j}(k-1)!/j!\in\mathbb Z$.
(ii) The constant term $a_k=c_k-1/d$ has
$v_p(a_k)=-ke-v_p(k!)$ for $k\ge2$, because
$ke+v_p(k!)>e=v_p(d)$; the $-1/d$ correction is $p$-adically
invisible. (iii) Exactly,
$Da_k=N_k/(dk)-d^{\,k-2}(k-1)!$, the second term an integer
($=1$ when $k=2$). Since $\gcd(N_k,d)=1$, the reduced denominator of
$N_k/(dk)$ is $d\cdot k/\gcd(N_k,k)\in[d,dk]$; hence $Da_k$ is at
distance $\ge1/(dk)$ from $\mathbb Z$. This archimedean gap — not
$v_p$ alone, which permits $1/(p^sq)$ with $q$ large — is what Runge
consumes. Note the gap can be as small as $\approx1/(dk)$:
for $k=3$, $Da_3=-4d/3+1+1/(3d)$, at distance exactly $1/(3d)$ from
$\mathbb Z$ when $3\mid d$, and $\approx1/3$ otherwise.

## 3. Why $k=2$ closes uniformly and $k\ge3$ does not (scaling)

Three quantities decide everything:

| | fence width | denominator of centre $P_{k-1}$ | remainder $D(y-P_{k-1}-a_k)$ |
|---|---|---|---|
| general $k$ | $1/d$ | $D=d^{k-1}(k-1)!$ | $\approx Dc_{k+1}/x\approx d^{k-2}(k-1)!/((k+1)x)$ |
| $k=2$ | $1/d$ | $d$ | $\approx1/(3x)$, and gap $\lvert Da_2\rvert=(d-1)/(2d)\approx1/2$ |
| $k=3$ | $1/d$ | $2d^2$ | $\approx d/(2x)$, gap $\ge1/(3d)$, $=1/(3d)$ if $3\mid d$ |

Closure by `omega` needs width $=1/D$ with $DP_{k-1}\in\mathbb Z$:
$1/d=1/D$ iff $k=2$. For $k\ge3$ the interval (3) spans
$D/d=d^{k-2}(k-1)!\ge2d$ grid steps of size $1/D$; it has length
$1/d<1$ so it contains **at most one** integer, but whether it
contains one is the fractional-part condition
$\operatorname{frac}(P_{k-1})\in(0,1/d)$, which holds for infinitely
many $(d,x)$ (for $k=3$: $(2dx^2+(d+1)x)\bmod2d^2\in(0,2d)$; examples
in the verdict; density $\approx1/d$ among residue classes mod
$2d^2$). Sharpening the centre to $P_{k-1}+a_k$ (denominator
$\approx d^kk!$) does not help uniformly: the next term
$c_{k+1}/x\approx1/(d(k+1)x)$ exceeds the new grid step
$1/(d^kk!)$ unless $x\gg d^{k-1}$. This is the precise obstruction to
a *direct* analogue: in the diagonal regime $x\asymp d$ every
truncation order has remainder $\gg$ grid step. It is not a proof
that no elementary uniform argument exists — only that rational
fenceposts of this shape cannot supply one.

What Runge does give, fixed $(d,k)$: $Dy-DP_{k-1}(x)$ is an integer
within $O(d^{k-2}/x)$ of the non-integer $Da_k$ (gap $\ge1/(dk)$),
so $x\lesssim d^{\,k-1}k!/(k+1)$ (heuristic constant from (2); a
rigorous remainder bound is part of the formalisation cost, §6).
For $k=3$: $x\lesssim\tfrac32d^2$ worst case ($3\mid d$),
$x\lesssim\tfrac32d$ otherwise. Then a finite check per pair.
E.g. $d=2$ ($R_3(y)=R_7(x)$): $Da_3=-3/2$, gap $1/2$,
$Dc_4/x=(35/16)/x<1/2$ for $x\ge5$; check $x=2,3,4$.
$d=3$ ($(4,10)$): $D=18$, $Da_3=-26/9$, gap $1/9$,
$Dc_4=630/243\approx2.6$, threshold $x\gtrsim24$.

## 4. $k=3$: the fences are true (exact inequalities, edge cases)

Let $d\ge2$, $x\ge2$ (rationals), $P=x^3+x^2/d+(d+1)x/(2d^2)$,
$T_r=x^{3r}+x^{3r-1}+x^{3r-2}$, so
$R_{3d+1}(x)=1+\sum_{r=1}^dT_r$ (triple grouping, induction as
`pair_sum`).

**Upper fence** $R_{d+1}(P)>R_{3d+1}(x)$.
Write $P=x^3(1+t)$, $t=1/(dx)+c_2/x^2\ge0$, $c_2=(d+1)/(2d^2)$.
Top term, binomial truncation to $j\le3$ (all terms $\ge0$; for
$d=2$ the $j=3$ term is $0$ and this step is replaced by the exact
expansion below):
$P^d\ge x^{3d}\bigl[1+dt+\tfrac{d(d-1)}2t^2+
\tfrac{d(d-1)(d-2)}6t^3\bigr]
\ge T_d+\gamma x^{3d-3}$ with
$\gamma=1-dc_3=(4d^2-3d-1)/(6d^2)=(d-1)(4d+1)/(6d^2)$,
using $dt=1/x+(d+1)/(2dx^2)$ and dropping positive terms of order
$x^{-4}$ and below in $(1+t)^d$. (Coefficient check:
$x^{-2}$: $(d+1)/(2d)+(d-1)/(2d)=1$;
$x^{-3}$: $(d^2-1)/(2d^2)+(d-1)(d-2)/(6d^2)=\gamma$.)
Middle terms $1\le r\le d-1$, quadratic truncation (existing
`quad_trunc`): $P^r\ge x^{3r}\bigl[1+rt+\tfrac{r(r-1)}2t^2\bigr]
\ge x^{3r}+\tfrac rd x^{3r-1}+\tfrac{r(d+r)}{2d^2}x^{3r-2}$,
so the deficit against $T_r$ is
$(1-r/d)x^{3r-1}+b_rx^{3r-2}$ with
$b_r=1-r(d+r)/(2d^2)=s(3d-s)/(2d^2)$, $s=d-r$.
For $d\ge3$: $\gamma\ge13/27$ (equality at $d=3$;
$27(4d^2-3d-1)-78d^2=3(10d^2-27d-9)\ge0$), while total deficit
divided by $x^{3d-3}$ is at most
$\sum_{s\ge1}\frac sd x^{-3s+2}+\sum_{s\ge1}\frac{3s}{2d}x^{-3s+1}
=\frac{1}{dx(1-x^{-3})^2}+\frac{3}{2dx^2(1-x^{-3})^2}
\le\frac{32}{147}+\frac8{49}=\frac{56}{147}\approx0.381
<\frac{13}{27}\approx0.481$,
using $b_r\le3s/(2d)$, $x\ge2$, $d\ge3$,
$\sum_{s\ge1}sq^s=q/(1-q)^2$, $q=x^{-3}$.
Edge $d=2$: $R_3(P)-R_7(x)=x(24x^2-23x-40)/64>0$ for $x\ge2$
(value $5/16$ at $x=2$, increasing thereafter). ∎

**Lower fence** $R_{d+1}(P-1/d)<R_{3d+1}(x)$.
Termwise suffices: with $B=(P-1/d)/x^3
=1+t_B$, $t_B=\frac1{dx}+\frac{c_2}{x^2}-\frac1{dx^3}>0$,
$B>1$, so $(P-1/d)^r=x^{3r}B^r\le x^{3r}B^d$ for $r\le d$, and it
suffices to show $B^d<1+1/x+1/x^2$. Expand
$B^d=\sum_{j=0}^3\binom djt_B^j+\text{tail}_{j\ge4}$
($\binom23=0$ if $d=2$). With $a=1/d$, $b=c_2\le1/d$, $c=-1/d$,
the $j\le3$ part is exactly
$1+1/x+1/x^2-\bigl(\tfrac13+\tfrac1{2d}+\tfrac1{6d^2}\bigr)x^{-3}+E$,
where $E$ collects $x^{-4}$-and-below terms:
$j=2$ contributes $\le\tfrac12x^{-6}$ (its $x^{-4},x^{-5}$
coefficients $\binom d2(-2/d^2+b^2)$, $2\binom d2bc$ are $\le0$);
$j=3$ contributes $\le\tfrac14x^{-4}+\tfrac16x^{-6}+\tfrac12x^{-8}$
($x^{-5},x^{-7},x^{-9}$ coefficients $\le0$ since $b\le a$;
$x^{-4}$ coefficient $(d-1)(d-2)(d+1)/(4d^3)<1/4$).
Hence $E\le(\tfrac18+\tfrac14+\tfrac1{24}+\tfrac1{32})x^{-4}
=\tfrac{43}{96}x^{-4}$ for $x\ge2$.
Tail: $\binom dj\le d^j/j!$ and $dt_B\le1/x+3/(4x^2)\le11/(8x)$
(since $dc_2=(d+1)/(2d)\le3/4$), so
$\text{tail}\le\sum_{j\ge4}(dt_B)^j/j!
\le\frac{(dt_B)^4}{24}\cdot\frac1{1-dt_B/5}
\le\frac{73205}{423936}x^{-4}\approx0.173x^{-4}$.
Total: $B^d\le1+1/x+1/x^2-
\bigl[\tfrac13+\tfrac1{2d}+\tfrac1{6d^2}
-\tfrac{0.621}{x}\bigr]x^{-3}
<1+1/x+1/x^2$, since $0.621/2<1/3$ (margin $\approx0.023x^{-3}$,
tightest as $d\to\infty$, $x=2$). ∎

**Corollary (fragment exclusion only).** If
$R_{d+1}(y)=R_{3d+1}(x)$ with $x,y\ge2$, $d\ge2$, then
$P-1/d<y<P$; in particular
$(2dx^2+(d+1)x)\bmod2d^2\in(0,2d)$ is necessary. All other residue
classes are excluded — for large $d$ that is a fraction
$\approx1-1/d$ of classes mod $2d^2$ — but the surviving classes are
infinite and include small cases ($(d,x)=(5,2),(3,4),(3,8),(4,5)$),
so this is a filter, not a closer. A cheaper lower fence with the
same closure defect is the Bernoulli fence
$y_0=x^3(1+w/d)$, $w=(x+1)/(x^2+x+1)$, via
$(1-w/d)^d\ge1-w\Rightarrow(1+w/d)^d\le1/(1-w)=1+1/x+1/x^2$
(exactly the $k=2$ `lower_fence` mechanism); it sits $\approx x/(2d)$
below $P$, so the interval is wider and the filter weaker, but the
Lean proof would reuse `lower_fence`'s pattern.

## 5. What a new ingredient would have to do

The surviving case is $y=\lfloor P\rfloor$,
$\Delta:=2d^2(y-P)\in(-2d,0)$, $\Delta\equiv-x\pmod d$.
Exact identity available: with $\delta=y-x^3>0$,
$\delta S=(x+x^2)R_d(x^3)$ where
$S=\sum_{r=1}^d\frac{y^r-x^{3r}}{y-x^3}\in\mathbb Z$,
$dx^{3d-3}\lesssim S\lesssim dy^{d-1}$ (from
$R_{d+1}(y)-R_{d+1}(x^3)=(x+x^2)R_d(x^3)$ by triple grouping).
This gives divisibility $\delta\mid(x+x^2)R_d(x^3)$ and
$\delta\approx x^2/d$, but no contradiction: $\delta$ is large.
Mod-$p$ ($p\mid d$) analysis of $R_{d+1}(y)=R_{3d+1}(x)$ forces
restrictions (e.g. $x\equiv y\equiv1\pmod p$ with $p$ odd implies
$p^2\mid2d$, from $R_{d+1}(y)\equiv d+1$, $R_{3d+1}(x)\equiv3d+1
\pmod{p^2}$), but the surviving residue classes above are not
concentrated in that case. Literature status per the record:
$\gcd(m-1,n-1)=d>1$ is Bennett–Gherga–Kreso territory (effective,
heavy); a uniform elementary $k=3$ proof would be a new infinite
family on par with Jay's $k=2$ fencepost, and the scaling argument
of §3 shows it cannot be a rational-fencepost argument of the
present shape.

## 6. Lean design and cost (no checks run)

Reusable from `fencepost.lean` (379 lines): `repunit`,
`repunit_cast`, `quad_trunc`, Bernoulli pattern in `lower_fence`,
defect-induction pattern in `S_bound`, monotonicity/closure pattern
in `fencepost`. New pieces for the $k=3$ fences of §4:

```lean
-- statements only; NOT checked, no proof bodies claimed
theorem triple_sum (x : ℚ) (d : ℕ) :
    ∑ i ∈ Finset.range (3 * d + 1), x ^ i
      = 1 + ∑ r ∈ Finset.range d, (x ^ (3 * r + 1) + x ^ (3 * r + 2) + x ^ (3 * r + 3))
theorem cubic_trunc {t : ℚ} (ht : 0 ≤ t) (d : ℕ) :
    1 + d * t + ((d : ℚ) * (d - 1) / 2) * t ^ 2
      + ((d : ℚ) * (d - 1) * (d - 2) / 6) * t ^ 3 ≤ (1 + t) ^ d
theorem upper_fence3 {x : ℚ} (hx : 2 ≤ x) {d : ℕ} (hd : 2 ≤ d) :
    ∑ i ∈ Finset.range (3 * d + 1), x ^ i
      < ∑ r ∈ Finset.range (d + 1), (x ^ 3 + x ^ 2 / d + (d + 1) * x / (2 * d ^ 2)) ^ r
theorem lower_fence3 {x : ℚ} (hx : 2 ≤ x) {d : ℕ} (hd : 2 ≤ d) :
    ∑ r ∈ Finset.range (d + 1), (x ^ 3 + x ^ 2 / d + (d + 1) * x / (2 * d ^ 2) - 1 / d) ^ r
      < ∑ i ∈ Finset.range (3 * d + 1), x ^ i
-- corollary: equality forces P - 1/d < y < P; NO omega closure.
```

Estimates, calibrated against `fencepost.lean` (Jay's "~45 lines"
became 379; rational-sum algebra dominates):
`triple_sum` ~20 lines; `cubic_trunc` ~40 (induction as `quad_trunc`);
upper fence ~200–280 (top-term algebra, middle deficits, geometric
deficit bound — the $\sum sq^s$ bound has no direct Mathlib form for
finite sums, so an `S_bound`-style induction, ~80 lines, is the
likely route; $d=2$ edge by `nlinarith` on the exact expansion);
lower fence ~220–340 (binomial split via `add_pow`, $\binom dj\le
d^j/j!$ over $\mathbb Q$ — name/API risk, geometric tail, coefficient
bookkeeping with the tight $0.023x^{-3}$ margin leaving no room for
crude bounds); assembly ~40. **Total 450–700 new lines, 6–10 checks,
for a non-closing filter.** The Bernoulli lower fence variant cuts
the lower fence to ~80–120 lines but weakens the filter.

Fixed-pair Runge, e.g. $(4,10)$: explicit $P$, $D=18$, threshold
$x\gtrsim24$ from §3, finite bracket check $2\le x\le24$; polynomial
identity $R_4(P+\varepsilon)-R_{10}(x)$ expanded by `ring_nf` with
$\varepsilon$ symbolic, sign bounds by `nlinarith`. Estimated
250–400 lines, 4–7 checks, closing one pair already covered by
literature Runge. Uniform-in-$(d,k)$ Runge formalisation
(Laurent coefficients, $v_p$ package, remainder bound):
900–1500 lines and still leaves a per-pair finite check — not a
uniform theorem. **Recommendation: do not spend checks on uniform
$k=3$ fencepost; spend them only if a specific fixed pair or the
residue-class filter is independently wanted.**
