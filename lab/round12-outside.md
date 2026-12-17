# Round 12 — Outside-the-Box: alternative H1 routes / shortcuts

No Lean checks run, nothing submitted, no clone/build. Sources: memory,
`research-record.md`, `lab/round11-*.md`, `lab/alpoge-h1-scan.md`,
`lab/he-2009-glasnik-44-1-1-6.txt`, BGK text `lab/BeGhKr-TAMS-2020.txt`
§5.5.1, plus web verification of Bugeaud–Shorey / BHV / Nagell–Ljunggren
statements (surveys/abstracts only; Gemini-style claims not trusted).

Notation (Jay): `R_M(a) = R_N(b)`, `a` smaller base / longer length `M`,
`b` larger base / shorter length `N`. H1: `N = 3`, `M` odd `>= 5`,
`a >= 3` (`a = 2` done on main), Runge discharges `M in {5,7,9,11,13}`,
residue `M >= 15`. Desk flipped: `x = b, y = a, n = M`.
Equation and transforms used throughout, `u = 2b+1`:

```
b^2 + b + 1 = R_M(a),        4a^M = (a-1)u^2 + (3a+1).        (E)
```

Trivial solutions of (E) for **every** `a`: `M = 1, u = 1` (`b = 0`) and
`M = 3, u = 2a+1` (`b = a`). Any finisher must use `M >= 5` essentially;
in particular there is no local/congruence obstruction at any prime
(Round 11 fixed-base §0), which kills several ideas below before they start.

## 0. Ranked alternatives (expected H1 leaf value)

Leaf value = probability-weighted narrowing of the open leaf
`R1.H1.R2.H2`, conditional closures discounted by how honest/checkable
the labelled hypothesis is. "Kill" = do not budget.

| Rank | Route | Value if it lands | Odds / cost | Verdict |
|---|---|---|---|---|
| 1 | **Bugeaud–Shorey family-H re-packaging of the Le gate (§1)** | Prime-power `a` dead conditional on a named published theorem (vs obscure Le); with BGK `a<=39` residual 37 → 19 bases, possibly → 14; if the `omega(a)>=2` half is also in BS/Le-1999-corrected, full conditional H1 closure with better provenance than Le-split | Paper gate 0 checks; fit verified below for prime powers; exact BS conclusion + composite case **unverified** | **Do the paper gate first** |
| 2 | BGK `a<=39` + elliptic residual triage, `a=5` Skolem pilot (§2, §6) | Unconditional chips: `a=5` closed (paper proof exists, Round 11); other bases narrowed `M >= 131/2181/2741` etc. No closure | `a=5` formalisation ~70%; 111 Mordell curves, rank/integral-points not in Mathlib | Continue as planned; rank-0 triage on paper only |
| 3 | Labelled Alpöge abc / Goormaghtigh-bound leaf (§3) | Finiteness bookkeeping only; tower constant; **strictly weaker than existing Le-split** | Zero CPU; desk-acceptance / reputation risk | Citation in a note, **not** an H1 reduction file |
| 4 | Nesterenko–Shorey `M>=25` labelled split | Residue `M>=15` → `M>=25`; finite `M<=23` check is astronomically/kernel infeasible at Runge ceilings | Zero CPU as leaf | Bookkeeping only, low value |
| 5 | BHV primitive-divisor as labelled black box (§4) | Bounds Lucas index in fixed-`a` descent cases | Derivation + `t<=30` exceptions + class-number gate; BS (§1) is BHV already packaged | Kill as separate route |
| — | Yuan/He re-derivation (§5) | Nothing new: Pell/continued-fraction half already proved (`pell1.lean`) | — | Kill |
| — | Primitive divisor + size, Bang/Zsigmondy/Stewart (§4) | No contradiction; size gap is exponential | — | Kill |
| — | Catalan/Mihailescu, Ljunggren/Nagell–Ljunggren (§7) | Wrong equation shape | — | Kill |
| — | Banwait wholesale port (§6) | Zero discharge (`a=2` done); template value only for `a=5,8,33,37` descent | 1,850–1,950 lines for nothing | Kill port, keep template |
| — | Modular/Frey, Skolem/Strassmann, congruence/Jacobi thinning | Expert-months / non-effective / 0% ceiling (Round 11) | Lean ~0% | Kill |

