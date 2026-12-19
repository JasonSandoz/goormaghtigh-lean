# Status — R1.H2.R1.H1

Single source of truth. Update on every material change; README/plan.md link here, never contradict it.

- **Exact statement:** `H1` in `lab/tree/R1.H2.R1.lean` (namespace `OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H2_R1`), verbatim in README.md: ∀ x y t, 2≤x → 3≤t → 6≤y → y%6=0 → y<x → x%3≠1 → (∀ p prime, p∣x²+x+1 → p%3=1) → x(x+1)%y³=y+y² → (∃ a b, a*b=y ∧ Coprime a b ∧ a³∣x−y ∧ b³∣x+y+1) → (x²+x+1)%(y−1)=2t%(y−1) → (t%2=0 → y²+1∣x²+x+1) → (t%2=1 → y%17∈{0,2,3,4,5,6,8,12,13}) → (t%3=1 → y%7∈{0,2,5,6} ∧ y%13∈{0,2,3,4,6,7,12}) → (t%3=2 → y%19∈{0,5,6,8,9,12,13,14,15,17}) → (t%6=1 → jacobiSym (4y+1) 241 ≠ −1) → repunit x 3 ≠ repunit y (2t).
- **State:** OPEN. Conditional pieces: spectral tail t≤22 (t≤21 if log y≥8.2) conditional only on `hg : Global Shape.Local`; t=22 sieve drafted unchecked; assembly `drafts/h2_h1_assembly.lean.txt` (412 lines, unchecked, no sorry, explicit `H1Inputs` fields). Remaining: curves t=6..21, Zone3 t=3,4,5, closed_small assembly, hg.
- **Last verified check:** spectral adapter `h2_spectral_adapter.lean` 2743 lines, EXIT 0 zero warnings, axiom-clean (propext/Classical.choice/Quot.sound), 2026-12-18 ~22:33 PST, log `h2_spectral_adapter_check.log` (in repo/main). Adapter v2 (nlinarith-free) UNCHECKED. hg closure build running 446/798 at 2026-12-18 23:49 PST (`~/workspace/hg_closure_build.log`), 3-wide; no parallel Lean checks until done.
- **Check log index:** adapter log above; per-file `*_check*.log` in this worktree (pre-import-minimization, do not claim current files green from them); serialized re-check queue `drafts/check_queue.sh`, leaf sequence `drafts/h2_h1_check_sequence.md`.
- **Open obligations:** see OBLIGATIONS.md (numbered).
- **Next action:** when hg build finishes, serialized check hg file → adapter v2 → t22 v2 → bridge/assembly per `drafts/h2_h1_check_sequence.md`; meanwhile PARI Selmer/class-group recon.
- **Definition of done:** exact statement kernel-checked, no sorry, standard axioms only (`#print axioms`), minimal imports, pushed to branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2.R1.H1` with detailed commit message + README/plan/STATUS/OBLIGATIONS/dead_end updated, then Left-to-Solve submission via parent agent. Jason authorized autonomous overnight work + submission only on that standard; push on prove/disprove.

## Key findings 2026-12-18/19
- Pronic/52-base gap: spectral adapter generalizes to y≥72 giving t≤25 (t≤22 y≥756), so covering t≡1 mod 2520 + spectral ⇒ contradiction; whole 52-base gap closes modulo hg alone, no BHV needed. Draft `drafts/h2_pronic_small_tbound.md`, unchecked.
- BHV hypothesis as formalized FALSE (Q=0); repair A drafted, not applied/checked. See dead_end.md.
- C6 field h=1 bnfcertify unconditional; C7 field h=1 certified; Zone3 fields h=1 certified (PARI cypari2 `~/workspace/tools/pari-venv`).

## Claim discipline
Never write "proved/closed/green" without a check log from this branch. Labelled hypotheses stay labelled in README, plan.md, and Lean structures. GRH-conditional computations are hypotheses, never absorbed.
