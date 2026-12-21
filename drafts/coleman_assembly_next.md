# Coleman true-annihilator assembly — next concrete step (swarm69 1/10)

Date: 2026-12-20. Scope: this file only. No Lean/git/CAS run by
author; nothing committed/pushed/submitted. Main owns sequencing:
Lean checks serialized, main only; one heavy CAS at a time.
Supersedes in place the 02:37 version of this sheet (pre-t12/t14
cond2). Detail sources: `coleman_trueann_v2.md` (ceilings, gates),
`coleman_promotion_template.md` (t8 shape), `coleman_true_ann_plan.md`
§3 (disk gates). Where a number disagrees with a landed RESULT/EXIT
log, the log wins.

**Counts: Stage-1 Coleman exports = 4 (C7, C13, C19, t8);
promotions / true-Ann assemblies = 0; curves closed by Coleman = 0;
H2 open.** cond2 prod PASS now also t12/t14 (GRH, benign-tolerance
loss wording) joining t5/t6/t8/t10/C13/C19, C7 vacuous — queue
membership only, no assembly part closed, no % bump.

## 1. The next concrete step: t8 promotion, P₀ gate first

Assembly per curve = (i) Stage-1 gate row + (ii) exact lift +
(iii) Stoll cond1/cond2 membership + (iv) shape/theory labels +
(v) Lean instantiation EXIT:0. No curve has all five. The single
next step is **closing (ii)+(iv)+(v) for t8** — cleanest instance
(unconditional, cond2 prod + verifier ok=1, row
`coleman_t8_p3_logD0_export_v2.json`, prec10/guard15 stable) and the
template every later promotion copies. Do not parallel-staff a
second promotion shape before t8 lands or exits as a logged shape
defect.

Ordered sub-steps, none consuming a later one:

1. **Re-pin + basis-factor/pivot audit.** Hash all consumed inputs
   at consumption (export JSON, cond2 q-export, bridge file — note
   the stale `dd0514a3…` bridge pin in `t8_promotion_exec.md` §1,
   superseded by `f2709ae3…`); drift = STOP. Audit `basis_factor`
   folded exactly once (weighted/inverse shadows precomputed, then
   code-lookup decides; a fourth residue = STOP, never fit).
2. **P₀ gate certification on the named row (§2)** — the gate is
   the assembly's load-bearing finite check; certify before lift
   transcription, since a gate defect reprices the row choice.
3. **Exact lift** α = ω₀ + c·ω₁₃, c := −L₀/L₁₃ over ℚ₃ via unit
   pivot, shadow c ≡ 19980 mod 3^10, α_hol = [1,0,…,0] exact.
   Shadow coefficient never quoted as exact without "mod 3^10
   shadow" attached.
4. **Theory labels** S1a/S1b/S1c (+ L1/L2/L3, B1/B2/C1/C2
   disposition), main-supplied text, OBLIGATIONS row each, cited in
   the fused field doc comment. No finite check discharges a label.
5. **Single-row fused cert** — no vacuous log fill, no two-row rank
   substitution, generator-transcribed (byte-identical regeneration,
   no hand-copied tables), minimal Mathlib imports.
6. **Serialized Lean check** (main, swarm quiesced, MemAvailable
   gate, `~/.elan/bin/lean` by exact path): EXIT:0 + standard
   axioms in scratch + pre-registered binding mutations. Docs
   (STATUS/plan/README/OBLIGATIONS/agents.md) same turn.

Exit criterion: t8 true-Ann-on-the-slice quotable with labels in the
same sentence, or a logged shape defect repricing all consumers
before any of them start.

## 2. P₀ gate: α₀-unit / c_e Newton polygon (binding everywhere)

Branch A, 3∤t, p=3, two-disk shape. The P₀-disk gate on a named
primitive integral row α is **exactly one of**:

- **α₀-unit:** α₀ a p-adic unit (t8: alpha0_hol_mod3=1). Preferred:
  finite, single-coefficient, survives transcription as a mod-p
  check.
- **c_e Newton polygon:** if α₀ is not a unit, finite
  Newton-polygon / unique-minimum check on integral coefficients
  c_e = (1/e)·Σ_{j<e} α_j·a_{e-1−j} with tail bound
  v_p(c_e) ≥ −v_p(e), exported with the polygon points and the
  unique-minimum index, so the check is re-runnable from the export
  alone.

**Never j0 sets.** The j0-only criterion is refuted (counterexample
rows at m=1); j0 patterns alone certify nothing, and any export or
brief quoting a j0 claim is stale on sight. Likewise: dimension
counting never yields a gate row (kernel_dim = 2g−1 D0-log ≠ Selmer
kerDim); gate is certified **on the named row**, re-verified after
exact lift, not inherited from Stage-1 pass counts.

