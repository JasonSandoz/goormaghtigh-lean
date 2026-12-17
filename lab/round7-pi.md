# Round 7 — PI report: H2/H3 gate map, literature, spot-checks, target

PI (Dr. Mara Ellison). Jay's order: "just try / make it good and fast."
Scope: gate map + tractability ranking of all open H2/H3 leaves, literature
check on even-n length-3, spot-checks of R1.H2.R1 header claims, single best
implementation target. No Lean checks run (coordinator sequences those).
Sources read in full: `research-record.md` (550 lines),
`lab/tree/R1.lean` (64), `R1.H2.R1.lean` (927), `R1.H2.R2.lean` (148),
`proofs-R1.H2.R2.H1.lean` (46), `R1.H3.R1.lean` (231); He 2009 text and
Bennett–Garbuz–Marten PDF in `lab/`; web searches cited below.
All five tree files: 0 `sorry` in source (grep-verified by me).

**Headline, honest:** no open H2/H3 leaf is closable this round by known
methods. Every whole leaf contains length pairs that are open in print
(first: (3,10) in H2). The achievable unit of progress is a *refinement*
(new proved constraints splitting/excluding part of a leaf), not a leaf
closure. Anyone claiming otherwise is claiming a breakthrough.

Notation (desk): `repunit b d = ∑ i<d, b^i`; in H2, `x` = length-3 base,
`y` = even-length base, `n = 2t`. In H3.R1, `x < y` bases, `4 ≤ n < m`
lengths (smaller base = longer length).

---

## 1. Gate map (exact statements)

Root `R1.main : H1 → H2 → H3 → goormaghtigh_conjecture`, where

- **H1**: `∀ x y n, 2≤x → 2≤y → x≠y → 3≤n → Odd n →
  repunit x 3 = repunit y n → repunit x 3 = 31 ∨ = 8191` (Yuan 2005, in print).
- **H2**: same with `Even n` (open).
- **H3**: `∀ x y m n, 2≤x → 2≤y → x≠y → 4≤m → 4≤n →
  repunit x m = repunit y n → repunit x m = 31 ∨ = 8191` (open).

### H2 — two competing reductions; proving ONE route's leaves suffices

**Route R1.H2.R1** (@rickmanelius, 927 lines). `main : H1 → H2 → R1.H2`.
Both leaves conclude `repunit x 3 ≠ repunit y (2t)`:

- **R1.H2.R1.H1** (`y ≡ 0 mod 6` branch): `∀ x y t, 2≤x → 3≤t → 6≤y →
  y%6=0 → y<x → x%3≠1 → (∀ p prime, p ∣ x²+x+1 → p%3=1) →
  x(x+1)%y³ = y+y² → (∃ a b, a*b=y ∧ Coprime a b ∧ a³∣x−y ∧ b³∣x+y+1) →
  (x²+x+1)%(y−1) = 2t%(y−1) → (t%2=0 → y²+1 ∣ x²+x+1) →
  (t%2=1 → y%17 ∈ {0,2,3,4,5,6,8,12,13}) →
  (t%3=1 → y%7 ∈ {0,2,5,6} ∧ y%13 ∈ {0,2,3,4,6,7,12}) →
  (t%3=2 → y%19 ∈ {0,5,6,8,9,12,13,14,15,17}) →
  (t%6=1 → jacobiSym (4y+1) 241 ≠ −1) → repunit x 3 ≠ repunit y (2t)`.
  So `n = 2t ≥ 6`, all `t` allowed (n=6,8,10,… all live here when `3∣y`).
- **R1.H2.R1.H2** (`y ≡ 2 mod 18` branch): `∀ x y t, 2≤x → 7≤t → 20≤y →
  y%18=2 → t%6=1 → (∀ d∣t, d%6=1) → y<x → x%3=1 → ¬IsSquare (y−1) →
  (∀ p prime, p∣x²+x+1 → p=3 ∨ p%3=1) → ¬9∣x²+x+1 →
  x(x+1)%y³ = y+y² → (∃ a b, …same cube-split…) →
  (x²+x+1)%(y−1) = 2t%(y−1) → y%17 ∈ {0,2,3,4,5,6,8,12,13} →
  y%13 ∈ {0,2,3,4,6,7,12} → y%7 ∈ {0,2,5,6} →
  jacobiSym (4y+1) 241 ≠ −1 → repunit x 3 ≠ repunit y (2t)`.
  So `n ≡ 2 (mod 12)`, `n ≥ 14`, and `t` has no divisor `≢1 mod 6`
  (t=7,13,19,25? no—25%6=1 but 5∣25, 5%6≠1, excluded; t=49 allowed).