## 1. Bugeaud–Shorey re-packaging: the Le gate in named-theorem form

This is the one genuinely new observation of this round. (E) is a
generalized Ramanujan–Nagell equation, and its two trivial solutions put
it **exactly** in Bugeaud–Shorey's exceptional family H. Verified
algebra below; the remaining gap is bibliographic (exact BS conclusion),
not computational.

BS (J. Reine Angew. Math. 539 (2001), 55–74), as restated in surveys:
for coprime `D1,D2 > 0`, prime `p` with `gcd(D1*D2,p)=1`,
`lambda in {1, sqrt2, 2}`, the equation

```
D1 x^2 + D2 = lambda^2 p^y
```

has at most one positive solution, except for a short explicit list and
families `F, G_lambda, H_lambda`, where

```
H:  D1 s^2 + D2 = lambda^2 p^r,   3 D1 s^2 - D2 = -lambda^2
    (two solutions (x,y) = (s,r) and (3s,3r)-type).
```

BS is BHV-dependent (primitive divisors of Lucas/Lehmer sequences,
Bilu–Hanrot–Voutier, same journal volume, 75–122: every `t > 30` term
has a primitive divisor). He 2009 already flags BS as the correct
version of Le 1999's erroneous `omega(a) > 1` claim, and BS also wrote
directly on Goormaghtigh (Pacific J. Math. 207 (2002), 61–75).

### 1.1 Prime-power `a = p^e`: exact fit, all parities

Divide (E) by the power of 2 that makes `D1,D2` coprime:

- `a` even, `a = 2^e`: `(a-1)u^2 + (3a+1) = 4*2^{eM}`,
  `lambda=2`, `gcd(a-1,3a+1)=gcd(a-1,4)=1`. H-check `s=1, r=e`:
  `(a-1)+(3a+1) = 4a = lambda^2 p^r`;
  `3(a-1)-(3a+1) = -4 = -lambda^2`. ✓
- `a = p^e` odd, `a = 3 (mod 4)`:
  `((a-1)/2)u^2 + (3a+1)/2 = 2 p^{eM}`, `lambda=sqrt2`,
  `gcd = 1` since `D2 - 3D1 = 2` and `D1` odd. H: `D1+D2 = 2a`,
  `3D1-D2 = -2`. ✓ (e.g. `a=3`: `u^2+5 = 2*3^M`, solutions
  `(u,M)=(1,1),(7,3)`.)
- `a = p^e` odd, `a = 1 (mod 4)`:
  `((a-1)/4)u^2 + (3a+1)/4 = p^{eM}`, `lambda=1`,
  `gcd=1` since `D2-3D1=1`. H: `D1+D2=a`, `3D1-D2=-1`. ✓
  (e.g. `a=5`: `u^2+4=5^M`, the Round 11 pilot equation.)

In each case the H-family's two solutions are exactly `M=1` and `M=3`.
**If** BS's conclusion in family H is "precisely these two solutions"
(surveys phrase the `x^2+D=p^n` analogue that way; I did not verify the
`D1,D2,lambda` wording from the paper itself), then prime-power `a`
has no solution with `M>=5`, conditional on one named published
theorem. That is precisely the hard core Round 6 identified
("prime-power `a` is the hard core; Le ⟺ nonexistence there"), obtained
without Le 2002's text.

Small-case audit still owed: `D1=1` cases (`a=3,5`), `D1*D2 in {1,3}`
special classes in BS Lemma 1, and the explicit exception list
(e.g. `(lambda,D1,D2,p)=(2,13,3,2)` is **not** ours; `a=4` gives
`(2,3,13,2)`) must be checked tuple-by-tuple. None of the listed
exceptions I saw matches our parametric family, but this is a
paper-gate item, not a verified fact.

