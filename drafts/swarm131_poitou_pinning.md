# swarm131 Poitou pinning — archIntegral/gammaC/piC patch text

Scope ONLY this file. `drafts/PoitouLinkage.lean` NOT edited;
no Lean/GHA/git run by author. All Lean below is patch text
for main to apply + check (serialized slot). Input:
swarm128_poitou_r3 §0 (pin first; `m2pin : True` vacuity hole).
Labels unchanged, pays nothing:
`delta_paid=0 poitou_owed=1 grh=1` at t10/t11/t12/C13/t14.

## Decision: delete the parameters, do not add equality fields

Two shapes were available: (a) keep `archIntegral gammaC piC`
as structure parameters and add pinning fields
`archIntegral = archIntegralOf …`, `gammaC = …`, `piC = …`;
(b) delete the three parameters and substitute the pinned
terms directly in `aPin`. This draft is (b), per swarm128 §0
("restate `aPin`/`r4` with … substituted"):

- (b) has no dischargeable equality fields and no way to
  instantiate the structure with unpinned values; (a) keeps
  three free reals in every signature forever.
- Breakage is nil in-tree: grep finds no Lean consumer of
  `PoitouLinkage`/`delta_class_le_of_linkage` outside
  `PoitouLinkage.lean` itself (only a comment in
  `PoitouLogSound.lean`). Only the bridge theorem in the
  same file changes signature. Older swarm .md specs listing
  the parameter list go stale; they are not consumers.
- `gammaC`/`piC` are retired names, not wrapper defs:
  `aPin` writes `Real.eulerMascheroniConstant` and `Real.pi`
  directly, so there is no unfolding step between the
  statement and the Mathlib constants. `archIntegral`
  becomes the definition `archIntegralOf` (it depends on
  `f n r1`, so it cannot be a constant).

## 1. Exact definitions (insert after `Hfun`, current line 49)

```lean
/-- Archimedean integral of (1 - f) * H over (0, ∞), Bochner
    integral w.r.t. Lebesgue volume restricted to Ioi 0.
    Definition only: integrability is NOT asserted here.
    If the integrand is not integrable the Bochner integral
    is 0 by Mathlib convention, so every use that needs the
    analytic value must carry an IntegrableOn hypothesis
    (swarm128 R3.3 hInt). Pinned as a function of f; f itself
    is pinned only by the F2 identification, still owed. -/
noncomputable def archIntegralOf (f : ℝ → ℝ) (n r1 : ℕ) : ℝ :=
  ∫ x in Set.Ioi (0 : ℝ), (1 - f x) * Hfun n r1 x
```

That is the only new definition. The constants need none:

- gamma := `Real.eulerMascheroniConstant`
  (Mathlib module `Mathlib.NumberTheory.Harmonic.EulerMascheroni`;
  spelling/module confirmed against current Mathlib docs by
  web search this lane, NOT against the repo pin — main
  check is the arbiter, swarm128 "do not invent" discharged
  as far as possible without running Lean).
- pi := `Real.pi` (already imported via
  `Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic`,
  current line 4; no new import).
- Set-integral notation `∫ x in s, …` defaults to
  `∂volume` (Mathlib docs); the Lebesgue import below makes
  the `volume` instance on ℝ explicit rather than relying
  on transitivity.

## 2. Patch hunks (anchored to current 316-line file)

### Hunk A — imports (after current line 5, alphabetical)

```diff
 import Mathlib.LinearAlgebra.Dimension.Finrank
+import Mathlib.MeasureTheory.Integral.SetIntegral
+import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
+import Mathlib.NumberTheory.Harmonic.EulerMascheroni
 import Mathlib.NumberTheory.NumberField.Embeddings
```

Risk, stated plainly: if the pinned Mathlib has renamed
`Integral.SetIntegral` (newer Mathlib reorganised Bochner
files), only this import line changes — the definition text
does not. Do not pre-emptively swap on speculation
(swarm123 rule); let the check return the fix-forward.