**Route R1.H2.R2** (@danwahl, 148 lines). `main : H1 → H2 → R1.H2`; proves
in-file: `y` even, `y≠2` for all even `n≥4` (factorisation
`(2^{k+1}−(2x+1))(2^{k+1}+(2x+1))=7`), hence `4≤y<x`, `y∣x(x+1)`.

- **R1.H2.R2.H1** (`n=4`): `∀ x y, 4≤y → Even y → y<x →
  x²+x = y³+y²+y → x²+x+1 = 31 ∨ = 8191`. **PROVED**
  (`proofs-R1.H2.R2.H1.lean`, 46 lines, cube argument; §3 below).
- **R1.H2.R2.H2** (open): `∀ x y n, 4≤y → Even y → y<x → 6≤n → Even n →
  y∣x(x+1) → x²+x+1 = repunit y n → x²+x+1 = 31 ∨ = 8191`.
  Much weaker hypotheses than R1's two leaves combined — this single leaf
  is essentially all of H2 minus n=4 and y=2.

### H3 — one reduction, all three leaves needed, all conclude `False`

**R1.H3.R1** (@galkatz373, 231 lines). `main : H1 → H2 → H3 → R1.H3`;
normalises to `2≤x<y`, `4≤n<m`, proves geometric identity, coprimality,
growth bounds, parity split. No leaf proved.

- **R1.H3.R1.H1** (even repunit): `∀ x y m n, 3≤x → x<y → Odd x → Odd y →
  4≤n → n<m → 6≤m → Even m → Even n → (x+1)∣repunit x m →
  (y+1)∣repunit y n → (y−1)(x^m−1) = (x−1)(y^n−1) →
  repunit x m = repunit y n → False`.
- **R1.H3.R1.H2** (Mersenne): `∀ y m n, 3≤y → 4≤n → n<m →
  (Odd y → Odd n) → (y−1)(2^m−1) = y^n−1 → 2^m−1 = repunit y n → False`.
  (Open PR #287307 reportedly reduces this further, unmerged — contents
  not in `lab/tree/`; duplication check owed before implementing here.)
- **R1.H3.R1.H3** (general odd): `∀ x y m n, 3≤x → x<y → 4≤n → n<m →
  (Odd x → Odd m) → (Odd y → Odd n) → Coprime (repunit x m) (x*y) →
  x^{m−1}<y^n → y^{n−1}<x^m → (y−1)(x^m−1) = (x−1)(y^n−1) →
  repunit x m = repunit y n → False`.

### Tractability ranking (whole-leaf closure; all are open-problem-hard)

Ranked by constrainedness + fragment potential, easiest first. "Closure"
odds this round are ~0 for every leaf; ranking is about where a refinement
buys the most.

| # | Leaf | Why | First open-in-print content |
|---|------|-----|------------------------------|
| 1 | R1.H2.R1.H2 | Most constrained: n≥14, n≡2 mod 12, every divisor of t ≡1 mod 6, y≥20, y≡2 mod 18, three residue sets + Jacobi 241 | (3,14) with y≡2 mod 18 |
| 2 | R1.H3.R1.H2 | One base pinned (x=2); elementary mod-8 fragment available (§4); but PR #287307 in flight | 2^m−1 = R_n(y), n≥4 |
| 3 | R1.H2.R1.H1 | Length 3 pinned, prime factors all ≡1 mod 3, cube-split, Jacobi sets; but t≥3 unrestricted | (3,10), y≡0 mod 6 ((3,6),(3,8) print-closed, Lean-hard) |
| 4 | R1.H3.R1.H1 | Both lengths even, bases odd, (b+1)∣N; v₂/LTE-type constraint available (§4 fallback) | lengths (6,4), odd bases |
| 5 | R1.H3.R1.H3 | Least constrained H3 leaf: only parity implications + coprimality + growth | lengths (5,4) etc. |
| 6 | R1.H2.R2.H2 | Weakest hypotheses; proving it ≈ proving H2 outright. Do not attack directly; R1 route dominates it | (3,6) onwards, y≥4 even |

Key structural point: H2 needs only one route — R1's two leaves jointly
are strictly easier than R2.H2 alone. H3 needs all three leaves, so H3
progress is refinement-only until every branch has a closer, which none does.

