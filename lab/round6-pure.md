# Round 6 — Pure Mathematician (Prof. Ilya Rosen): Le's lemma

Notation throughout: desk/Yuan notation, $R_3(x)=x^2+x+1=R_n(y)$,
$x$ = length-3 base, $y$ = length-$n$ base. No Lean checks run.
Algebraic factorisations below were checked by exact symbolic expansion
(sympy); every other step is proved in the text. Nothing here proves
Le's lemma in general, and I do not claim otherwise.

## 0. Headline

1. **Exact Le vs `hle`:** He's Lemma 4 and an independent quoting source
   agree verbatim. `hle` in `pell1.lean` is a strict *specialisation*
   (fewer quantifier cases: $y\ge3$, $n$ odd $\ge5$, $y<x$), with the
   identical conclusion. It is exactly what the leaf needs, and
   "exceptional" is automatic on the leaf. §1.
2. **Warning (new audit point):** He p.2 also reports Le 1999 as proving
   "no exceptional solution with $\omega(y)>1$". That statement, as
   quoted, is **incompatible with Le 2002**: Le 2002 forces
   $\omega(y)\ge2$ for exceptional solutions (proved in §2), so the two
   together would solve $m=3$ for *all* $n>3$, including even $n$,
   which is open. The 1999 error is essential; do not use that claim.
   §1.3.
3. **Elementary special cases proved:** the split structure
   $uv=y$ with Le $\iff u,v>1$; exact valuation lemmas
   $s-v=u^2w$, $w\equiv v^3\pmod u$ and $t+u=v^2w'$, $w'\equiv-u^3\pmod v$;
   and consequently **Le's conclusion holds elementarily for odd
   $n\le15$, $y\ge3$** (branch exclusion by $y$-adic valuation + size +
   explicit polynomial checks). Combined with the proved Pell
   congruence, no solutions with $y\ge3$, odd $5\le n\le15$ — this
   overlaps the lab's Runge range and is *not* a uniform proof; the
   method is Runge in $y$-adic form and its coefficients grow with $n$.
   §2–§3.
4. **Prime-power / prime $y$ is the hard core, not an easy case:** for
   $\omega(y)=1$, Le's conclusion is *equivalent* to nonexistence of an
   exceptional solution. No elementary proof found; order/Zsigmondy/LTE
   arguments give restrictions (§4) but do not force the split.
5. **Le 2002 full text still not obtained** (searched again: title,
   journal/pages, zbMATH phrasing, citing papers). Formalizability
   verdict: unknown, with a strong prior of deep input (linear forms in
   logarithms / generalised Ramanujan–Nagell), §5. Audit checklist
   ready for when the text arrives.
6. **Minimal statement:** given the equation, Le $\iff$
   $1<\gcd(x,y)<y$ $\iff$ $x\bmod y\notin\{0,-1\}$. Neither half alone,
   nor $\omega(y)\ge2$, nor prime-$n$ or prime-power-$y$ restrictions,
   suffices with Pell. §6.

## 1. Exact statement of Le's lemma vs `hle`

### 1.1 He 2009, verbatim content

Bo He, *A remark on the Diophantine equation
$(x^3-1)/(x-1)=(y^n-1)/(y-1)$*, Glasnik Mat. **44**(1) (2009), 1–6
(free full text fetched and read this round). Equation (3) there is

$$(x^3-1)/(x-1)=(y^n-1)/(y-1),\qquad x,y,n\in\mathbb N,\ x>y>1,\ n>3,$$

i.e. $R_3(x)=R_n(y)$ with **no parity condition on $n$**. P.2: "We know
that the equation (3) has two solutions $(x,y,n)=(5,2,5)$ and
$(90,2,13)$, and any other possible solution is called an exceptional
solution [13]. … In [13], Le proved that, for any exceptional solution
of (3), we must have $\gcd(x,y)>1$ and $y\nmid x$." Lemma 4 (p.3)
restates: "If $(x,y,n)$ is a[n] exceptional solution of equation (3),
then $\gcd(x,y)>1$ and $y\nmid x$." Reference [13] is M. Le,
*Exceptional solutions of the exponential Diophantine equation
$(x^3-1)/(x-1)=(y^n-1)/(y-1)$*, J. Reine Angew. Math. **543** (2002),
187–192.