### 1.2 Composite `a`: the gap, quantified

- `a` odd, any `omega(a)`: same divisions give
  `D1 u^2 + D2 = a^M` (`a=1 mod 4`) or `= 2a^M` (`a=3 mod 4`) with
  `D1,D2` coprime and coprime to `a`. BS's abstract covers
  `D1x^2+D2 = k^n`, `k` odd coprime to `D1D2`: at most
  `2^{omega(k)-1}` solutions under a necessary-and-sufficient
  condition; solutions split into `2^{omega(k)-1}` classes
  (BS Lemma 1), `M=1,3` in one class. **If** the bound applies as
  stated, `omega(a)=2` odd `a` is also dead (two trivial solutions
  exhaust the bound); `omega(a)>=3` is not (bound `>=4`), and whether
  family H is exactly where the "condition" fails — which would
  change the count — is unverified.
- `a` even, `omega(a)>=2`: **does not fit**. `4a^M` has 2-adic
  exponent `2+eM` with `e=v2(a)`, not of the form `lambda^2 k^M`
  for odd `k`, and BS's `k`-version needs `k` odd. This is a real
  formula-level gap, not a citation gap.
- `omega(a)>=2` in general is what Le 1999 claimed impossible
  (erroneous as stated; BS = correction per He) and what Le 2002
  forces (`gcd(b,a)>1`, `a` ∤ `b`, i.e. with the proved Pell split
  `a|b` or `a|b+1`, contradiction). Whether BS Pacific 2002 proves
  the `omega>=2` half directly is unknown to me.

Arithmetic consequence, conditional on §1.1 + BGK `a<=39`:
residual bases `a in [3,39]` drop from 37 to the 19 with
`omega(a)>=2`: `6,10,12,14,15,18,20,21,22,24,26,28,30,33,34,35,36,38,39`.
If the odd `omega=2` bound also holds, odd residual vanishes
(`15,21,33,35,39` dead; no odd `omega>=3` below `3*5*7=105`), leaving
14 even composite bases. That is a strictly better labelled-leaf
decomposition than Le-split **if** the BS wording checks out, because
each leaf is a standard named theorem and the remaining leaf is a
finite explicit base list. It still closes nothing unconditionally:
BS rests on BHV, formalising either is a research project, and the
desk may value a Le leaf and a BS leaf identically (both unproved
in-file). Expected value is therefore in provenance + decomposition,
not in closure probability. Odds the prime-power fit survives exact
statement audit: ~75%. Odds BS alone (no Le) closes all `a`
conditional: <30% (even composite gap).

**Paper gate (0 checks, do before any Lean):** obtain BS 2001
Theorem 1 exact wording (surveys: Bérczes–Pink 2014; Le–Soydan survey
arXiv:2001.09617; Hoque restatement) and BS Pacific 2002 statement;
check (i) family-H conclusion is exactly-two, (ii) exception list vs
our tuples incl. `a=3,4,5,8`, (iii) odd composite `omega=2` bound,
(iv) even composite route or its absence. Kill criterion: family H
conclusion is only "at most two in each class" with classes not
controlled for `omega=1` — then §1 collapses to Le-equivalent
bookkeeping and should not replace the packaged Le-split.

## 2. Elliptic curves: only after fixing `a`; `M mod 3` is not a uniform route

