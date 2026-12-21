# R1.H1 status exact — H1 leaf vs Branch A state

Date: 2026-12-21. H2 OPEN (~81% unconditional / ~55% LTS, judgement).
Jason direction 2026-12-21: solve one reduction at a time, first first.
This sheet pins what "first" means, because **two different leaves are
both called H1** and conflating them overclaims.

## 1. The two H1s — do not merge

### 1a. R1.H1 (the actual first reduction leaf)
`lab/tree/R1.lean:26-29`, namespace
`OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1`:

```lean
def H1 : Prop :=
  ∀ x y n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Odd n →
    Goormaghtigh.repunit x 3 = Goormaghtigh.repunit y n →
      Goormaghtigh.repunit x 3 = 31 ∨ Goormaghtigh.repunit x 3 = 8191
```

- Three digits against an **odd** number of digits. Known theorem:
  Yuan 2005, J. Number Theory 112, 20–25; only solutions
  31 = R₃(5) = R₅(2), 8191 = R₃(90) = R₁₃(2) (R1.lean:9-13).
- **Status in repo: statement only. No Lean proof of Yuan in tree.**
  Grep for Yuan/Odd-n proof files finds only the statement and
  unrelated small files; nothing discharges R1.H1.
- **Branch A state is irrelevant to R1.H1.** Branch A is H2 territory:
  n = 2t even, y ≡ 0 (mod 12), desk equation x²+x+1 = R₂ₜ(y).
  Odd n is disjoint by parity — no Selmer/cond2/Coleman row below
  pays anything toward R1.H1, and R1.H1 pays nothing toward them.
- Owed to "solve" R1.H1 in Lean: formalise Yuan 2005 (or an
  equivalent odd-n argument) as a self-contained file, or carry it
  as a labelled published-theorem leaf if LTS rules allow. That is a
  separate project from the H2 critical path; staffing it does not
  move H2 %.

### 1b. R3.H1 (internal leaf of our H2 reduction R3)
`reductions/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3.lean:60-65`:

```lean
def H1 : Prop := ∀ x y t : ℕ, 2 ≤ x → 2000 < y → 4 ∣ y →
  (y % 12 = 0 ∨ y % 12 = 8) → 23 ≤ t →
  (y - 1) * (x ^ 2 + x + 1) ≠ y ^ (2 * t) - 1
```

- Spectral tail slice. Discharged in substance by the unconditional
  spectral tail t ≤ 22 (t ≤ 21 if log y ≥ 8.2) on 4∣y, y>2000,
  y%12 ∈ {0,8}, t ≥ 6 — **modulo** hg wiring: `hg: Global Shape.Local`
  is the labelled input, hg_full 798-module closure not built here,
  OAI imports make this leaf unpackageable in LTS single file.
- R3 glue itself checks EXIT:0 with stubbed parent, standard axioms;
  leaves H1–H4 remain hypotheses there. R3 is the last reduction
  slot and is **held** (Jason defaults 2026-12-21: hold-R3).

## 2. Branch A proved/owed per t (H2, y ≡ 0 mod 12, n = 2t)

All rows: Selmer matrix computed, kerDim under Exact-3 threshold
t−3 unless noted. "cond2" = Stoll Stage-1 q_computed, verifier ok=1,
**not** true-annihilator. Coleman true-Ann assembly owed at every t;
promotions = 0. GRH label rides every non-certified row whole.