---

## 2. Literature: even-n length-3 (H2) is OPEN in print beyond n=8

Desk equation: `x²+x+1 = R_n(y)`, `n` even. (Literature usually writes
lengths `(m,n)` with `m>n`; desk (3,2t) = literature (2t,3).)

**Closed / constrained in print:**

- **n=4**: elementary (cube argument, §3); already proved in Lean on main
  (R1.H2.R2.H1) and inside R1.H2.R1 (`no_four`). Literature-old, Lean-done.
- **n=6 and n=8**: Bennett–Garbuz–Marten, *Goormaghtigh's equation: small
  parameters*, Publ. Math. Debrecen 96 (2020) 91–110, Theorem 4: only
  solutions with `(n,m) ∈ {(3,6),(3,8)}` (their notation) are 31/8191.
  Proof: hyperelliptic Chabauty — genus 2, rank 1, Magma `Chabauty(PJ,7)`
  for (3,6); genus 3, Chabauty at p=17 via Balakrishnan et al. Sage code
  for (3,8) (PDF in `lab/`, §5, eqs. (25)–(26) read directly).
  **Print-closed, not Lean-feasible** (no Chabauty/rank API in Mathlib).
  Also Thm 3: bases `≤10^5` settled; Thm 4: `m=n+1, n≤17` and
  `gcd(m−1,n−1)>1, m≤50` settled — neither touches desk (3,10):
  `gcd(9,2)=1`, lengths differ by 7.
- **Yuan 2005** (J. Number Theory 112, 20–25) and **He 2009** (Glasnik
  Mat. 44(1), 1–6; abstract: `2∤n`, read in full): length-3 vs **odd** n
  only, solutions (5,2,5), (90,2,13). Even n is exactly the gap; neither
  says anything about it. The Pell step needs `Y = y^{(n−1)/2}`; for
  n=2t the identity becomes `(2y^t)² − (y−1)(2x+1)² = 3y+1`, not a Pell
  congruence forcing `x≡0,−1 mod y`.
- **Le 2002** (J. Reine Angew. Math. 543, 187–192), via He Lemma 4:
  exceptional solution of `R_3(x)=R_n(y)`, `x>y>1`, `n>3` ⇒ `gcd(x,y)>1`
  and `y∤x`. Parity-free as stated, so it *does* constrain H2 — but alone
  it excludes nothing (H2 already has `y∣x(x+1)`, `y<x`; Le adds
  `gcd(x,y)>1 ∧ y∤x`, i.e. both `gcd(x,y),gcd(x+1,y)>1`). Proof not
  obtained (Round 6); cannot be cited as Lean ingredient.
- **Bennett–Gherga–Kreso 2020** (Trans. AMS 373, 5707–5745): fixed
  smaller length `n`, `gcd(m−1,n−1)>1` ⇒ effective finiteness; complete
  solution for `n∈{3,4,5}` *subject to that condition*. For desk H2
  (smaller length 3, other length even): `gcd(even−1,2)=1` — hypothesis
  fails precisely on H2. This is the sharpest statement of the gap:
  the gcd condition that makes modern machinery work is equivalent to
  oddness here.
- **Bugeaud–Shorey 2002** (Pacific J. Math. 207, 61–75) /
  **Nesterenko–Shorey 1998** (Acta Arith. 83, 381–389): effective bounds
  when `gcd(m−1,n−1)` is large relative to `(m−1)/(n−1)`. For (3,even),
  gcd=1: no bound. **Shorey–Tijdeman** finiteness results are for
  Nagell–Ljunggren (repunit = perfect power) fixing one variable, *not*
  Goormaghtigh; BGK intro (read via search extract): for Goormaghtigh,
  finiteness is unknown even fixing one variable (absent BGK's gcd
  condition); fixing two variables gives finiteness (Kanold;
  Davenport–Lewis–Schinzel), effective except fixed-exponents case.
- **Bugeaud–Mignotte–Siksek** is Fibonacci/Lucas perfect powers (Annals
  2006) — not Goormaghtigh; no traction. The relevant names are
  Bugeaud–Mignotte 2002 (Nagell–Ljunggren survey, Enseign. Math. 48,
  147–168) and Bugeaud–Mihăilescu 2007 (Math. Scand. 101, 177–183:
  least prime divisor of length ≥29 etc. for repunit = perfect power).
  Nagell–Ljunggren does not apply to H2: `x²+x+1` is never a square
  (`x² < x²+x+1 < (x+1)²`), and no perfect-power structure is forced.
  Ljunggren's square classification (repunit squares 121, 400) likewise
  has no hypothesis to attach to.
