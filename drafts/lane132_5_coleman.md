# lane132_5 — Coleman fusion using fake-Selmer cosets at C19: does it close gate/promotion?

**Verdict first: NO. H2 OPEN, promotions=0, true_ann=0, closes=0,
span C19 5/6, delta_paid=0, GRH=1, ~86%/~60% judgement unchanged.**
Fake-Selmer cosets close **0/5** Coleman promotion parts
(template `drafts/coleman_promotion_template.md` §1) and do not
repair the C19 gate export. This is a structural obstruction, not a
missing computation: the coset data is **F₂-valued point-coord data
at p=7**; Coleman promotion needs a **3-adic annihilator of the
rank-6 log lattice**. Exact checks **27/27, EXIT:0**
(`drafts/lane132_5_coleman.py`, deterministic, reads pinned exports
only). Head `acb7a26`, branch
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`. No commit/push/local
Lean/CAS; caps frozen; wrote only `drafts/lane132_5_coleman.{py,md}`.

## 1. What fake-Selmer supplies (and its ceiling)

Moonshot265 (lane130_1 verified, lane131_9 sieve re-point,
lane131_3 finite core formalised UNCHECKED): missing coset
`c5+c6=1` killed 32/32 at p=7; combined p≤200 point coords pinned
to exactly `{0, d0}` (survivors 2/64, missing 0/32; recomputed
inputs B1–B4: solve121 export isoUsed=0, kerDim=kerDimUpper=6,
d0Coords ∈ ker L). Ceiling whole: modulo GRH kernel identification
(R3/delta_class owed, paid at t9 only) + `J(Q)/2J(Q)→Selmer`
injectivity, this says

  [P−∞] ∈ Γ + 2J(Q),   Γ = known rank-5 span = ker L.

It is **not** a sixth generator, not a log row, not an α, not
saturation: span stays 5/6, cond1-at-Γ still fails by dimension
5<6. Its consumption route is the MW-sieve re-point over
Γ_ℓ+2J(F_ℓ) cosets (R5 theory owed) — a Stoll/sieve statement,
not a Coleman one.

## 2. Why it cannot fuse into Coleman (countermodel, exact)

Coleman vanishing needs α ∈ H¹_dR (dim 2g=36), unit gate
A_hol(2), and α ⊥ log J(Q) (rank 6). Even granting α ⊥ log Γ
(rank 5; Ann(Γ) dim 31 vs Ann(J) dim 30, codim-1 gap = missing
direction, check C3), for [P−∞]=γ+2Q:

  F_α(P) = ⟨α, log γ⟩ + 2⟨α, log Q⟩ = 2⟨α, log Q⟩.

Q is unconstrained by fake-Selmer — Q is not a rational point and
may itself lie in the missing coset. And **2 is a unit mod 3**
(C8), the Coleman prime, so the factor 2 buys no mod-3 vanishing
and no Strassmann/Newton gain. (A p=2 Coleman variant would be a
different route entirely; the C19 gate/disk machinery is p=3,
and the fake-Selmer prime is p=7 — no prime transfer, B5.)

Countermodel family (C1–C7, exact over ℚ): log Γᵢ=eᵢ (i=1..5),
log D*_t = t·e₀+e₆, α=e₀ (A_hol(α)=1 exactly, α⊥log Γ),
point class P=2D*_t (coords mod 2 = 0, in known span — identical
fake-Selmer data for every t). Then F_α(P)=2t: t=0 ⇒ F=0;
t=1 ⇒ F=2, a 3-adic **unit**; t=3 ⇒ F=6; t=−1 ⇒ F=−2 unit.
Same gate, same Ann(Γ), same coset exclusion, opposite promotion
truth. Hence F₂ coset data cannot decide ⟨α, log D*⟩, and no
fusion argument from these inputs can close promotion. Mutation
C9 names exactly the missing input: the sixth generator's log row
(forces the pairing constraint, Ann dim 31→30). Known-5 sat3
(rank 5/5) does not substitute: Γ has infinite index in rank-6
J(Q)/tors, J/(Γ+2J) has order 2 (C11) — 2-saturation of Γ in J
fails by construction, so S1c (Stoll 2.1 + saturation ⇒ vanishing)
cannot fire from Γ; fake-Selmer asserts points avoid the missing
coset, not that Γ=J(Q).

## 3. Gate state at C19, recomputed (unchanged by fake-Selmer)

Legacy export only (`coleman_t19_p3_logD0_export.json`, sha =
template pin `3b246734…`, A1): t=19 p=3 g=18 prec=10 guard=8
(guard<prec, nonconforming), **exactly one log row** (D0 only;
no D5/D7/D14/crack20/missing logs, A3), kernel_dim=35=36−1
(Ann(log D0) only, A4). Gate row A_hol(2)≡1 mod 3 recomputed
(A5, finite Stage-1 PASS) and gate-row dot =0 mod 3¹⁰ (A8), but
ortho_mod_ok=false recomputed: exactly one bad dot, row 34,
exactly 3⁹ mod 3¹⁰ (A6–A7, one-digit precision shortfall).
Conforming v2 export absent (A9); provenance ceiling "Stage-1
D0-only … saturation NOT certified" (A10). Fake-Selmer supplies
no α, no precision, no basis factor — it touches none of this.

## 4. Promotion scoring at C19 (template §1, five parts)

| part | state | fake-Selmer effect |
|---|---|---|
| (i) gate row | legacy finite PASS A_hol=1, ortho shortfall, v2 absent | none |
| (ii) exact lift | D0-only shadow; Ann(Γ)∩ not even computed (1/6 log rows) | none |
| (iii) cond1/cond2 | cond2 finite PASS GRH=1; cond1-at-Γ fails 5<6 | sieve re-point R5 owed, not Coleman membership |
| (iv) labels | L1/L2/L3/S1a/S1b/S1c discharge=0; +R3 GRH kernel ID | adds a label, discharges none |
| (v) Lean fused cert | instance=0 at C19 | none |

**Promotions=0.** What would close Coleman at C19 is unchanged:
closing generator (`c5+c6=1`) + basis logs for all six generators
→ Ann∩ dim 30 with gate row inside it → exact lift (lane130_5
lemma shape) → saturation primitivity → labels → Lean cert. Or an
independent true-Ann construction. Fake-Selmer's value remains
where lane131_9 put it: point-coord pinning for a sieve re-point,
priced as R3/R5 theory — do not spend it as Coleman fusion, and
do not let a "fusion" brief re-derive §2's countermodel.

## Real vs prep

Real: structural kill of the fake-Selmer→Coleman fusion idea with
exact countermodel + recomputed C19 gate/export state; prevents a
wasted fusion lane. Prep: none. No close, no promotion, % unchanged.

```
RESULT lane132_5_coleman verdict=NO_fakeSelmer_does_not_close_Coleman gate_finite_legacy_PASS_Ahol1 ortho_shortfall_3pow9_row34 v2_absent=1 log_rows_exported=1of6 ann_gamma_dim=31 ann_J_dim=30 countermodel_F=2t_arbitrary t1_F_unit_mod3 factor2_unit_mod3=1 promotion_parts_closed_by_fakeSelmer=0/5 labels_discharged=0 promotions=0 true_ann=0 span_c19=5/6 delta_paid=0 closes=0 grh=1 checks=27/27
EXIT:0
```

## Friction footer
- Trouble: "Coleman fusion" is overloaded in-tree (t8 label fusion
  lane124_4 vs saturation fusion swarm116 vs this coset fusion);
  brief named no defining sheet. Fix applied: scored against
  template §1 five parts + swarm116 A/B/C split, both cited.
  Rule: fusion briefs cite the defining sheet (lane124_4 rule,
  still not followed by briefs).
- Trouble: none numeric; legacy export numbers (row-34 3⁹ dot,
  A_hol=1, kernel 35) all reproduced from bytes.
- Guessed: nothing. Not verified: R3/R5 bridge mathematics,
  known-generator coord provenance (crack33, as in lane130_1),
  slot status of UNCHECKED Coleman shards.
