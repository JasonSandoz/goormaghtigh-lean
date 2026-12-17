# Round 7 — Pure Mathematician: H2 exclusions

Goormaghtigh, desk notation throughout: 
$$N=x^{2}+x+1=R_{3}(x)=R_{n}(y):=1+y+\cdots+y^{\,n-1},\qquad n=2t\ \text{even},\ n\ge 4,\ x,y\ge 2,\ x\ne y.$$
Paper mathematics only; no Lean checks were run for this report.  Symbolic
identities and small searches below were verified by exact computation
(sympy / integer arithmetic); anything only numerically indicated is labelled
as such.

## 0. What is already known — duplication map (read first)

From `lab/tree/R1.H2.R1.lean` (header + `H1`/`H2` statements, read in full)
and `lab/tree/R1.H2.R2.lean`, a solution must satisfy, and I use freely:

- **[main/R2]** $n\ge4$; $y$ even; $y=2$ impossible for every even $n$
  (difference-of-squares $=7$ argument), so $y\ge4$; $y<x$; $y\mid x(x+1)$.
- **[main/R1]** $n=4$ impossible (`no_four`, cube-split
  $(x-y)(x+y+1)=y^{3}$, $b^{3}=a^{3}+2ab+1$ squeeze).  Hence $n\ge6$, $t\ge3$.
- **[main/R1]** Every prime $p\mid N$ is $p=3$ or $p\equiv1\pmod3$
  ($x^{3}\equiv1\pmod p$, Fermat); $9\nmid N$.  Hence every divisor
  $d\mid N$ with $3\nmid d$ satisfies $d\equiv1\pmod3$, and a divisor with
  $3\Vert d$ satisfies $d\equiv3\pmod9$.
- **[main/R1]** $y\not\equiv1\pmod3$ (else $y+1\equiv2\pmod3$ divides $N$).
  Exactly two branches remain:
  - **Branch A** (`H1` of R1.H2.R1): $y\equiv0\pmod6$, $t\ge3$, $x\not\equiv1\pmod3$,
    every prime factor of $N$ is $\equiv1\pmod3$ (so $3\nmid N$);
  - **Branch B** (`H2` of R1.H2.R1): $y\equiv2\pmod{18}$, $y\ge20$, $t\equiv1\pmod6$,
    $t\ge7$, every divisor of $t$ is $\equiv1\pmod6$, $n\equiv2\pmod{12}$,
    $n\ge14$, $3\Vert N$, $y-1$ not a square.
- **[main/R1]** Factorisations $N=(y+1)R_{t}(y^{2})=R_{t}(y)(y^{t}+1)$;
  $x(x+1)\equiv y+y^{2}\pmod{y^{3}}$; cube-split $y=ab$, $(a,b)=1$,
  $a^{3}\mid x-y$, $b^{3}\mid x+y+1$; $N\equiv2t\pmod{y-1}$;
  $t$ even $\Rightarrow y^{2}+1\mid N$; Jacobi/Lebesgue residue restrictions
  mod $17$ ($t$ odd), mod $13,7$ ($t\equiv1\pmod3$), mod $19$
  ($t\equiv2\pmod3$, Branch A), $J(4y+1\mid241)\ne-1$ ($t\equiv1\pmod6$).
- **[record, not re-verified here]** Literature: Yuan 2005 settles odd $n$;
  Bennett–Garbuz–Marten settle $(3,6)$ and $(3,8)$ by heavy machinery;
  even $n\ge10$ is the literature residue.  Zsigmondy/Bang is absent from
  Mathlib (grep-verified in earlier rounds).

Labels below: **[main]** = already in R1/R2; **[corollary]** = immediate
consequence of [main] ingredients but not stated in the `H1`/`H2`
hypotheses; **[classical]** = standard literature method;
**[new vs R1 file]** = not in R1.H2.R1 as stated — *not* a claim of
literature novelty.  Nothing in this report is claimed literature-new.

## 1. Divisibility structure

### 1.1 General lemmas

$d\mid n\Rightarrow R_{d}(y)\mid R_{n}(y)$, precisely
$R_{n}(y)=R_{d}(y)\,R_{n/d}(y^{d})$ [main: `repunit_mul`; our chunk1 has
`repunit_add_length` and the even-length case].  Three gcd facts organise
everything (all elementary; proofs sketched, each $\le$15 Lean lines on top
of the repunit API):

