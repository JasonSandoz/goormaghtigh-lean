# Audit: Pham Hexagon 2612.03209v1, Theorem 1.2 (`thm:goorm-m3`)

Source fetched 2026-12-19: `https://hexagonmath.org/api/v1/works/2612.03209v1/source?path=main.tex`
(1321 lines). Read in full: statement L161–181, preliminaries L244–332,
m=3 proof L735–970, Lean claims L1164–1186, refs L1189–1316.
Independent checks: `h2_wave13_pham_audit.py` / `.out` (same directory, EXIT:0).
No Lean run, no commit.

## Verdict

**Internally consistent and finite-range claims reproduced, but the theorem is
exactly as conditional as advertised — and the conditionality is wider than
"OAI Theorem 3.3" alone.** The elementary reduction, cover algebra, table
arithmetic, candidate counts, QR sieve at n=16, and direct checks at
18≤n≤66 all verify. What cannot be verified from the .tex, and is
load-bearing, is: (i) OAI26-SH Theorem 3.3 (variable-order rational-flag
spectral height inequality) in the summed "fibre-master" form
(eq:fiber-master, L304–310); (ii) Hotta 2612.02415v1 local theory
(hexagonal gain `s(q0)`, p=2 contact, p=3 contact/content and −1/2 floor,
unconditional b₂/b₃); (iii) the numerics Φ(profile), s(n), s(∞) (defined via
OAI §2.1 quadratic forms C_P, D_P, C₀ and Hotta gain optimisation, computed
in an ancillary script not reproduced in the .tex). No gap was found in the
parts that are actually proved in the paper; the gaps are all
imported-statement / imported-numerics gaps, listed in §6.

**Branch B answer: yes for n=26 and n=38, conditional on the above.**
n=2t with t=13,19; y%36=20, y≥20 is covered (in fact all y≥2 is covered).
n=26: y_max=29, so only y=20 survives the bound and it fails exact isqrt.
n=38: grouped bound y_max≤6 (≤5 by Margin growth, §4), so y≥20 is excluded
by the spectral bound alone. Yuan/He are **not** needed for this (even n).
But t=7 (n=14) is **not** covered, so Pham does not close Branch B; it would
reduce it to C7 only. And it does not make anything unconditional in our
branch: our proved `hg` (STATUS.md: cyclic `Global Shape.Local`) is not
OAI Theorem 3.3, and no adapter from one to the other is in the paper.

## 1. Statement and reduction (verified)

Theorem (L161–181): assuming OAI26-SH Theorem 3.3,
`x²+x+1 = (yⁿ−1)/(y−1)`, x>y≥2, has no solutions with even n≥16.
Combined with Yuan 2005 / He 2009 (odd n≥5) and n=4, m=3 reduces to
n∈{6,8,10,12,14}. The odd/n=4 inputs are used **only** for that combined
reduction sentence, not for even n≥16.

Ternary identity (L738–744): multiplying by 4(y−1),
`4yⁿ − (y−1)(2x+1)² = 3y+1`. Correct; `4(x²+x+1)=(2x+1)²+3`.

Lemma L747–779 (parity / mod-3 forcing / coprimality), all correct:
- (i) 2|y: x²+x+1 odd; y odd, n even ⇒ N_n(y) even. ✓
- (ii) 4|n or 6|n ⇒ 6|y. Inputs verified: prime divisors p≠3 of x²+x+1 are
  ≡1 (mod 3) (order of x mod p is 3; x≡1 gives p=3), 9∤x²+x+1 (v₃≤1;
  tex's parenthetical is terse but the fact is standard — brute-checked
  x<3000, and x≡1 mod 3 gives value ≡3 mod 9, else ≡1 mod 3);
  4|n ⇒ (y²+1)|N_n(y) (via N₄=(1+y)(1+y²)|N_n); 6|n ⇒ (y+1)(y²−y+1)=y³+1
  divides N₆|N_n. Case split on y mod 3 is correct, including
  y≡2 (mod 3) ⇒ 3|(y+1), v₃(y²−y+1)=1 exactly, so 9|N_n, impossible. ✓