### Hunk B — definition insertion (after `Hfun`, line 49)

Insert the §1 block verbatim between `Hfun` and
`twoTorsion`. Placement is forced: `archIntegralOf` uses
`Hfun`; nothing before line 49 may reference it.

### Hunk C — structure doc + parameters (lines 91–113)

```diff
 /-- Tier 1 linkage structure. Parameters K B cert deltaClass
     ClS Sfin classOf Hknown fAnalytic are the pinned list;
-    OK absNorm twoRank discK P A poleIntegral archIntegral
-    gammaC piC elemAb2 splits are abstract parameters with
+    OK absNorm twoRank discK P A poleIntegral elemAb2 splits
+    are abstract parameters with
     pinning fields or owed-step comments (never free:
     swarm112 section 5.2 banned shape 2). P is the prime
     sum and A the analytic ceiling, pinned by m2_pin and
-    a_pin; elemAb2 L is: L/K Galois, elementary abelian
+    a_pin. The archimedean integral, Euler-Mascheroni
+    constant and pi are NOT parameters: aPin writes
+    archIntegralOf fAnalytic cert.n cert.r1,
+    Real.eulerMascheroniConstant and Real.pi directly
+    (swarm131 pinning). elemAb2 L is: L/K Galois,
+    elementary abelian
     2-group, unramified at all finite and infinite places
     (owed step 7 unfolding); splits L 𝔭 is: every prime of
     L above 𝔭 has ramification index 1 and residue degree
     1, strength to be matched verbatim at M1 (owed step 7).
     Field count: K1-K3, D1-D5, R1-R2, W1-W6, F1-F4, F-dom,
     F-pole, M1, M2, L5, R4 = 26 named obligations. -/
 structure PoitouLinkage (K : Type*) [Field K] [NumberField K]
     (B : ℕ) (cert : BDDFCertData) (deltaClass : ℕ)
     (ClS : Type*) [AddCommGroup ClS]
     (OK : Type*) [CommRing OK]
     (Sfin : Finset ℕ) (classOf : Ideal OK → ClS)
     (Hknown : AddSubgroup ClS) (fAnalytic : ℝ → ℝ)
     (absNorm : Ideal OK → ℕ)
-    (twoRank : ℕ) (discK : ℤ) (P A poleIntegral archIntegral
-      gammaC piC : ℝ)
+    (twoRank : ℕ) (discK : ℤ) (P A poleIntegral : ℝ)
     (elemAb2 : Type → Prop)
     (splits : Type → Ideal OK → Prop) where
```

Field count stays 26: no field is added or deleted (see
Hunk D on `m2pin`). Header comment lines 18–20 already list
only the surviving abstract parameters and need no change;
append one sentence there if main wants the pinning noted
in the header too — optional, not load-bearing.

### Hunk D — `m2pin` narrowed, `aPin` restated (lines 213–224)

`m2pin : True` is KEPT but its doc narrowed to the one
obligation it still tracks (P). Deleting it would silently
drop the P-pinning placeholder from the field count;
keeping the old doc would falsely claim arch/gamma/pi are
pinned by a `True` field. `aPin` is the actual restatement:

```diff
-  /-- M2 (a)/(c): P pinning: P is the same prime sum as
-      in L5, same summands, fAnalytic and L; archIntegral
-      pins the integral of (1 - fAnalytic) * Hfun, gammaC
-      pins Euler-Mascheroni, piC pins pi. Identification
-      lemma owed step 10. -/
+  /-- M2 (a)/(c): P pinning ONLY: P is the same prime sum
+      as in L5, same summands, fAnalytic and L.
+      Identification lemma owed step 10. (Archimedean
+      integral, gamma and pi were pinned by definition in
+      aPin, swarm131; they are not fields and not part of
+      this placeholder.) -/
   m2pin : True
-  /-- A pinning (a): A has the pinned ceiling shape
-      log|D_K| - n (gamma + log 4pi) - 1 + archIntegral
-      + 4 * poleIntegral / d. Owed step 10. -/
+  /-- A pinning (a): A is exactly
+      log|D_K| - n (gamma + log 4pi) - 1
+        + archIntegralOf fAnalytic cert.n cert.r1
+        + 4 * poleIntegral / d
+      with gamma = Real.eulerMascheroniConstant and
+      pi = Real.pi written out (swarm131). Matching this
+      shape against the M1 candidate is owed step 10; the
+      terms themselves are no longer free parameters. -/
   aPin : A = Real.log |(discK : ℝ)| -
-      (cert.n : ℝ) * (gammaC + Real.log (4 * piC)) - 1 +
-      archIntegral + 4 * poleIntegral / (cert.d : ℝ)
+      (cert.n : ℝ) * (Real.eulerMascheroniConstant +
+        Real.log (4 * Real.pi)) - 1 +
+      archIntegralOf fAnalytic cert.n cert.r1 +
+      4 * poleIntegral / (cert.d : ℝ)
```

Grouping is unchanged from the current statement:
`log|D_K| - n*(gamma + log 4pi) - 1 + arch + 4*pole/d`,
left-associated exactly as before.

### Hunk E — `r4` (lines 230–233): NO textual change, on purpose

```lean
  r4 : B < deltaClass → A ≤ (poitouCeilingUpper cert : ℝ)
```

`r4` never mentioned the three parameters; it bounds `A`,
and `aPin` now pins `A` to pinned terms, so `r4` is
restated in content with zero text change. Writing the
expanded LHS into `r4` as well would duplicate the `aPin`
expression in two fields that can drift apart. The expanded
reading, for whoever discharges R4 via swarm128 R3.5
(`r4_of_parts`, whose conclusion is exactly this), is
obtained by rewriting with `aPin` once at the use site:

```lean
-- reading of r4 after Hunk D (not a new field):
-- B < deltaClass →
--   Real.log |(discK : ℝ)|
--     - (cert.n : ℝ) * (Real.eulerMascheroniConstant
--         + Real.log (4 * Real.pi)) - 1
--     + archIntegralOf fAnalytic cert.n cert.r1
--     + 4 * poleIntegral / (cert.d : ℝ)
--   ≤ (poitouCeilingUpper cert : ℝ)
```

### Hunk F — bridge theorem signature (lines 250–256)

```diff
     (twoRank : ℕ) (discK : ℤ)
-    (P A poleIntegral archIntegral gammaC piC : ℝ)
+    (P A poleIntegral : ℝ)
     (elemAb2 : Type → Prop)
     (splits : Type → Ideal OK → Prop)
     (link : PoitouLinkage K B cert deltaClass ClS OK Sfin
       classOf Hknown fAnalytic absNorm twoRank discK
-      P A poleIntegral archIntegral gammaC piC elemAb2
-      splits)
+      P A poleIntegral elemAb2 splits)
```

Proof body (lines 259–268) is untouched: it uses only
`link.l5`, `link.m1`, `link.r4`, none of which change type.

## 3. What this does NOT pin (residual vacuity, do not over-claim)

- `fAnalytic` is still abstract (only `f2` pointwise
  clauses). `archIntegralOf fAnalytic cert.n cert.r1` is
  pinned as a function of `fAnalytic`, not as a number;
  the F2 plateau identification is still owed, and until
  it lands R3's `hHughes` for `fAnalytic` is still a
  hypothesis (swarm128 §2 R3.3, §4).
- Integrability: definition ≠ analytic value. Non-integrable
  integrand ⇒ Bochner integral `0` by convention, and near
  `x = 0`, `Hfun ~ n/x + r1/2`, so integrability genuinely
  depends on `1 - fAnalytic x → 0` fast enough. Every R3
  use must carry `IntegrableOn … (Set.Ioi 0)` (R3.3 `hInt`);
  pinning alone does not make `aPin`'s arch term the
  improper integral of the explicit formula. M1 matching
  (step 10) must also confirm the candidate's archimedean
  integral is over `(0, ∞)` with this kernel/sign — that is
  journal-gated and untouched here.
