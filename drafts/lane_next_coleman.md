# lane-next — Coleman fusion/promotion gate after t7/t8/C13 slice

Verdict first: **H2 OPEN ~86% uncond / ~60% LTS (judgement,
unchanged), closes=0, promotions=0, true_ann_fused=0.**
Next gate executed = conditional cert packaging + row98 finite
pin at t8 (only slice with a fused cert structure; t7/C13 have
slice-true-Ann modulo labels only, no `T8FusedCert` analogue).
Staging Lean emitted and exact-checked in Python (EXIT:0,
14/14, mutations 8/8); **Lean not run** — local checks are
serialized/main-only and a GHA heavy slot needs a committed
target, commit forbidden this lane. Labels remain hypotheses,
so this buys packaging, not promotion.

Scope: wrote only `drafts/lane_next_coleman.{py,lean,log,md}`;
no commit/push, caps frozen, no Magma, disjoint from siblings.
Head at lane start `61206ff`.

## Execution (`lane_next_coleman.py` → `.log`, EXIT:0)

- Slice re-verified: reran `solve121_coleman.py` read-only,
  `slice_true_ann_t7_t8_C13=1`, `promotions=0` in its RESULT.
- Pins: lane122 gate sha256 `a081dfc9…d3997` (verbatim prefix
  of the new file), `gen_t8_promotion.py` still old refusing
  `bc8716b9…19d93`, canonical
  `drafts/h2_coleman_t8_promotion.lean` still absent,
  OBLIGATIONS §12 Coleman rows 87–97 OPEN 11/11, row 98 absent,
  no cert instance in gate bytes (3 mentions: structure def,
  cert argument, "no instance" comment).
- New `drafts/lane_next_coleman.lean` (22862 B, sha256
  `b2b4bfff…c21b`) = lane122 gate bytes verbatim + appendix:
  1. `row98_rKnown_coeffVal_finite`: `rKnown8 = 1`, coeffVal8
     index-0 dummy `= 0`, `coeffVal8 v 1 = v 1`, and
     `m ≠ 0 → coeffVal8 v m = v m`. Finite pin only; the
     rKnown rank citation (known class D0) stays labelled.
  2. `t8FusedCert_of_labels`: packages `T8FusedCert` from
     exactly 10 labelled inputs — L1, L3, S1a, S1b, S1c,
     shape (rows 87–92), vanishes (row 94), series_shape
     (row 92), P0 coeffVal identification (row 95), tail_beats
     — discharging the 4 finite P0 conjuncts internally
     (`⟨rfl, rfl, rfl, alpha0_unit, hP0Id⟩`; α₀-unit disjunct,
     c_e polygon not computed/not needed, j0 unused).
  3. `no_slice_point8_of_labels`: slice corollary at exactly
     those 10 inputs, via `no_slice_point8_of_fused`.
  4. `#print axioms` for all 3 new theorems (for the slot).
- No sorry/admit/axiom in emitted file (grep-checked).
  Mutations 8/8 predicate-level: rKnown 1→2, coeffVal dummy
  0→1, α head 1→3, lead c₁ 1→3, and dropping hP0Id / hS1c /
  hTail / hVanishes each detected (inputs present+used ×2
  statements). Not a Lean mutation run.

## What this buys / does not

Buys: the promotion conjunction's remaining inputs are now a
single checked-shape constructor signature — any future
discharge or LTS theory-field instance must supply exactly
those 10 inputs (plus row98 rank citation + canonical landing
per lane119 2-file manifest), and finite P0/row98 values are
theorem-bound in the same file. Does not buy: any label
discharge, cert instance at discharged strength, row 87–98
closure, canonical landing, Lean PASS, promotion, or closure.
t7/C13 still need their own fused structures before an
analogue gate exists there; C13 additionally carries GRH +
[269] and the mod-3^8 lift-shadow ceiling (lane123-6).

Next slot (coordinator, after committing exactly
`drafts/lane_next_coleman.lean` under defaults approval):
`gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f oai=false -f target=drafts/lane_next_coleman.lean -f timeout_minutes=60`,
acceptance = slot.log target+head+`EXIT:0` + axioms lines for
the 3 new theorems (subset of propext/Quot.sound expected,
sorryAx=0); lean kind emits no RESULT, never quote one.
Syntax risk is confined to the appendix (where-constructor,
`simp [coeffVal8, hm]`); prefix bytes already GHA-passed as
lane122 gate run 51167351416.

```
RESULT lane_next_coleman slice_true_ann_t7_t8_C13=1 gate=conditional_cert_packaging constructor_inputs=10 finite_p0_conjuncts_internal=4 row98_finite_pin=1 row98_rank_citation=labelled_owed rows87_97_open=11/11 row98_obligations=0 canonical_on_ref=0 lean_checked=0 lean_slot_owed=commit_then_GHA_heavy_slot checks=14/14 mutations=8/8 promotions=0 true_ann_fused=0 closes=0
EXIT:0
```

## Friction footer
- Trouble: first checker run EXIT:1 — instance regex matched
  the `(cert : T8FusedCert` argument; fixed to exact 3-mention
  context check, rerun EXIT:0, log overwritten. Rule: bind
  instance-absence by mention contexts, not type-name regex.
- Trouble: brief "execute next gate" under-specifies which;
  chose t8 packaging (only fused structure) over C13 log-D5
  Route B (heavy CAS, lane123-6 spec) and canonical landing
  (coordinator-owned, commit forbidden). Rule: briefs name
  gate + slice when several next gates compete.
- Guessed: nothing load-bearing; H2 % unchanged judgement.
  Not verified: Lean compilation/axioms of appendix, label
  mathematics, row98 rank citation, t7/C13 fused structures.
