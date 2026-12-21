# swarm93 10/10 — % recalibration after t9 cert=1

Date: 2026-12-21 ~09:41 PST. Scope ONLY this file.
NO Lean/git/heavy/dispatch by author. Sources: STATUS.md 09:11 fold,
`drafts/delta_certify_verdict.md`, `drafts/swarm92_critical2.md`
(pre-registered triggers), `drafts/swarm92_phase2.md`,
`drafts/swarm92_t12shards.md`, `drafts/swarm92_coleman_tierc.md`,
`drafts/swarm92_t9_bind2.md`, `drafts/swarm92_pronic_fix_state.md`,
`drafts/swarm90_jason_bundle.md`. All % are **judgement estimates,
not measurements**. Denominators: % unconditional = complete
unconditional proof of H2 in-repo; % LTS = LTS-submittable form.
H2 OPEN; nothing solved, nothing uploadable.

## Headline

**~84% unconditional / ~55% LTS-submittable (judgement).**
Sensitivity band ~82–85 / ~53–57. Was ~81 / ~55 at 09:11 PST.

## What moved, and by how much

**Up (+3 unconditional, +0 LTS): t9 delta paid at the tightest slack.**
Run 50854840015, EXIT:0, elapsed 1050s inside cap1800:
`RESULT t9_certify mode=diag cert=1 clgp=2 fu=8`, monitor
`verdict=CERTIFIED pct=99.98 delta_paid=1 grh=0 closes=none`
(`delta_certify_verdict.md`, slot.log sha256 `ead2820f…`).
Consequence: bnfcertify=1 at t9, GRH removed for t9 class
group/units, delta_class(t9)=0 ≤ B=2. This is exactly branch A of
the pre-registered swarm92 triggers ("cert=1 ⇒ +3 → ~84%, LTS
+0–1 only if fold produces a packaging artefact; CAS alone = +0").
Taken at the low end, mechanically, not re-priced post hoc: one
curve paid, replication to t12+ unproven, t9 cond1=0 defect still
blocks t9 halving, closes no curve/leaf by itself. LTS does not
move: no packaging artefact landed with it.

Supporting, already priced in the 81 (no extra credit, no
double-count): t9 Phase-1 shard union 16/16 EXIT:0, bad=0
(now redundant corroboration — cert came from PARI's own
bnfcertify, Phase 2 measured ≈90–150s of the 1050s, so Phase 1
≈85–90% dominates and sharding attacks the right term at other
fields, subject to the still-owed t3 toy equivalence gate);
banking caught up (56 unique runs banked, swarm92_bankcount).

**Down / capping (why not 85+, why band floor is 82):**

- **t12 full certify is dead as a route.** Diag cap600 run
  50854910017 EXIT:124 at 0.00053% of Phase 1 (bound
  9.44e14); extrapolation ~1e8 s. delta_class(t12)≤B=2 — now the
  sole remaining tightest field — has no certify route; BDDF/shard
  is the only path and is unproven end-to-end. BDDF t12 shards
  1–15 landed EXIT:0 covering (125000, 2000000] with
  `delta_paid=0 grh=1`, but shard 0 (0,125000] is missing,
  S_fin prime 1677323 unexcluded in shard 13's range, alpha
  witnesses unverified, and reduced=candidates is forced under
  GRH-conditional clgp=1 (vacuous as principality evidence).
  Net: t12 delta is a research problem, not a slot.
- **Coleman promotions still 0.** Tier C JSONs (t5/t6/t11/t12/t14)
  0/5 landed in-tree; validator/mutation owed on all five; t8
  Gate1/template unproven. Stage-1 10/16, true-Ann 0. The
  bottleneck is artefact landing, not compute — cheap to fix,
  but until it moves, the second-hardest wall is untouched.
- **t9 itself does not close.** Bind RESULT not landed since
  swarm90, registry stale, enlarged-Γ cond2 diag not run
  (diag_lmax/prod_N null), cond1 repaired only as code/record
  claim under Γ=⟨D0,D1⟩ pending bind. cert=1 removed GRH at t9;
  it did not repair cond1 or run cond2.
- **Small pieces still open:** pronic `Nat.prime_three` one-line
  fix unapplied two swarm generations after diagnosis, topo stuck
  ok=4/9, 2 sorryAx downstream; φ t10 Lean-unchecked; assembly
  fields unapplied. Individually small, collectively the LTS gap.

Net arithmetic (judgement): 81 + 3 (pre-registered cert=1) + 0
(shards/banking, priced) − 0 (t12/Coleman/t9-bind negatives were
the standing state the 81 already assumed; they cap the upside
rather than subtract) = **84**. LTS 55 + 0 = **55**: LTS moves
only on packaging evidence (axioms-clean single-file leaf in CI
budget, token lint, zero labelled debt), none landed since 09:11.

## Remaining leaves, ranked (hardest / critical-path first)

1. **delta_class ≤ slack at t12 (B=2) and beyond** — GRH removal
   for every remaining field (t11/t18 B=4, t10/t14 B=5, t15/t17
   B=7, t16/C13 B=8, C19 B=9). δ_unit=0 done; routes
   A/immunity-R3/R1/R5 dead, R6 deferred, Slot V pays nothing.
   Live: BDDF (shard 0 + witness verification + W-sum vs ceiling
   + 1677323 handling) and shard-Phase-1 + Phase-2 design with t3
   equivalence gate. Hardest leaf; no route guarantees the bound.
2. **Coleman true-annihilator template + replication** — t8
   Gate1 first (α₀-unit/c_e Newton gate, j0 banned), then
   per-curve promotion; Tier C landing (t12/t5 first, then
   t11/t14 with K=12 check, t6 after c0 adapter decision) is the
   immediate unblock. Promotions 0/~10 needed.
3. **Remaining cond2 / defects** — t15 precision wall (EXIT:4 at
   N=6200 ceiling, Jason decision), t18 leapfrog diag, t16/t17
   isoUsed=2 discharge, t9 enlarged-Γ bind + cond2 diag.
4. **Assembly + small-t wiring** — fields 6→7→4, pronic topo
   (one-line fix + rerun), φ t10 check, t3, C19 ortho re-export.
   `curve_A ≤ 19` only after 1+2.
5. **Branch B → R2** — Branch A closing ≠ H2 closing.
6. **R3 held last** — Jason approval to spend/submit.
7. **LTS packaging per leaf** — theory B1/B2/C1/C2, axioms-clean
   leaves, lint, labelled-debt removal. This is the 84→55 gap;
   it is ~29 points of work that CAS landings do not touch.

Pre-registered next triggers (from swarm92, still standing):
t8 Coleman promotion EXIT:0 + axioms clean +2–3; δ bound at t12
+2–3; cond2 t18/t16/t17 +1–2 each; Branch A leaf EXIT:0 ⇒
re-base denominator. Down: t15 structural failure −2; Sage smoke
double-failure −2; φ repeat −1. LTS moves on packaging only.

## Jason decisions owed

1. **t15 ceiling** — defer+structural (default, silence = this),
   or name a diag N (6500/7000, cap1800 frozen) to override.
   No N>6200 without his word; 09:11 instruction not read as
   covering t15 (asymmetry flagged in swarm90 bundle).
2. **D2/R4d t10 quotient certify cap900** — dispatch now
   (default ask), cap1800, hold, or refuse. Silence = no
   dispatch. EXIT:124 would price quotient dead at deg≥19.
   Note t9 cert=1 slightly improves the prior (full certify
   succeeded at deg-17 t9 in 1050s) but t10 quotient cliff
   evidence (t9 quotient EXIT:124 @900) stands — still cheap
   optionality, not an expected close.
3. **Pushes per-unit** — md-only fold first (STATUS headline is
   stale vs t9 cert=1; this sheet does not fold it), then
   sha-quoted bundles. Nothing pushed without approval for
   that push; silence = nothing pushed, GHA stalls at unpushed
   artefacts.
4. **R3 spend/submit** — held; needs explicit approval when
   reached. Cap raises generally (incl. any t12 certify revival,
   now priced infeasible) remain Jason's; caps frozen meanwhile.

Not Jason's (main-owned, listed so they are not mistaken for
decisions): land Tier C JSONs, apply pronic one-liner + rerun
topo, t9 bind light run, BDDF shard 0 accounting + witness
verification, STATUS/plan/README/OBLIGATIONS fold of cert=1,
bank 50854709033/50854757312/50857863325, identify 50853836543.

