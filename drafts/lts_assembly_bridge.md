# LTS H2 assembly bridge — R3 leaves to repo assembly

Date: 2026-12-19 ~18:50 PST. Bridge 4/10 of the LTS H2 swarm.
No Lean/git/heavy CAS by author; main agent checks serially,
smallest first, one check at a time. Nothing committed, pushed,
or submitted until both walls finished and Jason approves
(R3 is the last reduction slot; max 3 reductions/problem).
Credit: Gemini (Google) Neon High, theorem guidance, in every
derived submission; spectral-tail material additionally OpenAI
(openai/math `d8a83e95f278`) and Tariolle (arXiv:2612.26449).

Exact target (`lab/tree/R1.lean:33-36`):

```lean
def H2: Prop:=
  ∀ x y n: ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Even n →
    Goormaghtigh.repunit x 3 = Goormaghtigh.repunit y n →
      Goormaghtigh.repunit x 3 = 31 ∨ Goormaghtigh.repunit x 3 = 8191
```

## 0. What this bridge is (and is not)

Two assembly shapes exist and must not be conflated:

1. **Repo assembly**: `BridgeInputs` in
   `h2_spectral_bridge_full.lean:3019`, dispatch `no_rawSol`
   `:3177`. Fields are labelled hypotheses; discharging a field
   in repo form is mathematical progress.
2. **LTS assembly**: R3 reduction
   `reductions/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3.lean`,
   glue checked EXIT:0 with stubbed parent, leaves
   H1 (spectral tail t≥23), H2 (Branch A y%12=0, 6≤t≤22,
   y>2000), H3 (Branch B y%36=20, t∈{7,13,19}, y>2000),
   H4 (y%4=2 ∨ y≤2000 ∨ t≤5). Each leaf proof is one
   self-contained file importing only the merged R3 parent plus
   specific `Mathlib.*` modules. LTS constraints: forbidden
   `sorry/admit/axiom/native_decide/macro/syntax/elab/attribute`,
   line-initial `#`, double-quote; CI 30 min / ~7 GB; standard
   axioms only (`propext/Classical.choice/Quot.sound`), verified
   in scratch, never in the submission file; submission pin
   Lean v4.33.1 vs repo v4.34.1/Mathlib `d13f23b7` (port risk
   on every file, checked at both pins before packaging-ready).

This bridge maps repo fields/slices onto R3 leaves so that
repo discharge work is done once, in a form the leaf files can
consume. It does not close any leaf. Packaging sizes/budgets
are in `drafts/lts_packaging_plan.md`; repo wiring order is in
`drafts/assembly_wiring_ready.md`. This file is the join.

## 1. Leaf-by-leaf map (repo state at writing)

### H1 — spectral tail t≥23: leave open, spend nothing

Repo: hg discharged, tail unconditional t≤22 / t≤21 on its
slice, but proof is `h2_spectral_hg_full.lean` (2,801 lines)
plus the 798-module OAI closure; adapter copies prove the tail
only modulo labelled `hg`. Not packageable (external imports
forbidden, orders of magnitude over CI budget). Assembly
consequence: R3 glue may land with H1 open; no repo work
should be shaped for H1 packaging until an upstream spectral
library or a shorter tail proof exists. Credits above are
mandatory if it ever lands.

### H2 — Branch A 6≤t≤22, y>2000: field shrinks in repo first

Repo field today: `curve_A ≤ 22` (`:3051`), pre-patch.
Ready slices, in landing order (merge the two patches, never
apply both Branch A branches):

1. t=22: `h2_t22_y4096_ext.lean` EXIT:0 + log split glue.
2. t=20/21: height constA=202/100 EXIT:0 (89s; y<1.8×10^6 /
   y<12800) + finite certificate EXIT:0 (101s), olean
   pre-build, repunit-form glue. Restate field to
   `curve_A ≤ 19` — NOT ≤21; proved slices must not be
   re-labelled as hypothesis.
3. Dispatch: t≤19 field / 20 / 21 / 22. Axioms scratch check.
   STATUS/plan/README/OBLIGATIONS same turn as EXIT:0.