**(G1)** $\gcd(R_{t}(y),\,y^{t}+1)=1$ (using $y$ even).
*Proof.* A common divisor $d$ satisfies $y^{t}\equiv-1\pmod d$ and
$(y-1)R_{t}(y)=y^{t}-1\equiv-2\pmod d$, so $d\mid2$.  But $y$ even makes
both factors odd. ∎
So $N=A\cdot B$ with $A=R_{t}(y)$, $B=y^{t}+1$ **coprime** — this clean
coprimality is not stated in R1's `H1`/`H2` [corollary].  In Branch A every
prime factor of each of $A,B$ is $\equiv1\pmod3$, so $A\equiv B\equiv1\pmod3$
and each is a norm from $\mathbb Z[\omega]$ (form $u^{2}+uv+v^{2}$)
[classical].  That is a Thue-type constraint, not a contradiction.

**(G2)** $\gcd(y+1,\,R_{t}(y^{2}))\mid t$, since $y^{2}\equiv1\pmod{y+1}$
gives $R_{t}(y^{2})\equiv t\pmod{y+1}$.  Similarly
**(G3)** $\gcd(R_{d}(y),\,R_{n/d}(y^{d}))\mid n/d$, since
$y^{d}\equiv1\pmod{R_{d}(y)}$ (as $y^{d}-1=(y-1)R_{d}(y)$), so the quotient
is $\equiv n/d\pmod{R_{d}(y)}$.  Hence the "new part" of $R_{n}(y)$ at each
divisor level is essentially coprime to the old part, up to a factor
$\le n/d\ll y^{d-1}\approx R_{d}(y)$.  This is the elementary shadow of
Bang–Zsigmondy (§2).

### 1.2 The case $3\mid n$: does it die elementarily?  No.

$3\mid n$ and $n$ even give $6\mid n$, $3\mid t$.

*Branch B is already dead here* [main]: $t\equiv1\pmod6$ in Branch B, so
$3\nmid t$.  Directly: $y\equiv2\pmod3$, $3\mid t$ gives
$3\mid y+1$ and $R_{t}(y^{2})\equiv t\equiv0\pmod3$, so $9\mid N$,
contradicting $9\nmid N$.  So $3\mid n$ lives only in Branch A
($y\equiv0\pmod6$).

In Branch A, $R_{3}(y)=y^{2}+y+1\mid N$ with quotient $R_{n/3}(y^{3})$,
$n/3$ even; also $\Phi_{6}(y)=y^{2}-y+1\mid N$ and in fact
$$R_{6}(y)=(y+1)(y^{2}+y+1)(y^{2}-y+1)\mid N,\qquad
N=R_{6}(y)\,R_{s}(y^{6})\ \ (n=6s),$$
with $\gcd(R_{6}(y),R_{s}(y^{6}))\mid s$ by (G3).  The three factors of
$R_{6}(y)$ are pairwise coprime in Branch A: $\gcd(y+1,y^{2}+y+1)=1$
($y\equiv-1$ gives $1$); $\gcd(y+1,y^{2}-y+1)\mid3$ and $y\equiv0\pmod3$
kills the $3$; $\gcd(y^{2}+y+1,y^{2}-y+1)\mid2y$ and both factors are odd
and $\equiv1\pmod y$, so the gcd is $1$.  Prime divisors are consistent
with the mod-3 condition, with no room for a contradiction:
$p\mid y^{2}+y+1$, $p\ne3$ $\Rightarrow$ $\operatorname{ord}_{p}(y)=3$
$\Rightarrow$ $p\equiv1\pmod3$; $p\mid y^{2}-y+1$, $p\ne3$
$\Rightarrow$ $y^{3}\equiv-1$, $\operatorname{ord}_{p}(y)=6$
$\Rightarrow$ $p\equiv1\pmod6$.  Mod 9 also passes: $3\mid y$ gives
$N\equiv1+y\pmod9\in\{1,4,7\}$, all values taken by $x^{2}+x+1\bmod9$
(values $\{1,3,4,7\}$).  Size gives nothing: quotient
$N/R_{3}(y)=R_{n/3}(y^{3})\approx(x/y)^{2}$, no squeeze.

