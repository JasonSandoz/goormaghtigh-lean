# swarm92 10/10 — critical path update, R4c cert unknown

Date: 2026-12-21 ~09:36 PST. Scope ONLY this file.
NO Lean/git/heavy/dispatch by author. Sources: `drafts/swarm83_critical_path.md`,
`drafts/swarm84_r4b_result.md`, `drafts/swarm90_jason_bundle.md`,
`drafts/delta_shard_aggregate.md`. Parallel swarm92 sheets were stubs at
writing; no result beyond the sources above is claimed here.

## Headline — HOLD until R4c artefact lands

H2 OPEN. **~81% unconditional / ~55% LTS-submittable — HOLD**
(judgement estimates, not measurements; denominators: complete
unconditional proof in-repo / LTS-submittable form). Nothing solved,
nothing uploadable. Leaf order: R1.H2.R1.H1 (Branch A) → R1.H2.R1.H2
(Branch B) → R1.H2.R2 → R1.H2.R3 last/held (Jason approval to
spend/submit). Caps frozen; acceptance = artefact `slot.log`
RESULT+EXIT+head sha, never run colour.

**R4c = D1** (naming per swarm90; older "R4c/e = 3600–7200s t9 / C13
rerun" retired, neither authorised): t9 `bnfcertify` diag cap1800,
run 50854840015 @`6076f52e`, dispatched after Jason 09:11 PST
"Ok so do it" as read by main. **Cert unknown at writing** — no
RESULT quoted in any source read here. Identity ≠ outcome.

What changed since swarm83, and why % does not move yet:

- t9 Phase-1 shard union COMPLETE: 16/16 shards EXIT:0, ranges
  partition [2,47,685,028], tested=2,870,111, bad=0,
  `phase1_shards_complete=1 phase2_owed=1 delta_paid=0`
  (`delta_shard_aggregate.md`). This is **not** cert=1: Phase 2
  (units/relations) still owed, t9 stays GRH-conditional, B=2 open.
  Operational/identification gain only — same class as swarm83's
  venue gain, already priced in the 81. No % move.
- Everything else on the swarm83 path is uncrossed in sources read:
  Coleman promotions=0 (t8 template unproven), cond2 t15 EXIT:4 at
  N=6200 ceiling (Jason decision owed), t9 cond1=0 defect genuine
  (enlarged-Γ + Coleman p=5 owed regardless of R4c), δ_class
  unbounded at every other curve, routes A/immunity-R3/R1/R5 dead,
  R6 deferred, Slot V s=0 pays nothing toward δ_class.

## Critical path (dependency order; Branch A first)

0. **R4c artefact** (below) — prices/pays t9 δ only. In parallel,
   other in-flight gates (assembly-kill rerun, φ t10 Lean check,
   Sage-on-GHA smoke) unlock/price only; none closes anything.
1. **Coleman template — first true-annihilator.** Sage smoke (t8
   re-export) → main fills t8 MAIN_LABELS verbatim → fused emit
   `--check` → serialized Lean EXIT:0 → axioms + binding mutations.
   Gate = α₀-unit/c_e Newton polygon; j0 banned. Until then
   promotions/true-Ann = 0, Stage-1 exports = 4 (C7/C13/C19/t8).
2. **Coleman replication** per curve on t8 template (t10 p=3,
   t5/t6 p=5 multi-disk, t12 p=5, t14/t11 p=3 Stage-1 exports
   absent at swarm83). Cond2 landed (verifier ok=1, Stage-1 not
   true-Ann): t5/t6/t8 certify-backed; C13/C19/t10/t11/t12/t14
   GRH-conditional.
3. **Remaining cond2 / defects.** t15 structural-vs-ceiling-vs-defer
   (Jason decision, default defer+structural); t18 leapfrog diag;
   t16/t17 isoUsed=2 discharge; t9 enlarged-Γ repair (cond1=0,
   kerSigmaDim=1 — untouched by any R4c branch).
4. **δ_class ≤ slack — GRH removal.** δ_unit=0 measured; tightest
   slacks t9/t12 B=2. Live: R4 certify line (R4c now; R4d = D2 t10
   quotient cap900 ask, Jason's word required) + shard Phase-1
   form (complete at t9, Phase 2 owed, equivalence gate owed
   before production trust at other t). No live route guarantees
   the bound at t12 or beyond.
5. **Assembly + small pieces** (fields, pronic, small-t t3, φ fold)
   — `curve_A ≤19` only after δ_class + true-Ann.
6. **Branch B → R2 → R3 held.** Branch A closing ≠ H2 closing.
7. **LTS packaging per leaf** — the 81→55 gap; moves only on
   packaging evidence, not CAS landings.

Hardest, unchanged: (1) δ_class≤slack at B=2, unbounded, structural
routes dead; (2) Coleman true-Ann at scale, template unproven,
~10 curves to replicate; (3) cond2 precision wall t15/t18.

## R4c conditional branches (pre-registered; apply mechanically)

Acceptance bundle first: artefact `slot.log` with exactly one EXIT
line + verbatim `RESULT t9_certify mode=diag cert=...` + head sha.
Anything less is branch D, whatever the run colour says.

**A. EXIT:0 + cert=1.** t9 δ_class=δ_unit=0 (B=2 paid, GRH removed
at t9 only; main folds label same turn, GRH-labelled until fold).
cond1=0 defect, Coleman, cond2, every other curve untouched; t9
does not close, Branch A does not close. Shard union becomes
redundant at t9 (Phase-1 form validated as fallback for t12).
Next critical step unchanged: Coleman t8 template; δ line moves to
t12 (B=2) — shard Phase-1 + Phase-2 design, or R4d-style certify,
Jason-priced. **% trigger: +3 unconditional → ~84%** (swarm83
pre-registered +3–5 for a B=2 δ bound; take low end — one curve
paid, replication to t12+ unproven, cond1 defect still blocks t9
halving). **LTS +0–1 → ~55–56%** (only if fold produces a
packaging artefact; CAS landing alone moves LTS by 0).

**B. EXIT:124 (expiry, no RESULT, cert unmeasured — never quote
cert=0).** t9 stays GRH-conditional; expiry is the finding. Sub-branch
on phase reached in slot.log:
- B1 Phase-1-dominant (passing-p fraction <~90%): single-slot
  certify priced dead at t9 cap1800; shard union (already complete,
  bad=0) becomes the Phase-1 record and **Phase-2-only slot design
  is the next δ artefact** — do not re-dispatch shards, do not
  raise cap without Jason naming cap3600. **% trigger: −1 → ~80%**
  (route narrows to unbuilt Phase-2 form; shard completion offsets
  part of swarm83's pre-registered −3–4, which assumed R4b-124
  *and* t15 structural failure together — t15 half not yet failed).
- B2 Phase-2-dominant (Phase 1 passed in-slot, killed in
  units/relations): shard union does not help and must not be
  dispatched as substitute at other t; δ route needs Phase-2
  pricing/understanding before any cap ask. **% trigger: −2 → ~79%**
  (the unmeasured tail is now measured as the wall; B=2 bound has
  no priced route at t9, t12 inference worsens).

**C. EXIT:0 + cert=0.** STOP t9 δ line; re-derive (computed
clgp=2/fu=8 wrong or script/field mismatch — asserts passed at R4b,
so this impeaches more than t9: every GRH-conditional label resting
on the same bnfinit pipeline needs audit before further δ spend).
No cap raise, no shard dispatch as workaround. **% trigger:
−4 to −6 → ~75–77%**, LTS −2 → ~53%, pending audit outcome;
re-base only after re-derivation lands.

**D. Anything else** (EXIT:0 missing RESULT, missing/duplicate EXIT,
head-sha mismatch, artefact absent): no reading, no label moves,
no % move; main re-fetches artefact or declares run void. A void
run is not branch B and prices nothing.

## % triggers beyond R4c (pre-registered, cumulative with above)

Up: t8 Coleman promotion EXIT:0 + axioms clean +2–3 (template
proven); δ bound at t12 (second B=2) +2–3 on top of branch A;
cond2 t18/t16/t17 landed +1–2 each; Branch A leaf EXIT:0 →
re-base on remaining leaves, stop quoting 81-denominator.
Down: t15 structural route fails −2 (with B1/B2, reaches swarm83's
−3–4); Sage smoke double-failure/rollback −2; φ SIGTERM repeat on
new shape −1; R4d EXIT:124 with Phase-1 fraction ≤50% −1
(quotient certify dead at deg≥19, priced in swarm90).
LTS % moves only on packaging evidence (axioms-clean single-file
leaf in CI budget, token lint, zero labelled debt), never on
CAS/δ landings alone. Sensitivity band until a branch lands:
~79–82 / ~53–56, point ~81/~55.

## FOLD: H2 open ~81%/~55% HOLD while R4c (t9 cap1800, run 50854840015) cert unknown; t9 shard Phase-1 union complete (16/16, bad=0) but phase2_owed=1/delta_paid=0, t9 GRH-conditional B=2, cond1=0 defect untouched; critical path = R4c artefact → Coleman t8 template (promotions=0) → replication → cond2 t15(Jason)/t18/t16/t17 + t9 enlarged-Γ → δ_class≤slack B=2 (hardest) → assembly → Branch B → R2 → R3 held → LTS; branches pre-registered: cert=1 ⇒ t9 δ=0, ~84%/~55–56%; EXIT:124 Phase-1 ⇒ Phase-2 slot design next, ~80%; EXIT:124 Phase-2 ⇒ ~79%, shards no substitute; cert=0 ⇒ STOP+re-derive/audit pipeline, ~75–77%; malformed artefact ⇒ no reading, no move.

## Friction footer
- Trouble: swarm83 rule said "no further critical-path/% sheet
  until a step-0/1 gate log lands" — this sheet is that sheet,
  justified only because R4c is in flight and branches/% triggers
  must be pre-registered *before* the artefact lands, else the
  fold will price the outcome post hoc. Shard-union completion
  also postdates swarm83 and needed folding into the path.
- Rule: this sheet expires on R4c artefact landing; main applies
  the branch mechanically and folds STATUS/plan/README/OBLIGATIONS
  same turn. No swarm93 critical-path sheet unless a *new* gate
  (t8 promotion, t12 δ, t15 structural) is in flight with
  unregistered branches. % quoted only with denominators +
  "judgement" + branch/trigger named.
- Measure: next δ artefact kind (target: R4c slot.log fold or
  Phase-2 design, 0 new status sheets); keep/revise/prune after.
- Guessed: nothing in run ids/rates/labels (copied from sources
  above); % deltas are judgement triggers, labelled as such;
  R4c outcome explicitly unknown — no branch claimed.