Gate-failure routing, pre-registered per curve: α₀-unit row search
inside D0 kernel → c_e polygon row → subdisk refinement → backup
prime (new bridge cost) → Route B generator search for that curve
only on a logged Route-A failure. Precision EXIT:4 is not that
failure. No silent cap extension; expiry = record + reprice, longer
runs are Jason decisions.

Branch variants, same discipline: Branch B p=3 A(2)≠0 mod 3 on the
named row (A_full and A_hol both reported, stop on disagreement;
per-t residues not templated). Branch A 3∣t p=5 multi-disk: **one
row must gate all unknown disks simultaneously** — intersection
dimension of per-disk gate conditions inside the D0 kernel reported
*before* the named row; empty intersection routes to Route B or
backup prime (t15 p=11), never to a per-disk row set.

## 3. Queue after t8 (gated, in order)

1. **C7 calibration assembly** (Branch B template): cond2 vacuous
   `im_eq_pi2Gamma` (never "proved by halving"), Stage-1 row
   [1,0,…] A(2)=1, unconditional; owed GateCert3 shape/vanishes.
2. **Coleman exports for cond2-done curves**, one CAS slot at a
   time, schema `coleman_d0/v2`, validator `--strict` + eyeball
   pins (basis_factor shape, branch/slice/gate_disks are validator
   gaps) + sha256 same slot or it did not happen; cap 900s
   judgement: t10 p3 → t5 p5 → t6 p5 (exporter does not exist yet;
   validator + spec + schema decision pre-coding; depUsed=1, zero
   slack, ramified disk, no backup prime) → t12 p5 / t14 p3
   (promotable on landing; t14 exporter t=8-hardcoded, parametrise
   on t8 template). Main reprices this order when t8 lands.
3. **Branch B promotions C13 then C19**, label gates first: C13
   Q-verifier RESULT + [269] completeness + δ_class≤8; C19 iso-row
   trust gate, quote kerDimUpper=7 never bare 6. Do not flatten
   C7/C13/C19 strengths.
4. **Remaining membership + rows:** t15 (diag pricing only, stale
   N=7180/9000 must not launch) → t11 (prod only on main/Jason
   decision) → t16/t17 (iso gate before cond2; quote kerDimUpper)
   → t18 last (s=11, must not starve) → t4. t9 separate rescue:
   cond1=0 genuine, no Coleman slot until rescue exit known (target
   differs by exit). t19 reuses C19; t20/t21 wiring only; t22
   eliminated.
5. **GRH removal + bridge landing:** δ_class≤slack per GRH curve
   (δ_unit=0 done; tightest slacks t9/t12=2; certify timeouts on
   record, longer runs Jason's call); bridge `curve_A ≤19`, LTS/R3
   leaves H1–H4 kept; nothing submitted without Jason approval
   (14cc796 was that commit, not a licence).

## 4. Do-not list

- No "curve closed" / unqualified "true-Ann" / % bump from any
  single half (row, cond2, or finite Lean); Stage-1 ≠ true-Ann.
- No label dropped or imported across curves (GRH / iso / depUsed /
  [269] / norm-audit travel whole, same sentence as the claim).
- No vacuous fills, hand-edited JSON, hand-copied row tables; no
  second promotion shape before t8 lands.
- No Lean by swarm; no silent cap extension on EXIT:4/124.

## Friction footer

- Trouble: this sheet's previous version went stale within hours
  (t12/t14 cond2 landed; queue table still read "not ready"), and
  ≥5 Coleman sheets carry overlapping sequencing at different
  dates — re-staffing finished halves is the live risk.
  Rule: one live assembly sheet (this file), superseded in place;
  counts line + §3 updated same turn as any RESULT; older sheets
  get superseded-by pointers, not edits. Measure: zero duplicate
  slots staffed from stale sheets next cycle; prune/rewrite if the
  counts line drifts from the latest status sheet twice.
- Trouble: P₀ gate wording ("α₀-unit or c_e polygon, never j0")
  is repeated in every Coleman sheet yet j0 shorthand still
  surfaces in briefs, because the rule lives as prose, not as an
  export field. Rule: Coleman briefs/exports state gate type as a
  named field (`gate=alpha0_unit|c_e_polygon|A2_unit`, with value/
  polygon points) up front; a brief without the field is returned
  unstaffed. Measure: next three Coleman exports carry the field;
  zero j0 claims quoted.
- Guessed: nothing measured by author; all counts, caps, and label
  strings inherited from `coleman_trueann_v2.md` /
  `coleman_promotion_template.md` at writing and go stale on the
  next landing (t15 diag first).