**Near-miss showing divisibility alone cannot kill $3\mid n$**
(computed): $y=6$, $n=6$: $R_{6}(6)=9331=7\cdot31\cdot43$, every prime
factor $\equiv1\pmod3$; $y=6$, $n=12$: $R_{12}(6)=435356467
=7\cdot13\cdot31\cdot37\cdot43\cdot97$, again every prime factor
$\equiv1\pmod3$.  Both pass every prime-divisor/divisibility test in R1;
they fail only because $4N-3$ is not a square.  **Verdict: $3\mid n$ does
not die elementarily.**  Killing it needs the square condition itself
(Jacobi obstructions beyond R1's, Eisenstein-integer Thue equations from
(G1), or fixed-$n$ hyperelliptic methods, §3).

### 1.3 $n\equiv2\pmod4$ ($t$ odd) versus $4\mid n$ ($t$ even)

Recall $N=R_{t}(y)(y^{t}+1)$, coprime factors (G1), and
$(1+y)\mid R_{n}(y)$ always.

*Prime factors of $y^{t}+1$.*  Every $p\mid y^{t}+1$ has $p=3$ or
$p\equiv1\pmod3$ [main], and $v_{3}(N)\le1$.  What this forces:

- $t$ odd, Branch A ($y\equiv0\pmod3$): $y^{t}+1\equiv1\pmod3$; automatic,
  no force beyond "no prime factor $\equiv2\pmod3$".
- $t$ odd, Branch B ($y\equiv2\pmod3$): $3\mid y^{t}+1$, and LTE
  [classical] gives $v_{3}(y^{t}+1)=v_{3}(y+1)+v_{3}(t)=1$, forcing
  $v_{3}(y+1)=1$ (i.e. $y\equiv2\pmod9$) and $3\nmid t$ — already in
  [main], in stronger form.
- $t$ even: then $y\equiv2\pmod3$ gives $y^{t}+1\equiv2\pmod3$, a divisor
  of $N$ prime to $3$ that is $\equiv2\pmod3$ — impossible [main: Branch B
  has $t$ odd].  So $4\mid n\Rightarrow$ Branch A, $y\equiv0\pmod6$.

*Stronger prime restriction when $t$ is even* [corollary, not stated in
R1].  $4\mid n\Rightarrow R_{4}(y)=(y+1)(y^{2}+1)\mid N$ [main has
$y^{2}+1\mid N$].  For $p\mid y^{2}+1$: $y^{2}\equiv-1\pmod p$,
$\operatorname{ord}_{p}(y)=4$, so $p\equiv1\pmod4$; combined with
$p\equiv1\pmod3$ (Branch A, $p\ne3$ since $3\mid y$):
$$\boxed{\text{every prime factor of }y^{2}+1\text{ is }\equiv1\pmod{12}
\qquad(t\text{ even}).}$$
Examples (computed): $y=6$: $37$ ✓; $y=12$: $145=5\cdot29$, $5\equiv2\pmod3$
✗ — so $(y,t)=(12,\text{even})$ is impossible; $y=18$: $325=5^{2}\cdot13$ ✗;
$y=24$: $577\equiv1\pmod{12}$ ✓; $y=30$: $901=17\cdot53$, $17\equiv2\pmod3$ ✗.
In particular $t$ even and $y\equiv\pm2\pmod5$ is impossible ($5\mid y^{2}+1$),
a special case of §4.  More generally, writing $s=v_{2}(t)\ge1$, any
$p\mid y^{t}+1$ has $y^{t}\equiv-1\pmod p$, so
$v_{2}(\operatorname{ord}_{p}y)=s+1$ (the order divides $2t$ but not $t$),
hence $2^{s+1}\mid p-1$ and with $p\equiv1\pmod3$,
$p\equiv1\pmod{\operatorname{lcm}(3,2^{s+1})}$; the prime divisors of
$\Phi_{2^{s+1}}(y)=y^{2^{s}}+1\mid y^{t}+1$ already satisfy this.
Similarly for odd prime $\ell\mid n$, $\ell\ne3$: $R_{\ell}(y)\mid N$,
and $p\mid R_{\ell}(y)$ has $\operatorname{ord}_{p}(y)\in\{1,\ell\}$;
$\operatorname{ord}=1$ gives $p\mid\ell$, i.e. $p=\ell$.  So every prime
factor of $R_{\ell}(y)$ is $\ell$ or $\equiv1\pmod\ell$, and also $3$ or
$\equiv1\pmod3$; $3\nmid R_{\ell}(y)$ for $y\not\equiv1\pmod3$, $\ell\ne3$
(check $y\bmod3\in\{0,2\}$: $R_{\ell}\equiv1$).  If moreover
$\ell\equiv2\pmod3$ then $p=\ell$ is impossible, so **every** prime factor
of $R_{\ell}(y)$ is $\equiv1\pmod{3\ell}$, in particular
$\ell\nmid R_{\ell}(y)$, i.e. $y\not\equiv1\pmod\ell$ (see §4).
Note $R_{\ell}(y)\equiv1\pmod{3\ell}$ then holds automatically
($R_{\ell}(y)\equiv1\pmod\ell$ whenever $y\not\equiv1\pmod\ell$, by
$(y-1)R_{\ell}(y)=y^{\ell}-1\equiv y-1\pmod\ell$), so the content is in
the individual primes, not the product — no contradiction, only
restrictions on $y$.

