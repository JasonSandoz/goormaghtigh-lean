# Coleman finish queue (H2 1/10, 2026-12-21)

Scope: this file only. No Lean/git/heavy CAS run by author.
Sources: `coleman_assembly_next.md`, `coleman_trueann_v2.md`,
`status_2217.md` (2026-12-20 09:21 PST title). Landed RESULT/EXIT
logs win over this sheet. H2 open; nothing here closes a curve.

## State

- Stage-1 Coleman D0 exports on disk: **4** (C7, C13, C19, t8).
- Promotions / true-Ann assemblies: **0**. Curves closed by
  Coleman: **0**.
- cond2 prod PASS: t5/t6/t8 (unconditional), C13/C19/t10/t11/t12/t14
  (GRH-conditional); C7/t4 vacuous `im_eq_pi2Gamma`. cond2 open:
  t15/t16/t17/t18; t9 cond1=0 genuine (separate rescue).
- Assembly per curve = (i) Stage-1 gate row + (ii) exact lift +
  (iii) Stoll cond1/cond2 membership + (iv) shape/theory labels
  (S1a/S1b/S1c, B1/B2/C1/C2 disposition) + (v) Lean instantiation
  EXIT:0 with standard axioms + binding mutations. No curve has
  all five; no single half (row, cond2, finite Lean) is quotable
  as closure, and Stage-1 ≠ true-Ann.

## Gate discipline (binding, every curve)

- Branch A 3∤t, p=3: named primitive integral row passes exactly
  one of **α₀-unit** (preferred; t8 alpha0_hol_mod3=1) or
  **c_e Newton polygon** (unique-minimum on integral
  c_e=(1/e)Σ_{j<e}α_j·a_{e−1−j}, tail v_p(c_e)≥−v_p(e), polygon
  points exported). **Never j0 sets** — refuted at m=1.
- Branch B p=3: A(2)≠0 mod 3 on named row; A_full and A_hol both
  reported, stop on disagreement; per-t residues not templated.
- Branch A 3∣t, p=5 multi-disk: one row gates **all** unknown
  disks; report gate-intersection dimension inside D0 kernel
  before naming a row. Empty intersection → Route B / backup
  prime (t15 p=11), never per-disk rows.
- Dimension counting never yields a gate row (kernel_dim=2g−1
  D0-log ≠ Selmer kerDim). Gate re-verified on the row after
  exact lift, not inherited from Stage-1 pass counts.
- Every brief/export carries `gate=alpha0_unit|c_e_polygon|A2_unit`
  with value/polygon points up front; no field = returned
  unstaffed. Labels (GRH / isoUsed / depUsed / C13 [269] /
  norm-audit) travel whole, same sentence as any claim.

## Finish order

1. **t8 promotion (template).** Cleanest: unconditional, cond2
   prod + verifier ok=1, row
   `coleman_t8_p3_logD0_export_v2.json` prec10/guard15.
   Re-pin/hash inputs at consumption (drift = STOP; stale bridge
   pin dd0514a3… superseded) → basis_factor/pivot audit (folded
   exactly once; fourth residue = STOP) → P₀ gate certification →
   exact lift α=ω₀+c·ω₁₃, c=−L₀/L₁₃, shadow c≡19980 mod 3^10
   (never quoted exact without "mod 3^10 shadow") → theory labels
   with OBLIGATIONS rows → single-row fused cert,
   generator-transcribed, minimal imports → serialized Lean
   (main only, swarm quiesced, MemAvailable gate re-read at
   launch; gate not lowered) EXIT:0 + axioms + mutations → docs
   same turn. Exit: t8 true-Ann-on-the-slice quotable with labels,
   or logged shape defect repricing all consumers first. No
   second promotion shape staffed before this lands/exits.
2. **C7 calibration assembly** (Branch B template): cond2 vacuous
   (never "proved by halving"), row [1,0,…] A(2)=1, unconditional;
   owed GateCert3 shape/vanishes fields.
3. **Stage-1 exports for cond2-done curves**, one CAS slot at a
   time, schema `coleman_d0/v2`, validator `--strict` + eyeball
   pins + sha256 same slot or it did not happen; cap 900s
   judgement, expiry = record + reprice (no silent extension):
   t10 p3 → t5 p5 → t6 p5 (exporter does not exist; validator +
   spec + schema decision pre-coding; depUsed=1, zero slack,
   ramified disk, no backup prime) → t12 p5 / t14 p3 (t14
   exporter t=8-hardcoded, parametrise on t8 template). Main
   reprices order when t8 lands.
4. **Branch B promotions C13 then C19**, label gates first: C13
   [269] completeness discharge + δ_class≤8 for GRH removal
   (δ_unit=0 done); C19 iso-row trust gate, quote kerDimUpper=7
   never bare 6, ortho_mod_ok=false re-export owed. Do not
   flatten C7/C13/C19 strengths.
5. **Remaining membership + rows:** t15 (Jason fork pending;
   diag EXIT:4 hidden loss 4024 > budget 3392, stale
   N=7180/9000 must not launch) → t16/t17 (iso gate before
   cond2; quote kerDimUpper) → t18 last (s=11, must not starve)
   → t4 row. t9: no Coleman slot until cond1 rescue exit known.
   t19 reuses C19; t20/t21 wiring only; t22 eliminated.
6. **Bridge landing:** `curve_A ≤19` (not ≤21), closed_small
   restatement + pronic_large_t, LTS/R3 leaves H1–H4 kept;
   nothing committed/pushed/submitted without Jason approval
   for that action (d273821 was that push, not a licence).

## Acceptance per curve

All of: named gate row with gate field + value; exact lift with
shadow discipline; cond1/cond2 membership with provenance labels;
theory labels dispositioned (no finite check discharges a label);
Lean EXIT:0 + standard axioms + binding mutations; docs
(STATUS/plan/README/OBLIGATIONS/agents.md) updated same turn.
Anything less is reported by its part name only.

## Do-not list

- No "curve closed" / unqualified "true-Ann" / % bump from any
  single half; no label dropped or imported across curves.
- No vacuous fills, hand-edited JSON, hand-copied row tables.
- No Lean by swarm; one heavy CAS at a time; no silent cap
  extension on EXIT:4/124 — longer runs are Jason decisions.
- No j0 shorthand anywhere; a j0 claim marks its sheet stale.

## Friction footer

- Trouble: ≥5 Coleman sheets carry overlapping sequencing at
  different dates and go stale within hours of a RESULT landing
  (t12/t14 cond2 postdated the prior assembly sheet); re-staffing
  finished halves is the live risk. Rule: one live finish sheet
  (this file) superseded in place; state counts + §Finish order
  updated same turn as any RESULT; older sheets get
  superseded-by pointers, not edits. Measure: zero duplicate
  slots staffed from stale sheets next cycle; prune/rewrite if
  counts drift from latest status sheet twice.
- Trouble: P₀ gate rule lives as prose repeated in every sheet,
  yet j0 shorthand still surfaces in briefs. Rule: gate type is a
  named export/brief field (`gate=…` + value) stated up front;
  briefs without it are returned unstaffed. Measure: next three
  Coleman exports carry the field; zero j0 claims quoted.
- Guessed: nothing measured by author; counts/caps/labels
  inherited from sources above at writing and go stale on the
  next landing (t8 promotion steps 3–5 / t15 fork first).
