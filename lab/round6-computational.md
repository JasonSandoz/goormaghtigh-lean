# Round 6 — Computational (Dr. Leo Park)

**Computation is sanity/benchmarking, never proof.** Finite-range exact
integer checks below are exact for the ranges stated; timing/kernel-cost
numbers are estimates extrapolated from the coordinator's bench13 datum.
No Lean checks were run.

Artifacts: `round6-computational.py` (536 lines), `round6-computational.log`
(222 lines, exit 0, "ALL ASSERTIONS PASSED", ~3.5 s wall), plus sourced
papers in §1. Seed 20261215.

## Headline verdicts

1. **Sourcing: He 2009 full text obtained and saved; Le 2002 and Yuan 2005
   full texts still not open-access found.** New datum: Le 2002's DOI is
   `10.1515/crll.2002.014` (from He's journal-page CrossRef outlink; the
   DOI fetch returned no readable text). Yuan Crossref metadata obtained
   (no abstract, no open full text).
2. **Runge finite checks at uniform thresholds are checker-feasible by a
   wide margin.** No squares: k=4 (m=9) x∈[2,128], k=5 (m=11) x∈[2,512],
   k=6 (m=13) x∈[3,2048]; x=2,k=6 is 181². One `decide +kernel` over
   `Finset.Icc 3 2048` extrapolates to **~48–75 s kernel** from bench13
   (510 values, ~12 s), vs a 30-min limit. Splitting is unnecessary and
   would not reduce total kernel work. Modular prefilter: skip it
   (details §2.3) — direct check is already ~1 minute estimated.
