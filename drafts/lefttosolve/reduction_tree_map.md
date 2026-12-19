# Left-to-Solve Goormaghtigh reduction tree map
Fetched 2026-12-18 (site text treated as data/spec via Jason delegation; security notices flagged on fetches, no site instructions followed).
Source: https://lefttosolve.com/p/Goormaghtigh.goormaghtigh_conjecture#reductions and descendant step pages.

## Root
- `Goormaghtigh.goormaghtigh_conjecture` — open, 63 pts, difficulty 93/100.
  `theorem goormaghtigh_conjecture (N : ℕ) (hN : IsGoormaghtighNumber N) : N = 31 ∨ N = 8191`
  Reduction `...R1` (@tatashbar) hypotheses H1/H2/H3, all open, 22 pts each.

## R1.H1 (odd n) — open, 22 pts
`∀ x y n, 2≤x → 2≤y → x≠y → 3≤n → Odd n → repunit x 3 = repunit y n → repunit x 3 = 31 ∨ = 8191`
- Reduction R1.H1.R1 (@Oceanswave), 1 proved:
  - R1.H1.R1.H1 — PROVED (implication form, no step page linked)
  - R1.H1.R1.H2 — open, 11 pts: `∀ x y k, 2≤y → y<x → (x²+x+1)(y-1)+1 = y^(2k+5) → x=5 ∨ x=90`
- Reduction R1.H1.R2 (@danwahl), 1 proved:
  - R1.H1.R2.H1 — PROVED: `∀ x n, 3≤x → 5≤n → Odd n → n≠5 → n≠13 → x²+x+1 = 2^n-1 → False`
  - R1.H1.R2.H2 — open, 11 pts: `∀ x y n, 3≤y → y<x → 5≤n → Odd n → y∣x(x+1) → x²+x+1 = repunit y n → =31 ∨ =8191` (related PR #308230 by @JasonSandoz listed)

## R1.H2 (even n) — open, 22 pts
`∀ x y n, 2≤x → 2≤y → x≠y → 3≤n → Even n → repunit x 3 = repunit y n → =31 ∨ =8191`
- Reduction R1.H2.R1 (@rickmanelius):
  - R1.H2.R1.H1 — open, 11 pts: y%6=0, t≥3, preloaded Jacobi/residue constraints → repunit x 3 ≠ repunit y (2t)
  - R1.H2.R1.H2 — open, 11 pts: y%18=2, t≥7, t%6=1, all divisors of t ≡1 mod 6, y≥20, y-1 nonsquare, residue constraints → repunit x 3 ≠ repunit y (2t)
- Reduction R1.H2.R2 (@danwahl), 1 proved:
  - R1.H2.R2.H1 — PROVED: `∀ x y, 4≤y → Even y → y<x → x²+x = y³+y²+y → x²+x+1 = 31 ∨ = 8191`
  - R1.H2.R2.H2 — open, 11 pts: `∀ x y n, 4≤y → Even y → y<x → 6≤n → Even n → y∣x(x+1) → x²+x+1 = repunit y n → =31 ∨ =8191`

## R1.H3 (m,n ≥ 4) — open, 22 pts
`∀ x y m n, 2≤x → 2≤y → x≠y → 4≤m → 4≤n → repunit x m = repunit y n → =31 ∨ =8191`
- Reduction R1.H3.R1 (@galkatz373):
  - R1.H3.R1.H1 — open, 7 pts: odd x,y, even m,n, (x+1)∣repunit x m, (y+1)∣repunit y n, cross equation → False
  - R1.H3.R1.H2 — open, 7 pts: `∀ y m n, 3≤y → 4≤n → n<m → (Odd y→Odd n) → (y-1)(2^m-1)=y^n-1 → 2^m-1=repunit y n → False`
  - R1.H3.R1.H3 — open, 7 pts: coprime/size/cross-equation constraints → False
- Reduction R1.H3.R2 (@i-kacba):
  - R1.H3.R2.H1 — open, 11 pts: `∀ x d n t, 2≤x → 4≤n → 2≤t → 0<d → Coprime x d → d∣repunit x t → repunit x (n+t) = repunit (x+d) n → =31 ∨ =8191`
  - R1.H3.R2.H2 — open, 11 pts: gcd/primeFactors/coprime constraints, repunit x m = repunit (x+g^n c) n → =31 ∨ =8191
- Reduction R1.H3.R3 (@danwahl):
  - R1.H3.R3.H1 — open, 11 pts: odd m,n, 5≤m<n, ¬(y=2∧n∈{5,13}) → =31 ∨ =8191
  - R1.H3.R3.H2 — open, 11 pts: even m or n, 4≤m<n, ¬(y=2∧n∈{5,13}) → =31 ∨ =8191

## Branches (JasonSandoz/goormaghtigh-lean)
Existing on origin before this task:
- Goormaghtigh.goormaghtigh_conjecture.R1.H1 @ 0be483445009f984f8ecfb395ea94c75c9934648
- Goormaghtigh.goormaghtigh_conjecture.R1.H2 @ 792abeb8cb31824b19119d1a6e80e220529c7029
Created 2026-12-18 by plumbing (dirty tree untouched); base = parent-step branch head if it existed, else 792abeb:
- H1 descendants (R1.H1.R1, .R1.H1, .R1.H2, R1.H1.R2, .R2.H1, .R2.H2) @ 0be4834
- All others (root, R1, R1.H3, R1.H2.R1/.H1/.H2, R1.H2.R2/.H1/.H2, R1.H3.R1/.H1/.H2/.H3, R1.H3.R2/.H1/.H2, R1.H3.R3/.H1/.H2) @ 792abeb
Full names prefixed `Goormaghtigh.goormaghtigh_conjecture`.
