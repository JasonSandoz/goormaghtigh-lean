# Next: t8 promotion apply (R1.H2.R1.H1 Branch A)

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS run.
H2 OPEN. Ceiling quotable whole: **both halves landed, promotion owed**
— not true-Ann, not "t8 closed", promotions/Coleman-closed = 0.

## Landed, verified this slot

- Finite layer `drafts/h2_coleman_t8_finite.lean`
  sha256 `ba005bcd598581aa…ce23a78` (recomputed), check
  `drafts/check_20261220_t8_finite.log` EXIT:0.
- cond2 prod N=1280/1290, verifier
  `RESULT stoll_q_verifier t=8 s=3 rankSigma=3 cond2=1 ok=1`;
  halving RESULT cond2=1 tag=q_computed depth=4 |Y|=4
  constancy=mod4 calib=1 GRH=unknown (driver label; t8 field
  itself bnfcertify=1 unconditional — quote both, never upgrade
  the driver label silently) isoUsed=0.
- Stage-1 export `drafts/coleman_t8_p3_logD0_export_v2.json`;
  gate= alpha0-unit disjunct (`alpha0_hol_mod3=1`), c_e polygon
  not needed, j0 never used. One row gates both P0 disks.
- Generator `drafts/gen_t8_promotion.py`
  sha256 `5acbd8f167f03a34…710117b` (recomputed); fused emit
  refuses while any MAIN_LABELS entry is None (by design).

## Apply order (main-owned; swarm fills no label)

1. Main supplies label text verbatim: L1 (row = scaled log D0,
   Coleman D0 = Stoll Γ generator), L3 (pairing = plain dot in
   ω-coordinates), S1a (σ identification, ambient exhaustive,
   unconditional at t8, isoUsed=0), S1b (halving completeness;
   Q-verifier does not prove it), S1c (Stoll Thm 2.1 exact form
   + saturation ⇒ F_α(P)=0), shape pins, B1/B2 disposition,
   fused-field name/statement, build mechanism (importable
   module vs standalone copy). Pick-surface:
   `drafts/coleman_t8_gen_labels_patch.md` +
   `drafts/coleman_t8_labels_fill.md`. Unstatable label = STOP
   at this gate; invent nothing. OBLIGATIONS row per label at
   structure creation.
2. Fill MAIN_LABELS/MAIN_DECISIONS in `gen_t8_promotion.py`
   (only edit), run fused emit (no `--finite-only`), refuse
   asserts before write, `--check` byte-identical. No
   sorry/admit/axiom/native_decide/#-commands; minimal Mathlib
   imports only. Forbidden: vacuous log fill, two-row rank
   substitution, hand-edited JSON, hand-copied tables.
3. Check B: serialized Lean, main only — venue GitHub
   heavy-slot (parallel per-target) or local under gate;
   log + sha + EXIT recorded. Then axioms scratch
   (⊆ propext/Classical.choice/Quot.sound), mutations binding.
4. Docs same turn: STATUS/plan/README/OBLIGATIONS/status sheet;
   counts promotions 0→1 only on full bundle PASS.
5. Template then transfers: t6 Stage-1 export (p5, intersection
   dimension first) → t6 promotion → curve_A ≤19 wiring.

## Acceptance

Bundle = fused file sha + `--check` PASS + Check B EXIT:0 log +
axioms scratch + mutations + docs fold, labels quoted whole.
Any single half alone (cond2, Stage-1, finite layer) is not
closure and must not be quoted as such.

## Friction footer

- Trouble: t8 sheets stack (exec/queue/labels/promotion_exact/
  this sheet) while step 3 waits on main picks. Rule: this sheet
  is the live apply card; supersede in place, next artefact must
  be the filled MAIN_LABELS diff or a dated STOP naming the
  unstatable label — not another design sheet.
- Trouble: GRH=unknown driver label vs bnfcertify=1 field.
  Rule: quote both labels in the same line every time.