- Computational: no Goormaghtigh primes `<10^700` (Grantham; prime case
  only, lengths prime — H2 lengths even, so vacuous for H2 except n=2).
  Lab search: no collisions ≤10^18 (Round 1). Sanity only.

**Verdict:** H2 residue in print is exactly even `n ≥ 10`, unconstrained
by any published theorem beyond Le's gcd condition and small-parameter
results. R1.H2.R1's Jacobi/residue package is, to my knowledge, Lean-new
and possibly literature-new as a package (Lebesgue-style, but I found no
published equivalent for (3,2t)); do not claim literature novelty without
a fuller search — claim only "not in Yuan/He/BGM/BGK".

---

## 3. Spot-checks of R1.H2.R1 header claims (3 load-bearing + residues)

All checked by hand + brute force (python, this session). **All correct.**

1. **Prime factors of `x²+x+1` are 3 or ≡1 mod 3; `9∤x²+x+1`; divisors
   prime to 3 are ≡1 mod 3.** Proof audit: `p∣x²+x+1` ⇒ `x³≡1 (mod p)`,
   `x≠0`; if `x≡1` then `3≡0`, `p=3`; else `x` has order exactly 3, so
   `3∣p−1`. Header's "(x³=1 mod p and Fermat)" omits the `x≡1` case in
   prose, but the Lean proof (`prime_dvd_x2x1`, lines 166–201) handles it
   (derives `3=0` in `ZMod p`). `9∤`: `x²+x+1 mod 9 ∈ {1,3,4,7}` (brute,
   matches `not_nine_dvd` decide proof). Brute factor check x<500: no
   violations. Divisor claim follows by multiplicativity
   (`dvd_x2x1_mod_three`). ✔
2. **`y mod 3` exclusions.** `y` even (parity), `y+1∣N` (from
   `R_{2t}(y)=(y+1)R_t(y²)`). `y≡1 mod 3` ⇒ `y+1≡2 mod 3`, coprime to 3,
   so by (1) `y+1≡1 mod 3`, contradiction. Hence `y≡0` or `2 mod 3`.
   `y≡2` ⇒ `3∣y+1`, `(y+1)/3∣N`, `3∤(y+1)/3` (else `9∣N`), so
   `(y+1)/3≡1 mod 3`, `y≡2 mod 9`; with `y` even, `y≡2 mod 18`. ✔
   Also `y≡0 mod 3` ⇒ `N≡1 mod 3` ⇒ `3∤N` ⇒ *every* prime factor
   `≡1 mod 3` (H1 leaf hypothesis) ✔. The `t`-divisor claim in H2 branch
   (`d∣t ⇒ d≡1 mod 6`): `R_d(y²)∣R_t(y²)∣N`, `R_d(y²)≡d mod 3`
   (since `y²≡1`), `3∤R_d(y²)` (else `9∣N` via `3∣y+1`), so
   `d≡R_d(y²)≡1 mod 3` by (1); `d` odd since `t` odd (`y^t+1≡2 mod 3`
   would divide N if t even). ✔ Header prose matches code
   (main proof lines 748–927 read).
3. **n=4 cube argument.** `(x−y)(x+y+1)=y³`; any prime dividing both
   factors divides their difference `2y+1` and `y³`, hence divides 1 —
   factors coprime, so `x−y=a³`, `x+y+1=b³`, `y=ab`,
   `b³=a³+2ab+1`, `a≥1`. Impossible: `b≥a+1` gives
   `b³≥a³+(a²+ab+b²)≥a³+3ab>a³+2ab+1` (since `ab≥1`); equivalently
   `cube_contra`'s expansion. Brute a,b<200: no solutions. ✔ Same
   argument in both R1.H2.R1 (`no_four`) and the proved R2.H1 leaf
   (there `cube_factors` + gap estimate). Note: this is elementary;
   the conductor-19 elliptic curve in the header is commentary, not used.
