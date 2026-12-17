# Round 10 — Outside-the-Box: coupled-cofactor moonshot, d=2 Padé alternatives, Richaud–Degert

Notation (Jay's, throughout): $R_M(a)=R_N(b)$, $a$ smaller base / longer
length $M$, $b$ larger base / shorter length $N$; solutions
$(a,b,M,N)=(2,5,5,3),(2,90,13,3)$. BGK's $(x,y,m,n)=(a,b,M,N)$.
No Lean, no builds; lightweight arithmetic and literature only.
Sources: `jay-roadmap-pade-banwait-h2.md`, `research-record.md` Rounds 1–2
(Beal/abc transfer verdict, Jay's Cases 1–2, vendoring measurement), BGK
full text read directly (see §2).

## 0. Headlines

1. **Moonshot: no plausible specialized construction is known, and the
   obstruction is identifiable, not vague.** The coupled cofactors make
   the equation an abc triple with *positive quality margin* (that is
   Jay's Cases 1–2), but every known mechanism that could exploit the
   margin — Vojta truncated counting, Darmon–Granville covers, Campana
   orbifolds, subspace theorem, Corvaja–Zannier power sums — needs either
   a fixed variety / fixed power sum / fixed algebraic number, or
   ramification indices whose reciprocal sum is $<1$. Here the third
   term $b-a$ (resp. $3a+1$) has index $1$: the orbifold is
   log-Calabi–Yau borderline, i.e. exactly abc, not general type.
   A "specialized height bound" with the needed uniformity *is* abc for
   this thin family. What must be beaten is not the exponent margin
   (already positive) but the **constant**: classification needs
   $K_{1/40}\lesssim 13$ (record), while the vendored explicit $K$ is a
   height-5 tower and generic abc gives no constant at all.
2. **Correction to the roadmap's BGK summary:** Proposition 2.1 alone
   does *not* give $a\le 39$. Prop. 2.1 is the small linear form
   $\Lambda$ *assuming* $a\ge 40$; $a\le39$ comes from §5.1 of BGK
   (the $N=3,d=2,n_0=1$ specialization, choice
   $m_1=\lceil 2m_0/7\rceil$, Props. 3.2+3.3+3.4, split $m_0\ge96$ /
   $m_0\le95$, exceptions $m_0=4,18$ checked directly). The good news:
   $d=2,n_0=1$ collapses §2 to a two-line identity and
   $C(k,2)=2^{\text{popcount}(k)}$, so a $d=2$-only formalization is
   genuinely much smaller than general BGK — estimate 600–1000 lines,
   dominated by Prop. 3.3's analytic upper bound, which does *not*
   collapse.
3. **Richaud–Degert: three of the six families are secretly $a$ a perfect
   square**, and that subfamily has a concrete elementary-looking
   seed + ramified-Lucas-LTE attack (sketch in §3.2, not a proof).
   No Goormaghtigh-specific RD result exists in the literature; the
   relevant precedents are Ljunggren's repunit-square theorem (whose
   proof is exactly an RD period-2 argument, per Mollin) and
   Yuan/He's Pell + Le-lemma method for H1. RD's value here is
   explicit $\varepsilon$ + seed-size control, nothing more.

---

## 1. Moonshot: coupled-cofactor height bound

### 1.1 The two shapes, as abc triples

$$a^M(b-1)-b^N(a-1)=b-a,\qquad 4a^M-(a-1)u^2=3a+1\ \ (N=3,\ u=2b+1).$$

Rewrite the first with $A=(b-1)/(b-a)$, so $A-1=(a-1)/(b-a)$ and

$$s:=A\,a^M,\qquad s-1=(A-1)\,b^N .$$

This is the cleanest statement of "coupled cofactors": $s$ is an $M$-th
power times $A$, $s-1$ an $N$-th power times $A-1$, where the cofactors
are consecutive-ish rationals of height $\approx\log b$, while
$h(s)\approx N\log b$. The cofactor height is a fraction $\approx 1/N$
of the total — negligible for large $N$, fatal-ish for $N=3$. That
fraction *is* the deficit quantified in the record's Round-1 transfer
verdict (H1/H2 fall short of the Beal master inequality by
$\approx0.013H$; H3 passes conditionally, modulo primitivity).

Quality accounting (Jay's Cases 1–2, record Round 2):

| case | $c/\mathrm{rad}$ gain | $\log\mathrm{rad}$ scale | quality margin | abc $\varepsilon$ that suffices |
|---|---|---|---|---|
| $N\ge4$ | $>b^{\,N-3}/a \gtrsim b^{\,N-4+1/N}$ | $\le 2\log a+3\log b<5\log b$ | $\gtrsim (N-4+1/N)/5$; $N=4$: $\approx0.05$ | $\varepsilon<1/20$ |
| $N=3,M\ge6$ | $>u/(7a^2)$, $u\approx2a^{(M-1)/2}$ | $\lesssim (M/2+5/2)\log a$ vs $\log c=M\log a$ | $M=6$: quality $\approx12/11$ | $\varepsilon<1/11$ |
| $N=3,M=5$ | borderline (quality $\to1$) | — | none | Runge instead (done) |

So the exponent side is already won. **What a sharpened bound must beat
is the constant, and by an enormous amount:**

- Finiteness alone: any explicit $c\le C\,\mathrm{rad}^{1+\varepsilon}$
  with $\varepsilon$ below the margin gives explicit finiteness — but
  conditional finiteness is already in hand (Cases 1–2 as implication).
  An explicit-but-huge $C$ adds nothing the lab can use.
- Classification via enumeration: record's thresholds
  $K_{1/40}\le13.07$ for $b\le10^{12}$; for $N=3$,
  $a<625K_{1/22}^4$, so even $a\le10^6$ needs $K_{1/22}\lesssim6.3$,
  and $a\le39$ is unreachable by this route for any $K\ge1$.
  A specialized height inequality would need a near-optimal constant
  ($C$ of order $10^1$, not $10^{10}$, let alone a tower) to change
  the classification picture. No height method in the literature
  produces constants anywhere near that; the Beal manuscript's margins
  ($3\times10^{-6}$ at $n=16$, record Round 1) show its constants are
  tuned to barely close, on a problem where 3-fullness confines
  exceptional primes to $a-1$. Here exceptional primes divide $u$
  (resp. $b-a$ and the cofactors) and cost $\approx\tfrac12 h$ —
  the record's $E_0\gtrsim N^{0.094}$ obstruction. The coupling does
  not confine them; it only makes $\mathrm{rad}$ *countable*.

### 1.2 Why covers / Vojta / orbifolds don't apply

- **Darmon–Granville / Faltings covers:** a Belyi cover of
  $\mathbf P^1$ branched over $\{0,1,\infty\}$ with ramification
  indices $(M,N,r)$ has genus $>1$ (for fixed exponents) only when
  $1/M+1/N+1/r<1$. Here $r=1$ (the term $b-a$, resp. $3a+1$, is not a
  power at all), so the sum exceeds $1$ always: the associated
  Campana orbifold $\mathbf P^1_{(M,N,1)}$ is not of general type,
  it is log-Calabi–Yau borderline. That borderline case *is* abc /
  Vojta's truncated-counting conjecture (Vojta 1998: abc is the
  truncated Second Main Theorem for $[0]+[1]+[\infty]$ on
  $\mathbf P^1$; the cover trick that derives truncated from
  untruncated needs ramification $\ge e$ over the divisor, which is
  what perfect powers supply and linear cofactors do not).
  https://arxiv.org/pdf/math/9806171
- **Beal comparison:** Beal exponents $\ge3$ give
  $(3,3,3)$-type orbifold data and, in the manuscript, dihedral /
  degree-12 covers whose local gains sum past the threshold *because*
  exceptional primes are confined. Goormaghtigh's indices
  $(M,N,1)$ / $(M,2,1)$ never reach the threshold; the missing
  ramification is exactly the cofactor. No choice of cover manufactures
  ramification over the $b-a$ term, because $b-a$ genuinely can be
  prime (both solutions: $b-a=3,88$; $31,8191$ prime).
- **abcde / $n$-conjecture:** expanding,
  $a^Mb-a^M-b^Na+b^N-b+a=0$ is a six-monomial relation. Vojta's
  $n$-conjecture would bound its height by the radical, but the
  monomials are far from coprime (shared factors $a,b$ everywhere),
  the conjecture is strictly stronger than abc, unproved, and
  ineffective in constant. This is the only named framework that even
  *states* what the moonshot wants; it is not a construction.
- **Zilber–Pink / unlikely intersections:** need a fixed ambient
  variety with varying special subvarieties. Fixing $(M,N)$ gives a
  curve (genus grows with $M,N$; Faltings ineffective, and the curve
  changes with the exponents). Fixing $a$ or $b$ gives an $S$-unit
  equation. Nothing is simultaneously fixed and varying in the right
  way — record Round 1 already noted this for Vojta/Zilber–Pink.

### 1.3 Subspace theorem: Corvaja–Zannier, Adamczewski–Bugeaud

The subspace theorem *does* have a real track record on
exponential Diophantine equations, but always with one side fixed:

- **Corvaja–Zannier (1998, 2002):** for a *fixed* power sum
  $u(n)=\sum c_i\alpha_i^n$, the equation $u(n)=y^q$ (and
  $F(u(n),y)=f(n)$ in Scremin's generalization) has finitely many
  solutions unless $u$ is essentially a perfect power; quotients of
  two fixed linear recurrences taking values in a finitely generated
  ring are classified. Survey: Fuchs, *Diophantine problems with
  linear recurrences via the subspace theorem*.
  https://math.sbg.ac.at/fuchsc/publ/dplrss2.pdf
  Applied here with $a$ fixed: $R_M(a)$ is a fixed power sum in $M$,
  and $R_M(a)=b^2+b+1$ is $F(u(M),b)=0$ — finiteness in $(M,b)$ for
  fixed $a$, ineffective. That is already known by elementary/Baker
  means and is not the difficulty. With $a$ varying, the power sum
  itself varies (roots $a,1$; coefficients $1/(a-1)$), the linear
  forms in the subspace application have coefficients of height
  $\approx\log a$, and the theorem gives no uniformity in the
  coefficients. The uniformity one would need is precisely a
  Padé/Baker-type bound — which exists iff $d=\gcd(M-1,N-1)\ge2$
  (BGK) and fails for $d=1$ for approximation-exponent reasons
  (§2.3 below). Subspace does not circumvent that dichotomy; it
  reproves the fixed-$a$ side ineffectively.
- **Adamczewski–Bugeaud:** subspace theorem applied to repetitions in
  the base-$b$ expansion of a *fixed* algebraic number $\xi$ in a
  *fixed* base $b$ (complexity $p(n,\xi,b)/n\to\infty$). The
  superficial resemblance — a Goormaghtigh value has all-ones
  expansions in bases $a$ and $b$ — is a trap: here the number, both
  bases, and both lengths all vary, and the short expansion has
  length $N=3$, i.e. there is no long repetition to feed the machine.
  Fixing $a$ and letting $M\to\infty$ gives numbers $R_M(a)$ that
  change with $M$, not one $\xi$. No transfer.
- **Quantitative subspace (Evertse–Schlickewei/Ferretti):** bounds the
  *number* of subspaces, still with constants depending on the linear
  forms, hence on $a$. It does not produce an $a$-uniform height
  bound, and formalizing any of it is out of the question regardless.

### 1.4 Verdict

Honest odds that a specialized Vojta/subspace/cover construction
bounds the $d=1$ core (all of H2, hardest H3) unconditionally, or
with a constant beating the abc tower usefully: **<2% as a research
direction, ~0% as a sprint item.** The coupled cofactors buy exactly
what Jay's argument already extracted — a positive quality margin
converting finiteness to abc with $\varepsilon<1/20$ — and no known
mechanism converts that margin into an unconditional or
small-constant bound without proving abc-strength statements for this
family. Keep the roadmap's "zero Lean budget" label; if anything,
downgrade to "background reading only." The one conditional upgrade
already on record (OAI master inequality $\Rightarrow$ H3 bounded
height modulo primitivity) remains the ceiling of this direction,
and it rests on unreviewed companion manuscripts.

---

## 2. Alternatives to an $a\le39$-type H1 bound

### 2.1 What BGK §5.1 actually does (read from the PDF)

BGK, *An old and new approach to Goormaghtigh's equation*, TAMS 373
(2020) 5707–5745. https://www.math.ubc.ca/~bennett/BeGhKr-TAMS-2020.pdf

- Theorem 1 (general $d\ge2$): $a<(3d)^{4N/d}$; for $N=3,d=2$ that is
  $a<6^6=46656$, **not** 39.
- §2 assumes $a\ge40$ throughout and builds
  $\Lambda=P-\bigl(\frac{a-1}{a}\bigr)^{1/d}Q$,
  $0<\Lambda<0.779\,C(n_0,d)/(d\,b)$ (Prop. 2.1), where
  $P=C(n_0,d)a^{m_0}$ is divisible by the large power $a^{m_0}$ —
  this divisibility is the whole trick (Beukers' genesis, BGK §2).
- §3: off-diagonal Padé to $(1+z)^{1/d}$ at $z=-1/a$ gives a second
  form $\delta$; Lemma 3.1 (a $p$-adic valuation computation for
  $p\mid d$) shows $PQ_1-C_0P_1Q$ is a nonzero multiple of
  $C(n_0,d)a^{m_0}$, yielding the lower bound on $|Q_1|$ (Prop. 3.2);
  Props. 3.3/3.4 are analytic upper bounds on $|Q_1|$ (Prop. 3.3 via
  the integral remainder and the function $M(\alpha,a)$,
  $\alpha=m_2/m_1$; Prop. 3.4 via term-ratio estimates, sharper when
  $a$ is large relative to $m_1m_2/(m_1+m_2)$).
- §5.1 ($N=3,d=2,n_0=1$, $a\ge40$): $m_1=\lceil2m_0/7\rceil$,
  $m_2=m_1+m_0$, $\alpha\le9/2$, $|\delta|<0.031$,
  $|Q_1|>2.477\,a^{2m_0}$ vs Prop. 3.3 upper bound. For $m_0\ge96$:
  contradiction with $a\ge40$ directly. For $m_0\le95$: Prop. 3.4
  gives $a<40$ except $m_0=4$ ($M=9$, $a\le108$) and $m_0=18$
  ($M=37$, $a=40$), both dispatched by direct check that no $b$
  satisfies the equation. Hence $a\le39$ outside those two
  explicitly-checked cases. §5.5.1 then solves $2\le a\le39$ by Magma
  integral points on $Y^2=X^3-k$ models — **that part is not
  formalizable** and is not what the roadmap proposes to port; the
  roadmap's "38 fixed-base equations" remain after the Padé half.

### 2.2 The $d=2$, $n_0=1$ collapse (why special-casing helps)

For H1 ($N=3$, $M=2m_0+1$ odd), §2 becomes elementary. With
$C(1,2)=2$, $A_0(2)=1$, $A_1(2)=\tfrac12$:

$$P=2a^{m_0},\qquad Q=2b+1=u,\qquad
\Lambda=P-\sqrt{\tfrac{a-1}{a}}\,Q,\qquad
P^2-\tfrac{a-1}{a}Q^2=\tfrac{3a+1}{a},$$

so $0<\Lambda=\frac{(3a+1)/a}{P+\sqrt{(a-1)/a}\,Q}\approx\frac{3}{4a^{m_0}}$
directly from $4a^M-(a-1)u^2=3a+1$ — no series expansion, no
$A_k(d)$ estimates, no mean-value step. Further collapses:

- $C(k,2)=2^k/2^{v_2(k!)}=2^{\mathrm{popcount}(k)}\le2k$
  (Legendre), replacing Prop. 2.2's general bound; integrality of the
  Padé coefficients (Chudnovsky's lemma in BGK §3) becomes a 2-adic
  valuation check.
- Lemma 3.1: only the prime $p=2$; the valuation computation is
  short.
- $\sin(\pi/d)=1$ in the remainder integral; Padé polynomials are to
  $\sqrt{1+z}$, explicit finite binomial sums with half-integer
  binomial coefficients — the determinant identity is pure algebra,
  remainder a 1-D real integral on $[0,1]$ (roadmap's shortcut is
  sound).
- What does **not** collapse: Prop. 3.3's upper bound
  ($M(\alpha,a)$ calculus, the $r(\alpha,u)$ estimates) and the
  final numeric optimization over $\alpha$ / split at $m_0=96$,
  plus the $m_0\le95$ finite inequality check. These are real-analysis
  and rational-arithmetic formalization, the bulk of the cost.

Estimate (design judgment, not measured): general-$d$ BGK
1200–2000 lines; $d=2,n_0=1$ only, 600–1000 lines, 6–10 checks,
with Prop. 3.3 alone plausibly 250–400. A cruder-constant variant
accepting e.g. $a\le108$ (skip the two direct checks, keep
$m_0=4$ range) or $a\le200$ (looser $M(\alpha,a)$ bounds, no
$\alpha$ optimization) might save 15–25% but leaves 107–199
fixed-base equations instead of 38 — a bad trade unless the
fixed-base solver is uniform and cheap, which currently it is not.

### 2.3 Why cheaper approximation routes fail

- **Naive Diophantine approximation is a factor 3 too weak.**
  From $u^2=(4a^{2m_0+1}-3a-1)/(a-1)$,
  $\bigl|\frac{u}{2a^{m_0}}-\sqrt{\frac{a}{a-1}}\bigr|
  \approx\frac{3}{2q^2}$ with $q=2a^{m_0}$ — worse than the
  $1/(2q^2)$ convergent threshold and far from contradicting
  Liouville for a quadratic irrational. The restricted structure
  (numerator $P$ divisible by $a^{m_0}$ in BGK's form) is essential;
  that is exactly what Padé buys.
- **Bauer–Bennett 2002** (*Applications of the hypergeometric method
  to the generalized Ramanujan–Nagell equation*, Ramanujan J. 6,
  209–270; received 2001 — presumably the roadmap's "Bennett 2001"):
  effective lower bounds for $|\sqrt{y}-p/q|$ with $q$ a power of a
  fixed integer. https://personal.math.ubc.ca/~bennett/BaB.pdf
  Here the approximated number $\sqrt{a(a-1)}$ and the restricted
  denominator base both depend on $a$; their constants/thresholds
  depend on $y\approx a^2$, so the bound controls $m_0$ in terms of
  $a$, not $a$ uniformly. BGK's contribution is precisely the
  uniformity in $a$ via the $a^{m_0}\mid P$ structure. Citing
  Bauer–Bennett does not shortcut formalization; their proof is the
  same hypergeometric/Padé machinery in less adapted form.
- **Bennett 2001** (*Rational approximation to algebraic numbers of
  small height*, J. Reine Angew. Math. 535, 1–49) and the
  **2007/2008 hypergeometric survey** are the general theory behind
  the small-height trick; neither is Goormaghtigh-specific, and
  formalizing either is strictly more work than BGK §5.1.
- **He–Yuan:** Yuan 2005 (J. Number Theory 112, 20–25) already
  solves H1 completely in the literature via Pell equations + Le's
  gcd lemma; He 2009 (Glasnik Mat. 44, 1–6) is a variant. BGK
  themselves note (§1) that Yuan/He depend essentially on $N=3$
  quadratic-field techniques. So $a\le39$ is *not* needed to close
  H1 mathematically — it is a formalization-reduction device only.
  The real comparison is: BGK $d=2$ Padé (600–1000 lines, leaves 38
  fixed-base equations, reusable for the $d\ge2$ H3 slice) vs
  Yuan/He formalization (record: Le's lemma is the entire gate;
  Pell descent + Le plausibly 800–1500 lines, closes H1 outright,
  no H3 reuse). BGK wins only if the H3-slice reuse is valued or
  Le's lemma proves nastier than Prop. 3.3. That is a judgment call
  for the PI, but "BGK too heavy $\Rightarrow$ fall back to
  Bennett 2001/2007" is **not** a real fallback; the fallback is
  Yuan/He.

---

## 3. Richaud–Degert families in H2

Setting: $N=3$, $M=2k$ even, $k\ge2$. With $D=a-1$, $X=2a^k$,
$u=2b+1$:

$$X^2-Du^2=3D+4,\qquad X=2(D+1)^k.$$

Solutions lie in finitely many orbits $\alpha_r=\alpha_0\varepsilon^r$
in $\mathbf Q(\sqrt D)$, $\alpha=X+u\sqrt D$, $\varepsilon$ the
norm-1 fundamental unit of the order $\mathbf Z[\sqrt D]$ (caveats:
$D$ need not be squarefree; if $D\equiv1\pmod4$ the maximal order is
bigger and its fundamental unit may be a half-integer — orbit
arguments must be done in the order, or the half-integer case
handled separately).

### 3.1 The six families collapse

$D=s^2+r$ for $r\in\{\pm1,\pm2,\pm2s\}$ (RD type: $r\mid4s$ in the
classical definition $D=s^2+r$, $-s<r\le s$; Richaud 1866 / Degert
1958 give explicit fundamental units and short continued-fraction
periods). Explicit norm-1 units $\varepsilon$:

| $D$ | $a=D+1$ | $\varepsilon$ | $N(\varepsilon)$ | $\varepsilon\approx$ |
|---|---|---|---|---|
| $s^2+1$ | $s^2+2$ | $(s+\sqrt D)^2=2s^2+1+2s\sqrt D$ | $1$ (base unit norm $-1$) | $4s^2$ |
| $s^2-1$ | $s^2$ | $s+\sqrt D$ | $1$ | $2s$ |
| $s^2+2$ | $s^2+3$ | $(s^2+1)+s\sqrt D$ | $1$ | $2s^2$ |
| $s^2-2$ | $s^2-1$ | $(s^2-1)+s\sqrt D$ | $1$ | $2s^2$ |
| $s^2+2s=(s+1)^2-1$ | $(s+1)^2$ | $(s+1)+\sqrt D$ | $1$ | $2s$ |
| $s^2-2s=(s-1)^2-1$ | $(s-1)^2$ | $(s-1)+\sqrt D$ | $1$ | $2s$ |

**Three of the six families are the same family: $a=t^2$ a perfect
square** ($r=-1$ and $r=\pm2s$). The genuinely distinct RD families
are $a\in\{t^2,\ s^2+2,\ s^2+3,\ s^2-1\}$. (Contrast the roadmap's
$a=s^2+1$ gate: that is $D=s^2$, $D$ a square, disjoint from RD.)

Literature context, honestly scoped:

- RD theory proper is about explicit fundamental units, short CF
  periods, and class-number-one problems in parametric families
  (Yokoi $D=n^2+4$, Chowla $D=4n^2+1$, Mollin, Biró). The
  insolubility results (Ankeny–Chowla–Hasse; Mollin: $x^2-Dy^2=\pm4t$
  insoluble for $t$ small relative to $s$ in RD fields) do **not**
  bite here: our norm is $3D+4\approx3s^2$, far above the
  $t\gtrsim s$ threshold. https://ntrg.math.unideb.hu/Biro2024Talk.pdf
- The one classical theorem proved by an RD-flavored argument on a
  repunit equation is **Ljunggren's** $(x^n-1)/(x-1)=y^2$ solution:
  Mollin notes the relevant radicand $D=k^n(k-1)=((k-1)x)^2+(k-1)$
  is RD type with CF period 2, and period 2 forces
  $(n,k,x)\in\{(1,3,1),(2,3,2),(5,3,11),(1,7,1),(4,7,20)\}$ — i.e.
  the Nagell–Ljunggren square cases. That is a precedent for the
  *mechanism* (explicit unit + seed/period constraints), not a
  Goormaghtigh result. No paper treats Goormaghtigh via RD families;
  searches for "Richaud-Degert" + repunit/Goormaghtigh return only
  the Ljunggren/Mollin line and class-number work.
- Yuan/He (H1) is the same mechanism without RD restriction:
  Pell orbits in $\mathbf Q(\sqrt{a-1})$ + Le's lemma bounding the
  orbit index. RD restriction buys explicit $\varepsilon$ and
  seed-size control $O(s^{3/2})$–$O(s^2)$ in place of Le's lemma —
  at the cost of covering only parametric $a$.

### 3.2 Sketch: $a=t^2$ in H2 via seed forcing + ramified Lucas LTE

This is a *probe*, not a proof; each step is elementary in principle
and the gaps are named. $a=t^2$, $t\ge2$, $D=t^2-1$,
$\varepsilon=t+\sqrt D$, $\alpha=X+u\sqrt D$, $X=2t^{2k}$, $k\ge2$,
$N(\alpha)=3t^2+1$. Take the orbit representative
$\alpha_0=\alpha\varepsilon^{-r}\in[\sqrt{3t^2+1},\,
\varepsilon\sqrt{3t^2+1})$, $\alpha_0=X_0+Y_0\sqrt D$, $X_0,Y_0>0$
(endpoint orbit $\alpha_0=\sqrt{3t^2+1}$ treated below).

1. **Mod-$t$ rotation.** $(X_{r+1},Y_{r+1})\equiv(-Y_r,X_r)\pmod t$
   (since $D\equiv-1$), so $t\mid X_r$ iff $t\mid X_0$ or $t\mid Y_0$
   according to $r$ parity. Seed bound
   $Y_0<\varepsilon\sqrt{3t^2+1}/(2\sqrt{t^2-1})
   <t\sqrt{(3t^2+1)/(t^2-1)}<2.1\,t$ for $t\ge2$,
   and $Y_0\ge1$, so $t\mid Y_0$ forces $Y_0=t$ or $Y_0=2t$
   ($Y_0=2t$: $X_0^2=4t^4-t^2+1$, strictly between $(2t^2-1)^2$ and
   $(2t^2)^2$ for $t\ge2$, impossible; $Y_0=t$: $X_0=t^2+1$, and
   $\alpha_0=t^2+1+t\sqrt D=\overline{(2t+\sqrt D)}\,\varepsilon$,
   i.e. this seed is the conjugate orbit of the main seed below,
   giving $X$-values $X_{-r}$ of the main orbit — same LTE step
   with $j$ replaced by negative index). Otherwise $r$ is even
   and $t\mid X_0$, say $X_0=t\tau$.
2. **Seed forcing.** $X_0^2-(t^2-1)Y_0^2=3t^2+1$ with $X_0=t\tau$
   gives $Y_0^2-1=t^2m$ and $\tau^2=Y_0^2+3-m$ where
   $m=(Y_0^2-1)/t^2\ge0$. Bound $Y_0<2.1t$ gives $m\le4$.
   $m=1$: $Y_0^2=t^2+1$, impossible. $m=2$: $\tau^2-Y_0^2=1$,
   impossible for positive $\tau,Y_0$. $m=4$: $\tau^2=Y_0^2-1$,
   likewise impossible. $m=3$: $Y_0^2=3t^2+1$,
   $\tau=Y_0$, i.e. $\alpha_0=Y_0\varepsilon$ — the endpoint orbit
   (representative $\sqrt{3t^2+1}=Y_0\in\mathbf Z$). Remaining:
   $m=0$, $Y_0=1$, $X_0=2t$, $\alpha_0=2t+\sqrt{t^2-1}$.
   (Numeric check, $t\le200$: seed orbits are exactly
   $(2t,1)$ and $(t^2+1,t)$ for most $t$, with occasional extra
   pairs, e.g. $t=11$ also $(38,3),(58,5)$ — none with
   $t\mid X_0$ or $t\mid Y_0$ beyond the two named, consistent
   with the forcing.)
3. **Lucas sequence.** $r=2j$, $Z_j:=X_{2j}/(2t)$ satisfies
   $Z_{j+1}=(4t^2-2)Z_j-Z_{j-1}$, $Z_0=1$, $Z_1=3t^2-2$, and the
   equation demands $Z_j=t^{2k-1}$, $j\ge1$. Mod $t$:
   $Z_j\equiv(-1)^j(j+1)$, so $t\mid j+1$. Size:
   $\varepsilon^{2j}\approx\alpha/\alpha_0\approx\tfrac43t^{2k-1}$
   with $\varepsilon\approx2t$ gives $j<k$ for $t\ge2$ (needs a
   clean inequality). So $t\le j+1<k+1$: $k$ exceeds $t$, no
   contradiction yet.
4. **Ramified LTE (the gap).** Need: for prime $p\mid t$,
   $v_p(Z_j)\le v_p(j+1)+C$ with $C$ depending only on $v_p(t)$
   (small), contradicting $v_p(Z_j)=(2k-1)v_p(t)$ with $j<k$,
   $k\ge2$. This is a Lucas-sequence LTE at a ramified prime
   ($p\mid t$, discriminant $16t^2(t^2-1)$ divisible by $p^2$) —
   the same shape as the lab's Round-9 ramified LTE, and standard
   Lengyel-type Lucas LTE should apply for odd $p$; $p=2$ needs
   separate care. Numeric sanity ($t\le12$, $j<60$):
   $v_p(Z_j)-v_p(j+1)$ is bounded by small constants in all cases
   tested (max 7 at $t=10,p=2,j=51$, where required exponent would
   exceed $100$). Cancellation can raise $v_p(Z_j)$ above
   $v_p(j+1)$, so the bound must be proved, not assumed — this is
   the one real lemma.
5. **Endpoint orbit.** $\alpha=Y_0\varepsilon^r$, $Y_0^2=3t^2+1$,
   $X_r=Y_0T_r(t)$ (Chebyshev). $t\mid X_r$ forces $r$ odd;
   $X_r/t\equiv\pm r\pmod t$ type expansion + same LTE + size
   $r\approx2k$ should close it; $r=1$ gives $Y_0=2t^{2k-1}$,
   contradicting $Y_0^2=3t^2+1$ mod $t^2$ for $k\ge2$.

If step 4 lands, this kills $a=t^2$ for all even $M\ge4$ — a clean
parametric H2 family, complementary to the roadmap's $a=s^2+1$ gate.
Estimate: seed forcing + rotation + size ≈150–250 lines Lean;
ramified Lucas LTE for this specific $Z_j$ ≈150–300 (reusing Round-9
patterns); endpoint ≈50. Total 350–600 lines, 3–5 checks. Odds the
sketch is completable as stated: ~60% (risk concentrated in step 4's
2-adic case and the $Y_0=t$ / endpoint bookkeeping).

### 3.3 The other RD families

$a=s^2+2$ ($D=s^2+1$), $a=s^2+3$ ($D=s^2+2$), $a=s^2-1$ ($D=s^2-2$):
$\varepsilon\approx4s^2,2s^2,2s^2$, so seed bounds are
$Y_0=O(s^2)$ and seed forcing by mod-$s$ rotation alone will leave
parametric seed families (numeric, correct orbit representatives
$\alpha_0\in[\sqrt{3D+4},\varepsilon\sqrt{3D+4})$, $2\le s\le200$:
zero seed orbits for 193/199, 185/199, 192/199 values of $s$ in the
three families respectively — the norm equation $X^2-DY^2=3D+4$ is
usually insoluble, presumably by local obstructions mod $s$ / mod
small primes — but "usually" is not a uniform argument, and the
exceptional $s$ with seeds need the LTE step anyway). Template is the same (seed classification mod $s$ +
size + ramified LTE at $p\mid a$), cost per family higher than
$a=t^2$, payoff identical in kind. Recommendation: do $a=t^2$ first
as the template; only generalize if the LTE lemma comes out in
reusable form. Also note $a=s^2-1$ with $s$ even/odd parity and
$D\equiv1\pmod4$ cases ($D=s^2+1$, $s$ even) need the maximal-order
caveat checked before any orbit claim is stated in Lean.

### 3.4 Verdict

RD is a legitimate parametric-family attack with explicit units and
one classical precedent (Ljunggren via Mollin), but it is not a
known Goormaghtigh result and it covers only thin $a$-families.
Its best immediate use is the $a=t^2$ sketch above, which is
genuinely promising because seed forcing is nearly free and the
remaining lemma is of a type the lab has already built once
(ramified LTE). Priority below BGK $d=2$ and the $a=s^2+1$ gate;
above the moonshot by a wide margin.

---

## 4. Summary for the PI

- Moonshot: exponent margin already won by Jay's abc argument;
  constant is the wall ($K\lesssim13$ needed, tower available);
  covers/Vojta/subspace/CZ/AB all need fixed data or ramification
  the cofactor term doesn't have. **<2%, zero budget stands.**
- $a\le39$: Prop. 2.1 alone doesn't give it; BGK §5.1 does, and
  $d=2,n_0=1$ collapses §2 and $C(k,2)$ but not Prop. 3.3.
  Estimate 600–1000 lines. No cheaper Bennett 2001/2007 fallback
  exists (same machinery, worse uniformity); the real alternative
  is Yuan/He + Le's lemma, which closes H1 outright at comparable
  or higher cost and no H3 reuse.
- RD: six families = four, three being $a=t^2$. No literature
  Goormaghtigh result; Ljunggren/Mollin is the mechanism precedent.
  $a=t^2$ in H2 has a concrete seed-forcing + ramified-Lucas-LTE
  sketch (one real lemma gap, named), est. 350–600 lines, ~60%
  completable as stated.
