# Bridge finish — both branches + bridge file (2026-12-19, ~21:51 PST)

Single live sheet for finishing Branch A, Branch B, and the bridge/assembly
file. Supersedes the sequencing in `drafts/assembly_next.md`,
`drafts/lts_assembly_bridge.md`, `drafts/lts_gatecert_bridge.md`,
`drafts/coleman_true_ann_plan.md`, `drafts/cond2_vacuity_screen.md`, and
`drafts/grh_slack_next.md` where they disagree; those files remain the
detail references. No Lean check, git action, or heavy CAS was run for
this sheet.

## 0. Verified current state (grep, this turn)

- Bridge file is `h2_spectral_bridge_full.lean`. `BridgeInputs` still has
  the unpatched shape: `closed_small : ∀ s : RawSol, s.y ≤ 2000 → False`
  (undischargable as stated — 19 pronic bases survive at `t % 2520 = 1`),
  `closed_small_t`, `curve_A … 6 ≤ s.t → s.t ≤ 22`, `curve_B`,
  `curve_B_small`. Neither wiring patch is applied; dispatch still routes
  `y ≤ 2000 → closed_small`, `t ≤ 5 → closed_small_t`, Branch A
  `→ curve_A` at `t ≤ 22`.
- All Selmer matrices computed, σ full rank, cond1=1 everywhere:
  Branch B C7 kerDim 1 (unconditional, `bnfcertify=1`), C13 kerDim 2,
  C19 kerDim 6; Branch A t6=3, t8=3, t9=4 (clgp order 2), t10=2, t11=4,
  t12=7, t14=6, t15=5, t16=3, t17=5, t18=11. All under Exact-3
  threshold `t−3` (t6 zero-slack). t19 reuses C19. t20/21 closed modulo
  wiring (checked height bounds `y<1.8×10^6` / `y<12800` + finite
  certificate EXIT:0); t22 eliminated.
- Unconditional fields: C7, t6, t8 (`bnfcertify=1`). t9–t12 full certify
  EXIT:124 at 900s; C13 full and quotient EXIT:124 at 3600s. Everything
  else GRH-conditional via `bnf` ambient only.
- Iso-completion rows (algebraic B2a, never witnesses): C19 (1), t16 (2),
  t17 (2), all at v=2. Dropping them: kerDimUpper 7/5/7 vs thresholds
  16/13/14 — not critical-path; quote kerDimUpper, staff replacement
  only for a named exactness consumer.
- Stoll cond2: vacuous only at C7 (`im_eq_pi2Gamma`, s=1, rank σ=1).
  All 13 other curves need the halving/q-set computation; C13 and t10
  (s=2) are the first real gates, t18 (s=11) last.
- Coleman: Branch B Stage-1 gate rows pass (`[1,0,…,0]`, A(2)=1) —
  necessary-not-sufficient until true-Ann intersection. P₀ gate corrected
  to α₀-unit / `c_e` Newton polygon; j0 sets are insufficient (explicit
  counterexample rows). GateCert3 extraction exists
  (`drafts/gatecert3_lean_ready.md`) but is unchecked; `shape`/`vanishes`
  remain labelled theory fields.
- Committed/pushed at Jason's instruction: 14cc796 on
  `Goormaghtigh.goormaghtigh_conjecture.R1.H2`. Further commits only on
  Jason approval.

## 1. What "finished" means, per piece

1. **Branch B finished** = C7/C13/C19 each: Selmer JSON + verifier PASS
   (C7 done; C13/C19 owed, C13 needs rerun ~442s precedent since its
   exporter had no JSON writer), cond2 evidence (C7 vacuous done; C13
   halving gate; C19 halving + iso-row disposition), Coleman true-Ann
   row gating the endgame disk, GRH label either removed (δ ≤ slack
   accounting) or carried explicitly in the field statement.