4. **Residue sets.** `{y mod p : jacobi(4y+1,p)≠−1}` computed directly:
   p=17 → `{0,2,3,4,5,6,8,12,13}` ✔; p=13 → `{0,2,3,4,6,7,12}` ✔;
   p=7 → `{0,2,5,6}` ✔ (matches leaf, though derivation goes via mod 21).
   p=19 set `{0,5,6,8,9,12,13,14,15,17}` is **not** the raw Legendre set
   for `4y+1 mod 19` (that is `{0,1,2,4,6,11,12,14,15,18}`); it is the
   projection of `jacobi(8y−7,57)≠−1 ∧ y≡0 mod 3` — verified by brute
   force over y mod 171. Header shorthand is accurate only with that
   derivation attached; flag for anyone reusing the set. `y≥20` in H2
   branch: `y≡2 mod 18`, `y−1` non-square (`not_square`, identity
   `(2y^t)²−(y−1)(2x+1)²=3y+1` re-derived by me ✔) excludes y=2, next
   candidate 20 ✔.

No defects found. The reduction's hypotheses are exactly as strong as
advertised; the leaves are honest open cores, not accidentally vacuous
(e.g. H1 leaf hypotheses are satisfiable as congruences: y=6, t=3 passes
the mod-17 set, cube-split is the only non-congruence constraint).

---

## 4. Recommended single implementation target

**Refine R1.H3.R1.H2 (Mersenne branch) by the mod-8 exclusion.**
Gate first: coordinator diffs against open PR #287307 — if it already
contains mod-8 (or stronger), fall back to the v₂ constraint below.

Claim (elementary, verified by brute force over residues this session):
if `2^m−1 = R_n(y)`, `4≤n<m` (so `m≥5`, `2^m−1≡7 mod 8`), then

- `y%8 ∈ {1,2,5}` — all other residues impossible for every `n≥3`:
  y≡0: R≡1; y≡3: R∈{0,1,4,5}; y≡4: R≡5; y≡6: R≡3; y≡7: R∈{0,1} (mod 8).
- Refined: `y≡1 mod 8 ⇒ n≡7 mod 8`; `y≡5 mod 8 ⇒ n≡3 mod 8` (hence
  `n≥11`); `y≡2 mod 8` ⇒ no n-constraint (R≡7 mod 8 for all n≥3).

Consequences: smallest surviving bases are y=5 (n≥11), y=9 (n≥7),
y=10, 13, 17, 18…; y=3,4,6,7,11,12,14,15,16 all excluded outright —
the current leaf excludes none of these. Proof is `ZMod 8` periodicity
of `R_n(y)` in n (period ≤4) + case split on `y%8`, `n%8`: ~50–100
lines Lean, no new API, decide-friendly. It splits H2-of-H3 into three
strictly smaller leaves and is the kind of refinement the desk has
accepted (cf. R1.H2.R1's residue sets). Literature status: elementary
congruence, surely known in substance; Lean-new. Do not oversell.

Why this over alternatives:
- Whole-leaf attempts: open in print (§2); expected value ≈ 0.
- Next Jacobi obstruction for R1.H2.R1 (e.g. `3∣t` or `5∣t` classes,
  currently uncovered): plausible and valuable, but design + reciprocity
  bookkeeping is a multi-agent chunk, not fast; queue it second.
- Fixed-base exclusions in H2 (I searched covering primes ≤2000 for
  `4R_{2t}(y)−3` non-residue ∀t): y=4 excluded mod 5 (already implied by
  R1's prime-factor condition), y=18, 38 excluded mod 5, but y=6, 12, 20
  have **no** single-prime covering ≤2000 — so no lower-bound raise
  available cheaply in either H2 branch. Dead end for this round.
- Fallback if PR #287307 duplicates mod-8: **v₂ constraint for
  R1.H3.R1.H1**: `v₂(R_L(b)) = v₂(b+1)+v₂(L)−1` for odd b, even L
  (LTE; verified numerically b≤15, L≤12), hence
  `v₂(x+1)+v₂(m) = v₂(y+1)+v₂(n)`. LTE absent from Mathlib (Round 1
  grep), so this needs an elementary induction proof — bigger than
  mod-8, hence fallback not primary.

**Queue after target:** (i) Jacobi extension for `3∣t` in R1.H2.R1.H1;
(ii) mod-3 analogue for Mersenne (`y≡1 mod 3 ⇒ n≠2 mod 3`, trivial);
(iii) v₂ constraint for H3.H1. None closes a leaf; all are refinements.
Full H2/H3 closure remains open-problem territory — conditional-on-abc
finiteness (abc2.lean) and Yuan/Le (H1) are still the only branch-level
results in hand.
