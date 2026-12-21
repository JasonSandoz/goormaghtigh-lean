# next_coleman — Coleman lane next artefact (swarm11 9/10)

Date: 2026-12-21. Scope ONLY this file. NO Lean/git/heavy CAS run by author.
Head at writing: `4c906cc`. Workflow `grep -c sage` = 0 (Sage kind still
unapplied, re-measured). Supersedes `now_coleman.md` as the live Coleman
sheet; its state/order carry over unchanged below.

## State, quoted whole

H2 OPEN, ~81% unconditional / ~55% LTS-submittable (judgement estimates,
unchanged). Leaf order: R1.H2.R1.H1 (Branch A, y≡0 mod 6) first, then
R1.H2.R1.H2 (Branch B), then R1.H2.R2, then R1.H2.R3 last (held;
spend/submit needs Jason approval). Nothing solved, nothing uploadable
to Left to Solve.

Coleman: Stage-1 exports = 4 (C7/C13/C19/t8); promotions /
true-annihilator closures / Coleman-closed curves = 0. Stage-1 is
necessary-not-sufficient (no true-annihilator intersection). t8 finite
layer `drafts/h2_coleman_t8_finite.lean` sha `ba005bcd…` EXIT:0,
gate=alpha0-unit (`alpha0_hol_mod3=1`), c_e not needed, j0 unused.
t8 promotion blocker = MAIN_LABELS unfilled (2 label fixes + 11 main
picks: L1/L3/S1a/S1b/S1c/shape pins/B1/B2/fused-field/build mechanism);
generator refuses fused emit until filled.

Cond2 landed (verifier ok=1, Stage-1 not true-Ann, labels whole):
t5/t6/t8 certify-backed, C13/C19/t10/t11/t12/t14 GRH-conditional.
t10/t11/t12/t14 Coleman Stage-1 absent all four. Remaining cond2
t15/t16/t17/t18; t9 cond1=0 defect (kerSigmaDim=1, paircheck PASS
genuine, enlarged-Γ owed). t15 B EXIT:4 at N=6200 ceiling (precision
exhaustion, loss 6306 censored; no rerun/higher N authorised, Jason
decision priced, C1 moot).

Gates: Branch B primitive row α, A(2)=Σ α_j 2^j ≢ 0 mod 3; Branch A P₀
α₀-unit / c_e Newton polygon on integral coefficients. j0 BANNED.
`gate=` field mandatory in every brief/export. p=3 primary 3∤t, p=5
multi-disk 3∣t (one row gates all disks, intersection dim first),
p=2 Exact-3 checked, p=7 auxiliary only. Sage traps: `H.change_ring
(Qp(p,prec))` only, scaled monic u=4X, variable `'x'`, basis 2g,
pinned differential conversion, one process per (t,p,prec) caching
(M,forms).

GRH: δ_unit=0 measured; removal turns on δ_class≤slack alone,
tightest t9/t12 B=2; Slot V s=0 pays nothing toward δ_class. Route A /
immunity R3 / R1 literature / R5 dead; R6 deferred. Caps frozen.

## Next order (artefact gates)

0. **Sage-on-GHA smoke (the next Coleman artefact).** Apply Sage kind
   (micromamba sage=10.10 pinned + cache, `sage -python` under inner
   timeout, export JSON into artefact), YAML gate, push R1.H2 +
   workflow-only R1.H1. Smoke: t8 re-export, inner cap900 frozen, job
   timeout = install headroom only. PASS = artefact slot.log EXIT:0 +
   RESULT + export JSON sha + kernel_dim=13 + alpha0_hol_pass_rows=1 +
   Sage 10.10 + head sha. Missing RESULT = failure. One fix per smoke;
   rollback after two toolchain failures; no production before PASS.
1. **t8 promotion template.** Main fills MAIN_LABELS verbatim → fused
   emit `--check` → Lean check EXIT:0 (GHA per-target parallel; local
   serialized/balloon-gated) → axioms ⊆ {propext, Classical.choice,
   Quot.sound} → mutations binding → docs fold same turn. Ceiling
   until then: "both halves landed, promotion owed", promotions=0.
2. **Stage-1 exports parallel after smoke:** t10 p=3 → t5/t6 p=5 →
   t12 p=5 → t14/t11 p=3 (t6 zero-slack depUsed=1, p=5 multi-disk).
   Each: RESULT + JSON sha256 + validator + mutation + log; gate=
   stated; prec10/caps frozen. C7 calibration before Branch B shape.
3. **Promotions true-Ann first;** C13/C19 label-gated ([269],
   δ_class≤8, C19 kerDimUpper=7, GRH-conditional, certify timeouts
   stand) behind Branch A leaf. No closure from either half alone.
4. **t15–t18/t9 Coleman** gated on cond2/enlarged-Γ: t18 first,
   t16/t17 isoUsed=2 discharge before halving, t15 behind Jason EXIT:4
   decision, t9 behind D1 + p=5 log D0+log D1.
5. **Assembly** `curve_A ≤19` only after δ_class + true-Ann; bridge
   OAI imports exclude GHA until OAI patch + smoke (7× OAI EXIT:0).

## Acceptance / do-not

- Parse artefact slot.log RESULT+EXIT, never run conclusion.
- Labels ride numbers whole (GRH/Stage-1/not-true-Ann/isoUsed/
  kerDimUpper/slack B); fully-qualified leaf names only
  (R1.H1 ≠ R1.H2.R1.H1 ≠ R3.H1).
- Do not: production Coleman before smoke PASS; widen tolerance or
  raise N/caps in-slot; quote Stage-1 as closure; j0 gate; hand-copy
  survivor tables into Lean; LTS upload before a leaf is genuinely
  proved (EXIT:0 + standard axioms + lint + zero labelled debt).
- Replacement work same turn as each landing; commit/push only within
  Jason's approval scope (authorised H2/GHA queue continuation).

## Friction footer

Trouble: this sheet itself breaches the expiry rule in `now_coleman.md`
— Coleman prep sheets keep stacking (design/impl/apply/gate/exec/run/
go/now/next) with zero smoke logs and zero promotions, because the
lane is re-staffed every swarm while its blockers are main-held
(Sage workflow apply, MAIN_LABELS picks). Sheets cannot discharge
either blocker.
Rule (smallest fix): Coleman lane is returned UNSTAFFED after this
sheet until a gate artefact lands (smoke slot.log, filled MAIN_LABELS
diff, or promotion EXIT:0 log) or a dated STOP is recorded in STATUS;
freed swarm slots go to leapfrog lanes (t18 diag, t16 iso, δ t12
build) in the same swarm. Main-held blockers get one execute-trigger,
never a sheet series.
Expected effect / measure: next swarm — target ≥1 Coleman gate log,
0 new Coleman prep sheets, lanes staffed past expiry = 0. Keep/revise/
prune by that measure.