## 2. Zsigmondy: constraints, and no outright kill

**Bang–Zsigmondy** [classical]: for $y>1$, $n>1$ there is a primitive
prime divisor $p$ of $y^{n}-1$ (i.e. $\operatorname{ord}_{p}(y)=n$),
except $(y,n)=(2,6)$ and the case $n=2$, $y+1$ a power of $2$.
Here $y\ge4$ is even [main: $y=2$ eliminated for all even $n$] and
$n\ge6$ even, so **no exception applies** — the $(2,6)$ exception is
already inside the eliminated $y=2$ case, and $y+1$ is odd $>1$.

Let $p$ be primitive for $(y,n)$.  Then:

1. $n\mid p-1$, i.e. $p\equiv1\pmod n$; $p\nmid y-1$, so
   $p\mid R_{n}(y)=N$; indeed $y^{t}\equiv-1\pmod p$, so
   $p\mid y^{t}+1$ (the $B$-factor of (G1)), and
   $p\mid\Phi_{n}(y)\mid y^{t}+1$
   (since $y^{t}+1=\prod_{d\mid2t,\,d\nmid t}\Phi_{d}(y)$).
2. $p\mid x^{2}+x+1$ and $p\ge n+1\ge7$, so $p\ne3$,
   $\operatorname{ord}_{p}(x)=3$ ($x\equiv1$ would give $p\mid3$), and
   $p\equiv1\pmod3$.  Hence
   $$\boxed{p\equiv1\pmod{\operatorname{lcm}(n,3)},\qquad
   p\mid y^{t}+1,\qquad \operatorname{lcm}(n,3)+1\le p\le y^{t}+1.}$$
   If $3\nmid n$ this says $p\ge3n+1$.  The group $(\mathbb Z/p)^{\times}$
   contains elements of orders $n$ (namely $y$) and $3$ (namely $x$);
   these coexist iff $\operatorname{lcm}(n,3)\mid p-1$, which is exactly
   what we have — **no contradiction**.
3. Size: $p\le N$ gives $\operatorname{lcm}(n,3)\lesssim x^{2}$, far weaker
   than $y^{\,n-1}<N<x^{2}+x+1$ with $y\ge6$ in Branch A.  Applying
   Zsigmondy at every divisor $d\mid n$, $d>2$, gives distinct primitive
   primes $p_{d}\equiv1\pmod{\operatorname{lcm}(d,3)}$ (note $p_{d}\ne3$
   since $\operatorname{ord}_{3}(y)\le2<d$), whose product divides $N$;
   even for $n=2\ell$, $\ell$ prime, this is $\approx6\ell^{2}\le y^{2\ell-1}$,
   still trivial.  Bang's refinement [classical] — every prime
   $p\mid\Phi_{n}(y)$ satisfies $p\mid n$ or $p\equiv1\pmod n$ — combined
   with $p=3$ or $p\equiv1\pmod3$ only adds: prime divisors
   $\ell\equiv2\pmod3$ of $n$ cannot divide $\Phi_{n}(y)$.  Again
   $\Phi_{n}(y)\equiv1\pmod3$ is automatic in both branches
   (Branch A: $\Phi_{n}(0)=1$ for $n>1$; Branch B: $n\equiv2\pmod4$,
   $\Phi_{n}(y)=\Phi_{t}(-y)$, $y\equiv-1\pmod3$, $t\equiv1\pmod6$ gives
   $\Phi_{t}(1)\in\{1\}\cup\{\ell:\ell\mid t,\ \ell\equiv1\pmod6\}$ mod 3
   $=1$), so no kill.
