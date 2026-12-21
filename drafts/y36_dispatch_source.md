# y % 36 = 20: dispatch source pinned, y = 8 counterexample, field-shrink conditions

Date: 2026-12-19. H2 swarm7 10/10, disjoint scope: this file only.
No Lean run, no git, no heavy CAS by author; nothing committed.
Main agent serializes every Lean check below, one at a time.
Supersedes `drafts/lean_cond2_wiring_plan.md` §4–§5 on exactly one
point: the congruence source is now pinned (below), so its
"Stage II blocked until pinned" and its proposed weakening of
`CurveSol.hmod` to `y % 12 = 8` are both obsolete. Everything else
in that plan (verifier gates, per-curve labels) stands.

## 0. Headline verdict

`y % 36 = 20` has three distinct sources; conflating them is the
whole bug class. In order of strength for wiring:

1. **Equation route (preferred, dispatch-internal).** `RawSol` +
   `y % 12 = 8` alone imply `y % 36 = 20`, proved in checked
   `h2_bridge_glue.lean` (`y36_of_rawSol`, :307-309; log
   `drafts/check_20261219_h2_bridge_glue.log`, EXIT:0). No leaf
   hypothesis, no `ht6`, no `y > 2000`, no log bound, no t range
   is needed for the congruence. It is not yet wired into
   `h2_spectral_bridge_full.lean` (no import; glue carries its own
   copy of `RawSol`), so today it is discharged-elsewhere, not
   available at the `curve_B` call site.
2. **Leaf + dispatch route (pure congruence).** Leaf H2's
   `y % 18 = 2` together with dispatch's `y % 12 = 8` (or `4 ∣ y`)
   gives `y % 36 = 20` by `omega`. Neither half alone suffices
   (§2). Current `no_rawSol` does not take the leaf half as a
   hypothesis, so this route is not available at the call site
   either without a signature change — and route 1 makes that
   change unnecessary.
3. **R3 route (assumed, not supplied).** R3 leaf H3 *assumes*
   `y % 36 = 20` as a hypothesis; R3 `main` *proves* it in
   dispatch before the call, by the same equation argument as
   route 1. Citing "R3 H3" as the source of the congruence is
   circular; the source is R3 `main`'s derivation.

And one negative pin, equally load-bearing: **`y % 36 = 20` does
not imply `y % 8 = 4`** (counterexample `y = 56`, §3). Pinning
the congruence does not settle cond2 disk coverage.

## 1. Naming disambiguation (three different H2/H3)

| Name | File | Slice | Role for y36 |
|---|---|---|---|
| Leaf H2 (R1.H2.R1) | `lab/tree/R1.H2.R1.lean:84-96` | `y % 18 = 2`, `t % 6 = 1`, `20 ≤ y`, divisor/Jacobi conditions | Supplies `y % 18 = 2` only; needs dispatch half (§2) |
| R3 H2 | `reductions/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3.lean:68-70` | Branch A, `y % 12 = 0`, `6 ≤ t ≤ 22` | Irrelevant; do not cite for Branch B |
| R3 H3 | same file :75-78 | Branch B, `y % 36 = 20`, `t ∈ {7,13,19}`, `2000 < y` | Assumes y36; `main` proves it at :261-310 |
| Bridge dispatch | `h2_spectral_bridge_full.lean:3309-3356` (`no_rawSol`) | `RawSol`, extra hypothesis `ht6 : y % 12 = 8 → t % 6 = 1` | Has `s.heq` + `h8` in scope at `curve_B` call :3353; route 1 applies verbatim once wired |

