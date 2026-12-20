# LTS Coleman p=5 bridge — finishing plan (3∣t Branch A)

Date: 2026-12-19. Scope: this file only. No Lean check, git, or
heavy CAS by this agent; main agent checks serialized.

## State

`h2_coleman_p5_bridge.lean` already checks EXIT:0
(`drafts/check_20261219_h2_coleman_p5_bridge.log`, 30s, two
deprecation warnings `if_pos/if_neg`). It is a certificate
bridge, not a closure: `ColemanBridgeCert5` fields C1
(`annihilator_vanishes`), C2 (`series_tail_bounds`), C3
(`diskOf_spec`) are labelled theory. Assembly
`no_curve_sol_of_bridge5` + per-t shapes t=6,9,12,15,18,21
are proved Layer-B arithmetic.

Disk table verified (`drafts/user_p5_collapse_audit.md`):
affine disks t6=3, t9=6, t12=2 (known-point disks
(0,0),(0,-1), **not** ∞±; #C12(F5)=3), t15=4, t18=4
(y≡0,1; y≡1 disks contain Q5 points by Hensel, need gates).
Good reduction at 5 all five. Even t kills y≡2,3,4 mod 5.

Selmer input so far: t6 kerDim 3 (=t−3, σ13/13 cond1=1),
t9 kerDim 4 (σ19/19 cond1=1, clgp order 2). t12/15/18
Selmer owed. Rank ≤ t−3 is the `rank+2≤g` hypothesis.

## Finishing steps, in order

1. **Drop t=21** from `CurveSol5.ht`, `disksOf`, per-t
   theorems: t21 Branch A is closed by height+finite cert
   modulo wiring; keeping it invites a stale Coleman slot.
   Keep `d1_2` (t6 ramified disk) and other constructors.
2. **Discharge C3 elementarily** (preferred route in file):
   define `diskOf` by `y%5, x%5` finite case split; prove
   `diskOf_spec` by `interval_cases`/`decide` on residues
   using `heq` mod 5 (`X²≡1−Σy^k`), per t. This removes
   one labelled field and the supplied-function shape.
   Ramified t6 disk: param `x−2`, 5∣x−2 from x%5=2.
3. **P₀ gate correction** (`drafts/user_thm1_p0_audit.md`):
   known-disk lead gate is c1 unit ⇔ α0 unit in bridge
   normalisation — already the stated gate, keep it.
   Do **not** weaken to j0∈{0,1,2} / (α0,α1,α2)≠0 mod 5:
   counterexample rows exist. General rows need c_e
   Newton-polygon check exported with the data.
4. **Per-t data instantiation** (Sage, serialized CAS):
   annihilator rows (≥2, minor det prime to 5), log matrix
   + ortho_mod, per-disk [c0,c1] with lead_spec. Order
   t6 (3 disks, validator) → t12 (2 disks) → t18 (4) →
   t15 (4) → t9 (6). Export provenance: basis factor 2,
   prec, generator index 5-part, Selmer kerDim + GRH flag.
5. **C1/C2 remain labelled** until Jacobian/Coleman theory
   or Stoll-σ substitute lands; instantiation headers must
   say rows/logs/ortho are provenance for C1, not consumed.
   Do not claim closure from data alone.
6. **LTS shape**: single file, minimal imports (current 4),
   no sorry/axiom/native_decide/#-commands/double-quote in
   submission copy, standard axioms only, credit Gemini
   Neon High. Fix `if_pos/if_neg` deprecations before
   submission-pin check. `decide +kernel` examples: keep
   only if LTS lint accepts; else replace with rfl proofs.

## Acceptance

- Bridge re-check EXIT:0 after t21 removal + C3 discharge,
  axioms standard (scratch check, no `#` in file).
- Each t instantiation: lead_spec finite check green,
  kerDim ≤ t−3 recorded with GRH label, isoUsed=0 or
  flagged, STATUS/OBLIGATIONS rows for C1/C2 updated
  same turn. No commit until both walls finished.

## Friction footer

- Trouble: bridge header still says UNCHECKED/t21 in scope
  though check log is EXIT:0 and t21 is closed elsewhere —
  stale headers schedule duplicate work.
- Rule: on check EXIT:0, update file header same turn
  (checked date/log, scope deletions); disk tables pin
  coordinates and #C(Fp) checksum (t12 ∞± error).
- Rule: Coleman gates exported as α0-unit or c_e polygon,
  never j0 patterns alone (counterexample rows at m=1).