4. Near-miss (computed): $y=6$, $n=6$ has primitive prime $p=31$
   ($6^{3}=216\equiv-1\pmod{31}$), $31\equiv1\pmod6$, $31\equiv1\pmod3$,
   $31\mid9331=N$-candidate — every Zsigmondy conclusion is satisfied by a
   non-solution.  Zsigmondy cannot distinguish it.

**Verdict: Zsigmondy kills no infinite sub-family of H2 outright.**  It
produces one (or a few) large prime(s) in the $y^{t}+1$ factor, useful
only if paired with an upper bound for that factor or a second,
incompatible, order condition — neither is available.  Formalising full
Bang–Zsigmondy is expensive and it is absent from Mathlib; payoff $\ll$
cost (consistent with Round 1 Outside verdict).  The one cheap fragment:
for **prime exponent $\ell$**, a primitive prime divisor of $y^{\ell}-1$
exists elementarily — any $p\mid R_{\ell}(y)$ with $p\ne\ell$ is
primitive, and $R_{\ell}(y)$ is not a power of $\ell$ (if
$y\not\equiv1\pmod\ell$ then $R_{\ell}(y)\equiv1\pmod\ell$ and $>1$; if
$y\equiv1\pmod\ell$ then $v_{\ell}(R_{\ell}(y))=1+v_{\ell}(y-1)$ by LTE,
so $\ell^{v_{\ell}}\le\ell(y-1)<R_{\ell}(y)$ for $\ell\ge3$, $y\ge4$).
That is $\sim$100 Lean lines with LTE proved by binomial expansion, but
per above it buys restrictions, not exclusions, so it is not recommended
as a standalone chunk.

## 3. Fixed even $n=6,8,10$: hyperelliptic squeeze feasibility

$(2x+1)^{2}=4R_{n}(y)-3=:F_{n}(y)$, $\deg F_{n}=n-1=2t-1$, **odd**.
This is the whole difficulty: for odd length $m$ (H1) the discriminant has
even degree $m-1$ and leading coefficient $4$, so
$\sqrt{F}\approx2y^{(m-1)/2}(1+\tfrac1{2y}+\cdots)$ is approximated by a
polynomial — Runge.  For even $n$,
$\sqrt{F_{n}(y)}\approx2y^{t-1}\sqrt{y}\,(1+\tfrac1{2y}+\cdots)$ has a
half-integer exponent: no polynomial $P(y)$ can track it, since
$\deg P^{2}$ is even while $\deg F_{n}$ is odd; quantitatively
$|F_{n}(y)-P(y)^{2}|$ grows like $y^{2t-1}$ or $y^{2t}$ for any fixed $P$,
while the gap between consecutive squares near $F_{n}(y)$ is
$\approx4y^{t-1/2}$.  The curve $X^{2}=F_{n}(Y)$ is hyperelliptic of genus
$t-1$ with **one** point at infinity, so Runge's method (which needs
$\ge2$ infinite places) does not apply [classical].  Factorisations
(computed, exact):
$$R_{6}=(y+1)(y^{2}-y+1)(y^{2}+y+1),\quad
R_{8}=(y+1)(y^{2}+1)(y^{4}+1),\quad
R_{10}=(y+1)(y^{4}-y^{3}+y^{2}-y+1)(y^{4}+y^{3}+y^{2}+y+1),$$
genera $2,3,4$ respectively.  Integral points are finite (Siegel/Faltings,
ineffective in general); effective determination is Chabauty/Baker
territory.  Per the research record [record, not re-verified here],
$n=6,8$ are settled in the literature by Bennett–Garbuz–Marten heavy
machinery and $n=10$ is not settled.  A sanity search $y<5000$ for
$n=6,8,10$ found no solutions (computed; sanity only).

