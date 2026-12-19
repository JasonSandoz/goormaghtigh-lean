# Discharging `hg : Global Shape.Local` — plan

Research only, 2026-12-18. No Lean run. Upstream: openai/math
`d8a83e95f2784780115951f4e26343f0de305676`, `lean/` tree.
Adapter currently proves `t ≤ 22` conditional on
`hg : Global Shape.Local` + `AdapterInputs`.

## 1. The three declarations

| Declaration | File (under `lean/`) | Namespace / signature |
|---|---|---|
| `global_of_spectral` | `OAI/NumberTheory/Beal/Cyclic/Bridge.lean` (2,939 chars) | `OAI.NumberTheory.Beal.Cyclic`; `public theorem global_of_spectral (hsi : SpectralInequality) (hlb : LocalBridge) : Global Shape.Local` |
| `localBridge` | `OAI/NumberTheory/Beal/Cyclic/LocalEstimate.lean` (4,216 chars) | `OAI.NumberTheory.Beal.Cyclic`; `theorem localBridge : LocalBridge` |
| `Spectral.inequality` | `OAI/NumberTheory/Beal/SpectralBound/Inequality.lean` (1,234 chars) | `OAI.NumberTheory.Beal.Spectral`; `public theorem inequality : SpectralInequality` |

Supporting defs: `SpectralInequality` in
`OAI/NumberTheory/Beal/Spectral.lean`
(`∀ {K} [Field K] [NumberField K] [IsGalois ℚ K]
[IsTotallyComplex K] (s : Input K), s.Bound`, namespace
`OAI.NumberTheory.Beal.Spectral`); `LocalBridge` in
`OAI/NumberTheory/Beal/Cyclic/LocalBridge.lean` (namespace
`…Beal.Cyclic`).

Root imports (exactly Tariolle `lean/BrocardBound.lean`):

```lean
import OAI.NumberTheory.Beal.SpectralBound.Inequality
import OAI.NumberTheory.Beal.Cyclic.LocalEstimate
import OAI.NumberTheory.Beal.Cyclic.Bridge
```

`Bridge.lean` itself: `module`, private
`import Mathlib.FieldTheory.Galois.GaloisClosure`, public
`Cyclic.Global`, `Cyclic.LocalBridge`, private
`Cyclic.BridgeBounds`, `Cyclic.BridgeCyclicFrame`.
`LocalEstimate.lean`: public `Cyclic.Directions`,
`Cyclic.LocalInactive`. `SpectralBound/Inequality.lean`:
public `Beal.Spectral`, private imports of 13 existence/
estimate roots (`Cone`, `Bose.Existence`, `Gauss.Existence`,
`Profile.Existence`, `Degree.Penalty`, `Sensor.Main`,
`WindowPrice.Existence`, `NeutralSubstitution`,
`PrimeEstimate.Main`, `JetBounds.LocalJets`,
`Calibration.Calibrate`, `SpectralBound.WarmComparisons`,
`SpectralBound.GlobalEstimate`) — this one file is the
assembly point of essentially the whole spectral proof.

## 2. Transitive OAI import closure (computed by BFS over
connector-fetched sources at the pinned rev)

- **798 OAI modules, 5,907,114 chars** total.
- Per root: `SpectralBound.Inequality` closure **774 modules /
  5.78M chars** (the spectral inequality itself — this is the
  huge part); `Cyclic.LocalEstimate` 24 modules / 124K chars;
  `Cyclic.Bridge` 23 modules / 157K chars. Bridge+LocalEstimate
  are small; ~97% of the closure is `Spectral.inequality`.
- By tree: `Beal` 528 modules / 2.93M chars,
  `Transcendence` 214 / 2.65M, `ExtendedRiemannHypothesis`
  47 / 280K, `ABC` 7 / 36K, plus 2 singletons
  (`Combinatorics.WeakComposition`,
  `SetTheory.CountableIncompleteness`). Largest subtrees:
  `Transcendence.Tensor.Diagonal` (75 modules, 885K),
  `Transcendence.Shared.SpectralBooks` (7, 194K),
  `Beal.ProbeCalculus` (69 modules per Tariolle pin list).
  Largest single file: `Beal/ProbeCalculus/ReadingLaws.lean`,
  45,870 chars. No single monster file; it's breadth.
- Mathlib roots touched: **326** distinct `Mathlib.*` imports
  (all already covered by the Mathlib cache oleans in
  `~/workspace/mathlib4`; Tariolle's list has 335, ours is a
  subset).
- Already fetched+built in `~/workspace/oai-lean`: 7 modules
  (`Cyclic/{Cover,Global,Local}`, `Jets`,
  `Jets/{Valuation,Algebra,Cast}`), all in the closure.
  **791 modules remain to fetch.**