- (iii) X₁=4yⁿ, X₁−Y=(y−1)(2x+1)², Y=3y+1, gcd(X₁,X₁−Y)=1. Proof uses the
  equation (p|X₁ and p|X₁−Y ⇒ p|Y=3y+1 and p|y ⇒ p|1; p=2 excluded since
  y even makes X₁−Y odd). Note this is false without the equation
  (y=10,x=2: gcd=25) — fine, it is only applied to solutions.
  L835 asserts pairwise coprimality; that follows: gcd(X₁,Y)=1 for even y
  (p|y, p|3y+1 impossible; Y odd), and a common divisor of Y and X₁−Y
  divides X₁. ✓ (derivable, not spelled out).

## 2. Cover R, degree 12 (verified algebra; optimality minor overstatement)

Preliminaries L288–299: T=U⁶, y_cov=X₁/Y, F(U)=Y·f(T)−X₁·g₀(T),
R: f=4(T−1), g₀=T², f−g₀=−(T−2)², d=12,
(E₀,E₁,E_∞)=((6),(2⁶),(12)) outside six simple points over T=1.
Decoded and checked: y_cov=f/g₀=4(T−1)/T².
- y_cov=0: T=1 (U∈μ₆, six simple points — these "measure" X₁) and T=∞
  (f/g₀∼4/T; U=∞ one point, e=6). Profile 1⁶6.
- y_cov=1 (X₁=Y): f=g₀ at T=2 double; U⁶=2, six points e=2. Profile 2⁶.
  Hence D_{E₁}(1)=6, D_{E₁}(2)=0 — the "2-full free fibre" matching the
  square (2x+1)².
- y_cov=∞ (Y=0): T=0, pole order 2 in T = 12 in U. Profile (12).
  D_{E_∞}(1)=11.
Degree sums 12/12/12, r₀+r₁+r_∞=7+6+1=14=d+2. ✓
Polynomial in U: −(X₁U¹²−4YU⁶+4Y), degree 12 for X₁≠0. ✓

Prop. L782–829 (RH optimality): d≥12 and D_{E₁}(1)+D_{E_∞}(1)≥d+5≥17 for a
genus-0 **Belyi** cover with six simple points over 0 and e≤2 over 1.
Proof correct given Belyi (ramification only over 0,1,∞; equality
r₀+r₁+r_∞=d+2). Two caveats, neither load-bearing for the bound:
(a) Belyi hypothesis is essential — with extra ramification the RH
inequality direction defeats the argument; R itself is Belyi.
(b) "equality attained precisely by R" overstates what is proved: RH gives
the profile (1⁶6,2⁶,12), not uniqueness of the cover/equations.

Archimedean (L836–847): y_cov=4yⁿ/(3y+1) ≥ [4/(3+1/y_min)]·y^{n−1};
at y_min=2,n=16: ≥37,449>37,000>8 ✓. |f/g₀|≤8 on |T|=1, so no root with
|T|=1. T-roots of y_cov·T²−4T+4=0 have |T|²=4/y_cov exactly (tex bounds
≤8/y_cov, factor-2 loose, safe) and discriminant 16−16y_cov<0, so T,U
nonreal. ε_∞^{(R)}(n,y_min)=6log(1+δ^{1/6})+δ,
δ=(6+2/y_min)/y_min^{n−1}, correctly bounds
½Σ_U log(1+|U_min|²) (12 roots, |U|²=|T|^{1/3}) plus circle excess
log(1+8/y_cov)<δ, **given** the fibre-master definition of ε_∞.
Note ε is not negligible in the unforced class: ε(16,2)=1.313,
ε(26,2)=0.445, ε(22,2)=0.692 (in C₀); forced ε(16,6)=0.092.
"no root P_U rational over Q" (L838) is asserted from |T|≠1; what
"rational P_U" means in Hotta's hexagonal setup is not defined in the tex
— imported (see §6, G2).

## 3. Local classes and master inequality (algebra verified; local bounds imported)