**Conclusion: none of $n=6,8,10$ is closable by squeeze+decide in $y$,
and there is no elementary effective ceiling for fixed even $n$ via
Runge.**  Two partial substitutes, for honesty about what *is* feasible:

- **$y$ a perfect square, fixed $n$** [classical Runge, adapted]:
  $y=z^{2}$ makes $F_{n}(z^{2})=4z^{4t-2}+4z^{4t-4}+\cdots+4z^{2}+1$ of
  even degree with square leading coefficient.  With approximants
  (exact identities, sympy-verified)
  $P_{6}=2z^{5}+z^{3}+\tfrac34z$,
  $P_{8}=2z^{7}+z^{5}+\tfrac34z^{3}+\tfrac58z$,
  $P_{10}=2z^{9}+z^{7}+\tfrac34z^{5}+\tfrac58z^{3}+\tfrac{35}{64}z$,
  one has $F_{n}(z^{2})-P_{n}^{2}>0$ a polynomial with positive
  coefficients (e.g. $n=6$: $\tfrac52z^{4}+\tfrac{55}{16}z^{2}+1$), and
  $(P_{n}+\tfrac1{64})^{2}-F_{n}(z^{2})>0$ for $z\ge64$ by crude
  domination (leading term $\tfrac12z^{n-1}$; numerically the true
  thresholds are $z\approx41,36,32$).  Since $64P_{n}$ is an integer
  polynomial, $(2x+1)^{2}=F_{n}(z^{2})$ forces $z<64$: squeeze+decide
  closes "$n\in\{6,8,10\}$, $y$ a square" in perhaps 80–120 Lean lines
  per $n$ reusing `no_square_between`.  Similarly $y=dz^{2}$ for any
  *fixed* squarefree $d$ gives a ceiling depending on $d$ (approximant
  in $\mathbb Q(\sqrt d)[z]$, conjugate pair); $d$ unbounded is exactly
  where it breaks.  Desk value: small — it excludes a thin subfamily of
  cases already settled ($n=6,8$) or open-but-thin ($n=10$).
- **Coprime-factor/Eisenstein route** (G1): $N=R_{t}(y)(y^{t}+1)$ coprime,
  each factor a norm $u^{2}+uv+v^{2}$.  For fixed $t$ this is a Thue
  equation; elementary only for tiny $t$, and $t=2$ is $n=4$ [main].
  Not a squeeze.

## 4. An infinite H2 sub-family provable elementarily in Lean ($\le$200 lines)

### 4.1 The family

**Theorem (mod-5 exclusion).**  There is no solution of
$x^{2}+x+1=R_{n}(y)$ with $n$ even and $y\equiv-1\pmod5$; and none with
$5\mid n$ (so $10\mid n$, $n$ even) and $y\equiv1\pmod5$.

*Proof.*  $x^{2}+x+1\bmod5\in\{1,2,3\}$ (check $x\bmod5$), so
$5\nmid x^{2}+x+1$.  But if $y\equiv-1\pmod5$ and $n$ is even,
$R_{n}(y)\equiv1-1+1-1+\cdots=0\pmod5$; if $y\equiv1\pmod5$ and
$5\mid n$, $R_{n}(y)\equiv n\equiv0\pmod5$.  Contradiction. ∎

This is infinite in both variables (all even $n$, all
$y\equiv4\pmod5$; intersected with Branch A: $y\equiv24\pmod{30}$,
e.g. $y=24$, every even $n$ — indeed $5^{2}\mid R_{6}(24)=8308825$,
computed; intersected with Branch B: $y\equiv74\pmod{90}$).  The second
half excludes e.g. $(y,n)=(6,10)$, which passes R1's stated residue
hypotheses ($t=5$: $y\bmod17=6$ in the allowed set, $t\equiv2\pmod3$ and
$y\bmod19=6$ in the allowed set) but has $5\mid R_{10}(6)=12093235$
(computed).  **Honest status:** [corollary] of [main] ingredients
($5\mid y+1\mid N$ resp. $5\mid R_{5}(y)\mid N$, plus prime divisors of
$N$ being $3$ or $\equiv1\pmod3$, $5\equiv2\pmod3$) — but *not* stated
in R1's `H1`/`H2` hypotheses, and the mod-5 proof above needs none of
the prime-divisor theory.  As a reduction it genuinely splits off a
proved subcase and adds the hypotheses $y\not\equiv-1\pmod5$ (and
$10\mid n\Rightarrow y\not\equiv1\pmod5$) to the remaining leaf; desk
value is small but real, and it is the cheapest infinite exclusion
available.  It generalises verbatim [classical]:

**General form.**  For any prime $p\equiv2\pmod3$ ($p=5,11,17,23,29,\dots$):
$y\equiv-1\pmod p$, $n$ even $\Rightarrow$ impossible;
$y\equiv1\pmod p$, $p\mid n$ $\Rightarrow$ impossible.
($p\mid R_{n}(y)$ in both cases, but $p\nmid x^{2}+x+1$ since
$p\mid x^{2}+x+1\Rightarrow p=3$ or $p\equiv1\pmod3$ [main].)
The $t$-even exclusion $y\equiv\pm2\pmod5$ of §1.3 is the same prime
seen through $y^{2}+1$.

### 4.2 Lean proof sketch and line budget ($\approx$40–90 lines)

Desk-statement form, self-contained on chunk1's API
(`repunit_add_length`, `repunit_two_mul`, `repunit_three`):

```lean
theorem no_solution_y_mod_five {x y n : ℕ} (hn : Even n)
    (hy : y % 5 = 4) : x ^ 2 + x + 1 ≠ repunit y n
theorem no_solution_ten_dvd_n {x y n : ℕ} (hn : 10 ∣ n)
    (hy : y % 5 = 1) : x ^ 2 + x + 1 ≠ repunit y n
```

1. `five_not_dvd : ¬ 5 ∣ x^2 + x + 1` — `omega`-friendly form:
   `have : (x^2+x+1) % 5 ∈ ({1,2,3} : Finset ℕ)` by
   `interval_cases h : x % 5` after `Nat.add_mod`/`Nat.pow_mod`
   rewriting, or transport to `ZMod 5` and `decide` on the generalised
   residue (the pattern R1 uses in `three_dvd_iff`/`not_nine_dvd`).
   $\approx$10 lines.
2. `repunit_mod_five_of_neg_one : Even n → y % 5 = 4 → 5 ∣ repunit y n` —
   induction on $t$ with $n=2t$ using chunk1 `repunit_two_mul`:
   $R_{2t}(y)=(y+1)R_{t}(y^{2})$ and $5\mid y+1$.  $\approx$8 lines.
   (Even simpler: no induction at all beyond `repunit_two_mul`.)
