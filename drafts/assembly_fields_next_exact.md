# Assembly fields next exact — 10 BridgeInputs fields

Swarm74 5/7, 2026-12-21. No Lean/git/heavy CAS/commit by
author; main agent only, serialized, memory gate re-read at
launch. Grep-verified at write time against
`h2_spectral_bridge_full.lean` (BridgeInputs:3037,
no_rawSol:3309, conclusion_of_no_rawSol:3368). Supersedes
field-state in assembly_next/bridge_finish; finish_assembly.md
is the narrative companion, this is the exact queue.
Credit: Gemini (Google) Neon High; spectral OpenAI
openai/math d8a83e95f278 + Tariolle arXiv:2612.26449.

## The 10 fields (all still fields, none discharged in-file)

| # | field | line | shape (short) | discharge source / blocker |
|---|-------|------|---------------|----------------------------|
| 1 | hg | 3041 | Global Shape.Local | spectral closure build; labelled leaf until inlined within budget |
| 2 | closed_small_assembly | 3047 | y≤2000 → t%2520=1 ∧ y∈pronic19 (NOT False) | h2_closed_small_assembly.lean ABSENT (verified ls); 970/970 script only |
| 3 | pronic_large_t | 3056 | y∈pronic19, t≥2521 → False | m=1 bridge owed + unconditional non-Wieferich kill; BHV false as quantified (Q=0), never wire unrepaired |
| 4 | closed_mod4 | 3060 | y%4=2 → False | h2_y_mod4_eq2_impossible, h2_y_mod4_eq2_kill.lean:1938 — wire only |
| 5 | closed_small_t | 3064 | y>2000, 4∣y, t≤5 → False | t4/t5 Selmer+cond2 unconditional; Coleman true-Ann owed; t3 p13 route |
| 6 | prime_factor | 3070 | p∣x²+x+1 → p=3 ∨ p%3=1 | prime_factor_of_rawSol, h2_bridge_glue.lean:192 — wire only |
| 7 | exists_prime_two_mod_three | 3075 | n>1, n%3=2 → ∃p prime∣n, p%3=2 | exists_prime_two_mod_three, h2_bridge_glue.lean:224 — wire only |
| 8 | curve_A | 3084 | y%12=0, 6≤t≤19 → False (never ≤21) | per-curve Selmer+cond1+cond2+Coleman true-Ann+δ_class=0 |
| 9 | curve_B | 3088 | y%12=8, log y≥8.2, t∈{7,13,19} → False | C7 unconditional data; C13/C19 GRH, δ_class owed |
| 10 | curve_B_small | 3095 | y%12=8, log y<8.2, 7≤t≤21, t%6=1 → False | frontier extension ~3641 or sharper tail via curve_B |

Dispatch already landed (do not re-apply): t20/21 height
constA=202/100 + finite cert, t22 finite y≤4096 + log split,
y%12=4 excluded via fields 6+7 (not_mod12_four:3151).

## Discharge order (one serialized check per step)

1. **Wire free fields 6,7,4** (in that order): import glue /
   mod4 kill, delete field, supply theorem at use site.
   Check RawSol defeq across files first; minimal Mathlib
   imports, copy verbatim to first green then minimize.
   Acceptance: bridge EXIT:0 + log name + sha, axioms scratch
   ⊆ {propext, Classical.choice, Quot.sound}, fields deleted
   not shadowed. Expected: 10 → 7 fields, no math debt paid.
2. **Field 2 closed_small_assembly**: hensel_split rename/fix
   → standalone file EXIT:0 → import, delete field, pronic19
   canonical owner moves to assembly file. Blockers: olean
   topo, repunit defeq, 323-case elaboration.
3. **Field 3 pronic_large_t**: general-k bridge check → BHV
   Q≠0 repair → u-order ClassEq one-split gate → bulk certs
   → 4 collapse survivors → delete field. Never "modulo BHV".
4. **Field 5 closed_small_t**: t8-style Coleman promotion
   template first, then t4/t5, t3 p13; shrink field slice by
   slice only as dispatch discharges.
5. **Fields 8,9 curve_A/curve_B**: per-curve promotion =
   Selmer + cond1 + cond2 + Coleman true-Ann (α₀-unit or c_e
   Newton polygon gate, never j0; Stage-1 necessary-not-
   sufficient) + δ_class=0 (R2 gated / R4b authorised diag /
   R6 deferred labelled fallback; Route A/immunity/R1/R5
   dead). Order t8 → C7 → t6/t5 → C13/C19 → t10–t14 →
   t15 (B+C, N≤6200, cap1800 frozen) / t16–t18 / t9 paircheck.
   GRH + iso kerDimUpper (C19/t16/t17) labels travel per curve.
6. **Field 10 curve_B_small**: frontier extension or sharper
   tail, after curve_B promotion shape known.
7. **Field 1 hg last in-file** (or stays labelled leaf for
   LTS): inline only if closure builds in budget; never claim
   discharged from adapter copies.
8. **Final**: 0 fields, no_rawSol unconditional (ht6 from
   leaf), repunit glue to H2, axioms scratch, LTS lint,
   STATUS/plan/README/OBLIGATIONS same turn as EXIT:0.
   R3 H1–H4 held; no commit/push/submit without Jason approval.

## Do-not-write

Assembly done / H2 closed while any field remains; curve_A
≤21; closed_small as False; BHV-conditional; δ_class bounded;
φ Lean-checked (split emitted, unchecked, monolith OOM EXIT:-9);
% bump from wiring/docs (estimate ~81%/55% judgement).

## Friction footer

- Trouble: three assembly sheets at three states invite
  re-applying landed t20/21 patch or quoting wired fields as
  math discharge; field line refs drift every bridge edit.
- Rule: every assembly sheet greps BridgeInputs + no_rawSol
  at write time, tables all 10 fields with line + source/
  blocker, separates wire-only (4,6,7) from math-debt fields,
  quotes checks only with log + sha; one live exact sheet
  superseded in place.
- Expected effect: no double-apply, no silent upgrade, next
  serialized slot always unambiguous.
