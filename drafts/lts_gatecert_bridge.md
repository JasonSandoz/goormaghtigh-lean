# LTS GateCert bridge — embedding GateCert3 into the R3 H3 leaf

Date: 2026-12-19. LTS bridge swarm 2/10. Disjoint scope: this
file only. No Lean check / git / heavy CAS by author; main
agent checks serially, smallest first. Nothing committed,
pushed, or submitted until both walls finished and Jason
approves (R3 is the last reduction slot).

Credit: Gemini (Google) Neon High, theorem guidance.

## 0. What this bridge is, and is not

Target leaf, already checked as glue (EXIT:0, parent stubbed,
standard axioms; not checked at submission pin v4.33.1, not
submitted), in
`reductions/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3.lean`:

```lean
def H3 : Prop := ∀ x y t : ℕ, 2 ≤ x → 2000 < y → y % 36 = 20 →
  (t = 7 ∨ t = 13 ∨ t = 19) →
  (y - 1) * (x ^ 2 + x + 1) ≠ y ^ (2 * t) - 1
```

GateCert3 (`drafts/gatecert3_lean_ready.md`, complete
`h2_coleman_gate_bridge.lean` code, unchecked) is the
S-centred Coleman p=3 finite gate for exactly this slice:
`CurveSol t` with `t ∈ {7,13,19}`, `2000 < y`, `y % 36 = 20`,
`x^2+x+1 = repunit y (2*t)`, and
`no_curve_sol_of_gate3 : GateCert3 t g gateValue → CurveSol t → False`.

Honest scope, stated before any wiring:

- GateCert3 does **not** prove H3 today. Its `shape` (series
  expansion at S=(r,-1/2), exact valuation
  `v3(F_α(P)) = m` on the endgame disk) and `vanishes`
  (α ∈ true annihilator Ann, from Selmer/generator data) are
  labelled theory fields. A structure with unfilled fields is
  a conditional skeleton, not a discharge.
- There is no spare LTS reduction slot to turn `shape` /
  `vanishes` into new leaves: R1, R2 exist, R3 is the last
  slot (max 3 reductions/problem). So the only LTS routes are
  (a) prove H3 outright inside one self-contained file,
  discharging both fields, or (b) submit R3 with H3 as a leaf
  and let GateCert3 guide the eventual H3 proof file. Route
  (b) needs no GateCert code in the R3 file at all; route (a)
  is blocked on Wall 2 formalisation, not on this bridge.
- Therefore this note's deliverable is the exact embedding
  contract for route (a)/(b): equation-form glue, lint
  audit, size budget, and the discharge checklist, so that
  when `shape`/`vanishes` land, integration is mechanical
  and no proved slice gets re-labelled as hypothesis.

## 1. Equation-form glue (the only new Lean owed)

Three equation forms circulate (assembly friction, same
class): R3 multiplied form, GateCert `repunit` form,
adapter `Sol` form. H3 → GateCert needs exactly one
conversion, already proved in checked `h2_bridge_glue.lean`
(`eq_repunit_of_mul`, `mul_of_eq_repunit`, EXIT:0): for
`2 ≤ y`,

```
(y - 1) * (x^2 + x + 1) = y^(2*t) - 1
  ↔  x^2 + x + 1 = repunit y (2*t)
```

with `repunit a n = ∑ i ∈ Finset.range n, a^i` defeq across
both files (same definition text; qualify names, budget a
defeq `show`). The H3 proof skeleton, once certs exist:

```lean
theorem h3_of_gateCerts
    (cert7  : GateCert3 7 6 gateValue7)
    (cert13 : GateCert3 13 12 gateValue13)
    (cert19 : GateCert3 19 18 gateValue19) : H3 := by
  intro x y t hx hy hy36 ht hmul
  -- hmul : (y-1)*(x^2+x+1) = y^(2*t)-1, from ¬≠
  have heq : x^2 + x + 1 = repunit y (2*t) :=
    eq_repunit_of_mul (by omega) hmul  -- name/form per glue file
  rcases ht with rfl | rfl | rfl
  · exact no_curve_sol_of_gate3 cert7  ⟨x, y, Or.inl rfl, hy, hy36, heq⟩
  · exact no_curve_sol_of_gate3 cert13 ⟨x, y, Or.inr (Or.inl rfl), hy, hy36, heq⟩
  · exact no_curve_sol_of_gate3 cert19 ⟨x, y, Or.inr (Or.inr rfl), hy, hy36, heq⟩
```

Notes for the checker, pre-registered:

- `CurveSol` has no `2 ≤ x` field; H3's `hx` is simply
  unused. Do not add the field to GateCert3 to match —
  smaller structure, assembly already handles `W = 2x+1 ≠ 0`
  from `x : ℕ` alone.
- `gateValue` is a parameter of the structure, so the three
  certs may use three different `gateValue`s; the skeleton
  must not force one common function across t.
- If `eq_repunit_of_mul`'s exact statement differs (argument
  order, `2*t` vs `t+t` — the one rewrite fix in the R3 glue
  check), adapt the skeleton, not the glue lemma.
- Namespace: GateCert code is in
  `GoormaghtighH2ColemanGate`, R3 in
  `OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H2_R3`.
  In a single LTS file there is one namespace; rename on
  embed, keep theorem names (`no_curve_sol_of_gate3`,
  `gate_factor_ne_zero`, `margin_not_dvd`) — they are the
  names STATUS/OBLIGATIONS will cite.

## 2. LTS lint audit of the GateCert3 code as drafted