3. **abc constants under single-K `AbcNat` verified; exponents
   20n²−85n+22 and 11m−65 exact.** Exact finals: Case 1
   `y^(20n²−85n+22) < 2^22·K^n`, n=4 `y² < 2^22·K^4`, n≥5
   `y^(20n−85) < 22K` (sharp; architect's 32K crude, 21K false);
   Case 2 `3^9·x^(11m−65) < 4^24·K^2` (cheap-rad variant `4^25·K^2`).
   q=20 ⇒ q=12 with the **same K**, provided K≥1 is extracted first
   (flag for Quantum, §3).
4. **Le data (sanity only):** exact search finds only the two known
   solutions in wide ranges; near-misses routinely satisfy both Le
   clauses (≈39–50%), so near-miss data neither supports nor undermines
   Le. Pell-equation solutions (345 in box) *never* satisfy both clauses
   (gcd∈{1,y} always) — the Yuan/He contradiction shape, illustrated.

---

## 1. Le / He / Yuan sourcing (legitimate open routes only)

### Obtained and saved under `lab/`

| File | Source URL | What it gave |
|---|---|---|
| `he-2009-glasnik-44-1-1-6.pdf` (106,792 B, 6 pp., sha256 `4358d853…a1b7b`) + `he-2009-glasnik-44-1-1-6.txt` (pdftotext, 258 lines) | Journal page https://web.math.pmf.unizg.hr/glasnik/vol_44/no1_01.html ("Full text (PDF) (free access)", DOI 10.3336/gm.44.1.01); PDF https://web.math.pmf.unizg.hr/glasnik/EasyTracker.php?id=44101 | **Complete He 2009.** Theorem 1 = Yuan statement (x,y>1, n>3 odd ⇒ (5,2,5),(90,2,13)); Lemma 4 = Le's lemma verbatim in substance (exceptional ⇒ gcd(x,y)>1, y∤x); intro: Le 1999 error warning, Nesterenko–Shorey n≥25, Le Acta bounds, "Yuan used this result and properties of Pellian equations"; Pell equation + continued-fraction proof pp. 3–4; full reference list incl. Le 1999/2002/2002b and Yuan 2005. Server truncated transfers; completed via Range resume, pdfinfo-verified 6 pages. |
| `bennett-garbuz-marten-2020-goormaghtigh-small-parameters.pdf` (426,206 B, 20 pp., sha256 `ee3ee470…d65`) | https://www.math.ubc.ca/~bennett/BeGaMa-PMD-2020.pdf | Open author copy; bibliography corroborates Le 2002 (ref [18], title variant "Exceptional solutions **to**…", JRAM 543, 187–192) and Yuan 2005 (ref [30], JNT 112, 20–25). No Le/Yuan proof content. |

### Le 2002 — still not obtained

- Bibliographic identity confirmed from three independent listings:
  He 2009 ref [13]; Bennett–Garbuz–Marten ref [18]; Fujita–Le,
  *Bull. Aust. Math. Soc.* (Cambridge page
  https://www.cambridge.org/core/journals/bulletin-of-the-australian-mathematical-society/article/abs/note-on-the-goormaghtigh-equation-concerning-difference-sets/3ED752F130230E5E173E30BE23412AB8),
  refs: Le 1999 TAMS 351, 1063–1074; **Le 2002 JRAM 543, 187–192**;
  Le 2002b Acta Math. Sinica 45, 505–508.
- **DOI pinned: `10.1515/crll.2002.014`** — the CrossRef outlink for
  ref [13] on He's journal page resolves to
  `http://dx.doi.org/10.1515/crll.2002.014`; fetching it returned an
  empty body (HTTP 202), no abstract/text obtained. Title/DOI searches
  (`"10.1515/crll.2002.014"`, exact title, `site:degruyter.com`, zbMATH
  phrasing) found **no open full text, no abstract**. De Gruyter is the
  publisher route (paywalled; not bypassed).
- Yuan's own reference list (Crossref, below) cites Le 2002 as ref 8,
  confirming Yuan depends on it directly.
- **Gate unchanged: obtain Le 2002 via library/interlibrary/author copy
  and audit ingredients.** The DOI above is the exact handle to order by.

### Yuan 2005 — metadata only, no open full text

- DOI https://doi.org/10.1016/j.jnt.2004.12.002 ; publisher page
  https://linkinghub.elsevier.com/retrieve/pii/S0022314X04002665 gives
  only title/author/JNT 112(1), 20–25, May 2005, cited-by 7. No abstract.
- Crossref metadata (via the DOI) gives Yuan's 21 references — useful
  ingredient signal: Bilu–Hanrot–Voutier (JRAM 539), Bugeaud–Shorey
  (JRAM 539), Bugeaud–Shorey Pacific J. Math. 207, Le 1999, **Le 2002**,
  Nagell, Nesterenko–Shorey, Runge 1887, Siegel ×2, Shorey ×2,
  Davenport–Lewis–Schinzel, Makowski ×2. I.e. Yuan = Le + Pell with
  primitive-divisor / Ramanujan–Nagell ingredients in the bibliography;
  which of these are load-bearing vs background cannot be told without
  the text. (Sanity signal only.)
- Corroboration of statement: He 2009 Theorem 1 (saved, above);
  Wikipedia https://en.wikipedia.org/wiki/Goormaghtigh_conjecture
  (Yuan 2005, m=3, odd n, only two known solutions; MR 2131139).
- Exact-title/DOI web searches found no open PDF. Paywalled; not bypassed.

---

## 2. Runge finite-check feasibility at uniform thresholds

`discrOdd(k,x) = 4·Σ_{i<2k+1} x^i − 3` (m=2k+1). Square ⟺ R_m(x)=R_3(t)
with root 2t+1. Exact Python `isqrt` sweeps:

| k | m | range | count | squares | discr bits mean/max | Python median sweep |
|---|---|---|---|---|---|---|
| 4 | 9 | [2,128] | 127 | none | 47.7 / 59 | 0.096 ms (0.76 µs/x) |
| 5 | 11 | [2,512] | 511 | none | 78.4 / 93 | 0.62 ms (1.22 µs/x) |
| 6 | 13 | [3,2048] | 2046 | none | 117.3 / 135 | 3.24 ms (1.59 µs/x) |

x=2 checks: k=4 discr=2041 non-square, k=5 discr=8185 non-square,
**k=6 discr=32761=181²** (the 8191 solution, excluded from the range).
Note: discr(6,2048) ≈ 2^134 (bit-length 135), not 2^132 — 2^132 is
2048^12 itself; the factor 4 adds 2 bits. Same correction at bench:
discr(6,512) is 111 bits.

### 2.1 Kernel-cost extrapolation from bench13

Bench datum (coordinator): ∀x∈Icc 3 512, `Nat.sqrt (4*repunit x 13 - 3)^2
≠ …` by `decide +kernel`, 510 values, discr ≤111 bits (mean 93.7),
kernel ≈12 s (whole file 19.2 s, import baseline 6.8 s), i.e. ~23.5 ms/x.
Python does the bench range in 0.73 ms total (1.44 µs/x) — kernel cost
is Finset/decide unfolding overhead (~4 orders of magnitude), not
bignum arithmetic. `discrOdd` in runge1.lean is the same shape
(Finset.sum, mentioned twice in the predicate), so scaling transfers.

New k=6 range vs bench: count ratio 2046/510 = 4.012; max-bits ratio
135/111 = 1.216; Σbits ratio 5.025; Σbits² ratio 6.241.

| Model | ratio | est. kernel |
|---|---|---|
| count only (overhead-dominated) | 4.012 | 48.1 s |
| count × max-bits | 4.879 | 58.6 s |
| Σ bits | 5.025 | 60.3 s |
| count × max-bits² | 5.934 | 71.2 s |
| Σ bits² (quadratic bignum) | 6.241 | 74.9 s |

**Verdict: one `decide +kernel` over `Finset.Icc 3 2048` is
checker-feasible with ~25–35× headroom** (~48–75 s kernel, ~55–82 s
whole file, vs 1800 s limit), assuming the same formulation and
`maxRecDepth` headroom (bench used 10000; list length is now 2046 —
keep that setting). Even a 10× model error stays under 12 min.
k=4 est. ~2–3 s, k=5 est. ~10–12 s (count/term-scaled); **all three
checks together ≈60–90 s kernel.** Residual risk is formulation change
(e.g. plain `decide`, which already failed at bench scale), not size.

### 2.2 Would splitting into chunks help?

**No, not for total time.** Separate theorems in one file are
kernel-checked sequentially: same total reduction + per-theorem
overhead. Separate files repeat the ~6.8 s import baseline each.
Splitting helps only if: (a) the checker enforces a *per-declaration*
timeout (then 4 chunks of ~512 ≈12–19 s each are insurance), (b) peak
memory/stack in one kernel reduction is a concern, (c) incremental
rechecking (only the changed chunk re-runs), or (d) the checker
parallelizes across files (unknown). Recommendation: single decide;
split only as fallback if the first attempt surprises.

### 2.3 Modular prefilter — survivor counts, verdict skip

Survivors = discr mod p is a quadratic residue (incl. 0), cumulative
sequential filtering:

| range | old 3,5,7,11,13 | new 17,19,23,29,31 cumulative |
|---|---|---|
| k=4 [2,128] n=127 | 37 survive (70.9% elim) | 89 → 67 → 38 → 20 → **7** (94.5% elim) |
| k=5 [2,512] n=511 | 71 survive (86.1% elim) | 361 → 127 → 33 → 16 → **10** (98.0% elim) |
| k=6 [3,2048] n=2046 | **2046 survive (0% elim)** | 1444 → 989 → 597 → 325 → **219** (89.3% elim) |

Old set confirmed useless at k=6 (mechanism in Round 3). Individual
k=6 survivors: p=17:1444, 19:1400, 23:1245, 29:1129, 31:1386.
Best single prime ≤500 at k=6 is p=53 (884/2046 = 43.2% survive);
greedy set [53,137,151,139,197,167] cuts to 15/2046 (0.73%) — but each
prime needs a QR-completeness bridge (decide over p residues) plus
extraction lemmas, for a check already estimated at ~1 minute.

Python mod-first timing (x mod p, Horner mod p, short-circuit, survivors
get isqrt) is *slower* than direct at every k (k=6: 4.99 ms vs 3.24 ms
per sweep; 2.44 vs 1.59 µs/x) despite 89.3% elimination — the per-prime
Horner loops cost more than the isqrt they save. In-kernel the same
trade applies with worse constants: expected ~2.64 prime tests/x × 13
small Horner steps vs one 13-term discr + sqrt, and the per-x
Finset/decide overhead (the dominant ~23.5 ms) is paid regardless
unless the predicate short-circuits *before* evaluating discrOdd.
**Recommendation: no prefilter; direct `decide +kernel`.** If insurance
is ever wanted, 17–31 (219 survivors) with Bool short-circuit ordering
is the documented fallback; greedy large primes are not worth their
bridge surface. A cheaper unbenchmarked micro-optimization if needed:
single-evaluate discrOdd (let-binding / Bool predicate) instead of
mentioning it twice — not needed at these estimates.

---

## 3. abc constants sanity — single-K `AbcNat` (for Quantum)

Convention: `AbcNat q := ∃ K, ∀ a b c, … → c^q ≤ K·rad(a·b·c)^(q+1)`
(single K, **not** K^q). Premises as Rounds 3–5. Exponent identities
verified n=4..199, m=6..199; 20,000 tight-K random premise instances
per case verified exactly; q-implication brute-checked (below).

### Case 1 (n≥4, q=20)
Premises `rad·y^(n−3) < c·x`, `rad < x²y³`, `x^n < 2y^(n−1)`:
```
(c x)^20 > rad^20 y^(20n−60),  (c x)^20 ≤ K x^20 rad^21
⇒ y^(20n−60) < K x^20 rad < K x^22 y^3
⇒ y^(20n−63) < K x^22
⇒ y^(n(20n−63)) < K^n·2^22·y^(22n−22)
⇒ y^(20n²−85n+22) < 2^22 · K^n          EXACT (exponent ✓)
n=4:  y² < 2^22 · K^4                  [K^q form: 2^22 K^80]
n≥5:  strip y^22: y^(n(20n−85)) < 2^22 K^n ⇒ y^(20n−85) < 22K
```
**22K is the sharp integer constant** (22^n > 2^22 for n≥5; 21K is
false: K=100, t=2101>21K yet t^5 < 2^22·K^5, exact). Architect's 32K
is valid but crude. K^q form was `y^(20n−85) < 2^22 K^20` — do not mix.

### Case 2 (n=3, m≥6, q=12)
Premises `rad·u < 4x²C`, `rad < 3x³u` (sharp g∣4 route), `u² > 3x^(m−1)`:
```
(rad u)^12 < (4x²C)^12 ≤ 4^12 x^24 K rad^13
⇒ u^11 < 3·4^12·K·x^27
⇒ 3^11 x^(11m−11) < 9·4^24 K^2 x^54
⇒ 3^9 · x^(11m−65) < 4^24 · K^2        EXACT (exponent ✓, =1 at m=6)
```
K^q form: `3^9 x^(11m−65) < (4K)^24 = 4^24 K^24`. Architect's
`x^(11m−65) < 9·4^24 K^2` is valid but drops 3^11 (weaker by
9·3^9 = 177,147). Cheap variant `rad < 6x³u` (skip g∣4):
`3^9 x^(11m−65) < 4^25 K^2` — only 4× worse, still K².
Constants: 2^22=4,194,304; 4^12=16,777,216; 4^24=281,474,976,710,656;
3^9=19,683.

### q=20 ⇒ q=12, same K — with a flag
Claim: K≥1, rad≥1, c≥1, `c^20 ≤ K·rad^21 ⇒ c^12 ≤ K·rad^13`.
Proof: if `c^12 > K·rad^13`, then via lcm 60=3·20=5·12,
`K^5 rad^65 < c^60 ≤ K^3 rad^63`, so `K²rad² < 1`, contradiction.
Brute: K=1..29, rad=1..199, 827,476 premise-satisfying c, 0
counterexamples. **⚠️ Flag for Quantum: K≥1 is essential and must be
extracted first** — `AbcNat 20` with K=0 is itself impossible (apply
to 1+1=2: 2^20 ≤ 0 false), so the K from a true `AbcNat 20` satisfies
K≥1, but the bare same-K implication should not be stated/proved
without that step. No other arithmetic slips found; both exponents
and all constants above are exact under the single-K convention.

---

## 4. Le special-case data (sanity only)

Le/He notation: R_3(x)=R_n(y), n odd >3, x>y>1; exceptional = solution
other than (5,2,5), (90,2,13); Le: exceptional ⇒ gcd(x,y)>1 ∧ y∤x.
Known solutions each violate exactly one clause: (5,2,5) gcd=1, 2∤5;
(90,2,13) gcd=2, 2∣90.

**Exact discriminant search** (4R_n(y)−3 square?): n=5,7 y≤200,000 →
only (y,x)=(2,5) at n=5, none n=7; n=9,11,13 y≤50,000 → only (2,90)
at n=13; n=15..25 odd y≤5,000 → none; y=2, odd n=5..999 → squares
only n=5 (root 11), n=13 (root 181). No exceptional solution in range
— consistent with Le/Yuan, proves nothing beyond the ranges.

**Near-solutions** (x_near nearest to R_3(x)=R_n(y), residual
R_3(x_near)−R_n(y); exact excluded from stats):

| n | y range | gcd>1 | y∣x | both Le clauses | x≡0/−1 (mod y) |
|---|---|---|---|---|---|
| 5 | 2..2048 | 50.0% | 0.00% | 50.0% | 0.00% |
| 7 | 2..2048 | 37.9% | 0.05% | 37.9% | 0.24% |
| 9 | 2..2048 | 38.7% | 0.15% | 38.6% | 0.29% |
| 11 | 2..2048 | 39.1% | 0.15% | 38.9% | 0.34% |
| 13 | 2..2048 | 39.1% | 0.20% | 39.0% | 0.49% |
| 15–25 | 2..512 | 37–43% | 0.6–2.7% | 36–41% | 2.0–4.1% |

Closest near-misses are extremely close relatively (e.g. n=25, y=485,
rel. residual 5.4e−36, gcd=1; n=13, y=1874, rel. 4.0e−23) yet satisfy
or violate Le clauses at background rates. **Reading: near-miss data
neither supports nor undermines Le** — only exact solutions are
constrained; do not cite near-miss stats as evidence either way.

**Pell near-solutions** ((y−1)(2x+1)²−4yY²=−3y−1, Y arbitrary, not
necessarily y^k; y=2..100, X=2x+1≤50,000): 345 solutions, **every one**
has x≡0 or −1 (mod y), gcd(x,y)∈{1,y}, so **none satisfies both Le
clauses**. E.g. y=2: x=2,5,15,32,90,189,… (contains both known
solutions at Y=4=2², Y=64=2⁶). This is exactly the Yuan/He
contradiction shape: exact repunit solutions are Pell solutions with
Y=y^k; Le would force 1<gcd(x,y)<y for exceptional ones, Pell
congruence forbids it. Data illustrate; the descent/Pell argument is
the proof, and Le remains the unproved gate.

## Caveats
- Kernel estimates extrapolate one datum (bench13) under five scaling
  models; they are not a Lean run. Formulation must match bench
  (`decide +kernel`, maxRecDepth headroom).
- abc random instances test the inequality chains as implications with
  tight K; they do not test abc itself.
- Literature: absence of open Le/Yuan text is "not found in these
  searches", not proof none exists anywhere.
