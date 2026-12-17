# Banwait Ramanujan–Nagell Lean — source verification (2026-12-16)

**Verdict: PASS — arXiv:2604.09808 exists and matches the roadmap's description**
(with two naming/version caveats below). Verified via arXiv abstract page,
arXiv API (`export.arxiv.org/api/query?id_list=2604.09808`, totalResults=1),
the v2 PDF text, the project page, and GitHub raw/API HEAD checks.
No Lean was built (CPU discipline); sorry-freeness is the paper's claim, not
independently re-checked here.

## Bibliographic

- Title: *A formal proof of the Ramanujan--Nagell theorem in Lean 4*
- Author: Barinder S. Banwait (sole author; London, UK)
- arXiv:2604.09808 [math.NT], secondary cs.LO; MSC 11D61, 68V20; 11R04
- Submitted v1: 10 Apr 2026 18:32 UTC; **v2: 1 Jun 2026 17:53 UTC** (current)
- DOI: 10.48550/arXiv.2604.09808
- arXiv license: arXiv.org perpetual non-exclusive license
  (`arxiv.org/licenses/nonexclusive-distrib/1.0/`) — **not** CC; paper text
  is not freely redistributable beyond arXiv terms.
- v2 comment: formalization rewritten to work directly in the Euclidean
  domain R = ℤ[(1+√−7)/2] rather than via ring of integers of ℚ(√−7),
  shortening ~3,570 → ~1,800 lines. (v1 abstract still mentions ring of
  integers / class number / unit group computation; v2 abstract on the abs
  page was not updated to match — the PDF abstract is the v2 one.)

## Statement (exact form)

Ramanujan–Nagell: the only integer solutions of x² + 7 = 2ⁿ are
(n, x) ∈ {(3, ±1), (4, ±3), (5, ±5), (7, ±11), (15, ±181)}.

Lean main theorem (`Basic.lean`, as printed in paper §3.1):

```lean
theorem RamanujanNagell :
  ∀ x : ℤ, ∀ n : ℕ, x^2 + 7 = 2^n →
    (x, n) = (1, 3) ∨ (x, n) = (-1, 3)
    ∨ (x, n) = (3, 4) ∨ (x, n) = (-3, 4)
    ∨ (x, n) = (5, 5) ∨ (x, n) = (-5, 5)
    ∨ (x, n) = (11, 7) ∨ (x, n) = (-11, 7)
    ∨ (x, n) = (181, 15) ∨ (x, n) = (-181, 15)
```

Note: x : ℤ, n : ℕ, equation in ℤ (2^n coerced). Both parities of n covered
(even case elementary: (2^{n/2}+x)(2^{n/2}−x)=7 ⇒ n=4).

Goormaghtigh translation (a=2, N=3): R_M(2) = 2^M − 1 = b²+b+1
⇔ (2b+1)² + 7 = 2^{M+2}. So x = 2b+1, n = M+2; solutions M=5,b=5 (x=11,n=7)
and M=13,b=90 (x=181,n=15); RN solutions with x even-ish/small n give no
b ≥ 2, M ≥ 3 cases beyond these. Spot-checked numerically (see round10).

## Formalization architecture (paper §3)

- Two files, ~1,811 LOC total, 83 decls:
  - `Helpers.lean` — 506 LOC, 42 decls. **Caveat:** paper's Table 1 and §3.2
    text misprint it as `Helper.lean`; the actual repo file is
    `RamanujanNagell/Helpers.lean` (verified: raw HEAD 200 for Helpers.lean,
    404 for Helper.lean).
  - `Basic.lean` — 1,305 LOC, 41 decls (`RamanujanNagell/Basic.lean`, 200).
- Ring: R = ℤ[(1+√−7)/2] as Mathlib `QuadraticAlgebra ℤ (-2) 1`,
  θ = ⟨0,1⟩, θ′ = ⟨1,−1⟩, θ² = θ−2, θθ′ = 2, norm N(x+yθ) = x²+xy+2y².
  Exactly as roadmap stated.
- Euclidean domain instance (`instEuclideanDomain`, norm-Euclidean rounding,
  bound 11/16; ~170 lines) ⇒ PID ⇒ UFD; units ±1 (`units_pm_one`);
  θ, θ′ prime, non-associated.
- Proof proper: factorization (x²+7)/4 = θ^m θ′^m (m = n−2 odd ≥ 3),
  sign argument ⇒ −2θ+1 = θ^m − θ′^m (`main_m_condition`); binomial
  expansion mod 7 ⇒ m ≡ 3, 5, 13 (mod 42)
  (`odd_case_only_three_values_mod_42`); uniqueness per class via 7-adic
  valuation (`at_most_one_m_per_class`, v₇(B_d) = v₇(d) binomial analysis —
  the "7-adic LTE" ingredient; paper §2.7 uses LTE v₇(2^d−1) = 1 + v₇(d)
  in the math exposition).
- Sorry-free claim: paper states no `sorry`, `#print axioms RamanujanNagell`
  gives only `propext`, `Classical.choice`, `Quot.sound`. **Claim only —
  not re-verified here (no builds per constraints).**
- Toolchain: **Lean v4.30.0**, Mathlib commit `fa08db7d` (paper §3.2;
  repo `lean-toolchain` confirms `leanprover/lean4:v4.30.0`). Note our
  machine is on Lean 4.33.1 — a port would need a toolchain/Mathlib bump
  check. Project raises `maxSynthPendingDepth` to 3 in lakefile
  (`lakefile.toml` present in repo).

## Code availability / license

- Project page: https://barindersbanwait.com/ramanujan_nagell/
  (blueprint + dependency graph linked there).
- GitHub: https://github.com/BarinderBanwait/ramanujan_nagell
  (default branch `master`, pushed 2026-10-02 per API; legacy branch/tag
  `legacy-OK-formalization` holds the ~3,570-line ring-of-integers version).
- **Code license: Apache-2.0** (GitHub API license field; `LICENSE` file
  present, raw HEAD 200). Porting with attribution is license-clean.
  (GitHub API tree listing hit rate limit; file existence verified by raw
  HEAD requests instead. Full tree not enumerated.)

## Roadmap cross-check

All roadmap claims confirmed: existence, author, sorry-free claim,
Helpers.lean + Basic.lean, `QuadraticAlgebra ℤ (-2) 1`, 7-adic LTE step.
Additions: v2 is the Euclidean-domain rewrite (1,811 LOC, not 3,570);
Lean v4.30.0 / Mathlib fa08db7d; Apache-2.0 code vs non-exclusive arXiv
paper license; Helper/Helpers typo in paper table.