Fibre-master (L304–327), asserted from OAI Thm 3.3 + Hotta §4: summed over
the d=12 roots,
Σ_p (Σ_U (G_v(U)+δ_v(U)) − w_v h(α_v)) log p
≤ log max(|X₁|,|Y|) + ε_∞ + 12(¼log3 + Φ),
with good-prime (p≥5) rules: p|X₁, v_p=k: six simple points gain
≥ s(q₀)k − 6λ(1−k/q₀)₊, unmeasured e∈E₀ costs ≤λ(e−k)₊;
p|(X₁−Y) resp. p|Y: zero-weight cost ≤λD_{E₁}(k) resp. λD_{E_∞}(k);
p∈{2,3}: unconditional zero-weight (b₂,b₃)=(36λ,18λ) for R.
λ=(1/a−1/b)/R*, R*=(1−1/L)+(1/a−1/b) for profile (L,a,b) (order 1 on
[1,a)∪[b,L), order 2 on [a,b)); Φ=(C_P+D_P+C₀)/(2R*); s(q₀)=3(g₀*+g₁*)
hexagonal gain, nondecreasing in q₀, finite limit s(∞).

Application (L857–909), class by class:
- p≥5, p|y: v_p(X₁)=n·v_p(y)≥n>6; gain s(n)·n·v_p(y) log p, e=6 point
  defect (6−n)₊=0. This uses q₀=n and k=n·v_p(y)≥q₀ so the
  6λ(1−k/q₀)₊ defect vanishes. **Why q₀=n is admissible** (derivative
  bound d₁=1−1/q₀ at the six simple points) is not explained in the tex —
  Hotta §4 input (G3).
- p≥5, p|(2x+1): v_p(X₁−Y) even ⇒ if p∤(y−1), k≥2, D_{E₁}(2)=0.
  Overlap p|(y−1) and p|(2x+1): then k≥3, actual defect 0; tex's bound
  via y−1 below still valid (conservative). ✓
- p≥5, p|(y−1): cost ≤6λ log p ≤6λ·v_p(y−1) log p. ✓ (D_{E₁}(1)=6.)
- p|Y: cost ≤11λ·v_p(Y) log p. Note p|Y=3y+1, y even ⇒ Y odd, Y≡1 mod 3,
  so p≥5 automatically. ✓
- Primes dividing none of X₁,X₁−Y,Y: zero weight ≥0 (imported rule).
  Pairwise coprimality (§1) prevents double-counting across classes,
  except the harmless conservative overcount: 6λlog(y−1) includes the
  p=3 part when 3|(y−1) (unforced class) on top of β₃ — an overestimate
  of cost, hence safe.
- p=2 (2|y forced): m₂=v₂(4yⁿ)=n·v₂(y)+2≥n+2. Hotta §4.5: contact
  m₂−3, loss ≤(s(n)+18λ/(n+2))log2 vs ideal s(n)n·v₂(y)log2 (pattern:
  contact shift 3 costs s(n); defect 6λ·3/m₂≤18λ/(n+2) at v₂(y)=1);
  unmeasured e=6 roots: v₂(1/U)=(m₂−2)/6≥8/3>2=1+v₂(6), zero wild defect
  (v₂(1/U) formula checks: v₂(y_cov)=m₂, f/g₀∼4/T ⇒ v₂(T)=2−m₂).
  β₂(n)=(2+s(n)+18λ/(n+2))log2, the 2log2 from log X₁. This is much
  sharper than unconditional b₂=36λ — entirely Hotta §4.5 (G4).
- p=3 unforced (4∤n,6∤n): β₃=18λlog3, Hotta unconditional b₃. Covers
  3|y, 3|(y−1), 3∤both alike — needs b₃ truly unconditional (G4).
- p=3 forced (3|y): m₃=n·v₃(y)≥n; contact m₃−3/2, content 3/2, loss
  ≤max(0, 3s(n)/2+9λ/n−3/2)log3 (pattern: shift 3/2 costs 3s/2, content
  returns 3/2, defect 6λ·(3/2)/n); **plus** unmeasured-root floor
  6·½λlog3=3λlog3 from Hotta Eq. (2.4)
  v₃(∂s)≥min(−1/2, 1/2+v₃(∂V)), despite v₃(1/U)=m₃/6≥8/3>2=h₃.
  β₃(n)=[max(0,3s(n)/2+9λ/n−3/2)+3λ]log3. The −1/2 floor is
  load-bearing at n=16 (§5 sensitivity) and is pure Hotta input (G4).

