# Status — R1_H2_R2_H2

Single source of truth. Update on every material change; README/plan.md link here, never contradict it.

- **Exact statement:** `∀ x y n : ℕ, 4 ≤ y → Even y → y < x → 6 ≤ n → Even n → y ∣ x * (x + 1) → x ^ 2 + x + 1 = Goormaghtigh.repunit y n → x ^ 2 + x + 1 = 31 ∨ x ^ 2 + x + 1 = 8191` (def H2 in lab/tree/R1.H2.R2.lean, reduction @danwahl; README.md)
- **State:** OPEN — conditional assembly drafted (24 labelled Inputs, unchecked); spectral tail conditional only on `hg`
- **Last verified check:** spectral adapter `h2_spectral_adapter.lean` 2743 lines EXIT:0 zero warnings axiom-clean 2026-12-18 (conditional on hg; log in repo). No check of this leaf's assembly yet; hg 798-module closure build running (435/798 at 2026-12-18 23:45 PST), no parallel Lean checks until done.
- **Open obligations:** see OBLIGATIONS.md (24 rows)
- **Next action:** hg build finishes → serialized check hg_proved + t22 v2 + assembly draft; PARI C13 field computation running
- **Definition of done:** exact statement kernel-checked, no sorry, standard axioms only, minimal imports, pushed with detailed message, then Left-to-Solve submission

## Claim discipline
Never write "proved/closed/green" without a check log from this branch. Labelled hypotheses stay labelled in README, plan.md, and Lean structures. GRH-conditional computations are hypotheses, never absorbed.

## Corrections log
- 2026-12-18: y≤2000 not single theorem (52-base gap); BHV hypothesis false as formalized (Q≠0 missing); branch B {7,13,19} DERIVABLE from equation (t≡1 mod 6, y≡20 mod 36; leaf map Python-verified, Lean owed) — earlier wider claim corrected; t=22 range y≤3640 sieve-killed in draft. See dead_end.md.
- 2026-12-18: PARI certified h_K=1 unconditional: C6 deg11, C7 deg13, zone3 t=3,4,5. C13 deg25: bnfinit h_K=1 unit rank 12, bnfcertify NOT returned ~10min — GRH-conditional label.
