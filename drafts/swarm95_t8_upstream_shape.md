# swarm95 replacement — t8 actual upstream shape: grep + A/B/C/D verdict

Light grep only: no Lean/git/heavy/GHA dispatch/downloads run
here. Scope: this file only. Input:
`drafts/swarm95_t8_model_identity.md` §3 (classes A syntax /
B affine relabelling / C different model / D division-root),
§1 (step owed iff upstream ≠ verbatim
`(2*s.x+1)^2 = 1 + 4*(s.y + … + s.y^15)` =: `hW`).
Method: grep of `drafts/*.md` for t8 model equations
(`x^2+x`, `X^2/W^2`, `repunit`, `CurvePoint 8`, `RawSol.heq`).
H2 OPEN; nothing checked, no percentage moves.

## 1. What grep actually finds (three coexisting shapes, no verbatim `hW`)

No draft states the upstream t8 equation verbatim as `hW`
for `s : CurvePoint 8`. `CurvePoint 8` itself carries no
equation (`swarm95_t8_slice_tie.md` §1–2;
`swarm95_t8_centrematches_text.md`:25,31). The shapes that
do occur, nearest-first:

1. **Selmer/Coleman model (the t8-specific upstream).**
   `branchA_t8_selmer_pipeline.md:40`: "Model `X^2 = 4f(y)+1`,
   `f(y) = y+...+y^15`, desk `X = 2x+1`, `x^2+x = f(y)`"
   (same pin general-t: `coleman_gate_general_t.md:54`
   `W^2 = g_t(y) := 4f_t(y)+1 = 4R_{2t}(y)−3`, `W = 2x+1`;
   `stoll_51_transcription.md:171`
   `g_t(Y) = 1 + 4Y + … + 4Y^(2t−1)`).
2. **Desk model.** `known_points_table.md:45-46`:
   `C_t : x^2 + x = f_t(y)`, `f_t = y + … + y^(2t−1)`,
   "equivalently `x^2 + x + 1 = R_{2t}(y)`" — at t=8 the
   LHS/RHS are exactly `heq` of `t8_endgame_mem_slice`
   (`swarm95_t8_endgame_coverage.md` §2), resp.
   `x^2+x+1 = 1 + (y+…+y^15)`.
3. **Furthest upstream (`RawSol`).** Multiplied form
   `heq : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1`
   (`bridge_wiring_patch_ready.md:103`,
   `lean_cond2_wiring_plan.md:157`), with the repunit form
   derived from it: `s.x ^ 2 + s.x + 1 =
   GoormaghtighH2Free.repunit s.y (2 * s.t)`
   (`assembly_wiring_patch.md:116-117`,
   `repunit_eq_of_rawSol`, proof: cancel `y-1 > 0` via
   `sub_one_mul_repunit_add_one`).

Notation trap found by grep: `f_t` is overloaded —
repo pin `f_t = R_{2t}-1`, `g_t = 4R_{2t}-3`
(`agents_apply_1305.md:26`), but
`branchA_t8_t9_field_data.md:31` writes
"`X^2 = f_t(y) = 4*R_{2t}(y) - 3`" (likewise t6). Read with
the desk `f`, that line is class C; read with its own
`= 4R_{2t}-3` definition it is the same model. The
discharge header must quote the definition, not the symbol.

## 2. Classification per shape (identity sheet §3)

- **Shape 1 (`X^2 = 4f(y)+1`, `X = 2x+1`): Class A, via
  §2.2 form if `X` is an independent variable.**
  `4f+1` vs `1+4*(…)` is term order / factor placement;
  `g_t = 1 + 4Y + … + 4Y^15` is `4` distributed over all
  fifteen terms — both listed verbatim in class A.
  Constant/coefficient pair is `(1,4)` ✓, degree 15 ✓,
  sign `+1` ✓. If `X` is mere notation for `2*s.x+1`,
  pure §2.1; if the point arrives as an independent
  `(yUp, X)` pair, the §2.2 adapter relations
  (`hWcoord : X = 2*s.x+1`, `hycoord : yUp = s.y`) are
  owed by name — that is the B-shaped statement carrying
  A-algebra, not a different model. Not D: no
  division/root/ℚ form occurs in the t8 drafts grepped.