Master inequality (L897–906) algebra verified:
s(n)n·log y − β₂' − β₃ − 6λlog(y−1) − 11λlog(3y+1)
≤ 2log2 + n·log y + ε + 12(¼log3+Φ), and
6λlog(y−1)+11λlog(3y+1) < 17λlog y + 11λlog(3+1/y_min), giving
**((s(n)−1)n − 17λ)·log y < 12(¼log3+Φ) + β₂(n) + β₃(n)
+ 11λlog(3+1/y_min) + ε_∞^{(R)}(n,y_min)**,
y_min=6 forced, 2 unforced. ✓ signs, 17=6+11, β₂ absorbs 2log2.
Table's "Margin"=(s(n)−1)n−17λ and "C₀^{(R)}"=RHS total are not explicitly
defined in the tex; this identification is confirmed by reconstruction
in §4. Minor: L906–907 says "eight rational profiles"; the m=3 table uses
three distinct profiles. Presumably eight tried across the paper.

## 4. Constants, finite range, n≥68 (internal consistency verified; Φ,s not derivable from tex)

Script §1–2. λ exact from profile; s(n) inferred from Margin; Φ implied
by C₀ via the master RHS:
- n=16, (5.0,2.1,3.8), forced: λ=0.210292, s(16)=1.249713,
  β₂=2.398293, β₃=1.234549, ε=0.091844, implied Φ=−0.195910,
  Margin=0.42045, C₀=7.336, exp(C₀/Margin)=37,805,774 vs tabulated
  y_max=37,812,042 (difference within rounding of Margin/C₀; note
  y_max=6·6,302,007 exactly, so the boundary candidate itself is
  included in the sieve — and §5 extends the sieve to y≤10⁸ with
  0 survivors, so boundary rounding is not fragile).
- Profile (4.5,1.9,3.8) rows n=18,20,22,26: λ=0.252809,
  s=1.294603/1.295807/1.296697/1.297901 (increasing, as L285 requires),
  implied Φ=−0.246330/−0.246317/−0.246290/−0.246306 — spread 4.0e-5,
  exactly the rounding tolerance of C₀ (0.001/12≈8e-5). **Strong internal
  consistency**: one Φ per profile reproduces forced and unforced rows
  with their very different β₃ (1.45 vs 5.00) and ε.
- n=24, (4.5,1.8,3.8): λ=0.273224, s(24)=1.316133, implied Φ=−0.263530.
- Implied Φ values are same sign/magnitude as the three Hotta cross-check
  values quoted L330–332 (−0.2026, −0.2946, −0.2239). But Φ and s(q₀)
  themselves are **not** recomputed: C_P, D_P, C₀, g₀*, g₁* are defined in
  OAI26-SH §2.1 / Hotta §§2–3, absent from the tex. The "55-digit"
  ancillary script (L236–238, L906) was not part of the fetched source.
- exp(C₀/Margin) floors match tabulated y_max at n=18 (1731.76→1731),
  20 (99.63→99), 22 (210.96→210), 24 (13.10→13), 26 (29.49→29);
  candidate counts floor(y_max/step) match every row
  (6,302,007; 288; 16; 105; 2; 14).
- Coverage: even n∈[16,66] (26 values) partition exactly into single rows
  16,18,20,22,24,26 + forced group {28,30,32,36,40,42,44,48,52,54,56,60,
  64,66} + unforced group {34,38,46,50,58,62}. No n missing. Totals:
  288+16+105+2+14+0+9=434; +6,302,007=6,302,441 ✓ as claimed L912.
- Grouped forced row: Margin≥4.233, C₀≤7.533 ⇒ y≤5.93<6 ⇒ 0 candidates
  of 6|y ✓ (reconstructed Margin at n=28 from s(28)≥s(24): ≥4.207,
  consistent with ≥4.233 given s increasing).
- Grouped unforced row: Margin≥6.16, C₀≤11.88 alone gives y≤6 for each
  of 6 values, i.e. ≤18 candidates, not the claimed 9. Using Margin
  growth (s(n)≥s(24)=1.316133 at fixed profile, Margin≥(s(24)−1)n−17λ)
  with C₀≤11.88: y≤7,5,3,2,2,2 at n=34,38,46,50,58,62 ⇒ candidates
  ≤3+2+1+1+1+1=9 ✓. So the 9 is reconstructible, but only with the
  monotonicity argument the tex does not spell out; per-n values are in
  the ancillary script, not the table.