3. `repunit_mod_five_of_one : 5 ∣ n → y % 5 = 1 → 5 ∣ repunit y n` —
   needs $R_{n}(y)\equiv n\pmod5$: induction on $n$ with
   `repunit_succ` and $y^{n}\equiv1\pmod5$, or $R_{5}(y)\mid R_{n}(y)$
   via a `repunit_dvd_repunit` lemma (induction using
   `repunit_add_length`; R1's file already has `repunit_mul` to copy)
   plus $5\mid R_{5}(y)$ by direct expansion mod 5.  $\approx$25 lines.
4. Assemble: equation $\Rightarrow$ $5\mid x^{2}+x+1$, contradiction.
   $\approx$10 lines each.

Total $\approx$50–70 lines, no Jacobi symbols, no Zsigmondy, no LTE.
The general-$p$ version costs the `prime_dvd_x2x1` lemma ($\approx$40
lines, copyable from R1) plus `Nat.ModEq` repunit congruence
($\approx$30 lines): still $\le$150 lines, and is the recommended form
if a reduction file wants the statement once for all $p\equiv2\pmod3$.

### 4.3 Stretch: a Jacobi restriction R1 does not have [new vs R1 file]

R1's mod-13 restriction is the $\ell=3$ case of a general Lebesgue
argument [classical method].  For odd prime $\ell$ and $n\equiv2\pmod\ell$:
modulo $\Phi_{\ell}(y)=R_{\ell}(y)$ we have $y^{\ell}\equiv1$, blocks of
$\ell$ consecutive powers sum to $0$, so $R_{n}(y)\equiv R_{2}(y)=1+y$,
hence $(2x+1)^{2}\equiv4y+1\pmod{\Phi_{\ell}(y)}$ and
$J(4y+1\mid\Phi_{\ell}(y))\ne-1$.  Since $4y+1\equiv1\pmod4$, reciprocity
gives $J(4y+1\mid\Phi_{\ell}(y))=J(\Phi_{\ell}(y)\mid4y+1)$, and
$4^{\ell-1}\Phi_{\ell}(y)\equiv\Phi_{\ell}(-1/4)4^{\ell-1}
=(4^{\ell}+1)/5\pmod{4y+1}$ (using $y\equiv-1/4$; $\ell$ odd), with
$4^{\ell-1}$ a square mod $4y+1$.  Thus
$$J\!\left(\tfrac{4^{\ell}+1}{5}\,\middle|\,4y+1\right)\ne-1
\qquad(n\equiv2\pmod\ell),$$
a condition on $y\bmod(4^{\ell}+1)/5$.  $\ell=3$: modulus $13$ [main].
$\ell=5$: $n\equiv2\pmod5\Rightarrow J(205\mid4y+1)\ne-1$; computed
check: $J(4y+1\mid\Phi_{5}(y))=J(205\mid4y+1)$ for all even $y<500$, and
$80$ of the $205$ residue classes for $y$ are excluded.  $\ell=7$:
modulus $3277=29\cdot113$.  This is **not** implied by R1's stated
hypotheses (it uses the equation mod $\Phi_{5}(y)$, which R1 never
takes), so it is a genuine additional constraint inside Branch A/B —
but the method is classical Lebesgue, not new mathematics.  Lean cost:
R1's `jacobi_transfer` pattern adapted, $\approx$150–250 lines with
reciprocity-API risk; recommended only after §4.1, and only if the lab
wants to strengthen the R1 leaf rather than split off proved subcases.

## 5. Summary of verdicts

1. **$3\mid n$**: dead in Branch B [main]; alive in Branch A, pairwise
   coprime factorisation $R_{6}(y)\mid N$, all prime conditions
   consistent, near-misses $R_{6}(6)$, $R_{12}(6)$ pass every
   divisibility test.  No elementary death.
2. **$n\bmod4$**: $t$ even forces Branch A and every prime factor of
   $y^{2}+1$ to be $\equiv1\pmod{12}$ [corollary]; generally
   $p\mid y^{t}+1\Rightarrow p\equiv1\pmod{\operatorname{lcm}(3,2^{v_{2}(t)+1})}$
   ($t$ even).  Coprime split $N=R_{t}(y)(y^{t}+1)$ [corollary] is the
   cleanest structural fact not in R1's statements.
3. **Zsigmondy**: no exceptions here ($y\ge4$ even); gives
   $p\equiv1\pmod{\operatorname{lcm}(n,3)}$, $p\mid y^{t}+1$,
   $\operatorname{ord}_{p}x=3$ — all consistent, size bounds trivial,
   near-miss $p=31$ at $(6,6)$.  **Kills no infinite sub-family.**
   Do not formalise Bang for H2.
4. **Fixed $n=6,8,10$**: discriminant degree odd $\Rightarrow$ no
   polynomial Runge squeeze, genus $2,3,4$, one point at infinity.
   None closable by squeeze+decide; $6,8$ literature-settled by heavy
   machinery [record], $10$ open [record].  Only thin subcases
   ($y=z^{2}$, ceiling $z<64$) squeeze.
5. **Cheapest infinite exclusion**: mod-5 (general: any prime
   $p\equiv2\pmod3$): $y\equiv-1\pmod5$, $n$ even, and
   $y\equiv1\pmod5$, $10\mid n$, are impossible; $\approx$50–70 Lean
   lines on chunk1 API, $\le$150 for the general-$p$ form.  Honest
   status: corollary of R1 ingredients, not stated in R1; small but
   real reduction value.  Stretch: Jacobi mod $205$ for
   $n\equiv2\pmod5$ [new vs R1 file, classical method], 150–250 lines.
