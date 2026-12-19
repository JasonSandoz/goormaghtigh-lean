# Plan — `Goormaghtigh.goormaghtigh_conjecture.R1.H3.R1.H1`

Template plan; this step is untouched, so entries are template only.
Status key: [ ] todo · [~] in progress · [x] done (with evidence) · [!] blocked.

## Target

Prove (or disprove) H1 of `lab/tree/R1.H3.R1.lean`: odd bases
$3 \le x < y$, even lengths $4 \le n < m$, $6 \le m$,
$x+1 \mid R_m(x)$, $y+1 \mid R_n(y)$,
$(y-1)(x^m-1) = (x-1)(y^n-1)$, $R_m(x) = R_n(y)$ $\Rightarrow$ `False`.
Exact statement: see `README.md`. Open, 7 points.

## Status

- [x] Step stated; parent reduction `theorem main` proved in
  `lab/tree/R1.H3.R1.lean` (@galkatz373; imported, not re-checked here).
- [x] Branch pruned to step-relevant files + README/plan (2026-12-18).
  Full repo remains on `main`.
- [ ] Proof attempt — not started.
- [ ] Serialized Lean check of any new file (orchestrator only; one
  Lean process at a time; minimal imports, never wholesale
  `import Mathlib`).
- [ ] Submission packaging (single-file, standard axioms, credits).

## Approach sketch (template — refine before starting)

1. Half-length factorization $R_{2a}(x) = R_a(x)(x^a+1)$ and
   near-coprimality of the factors; match factors across sides.
2. LTE: $v_2(x+1) + v_2(m) = v_2(y+1) + v_2(n)$; odd-prime LTE analogues
   for $p \mid x+1$.
3. Primitive prime divisors (Zsigmondy / Bugeaud–Mignotte–Siksek /
   Bilu–Hanrot–Tzanakis): $p \equiv 1 \pmod m$, $\operatorname{ord}_p(y)
   \mid n$; bound $m$ vs $n$; handle Zsigmondy exceptions by hand.
4. Size squeeze $x^{m-1} < y^n$, $y^{n-1} < x^m$ + cross equation;
   small cases ($n = 4$, $m = 6$) as explicit curves/sieves.
5. Formalize incrementally in Lean with minimal imports; each lemma
   checked serialized by the orchestrator.

## Rules

- Minimal Mathlib imports only; never wholesale `import Mathlib`.
- No two Lean checks concurrently (orchestrator serializes).
- No submission/push without Jason's explicit approval.
- Credit Gemini (Google) Neon High — theorem guidance — in derived work.