Bridge comment :3266-3268 already states the leaf intersection
correctly ("Leaf H2 (y % 18 = 2, t % 6 = 1) ∩ slice:
y % 12 = 8"); `branchB_t_mem` (:3279-3288) takes `h18` but
concludes only `y % 12 = 8 ∧ t ∈ {7,13,19}` — the y36 conjunct
is one `omega` away there and is currently discarded.

## 2. Pure-congruence arithmetic: neither half alone, both together

Residue classes mod 36:

- Dispatch half `y % 12 = 8` ⇔ `y % 36 ∈ {8, 20, 32}`, with
  `y % 18 ∈ {8, 2, 14}`, `y % 9 ∈ {8, 2, 5}`, `y % 8 ∈ {0, 4, 0}`.
- Leaf half `y % 18 = 2` ⇔ `y % 36 ∈ {2, 20}`, with
  `y % 12 ∈ {2, 8}`.
- Intersection: `y % 36 = 20`, uniquely. Equivalently
  `y % 18 = 2 ∧ 4 ∣ y ⇒ y % 36 = 20` (the `2` class is
  `2 mod 4`).

Counterexamples, each killing one would-be implication. These
are congruence counterexamples only — none is a `RawSol` or
`CurveSol`, and none touches the equation route (§4):

- **`y = 8` kills dispatch-alone.** `8 % 12 = 8` but
  `8 % 36 = 8 ≠ 20`, `8 % 9 = 8 ≠ 2`, `8 % 8 = 0` (off the
  cond2 disk `X = {y ≡ 4 mod 8}`), `8 % 18 = 8` (not leaf H2).
  Adding `ht6` does not help: `ht6` constrains `t`, not `y`.
  Adding size does not help either: `y = 2024` has
  `y % 12 = 8`, `y > 2000`, `log y ≥ 8.2`, yet `y % 36 = 8`,
  `y % 8 = 0`. The other bad class: `y = 2012` has
  `y % 12 = 8`, `y > 2000`, `y % 36 = 32`, `y % 9 = 5`
  (on-disk mod 8, wrong mod 9 — the two failures are
  independent).
- **`y = 2` kills leaf-alone.** `2 % 18 = 2` but `2 % 36 = 2`,
  `2 % 12 = 2`, `¬ 4 ∣ 2`. Size does not rescue it:
  `y = 2018` has `y % 18 = 2`, `y > 2000`, `y % 36 = 2`.
  (Leaf H2's `20 ≤ y` excludes `y = 2` itself but not the
  class; `y = 38` also satisfies `y % 18 = 2 ∧ 20 ≤ y` with
  `y % 36 = 2`. Only the dispatch half `4 ∣ y` / `y % 12 = 8`
  excludes the class, which is exactly the intersection above.)

So the sentence "`y % 36 = 20` is not derivable from
`y % 12 = 8` + `ht6`" (`lean_cond2_wiring_plan.md` §4) is true
as pure congruence and false once `s.heq` is included. Both
halves of that sentence must travel together from now on.

## 3. What y36 does and does not give downstream

From `y % 36 = 20`, by `omega`: `y % 12 = 8`, `4 ∣ y`,
`y % 9 = 2`, `y % 3 = 2`, `y % 18 = 2`. The `y % 9 = 2` half
is what the Coleman p=3 gate consumes
(`drafts/h2_coleman_gate_bridge.lean:15-18` header,
`CurveSol.hmod` :18).

**Not** implied: `y % 8 = 4`. Counterexample `y = 56`:
`56 % 36 = 20`, `56 % 12 = 8`, `56 % 9 = 2`, but `56 % 8 = 0`,
`v₂(56) = 3 ≠ 2`. Large version: `y = 2072` (`% 36 = 20`,
`% 8 = 0`, `y > 2000`). The two lifts of the class mod 72 are
`20` (on-disk) and `56` (off-disk); y36 sees neither.

Files asserting the false implication, to be corrected in the
next md pass (not edited here; disjoint scope):
`drafts/stoll_bypass_design.md:90`,
`drafts/selmer_mu_restriction.md:296` ("v₂(y) = 2 exactly"),
`drafts/gatecert3_theory_next.md:243`,
`drafts/stoll_cond2_c13_design.md:34`,
`drafts/lean_cond2_wiring_plan.md:178-182`.
Already correct: `drafts/c13_halving_runbook.md` §2
("`y ≡ 20 (mod 36)` alone does not imply `y ≡ 4 (mod 8)`"),
repeated `drafts/c19_halving_runbook.md:262-266`. No file read
here derives `y % 8 = 4` from the equation either; mod 8 the
equation excludes neither class. Treat disk coverage as an
open pin, per §5 C13/C19 conditions.

## 4. Equation route: exact statement, proof skeleton, wiring gap

`h2_bridge_glue.lean:253-309`, namespace `BridgeGlueDraft`:

```lean
theorem ht6_and_y36_of_rawSol (s : RawSol) (h8 : s.y % 12 = 8) :
    s.t % 6 = 1 ∧ s.y % 36 = 20
theorem y36_of_rawSol (s : RawSol) (h8 : s.y % 12 = 8) :
    s.y % 36 = 20
```

Checked EXIT:0, 6s (`drafts/check_20261219_h2_bridge_glue.log`);
the file header's "DRAFT, UNCHECKED" is stale. Proof skeleton
for the y36 half (the ht6 half additionally needs the
`t % 3 = 1` and `t` odd steps, :288-301):

1. `eq_repunit_of_rawSol` (:142-144): multiplied form →
   `x^2+x+1 = repunit y (2t)`, cancelling `y - 1 > 0` against
   the geometric identity. Uses `s.hy`, `s.heq` only.
2. Factorisation `x^2+x+1 = (y+1) * repunit (y^2) t`
   (`repunit_two_mul`, :81-89), so `y + 1 ∣ x^2+x+1`.
3. `h8 ⇒ y % 3 = 2 ⇒ 3 ∣ y + 1`; write `y + 1 = 3m`, then
   `m ∣ x^2+x+1` and `¬ 3 ∣ m`, else `9 ∣ x^2+x+1`,
   contradicting `not_nine_dvd` (:111-116, `decide` in `ZMod 9`).
4. `dvd_x2x1_mod_three` (:196-213): a divisor of `x^2+x+1`
   prime to 3 is `1 mod 3` (prime divisors are 3 or `1 mod 3`,
   `prime_dvd_x2x1` :155-194). Hence `m % 3 = 1`, i.e.
   `y % 9 = 2` (:265-274).
5. `omega`: `y % 12 = 8 ∧ y % 9 = 2 ⇒ y % 36 = 20`.

Same derivation in R3 `main` :261-310 (`hy9` :267-277,
`hy36` :308); R3's finite range `6 ≤ t ≤ 22` is used only for
`htcase : t ∈ {7,13,19}`, not for `hy36`.

Wiring gap, exact: `h2_spectral_bridge_full.lean` imports
(:1-13) do not include `h2_bridge_glue`, and glue's `RawSol`
(:50-58, copied verbatim) is a different type from bridge
`RawSol` (:3012-3020) despite identical fields. So
`y36_of_rawSol s h8` does not typecheck at bridge :3353 today.
Integration is one of: (a) inline the five lemmas above into
the bridge (minimal imports only — `ZMod` decidability and
`IntervalCases` are the new needs; never `import Mathlib`
wholesale), deleting glue's local `RawSol`/`repunit`; or
(b) refactor glue to take bridge `RawSol` and import it.
Either way: serialized main-agent check EXIT:0 + axioms
scratch before any wording change. Bonus, same wiring:
`ht6_of_rawSol` (:303-305) discharges `no_rawSol`'s extra
`ht6` hypothesis internally, and `prime_factor` /
`exists_prime_two_mod_three` fields have glue counterparts —
but each deletion is its own checked step, not a bundle.

Conversion to GateCert3 `CurveSol t`
(`drafts/h2_coleman_gate_bridge.lean:13-18`) at the `curve_B`
call site, once (a)/(b) lands: `ht` from the per-t `rcases`
(`Or.inl rfl` etc.), `hy : 2000 < y` from dispatch `hsmall`
(the log bound is not needed for this field), `hmod` from
`y36_of_rawSol s h8`, `heq` from existing
`repunit_sum_eq_of_rawSol` (bridge :3183) — noting `repunit`
bodies must be defeq or bridged by the unfold step, checked,
not assumed. The same conversion works on the
`curve_B_small` slice (`hsmall` also holds there); shrinking
that field is a separate per-t decision (§5), not automatic.

**Do not weaken `CurveSol.hmod` to `y % 12 = 8`.** The wiring
plan proposed this when the source was unpinned; it is
proof-safe for `no_curve_sol_of_gate3` (`hmod` unused there)
but destroys exactly the slice information `shape`/`vanishes`
must cover (`y % 9 = 2` at p=3). Keep `hmod : y % 36 = 20`
and supply it by route 1. Symmetrically, **do not add
`s.y % 36 = 20` as a hypothesis to `curve_B`** ahead of the
dispatch derivation: alone it weakens the field and leaves the
`{8, 32}` classes uncovered; simultaneous with a checked
derivation it is sound but redundant. Preferred form: field
unchanged, derivation in dispatch, conversion at call site.

## 5. Exact field-shrink conditions

"Shrink" = remove one disjunct `s.t = k` from `curve_B`
(bridge :3088-3090), `rcases` in dispatch :3353, route `t = k`
to a checked cert theorem. Never shrink ahead of a discharged
slice; never re-add proved slices. Common prerequisites for
any k ∈ {7, 13, 19}:

- **A1.** Route-1 wiring (§4 (a) or (b)) checked EXIT:0,
  axioms ⊆ {propext, Classical.choice, Quot.sound}, so
  `hmod` is supplied in dispatch, not assumed.
- **A2.** `RawSol → CurveSol k` conversion checked as in §4,
  including `repunit` defeq/bridge.
- **A3.** Finite cond1/cond2 checks for curve k Lean-checked
  standalone first (generator-transcribed, hash-frozen inputs;
  `lean_cond2_wiring_plan.md` §1-§3 gates), EXIT:0 + axioms.
- **A4.** Labelled theory fields for k explicitly re-homed
  with names/docs carrying their labels (S1a σ-identification,
  S1c Stoll Thm 2.1/Γ=⟨D0⟩ saturation, Coleman
  `shape`/`vanishes` with true-Ann provenance; S1b
  `qSet ⊇ q(i(X)+Γ)` where applicable). Re-homing is not
  closure; wording must say so.
- **A5.** Bridge edit by unique text anchor, field list
  re-grepped, full bridge check EXIT:0 + axioms, docs updated
  same turn. Nothing committed/pushed/submitted without
  Jason approval.

Per curve, on top of A1–A5:

- **C7 (shrink to `t = 13 ∨ t = 19`): permitted as labelled
  re-homing.** Cond2 evidence is vacuity
  (`im σ = π₂(Γ)`, tag `im_eq_pi2Gamma`), which is
  disk-independent, so the §3 disk gap does not block C7;
  the halving q-run is validation only
  (`VALIDATION-ONLY-NOT-C7-GATE`) and must not be wired as
  the proof. Unconditional (bnfcertify=1, isoUsed=0): no GRH
  label needed. Still not "C7 closed" while A4 fields are
  labelled.
- **C13: not shrinkable unconditionally today.** Requires,
  additionally: independent Q-verifier PASS on
  `drafts/stoll_q_c13_export.json` (exporter-asserted
  acceptance is not enough); `[269]` omitted-prime audit
  discharged or the field name/doc carries it; GRH carried
  in the field name (e.g. `curve_B13_grh_*`) or discharged —
  δ unbounded, slack 8 is headroom, not progress; **and**
  disk coverage: q-constancy/cond2 on the `y % 8 = 0`
  subdisk, or a proof the endgame avoids it, or a labelled
  `vanishes` explicitly covering both subdisks. The computed
  Y covers `X = {y ≡ 4 mod 8}` only, and §3 shows the slice
  is not contained in X. Until then `13` stays in `curve_B`.
- **C19: no shrink.** Cond2 unrun; prerequisites first
  (Selmer JSON + verifier PASS with `omittedModelBadPrimes`
  empty/justified, iso row at v=2 replaced or B2a-justified,
  halving run with pre-registered caps), then the same GRH +
  disk conditions as C13. Quote kerDimUpper=7, isoUsed=1,
  never bare kerDim=6.
- **`curve_B_small` (:3095-3097):** shrink per t only under
  the same A1–A5 + per-curve conditions; the log split does
  not substitute for any of them. If all three t discharge,
  both fields delete and the log split becomes dead code —
  remove it in the same checked edit, not before.

Allowed wording now: "y36 source pinned: equation route
checked in `h2_bridge_glue.lean` EXIT:0, wiring into bridge
owed; leaf+dispatch congruence route as backup; disk coverage
`y % 8 = 4` not implied by y36 (y=56) and still open for
C13/C19." Forbidden: "dispatch supplies y36" (not wired yet),
"y36 lands in the cond2 disk", "curve_B shrunk/closed" for
any t today, and citing R3 H3 or leaf H2 alone as the source.

## Friction footer

- Slowed by: three naming collisions (leaf H2 vs R3 H2 vs R3
  H3) each plausibly cited as "the" source; the wiring plan's
  true-as-congruence sentence read as false-in-context (and
  vice versa) depending on whether `s.heq` is in scope; five
  files asserting `y % 36 = 20 ⇒ y % 8 = 4` against two
  runbooks already flagging it false; glue header saying
  UNCHECKED over an EXIT:0 log.
- Guessed: inlining glue lemmas into the bridge (option (a))
  is smaller than refactoring glue's `RawSol` (option (b)) —
  main agent's call at wiring time; no derivation of
  `y % 8 = 4` from the equation exists in repo (grep-level
  claim, §3), so C13 disk coverage is priced as new work, not
  a lookup.
- Rule that would help: every congruence claim in a design
  sheet states its hypothesis set explicitly ("from h8 alone"
  / "from h8 + heq" / "from leaf h18 + h8") with the smallest
  counterexample for each omitted hypothesis; and any
  "slice lands in disk X" claim carries the residue-class
  check mod lcm(slice modulus, disk modulus) inline — mod 72
  would have caught the y=56 class at design time.
