# Pronic queue — next actions (2026-12-19 21:50 PST)

H2 swarm 4/10. No Lean/git/heavy CAS by author. This file is the
live next-action queue; background/design in
`drafts/pronic_next.md` and `drafts/lts_pronic_bridge.md`
(do not re-derive). Update this file same turn a gate passes;
when steps 1–2 land, supersede in place, do not stack sheets.

## Target (unchanged, NOT discharged)

```lean
pronic_large_t : ∀ s : RawSol, s.y ∈ pronic19 → 2521 ≤ s.t → False
```

- `RawSol.t` is already halved (desk `n = 2t`); never re-halve.
- `pronic19` canonical copy `h2_assembly_restatement.lean:33-35`:
  `[72, 132, 156, 240, 272, 380, 420, 552, 600, 756, 812, 992,
    1056, 1260, 1332, 1560, 1640, 1892, 1980]`. 19 = base count,
  not exponent; no Φ₁₉ condition.
- Sequence kill unconditional
  (`h2_pronic_universal_non_wieferich`, `h2_pronic_universal.lean:391`;
  QuadElt form `:474`). BHV neither needed nor citable:
  `BHVOddLehmerHyp` false as quantified (`Q=0`, `(-1,0,15)`);
  never label this field "BHV-conditional" / "closed modulo BHV".
- Pattern split (generator PASS, authoritative over prose):
  134 = 38 k-split + 88 u-order + 8 patterns / 4 collapse
  survivors `(380,5),(552,8),(600,8),(1892,11)`, `ord u = 4m`,
  `m ∈ {19,23,13,43}`. p=79 at y=1560 (not 13).

## Next queue (in order; Lean = main agent, serialized, one at a time)

1. **Hensel rename + extension** — highest leverage, unblocks 2.
   Per `drafts/hensel_apply_checklist.md`: extension first,
   `hensel_split_full → hensel_split`, uncomment quad import:12,
   3 qadic→jay edits. Import only needed Mathlib modules.
   Gate: EXIT:0 + standard axioms only
   (`propext/Classical.choice/Quot.sound`, scratch check, no `#`
   in LTS-bound files). On failure: log exact error here, do not
   proceed to 2 on a red base.
2. **General-k bridge check** — copy
   `drafts/pronic_general_k_bridge.lean.txt` (553 lines) to `.lean`,
   serialized check. Covers 38 k-split patterns.
   Gate: EXIT:0 with `PronicCollapseInputs` orientation fields
   still labelled (never silently instantiated); record check
   log path + elapsed here. Fix-forward only inside this file's
   scope; false-quantification sanity check on any repaired
   hypothesis before re-checking.
3. **BHV `Q ≠ 0` repair** — claim discipline only, cheap, can
   slot between any two checks. Exact hunks
   `drafts/bhv_q_repair_patch.md`: insert `Q ≠ 0 →` at
   `h2_pronic_complete_bhv.lean:208-214`, call site `:231-232`
   `(pow_ne_zero 2 (by omega: y ≠ 0))`, regenerate/hand-patch
   concatenated `_check` copy (2nd occurrence ~:5615/:5638).
   Gate: EXIT:0, no `sorryAx`; BHV logs1-3 never cited.
   Pronic route does not consume BHV even after repair.
4. **U-order abstract lemma** — `u_order_abstract` per
   `drafts/pronic_u_order_lean_design.md` §2. Pure group theory,
   no ideals; do NOT formalise `Cl(O_y)` (non-maximal order).
   Small Mathlib-only draft, exact check command stated in the
   brief that creates it. Gate: EXIT:0 before any ClassEq work.
5. **One u-order split end-to-end (format gate)** — smallest
   split; Lean consumer template FIRST, then exporter + verifier
   (schema ships with consumer). Symmetric `ClassEq` on
   `IdealCert`/`modIdeal`, chain certificate.
   Gate: one split EXIT:0 before bulk generation — chain format
   is the risk, not count. Measure `decide`/kernel cost per cert
   against LTS budget (~200 decides / ~1300 lines per file);
   chunk if needed; no `native_decide` ever.
6. **Bulk u-order instantiation** — only after 5 passes:
   generator emits 44 split certs + per-base `(k,p)`
   non-Wieferich table (p ≤ 89, p=79 at y=1560). Tables
   recomputed/asserted by generator, never hand-copied into
   Lean; verifier recomputes orders independently (PARI
   `qfbclassno/qfbpow` cross-check exists for orders; chains new).
7. **Collapse survivors** — 4 splits export `m ∣ t`, hand to
   `h2_ruleB_collapse_core` + `ruleB_gcd_kill`. Verify collapse
   certs match generator output verbatim. Survivor splits must
   not be assumed away by the u-order lemma (cert unprovable
   there by design); `hA/hB` orientation inputs are content,
   supplied only by pattern dispatch (CRT-mixed orientations).
8. **Assembly wiring** — discharge `pronic_large_t` in restated
   assembly (`closed_small` cannot discharge as stated),
   orientation dispatch over all 134 patterns, even-`t` routing
   check (confirm assembly never routes even `t` here, or add
   kill — odd-`t` route does not cover it), entry conversion
   RawSol `(y-1)(x²+x+1) = y^(2t)-1` ⇒
   `(y-1)(2x+1)² + (3y+1) = 4y^(2t)` stated once, one
   `pronic19` copy survives (others verbatim or deleted).
   Gate: dispatch EXIT:0 + axioms scratch; only then update
   STATUS/plan/README/OBLIGATIONS same turn. Nothing
   committed/pushed/submitted without Jason approval
   (uncommitted until both walls finished); R3 is last LTS
   slot — pronic lands inside existing H2/R3 structure.

## Parallel-safe prep (swarm, disjoint files, no Lean/CAS)

- Per-base `(k,p)` table draft from generator output (step 6
  input), asserted against `pronic_orientation_generator.py`.
- ClassEq chain schema + Lean consumer template draft (step 5
  input) — template before exporter, always.
- Even-`t` routing audit of assembly dispatch (step 8 input):
  quote exact dispatch lines, verdict route/no-route.

## Do-not-do

- No bulk certs before step 5 gate; no `Cl(O_y)` formalisation.
- No BHV citation, no "modulo BHV" label, no BHV logs1-3.
- No pattern counts from prose — re-run generator before wiring.
- No new hypothesis without counterexample/false-quantification
  check (BHV Q=0 lesson).

## Friction footer

- Trouble: pronic queue existed in two overlapping files
  (`pronic_next.md`, `lts_pronic_bridge.md` §4) with no single
  live next-action sheet, risking stale-sheet stacking.
  Rule: one live queue file per route, superseded in place
  same turn a gate passes; design files point to it, never
  restate the queue.
- Trouble: stale labels ("BHV-conditional", p=13 at y=1560)
  propagated by copying prose. Rule: field labels name the
  actual owed lemma; numeric claims audited against generator
  output, tables generator-asserted, never hand-copied.