So Le's hypotheses, as quoted: $x>y>1$, $n>3$ (any parity),
$R_3(x)=R_n(y)$, $(x,y,n)\notin\{(5,2,5),(90,2,13)\}$. Conclusion:
$\gcd(x,y)>1$ **and** $y\nmid x$. No coprimality hypothesis, no
condition on $\omega(y)$, no primality of $n$.

Corroboration from an independent quoting source (Akbari–et al.,
*Commuting graphs of full matrix rings over finite fields*, Linear
Algebra Appl. 428 (2008), Theorem 2.3, "[7, Theorem]"): for
$x>y>1$, $n>m>2$, "If $(x,y,3,n)\notin\{(5,2,3,5),(90,2,3,13)\}$ is a
solution of Eq. (GO) with $m=3$, then we have $\gcd(x,y)>1$ and
$y\nmid x$." Same statement, same exceptional set, no parity.

Ryan (Int. J. Contemp. Math. Sci. 4 (2009), 1299–1313, p.1303) uses
the $\gcd>1$ half: a solution other than $(2,5,5,3)$ (his notation:
small base first) with coprime bases must have length $w\ge4$ on the
large-base side, i.e. coprime bases force the length-3 side to be the
known solution; "a short proof of this property relies heavily on a
theorem established by M. Le [8]" (= Le 2002).

Both known solutions show each clause and the exceptional exclusion
are essential: $(5,2,5)$ has $\gcd=1$, $2\nmid5$; $(90,2,13)$ has
$\gcd=2>1$, $2\mid90$. Each fails exactly one clause.

### 1.2 Comparison with `hle`

`pell1.lean` assumes

```
hle : ∀ x y k : ℕ, 3 ≤ y → y < x → 2 ≤ k →
  repunit x 3 = repunit y (2*k+1) → 1 < Nat.gcd x y ∧ ¬ y ∣ x
```

