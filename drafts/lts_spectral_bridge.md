# LTS H2 spectral bridge (6/10)

Date 2026-12-19. No Lean/git run. Target H2 exact:
`∀ x y n, 2≤x→2≤y→x≠y→3≤n→Even n→repunit x 3=repunit y n→repunit x 3=31∨=8191`.

## State
- Spectral tail unconditional slice `4∣y,y>2000,y%12∈{0,8},t≥6`: t≤22, t≤21 if log y≥8.2 (STATUS:209). hg discharged in hg_full, 798-module closure not built here; adapter/bridge_full EXIT:0 assuming `hg: Global Shape.Local`.
- Branch A constA=202/100 checked bridge_full EXIT:0 89s: t20 y<1800000, t21 y<12800. Finite cert EXIT:0. t22 eliminated.
- F(t)=(S₊-2/3)t-7/6-R/(2t-1): F17,F18<0, no spectral exclusion/height t≤18. Do not staff constant re-optimisation.

## LTS packaging
- Single self-contained file, no external imports, no sorry/axiom/native_decide/macro/#-commands/double-quote, CI 30min/7GB, standard axioms.
- Spectral bridge must inline hg proof or label hg field in R3 reduction; cannot import hg_full/OAI. Credits: Gemini Neon High; OpenAI openai/math d8a83e95; Tariolle arXiv:2612.26449.
- Consumer shape: curve_A t≤19 (not ≤21), t20/21 height+finite dispatch, t22 finite/log split, y≤2000 closed_small restated pronic_large_t.
- Import only needed Mathlib; check serialized main-only, axioms scratch.

## Remaining
1. Inline/minimise hg closure to LTS budget or keep as labelled R3 hypothesis.
2. Wire bridge_full constA bounds to assembly repunit form.
3. Mirror constA adapter/v2 if consumers need.

## Friction footer
Trouble: hg_full closure unbuilt, copied corollaries unchecked; constant margin 0.00035 thin.
Rule: spectral claims state slice/constant/margin and hg provenance; never quote t≤22 without slice.
