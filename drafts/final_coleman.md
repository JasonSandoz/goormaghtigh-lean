# Final Coleman queue — R1.H2.R1.H1 (Branch A first)

Head at writing: `c35d450`. Scope: this file only. No Lean/git/heavy CAS run by author.

## State, quoted whole

H2 OPEN, ~81% unconditional / ~55% LTS-submittable (judgement estimates, unchanged).
First leaf R1.H2.R1.H1 (Branch A, y≡0 mod 6); Branch B leaf, R2, R3 after it; R3 held.
Nothing solved, nothing uploadable to Left to Solve.

Coleman: Stage-1 exports = 4 (C7/C13/C19/t8); promotions = 0; true-annihilator
assembly = 0; Coleman-closed curves = 0. Stage-1 is necessary-not-sufficient:
kernel of log D0 only, pending intersection with the true annihilator.
t8 finite layer checked EXIT:0, gate=alpha0-unit (`alpha0_hol_mod3=1`), c_e not
needed, j0 unused. t8 promotion blocked on MAIN_LABELS: 2 label fixes + 11 main
picks (L1/L3/S1a/S1b/S1c/shape/B1/B2/fused-field/build); generator refuses fused
emit until filled. Cond2 landed t5/t6/t8 (certify-backed) and C13/C19/t10/t11/
t12/t14 (GRH-conditional, Stage-1); t10/t11/t12/t14 Coleman Stage-1 absent.
t15 B diag EXIT:4 at N=6200 ceiling (precision exhaustion, loss 6306 censored,
no rerun/higher N authorised, Jason decision priced); t9 cond1=0 genuine
(paircheck PASS), enlarged-Γ repair owed; t16/t17 isoUsed=2, t18 ungated.
δ_class unbounded, tightest slack B=2 (t9/t12); δ_unit=0. GRH labels travel whole.
Workflow `sage` grep = 0 at writing: Sage-on-GHA patch unapplied, no smoke artefact.
Local heavy venue balloon-blocked; GitHub Actions parallel per-target is the venue.

Gate discipline (binding): `gate=` field in every brief/export; Branch A P0 gate is
α₀-unit / c_e Newton polygon on integral coefficients, never α_j patterns alone;
j0 criterion insufficient and banned as a gate; Branch B gate is primitive
annihilator row α with A(2)=Σ α_j 2^j ≢ 0 mod 3. Model/coordinate order,
known-points pointer, exact tail factor per disk, subgroup+index status, endpoint
ramification, centre/parameter/row normalisation, polynomial symbols pinned in
every brief. Sage traps: Coleman via `H.change_ring(Qp(p,prec))` only, scaled
monic model, variable 'x', basis length 2g. p=3 primary for 3∤t, p=5 multi-disk
for 3∣t (one row gates all disks, intersection dimension first); p=7 fallback only.
Known points exactly (0,0),(0,-1),∞ for t=3..21 by search+analytic argument;
completeness is the closure target, not claimed. (2,90) is not on C7.

## Order (artefact gates, caps frozen)

0. Sage-on-GHA smoke: apply workflow patch (micromamba sage=10.10 + cache, `sage`
   kind), t8 re-export inner cap900 must reproduce kernel_dim=13,
   alpha0_hol_pass_rows=1, Sage 10.10, RESULT + export JSON in artefact.
   One fix per smoke; rollback after two toolchain failures. No production
   Coleman dispatch before smoke PASS.
1. t8 promotion template: main fills MAIN_LABELS (2 fixes + 11 picks) → fused
   emit `--check` → serialized/GHA Check B EXIT:0 → axioms ⊆ {propext,
   Classical.choice, Quot.sound} + mutations binding → docs fold same turn.
   This is the template every later promotion copies.
2. Stage-1 exports, parallel per-target on GHA after smoke: t10 p3 → t5/t6 p5
   (t6 zero-slack, depUsed=1, multi-disk) → t12 p5 → t14/t11 p3. Acceptance per
   slot: RESULT + export JSON sha256 + validator + mutation + slot.log EXIT:0;
   missing RESULT = failure even at EXIT:0. Precisions frozen per card.
3. Promotions, true-Ann first, template order; C13/C19 label-gated ([269],
   δ_class≤8, kerDimUpper=7) and behind Branch A leaf closure. C7 calibration
   (s=1 vacuity pass, bnfcertify=1) before replicating shape.
4. t15–t18/t9 Coleman gated on cond2/enlarged-Γ outcomes; t4 last.
5. Assembly `curve_A ≤19` only after δ_class≤slack and true-Ann promotions;
   theory fields B1/B2/C1/C2 discharged or explicitly leaf-labelled, never
   transcription-filled. Spectral stays a labelled leaf.

## Ceiling / do-not

Stage-1 PASS closes no curve and no leaf; no LTS upload from Coleman alone.
Do not: widen caps/precisions in-slot, quote s=0 or Stage-1 as δ/closure
progress, use j0 gates, staff Branch B/R2/R3 before Branch A leaf, or write
another Coleman prep sheet — next Coleman artefact must be the smoke slot.log,
the filled MAIN_LABELS diff, or a dated STOP.

## Friction footer

Trouble: Coleman lane prep:gate failure — many sheets, zero smoke/promotion gate
logs; venue (Sage on runner) discovered late; MAIN_LABELS main-held while sheets
stacked. Rule: one execute-or-STOP trigger per lane, then unstaffed until a gate
log lands; every heavy toolchain gets a workflow kind + smoke reproduction before
production; acceptance lines live in uploaded artefact files, glob grep-verified
pre-dispatch; fully-qualified leaf names only (R1.H1 ≠ R1.H2.R1.H1 ≠ R3.H1).
Apply in next briefs; measure next swarm by artefact kind (≥1 gate log, 0 new
Coleman prep sheets); keep/revise/prune by that count.
