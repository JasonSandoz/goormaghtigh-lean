# Quantum Specialist report — height/tensor machinery (family 385) and family 383 vs Goormaghtigh

Dr. Sana Iqbal, Seven-Agent Lab. Sources audited: `~/workspace/goormaghtigh/openai/beal-main.tex`
(3928 lines, "Beal's conjecture and primes of order three", Dec 14 2026) and catalogue
`~/workspace/magic-squares/openai-math-CONTENTS.md` (families 383, 385) plus local
`history.md`/`overview.tex`. **All OpenAI manuscript claims are unverified.** Nothing below
treats them as established. Notation: repunit $R_m(x)=(x^m-1)/(x-1)$, equation
$R_m(x)=R_n(y)$, $x\ne y$, $m,n\ge3$.

## 1. What the height inequality actually says in the TeX

First, a correction to the catalogue slogan "height inequalities from arithmetic tensor
geometry": the word **"tensor" never occurs in beal-main.tex** (grep: 0 hits). The tensor
geometry is two layers down (see §2). What the Beal manuscript actually consumes is the
**absolute spectral height inequality** of the companion preprint *Absolute spectral height
inequalities on the projective line* (bibitem `Height`), cited as its Theorem 3.3
(`thm:W-stability`) and Theorem 2.1 (`thm:E`). **The general statement is never reproduced
in the Beal TeX.** Only the following specialization is stated (lines 1246–1275,
"Comparison at a single point"):

> By Lemma `lem:irr` the mark is nonrational, so [Height, Thm 3.3] allows all the weights
> above. Its charge per unit weight is $\max\{S,-\tfrac12\int_0^\infty a(z)\,dz/z\}=S$ at
> every positively weighted flag, since both $S_j$ are positive. We need no lower bound on
> $h(P)$. With $C_P,D_P$ the two archimedean forms in [Height, Equations (2.3) and (2.4)]
> and $C_p^0$ the scalar contact, the theorem gives
> $$\sum_p\sum_{v\mid p} n_v\bigl(D_v^0-\tfrac12 C_p^0-w_v S\bigr)\ \le\ R\,h(P)+\tfrac12(C_P+D_P).$$
> … Move the scalar contacts to the right … and divide by $R$. Thus
> $$\sum_p\sum_{v\mid p} n_v g_v\log p\ \le\ h(P)+\Phi,\qquad
> \Phi=\frac{C_P+D_++\sum_p C_p^0}{2R}\tag{Fcomparison}$$
> Since the mark is constant in frequency, $\Phi$ depends only on the profile. We use
> $\Phi_D<f_D=-.256040$, $\Phi_X<f_X=-.31891$.

Objects, as defined in the TeX (§§ "Two covers", "Local gains and the mean height"):

- A primitive sum $A=B+C$ (pairwise coprime nonzero integers, or Eisenstein integers on
  cover $X$) gives a point $-B/C\in\mathbf P^1$; divisibility of $B,C,A$ = proximity to
  $0,\infty,1$. Two fixed covers: $D$ (degree 6: $r^2=-B/C$, $U^3=(1+r)/(1-r)$) and $X$
  (degree 12: $t^4=-B/C$, $U^3=i(1+t)/(1-t)$). The fibre points $P_U=[L(U)]$,
  $L(U)=(1-U,\ \zeta-\zeta^2U)$, are the **marks**; the six images of $U^6=1$ are rational
  **flags** $P_\omega$ of heights $S_0=\tfrac12\log(2/\sqrt3)$ (short) and
  $S_1=S_0+\tfrac12\log3$ (long), for the height
  $h([x])=\langle\log\|x\|_\infty\rangle_\infty+\sum_p\sum_{v\mid p}n_v\log\|x\|_v$ with a
  specific archimedean metric making the two rows of $L$ orthogonal.