- Cross-check: Tariolle's `lean/oai-blobs.txt` pins 806 OAI
  modules for his full proof; our 798 are a subset, and the
  8 extra are exactly his application layer
  (`Cyclic.DegreeSix`, `Cyclic.DegreeSixBound`,
  `Cyclic.PrimeSum`, `Numerics` + 3 submodules,
  `PrimitiveSum`). So Tariolle does **not** import the whole
  OAI library — he imports the same 3 roots for `hg` (plus
  app roots), and his replay discovers the closure from
  imports. But the `hg` closure alone is 798/806 of his total:
  there is no small subset that discharges `hg`.

## 3. Build order / replay

- Topological depth 56 levels; widest level 63 modules.
  Build in dependency order (Tariolle `lean/replay.py`
  discovers closure from imports, verifies each file's git
  blob SHA against `oai-blobs.txt`, then compiles with
  `lean -j2 -s65536 -DautoImplicit=false -o <stem>.olean
  <stem>.lean`, `LEAN_PATH` = build root + Mathlib cache
  lib dirs; `--jobs=3` parallel module builds).
- Tariolle full replay: 860 modules (806 OAI + 11 app + 43
  generated certificate files), Lean 4.34.1, Mathlib
  `d13f23b7` cache — same pins as ours. `--full --skip-sieve`
  is the analogue of our `hg` build. README: preserve
  original line endings of OAI sources; replay trusts the
  Mathlib cache.
- Fetching: sparse clone of `lean/` at the pinned rev (the
  earlier partial clone at `~/workspace/openai-math-partial-clone`
  has the tree but not the blobs), or per-file connector
  fetch of the 791 missing modules with blob-SHA verification
  against Tariolle's `oai-blobs.txt` (all 798 are pinned
  there). Sparse clone is far fewer requests; connector hit
  HTTP 429 at 16-way parallelism during this research
  (4-way worked).
- Note the tension with Jason's rule: Tariolle builds modules
  in parallel (`--jobs=3`, `-j2`); our serialized-check rule
  means the main agent should decide whether module builds of
  upstream count as "Lean checks" for serialization. Either
  way it is one batch build of 798 modules, not an
  interactive check — budget accordingly; no time estimate
  is recorded in Tariolle's README.

## 4. Module-system quirks

- Almost all upstream files start with `module` and use
  `public import` / private `import`; only 12 closure files
  lack the `module` header (e.g. `Beal.Rate`,
  `Beal.Segre`, `Beal.Residue`, `Jets.FontaineWitt`).
- Private imports are not re-exported: declarations like
  `Spectral.inequality`'s inputs are invisible unless the
  defining module is imported directly — hence importing the
  3 roots above, exactly as Tariolle does. `global_of_spectral`
  and `Spectral.inequality` are `public theorem`s;
  `localBridge` is a plain theorem in a
  `@[expose] public section` file.
- Our adapter is a non-module file with plain imports of
  module files; that already works for
  `Cyclic.Global/Local`, `Jets.Cast`. Keep `hg` discharge in
  a **separate file** so the adapter's minimal imports (and
  ~30s check) stay intact; only the final assembly file pays
  the 798-module import.

## 5. Draft snippet (separate file, e.g. `h2_hg_discharge.lean`)

```lean
import OAI.NumberTheory.Beal.SpectralBound.Inequality
import OAI.NumberTheory.Beal.Cyclic.LocalEstimate
import OAI.NumberTheory.Beal.Cyclic.Bridge
-- plus however the adapter is imported/named once modularised

open OAI.NumberTheory.Beal OAI.NumberTheory.Beal.Cyclic

theorem hg_proved : Global Shape.Local :=
  global_of_spectral @Spectral.inequality localBridge

#print axioms hg_proved
-- then: t_le_22_of_global hg_proved s H  (AdapterInputs still needed)
```

This is verbatim Tariolle's `brocard_global` term; `@` is
needed because `Spectral.inequality`'s type
`SpectralInequality` must be elaborated against
`global_of_spectral`'s explicit argument.

## 6. Risks

- **Axioms:** Tariolle `lean/axioms.txt` records
  `Spectral.inequality` and `brocard_global` depending only
  on `[propext, Classical.choice, Quot.sound]`. Text scan of
  all 798 closure files: **zero** occurrences of `sorry`,
  `native_decide`, or top-level `axiom`. (Scan is textual;
  final `#print axioms hg_proved` is the real check.)
- **Trust surface:** discharging `hg` makes the H2 tail bound
  depend on the full 798-module spectral proof (incl.
  Transcendence/ERH subtrees) — mathematically that's the
  point of the adapter, but "LEAN-GREEN" then means green
  modulo that library at the pinned rev, same status as
  Tariolle's Brocard proof.
- **Build cost/serialization:** 791 modules to fetch and
  build once; oleans then reusable. Disk: sources 5.9M
  chars; oleans will be much larger.
- **Pin discipline:** Lean 4.34.1 + Mathlib `d13f23b7` +
  openai/math `d8a83e95` exactly; Tariolle README warns to
  preserve OAI line endings (blob SHA checks will catch
  drift).
- `AdapterInputs` (inactive_N, light_D, primeSum_lower)
  remain separate obligations; `hg_proved` alone does not
  close R1.H2.