Remaining field t∈{6..19}: Selmer σ cond1=1 done t6 ker3,
t8 ker3, t9 ker4 (clgp order 2), t10 ker2, t11 ker4;
t12/14/15/16/17/18 Selmer owed (t14 in flight at writing,
no RESULT quotable; t19 reuses C19 ker6). Coleman true-Ann
assembly owed for all; P₀ gate is α₀-unit or c_e
Newton-polygon check — j₀ patterns insufficient
(`drafts/user_thm1_p0_audit.md`). p=5 collapse verified:
t12 two-disk (known points (0,0),(0,-1), not ∞), t18
four-disk. Worst curve t18 (F(18)<0, no height bound);
t17 hardest bnfinit.

LTS consequence: H2 leaf still states t≤22 — that is fine.
The leaf proof file internally dispatches t=20/21/22 from the
checked pieces and t≤19 from per-curve certificates; the
repo field range and the leaf range need not match. Do not
spend the R3 slot re-cutting H2 to t≤19: leaf shape is fixed
once R3 merges, and internal dispatch costs nothing. Size
risk stands (packaging plan §3: 2,000–6,000 lines estimated);
if over ceiling, reduce the H2 step by t-range/parity later —
that is a reduction of the leaf, not extra R3 leaves.

### H3 — Branch B t∈{7,13,19}, y>2000: data done, Ann owed

Selmer: C7 ker1 unconditional (bnfcertify=1, verifier PASS),
C13 ker2 GRH, C19 ker6 GRH (1 iso row to replace). Coleman
Stage-1 gate rows pass t7/13/19 (A(2)≠0 mod 3, necessary not
sufficient); true-Ann intersection owed. Repo fields
`curve_B` / `curve_B_small ≤21` (the latter free by omega in
the same patch as H2 wiring) restate only as slices actually
discharge.

GRH discipline is the assembly blocker, not shape: C13 full
and quotient bnfcertify both EXIT:124 (3600s); C19 certify
not run. Any H3 table from bnfinit without bnfcertify is
labelled GRH-conditional in header and STATUS; H3 is not
claimed closed on GRH data without a Jason decision. If
certification lands, H3 data is field/unit/S-unit/local-matrix/
Coleman tables for 3 curves; plan shared general-t machinery
+ compact numeral arrays, per-t reduction of H3 as fallback
(packaging plan §4).

### H4 — y%4=2 ∨ y≤2000 ∨ t≤5: restate before packaging

Repo: `closed_small` field (`:3027`) is undischargable as
stated. Restatement checked (`h2_assembly_restatement.lean`
EXIT:0, coverage 970 = 538 frontier + 52 closed52 + 216 mod4
+ 162 mod12=4 + 2 prime-power): delete `closed_small`, add
`closed_small_assembly` + labelled `pronic_large_t`
(∀ s, s.y ∈ pronic19 → 2521 ≤ s.t → False), dispatch via
t%2520=1 ⇒ t≥2521. `y%4=2` kill exists checked
(`h2_y_mod4_eq2_impossible`), wiring owed. Pronic sequence
kill is unconditional (all 19 bases, non-Wieferich p≤89);
the bridge lemma (solution → pronicSeq = ±1) is the content
and is unproved. BHV is NOT wired: `BHVOddLehmerHyp` false
as quantified (Q=0 counterexample); repaired form needs the
same bridge. Never write "closed modulo BHV".

Blockers before H4 packaging is even estimable: closed-small
assembly Lean file does not exist (generator coverage PASS
only; hensel_split rename, dependency oleans, repunit defeq,
323-case elaboration cost unknown); pronic bridge; Zone 3
t∈{3,4,5}. Naive concatenation ~7,766 lines / 1,411 kernel
decides is ~6× soft ceiling; decide compression + dedup, or
an H4-step reduction, decided before R3 submission fixes leaf
shape (packaging plan §5). Interim resting point: fields kept
for `closed_small_assembly` + `pronic_large_t`; do not pull
the assembly import closure (~7.8 GiB RAM machine) into the
bridge check before its standalone check passes.

## 2. Cross-cutting assembly rules