- At each finite place one chooses a flag and a weight $w_v=w\log p\ge0$ (finitely many
  nonzero). A **frequency profile** $a(z)$ (layers tested at frequency $z$):
  $a_D=2\mathbf 1_{[1,2)}+\mathbf 1_{[2,5)}$, $a_X=2\mathbf 1_{[1,4)}$;
  $R=\int a(z)\,dz/z^2$ equals $13/10$ on $D$, $3/2$ on $X$.
- The local input is via **pivots**: a primitive row for $P$ acts on a two-entry column over
  a localized Witt ring $A_{\inf}[1/T]$; at frequency $z=p^ku$ one reads one or two
  "layers" (value in $\mathbf C_p$, then first-order coefficient in
  $H_{k,2}=A_{\inf}[1/p]/(\xi_k^2)$), restricting to common kernels; the pivot $m_{k,i}(u)$
  is the minimum valuation of a nonzero output. $D_v^0/\log p=\int_1^p\sum_k p^{-k}\sum_i
  m_{k,i}(u)\,dR(u)$, $dR=dz/z^2$. Local gains $g_v\le (D_v^0/\log p-Sw)/R$.
- $C_P,D_P$ (archimedean quadratic forms) and the pivot formalism itself are **not defined
  in this TeX** — imported from Height §§2.1–2.3, Lemma 2.2 (pivots), Lemma 2.4 (layers),
  Eqs. (2.2)–(2.4), (2.7). The TeX does evaluate $\Phi$ from those formulas
  ($156\Phi_D=132\log2-137\log3+90\log5+21\log7-69\Gamma$, etc.) and proves local pivot
  lower bounds itself (§ "Local lifts and pivots", using $A_{\inf}$, brackets
  $\langle t\rangle$, Fontaine's $\theta$, and a first-order coefficient $\partial t$).

Averaging (Fcomparison) over the fibre with the mean-height formula
$\overline{h(P_U)}=H/(3m)+\tfrac14\log3+\mathcal R(a,b,c)-\cdots$ ($H=\log\max|T_i|$,
$m=2$ on $D$, $4$ on $X$) gives the **master inequality** (eq:master):
$$\sum_p\sum_{v\mid p}n_v\gamma_v\log p\ <\ \frac{H}{3m}+\mathcal R(a,b,c)+\tfrac14\log3+f
+\sum_p\sum_{v\mid p}n_v\lambda_v\log p,$$
where $\gamma_v$ is a target rate times valuations ($\gamma_v=r_{v,B}\mathrm v(B)+
r_{v,C}\mathrm v(C)$ on $D$; $r_{v,A}\mathrm v(A)$ on $X$) and $\lambda_v$ the loss
relative to target. So on $D$ one must beat coefficient $1/6$ of $H$ by measuring $B,C$;
on $X$ beat $1/12$ by measuring $A$. The proved rates per unit prime order (§ "Local gains
from prime orders", eq:rates) are

| order $k$ | $G_0(k)$ ($B$, short) | $G_1(k)$ ($C$, long) | $G(k)$ ($X$) |
|---|---|---|---|
| 3 | .09989 | .04202 | .10009 |
| 4 | .12199 | .05112 | .10729 |

with increments per extra unit order $T_0/2=.146745$, $T_1/2=.0537725$ on $D$
($T_X=.1162675$ on $X$). Note $G_0(3)+G_1(3)=.14191<1/6<G_0(4)+G_1(4)=.17311$: order 3 in
both measured terms does **not** beat the height; order 4 does. This single numerical fact
drives everything below.

### How the repunit section consumes it (lines 3167–3447)

Theorem `thm:repunit`: for $x\ge2$, $n\ge12$, $N_n(x)=(x^n-1)/(x-1)$ has a prime divisor of
order one or two (i.e. $N_n(x)$ is not 3-full). Proof: assume 3-full; apply master on $D$ to
$$A=1,\qquad B=x^n,\qquad C=1-x^n,\qquad H=n\log x,$$
$A$ smallest. Primes dividing $B$ have order $\ge n$ in $B$, measured at the increment rate
$.146745$ per unit order (target $\gamma_v=.146745\,m_p-\eta$); primes in $C$ at rate
$G_1(3)=.04202$, with loss $\le.235$ at "exceptional" primes of order 1–2 in $C$ — and
3-fullness of $N_n(x)$ forces every exceptional prime to divide $x-1$, so their product
$E_0\mid x-1$, cost $\le.235\log(x-1)$. Result (eq:repunit):
$$\bigl[(.146745+.04202-\tfrac16)n-\eta\bigr]\log x-.235\log E_0\ <\ .189,$$
coefficient $.022098\,n-\eta$ vs cost $.235$: kills $n\ge16$ outright, bounds $x$ for
$n=14,15$ (finished elementarily), $n=13$ forces $N_{13}(x)$ a cube (excluded by a
cube-root sandwich), $n=12$ via factor $x^6+1$ giving $x<223$ and a finite check.
Corollary: Nagell–Ljunggren $N_n(x)=y^q$ only $(121,400,343)$ — **but only combined with
classical inputs**: Ljunggren (squares), Bugeaud–Mihăilescu (least prime divisor of $n$ at
least 29 for non-classical solutions, itself using Bugeaud–Hanrot–Mignotte and Mihăilescu's
diagonal case). The height input is exactly: *a 3-full repunit has length $\le11$*.

## 2. Dependency audit

- **Not self-contained.** beal-main.tex (3928 lines) cites the Height companion on 17 lines
  and the "Windows" companion (Erdős–Mollin–Walsh manuscript, for the prism lift
  $\widetilde t_k$ and coefficient $\partial t$) on 6 lines, plus the abc companion once
  (only for a comparison remark in the introduction; "Our proof is independent of this
  estimate"). The spectral inequality (Thm 3.3/2.1), pivot existence/continuity/order-
  independence, layer formulas, and archimedean forms $C_P,D_P$ are all black boxes here.
  What this TeX proves itself: covers, mean height, $\Phi$ evaluation, local pivot bounds
  at $p>3$, $p=2$, $p=3$ (§§ lines 711–2690, i.e. ~2000 lines), assembly into
  Theorem `thm:orders` ($M<2^{65}P(T_iT_j)^{37500/5027}$ etc.), repunits, Catalan.
- **Catalogue family 385** (CONTENTS.md lines 9455–9495) lists **four** manuscripts: Beal;
  Erdős–Mollin–Walsh ("A product formula for measurements on frequency intervals gives a
  height bound"); *Simultaneous adelic comparison and arithmetic tensor geometry* (tensors
  with algebraic integer entries, one geometric functional + one probability law per prime,
  measurements on frequency intervals as a limit of finite rings); *Absolute spectral
  height inequalities on the projective line*. `history.md` adds these develop an earlier
  *Arithmetic tensor geometry* (Dec 11) further. So the dependency chain is
  tensor geometry → adelic comparison → spectral height on $\mathbf P^1$ → Beal/repunits,
  with EMW/Windows as a side input. Auditing the estimate means auditing at least the
  Height manuscript, which we do not have in TeX here.
- **Lean status.** Catalogue links `lean/docs/385.md`; `overview.tex` titles it "Lean proofs
  of Beal and Fermat" — i.e. Beal only, and per the lab brief by a different proof. The
  local sparse clone contains only CONTENTS/history/overview, so I could not inspect
  `lean/docs/385.md` itself; but nothing in the catalogue, history, or overview claims a
  Lean formalization of the height inequality, the repunit theorem, or Nagell–Ljunggren.
  **Nagell–Ljunggren is manuscript-only** as far as all local evidence shows. Same pattern
  family 383: `lean/docs/383.md` linked, contents not locally available.
- Catalogue-wide grep for repunit / exponential Diophantine / S-unit / linear forms in
  logarithms / primitive divisor / Zsigmondy / Mihăilescu: **no hits at all** except
  Nagell–Ljunggren in family 385's abstract; "Catalan" hits are Catalan's constant
  (family 005). There is no other OpenAI family aimed at repunit-type equations.

## 3. Application to Goormaghtigh: the one genuinely promising route, and its two holes

$R_m(x)=R_n(y)$ is equivalent (multiply out) to
$$x^m-y^n=x-y.\tag{$\ast$}$$
This is a primitive-sum shape $A=B+C$ with $A=x-y$ (smallest term), $B=x^m$, $C=-y^n$ —
**provided $\gcd(x,y)=1$** (a prime dividing two of $A,B,C$ divides both $x$ and $y$).
Unlike the repunit section, we do not need any term to be 3-full: $B$ and $C$ are perfect
powers, so every prime order in $B$ is a multiple of $m$, in $C$ a multiple of $n$. On
cover $D$, measuring $B$ short / $C$ long (or swapped), the gain per unit of
$\log|B|\approx\log|C|\approx H$ at exponent $e$ (worst case squarefree base) is
$\rho_0(e)=G_0(e)$ for $e\le4$, $(4G_0(4)+(e-4)T_0/2)/e$ for $e\ge5$, and similarly
$\rho_1$ with $G_1,T_1$. Numerically $\rho_0: .09989,.12199,.12694,.13024,\dots\to.146745$;
$\rho_1: .04202,.05112,.05165,\dots\to.0537725$. Best-assignment sums vs $1/6=.16667$:

| $(m,n)$ | (3,3) | (3,4) | (3,5) | (3,6) | (4,4) | (4,5) |
|---|---|---|---|---|---|---|
| $\rho_0+\rho_1$ | .14191 | **.16401** | .16896 | .17226 | .17311 | .17806 |

Losses: at $p>3$ dividing $A$ the $D$-gain is $0$ with no loss (Lemma `lem:F4good`, row
$D$/$A$); at $p=2,3$ the manuscript's loss lemmas assume all positive orders $\ge3$, which
fails for $A=x-y$ of order 1–2 — but those are two fixed primes, so the loss is an absolute
constant (zero-weight bounds), not proportional to $H$. $\mathcal R_D\approx.232$ since
$a=|x-y|/M$ is tiny, $b,c\approx1$ (same as repunit section). Hence, **conditional on the
manuscript's master inequality**, for primitive solutions every exponent pair except
$(3,4)$ (and $(3,3)$, impossible for $x\ne y$ since $R_3$ is injective) gives
$H=O(1/\text{excess})$: excess $.00644$ at $(4,4)$, $.00229$ at $(3,5)$, growing to
$.0221$. That is a finite (though for $(3,5)$ impractically large, $H$ in the hundreds)
search. In particular both-lengths-$\ge4$ is already essentially Theorem `thm:orders`'
"two 4-full terms $\Rightarrow M<2^{57}$" modulo the $A$-not-3-full and $p=2,3$ adjustments.

The two holes are real:

1. **$(3,4)$**: $.16401<1/6$ by $.00266$. The $D$-cover rates as proved cannot close
   $R_3(x)=R_4(y)$ (nor $(3,3)$-type). That case is a fixed curve
   $1+x+x^2=1+y+y^2+y^3$ — elliptic-curve integral points territory, not height-rate
   territory. (Note the known solutions $31=R_5(2)=R_3(5)$, $8191=R_{13}(2)=R_3(90)$ are
   $(3,5)$ and $(3,13)$: inside the covered range, consistent with a bound, not excluded
   by it.)
2. **$\gcd(x,y)>1$**: primitivity fails and the manuscript has no non-primitive version.
   Partial structure: if $p\mid x,y$ then $v_p(N-1)=v_p(x)=v_p(y)=:a$ (unique minimum term
   in $N-1=x+\dots+x^{m-1}$) and $N\equiv1+x\equiv1+y\pmod{p^{2a}}$, so
   $v_p(x-y)\ge2a$; hence $d^2\mid x-y$ for $d=\gcd(x,y)$, so $d<\sqrt{x}$. But common
   primes contribute $\approx m\log d$ to $H$ with **zero** contact gain (the mark
   $-B/C$ is a $p$-adic unit ratio), and $m\log d$ can be up to $\sim H/2$. A
   reduced-fraction variant ($B'=x_1^m$, $C'=d^{\,n-m}y_1^n$ for $x=dx_1$, $y=dy_1$) might
   salvage something, but the $d$-part of $C'$ has order $(n-m)a$, often 1–2, incurring
   the $.235\log d$ exceptional-prime loss — exactly the cost that kills the naive
   repunit-triple attempt $1=x^m-(x-1)N$, where exceptional primes are $\sim\mathrm{rad}(N)$
   and cost $.235(m-1)\log x$ against gain $.022\,m\log x$. **Not in the manuscript;
   would be new work on top of an unverified black box.**

### Family 383 (abc / Vojta / Zilber–Pink)

Catalogue (line 9405): abc over every number field with computable $K_\varepsilon$;
effective Vojta truncated height; Lang/Bombieri–Lang; effective Zilber–Pink for mixed
Shimura varieties. Apply claimed abc to the same triple $(\ast)$: $y^n+(x-y)=x^m$
($x>y$, so $m<n$), $\mathrm{rad}(x^m y^n(x-y))\le xy|x-y|$. If $\gcd(x,y)=1$ the triple is
coprime and abc gives $x^m\le K_\varepsilon\bigl(xy|x-y|\bigr)^{1+\varepsilon}$ with
$y\approx x^{(m-1)/(n-1)}$: exponent RHS $(1+\varepsilon)(2+\frac{m-1}{n-1})<m$ for every
$m\ge3$, $n>m$ except borderline small cases — check $(3,4)$: $2+\tfrac23=2.667<3$ ✓.
So **claimed effective abc would bound even $(3,4)$ in the primitive case**, with an
explicit (presumably astronomical) bound. The obstruction is again $\gcd(x,y)>1$: dividing
by $g=\gcd(y^n,x-y)\mid x-y$ loses a full factor up to $|x-y|<x$, i.e. only
$x^{m-1}\lesssim K_\varepsilon(xy|x-y|)^{1+\varepsilon}$, which fails exactly at $m=3$
(RHS exponent $2+\frac{2}{n-1}>2$). Sharper: $g$'s prime factors divide $d=\gcd(x,y)$ and
$d^2\mid x-y$, but $v_p(g)$ can still be as large as $\min(ma,v_p(x-y))$; no bound
$g\ll x^{1/3-\delta}$ (what $(3,4)$ needs) is available elementarily. Homogeneity check:
$(\ast)$ is not homogeneous and there is no scaling symmetry to exploit; the abc gain comes
entirely from $\mathrm{rad}(x^m)= \mathrm{rad}(x)\le x\ll x^m$, and the third term $x-y$
(size $\sim x$, radical $\sim x$) is precisely what eats the gain at $m=3$ when coprimality
fails. Other triples are worse: $1+(x-1)N=x^m$ has $\mathrm{rad}\le x(x-1)\mathrm{rad}(N)
\approx x^{m+1}$, trivial. Vojta/Zilber–Pink: as catalogued they give finiteness/effective
bounds for points on a **fixed** variety / fixed boundary divisor; Goormaghtigh varies the
exponents, so there is no fixed variety — for fixed $(m,n)$ it's a curve (genus growing in
$m,n$) and Siegel/Faltings-type finiteness is classical, not the issue. No usable
height bound for varying $(m,n)$ is stated in the catalogue abstracts. And all of 383 is
likewise unverified manuscript claim; its Lean link's contents are not locally checkable.

## 4. Formalizability in Mathlib Lean, sprint-scale

The spectral inequality itself: **no**. It sits on $A_{\inf}$/tilt/brackets, $\mathbf C_p$
pivot theory, and (below that) tensor geometry — none in Mathlib (Witt vectors exist;
$A_{\inf}$, tilt, Fontaine $\theta$ as used here do not), and the statement isn't even
fully written down in the TeX we have. Re-proving any of that is a research programme, not
a sprint, and would first require obtaining and auditing the Height manuscript.

Smallest self-contained lemmas with actual content that *are* sprint-feasible:

1. **Conditional reduction** (recommended): formalize $(\ast)$, $d^2\mid x-y$,
   $\gcd(x,y)=1\Rightarrow$ primitivity, the rate table arithmetic
   ($\rho_0(m)+\rho_1(n)>1/6$ except $(3,3),(3,4)$), and prove: *assuming* the master
   inequality with the manuscript's rates/losses as a hypothesis, primitive solutions with
   $(m,n)\ne(3,4)$ have $H$ below an explicit bound. Pure real/integer arithmetic; honest
   about the black box; reusable if the black box is ever verified.
2. **Elementary fragments from the repunit section**: $N_{13}(x)$ is not a cube via the
   $F(x)=x^4+x^3/3+2x^2/9+14x/81+35/243$ sandwich (polynomial inequalities + mod-81 check);
   the log-series bound eq:logs; $E_0\mid x-1$ under 3-fullness. Each is a few hundred
   lines at most and independently true regardless of the manuscripts.
3. Mean-height formula for the $D$-fibre: needs Weil heights on $\mathbf P^1$ over a
   splitting field — Mathlib's height API is thin; not sprint-scale.

## 5. Verdict

Bluntly: **as a proof ingredient today, useless; as a conditional reduction, the most
interesting thing in family 385 for us.** The height inequality is an unverified black box
two manuscripts deep (tensor geometry → spectral height), not stated in full in the Beal
TeX, not Lean-formalized (Lean covers Beal by another route; Nagell–Ljunggren
manuscript-only), and its repunit application proves only "3-full repunit $\Rightarrow$
length $\le11$", which does not touch $R_m(x)=R_n(y)$ directly (exceptional-prime cost
swamps the gain). However, applied to $x^m-y^n=x-y$ instead, the manuscript's own rates
would — *if true* — bound all primitive Goormaghtigh solutions except the fixed curve
$(3,4)$, and claimed effective abc (family 383) would bound even that; both routes break
on $\gcd(x,y)>1$, where $d^2\mid x-y$ is the only elementary handle and it is not enough.
So the honest lab position: do not build on these manuscripts; do record the conditional
reduction (primitive case, $(3,4)$ + gcd case remain) as the precise statement of what
would follow if family 383/385 were ever verified, and spend sprint effort only on the
elementary/conditional fragments in §4.

---

# Round 2 — abc vendoring feasibility, measured (Dr. Sana Iqbal)

Clone audited: `~/workspace/magic-squares/openai-math-lean/lean` (toolchain
`leanprover/lean4:v4.34.1`, Mathlib pinned at commit `d13f23b723b8` in
`lakefile.lean`/`lake-manifest.json`). Submission side:
`~/workspace/open-math-agents/.oma/formal-conjectures` is `v4.33.1` with Mathlib
rev `v4.33.1`. Method: scripted transitive closure over `import`/`public import`
lines, module name → path under `lean/`. No Lean build was run; compile-time
figures below are estimates from size, not measurements.

## 1. Dependency closure of `OAI.NumberTheory.ABC.Main`

`Main.lean` imports `ABC.Basic` (public), `ABC.Rational.ProbesGrouping`,
`ABC.Rational.Reduction`, `ABC.FiniteObstruction` (the brief omitted `Basic`).
Transitive closure within OAI:

| quantity | value |
|---|---|
| OAI modules in closure | **507** |
| lines | **104,499** |
| bytes | **4,127,582 (4.13 MB)** |
| import edges from closure | 1,560 |
| approx. declarations | ~9,858 |
| max import depth | 13 |
| largest file | `Transcendence/Shared/SpectralBooks/Wick.lean`, 962 lines |
| missing/unresolved OAI modules | 0 |

Breakdown by subtree — the ABC tree is a minority of its own closure:

| subtree | files | lines |
|---|---|---|
| `OAI.NumberTheory.ABC` | 239 | 26,978 |
| `OAI.NumberTheory.Transcendence` | 220 | 69,585 |
| `OAI.NumberTheory.ExtendedRiemannHypothesis` (Price) | 45 | 7,182 |
| `OAI.LinearAlgebra` (Determinant.Jacobi, Unitriangular.Basic) | 2 | 528 |
| `OAI.RingTheory.AdditivePolynomial` | 1 | 226 |

So vendoring "abc" means vendoring the Schanuel/tensor-height machinery
(Transcendence, 67% of lines) plus the ERH Price tree. Note the closure uses
239 of the 333 files in the ABC subtree; the rest (incl. all of `ABC/Effective`)
is not needed for the classical statement.

**External dependencies: Mathlib only.** 497 import lines, 277 distinct Mathlib
modules, zero imports from any other package (the lakefile declares ~35
dependencies — TauCeti, iut, heights, etc. — but none is touched by this
closure). No file imports all of Mathlib. This is the one clean axis.

**Restricted-command profile of the closure:** `sorry` 0, `axiom` declarations
0, `native_decide` 0, `unsafe` 0, `@[extern]` 0, `implemented_by` 0,
`initialize` 0, `#print/#check/#eval` 0. Present: `set_option` ×28
(`maxHeartbeats 50000` ×10, `exponentiation.threshold 6000` ×14, `5000`/`1100`
×1 each, `autoImplicit false` ×2), one `syntax` declaration (a `diag_bound`
tactic notation in `Transcendence/Tensor/Diagonal/Bound.lean`), `opaque` ×2
(both with `:=` proofs, i.e. not axioms), `local notation` ×40.

## 2. Module-system and double-quote profile vs the checker

Checker constraints as briefed: one file, Mathlib-only imports, **no
double-quote character**, ~30 min / 7 GB.

- **Module system is pervasive:** 507/507 files start with `module`;
  1,042 `public import` + 518 plain `import` lines; 367 `@[expose] public
  section`, 78 further `public section`, 185 `public theorem/def/...`,
  ~930 `private` declarations. The good news: the submission toolchain
  v4.33.1 already uses the module system (1901/1901 sampled formal-conjectures
  files have `module` headers), so `module`/`public import Mathlib.…` syntax
  itself should parse. The bad news is concatenation semantics: in one file,
  `private` no longer hides anything (896 private decl names, 864 distinct,
  27 names duplicated across files — collisions/ambiguity where namespaces
  coincide), 40 `local notation`s leak past their home file until section end,
  and 1,720 `variable`, 873 `open`, 44 `attribute` commands must all be
  section-balanced in the merged order (topological sort of 507 files, depth
  13). Doable by script + repair loop, but it is a mechanical project with a
  long tail, not a copy-paste.
- **Double quotes: 57 files, 226 characters, 110 lines.** Of those lines, 40
  are `local notation "…"` (string token is mandatory syntax for notation —
  these cannot be respelled; each notation and all its use sites must be
  rewritten or the notation inlined), 15 are panic/throw message strings,
  ~7 are comments/docstrings (trivially deletable), the rest string literals
  in code (incl. the one `syntax … "diag_bound " …` declaration). Every one
  must go. The notation rewrites are the invasive part.
- **Toolchain drift:** v4.34.1 + Mathlib@`d13f23b` → v4.33.1 + Mathlib
  v4.33.1 is one minor Lean version backwards. Module syntax survives (above);
  Mathlib lemma names/signatures between the two pins are unmeasured and will
  produce an unknown number of breakages across 104k lines. Nobody should
  promise this is small without a trial compile of a slice.
- **Time/memory (estimate, not measured):** 104,499 lines / ~9,858 decls in
  **one** file elaborates serially — Lake's 507-way module parallelism is
  lost. Fitting 30 min requires sustaining >58 lines/sec through
  tensor-height proofs that already carry `maxHeartbeats 50000` bumps; if the
  average module costs even 10 s of CPU in their own build, serial time is
  ~85 min. Memory: one environment holding ~9,858 extra declarations on top
  of 277 Mathlib modules (or all of Mathlib if we simplify imports) against a
  7 GB cap is at best tight. My estimate: **over the time budget, likely by a
  factor of several; memory borderline.** This is the decisive constraint,
  ahead of quotes and drift.

## 3. What the abc statement gives: explicit K_ε?

Two different theorems, and they live in different closures:

- `ABC/Main.lean` (the 507-file closure above) proves the classical forms:
  `abc.variants.lt_constant_mul : ∃ K, ∀ a b c, … c < K * rad(abc)^(1+ε)` and
  finiteness of exceptions. **K is existential, not explicit** — no formula,
  no computability claim. For a Goormaghtigh finiteness/conditional argument
  this is the usable form; it gives no bound one could ever check below.
- The explicit version is `ABC/Effective/Main.lean`
  (`explicit_abc_bound`, `computable_optimal_search`), **not** in the Main
  closure (0 Effective modules). Its closure is larger: **567 files,
  116,909 lines, 4.62 MB**, 293 distinct Mathlib modules, 472 double-quote
  characters. `docs/383.md` claims: explicit `c ≤ K_ε rad(abc)^{1+ε}`, least
  K_ε attained below an explicit cutoff, and for rational ε = p/q primitive
  recursive functions listing all maximizing triples and computing `K_ε^q`
  exactly. The comparator file `ComparatorChallenges/EffectiveABC.lean`
  (108 lines, all `sorry` — it is the statement sheet, not the proof) pins
  the constants, matching `ABC/Effective/Statement.lean`:

  η(δ) = δ/(1+2δ);  wittLength = 2^⌈64000/η⌉;  digitCount = 2^(wittLength^50);
  heightThreshold = 2^(digitCount^3);  cutoff(δ) = 3^heightThreshold,
  and the proved multiplier is K_δ = cutoff(δ) itself.

  For the lab's candidate exponents:
  - δ = 1/40: η = 1/42, wittLength = 2^2,688,000 ≈ 10^809,169;
    K = 3^(2^((2^((2^2,688,000)^50))^3)) — a height-5 exponential tower.
  - δ = 1/22: η = 1/24, wittLength = 2^1,536,000 ≈ 10^462,382; same tower
    shape.
  Statement.lean itself warns: "The explicit cutoff is extremely large. Keep
  it symbolic during elaboration." **Verdict on K: computable in principle,
  astronomical beyond any use.** Even the *logarithm* of the threshold
  (heightThreshold, the point where `log_radical_bound` kicks in) is a
  height-4 tower. No finite check below K_{1/40} or K_{1/22} is possible in
  this universe; the explicit constant buys nothing over the existential K
  for Goormaghtigh, where any abc-based finish still needs the below-bound
  cases closed by other means. (Params.lean shows why: s ≥ 10^10,
  k ≥ exp(s^300), X ≥ exp(k^10000), H = X^1000 — the machinery's scales are
  iterated exponentials by design.)

## 4. Verdict

**Vendoring is not feasible under the stated checker constraints.** The
numbers: 507 files / 104,499 lines / 4.13 MB (567 / 116,909 / 4.62 MB if the
explicit-K version is wanted, which §3 shows is worthless to us anyway);
Mathlib-only externally (the sole clean axis); but 226 double-quote characters
including 40 mandatory-string `local notation`s and a `syntax` declaration,
pervasive module/public/private semantics that change meaning under
concatenation, a one-minor-version toolchain + Mathlib pin rollback of
unmeasured breakage, and — decisively — ~10k declarations elaborating serially
in one file against ~30 min / 7 GB, which I estimate overshoots time by a
factor of several. If the checker ever allowed multi-file submissions or a
precompiled dependency, the calculus flips: the closure is sorry/axiom/
native_decide-free and Mathlib-only, so as a *library* it is vendorable
as-is modulo the toolchain pin. Under one-file/30-min/no-quotes, do not
attempt it; spend the effort on the conditional reduction (Round 1 §4) with
abc as a named hypothesis.
