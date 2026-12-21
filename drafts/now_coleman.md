# now_coleman — Coleman lane, execute now (swarm10 9/10)

Date: 2026-12-21. Scope ONLY this file. NO Lean/git/heavy CAS run by author.
Head at writing: `6034bfd`. Workflow `grep -c sage` = 0 (Sage kind unapplied).

## State, quoted whole

H2 OPEN, ~81% unconditional / ~55% LTS-submittable (judgement estimates,
unchanged). Leaf order: R1.H2.R1.H1 (Branch A, y≡0 mod 6) first, then
R1.H2.R1.H2 (Branch B), then R1.H2.R2, then R1.H2.R3 last (held; spend/submit
needs Jason approval). Nothing solved, nothing uploadable to Left to Solve.

Coleman: Stage-1 exports = 4 (C7/C13/C19/t8), promotions / true-annihilator
closures / Coleman-closed curves = 0. Stage-1 is necessary-not-sufficient:
it does not intersect the true annihilator. t8 finite layer
`drafts/h2_coleman_t8_finite.lean` sha `ba005bcd…` checked EXIT:0,
gate=alpha0-unit (`alpha0_hol_mod3=1`), c_e not needed, j0 unused.
t8 promotion step 3 is the blocker: MAIN_LABELS unfilled (2 label fixes +
11 main picks: L1/L3/S1a/S1b/S1c/shape pins/B1/B2/fused-field/build
mechanism); generator refuses fused emit until filled. Promotions=0.

Cond2 landed (verifier ok=1, Stage-1 not true-Ann, labels travel whole):
t5/t6/t8 (certify-backed/unconditional side) and C13/C19/t10/t11/t12/t14
(GRH-conditional). t10/t11/t12/t14 Coleman Stage-1 absent all four.
Remaining cond2: t15/t16/t17/t18; t9 blocked by cond1=0 defect
(kerSigmaDim=1, paircheck PASS genuine, enlarged-Γ repair owed).
t15 B diag EXIT:4 at N=6200 ceiling (precision exhaustion, loss 6306
censored; no rerun/higher N authorised — Jason decision priced:
structural-loss vs raise-ceiling vs defer/leapfrog; C1 moot until then).

Gate discipline: Branch B gate = primitive annihilator row α with
A(2)=Σ α_j 2^j ≢ 0 mod 3; Branch A P₀ gate = α₀-unit / c_e Newton polygon
on integral coefficients. j0 criterion BANNED (insufficient,
counterexample rows Hensel-verified). Every brief/export carries `gate=`
field. p=3 primary for 3∤t, p=5 multi-disk for 3∣t (one row gates all
disks, intersection dimension first); p=2 Exact-3 #C_t(F₂)=3 checked;
p=7 fallback/MW-sieve auxiliary only. Sage traps: Coleman via
`H.change_ring(Qp(p,prec))` only, scaled monic model u=4X, variable `'x'`,
basis length 2g, differential conversion pinned in scripts. One
long-lived process per (t,p,prec), cache (M,forms) pair.

GRH: δ_unit=0 everywhere measured; GRH removal turns on δ_class≤slack
alone, tightest slacks t9/t12 B=2. Slot V s=0 landings pay nothing toward
δ_class; never quote them as δ progress. Route A / immunity R3 / R1
literature / all R5 routes dead. R6 deferred. Caps frozen; no silent
cap/N extension.

## Now order (artefact gates, not sheets)

0. **Sage-on-GHA smoke.** Apply Sage workflow kind (micromamba sage=10.10
   pinned + cache, `sage -python` run case under inner timeout, export
   JSON into artefact), YAML gate, push R1.H2 + workflow-only R1.H1
   (dispatch requires default branch). Binding smoke: t8 re-export,
   inner cap900 frozen, job timeout = install headroom only.
   PASS = artefact slot.log EXIT:0 + RESULT + export JSON sha +
   kernel_dim=13 + alpha0_hol_pass_rows=1 + Sage 10.10 + head sha.
   Missing RESULT = failure (GP/Sage green ≠ pass). One fix per smoke;
   rollback after two toolchain failures. No production dispatch before
   smoke PASS.
