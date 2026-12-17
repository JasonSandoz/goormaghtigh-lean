# Pure Mathematician — extraction and transfer audit of the OpenAI Nagell–Ljunggren argument

Prof. Ilya Rosen, Seven-Agent Lab. Target: Goormaghtigh
$R_m(x)=R_n(y)$, $x\ne y$, $x,y\ge2$, $m,n\ge3$, where
$R_k(z)=1+z+\dots+z^{k-1}=(z^k-1)/(z-1)$ (manuscript notation $N_k(z)$).

Source audited: `~/workspace/goormaghtigh/openai/beal-main.tex`
(3928 lines; repunit section ll.3167–3450 approx., intro summary
ll.313–322), plus Family 385 abstract in
`~/workspace/magic-squares/openai-math-CONTENTS.md` ll.9455–9495.
**Status warning.** Everything from that manuscript is an unverified
claim. In particular the repunit theorem is not proved from the
literature alone: it rests on the same authors' companion height
paper (`Height`, "Absolute spectral height inequalities on the
projective line", cited as an OpenAI Math Release preprint) via
its Theorem 3.3 (`thm:W-stability`) / Theorem E (`thm:E`) and
several lemmas there. Nothing below should be quoted as established
mathematics, and nothing here is Lean-checkable as it stands.

Terminology trap, essential throughout: in this manuscript the
"order" of a prime $p$ in an integer $T$ is the exponent
$v_p(T)$, **not** the multiplicative order of anything mod $p$.
An integer is $r$-full if every prime dividing it occurs with
$v_p\ge r$ (l.137). Every $r$-th power is $r$-full; the converse
is false (their example l.182: $2^33^573^3$ is 3-full, not a
perfect power).

## 1. Exact statements

### Theorem (thm:repunit, ll.3178–3181)

> For integers $x\ge2$ and $n\ge12$, some prime occurs to order
> one or two in $N_n(x)$.

Equivalently: for $x\ge2$, $n\ge12$, $N_n(x)$ is **not 3-full**;
there exists a prime $p\mid N_n(x)$ with $v_p(N_n(x))\in\{1,2\}$.
No hypothesis on $n$ being prime/composite, no conclusion about
which prime, its size, or its multiplicative order. The threshold
$n\ge12$ is sharp for the method as written (see §2: $n=12,13,14,15$
need separate arguments; $n\ge16$ is the clean range). It is
false for small $n$ in general: $N_3(18)=343=7^3$,
$N_4(7)=400=2^45^2$ (4-full? $v_2=4,v_5=2$: 2-full, not 3-full),
$N_5(3)=121=11^2$. A 3-full repunit of length $\ge12$ is what is
excluded.

Intro summary (ll.315–322) says exactly this and then: "Combined
with earlier results this gives the positive Nagell–Ljunggren
classification. The only repunits satisfying $N_n(x)=y^q$ for
integers $x,y>1$, $n>2$, $q\ge2$ are $121,400,343$."

### Corollary (cor:nagell, ll.3424–3440)

> The integer solutions of $N_n(x)=y^q$ with $x,y>1$, $n>2$,
> $q\ge2$ are $(x,y,n,q)=(3,11,5,2)$, $(7,20,4,2)$, $(18,7,3,3)$,
> i.e. repunits $121,400,343$.

Proof as written, in full: any other solution has $q\ge3$ by
Ljunggren's square theorem (Sats 1, 1943); by Bugeaud–Mihăilescu
(Theorem 1, Math. Scand. 2007) the least prime divisor of $n$ is
at least 29; hence $n\ge29\ge12$ and thm:repunit contradicts the
3-fullness of $y^q$ ($q\ge3$).

Audit notes on the corollary's citations:

- The manuscript itself (ll.3415–3423, 3441–3447) is explicit that
  the bound "least prime factor of $n$ at least 29" is imported:
  Bugeaud–Mihăilescu Lemma 3 combining Bugeaud–Hanrot–Mignotte
  (2002) exclusions with Mihăilescu's diagonal-case work; Bennett–
  Levin (2015) lowered the number of prime factors of $n$ with
  multiplicity from four to three (mentioned, not actually used in
  the corollary proof). The proof of thm:repunit is claimed
  independent of those computations.
- The corollary proof quotes Bugeaud–Mihăilescu without its
  hypotheses/exceptions. From the manuscript alone one cannot
  verify that "least prime divisor of $n\ge29$" applies to every
  non-classical solution with $q\ge3$ (e.g. what it says when $n$
  is prime $<29$, or $x$ small). This is a citation-check gap,
  not a disproof; but it is exactly the kind of step that must be
  verified against the original before any use.
- Ljunggren squares: $q=2$ is entirely outsourced. Mihăilescu's
  Catalan theorem is **not** used in the repunit section (it is
  used in the following Catalan section); the diagonal-case
  Mihăilescu work enters only inside the cited
  Bugeaud–Mihăilescu bound.

## 2. Proof skeleton of thm:repunit, and where the height inequality enters

### 2.0 The machine it plugs into (earlier sections)

The manuscript studies primitive sums $A=B+C$ (pairwise coprime
nonzero integers), $M=\max|A|,|B|,|C|$, $H=\log M$. Two fixed
covers of $\mathbf P^1$ are built (§sec:covers, ll.711 ff.):
the dihedral cover $D$ (degree 6: $r^2=-B/C$,
$U^3=(1+r)/(1-r)$), used when $|A|\le\min(|B|,|C|)$, measuring
$B$ and $C$ together; and a degree-12 cover $X$
($t^4=-B/C$, $U^3=i(1+t)/(1-t)$), measuring $A$. Mean heights of
the fibres above $-B/C$ are $H/6+O(1)$ on $D$, $H/12+O(1)$ on $X$
(Lemma lem:F3height, eq:F3height, with explicit archimedean
corrections $R_D,R_X^*$ and finite-place corrections $\delta_v$
at 2 and 3).

Divisibility of $B$ (resp. $C$, $A$) becomes $p$-adic proximity
("contact" $c$) of fibre points to six rational "flags"
$P_\omega$, $\omega^6=1$, after a fixed projective change of
coordinates (eq:F3row). The **arithmetic tensor geometry height
inequality** enters at exactly one place: §sec:comparison
(ll.1097 ff.), where for each mark $P_U$ the absolute spectral
height inequality of the companion paper (Height, thm:W-stability
/ thm:E) is applied with a chosen flag and weight $w_v\log p$ at
each finite place, frequency-profile $a_D=2\mathbf1_{[1,2)}+
\mathbf1_{[2,5)}$ on $D$ (resp. $a_X=2\mathbf1_{[1,4)}$ on $X$),
"layers"/pivots from the companion paper's §E1 machinery
(Witt-vector lifts, etc., recalled in §sec:lift). Averaging over
the fibre gives the **master inequality** (eq:master, ll.1302–1310):
on $D$,
$$\sum_p\sum_{v\mid p} n_v\gamma_v\log p
\;<\; \frac{H}{6}+\mathcal R_D(a,b,c)+\tfrac14\log3+f_D
+\sum_p\sum_{v\mid p} n_v\lambda_v\log p,$$
where $\gamma_v=r_{v,B}v(B)+r_{v,C}v(C)$ is a *target* gain
(rates $r$ per unit of prime order in $B,C$),
$\lambda_v=\gamma_v-\overline{g_v+\delta_v}$ is the *loss*
relative to the gain $g_v$ actually proved from the local tests,
$f_D=-.256040$ is an explicit constant (eq:Ffee, computed from
scalar contacts and archimedean terms), and
$(a,b,c)=(|A|,|B|,|C|)/M$. So: **if one can prove local gains at
rates whose weighted sum exceeds $H/6$ by more than the losses
plus $O(1)$, contradiction.** This is an $abc$-flavoured
statement: high prime orders in $B,C$ are "expensive" at rate
$\approx$ (something) per unit order, and the total budget is
$H/6$.

Local gain rates (§sec:rates, eq:rates): at $p>3$, a measured term
of order $m\ge k\in\{3,4\}$ on $D$ gains at least
$kG_j(k)+(m-k)T_j/2$ in the mean (Lemma lem:F4good), where
$j=0$ for $B$ (short flags), $j=1$ for $C$ (long flags),
$G_0(3)=.09989$, $G_0(4)=.12199$, $G_1(3)=.04202$,
$G_1(4)=.05112$, and increments per extra unit of order
$T_0/2=.146745$ (for $B$), $T_1/2=.0537725$ (for $C$)
(Lemma lem:F4inc, eq:weightcheck). Note the asymmetry:
$B$ is measured much more efficiently than $C$
($T_0/2\approx2.73\,T_1/2$), because short flags have smaller
height $S_0=\tfrac12\log(2/\sqrt3)$ than long flags
$S_1=S_0+\tfrac12\log3$. Crucially
$G_0(4)+G_1(3)<1/6<T_0/2+G_1(3)$ (l.3203): order-3 in both terms
does **not** beat the budget, but *unbounded* order in $B$
(increment $T_0/2$ per unit) plus order $\ge3$ in $C$ (rate
$G_1(3)$) does. Primes 2 and 3 need separate lemmas
(lem:Dtwo, lem:Dthree, lem:F4cube) because of ramification;
losses there are bounded by explicit constants
($7/78$ at 3, savings at 2). Lemma lem:F4good also contains the
one allowance the repunit proof needs beyond 3-fullness:
on $D$, $C$ may have order $m=1$ or $2$ with target
$\gamma_v=mG_1(3)$ at loss $\lambda_v\le.235$ (per such prime).
There is **no** corresponding allowance for low order in $B$ in
the stated lemmas — remember this for §3.

### 2.1 The repunit argument proper (ll.3183–3413)

Assume $N_n(x)$ is 3-full, $n\ge13$ first. Apply eq:master on $D$
to the primitive sum
$$1=x^n-(x-1)N_n(x),\qquad A=1,\ B=x^n,\ C=1-x^n,\ H=n\log x,$$
$A$ smallest. This is the whole trick: $B$ has *huge* prime
orders ($v_p(B)\ge n$ for every $p\mid x$), $C=-(x-1)N_n(x)$ has
order $\ge3$ at every prime dividing $N_n(x)$ by the 3-fullness
assumption, and the only primes of order 1 or 2 in $C$
("exceptional" primes, product $E_0$) must divide $x-1$ entirely
(if $p\mid N_n(x)$ then $v_p(C)\ge3$), so $E_0\mid x-1$,
$\log E_0\le\log(x-1)$: the exceptional cost is $O(\log x)$,
while the gain grows like $n\log x$.

Targets: $\gamma_v=.146745\,m_p-\eta$ for $p\mid B$
($m_p=v_p(B)\ge n$; $\eta=.034$ if $n=13$, $.031$ if $n\ge14$,
a fixed deduction per distinct prime divisor of $x$, total cost
$\le\eta\log x$ since distinct primes dividing $B$ have product
$\le x$), and $\gamma_v=.04202\,v_p(C)$ for $p\nmid B$. Hence
LHS of eq:master is $\ge.146745H-\eta\log x+.04202\log|C|$.
Losses: at odd $p\mid B$ a direct contact computation
($c=m_p/2$, $d=c-1$, $w=c/2$ in eq:gainD; at 3,
$c=m_p/2-3/2$, $\delta_v=1/2$ via lem:F4cube/Dthree) shows
$g_v+\delta_v>\gamma_v$; at $2\mid B$, lem:Dtwo gives saving
$\ge.23848$. At $p\nmid B$: loss $\le0$ for $p\ge5$ of order
$\ge3$, $\le7/78$ at 3, extra $.235$ at each exceptional prime,
and at $2\mid C$ loss $\le\max\{.04202-1/26,.08404-5/26\}
<.235-.2314$ for order 1,2 (negative for order $\ge3$). Total
loss $\le.235\log E_0+\tfrac7{78}\log3-.2314\log2$.
Archimedean term: $a=x^{-n}\le2^{-13}$ gives
$R_D=\tfrac12\log Z_{4-2a}(a^{2/3})<.232$ and
$H-\log|C|=-\log(1-a)<.0002$. Assembling (eq:repunit, ll.3270–3278;
constants independently recomputed by me):
$$\bigl[(.146745+.04202-\tfrac16)n-\eta\bigr]\log x-.235\log E_0
\;<\;.189,$$
with $.146745+.04202-1/6=.0220983\ldots$ and RHS constant
$.2321+f_D+(\tfrac14+\tfrac7{78})\log3-.2314\log2=.18891\ldots<.189$. ✓

Then case work, all elementary given eq:repunit:

- $n\ge16$: coefficient $.0220983\cdot16-.031=.32257$;
  with $E_0\le x-1$, LHS $\ge.32257\log x-.235\log(x-1)>.189$
  for all $x\ge2$ (checked at $x=2,3,4$, increasing after). Done.
- $n=15$: coefficient $.300475$ forces $x\le13$. Factor
  $N_{15}(x)=N_3(x)N_5(x^3)$; second factor $\equiv5$ mod first;
  prime divisors of $N_3(x)$ are 3 (order exactly 1, by expansion
  at $x\equiv1\bmod3$) or $\equiv1\bmod3$, $\ge7$ (multiplicative
  order of $x$ mod $p$ is 3). So factors coprime, $N_3(x)$ 3-full,
  but $1<N_3(x)<7^3$ for $x\le13$: impossible.
- $n=14$: LHS $>.04337\log x$ forces $x<80$; odd $x$ gives
  $8\mid x^{14}-1$, $E_0\le(x-1)/2$, contradiction; even $x$:
  $N_{14}(x)=(x+1)N_7(x^2)$, second factor $\equiv7\bmod{x+1}$
  (and $\bmod49$ if $7\mid x+1$), so $x+1$ is 3-full away from 7
  with $v_7\ne1$; only $x+1\in\{27,49\}$ in range, excluded by
  explicit congruences mod $71^3$, $71^2$.
- $n=13$: first show 3-fullness forces $N_{13}(x)$ to be a cube:
  every prime divisor is $\ge53$ (13 occurs only to order 1 by
  expansion at $x\equiv1\bmod13$; others $\equiv1\bmod13$);
  a prime of order $\ge4$ would add $.0364\log53$ gain
  ($4(G_1(4)-G_1(3))$ via lem:F4good with $k=4$), contradicting
  eq:repunit (coefficient $.25327$, minimised over real $x$).
  So all orders exactly 3: a cube. Ljunggren Sats 2 excluded
  cubes at length 13; they reprove it by a Runge-type argument:
  $F(x)=x^4+x^3/3+2x^2/9+14x/81+35/243$ (polynomial part of
  $x^4(1-1/x)^{-1/3}$) satisfies
  $F(x)<N_{13}(x)^{1/3}<F(x)+91/(729(x-1))$, and the gap to
  $\lceil F(x)\rceil$ is shown too large (mod-81 analysis plus
  $x=2,\dots,8$ checked). Bennett–Levin pp.19–22 cited only for
  comparison of Laurent expansions.
- $n=12$: separate application. $N_{12}(x)=N_3(x)N_4(x^3)$,
  factors coprime ($N_3$ odd, second $\equiv4$ mod first), so
  $N_3(x)$ 3-full, $x\ge18$. Then $N_{12}(x)=N_6(x)(x^6+1)$,
  $\gcd(N_6(x),x^6+1)\mid2$, so every odd prime dividing $x^6+1$
  has order $\ge3$ in $N_{12}(x)$. Apply eq:master on $D$ to
  $1=B+C$, $B=-x^6$, $C=x^6+1$, $H=\log C$, target
  $\gamma_v=.813v_p(x)+.04202v_p(C)$ (note $.813$ per unit of
  $v_p(x)$, i.e. $.1355$ per unit order in $B$ — slightly worse
  than $T_0/2$, because contact is now $c=3$ at $v_p(x)=1$;
  verified via eq:gainD at $(c,d,w)=(3,2,4/3)$, lem:F4cube at 3,
  lem:F4inc for increments, lem:Dtwo at 2). This bounds
  $x<223$, so $N_3(x)<50000<7^3\cdot13^3$; its prime divisors are
  $\equiv1\bmod3$ with order $\ge3$, so $N_3(x)$ is a prime power
  of odd exponent (between $x^2$ and $(x+1)^2$); of
  $7^3,13^3,19^3,31^3,7^5$ only $7^3$ makes $4N_3(x)-3=(2x+1)^2$
  a square, giving $x=18$, excluded by
  $N_{12}(18)\equiv114\bmod19^2$.

What is proved in-paper vs cited, for thm:repunit: the height
inequality itself is cited from the companion Height paper
(unverified); covers, mean height, local rates, 2- and 3-adic
lemmas are proved in-paper (conditional on Height); the
$n=12$–$15$ and $n=13$-cube arguments are elementary in-paper;
Ljunggren's cube result at $n=13$ is cited but reproved.
For cor:nagell additionally: Ljunggren squares and
Bugeaud–Mihăilescu (with Bugeaud–Hanrot–Mignotte and
Mihăilescu diagonal inside it) are cited, not reproved.

## 3. Transfer analysis to $R_m(x)=R_n(y)$

### 3.1 The exact step that uses $y^q$

thm:repunit itself never uses a perfect power; it uses
**3-fullness** as the assumption for contradiction. The perfect
power enters at exactly one step: the corollary's
"$q\ge3$ forces $N_n(x)$ to be 3-full" (ll.3174–3177, 3437).
Inside the proof, 3-fullness is used at exactly one place too:
to conclude $E_0\mid x-1$, i.e. every prime of order 1 or 2 in
$C=1-x^n$ comes entirely from the factor $x-1$, so the total
exceptional cost $.235\log E_0$ is $O(\log x)$ rather than
$O(\log N_n(x))$. (Secondary uses: the factor-coprimality
arguments at $n=12,14,15$ deduce a *factor* is 3-full from
3-fullness of the whole; same hypothesis.)

So the property needed from the other side $R_n(y)$ is:
**$R_n(y)$ is 3-full**, or quantitatively, with
$E_0=\prod_{v_p(1-x^m)\in\{1,2\}}p$,
$\log E_0$ small compared with $m\log x$ — precisely,
eq:repunit without the 3-full assumption still holds as an
inequality (the master inequality and loss bounds do not need
3-fullness; only the bound $E_0\le x-1$ does), and it says
$$ .235\log E_0 \;>\; \bigl(.0220983\,m-\eta\bigr)\log x-.189,
\qquad\text{i.e.}\qquad
E_0 \;\gtrsim\; x^{\,0.094\,m}\;\approx\;N^{0.094}\ \ (m\ge13).$$
In words the method proves (conditionally): *a long repunit
must have a large "non-3-full part"* — the product of primes
occurring to order 1 or 2 is at least about $N^{0.094}$.
To get a contradiction from $R_m(x)=R_n(y)$ one would need the
opposite: $R_n(y)$ is "mostly 3-full", e.g.
$\prod_{v_p(R_n(y))\le2}p\le N^{\theta}$ with $\theta<0.094$,
in particular 3-fullness ($\theta=0$).

### 3.2 Does $R_m(x)=R_n(y)$ force any such property? No — it forces the opposite tendency

- A repunit need not be 3-full, 2-full, or even non-squarefree:
  $R_{13}(2)=8191$ is prime; $R_{17}(2)=131071$,
  $R_{19}(2)=524287$, $R_{13}(3)=797161$ are prime (checked).
  For prime $N$, $E_0=N$ (up to the $x-1$ factor) and
  eq:repunit is satisfied with enormous room. The theorem's
  conclusion (some prime of order 1 or 2) is the *generic*
  situation, not a contradiction.
- The known Goormaghtigh solutions themselves kill naive
  transfer: $8191=R_{13}(2)=R_3(90)$ has $m=13\ge12$, so
  thm:repunit applies and its conclusion holds ($v_{8191}=1$);
  the other side $R_3(90)=8191$ is prime, as far from 3-full as
  possible. Any transfer must use input that distinguishes this
  solution from a hypothetical large one; fullness cannot.
  Similarly $31=R_5(2)=R_3(5)$ is prime.
- Prime divisors of repunits: if $p\mid R_n(y)$ and
  $p\nmid y-1$, then $\operatorname{ord}_p(y)\mid n$,
  $\operatorname{ord}_p(y)>1$, hence
  $\operatorname{ord}_p(y)\mid p-1$; primitive prime divisors
  satisfy $p\equiv1\bmod n$ (Zsigmondy: exist except
  $(y,n)=(2,6)$ and $n=2$, $y+1$ a power of 2 type cases).
  This restricts *which* primes occur (roughness/congruence),
  not their exponents: $v_p(R_n(y))=1$ is generic, and
  $v_p\ge2$ is a Wieferich-type rarity. Roughness gives a lower
  bound on each exceptional prime, never an upper bound on
  their product $E_0$; a single primitive prime can be $N$
  itself. So order/smoothness information points the wrong way.
- $\gcd(R_n(y),y-1)=\gcd(n,y-1)\le n$ (since
  $R_n(y)\equiv n\bmod{y-1}$), and $\gcd(R_n(y),y)=1$. These
  bound the part of $N$ sharing factors with $y-1$ or $y$ —
  already the cheap part in the proof — and say nothing about
  exponents of the remaining primes.
- Size comparison: $(m-1)\log x\approx(n-1)\log y\approx\log N$
  (within $\log2$). If $m\ge12$ then $x$ is relatively small
  compared with $N$; nothing about $v_p(N)$ follows.

Conclusion of 3.2: **direct transfer fails at the corollary step**
"$q\ge3\Rightarrow$ 3-full". $R_n(y)$ supplies no fullness;
2-fullness would not even suffice (thm:repunit allows order 2).

### 3.3 Special cases

- **One length composite.** $m=ab\Rightarrow
  R_m(x)=R_a(x)\,R_b(x^a)$, with $\gcd$ of the factors dividing
  $b$ (standard: $R_b(x^a)\equiv b\bmod{x^a-1}$). This is a
  product of two near-coprime factors $>1$, not a near-power:
  exponents in $N$ are exponents in one factor or the other.
  If $N$ were 3-full each factor would be essentially 3-full —
  that is how $n=12,14,15$ are finished *inside* thm:repunit —
  but equality $R_m(x)=R_n(y)$ does not make $N$ 3-full, so
  factorisation alone gives nothing. Applying thm:repunit to a
  factor of length $\ge12$ (e.g. $R_b(x^a)$, $b\ge12$) produces a
  low-order prime in that factor, hence (near-coprimality) in
  $N$: again the generic conclusion, no contradiction.
- **Both lengths even.** $m=2k\Rightarrow
  R_m(x)=(x+1)R_k(x^2)=(x^k+1)R_k(x)$; so $x+1\mid N$ and
  $y+1\mid N$. Parity/LTE restrict $v_2(N)$ (e.g. $x$ odd:
  $v_2(N)=v_2(x+1)+v_2(k)$), typically making $v_2$ small —
  anti-fullness again. No 3-fullness is forced. (Elementary
  gap-two/parity exclusions in the agent notes are a different,
  unrelated mechanism.)
- **One side forced to be a perfect power.** Equality of two
  repunits never forces this. Runge-type approximation shows
  repunits are *rarely* perfect powers (the $n=13$ cube argument
  above; Bennett–Levin generally), the opposite direction.
  If one *assumes* $R_n(y)=z^q$, $q\ge3$, then cor:nagell
  (conditional) leaves $N\in\{121,400,343\}$, and one checks
  directly none is Goormaghtigh ($121=R_5(3)$ only,
  $343=R_3(18)$ only, $400=R_4(7)$ only — finite check).
  But that assumption is precisely what is not available.
- **Length 3.** $R_3(y)=y^2+y+1$: prime divisors are $3$ or
  $\equiv1\bmod3$; $R_3(y)$ 3-full is possible but rare
  ($y=18$, $343$; no other $y<5000$, checked by factorisation)
  and is *false* at both known solutions ($31$, $8191$ prime).
  thm:repunit with $m\ge12$ says $R_3(y)$ has a prime of order
  1 or 2 — true and useless. The $n=3$ cases (reduction steps
  H1/H2 in the brief) are untouched by this method as stated.

### 3.4 A genuine partial transfer: the cross sum (both lengths large)

The machine, as opposed to the theorem statement, does have a
Goormaghtigh-shaped input. From
$(y-1)(x^m-1)=(x-1)(y^n-1)$,
$$ (y-1)x^m-(x-1)y^n \;=\; y-x. $$
Set $B=(y-1)x^m$, $C=-(x-1)y^n$, $A=y-x$, so $A=B+C$ with
$|A|$ tiny compared with $|B|,|C|$. Now **both** measured terms
have high prime orders where it matters: $p\mid x\Rightarrow
v_p(B)\ge m$; $p\mid y\Rightarrow v_p(C)\ge n$; the only
low-order primes are in the small cofactors $y-1$ (in $B$) and
$x-1$ (in $C$), whose distinct-prime products are $\le y-1$,
$x-1$. This replaces "$y^q$ is 3-full" by "both bases appear to
high powers", which equality of repunits *does* supply.
Coefficient check (my computation from their rates): measuring
$B$ at increment $T_0/2=.146745$ per unit order and $C$ at
$T_1/2=.0537725$, total rate $.2005175$ per unit of
$S:=(m-1)\log x\approx(n-1)\log y\approx\log N$, against budget
$H/6$ with $H\approx S+\log x+\log y$: excess
$\approx.03385\,S$ over budget, while exceptional-cofactor
losses cost $O(\log x+\log y)$ (roughly $.19\log(x-1)+
.19\log(y-1)$ at the $.235$-per-prime rate, plus per-distinct-
prime deductions $\eta\log x$, $\eta'\log y$). Hence, *if* the
local lemmas can be made to cover this input, one gets a
contradiction when both lengths are large — roughly when
$.24/(m-1)+.32/(n-1)\lesssim.03385$ (my rough accounting;
e.g. both lengths $\gtrsim18$, or one length $\ge11$ and the
other huge; swapping $B,C$ swaps the coefficients). It
decisively fails when one length is 3 ($.32/2\gg.03385$),
consistent with $8191=R_{13}(2)=R_3(90)$ existing, and it does
not touch H1/H2 (length 3) or small lengths at all. At best it
would carve out part of H3 (both lengths $\ge4$, in fact both
large), conditional on the whole Height machine.

Gaps that would have to be closed before this is even a
conditional theorem (none is closed in the manuscript, which
never considers this sum):

1. **Low order in $B$.** lem:F4good/lem:Dtwo/lem:Dthree allow
   order 1,2 only in $C$ (long flags), at loss $\le.235$.
   Here $B$ also has low-order primes (dividing $y-1$).
   For $p>3$ a zero-weight estimate from lem:F4off plausibly
   gives net gain $\ge-5/26\approx-.192$ at order 1, $\ge0$ at
   order 2 (contact $c=m/2$, $\ell=1-m/2$) — but this is my
   extrapolation, not a stated lemma, and $p=2,3$ in $B$ of
   order 1,2 are not covered by lem:Dtwo/Dthree as stated
   (single primes, so $O(1)$ loss, but the bound must be proved).
2. **Primitivity.** $\gcd(B,C)\mid A=y-x$, so $g:=\gcd(B,C)\le
   |x-y|$; dividing through gives a primitive sum, but division
   can reduce a high order to 1 or 2 at primes dividing both
   bases ($p\mid x$ and $p\mid y$), with extra loss
   $O(\log\gcd(x,y))$. This worsens the length threshold
   (both-lengths bound maybe $\gtrsim27$ in the worst accounting)
   and must be tracked honestly. No elementary argument rules
   out $\gcd(x,y)>1$ a priori.
3. **Target design at $p\mid x$ / $p\mid y$ for moderate
   $m,n$.** The $\eta=.031$ deduction in thm:repunit used
   $v_p(B)\ge14$ and a direct contact computation; for general
   $m$ one must use lem:F4good's
   $4G_0(4)+(v-4)T_0/2$ (deduction $.099$ per distinct prime)
   or redo the direct estimate. Similarly for $C$ with
   $T_1/2$ (deduction $.0106$ from $4G_1(4)$ vs $4T_1/2$).
4. Everything is conditional on the companion Height paper.
   Even a perfected cross-sum argument is, today, a conditional
   result modulo an unverified height inequality — not a proof
   ingredient for a kernel-checked submission, and not
   formalisable in Lean on any realistic timescale.

## 4. Verdict

- **Direct transfer: fails**, at the single step
  "$N_n(x)=y^q$, $q\ge3$ $\Rightarrow$ $N_n(x)$ 3-full"
  (cor:nagell), equivalently at "$E_0\mid x-1$" inside
  thm:repunit. $R_m(x)=R_n(y)$ forces no fullness, smoothness,
  or exponent restriction on either side; prime divisors of
  repunits have restricted multiplicative order/congruence
  class but generically exponent 1, and both known solutions
  are prime. thm:repunit's conclusion is true-but-useless for
  Goormaghtigh.
- **Partial transfer of the machine: plausible but unproved**,
  via the cross sum $(y-1)x^m-(x-1)y^n=y-x$ on the dihedral
  cover $D$, only in the regime both lengths large
  (roughly $\gtrsim18$ each, or one $\ge11$ with the other
  huge, modulo the gaps in §3.4). It cannot reach length 3
  (H1/H2), small lengths, or the known solutions' regime, and
  it is conditional on the unverified Height inequality.
- For Jay's lab: this is not a route to a Lean proof. Its value
  is (i) a clean conditional statement "long repunits have a
  large non-3-full part, $E_0\gtrsim N^{0.094}$", and (ii) the
  cross-sum coefficient computation showing *why* both-large
  lengths are the only regime where an $abc$-type height budget
  ($H/6$) is beaten by repunit prime orders
  ($T_0/2+T_1/2=.2005>1/6$), with the exact obstruction
  $.24/(m-1)+.32/(n-1)$ vs $.03385$ quantifying how far
  length-3 and small-length cases are from reach.


---

# Round 2 — Jay's abc-finiteness sketch: independent reconstruction

Prof. Ilya Rosen, Pure Mathematician. Source audited:
`~/workspace/goormaghtigh/jay-abc-finiteness-sketch.md` (equations
partly missing in transmission; reconstructed below and checked
line by line). **Conditionality warning:** Cases 1–2 assume an
explicit abc of the form: for coprime positive $a+b=c$,
$c\le K_\varepsilon\operatorname{rad}(abc)^{1+\varepsilon}$
(Family 383 claim, unverified). Nothing here verifies that input.
What is verified is that *given* such an abc, the finiteness
argument is correct for every length pair, and exactly where it
improves on the classical (Grantham, as summarised in PI Round 1)
threshold.

Setup: $R_m(x)=R_n(y)$, $x,y\ge2$, $m,n\ge3$, $x\ne y$. Lengths are
distinct (for fixed length $R$ is strictly increasing in the base),
so order $m>n$; then $x<y$ (if $x\ge y$ then
$R_m(x)>x^{m-1}\ge y^{m-1}\ge y^n>R_n(y)$), hence $y\ge3$.
Cross-multiplying $(x^m-1)/(x-1)=(y^n-1)/(y-1)$:
$$(y-1)x^m-(x-1)y^n=y-x. \tag{$\ast$}$$

## Case 1: $n\ge4$, all $m>n$ — CORRECT, and genuinely stronger than Grantham

**Triple.** From $(\ast)$,
$$a+b=c,\qquad
a=\frac{(x-1)y^n}{g},\quad b=\frac{y-x}{g},\quad
c=\frac{(y-1)x^m}{g},$$
where $g=\gcd((x-1)y^n,\,y-x)$ (then $g\mid(y-1)x^m$ by $(\ast)$,
so $g$ is also the gcd of all three unreduced terms, as in the
sketch). All terms positive ($y>x$), $c$ is the maximum, and
$a,b,c$ are pairwise coprime: $\gcd(a,b)=1$ by construction, and
$a+b=c$ then forces the other two gcds to be 1.

**Radical.** A prime dividing $a$ divides $(x-1)y$; a prime
dividing $c$ divides $x(y-1)$; $\operatorname{rad}(b)\le b$.
Pairwise coprimality gives
$\operatorname{rad}(abc)=\operatorname{rad}(a)
\operatorname{rad}(b)\operatorname{rad}(c)$, so
$$\operatorname{rad}(abc)\le
\frac{xy(x-1)(y-1)(y-x)}{g}<x^2y^3. \tag{1}$$
(This is the same radical bound PI quoted from Grantham,
$x(x-1)y(y-1)(y-x)$, up to the harmless $1/g$. The improvement
below is *not* in the radical.)

**Ratio bound (the missing equation).** Dividing $c$ by (1),
$(y-1)$ and $g$ cancel:
$$\frac{c}{\operatorname{rad}(abc)}\ge
\frac{x^{m-1}}{y(x-1)(y-x)}.$$
Now $R_n(y)>y^{n-1}$ and $R_m(x)=(x^m-1)/(x-1)<x^m/(x-1)$, so
$x^m>(x-1)y^{n-1}$, i.e. $x^{m-1}>(x-1)y^{n-1}/x$; substituting,
$(x-1)$ cancels too:
$$\frac{c}{\operatorname{rad}(abc)}>
\frac{y^{n-2}}{x(y-x)}>\frac{y^{\,n-3}}{x}. \tag{2}$$

**Forcing $x$ away from $y$ (the key step).**
$x^{m-1}<R_m(x)=R_n(y)<2y^{n-1}$ (geometric series, $y\ge2$), and
$m-1\ge n$ since $m>n$. Hence $x^n<2y^{n-1}$, i.e.
$$x<2^{1/n}y^{1-1/n},\qquad\text{so}\qquad \frac{y}{x}>
2^{-1/n}y^{1/n}. \tag{3}$$
Also (1)+(3): $\operatorname{rad}(abc)<x^2y^3
<2^{2/n}y^{5-2/n}<2y^5$ for $n\ge4$, as sketched.

**Apply abc, $\varepsilon=1/40$.** From $c\le
K_\varepsilon\operatorname{rad}^{1+\varepsilon}$,
$c/\operatorname{rad}\le K_\varepsilon\operatorname{rad}^\varepsilon
<K_{1/40}(2y^5)^{1/40}=K'y^{1/8}$ with
$K'=2^{1/40}K_{1/40}$ (the sketch's $5\varepsilon=1/8$). With (2):
$$\frac{y^{n-3}}{x}<K'y^{1/8}. \tag{$\star$}$$
- $n=4$: by (3), $y/x>2^{-1/4}y^{1/4}$, so
  $2^{-1/4}y^{1/4}<K'y^{1/8}$, i.e. $y^{1/8}<2^{1/4}K'$: $y$
  bounded (sketch's exponent $1/4-1/8=1/8>0$ ✓). Then $x<y$
  bounded, and $2^{m-1}\le x^{m-1}<R_4(y)<2y^3$ bounds $m$.
- $n\ge5$: even the crude $x<y$ in $(\star)$ gives
  $y^{\,n-4-1/8}<K'$, exponent $n-4.125\ge0.875$ (sketch ✓).
  Since $y\ge3$ this bounds $n$; since the exponent is $\ge0.875$
  it bounds $y$ uniformly; $x<y$ and
  $2^{m-1}<R_n(y)<2y^{n-1}$ bound $m$.

So finiteness for all $n\ge4$, $m>n$, with bounds explicit in
$K_{1/40}$. Margin note: $n=4$ needs only $5\varepsilon<1/4$,
i.e. $\varepsilon<1/20$; $1/40$ is half the threshold.

**Discrepancy with PI Round 1 resolved: Jay is right, and the
classical argument loses exactly at $x<y$.** PI reported Grantham:
abc ⟹ finiteness only when neither length is 3 or 4, via the same
triple and radical $\le x(x-1)y(y-1)(y-x)$. That threshold $n\ge5$
is precisely what (2) gives if one estimates $y^{n-3}/x>y^{n-4}$
using only $x<y$: the exponent $n-4$ is positive iff $n\ge5$, and
$n=4$ is exactly borderline. But $x<y$ is far from sharp when
$m>n$: equality of repunits forces $x^{m-1}\approx y^{n-1}$ with
$m-1\ge n$, so by (3) $y/x\gtrsim y^{1/n}$, not merely $>1$. That
extra factor $y^{1/n}$ — for $n=4$, $y^{1/4}$, beating the
$\varepsilon$-cost $y^{1/8}$ — is the whole gain. It is a genuine
strengthening, not a bookkeeping error: every inequality above
was re-derived and the $n=4$ exponent arithmetic checks. (Caveat:
I verified this against PI's summary of Grantham's radical bound,
not Grantham's text itself; the mathematics stands regardless of
attribution. Note the same trick cannot save $n=3$ in this triple:
(2) becomes $c/\operatorname{rad}>1/x$, useless — hence Case 2's
different triple.)

## Case 2: $n=3$, $m\ge6$ — CORRECT

$R_m(x)=y^2+y+1$. Multiplying by $4(x-1)$ and setting $u=2y+1$:
$4(x^m-1)=(x-1)(u^2+3)$, i.e.
$$4x^m=(x-1)u^2+(3x+1). \tag{4}$$
**Triple:** $a+b=c$ with
$a=(x-1)u^2/g$, $b=(3x+1)/g$, $c=4x^m/g$,
$g=\gcd((x-1)u^2,3x+1)$; positive, pairwise coprime as before,
$c$ maximal ($a=c-b<c$; $b<c$ since $3x+1<4x^m$).

**Radical (only one power of $u$):**
$\operatorname{rad}(a)\mid(x-1)u$,
$\operatorname{rad}(b)\le(3x+1)/g$,
$\operatorname{rad}(c)\mid2x$, so
$$\operatorname{rad}(abc)\le\frac{2x(x-1)(3x+1)}{g}\,u
=\frac{6x^3-4x^2-2x}{g}u<\frac{6x^3u}{g}\le6x^3u, \tag{5}$$
and grouping differently, since $2x(3x+1)=6x^2+2x\le7x^2$ for
$x\ge2$,
$$\operatorname{rad}(abc)\le\frac{7x^2(x-1)u}{g}. \tag{6}$$
**Ratio:** from (6),
$c/\operatorname{rad}\ge 4x^{m-2}/[7(x-1)u]
=4x^{m-2}u/[7(x-1)u^2]$, and $(x-1)u^2=4x^m-(3x+1)<4x^m$ by (4)
(the sketch's "$C>A$"), so
$$\frac{c}{\operatorname{rad}(abc)}>\frac{u}{7x^2}. \tag{7}$$
**Lower bound on $u$:** $m\ge6$, $x\ge2$ give
$x^m\ge32x>3x+1$, so by (4) $(x-1)u^2=4x^m-(3x+1)>3x^m$, hence
$u^2>3x^m/(x-1)>3x^{m-1}$, i.e.
$$u>\sqrt3\,x^{(m-1)/2}. \tag{8}$$
**Apply abc, $\varepsilon=1/22$:** (7), abc, and (5) give
$u/(7x^2)<K_{1/22}(6x^3u)^{1/22}$, so
$u^{21/22}<7K_{1/22}6^{1/22}x^{47/22}$. Insert (8):
$3^{21/44}x^{21(m-1)/44}<7K_{1/22}6^{1/22}x^{94/44}$, i.e.
$$x^{(21m-115)/44}<K_{1/22}\cdot\frac{7\cdot6^{1/22}}{3^{21/44}}
<5K_{1/22},$$
since $7\cdot6^{1/22}/3^{21/44}=4.495\ldots<5$ (recomputed ✓;
exponent $(21m-115)/44$ ✓). For $m\ge6$ the exponent is
$\ge11/44=1/4$ and grows linearly in $m$; with $x\ge2$ this
bounds both $x$ and $m$, hence $y$ via $y^2+y+1=R_m(x)$.
Margin note: $m=6$ needs $\varepsilon<1/11$; $1/22$ is half.
Sanity: the known solution $8191=R_{13}(2)=R_3(90)$ sits in this
case and forces $2^{158/44}\approx12.05<5K_{1/22}$, i.e.
$K_{1/22}>2.41$ — consistent, no contradiction.

## Case 4: $(n,m)=(3,4)$ — curve data all CORRECT

$x^3+x^2+x+1=y^2+y+1$, i.e. $y^2+y=x^3+x^2+x$: Weierstrass
$(a_1,a_2,a_3,a_4,a_6)=(0,1,1,1,0)$ ✓. Recomputed:
$b_2=4$, $b_4=2$, $b_6=1$, $b_8=0$, $\Delta=-19$ ✓,
$c_4=-32$, $j=32768/19$. Globally minimal since $|\Delta|=19$ is
squarefree (non-minimality at $p$ forces $p^{12}\mid\Delta$) ✓.
Bad reduction only at 19, where $19\nmid c_4$: multiplicative
($I_1$, $v_{19}(\Delta)=1$), conductor $19$ ✓.
$\#E(\mathbf F_5)=3$ ✓ (brute force: affine $(0,0),(0,4)$ plus
$\infty$; 5 is a good prime). Torsion injects into $E(\mathbf F_5)$
(standard, odd good prime), so $|E(\mathbf Q)_{\rm tors}|\mid3$;
$P=(0,0)$ has order exactly 3: tangent slope from
$(2y+1)y'=3x^2+2x+1$ is $1$ at $P$, line $y=x$ meets $E$ in
$x^3=0$, triple contact, so $3P=\infty$, $P\ne\infty$ ✓
($2P=(0,-1)=-P$). Hence torsion $\cong\mathbf Z/3$ ✓.
Rank 0 ✓: this is Cremona 19a3 (LMFDB 19.a3); conductor 19 has a
single isogeny class of 3 curves, all rank 0 in Cremona's table
and LMFDB (analytic rank also 0, Sha trivial) — isogenous curves
share rank, so "every conductor-19 curve has rank 0" is correct.
Therefore $E(\mathbf Q)=\{\infty,(0,0),(0,-1)\}$, no point with
$x\ge2$: zero solutions for $(3,4)$, unconditionally modulo the
standard rank-0 determination (3-isogeny descent / tables). This
is *not* elementary and Mathlib has no descent machinery, so for
Lean it remains a hard input, exactly as the main-agent note says.

## Round 2 verdict

- **Cases 1 and 2 are correct as reconstructed**, with all missing
  equations recovered uniquely from the sketch's constants
  (ratio $y^{n-3}/x$; $u/(7x^2)$; $u>\sqrt3x^{(m-1)/2}$; exponents
  $1/4-1/8$, $n-4.125$, $(21m-115)/44$; constant
  $7\cdot6^{1/22}/3^{21/44}\approx4.50<5$). No step assumes more
  than abc in the form $c\le K_\varepsilon\operatorname{rad}^{1+\varepsilon}$
  for coprime $a+b=c$.
- **Jay's bound is genuinely stronger than the classical one.**
  Same triple, same radical; the gain is replacing $x<y$ by
  $x<2^{1/n}y^{1-1/n}$ (forced by $m-1\ge n$), worth a factor
  $y^{1/n}$ in $c/\operatorname{rad}$, which is exactly what
  closes $n=4$. PI Round 1's "abc is insufficient, length 4
  survives" should be revised: *given* abc, length 4 vs longer is
  finite; only $(3,4)$ needed the elliptic curve, and $n=3,m\ge6$
  is closed by the completed-square triple (one power of $u$ in
  the radical is the analogous tightening there).
- **Coverage is complete:** $n\ge4$ (Case 1), $(3,4)$ (Case 4,
  unconditional mod rank-0), $(3,5)$ (Case 3, elementary),
  $n=3,m\ge6$ (Case 2). So abc ⟹ full Goormaghtigh finiteness,
  with explicit bounds in terms of $K_{1/40},K_{1/22}$.
- **What this does not do:** prove abc, bound $K_\varepsilon$
  usefully, or give a Lean route. Finiteness conditional on an
  unverified explicit abc is a conditional theorem; the wall is
  exactly where the sketch puts it — the size/validity of
  $K_{1/40},K_{1/22}$.