| t | kerDim (thr) | cond1 | cond2 | GRH? | owed next |
|---|---|---|---|---|---|
| 4 | 1 (1) | 1 | vacuous, in 69-thm bridge | no, bnfcertify=1 | Coleman promotion; bridge axioms recount |
| 5 | 2 (2) | 1 | 1 verified | no, bnfcertify=1 | Coleman promotion; 2nd kernel vector ID |
| 6 | 3 (3) zero-slack | 1 | 1 verified | no, bnfcertify=1 | Coleman Stage-1 export (p5) → promotion |
| 8 | 3 (5) | 1 | 1 verified | no, bnfcertify=1 | **promotion template first**: finite layer checked, labels L1/L3/S1/shape/B1/B2 owed |
| 9 | 4 (6) slack 2 | **0, kerSigmaDim=1** | blocked | yes | paircheck (38 nfhilbert, cap300) → enlarged-Γ repair; δ_class ≤ 2 |
| 10 | 2 (7) | 1 | 1 | yes | φ bridge Lean check (GHA slot queued); Coleman export; δ_class |
| 11 | 4 (8) | 1 | 1 | yes | Coleman export; δ_class |
| 12 | 7 (9) slack 2 | 1 | 1 | yes | Coleman (p5 Exact-3-shaped); δ_class ≤ 2 tightest |
| 14 | 6 (11) | 1 | 1 verified | yes | Coleman export; δ_class |
| 15 | 5 (12) | 1 | EXIT:4 censored | yes | B diag N=6200 cap1800 (Jason defaults B+C, ceiling set by main) → prod; C1 split-tree verify |
| 16 | 3 (13) isoUsed=2, kerDimUpper 5 | 1 | owed | yes | iso discharge or quote kerDimUpper; Slot V R2 carded; cond2 |
| 17 | 5 (14) isoUsed=2, kerDimUpper 7 | 1 (v3 re-verify) | owed | yes | iso discharge; cond2; hardest bnfinit |
| 18 | 11 (15) | 1 | owed | yes | cond2 (ungated, s=11); no spectral height bound exists (F(18)<0) |
| 19 | 6 (16) = C19, isoUsed=1, kerDimUpper 7 | 1 | 1 verified | yes | ortho_mod_ok=false re-export; Coleman promotion; δ_class |
| 20 | — | — | — | no | **closed modulo assembly wiring**: height y<1,800,000 + finite cert EXIT:0 |
| 21 | — | — | — | no | **closed modulo assembly wiring**: height y<12,800 + finite cert EXIT:0 |
| 22 | — | — | — | no | eliminated standalone, extended y≤4096 checked; wiring owed |
| ≥23 | — | — | — | no | spectral tail t≤22 kills; hg leaf packaging owed (R3.H1) |

Branch B for reference (not this sheet's scope): C7 ker1
unconditional cond2 vacuous; C13 ker2 cond2=1 GRH, 269 index prime
label; C19 = t19 row above.

## 3. What "solve first reduction" can honestly mean

1. If first = **R1.H1**: new formalisation of Yuan 2005; zero reuse
   from Branch A; H2 % unchanged. Needs Jason go-ahead to divert
   from H2 focus rule.
2. If first = **R3.H1**: already discharged in substance; remaining
   is hg/LTS packaging, blocked by OAI closure size, not math.
3. If first = first **open H2 leaf in dispatch order**: R3.H4 small
   slices / t≤5, then R3.H2 Branch A t=6..19 per table, then
   R3.H3 Branch B. This is the current critical path and the only
   reading under which the table above is the work queue.

Recommendation recorded, not taken: reading 3, t8 promotion template
first (only curve with cond2 + Stage-1 α₀-unit row + finite layer
checked), heavy slots on GitHub Actions (local VM balloon ~6.15 GiB,
effective ~1.8 GiB; runner 15 GiB, smoke EXIT:0 peak RSS 2.03 GB).

## Friction footer
- Friction: two leaves named H1 (R1.H1 Yuan vs R3.H1 spectral tail)
  plus R3.H2 = Branch A vs R1.H2 = whole problem; "solve H1 first"
  is ambiguous and each reading staffs different work.
- Rule: every brief/sheet names leaves fully qualified
  (R1.H1 / R3.H1 / R3.H2 / R3.H3 / R3.H4); bare "H1" returned
  unstaffed. Acceptance for any "solved" claim = checked file +
  EXIT:0 log + axioms scratch, labels (GRH/Stage-1/isoUsed/
  kerDimUpper) quoted whole in the same line.
- This sheet: no Lean/git/heavy CAS run; state from repo files and
  prior verified logs as summarised in drafts/finish_*.md.