2. **Branch A finished** = same per t ∈ {6,8,9,10,11,12,14,15,16,17,18}
   (t19 via C19, t20/21/22 already closed modulo wiring): JSON+verifier,
   cond2 halving in s-order (t10 → t6/t8/t16 → t9/t11 → t15/t17 →
   t14 → t12 → t18), Coleman data at the right prime (3∤t: p=3
   corrected α₀/c_e gate; 3∣t: p=5 multi-disk, one row gates all unknown
   disks, intersection dimension reported before named row), GRH
   disposition per field.
3. **Bridge file finished** = `BridgeInputs` restated so every field is
   either discharged in-file or is the smallest honest open leaf:
   `closed_small` → `closed_small_assembly` + labelled `pronic_large_t`;
   `curve_A` shrunk to `t ≤ 19` (never ≤21 — t20/21 are proved slices,
   not hypothesis) with t20/21 height+finite and t22 glue dispatched
   in-file; `curve_B`/`curve_B_small` bounds aligned to the proved tail;
   one dispatch edit; axioms scratch check (standard axioms only, no `#`
   in file); docs updated same turn as EXIT:0, not before.
4. **LTS bridge finished** = R3 leaves H1–H4 kept exactly as stated
   (shrink rejected, recorded), imports minimised 16→10, header/credits
   replaced (Gemini Neon High; spectral additionally OpenAI/Tariolle),
   v4.34.1 → v4.33.1 submission-pin check, byte-level lint (no
   `sorry/admit/axiom/native_decide/macro/syntax/elab/attribute/#`/
   double-quote), Jason approval before spending the last R3 slot.

## 2. Landing order (serialized Lean, one heavy CAS at a time)

1. **GateCert3 extraction check** (smallest Lean item, plan in
   `drafts/gatecert3_check_plan.md`): verbatim extraction, two minimal
   imports, `./h2_check.sh`, axioms scratch. EXIT:0 proves finite
   gate/assembly/root/margin only — write exactly that in STATUS.
2. **C13 JSON rerun + verifier** (serialized CAS slot, timeout 1800,
   RESULT tokens must match fast3 exactly; drift = stop/diagnose).
   Unblocks C13 cond2 (testCoeffs/testLabels must match the export).
3. **Cond2 halving**: C7 validation-only run → C13 gate → t10 → rest in
   s-order. Per curve first: JSON emitted, Branch A disk X pinned
   explicitly (Branch B `y≡4 mod 8` does not transfer; `y≡0 mod 12`
   meets both mod-8 classes), `J(Q₂)[2]=0` Newton cert, calibration
   asserts. Inclusion failure → Route B generator search for that curve
   only, parity recomputed from actual kerDim.
4. **Coleman production**, gated on cond2 per curve: Branch B true-Ann
   intersection first (C7 calibration), Branch A order t8 p3 validator →
   t6 p5 validator → t12 → t10/t11 → t15/t9 → t14/t16/t17 → t18 last.
   Export contract: model/coordinate order/basis/prec pinned, JSON +
   verifier, A_full and A_hol both reported, stop on disagreement.
5. **GRH disposition**: read t9 quotient log first; one `MODE=diag`
   diagnostic at t9 (smallest expired field) before any longer/larger
   certify run; δ (class half + unit 2-part) vs slack accounting per
   field — slack alone is not progress. Longer certify runs are a Jason
   machine-commitment decision, ordered t10 → t11 → t9/t12. Fields that
   stay conditional carry the label in the statement/leaf.
6. **Pronic queue** (parallel-safe prep, gated Lean): hensel rename →
   general-k bridge check → BHV `Q ≠ 0` repair (BHV as quantified is
   false, Q=0 counterexample; never cite unrepaired) → u-order abstract
   lemma → one-split ClassEq format gate → bulk 44 certs → 4 collapse
   survivors → assembly wiring with even-t routing check.
7. **Small-t**: t4/t5 fast-template exporters (zero-slack gates ker1/ker2;
   ker ≥ threshold kills Exact-3, not the curve), t3 G1 probe + certify
   then p13 Coleman calibration.
