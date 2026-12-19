# Plan — `Goormaghtigh.goormaghtigh_conjecture.R1.H3.R1`

Template plan; filled in only where work has actually been done.
Status key: [ ] todo · [~] in progress · [x] done (with evidence) · [!] blocked.

## Target

Prove H1, H2, H3 of `lab/tree/R1.H3.R1.lean` (each 7 pts, all open),
which with the already-proved `theorem main` closes step R1.H3.
Exact statements: see `README.md`. Leaf work happens on the leaf
branches `...R1.H3.R1.H1` / `.H2` / `.H3`; this branch tracks the
reduction node itself.

## Status

- [x] Reduction stated and proved: `lab/tree/R1.H3.R1.lean`
  (`theorem main : H1 → H2 → H3 → R1.H3`, normalization + parity split).
  Credit @galkatz373. (Imported from the Left-to-Solve tree into this
  repo; not re-checked in this branch setup — no Lean run.)
- [x] Branch pruned to reduction-relevant files + README/plan
  (2026-12-18). Full repo remains on `main`.
- [ ] H1 (odd bases, even lengths) — open, untouched. See leaf branch
  `...R1.H3.R1.H1`.
- [ ] H2 (Mersenne branch $2^m-1 = R_n(y)$) — open, untouched.
- [ ] H3 (general odd-repunit branch) — open, untouched.
- [ ] Serialized Lean check of `lab/tree/R1.H3.R1.lean` in this branch's
  minimal-import form (orchestrator only; one Lean process at a time;
  minimal imports, never wholesale `import Mathlib`).
- [ ] Submission packaging once leaves close (single-file format,
  standard axioms only, credits per README).

## Approach sketch (per leaf, to be refined on leaf branches)

1. H1: half-length factorization $R_{2a}(x) = R_a(x)(x^a+1)$,
   LTE 2-adic valuation $v_2(R_m(x)) = v_2(x+1) + v_2(m) - 1$,
   primitive prime divisors (Zsigmondy / Bilu–Hanrot–Tzanakis).
2. H2: Mersenne vs repunit; order of 2 modulo prime divisors of
   $R_n(y)$, Catalan-type bounds, small-$n$ curves.
3. H3: primitive divisors on both sides, size squeeze
   $x^{m-1} < y^n$, $y^{n-1} < x^m$; fencepost family
   $R_n(y) = R_{2n-1}(x)$ already excluded (`fencepost.lean`).

## Rules

- Minimal Mathlib imports only; never wholesale `import Mathlib`.
- No two Lean checks concurrently (orchestrator serializes).
- No submission/push without Jason's explicit approval.
- Credit Gemini (Google) Neon High — theorem guidance — in derived work.
