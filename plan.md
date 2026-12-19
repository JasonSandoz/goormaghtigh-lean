# Plan — `Goormaghtigh.goormaghtigh_conjecture.R1.H1.R2`

<!-- Template: Status / Done / Open leaves / Next steps / Verification / Risks.
     Fill in for work done; leave sections as TODO on untouched branches. -->

## Status

- Reduction `R1.H1.R2` (@danwahl): **proved** (`lab/tree/R1.H1.R2.lean`, `main : H1 → H2 → R1.H1`).
- Leaf `H1` (Ramanujan–Nagell, $y=2$): **proved upstream** — no work needed.
- Leaf `H2` ($3 \le y < x$, $5 \le n$ odd, $y \mid x(x+1)$): **open** on Left to Solve (11 pts),
  but the parent odd-length case is proved completely on this branch (below), so closing
  `H2` is an assembly/packaging task, not new mathematics.
- Related: PR #308230 by @JasonSandoz listed on this step. Nothing submitted from
  `submission/` yet; no lease taken by this branch work.

## Done

- [x] Complete unconditional Lean proof of the odd-length case $R_n(y)=R_3(x)$,
      $n\ge5$ odd ⇒ $(y,x,n)=(2,5,5)$ or $(2,90,13)$ — write-up `H1_PROOF.md`,
      assembly `h1_complete_jay.lean`, standard axioms only.
      - Padé/BGK large bases $y\ge40$, $n\ge15$: `bgk*.lean`
      - Finite bases $3\le y\le39$ (quadratic order, $q$-adic, certificates):
        `qadic_aligned*.lean`, `quad_ideal_bridge*.lean`, `hensel_split_full.lean`, `composite_*.lean`
      - Runge $n\in\{5,7,9,11,13\}$: `runge*.lean`, `case35.lean`, `chunk1.lean`
      - $y=2$ Ramanujan–Nagell: `beal-nagell-ljunggren-main.tex`, `pell1.lean`
      - Small bases: `small_bases_3_4_7.lean`
- [x] Prepared reductions of leaf `H2` in `submission/` (checked, NOT submitted):
      `…H2.R1` Le-split (conditional on 2 literature leaves), `…H2.R2` Runge $n$-split
      ($n\le13$ discharged), `…H2.R3` Bugeaud–Shorey prime-power split.
      Verification record: `submission/MANIFEST.md`.
- [x] Branch pruned to R1.H1.R2-relevant files only (2026-12-18); README + this plan added.

## Open leaves

- `R1.H1.R2.H2` — exact statement in `README.md` §2. Expected vacuous (Yuan 2005:
  both solutions have $y=2$).

## Next steps

1. Decide submission shape with Jason: direct `H2` solution assembled from the H1 proof
   vs. submitting a prepared reduction (`…H2.R2`/`…H2.R3`) — direct close is preferable
   if the single-file embedding fits checker limits (30 min; see MANIFEST timings).
2. Bridge glue: `H2` hypotheses → H1-proof hypotheses ($y\ge3$ excludes both solutions,
   so derive `False`, then conclude either disjunct).
3. Re-verify against current upstream tree/R-numbering and lint before any lease/submit;
   confirm credit lines (@JasonSandoz; Gemini Neon High per repo convention).
4. Serialized Lean check of the final submission file (one check at a time, minimal imports);
   grep log independently; `#print axioms` = standard three.
5. Submit only with Jason's explicit approval.

## Verification

- Existing check logs beside each root `*.lean`; submission checks in `submission/check/`.
- No Lean check run during branch pruning/README work (2026-12-18) — statements copied
  verbatim from `lab/tree/R1.lean` and `lab/tree/R1.H1.R2.lean`.

## Risks / notes

- Single-file submission pin (Lean v4.33.1) vs. branch proof environment: re-check required.
- `…H2.R1` is conditional (Le leaves unproved in file) — do not submit as unconditional.
- Keep this branch scoped: H2-even/H3 material belongs on sibling branches / `main`.