8. **Bridge wiring landing** (single merged edit, after 1–7 data exists
   or fields are honestly labelled): olean pre-build → glue lemmas with
   pinned input forms (one canonical `pronic19`, named equation forms,
   repunit defeq) → field patch (`curve_A ≤ 19`,
   `closed_small_assembly` + `pronic_large_t`) → one dispatch edit
   (t≤19 / 20 / 21 / 22) → serialized check EXIT:0 → axioms scratch →
   STATUS/plan/README/OBLIGATIONS same turn.
9. **LTS packaging**: freeze leaf shapes → C7 first-closed-curve
   calibration measurement → H4 decide-compression timing gate (naive
   7,766 lines / 1,411 decides is ~6× ceiling; decide single-file vs
   reduction before R3 submission) → R3 finish pass behind Jason
   approval. Spectral stays a labelled leaf (OAI imports forbidden in
   submission); do not inline hg_full.

## 3. Acceptance criteria (every step)

- CAS: RESULT line + JSON + verifier PASS in the same slot; missing
  RESULT = failure (GP can exit 0 on syntax error); tool/version/
  parameters/GRH flag recorded; norm test sets span Q_v*/squares per
  place (programmatic least-nonsquare assert, never hand-copied —
  t15/t18 norm-test flag is the cautionary case); cubic nonsquare family
  from the start at residue degree f≥6; norm-image Gram at v=2, never
  `nfhilbert` at e≥13.
- Lean: serialized, main agent only, quiesce swarm first; import only
  needed Mathlib modules, never wholesale; copy adapted imports verbatim
  to first green, then minimise; generated tables recomputed/asserted by
  the generator, never hand-copied survivor lists.
- Claims: every Ann/cond2/GRH claim states route + row + gate +
  provenance together; Stage-1 rows ≠ closure; kerDimUpper + slack
  quoted wherever isoUsed>0; δ-bound status and route quoted with every
  slack number; quotient-certify = class half only, never "certified".
- Docs: one live status sheet, superseded in place; STATUS updated same
  turn as any RESULT/EXIT:0; stale headers corrected at landing, not
  stacked as new sheets.

## 4. Do-not-write / do-not-do list

- Do not write "H2 closed", "Branch A/B finished", or "unconditional"
  for any curve until its §1 items are all met with EXIT:0 / verifier
  PASS evidence; current honest estimate ~68% unconditional repo proof,
  ~38% LTS-submittable (judgement).
- Do not restate `curve_A` to t≤21, do not shrink R3 leaves, do not
  spend the R3 slot without Jason approval.
- Do not cite BHV unrepaired, the false `(2,90)` point on C7, frontier
  "863/970", or brief kerDims superseded by computed kerDims.
- Do not rerun C13 certify (either route) or extend any expired certify
  cap silently; diagnostic first, Jason decision for longer runs.
- Do not commit/push/submit beyond 14cc796 without Jason approval.
- Do not staff: point-beta widening, MW sieve against the C7 survivor
  class, p=7 as primary, Magma routes (no licence), Pham/D12 transfer.

## Friction footer

- Friction: bridge state was scattered across ≥6 sheets at different
  Selmer/GRH states (assembly, LTS ×3, cond2, Coleman, GRH), each
  partially superseding the others — re-staffing finished work and
  double-applying patches are the live risks, and `BridgeInputs` in the
  file still shows the pre-wiring shape while prose sheets describe it
  as patched.
- Rule (smallest fix): one live finish sheet per assembly surface,
  superseded in place with a dated line; §0 is always grep-verified
  file state (structure fields + dispatch), never copied from memory or
  an older sheet; sequencing is decided once in that sheet and other
  notes become detail references.
- Expected effect: next swarm briefs cite this sheet's §2 order and §3
  acceptance verbatim; measure by zero re-staffed finished items and
  zero patch double-applies in the next two swarms; keep/revise/prune
  at the next RESULT-line change.