## Friction footer

- FOLD: H2 OPEN ~84% unconditional / ~55% LTS (judgement, band
  82–85/53–57), up from ~81/~55 at 09:11 solely on t9 cert=1
  (50854840015 EXIT:0, delta_class(t9)=0≤B=2, GRH off at t9,
  closes nothing) at the pre-registered +3 low end; LTS unmoved
  (no packaging artefact); t12 full certify priced infeasible
  (50854910017 EXIT:124, 0.00053% Phase 1) leaving BDDF/shard as
  the unproven B=2 path (shards 1–15 delta_paid=0, shard 0 +
  witness verification + 1677323 owed); Coleman promotions 0,
  Tier C 0/5 landed; t9 bind/cond2 still owed; ranked remainder
  = δ t12+ → Coleman template/replication → cond2 t15/t18/t16/
  t17 + t9 enlarged-Γ → assembly/pronic/φ → Branch B → R2 → R3
  held → LTS packaging (the 29-pt gap); Jason owes t15 ceiling,
  D2 cap900, per-unit pushes, R3.
- Trouble: the +3 was pre-registered in swarm92_critical2 before
  the artefact landed, which made this sheet mechanical — good.
  The risk now is the opposite: cert=1 euphoria re-pricing t12
  by analogy, when t12's own diag says the analogy fails by
  ~5 orders of magnitude. Also STATUS headline still quotes
  81/55 and pre-cert state; any reader folding from STATUS
  alone under-quotes by 3 and misses the t12 infeasibility.
- Rule: % moves only on pre-registered triggers or a named new
  gate artefact (RESULT+EXIT+sha); analogy from a landed cert
  to an unlanded field moves nothing. Main folds STATUS
  headline same turn as accepting this recalibration, or the
  next swarm re-derives it. No swarm94 % sheet unless a trigger
  above fires.
- Measure: next % sheet's trigger named in its first line
  (target: t8 promotion / t12 δ / cond2 landing; 0 sheets
  without one); keep/revise/prune after.
- Guessed: all % deltas and the band (judgement, labelled);
  nothing in run ids/RESULTs/labels — copied from sources above.
