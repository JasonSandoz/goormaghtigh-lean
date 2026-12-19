# Plan — Goormaghtigh.goormaghtigh_conjecture (root)

## Status (known, 2026-12-18)

- Root: **open**, 63 pts. Reduction R1 (@tatashbar) accepted on site;
  `lab/tree/R1.lean` proves H1 → H2 → H3 → root.
- H1 (odd): open, 22 pts; leaves R1.H1.R1.H1, R1.H1.R2.H1 proved on site.
- H2 (even): open, 22 pts; leaf R1.H2.R2.H1 proved. Our repo closes
  $y\equiv2\pmod4$ and $y\le2000$; spectral tail gives $t\le22$ on
  $4\mid y$, $y>2000$ conditional on upstream `hg` (adapter checked clean,
  uncommitted on main — see main `plan.md`).
- H3 (both ≥4): open, 22 pts; untouched by us.
- 3 leaves proved, 12 open across the tree.

## Template (fill in as work lands)

- [ ] H1 closed (branch `…R1.H1`)
- [ ] H2 closed (branch `…R1.H2`)
- [ ] H3 closed (branch `…R1.H3`)
- [ ] Assemble `OMA.solution` single file; check axioms/sorry/lint
- [ ] Submit (Jason approval required)

## Notes

- Single-file submission cannot embed large closures (e.g. H2 spectral
  adapter + 798-module upstream); reductions are the realistic route.
- Rules: minimal imports; serialized Lean checks; credit @JasonSandoz,
  Gemini (Google) Neon High, OpenAI/Tariolle for spectral material.