BGK §5.5.1 (read directly): for fixed `a` (BGK's `x`), write
`M = 3κ+δ`, `δ in {0,1,2}`:

```
Y^2 = X^3 - k,  X = 4(a-1)a^{κ+δ},  Y = 4(a-1)^2(2b+1)a^δ,
k = 16(3a+1)(a-1)^3 a^{2δ}.
```

Magma `IntegralPoints` over `2<=a<=39`, all `δ`, finishes BGK's
residual; note the extra integral points at `(a,δ)=(19,2),(26,2),(27,2)`
that do **not** lift to Goormaghtigh solutions — integral points alone
are not the answer, the divisibility `4(a-1)a^2 | X` plus
`X = 4(a-1)a^t` shape is. So:

- **Per `M mod something`, `a` free: kill.** Fixed `M` curve
  `b^2+b+1 = R_M(a)` is hyperelliptic of genus `~(M-1)/2`
  (`M=15`: genus 7); `M` unbounded means no finite curve list,
  Chabauty needs rank < genus per curve with no uniform rank control,
  and Mathlib has no Chabauty/Coleman/integral-points API. The
  `M mod 3` trick works only because fixing `a` turns `a^M` into
  `(a^κ)^3` times a constant.
- **Fixed `a in [3,39]`, 111 Mordell curves `Y^2=X^3-k`: triage only.**
  A rank-0 subset would have torsion-only integral points and might
  admit elementary descent (the only Lean-plausible slice); rank>=1
  curves need elliptic logarithms (Magma), not formalisable here.
  I have no rank data for the 111 curves — that computation (PARI/
  Magma, neither available per Round 11) is a paper/computational
  gate, and even a favourable rank-0 count chips bases one at a time.
  Combined with §1, the bases that would actually need this are the
  19 (or 14) composite ones, which is the right shortlist to triage.
- Labelling all 111 Magma integral-point lists as leaves: honest but
  worse than one Le/BS leaf — 111 unproved computational claims,
  each needing the exact point list transcribed correctly. Kill as
  bookkeeping; keep as literature citation inside BGK route.

## 3. Alpöge labelled leaf: honest, zero CPU, negative-to-low value

From `alpoge-h1-scan.md` / Round 11 Alpöge (not re-derived):
explicit abc at `ε=1/20` with `K = tower 3 318 = 2^(2^(2^318))`
discharges our `AbcNat 20` in principle; `GoormaghtighBound T` gives
effective finiteness with height-3+ tower `T`; closures are
2,511–7,093 files, desk-infeasible, Lean v4.34.1 vs pin v4.33.1,
Apache-2.0 with NOTICE attribution.

Value/risk as a labelled leaf, honestly:

- As an **H1 reduction file: kill.** A leaf "classification below
  tower `T`" or "`∃B` bound via abc" is strictly weaker than the
  already-packaged Le-split (which closes H1 conditional on Le) and
  weaker than §1's BS decomposition. It narrows no base, no `M`, no
  residue class. Risk: desk reads it as importing an external
  mega-proof by citation to simulate progress; also statement/version
  mismatch (`naturalRadical` vs our `rad` is fine, but the bridge
  file is at v4.34.1) invites transcription error for zero gain.
- As **citation/backstop in a desk note: keep.** "Effective
  finiteness and explicit abc are now kernel-checked externally;
  our conditional `AbcNat 20` theorem is dischargeable in principle,
  constants are towers" is true, useful provenance, zero CPU.
- If Jay explicitly wants bookkeeping on the desk, the abc form
  (`AbcNat 20` leaf + existing `abc2.lean` conditional bound) is
  more reusable than `GoormaghtighBound T`, because `abc2` is
  already checked in scratch and the leaf is a single clean
  statement. Still finiteness, not classification — label must say
  so in the statement, not just comments.

## 4. Primitive divisors: size argument dead; BHV already packaged as BS

- **Bang/Zsigmondy/Stewart + size: kill, with formulas.** For prime
  `M=ℓ`, `R_ℓ(a) = Φ_ℓ(a) = b^2+b+1` exactly — a primitive prime
  divisor `p | Φ_ℓ(a)` satisfies `p=ℓ` or `p=1 (mod ℓ)`, and
  `p | b^2+b+1` gives `p=3` or `p=1 (mod 3)`; `Φ_ℓ(a)` can perfectly
  well be prime `=1 (mod 3ℓ)`, size `~a^{ℓ-1}` vs value
  `~a^{ℓ-1}·a/(a-1)`. No contradiction. For composite `M`,
  `Φ_M(a) | R_M(a)` with quotient `~a^{M-1-φ(M)}`, while Stewart-type
  largest-prime-factor bounds are `>> M exp(log M / log log M)` —
  polylog in `M`, exponentially below `a^{φ(M)}`. Gap is not
  closable by better constants. Zsigmondy is also absent from
  Mathlib (grep-verified Round 1).
- **BHV as labelled black box: kill as separate route.** In fixed-`a`
  descent cases (`V_M(P,Q)=P`, Round 11), a primitive divisor of the
  associated Lucas term at index `~(M±1)/2` or `M-3` would bound `M`
  modulo the `t<=30` exception list — but deriving that the
  primitive divisor must divide a small discriminant is exactly the
  Beukers/BS argument, plus class-number-1 gate (`h=1` only
  `a=5,8,33,37` in range). BS §1 is this argument already packaged
  with exceptions classified. Labelling BHV instead of BS buys a
  more famous name and a much larger derivation gap.

## 5. Yuan 2005 / He 2009 structure: already exhausted

He 2009 (open, read in full) exposes the whole skeleton: Pell equation
`(a-1)(2b+1)^2 - 4a·a^{M-1} = -(3a+1)`, Worley/Dujella continued-fraction
approximation with `σ=1` (`a>=4`) / `σ=2` (`a=2,3`),
`α = sqrt((a-1)/(4a)) = [0;2,a-1,4]` period 2, conclusion
`b = 0 or -1 (mod a)`, i.e. `a|b` or `a|b+1` — already proved in
`pell1.lean`, conditional closure modulo Le already packaged.
Yuan's Pellian variant reaches the same congruence. There is no
second finish hiding in either paper: both consume Le's lemma
`gcd(b,a)>1 ∧ a∤b` as a black box. Re-deriving Yuan (paywalled)
has zero expected value. One salvageable labelled split:
Nesterenko–Shorey (quoted in He): exceptional H1 solution has
`M>=25`. As a leaf it moves residue `M>=15 → M>=25`, but the
`M in {15,...,23}` finite check at Runge ceilings
(`a <= 2^{2k-1}`, `k<=11`, i.e. `a<=2^21`, non-squareness of
`4R_M(a)-3`-type values) is not kernel-`decide` feasible by the
`m=13` precedent (`a<=512`, ~12 s; scaling is hopeless). Bookkeeping
only.

## 6. Banwait template: reuse narrowly, port never

Banwait Ramanujan–Nagell (`x^2+7=2^n`, `QuadraticAlgebra ℤ (-2) 1`,
7-adic LTE, Apache-2.0, Lean v4.30.0 vs pin v4.33.1, sorry-free
claimed not re-verified): direct value zero (`a=2` on main, 484
lines). Template value is real but narrow, per Round 11 fixed-base:

- `a=5`: Gaussian integers, `V_M(4,5)=4`, Skolem prime `ℓ=17`
  asymmetry verified exactly — paper proof complete, and Mathlib's
  `GaussianInt` makes this *simpler* than Banwait's bespoke ring.
  This is the pilot; Banwait is a style reference, not a dependency.
- `a=8,37`: same `ℚ(√-7)` ring as Banwait, descent reusable in
  principle, but Skolem-prime search found **no** asymmetric prime
  `<30000` — descent + narrowing (`M=3 mod 128`, `M=2741 mod 5476`)
  only. Banwait's finish (mod-42 classes + 7-adic uniqueness) does
  not transfer; the asymmetry it exploits is absent here.
- `a=33`: `ℤ[√-2]`, descent + `M=3 mod 2178`, no finish; also the
  only `h=1` base with `omega(a)=2`, i.e. the one §1 does not kill.
  If §1+BGK lands, `a=33` is the emblematic residual base.

Kill criteria already in Round 11 §2.1 (Gaussian LTE >~350 lines →
integer-lift formulation → declare pilot failed). Do not budget
`8/33/37` finishes until a Skolem prime or Le/BS-`omega` result exists.

## 7. Catalan / Ljunggren-type: wrong shape, kill explicitly

- **Catalan/Mihailescu:** needs consecutive perfect powers.
  (E) gives `4a^M - (a-1)u^2 = 3a+1`, gap `3a+1`, not `1`;
  `a^M - 1 = (a-1)(b^2+b+1)`, `b^3-1 = (b-1)R_M(a)` — no
  `x^p - y^q = 1` sub-equation is forced. Mihailescu is absent
  from Mathlib anyway (Round 1 grep).
- **Nagell–Ljunggren** `R_M(a) = y^q`, `q>=2`: our RHS `b^2+b+1`
  lies strictly between `b^2` and `(b+1)^2` (never a square) and is
  not forced to be a perfect power at all — both known values
  31, 8191 are prime. Finiteness of Nagell–Ljunggren is itself
  unknown in general; the OpenAI manuscript claim is not a
  Lean-usable ingredient (Round 1: fails on 3-fullness). Ljunggren's
  square case `R_M(a)=y^2` is likewise the wrong RHS; completing
  the square in (E) lands in generalized Ramanujan–Nagell, i.e.
  §1, not Ljunggren.

## 8. Math gaps flagged for Jay (formulas, not fixes)

1. **BS family-H conclusion.** Is it "precisely two solutions
   `(s,r),(3s,3r)`" for `D1x^2+D2=lambda^2 p^y`, `lambda in
   {1,sqrt2,2}`? Our parameters satisfy
   `D1+D2 = lambda^2 p^e`, `3D1-D2 = -lambda^2` with `s=1`
   (§1.1). If yes, prime-power `a` is dead conditional on BS.
   If the conclusion is class-wise only, §1 collapses.
2. **Composite `a`.** Odd: does `N <= 2^{omega(a)-1}` for
   `D1u^2+D2 = a^M` / `2a^M` hold in family H, killing odd
   `omega(a)=2`? Even `omega(a)>=2`: `4a^M`, `v2 = 2+eM`, fits no
   BS form I found — is there a transform, or is this exactly
   Le 2002's content? Residual after BGK+BS would be 14 even
   composite bases `6,10,12,14,18,20,22,24,26,28,30,34,36,38`.
3. **Elliptic rank data.** Ranks of `Y^2 = X^3 - 16(3a+1)(a-1)^3 a^{2δ}`
   for composite `a<=39`, `δ in {0,1,2}` (57 curves for the 19-base
   list): any rank-0 curves are the only Lean-plausible elliptic
   chips. No data on this machine (no Magma/PARI/Sage).
4. **Desk policy on labelled leaves.** Le vs BS vs Alpöge-abc
   leaves are epistemically identical in-file (unproved hypothesis);
   whether provenance (named theorem / externally kernel-checked)
   changes desk value is a policy question for Jay, not mathematics.

## Recommendation

1. **Paper gate on BS (§1) before any new Lean**: exact Theorem 1
   wording, exception tuples, odd-composite bound, even-composite
   gap, BS Pacific 2002 `omega>=2` content. Zero checks, decision-
   critical: it either upgrades the Le-split to a named-theorem
   decomposition with a 19/14-base residual, or it dies cheaply.
2. Continue BGK route as the only unconditional narrowing; use the
   §1 composite shortlist for elliptic rank triage and keep `a=5`
   Skolem pilot as the unconditional chip (Banwait as style only).
3. Alpöge: cite in a note as finiteness backstop; do **not** file a
   tower-bound/abc leaf as an H1 reduction. Nesterenko–Shorey
   `M>=25` similarly bookkeeping-only if at all.
4. Kill list stands: primitive-divisor+size, Catalan, Ljunggren,
   Yuan re-derivation, Banwait port, modular/Frey, congruence
   thinning. None closes or narrows the H1 leaf.