Against `agents.md` LTS constraints (single self-contained
file; forbidden `sorry/admit/axiom/native_decide/macro/
syntax/elab/attribute`, #-commands, any double-quote;
30 min / ~7 GB CI; standard axioms only):

| item | status |
|---|---|
| imports | 2 only: `Mathlib.Tactic.NormNum`, `Mathlib.Algebra.BigOperators.Group.Finset.Basic` — minimal-imports compliant; on embed into R3 both already imported, add nothing |
| forbidden tokens | none in draft: no sorry/admit/axiom/native_decide/macro/syntax/elab/attribute, no #-commands |
| double-quote | none in code or comments as drafted; re-grep after embed — docstring `/-- … -/` on `gateCert7` is quote-free, keep it that way |
| `decide +kernel` | allowed (not `native_decide`); used for row_length/genus/gate and root checks `gAtTwo t % 3`, `gDerivAtTwo t % 3`, t=19 sum has 38 terms — kernel cost to measure in check log, fallback `by norm_num [gAtTwo, gDerivAtTwo, repunit]` only if decide stalls |
| axioms | expected standard only (omega/decide/norm_num); verify in scratch, no `#print axioms` in submission file |
| size | ~180 lines embedded; R3 file is 312 lines, 2 decides — combined well inside the ~1300-line / ~200-decide ceiling estimated for LTS files |
| credits | header credit line present (Gemini Neon High); spectral-tail credits (OpenAI d8a83e95f278, Tariolle arXiv:2612.26449) belong to H1 material, not GateCert — do not copy them here |

One lint trap: the draft header comments contain
`shape/vanishes are labelled theory` — fine for repo, but an
LTS submission file must not present labelled fields as if
discharged. On route (a) the header is rewritten at
discharge time; on route (b) GateCert code does not enter
the R3 file. Either way the current header never ships.

## 3. Discharge checklist (what blocks route (a))

In dependency order; each item names its evidence, none is
this bridge's to fake:

1. **GateCert3 standalone check.** Extract code verbatim to
   `h2_coleman_gate_bridge.lean`, serialized
   `./h2_check.sh`, EXIT:0 + axioms scratch. Risks
   pre-registered in `gatecert3_lean_ready.md` (omega dvd
   goal, induction motive, decide+kernel t=19).
2. **`shape` discharge.** Series argument at S: uniformizer
   `w = W`, primitive row α with `A(2) = Σ α_j 2^j ≢ 0 mod 3`,
   margin `Δ_k(m) = 2km - v3(2k+1) > 0` (finite part already
   `margin_not_dvd`). Needs a formal p-adic series layer —
   Wall 2, no Mathlib Coleman library. This is the long pole.
3. **`vanishes` discharge / true-Ann provenance.** Stage-1
   rows `[1,0,…,0]`, `A(2)=1` (Sage D0-log, prec 10) are
   necessary-not-sufficient. True Ann needs Selmer/generator
   intersection per t: Selmer data now computed (C7 ker1
   unconditional, bnfcertify=1, verifier PASS; C13 ker2,
   C19 ker6, σ cond1=1, both GRH-conditional, C13 full and
   quotient bnfcertify EXIT:124). Until GRH is removed or
   the argument is made GRH-free (Stoll σ cond1 route),
   C13/C19 `vanishes` carries a GRH label that an LTS proof
   cannot silently absorb.
4. **Row replacement.** When true-Ann rows land, replace
   `gateCert7/13/19` rows and re-run finite gate checks;
   `A(2) ≢ 0 mod 3` must be re-verified per row (dim Ann
   large does not imply a row outside the hyperplane
   `ker(α ↦ A(2) mod 3)`).
5. **Embed + glue check.** §1 skeleton in the H3 file,
   serialized check, axioms scratch, LTS lint re-grep
   (double-quote, #-commands, forbidden tokens), header
   rewrite, STATUS/plan/README/OBLIGATIONS same turn as
   EXIT:0 — not before.
6. **Submission-pin check.** Repo pin Lean v4.34.1 /
   Mathlib d13f23b7 vs historical submission pin v4.33.1:
   port risk stands for the whole R3 file, GateCert included.
   No submission without Jason approval regardless.

## 4. Do-not-write list

- "H3 closed by GateCert3" — today: finite gate + assembly
  skeleton, `shape`/`vanishes` open.
- "Gate rows verified" unqualified — Stage-1 D0-kernel rows,
  true-Ann owed; `[1,0,…,0]` is a truncation, not an
  annihilator certificate.
- "C13/C19 Selmer unconditional" — GRH-conditional, certify
  timeouts on record.
- Any % / closure claim in STATUS from this bridge alone —
  it removes integration friction, discharges no field.

## Friction footer

- Trouble: three equation forms (R3 multiplied, GateCert
  repunit, adapter Sol) and two namespaces for one slice;
  plus a labelled-field structure that looks embeddable into
  an LTS file while its two load-bearing fields are open —
  the exact shape that gets re-labelled as proved under
  deadline pressure. R3 header also still says UNCHECKED /
  imports 16 while STATUS records glue EXIT:0 and a 16→10
  import target: header drift between file and STATUS.
- Rule: every LTS bridge note states, in §0, which route it
  serves (prove-leaf-outright vs guide-the-leaf-proof),
  whether a reduction slot exists for its open fields, the
  exact equation form on both sides of the glue with the
  checked conversion lemma named, and a lint table checked
  against the code as drafted — before any skeleton code.
  File headers are re-synced to STATUS in the same turn a
  check lands.
- Expected effect: no bridge mistaken for a discharge, no
  slot assumed that does not exist, integration reduced to
  one conversion lemma + lint re-grep when fields land.