1. **t8 promotion template.** Main fills MAIN_LABELS (2 fixes + 11 picks,
   verbatim, no invented text) → fused emit `--check` PASS → serialized
   Lean check (GHA parallel per-target; local serialized, balloon-gated)
   EXIT:0 → axioms scratch ⊆ {propext, Classical.choice, Quot.sound} →
   mutations binding → docs fold same turn (STATUS/plan/OBLIGATIONS/
   README/status sheet supersede-in-place). Ceiling until then:
   "both halves landed, promotion owed", promotions=0.
2. **Stage-1 exports, parallel on GHA after smoke:** t10 p=3 → t5/t6 p=5
   multi-disk → t12 p=5 → t14/t11 p=3. t6 zero-slack depUsed=1, p=5
   multi-disk, no export shortcut. Each slot: RESULT + export JSON
   sha256 + validator + mutation + log in artefact; gate= field stated;
   prec frozen (prec10); caps frozen. C7 calibration before replicating
   shape to Branch B.
3. **Promotions, true-Ann first.** C13/C19 promotions label-gated
   ([269] PT label, δ_class≤8, kerDimUpper=7 for C19; C13/C19
   GRH-conditional, certify timeouts stand) and behind Branch A leaf.
   No closure claim from either half alone.
4. **t15–t18 / t9 Coleman** gated on cond2 / enlarged-Γ respectively:
   t18 ungated first, t16/t17 isoUsed=2 discharge before halving,
   t15 behind Jason's EXIT:4 decision, t9 behind D1 + Coleman p=5
   annihilating log D0+log D1. Order t15 decision → t18 → t16 iso → t17.
5. **Assembly** `curve_A ≤19` only after δ_class and true-Ann; bridge
   OAI imports exclude GHA until OAI closure patch + smoke artefact
   (7× OAI EXIT:0); applied-unchecked ≠ discharged.

## Acceptance / do-not

- Acceptance parses artefact slot.log RESULT+EXIT, never run conclusion.
- Labels ride every number whole: GRH-conditional / Stage-1 /
  not-true-Ann / isoUsed / kerDimUpper / slack B. Fully-qualified leaf
  names only (R1.H1 ≠ R1.H2.R1.H1 ≠ R3.H1).
- Do not: dispatch production Coleman before smoke PASS; widen tolerance
  or raise N/caps in-slot; quote Stage-1 as closure; use j0 gate;
  hand-copy survivor tables into Lean; upload anything to Left to Solve
  before a leaf is genuinely proved (EXIT:0 + standard axioms + LTS
  lint + zero labelled debt), per Jason 2026-12-21 conditional instruction.
- Replacement work launched same turn as each landing; commit/push only
  within Jason's approval scope (continuing authorised H2/GHA queue).

## Friction footer

Trouble: Coleman lane prep:gate failure — design/impl/apply/gate/exec/run/
go sheets stacked (≥6) with zero smoke logs, zero promotions; expiry
clauses written but unenforced, lane re-staffed each swarm. Also venue
changed mid-plan (local balloon ~6.15 GiB → GHA parallel per-target)
while Sage/OAI target classes were uncovered by the new venue.
Rule (smallest fix): a lane whose next artefact is a gate log gets ONE
execute-trigger sheet, then is returned unstaffed until the gate artefact
(smoke slot.log / filled MAIN_LABELS diff / promotion EXIT:0 log) or a
dated STOP lands; freed slots move to leapfrog lanes same swarm. Every
heavy toolchain gets a workflow kind + smoke reproduction before
production; every dispatch card grep-verifies artefact-copy globs against
its acceptance bundle pre-dispatch.
Expected effect / measure: next swarm artefact kinds — target ≥1 Coleman
gate log, 0 new Coleman prep sheets; lanes staffed past expiry target 0.
Keep/revise/prune after next swarm by that measure.