- `poleIntegral` remains an abstract parameter (swarm128 §0
  scoped it out). Note it is pinned only through `fPole`:
  `4 * poleIntegral / cert.d = poleTerm …` determines it
  iff `cert.d ≠ 0`; the linkage structure alone allows
  `cert.d = 0` (checker excludes it, structure does not),
  in which case `poleIntegral` is free. Pinning it needs
  the integral domain confirmed first (whole line vs
  `(0, ∞)` changes the value by the evenness factor; do
  not guess) — separate lane, after M1 matching.
- `P` remains pinned only by the `m2pin : True` placeholder
  (now honestly scoped to P alone). `A` is pinned by
  `aPin`; `discK`, `twoRank`, `OK`, `absNorm`, `elemAb2`,
  `splits` identifications unchanged and still owed.
- No label flips, no field discharged: R4 still needs
  R1 + F-pole + R3 moments; M1 still journal-gated.

## 4. Acceptance for main

1. Apply Hunks A–D, F verbatim (E is a deliberate no-op).
2. `grep -w -E 'archIntegral|gammaC|piC' drafts/PoitouLinkage.lean`
   returns nothing (`archIntegralOf` must not match; `-w`
   is load-bearing). `grep -c 'archIntegralOf'` = 4
   (definition, structure doc, `aPin` doc, `aPin` itself),
   before any optional header sentence.
3. One serialized local or GHA Lean check dispatched by
   main (`--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`,
   RESULT+EXIT in slot.log, `PoitouBDDFCert.olean` pre-built
   on LEAN_PATH as the file header already requires),
   EXIT:0, `#print axioms delta_class_le_of_linkage`
   standard only, zero sorry/native_decide.
4. If the check fails only on the `SetIntegral` import name
   or `eulerMascheroniConstant` spelling, fix-forward is
   confined to Hunk A / that one identifier; the statement
   shapes above do not change.
5. Quote afterwards as: arch/gamma/pi pinned by definition;
   `delta_paid=0 poitou_owed=1 grh=1` unchanged; next is
   swarm128 §3 pricing decision, then R3.1–R3.5.

RESULT swarm131_poitou_pinning patch=delete_archIntegral_gammaC_piC_params+archIntegralOf_def+aPin_substituted r4_text_unchanged_content_restated m2pin_narrowed_to_P_only field_count=26 consumers_broken=0 gamma=Real.eulerMascheroniConstant pi=Real.pi imports_added=3 residual=fAnalytic_F2+integrability_hInt+poleIntegral_domain_and_d0+P_m2pin lean_run=0 delta_paid=0 poitou_owed=1 grh=1
EXIT:0

## Friction footer

- Trouble: swarm128 §0 said "restate `aPin`/`r4`", but `r4`
  contains none of the three names — a literal-minded patch
  would either duplicate the expanded expression into `r4`
  (drift risk) or report `r4` forgotten. Rule: pinning
  briefs name which fields textually change vs change only
  through a pinning equation (done in Hunk E).
- Trouble: `m2pin : True` bundled three obligations (P,
  arch, gamma/pi); pinning two-thirds of it tempts deleting
  the field and silently dropping the P placeholder.
  Rule: when a bundled placeholder is partly discharged,
  narrow its doc in the same patch and state the field
  count before/after (26 → 26 here).
- Trouble: no Mathlib checkout on host, so
  `eulerMascheroniConstant` spelling/module and the
  `SetIntegral` import name are web-doc-confirmed, not
  pin-confirmed (swarm123 friction, recurring). Smallest
  fixing rule: patch drafts isolate every pin-unverified
  name to import lines / single identifiers so a failed
  check fix-forwards in one line (Hunks A/D here).
- Measure: main applies + banks RESULT/EXIT for
  `PoitouLinkage.lean`, or returns a fix-forward confined
  to Hunk A names; 0 further pinning spec sheets.