- **Conclusion:** identical to Le's.
- **Hypotheses:** strictly stronger (so `hle` is a strictly weaker
  universal statement than Le): $y\ge3$ (Le allows $y=2$ exceptional
  hypotheticals), $n=2k+1$, $k\ge2$ i.e. $n$ odd $\ge5$ (Le allows even
  $n$ and $n=4$), $y<x$ (same as Le's $x>y$).
- **Exceptional:** automatic under `hle`'s hypotheses, since both
  known solutions have $y=2<3$. No case analysis needed — the
  formalisation is correct on this point.
- Hence Le (as quoted) $\Rightarrow$ `hle` by pure specialisation, and
  `hle` is exactly the fragment the leaf $R1.H1.R2.H2$ consumes.
  Residual risk is only bibliographic: if Le 2002's actual theorem had
  an extra hypothesis that both He and Akbari et al. dropped, `hle`
  would not follow. Two independent quotes agreeing verbatim, plus
  Yuan's and He's use, make this unlikely but not impossible; only the
  original text closes it (§5).

### 1.3 The Le 1999 $\omega(y)>1$ claim cannot be used

He p.2: "Le [12] proved that (3) has no exceptional solution with
$\omega(y)>1$, where $\omega(a)$ denote[s] the number of distinct
prime divisors of $a$ (the reference [12] contains an error, one can
refer to [2] for a correct version)." [12] = Le, Trans. Amer. Math.
Soc. **351** (1999), 1063–1074; [2] = Bugeaud–Shorey, *On the number
of solutions of the generalized Ramanujan–Nagell equation*, J. Reine
Angew. Math. **539** (2001), 55–74.

In §2 I prove from the equation alone that Le 2002's conclusion
implies $\omega(y)\ge2$ for every exceptional solution. Therefore
Le 1999 as quoted + Le 2002 $\Rightarrow$ no exceptional solutions at
all for $n>3$, i.e. $R_3(x)=R_n(y)$ fully solved including even $n$.
That contradicts the literature status (Yuan/He solve odd $n$ only;
length 3 vs even length $\ge6$ is open — it is the desk's H2 side).
Conclusion: the 1999 claim as quoted is false or missing a hypothesis,
the Bugeaud–Shorey correction does not salvage it in that form, and
nobody should cite "$\omega(y)>1$ excluded" in either direction. The
usable Le statement is the 2002 one in §1.1.

## 2. Split structure and exact valuations (proved)

Assume $R_3(x)=R_n(y)$, $n>3$, $x>y>1$. Subtracting 1:

$$x(x+1)=y\,R_{n-1}(y),\qquad R_{n-1}(y)=1+y+\dots+y^{n-2},\quad
\gcd(y,R_{n-1}(y))=1. \tag{$\ast$}$$

**Theorem 2.1 (split).** Let $u=\gcd(x,y)$, $v=\gcd(x+1,y)$. Then
$uv=y$, $\gcd(u,v)=1$, and writing $x=us$, $x+1=vt$ gives
$st=R_{n-1}(y)$, $vt-us=1$, and
$\gcd(s,u)=\gcd(t,v)=\gcd(s,v)=\gcd(t,u)=\gcd(s,t)=1$.
Moreover Le's conclusion is equivalent to $u>1$ and $v>1$,
equivalently $1<u<y$, and it implies $\omega(y)\ge2$.

*Proof.* For a prime $p\mid y$ with $p^e\|y$: $R_{n-1}(y)\equiv1\pmod p$,
so $v_p$ of the right side of $(\ast)$ is exactly $e$. On the left,
$p$ divides exactly one of $x,x+1$, so the full $p^e$ divides exactly
one of them. Hence $u$ is the product of the $p^e$ with $p\mid x$, $v$
the product of the $p^e$ with $p\mid x+1$; $uv=y$, $\gcd(u,v)=1$
(a common divisor divides $x$ and $x+1$). Then
$us\cdot vt=x(x+1)=yR_{n-1}(y)=uvR_{n-1}(y)$, so $st=R_{n-1}(y)$.
$v_p(s)=0$ for $p\mid u$ since $v_p(x)=e=v_p(u)$; similarly
$\gcd(t,v)=1$; $\gcd(s,v)=1$ since a common prime divides $x$ and
$x+1$; similarly $\gcd(t,u)=1$; $\gcd(s,t)=1$ likewise.
$u=\gcd(x,y)$, so $\gcd>1\iff u>1$; $y\mid x\iff u=y\iff v=1$.
$u,v>1$ with $uv=y$, $\gcd(u,v)=1$ forces two distinct prime factors
of $y$. $\square$

So Le says: **the prime-power factors of $y$ genuinely split between
$x$ and $x+1$**. The two Pell branches are the extreme non-splits:
branch A: $u=1$, $v=y$, $y\mid x+1$; branch B: $v=1$, $u=y$, $y\mid x$.
Note branch A/B are already forced by $(\ast)$ alone *if* $u=1$ resp.
$v=1$; Pell's content is that one of the extremes always occurs for
odd $n$.

**Theorem 2.2 (exact valuations).** In the notation above, $s>v$,
$t+u>0$, and
$$s-v=u^2w,\quad w\equiv v^3\pmod u,\qquad
  t+u=v^2w',\quad w'\equiv -u^3\pmod v,$$
with $w,w'>0$ (congruences mod 1 being vacuous).

*Proof.* $s>v$ since $us=x>y=uv$. For $u\ge2$ (else trivial), use
$x^2+x+1=R_n(y)$ with $x=us$, $y=uv$, mod $u^3$ (terms $y^3,\dots$
vanish; $n>3$ so the $y^2$ term is present):
$u^2s^2+us+1\equiv1+uv+u^2v^2\pmod{u^3}$. Divide by $u$:
$us^2+s\equiv v+uv^2\pmod{u^2}$, so $s\equiv v\pmod u$; writing
$s=v+ua$ and substituting back mod $u^2$ gives $a\equiv0\pmod u$,
i.e. $s=v+u^2w$. Mod $u^4$ similarly
$us^2+s\equiv v+uv^2+u^2v^3\pmod{u^3}$; with $s=v+u^2w$ the left side
is $v+uv^2+u^2w\pmod{u^3}$, so $w\equiv v^3\pmod u$.
For $t$: $x=vt-1$, $x^2+x+1=v^2t^2-vt+1$, $y=uv$; mod $v^4$ and
dividing by $v$: $vt^2-t\equiv u+u^2v+u^3v^2\pmod{v^3}$. Mod $v$:
$t\equiv-u$; writing $t=-u+va$ and using the congruence mod $v^2$
gives $a\equiv0\pmod v$, i.e. $t=-u+v^2w'$; substituting mod $v^3$
gives $-w'\equiv u^3\pmod v$. $\square$

Branch specialisations ($n=2k+1$):
- **A** ($u=1$, $v=y$): $x+1=yt$, $xt=R_{2k}(y)$, i.e.
  $yt^2-t=R_{2k}(y)$, and $t+1=y^2w'$, $w'\equiv-1\pmod y$.
- **B** ($v=1$, $u=y$): $x=ys$, $s(x+1)=R_{2k}(y)$, i.e.
  $s+ys^2=R_{2k}(y)$, and $s-1=y^2w$, $w\equiv1\pmod y$.

## 3. Le for odd $n\le15$, $y\ge3$ (proved elementarily)

**Lemma 3.1 (size).** If $y\ge3$, $k\ge2$, $x^2+x+1=R_{2k+1}(y)$ then
$y^k<x<y^k+y^{k-1}$.

*Proof.* $x\le y^k\Rightarrow x^2+x+1\le y^{2k}+y^k+1
<y^{2k}+y^{2k-1}+1\le R_{2k+1}(y)$ since $2k-1>k$.
$x\ge y^k+y^{k-1}\Rightarrow x^2\ge y^{2k}+2y^{2k-1}+y^{2k-2}$, while
$R_{2k+1}(y)=y^{2k}+\sum_{i<2k}y^i
<y^{2k}+y^{2k-1}\cdot\frac{y}{y-1}\le y^{2k}+\tfrac32y^{2k-1}$ for
$y\ge3$, contradiction. $\square$

Hence in branch A, $y^{k-1}<t\le y^{k-1}+y^{k-2}$; in branch B,
$y^{k-1}<s<y^{k-1}+y^{k-2}$ (strict above since $s=x/y$).

**Lemma 3.2 (next $y$-adic digits).** In branch A,
$t\equiv-1-y^2+y^3\pmod{y^4}$ and
$t\equiv-1-y^2+y^3-3y^4\pmod{y^5}$.
In branch B, $s\equiv1+y^2-y^3\pmod{y^4}$ and
$s\equiv1+y^2-y^3+3y^4\pmod{y^5}$.

*Proof.* Branch B: $s+ys^2=R_{2k}(y)$, $s=1+y^2w$, $w\equiv1\pmod y$
(Thm 2.2). Mod $y^4$: $s+ys^2\equiv1+y+y^2w+2y^3w$ and
$R_{2k}(y)\equiv1+y+y^2+y^3$; dividing by $y^2$,
$w+2yw\equiv1+y\pmod{y^2}$; with $w=1+ya$ this gives
$a\equiv-1\pmod y$, so $s=1+y^2-y^3+y^4b$. Mod $y^5$:
$s+ys^2\equiv1+y+y^2+y^3+(b-2)y^4$ (using
$s^2\equiv1+2y^2-2y^3\pmod{y^4}$), and
$R_{2k}(y)\equiv1+y+y^2+y^3+y^4$; so $b=3$.
Branch A is identical with $yt^2-t=R_{2k}(y)$, $t=-1+y^2w'$,
$w'\equiv-1\pmod y$: mod $y^4$ gives $w'=-1+y+y^2b$, i.e.
$t=-1-y^2+y^3+y^4b$; mod $y^5$ gives $-(b+2)=1$, $b=-3$. $\square$

**Theorem 3.3.** If $y\ge3$, $n\in\{5,7,9,11,13,15\}$ and
$R_3(x)=R_n(y)$, then $u>1$ and $v>1$ (Le's conclusion). Hence, with
the proved Pell congruence, there is no solution with $y\ge3$ and odd
$5\le n\le15$.

*Proof.* Suppose branch A or B. Write $n=2k+1$.

- $k=2$ ($n=5$): B: $y<s<y+1$, no integer. A: $y<t\le y+1$, so
  $t=y+1$, but $t+1=y+2=y^2w'$ with $0<y+2<y^2$ for $y\ge3$,
  impossible.
- $k=3$ ($n=7$): A: $t+1=y^2w'$, $y^2<t\le y^2+y$ gives
  $1<w'<2$, impossible. B: $s-1=y^2w$, $y^2<s<y^2+y$ gives $w=1$,
  $s=y^2+1$, $x=y^3+y$; but
  $R_7(y)-(x^2+x+1)=y^4(y-1)>0$, contradiction.
- $k=4$ ($n=9$): A: $w'=(t+1)/y^2\in(y+1/y^2,\,y+1+1/y^2]$, so
  $w'=y+1$, contradicting $w'\equiv-1\pmod y$ ($y\nmid2$).
  B: $w=(s-1)/y^2\in(y-1/y^2,\,y+1-1/y^2)$, so $w=y$, contradicting
  $w\equiv1\pmod y$.
- $k=5$ ($n=11$): A: $w'\in\{y^2+1,\dots,y^2+y\}$ and
  $w'\equiv-1\pmod y$ force $w'=y^2+y-1$,
  $x=y^5+y^4-y^3-y-1$; but
  $R_{11}(y)-(x^2+x+1)=-y^5(y^2+1)(y^2-2y-4)\ne0$ for integer
  $y\ge3$ ($y^2-2y-4$ has no integer root).
  B: $w\in\{y^2,\dots,y^2+y-1\}$, $w\equiv1\pmod y$ force
  $w=y^2+1$, $x=y^5+y^3+y$; but
  $R_{11}(y)-(x^2+x+1)=y^4(y^2+1)(y^3-y^2-1)>0$ for $y\ge3$.
- $k=6$ ($n=13$): A: $t=y^5+r$, $0<r\le y^4$,
  $r\equiv-1-y^2+y^3\pmod{y^4}$ (Lemma 3.2); the unique such $r$ is
  $r=y^3-y^2-1$, so $x=y^6+y^4-y^3-y-1$; but
  $R_{13}(y)-(x^2+x+1)
  =y^5(y^2+1)(y^2-2y+3)(y^2+y+1)>0$.
  B: $s=y^5+r$, $0<r<y^4$, $r\equiv1+y^2-y^3\pmod{y^4}$; unique
  $r=y^4-y^3+y^2+1$, so $x=y^6+y^5-y^4+y^3+y$; but
  $R_{13}(y)-(x^2+x+1)=-y^5(y-2)(y-1)(y^4+y^3-1)\ne0$ for $y\ge3$.
- $k=7$ ($n=15$): A: $t=y^6+r$, $0<r\le y^5$,
  $r\equiv-1-y^2+y^3-3y^4\pmod{y^5}$; unique
  $r=y^5-3y^4+y^3-y^2-1$ (in $(0,y^5)$ for $y\ge3$), so
  $x=y^7+y^6-3y^5+y^4-y^3-y-1$; but
  $R_{15}(y)-(x^2+x+1)=-y^6Q_A(y)$ with
  $Q_A=y^7-6y^6-5y^5+8y^4-9y^3+4y^2-6y+5$.
  An integer root $y\ge3$ of $Q_A$ divides $5$, so $y=5$;
  $Q_A(5)=-27300\ne0$.
  B: $s=y^6+r$, $0<r<y^5$, $r\equiv1+y^2-y^3+3y^4\pmod{y^5}$; unique
  $r=3y^4-y^3+y^2+1$ (in $(0,y^5)$ for $y\ge3$: at $y=3$, $r=226<243$;
  for $y\ge4$, $r<3y^4<y^5$), so $x=y^7+3y^5-y^4+y^3+y$; but
  $R_{15}(y)-(x^2+x+1)=y^6Q_B(y)$ with
  $Q_B=y^7-5y^6+3y^5-10y^4+7y^3-8y^2+2y-6$.
  An integer root $y\ge3$ divides $6$, so $y\in\{3,6\}$;
  $Q_B(3)=-1422$, $Q_B(6)=58254$, both nonzero. $\square$

Honest scope note: this is Runge's method in $y$-adic clothing. For
each fixed $k$ the same argument pins the branch quotient to one
candidate polynomial in $y$ (for $y$ large relative to the series
coefficients $1,0,1,-1,3,-6,15,\dots$, which grow), leaving a
polynomial-root check plus finitely many small $y$. It gives no
uniform-in-$n$ proof of Le, and $n\le13$ overlaps the lab's existing
Runge work. Its value here: it proves *Le's conclusion itself* (not
just nonexistence) for $n\le15$, and it shows exactly where uniformity
fails — the $y$-adic digits of $s$ (resp. $-t$) are the Runge
coefficients.

Corollary: any exceptional solution with $y\ge3$ and $u=1$ or $v=1$
—in particular any with $\omega(y)=1$, and (by Pell) any with $n$ odd
— must have $n\ge17$. (Deep literature: Nesterenko–Shorey give
$n\ge25$ for odd exceptional; ours is elementary but weaker, and
per-$n$.)

## 4. Other elementary restrictions (proved; none closes Le)

**(a) Prime divisors of the value.** Every prime $q\mid x^2+x+1$
satisfies $q=3$ or $q\equiv1\pmod3$, and $v_3(x^2+x+1)\le1$.
*Proof:* $(2x+1)^2\equiv-3\pmod q$, so $-3$ is a quadratic residue
mod $q$, giving $q=3$ or $q\equiv1\pmod3$. If $x\equiv1\pmod3$,
$x=1+3a$, $x^2+x+1=3(1+3a+3a^2)$ with second factor $\equiv1\pmod3$;
otherwise $x^2+x+1\equiv1\pmod3$. $\square$
Hence the same holds for prime divisors of $R_n(y)$.

**(b) Order obstruction.** Let $q\equiv2\pmod3$, $q\nmid y$, and
$d=\operatorname{ord}_q(y)$. Then $d\nmid n$ unless $d=1$ and
$q\nmid n$; precisely, $d>1$ with $d\mid n$, or $d=1$ with $q\mid n$,
each force $q\mid R_n(y)$, contradicting (a).
*Proof:* if $d>1$, $d\mid n$: $R_n(y)=\frac nd R_d(y)$ in integers
grouped in blocks, and $R_d(y)\equiv0\pmod q$ since
$(y-1)R_d(y)=y^d-1\equiv0$, $y\not\equiv1\pmod q$. If $d=1$:
$R_n(y)\equiv n\pmod q$. $\square$
Corollaries: a prime divisor $\ell\mid n$ with $\ell\equiv2\pmod3$
does not divide $y-1$; if $y\equiv1\pmod3$ then every prime factor
of $n$ is $3$ or $\equiv1\pmod3$ (else $R_\ell(y)\mid R_n(y)$ and
$R_\ell(y)\equiv\ell\equiv2\pmod3$ forces a prime factor
$\equiv2\pmod3$, since factors $3$ would give $0$ and factors
$\equiv1$ give $1$); if $3\mid n$ and $y\equiv1\pmod3$ then
$3\nmid n/3$ (write $R_n(y)=R_3(y^{n/3})R_{n/3}(y)$; first factor has
$v_3=1$ by (a)'s computation, second is $\equiv n/3\pmod3$, and
$v_3(R_n(y))\le1$).

**(c) Composite $n$.** If $n=dm$, $R_n(y)=R_d(y)\,R_m(y^d)$ and
$\gcd(R_d(y),R_m(y^d))=\gcd(R_d(y),m)$.
*Proof:* $R_m(y^d)\equiv m\pmod{R_d(y)}$ since
$R_m(y^d)-m=\sum_{i<m}(y^{di}-1)$ is divisible by $y^d-1=(y-1)R_d(y)$;
conversely a common divisor of $R_d(y)$ and $m$ divides $y^d-1$,
hence each $y^{di}-1$, hence $R_m(y^d)-m$, hence $R_m(y^d)$.
$\square$ So $x^2+x+1$ is a product of two $>1$ factors with gcd
dividing $m$, each prime factor $3$ or $1\bmod3$. Restriction only;
no contradiction, and prime $n$ is untouched.

**(d) Zsigmondy.** For $y\ge3$, $n\ge5$ odd, $y^n-1$ has a primitive
prime divisor $q$ (the Zsigmondy exceptions are $(y,n)=(2,6)$ and
$n=2$, $y+1$ a power of 2). Then $q\mid R_n(y)$,
$\operatorname{ord}_q(y)=n$, $n\mid q-1$, $q\ne3$, so by (a)
$q\equiv1\pmod{\operatorname{lcm}(n,3)}$. This is a size/congruence
restriction on one prime factor; it says nothing about the split
$uv=y$. (Zsigmondy is also absent from Mathlib, but the mathematics
already does not close anything here.)

**(e) Prime-power $y$ (incl. $y$ prime).** Then $uv=y$ with
$\gcd(u,v)=1$ forces $u=1$ or $v=1$; so Le's conclusion for
$\omega(y)=1$ is *equivalent* to "no exceptional solution with
$\omega(y)=1$". This is not an easy special case — it is one of the
two hard halves of Le (branch A or B with $y$ a prime power), and
§3 only excludes it for $n\le15$. I found no elementary argument
(order, LTE, Eisenstein integers, primitive divisors) that excludes
branch A or B for general $n$; the $y$-adic valuation of Thm 2.2 is
exactly sharp (the quotient $w$ is a unit mod $y$, so no higher
valuation contradiction exists), and (a)–(d) are all compatible with
both branches. Marking this honestly as the gap: **general Le =
excluding branches A and B for all odd $n\ge17$ (given §3), and no
elementary route to that was found.**

**(f) Small gcd.** $u=1$ is branch A; $u=y$ is branch B; intermediate
$u$ is Le's conclusion itself. Thm 2.2 gives $s\ge v+u^2$,
$t\ge v^2-u$ with exact congruences, but for $u,v>1$ these are
compatible with the size $s\approx y^k/u$, $t\approx y^k/v$ for all
$k\ge2$. No small-$u$ contradiction exists beyond §3.

Computational sanity (not evidence): direct search found no solutions
with $3\le y\le2000$, odd $5\le n\le31$; the two known solutions have
$(u,v)=(1,2)$ and $(2,1)$, confirming Thm 2.1 and that each Le clause
fails for exactly one known solution.

## 5. Le 2002 text: not obtained; audit readiness

Searched again this round: exact title, journal/volume/pages,
zbMATH-style phrasing, citing papers (He, Akbari et al., Ryan,
Bennett–Garbuz–Marten, Bennett–Gherga–Kreso, difference-sets note).
No open-access full text, abstract, or review text found; all citing
sources quote only the statement (§1.1) or list it in references. I
did **not** obtain Le 2002, so no step-by-step audit is possible yet.
When the coordinator/teammates obtain it, audit in this order:

1. Exact theorem statement: hypotheses on $n$ parity, $x>y$, exceptional
   set; any extra hypothesis (e.g. $\omega(y)$, size) dropped by He.
2. Case split: does it treat branch A ($u=1$) and branch B ($v=1$)
   separately? Where is "exceptional" used — only to exclude
   $(5,2,5)$, $(90,2,13)$, or also small cases?
3. Cited black boxes: linear forms in logarithms (Baker–Wüstholz /
   Laurent–Mignotte–Nesterenko / Matveev), $p$-adic analogues,
   Bugeaud–Shorey generalised Ramanujan–Nagell, Bilu–Hanrot–Voutier
   primitive divisors, Catalan/Mihăilescu, or elementary lemmas only?
4. Dependence on Le 1999 or on the erroneous lemma corrected by
   Bugeaud–Shorey 2001: is the corrected version actually sufficient
   for the use made of it? (Cf. §1.3 — this is the known failure mode
   in this exact literature.)
5. Constants/computation: any finite check, and is it feasible to
   reproduce?
6. Formalizability lemma list, in dependency order, with Mathlib
   availability for each.

**Formalizability verdict (prior, not a finding):** likely deep.
Reasons: (i) the statement covers even $n$ too, where no Pell
shortcut exists, so the proof must exclude branches A/B by a method
uniform in $n$; (ii) Bugeaud–Shorey (Pacific J. Math. 207 (2002),
61–75) describe their proof as "based on an idea of Le" combining
linear forms in logarithms with an elementary gap principle, and Le's
1999 predecessor already needed the generalised Ramanujan–Nagell
machinery; (iii) Nesterenko–Shorey's $n\ge25$ for odd exceptional
solutions is a linear-forms result, suggesting this circle of
statements is not elementary. If Le 2002 cites Baker-type bounds or
generalised Ramanujan–Nagell, formalising it in Lean is a research
project (none of that machinery is in Mathlib), not a sprint chunk;
the conditional-on-`hle` leaf is then the correct deliverable. If it
turns out elementary modulo a citable primitive-divisor theorem, the
lemma list from step 6 decides. Do not budget H1 closure until the
text is read.

## 6. Minimal statement that closes the leaf

Given $R_3(x)=R_n(y)$ (Thm 2.1), the following are equivalent:
Le's conclusion; $u>1$ and $v>1$; $1<\gcd(x,y)<y$;
$x\bmod y\notin\{0,-1\}$. The last is exactly the negation of the
Pell conclusion $y\mid x$ or $y\mid x+1$. So:

- **Both halves are necessary.** $\gcd(x,y)>1$ alone is satisfied in
  branch B ($u=y$); $y\nmid x$ alone is satisfied in branch A
  ($y\mid x+1$, $y>1$). Pell + either half alone leaves the other
  branch open. The two halves are precisely "branch A impossible"
  and "branch B impossible" (for exceptional solutions).
- **$\omega(y)\ge2$ alone is insufficient:** it is implied by Le but
  compatible with both Pell branches (e.g. $y=6$, $y\mid x$ is not
  excluded by $\omega(y)=2$).
- **Prime $n$ only is insufficient:** composite odd $n$ is not
  reduced to prime $n$ ($R_n(y)=R_\ell(y^{n/\ell})R_{n/\ell}(y)$, not a
  prime-length repunit), and §4(c) does not close composite $n$.
- **Prime-power $y$ only is insufficient** (composite $y$ branches
  remain), and conversely Le restricted to $\omega(y)\ge2$ plus a
  separate prime-power exclusion would suffice — but the prime-power
  exclusion is itself half the difficulty (§4(e)).
- **Quantifier weakening already in `hle` is maximal for this leaf:**
  only $y\ge3$, $n$ odd $\ge5$ is needed; even $n$, $y=2$, and the
  exceptional-set bookkeeping are all dispensable. No further
  weakening of the conclusion is possible without new mathematics,
  because the conclusion is equivalent (given the equation) to the
  negation of Pell's conclusion.

## 7. References (fetched this round)

- He 2009, Glasnik Mat. 44(1), 1–6. Journal page:
  https://web.math.pmf.unizg.hr/glasnik/vol_44/no1_01.html ;
  full text: https://web.math.pmf.unizg.hr/glasnik/EasyTracker.php?id=44101
  (eq. (3) and exceptional definition p.2; Le statement p.2 and
  Lemma 4 p.3; Le 1999 $\omega(y)>1$ claim + error warning p.2).
- Akbari et al., Commuting graphs of full matrix rings over finite
  fields, Theorem 2.3 quoting Le:
  https://www.academia.edu/11830071/Commuting_graphs_of_full_matrix_rings_over_finite_fields
- Ryan 2009, Improvements on previous abundancy results, p.1303
  (Le gcd half):
  https://www.m-hikari.com/ijcms-password2009/25-28-2009/ryanIJCMS25-28-2009.pdf
- Bugeaud–Shorey 2002, Pacific J. Math. 207, 61–75 (proof "based on an
  idea of Le", linear forms + gap principle):
  http://msp.org/pjm/2002/207-1/pjm-v207-n1-p04-s.pdf
- Bennett–Garbuz–Marten, Goormaghtigh's equation: small parameters
  (Le 1999/2002 in references only):
  https://www.math.ubc.ca/~bennett/BeGaMa-PMD-2020.pdf
- Le 2002, J. Reine Angew. Math. 543, 187–192: **not obtained**;
  no open text found in this round's searches.
