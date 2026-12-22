# swarm132 Poitou pinning apply — hunks A–F applied verbatim

Scope: `drafts/PoitouLinkage.lean` edited per
`drafts/swarm131_poitou_pinning.md` §1–2; this report.
No Lean/GHA/git-write run (grep/sed/git-status read-only only).
Labels unchanged, pays nothing:
`delta_paid=0 poitou_owed=1 grh=1` at t10/t11/t12/C13/t14.

## Applied (each anchor matched exactly once before replace)

- Hunk A (imports, lines 6–8): added
  `Mathlib.MeasureTheory.Integral.SetIntegral`,
  `Mathlib.MeasureTheory.Measure.Lebesgue.Basic`,
  `Mathlib.NumberTheory.Harmonic.EulerMascheroni`
  after `Mathlib.LinearAlgebra.Dimension.Finrank`, before
  `Mathlib.NumberTheory.NumberField.Embeddings`.
- Hunk B (lines 51–63): inserted §1 block verbatim between
  `Hfun` and `twoTorsion`:
  `noncomputable def archIntegralOf (f : ℝ → ℝ) (n r1 : ℕ) : ℝ :=
    ∫ x in Set.Ioi (0 : ℝ), (1 - f x) * Hfun n r1 x`
  with its doc (integrability NOT asserted; Bochner-0
  convention; `IntegrableOn` owed at use, swarm128 R3.3 hInt).
- Hunk C (structure doc lines 106–121 + params line 131):
  doc restated (arch/gamma/pi NOT parameters, `aPin` writes
  `archIntegralOf fAnalytic cert.n cert.r1`,
  `Real.eulerMascheroniConstant`, `Real.pi` directly);
  parameters `(P A poleIntegral archIntegral gammaC piC : ℝ)`
  → `(P A poleIntegral : ℝ)`. Field count stays 26.
- Hunk D (lines 230–250): `m2pin : True` KEPT, doc narrowed
  to P-pinning ONLY; `aPin` restated with
  `Real.eulerMascheroniConstant`, `Real.log (4 * Real.pi)`,
  `archIntegralOf fAnalytic cert.n cert.r1` substituted,
  grouping/left-association unchanged.
- Hunk E: deliberate no-op, verified present unchanged
  (line 259): `r4 : B < deltaClass → A ≤ (poitouCeilingUpper cert : ℝ)`
  — restated in content via `aPin`, zero text change.
- Hunk F (bridge signature): `(P A poleIntegral : ℝ)` and
  `P A poleIntegral elemAb2 splits` in
  `delta_class_le_of_linkage`; proof body untouched.
- Optional header sentence (swarm131 Hunk C note) NOT added,
  so acceptance counts below are the pre-optional ones.
- File: 316 → 341 lines.

## Grep checks (swarm131 §4.2, run verbatim)

- `grep -w -E 'archIntegral|gammaC|piC' drafts/PoitouLinkage.lean`
  → no output, exit 1 (pass; `-w` load-bearing,
  `archIntegralOf` does not match).
- `grep -c 'archIntegralOf' drafts/PoitouLinkage.lean` → `4`
  (definition line 62, structure doc line 114, `aPin` doc
  line 240, `aPin` itself line 249) — exactly as specified.
- `grep -rn -w -E 'archIntegral|gammaC|piC' --include='*.lean' drafts/`
  → no output: no other Lean file in drafts/ still names the
  retired parameters (consumers_broken=0 holds in drafts/).
- Spot greps: imports at lines 6–8; `m2pin` line 237;
  `r4` line 259; `eulerMascheroniConstant` lines 115/242/247;
  `Real.pi` lines 115/243/248.

## Residual / next (unchanged from swarm131 §3–4)

- NOT pinned: `fAnalytic` (F2 identification owed),
  integrability (`hInt` at every R3 use), `poleIntegral`
  (domain + `cert.d = 0` hole), `P` (`m2pin : True`
  placeholder, now P-only). No field discharged, no label flip.
- Next is main's serialized Lean check (swarm131 §4.3:
  `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`,
  RESULT+EXIT in slot.log, `PoitouBDDFCert.olean` pre-built
  on LEAN_PATH), EXIT:0 + `#print axioms
  delta_class_le_of_linkage` standard only. Pin-unverified
  names are isolated: `SetIntegral` import (line 6) and
  `Real.eulerMascheroniConstant` spelling — fix-forward
  confined to those if the check fails there (§4.4).
- Note: `drafts/PoitouLinkage.lean` is untracked in git
  (`??`), so `git diff` shows nothing for it; main should
  not read an empty diff as "no change".

RESULT swarm132_poitou_pinning_apply hunks_A-D_F_applied_verbatim E_noop_verified anchors_each_count1 lines=316->341 grep_w_archIntegral_gammaC_piC=empty_exit1 grep_c_archIntegralOf=4 drafts_lean_retired_names=0 field_count=26 m2pin_narrowed_to_P_only lean_run=0 delta_paid=0 poitou_owed=1 grh=1
EXIT:0

## Friction footer

- Trouble: `git diff` on the edited file is empty because
  `drafts/PoitouLinkage.lean` is untracked — an apply-lane
  verifying by diff alone would conclude nothing landed.
  Rule: apply reports state tracked/untracked status and
  verify by anchor-count + grep, not diff, for drafts/.
- Trouble: none in the hunks themselves; every anchor from
  swarm131 matched exactly once, including the two
  identically-shaped parameter lines (structure vs bridge),
  which were disambiguated by surrounding context
  (structure line carries the `twoRank/discK` prefix;
  bridge line stands alone) rather than replace-all.
  Rule kept: count anchors before replacing; never
  replace-all a parameter list that appears in both a
  structure and its bridge theorem.
- Measure: main's serialized check banks RESULT/EXIT for
  `PoitouLinkage.lean`, or returns a fix-forward confined
  to Hunk A import / `eulerMascheroniConstant` spelling;
  0 further pinning apply sheets.