- **One canonical definition per shared object.** `pronic19`
  has three copies today (restatement, assembly-generated,
  closed52 literals); bridge reuses the assembly namespace
  list once assembly checks, interim copy verbatim with defeq
  `show` budgeted. `repunit` is per-file Finset.range sums,
  expected defeq across H2Free/T22Ext/finite/assembly;
  qualify every name in glue; never import a heavy file for
  one lemma.
- **Equation forms are named per consumed theorem**: adapter
  Sol slice / RawSol multiplied `(y-1)(x^2+x+1) = y^(2t)-1` /
  finite repunit form. R3 leaves conclude the multiplied
  equation is false; glue lemmas convert, dispatch does not.
- **Imports**: only needed Mathlib modules, never wholesale;
  copy adapted imports verbatim to first green, then minimize
  and recheck serially. Finite cert's ZMod dependency is its
  own. Import lists are pin-specific (v4.34.1 repo vs
  v4.33.1 submission); re-audit at submission pin.
- **Field ranges shrink to smallest still-open range** at
  every restatement; a proved slice is never re-labelled as
  hypothesis (curve_A ≤19, not ≤21, is the template).
- **Provenance labels travel with data**: GRH-conditional,
  iso-row ALGEBRAIC-B2a, Stage-1 necessary-not-sufficient,
  stubbed-parent checks. No silent upgrades in transcription
  from CAS log → repo field → leaf file.
- **Checks**: Lean serialized, main agent only, quiesce swarm
  and pre-flight memory first; log command/exit/elapsed;
  axioms in scratch only; LTS lint (forbidden tokens textual,
  comments included) before any pin check.

## 3. Landing order (assembly only; CAS queue is separate)

1. Repo wiring patch (H2 slices t20/21/22 + H4 restatement +
   curve_B_small) → EXIT:0 → docs same turn. This is the
   interim resting point: fields = curve_A t≤19, curve_B,
   closed_small_assembly, pronic_large_t, hg-adjacent fields.
2. R3 header rewrite (stale UNCHECKED claim; leaves assumed,
   none closed by glue; credits) + import minimization +
   v4.33.1 pin check. Submission itself waits for Jason
   approval and both walls; R3 slot is not spent on shape
   experiments.
3. Per-slice discharge in repo form (Selmer→Coleman Ann→
   GateCert per curve; closed-small assembly file; pronic
   bridge), each shrinking its field in dispatch the same
   turn its check passes.
4. Leaf packaging only from discharged repo slices, measured
   size/time extrapolated from the first end-to-end curve,
   never from planning estimates. H1 stays open throughout
   unless upstream spectral library lands.

## 4. Do-not-write list

- "t=20/21 closed" unqualified before dispatch composition
  checks (today: height+finite checked separately).
- "`curve_A ≤ 19`" as current state before the patch lands
  (today ≤22 in file).
- "H2/H3 leaf closed" on Selmer kerDim or Stage-1 rows alone
  (true-Ann assembly is the remaining content).
- "Closed modulo BHV" / any GRH table without its label.
- Any % or closure claim in STATUS from wiring alone —
  wiring removes re-labelled slices; it does not discharge
  curve fields. (~62% unconditional / ~35% LTS-submittable
  at writing is judgement, not measurement.)

## Friction footer

- Trouble: two assembly shapes (repo `BridgeInputs` fields vs
  R3 leaves) plus two wiring patches written hours apart
  (`curve_A ≤21` vs `≤19`), three `pronic19` copies, and
  three equation forms — the merge point is one dispatch
  branch per shape, easy to double-apply, re-label a proved
  slice, or spend the last R3 slot re-cutting a leaf range
  that internal dispatch already handles.
- Rule: assembly briefs state, per consumed theorem, its
  exact input form and provenance label; which prior patch it
  supersedes; the canonical definition owner for every shared
  list/structure; the interim resting point (fields-kept vs
  discharged); and whether a range change is a repo-field
  shrink (free, do it) or an R3 leaf re-cut (slot-spending,
  Jason decision). Field restatements always shrink to the
  smallest still-open range.
- Expected effect: one dispatch edit per shape, no proved
  slice re-labelled as hypothesis, leaf shape fixed once,
  and GRH/iso/Stage-1 labels survive every transcription
  from CAS log to submission file.