- n≥68 exclusion: profile (4.5,1.8,3.8), y_min=2, uniform β₃=18λlog3,
  s(∞) in β₂. Tex: RHS/Margin at n=68 is 0.683151<log2=0.693147 and
  strictly decreasing. Table bounds C₀≤11.66, Margin≥17.06 give ratio
  ≤0.683470 ✓ consistent. Monotonicity is sound **given** s(n)
  nondecreasing with s(24)>1 (Margin increasing), ε decreasing, RHS
  otherwise frozen — but it needs the actual value s(∞) for the uniform
  β₂, which is not in the tex (implied s(68)≥1.319188 from Margin≥17.06).
  Safety margin: C₀ could grow by 17.06·log2−11.66=0.165 before y=2
  stops being excluded. Not razor-thin, but Φ/s(∞) errors feed straight in.
- Remark L923–925: n=14 margin −0.0982 (profile (5.0,2.2,3.8)) — trend
  consistent with Margin(16)=+0.420 on a different profile; not
  independently checked (needs s(14), Φ of that profile).

Sensitivity at n=16 (script §7) — why the imported numerics matter:
d(log y_max)/dΦ=12/0.42045=28.5 (Φ error +0.01 ⇒ y_max ×1.33);
s(16) error −0.001 ⇒ Margin 0.404, y_max ×1.99; s error −0.0263 ⇒
Margin≤0, no bound at all. p=3 floor term 3λlog3=0.693 in C₀: doubling
it ⇒ y_max ×5.20, omitting ⇒ ×0.192. 6|y forcing saves
18λlog3−β₃=4.159−1.235=2.924 in C₀ (y_max factor 0.001) — the mod-3
forcing lemma is doing heavy lifting. None of this is an error; it means
the finite range is only as good as Hotta/OAI local bounds + Φ,s numerics,
while the sieve itself (§5) has enormous slack.

## 5. Sieve and finite verification (reproduced independently)

Tex claim L912–916: 434 pairs 18≤n≤66 checked by exact Python isqrt;
n=16, 6,302,007 candidates (6|y, y≤37,812,042) by deterministic C QR sieve,
26 odd primes 5≤q≤107, "conservatively retaining 0 mod q", self-tested on
(5,2,3,5),(90,2,3,13), 0 survivors, 0.01s; also y≤2000 for 18≤n≤66.

Independent reproduction (script §5, pure Python, no C code used):
- Condition: solution ⇒ 4N₁₆(y)−3=(2x+1)², so 4N₁₆(y)−3 must be a
  quadratic residue mod q (including 0) for every q. Sieve y=6k,
  k=1..6,302,007, over the 26 primes 5..107 (π(107)−2=26 ✓).
  **0 survivors**, already 0 after q=101. Alive counts: q=17 is the
  killer (only 1/17 residues allowed; 543,950→31,994), then
  97:→1, 101:→0. Extended sieve to y≤99,999,996: still 0 survivors.
