# swarm110 — Coleman t8 `rKnown=1`: citation / disposition (gate-2 remainder)

Light read/grep only. No git/Lean/heavy/GHA/CAS run; this file only.
H2 OPEN. **Ceiling unchanged: `true_ann=0`, `delta_paid=0`,
promotions=0, t8 not closed.** This sheet supplies citation text
for main adoption; it discharges nothing by itself.

Parent: `drafts/swarm108_coleman_t8_promotion_audit.md` gate 2
("rKnown=1 citation … if citation fails rKnown is main-owed, not
1 by assertion"), from `drafts/swarm96_coleman_t8_instance_spec.md`
§2/§6.1. Sibling gate-2 items (m-pin, swarm99 harness landing) are
not touched here.

## 1. Verdict

**No standalone Lean proof of `D0 ≠ 0` / `rank ≥ 1` at t8 exists
in the tree, and none is needed as a separate field — provided
main adopts the folded disposition in §3.** The semantic content
of `rKnown = 1` is already carried, unavoidably, by two labelled
fields the fused package must state anyway (`LogKernel` shadow =
exact identification, and C1 `promotion`); a third, separate
`rank_ge_one` field would duplicate that label, not strengthen it.
If main does not adopt §3, then per swarm96/108 the pin remains
**main-owed**: `rKnown = 1` must not be emitted by assertion, and
§5 gives the exact separate-field statement to fill instead.

What the interface itself consumes is only arithmetic
(`drafts/ColemanTrueAnnihilator.lean`): `SelmerRankBound.hrKnown :
rKnown ≤ rSel` (line 69) and `JetPromotion.hrKnown`/`hdeltaR :
deltaR = rSel - rKnown` (lines 175–176). At t8 numerals
`g=7, rSel=3, rKnown=1, deltaR=2, vKnownDim=6, e=1, jetRank=1`
both close by `omega`/`rfl`. There is no `rank`, Jacobian, or
`D0` object anywhere in the interface for a citation to attach
to — the citation lives in the discharge header / OBLIGATIONS
row for the labelled fields, exactly as swarm96 §3 prescribes
for the other Prop parameters. (Interface file itself still
UNCHECKED; its check is gate 4, swarm108.)

## 2. Exact statement that is needed (and two insufficient ones)

The C1 dimension sentence (swarm97 §1, ratified definition in
`drafts/coleman_t8_vknown_basis_v1.json`): `V_known = {a ∈
H⁰(C₈,Ω¹)⊗Q₃ ≅ Q₃⁷ : a·ℓ = 0}`, `ℓ` the holomorphic part of
the formal-log row of `D0`, `vKnownDim = 6`; true annihilator
⊆ `V_known` with codimension ≤ `deltaR = rSel − rKnown = 2`.
That sentence needs, jointly:

1. `rank J₈(Q) ≤ rSel = 3` — B1 `DescentBound` (Schaefer
   descent + `delta_unit=0` + `delta_class ≤ 0`; unconditional
   ambient at t8, certify=1, isoUsed=0, `d0Coords=[1,0,1]`,
   kerDim=3 — swarm96 §2). Already a labelled field.
2. **`dim_{Q₃} span{ℓ} = 1`, i.e. `ℓ ≠ 0` for the exact
   p-adic log row** — this, and only this, is the `rKnown=1`
   content. Equivalently (formal log kills torsion, kernel of
   `log_J` on `J(Q)` is the torsion subgroup, characteristic
   0): **`D0` is non-torsion in `J₈(Q)`**, hence
   `rank J₈(Q) ≥ 1` by Mordell–Weil. The two forms are the
   same labelled fact; cite the `ℓ ≠ 0` form, because that is
   the form the finite data touches (pivot `j*=2`,
   `ell_valuations=[3,6,2,3,5,3,3]`, `vKnownDim=6` in the
   swarm99 basis JSON): the exported shadow has
   `ℓ₂ ≢ 0 mod 3^10`, and identifying shadow with exact row
   is precisely the `LogKernel`/`KnownPointC0` identification
   label already owed once (swarm96 §3, swarm97 §2 — "pay
   once, cite twice, do not double-count"). The shadow alone,
   without that label, proves nothing about exact `ℓ`
   (swarm97 §3 says this verbatim); with the label, `ℓ ≠ 0`,
   `vKnownDim = g − rKnown = 6`, and `D0` non-torsion are one
   fact, not three.

Insufficient statements, pre-registered as defects if cited
for this pin:

- **`D0 ≠ 0` alone.** Abel–Jacobi injectivity (`P ≠ ∞`,
  genus ≥ 1) gives this for free and it is compatible with
  `D0` torsion; torsion would give `ℓ = 0`,
  `vKnownDim = 7`, and break the codimension sentence while
  leaving `hrKnown : 1 ≤ 3` true. swarm96's shorthand
  "D0 ≠ 0 / rank ≥ 1" must be read as the non-torsion form.
- **S1c / Stoll Thm 2.1 saturation form.** The swarm110 label
  draft's S1c already *assumes* "Γ = ⟨D0⟩ non-torsion"
  (torsion-Γ form inapplicable). Citing S1c for `rKnown`
  is circular: same assumption, second name.
- **`sigmaD0 ≠ 0` / `d0Coords=[1,0,1]` finite layer**
  (`sigmaD0_t8_eq`, cond2 bridge, Lean-checked finite data).
  Under the S1a identification this says `δ(D0) ≠ 0`, i.e.
  `D0 ∉ 2J(Q)` — still compatible with even-order torsion
  unless `J₈(Q)[2]=0` is also cited (see §5). Finite
  evidence cited by name; not the citation itself.

Coordinate pin (must travel with any quote): desk convention
`D0 = [(0,0) − ∞]` in `(x,y)`, i.e. `[(1,0) − ∞]` in
`X=2x+1` coordinates (`drafts/rank_lower_bound_c7.md` §1,
`drafts/wall1_fake_selmer_reconstruction.md` §1); Coleman
gate centres are `(y,W)=(0,±1)`. The swarm110 L1 draft's
`[(0,1) − infinity]` is the `(y,W)` centre, not a third
point — main adoption should spell the coordinate system
out, since `[(0,1)−∞]` read in `(x,y)` is a different,
wrong divisor.

## 3. Paste-ready citation text (recommended disposition: folded)

For the fused emission discharge header, adjacent to the
`LogKernel`/`FullBasisExported`/`promotion` field definitions
(main adopts verbatim or edits; until adopted this is a
proposal, quoting it as landed is a misquote):

```text
rKnown pin (t8): rKnown = 1 is the dimension of the Q_3-span
of the exact formal-log row ell of D0 = [(0,0) - infinity]
(desk (x,y) coordinates; [(1,0) - infinity] for X = 2x+1),
i.e. ell != 0, equivalently D0 non-torsion in J_8(Q), hence
rank J_8(Q) >= 1 (Mordell-Weil). This is not a separate
Lean field: the interface consumes only hrKnown : 1 <= 3
and hdeltaR : 2 = 3 - 1 (omega/rfl). The mathematical
content is carried by the labelled LogKernel identification
(exported D0_log_row_mod, prec 10/guard 15, is the mod-3^10
shadow of the exact row, common scalar 3^1 cancelling) and
the C1 promotion field (true annihilator codimension in
V_known at most deltaR = rSel - rKnown = 2, with
rank <= rSel = 3 from the B1 DescentBound label). Finite
evidence: pivot j* = 2, ell_valuations = [3,6,2,3,5,3,3],
vKnownDim = 6 = g - rKnown (coleman_t8_vknown_basis_v1.json,
generator --check byte-identical, validator EXIT:0,
mutations 19/19; harness landing still owed, swarm108
gate 2). The finite shadow alone does not prove ell != 0
exactly, D0 != 0 alone would not suffice (torsion), and
S1c assumes Gamma = <D0> non-torsion, so neither is cited
here. Labelled theory: no Jacobian/formal-log API in
Mathlib at pin; true_ann = 0 until gates 1-6 of swarm108
bank.
```

OBLIGATIONS row (one row, cited by name in the fused field
doc comment, per swarm96 §6.2 / swarm108 gate 1):

```text
| rKnown=1 (t8 Coleman) | labelled theory, folded | dim span{ell}=1
  / D0 non-torsion / rank>=1, carried by LogKernel identification
  + C1 promotion labels; finite pivot evidence in
  coleman_t8_vknown_basis_v1.json (vKnownDim=6, j*=2). No
  separate rank_ge_one field; D0!=0 and S1c not cited
  (insufficient / circular). Discharge = LogKernel +
  promotion discharge; until then true_ann=0. |
```

## 4. Source audit (tree first, literature second)

In-tree, in decreasing strength:

- `drafts/coleman_t8_vknown_basis_v1.json` + swarm99 result
  sheet: `vKnownDim=6`, pivot/valuations above, `--check`
  byte-identical EXIT:0, validator EXIT:0, mutations 19/19.
  Data half only; ceiling in that sheet `true_ann=0`.
  Validator/harness in `/tmp` only — landing still owed
  (swarm108 gate 2); this sheet does not land it.
- `drafts/swarm97_coleman_t8_vknown_basis_spec.md` §§1–3:
  definition, identification debt, and the explicit warning
  that `ℓ ≠ 0` shadow evidence "does not by itself prove
  rKnown = 1 in J(Q)".
- `drafts/rank_lower_bound_c7.md`: the uniform non-torsion
  design (§5 below), computed witnesses for t=7/13/19 only —
  **no t8 witness in tree**; its §4 `RankLowerBoundCert`
  structure is a design, not landed Lean, and
  `rank_ge_one : 1 ≤ rank` in `h2_c7_certs.lean:282`
  (`C7RankCert`) is a bare bridge field at C7, not a proof
  and not at t8. `drafts/theory_b2_descent.lean` likewise
  keeps `rank_ge_one` "a separate field with separate
  provenance", unasserted. Grep conclusion: every in-tree
  occurrence is a labelled field, a design, or finite
  evidence — no discharge to cite.
- Ambient labels (context, not the pin): t8 Selmer
  kerDim=rankBound=3, `d0Coords=[1,0,1]`, kerSigmaDim=0,
  certify=1 unconditional, isoUsed=0 (swarm96 §2,
  `drafts/coleman_trueann_next.md` t8 row).

Literature (anchors already in tree; standard, not
repo-verified — `drafts/wall1_fake_selmer_reconstruction.md`
§1, `drafts/stoll_bypass_design.md` §8):

- Schaefer, *2-descent on the Jacobians of hyperelliptic
  curves*, J. Number Theory 51 (1995): odd-degree descent
  `δ : J(Q)/2J(Q) → K*/K*2`, `δ(D0) = -z`, `N(-z)=4`
  (reconstruction §1). Supports §5 route and B1, not the
  folded citation directly.
- Stoll, *Chabauty without the Mordell–Weil group*
  (7 Dec 2017), Thm 2.1: S1c's source; assumes the Γ form
  stated — circular for this pin, see §2.
- Formal log kernel = torsion / Coleman integration:
  no in-tree literature anchor with page pin was found;
  the interface header (`ColemanTrueAnnihilator.lean`
  formal-log section) is the statement of record. If main
  wants a literature cite inside `LogKernel`, that pin is
  main-owed alongside the label text (gate 1) — do not
  invent an edition/page here.

## 5. Fallback if main rejects folding: exact separate statement

Independent descent-witness route (uniform in t,
`rank_lower_bound_c7.md` §2), specialised to t8. Chain:
`-z ∉ K*2` in `K=Q[z]/(g16)`,
`g16(z)=z^15+4(z^14+…+1)` ⇒ `δ(D0)=-z≠0` ⇒ `D0∉2J(Q)`;
`g16` irreducible (computed mod 5/7/23 irreducible,
`drafts/branchA_t8_t9_field_data.md` §1 — computed, not
Lean) ⇒ `J₈(Q)[2]=0` ⇒ torsion `D0` would have odd order
⇒ `D0∈2J(Q)`, contradiction ⇒ `D0` non-torsion ⇒
`rank ≥ 1`. Finite certificate shape: one degree-1 prime
witness `(p,r)`, `g16(r)≡0 mod p`, `r≠0`, `-r` non-square
mod p, `p ∤ index`; t8 index `[O_K:Z[z]]=128=2^7`
(field-data §3, computed), so any odd witness prime
qualifies on the index clause. **No `(p,r)` witness for t8
exists in the tree and none is computed here (no CAS this
slot); inventing one is numeral shopping.** Artefact owed
if this route is chosen: witness search + `nfeltissquare`
cross-check + the §4-style cert structure with bridge field
quantified over its finite hypotheses (index correctness,
Dedekind at p, `δ(D0)=-z`, `J[2]=0` from irreducibility,
Mordell–Weil — all labelled). Note this route still ends
in a labelled bridge; it buys independence from the
`LogKernel` identification, at the cost of a new artefact
and a second label naming the same fact. Recommendation:
fold (§3); keep §5 as the pre-registered fallback only if
the `LogKernel` identification label fails main review.

Exact separate-field statement, if main wants the field
regardless of route (abstract, since Mathlib at pin has no
Jacobian; `rank` must be the same parameter B1 consumes,
never defined from `rSel`):

```lean
/-- rKnown pin, t8: the known class D0 = [(0,0) - ∞] is
    non-torsion, so rank J₈(Q) ≥ 1. Labelled theory;
    discharge per swarm110_coleman_rknown.md §3 (folded
    LogKernel/promotion) or §5 (descent witness).
    D0 ≠ 0 alone does not discharge this field. -/
rank_ge_one_t8 : 1 ≤ rank
```

## 6. Acceptance / what this sheet does not do

Gate-2 rKnown remainder closes when main either (a) adopts
§3 text into the discharge header + OBLIGATIONS row at
fused-emission time (gate 3), recording adoption, or
(b) records rejection and commissions the §5 witness
artefact. Until then: pin is proposal-only, `rKnown=1`
numeral stands on swarm96 §2 with this disposition attached,
`labels_missing` and `lean_fused_ready` are untouched by
this sheet (gate 1 is main's), m-pin/harness remainders
unchanged, `true_ann=0`, `delta_paid=0`, promotions=0,
t8 not closed, H2 open, nothing uploadable from t8.

## Friction footer

- Trouble: swarm96's shorthand "D0 ≠ 0 / rank ≥ 1" conflates
  a free fact (Abel–Jacobi) with the load-bearing one
  (non-torsion), and S1c quietly assumes the latter, so
  three sheets could each cite another for the same
  assumption. Rule: every `rKnown`/`rank_ge_one` mention
  states the form consumed (`ℓ≠0` / non-torsion / `1≤rank`)
  and names the single label carrying it; measure = grep
  for bare `D0 ≠ 0` in promotion sheets returns only
  insufficiency warnings.
- Trouble: coordinate systems for `D0` (`(x,y)` vs `X=2x+1`
  vs Coleman `(y,W)` centres) differ across swarm96/97/110
  drafts with no marker, so `[(0,0)−∞]`, `[(1,0)−∞]`,
  `[(0,1)−∞]` all appear for one class. Rule: divisor
  notation always carries its coordinate system on first
  use per file; main fixes L1 at adoption.
- Guessed: nothing numeric. Measured: read/grep only
  (swarm96/97/99/108/110-labels, interface lines 40–215,
  rank_lower_bound_c7, t8 field data §§1–3, vknown JSON
  fields). Not verified: literature anchors beyond in-tree
  citations; whether main prefers folding (§3) or the
  independent witness (§5) — that choice is the decision
  this sheet prices, not one it makes.