- **Shape 2 (`x^2+x = f(y)` / `x^2+x+1 = R_16(y)`):
  Class A** (indeed the first is `heq` itself, upstream of
  `t8_heq_of_w_eq` rather than of `hW`; the second is
  `∑`-form repunit unfolding to `1+f(y)`, class A as
  listed). Deriving `hW` from either is
  `linear_combination 4 * hUp`-grade pure algebra.
- **Shape 3, multiplied `RawSol.heq` taken alone:
  NOT pure class A — do not land it as `hUp` in §2.1.**
  `(y-1)(x^2+x+1) = y^16-1` does not imply `hW` by ring
  identity from `hUp` alone (at `y=1` it is vacuous);
  it needs the named cancellation `y-1 ≠ 0` (in drafts:
  `y-1 > 0`). That is not class C (same curve; no
  `(k-4)f(y) = 1-c` constraint) and not D, but it fails
  identity-sheet §2.1 "proof from `hUp` alone". Correct
  chain: `RawSol.heq → repunit_eq_of_rawSol` (named,
  already spec'd, `assembly_wiring_patch.md:112-117`)
  `→` shape 2 `→ t8_w_eq_of_upstream_model → hW`.
  Feeding multiplied form directly into
  `t8_w_eq_of_upstream_model` and discharging the
  cancellation from `hcong`/bounds inside it would be
  the §4 smuggling defect in milder dress.

No class-C shape (`W^2 = 4f`, `W^2 = 1+f`, `W = 2x-1`,
degree ≠ 15, partial `4`-distribution) and no class-D
shape was found for t8 in drafts; those occur only as
rejected variants inside the swarm95 spec sheets
themselves. (Grep scope is drafts only, per brief; the
landed Lean upstream definition was not inspected —
main must confirm the verbatim `hUp` against it at
discharge, identity sheet §5.1.)

## 3. Verdict

**Step is owed, and it is payable: Class A** (with §2.2
coordinate relations if `X/W` arrives independent, and
with `repunit_eq_of_rawSol` as a separate named link if
the point arrives as `RawSol`). Upstream is not verbatim
`hW`, so per identity sheet §1 main lands
`t8_w_eq_of_upstream_model` with `hUp` quoted verbatim
from whichever of shapes 1–2 the actual endgame point
carries, conclusion syntactically `hW`, proof ring
identity from `hUp` (+ adapter relations) alone; header
states "Class A", quotes `hUp` **with the `f_t/g_t`
definition spelled out** (symbol alone is ambiguous,
§1 trap), and names its source. No escalation (not C),
no clearing step (not D), no restating
`t8_heq_of_w_eq`. Ceilings of identity sheet §6 apply
unchanged; C2/C3 undischarged by this.

Friction footer:
Trouble: grep shows the same t8 curve in three syntaxes
plus an overloaded `f_t` (desk `R_{2t}-1` vs field-data
`4R_{2t}-3`), so "the upstream shape" quoted by symbol
alone can read as class C (`X^2 = f_t(y)`) or tempt
feeding multiplied `RawSol.heq` straight into the
identity lemma, where the `y-1` cancellation then hides
inside a supposedly pure ring proof. Rule: classify the
quoted equation with definitions expanded — shapes 1–2
are class A (payable, §2.2 relations if `X` independent);
multiplied form routes through named
`repunit_eq_of_rawSol` first, never as §2.1 `hUp`.
Measure: discharge header quotes verbatim `hUp` + `f/g`
definitions + class A; chain `hUp →
t8_w_eq_of_upstream_model → t8_heq_of_w_eq →
t8_endgame_mem_slice` (preceded by `repunit_eq_of_rawSol`
iff `RawSol`); proof from `hUp` (+ adapter) alone, no
`hcong`/bound/cancellation inside the identity lemma.