- Exact isqrt superset check: even 18≤n≤66, even 2≤y≤2000: no solutions
  (covers all 434 tabulated pairs and the tex's y≤2000 sweep). Known
  solutions (5,2,5),(90,2,13) pass isqrt ✓ — note these have odd n, so
  as a sieve self-test they only exercise the QR predicate, not the
  n=16 enumeration; our independent enumeration removes that concern.
- "retaining 0 mod q" is ambiguous in the tex (value ≡0 vs y≡0); under
  the natural reading (0 is a QR, retained) the claim reproduces exactly.
  The C code itself was not fetched/audited; it is not needed given the
  independent sieve.
- No probabilistic primality is involved in the m=3 finite range
  (Sorenson–Webster / Pocklington in the abstract belong to Thm 1.3).

## 6. Gaps / dependencies (numbered)

- **G1. OAI26-SH Theorem 3.3** (variable-order rational-flag inequality):
  assumed, statement not reproduced. The fibre-master eq. L304–310 —
  summation over 12 roots, flag weights w_v, heights h(α_v), defects
  δ_v, envelope/clipping — is asserted "by Thm 3.3 and Hotta §4".
  In particular **stability/admissibility of the chosen weights**
  (active at p|y, zero elsewhere) is never checked in the m=3 section
  (contrast Thm 1.3, where a stability lemma is stated). If Hotta §4
  provides this generically for covers C₆/R, the tex does not say so
  explicitly for R.
- **G2. Hotta 2612.02415v1 framework**: hexagonal metric, targets μ₆,
  S₀=½log(2/√3), S₁=½log(2√3), gain g_j*(q₀), s(q₀), "rational P_U",
  cover R itself (intro: "cover R of Hotta"). All imported.
- **G3. Good-prime gain scaling**: s(n) with q₀=n, defect
  6λ(1−k/q₀)₊, zero-weight ≥0 at unramified points, unmeasured cost
  λ(e−k)₊. Imported (Hotta §4 / prelim L317–322 stated without proof).
- **G4. p=2,3 local bounds**: unconditional (b₂,b₃)=(36λ,18λ) for R
  (Hotta §4.4, h₂=3,h₃=2); p=2 contact m₂−3 + wild threshold 1+v₂(6)
  (Hotta §4.5); p=3 contact m₃−3/2, content 3/2, and the −1/2-per-root
  floor on six unmeasured roots (Hotta Eq. 2.4). These give β₂,β₃ and
  are load-bearing (§4 sensitivity). The tex's derivations from them
  (loss patterns, v₂(1/U), v₃(1/U)) check out arithmetically.
- **G5. Numerics Φ, s(n), s(∞)**: 55-digit ancillary computation not in
  tex; only internal consistency (§4) is checkable from the source.
  Table Margin/C₀ rounded; grouped rows give bounds only; s(∞) value
  needed for n≥68 uniform β₂ is not stated.
- **G6. Ancillary finite-verification code** (C sieve, Python certs):
  not in tex; independently reproduced here (§5), so this gap is closed
  for m=3 by this audit, conditional on the y_max bound.
- **G7. Lean formalisation** (L1164–1186): claims formalisation of
  algebraic identities, m=3 arithmetic lemmas, RH inequality, and
  "end-to-end conditional assemblies … parameterized explicitly by the
  spectral height cutoffs and finite verification predicates"
  (Lean v4.33.1, no sorry/native_decide). By its own description it does
  **not** formalise Thm 3.3, Hotta local bounds, Φ/s numerics, or the
  sieve. Not audited here (no Lean per task); the claim as stated is
  modest and consistent with the proof structure.
- **Not dependencies for even n≥16 / Branch B**: Yuan 2005, He 2009
  (odd n), n=4 elliptic curve 19.a3 rank 0 (LMFDB), OAI Thm 10.2 /
  EMW Lemmas 15.11–15.12 (Thm 1.3 only), abc/Vojta/Beal paper
  (explicitly unused, L135–136).

## 7. Branch B consequence

Branch B (plan.md/README): y≡20 (mod 36) [so 4|y, y≡2 mod 3], t≡1 (mod 6),
n=2t. Pham covers every even n≥16, all y≥2, conditional on G1–G5.
- t=13, n=26: 4∤n, 6∤n ⇒ unforced class, consistent with 3∤y.
  y_max=29 ⇒ y%36=20, y≥20 leaves y=20 only; exact isqrt: not a solution
  (script §6; also y=20 mod 36, y≤200,000 sanity sweep, no solutions).
  **Covered.**
- t=19, n=38: unforced class; grouped bound y_max≤6 (≤5 reconstructed)
  ⇒ y≥20 excluded by the bound alone, no finite candidate.
  **Covered.**
- All t≡1 (mod 6), t≥13 (n≥26) likewise covered, including t=25 and the
  pronic/closed_small_B remainder — **if** G1–G5 are accepted.
- t=7, n=14: not covered (Margin<0 there). C7 remains the sole Branch B
  curve under Pham; C13/C19 (and their GRH/kerψ labels) would be bypassed
  only by importing Pham's conditional inputs, which are different from
  our proved hg and from GRH — a new labelled hypothesis
  (OAI Thm 3.3 + Hotta local + Φ/s numerics), not a discharge.

## Files

- `h2_wave13_pham_audit.py` — independent checks (table reconstruction,
  grouped-row bound, elementary lemmas, cover/RH, isqrt sweep, QR sieve
  + extension to 10⁸, Branch B, sensitivity).
- `h2_wave13_pham_audit.out` — output, EXIT:0.
